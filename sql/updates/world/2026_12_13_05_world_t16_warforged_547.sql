-- ============================================================================
-- Stage 3 of the Thunderforged / Warforged restoration. The 547 Cursed tokens
-- (99701-99711 among others, 15 in total) are the Warforged versions of the 540
-- Flexible tier tokens; the Warforged armour they exchange for is missing from
-- item_template, exactly like the 528/541 Thunderforged pieces.
--
-- The 115 pieces are recreated as entries 895230-895344, copied from the 540
-- Flexible piece with every stat value interpolated 7/13 of the way towards the
-- 553 normal copy (547 = 540 + 7, the 540/553 pair being 13 apart).
--
-- Vendors are the Flexible tier vendors that already sell the 540 copies:
-- Nadina Stargem (Alliance) and Thelett Shaleheart (Horde). The tokens reuse the
-- existing ExtendedCost rows and are added to the personal loot of the five
-- bosses that hand out the 540 tokens (Sha of Pride, General Nazgrim, Kil'ruk,
-- Siegecrafter Blackfuse, Thok), which is the loot path used by Flexible raids.
--
-- Idempotent (INSERT IGNORE). Undo: delete item entries
-- 895230-895344, their npc_vendor rows and the loot rows added here.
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
    b.InventoryType, b.AllowableClass, b.AllowableRace, 547, b.RequiredLevel,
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
    SELECT 895230 AS newid, 99552 AS base
    UNION ALL SELECT 895231, 99553
    UNION ALL SELECT 895232, 99554
    UNION ALL SELECT 895233, 99555
    UNION ALL SELECT 895234, 99556
    UNION ALL SELECT 895235, 99557
    UNION ALL SELECT 895236, 99558
    UNION ALL SELECT 895237, 99559
    UNION ALL SELECT 895238, 99560
    UNION ALL SELECT 895239, 99561
    UNION ALL SELECT 895240, 99562
    UNION ALL SELECT 895241, 99563
    UNION ALL SELECT 895242, 99564
    UNION ALL SELECT 895243, 99565
    UNION ALL SELECT 895244, 99566
    UNION ALL SELECT 895245, 99567
    UNION ALL SELECT 895246, 99568
    UNION ALL SELECT 895247, 99569
    UNION ALL SELECT 895248, 99570
    UNION ALL SELECT 895249, 99571
    UNION ALL SELECT 895250, 99572
    UNION ALL SELECT 895251, 99573
    UNION ALL SELECT 895252, 99574
    UNION ALL SELECT 895253, 99575
    UNION ALL SELECT 895254, 99576
    UNION ALL SELECT 895255, 99577
    UNION ALL SELECT 895256, 99578
    UNION ALL SELECT 895257, 99579
    UNION ALL SELECT 895258, 99580
    UNION ALL SELECT 895259, 99581
    UNION ALL SELECT 895260, 99582
    UNION ALL SELECT 895261, 99583
    UNION ALL SELECT 895262, 99584
    UNION ALL SELECT 895263, 99585
    UNION ALL SELECT 895264, 99586
    UNION ALL SELECT 895265, 99587
    UNION ALL SELECT 895266, 99588
    UNION ALL SELECT 895267, 99589
    UNION ALL SELECT 895268, 99590
    UNION ALL SELECT 895269, 99591
    UNION ALL SELECT 895270, 99592
    UNION ALL SELECT 895271, 99593
    UNION ALL SELECT 895272, 99594
    UNION ALL SELECT 895273, 99595
    UNION ALL SELECT 895274, 99596
    UNION ALL SELECT 895275, 99597
    UNION ALL SELECT 895276, 99598
    UNION ALL SELECT 895277, 99599
    UNION ALL SELECT 895278, 99600
    UNION ALL SELECT 895279, 99601
    UNION ALL SELECT 895280, 99602
    UNION ALL SELECT 895281, 99603
    UNION ALL SELECT 895282, 99604
    UNION ALL SELECT 895283, 99605
    UNION ALL SELECT 895284, 99606
    UNION ALL SELECT 895285, 99607
    UNION ALL SELECT 895286, 99608
    UNION ALL SELECT 895287, 99609
    UNION ALL SELECT 895288, 99610
    UNION ALL SELECT 895289, 99611
    UNION ALL SELECT 895290, 99612
    UNION ALL SELECT 895291, 99613
    UNION ALL SELECT 895292, 99614
    UNION ALL SELECT 895293, 99615
    UNION ALL SELECT 895294, 99616
    UNION ALL SELECT 895295, 99617
    UNION ALL SELECT 895296, 99618
    UNION ALL SELECT 895297, 99619
    UNION ALL SELECT 895298, 99620
    UNION ALL SELECT 895299, 99621
    UNION ALL SELECT 895300, 99622
    UNION ALL SELECT 895301, 99623
    UNION ALL SELECT 895302, 99624
    UNION ALL SELECT 895303, 99625
    UNION ALL SELECT 895304, 99626
    UNION ALL SELECT 895305, 99627
    UNION ALL SELECT 895306, 99628
    UNION ALL SELECT 895307, 99629
    UNION ALL SELECT 895308, 99630
    UNION ALL SELECT 895309, 99631
    UNION ALL SELECT 895310, 99632
    UNION ALL SELECT 895311, 99633
    UNION ALL SELECT 895312, 99634
    UNION ALL SELECT 895313, 99635
    UNION ALL SELECT 895314, 99636
    UNION ALL SELECT 895315, 99637
    UNION ALL SELECT 895316, 99638
    UNION ALL SELECT 895317, 99639
    UNION ALL SELECT 895318, 99640
    UNION ALL SELECT 895319, 99641
    UNION ALL SELECT 895320, 99642
    UNION ALL SELECT 895321, 99643
    UNION ALL SELECT 895322, 99644
    UNION ALL SELECT 895323, 99645
    UNION ALL SELECT 895324, 99646
    UNION ALL SELECT 895325, 99647
    UNION ALL SELECT 895326, 99648
    UNION ALL SELECT 895327, 99649
    UNION ALL SELECT 895328, 99650
    UNION ALL SELECT 895329, 99651
    UNION ALL SELECT 895330, 99652
    UNION ALL SELECT 895331, 99653
    UNION ALL SELECT 895332, 99654
    UNION ALL SELECT 895333, 99655
    UNION ALL SELECT 895334, 99656
    UNION ALL SELECT 895335, 99657
    UNION ALL SELECT 895336, 99658
    UNION ALL SELECT 895337, 99659
    UNION ALL SELECT 895338, 99660
    UNION ALL SELECT 895339, 99661
    UNION ALL SELECT 895340, 99662
    UNION ALL SELECT 895341, 99663
    UNION ALL SELECT 895342, 99664
    UNION ALL SELECT 895343, 99665
    UNION ALL SELECT 895344, 99666
) m
JOIN item_template b ON b.entry = m.base
JOIN item_template h ON h.name = b.name AND h.ItemLevel = 553;

-- ---------------------------------------------------------------------------
-- 2. Token exchange at the matching tier vendors.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO npc_vendor (entry, slot, item, maxcount, incrtime, ExtendedCost, type) VALUES
(74010, 0, 895230, 0, 0, 4769, 1),
(74022, 0, 895230, 0, 0, 4769, 1),
(74010, 0, 895231, 0, 0, 4762, 1),
(74022, 0, 895231, 0, 0, 4762, 1),
(74010, 0, 895232, 0, 0, 4765, 1),
(74022, 0, 895232, 0, 0, 4765, 1),
(74010, 0, 895233, 0, 0, 4776, 1),
(74022, 0, 895233, 0, 0, 4776, 1),
(74010, 0, 895234, 0, 0, 4769, 1),
(74022, 0, 895234, 0, 0, 4769, 1),
(74010, 0, 895235, 0, 0, 4762, 1),
(74022, 0, 895235, 0, 0, 4762, 1),
(74010, 0, 895236, 0, 0, 4765, 1),
(74022, 0, 895236, 0, 0, 4765, 1),
(74010, 0, 895237, 0, 0, 4769, 1),
(74022, 0, 895237, 0, 0, 4769, 1),
(74010, 0, 895238, 0, 0, 4765, 1),
(74022, 0, 895238, 0, 0, 4765, 1),
(74010, 0, 895239, 0, 0, 4773, 1),
(74022, 0, 895239, 0, 0, 4773, 1),
(74010, 0, 895240, 0, 0, 4776, 1),
(74022, 0, 895240, 0, 0, 4776, 1),
(74010, 0, 895241, 0, 0, 4769, 1),
(74022, 0, 895241, 0, 0, 4769, 1),
(74010, 0, 895242, 0, 0, 4763, 1),
(74022, 0, 895242, 0, 0, 4763, 1),
(74010, 0, 895243, 0, 0, 4773, 1),
(74022, 0, 895243, 0, 0, 4773, 1),
(74010, 0, 895244, 0, 0, 4775, 1),
(74022, 0, 895244, 0, 0, 4775, 1),
(74010, 0, 895245, 0, 0, 4768, 1),
(74022, 0, 895245, 0, 0, 4768, 1),
(74010, 0, 895246, 0, 0, 4771, 1),
(74022, 0, 895246, 0, 0, 4771, 1),
(74010, 0, 895247, 0, 0, 4764, 1),
(74022, 0, 895247, 0, 0, 4764, 1),
(74010, 0, 895248, 0, 0, 4775, 1),
(74022, 0, 895248, 0, 0, 4775, 1),
(74010, 0, 895249, 0, 0, 4770, 1),
(74022, 0, 895249, 0, 0, 4770, 1),
(74010, 0, 895250, 0, 0, 4763, 1),
(74022, 0, 895250, 0, 0, 4763, 1),
(74010, 0, 895251, 0, 0, 4765, 1),
(74022, 0, 895251, 0, 0, 4765, 1),
(74010, 0, 895252, 0, 0, 4773, 1),
(74022, 0, 895252, 0, 0, 4773, 1),
(74010, 0, 895253, 0, 0, 4767, 1),
(74022, 0, 895253, 0, 0, 4767, 1),
(74010, 0, 895254, 0, 0, 4770, 1),
(74022, 0, 895254, 0, 0, 4770, 1),
(74010, 0, 895255, 0, 0, 4776, 1),
(74022, 0, 895255, 0, 0, 4776, 1),
(74010, 0, 895256, 0, 0, 4769, 1),
(74022, 0, 895256, 0, 0, 4769, 1),
(74010, 0, 895257, 0, 0, 4776, 1),
(74022, 0, 895257, 0, 0, 4776, 1),
(74010, 0, 895258, 0, 0, 4769, 1),
(74022, 0, 895258, 0, 0, 4769, 1),
(74010, 0, 895259, 0, 0, 4763, 1),
(74022, 0, 895259, 0, 0, 4763, 1),
(74010, 0, 895260, 0, 0, 4774, 1),
(74022, 0, 895260, 0, 0, 4774, 1),
(74010, 0, 895261, 0, 0, 4766, 1),
(74022, 0, 895261, 0, 0, 4766, 1),
(74010, 0, 895262, 0, 0, 4775, 1),
(74022, 0, 895262, 0, 0, 4775, 1),
(74010, 0, 895263, 0, 0, 4772, 1),
(74022, 0, 895263, 0, 0, 4772, 1),
(74010, 0, 895264, 0, 0, 4768, 1),
(74022, 0, 895264, 0, 0, 4768, 1),
(74010, 0, 895265, 0, 0, 4771, 1),
(74022, 0, 895265, 0, 0, 4771, 1),
(74010, 0, 895266, 0, 0, 4764, 1),
(74022, 0, 895266, 0, 0, 4764, 1),
(74010, 0, 895267, 0, 0, 4766, 1),
(74022, 0, 895267, 0, 0, 4766, 1),
(74010, 0, 895268, 0, 0, 4768, 1),
(74022, 0, 895268, 0, 0, 4768, 1),
(74010, 0, 895269, 0, 0, 4771, 1),
(74022, 0, 895269, 0, 0, 4771, 1),
(74010, 0, 895270, 0, 0, 4764, 1),
(74022, 0, 895270, 0, 0, 4764, 1),
(74010, 0, 895271, 0, 0, 4764, 1),
(74022, 0, 895271, 0, 0, 4764, 1),
(74010, 0, 895272, 0, 0, 4772, 1),
(74022, 0, 895272, 0, 0, 4772, 1),
(74010, 0, 895273, 0, 0, 4768, 1),
(74022, 0, 895273, 0, 0, 4768, 1),
(74010, 0, 895274, 0, 0, 4771, 1),
(74022, 0, 895274, 0, 0, 4771, 1),
(74010, 0, 895275, 0, 0, 4773, 1),
(74022, 0, 895275, 0, 0, 4773, 1),
(74010, 0, 895276, 0, 0, 4775, 1),
(74022, 0, 895276, 0, 0, 4775, 1),
(74010, 0, 895277, 0, 0, 4770, 1),
(74022, 0, 895277, 0, 0, 4770, 1),
(74010, 0, 895278, 0, 0, 4763, 1),
(74022, 0, 895278, 0, 0, 4763, 1),
(74010, 0, 895279, 0, 0, 4772, 1),
(74022, 0, 895279, 0, 0, 4772, 1),
(74010, 0, 895280, 0, 0, 4762, 1),
(74022, 0, 895280, 0, 0, 4762, 1),
(74010, 0, 895281, 0, 0, 4776, 1),
(74022, 0, 895281, 0, 0, 4776, 1),
(74010, 0, 895282, 0, 0, 4767, 1),
(74022, 0, 895282, 0, 0, 4767, 1),
(74010, 0, 895283, 0, 0, 4770, 1),
(74022, 0, 895283, 0, 0, 4770, 1),
(74010, 0, 895284, 0, 0, 4765, 1),
(74022, 0, 895284, 0, 0, 4765, 1),
(74010, 0, 895285, 0, 0, 4762, 1),
(74022, 0, 895285, 0, 0, 4762, 1),
(74010, 0, 895286, 0, 0, 4774, 1),
(74022, 0, 895286, 0, 0, 4774, 1),
(74010, 0, 895287, 0, 0, 4767, 1),
(74022, 0, 895287, 0, 0, 4767, 1),
(74010, 0, 895288, 0, 0, 4763, 1),
(74022, 0, 895288, 0, 0, 4763, 1),
(74010, 0, 895289, 0, 0, 4769, 1),
(74022, 0, 895289, 0, 0, 4769, 1),
(74010, 0, 895290, 0, 0, 4762, 1),
(74022, 0, 895290, 0, 0, 4762, 1),
(74010, 0, 895291, 0, 0, 4765, 1),
(74022, 0, 895291, 0, 0, 4765, 1),
(74010, 0, 895292, 0, 0, 4773, 1),
(74022, 0, 895292, 0, 0, 4773, 1),
(74010, 0, 895293, 0, 0, 4776, 1),
(74022, 0, 895293, 0, 0, 4776, 1),
(74010, 0, 895294, 0, 0, 4769, 1),
(74022, 0, 895294, 0, 0, 4769, 1),
(74010, 0, 895295, 0, 0, 4767, 1),
(74022, 0, 895295, 0, 0, 4767, 1),
(74010, 0, 895296, 0, 0, 4770, 1),
(74022, 0, 895296, 0, 0, 4770, 1),
(74010, 0, 895297, 0, 0, 4763, 1),
(74022, 0, 895297, 0, 0, 4763, 1),
(74010, 0, 895298, 0, 0, 4774, 1),
(74022, 0, 895298, 0, 0, 4774, 1),
(74010, 0, 895299, 0, 0, 4766, 1),
(74022, 0, 895299, 0, 0, 4766, 1),
(74010, 0, 895300, 0, 0, 4774, 1),
(74022, 0, 895300, 0, 0, 4774, 1),
(74010, 0, 895301, 0, 0, 4767, 1),
(74022, 0, 895301, 0, 0, 4767, 1),
(74010, 0, 895302, 0, 0, 4770, 1),
(74022, 0, 895302, 0, 0, 4770, 1),
(74010, 0, 895303, 0, 0, 4768, 1),
(74022, 0, 895303, 0, 0, 4768, 1),
(74010, 0, 895304, 0, 0, 4775, 1),
(74022, 0, 895304, 0, 0, 4775, 1),
(74010, 0, 895305, 0, 0, 4775, 1),
(74022, 0, 895305, 0, 0, 4775, 1),
(74010, 0, 895306, 0, 0, 4772, 1),
(74022, 0, 895306, 0, 0, 4772, 1),
(74010, 0, 895307, 0, 0, 4774, 1),
(74022, 0, 895307, 0, 0, 4774, 1),
(74010, 0, 895308, 0, 0, 4767, 1),
(74022, 0, 895308, 0, 0, 4767, 1),
(74010, 0, 895309, 0, 0, 4770, 1),
(74022, 0, 895309, 0, 0, 4770, 1),
(74010, 0, 895310, 0, 0, 4774, 1),
(74022, 0, 895310, 0, 0, 4774, 1),
(74010, 0, 895311, 0, 0, 4767, 1),
(74022, 0, 895311, 0, 0, 4767, 1),
(74010, 0, 895312, 0, 0, 4763, 1),
(74022, 0, 895312, 0, 0, 4763, 1),
(74010, 0, 895313, 0, 0, 4766, 1),
(74022, 0, 895313, 0, 0, 4766, 1),
(74010, 0, 895314, 0, 0, 4776, 1),
(74022, 0, 895314, 0, 0, 4776, 1),
(74010, 0, 895315, 0, 0, 4767, 1),
(74022, 0, 895315, 0, 0, 4767, 1),
(74010, 0, 895316, 0, 0, 4770, 1),
(74022, 0, 895316, 0, 0, 4770, 1),
(74010, 0, 895317, 0, 0, 4766, 1),
(74022, 0, 895317, 0, 0, 4766, 1),
(74010, 0, 895318, 0, 0, 4774, 1),
(74022, 0, 895318, 0, 0, 4774, 1),
(74010, 0, 895319, 0, 0, 4776, 1),
(74022, 0, 895319, 0, 0, 4776, 1),
(74010, 0, 895320, 0, 0, 4773, 1),
(74022, 0, 895320, 0, 0, 4773, 1),
(74010, 0, 895321, 0, 0, 4776, 1),
(74022, 0, 895321, 0, 0, 4776, 1),
(74010, 0, 895322, 0, 0, 4769, 1),
(74022, 0, 895322, 0, 0, 4769, 1),
(74010, 0, 895323, 0, 0, 4762, 1),
(74022, 0, 895323, 0, 0, 4762, 1),
(74010, 0, 895324, 0, 0, 4765, 1),
(74022, 0, 895324, 0, 0, 4765, 1),
(74010, 0, 895325, 0, 0, 4773, 1),
(74022, 0, 895325, 0, 0, 4773, 1),
(74010, 0, 895326, 0, 0, 4768, 1),
(74022, 0, 895326, 0, 0, 4768, 1),
(74010, 0, 895327, 0, 0, 4762, 1),
(74022, 0, 895327, 0, 0, 4762, 1),
(74010, 0, 895328, 0, 0, 4765, 1),
(74022, 0, 895328, 0, 0, 4765, 1),
(74010, 0, 895329, 0, 0, 4771, 1),
(74022, 0, 895329, 0, 0, 4771, 1),
(74010, 0, 895330, 0, 0, 4766, 1),
(74022, 0, 895330, 0, 0, 4766, 1),
(74010, 0, 895331, 0, 0, 4762, 1),
(74022, 0, 895331, 0, 0, 4762, 1),
(74010, 0, 895332, 0, 0, 4765, 1),
(74022, 0, 895332, 0, 0, 4765, 1),
(74010, 0, 895333, 0, 0, 4773, 1),
(74022, 0, 895333, 0, 0, 4773, 1),
(74010, 0, 895334, 0, 0, 4772, 1),
(74022, 0, 895334, 0, 0, 4772, 1),
(74010, 0, 895335, 0, 0, 4763, 1),
(74022, 0, 895335, 0, 0, 4763, 1),
(74010, 0, 895336, 0, 0, 4774, 1),
(74022, 0, 895336, 0, 0, 4774, 1),
(74010, 0, 895337, 0, 0, 4766, 1),
(74022, 0, 895337, 0, 0, 4766, 1),
(74010, 0, 895338, 0, 0, 4762, 1),
(74022, 0, 895338, 0, 0, 4762, 1),
(74010, 0, 895339, 0, 0, 4764, 1),
(74022, 0, 895339, 0, 0, 4764, 1),
(74010, 0, 895340, 0, 0, 4772, 1),
(74022, 0, 895340, 0, 0, 4772, 1),
(74010, 0, 895341, 0, 0, 4773, 1),
(74022, 0, 895341, 0, 0, 4773, 1),
(74010, 0, 895342, 0, 0, 4766, 1),
(74022, 0, 895342, 0, 0, 4766, 1),
(74010, 0, 895343, 0, 0, 4771, 1),
(74022, 0, 895343, 0, 0, 4771, 1),
(74010, 0, 895344, 0, 0, 4764, 1),
(74022, 0, 895344, 0, 0, 4764, 1);

-- ---------------------------------------------------------------------------
-- 3. Token drop sources: personal loot of the Flexible bosses.
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO personal_loot_item (entry, item) VALUES
(71734, 99709),
(71734, 99710),
(71734, 99711),
(71515, 99702),
(71515, 99703),
(71515, 99704),
(71161, 99698),
(71161, 99699),
(71161, 99700),
(71504, 99701),
(71504, 99707),
(71504, 99708),
(71529, 99697),
(71529, 99705),
(71529, 99706);

