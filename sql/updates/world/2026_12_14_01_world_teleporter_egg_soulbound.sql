-- ============================================================================
-- Teleporter Turtle Egg (900010) is the only way to open the teleporter menu,
-- so it must not be lost:
--   * soulbound now (bonding 1), so it cannot be traded or mailed;
--   * emo_teleporter_item_guard (emo_teleporter.cpp) rebinds it on login and
--     hands out a fresh copy if the old one was destroyed (a bank copy counts
--     as owned, so it is not duplicated).
-- Description also updated to the current price (1/2 gold per destination).
--
-- Idempotent.
-- ============================================================================

UPDATE `item_template`
SET `bonding` = 1,
    `description` = 'Soulbound. Summons a Teleporter Turtle. Click it to travel to any location for 1/2 gold.'
WHERE `entry` = 900010;

-- Force the client to re-request Item.db2 / Item-sparse.db2 for the new text.
DELETE FROM `hotfix_data` WHERE `entry` = 900010 AND `type` IN (1344507586, 2442913102);
INSERT INTO `hotfix_data` (`entry`, `type`, `hotfixDate`) VALUES
(900010, 1344507586, '2026-12-14 00:00:00'),
(900010, 2442913102, '2026-12-14 00:00:00');
