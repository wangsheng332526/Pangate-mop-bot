# Pangate — Mists of Pandaria 5.4.8 (build 18414)

Custom MoP 5.4.8 server core with playerbots and quality-of-life modules.

## What this repository adds

**Playerbots** (`modules/mod_playerbots`)
- AI-controlled players that quest, dungeon, battleground, arena, gather, and chat
- All MoP classes/specs including Monk with PvE/PvP rotations
- Group with real players: follow, assist, loot, ready checks
- Optional cross-map follow (`AiPlayerbot.FollowTeleport`)

**Custom Modules**
- `mod_rndbot_sync` — Random bot synchronization across maps
- `mod_selfservice` — In-game vendor for mounts, toys, cosmetics
- `mod_hunter_pet_vendor` — Pet appearance vendor for hunters
- `mod_skip_dk_starting_area` — Skip Death Knight intro zone
- `mod_skip_pandaren_starting_area` — Skip Wandering Isle

**World Content & Fixes**
- Forsaken questline (Tirisfal, Silverpine, Hillsbrad)
- Wandering Isle fixes, training dummies
- Thousands of creature abilities, dungeon encounters (Deadmines, WC, RFC)
- Timeless Isle, Sha of Pride, tier gear (T11–T16 + PvP) sources corrected
- BattlePay: level boost tokens (60–90) at 100 pts, Magic Rooster Egg

**Quality of Life**
- Teleporter NPC (½ gold per destination, soulbound turtle egg)
- Custom rates (XP, drop, reputation) configurable in `worldserver.conf`
- Premium weekend multipliers toggle
- Self-service: repair, heal, res-sickness for 1 gold
- GM scenario commands for bot testing (`.botscenario`)

**Performance**
- Reworked bot tick scheduling — ~1000 bots at steady update rate
- `.server info` shows update-time stats (mean, p95, p99, max)
- Lower per-creature/spell/bot memory

## Requirements

| Component | Version |
|-----------|---------|
| OS | Linux, Windows, macOS (ARM64/x64) |
| CPU | AMD64 / AArch64 |
| MySQL | 5.7 / 8.0–8.1 |
| CMake | ≥ 3.27.2 |
| OpenSSL | 1.1.1 / 3.0–3.1.1 (not 3.2.0) |
| Boost | ≥ 1.85.0 (MSVC) / ≥ 1.81 (Linux) |
| Windows SDK | 10.0.22621 |
| Visual Studio | ≥ 2019 16.4 (Desktop) |
| GCC / Clang | ≥ 13.0 / ≥ 12.0 |
| Game Client | 5.4.8 (18414), enUS locale |

## Quick Start

### 1. Get Binaries
Download from **Releases** (tested) or build from source:
```bash
cmake -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build --config RelWithDebInfo -j
```

### 2. Extract Game Data
From your 5.4.8 enUS client folder:
```
mapextractor.exe          → dbc/, maps/, cameras/
vmap4extractor.exe        → (intermediate)
vmap4assembler.exe Buildings vmaps  → vmaps/
mmaps_generator.exe       → mmaps/  (takes hours; bots need this)
```
Copy `dbc`, `maps`, `vmaps`, `mmaps`, `cameras` to one folder. Set `DataDir` in `worldserver.conf`.

### 3. Databases
Create four empty databases (`auth`, `characters`, `world`, `playerbots`), grant one user access to all, import the release `database.zip`:
```bash
mysql -u<user> -p auth       < auth.sql
mysql -u<user> -p characters < characters.sql
mysql -u<user> -p world      < world.sql
mysql -u<user> -p playerbots < playerbots.sql
```
Leave `Updates.EnableDatabases = 0` (default).

### 4. Configure
Copy `.conf.dist` → `.conf` and edit:
- `authserver.conf` — `LoginDatabaseInfo`
- `worldserver.conf` — DB connections, `DataDir`, `LogsDir`
- `playerbots.conf` — `AiPlayerbot.MinRandomBots`, `MaxRandomBots`, `RandomBotAccountCount`, `Enabled = 1`

### 5. Run
```
authserver
worldserver
```
First start with bots creates accounts/characters — let it finish. Create GM:
```
account create <name> <pass>
account set gmlevel <name> 3 -1
```
Realm address: `127.0.0.1` (change in `auth.realmlist` if needed).

## Upgrading Existing Install

1. Backup all four DBs (`mysqldump`)
2. Replace binaries, keep `.conf`, merge new keys from `.conf.dist`
3. Extract SQL sources (`Source code` zip or `sql-sources` from CI), set in `worldserver.conf`:
   ```
   Updates.EnableDatabases = 15
   SourceDirectory = <path-to-sql-sources>
   MySQLExecutable = mysql
   ```
4. Start `worldserver` once — updater applies missing updates
5. Check log: `>> Applied N queries` per DB, no errors

## Modules

Enable/disable in `worldserver.conf` under `Module.Load`:
```
mod_playerbots
mod_rndbot_sync
mod_selfservice
mod_hunter_pet_vendor
mod_skip_dk_starting_area
mod_skip_pandaren_starting_area
```

## Links

- **Releases** — https://github.com/Danz778/Pangate/releases
- **Issues** — https://github.com/Danz778/Pangate/issues

## License

GPL-3.0-or-later — see [COPYING.md](COPYING.md) and [NOTICE.md](NOTICE.md).

## Credits

Based on Legends of Azeroth Pandaria 5.4.8. See [THANKS.md](THANKS.md) for upstream authors.