-- ============================================================================
-- Tier / PvP vendor and currency guard (follow-up to 2026_12_13_00/_02/_07).
--
-- Three defensive fixes, all driven by the live world DB so they only touch
-- rows that are actually broken:
--
--   1. T14 25-man loot. The 10-man raid rows for the T14 tokens exist for every
--      boss, but some 25-man rows never made it into the DB (same gap that left
--      Lei Shi shoulders 10-man only). Every 10-man token row that has no
--      25-man twin on the same boss/group is mirrored, and reference rows keep
--      the 3-token count used by the other 25-man token groups.
--
--   2. No free vendor. The 470 catch-up copies (91xxx ids) are sold for gold
--      (ExtendedCost 0), so the price comes from item_template. If a copy has
--      BuyPrice = 0 and no currency cost it can be bought for nothing: those
--      rows get the 5.000g catch-up price.
--
--   3. No missing vendor. Every epic "Gladiator" item that nobody sells is
--      added to the vendor(s) that already sell a sibling of the same ilvl,
--      inventory type and subclass, reusing that sibling's ExtendedCost (so the
--      currency is always the matching season's Honor/Conquest).
--
-- Idempotent: INSERT IGNORE everywhere and UPDATEs are filtered on the broken
-- state, so re-running is a no-op. Undo:
--   - 25-man mirror: delete creature_loot_template rows whose lootmode is
--     RAID_25MAN_* and whose item is a T14 token (89238-89290);
--   - price guard: the 91xxx gold copies keep BuyPrice 500000 / SellPrice 125000;
--   - vendor filler: delete the npc_vendor rows of the items it added (the ones
--     that had no row before).
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. T14 tokens: mirror 10-man loot rows to the 25-man difficulties.
--    T14 token ids live in 89238-89290 (normal/hard, 10/25 share the ids).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `creature_loot_template`
    (`entry`, `item`, `ChanceOrQuestChance`, `lootmode`, `groupid`, `mincountOrRef`, `maxcount`)
SELECT c.`entry`, c.`item`, c.`ChanceOrQuestChance`,
    CASE c.`lootmode`
        WHEN 'RAID_10MAN_NORMAL' THEN 'RAID_25MAN_NORMAL'
        ELSE 'RAID_25MAN_HEROIC'
    END,
    c.`groupid`, c.`mincountOrRef`,
    CASE WHEN c.`mincountOrRef` < 0 AND c.`maxcount` < 3 THEN 3 ELSE c.`maxcount` END
FROM `creature_loot_template` c
WHERE c.`lootmode` IN ('RAID_10MAN_NORMAL', 'RAID_10MAN_HEROIC')
  AND c.`item` BETWEEN 89238 AND 89290
  AND NOT EXISTS
  (
      SELECT 1 FROM `creature_loot_template` x
      WHERE x.`entry` = c.`entry`
        AND x.`item` = c.`item`
        AND x.`groupid` = c.`groupid`
        AND x.`lootmode` = CASE c.`lootmode`
                WHEN 'RAID_10MAN_NORMAL' THEN 'RAID_25MAN_NORMAL'
                ELSE 'RAID_25MAN_HEROIC'
            END
  );

-- ---------------------------------------------------------------------------
-- 2. No free vendor: a sold epic that relies on the gold price must cost
--    something. Only rows with BuyPrice = 0 and SellPrice = 0 are touched.
-- ---------------------------------------------------------------------------
UPDATE `item_template`
SET `BuyPrice` = 500000, `SellPrice` = 125000
WHERE `BuyPrice` = 0
  AND `SellPrice` = 0
  AND `Quality` >= 3
  AND
  (
      `name` LIKE '%Gladiator%'
      OR `name` LIKE '%Cursed%'
      OR `name` LIKE '%Crackling%'
      OR (`entry` BETWEEN 895000 AND 895459)
  )
  AND EXISTS
  (
      SELECT 1 FROM `npc_vendor` v
      WHERE v.`item` = `item_template`.`entry` AND v.`ExtendedCost` = 0
  );

-- ---------------------------------------------------------------------------
-- 3. No missing vendor: epic PvP gear that nobody sells goes to the vendors
--    that already sell a sibling (same ilvl / inventory type / subclass),
--    with that sibling's currency cost.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO `npc_vendor`
    (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`)
SELECT d.`vend`, 0, d.`item`, 0, 0, d.`cost`, d.`type`
FROM
(
    SELECT i.`entry` AS `item`, v.`entry` AS `vend`,
           MAX(v.`ExtendedCost`) AS `cost`, MAX(v.`type`) AS `type`
    FROM `item_template` i
    JOIN `item_template` t
        ON t.`ItemLevel` = i.`ItemLevel`
       AND t.`InventoryType` = i.`InventoryType`
       AND t.`subclass` = i.`subclass`
       AND t.`entry` <> i.`entry`
       AND t.`name` LIKE '%Gladiator%'
       AND SUBSTRING_INDEX(t.`name`, ' ', 1) = SUBSTRING_INDEX(i.`name`, ' ', 1)
    JOIN `npc_vendor` v
        ON v.`item` = t.`entry`
       AND v.`ExtendedCost` > 0
    WHERE i.`name` LIKE '%Gladiator%'
      AND i.`Quality` >= 3
      AND NOT EXISTS (SELECT 1 FROM `npc_vendor` x WHERE x.`item` = i.`entry`)
    GROUP BY i.`entry`, v.`entry`
) d;
