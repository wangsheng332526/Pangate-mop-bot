-- Tier 14/15/16 (Pandaria) boss-drop completion.
-- Sources checked 2026-12-13:
--   overgear.com/guides/mists-of-pandaria-classic/tier-sets-guide/ (T14 slot->boss, Oxheart)
--   mop-veins.tk Fury Warrior BiS (token ids/ilvl, Ao Pye/Teng + SoO shrine vendors)
--   warcraft.wiki.gg/wiki/Tier_16 + wowpedia.fandom.com/wiki/Tier_16 (T16 slot->boss, ranks)
--   icy-veins.com/mists-of-pandaria-classic/tier-set-class-gear (5-piece set lists)
-- Audit of x_world_pnd showed armor sets complete (23 sets x 5 slots x all ilvl ranks),
-- Normal/Heroic creature loot + LFR/Flex personal loot mostly wired. Gaps fixed below:
--   1. Lei Shi (62983) shoulders Normal/Heroic: only broken Chance=1 direct rows.
--   2. Wind Lord intro NPC (65501) carried junk Chance=1 tier rows (boss is 62397).
--   3. Sha of Pride (71734) had no creature loot at all; chest tokens 553/566 only
--      came from the Spoils vault GO. Retail source for Chest token is Sha of Pride.
--   4. Council of Elders (Mar'li 69132) had no personal loot template/items,
--      so LFR gauntlets tokens (502) could never drop.
--   5. Garrosh (71865) personal loot had Essence 528 only; Flex Essence 540 missing
--      (all other T16 bosses have both 528 and 540 tokens in personal_loot_item).
-- Intentionally NOT wired: Thunderforged/Warforged token variants that exist in
-- item_template but have no matching armor in this DB (T15 ilvl 528/541 Crackling,
-- T16 ilvl 547/560 Cursed). World-boss tier (Sha of Anger 496 gloves/legs, Nalak
-- 522 gloves/legs) is already present in personal_loot_item. Vendors are complete:
-- Oxheart (T14), Ao Pye/Teng (T15), 8 shrine vendors (T16, paired per ilvl rank).
-- Idempotent (INSERT IGNORE / targeted DELETE). Undo: delete the rows below.

-- ---------------------------------------------------------------------------
-- 1+2. Remove broken Chance=1 direct tier rows (Lei Shi + Wind Lord intro)
-- ---------------------------------------------------------------------------
DELETE FROM `creature_loot_template`
WHERE `entry` = 62983 AND `lootmode` = '' AND `ChanceOrQuestChance` = 1
  AND `item` IN (89276, 89277, 89278, 89246, 89247, 89248, 89261, 89262, 89263);

DELETE FROM `creature_loot_template`
WHERE `entry` = 65501 AND `lootmode` = '' AND `ChanceOrQuestChance` = 1
  AND `item` IN (89270, 89271, 89272, 89240, 89241, 89242, 89255, 89256, 89257);

-- ---------------------------------------------------------------------------
-- 1. Lei Shi shoulders, Normal (496, ref 89246) and Heroic (509, ref 89261).
--    Reference groups already exist; same shape as the other T14 token bosses.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(62983, 89246, 100, 'RAID_10MAN_NORMAL', 1, -89246, 1),
(62983, 89246, 100, 'RAID_25MAN_NORMAL', 1, -89246, 3),
(62983, 89261, 100, 'RAID_10MAN_HEROIC', 1, -89261, 1),
(62983, 89261, 100, 'RAID_25MAN_HEROIC', 1, -89261, 3);

-- ---------------------------------------------------------------------------
-- 3. Sha of Pride chest tokens, Normal (553, ref 99686) and Heroic (566, ref 99716).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(71734, 99686, 100, 'RAID_10MAN_NORMAL', 0, -99686, 1),
(71734, 99686, 100, 'RAID_25MAN_NORMAL', 0, -99686, 3),
(71734, 99716, 100, 'RAID_10MAN_HEROIC', 0, -99716, 1),
(71734, 99716, 100, 'RAID_25MAN_HEROIC', 0, -99716, 3);

-- ---------------------------------------------------------------------------
-- 4. Council of Elders (Mar'li) LFR personal loot: gauntlets tokens 502.
--    money_bag 95343 = Treasures of the Thunder King, same as the other ToT bosses.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `personal_loot_template`
    (`entry`, `money_bag`, `money_bag_flex`, `quest`, `comment`) VALUES
(69132, 95343, 0, 0, 'Council of Elders - LFR gauntlets tokens (tier fix)');

INSERT IGNORE INTO `personal_loot_item` (`entry`, `item`) VALUES
(69132, 95855), -- Gauntlets of the Crackling Vanquisher (502)
(69132, 95856), -- Gauntlets of the Crackling Conqueror (502)
(69132, 95857); -- Gauntlets of the Crackling Protector (502)

-- ---------------------------------------------------------------------------
-- 5. Garrosh Flex personal loot: Essence 540 (528 already present).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `personal_loot_item` (`entry`, `item`) VALUES
(71865, 105863), -- Essence of the Cursed Protector (540)
(71865, 105864), -- Essence of the Cursed Conqueror (540)
(71865, 105865); -- Essence of the Cursed Vanquisher (540)
