-- Death Knight: Icebound Fortitude (48792) is fully implemented by SPELL 48792 itself
-- (aura 77 stun immunity + aura 87 -20% damage taken for 12 sec in Spell.dbc).
-- The old spell_dk_icebound_fortitude script cast a non-existing spell (152656),
-- triggered 38563 (Throw) and suppressed EFFECT_0, so remove its script binding.
DELETE FROM `spell_script_names` WHERE `spell_id` = 48792 AND `ScriptName` = 'spell_dk_icebound_fortitude';
