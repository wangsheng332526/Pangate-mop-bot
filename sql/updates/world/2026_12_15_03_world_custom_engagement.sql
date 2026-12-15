-- ============================================================================
-- Custom engagement: Zone Champion creature template (entry 900020).
-- Summoned dynamically by custom_engagement.cpp near random level 90 players.
-- Idempotent: safe to run multiple times.
-- ============================================================================

DELETE FROM `creature_template` WHERE `entry` = 900020;
INSERT INTO `creature_template`
(`entry`, `name`, `subname`, `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `scale`, `unit_class`, `unit_flags`, `type`, `ScriptName`, `flags_extra`) VALUES
(900020, 'Zone Champion', 'World Bounty', 90, 90, 14, 0, 1, 1.14286, 1, 1, 0, 7, '', 0);

DELETE FROM `creature_template_model` WHERE `CreatureID` = 900020;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES
(900020, 0, 19646, 1, 1, 0);
