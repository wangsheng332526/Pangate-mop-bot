-- Mount Hyjal (Malorne) phasing and polymorph script rows that the VPS
-- DBErrors.log reports at every start.
--
-- 1. A spawn may not have both `phaseId` and `phaseGroup` set: ObjectMgr zeroes
--    `phaseGroup` and logs "have creature/gameobject ... with both phaseid and
--    phasegroup set". 2026_12_03_07_world.sql assigned group 609 to the invasion
--    spawns but assumed their phase id was already 0, so the group was dropped
--    again for every row that still carries phase 194. The spawns belong in
--    every invasion stage (group 609), so the phase id has to go.
-- 2. `spell_mage_polymorph` was bound to polymorph ranks that do not exist in
--    the 5.4.8 client (12979, 12983, 12984) and only produced
--    "Scriptname `spell_mage_polymorph` spell (Id: ...) does not exist".

UPDATE `creature` SET `phaseId` = 0 WHERE `phaseGroup` = 609 AND `phaseId` <> 0;
UPDATE `gameobject` SET `phaseId` = 0 WHERE `guid` IN (180060,180219) AND `phaseId` <> 0;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (12979,12983,12984) AND `ScriptName` = 'spell_mage_polymorph';
