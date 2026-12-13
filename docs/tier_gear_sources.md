# Tier gear sources — Cataclysm → Pandaria (client 5.4.8)

Audited 2026-12-13 against `x_world_pnd` (`item_template`, `creature_loot_template`,
`reference_loot_template`, `personal_loot_template`/`personal_loot_item`,
`gameobject_loot_template`, `npc_vendor`, `itemextendedcost_18414`).

Armour sets are complete for every tier: 19 sets (Cataclysm) / 23 sets (Pandaria)
× 5 slots × every item level below.

Tier 17 is Warlords of Draenor (patch 6.0) and does not exist in the 5.4.8
client or this DB, so there is nothing to add for it.

Currency used by the tier vendors:

| Tier | Normal armour | Heroic armour |
|---|---|---|
| T11 / T12 | helm + shoulders = token; chest/gloves/legs = Justice Points (165,000 / 220,000) | token only |
| T13 | token only (LFR / normal / heroic tokens) | token only |
| T14 / T15 / T16 | token only (1 token per piece, all difficulties) | token only |

Tokens are item objects (no create-item spell); the exchange is the vendor
`ExtendedCost` (`RequiredItem_1` = the token, count 1).

## T11 — Bastion of Twilight / Blackwing Descent / Throne of the Four Winds

19 sets, 5 slots. Armour ilvl 359 (10/25 normal) and 372 (10/25 heroic).
Tokens: **Forlorn** (all token ilvl 85).

| Slot | Normal (359) | Heroic (372) |
|---|---|---|
| Helm | Nefarian 10/25N — Helm of the Forlorn | Nefarian 10/25H — Crown of the Forlorn |
| Shoulders | Cho'gall 10/25N — Mantle of the Forlorn | Cho'gall 10/25H — Shoulders of the Forlorn |
| Chest | Justice Points | Halfus Wyrmbreaker 10/25H — Chest of the Forlorn |
| Gauntlets | Justice Points | Atramedes / Magmaw 10/25H — Gauntlets of the Forlorn |
| Leggings | Justice Points | Maloriak 10/25H — Leggings of the Forlorn |

- Vendors: **Toren Landow** (Alliance) / **Rugok** (Horde) sell all 359 and 372
  pieces for tokens/Justice, and also exchange any Forlorn token for
  `Essence of the Forlorn` (66998).
- Al'Akir (10N) is an alternative source of the normal helm + mantle tokens;
  the missing 25N rows were added in `2026_12_13_02`.
- `Essence of the Forlorn` had no drop source at all; it is now dropped by
  Nefarian, Cho'gall and Al'Akir in all four modes (`2026_12_13_02`).

## T12 — Firelands

19 sets. Armour ilvl 378 (10/25 normal) and 391 (10/25 heroic).
Tokens: **Fiery**.

| Slot | Normal (378) | Heroic (391) |
|---|---|---|
| Helm | Ragnaros — Helm of the Fiery | Ragnaros — Crown of the Fiery |
| Shoulders | Majordomo Staghelm — Mantle of the Fiery | Majordomo Staghelm — Shoulders of the Fiery |
| Chest | Justice Points | Alysrazor — Chest of the Fiery |
| Gauntlets | Justice Points | Baleroc — Gauntlets of the Fiery |
| Leggings | Justice Points | Shannox — Leggings of the Fiery |

- Vendors: **Magatha Silverton** (Alliance) / **Gunra** (Horde).
- The heroic chest/gauntlets/leggings pieces are also sold by those vendors in
  exchange for the normal 378 piece (upgrade path).
- Fixed in `2026_12_13_02`: reference group 71684 held the Protector shoulder
  token instead of the Protector crown token; Ragnaros 25N helm row and its 378
  Helm reference group were missing.

## T13 — Dragon Soul

19 sets. Armour ilvl 384 (Raid Finder), 397 (10/25 normal), 410 (10/25 heroic).
Tokens: **Corrupted**.

| Slot | Boss (all modes) |
|---|---|
| Chest | Ultraxion |
| Gauntlets | Warlord Zon'ozz |
| Leggings | Yor'sahj the Unsleeping |
| Shoulders | Hagara the Stormbinder |
| Helm / Crown | Warmaster Blackhorn |

- Vendors: **Faldren Tillsdale** (Alliance) / **Jamus'Vaz** (Horde) sell the 384,
  397 and 410 pieces for the matching tokens.
- 384 tokens are delivered through the core's LFR personal-loot path
  (`personal_loot_template`); they had no source at all before
  `2026_12_13_02`.
- Caveat: Cataclysm LFR wings are not registered in `lfg_dungeons` on this
  client, so the 384 data is complete but only reachable if the instance is
  entered with LFR difficulty.

## T14 — Mogu'shan Vaults / Heart of Fear / Terrace of Endless Spring

23 sets. Armour ilvl 483 (LFR), 496 (10/25 normal), 509 (10/25 heroic).
Tokens: **Shadowy**.

| Slot | Boss |
|---|---|
| Helm | Sha of Fear |
| Shoulders | Lei Shi |
| Chest | Grand Empress Shek'zeer |
| Leggings | Amber-Shaper Un'sok |
| Gauntlets | Wind Lord Mel'jarak |

- 483 pieces use LFR personal loot on the same bosses.
- Vendor: **Commander Oxheart** — sells 483, 496 and 509 armour for the
  matching tokens.
- World boss **Sha of Anger**: 496 gloves + leggings (personal loot).
- Fixed in `2026_12_13_00`: Lei Shi normal/heroic rows restored, stray
  Mel'jarak-intro rows removed.

## T15 — Throne of Thunder

23 sets. Armour ilvl 502 (LFR), 522 (normal), 535 (heroic).
Tokens: **Crackling**.

| Slot | Boss |
|---|---|
| Helm | Suen |
| Shoulders | Iron Qon |
| Chest | Dark Animus |
| Gauntlets | High Priestess Mar'li |
| Leggings | Ji-Kun |

- 502 pieces use LFR personal loot on the same bosses; Mar'li had no personal
  loot template at all and was added in `2026_12_13_00`.
- Vendors: **Ao Pye** (Alliance) / **Teng of the Flying Daggers** (Horde) —
  all three item levels for tokens.
- World boss **Nalak**: 522 gloves + leggings (personal loot).
- Thunderforged pieces (recreated in `2026_12_13_03` and `2026_12_13_04` as new
  item entries; the 528 and 541 armour copies had never been imported):
  - 115 ilvl 528 pieces = entries 895000-895114, stats 522 → 535 scaled 6/13,
    bought with the 528 tokens (96194-96329) at Ao Pye / Teng of the Flying
    Daggers. Tokens drop at 15% in 10N/25N (groups 900001-900005 on Dark Animus,
    Mar'li, Suen, Ji-Kun, Iron Qon).
  - 115 ilvl 541 pieces = entries 895115-895229, stats extrapolated 6/13 above
    the 535 piece, bought with the 541 tokens (96938-97073). Tokens drop at 15%
    in 10H/25H (groups 900006-900010 on the same five bosses).
- Non-tier Thunderforged gear at ilvl 528/541 is present (600+ items), so the
  missing tier copies were a dump gap, not a 5.4.8 limitation.

## T16 — Siege of Orgrimmar

23 sets. Armour ilvl 528 / 540 (Flex), 553 (normal), 566 (heroic).
Tokens: **Cursed** plus **Essence of the Cursed** from Garrosh.

| Slot | Boss |
|---|---|
| Helm | Thok the Bloodthirsty |
| Shoulders | Siegecrafter Blackfuse |
| Chest | Sha of Pride |
| Gauntlets | General Nazgrim |
| Leggings | Kil'ruk the Wind-Reaver |
| Chest essences (528 / 540) | Garrosh Hellscream |

- Chevron vendors (token → armour / essence → token):
  Blizzix Sparkshiv + Welbiz Cheerwhistle (528), Nadina Stargem + Thelett
  Shaleheart (540), Ki'agnuu + Clarice Chapmann (553), Tu'aho Pathcutter +
  Lorry Warmheart (566).
- Flex 528/540 chest essences come from Garrosh personal loot (540 added in
  `2026_12_13_00`); Sha of Pride chest tokens were missing and were added in
  the same update.
- Warforged pieces (recreated in `2026_12_13_05` and `2026_12_13_06`):
  - 115 ilvl 547 = entries 895230-895344, stats 540 → 553 scaled 7/13, bought
    with the 547 tokens (99697-99711) at Nadina Stargem / Thelett Shaleheart;
    tokens added to the Flexible personal loot of Sha of Pride, Nazgrim,
    Kil'ruk, Blackfuse and Thok (the bosses that hand out the 540 tokens).
  - 115 ilvl 560 = entries 895345-895459, stats 553 → 566 scaled 7/13, bought
    with the 560 tokens (99727-99741) at Ki'agnuu / Clarice Chapmann; tokens drop
    at 15% in 10N/25N (groups 900011-900015 on the same five bosses).
- No other Warforged tier ilvl exists: the client only carries 547/560 tokens,
  and non-tier Warforged gear at 547/559/572 is already complete.

## Vendor NPCs

All 17 tier vendors exist in `creature_template`, are flagged as vendors
(`npcflag 4224`) and are already spawned, so no NPC or spawn SQL was needed:

| Tier | Alliance | Horde |
|---|---|---|
| T11 | Toren Landow 58154 (Stormwind, -8808/351) | Rugok 58155 (Orgrimmar, 1654/-4344) |
| T12 | Magatha Silverton 44246 (Stormwind, -8802/352) | Gunra 46555 (Orgrimmar, 1653/-4349) |
| T13 | Faldren Tillsdale 44245 (Stormwind, -8800/349) | Jamus'Vaz 46556 (Orgrimmar, 1655/-4353) |
| T14 | Commander Oxheart 64606 (Shrine of Seven Stars) | Teng of the Flying Daggers 70535 (map 1064) |
| T15 | Ao Pye 70346 (Shrine of Seven Stars) | Teng of the Flying Daggers 70535 |
| T16 528/540 | Blizzix Sparkshiv 73674 / Nadina Stargem 74010 | Welbiz Cheerwhistle 74020 / Thelett Shaleheart 74022 |
| T16 553/566 | Ki'agnuu 74012 / Tu'aho Pathcutter 74019 | Clarice Chapmann 74021 / Lorry Warmheart 74027 |

Entries 895000-895459 are new server-side item rows: the 5.4.8 client resolves
unknown item ids through the DB2 hotfix reply built from `item_template`
(`DB2Utility::HasItemEntry` -> `ItemExists` -> `WriteItemSparseDbReply`), so the
tooltip, icon and stats are generated for ids the client does not know. If a
client still shows them blank, the ids have to be remapped to retail ids.

## PvP sets (Season 12-15)

Pandaria PvP sets are 5-piece (head / shoulders / chest / hands / legs) and all
of them exist and are purchasable, including the monk sets (Copperskin 1119,
Ironskin 1120). The itemset ids 1104-1120 are per class/spec and are reused by
every season, so the client set bonuses apply to all ilvls.

| Season | Armour | Weapons | Quartermasters | Currency |
|---|---|---|---|---|
| Dreadful (S12) | 458 | 457 | Lok'nor Bloodfist 65164 / Hayden Christophen 65166 | honor 392 |
| Malevolent (S12.5) | 476 | 470 | 69982 / 69981 (gold copies) and 65165 / 65167 (470 conquest) | gold / conquest 390 |
| Malevolent elite | 483 | 490 | Doris Chiltonius 65165 / Lucan Malory 65167, exchange 65515 / 65514 | conquest 390 |
| Tyrannical (S13) | 496 | 498 | 71621 / 71624, 69965 / 69967 / 70101 / 70108 | honor 392 |
| Grievous (S14) | 522 | 522 | Doris 71617 / Lucan 71623 / Acon 71622 / Ethan 71619 (conquest), Roo 71618 / Holinka 71620 / Hayden 73143 / Lok'nor 73146 (honor) | both |
| Prideful (S15) | 550 | 550 | Doris 73141 / Lucan 73144 / Acon 73145 / Ethan 73147 (conquest), Holinka 73142 / Roo 73148 (honor) | both |

- Honour costs per slot (x100 in `itemextendedcost`): 1000 shield/holdable,
  1250 wand, 1750 one-hand, 2250 chest/head/legs, 3500 two-hand/ranged.
  Conquest: 125000 neck/wrist/finger/cloak, 175000 shoulder/waist/feet/hands/
  trinket, 225000 head/chest/legs/robe, 350000 two-hand/ranged.
- Crafted starter sets are profession items and are intentionally not on
  vendors: Contender's (450, itemset 1121), Crafted Dreadful (457/458) and
  Crafted Malevolent (470/476).
- `2026_12_13_07` fills the last vendor holes: the 31 season 12 weapons (457),
  the six weapon types missing from 470/490 (Fleshslicer, Slasher, Shiv, Heavy
  Crossbow, Baton of Light, Touch of Defeat), the 491 elite cloth/accessories,
  the 487 rings, the 498 spellblades and the generic 522 Medallion/Emblem.
- The pre-5.1 monk ids 88171-88180 (Gladiator's Copperskin/Ironskin, ilvl 458)
  are sold again next to their Dreadful namesakes (84543-84552).
- Ids whose exact name already exists on a vendored copy are left unsold:
  88241-88245 (Cata priest 352) and the extra 483/498 ids such as
  97515-97535 / 97839-97944.
- Result: every Pandaria tier/PvP item that is not a profession craft now has a
  vendor or loot source (verified 1610/1610 T14-T16 items with the TF/WF
  stages applied, 0 tokens at 528/541/547/560 without a source, and only the
  45 crafted Contender's pieces left without a vendor).

## Completeness check against the client

Item names are stored in `Data/db2/Item-sparse.db2`, so the client itself is a
ground truth: a name that appears there once per item id. Comparing it with
`item_template` gives:

- tier armour + tokens: 824 distinct names, 0 missing, 0 extra copies;
- PvP names (`%Gladiator%`, `%Contender%`): 4079 names, 0 missing (the 25
  extras are unused test/monster rows such as "Monster - Axe 1H, Dragonflayer
  Gladiator" and the bare season names).

So the DB already holds every tier/PvP item id the 5.4.8 client knows,
including the Cata 25-man heroic pieces (the client never shipped ilvl 379 T11
or 416 T13 tier items) and every MoP difficulty. The only items the client has
no armour rows for are the Thunderforged 528/541 and Warforged 547/560 tier
pieces, which is why those 460 pieces are recreated under 895000-895459 and
resolved client-side through the DB2 hotfix reply.


