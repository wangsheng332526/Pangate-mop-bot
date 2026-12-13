-- ============================================================================
-- Fills the remaining holes in the Pandaria PvP (Gladiator) gear sold by the
-- quartermasters. The 5-piece class sets were already complete; what was
-- missing were the season 12 weapons (ilvl 457, sold by nobody), six weapon
-- types of the 470/490 Malevolent line, the 491 elite cloth/accessory pieces,
-- the 487 rings, the 498 spellblades, the two generic 522 trinkets and the
-- pre-5.1 monk ids (88171-88180).
--
-- Costs reuse the existing ExtendedCost rows of the same season/currency:
--   457 honor  : 3877 shield/holdable 1000, 3878 wand 1250, 3879 one-hand
--                1750, 3882 two-hand/ranged 3500
--   470/490    : 3884 (125000 conquest), 3885 (175000), 3888 (350000) and
--                3173 (340000, used by the 470 staves/bows/guns)
--   483/491    : 3884 neck/wrist/finger/cloak, 3885 shoulder/waist/feet/hands/
--                trinket, 3886 head/chest/legs/robe
-- The 470 "second copy" ids (91xxx) are the gold-priced catch-up copies, so
-- they go on the same gold vendors (69981/69982) as the other 470 copies.
--
-- Idempotent (INSERT IGNORE on the npc_vendor primary key).
-- Undo: delete the npc_vendor rows inserted here (the items had none before).
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Season 12 Dreadful weapons (ilvl 457) - honor quartermasters.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65164, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3878
        WHEN i.`InventoryType` IN (14, 23) THEN 3877
        WHEN i.`InventoryType` IN (15, 17, 26) THEN 3882
        ELSE 3879
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 457 AND i.`class` IN (2, 4) AND i.`name` LIKE 'Dreadful Gladiator%';

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65166, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3878
        WHEN i.`InventoryType` IN (14, 23) THEN 3877
        WHEN i.`InventoryType` IN (15, 17, 26) THEN 3882
        ELSE 3879
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 457 AND i.`class` IN (2, 4) AND i.`name` LIKE 'Dreadful Gladiator%';

-- ---------------------------------------------------------------------------
-- 2. Malevolent 470 weapons that had no vendor row (conquest copies).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65165, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3884
        WHEN i.`subclass` = 18 THEN 3173
        ELSE 3885
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 470 AND i.`class` = 2 AND i.`entry` < 90000
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65167, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3884
        WHEN i.`subclass` = 18 THEN 3173
        ELSE 3885
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 470 AND i.`class` = 2 AND i.`entry` < 90000
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

-- ---------------------------------------------------------------------------
-- 3. Same six 470 weapon types, gold-priced copies (91xxx ids).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 69981, 0, i.`entry`, 0, 0, 0, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 470 AND i.`class` = 2 AND i.`entry` >= 90000
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 69982, 0, i.`entry`, 0, 0, 0, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 470 AND i.`class` = 2 AND i.`entry` >= 90000
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

-- ---------------------------------------------------------------------------
-- 4. Malevolent 490 weapons missing from the conquest exchange vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65514, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3884
        WHEN i.`subclass` = 18 THEN 3888
        ELSE 3885
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 490 AND i.`class` = 2
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65515, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`subclass` = 19 THEN 3884
        WHEN i.`subclass` = 18 THEN 3888
        ELSE 3885
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 490 AND i.`class` = 2
  AND i.`name` IN ('Malevolent Gladiator''s Fleshslicer', 'Malevolent Gladiator''s Slasher',
                   'Malevolent Gladiator''s Shiv', 'Malevolent Gladiator''s Heavy Crossbow',
                   'Malevolent Gladiator''s Baton of Light', 'Malevolent Gladiator''s Touch of Defeat');

-- ---------------------------------------------------------------------------
-- 5. Malevolent 491 elite cloth/accessory pieces (no vendor at all).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65165, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`InventoryType` = 12 THEN 3885
        WHEN i.`InventoryType` IN (2, 16) THEN 3884
        WHEN i.`InventoryType` IN (3, 6, 8, 10) THEN 3885
        ELSE 3886
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 491 AND i.`name` LIKE 'Malevolent Gladiator%';

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65167, 0, i.`entry`, 0, 0,
    CASE
        WHEN i.`InventoryType` = 12 THEN 3885
        WHEN i.`InventoryType` IN (2, 16) THEN 3884
        WHEN i.`InventoryType` IN (3, 6, 8, 10) THEN 3885
        ELSE 3886
    END, 0
FROM `item_template` i
WHERE i.`ItemLevel` = 491 AND i.`name` LIKE 'Malevolent Gladiator%';

-- ---------------------------------------------------------------------------
-- 6. Generic 522 trinkets (Gladiator's Medallion / Emblem), conquest vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 71617, 0, i.`entry`, 0, 0, 3885, 0
FROM `item_template` i WHERE i.`entry` IN (102480, 102481);

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 71623, 0, i.`entry`, 0, 0, 3885, 0
FROM `item_template` i WHERE i.`entry` IN (102480, 102481);

-- ---------------------------------------------------------------------------
-- 7. Leftover elite ids: 487 rings and 498 spellblades.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65165, 0, i.`entry`, 0, 0,
    CASE WHEN i.`InventoryType` = 11 THEN 3884 ELSE 3885 END, 0
FROM `item_template` i
WHERE (i.`ItemLevel` = 487 AND i.`InventoryType` = 11 AND i.`name` LIKE 'Malevolent Gladiator%')
   OR (i.`ItemLevel` = 498 AND i.`class` = 2 AND i.`name` = 'Malevolent Gladiator''s Spellblade');

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65167, 0, i.`entry`, 0, 0,
    CASE WHEN i.`InventoryType` = 11 THEN 3884 ELSE 3885 END, 0
FROM `item_template` i
WHERE (i.`ItemLevel` = 487 AND i.`InventoryType` = 11 AND i.`name` LIKE 'Malevolent Gladiator%')
   OR (i.`ItemLevel` = 498 AND i.`class` = 2 AND i.`name` = 'Malevolent Gladiator''s Spellblade');

-- ---------------------------------------------------------------------------
-- 8. Pre-5.1 monk ids (Gladiator's Copperskin / Ironskin, ilvl 458). They were
--    renamed to "Dreadful ..." in 5.1 (84543-84552) but the old ids are still
--    in the client, so they are sold with the same honour prices.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65164, 0, i.`entry`, 0, 0,
    CASE WHEN i.`InventoryType` IN (3, 10) THEN 3879 ELSE 3880 END, 0
FROM `item_template` i
WHERE i.`entry` BETWEEN 88171 AND 88180;

INSERT IGNORE INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT 65166, 0, i.`entry`, 0, 0,
    CASE WHEN i.`InventoryType` IN (3, 10) THEN 3879 ELSE 3880 END, 0
FROM `item_template` i
WHERE i.`entry` BETWEEN 88171 AND 88180;
