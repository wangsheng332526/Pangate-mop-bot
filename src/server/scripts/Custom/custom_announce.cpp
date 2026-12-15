// SPDX-License-Identifier: GPL-3.0-or-later
/*
 * Custom Announce / login announcer (native replacement for the Lua
 * "loginannounce.lua" sample, no Eluna needed).
 *
 * - Announce.Enable                 : master switch.
 * - Announce.IntervalMinutes        : how often a rotating world message is sent.
 * - Announce.Message.1..20          : rotating world announcements (chat).
 * - Announce.Screen                 : send the rotating ones as an on-screen banner too.
 * - Announce.Welcome                : chat line sent to a player on login (old key).
 * - Announce.Welcome.1..10          : extra welcome chat lines.
 * - Announce.Welcome.Title          : big on-screen banner shown on login (SMSG_NOTIFICATION).
 * - Announce.Login.Enable/.Message  : tell the realm who logged in ('%s' = class-coloured name).
 * - Announce.Logout.Enable/.Message : same for logout.
 * - Announce.FirstLogin.Message     : extra line when a character logs in for the first time.
 *
 * Names substituted for '%s' are class-coloured and clickable (|Hplayer:Name|h), as the
 * Lua sample did. Bot sessions are skipped everywhere: they have no client to read the
 * line, so sending it would only allocate a packet per bot per announcement.
 */

#include "ScriptMgr.h"
#include "Chat.h"
#include "Config.h"
#include "Log.h"
#include "Player.h"
#include "World.h"
#include "WorldSession.h"

#include <string>
#include <vector>

namespace Announce
{
    bool Enabled = true;
    bool Screen = true;
    uint32 IntervalMinutes = 15;

    std::vector<std::string> WelcomeLines;
    std::string WelcomeTitle;

    std::vector<std::string> Messages;

    bool LoginBroadcast = true;
    std::string LoginMessage;
    bool LogoutBroadcast = false;
    std::string LogoutMessage;
    std::string FirstLoginMessage;

    uint32 Timer = 0;
    uint32 Index = 0;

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

    /// Replaces every '%s' in 'format' with the class-coloured, clickable player name.
    std::string WithPlayer(std::string format, Player* player)
    {
        std::string const name = player->GetName();
        std::string const link = std::string("|c") + ClassColor(player->GetClass()) + "|Hplayer:" + name + "|h[" + name + "]|h|r";

        size_t pos = 0;
        while ((pos = format.find("%s", pos)) != std::string::npos)
        {
            format.replace(pos, 2, link);
            pos += link.size();
        }
        return format;
    }

    void Broadcast(std::string const& message, bool asNotification = false, Player* except = nullptr)
    {
        if (message.empty())
            return;

        for (auto const& pair : sWorld->GetAllSessions())
        {
            WorldSession* session = pair.second;
            if (!session || !session->GetPlayer() || session->IsBot())
                continue;
            if (session->GetPlayer() == except)
                continue;

            if (asNotification)
                session->SendNotification("%s", message.c_str());
            else
                ChatHandler(session).SendSysMessage(message.c_str());
        }
    }

    void Login(Player* player)
    {
        WorldSession* session = player->GetSession();
        if (!session || session->IsBot())
            return;

        // The banner is the only line a player cannot miss: chat scrolls away during loading.
        if (!WelcomeTitle.empty())
            session->SendNotification("%s", WelcomeTitle.c_str());

        for (std::string const& line : WelcomeLines)
            ChatHandler(session).SendSysMessage(line.c_str());

        bool const firstLogin = player->GetTotalPlayedTime() == 0;

        std::string const* format = nullptr;
        if (firstLogin && !FirstLoginMessage.empty())
            format = &FirstLoginMessage;
        else if (LoginBroadcast && !LoginMessage.empty())
            format = &LoginMessage;

        if (format)
            Broadcast(WithPlayer(*format, player), false, player);
    }
}

class announce_world : public WorldScript
{
public:
    announce_world() : WorldScript("announce_world") { }

    void OnStartup() override
    {
        Announce::Enabled = sConfigMgr->GetBoolDefault("Announce.Enable", true);
        Announce::Screen = sConfigMgr->GetBoolDefault("Announce.Screen", true);
        Announce::IntervalMinutes = sConfigMgr->GetIntDefault("Announce.IntervalMinutes", 15);

        Announce::WelcomeLines.clear();
        Announce::WelcomeTitle = sConfigMgr->GetStringDefault("Announce.Welcome.Title", "");

        if (std::string legacy = sConfigMgr->GetStringDefault("Announce.Welcome", "", true); !legacy.empty())
            Announce::WelcomeLines.push_back(legacy);
        for (uint32 i = 1; i <= 10; ++i)
            if (std::string line = sConfigMgr->GetStringDefault("Announce.Welcome." + std::to_string(i), "", true); !line.empty())
                Announce::WelcomeLines.push_back(line);

        Announce::Messages.clear();
        for (uint32 i = 1; i <= 20; ++i)
            if (std::string msg = sConfigMgr->GetStringDefault("Announce.Message." + std::to_string(i), "", true); !msg.empty())
                Announce::Messages.push_back(msg);

        Announce::LoginBroadcast = sConfigMgr->GetBoolDefault("Announce.Login.Enable", true);
        Announce::LoginMessage = sConfigMgr->GetStringDefault("Announce.Login.Message", "", true);
        Announce::LogoutBroadcast = sConfigMgr->GetBoolDefault("Announce.Logout.Enable", false);
        Announce::LogoutMessage = sConfigMgr->GetStringDefault("Announce.Logout.Message", "", true);
        Announce::FirstLoginMessage = sConfigMgr->GetStringDefault("Announce.FirstLogin.Message", "", true);

        if (!Announce::Enabled)
            return;

        TC_LOG_INFO("announce", "Custom announce enabled: %u message(s) every %u min, %u welcome line(s), title '%s', login broadcast %s",
            (uint32)Announce::Messages.size(), Announce::IntervalMinutes, (uint32)Announce::WelcomeLines.size(),
            Announce::WelcomeTitle.c_str(), Announce::LoginBroadcast ? "on" : "off");
    }

    void OnUpdate(uint32 diff) override
    {
        if (!Announce::Enabled || Announce::Messages.empty() || !Announce::IntervalMinutes)
            return;

        Announce::Timer += diff;
        if (Announce::Timer < Announce::IntervalMinutes * 60 * 1000)
            return;

        Announce::Timer = 0;
        Announce::Broadcast(Announce::Messages[Announce::Index], Announce::Screen);
        Announce::Index = (Announce::Index + 1) % (uint32)Announce::Messages.size();
    }
};

class announce_player : public PlayerScript
{
public:
    announce_player() : PlayerScript("announce_player") { }

    void OnLogin(Player* player) override
    {
        if (Announce::Enabled && player)
            Announce::Login(player);
    }

    void OnLogout(Player* player) override
    {
        if (!Announce::Enabled || !player || !Announce::LogoutBroadcast || Announce::LogoutMessage.empty())
            return;
        if (WorldSession* session = player->GetSession(); !session || session->IsBot())
            return;

        Announce::Broadcast(Announce::WithPlayer(Announce::LogoutMessage, player), false, player);
    }
};

void AddSC_announce()
{
    new announce_world();
    new announce_player();
}
