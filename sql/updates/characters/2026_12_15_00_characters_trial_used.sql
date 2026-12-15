-- emo_teleporter: permanent one-time free trial usage per character.
-- mask bits: 1 = Trial Flasks, 2 = Trial Raid Buffs, 4 = Trial XP Boost.
-- Idempotent: safe to run multiple times.

CREATE TABLE IF NOT EXISTS `character_trial_used` (
  `guid` int unsigned NOT NULL DEFAULT '0' COMMENT 'characters.guid',
  `mask` tinyint unsigned NOT NULL DEFAULT '0' COMMENT 'bitmask of used one-time trials',
  PRIMARY KEY (`guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='One-time teleporter trial usage per character';
