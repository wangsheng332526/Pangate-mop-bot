-- Meeting stone bot chat texts for the ported UseMeetingStoneAction (#322 follow-up).
--
-- Every key below is looked up in modules/mod_playerbots/src/strategy/actions/
-- UseMeetingStoneAction.cpp through PlayerbotTextMgr::GetBotTextOrDefault(), but none of
-- them has a row in `ai_playerbot_texts` on this fork (absent from
-- data/sql/playerbots/base/ai_playerbot_texts.sql), so each lookup logs:
--   "Can't get bot text <key>! No bots texts for this name!"
-- (observed in-game: meeting_stone_revived). The default English strings from C++ are
-- stored as the base `text`; text_loc1..text_loc8 stay empty so non-English locales
-- fall back to text[0], same behaviour as the C++ default.
--
-- `say_type`/`reply_type` are 0 (say / not a chat reply), like the base dump rows.
-- Run once (DB updater records the file in `updates`).

INSERT INTO `ai_playerbot_texts` (`name`, `text`, `say_type`, `reply_type`, `text_loc1`, `text_loc2`, `text_loc3`, `text_loc4`, `text_loc5`, `text_loc6`, `text_loc7`, `text_loc8`) VALUES
('meeting_stone_in_combat', 'I am in combat', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_welcome', 'Welcome!', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_none_nearby', 'There is no meeting stone nearby', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_none_near_you', 'There is no meeting stone near you', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_no_hearthstone_self', 'I have no hearthstone', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_no_hearthstone_you', 'You have no hearthstone', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_hearthstone_not_ready_self', 'My hearthstone is not ready', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_hearthstone_not_ready_you', 'Your hearthstone is not ready', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_no_innkeepers_nearby', 'There are no innkeepers nearby', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_no_innkeepers_near_you', 'There are no innkeepers near you', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_cannot_summon_vehicle', 'You cannot summon me while I''m on a vehicle', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_cannot_summon_master_in_combat', 'You cannot summon me while you''re in combat', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_cannot_summon_master_dead', 'You cannot summon me while you''re dead', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_cannot_summon_bot_dead', 'You cannot summon me while I''m dead, you need to release my spirit first', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_revived', 'I live, again!', 0, 0, '', '', '', '', '', '', '', ''),
('meeting_stone_not_enough_space', 'Not enough place to summon', 0, 0, '', '', '', '', '', '', '', '');
