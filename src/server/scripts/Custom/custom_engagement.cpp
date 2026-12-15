// SPDX-License-Identifier: GPL-3.0-or-later
/*
 * Custom engagement features (all tunable in worldserver.conf):
 *   1. Mentor-Apprentice : high-level group members near a low-level player grant
 *      bonus XP and receive gold whenever the apprentice levels up.
 *   2. World Essence     : eligible kills add essence toward a shared pool.
 *      Every threshold grants all online players a timed XP blessing.
 *   3. Zone Champion     : periodic elite champion summoned near a max-level
 *      player in the open world; the killer gets a gold reward.
 */

#include "ScriptMgr.h"
#include "Chat.h"
#include "Config.h"
#include "World.h"
#include "WorldSession.h"
#include "Player.h"
#include "Creature.h"
#include "Map.h"
#include "Group.h"
#include "SpellAuras.h"
#include "TemporarySummon.h"
#include "Random.h"
#include "Log.h"

#include <algorithm>
#include <ctime>
#include <mutex>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace Engagement
{
    static constexpr uint32 MAX_LEVEL = 90;
    static constexpr uint32 MENTOR_SPELL = 127250;  // Ancient Knowledge (XP boost)
    static constexpr uint32 BLESSING_SPELL = 127250;
    static constexpr uint32 FUN_TOKEN_ITEM = 950000;

    bool MentorEnabled = true;
    uint32 MentorLevel = 90;
    float MentorRange = 40.0f;
    uint32 MentorXpPercent = 15;
    int64 MentorLevelReward = 50000; // 5 gold in copper
    uint32 MentorLevelRewardTokens = 1;

    bool EssenceEnabled = true;
    uint32 EssenceMinKillLevel = 10;
    uint32 EssenceDailyCap = 100;
    uint32 EssenceThreshold = 500;
    uint32 BlessingDurationSeconds = 1800;
    uint32 BlessingGold = 25; // gold per online player when blessing triggers
    uint32 BlessingTokens = 2;

    bool ChampionEnabled = true;
    uint32 ChampionEntry = 900020;
    uint32 ChampionInitialDelayMs = 300000;   // 5 min
    uint32 ChampionIntervalMs = 7200000;      // 2 hours
    uint32 ChampionLifetimeSeconds = 900;     // 15 min
    int64 ChampionReward = 250000;            // 25 gold in copper
    uint32 ChampionFunTokens = 5;

    std::mutex StateMutex;
    uint32 EssenceTotal = 0;
    time_t BlessingEnds = 0;
    std::unordered_map<uint32, std::pair<time_t, uint32>> EssenceDaily; // accountId -> (day, count)
    uint32 ChampionTimer = 0;
    uint32 NextChampionDelay = ChampionInitialDelayMs;

    void LoadConfig()
    {
        MentorEnabled = sConfigMgr->GetBoolDefault("Engagement.Mentor.Enable", true);
        MentorLevel = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Mentor.RequiredLevel", 90)));
        MentorRange = std::max(1.0f, sConfigMgr->GetFloatDefault("Engagement.Mentor.Range", 40.0f));
        MentorXpPercent = uint32(std::clamp(sConfigMgr->GetIntDefault("Engagement.Mentor.XpPercent", 15), 0, 100));
        MentorLevelReward = int64(std::max(0, sConfigMgr->GetIntDefault("Engagement.Mentor.LevelRewardGold", 5))) * 10000;
        MentorLevelRewardTokens = uint32(std::max(0, sConfigMgr->GetIntDefault("Engagement.Mentor.LevelRewardTokens", 1)));

        EssenceEnabled = sConfigMgr->GetBoolDefault("Engagement.Essence.Enable", true);
        EssenceMinKillLevel = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Essence.MinKillLevel", 10)));
        EssenceDailyCap = uint32(std::max(0, sConfigMgr->GetIntDefault("Engagement.Essence.DailyCap", 100)));
        EssenceThreshold = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Essence.Threshold", 500)));
        BlessingDurationSeconds = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Essence.BlessingDurationSeconds", 1800)));
        BlessingGold = uint32(std::max(0, sConfigMgr->GetIntDefault("Engagement.Essence.BlessingGold", 25)));
        BlessingTokens = uint32(std::max(0, sConfigMgr->GetIntDefault("Engagement.Essence.BlessingTokens", 2)));

        ChampionEnabled = sConfigMgr->GetBoolDefault("Engagement.Champion.Enable", true);
        ChampionEntry = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Champion.Entry", 900020)));
        ChampionInitialDelayMs = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Champion.InitialDelaySeconds", 300))) * 1000;
        ChampionIntervalMs = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Champion.IntervalSeconds", 7200))) * 1000;
        ChampionLifetimeSeconds = uint32(std::max(1, sConfigMgr->GetIntDefault("Engagement.Champion.LifetimeSeconds", 900)));
        ChampionReward = int64(std::max(0, sConfigMgr->GetIntDefault("Engagement.Champion.RewardGold", 25))) * 10000;
        ChampionFunTokens = uint32(std::max(0, sConfigMgr->GetIntDefault("Engagement.Champion.FunTokens", 5)));

        ChampionTimer = 0;
        NextChampionDelay = ChampionInitialDelayMs;

        TC_LOG_INFO("server.loading", "Custom engagement: mentor=%s (lvl %u, range %.1f, +%u%% xp, %ug), "
            "essence=%s (min lvl %u, cap %u/day, threshold %u, bless %us + %ug), champion=%s (entry %u, %us/%us, %ug)",
            MentorEnabled ? "on" : "off", MentorLevel, MentorRange, MentorXpPercent, uint32(MentorLevelReward / 10000),
            EssenceEnabled ? "on" : "off", EssenceMinKillLevel, EssenceDailyCap, EssenceThreshold, BlessingDurationSeconds, BlessingGold,
            ChampionEnabled ? "on" : "off", ChampionEntry, ChampionInitialDelayMs / 1000, ChampionIntervalMs / 1000,
            uint32(ChampionReward / 10000));
    }

    void Broadcast(std::string const& message)
    {
        SessionMap const& sessions = sWorld->GetAllSessions();
        for (auto const& pair : sessions)
        {
            WorldSession* session = pair.second;
            if (!session || !session->GetPlayer() || session->IsBot())
                continue;
            ChatHandler(session).SendSysMessage(message.c_str());
        }
    }

    void ApplyTimedAura(Player* player, uint32 spellId, int32 durationMs)
    {
        if (!player || !player->IsInWorld())
            return;
        if (Aura* aura = player->AddAura(spellId, player))
        {
            aura->RefreshTimers(false);
            aura->SetMaxDuration(durationMs);
            aura->SetDuration(durationMs, false);
        }
    }

    bool IsNearbyMentor(Player* apprentice, Player*& outMentor)
    {
        outMentor = nullptr;
        if (!MentorEnabled || !apprentice || !apprentice->IsInWorld() || apprentice->GetLevel() >= MAX_LEVEL)
            return false;

        Group* group = apprentice->GetGroup();
        if (!group)
            return false;

        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
        {
            Player* member = itr->GetSource();
            if (!member || member == apprentice || !member->IsInWorld() || !member->IsAlive())
                continue;
            if (member->GetLevel() < MentorLevel)
                continue;
            if (!member->GetSession() || !apprentice->GetSession())
                continue;
            if (member->GetSession()->GetAccountId() == apprentice->GetSession()->GetAccountId())
                continue;
            if (member->GetMap() != apprentice->GetMap())
                continue;
            if (member->GetDistance(apprentice) > MentorRange)
                continue;
            outMentor = member;
            return true;
        }
        return false;
    }

    void SpawnChampion(Player* near)
    {
        if (!near || !near->IsInWorld() || near->GetBattleground() || !near->GetMap())
            return;
        if (near->GetMap()->IsDungeon() || near->GetMap()->IsScenario())
            return;

        float x, y, z;
        near->GetClosePoint(x, y, z, 0.0f, 8.0f, 0.0f);
        if (TempSummon* champion = near->SummonCreature(ChampionEntry, x, y, z, near->GetOrientation(),
            TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, Milliseconds(uint64(ChampionLifetimeSeconds) * 1000)))
        {
            champion->SetLevel(near->GetLevel());
            champion->SetFaction(14);
            champion->SetCorpseDelay(30);
            Broadcast("A Zone Champion has appeared near " + near->GetName() + "! Defeat it for " +
                std::to_string(ChampionReward / 10000) + " gold.");
        }
    }

    void TickChampion(uint32 diff)
    {
        if (!ChampionEnabled)
            return;

        ChampionTimer += diff;
        if (ChampionTimer < NextChampionDelay)
            return;

        ChampionTimer = 0;
        NextChampionDelay = ChampionIntervalMs;

        std::vector<Player*> candidates;
        SessionMap const& sessions = sWorld->GetAllSessions();
        for (auto const& pair : sessions)
        {
            WorldSession* session = pair.second;
            if (!session || !session->GetPlayer() || session->IsBot())
                continue;
            Player* player = session->GetPlayer();
            if (!player->IsInWorld() || player->GetLevel() < MAX_LEVEL || !player->IsAlive())
                continue;
            if (player->GetBattleground() || !player->GetMap())
                continue;
            if (player->GetMap()->IsDungeon() || player->GetMap()->IsScenario())
                continue;
            candidates.push_back(player);
        }

        if (candidates.empty())
            return;
        SpawnChampion(candidates[urand(0, uint32(candidates.size()) - 1)]);
    }

    void AddEssence(Player* killer)
    {
        if (!EssenceEnabled || !killer || !killer->IsInWorld() || !killer->GetSession() || killer->GetSession()->IsBot())
            return;

        uint32 accountId = killer->GetSession()->GetAccountId();
        time_t now = time(nullptr);
        time_t day = now / 86400;
        bool triggerBlessing = false;

        {
            std::lock_guard<std::mutex> lock(StateMutex);
            auto& entry = EssenceDaily[accountId];
            if (entry.first != day)
            {
                entry.first = day;
                entry.second = 0;
            }
            if (entry.second >= EssenceDailyCap)
                return;

            ++entry.second;
            ++EssenceTotal;
            if (EssenceTotal >= EssenceThreshold)
            {
                EssenceTotal -= EssenceThreshold;
                BlessingEnds = now + BlessingDurationSeconds;
                triggerBlessing = true;
            }
        }

        if (triggerBlessing)
        {
            Broadcast("The World Essence has reached its peak! All online players receive an XP blessing for " +
                std::to_string(BlessingDurationSeconds / 60) + " minutes, " +
                std::to_string(BlessingGold) + " gold and " +
                std::to_string(BlessingTokens) + " Fun Token(s)!");
            SessionMap const& sessions = sWorld->GetAllSessions();
            for (auto const& pair : sessions)
            {
                WorldSession* session = pair.second;
                if (!session || !session->GetPlayer() || session->IsBot())
                    continue;
                Player* player = session->GetPlayer();
                ApplyTimedAura(player, BLESSING_SPELL, int32(BlessingDurationSeconds * 1000));
                if (BlessingGold)
                    player->ModifyMoney(int64(BlessingGold) * 10000);
                if (BlessingTokens)
                    player->AddItem(FUN_TOKEN_ITEM, BlessingTokens);
            }
        }
    }
}

class custom_engagement_player : public PlayerScript
{
public:
    custom_engagement_player() : PlayerScript("custom_engagement_player") { }

    void OnLogin(Player* player) override
    {
        if (!player || !Engagement::EssenceEnabled)
            return;

        time_t now = time(nullptr);
        time_t ends = 0;
        {
            std::lock_guard<std::mutex> lock(Engagement::StateMutex);
            ends = Engagement::BlessingEnds;
        }
        if (ends > now)
        {
            int32 remainingMs = int32((ends - now) * 1000);
            if (remainingMs > 0)
                Engagement::ApplyTimedAura(player, Engagement::BLESSING_SPELL, remainingMs);
        }
    }

    void OnGiveXP(Player* player, uint32& amount, Unit* /*victim*/) override
    {
        if (!player || !player->IsInWorld() || amount == 0 || player->GetLevel() >= Engagement::MAX_LEVEL)
            return;

        Player* mentor = nullptr;
        if (!Engagement::IsNearbyMentor(player, mentor))
            return;

        amount += amount * Engagement::MentorXpPercent / 100;
    }

    void OnLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        if (!player || !player->IsInWorld() || player->GetLevel() >= Engagement::MAX_LEVEL)
            return;

        Player* mentor = nullptr;
        if (!Engagement::IsNearbyMentor(player, mentor) || !mentor)
            return;

        if (Engagement::MentorLevelReward > 0)
            mentor->ModifyMoney(Engagement::MentorLevelReward);
        if (Engagement::MentorLevelRewardTokens > 0)
            mentor->AddItem(Engagement::FUN_TOKEN_ITEM, Engagement::MentorLevelRewardTokens);
        if (mentor->GetSession())
        {
            ChatHandler(mentor->GetSession()).PSendSysMessage(
                "Mentor reward: you helped %s reach level %u and received %u gold and %u Fun Token(s).",
                player->GetName().c_str(), uint32(player->GetLevel()),
                uint32(Engagement::MentorLevelReward / 10000), Engagement::MentorLevelRewardTokens);
        }
    }

    void OnCreatureKill(Player* killer, Creature* killed) override
    {
        if (!killer || !killed)
            return;

        if (killed->GetEntry() == Engagement::ChampionEntry)
        {
            if (Engagement::ChampionEnabled && killer->GetSession() && !killer->GetSession()->IsBot())
            {
                if (Engagement::ChampionReward > 0)
                    killer->ModifyMoney(Engagement::ChampionReward);
                if (Engagement::ChampionFunTokens > 0)
                    killer->AddItem(Engagement::FUN_TOKEN_ITEM, Engagement::ChampionFunTokens);
                Engagement::Broadcast(killer->GetName() + " defeated the Zone Champion and claimed " +
                    std::to_string(Engagement::ChampionReward / 10000) + " gold and " +
                    std::to_string(Engagement::ChampionFunTokens) + " Fun Token(s)!");
            }
            return;
        }

        if (killed->GetLevel() < Engagement::EssenceMinKillLevel)
            return;
        Engagement::AddEssence(killer);
    }
};

class custom_engagement_world : public WorldScript
{
public:
    custom_engagement_world() : WorldScript("custom_engagement_world") { }

    void OnStartup() override
    {
        Engagement::LoadConfig();
    }

    void OnConfigLoad(bool reload) override
    {
        if (reload)
            Engagement::LoadConfig();
    }

    void OnUpdate(uint32 diff) override
    {
        Engagement::TickChampion(diff);
    }
};

void AddSC_custom_engagement()
{
    new custom_engagement_player();
    new custom_engagement_world();
}
