-- ============================================================================
-- Tier 15 - Thunderforged (ilvl 528). Stage 1 of the Thunderforged / Warforged
-- restoration. See docs/tier_gear_sources.md.
--
-- Problem: the 528/541 Thunderforged tier tokens (Crackling *, 96194-96329 and
-- 96938-97035) exist in the client and in item_template, but the armour pieces
-- they are exchanged for were never imported: item_template only carries the
-- 502 (LFR, itemset 1151-1173), 522 (normal) and 535 (heroic) copies, so the
-- 15 Thunderforged tokens per ilvl had orphan itemextendedcost rows and no
-- vendor could sell anything with them.
--
-- This file recreates the 528 armour pieces as 115 new item entries
-- (895000-895114), copied from the 522 normal piece with ItemLevel 528 and all
-- stat values interpolated between the 522 and 535 copies of the same piece
-- (528 is 6 of the 13 item levels between the two, so stats scale 6/13 of the
-- way). Display model, set id, sockets, class/race restriction and bonding are
-- inherited unchanged, so the pieces still complete the T15 set bonuses.
--
-- Then it wires the exchange (Ao Pye / Teng of the Flying Daggers, cost = the
-- matching 528 token, reusing the existing orphan ExtendedCost ids) and gives
-- the five Thunderforged token groups a drop source on the same bosses that
-- drop the normal tokens (15% chance, independent loot group).
--
-- Idempotent: INSERT IGNORE everywhere. Undo: DELETE the 115 item entries
-- 895000-895114, their npc_vendor rows, and reference groups 900001-900005
-- with the creature_loot_template rows that use them.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. The 115 Thunderforged (528) armour pieces.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO item_template
    (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `Flags3`, `Unk430_1`, `Unk430_2`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_unk1_1`, `stat_unk2_1`, `stat_type2`, `stat_value2`, `stat_unk1_2`, `stat_unk2_2`, `stat_type3`, `stat_value3`, `stat_unk1_3`, `stat_unk2_3`, `stat_type4`, `stat_value4`, `stat_unk1_4`, `stat_unk2_4`, `stat_type5`, `stat_value5`, `stat_unk1_5`, `stat_unk2_5`, `stat_type6`, `stat_value6`, `stat_unk1_6`, `stat_unk2_6`, `stat_type7`, `stat_value7`, `stat_unk1_7`, `stat_unk2_7`, `stat_type8`, `stat_value8`, `stat_unk1_8`, `stat_unk2_8`, `stat_type9`, `stat_value9`, `stat_unk1_9`, `stat_unk2_9`, `stat_type10`, `stat_value10`, `stat_unk1_10`, `stat_unk2_10`, `ScalingStatDistribution`, `ScalingStatValue`, `DamageType`, `delay`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `StatScalingFactor`, `CurrencySubstitutionId`, `CurrencySubstitutionCount`, `RequiredDisenchantSkill`, `flagsCustom`, `VerifiedBuild`)
SELECT
    m.newid, b.class, b.subclass, b.SoundOverrideSubclass, b.name,
    b.displayid, b.Quality, b.Flags, b.FlagsExtra, b.Flags3,
    b.Unk430_1, b.Unk430_2, b.BuyCount, ROUND(b.BuyPrice + (h.BuyPrice - b.BuyPrice) * 6 / 13), ROUND(b.SellPrice + (h.SellPrice - b.SellPrice) * 6 / 13),
    b.InventoryType, b.AllowableClass, b.AllowableRace, 528, b.RequiredLevel,
    b.RequiredSkill, b.RequiredSkillRank, b.requiredspell, b.requiredhonorrank, b.RequiredCityRank,
    b.RequiredReputationFaction, b.RequiredReputationRank, b.maxcount, b.stackable, b.ContainerSlots,
    b.stat_type1, ROUND(b.stat_value1 + (h.stat_value1 - b.stat_value1) * 6 / 13), b.stat_unk1_1, b.stat_unk2_1, b.stat_type2,
    ROUND(b.stat_value2 + (h.stat_value2 - b.stat_value2) * 6 / 13), b.stat_unk1_2, b.stat_unk2_2, b.stat_type3, ROUND(b.stat_value3 + (h.stat_value3 - b.stat_value3) * 6 / 13),
    b.stat_unk1_3, b.stat_unk2_3, b.stat_type4, ROUND(b.stat_value4 + (h.stat_value4 - b.stat_value4) * 6 / 13), b.stat_unk1_4,
    b.stat_unk2_4, b.stat_type5, ROUND(b.stat_value5 + (h.stat_value5 - b.stat_value5) * 6 / 13), b.stat_unk1_5, b.stat_unk2_5,
    b.stat_type6, ROUND(b.stat_value6 + (h.stat_value6 - b.stat_value6) * 6 / 13), b.stat_unk1_6, b.stat_unk2_6, b.stat_type7,
    ROUND(b.stat_value7 + (h.stat_value7 - b.stat_value7) * 6 / 13), b.stat_unk1_7, b.stat_unk2_7, b.stat_type8, ROUND(b.stat_value8 + (h.stat_value8 - b.stat_value8) * 6 / 13),
    b.stat_unk1_8, b.stat_unk2_8, b.stat_type9, ROUND(b.stat_value9 + (h.stat_value9 - b.stat_value9) * 6 / 13), b.stat_unk1_9,
    b.stat_unk2_9, b.stat_type10, ROUND(b.stat_value10 + (h.stat_value10 - b.stat_value10) * 6 / 13), b.stat_unk1_10, b.stat_unk2_10,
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
    SELECT 895000 AS newid, 95225 AS base
    UNION ALL SELECT 895001, 95226
    UNION ALL SELECT 895002, 95227
    UNION ALL SELECT 895003, 95228
    UNION ALL SELECT 895004, 95229
    UNION ALL SELECT 895005, 95230
    UNION ALL SELECT 895006, 95231
    UNION ALL SELECT 895007, 95232
    UNION ALL SELECT 895008, 95233
    UNION ALL SELECT 895009, 95234
    UNION ALL SELECT 895010, 95235
    UNION ALL SELECT 895011, 95236
    UNION ALL SELECT 895012, 95237
    UNION ALL SELECT 895013, 95238
    UNION ALL SELECT 895014, 95239
    UNION ALL SELECT 895015, 95240
    UNION ALL SELECT 895016, 95241
    UNION ALL SELECT 895017, 95242
    UNION ALL SELECT 895018, 95243
    UNION ALL SELECT 895019, 95244
    UNION ALL SELECT 895020, 95245
    UNION ALL SELECT 895021, 95246
    UNION ALL SELECT 895022, 95247
    UNION ALL SELECT 895023, 95248
    UNION ALL SELECT 895024, 95249
    UNION ALL SELECT 895025, 95250
    UNION ALL SELECT 895026, 95251
    UNION ALL SELECT 895027, 95252
    UNION ALL SELECT 895028, 95253
    UNION ALL SELECT 895029, 95254
    UNION ALL SELECT 895030, 95255
    UNION ALL SELECT 895031, 95256
    UNION ALL SELECT 895032, 95257
    UNION ALL SELECT 895033, 95258
    UNION ALL SELECT 895034, 95259
    UNION ALL SELECT 895035, 95260
    UNION ALL SELECT 895036, 95261
    UNION ALL SELECT 895037, 95262
    UNION ALL SELECT 895038, 95263
    UNION ALL SELECT 895039, 95264
    UNION ALL SELECT 895040, 95265
    UNION ALL SELECT 895041, 95266
    UNION ALL SELECT 895042, 95267
    UNION ALL SELECT 895043, 95268
    UNION ALL SELECT 895044, 95269
    UNION ALL SELECT 895045, 95270
    UNION ALL SELECT 895046, 95271
    UNION ALL SELECT 895047, 95272
    UNION ALL SELECT 895048, 95273
    UNION ALL SELECT 895049, 95274
    UNION ALL SELECT 895050, 95275
    UNION ALL SELECT 895051, 95276
    UNION ALL SELECT 895052, 95277
    UNION ALL SELECT 895053, 95278
    UNION ALL SELECT 895054, 95279
    UNION ALL SELECT 895055, 95280
    UNION ALL SELECT 895056, 95281
    UNION ALL SELECT 895057, 95282
    UNION ALL SELECT 895058, 95283
    UNION ALL SELECT 895059, 95284
    UNION ALL SELECT 895060, 95285
    UNION ALL SELECT 895061, 95286
    UNION ALL SELECT 895062, 95287
    UNION ALL SELECT 895063, 95288
    UNION ALL SELECT 895064, 95289
    UNION ALL SELECT 895065, 95290
    UNION ALL SELECT 895066, 95291
    UNION ALL SELECT 895067, 95292
    UNION ALL SELECT 895068, 95293
    UNION ALL SELECT 895069, 95294
    UNION ALL SELECT 895070, 95295
    UNION ALL SELECT 895071, 95296
    UNION ALL SELECT 895072, 95297
    UNION ALL SELECT 895073, 95298
    UNION ALL SELECT 895074, 95299
    UNION ALL SELECT 895075, 95300
    UNION ALL SELECT 895076, 95301
    UNION ALL SELECT 895077, 95302
    UNION ALL SELECT 895078, 95303
    UNION ALL SELECT 895079, 95304
    UNION ALL SELECT 895080, 95305
    UNION ALL SELECT 895081, 95306
    UNION ALL SELECT 895082, 95307
    UNION ALL SELECT 895083, 95308
    UNION ALL SELECT 895084, 95309
    UNION ALL SELECT 895085, 95310
    UNION ALL SELECT 895086, 95311
    UNION ALL SELECT 895087, 95312
    UNION ALL SELECT 895088, 95313
    UNION ALL SELECT 895089, 95314
    UNION ALL SELECT 895090, 95315
    UNION ALL SELECT 895091, 95316
    UNION ALL SELECT 895092, 95317
    UNION ALL SELECT 895093, 95318
    UNION ALL SELECT 895094, 95319
    UNION ALL SELECT 895095, 95320
    UNION ALL SELECT 895096, 95321
    UNION ALL SELECT 895097, 95322
    UNION ALL SELECT 895098, 95323
    UNION ALL SELECT 895099, 95324
    UNION ALL SELECT 895100, 95325
    UNION ALL SELECT 895101, 95326
    UNION ALL SELECT 895102, 95327
    UNION ALL SELECT 895103, 95328
    UNION ALL SELECT 895104, 95329
    UNION ALL SELECT 895105, 95330
    UNION ALL SELECT 895106, 95331
    UNION ALL SELECT 895107, 95332
    UNION ALL SELECT 895108, 95333
    UNION ALL SELECT 895109, 95334
    UNION ALL SELECT 895110, 95335
    UNION ALL SELECT 895111, 95336
    UNION ALL SELECT 895112, 95337
    UNION ALL SELECT 895113, 95338
    UNION ALL SELECT 895114, 95339
) m
JOIN item_template b ON b.entry = m.base
JOIN item_template h ON h.name = b.name AND h.ItemLevel = 535;

-- ---------------------------------------------------------------------------
-- 2. Token exchange: Ao Pye (Alliance) / Teng of the Flying Daggers (Horde).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO npc_vendor (entry, slot, item, maxcount, incrtime, ExtendedCost, type) VALUES
(70346, 0, 895000, 0, 0, 4606, 1),
(70535, 0, 895000, 0, 0, 4606, 1),
(70346, 0, 895001, 0, 0, 4585, 1),
(70535, 0, 895001, 0, 0, 4585, 1),
(70346, 0, 895002, 0, 0, 4581, 1),
(70535, 0, 895002, 0, 0, 4581, 1),
(70346, 0, 895003, 0, 0, 4583, 1),
(70535, 0, 895003, 0, 0, 4583, 1),
(70346, 0, 895004, 0, 0, 4579, 1),
(70535, 0, 895004, 0, 0, 4579, 1),
(70346, 0, 895005, 0, 0, 4606, 1),
(70535, 0, 895005, 0, 0, 4606, 1),
(70346, 0, 895006, 0, 0, 4585, 1),
(70535, 0, 895006, 0, 0, 4585, 1),
(70346, 0, 895007, 0, 0, 4581, 1),
(70535, 0, 895007, 0, 0, 4581, 1),
(70346, 0, 895008, 0, 0, 4583, 1),
(70535, 0, 895008, 0, 0, 4583, 1),
(70346, 0, 895009, 0, 0, 4579, 1),
(70535, 0, 895009, 0, 0, 4579, 1),
(70346, 0, 895010, 0, 0, 4606, 1),
(70535, 0, 895010, 0, 0, 4606, 1),
(70346, 0, 895011, 0, 0, 4585, 1),
(70535, 0, 895011, 0, 0, 4585, 1),
(70346, 0, 895012, 0, 0, 4581, 1),
(70535, 0, 895012, 0, 0, 4581, 1),
(70346, 0, 895013, 0, 0, 4583, 1),
(70535, 0, 895013, 0, 0, 4583, 1),
(70346, 0, 895014, 0, 0, 4579, 1),
(70535, 0, 895014, 0, 0, 4579, 1),
(70346, 0, 895015, 0, 0, 4585, 1),
(70535, 0, 895015, 0, 0, 4585, 1),
(70346, 0, 895016, 0, 0, 4581, 1),
(70535, 0, 895016, 0, 0, 4581, 1),
(70346, 0, 895017, 0, 0, 4583, 1),
(70535, 0, 895017, 0, 0, 4583, 1),
(70346, 0, 895018, 0, 0, 4606, 1),
(70535, 0, 895018, 0, 0, 4606, 1),
(70346, 0, 895019, 0, 0, 4579, 1),
(70535, 0, 895019, 0, 0, 4579, 1),
(70346, 0, 895020, 0, 0, 4585, 1),
(70535, 0, 895020, 0, 0, 4585, 1),
(70346, 0, 895021, 0, 0, 4581, 1),
(70535, 0, 895021, 0, 0, 4581, 1),
(70346, 0, 895022, 0, 0, 4583, 1),
(70535, 0, 895022, 0, 0, 4583, 1),
(70346, 0, 895023, 0, 0, 4606, 1),
(70535, 0, 895023, 0, 0, 4606, 1),
(70346, 0, 895024, 0, 0, 4579, 1),
(70535, 0, 895024, 0, 0, 4579, 1),
(70346, 0, 895025, 0, 0, 4606, 1),
(70535, 0, 895025, 0, 0, 4606, 1),
(70346, 0, 895026, 0, 0, 4585, 1),
(70535, 0, 895026, 0, 0, 4585, 1),
(70346, 0, 895027, 0, 0, 4581, 1),
(70535, 0, 895027, 0, 0, 4581, 1),
(70346, 0, 895028, 0, 0, 4583, 1),
(70535, 0, 895028, 0, 0, 4583, 1),
(70346, 0, 895029, 0, 0, 4579, 1),
(70535, 0, 895029, 0, 0, 4579, 1),
(70346, 0, 895030, 0, 0, 4633, 1),
(70535, 0, 895030, 0, 0, 4633, 1),
(70346, 0, 895031, 0, 0, 4637, 1),
(70535, 0, 895031, 0, 0, 4637, 1),
(70346, 0, 895032, 0, 0, 4641, 1),
(70535, 0, 895032, 0, 0, 4641, 1),
(70346, 0, 895033, 0, 0, 4639, 1),
(70535, 0, 895033, 0, 0, 4639, 1),
(70346, 0, 895034, 0, 0, 4643, 1),
(70535, 0, 895034, 0, 0, 4643, 1),
(70346, 0, 895035, 0, 0, 4585, 1),
(70535, 0, 895035, 0, 0, 4585, 1),
(70346, 0, 895036, 0, 0, 4581, 1),
(70535, 0, 895036, 0, 0, 4581, 1),
(70346, 0, 895037, 0, 0, 4583, 1),
(70535, 0, 895037, 0, 0, 4583, 1),
(70346, 0, 895038, 0, 0, 4606, 1),
(70535, 0, 895038, 0, 0, 4606, 1),
(70346, 0, 895039, 0, 0, 4579, 1),
(70535, 0, 895039, 0, 0, 4579, 1),
(70346, 0, 895040, 0, 0, 4633, 1),
(70535, 0, 895040, 0, 0, 4633, 1),
(70346, 0, 895041, 0, 0, 4637, 1),
(70535, 0, 895041, 0, 0, 4637, 1),
(70346, 0, 895042, 0, 0, 4641, 1),
(70535, 0, 895042, 0, 0, 4641, 1),
(70346, 0, 895043, 0, 0, 4639, 1),
(70535, 0, 895043, 0, 0, 4639, 1),
(70346, 0, 895044, 0, 0, 4643, 1),
(70535, 0, 895044, 0, 0, 4643, 1),
(70346, 0, 895045, 0, 0, 4637, 1),
(70535, 0, 895045, 0, 0, 4637, 1),
(70346, 0, 895046, 0, 0, 4641, 1),
(70535, 0, 895046, 0, 0, 4641, 1),
(70346, 0, 895047, 0, 0, 4639, 1),
(70535, 0, 895047, 0, 0, 4639, 1),
(70346, 0, 895048, 0, 0, 4633, 1),
(70535, 0, 895048, 0, 0, 4633, 1),
(70346, 0, 895049, 0, 0, 4643, 1),
(70535, 0, 895049, 0, 0, 4643, 1),
(70346, 0, 895050, 0, 0, 4633, 1),
(70535, 0, 895050, 0, 0, 4633, 1),
(70346, 0, 895051, 0, 0, 4637, 1),
(70535, 0, 895051, 0, 0, 4637, 1),
(70346, 0, 895052, 0, 0, 4641, 1),
(70535, 0, 895052, 0, 0, 4641, 1),
(70346, 0, 895053, 0, 0, 4639, 1),
(70535, 0, 895053, 0, 0, 4639, 1),
(70346, 0, 895054, 0, 0, 4643, 1),
(70535, 0, 895054, 0, 0, 4643, 1),
(70346, 0, 895055, 0, 0, 4658, 1),
(70535, 0, 895055, 0, 0, 4658, 1),
(70346, 0, 895056, 0, 0, 4662, 1),
(70535, 0, 895056, 0, 0, 4662, 1),
(70346, 0, 895057, 0, 0, 4666, 1),
(70535, 0, 895057, 0, 0, 4666, 1),
(70346, 0, 895058, 0, 0, 4664, 1),
(70535, 0, 895058, 0, 0, 4664, 1),
(70346, 0, 895059, 0, 0, 4668, 1),
(70535, 0, 895059, 0, 0, 4668, 1),
(70346, 0, 895060, 0, 0, 4658, 1),
(70535, 0, 895060, 0, 0, 4658, 1),
(70346, 0, 895061, 0, 0, 4662, 1),
(70535, 0, 895061, 0, 0, 4662, 1),
(70346, 0, 895062, 0, 0, 4666, 1),
(70535, 0, 895062, 0, 0, 4666, 1),
(70346, 0, 895063, 0, 0, 4664, 1),
(70535, 0, 895063, 0, 0, 4664, 1),
(70346, 0, 895064, 0, 0, 4668, 1),
(70535, 0, 895064, 0, 0, 4668, 1),
(70346, 0, 895065, 0, 0, 4658, 1),
(70535, 0, 895065, 0, 0, 4658, 1),
(70346, 0, 895066, 0, 0, 4662, 1),
(70535, 0, 895066, 0, 0, 4662, 1),
(70346, 0, 895067, 0, 0, 4666, 1),
(70535, 0, 895067, 0, 0, 4666, 1),
(70346, 0, 895068, 0, 0, 4664, 1),
(70535, 0, 895068, 0, 0, 4664, 1),
(70346, 0, 895069, 0, 0, 4668, 1),
(70535, 0, 895069, 0, 0, 4668, 1),
(70346, 0, 895070, 0, 0, 4662, 1),
(70535, 0, 895070, 0, 0, 4662, 1),
(70346, 0, 895071, 0, 0, 4666, 1),
(70535, 0, 895071, 0, 0, 4666, 1),
(70346, 0, 895072, 0, 0, 4664, 1),
(70535, 0, 895072, 0, 0, 4664, 1),
(70346, 0, 895073, 0, 0, 4658, 1),
(70535, 0, 895073, 0, 0, 4658, 1),
(70346, 0, 895074, 0, 0, 4668, 1),
(70535, 0, 895074, 0, 0, 4668, 1),
(70346, 0, 895075, 0, 0, 4662, 1),
(70535, 0, 895075, 0, 0, 4662, 1),
(70346, 0, 895076, 0, 0, 4666, 1),
(70535, 0, 895076, 0, 0, 4666, 1),
(70346, 0, 895077, 0, 0, 4664, 1),
(70535, 0, 895077, 0, 0, 4664, 1),
(70346, 0, 895078, 0, 0, 4658, 1),
(70535, 0, 895078, 0, 0, 4658, 1),
(70346, 0, 895079, 0, 0, 4668, 1),
(70535, 0, 895079, 0, 0, 4668, 1),
(70346, 0, 895080, 0, 0, 4606, 1),
(70535, 0, 895080, 0, 0, 4606, 1),
(70346, 0, 895081, 0, 0, 4585, 1),
(70535, 0, 895081, 0, 0, 4585, 1),
(70346, 0, 895082, 0, 0, 4581, 1),
(70535, 0, 895082, 0, 0, 4581, 1),
(70346, 0, 895083, 0, 0, 4583, 1),
(70535, 0, 895083, 0, 0, 4583, 1),
(70346, 0, 895084, 0, 0, 4579, 1),
(70535, 0, 895084, 0, 0, 4579, 1),
(70346, 0, 895085, 0, 0, 4633, 1),
(70535, 0, 895085, 0, 0, 4633, 1),
(70346, 0, 895086, 0, 0, 4637, 1),
(70535, 0, 895086, 0, 0, 4637, 1),
(70346, 0, 895087, 0, 0, 4641, 1),
(70535, 0, 895087, 0, 0, 4641, 1),
(70346, 0, 895088, 0, 0, 4639, 1),
(70535, 0, 895088, 0, 0, 4639, 1),
(70346, 0, 895089, 0, 0, 4643, 1),
(70535, 0, 895089, 0, 0, 4643, 1),
(70346, 0, 895090, 0, 0, 4633, 1),
(70535, 0, 895090, 0, 0, 4633, 1),
(70346, 0, 895091, 0, 0, 4637, 1),
(70535, 0, 895091, 0, 0, 4637, 1),
(70346, 0, 895092, 0, 0, 4641, 1),
(70535, 0, 895092, 0, 0, 4641, 1),
(70346, 0, 895093, 0, 0, 4639, 1),
(70535, 0, 895093, 0, 0, 4639, 1),
(70346, 0, 895094, 0, 0, 4643, 1),
(70535, 0, 895094, 0, 0, 4643, 1),
(70346, 0, 895095, 0, 0, 4633, 1),
(70535, 0, 895095, 0, 0, 4633, 1),
(70346, 0, 895096, 0, 0, 4637, 1),
(70535, 0, 895096, 0, 0, 4637, 1),
(70346, 0, 895097, 0, 0, 4641, 1),
(70535, 0, 895097, 0, 0, 4641, 1),
(70346, 0, 895098, 0, 0, 4639, 1),
(70535, 0, 895098, 0, 0, 4639, 1),
(70346, 0, 895099, 0, 0, 4643, 1),
(70535, 0, 895099, 0, 0, 4643, 1),
(70346, 0, 895100, 0, 0, 4662, 1),
(70535, 0, 895100, 0, 0, 4662, 1),
(70346, 0, 895101, 0, 0, 4666, 1),
(70535, 0, 895101, 0, 0, 4666, 1),
(70346, 0, 895102, 0, 0, 4664, 1),
(70535, 0, 895102, 0, 0, 4664, 1),
(70346, 0, 895103, 0, 0, 4658, 1),
(70535, 0, 895103, 0, 0, 4658, 1),
(70346, 0, 895104, 0, 0, 4668, 1),
(70535, 0, 895104, 0, 0, 4668, 1),
(70346, 0, 895105, 0, 0, 4641, 1),
(70535, 0, 895105, 0, 0, 4641, 1),
(70346, 0, 895106, 0, 0, 4633, 1),
(70535, 0, 895106, 0, 0, 4633, 1),
(70346, 0, 895107, 0, 0, 4637, 1),
(70535, 0, 895107, 0, 0, 4637, 1),
(70346, 0, 895108, 0, 0, 4639, 1),
(70535, 0, 895108, 0, 0, 4639, 1),
(70346, 0, 895109, 0, 0, 4643, 1),
(70535, 0, 895109, 0, 0, 4643, 1),
(70346, 0, 895110, 0, 0, 4633, 1),
(70535, 0, 895110, 0, 0, 4633, 1),
(70346, 0, 895111, 0, 0, 4637, 1),
(70535, 0, 895111, 0, 0, 4637, 1),
(70346, 0, 895112, 0, 0, 4641, 1),
(70535, 0, 895112, 0, 0, 4641, 1),
(70346, 0, 895113, 0, 0, 4639, 1),
(70535, 0, 895113, 0, 0, 4639, 1),
(70346, 0, 895114, 0, 0, 4643, 1),
(70535, 0, 895114, 0, 0, 4643, 1);

-- ---------------------------------------------------------------------------
-- 3. Thunderforged token drop sources (same bosses as the normal tokens).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO reference_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(900001, 96194, 33, '', 1, 1, 1),
(900001, 96195, 33, '', 1, 1, 1),
(900001, 96196, 34, '', 1, 1, 1),
(900002, 96227, 33, '', 1, 1, 1),
(900002, 96228, 33, '', 1, 1, 1),
(900002, 96229, 34, '', 1, 1, 1),
(900003, 96251, 33, '', 1, 1, 1),
(900003, 96252, 33, '', 1, 1, 1),
(900003, 96253, 34, '', 1, 1, 1),
(900004, 96259, 33, '', 1, 1, 1),
(900004, 96260, 33, '', 1, 1, 1),
(900004, 96261, 34, '', 1, 1, 1),
(900005, 96327, 33, '', 1, 1, 1),
(900005, 96328, 33, '', 1, 1, 1),
(900005, 96329, 34, '', 1, 1, 1);

INSERT IGNORE INTO creature_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(69427, 900001, 15, 'RAID_10MAN_NORMAL', 2, -900001, 1),
(69427, 900001, 15, 'RAID_25MAN_NORMAL', 2, -900001, 3),
(69132, 900002, 15, 'RAID_10MAN_NORMAL', 2, -900002, 1),
(69132, 900002, 15, 'RAID_25MAN_NORMAL', 2, -900002, 3),
(68904, 900003, 15, 'RAID_10MAN_NORMAL', 2, -900003, 1),
(68904, 900003, 15, 'RAID_25MAN_NORMAL', 2, -900003, 3),
(69712, 900004, 15, 'RAID_10MAN_NORMAL', 2, -900004, 1),
(69712, 900004, 15, 'RAID_25MAN_NORMAL', 2, -900004, 3),
(68078, 900005, 15, 'RAID_10MAN_NORMAL', 2, -900005, 1),
(68078, 900005, 15, 'RAID_25MAN_NORMAL', 2, -900005, 3);

