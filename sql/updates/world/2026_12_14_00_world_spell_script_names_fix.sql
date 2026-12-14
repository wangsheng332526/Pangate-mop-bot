-- ============================================================================
-- Clears the "did not match dbc effect data" spell-script validation errors for
-- the scripts that were bound to spell ids they cannot run on. Checked against
-- the 5.4.8 SpellEffect.dbc:
--
--   spell_mage_polymorph: 12979-12984 are not Polymorph transform spells
--     (12980 effect 0 is SPELL_EFFECT_SPAWN, 12981/12982 apply melee/ranged
--     attack-power-versus auras); only 118 has the SPELL_AURA_TRANSFORM
--     effect that the glyph handler listens to.
--   spell_warr_strikes_of_opportunity: 76858 is the damage spell
--     (normalized weapon damage + weapon percent damage); the SPELL_AURA_DUMMY
--     proc aura lives on 76838.
--   spell_mage_ring_of_frost: 113724 is the summon spell; the
--     SPELL_AURA_PERIODIC_TRIGGER_SPELL (23) aura is on the triggered spell
--     136511.
--
-- The matching C++ hook fixes (Rake effect 1, Freeze MOD_ROOT, Holy Radiance
-- effect 1 / TARGET_UNIT_DEST_AREA_ALLY) are in the same commit.
--
-- Idempotent (DELETE only).
-- ============================================================================

DELETE FROM `spell_script_names`
WHERE `ScriptName` = 'spell_mage_polymorph'
  AND `spell_id` IN (12979, 12980, 12981, 12982, 12983, 12984);

DELETE FROM `spell_script_names`
WHERE `ScriptName` = 'spell_warr_strikes_of_opportunity'
  AND `spell_id` = 76858;

DELETE FROM `spell_script_names`
WHERE `ScriptName` = 'spell_mage_ring_of_frost'
  AND `spell_id` = 113724;
