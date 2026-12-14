# Upstream sync status (2026-12-14)

Upstream: `Legends-of-Azeroth/Legends-of-Azeroth-Pandaria-5.4.8`, branch `master`
(`785050a8`, 2026-12-13). Remote `upstream` fetches it; push is disabled.
Last synced upstream commit: `a28666c4` (tag `upstream-sync-last`, 2026-11-14).

`upstream_sync.py plan --window-hours 800` over `a28666c4..upstream/master`:

| Verdict | Count |
|---|---|
| auto (safe to take as-is) | 0 |
| already in the fork | 7 |
| needs review | 26 |

Nothing can be taken automatically. The fork is already at parity for the
gameplay content upstream shipped in this window:

- **Class spell rewrites (#517-#528)**: all ten classes are already in the tree.
  The last five were ported by hand in `142db6c0` together with the upstream SQL
  updates (`2026_12_11_00`, `2026_12_12_00/01/03`). The remaining differences are
  this fork's own fixes on top (SPDX header, `roll_chance_i/f`, Sanctified Wrath
  + Holy Avenger handling, `int64` absorb math, mastery proc guard).
- **Hunter's Mark death-state fix (#530)**: already present in
  `Unit::setDeathState` (assignment moved to the top, same fix).
- **Gathering fishing spell (#514)**: already ported by hand.

Everything else needs a dedicated port with a build and DB migration, so it is
deliberately left for a review pass:

| Commit(s) | Why not applied |
|---|---|
| #504-#511, #515, #516 | ScriptMgr/AI/packet/EventMap/Reputation refactors, 14-213 files each, overlapping this fork's edits |
| #512 fishing junk | Renames and rebuilds every loot table (schema migration: `Reference`/`Chance`/`MinCount` columns) |
| #513 CreatePerfectItem | New skill system table and 70 files |
| #518, #520 Vale phase | Custom pre-5.4 Vale feature, 11 files + contrib tool, overlaps this fork's Vale rows |
| #323 The Mission 29548 | 1186-line quest SQL that rewrites rows this fork also changes |
| #161, #503 Teldrassil | Script plus a SQL file in a non-standard `sql/updates/master/world/` path |

To take one later: fetch `upstream`, then `git cherry-pick -x <sha>` and rename
any added `sql/updates/...` file to a free `YYYY_MM_DD_NN_<name>.sql`.
