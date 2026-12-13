-- Cataclysm tier 11/12/13 boss-drop completion (audited 2026-12-13).
--
-- Audit of x_world_pnd (item_template / creature_loot_template /
-- reference_loot_template / personal_loot_item / npc_vendor /
-- itemextendedcost_18414) found the armour sets and the token->armour vendor
-- exchange complete for all 19 sets x 5 slots x every difficulty, and the
-- tokens used as vendor currency are:
--   T11 359 (normal)  : helm/shoulder = token, chest/gloves/legs = Justice x165000/220000
--   T11 372 (heroic)  : all 5 slots   = heroic token
--   T12 378 (normal)  : helm/shoulder = token, chest/gloves/legs = Justice x165000/220000
--   T12 391 (heroic)  : all 5 slots   = heroic token
--   T13 384/397/410   : all slots     = LFR/normal/heroic token
-- Gaps fixed below:
--   1. reference group 71684 (Ragnaros heroic "Crown of the Fiery") contained
--      71687 (Shoulders Protector) instead of 71684 (Crown Protector), so the
--      Protector crown token could never drop and a second shoulder token was
--      handed out in its place.
--   2. Al'Akir (46753) only dropped the T11 normal helm/shoulder tokens in
--      10-man; 25-man had no tier row at all.
--   3. Ragnaros (52409) only dropped the T12 normal helm token in 10-man;
--      25-man had no tier row and no 378 Helm reference group existed.
--   4. Ultraxion (55294) only dropped the T13 chest token in 10-man normal;
--      25-man normal and both heroic modes had no row, although the 397/410
--      Chest reference groups (78174/78849) already existed and were unused.
--   5. The T13 Raid Finder tokens (ilvl 384, 78862-78876) were sold by the
--      Dragon Soul vendors but had no drop source anywhere. They are wired into
--      the LFR personal-loot path used by this core (personal_loot_template +
--      personal_loot_item), using the same boss -> slot mapping as normal mode.
--   6. Essence of the Forlorn (66998), the 4.3 T11 token-exchange currency
--      required by Toren Landow/Rugok (30 token rows), had no source at all.
--      Hooked to the three T11 bosses that already carry tier tokens here
--      (Nefarian, Cho'gall, Al'Akir) so the exchange vendor becomes usable;
--      direct token drops from the bosses are untouched.
-- Idempotent (INSERT IGNORE / targeted UPDATE). Undo: delete the added rows and
-- restore reference_loot_template entry 71684 item 71684 -> 71687.

-- ---------------------------------------------------------------------------
-- 1. Ragnaros heroic: restore the missing Crown of the Fiery Protector (71684)
--    in the Crown reference group. Chance is kept (same 33/34 split).
-- ---------------------------------------------------------------------------
UPDATE `reference_loot_template`
SET `item` = 71684
WHERE `entry` = 71684 AND `item` = 71687;

-- ---------------------------------------------------------------------------
-- 2. Al'Akir 25-man normal: helm (ref 63684) and mantle (ref 64314) tokens.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(46753, 63684, 100, 'RAID_25MAN_NORMAL', 0, -63684, 3),
(46753, 64314, 100, 'RAID_25MAN_NORMAL', 0, -64314, 3);

-- ---------------------------------------------------------------------------
-- 3. Ragnaros 25-man normal: create the missing 378 Helm reference group
--    (Helm of the Fiery Vanquisher/Conqueror/Protector = 71668/71675/71682)
--    and hook it to the boss, mirroring the other 25-man token rows.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `reference_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(71675, 71668, 33, '', 1, 1, 1),
(71675, 71675, 34, '', 1, 1, 1),
(71675, 71682, 33, '', 1, 1, 1);

INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(52409, 71675, 100, 'RAID_25MAN_NORMAL', 0, -71675, 3);

-- ---------------------------------------------------------------------------
-- 4. Ultraxion: 25-man normal chest (ref 78174) and both heroic chest modes
--    (ref 78849).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(55294, 78174, 100, 'RAID_25MAN_NORMAL', 0, -78174, 3),
(55294, 78849, 100, 'RAID_10MAN_HEROIC', 0, -78849, 1),
(55294, 78849, 100, 'RAID_25MAN_HEROIC', 0, -78849, 3);

-- ---------------------------------------------------------------------------
-- 5. Dragon Soul Raid Finder (ilvl 384 tier tokens). Money bag 67250 is a
--    Cataclysm bag; only granted when the LFR loot roll fails.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `personal_loot_template`
    (`entry`, `money_bag`, `money_bag_flex`, `quest`, `comment`) VALUES
(55294, 67250, 0, 0, 'Ultraxion - LFR chest token (tier fix)'),
(55308, 67250, 0, 0, 'Warlord Zon''ozz - LFR gauntlets token (tier fix)'),
(55312, 67250, 0, 0, 'Yor''sahj the Unsleeping - LFR leggings token (tier fix)'),
(55689, 67250, 0, 0, 'Hagara the Stormbinder - LFR shoulders token (tier fix)'),
(56427, 67250, 0, 0, 'Warmaster Blackhorn - LFR crown token (tier fix)');

INSERT IGNORE INTO `personal_loot_item` (`entry`, `item`) VALUES
(55294, 78862), (55294, 78863), (55294, 78864), -- Chest Vanq/Conq/Prot
(55308, 78865), (55308, 78866), (55308, 78867), -- Gauntlets Vanq/Conq/Prot
(55312, 78871), (55312, 78872), (55312, 78873), -- Leggings Vanq/Conq/Prot
(55689, 78874), (55689, 78875), (55689, 78876), -- Shoulders Vanq/Conq/Prot
(56427, 78868), (56427, 78869), (56427, 78870); -- Crown Vanq/Conq/Prot

-- ---------------------------------------------------------------------------
-- 6. Essence of the Forlorn (66998) for the T11 token exchange vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`) VALUES
(41376, 66998, 100, 'RAID_10MAN_NORMAL', 0, 1, 1),
(41376, 66998, 100, 'RAID_25MAN_NORMAL', 0, 1, 3),
(41376, 66998, 100, 'RAID_10MAN_HEROIC', 0, 1, 1),
(41376, 66998, 100, 'RAID_25MAN_HEROIC', 0, 1, 3),
(43324, 66998, 100, 'RAID_10MAN_NORMAL', 0, 1, 1),
(43324, 66998, 100, 'RAID_25MAN_NORMAL', 0, 1, 3),
(43324, 66998, 100, 'RAID_10MAN_HEROIC', 0, 1, 1),
(43324, 66998, 100, 'RAID_25MAN_HEROIC', 0, 1, 3),
(46753, 66998, 100, 'RAID_10MAN_NORMAL', 0, 1, 1),
(46753, 66998, 100, 'RAID_25MAN_NORMAL', 0, 1, 3),
(46753, 66998, 100, 'RAID_10MAN_HEROIC', 0, 1, 1),
(46753, 66998, 100, 'RAID_25MAN_HEROIC', 0, 1, 3);
