// SPDX-License-Identifier: GPL-3.0-or-later
/*
 * World chat, typed straight into the normal chat box (no /join needed):
 *   #world <text>      or the short alias      #w <text>
 *
 * Why not '/w' or '#world' as a real channel:
 *   - '/w' is the whisper command and cannot be reused; '/say', '/yell', '/party', '/1'...
 *     are reserved by the client as well.
 *   - '#' is the client's custom-channel prefix, so '#world' looks like a channel but the
 *     client never joins one: the line is sent as CHAT_MSG_SAY and caught here, which keeps
 *     the cost at one broadcast per message instead of a join + channel state per player.
 *
 * Load: one packet per real online player per message. Bot sessions are skipped (they have
 * no socket to read it), players who put the sender on ignore do not get it, and the
 * per-account cooldown plus the repeat filter keep spam off the world tick.
 * Muted players never reach this hook: WorldSession::HandleMessagechatOpcode drops their
 * chat before it fires.
 */

#include "ScriptMgr.h"
#include "Chat.h"
#include "Config.h"
#include "Log.h"
#include "Opcodes.h"
#include "Player.h"
#include "SocialMgr.h"
#include "World.h"
#include "WorldPacket.h"
#include "WorldSession.h"

#include <cstring>
#include <ctime>
#include <mutex>
#include <string>
#include <unordered_map>

namespace WorldChat
{
    char const* const AliasLong  = "#world";
    char const* const AliasShort = "#w";

    struct AccountState
    {
        time_t LastSend = 0;
        std::string LastText;
    };

    std::mutex Lock;
    std::unordered_map<uint32, AccountState> Accounts;

    char const* ClassColor(uint8 cls)
    {
        switch (cls)
        {
            case CLASS_WARRIOR:      return "ffc79c6e";
            case CLASS_PALADIN:      return "fff58cba";
            case CLASS_HUNTER:       return "ffabd473";
            case CLASS_ROGUE:        return "fffff569";
            case CLASS_PRIEST:       return "ffffffff";
            case CLASS_DEATH_KNIGHT: return "ffc41f3b";
            case CLASS_SHAMAN:       return "ff0070de";
            case CLASS_MAGE:         return "ff3fc7eb";
            case CLASS_WARLOCK:      return "ff8787ed";
            case CLASS_DRUID:        return "ffff7d0a";
            case CLASS_MONK:         return "ff00ff96";
            default:                 return "ffffffff";
        }
    }

    // True when 'line' is "<alias><separator>text"; 'text' receives the trimmed payload.
    bool Parse(std::string const& line, std::string& text)
    {
        size_t start = line.find_first_not_of(" \t");
        if (start == std::string::npos)
            return false;

        std::string trimmed = line.substr(start);
        for (char const* alias : { AliasLong, AliasShort })
        {
            size_t const len = strlen(alias);
            if (trimmed.size() <= len || trimmed.compare(0, len, alias) != 0)
                continue;
            // Require the separator so '#worldly' is not world chat.
            if (trimmed[len] != ' ' && trimmed[len] != '\t')
                continue;

            size_t first = trimmed.find_first_not_of(" \t", len + 1);
            if (first == std::string::npos)
            {
                text.clear();
                return true; // alias alone: matched, but nothing to send
            }
            size_t last = trimmed.find_last_not_of(" \t");
            text = trimmed.substr(first, last - first + 1);
            return true;
        }
        return false;
    }

    void Broadcast(Player* sender, std::string const& text)
    {
        std::string line;
        line.reserve(64 + text.size());
        line += "|cff00ff00[World]|r |cff";
        line += ClassColor(sender->GetClass());
        line += "[" + sender->GetName() + "]|r: ";
        line += text;

        ObjectGuid const senderGuid = sender->GetGUID();
        for (auto const& itr : sWorld->GetAllSessions())
        {
            WorldSession* session = itr.second;
            if (!session || session->IsBot())
                continue;

            Player* receiver = session->GetPlayer();
            if (!receiver)
                continue;
            if (receiver != sender && receiver->GetSocial() && receiver->GetSocial()->HasIgnore(senderGuid))
                continue;

            WorldPacket data(SMSG_SERVER_MESSAGE, 4 + line.size() + 1);
            data << uint32(SERVER_MSG_STRING);
            data << line;
            session->SendPacket(&data);
        }
    }
}

class Custom_World_Chat : public PlayerScript
{
public:
    Custom_World_Chat() : PlayerScript("Custom_World_Chat") {}

    void OnChat(Player* player, uint32 type, uint32 /*lang*/, std::string& msg) override
    {
        if (type != CHAT_MSG_SAY)
            return;

        std::string text;
        if (!WorldChat::Parse(msg, text))
            return;

        // Whatever happens next, this line must not go out as /say.
        msg.clear();

        if (text.empty())
        {
            ChatHandler(player->GetSession()).PSendSysMessage("|cffff6060WorldChat|r: usage: #w <text>");
            return;
        }

        if (!sConfigMgr->GetBoolDefault("WorldChat.Enable", true))
            return;

        uint32 const minLevel = sConfigMgr->GetIntDefault("WorldChat.MinLevel", 10);
        if (player->GetLevel() < minLevel)
        {
            ChatHandler(player->GetSession()).PSendSysMessage("|cffff6060WorldChat|r: you must be at least level %u to use world chat.", minLevel);
            return;
        }

        uint32 const maxLen = sConfigMgr->GetIntDefault("WorldChat.MaxLength", 255);
        if (maxLen && text.size() > maxLen)
            text.resize(maxLen);

        uint32 const cooldown = sConfigMgr->GetIntDefault("WorldChat.CooldownSeconds", 5);
        uint32 const accountId = player->GetSession()->GetAccountId();
        time_t const now = time(nullptr);

        {
            std::lock_guard<std::mutex> guard(WorldChat::Lock);

            // Keep the table small: only accounts that chatted are in it.
            if (WorldChat::Accounts.size() > 5000)
                for (auto itr = WorldChat::Accounts.begin(); itr != WorldChat::Accounts.end();)
                    if (itr->second.LastSend + 3600 < now)
                        itr = WorldChat::Accounts.erase(itr);
                    else
                        ++itr;

            WorldChat::AccountState& state = WorldChat::Accounts[accountId];

            if (cooldown && state.LastSend && now < state.LastSend + time_t(cooldown))
            {
                uint32 const remaining = uint32(state.LastSend + time_t(cooldown) - now);
                ChatHandler(player->GetSession()).PSendSysMessage("|cffff6060WorldChat|r: wait %u second(s) before your next message.", remaining);
                return;
            }

            // Same line repeated within half a minute: drop it silently.
            if (state.LastText == text && state.LastSend && now < state.LastSend + 30)
                return;

            state.LastSend = now;
            state.LastText = text;
        }

        WorldChat::Broadcast(player, text);
    }
};

class Custom_World_Chat_Config : public WorldScript
{
public:
    Custom_World_Chat_Config() : WorldScript("Custom_World_Chat_Config") {}

    void OnStartup() override
    {
        if (!sConfigMgr->GetBoolDefault("WorldChat.Enable", true))
            return;

        TC_LOG_INFO("worldchat", "World chat enabled: level %u+, cooldown %us, aliases '#world' / '#w'.",
            sConfigMgr->GetIntDefault("WorldChat.MinLevel", 10),
            sConfigMgr->GetIntDefault("WorldChat.CooldownSeconds", 5));
    }
};

void AddSC_Custom_World_Chat()
{
    new Custom_World_Chat();
    new Custom_World_Chat_Config();
}
