-- ============================================================================
-- Stage 4 (final) of the Thunderforged / Warforged restoration. The 560 Cursed
-- tokens (99727-99741, 15 in total) are the Warforged versions of the 553 normal
-- tokens and, like the previous stages, had no armour to buy.
--
-- The 115 pieces are recreated as entries 895345-895459, copied from the 553
-- normal piece with stats interpolated 7/13 of the way towards the 566 heroic
-- copy (560 = 553 + 7).
--
-- Vendors are the normal tier vendors that already sell the 553 copies:
-- Ki'agnuu (Alliance) and Clarice Chapmann (Horde). The tokens are added to the
-- normal loot of the five token bosses at 15% (independent loot group), using the
-- existing ExtendedCost rows.
--
-- Idempotent (INSERT IGNORE). Undo: delete item entries
-- 895345-895459, their npc_vendor rows and the loot rows added here.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. The 115 Warforged/Thunderforged armour pieces.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO item_template
    (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `Flags3`, `Unk430_1`, `Unk430_2`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_unk1_1`, `stat_unk2_1`, `stat_type2`, `stat_value2`, `stat_unk1_2`, `stat_unk2_2`, `stat_type3`, `stat_value3`, `stat_unk1_3`, `stat_unk2_3`, `stat_type4`, `stat_value4`, `stat_unk1_4`, `stat_unk2_4`, `stat_type5`, `stat_value5`, `stat_unk1_5`, `stat_unk2_5`, `stat_type6`, `stat_value6`, `stat_unk1_6`, `stat_unk2_6`, `stat_type7`, `stat_value7`, `stat_unk1_7`, `stat_unk2_7`, `stat_type8`, `stat_value8`, `stat_unk1_8`, `stat_unk2_8`, `stat_type9`, `stat_value9`, `stat_unk1_9`, `stat_unk2_9`, `stat_type10`, `stat_value10`, `stat_unk1_10`, `stat_unk2_10`, `ScalingStatDistribution`, `ScalingStatValue`, `DamageType`, `delay`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `StatScalingFactor`, `CurrencySubstitutionId`, `CurrencySubstitutionCount`, `RequiredDisenchantSkill`, `flagsCustom`, `VerifiedBuild`)
SELECT
    m.newid, b.class, b.subclass, b.SoundOverrideSubclass, b.name,
    b.displayid, b.Quality, b.Flags, b.FlagsExtra, b.Flags3,
    b.Unk430_1, b.Unk430_2, b.BuyCount, ROUND(b.BuyPrice + (CAST(h.BuyPrice AS SIGNED) - CAST(b.BuyPrice AS SIGNED)) * 7 / 13), ROUND(b.SellPrice + (CAST(h.SellPrice AS SIGNED) - CAST(b.SellPrice AS SIGNED)) * 7 / 13),
    b.InventoryType, b.AllowableClass, b.AllowableRace, 560, b.RequiredLevel,
    b.RequiredSkill, b.RequiredSkillRank, b.requiredspell, b.requiredhonorrank, b.RequiredCityRank,
    b.RequiredReputationFaction, b.RequiredReputationRank, b.maxcount, b.stackable, b.ContainerSlots,
    b.stat_type1, ROUND(b.stat_value1 + (h.stat_value1 - b.stat_value1) * 7 / 13), b.stat_unk1_1, b.stat_unk2_1, b.stat_type2,
    ROUND(b.stat_value2 + (h.stat_value2 - b.stat_value2) * 7 / 13), b.stat_unk1_2, b.stat_unk2_2, b.stat_type3, ROUND(b.stat_value3 + (h.stat_value3 - b.stat_value3) * 7 / 13),
    b.stat_unk1_3, b.stat_unk2_3, b.stat_type4, ROUND(b.stat_value4 + (h.stat_value4 - b.stat_value4) * 7 / 13), b.stat_unk1_4,
    b.stat_unk2_4, b.stat_type5, ROUND(b.stat_value5 + (h.stat_value5 - b.stat_value5) * 7 / 13), b.stat_unk1_5, b.stat_unk2_5,
    b.stat_type6, ROUND(b.stat_value6 + (h.stat_value6 - b.stat_value6) * 7 / 13), b.stat_unk1_6, b.stat_unk2_6, b.stat_type7,
    ROUND(b.stat_value7 + (h.stat_value7 - b.stat_value7) * 7 / 13), b.stat_unk1_7, b.stat_unk2_7, b.stat_type8, ROUND(b.stat_value8 + (h.stat_value8 - b.stat_value8) * 7 / 13),
    b.stat_unk1_8, b.stat_unk2_8, b.stat_type9, ROUND(b.stat_value9 + (h.stat_value9 - b.stat_value9) * 7 / 13), b.stat_unk1_9,
    b.stat_unk2_9, b.stat_type10, ROUND(b.stat_value10 + (h.stat_value10 - b.stat_value10) * 7 / 13), b.stat_unk1_10, b.stat_unk2_10,
    b.ScalingStatDistribution, b.ScalingStatValue, b.DamageType, b.delay, b.RangedModRange,
    b.spellid_1, b.spelltrigger_1, b.spellcharges_1, b.spellcooldown_1, b.spellcategory_1,
    b.spellcategorycooldown_1, b.spellid_2, b.spelltrigger_2, b.spellcharges_2, b.spellcooldown_2,
    b.spellcategory_2, b.spellcategorycooldown_2, b.spellid_3, b.spelltrigger_3, b.spellcharges_3,
    b.spellcooldown_3, b.spellcategory_3, b.spellcategorycooldown_3, b.spellid_4, b.spelltrigger_4,
    b.spellcharges_4, b.spellcooldown_4, b.spellcategory_4, b.spellcategorycooldown_4, b.spellid_5,
    b.spelltrigger_5, b.spellcharges_5, b.spellcooldown_5, b.spellcategory_5, b.spellcategorycooldown_5,
    b.bonding, b.description, b.PageText, b.LanguageID, b.PageMaterial,
    b.startquest, b.lockid, b.Material, b.sheath, b.RandomProperty,
    b.RandomSuffix, b.itemset, b.MaxDurability, b.area, b.Map,
    b.BagFamily, b.TotemCategory, b.socketColor_1, b.socketContent_1, b.socketColor_2,
    b.socketContent_2, b.socketColor_3, b.socketContent_3, b.socketBonus, b.GemProperties,
    b.ArmorDamageModifier, b.duration, b.ItemLimitCategory, b.HolidayId, b.StatScalingFactor,
    b.CurrencySubstitutionId, b.CurrencySubstitutionCount, b.RequiredDisenchantSkill, b.flagsCustom, b.VerifiedBuild
FROM (
    SELECT 895345 AS newid, 99092 AS base
    UNION ALL SELECT 895346, 99093
    UNION ALL SELECT 895347, 99094
    UNION ALL SELECT 895348, 99095
    UNION ALL SELECT 895349, 99096
    UNION ALL SELECT 895350, 99097
    UNION ALL SELECT 895351, 99098
    UNION ALL SELECT 895352, 99099
    UNION ALL SELECT 895353, 99100
    UNION ALL SELECT 895354, 99101
    UNION ALL SELECT 895355, 99102
    UNION ALL SELECT 895356, 99103
    UNION ALL SELECT 895357, 99104
    UNION ALL SELECT 895358, 99105
    UNION ALL SELECT 895359, 99106
    UNION ALL SELECT 895360, 99107
    UNION ALL SELECT 895361, 99108
    UNION ALL SELECT 895362, 99109
    UNION ALL SELECT 895363, 99110
    UNION ALL SELECT 895364, 99111
    UNION ALL SELECT 895365, 99112
    UNION ALL SELECT 895366, 99113
    UNION ALL SELECT 895367, 99114
    UNION ALL SELECT 895368, 99115
    UNION ALL SELECT 895369, 99116
    UNION ALL SELECT 895370, 99117
    UNION ALL SELECT 895371, 99118
    UNION ALL SELECT 895372, 99119
    UNION ALL SELECT 895373, 99120
    UNION ALL SELECT 895374, 99121
    UNION ALL SELECT 895375, 99122
    UNION ALL SELECT 895376, 99123
    UNION ALL SELECT 895377, 99124
    UNION ALL SELECT 895378, 99125
    UNION ALL SELECT 895379, 99126
    UNION ALL SELECT 895380, 99127
    UNION ALL SELECT 895381, 99128
    UNION ALL SELECT 895382, 99129
    UNION ALL SELECT 895383, 99130
    UNION ALL SELECT 895384, 99131
    UNION ALL SELECT 895385, 99132
    UNION ALL SELECT 895386, 99133
    UNION ALL SELECT 895387, 99134
    UNION ALL SELECT 895388, 99135
    UNION ALL SELECT 895389, 99136
    UNION ALL SELECT 895390, 99137
    UNION ALL SELECT 895391, 99138
    UNION ALL SELECT 895392, 99139
    UNION ALL SELECT 895393, 99140
    UNION ALL SELECT 895394, 99141
    UNION ALL SELECT 895395, 99142
    UNION ALL SELECT 895396, 99143
    UNION ALL SELECT 895397, 99144
    UNION ALL SELECT 895398, 99145
    UNION ALL SELECT 895399, 99146
    UNION ALL SELECT 895400, 99147
    UNION ALL SELECT 895401, 99148
    UNION ALL SELECT 895402, 99149
    UNION ALL SELECT 895403, 99150
    UNION ALL SELECT 895404, 99151
    UNION ALL SELECT 895405, 99152
    UNION ALL SELECT 895406, 99153
    UNION ALL SELECT 895407, 99154
    UNION ALL SELECT 895408, 99155
    UNION ALL SELECT 895409, 99156
    UNION ALL SELECT 895410, 99157
    UNION ALL SELECT 895411, 99158
    UNION ALL SELECT 895412, 99159
    UNION ALL SELECT 895413, 99160
    UNION ALL SELECT 895414, 99161
    UNION ALL SELECT 895415, 99162
    UNION ALL SELECT 895416, 99163
    UNION ALL SELECT 895417, 99164
    UNION ALL SELECT 895418, 99165
    UNION ALL SELECT 895419, 99166
    UNION ALL SELECT 895420, 99167
    UNION ALL SELECT 895421, 99168
    UNION ALL SELECT 895422, 99169
    UNION ALL SELECT 895423, 99170
    UNION ALL SELECT 895424, 99171
    UNION ALL SELECT 895425, 99172
    UNION ALL SELECT 895426, 99173
    UNION ALL SELECT 895427, 99174
    UNION ALL SELECT 895428, 99175
    UNION ALL SELECT 895429, 99176
    UNION ALL SELECT 895430, 99177
    UNION ALL SELECT 895431, 99178
    UNION ALL SELECT 895432, 99179
    UNION ALL SELECT 895433, 99180
    UNION ALL SELECT 895434, 99181
    UNION ALL SELECT 895435, 99182
    UNION ALL SELECT 895436, 99183
    UNION ALL SELECT 895437, 99184
    UNION ALL SELECT 895438, 99185
    UNION ALL SELECT 895439, 99186
    UNION ALL SELECT 895440, 99187
    UNION ALL SELECT 895441, 99188
    UNION ALL SELECT 895442, 99189
    UNION ALL SELECT 895443, 99190
    UNION ALL SELECT 895444, 99191
    UNION ALL SELECT 895445, 99192
    UNION ALL SELECT 895446, 99193
    UNION ALL SELECT 895447, 99194
    UNION ALL SELECT 895448, 99195
    UNION ALL SELECT 895449, 99196
    UNION ALL SELECT 895450, 99197
    UNION ALL SELECT 895451, 99198
    UNION ALL SELECT 895452, 99199
    UNION ALL SELECT 895453, 99200
    UNION ALL SELECT 895454, 99201
    UNION ALL SELECT 895455, 99202
    UNION ALL SELECT 895456, 99203
    UNION ALL SELECT 895457, 99204
    UNION ALL SELECT 895458, 99205
    UNION ALL SELECT 895459, 99206
) m
JOIN item_template b ON b.entry = m.base
JOIN item_template h ON h.name = b.name AND h.ItemLevel = 566;

-- ---------------------------------------------------------------------------
-- 2. Token exchange at the matching tier vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO npc_vendor (entry, slot, item, maxcount, incrtime, ExtendedCost, type) VALUES
(74012, 0, 895345, 0, 0, 4798, 1),
(74021, 0, 895345, 0, 0, 4798, 1),
(74012, 0, 895346, 0, 0, 4801, 1),
(74021, 0, 895346, 0, 0, 4801, 1),
(74012, 0, 895347, 0, 0, 4804, 1),
(74021, 0, 895347, 0, 0, 4804, 1),
(74012, 0, 895348, 0, 0, 4797, 1),
(74021, 0, 895348, 0, 0, 4797, 1),
(74012, 0, 895349, 0, 0, 4806, 1),
(74021, 0, 895349, 0, 0, 4806, 1),
(74012, 0, 895350, 0, 0, 4800, 1),
(74021, 0, 895350, 0, 0, 4800, 1),
(74012, 0, 895351, 0, 0, 4803, 1),
(74021, 0, 895351, 0, 0, 4803, 1),
(74012, 0, 895352, 0, 0, 4804, 1),
(74021, 0, 895352, 0, 0, 4804, 1),
(74012, 0, 895353, 0, 0, 4797, 1),
(74021, 0, 895353, 0, 0, 4797, 1),
(74012, 0, 895354, 0, 0, 4794, 1),
(74021, 0, 895354, 0, 0, 4794, 1),
(74012, 0, 895355, 0, 0, 4798, 1),
(74021, 0, 895355, 0, 0, 4798, 1),
(74012, 0, 895356, 0, 0, 4801, 1),
(74021, 0, 895356, 0, 0, 4801, 1),
(74012, 0, 895357, 0, 0, 4804, 1),
(74021, 0, 895357, 0, 0, 4804, 1),
(74012, 0, 895358, 0, 0, 4797, 1),
(74021, 0, 895358, 0, 0, 4797, 1),
(74012, 0, 895359, 0, 0, 4794, 1),
(74021, 0, 895359, 0, 0, 4794, 1),
(74012, 0, 895360, 0, 0, 4794, 1),
(74021, 0, 895360, 0, 0, 4794, 1),
(74012, 0, 895361, 0, 0, 4798, 1),
(74021, 0, 895361, 0, 0, 4798, 1),
(74012, 0, 895362, 0, 0, 4801, 1),
(74021, 0, 895362, 0, 0, 4801, 1),
(74012, 0, 895363, 0, 0, 4793, 1),
(74021, 0, 895363, 0, 0, 4793, 1),
(74012, 0, 895364, 0, 0, 4796, 1),
(74021, 0, 895364, 0, 0, 4796, 1),
(74012, 0, 895365, 0, 0, 4792, 1),
(74021, 0, 895365, 0, 0, 4792, 1),
(74012, 0, 895366, 0, 0, 4805, 1),
(74021, 0, 895366, 0, 0, 4805, 1),
(74012, 0, 895367, 0, 0, 4799, 1),
(74021, 0, 895367, 0, 0, 4799, 1),
(74012, 0, 895368, 0, 0, 4802, 1),
(74021, 0, 895368, 0, 0, 4802, 1),
(74012, 0, 895369, 0, 0, 4795, 1),
(74021, 0, 895369, 0, 0, 4795, 1),
(74012, 0, 895370, 0, 0, 4800, 1),
(74021, 0, 895370, 0, 0, 4800, 1),
(74012, 0, 895371, 0, 0, 4803, 1),
(74021, 0, 895371, 0, 0, 4803, 1),
(74012, 0, 895372, 0, 0, 4793, 1),
(74021, 0, 895372, 0, 0, 4793, 1),
(74012, 0, 895373, 0, 0, 4796, 1),
(74021, 0, 895373, 0, 0, 4796, 1),
(74012, 0, 895374, 0, 0, 4806, 1),
(74021, 0, 895374, 0, 0, 4806, 1),
(74012, 0, 895375, 0, 0, 4800, 1),
(74021, 0, 895375, 0, 0, 4800, 1),
(74012, 0, 895376, 0, 0, 4803, 1),
(74021, 0, 895376, 0, 0, 4803, 1),
(74012, 0, 895377, 0, 0, 4803, 1),
(74021, 0, 895377, 0, 0, 4803, 1),
(74012, 0, 895378, 0, 0, 4796, 1),
(74021, 0, 895378, 0, 0, 4796, 1),
(74012, 0, 895379, 0, 0, 4793, 1),
(74021, 0, 895379, 0, 0, 4793, 1),
(74012, 0, 895380, 0, 0, 4806, 1),
(74021, 0, 895380, 0, 0, 4806, 1),
(74012, 0, 895381, 0, 0, 4800, 1),
(74021, 0, 895381, 0, 0, 4800, 1),
(74012, 0, 895382, 0, 0, 4803, 1),
(74021, 0, 895382, 0, 0, 4803, 1),
(74012, 0, 895383, 0, 0, 4796, 1),
(74021, 0, 895383, 0, 0, 4796, 1),
(74012, 0, 895384, 0, 0, 4806, 1),
(74021, 0, 895384, 0, 0, 4806, 1),
(74012, 0, 895385, 0, 0, 4796, 1),
(74021, 0, 895385, 0, 0, 4796, 1),
(74012, 0, 895386, 0, 0, 4793, 1),
(74021, 0, 895386, 0, 0, 4793, 1),
(74012, 0, 895387, 0, 0, 4806, 1),
(74021, 0, 895387, 0, 0, 4806, 1),
(74012, 0, 895388, 0, 0, 4800, 1),
(74021, 0, 895388, 0, 0, 4800, 1),
(74012, 0, 895389, 0, 0, 4793, 1),
(74021, 0, 895389, 0, 0, 4793, 1),
(74012, 0, 895390, 0, 0, 4806, 1),
(74021, 0, 895390, 0, 0, 4806, 1),
(74012, 0, 895391, 0, 0, 4800, 1),
(74021, 0, 895391, 0, 0, 4800, 1),
(74012, 0, 895392, 0, 0, 4803, 1),
(74021, 0, 895392, 0, 0, 4803, 1),
(74012, 0, 895393, 0, 0, 4794, 1),
(74021, 0, 895393, 0, 0, 4794, 1),
(74012, 0, 895394, 0, 0, 4798, 1),
(74021, 0, 895394, 0, 0, 4798, 1),
(74012, 0, 895395, 0, 0, 4801, 1),
(74021, 0, 895395, 0, 0, 4801, 1),
(74012, 0, 895396, 0, 0, 4804, 1),
(74021, 0, 895396, 0, 0, 4804, 1),
(74012, 0, 895397, 0, 0, 4797, 1),
(74021, 0, 895397, 0, 0, 4797, 1),
(74012, 0, 895398, 0, 0, 4804, 1),
(74021, 0, 895398, 0, 0, 4804, 1),
(74012, 0, 895399, 0, 0, 4797, 1),
(74021, 0, 895399, 0, 0, 4797, 1),
(74012, 0, 895400, 0, 0, 4798, 1),
(74021, 0, 895400, 0, 0, 4798, 1),
(74012, 0, 895401, 0, 0, 4801, 1),
(74021, 0, 895401, 0, 0, 4801, 1),
(74012, 0, 895402, 0, 0, 4804, 1),
(74021, 0, 895402, 0, 0, 4804, 1),
(74012, 0, 895403, 0, 0, 4794, 1),
(74021, 0, 895403, 0, 0, 4794, 1),
(74012, 0, 895404, 0, 0, 4797, 1),
(74021, 0, 895404, 0, 0, 4797, 1),
(74012, 0, 895405, 0, 0, 4792, 1),
(74021, 0, 895405, 0, 0, 4792, 1),
(74012, 0, 895406, 0, 0, 4795, 1),
(74021, 0, 895406, 0, 0, 4795, 1),
(74012, 0, 895407, 0, 0, 4794, 1),
(74021, 0, 895407, 0, 0, 4794, 1),
(74012, 0, 895408, 0, 0, 4798, 1),
(74021, 0, 895408, 0, 0, 4798, 1),
(74012, 0, 895409, 0, 0, 4801, 1),
(74021, 0, 895409, 0, 0, 4801, 1),
(74012, 0, 895410, 0, 0, 4801, 1),
(74021, 0, 895410, 0, 0, 4801, 1),
(74012, 0, 895411, 0, 0, 4804, 1),
(74021, 0, 895411, 0, 0, 4804, 1),
(74012, 0, 895412, 0, 0, 4797, 1),
(74021, 0, 895412, 0, 0, 4797, 1),
(74012, 0, 895413, 0, 0, 4805, 1),
(74021, 0, 895413, 0, 0, 4805, 1),
(74012, 0, 895414, 0, 0, 4799, 1),
(74021, 0, 895414, 0, 0, 4799, 1),
(74012, 0, 895415, 0, 0, 4802, 1),
(74021, 0, 895415, 0, 0, 4802, 1),
(74012, 0, 895416, 0, 0, 4805, 1),
(74021, 0, 895416, 0, 0, 4805, 1),
(74012, 0, 895417, 0, 0, 4799, 1),
(74021, 0, 895417, 0, 0, 4799, 1),
(74012, 0, 895418, 0, 0, 4802, 1),
(74021, 0, 895418, 0, 0, 4802, 1),
(74012, 0, 895419, 0, 0, 4795, 1),
(74021, 0, 895419, 0, 0, 4795, 1),
(74012, 0, 895420, 0, 0, 4794, 1),
(74021, 0, 895420, 0, 0, 4794, 1),
(74012, 0, 895421, 0, 0, 4798, 1),
(74021, 0, 895421, 0, 0, 4798, 1),
(74012, 0, 895422, 0, 0, 4795, 1),
(74021, 0, 895422, 0, 0, 4795, 1),
(74012, 0, 895423, 0, 0, 4792, 1),
(74021, 0, 895423, 0, 0, 4792, 1),
(74012, 0, 895424, 0, 0, 4802, 1),
(74021, 0, 895424, 0, 0, 4802, 1),
(74012, 0, 895425, 0, 0, 4792, 1),
(74021, 0, 895425, 0, 0, 4792, 1),
(74012, 0, 895426, 0, 0, 4795, 1),
(74021, 0, 895426, 0, 0, 4795, 1),
(74012, 0, 895427, 0, 0, 4805, 1),
(74021, 0, 895427, 0, 0, 4805, 1),
(74012, 0, 895428, 0, 0, 4799, 1),
(74021, 0, 895428, 0, 0, 4799, 1),
(74012, 0, 895429, 0, 0, 4802, 1),
(74021, 0, 895429, 0, 0, 4802, 1),
(74012, 0, 895430, 0, 0, 4792, 1),
(74021, 0, 895430, 0, 0, 4792, 1),
(74012, 0, 895431, 0, 0, 4799, 1),
(74021, 0, 895431, 0, 0, 4799, 1),
(74012, 0, 895432, 0, 0, 4795, 1),
(74021, 0, 895432, 0, 0, 4795, 1),
(74012, 0, 895433, 0, 0, 4792, 1),
(74021, 0, 895433, 0, 0, 4792, 1),
(74012, 0, 895434, 0, 0, 4805, 1),
(74021, 0, 895434, 0, 0, 4805, 1),
(74012, 0, 895435, 0, 0, 4799, 1),
(74021, 0, 895435, 0, 0, 4799, 1),
(74012, 0, 895436, 0, 0, 4802, 1),
(74021, 0, 895436, 0, 0, 4802, 1),
(74012, 0, 895437, 0, 0, 4795, 1),
(74021, 0, 895437, 0, 0, 4795, 1),
(74012, 0, 895438, 0, 0, 4805, 1),
(74021, 0, 895438, 0, 0, 4805, 1),
(74012, 0, 895439, 0, 0, 4802, 1),
(74021, 0, 895439, 0, 0, 4802, 1),
(74012, 0, 895440, 0, 0, 4795, 1),
(74021, 0, 895440, 0, 0, 4795, 1),
(74012, 0, 895441, 0, 0, 4792, 1),
(74021, 0, 895441, 0, 0, 4792, 1),
(74012, 0, 895442, 0, 0, 4805, 1),
(74021, 0, 895442, 0, 0, 4805, 1),
(74012, 0, 895443, 0, 0, 4799, 1),
(74021, 0, 895443, 0, 0, 4799, 1),
(74012, 0, 895444, 0, 0, 4802, 1),
(74021, 0, 895444, 0, 0, 4802, 1),
(74012, 0, 895445, 0, 0, 4792, 1),
(74021, 0, 895445, 0, 0, 4792, 1),
(74012, 0, 895446, 0, 0, 4805, 1),
(74021, 0, 895446, 0, 0, 4805, 1),
(74012, 0, 895447, 0, 0, 4799, 1),
(74021, 0, 895447, 0, 0, 4799, 1),
(74012, 0, 895448, 0, 0, 4804, 1),
(74021, 0, 895448, 0, 0, 4804, 1),
(74012, 0, 895449, 0, 0, 4797, 1),
(74021, 0, 895449, 0, 0, 4797, 1),
(74012, 0, 895450, 0, 0, 4794, 1),
(74021, 0, 895450, 0, 0, 4794, 1),
(74012, 0, 895451, 0, 0, 4798, 1),
(74021, 0, 895451, 0, 0, 4798, 1),
(74012, 0, 895452, 0, 0, 4804, 1),
(74021, 0, 895452, 0, 0, 4804, 1),
(74012, 0, 895453, 0, 0, 4797, 1),
(74021, 0, 895453, 0, 0, 4797, 1),
(74012, 0, 895454, 0, 0, 4794, 1),
(74021, 0, 895454, 0, 0, 4794, 1),
(74012, 0, 895455, 0, 0, 4798, 1),
(74021, 0, 895455, 0, 0, 4798, 1),
(74012, 0, 895456, 0, 0, 4801, 1),
(74021, 0, 895456, 0, 0, 4801, 1),
(74012, 0, 895457, 0, 0, 4793, 1),
(74021, 0, 895457, 0, 0, 4793, 1),
(74012, 0, 895458, 0, 0, 4796, 1),
(74021, 0, 895458, 0, 0, 4796, 1),
(74012, 0, 895459, 0, 0, 4801, 1),
(74021, 0, 895459, 0, 0, 4801, 1);

-- ---------------------------------------------------------------------------
-- 3. Token drop sources (same bosses as the base tokens).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO reference_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(900011, 99727, 33, '', 1, 1, 1),
(900011, 99728, 33, '', 1, 1, 1),
(900011, 99729, 34, '', 1, 1, 1),
(900012, 99740, 33, '', 1, 1, 1),
(900012, 99741, 33, '', 1, 1, 1),
(900012, 99733, 34, '', 1, 1, 1),
(900013, 99737, 33, '', 1, 1, 1),
(900013, 99738, 33, '', 1, 1, 1),
(900013, 99739, 34, '', 1, 1, 1),
(900014, 99730, 33, '', 1, 1, 1),
(900014, 99731, 33, '', 1, 1, 1),
(900014, 99732, 34, '', 1, 1, 1),
(900015, 99734, 33, '', 1, 1, 1),
(900015, 99735, 33, '', 1, 1, 1),
(900015, 99736, 34, '', 1, 1, 1);

INSERT IGNORE INTO creature_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(71734, 900011, 15, 'RAID_10MAN_NORMAL', 2, -900011, 1),
(71734, 900011, 15, 'RAID_25MAN_NORMAL', 2, -900011, 3),
(71515, 900012, 15, 'RAID_10MAN_NORMAL', 2, -900012, 1),
(71515, 900012, 15, 'RAID_25MAN_NORMAL', 2, -900012, 3),
(71161, 900013, 15, 'RAID_10MAN_NORMAL', 2, -900013, 1),
(71161, 900013, 15, 'RAID_25MAN_NORMAL', 2, -900013, 3),
(71504, 900014, 15, 'RAID_10MAN_NORMAL', 2, -900014, 1),
(71504, 900014, 15, 'RAID_25MAN_NORMAL', 2, -900014, 3),
(71529, 900015, 15, 'RAID_10MAN_NORMAL', 2, -900015, 1),
(71529, 900015, 15, 'RAID_25MAN_NORMAL', 2, -900015, 3);

