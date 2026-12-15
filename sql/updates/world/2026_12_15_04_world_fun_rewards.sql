-- ============================================================================
-- Lotus Fun Rewards: Fun Token currency, custom Fun Gear tiers (SQL-copied and
-- stat-scaled from existing DB tier templates), and the Fun Vendor NPC.
--
-- Idempotent: deletes its own entries and recreates them.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Fun Token (entry 950000), copied from Hearthstone (6948) to guarantee a
--    valid 5.4.8 item row/display, then converted into a stackable currency.
-- ---------------------------------------------------------------------------
DELETE FROM `item_template` WHERE `entry` = 950000;

DROP TEMPORARY TABLE IF EXISTS `_fun_token`;
CREATE TEMPORARY TABLE `_fun_token`
SELECT * FROM `item_template` WHERE `entry` = 6948 LIMIT 1;

UPDATE `_fun_token` SET
    `entry` = 950000,
    `class` = 15,
    `subclass` = 0,
    `name` = 'Lotus Fun Token',
    `Quality` = 5,
    `Flags` = 0,
    `FlagsExtra` = 0,
    `Flags3` = 0,
    `BuyPrice` = 0,
    `SellPrice` = 0,
    `InventoryType` = 0,
    `ItemLevel` = 1,
    `RequiredLevel` = 0,
    `maxcount` = 0,
    `stackable` = 200,
    `bonding` = 1,
    `itemset` = 0,
    `duration` = 0,
    `description` = 'Reward currency from Lotus fun events. Spend it at the Lotus Fun Vendor.',
    `spellid_1` = 0, `spelltrigger_1` = 0, `spellcharges_1` = 0, `spellcooldown_1` = 0, `spellcategory_1` = 0, `spellcategorycooldown_1` = 0,
    `spellid_2` = 0, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellcooldown_2` = 0, `spellcategory_2` = 0, `spellcategorycooldown_2` = 0,
    `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellcooldown_3` = 0, `spellcategory_3` = 0, `spellcategorycooldown_3` = 0,
    `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellcooldown_4` = 0, `spellcategory_4` = 0, `spellcategorycooldown_4` = 0,
    `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellcooldown_5` = 0, `spellcategory_5` = 0, `spellcategorycooldown_5` = 0;

INSERT INTO `item_template` SELECT * FROM `_fun_token`;
DROP TEMPORARY TABLE `_fun_token`;

-- ---------------------------------------------------------------------------
-- 2. Fun Gear tiers. Base pieces come from the restored T15/T16 entries
--    (895000-895114 ilvl 528, 895230-895344 ilvl 547, 895345-895459 ilvl 560).
--    Stats are scaled from the source row's stat_value and ItemLevel.
--      Tier 1: 952000-952114, ilvl 541, 10 tokens
--      Tier 2: 952200-952314, ilvl 553, 20 tokens
--      Tier 3: 952400-952514, ilvl 566, 35 tokens
-- ---------------------------------------------------------------------------
DELETE FROM `item_template` WHERE `entry` BETWEEN 952000 AND 952514;

DROP TEMPORARY TABLE IF EXISTS `_fun_gear_t1`;
CREATE TEMPORARY TABLE `_fun_gear_t1`
SELECT * FROM `item_template` WHERE `entry` BETWEEN 895000 AND 895114;

UPDATE `_fun_gear_t1` SET
    `entry` = `entry` - 895000 + 952000,
    `name` = CONCAT('Fun T1 ', `name`),
    `Quality` = 5,
    `ItemLevel` = 541,
    `RequiredLevel` = 90,
    `BuyPrice` = 0,
    `SellPrice` = 0,
    `bonding` = 1,
    `itemset` = 0,
    `description` = 'Lotus Fun Gear Tier 1 (item level 541). Bought with Fun Tokens.',
    `stat_value1` = ROUND(`stat_value1` * 541 / 528),
    `stat_value2` = ROUND(`stat_value2` * 541 / 528),
    `stat_value3` = ROUND(`stat_value3` * 541 / 528),
    `stat_value4` = ROUND(`stat_value4` * 541 / 528),
    `stat_value5` = ROUND(`stat_value5` * 541 / 528),
    `stat_value6` = ROUND(`stat_value6` * 541 / 528),
    `stat_value7` = ROUND(`stat_value7` * 541 / 528),
    `stat_value8` = ROUND(`stat_value8` * 541 / 528),
    `stat_value9` = ROUND(`stat_value9` * 541 / 528),
    `stat_value10` = ROUND(`stat_value10` * 541 / 528);

INSERT INTO `item_template` SELECT * FROM `_fun_gear_t1`;
DROP TEMPORARY TABLE `_fun_gear_t1`;

DROP TEMPORARY TABLE IF EXISTS `_fun_gear_t2`;
CREATE TEMPORARY TABLE `_fun_gear_t2`
SELECT * FROM `item_template` WHERE `entry` BETWEEN 895230 AND 895344;

UPDATE `_fun_gear_t2` SET
    `entry` = `entry` - 895230 + 952200,
    `name` = CONCAT('Fun T2 ', `name`),
    `Quality` = 5,
    `ItemLevel` = 553,
    `RequiredLevel` = 90,
    `BuyPrice` = 0,
    `SellPrice` = 0,
    `bonding` = 1,
    `itemset` = 0,
    `description` = 'Lotus Fun Gear Tier 2 (item level 553). Bought with Fun Tokens.',
    `stat_value1` = ROUND(`stat_value1` * 553 / 547),
    `stat_value2` = ROUND(`stat_value2` * 553 / 547),
    `stat_value3` = ROUND(`stat_value3` * 553 / 547),
    `stat_value4` = ROUND(`stat_value4` * 553 / 547),
    `stat_value5` = ROUND(`stat_value5` * 553 / 547),
    `stat_value6` = ROUND(`stat_value6` * 553 / 547),
    `stat_value7` = ROUND(`stat_value7` * 553 / 547),
    `stat_value8` = ROUND(`stat_value8` * 553 / 547),
    `stat_value9` = ROUND(`stat_value9` * 553 / 547),
    `stat_value10` = ROUND(`stat_value10` * 553 / 547);

INSERT INTO `item_template` SELECT * FROM `_fun_gear_t2`;
DROP TEMPORARY TABLE `_fun_gear_t2`;

DROP TEMPORARY TABLE IF EXISTS `_fun_gear_t3`;
CREATE TEMPORARY TABLE `_fun_gear_t3`
SELECT * FROM `item_template` WHERE `entry` BETWEEN 895345 AND 895459;

UPDATE `_fun_gear_t3` SET
    `entry` = `entry` - 895345 + 952400,
    `name` = CONCAT('Fun T3 ', `name`),
    `Quality` = 5,
    `ItemLevel` = 566,
    `RequiredLevel` = 90,
    `BuyPrice` = 0,
    `SellPrice` = 0,
    `bonding` = 1,
    `itemset` = 0,
    `description` = 'Lotus Fun Gear Tier 3 (item level 566). Bought with Fun Tokens.',
    `stat_value1` = ROUND(`stat_value1` * 566 / 560),
    `stat_value2` = ROUND(`stat_value2` * 566 / 560),
    `stat_value3` = ROUND(`stat_value3` * 566 / 560),
    `stat_value4` = ROUND(`stat_value4` * 566 / 560),
    `stat_value5` = ROUND(`stat_value5` * 566 / 560),
    `stat_value6` = ROUND(`stat_value6` * 566 / 560),
    `stat_value7` = ROUND(`stat_value7` * 566 / 560),
    `stat_value8` = ROUND(`stat_value8` * 566 / 560),
    `stat_value9` = ROUND(`stat_value9` * 566 / 560),
    `stat_value10` = ROUND(`stat_value10` * 566 / 560);

INSERT INTO `item_template` SELECT * FROM `_fun_gear_t3`;
DROP TEMPORARY TABLE `_fun_gear_t3`;

-- ---------------------------------------------------------------------------
-- 3. Fun Vendor NPC (entry 900030) in Stormwind and Orgrimmar.
-- ---------------------------------------------------------------------------
DELETE FROM `creature_template` WHERE `entry` = 900030;
INSERT INTO `creature_template`
(`entry`, `name`, `subname`, `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `scale`, `unit_class`, `unit_flags`, `type`, `ScriptName`, `flags_extra`) VALUES
(900030, 'Lotus Fun Vendor', 'Fun Tokens & Gear', 90, 90, 35, 1, 1, 1.14286, 1, 1, 0, 7, 'npc_fun_vendor', 0);

DELETE FROM `creature_template_model` WHERE `CreatureID` = 900030;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES
(900030, 0, 24969, 1, 1, 0);

DELETE FROM `creature` WHERE `guid` IN (900030, 900031) AND `id` = 900030;
INSERT INTO `creature`
(`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawntimesecs_max`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `dynamicflags`, `ScriptName`, `VerifiedBuild`) VALUES
(900030, 900030, 0, 1519, 1519, 1, 1, 0, 0, -8833.0, 628.0, 94.0, 0.0, 300, 300, 0, 0, 0, 0, 0, 0, 0, 0, '', 0),
(900031, 900030, 1, 1637, 1637, 1, 1, 0, 0, 1569.97, -4397.41, 16.05, 0.54303, 300, 300, 0, 0, 0, 0, 0, 0, 0, 0, '', 0);
