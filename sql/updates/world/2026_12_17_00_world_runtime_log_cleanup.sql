-- Runtime log cleanup (SQL-only; no core rebuild needed).
--
-- 1. Startup error:
--    "Table 'creature_loot_template' entry 71734 isn't creature entry and not referenced from
--     loot, and then useless."
--
--    LootMgr::LoadLootTemplates_Creature() matches every creature_loot_template.entry against
--    creature_template.lootid. 2026_12_13_00_world_tier_pandaria_loot_fix.sql added Sha of Pride
--    (71734) loot rows, but creature_template 71734 still has lootid = 0, so no creature points
--    at that loot table and the loader reports the rows as unused.
--
--    Fix: point Sha of Pride at its own loot table (lootid = entry). If the creature template
--    does not exist on this database at all, drop the orphan loot rows instead.
--
-- Idempotent: safe to apply more than once.

UPDATE `creature_template` SET `lootid` = 71734
WHERE `entry` = 71734 AND (`lootid` IS NULL OR `lootid` <> 71734);

DELETE FROM `creature_loot_template`
WHERE `entry` = 71734
  AND NOT EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 71734);

-- Undo (only if 71734 existed with lootid = 0 before this script):
-- UPDATE `creature_template` SET `lootid` = 0 WHERE `entry` = 71734;
