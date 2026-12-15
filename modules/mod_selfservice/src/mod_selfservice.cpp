/*
 * mod_selfservice -- player self-service for realms without staff online.
 *
 * Commands (SEC_PLAYER):
 *   .stuck   alive  -> nearest graveyard (fallback: default graveyard, homebind)
 *            ghost  -> moved to nearest graveyard, no free resurrection
 *   .rez     self resurrection, long cooldown + optional resurrection sickness
 *
 * Why the core commands are not used:
 *   - '.unstuck' casts spell 7355, and Spell::CheckCast refuses a dead caster
 *     (Spell.cpp:6292), so ghosts were never helped -- the most common case.
 *   - '.revive' takes an arbitrary target and has no security check
 *     (cs_misc.cpp:852-873), so granting it to players would let anybody
 *     resurrect any character, including offline ones (OfflineResurrect).
 *   - NPC gossip cannot rescue ghosts at all: Player::GetNPCIfCanInteractWith
 *     only allows CREATURE_TYPEFLAGS_GHOST creatures while dead
 *     (Player.cpp:2646-2648).
 *
 * Cooldowns are keyed by account id, not character guid, so relogging does not
 * reset them (same approach as vote_kick.cpp). They live in memory: a restart
 * clears them, which is acceptable for a rescue command.
 */

#include "ScriptMgr.h"
#include "Chat.h"
#include "Config.h"
#include "Log.h"
#include "Map.h"
#include "Player.h"
#include "WorldSession.h"
#include "World.h"
#include "ObjectMgr.h"
#include "DBCStores.h"
#include "Battleground.h"
#include "DatabaseEnv.h"
#include "Opcodes.h"
#include "WorldPacket.h"

#include <algorithm>
#include <ctime>
#include <mutex>
#include <string>
#include <unordered_map>

namespace SelfService
{
    // Local RBAC ids, same approach as vote_kick.cpp (1347) and cs_playerbots.cpp
    // (1346), so rbac::RBAC.h is not touched.
    static rbac::RBACPermissions const RBAC_PERM_COMMAND_STUCK = static_cast<rbac::RBACPermissions>(1348);
    static rbac::RBACPermissions const RBAC_PERM_COMMAND_REZ = static_cast<rbac::RBACPermissions>(1349);

    bool Enabled = true;
    uint32 StuckCooldown = 300;                // seconds
    uint32 ReviveCooldown = 1800;              // seconds
    uint32 ReviveHealthPercent = 50;           // % of max health/power after .rez
    bool ReviveSickness = true;

    std::mutex Mutex;

    struct Cooldowns
    {
        time_t stuck = 0;
        time_t revive = 0;
    };

    std::unordered_map<uint32, Cooldowns> CooldownByAccount;

    void LoadConfig()
    {
        Enabled = sConfigMgr->GetBoolDefault("SelfService.Enable", true);
        StuckCooldown = uint32(sConfigMgr->GetIntDefault("SelfService.Stuck.CooldownSeconds", 300));
        ReviveCooldown = uint32(sConfigMgr->GetIntDefault("SelfService.Revive.CooldownSeconds", 1800));
        ReviveHealthPercent = uint32(sConfigMgr->GetIntDefault("SelfService.Revive.HealthPercent", 50));
        ReviveSickness = sConfigMgr->GetBoolDefault("SelfService.Revive.Sickness", true);

        TC_LOG_INFO("server.loading", "Self service: %s, .stuck %us cooldown, .rez %us cooldown, revive at %u%%",
            Enabled ? "enabled" : "disabled", StuckCooldown, ReviveCooldown, ReviveHealthPercent);
    }

    // Returns true when the action may run and stamps the cooldown right away.
    // 'remaining' is filled with the seconds left when it returns false.
    bool PassesCooldown(uint32 accountId, bool revive, uint32& remaining)
    {
        uint32 const seconds = revive ? ReviveCooldown : StuckCooldown;
        time_t const now = time(nullptr);

        std::lock_guard<std::mutex> lock(Mutex);

        if (CooldownByAccount.size() > 4096)
        {
            time_t const limit = now - time_t(std::max(StuckCooldown, ReviveCooldown) * 2 + 60);
            for (auto itr = CooldownByAccount.begin(); itr != CooldownByAccount.end();)
            {
                if (itr->second.stuck < limit && itr->second.revive < limit)
                    itr = CooldownByAccount.erase(itr);
                else
                    ++itr;
            }
        }

        Cooldowns& entry = CooldownByAccount[accountId];
        time_t& last = revive ? entry.revive : entry.stuck;

        if (seconds && last && now < last + time_t(seconds))
        {
            remaining = uint32(last + time_t(seconds) - now);
            return false;
        }

        if (seconds)
            last = now;

        return true;
    }

    // Audit trail for the web panel, one row per command. Queued on the character
    // DB worker, so the map thread never performs the insert itself.
    void AuditLog(Player* player, char const* action, char const* detail)
    {
        if (!player->GetSession())
            return;

        std::string name = player->GetName();
        CharacterDatabase.EscapeString(name);

        CharacterDatabaseTransaction trans = CharacterDatabase.BeginTransaction();
        trans->PAppend("INSERT INTO `character_selfservice_log` "
            "(`accountId`,`guid`,`name`,`action`,`detail`,`createdAt`) VALUES (%u,%u,'%s','%s','%s',%u)",
            player->GetSession()->GetAccountId(), player->GetGUID().GetCounter(),
            name.c_str(), action, detail, uint32(time(nullptr)));
        CharacterDatabase.CommitTransaction(trans);
    }

    // Fallback ladder for areas without a linked graveyard: closest graveyard
    // (same lookup Player::RepopAtGraveyard performs), then the core default
    // graveyard. Returns nullptr only when even the default entry is missing
    // from DBC. 'isDefault' marks the fallback entry.
    WorldSafeLocsEntry const* FindRescueGraveyard(Player* player, bool& isDefault)
    {
        isDefault = false;
        if (WorldSafeLocsEntry const* gy = sObjectMgr->GetClosestGraveYard(*player, player->GetTeam(), player))
            return gy;
        isDefault = true;
        return sObjectMgr->GetDefaultGraveYard(player->GetTeam());
    }

    bool TeleportToGraveyard(Player* player, WorldSafeLocsEntry const* gy)
    {
        if (!gy)
            return false;
        float const* orientation = sObjectMgr->GetGraveyardOrientation(gy->ID);
        if (!player->TeleportTo(gy->map_id, gy->x, gy->y, gy->z, orientation ? *orientation : player->GetOrientation()))
            return false;
        // Player::RepopAtGraveyard clears this too; without it a body that fell through the
        // world stays flagged as out of bounds on the client after the rescue.
        player->RemoveFlag(PLAYER_FIELD_PLAYER_FLAGS, PLAYER_FLAGS_IS_OUT_OF_BOUNDS);
        return true;
    }

    bool HandleStuck(ChatHandler* handler, char const* /*args*/)
    {
        Player* player = handler->GetSession() ? handler->GetSession()->GetPlayer() : nullptr;
        if (!player)
            return false;

        if (!Enabled)
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: this service is currently disabled.");
            return true;
        }

        if (player->IsBeingTeleported() || player->IsInFlight() || player->GetTransport())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: wait until you stop moving, then try again.");
            return true;
        }

        if (player->IsInCombat())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: cannot be used while you are in combat.");
            return true;
        }

        if (player->GetBattleground())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: not available in battlegrounds/arenas, please use a spirit healer.");
            return true;
        }

        uint32 remaining = 0;
        if (!PassesCooldown(player->GetSession()->GetAccountId(), false, remaining))
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: .stuck is on cooldown, try again in %u seconds.", remaining);
            return true;
        }

        // Alive players go to the closest graveyard instead of homebind: a rescue
        // should not double as a free hearthstone. Ghosts are only moved, never
        // resurrected -- Player::RepopAtGraveyard auto-revives in AREA_FLAG_NEED_FLY
        // zones, which would turn .stuck into a free .rez bypassing its cooldown.
        // No graveyard linked for this area? Fall back to the core default
        // graveyard, then homebind; a player is never rejected to a GM ticket.
        if (!player->IsAlive())
        {
            bool isDefault = false;
            if (WorldSafeLocsEntry const* gy = FindRescueGraveyard(player, isDefault))
            {
                if (!isDefault)
                {
                    // Core path: stops the death timer and shows the spirit healer
                    // location, without resurrecting (autoRevive = false).
                    player->RepopAtGraveyard(false);
                    AuditLog(player, "stuck", "ghost:graveyard");
                    handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to the nearest graveyard. Use a spirit healer to resurrect.");
                    return true;
                }

                if (TeleportToGraveyard(player, gy))
                {
                    if (WorldSession* session = player->GetSession())
                    {
                        WorldPacket data(SMSG_DEATH_RELEASE_LOC, 4 * 4);
                        data << gy->map_id;
                        data << gy->y;
                        data << gy->x;
                        data << gy->z;
                        session->SendPacket(&data);
                    }
                    AuditLog(player, "stuck", "ghost:graveyard-default");
                    handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to the nearest graveyard. Use a spirit healer to resurrect.");
                    return true;
                }
            }

            player->TeleportTo(player->m_homebindMapId, player->m_homebindX, player->m_homebindY,
                player->m_homebindZ, player->GetOrientation());
            AuditLog(player, "stuck", "ghost:homebind");
            handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to your homebind location. You are still dead; find a spirit healer there.");
        }
        else
        {
            bool isDefault = false;
            if (WorldSafeLocsEntry const* gy = FindRescueGraveyard(player, isDefault))
            {
                if (!isDefault)
                {
                    player->RepopAtGraveyard();
                    AuditLog(player, "stuck", "alive:graveyard");
                    handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to the nearest graveyard.");
                    return true;
                }

                if (TeleportToGraveyard(player, gy))
                {
                    AuditLog(player, "stuck", "alive:graveyard-default");
                    handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to the nearest graveyard.");
                    return true;
                }
            }

            player->TeleportTo(player->m_homebindMapId, player->m_homebindX, player->m_homebindY,
                player->m_homebindZ, player->GetOrientation());
            AuditLog(player, "stuck", "alive:homebind");
            handler->PSendSysMessage("|cff40c040SelfService|r: you were moved to your homebind location.");
        }

        return true;
    }

    bool HandleRez(ChatHandler* handler, char const* /*args*/)
    {
        Player* player = handler->GetSession() ? handler->GetSession()->GetPlayer() : nullptr;
        if (!player)
            return false;

        if (!Enabled)
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: this service is currently disabled.");
            return true;
        }

        if (player->IsAlive())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: you are still alive.");
            return true;
        }

        if (player->GetBattleground())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: not available in battlegrounds/arenas, please use a spirit healer.");
            return true;
        }

        if (Map* map = player->GetMap())
        {
            if (map->IsDungeon() || map->IsScenario())
            {
                handler->PSendSysMessage("|cffff6060SelfService|r: .rez is not available in dungeons, raids or scenarios; use .stuck, then the spirit healer at the nearest graveyard.");
                return true;
            }
        }

        if (player->IsBeingTeleported())
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: please wait a moment, then try again.");
            return true;
        }

        uint32 remaining = 0;
        if (!PassesCooldown(player->GetSession()->GetAccountId(), true, remaining))
        {
            handler->PSendSysMessage("|cffff6060SelfService|r: .rez is on cooldown, try again in %u minutes.",
                remaining / 60 + (remaining % 60 ? 1 : 0));
            return true;
        }

        float const restore = float(std::min<uint32>(ReviveHealthPercent, 100)) / 100.0f;
        player->ResurrectPlayer(restore, ReviveSickness);
        player->SpawnCorpseBones();

        AuditLog(player, "rez", ReviveSickness ? "self:sickness" : "self");

        handler->PSendSysMessage("|cff40c040SelfService|r: you were resurrected with %u%% health/mana%s.",
            ReviveHealthPercent, ReviveSickness ? " and resurrection sickness" : "");

        return true;
    }
}

class selfservice_commandscript : public CommandScript
{
public:
    selfservice_commandscript() : CommandScript("selfservice_commandscript") { }

    std::vector<ChatCommand> GetCommands() const override
    {
        static std::vector<ChatCommand> commandTable =
        {
            { "stuck", &SelfService::HandleStuck, SelfService::RBAC_PERM_COMMAND_STUCK, Trinity::ChatCommands::Console::No },
            { "rez",   &SelfService::HandleRez,   SelfService::RBAC_PERM_COMMAND_REZ,   Trinity::ChatCommands::Console::No },
        };
        return commandTable;
    }
};

class selfservice_world : public WorldScript
{
public:
    selfservice_world() : WorldScript("selfservice_world") { }

    void OnStartup() override
    {
        SelfService::LoadConfig();
    }
};

void AddSC_mod_selfservice()
{
    new selfservice_commandscript();
    new selfservice_world();
}
