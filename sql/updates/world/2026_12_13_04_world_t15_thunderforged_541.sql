-- ============================================================================
-- Stage 2 of the Thunderforged / Warforged restoration. The 541 Thunderforged
-- tokens (Shoulders/Helm/Leggings/Gauntlets/Chest of the Crackling *, 96938-97073)
-- are the heroic-flavoured tokens: they are the +6 item level versions of the
-- 535 heroic tier tokens. As with the 528 stage, the armour copies were never
-- imported, so the tokens exchanged for nothing.
--
-- The 115 heroic pieces are recreated as entries 895115-895229, copied from the
-- 535 piece with every stat value extrapolated 6/13 of the way towards the 522
-- copy (541 is six item levels above 535, the 522/535 pair being 13 apart), so
-- the result is 535 + (535 - 522) * 6/13. Display model, set id, sockets and
-- restrictions are inherited, so the set bonuses keep working.
--
-- Vendor exchange uses the existing 15 orphan ExtendedCost rows (4578-4669) on
-- Ao Pye / Teng of the Flying Daggers; the tokens themselves are added to the
-- heroic loot of the five token bosses at 15% (independent loot group).
--
-- Idempotent (INSERT IGNORE). Undo: delete item entries
-- 895115-895229, their npc_vendor rows and the loot rows added here.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. The 115 Warforged/Thunderforged armour pieces.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO item_template
    (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `Flags3`, `Unk430_1`, `Unk430_2`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_unk1_1`, `stat_unk2_1`, `stat_type2`, `stat_value2`, `stat_unk1_2`, `stat_unk2_2`, `stat_type3`, `stat_value3`, `stat_unk1_3`, `stat_unk2_3`, `stat_type4`, `stat_value4`, `stat_unk1_4`, `stat_unk2_4`, `stat_type5`, `stat_value5`, `stat_unk1_5`, `stat_unk2_5`, `stat_type6`, `stat_value6`, `stat_unk1_6`, `stat_unk2_6`, `stat_type7`, `stat_value7`, `stat_unk1_7`, `stat_unk2_7`, `stat_type8`, `stat_value8`, `stat_unk1_8`, `stat_unk2_8`, `stat_type9`, `stat_value9`, `stat_unk1_9`, `stat_unk2_9`, `stat_type10`, `stat_value10`, `stat_unk1_10`, `stat_unk2_10`, `ScalingStatDistribution`, `ScalingStatValue`, `DamageType`, `delay`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `StatScalingFactor`, `CurrencySubstitutionId`, `CurrencySubstitutionCount`, `RequiredDisenchantSkill`, `flagsCustom`, `VerifiedBuild`)
SELECT
    m.newid, b.class, b.subclass, b.SoundOverrideSubclass, b.name,
    b.displayid, b.Quality, b.Flags, b.FlagsExtra, b.Flags3,
    b.Unk430_1, b.Unk430_2, b.BuyCount, ROUND(b.BuyPrice + (CAST(h.BuyPrice AS SIGNED) - CAST(b.BuyPrice AS SIGNED)) * 6 / 13), ROUND(b.SellPrice + (CAST(h.SellPrice AS SIGNED) - CAST(b.SellPrice AS SIGNED)) * 6 / 13),
    b.InventoryType, b.AllowableClass, b.AllowableRace, 541, b.RequiredLevel,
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
    SELECT 895115 AS newid, 96569 AS base
    UNION ALL SELECT 895116, 96570
    UNION ALL SELECT 895117, 96571
    UNION ALL SELECT 895118, 96572
    UNION ALL SELECT 895119, 96573
    UNION ALL SELECT 895120, 96574
    UNION ALL SELECT 895121, 96575
    UNION ALL SELECT 895122, 96576
    UNION ALL SELECT 895123, 96577
    UNION ALL SELECT 895124, 96578
    UNION ALL SELECT 895125, 96579
    UNION ALL SELECT 895126, 96580
    UNION ALL SELECT 895127, 96581
    UNION ALL SELECT 895128, 96582
    UNION ALL SELECT 895129, 96583
    UNION ALL SELECT 895130, 96584
    UNION ALL SELECT 895131, 96585
    UNION ALL SELECT 895132, 96586
    UNION ALL SELECT 895133, 96587
    UNION ALL SELECT 895134, 96588
    UNION ALL SELECT 895135, 96589
    UNION ALL SELECT 895136, 96590
    UNION ALL SELECT 895137, 96591
    UNION ALL SELECT 895138, 96592
    UNION ALL SELECT 895139, 96593
    UNION ALL SELECT 895140, 96594
    UNION ALL SELECT 895141, 96595
    UNION ALL SELECT 895142, 96596
    UNION ALL SELECT 895143, 96597
    UNION ALL SELECT 895144, 96598
    UNION ALL SELECT 895145, 96626
    UNION ALL SELECT 895146, 96627
    UNION ALL SELECT 895147, 96628
    UNION ALL SELECT 895148, 96629
    UNION ALL SELECT 895149, 96630
    UNION ALL SELECT 895150, 96634
    UNION ALL SELECT 895151, 96635
    UNION ALL SELECT 895152, 96636
    UNION ALL SELECT 895153, 96637
    UNION ALL SELECT 895154, 96638
    UNION ALL SELECT 895155, 96639
    UNION ALL SELECT 895156, 96640
    UNION ALL SELECT 895157, 96641
    UNION ALL SELECT 895158, 96642
    UNION ALL SELECT 895159, 96643
    UNION ALL SELECT 895160, 96644
    UNION ALL SELECT 895161, 96645
    UNION ALL SELECT 895162, 96646
    UNION ALL SELECT 895163, 96647
    UNION ALL SELECT 895164, 96648
    UNION ALL SELECT 895165, 96649
    UNION ALL SELECT 895166, 96650
    UNION ALL SELECT 895167, 96651
    UNION ALL SELECT 895168, 96652
    UNION ALL SELECT 895169, 96653
    UNION ALL SELECT 895170, 96654
    UNION ALL SELECT 895171, 96655
    UNION ALL SELECT 895172, 96656
    UNION ALL SELECT 895173, 96657
    UNION ALL SELECT 895174, 96658
    UNION ALL SELECT 895175, 96659
    UNION ALL SELECT 895176, 96660
    UNION ALL SELECT 895177, 96661
    UNION ALL SELECT 895178, 96662
    UNION ALL SELECT 895179, 96663
    UNION ALL SELECT 895180, 96664
    UNION ALL SELECT 895181, 96665
    UNION ALL SELECT 895182, 96666
    UNION ALL SELECT 895183, 96667
    UNION ALL SELECT 895184, 96668
    UNION ALL SELECT 895185, 96669
    UNION ALL SELECT 895186, 96670
    UNION ALL SELECT 895187, 96671
    UNION ALL SELECT 895188, 96672
    UNION ALL SELECT 895189, 96673
    UNION ALL SELECT 895190, 96674
    UNION ALL SELECT 895191, 96675
    UNION ALL SELECT 895192, 96676
    UNION ALL SELECT 895193, 96677
    UNION ALL SELECT 895194, 96678
    UNION ALL SELECT 895195, 96679
    UNION ALL SELECT 895196, 96680
    UNION ALL SELECT 895197, 96681
    UNION ALL SELECT 895198, 96682
    UNION ALL SELECT 895199, 96683
    UNION ALL SELECT 895200, 96684
    UNION ALL SELECT 895201, 96685
    UNION ALL SELECT 895202, 96686
    UNION ALL SELECT 895203, 96687
    UNION ALL SELECT 895204, 96688
    UNION ALL SELECT 895205, 96689
    UNION ALL SELECT 895206, 96690
    UNION ALL SELECT 895207, 96691
    UNION ALL SELECT 895208, 96692
    UNION ALL SELECT 895209, 96693
    UNION ALL SELECT 895210, 96694
    UNION ALL SELECT 895211, 96695
    UNION ALL SELECT 895212, 96696
    UNION ALL SELECT 895213, 96697
    UNION ALL SELECT 895214, 96698
    UNION ALL SELECT 895215, 96725
    UNION ALL SELECT 895216, 96726
    UNION ALL SELECT 895217, 96727
    UNION ALL SELECT 895218, 96728
    UNION ALL SELECT 895219, 96729
    UNION ALL SELECT 895220, 96730
    UNION ALL SELECT 895221, 96731
    UNION ALL SELECT 895222, 96732
    UNION ALL SELECT 895223, 96733
    UNION ALL SELECT 895224, 96734
    UNION ALL SELECT 895225, 96735
    UNION ALL SELECT 895226, 96736
    UNION ALL SELECT 895227, 96737
    UNION ALL SELECT 895228, 96738
    UNION ALL SELECT 895229, 96739
) m
JOIN item_template b ON b.entry = m.base
JOIN item_template h ON h.name = b.name AND h.ItemLevel = 522;

-- ---------------------------------------------------------------------------
-- 2. Token exchange at the matching tier vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO npc_vendor (entry, slot, item, maxcount, incrtime, ExtendedCost, type) VALUES
(70346, 0, 895115, 0, 0, 4607, 1),
(70535, 0, 895115, 0, 0, 4607, 1),
(70346, 0, 895116, 0, 0, 4584, 1),
(70535, 0, 895116, 0, 0, 4584, 1),
(70346, 0, 895117, 0, 0, 4580, 1),
(70535, 0, 895117, 0, 0, 4580, 1),
(70346, 0, 895118, 0, 0, 4582, 1),
(70535, 0, 895118, 0, 0, 4582, 1),
(70346, 0, 895119, 0, 0, 4578, 1),
(70535, 0, 895119, 0, 0, 4578, 1),
(70346, 0, 895120, 0, 0, 4607, 1),
(70535, 0, 895120, 0, 0, 4607, 1),
(70346, 0, 895121, 0, 0, 4584, 1),
(70535, 0, 895121, 0, 0, 4584, 1),
(70346, 0, 895122, 0, 0, 4580, 1),
(70535, 0, 895122, 0, 0, 4580, 1),
(70346, 0, 895123, 0, 0, 4582, 1),
(70535, 0, 895123, 0, 0, 4582, 1),
(70346, 0, 895124, 0, 0, 4578, 1),
(70535, 0, 895124, 0, 0, 4578, 1),
(70346, 0, 895125, 0, 0, 4607, 1),
(70535, 0, 895125, 0, 0, 4607, 1),
(70346, 0, 895126, 0, 0, 4584, 1),
(70535, 0, 895126, 0, 0, 4584, 1),
(70346, 0, 895127, 0, 0, 4580, 1),
(70535, 0, 895127, 0, 0, 4580, 1),
(70346, 0, 895128, 0, 0, 4582, 1),
(70535, 0, 895128, 0, 0, 4582, 1),
(70346, 0, 895129, 0, 0, 4578, 1),
(70535, 0, 895129, 0, 0, 4578, 1),
(70346, 0, 895130, 0, 0, 4584, 1),
(70535, 0, 895130, 0, 0, 4584, 1),
(70346, 0, 895131, 0, 0, 4580, 1),
(70535, 0, 895131, 0, 0, 4580, 1),
(70346, 0, 895132, 0, 0, 4582, 1),
(70535, 0, 895132, 0, 0, 4582, 1),
(70346, 0, 895133, 0, 0, 4607, 1),
(70535, 0, 895133, 0, 0, 4607, 1),
(70346, 0, 895134, 0, 0, 4578, 1),
(70535, 0, 895134, 0, 0, 4578, 1),
(70346, 0, 895135, 0, 0, 4584, 1),
(70535, 0, 895135, 0, 0, 4584, 1),
(70346, 0, 895136, 0, 0, 4580, 1),
(70535, 0, 895136, 0, 0, 4580, 1),
(70346, 0, 895137, 0, 0, 4582, 1),
(70535, 0, 895137, 0, 0, 4582, 1),
(70346, 0, 895138, 0, 0, 4607, 1),
(70535, 0, 895138, 0, 0, 4607, 1),
(70346, 0, 895139, 0, 0, 4578, 1),
(70535, 0, 895139, 0, 0, 4578, 1),
(70346, 0, 895140, 0, 0, 4607, 1),
(70535, 0, 895140, 0, 0, 4607, 1),
(70346, 0, 895141, 0, 0, 4584, 1),
(70535, 0, 895141, 0, 0, 4584, 1),
(70346, 0, 895142, 0, 0, 4580, 1),
(70535, 0, 895142, 0, 0, 4580, 1),
(70346, 0, 895143, 0, 0, 4582, 1),
(70535, 0, 895143, 0, 0, 4582, 1),
(70346, 0, 895144, 0, 0, 4578, 1),
(70535, 0, 895144, 0, 0, 4578, 1),
(70346, 0, 895145, 0, 0, 4632, 1),
(70535, 0, 895145, 0, 0, 4632, 1),
(70346, 0, 895146, 0, 0, 4638, 1),
(70535, 0, 895146, 0, 0, 4638, 1),
(70346, 0, 895147, 0, 0, 4642, 1),
(70535, 0, 895147, 0, 0, 4642, 1),
(70346, 0, 895148, 0, 0, 4640, 1),
(70535, 0, 895148, 0, 0, 4640, 1),
(70346, 0, 895149, 0, 0, 4644, 1),
(70535, 0, 895149, 0, 0, 4644, 1),
(70346, 0, 895150, 0, 0, 4584, 1),
(70535, 0, 895150, 0, 0, 4584, 1),
(70346, 0, 895151, 0, 0, 4580, 1),
(70535, 0, 895151, 0, 0, 4580, 1),
(70346, 0, 895152, 0, 0, 4582, 1),
(70535, 0, 895152, 0, 0, 4582, 1),
(70346, 0, 895153, 0, 0, 4607, 1),
(70535, 0, 895153, 0, 0, 4607, 1),
(70346, 0, 895154, 0, 0, 4578, 1),
(70535, 0, 895154, 0, 0, 4578, 1),
(70346, 0, 895155, 0, 0, 4632, 1),
(70535, 0, 895155, 0, 0, 4632, 1),
(70346, 0, 895156, 0, 0, 4638, 1),
(70535, 0, 895156, 0, 0, 4638, 1),
(70346, 0, 895157, 0, 0, 4642, 1),
(70535, 0, 895157, 0, 0, 4642, 1),
(70346, 0, 895158, 0, 0, 4640, 1),
(70535, 0, 895158, 0, 0, 4640, 1),
(70346, 0, 895159, 0, 0, 4644, 1),
(70535, 0, 895159, 0, 0, 4644, 1),
(70346, 0, 895160, 0, 0, 4638, 1),
(70535, 0, 895160, 0, 0, 4638, 1),
(70346, 0, 895161, 0, 0, 4642, 1),
(70535, 0, 895161, 0, 0, 4642, 1),
(70346, 0, 895162, 0, 0, 4640, 1),
(70535, 0, 895162, 0, 0, 4640, 1),
(70346, 0, 895163, 0, 0, 4632, 1),
(70535, 0, 895163, 0, 0, 4632, 1),
(70346, 0, 895164, 0, 0, 4644, 1),
(70535, 0, 895164, 0, 0, 4644, 1),
(70346, 0, 895165, 0, 0, 4632, 1),
(70535, 0, 895165, 0, 0, 4632, 1),
(70346, 0, 895166, 0, 0, 4638, 1),
(70535, 0, 895166, 0, 0, 4638, 1),
(70346, 0, 895167, 0, 0, 4642, 1),
(70535, 0, 895167, 0, 0, 4642, 1),
(70346, 0, 895168, 0, 0, 4640, 1),
(70535, 0, 895168, 0, 0, 4640, 1),
(70346, 0, 895169, 0, 0, 4644, 1),
(70535, 0, 895169, 0, 0, 4644, 1),
(70346, 0, 895170, 0, 0, 4657, 1),
(70535, 0, 895170, 0, 0, 4657, 1),
(70346, 0, 895171, 0, 0, 4663, 1),
(70535, 0, 895171, 0, 0, 4663, 1),
(70346, 0, 895172, 0, 0, 4667, 1),
(70535, 0, 895172, 0, 0, 4667, 1),
(70346, 0, 895173, 0, 0, 4665, 1),
(70535, 0, 895173, 0, 0, 4665, 1),
(70346, 0, 895174, 0, 0, 4669, 1),
(70535, 0, 895174, 0, 0, 4669, 1),
(70346, 0, 895175, 0, 0, 4657, 1),
(70535, 0, 895175, 0, 0, 4657, 1),
(70346, 0, 895176, 0, 0, 4663, 1),
(70535, 0, 895176, 0, 0, 4663, 1),
(70346, 0, 895177, 0, 0, 4667, 1),
(70535, 0, 895177, 0, 0, 4667, 1),
(70346, 0, 895178, 0, 0, 4665, 1),
(70535, 0, 895178, 0, 0, 4665, 1),
(70346, 0, 895179, 0, 0, 4669, 1),
(70535, 0, 895179, 0, 0, 4669, 1),
(70346, 0, 895180, 0, 0, 4657, 1),
(70535, 0, 895180, 0, 0, 4657, 1),
(70346, 0, 895181, 0, 0, 4663, 1),
(70535, 0, 895181, 0, 0, 4663, 1),
(70346, 0, 895182, 0, 0, 4667, 1),
(70535, 0, 895182, 0, 0, 4667, 1),
(70346, 0, 895183, 0, 0, 4665, 1),
(70535, 0, 895183, 0, 0, 4665, 1),
(70346, 0, 895184, 0, 0, 4669, 1),
(70535, 0, 895184, 0, 0, 4669, 1),
(70346, 0, 895185, 0, 0, 4663, 1),
(70535, 0, 895185, 0, 0, 4663, 1),
(70346, 0, 895186, 0, 0, 4667, 1),
(70535, 0, 895186, 0, 0, 4667, 1),
(70346, 0, 895187, 0, 0, 4665, 1),
(70535, 0, 895187, 0, 0, 4665, 1),
(70346, 0, 895188, 0, 0, 4657, 1),
(70535, 0, 895188, 0, 0, 4657, 1),
(70346, 0, 895189, 0, 0, 4669, 1),
(70535, 0, 895189, 0, 0, 4669, 1),
(70346, 0, 895190, 0, 0, 4663, 1),
(70535, 0, 895190, 0, 0, 4663, 1),
(70346, 0, 895191, 0, 0, 4667, 1),
(70535, 0, 895191, 0, 0, 4667, 1),
(70346, 0, 895192, 0, 0, 4665, 1),
(70535, 0, 895192, 0, 0, 4665, 1),
(70346, 0, 895193, 0, 0, 4657, 1),
(70535, 0, 895193, 0, 0, 4657, 1),
(70346, 0, 895194, 0, 0, 4669, 1),
(70535, 0, 895194, 0, 0, 4669, 1),
(70346, 0, 895195, 0, 0, 4607, 1),
(70535, 0, 895195, 0, 0, 4607, 1),
(70346, 0, 895196, 0, 0, 4584, 1),
(70535, 0, 895196, 0, 0, 4584, 1),
(70346, 0, 895197, 0, 0, 4580, 1),
(70535, 0, 895197, 0, 0, 4580, 1),
(70346, 0, 895198, 0, 0, 4582, 1),
(70535, 0, 895198, 0, 0, 4582, 1),
(70346, 0, 895199, 0, 0, 4578, 1),
(70535, 0, 895199, 0, 0, 4578, 1),
(70346, 0, 895200, 0, 0, 4632, 1),
(70535, 0, 895200, 0, 0, 4632, 1),
(70346, 0, 895201, 0, 0, 4638, 1),
(70535, 0, 895201, 0, 0, 4638, 1),
(70346, 0, 895202, 0, 0, 4642, 1),
(70535, 0, 895202, 0, 0, 4642, 1),
(70346, 0, 895203, 0, 0, 4640, 1),
(70535, 0, 895203, 0, 0, 4640, 1),
(70346, 0, 895204, 0, 0, 4644, 1),
(70535, 0, 895204, 0, 0, 4644, 1),
(70346, 0, 895205, 0, 0, 4632, 1),
(70535, 0, 895205, 0, 0, 4632, 1),
(70346, 0, 895206, 0, 0, 4638, 1),
(70535, 0, 895206, 0, 0, 4638, 1),
(70346, 0, 895207, 0, 0, 4642, 1),
(70535, 0, 895207, 0, 0, 4642, 1),
(70346, 0, 895208, 0, 0, 4640, 1),
(70535, 0, 895208, 0, 0, 4640, 1),
(70346, 0, 895209, 0, 0, 4644, 1),
(70535, 0, 895209, 0, 0, 4644, 1),
(70346, 0, 895210, 0, 0, 4632, 1),
(70535, 0, 895210, 0, 0, 4632, 1),
(70346, 0, 895211, 0, 0, 4638, 1),
(70535, 0, 895211, 0, 0, 4638, 1),
(70346, 0, 895212, 0, 0, 4642, 1),
(70535, 0, 895212, 0, 0, 4642, 1),
(70346, 0, 895213, 0, 0, 4640, 1),
(70535, 0, 895213, 0, 0, 4640, 1),
(70346, 0, 895214, 0, 0, 4644, 1),
(70535, 0, 895214, 0, 0, 4644, 1),
(70346, 0, 895215, 0, 0, 4663, 1),
(70535, 0, 895215, 0, 0, 4663, 1),
(70346, 0, 895216, 0, 0, 4667, 1),
(70535, 0, 895216, 0, 0, 4667, 1),
(70346, 0, 895217, 0, 0, 4665, 1),
(70535, 0, 895217, 0, 0, 4665, 1),
(70346, 0, 895218, 0, 0, 4657, 1),
(70535, 0, 895218, 0, 0, 4657, 1),
(70346, 0, 895219, 0, 0, 4669, 1),
(70535, 0, 895219, 0, 0, 4669, 1),
(70346, 0, 895220, 0, 0, 4642, 1),
(70535, 0, 895220, 0, 0, 4642, 1),
(70346, 0, 895221, 0, 0, 4632, 1),
(70535, 0, 895221, 0, 0, 4632, 1),
(70346, 0, 895222, 0, 0, 4638, 1),
(70535, 0, 895222, 0, 0, 4638, 1),
(70346, 0, 895223, 0, 0, 4640, 1),
(70535, 0, 895223, 0, 0, 4640, 1),
(70346, 0, 895224, 0, 0, 4644, 1),
(70535, 0, 895224, 0, 0, 4644, 1),
(70346, 0, 895225, 0, 0, 4632, 1),
(70535, 0, 895225, 0, 0, 4632, 1),
(70346, 0, 895226, 0, 0, 4638, 1),
(70535, 0, 895226, 0, 0, 4638, 1),
(70346, 0, 895227, 0, 0, 4642, 1),
(70535, 0, 895227, 0, 0, 4642, 1),
(70346, 0, 895228, 0, 0, 4640, 1),
(70535, 0, 895228, 0, 0, 4640, 1),
(70346, 0, 895229, 0, 0, 4644, 1),
(70535, 0, 895229, 0, 0, 4644, 1);

-- ---------------------------------------------------------------------------
-- 3. Token drop sources (same bosses as the base tokens).
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO reference_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(900006, 96938, 33, '', 1, 1, 1),
(900006, 96939, 33, '', 1, 1, 1),
(900006, 96940, 34, '', 1, 1, 1),
(900007, 96971, 33, '', 1, 1, 1),
(900007, 96972, 33, '', 1, 1, 1),
(900007, 96973, 34, '', 1, 1, 1),
(900008, 96995, 33, '', 1, 1, 1),
(900008, 96996, 33, '', 1, 1, 1),
(900008, 96997, 34, '', 1, 1, 1),
(900009, 97003, 33, '', 1, 1, 1),
(900009, 97004, 33, '', 1, 1, 1),
(900009, 97005, 34, '', 1, 1, 1),
(900010, 97071, 33, '', 1, 1, 1),
(900010, 97072, 33, '', 1, 1, 1),
(900010, 97073, 34, '', 1, 1, 1);

INSERT IGNORE INTO creature_loot_template
    (entry, item, ChanceOrQuestChance, lootmode, groupid, mincountOrRef, maxcount) VALUES
(69427, 900006, 15, 'RAID_10MAN_HEROIC', 2, -900006, 1),
(69427, 900006, 15, 'RAID_25MAN_HEROIC', 2, -900006, 3),
(69132, 900007, 15, 'RAID_10MAN_HEROIC', 2, -900007, 1),
(69132, 900007, 15, 'RAID_25MAN_HEROIC', 2, -900007, 3),
(68904, 900008, 15, 'RAID_10MAN_HEROIC', 2, -900008, 1),
(68904, 900008, 15, 'RAID_25MAN_HEROIC', 2, -900008, 3),
(69712, 900009, 15, 'RAID_10MAN_HEROIC', 2, -900009, 1),
(69712, 900009, 15, 'RAID_25MAN_HEROIC', 2, -900009, 3),
(68078, 900010, 15, 'RAID_10MAN_HEROIC', 2, -900010, 1),
(68078, 900010, 15, 'RAID_25MAN_HEROIC', 2, -900010, 3);

