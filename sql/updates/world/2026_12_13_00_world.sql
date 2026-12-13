--
-- Sweeping Strikes: spell 23892 does not exist in the 5.4.8 client and only
-- produced "Scriptname `spell_warr_sweeping_strikes` spell (Id: 23892) does not
-- exist" in DBErrors.log. The script belongs to 12328 only.

DELETE FROM `spell_script_names` WHERE `spell_id` = 23892;
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (12328, 'spell_warr_sweeping_strikes');
