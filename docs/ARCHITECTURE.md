# Forkline: Architecture

Owner: architect. Status: revised for phase 7, and brought up to the built sim (S1), the run code (R1, R2), the saves (S2), the run segments (L4), the Twist and run screens (U2), the rules alignment (G1), the run tuning (G3), the security fixes (S4, R4, S5) and the ceilings on stacked effects (S6, S7), 2026-10-25; then to the perk rule (G5, R5), the QA round 3 fixes (docs/reviews/qa-2026-10-26.md), the Fold5 frame times (V2) and the shot rework (commit a68c16c), 2026-10-26; then section 13 marked up to B5, with what is in progress or next, and brought up to the wave start save (QA 2026-10-27 m1), the shot polish and the release build (P2), 2026-10-27. Then change block A12 (section 14), 2026-10-27: the expansion to 8 regions, with its build plan at the end of section 13. Then A12 brought up to S8, A2, R6, S9, A3, V3, U4 and S10a, the V3 follow-up, and the Fold5 rerun (docs/render/perf-fold5-2026-10-27.md), with those steps and G6 marked done in section 13, 2026-10-27. Then A12 amended, 2026-10-28: the music setting, Restart and finger scrolling (3.5, 3.6, 3.8, 5.5, 7.4), the perf test's ratio rule (9.2), the Silhouettes lists (14.9), the doze, grower and tier rules (14.5, 14.7, 14.8), the wake pass (14.12), and a note on `no_lives_lost` (14.6). Then change block A13 (section 15), 2026-12-02: the second expansion to 16 regions, with six tiers, taller maps that scroll, tower damage, the level score, the Advanced run, custom maps and the scoreboards, and its build plan in 15.18. Sections 2 to 14 point to it with "A13". Then A13 amended (A13b), 2026-12-03: custom maps as docs/design/CUSTOM_MAPS.md asks (15.9), with the hard map rules in MapShape, and the build plan's S15, U14, L9, G10 and G11 (15.18). Then A13 amended again (A13c), 2026-12-03: docs/design/EXPANSION2.md's contract requests settled (15.19), tower damage as it designs it (15.5), hilltops and stepping stones (15.20), the 16 towers and 22 creatures and bosses in the data, the sim, the saves, the runs and the screens (15.21 to 15.25), and the build plan rewritten region by region (15.18). Then A13 amended again (A13d), 2026-12-03: the contract requests of that night's build and Bart's decisions of that day (15.26). Then A13 amended again (A13e), 2026-12-03: the contract requests of regions 12 to 16 (15.27). Then A13 amended again (A13f), 2026-12-04: run.json's `advanced.boss_pct` and the limit of 128 kept card effects, both already in the code (15.24, 15.28). Then A13 amended again (A13g), 2026-12-04: run.json's `advanced.strength_pct_by_tier`, an Advanced run's strength percent for each tier it lists from tier 5 on, already in the code (15.7, 15.24, 15.29).

This is the contract every agent builds against: folders and owners, ids and data files, every public class with its methods and data shapes, routing, saves, resume, orientation, outbound links, the performance budget, the tests, the build plans for phase 5 (section 11), phase 7 and the expansion (section 13), the expansion's changes (section 14), and the second expansion's changes with their build plan (section 15). Do not invent a public method that another area must call. If you need a change here, put it in your report for the DM.

Sources: docs/BRIEF.md, CLAUDE.md (with Bart's hard stop A decisions), docs/design/RULES.md and docs/art/NAMES.md, and for section 14 docs/design/EXPANSION.md and docs/art/EXPANSION_LOOK.md, and for section 15 Bart's requests of 2026-12-02 in CLAUDE.md, docs/design/PROGRESSION.md, docs/design/CUSTOM_MAPS.md, docs/design/EXPANSION2.md and docs/art/EXPANSION2_LOOK.md (drafts; Bart's decisions on them so far are in CLAUDE.md). RULES.md holds every game rule and number, and it wins over this document on every rule. If the two disagree, this document has a bug: report it. "RULES 7.3" means section 7.3 of RULES.md.

Parts marked (phase 7) belong to the roguelite mode, the daily challenge or Twists. They are built in phase 7, in the order of section 13.

## 0. Principles

1. **The rules are pure.** src/sim/ and src/run/ extend RefCounted only. No Node, no scene tree, no Input, no files, no real time and no floats in game state. The same inputs give the same result on every phone and on Windows.
2. **The sim resolves, the view follows.** Render and UI read sim state every frame and send player commands as method calls. They never write sim state.
3. **Data holds the numbers.** Towers, creatures, rules, levels, segments, wave packs, cards and the run plan are JSON files under data/, checked field by field on load.
4. **Ids are stable, names are text.** Code, tests and saves use ids. Every name a player reads lives in a data file (2.1), so a rename changes text only.
5. **One composition root, no autoloads.** The App creates every service once and passes it down with `setup()` calls. project.godot gets no autoload and no input map entries.
6. **Files in one place.** In the game, only src/save/ opens data and save files, and everything it reads goes through the JSON parser and a field by field check. About also reads LICENSE, NOTICE and src/theme/fonts/OFL.txt as plain text. Scenes and the font come in with `preload`. Nothing calls `load()`.
7. **Statically typed GDScript.** Every variable, parameter and return value has a type. After adding or renaming a `class_name`, run `godot --headless --path . --import`.

## 1. Folders and owners

The ownership table in CLAUDE.md is the source. This is the same layout, with what each folder holds.

```
forkline/
  project.godot, LICENSE, NOTICE, README.md, CLAUDE.md    DM
  scenes/main.tscn                                        DM: only an instance of scenes/ui/app.tscn
  scenes/ui/, src/ui/                                     ui-engineer: every screen, the HUD, input, layout, the App glue in src/ui/app.gd
  src/sim/                                                sim-engineer: the rules engine
  src/save/                                               sim-engineer: data loading and every save file
  src/run/                                                roguelite-engineer: runs, drafts, the daily (phase 7)
  src/render/, shaders/                                   render-engineer
  src/audio/                                              audio-engineer
  src/theme/                                              art-director: tokens, silhouettes, map art, UI theme, wordmark, icon art
  src/theme/fonts/                                        art-director: Outfit[wght].ttf and OFL.txt, unmodified
  data/stats/                                             game-designer: towers.json, enemies.json, rules.json
  data/levels/                                            level-designer: campaign.json and one file per level
  data/segments/                                          level-designer: run map segments and wave packs (phase 7)
  data/cards/, data/runs/                                 roguelite-engineer (phase 7)
  icons/, tools/icon/                                     art-director: launcher icon PNGs and the tool that draws them
  tools/balance/, docs/balance/                           balance-analyst
  tools/store/, scripts/, export_presets.cfg              release-engineer
  tests/<area>/                                           that area's owner (section 10); tests/project/ is the DM's
  docs/                                                   as in CLAUDE.md; docs/ASSETS.md stays with the DM
```

### 1.1 Who may use what

- src/sim/ and src/theme/ use nothing outside Godot's core types.
- src/run/ uses src/sim/.
- src/save/ uses src/sim/ and src/run/.
- src/render/ uses src/sim/ (read only) and src/theme/.
- src/audio/ uses only the event names of src/sim/.
- src/ui/ uses everything.
- tools/balance/ uses src/save/, src/run/ and src/sim/. tools/icon/ and tools/store/ use src/theme/.
- Nothing lower uses anything higher, so there are no cycles. tools/ code uses preload and adds no class names.

## 2. Ids, data model and data files

### 2.1 Units, ids and text

- **Time** in data: milliseconds, a multiple of 50 (one tick). Every RULES.md time is a multiple of 0.1 s, so it fits.
- **Distance, range, reach and radius** in data: hundredths of a tile. 250 is two and a half tiles.
- **Speed** in data: hundredths of a tile per second. 100 is one tile a second.
- **Percent and strength**: whole numbers. 30 means 30 percent.
- **Gold, health, damage, armor, lives, counts**: whole numbers.
- Every number is a JSON number with no fraction part. Godot's JSON parser returns every number as a float, so a check accepts 2 and 2.0 and refuses 1.5, NaN, infinity and anything out of range.
- **Ids**: 1 to 32 characters of `a` to `z`, `0` to `9` and `_`, starting with a letter. Unique within their kind. StringName in code. Players never see an id. An id never changes once it is in a data file, because saves store ids.
- **Display text** (names, plurals, info lines, hints, Twist and card text): printable ASCII, no tabs or line breaks. Names at most 24 characters, other text at most 80. Every data and save file is plain ASCII. Data text always shows in a Label, never as BBCode.
- **Where display text lives.** Only in these data fields:
  - towers and tier 3 paths: data/stats/towers.json `name`, `plural`, `info`;
  - creatures and bosses: data/stats/enemies.json `name`, `info`;
  - regions: data/levels/campaign.json `name`;
  - levels: data/levels/<id>.json `name`, `hint.text`, `twist.name`, `twist.text`;
  - cards (phase 7): data/cards/cards.json `name`, `text`.

  Fixed UI text in src/ui/ (buttons, messages, the star rule sentences in 2.7) never names a tower, path, creature, boss, region, level or card. It takes those names from the data. Level numbers such as 1-3 come from the campaign order, and entrance letters A to D from entrance numbers 1 to 4. Tests compare ids, never names. A rename changes those data fields and RULES.md, and nothing else.
- **Cells** in JSON are `[column, row]`. Column 0 is the left, row 0 the top. In code a cell is a Vector2i(column, row).

### 2.2 Ids

These ids are fixed. They come from docs/art/NAMES.md, and src/theme/ already uses them. NAMES.md proposes the display names. The agreed names go into the data fields above. An id stays the same even when its name changes, so `prize_pumpkin`, `giant_bow` and `star_bloom` stay whatever their final names are.

| Kind | Ids |
|---|---|
| Towers (RULES 5) | `sling_post`, `pumpkin_catapult`, `lullaby_bell`, `longbow_loft`, `firework_tower`, `bakery` |
| Tier 3 paths, spec 0 then spec 1 | `sling_post`: `quickshot`, `stone_sling`. `pumpkin_catapult`: `prize_pumpkin`, `jam_pot`. `lullaby_bell`: `hush_bell`, `night_bell`. `longbow_loft`: `giant_bow`, `triple_bow`. `firework_tower`: `star_bloom`, `skyrocket`. `bakery`: `grand_oven`, `spice_kitchen` |
| Creatures (RULES 6.1) | `scamp`, `pip`, `skitter`, `flitter`, `shellback`, `bubbler`, `puffball`, `puff`, `mender`, `gatecrasher`, `dusk_moth` |
| Bosses (RULES 6.3) | `grumblesack`, `ironshell`, `moon_moth`, `old_tusk` |
| Regions (RULES 12.1) | `lantern_hill`, `millbrook`, `willow_fen`, `moonspire_keep` |
| Levels (RULES 12.3) | `r1_l1` to `r1_l6`, `r2_l1` to `r2_l6`, `r3_l1` to `r3_l6`, `r4_l1` to `r4_l6`. Level 2-3 is `r2_l3`. |
| Cards (phase 7) | The RULES.md card name in id form, for example `spare_gate`, `crowded_night`. Tower cards have no RULES name: `tower_` plus the tower id, for example `tower_bakery`. The full list is in 2.11. |
| Run plan and segments (phase 7) | Segment ids are the level designer's, in the same id form, one per file. The assembled run map has the level id `run`. |
| Expansion (A12) | The ids of 14.1 |
| Second expansion (A13) | The ids of 15.1 |

One style for every kind: the NAMES.md name in id form, so a region is `lantern_hill`, never `region_1`. Levels are the one exception: `r1_l1` style ids give a level's place in the campaign, because level names are display text that may still change.

Spec order is the order of the RULES.md tier tables: spec 0 is the first tier 3 row. towers.json, `Silhouettes` and saves use the same order.

### 2.3 The map grid

Every map is a grid of 7 columns and 8 to 13 rows (Bart, hard stop A; RULES 3.1). A13 allows up to 20 rows (15.3). Rows are strings of 7 characters:

| Char | Cell | Rules |
|---|---|---|
| `.` | scenery | Nothing happens here. |
| `#` | road | |
| `G` | road with a gate socket | |
| `o` | build spot | One tower per spot. |
| `1` to `4` | entrance 1 to 4 | A road cell on the map edge. Numbered from 1 with no gaps. Players see A to D. |
| `B` | base | A road cell. Exactly one per map. |

Checked on load:

- Road cells are `#`, `G`, `1` to `4` and `B`, and since A12 the feature characters `T`, `X`, `^`, `v`, `<`, `>`, `P` and `Q` (14.2). Orthogonal neighbors that are both road cells are joined, except where bridges and slides say otherwise (14.3). Diagonal neighbors never are.
- No 2 x 2 block of road cells, so roads are one tile wide (RULES 3.3).
- 1 to 4 entrances. At most 24 build spots (32 from A13, 15.3) and 8 sockets.
- With no gates placed, every entrance reaches the base. With only a Twist's fixed gates closed, every entrance still reaches it.

The sim moves walkers along the cell centers. The render draws roads as smooth bands through those centers with round turns (`MapArt`, 3.9), and may draw walkers on the same curves.

### 2.4 Level files: data/levels/<id>.json (level-designer)

```json
{
  "format": 1,
  "id": "r1_l2",
  "name": "The Fork",
  "grid": [
    "...1...",
    "o..#..o",
    ".#####.",
    ".G.o.#.",
    ".#...#.",
    ".#.o.G.",
    ".#...#.",
    ".#.o.#.",
    ".#####.",
    "..oBo.."
  ],
  "start_gold": 250,
  "gates": 1,
  "strength": 100,
  "towers": ["sling_post", "pumpkin_catapult"],
  "star3": {"kind": "towers_at_most", "value": 4},
  "hint": {"text": "Drop the gate on a road. The line shows their new way.", "cell": [1, 3]},
  "waves": [
    {"groups": [{"enemy": "scamp", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1000}]},
    {"strength": 110, "groups": [{"enemy": "scamp", "count": 8, "entrance": 1, "at_ms": 0, "every_ms": 800}]}
  ],
  "twist": {"name": "Stuck Gate", "text": "The gate is stuck on its socket.",
            "effects": [{"type": "fixed_gates", "cells": [[5, 5]]}]}
}
```

The map and waves are placeholders. Both branches are 13 steps long, so with no gate placed the tie break (4.3) sends walkers west, down the left road.

| Field | Type | Limits | Notes |
|---|---|---|---|
| format | int | 1 | |
| id | id | equals the file name | 2.2. GameData checks this, because `LevelData.check` never sees the file name. |
| name | text | 1 to 24 characters | |
| grid | array of strings | 8 to 13 rows of 7 characters (8 to 20 from A13) | 2.3. On a 13 row map the last row is all `.` (the dock rule below). |
| start_gold | int | 0 to 100,000 | Normal. Twists and Relaxed change it in `Battle.create` (3.1). |
| gates | int | 0 to 3, and at most the socket count | RULES 7.1 |
| strength | int | 50 to 1,000 | Every wave's strength unless the wave sets its own. RULES 6.4 |
| towers | array of tower ids | 1 to 10 (A12), 1 to 32 (A13, 15.11), no repeats | The towers this level offers. RULES 12.2 |
| star3 | object | 2.7 | Star 3. Stars 1 and 2 are the same on every level. |
| hint | object, optional | `text` 1 to 80 characters, plus at most one of `cell` (inside the map) or `button` (`"call"`, the next wave button) | RULES 9.6, 12.4 |
| waves | array | 1 to 40 waves | |
| waves[].strength | int, optional | 50 to 1,000 | |
| waves[].groups | array | 1 to 8 groups | In spawn order |
| group.enemy | creature id | in enemies.json | |
| group.count | int | 1 to 200 | |
| group.entrance | int | 1 to the number of entrances | |
| group.at_ms | int | 0 to 600,000, multiple of 50 | First spawn, after the wave starts |
| group.every_ms | int | 50 to 60,000, multiple of 50 | Gap between two spawns of this group |
| twist | object, optional | `name` 1 to 24 characters, `text` 1 to 80, `effects` 1 or 2 Twist effects (2.8) | RULES 13 (phase 7) |
| top_tier | int, optional (A13) | 3 to 6, default 3 | 15.2 |
| tower_damage | bool, optional (A13) | default false | 15.5 |

Spawn bound: one wave, with its Twist applied, spawns at most 120 creatures, counting `split_count` for each splitter (RULES 12.5). Boss releases depend on play, so the bots measure them (9.1).

Saved levels: `Battle.from_data` also bounds what a saved level's waves can bring. The creatures that summon and the creatures that heal that can be on the map at once stay within `MAX_SUMMONERS` (8) and `MAX_HEALERS` (40) (5.6), and since A12 the creatures that wake within `MAX_WAKERS` (40) (14.7). Real levels stay far below: their two largest waves hold at most 2 summoners and 12 healers. A saved level is still matched to the bundled one only by its id.

Map height and the dock (7.4, settled 2026-10-24): waves need no shape limit for the portrait dock. A build phase whose open wave preview would cover the map starts with the preview folded into its one line strip. On the Fold5 cover that strip still covers part of the bottom row of a 13 row map, so **the bottom row of a 13 row map is scenery only**: no road, spot, socket, entrance or home. tests/levels checks it for every level file, and for run maps through their bottom segments (2.9). Maps of 8 to 12 rows have no such rule. This is a level design rule, not a load check, so `LevelData.check` does not change.

### 2.5 Campaign order: data/levels/campaign.json (level-designer)

```json
{"format": 1, "regions": [
  {"id": "lantern_hill", "name": "Lantern Hill", "levels": ["r1_l1", "r1_l2", "r1_l3", "r1_l4", "r1_l5", "r1_l6"]}
]}
```

Regions and levels in play order. Every listed level exists, and every level file is listed exactly once. The last level of a region is its boss level. The unlock rules are RULES 16, with the star counts in rules.json.

### 2.6 Stats: data/stats/ (game-designer)

Every number comes from RULES 4 to 6. Unknown keys are errors (they catch typos). A missing optional field is 0, false or empty, except `targets`, which is 1. The limits in the tables below are what `Catalog.check` enforces. They are sanity bounds far from any real number, so a typo fails the load instead of breaking a battle. Every time is a multiple of 50 ms.

`towers.json`:

```json
{"format": 1, "towers": [
  {"id": "sling_post", "name": "Sling Post", "plural": "Sling Posts",
   "info": "Quick pebbles at one target. Hits flyers too. Armor blunts it.",
   "kind": "attack",
   "tiers": [
     {"cost": 100, "reach": 250, "hits": "both", "damage": 6, "reload_ms": 500},
     {"cost": 110, "reach": 300, "hits": "both", "damage": 8, "reload_ms": 400}
   ],
   "specs": [
     {"id": "quickshot", "name": "Quickshot", "info": "Fires twice as fast.",
      "cost": 200, "reach": 300, "hits": "both", "damage": 8, "reload_ms": 200},
     {"id": "stone_sling", "name": "Stone Sling", "info": "Big stones that get through armor.",
      "cost": 200, "reach": 300, "hits": "both", "damage": 20, "reload_ms": 500}
   ]}
]}
```

- towers.json holds 1 to 32 towers. A tower has `id`, `name`, `plural` (for the star line "Build no ..."), `info`, `kind` (`attack`, `slow` for the Bell, `boost` for the Bakery, and since A12 `fright` for the Scarecrow), `tiers` (exactly 2: the build, then the tier 2 upgrade) and `specs` (exactly 2 tier 3 paths, spec 0 first, each with `id`, `name` and `info` plus a stat block). `cost` is the price of that step. Path ids are unique across all towers.
- Stat block fields. A field is required for the kinds listed unless it says optional. A field outside its kinds is an unknown key.

| Field | Kinds | Limits | Meaning | RULES |
|---|---|---|---|---|
| cost | all | 10 to 100,000, a multiple of 10 | Price | 4.6 |
| reach | all | 1 to 1,000 | Range, Bell ring or Bakery reach | 5.2, 5.5, 5.8 |
| hits | attack, slow | `ground`, `air` or `both` | What it hits, or what a Bell slows | 5.1, 6.5 |
| damage | attack | 1 to 100,000 | Per hit | 5.2 |
| reload_ms | attack | 50 to 60,000 | The reload time | 5.2 |
| splash | attack, optional | 0 to 500 | Splash radius, 0 for one target | 8.4 |
| targets | attack, optional | 1 to 3 | Creatures per shot | 8.2 |
| pierce | attack, optional | true or false | true: ignores armor | 8.3 |
| slow_pct, slow_ms | slow; attack, optional | 1 to 90, and 50 to 60,000. Both or neither. | The slow given, with this much time left: a Bell gives it every tick, a Jam Pot to each walker it damages | 8.5 |
| boost_pct | boost | 0 to 500 | Attack rate added to attacking towers in reach | 8.6 |
| boost_damage | boost, optional | 0 to 1,000 | Damage added to attacking towers in reach | 8.6 |

A12 adds `fright_pct`, `fright_ms`, `pulse`, `line` and `lure_ms`, with their checks (14.4). A13 adds `high_tiers` (tiers 4 to 6) and `health` (15.2, 15.5).

`enemies.json` holds 1 to 64 creatures and bosses (A13: 1 to 128, and `tower_attack`, 15.5 and 15.11):

```json
{"format": 1, "enemies": [
  {"id": "scamp", "name": "Scamp", "info": "A small night creature. Each one that gets through costs a life.",
   "health": 40, "armor": 0, "speed": 100, "lives": 1, "bounty": 5},
  {"id": "grumblesack", "name": "Grumblesack", "info": "Huge and slow. Drops 2 Scamps every 6 seconds.",
   "health": 2000, "armor": 0, "speed": 40, "lives": 20, "bounty": 100, "boss": true,
   "summon": {"enemy": "scamp", "count": 2, "every_ms": 6000, "gap_ms": 300}}
]}
```

| Field | Limits | Meaning | RULES |
|---|---|---|---|
| id, name, info | | | 6.6 |
| health, armor, speed, lives, bounty | health 1 to 1,000,000; armor 0 to 1,000; speed 1 to 1,000; lives 1 to 1,000; bounty 1 to 100,000 | Numbers at strength 100 | 6.1, 6.3 |
| flying | | A flyer (4.6) | 6.5 |
| boss | | A boss. It comes only in a final wave. | 6.3 |
| bubble | | Starts with its bubble up. The bubble comes back `bubble_ms` (rules.json) after it pops. | 6.2 |
| heal, heal_reach, heal_ms | 1 to 10,000; 1 to 1,000; 50 to 600,000. All three or none. | Every `heal_ms`, the first time `heal_ms` after it appears, every other creature within `heal_reach` gains `heal` (at strength 100), up to its max health | 6.2 |
| split_into, split_count, split_gap_ms | a creature id; 1 to 10; 50 to 60,000. All three or none. | Released where it is defeated: the first in the spawn step of the next tick, then one every `split_gap_ms` | 6.2 |
| break_ms | 50 to 600,000 | A gate breaker (4.5) | 7.7 |
| summon | `count` 1 to 20, `every_ms` 50 to 600,000, `gap_ms` 50 to 60,000 | `{"enemy", "count", "every_ms", "gap_ms"}`: the first time `every_ms` after it appears, then every `every_ms`, `count` creatures `gap_ms` apart | 6.3 |
| speed_up | `at_pct` 1 to 10 values, each 1 to 99 and lower than the one before; `add` 1 to 1,000 | `{"at_pct": [75, 50, 25], "add": 10}`: the first time health falls to each percent, speed rises by `add` from the next tick | 6.3 |
| release | `at_pct` 1 to 99, `count` 1 to 20, `gap_ms` 50 to 60,000 | `{"at_pct": 50, "enemy", "count", "gap_ms"}`: once, starting on the next tick, even if the same hit defeats it | 6.3 |

Release checks: the creature named by `split_into`, `summon.enemy` or `release.enemy` exists, is not the releaser itself and is not a boss. It has no `split_into`, `summon` or `release` of its own, so releases never chain. A flyer releases only flyers, because a released walker starts on its releaser's road step (RULES 6.2). Since A12 a gate breaker releases only flyers too, by split, summon and release alike (S9): it walks the route with no gates (4.5), where a released walker could find no open way on. A summoned creature has no `heal`: summons come for as long as the boss lives, so a save could not bound the healers they bring. A12 adds the creature fields of 14.4, and a summoned creature has no `wake_reach` either.

`rules.json`, every key required:

```json
{"format": 1,
 "start_lives": 20, "relaxed_lives_pct": 200, "relaxed_gold_pct": 150,
 "refund_pct": 70, "early_bonus_pct": 50, "clear_bonus": 20, "clear_bonus_per_wave": 5,
 "star2_lives": 15, "max_waves_running": 2, "max_gates": 3, "bubble_ms": 2000,
 "region_stars": [0, 6, 12, 18], "run_stars": 12}
```

| Key | Limits | Rule | RULES |
|---|---|---|---|
| start_lives, relaxed_lives_pct | 1 to 1,000; 100 to 1,000 | Lives in the campaign and runs. Relaxed doubles them. | 4.4, 11 |
| relaxed_gold_pct | 100 to 1,000 | Relaxed starting gold: Normal times 150 / 100, rounded up to a multiple of 10 | 11 |
| refund_pct | 0 to 100 | Refund for every purchase not made in the current build phase, rounded down | 4.6 |
| early_bonus_pct | 0 to 100 | Early call bonus: this percent of the bounty of the newest wave's creatures still on the map, rounded up | 4.9 |
| clear_bonus, clear_bonus_per_wave | 0 to 10,000; 0 to 1,000 | Clear bonus: (20 + 5 x wave number) x strength / 100, rounded half up | 4.5 |
| star2_lives | 1 to `start_lives` | Star 2 | 10.2 |
| max_waves_running | 1 to 10 | Waves on the map at once | 4.9 |
| max_gates | 0 to 8 | Most gates a level or run gives | 7.1, 14.5 |
| bubble_ms | 50 to 60,000 | Time until a bubble comes back | 6.2 |
| region_stars | 1 to 8 values (1 to 16 from A13), each 0 to 1,000 and never lower than the one before | Stars each region needs, with the previous region's last level cleared | 16 |
| run_stars | 0 to 1,000 | Stars that open the roguelite and the daily | 16 |

A13 adds `repair_pct` (15.5), `score_life_pct` and `score_relaxed_pct` (15.6).

### 2.7 Star rules (RULES 10)

- Star 1: win, on Normal or Relaxed.
- Star 2: win on Normal with at least `star2_lives` lives left. The UI writes "Keep 15 lives."
- Star 3: win on Normal while meeting the level's `star3` challenge.
- A Relaxed win earns star 1 only. Each star is kept for good once earned, and the three can come from different wins. Twists have no stars: a Twist win only marks that Twist cleared.

`star3` kinds. The UI builds each sentence from the kind, the number and the tower's `plural`:

| kind | Field | Sentence | Met when |
|---|---|---|---|
| `no_lives_lost` | none | Lose no lives. | Lives at the win equal the starting lives. |
| `towers_at_most` | `value` | Have at most N towers. | The towers on the map were never more than N. Bells and Bakeries count. |
| `tower_ban` | `tower` | Build no (plural). | That tower was never built. |
| `gates_at_most` | `value`, 0 to 3 | Use at most N gates. At 0: Use no gates. | At the start of every wave, at most N gates were placed. |
| `tier_at_most` | `value`, 1 or 2 (A13: 1 to one below the level's top tier, 15.2) | At 1: Upgrade no towers. At 2: No tower above tier 2. (Bart, hard stop B) | No tower went above tier N. |
| `early_calls_at_least` | `value` | Call N waves early. | At least N waves were called early. |
| `kinds_at_most` | `value` | Use at most N kinds of tower. | At most N tower types were built. |
| `gates_whole` | none | Use every gate and keep them whole. | At the start of every wave every gate was placed, and no gate broke. |

`value` is 0 to 100. RULES 10.3 also asks every challenge to leave two kinds of attacking tower usable. tests/levels/ checks that.

**Stars during play** (phase 7, FUN_REVIEW_R1 item 2, approved at hard stop B). Only in a campaign level that is not a Twist; runs, dailies and Twists have no stars.

- The Pause menu (where a resumed game also opens) shows the three star lines. A line says "Earned" when Progress already holds that star for the level, else "Not yet" while `Battle.stars_possible()` (3.1) still has its bit, else "Lost". A lost line is struck through and says "Lost", so it never relies on color. On Relaxed, lines 2 and 3 say "Normal only" unless already earned, and are not struck through (RULES 10.6).
- The UI warns before a tap that would lose star 3, as the Upgrade button already does: in the build panel for a tower where `Battle.loses_star3(&"build", tower)` is true (a tower over the limit, a banned tower, a kind over the limit), on an upgrade where `loses_star3(&"upgrade", &"", tier)` is true, and in the gate message when placing a gate where `loses_star3(&"gate")` is true. A gate loses the star only if a wave starts with it placed, and the message says so. Warnings show only on Normal and only while star 3 is not already earned. These queries replace the UI's own tier check, which misses a tower that went above the cap and was then sold.

### 2.8 Effects: Twists and cards

A Twist or a card is a list of effects. Each effect is an object with a `type` from this closed list and exactly the fields shown. The sim implements each type once.

Uses: **Twist** effects last the whole level. **card** effects last the rest of the run, or change the state once where the table says instant. **risk** effects (the effects of a risk card) wait for the next wave that starts and change only that wave. At most one risk card waits at a time.

Which creatures an effect reaches: a Twist's creature effects reach every creature of every wave, bosses and released creatures (Puffs, boss summons and releases) included. A risk card's creature effects reach every creature of the wave it changes, that wave's released creatures included. `count_pct` changes only the counts of the wave's own groups in the level or pack data. Groups added by `add_group` keep the count their card states, and releases keep their data counts (RULES 13, 14.5).

| type | Fields | Use | What it does | RULES |
|---|---|---|---|---|
| `start_gold_pct` | pct | Twist | Starting gold times pct / 100, rounded down to a multiple of 10 | 13 |
| `set_lives` | lives | Twist | Normal starting lives | 13 |
| `set_gates` | count | Twist | The gates the level gives, 0 to `max_gates` | 13 |
| `fixed_gates` | cells | Twist | Gates start on these sockets. They cannot be moved or removed, and each one comes out of the level's gates. | 13 |
| `ban_tower` | tower | Twist | The tower cannot be built | 13 |
| `tier_cap` | tier (1 or 2; 1 to 5 from A13, 15.2) | Twist | No tower can go above this tier | 13 |
| `no_selling` | none | Twist | Towers cannot be sold | 13 |
| `count_pct` | pct, flyers, last_wave | Twist, risk | Group counts times pct / 100, rounded up. Only the wave's own groups; never an `add_group` group. `flyers` true: groups of flyers only. `last_wave` true: the final wave only; a risk card always has false. | 13, 14.5 |
| `health_pct` | pct | risk | Max health times pct / 100, rounded half up, after strength | 14.5, 14.6 |
| `speed_pct` | pct | Twist, risk | Speed times pct / 100 | 13, 14.5 |
| `armor_add` | amount | Twist | Armor plus amount | 13 |
| `all_bubbles` | none | Twist | Every creature starts with a bubble, which comes back as a Bubbler's does | 13 |
| `break_ms` | enemy, ms | Twist | That creature breaks gates in ms. It must already break gates (`break_ms` in enemies.json). | 13 |
| `gates_open` | none | risk | From the start of that wave until the next build phase, gates block nothing and cannot be broken | 14.5 |
| `add_group` | enemy, count, entrance, at_ms, every_ms, after_last | risk | One more group, after the wave's own groups in spawn and preview order, belonging to that wave. `after_last` true: at_ms counts from the largest `at_ms` among the wave's own groups. The entrance must exist on the map: `add_effects` refuses the effects with `&"bad_effect"` otherwise, so cards.json uses entrance 1 (2.11). | 14.5, 14.6 |
| `reward_gold` | amount | risk | Times that wave's strength / 100, rounded half up. Paid with that wave's clear bonus and counted in its `wave_cleared` event's `gold`. `clear_bonus_pct` does not change it. Nothing is paid if the game ends before that wave is cleared. | 14.5 |
| `add_tower` | tower | card | The tower can be built | 14.5 |
| `tower_add` | tower, stat, amount | card | Adds to that stat of every tier and path of the tower. stat: `damage`, `reload_ms`, `reach`, `splash`, `slow_pct`, `targets`, `boost_pct` or `boost_damage` | 14.5, 14.6 |
| `tower_pct` | tower, stat, pct | card | That stat times pct / 100, rounded half up. stat: `damage` or `reload_ms` | 14.5, 14.6 |
| `tower_hits_air` | tower | card | The tower also hits or slows flyers | 14.6 |
| `bounty_pct` | pct | card | Bounties times pct / 100, rounded half up. The early call bonus is worked out from these bounties. | 14.5 |
| `clear_bonus_pct` | pct | card | Clear bonuses times pct / 100, rounded half up | 14.5 |
| `refund_pct` | pct | card | Replaces rules.json `refund_pct`. pct is 1 to 100, so selling never pays a profit. | 14.5 |
| `cost_add` | build, upgrade | card | Added to every build price and every upgrade price, never below 10 | 14.6 |
| `interest` | pct, max | card | When each build phase begins, after the clear bonus, gain pct of the gold held, rounded down, at most max. The `interest` event (3.1) reports the gain. | 14.6 |
| `gates_stay` | none | card | Each time a wave starts, every placed gate becomes fixed (RULES 14.6) | 14.6 |
| `add_gates` | count | card, instant | Gain gates, never more than `max_gates` placed and in hand together | 14.5, 14.6 |
| `add_gold` | amount, per_wave | card, instant | Gain amount plus per_wave for each wave cleared so far | 14.5 |
| `add_lives` | amount | card, instant | Gain lives, never above the battle's starting lives (`start_lives`). A gain never lowers lives. | 4.4, 14.5 |

- Order: a Twist's start effects come before Relaxed (RULES 11). Tower stats: the data, then every `tower_add`, then every `tower_pct`, then Bakery boosts on top (RULES 8.7). Creatures: the data, then strength, then effects, each step rounded by its own rule.
- Floors after card effects: price at least 10, reach at least 1, reload at least 50 ms, damage at least 1 on a tower that deals damage, splash at least 0, targets at least 1, a slow from 1 to 90 percent on a stat block that has a slow (a card never adds a slow to one that has none), boosts at least 0. There are no rule ceilings beyond the slow's 90 percent, so Volley gives a Triple Bow 4 targets. A12 keeps splash at 0 and targets at 1 where 14.4 allows no other value. The far ceilings of 5.6 refuse a card rather than clamp it: `add_effects` returns `&"bad_effect"` for a card that would take a tower stat, a gold gain or the next wave past one (3.1).
- Instant effects change the state once and are not kept, so a restore never applies them twice. Every other effect is kept by the battle and saved with it.
- Checks (`Modifiers.check`): a list holds at most 128 effects (`Modifiers.MAX_KEPT`, A13f), and each use holds fewer by its own rules: a Twist at most 8 and a risk card at most 8 (3.1, 5.6), a card 1 to 3 (2.11); the type is known and allowed for its use; the fields are exact; every id exists; pct is 1 to 1,000, except `refund_pct`, which is 1 to 100; counts are 1 to 200, except `set_gates` count, which is 0 to `max_gates` (the No Gates Twist gives 0); `set_lives` is 1 to 1,000; entrances are 1 to 4; times are multiples of 50 up to 600,000; `add_gold` `amount` and `per_wave`, `add_lives` `amount`, `reward_gold` `amount` and `interest` `max` are whole numbers from 0 to 1,000: a negative value is refused when it is loaded or picked, not counted as 0 (2026-10-24); every other number is -1,000 to 1,000; a `break_ms` creature already breaks gates (phase 7). `LevelData.check` also checks that `fixed_gates` cells are sockets of that level, that there are no more of them than the level gives, and that they do not seal. `RunData.check` adds the card rules of 2.11.

The Twists of RULES 13 as effects. The level designer writes them into each level's `twist`, with `name` and `text` from RULES 13:

| Twist | Levels | effects |
|---|---|---|
| Thin Purse | 1-1, 4-1 | `start_gold_pct` 50 |
| Stuck Gate, Stuck Gates | 1-2, 2-6 | `fixed_gates` with one cell (1-2) or two cells (2-6), sockets the level designer picks |
| Tier 2 Cap | 1-3, 3-5 | `tier_cap` 2 |
| No Catapults, No Bells, No Fireworks, No Longbows | 1-4 and 3-2, 2-2, 3-1, 4-2 | `ban_tower` `pumpkin_catapult`, `lullaby_bell`, `firework_tower`, `longbow_loft` |
| Twice the Wings | 1-5, 3-4 | `count_pct` 200, flyers true, last_wave false |
| Double Trouble | 1-6, 3-6, 4-6 | `count_pct` 200, flyers false, last_wave true |
| Hurry | 2-1 | `speed_pct` 120 |
| Thick Shells | 2-3 | `armor_add` 2 |
| No Gates, One Gate | 2-4, 3-3 | `set_gates` 0, `set_gates` 1 |
| Bubble Night | 2-5 | `all_bubbles` |
| Quick Crashers | 4-3 | `break_ms` `gatecrasher` 2000 |
| No Selling | 4-4 | `no_selling` |
| Five Lives | 4-5 | `set_lives` 5 |

Level 1-3's Twist is Tier 2 Cap, with the same name and text as 3-5's: "No tower can go above tier 2." It replaces No Upgrades (DM, 2026-10-24).

### 2.9 Segments and wave packs: data/segments/ (level-designer, phase 7)

A run map is three hand-built segments stacked: top, middle and bottom (RULES 14.2).

```json
{"format": 1, "id": "mid_split", "kind": "middle", "grid": [
  "...#...",
  ".#####.",
  ".G.o.#.",
  ".#####.",
  "...#..."
]}
```

Segments, one file each, data/segments/<id>.json:

- Keys exactly `format` (1), `id` (equals the file name), `kind` and `grid`. `kind` is `top`, `middle` or `bottom`. The grid has the row count run.json sets for its kind (2.10), 7 characters a row, in the characters of 2.3.
- A top segment holds 1 or 2 entrances, `1` then `2`, each on its top row or on column 0 or 6. Middle and bottom segments hold no entrance. A bottom segment holds exactly one `B`; the others hold none.
- **A bottom segment's last row is all `.`** while run.json's `rows` add up to 13, as RULES 14.2 sets them, because a 13 row map keeps its bottom row scenery only (2.4, 7.4).
- No segment holds a 2 x 2 block of road on its own.
- Ports: the columns of the road cells on a top or middle segment's bottom row (its bottom ports), and on a middle or bottom segment's top row (its top ports). On those rows no two road cells are side by side, so a seam never makes a 2 x 2 block. Each of those rows has at least one road cell.
- A segment fits under another when its top ports equal the other's bottom ports, as sets of columns.
- Coverage: there is at least one segment of each kind, every top segment has at least one middle that fits under it, and every middle that fits under some top has at least one bottom that fits under it.
- Valid stacks (since A12 at every tier, 14.8): every stack of a top, a middle that fits under it and a bottom that fits under that middle, assembled as in 3.4, passes `LevelData.check` and has its spots and sockets within run.json's `spots` and `sockets`. So every pick MapAssembler can make is valid. tests/levels/ checks every stack. `RunData.check` checks everything else in this list at load.
- data/segments/index.json lists every segment file: `{"format": 1, "segments": ["top_twin", "mid_split"]}`, 1 to 256 ids, no repeats. Its order is the order MapAssembler picks from. The game loads only listed files, and tests/levels/ checks that every file in the folder is listed.

The Bakery spot (RULES 14.2): **every stack has a build spot with at least 3 other build spots among its eight neighbors**, so a Bakery there reaches 3 towers. tests/levels/ checks every stack. Like the 13 row rule (2.4), this is a level design rule, not a load check, so `RunData.check` does not change.

Wave packs, data/segments/packs.json (RULES 14.3): `{"format": 1, "packs": [{"id": "band1_scamps", "band": 1, "boss": "", "waves": []}]}`.

- 1 to 256 packs, ids unique. Keys exactly `id`, `band` (1 to 6), `boss` and `waves`. Its order is the order MapAssembler picks from.
- `waves`: exactly 3 waves in the level wave shape of 2.4. A band 6 pack's third wave, its boss wave, has a `strength` (50 to 1,000), required there and allowed on no other pack wave (RULES 14.3). Entrances are 1 or 2; entrance 2 means entrance 1 on a map with one entrance.
- Creatures: a band b pack uses only the creatures that bands 1 to b add (run.json `bands`, 2.10), never a boss except its own, and never `puff` as a group. Band 1 packs' first wave holds only `scamp` (RULES 14.3).
- Bands 1 to 5: `boss` is `""`. Band 6: `boss` is a boss id, and that boss comes only in the pack's third wave, as one group of count 1, with any escort.
- Each band has at least 4 packs (since A12, 4 of tier 0, 14.8), and each boss in enemies.json has at least one band 6 pack.
- Spawn bound: each pack wave spawns at most 120 creatures (2.4, counting `split_count`) with no risk card and with each risk card of cards.json applied in turn. A band 6 pack's third wave, the boss wave, never gets a risk card (3.4), so it is checked without one.
- New creatures (RULES 14.3): for every choice of one pack per band (band 6: every pack), reading waves 1 to 18 in order, a creature the run has not shown yet comes in the wave's first group, no group of that wave starts before it, and no wave brings two such creatures. tests/levels/ checks every choice. The simple way to pass: make every band b pack show every creature that band b adds. Since A12 the check runs at every tier, with the rule of RULES 14.3 for creatures of tiers 1 to 4 (14.13).
- `RunData.check` checks every rule in this list at load except the new creature rule, which only tests/levels/ checks.

### 2.10 The run plan: data/runs/run.json (roguelite-engineer, phase 7)

```json
{"format": 1, "strength_start": 100, "strength_step": 10,
 "start_gold": 300, "gates": 1, "towers": ["sling_post"],
 "rows": {"top": 4, "middle": 5, "bottom": 4}, "spots": [11, 12], "sockets": [2, 5],
 "bands": [["scamp", "pip"], ["skitter", "flitter", "shellback"], ["bubbler", "puffball"],
           ["mender", "dusk_moth"], ["gatecrasher"], []],
 "weights": {"tower": 30, "perk": 25, "gate": 10, "economy": 20, "risk": 15}}
```

Values from RULES 14.1 to 14.4. Every key is required, and unknown keys are problems. A run always has 6 bands of 3 waves: 18 waves, the 18th a boss wave, and a draft after each of waves 1 to 17 (RULES 14.1, 14.3). That shape is fixed in code (`RunData.BANDS` 6), not data. Lives and the Relaxed numbers come from rules.json, so a Relaxed run starts with 450 gold.

| Key | Limits | Meaning |
|---|---|---|
| strength_start, strength_step | 50 to 1,000; 0 to 100; wave 17's strength at most 1,000 | Waves 1 to 17: wave w has strength `strength_start + strength_step * (w - 1)`. Wave 18 has its band 6 pack's boss wave strength (2.9). |
| start_gold | 0 to 100,000, a multiple of 10 | Normal starting gold |
| gates | 0 to `max_gates` | Gates at the start |
| towers | 1 to 6 tower ids, no repeats | The towers a run starts with |
| rows | exactly `top`, `middle`, `bottom`, each 1 to 11, summing to 8 to 13 | Segment heights (2.9) |
| spots, sockets | `[lo, hi]`: spots 1 <= lo <= hi <= 24; sockets 0 <= lo <= hi <= 8 | What an assembled map must hold (RULES 14.2) |
| bands | exactly 6 lists of creature ids; no boss, no `puff`; each creature in at most one list | The creatures each band adds (RULES 14.3). Band 6 adds none: it uses every earlier one, plus its boss. |
| weights | exactly `tower`, `perk`, `gate`, `economy`, `risk`, each 0 to 1,000; `economy` at least 1 | Draft weights (RULES 14.4). Economy is never 0, and every pool holds an economy card that is not `once` (3.4), so a draft is never empty. |
| tiers | 0 to 4 entries (A12), 0 to 12 (A13) | Content tiers (14.8, 15.7) |
| advanced | optional object (A13) | The Advanced run (15.7) |

### 2.11 Cards: data/cards/cards.json (roguelite-engineer, phase 7)

```json
{"format": 1, "cards": [
  {"id": "spare_gate", "kind": "gate", "name": "Spare Gate", "text": "Gain 1 gate, up to 3.",
   "once": false, "unlock": {}, "effects": [{"type": "add_gates", "count": 1}]},
  {"id": "sharp_pebbles", "kind": "perk", "tower": "sling_post", "name": "Sharp Pebbles",
   "text": "Sling Posts deal 1 more damage per hit.", "once": true, "unlock": {},
   "effects": [{"type": "tower_add", "tower": "sling_post", "stat": "damage", "amount": 1}]},
  {"id": "tea_break", "kind": "economy", "name": "Tea Break", "text": "Gain 5 lives, but never more than you started with.",
   "once": false, "unlock": {}, "effects": [{"type": "add_lives", "amount": 5}]},
  {"id": "pip_parade", "kind": "risk", "name": "Pip Parade",
   "text": "Next wave: 16 more Pips. Reward: 120 gold, more in later waves.",
   "once": false, "unlock": {"counter": "stars", "at": 72},
   "effects": [{"type": "add_group", "enemy": "pip", "count": 16, "entrance": 1, "at_ms": 1000, "every_ms": 300, "after_last": false},
               {"type": "reward_gold", "amount": 120}]}
]}
```

- 1 to 256 cards, ids unique. Keys exactly `id`, `kind`, `name` (1 to 24 characters), `text` (1 to 80), `once`, `unlock` and `effects`, plus `tower` for tower and perk cards only. The file's order is the order drafts pick from.
- `kind` is `tower`, `perk`, `gate`, `economy` or `risk`. `once` true: gone for the run after it is taken.
- `unlock` is `{}` for the base cards (RULES 14.5), or exactly `{"counter": name, "at": n}` (RULES 14.6) with n from 1 to 1,000,000. Counter names: the five progress counters (5.5), plus `stars` and `twists_cleared`, worked out from the level records.
- `effects` by kind. A risk card's effects pass `Modifiers.check` for use `risk`; every other card's for use `card`.
  - tower: exactly one `add_tower` of its `tower`. Every tower not in run.json `towers` has exactly one tower card, and no tower in it has one.
  - perk: 1 to 3 effects, each a `tower_add`, `tower_pct` or `tower_hits_air` of its `tower`. The stat must be one the tower's kind has (2.6): `damage`, `reload_ms`, `splash` and `targets` for an attacking tower; `slow_pct` for a Bell, or an attacking tower with a slow on some tier or path; `boost_pct` and `boost_damage` for a Bakery; `reach` for any. `tower_hits_air` for an attacking tower or a Bell.
  - gate: an `add_gates`, and optionally a `gates_stay`.
  - economy: 1 to 3 of `add_gold`, `add_lives`, `bounty_pct`, `clear_bonus_pct`, `refund_pct`, `cost_add` and `interest`.
  - risk: exactly one `reward_gold`, plus 1 to 3 other risk effects. Every `add_group` uses entrance 1 (entrance A, as RULES 14.5 and 14.6 say), which every map has.
- `RunData.check` checks all of this. `RunData.pool(counters)` is the base cards plus every card whose counter has reached its `at`, in file order. Since A12, `pool` and `card_ids` also leave out the cards above a run's tier (14.8).

Every card of RULES 14.5 and 14.6 as data. `name` is the RULES name; `text` is the roguelite engineer's, at most 80 characters, from the RULES effect line, and names come from the data as 2.1 says.

| id | kind, tower | once | unlock | effects |
|---|---|---|---|---|
| `tower_pumpkin_catapult`, `tower_lullaby_bell`, `tower_longbow_loft`, `tower_firework_tower`, `tower_bakery` | tower, that tower | true | `{}` | `add_tower` |
| `sharp_pebbles` | perk, `sling_post` | true | `{}` | `tower_add` damage 1 |
| `wide_splash` | perk, `pumpkin_catapult` | true | `{}` | `tower_add` splash 25 |
| `deep_lullaby` | perk, `lullaby_bell` | true | `{}` | `tower_add` slow_pct 10 |
| `steady_aim` | perk, `longbow_loft` | true | `{}` | `tower_pct` reload_ms 80 |
| `bigger_bangs` | perk, `firework_tower` | true | `{}` | `tower_add` damage 5 |
| `warm_ovens` | perk, `bakery` | true | `{}` | `tower_add` reach 100 |
| `spare_gate` | gate | false | `{}` | `add_gates` 1 |
| `gold_purse` | economy | false | `{}` | `add_gold` 100, per_wave 10 |
| `fat_bounties` | economy | true | `{}` | `bounty_pct` 120 |
| `feast_days` | economy | true | `{}` | `clear_bonus_pct` 150 |
| `fair_trade` | economy | true | `{}` | `refund_pct` 90 |
| `tea_break` | economy | false | `{}` | `add_lives` 5 |
| `crowded_night` | risk | false | `{}` | `count_pct` 150 (flyers false, last_wave false); `reward_gold` 100 |
| `thick_hides` | risk | false | `{}` | `health_pct` 150; `reward_gold` 120 |
| `hurry_night` | risk | false | `{}` | `speed_pct` 150; `reward_gold` 60 |
| `gateless_night` | risk | false | `{}` | `gates_open`; `reward_gold` 60 |
| `flock` | risk | false | `{}` | `add_group` flitter, 8, entrance 1, at_ms 2000, every_ms 400, after_last true; `reward_gold` 80 |
| `twin_pebbles` | perk, `sling_post` | true | `best_run_wave` 6 | `tower_add` targets 1; `tower_add` damage -2 |
| `heavy_pumpkins` | perk, `pumpkin_catapult` | true | `best_run_wave` 12 | `tower_add` damage 10; `tower_add` reload_ms 500 |
| `frost_chime` | perk, `lullaby_bell` | true | `dailies_finished` 1 | `tower_hits_air`; `tower_add` reach -25 |
| `volley` | perk, `longbow_loft` | true | `runs_won` 1 | `tower_add` targets 1; `tower_pct` damage 85 |
| `long_fuse` | perk, `firework_tower` | true | `runs_won_normal` 1 | `tower_add` reach 100; `tower_add` reload_ms 250 |
| `spice_rack` | perk, `bakery` | true | `stars` 24 | `tower_add` boost_damage 2; `tower_add` boost_pct -10 |
| `piggy_bank` | economy | true | `stars` 36 | `interest` pct 10, max 50 |
| `bargain` | economy | true | `stars` 48 | `cost_add` build 20, upgrade -20 |
| `iron_gate` | gate | true | `twists_cleared` 1 | `add_gates` 2; `gates_stay` |
| `moonlit_wager` | risk | false | `stars` 60 | `health_pct` 200; `reward_gold` 250 |
| `crasher_escort` | risk | false | `risky_wins` 1 | `add_group` gatecrasher, 2, entrance 1, at_ms 0, every_ms 3000, after_last false; `reward_gold` 150 |
| `pip_parade` | risk | false | `stars` 72 | `add_group` pip, 16, entrance 1, at_ms 1000, every_ms 300, after_last false; `reward_gold` 120 |

That is the 22 base cards and the 12 unlockable ones. Counters (RULES 14.6): a run or daily "reaches" wave N when wave N starts, so `best_run_wave` is the highest wave number started in any run or daily.

### 2.12 How data is checked on load

1. `GameData.load_from()` (src/save/) reads every bundled file through `JsonFile.read()`: a size cap first, ASCII only, then Godot's JSON parser. Never `load()`, `ResourceLoader`, `str_to_var` or anything that can make objects.
2. It hands each parsed value to its owner's check, in this order: `Catalog.check` (stats), the campaign list (GameData itself), `LevelData.check` (each listed level), then `RunData.check` (segments, packs, run plan and cards). The level checks never see file names, so GameData itself checks that each level's `id` equals its file name and that every level file is listed. `RunData.check` gets one Dictionary of parsed files keyed by their path under data/: `"runs/run.json"`, `"cards/cards.json"`, `"segments/index.json"`, `"segments/packs.json"`, and `"segments/<id>.json"` for every id the index lists, in index order. Any other key is a problem. GameData reads the index first and reads only the ids it lists, at most 256 and only in id form, so no path reaches outside data/segments/. A listed file that is missing is left out of the Dictionary, and `RunData.check` reports it. A file that cannot be read (locked, over its cap, not ASCII or not valid JSON) is left out too, and GameData adds its own problem line. A missing data/segments/ folder is a problem like any other missing file. When any run file has a problem, `GameData.run` is null and the problems are in `GameData.problems`. RunData checks that each segment's `id` equals its file name.
3. Each check verifies exact keys, types, whole numbers, ranges, the id format, that every referenced id exists, the map rules in 2.3, times in multiples of 50 ms, the effects in 2.8 and the spawn bound in 2.4.
4. Each check returns every problem as a plain line naming the file and field, for example `r1_l3.json: waves[2].groups[0].count: must be 1 to 200`. An empty list means valid.
5. A bundled file with a problem is a build bug. tests/sim/, tests/levels/ and tests/run/ load every real file and fail on any problem. In the game, if `GameData.problems` is not empty, the App shows one message, "This copy of Forkline is damaged. Installing it again should fix it.", and starts nothing else.

Size caps: a level 64 KB, a segment 16 KB, packs.json 256 KB, each stats file 256 KB, cards.json 256 KB, run.json 16 KB, campaign.json and index.json 16 KB.

## 3. Public classes

Every class below has the listed `class_name`. Fields are read only outside their own area. Signals list typed arguments; emit only those. Methods that refuse bad input return a refusal and change nothing. They never clamp, never crash and never `assert` on player input. `push_error` is for programming errors only. Classes may have more members than listed, but other areas use only the listed ones.

### 3.1 Simulation: src/sim/ (sim-engineer)

#### Timestep and integer math

| Constant | Value | Meaning |
|---|---|---|
| `Sim.TICKS_PER_SECOND` | 20 | One tick is 50 ms of game time. At 3x the sim runs 60 ticks a real second. |
| `Sim.UNIT` | 20000 | Sub-units per tile. A cell center is `cell * UNIT + UNIT / 2`. |

- A data speed of s moves `10 * s` sub-units a tick, and a reach of r is `200 * r` sub-units, so nothing is rounded on load. Data times are whole ticks.
- Game state is int, bool, StringName, Vector2i and arrays of those. No float anywhere in src/sim/. A test scans the folder for `float`, `sqrt(`, `sin(`, `cos(`, `randf`, `randi` and float literals.
- Distances are compared squared. The only root is `Sim.isqrt()`, used once per flyer path and, since A12, once per Snow Fort line shot (14.5).
- A walker moves `speed * 10 * pct * (100 - slow) / 10000` sub-units a tick, where pct is 100 unless `speed_pct` changes it. The one truncation loses under one percent. Movement left over at a cell center carries into the next step, so speeds stay exact over a whole route.
- Rounding follows RULES 2: half up for health, heals, gold scaled by strength or a percent, and damage percents; down for refunds; up for the early call bonus and `count_pct`. Every other product truncates once, at the end.
- Two timers run at a changing pace, so they count in 1/100 ms. A tick takes `50 * (100 + rate boost)` off a tower's reload timer. A tower fires at most once a tick (RULES 5.2): with its timer at 0 or less and a target in range, it fires and adds `reload_ms * 100`, and a timer still below 0 after that is set to 0; with no target, the timer is set to 0 and waits. So between ticks, and in a save, a reload timer is 0 to `reload_ms * 100` of the tower's stats with card effects; an upgrade or a card never leaves it above that. A tick takes `50 * (100 - slow)` off a breaker's break timer (RULES 7.7). Every other timer counts whole ticks.
- No product comes near 2^62: positions stay below 300,000 (400,000 from A13, 15.3), and the ceilings in 2.4, 5.5 and 5.6 bound every input.

#### No chance in battle

Combat never uses randomness (RULES 8.1). A Battle has no random generator, and a campaign level plays the same every time for the same commands. Runs use seeded generators only to build the run and draw cards (3.4).

#### Order

- Towers act in spot order: row, then column (RULES 3.4). Creatures update in id order, which is spawn order. Any other tie goes to the lower id or the earlier cell. No rule iterates a Dictionary unless its keys were inserted in one of these orders.
- Each tick runs RULES 8.1 in order: 1 spawns (groups in wave data order, waves in start order, then due Puffs and boss releases; each creature gets the next id), 2 timers (bubbles, slows, heals, break timers; a gate whose timer ends breaks now and distances are worked out again), 3 Bells, 4 movement (a creature at the base center is removed and costs its lives; at 0 lives the battle is lost and the tick ends), 5 towers (reload, targets, fire; hits land at once), 6 defeats (bounties, queued Puffs, boss health events for the next tick), 7 wave checks (clear bonus, win, or the next build phase). Then `tick += 1`. A12 adds to steps 2 to 6 (14.5).
- A released creature (a Puff or a boss release) appears at the spot where its release began. A released walker finishes the step its releaser was on, then takes the shortest open route from there. A release that has begun always finishes, even if its releaser is defeated or gets through (RULES 6.2).

#### Classes

```gdscript
class_name Sim extends RefCounted                      # src/sim/sim.gd: constants and integer helpers
const TICKS_PER_SECOND: int = 20
const MS_PER_TICK: int = 50
const UNIT: int = 20000
const MAP_COLUMNS: int = 7
const MAP_ROWS_MIN: int = 8
const MAP_ROWS_MAX: int = 13                           # A13: 20 (15.3)
const MAX_ENTRANCES: int = 4
static func isqrt(n: int) -> int                       # floor of the square root; n >= 0
static func center(cell: Vector2i) -> Vector2i         # sub-unit position of a cell center
static func cell_of(pos: Vector2i) -> Vector2i         # the cell holding a sub-unit position
```

```gdscript
class_name DataCheck extends RefCounted                # src/sim/data_check.gd: field checks for parsed JSON (2.12, 5.6)
## Used by src/sim/ and src/save/, and in phase 7 by src/run/. Nobody else. Each reader checks one field. When it is
## wrong, the reader adds the line "<file>: <path>: <why>" to problems and returns a safe fallback, so checking goes on.
## A reader that takes a Dictionary and a key returns its fallback with no problem when the key is missing, because
## object() reports a missing required key.
const LIMIT: int = 1000000000000000                    # a number of 10^15 or more, either way, is refused before it becomes an int
var problems: PackedStringArray
func _init(file_name: String = "") -> void             # the file each problem line names; "" leaves it out
func fail(path: String, why: String) -> void
func ok() -> bool                                      # no problem so far
func object(value: Variant, path: String, required: PackedStringArray, optional: PackedStringArray = PackedStringArray()) -> bool
                                                       # a Dictionary with exactly these keys; true when it is a Dictionary, so reading goes on
func integer(data: Dictionary, key: String, path: String, lo: int, hi: int, step: int = 1, fallback: int = 0) -> int   # whole() on data[key]
func whole(value: Variant, path: String, lo: int, hi: int, step: int = 1, fallback: int = 0) -> int   # a whole number from lo to hi, a multiple of step
func boolean(data: Dictionary, key: String, path: String, fallback: bool = false) -> bool
func ident(data: Dictionary, key: String, path: String) -> StringName   # ident_value() on data[key]
func ident_value(value: Variant, path: String) -> StringName   # an id (2.1); &"" when wrong
func text(data: Dictionary, key: String, path: String, max_len: int) -> String   # display text (2.1); "" when wrong
func array(data: Dictionary, key: String, path: String, lo: int, hi: int) -> Array   # array_value() on data[key]
func array_value(value: Variant, path: String, lo: int, hi: int) -> Array   # an array of lo to hi items; [] when wrong
func pair(value: Variant, path: String, lo: int, hi: int) -> Vector2i   # [x, y], each a whole number from lo to hi; lo - 1 in place of anything wrong
func cell(value: Variant, path: String, rows: int) -> Vector2i   # [column, row] inside the map; (-1, -1) when wrong
static func join(path: String, key: String) -> String  # a key's path: "path.key", or "key" when path is ""
static func is_whole(value: Variant) -> bool           # an int, or a whole, finite JSON number below LIMIT
static func is_string(value: Variant) -> bool          # a String or a StringName
static func is_id(value: Variant) -> bool
static func is_text(value: Variant, max_len: int) -> bool
```

```gdscript
class_name Catalog extends RefCounted                  # src/sim/catalog.gd: data/stats/, checked
static func check(towers: Variant, enemies: Variant, rules: Variant) -> PackedStringArray   # every problem; empty when valid
static func from_data(towers: Variant, enemies: Variant, rules: Variant) -> Catalog         # null when check() finds anything
func tower(id: StringName) -> TowerType                # null when unknown
func enemy(id: StringName) -> EnemyType                # null when unknown
func has_tower(id: StringName) -> bool
func has_enemy(id: StringName) -> bool                 # creatures and bosses
func tower_ids() -> Array[StringName]                  # file order
func enemy_ids() -> Array[StringName]                  # file order
var rules: GameRules

class_name TowerType extends RefCounted                # read only, in the file's units (2.6)
var id: StringName
var name: String
var plural: String
var info: String
var kind: StringName                                   # &"attack", &"slow" or &"boost"
var specs: Array[StringName]                           # the 2 path ids, spec 0 first
func stats(tier: int, spec: int) -> TowerStats         # tier 1 or 2 with spec -1; tier 3 with spec 0 or 1
func spec_name(spec: int) -> String
func spec_info(spec: int) -> String

class_name TowerStats extends RefCounted               # one stat block (2.6): cost, reach, hits_ground, hits_air, damage,
                                                       # reload_ms, splash, targets, pierce, slow_pct, slow_ms, boost_pct, boost_damage
class_name EnemyType extends RefCounted                # one creature (2.6), a field per key; summon, speed_up and release
                                                       # are Dictionaries, {} for none
class_name GameRules extends RefCounted                # rules.json (2.6), a field per key
```

```gdscript
class_name LevelData extends RefCounted                # src/sim/level_data.gd: one checked level or assembled run map
enum Kind { SCENERY, ROAD, SOCKET, SPOT, ENTRANCE, BASE }
const FORMAT: int = 1
const GRID_CHARS: String = ".#Go1234BTX^v<>PQ"         # the map characters of 2.3, with A12's features (14.2)
const MAX_SPOTS: int = 24                              # the map and wave limits of 2.3 and 2.4
const MAX_SOCKETS: int = 8
const MAX_GROUPS: int = 8                              # groups in one wave
const SPAWN_BOUND: int = 120                           # creatures one wave spawns, counting splits
# A12 adds ROAD_CHARS, MAX_TOWER_KINDS, Feature, feature_at() and slide_dir() (14.2)
# A13 adds top_tier and tower_damage, and raises MAX_SPOTS and MAX_TOWER_KINDS (15.2, 15.5, 15.11)
# A13b adds of_grid(), and MapShape (src/sim/map_shape.gd) for the hard map rules (15.9)
static func check(data: Variant, catalog: Catalog) -> PackedStringArray
static func from_data(data: Variant, catalog: Catalog) -> LevelData   # null when check() finds anything
func to_data() -> Dictionary                           # the file shape; from_data(to_data()) gives an equal level
func kind_at(cell: Vector2i) -> Kind                   # SCENERY outside the map
var id: StringName                                     # every field is read only
var name: String
var grid: PackedStringArray                            # the file's rows, for MapArt (3.9)
var rows: int                                          # columns is always Sim.MAP_COLUMNS
var entrances: Array[Vector2i]                         # index 0 is entrance 1 (A)
var base: Vector2i
var sockets: Array[Vector2i]                           # cell order
var spots: Array[Vector2i]                             # cell order
var start_gold: int
var gates: int
var strength: int
var towers: Array[StringName]
var star3: Dictionary                                  # {"kind": StringName, "value": int, "tower": StringName}
var hint_text: String                                  # "" for none
var hint_cell: Vector2i                                # (-1, -1) for none
var hint_button: StringName                            # &"call" or &""
var waves: Array[WaveData]
var twist_name: String                                 # "" for none (phase 7)
var twist_text: String
var twist_effects: Array[Dictionary]

class_name WaveData extends RefCounted                 # read only
var strength: int                                      # the level's, unless the wave sets its own
var groups: Array[WaveGroup]

class_name WaveGroup extends RefCounted                # read only
var enemy: StringName
var count: int
var entrance: int                                      # 0 based
var at_tick: int
var every_ticks: int
```

```gdscript
class_name RoadMap extends RefCounted                  # src/sim/road_map.gd: routing on the node graph. A12 replaced this
                                                       # listing: see 14.3
```

```gdscript
class_name Modifiers extends RefCounted                # src/sim/modifiers.gd: effects (2.8); the rest is internal to src/sim/
static func check(effects: Variant, catalog: Catalog, use: StringName) -> PackedStringArray   # use: &"twist", &"card" or &"risk"
static func normalize_all(effects: Array) -> Array[Dictionary]   # effects that passed check(), as plain data: ints, bools, Strings, [column, row] cells
static func group_count(effects: Array[Dictionary], count: int, flying: bool, last_wave: bool) -> int
                                                       # the count of a group in the wave data, with every count_pct of these
                                                       # normalized effects applied (2.8); at most Modifiers.COUNT_CEILING
                                                       # (1,000,000,000), clamped after every step, so no count overflows
```

Inside src/sim/, every stacked percent effect is clamped as it multiplies, so no product overflows: `speed_pct` at 1,000,000,000 percent, health, bounty and clear bonus scaling at 10^12, each `tower_pct` step in a tower's stats at 10^12, and starting gold at BIG (1,000,000,000) after each `start_gold_pct` step and after Relaxed.

```gdscript
class_name Battle extends RefCounted                   # src/sim/battle.gd: one map being defended
enum Phase { BUILD, WAVE, WON, LOST }
const FORMAT: int = 1
const DONE: StringName = &"done"                       # a command was carried out (not OK, which would shadow Godot's OK)
class Release extends RefCounted                       # inner class, internal: one batch of creatures being released at one
                                                       # spot (boss summons, Puffball splits, boss health releases); saved (5.6)

# Fixed for the whole battle. Read only.
var level: LevelData
var catalog: Catalog
var map: RoadMap
var relaxed: bool
var twist_effects: Array[Dictionary]                   # the Twist's effects (2.8) as plain checked data; [] for none

# State. Read only outside src/sim/.
var tick: int
var phase: Phase
var waves_started: int                                 # the next wave to start has this index
var running: Array[int]                                # indexes of the waves on the map, oldest first
var gold: int
var lives: int
var start_lives: int
var gates_in_hand: int
var gates: Array[GateState]                            # cell order
var towers: Array[TowerState]                          # cell order
var enemies: Array[EnemyState]                         # id order
var risk_waiting: Array[Dictionary]                    # a risk card's effects waiting for the next wave; [] for none
var card_effects: Array[Dictionary]                    # the kept card effects (2.8), in the order taken; instant ones are not kept
var gates_open: bool                                   # a `gates_open` risk effect holds every gate open until the next build phase (4.2)
var record_events: bool = true                         # bots set false for speed

static func create(level: LevelData, catalog: Catalog, relaxed: bool, twist_effects: Array[Dictionary]) -> Battle   # null on bad input (below)
func step() -> void                                    # one tick; does nothing unless phase is WAVE
func take_events() -> Array[Dictionary]                # the events since the last call, oldest first

# Player commands. Each returns DONE or a refusal, and a refusal changes nothing.
# Tower commands work in BUILD and WAVE, paused or not. Gate commands work in BUILD only.
func place_tower(cell: Vector2i, type: StringName) -> StringName
func upgrade_tower(cell: Vector2i, spec: int = -1) -> StringName   # spec 0 or 1 only from tier 2 to 3
func sell_tower(cell: Vector2i) -> StringName
func set_aim(cell: Vector2i, aim: TowerState.Aim) -> StringName
func place_gate(cell: Vector2i) -> StringName
func move_gate(from: Vector2i, to: Vector2i) -> StringName
func remove_gate(cell: Vector2i) -> StringName
func start_next_wave() -> StringName                   # from BUILD: starts the next wave; in WAVE: an early call with its bonus
func add_effects(effects: Array[Dictionary], risk: bool) -> StringName   # a picked card (phase 7); checked first
# Gold is held at most 1,000,000,000 (`BIG`, the most a save holds) at every gain: bounty, clear bonus, refund,
# early call bonus, `add_gold` and interest.

# Queries. Numbers are in the file's units (2.1): the UI divides by 100 for tiles and by 1000 for seconds.
func tower_at(cell: Vector2i) -> TowerState            # null for none
func enemy_with_id(id: int) -> EnemyState              # null for none
func build_options(cell: Vector2i) -> Array[Dictionary]   # [{"tower": StringName, "cost": int, "affordable": bool, "numbers": Dictionary}]
func tower_numbers(cell: Vector2i) -> Dictionary
func upgrade_options(cell: Vector2i) -> Array[Dictionary]   # one entry, or two at tier 3: {"spec": int, "cost": int, "refusal": StringName, "before": Dictionary, "after": Dictionary}
func sell_value(cell: Vector2i) -> int
func enemy_numbers(id: int) -> Dictionary
func closed_cells() -> Array[Vector2i]                 # the sockets closed to walkers right now
func routes(closed: Array[Vector2i]) -> Array[Dictionary]   # section 4.8
func seals(closed: Array[Vector2i]) -> bool
func wave_count() -> int
func wave_preview(index: int) -> Array[Dictionary]
func next_wave_info() -> Dictionary                    # {"refusal": StringName (&"" when it can start), "early": bool, "bonus": int}
func result() -> Dictionary                            # {"won": bool, "stars": int, "lives_left": int, "waves_cleared": int}; won and stars only once WON
func stars_possible() -> int                           # phase 7: the star bits a win from this moment could still earn (below)
func loses_star3(action: StringName, tower: StringName = &"", tier: int = 0) -> bool   # phase 7: would this action break star 3 (below)
# A13 adds score(), repair_tower() and repair_cost(), and more in result() and the tower numbers (15.5, 15.6);
# A13c adds repair_all() and repair_all_cost() (15.5), and more in the numbers and routes() (15.23)

# Save (section 5.6). All or nothing.
func to_data() -> Dictionary
static func from_data(data: Variant, catalog: Catalog) -> Battle   # null when any field is invalid
```

- `create` sets the starting numbers: a Twist's `start_gold_pct`, `set_lives`, `set_gates` and `fixed_gates` first, then Relaxed (RULES 11). Starting gold is held at most BIG. Lives come from rules.json. A run's map carries its own start gold, gates and towers (3.4).
- `create` returns null when the level or the catalog is missing, or when the Twist has more than 8 effects, fails `Modifiers.check` for use `twist`, has fixed gates that are not sockets of the level, outnumber the gates given (the level's, or the Twist's `set_gates`) or seal, or when any wave with the Twist alone (no risk card) passes a wave effect ceiling of 5.6, so no battle starts that no save of could load. Real data never does that: a level file holds at most 2 Twist effects, `LevelData.check` checks its fixed gates, and every real level's Twist stays far inside the ceilings (tests/save/). So a null is a bug.
- `twist_effects`, `card_effects` and `risk_waiting` hold checked effects as plain data: ints, bools, Strings (ids included), and cells as `[column, row]` arrays. `gates_open` is true from the start of a wave whose risk card holds `gates_open` until the next build phase begins, even after that wave is cleared.
- Tower numbers (`numbers`, `before`, `after` and `tower_numbers`) hold the tower's own stats with card effects: `damage`, `reload_ms`, `reach`, `splash`, `targets`, `pierce`, `slow_pct`, `slow_ms`, `hits_ground`, `hits_air`, `boost_pct`, `boost_damage`. `tower_numbers` adds `got_pct` and `got_damage` (the best Bakery boosts it gets), `boosting` (towers a Bakery boosts now), `spent`, `sell` and `aim`. The UI works out the rate as `(100 + got_pct) * 1000 / (100 * reload_ms)` attacks a second (RULES 5.2, 9.3). A12 adds the numbers of 14.6.
- `enemy_numbers(id)`: `health`, `max_health`, `armor`, `speed` (now, with slows and effects), `base_speed`, `flying`, `lives`, `bounty`, `heal`, `slow_pct`, `slow_ms` (left), `bubble` (up), `bubble_ms` (until it is back), `breaking_ms` (left, 0 when not breaking). RULES 9.4. A12 adds the statuses of 14.6, and A13c those of 15.23.
- `wave_preview(index)`: one row per group in spawn order, `{"enemy": StringName, "count": int, "entrance": int (1 based), "health": int, "bounty": int, "heal": int}`, at that wave's strength with the Twist and, for the next wave, a waiting risk card applied (RULES 9.1). A13c adds `steal` (15.23).
- `result()["stars"]` holds bits: 1 for star 1, 2 for star 2, 4 for star 3 (2.7).
- `stars_possible()` (phase 7, for 2.7's stars during play): 0 once LOST. Otherwise bit 1, plus bit 2 on Normal while lives are at least `star2_lives`, plus bit 4 on Normal while the level's `star3` rule is not yet broken. For `no_lives_lost`, `towers_at_most`, `tower_ban`, `gates_at_most`, `tier_at_most`, `kinds_at_most` and `gates_whole` that means the record so far still meets the rule (2.7). For `early_calls_at_least` it means the early calls so far plus the waves not yet started can still reach N; in BUILD one fewer, since the next wave starts from a build phase. Once WON it equals `result()["stars"]`. On Relaxed it is at most 1.
- `loses_star3(action, tower, tier)` (phase 7): true only while bit 4 is in `stars_possible()` and the action would break it. `&"build"`: placing one more `tower` breaks `towers_at_most` with N towers standing, `tower_ban` of that tower, and `kinds_at_most` with N kinds built when `tower` is not one of them. `&"upgrade"`: a tower reaching `tier` breaks `tier_at_most` below `tier`. `&"gate"`: one more gate placed breaks `gates_at_most` with N already placed; the star is lost only if a wave starts that way. Every other action and kind gives false. Neither query changes anything.

```gdscript
class_name TowerState extends RefCounted               # src/sim/tower_state.gd, read only outside src/sim/
enum Aim { FIRST, LAST, STRONG }                       # RULES 8.2; FIRST is the default
var cell: Vector2i
var type: StringName
var tier: int                                          # 1, 2 or 3; 1 to 6 from A13 (15.2), which also adds health (15.5)
var spec: int                                          # -1 below tier 3, else 0 or 1
var aim: Aim
var reload: int                                        # 1/100 ms until it may fire: 0 to stats.reload_ms * 100 between ticks; 0 is ready
var spent_now: int                                     # bought in the current build phase: refunded in full
var spent_before: int                                  # every other purchase: refunded at the refund percent
# Worked out again whenever towers or card effects change. Render reads these for boost marks.
var kind: StringName                                   # &"attack", &"slow" or &"boost", from its type
var stats: TowerStats                                  # its own stats with card effects, before Bakery boosts; shared, never write to it
var got_pct: int                                       # the best Bakery rate boost it gets; 0 for Bells and Bakeries
var got_damage: int                                    # the best Bakery damage bonus it gets; 0 for Bells and Bakeries
var boosting: int                                      # a Bakery: the attacking towers it boosts now; 0 for other towers
# A12 adds doze_ticks (14.5); A13 adds knocked_out (15.5); A13c adds build, build_id, build_idle and growth (15.22)

class_name EnemyState extends RefCounted               # src/sim/enemy_state.gd
var id: int
var type: StringName
var wave: int
var health: int
var max_health: int
var bubble: bool                                       # the bubble is up
var slow_pct: int
var slow_ticks: int
var flying: bool
var breaker: bool                                      # walks the breaker route (4.5)
var from_cell: Vector2i                                # walkers: the step being walked
var to_cell: Vector2i
var progress: int                                      # sub-units along the step, 0 to UNIT
var fly_from: Vector2i                                 # flyers: a straight line in sub-units
var fly_to: Vector2i
var fly_length: int
var flown: int
var breaking: int                                      # 1/100 ms of breaking left; 0 when not breaking
var pos: Vector2i                                      # sub-units, after this tick
var prev_pos: Vector2i                                 # sub-units, after the last tick (A12: or where it landed after a jump, 14.3)
# A12 adds out_of_reach, hidden, awake, nap_ticks, napped, fright_pct, fright_ticks, low_ticks, dig_ticks and start_health (14.5)
# A13 adds attack_left (15.5); A13c adds the creature state of 15.22

class_name GateState extends RefCounted                # src/sim/gate_state.gd
var cell: Vector2i
var fixed: bool                                        # cannot be moved or removed
var broken: bool                                       # broken; mends, closed, when the next build phase begins
# A13c adds sturdy_pct (15.22)
```

Refunds (RULES 4.6): a purchase in a build phase goes into `spent_now`. A purchase during a wave, paused or not, goes into `spent_before`. When a wave starts, `spent_now` moves into `spent_before`. A sale refunds `spent_now` plus `spent_before * refund_pct / 100`, rounded down.

#### Refusals

| Refusal | When |
|---|---|
| `&"over"` | The battle is WON or LOST. |
| `&"not_a_spot"`, `&"occupied"` | No build spot there, or it has a tower. |
| `&"not_offered"` | The level or run does not offer that tower, or a Twist bans it. |
| `&"too_poor"` | Not enough gold. |
| `&"no_tower"` | No tower there. |
| `&"top_tier"`, `&"tier_cap"` | Already tier 3, or a Twist caps the tier. A13: the level's top tier, and the order (15.2). |
| `&"not_damaged"`, `&"knocked_out"`, `&"repairs_locked"` | A13 (15.5): nothing to repair, or a knocked out tower cannot be upgraded. A13c: a repair outside BUILD. The UI says "Repairs wait until the wave is over." |
| `&"pick_spec"`, `&"bad_spec"` | Tier 2 to 3 needs spec 0 or 1; other steps take -1. |
| `&"no_selling"` | A Twist forbids selling. |
| `&"no_aim"` | Bells and Bakeries have no targeting, and since A12 neither do Scarecrows and pulse towers (14.5). |
| `&"bad_aim"` | The aim value is not FIRST, LAST or STRONG. |
| `&"gates_locked"` | A gate command outside BUILD. The UI says "Gates are locked until the wave is over." (RULES 7.6) |
| `&"not_a_socket"`, `&"has_gate"`, `&"no_gate"` | No socket there, the socket has a gate, or no gate there. |
| `&"no_gates_left"` | No gate in hand. |
| `&"fixed_gate"` | That gate cannot be moved or removed. |
| `&"would_seal"` | Some entrance would lose its last open route. The UI says "That would close every road." (RULES 7.4) |
| `&"no_more_waves"` | Every wave has started. |
| `&"still_spawning"` | The newest wave has not spawned all its groups (RULES 4.9). |
| `&"too_many_waves"` | `max_waves_running` waves are on the map. |
| `&"risk_waiting"` | A risk card is already waiting. |
| `&"bad_effect"` | The list is empty or fails `Modifiers.check` (2.8), an `add_group` entrance is not on this map, or the battle would hold more than 128 kept card effects (`Modifiers.MAX_KEPT`, A13f) or a risk card of more than 8 effects; or a risk card would take the next wave past a wave effect ceiling of 5.6, or a card's kept effects would take a tower stat or a gold gain past a kept effect ceiling of 5.6, so play never makes a save that will not load. A refused card changes nothing, instant effects included. |

The UI turns every other refusal into plain feedback of its own.

#### Events

Each event is a Dictionary with `"kind"` and the fields below. Commands add events too, so render and audio handle everything in one place. Wave numbers are 0 based. Events that render or audio must tell apart carry the ids they need: `fired` carries the tower id and its tier 3 path, because the paths fire different things (pebbles or a boulder, one rocket or a burst) and audio has no Battle to look them up. Only attacking towers emit `fired`, once per shot. The Lullaby Bell and the Bakery never fire (RULES 5.1), and no other event stands in for them: in battle they make no sound of their own beyond `built`, `upgraded` and `sold`.

| kind | Fields |
|---|---|
| `&"wave_started"` | `wave: int`, `early: bool` |
| `&"spawned"` | `id: int`, `enemy: StringName`, `pos: Vector2i` |
| `&"fired"` | `cell: Vector2i` (the tower's cell), `tower: StringName` (the tower id), `spec: int` (-1 below tier 3), `targets: Array[int]`, `at: Array[Vector2i]` (each target's position when hit) |
| `&"popped"` | `id: int` (a bubble popped) |
| `&"defeated"` | `id: int`, `enemy: StringName`, `pos: Vector2i`, `gold: int` |
| `&"released"` | `id: int` and `source: StringName` (the releaser, which may already be gone from the state), `enemy: StringName` (the creature released), `count: int`, `pos: Vector2i` (where the release begins). Sent when any release begins: a Puffball's split when it is defeated, each batch of a boss's summons, and a boss's health release (Old Tusk's). Each creature released later gets its own `spawned`. |
| `&"healed"` | `id: int` (the Mender), `ids: Array[int]` (the first 6, `Battle.HEAL_EVENT_IDS`, of the creatures that gained health, in id order. Every creature in reach still gains it. No event when none did). The render marks at most that many. |
| `&"sped_up"` | `id: int`, `speed: int` (the new speed in hundredths of a tile a second: its data speed plus its speed ups, before slows and `speed_pct`, the same as `base_speed` in `enemy_numbers`) |
| `&"leaked"` | `id: int`, `enemy: StringName`, `lives: int` |
| `&"break_started"` | `id: int` (the breaker), `cell: Vector2i` (the gate's own cell, as in `gate_broken`). Sent when the breaker reaches the center of the cell before that gate and starts to break it. |
| `&"gate_broken"` | `cell: Vector2i` |
| `&"wave_cleared"` | `wave: int`, `gold: int` (the clear bonus, plus a risk card's `reward_gold` for that wave) |
| `&"interest"` | `gold: int` (the gold `interest` adds, 2.8). Sent just before `build_started`, only when more than 0. |
| `&"build_started"` | `wave: int` (the next wave) |
| `&"built"`, `&"upgraded"`, `&"sold"` | `cell: Vector2i`, `tower: StringName`, `tier: int`, `spec: int`, `gold: int` |
| `&"gate_placed"`, `&"gate_removed"` | `cell: Vector2i` (a move is a removal, then a placement) |
| `&"won"`, `&"lost"` | none |

A12 adds `napped`, `woke`, `burrowed`, `surfaced`, `blinked` and `yawned`, and says what a pulse's and a line's `fired` lists (14.6). A13 adds `tower_hit`, `knocked_out` and `repaired` (15.5). A13c adds `mended`, `thorns`, `held`, `burst`, `hushed`, `climbed`, `sent_home` and `fluffed`, and fields in `defeated`, `leaked` and (A13e) `gate_broken` (15.23).

### 3.2 How render and UI read the sim and send commands

BattleScreen (ui-engineer) is the only place that steps the sim and drains its events. Each frame:

```gdscript
func _process(delta: float) -> void:
	if battle.phase == Battle.Phase.WAVE:
		for i: int in clock.advance(delta):              # whole ticks, none while paused (BattleClock, 3.6)
			battle.step()
	else:
		clock.reset()
	var events: Array[Dictionary] = battle.take_events()
	map_view.sync(clock.alpha())                       # reads battle state, draws between prev_pos and pos
	map_view.play_events(events)                       # projectiles, puffs, sparkles, gate effects
	audio.play_events(events)
	hud.refresh(battle)                                # gold, lives, wave, the call button and its bonus
	_handle(events)                                    # build_started: save_requested; won or lost: ended
```

- Render and UI only read `Battle` fields and the state objects. Player actions are command calls made between frames, so each lands between two ticks.
- Drawing between ticks: `lerp(Vector2(prev_pos), Vector2(pos), alpha)`, scaled from sub-units to map pixels. Since A12 `prev_pos` holds the landing point after a jump, so this never crosses one (14.3).
- A hit lands in the sim on the tick the tower fires. The render draws a projectile from the tower toward `at` and may hold the hit flash or the puff until it arrives (RULES 5.2). Lobbed and burst shots land in a splash or burst centered on `at`, the spot the sim hit, though the shot itself comes down up to 0.35 of the splash radius from it, toward its creature; other shots follow their creature while it is still on the map (9.3). The creature hit may already be gone from the state.
- Inspect panels call the query methods every frame while open. That is cheap.
- On a fold or any resize only the layout changes (7.5).

### 3.3 How the balance bots drive the sim

tools/balance/ (balance-analyst) uses the public API only, with no UI and no class names of its own:

```gdscript
var game: GameData = GameData.load_from("res://data")
var level: LevelData = game.levels[&"r1_l1"]
var battle: Battle = Battle.create(level, game.catalog, false, [])
battle.record_events = false
while battle.phase != Battle.Phase.WON and battle.phase != Battle.Phase.LOST:
	bot.plan(battle)                                   # build, upgrade, sell, aim, gates; the bot's own seeded generator
	battle.start_next_wave()
	while battle.phase == Battle.Phase.WAVE:
		bot.react(battle)                              # optional commands and early calls between ticks
		battle.step()
var outcome: Dictionary = battle.result()
```

- A copy for trying a branch: `Battle.from_data(battle.to_data(), game.catalog)`.
- Same input check: play twice with the same bot seed and compare `result()` and `JSON.stringify(battle.to_data())`.
- Twists (phase 7): pass `level.twist_effects` to `create`.
- Runs and the daily (phase 7), the same loop through the session:

```gdscript
var session: RunSession = RunSession.start(run_seed, "", false, game.run.pool(counters), game.run, game.catalog)
# the daily: RunSession.start(RunSeeds.daily_seed(day), day, false, game.run.card_ids(), game.run, game.catalog)
var battle: Battle = session.battle
battle.record_events = false
while battle.phase != Battle.Phase.WON and battle.phase != Battle.Phase.LOST:
	while session.draft_open():
		session.pick(bot.choose(session.offers()))     # the bot's own seeded generator
	bot.plan(battle)
	session.start_next_wave()
	while battle.phase == Battle.Phase.WAVE:
		bot.react(session)                             # early calls only through session.start_next_wave()
		battle.step()
var outcome: Dictionary = session.result()
```

- Same input check for runs: play twice with the same run seed and bot seed, and compare `session.result()`, `JSON.stringify(battle.to_data())` and `JSON.stringify(session.to_data())`.
- Each bot run prints its seeds, so every number in a docs/balance/ report can be repeated.
- Since A12, a run at a content tier passes the tier to `pool`, `card_ids` and `RunSession.start` (14.8), and distances are per node (14.3).

### 3.4 Runs, cards and the daily: src/run/ (roguelite-engineer, phase 7)

Seeds:

- A normal run's seed is drawn by the App: `randi()` from a freshly randomized `RandomNumberGenerator`, 0 to 2^32 - 1. It is the only unseeded draw in the game, and it is saved with the run.
- The daily seed is the local date as YYYYMMDD, for example 20261023 (RULES 15). The App reads the date with `Time.get_date_dict_from_system()` and passes the day key in. src/run/ never reads the clock.
- Every other generator is a `RandomNumberGenerator` from `MapAssembler.generator()`, whose `seed` is set to `RunSeeds.derive(run_seed, tag, index)`, which is `("%d:%s:%d" % [run_seed, tag, index]).hash()`. Tags and indexes: `"map"` 0, `"boss"` 0, `"pack"` the band (1 to 6), `"draft"` the wave the draft follows (1 to 17). A test pins a few values, so an engine change to `String.hash()` is caught.
- Only `randi_range()` is called on these generators, in exactly the order written below. So the map, the boss and the waves depend only on the run seed, and a draft only on the run seed and the cards eligible when it opens. Earlier picks never change a later draft's generator (RULES 14.4).

Building a run, `MapAssembler.assemble()` (since A12 over the bosses, segments and packs of the run's tier and below, 14.8):

1. Boss, generator `"boss"` 0: over the bosses that have a band 6 pack, in enemies.json order, `randi_range(0, n - 1)`.
2. Map, generator `"map"` 0: a top segment by `randi_range(0, n - 1)` over every top in index order; then a middle the same way over the middles that fit under it; then a bottom over the bottoms that fit under that middle (2.9).
3. Packs, generator `"pack"` b for each band b from 1 to 6: `randi_range(0, n - 1)` over that band's packs in packs.json order; for band 6, only the packs naming the boss.
4. Waves: band b's pack gives waves 3b - 2, 3b - 1 and 3b, in its order. Every wave carries its own `strength`: waves 1 to 17 get `strength_start + strength_step * (w - 1)`, and wave 18 gets its band 6 pack's boss wave strength (2.9). On a map with one entrance, entrance 2 becomes entrance 1.
5. The level: `{"format": 1, "id": "run", "name": "Run", "grid": <the top, middle and bottom rows in order>, "start_gold", "gates" and "towers" from run.json, "strength": <strength_start>, "star3": {"kind": "no_lives_lost"}, "waves": <the 18 waves>}`, with no hint and no Twist, through `LevelData.from_data`. The level's `strength` is `strength_start`, though every wave sets its own. Runs have no stars: `star3` is there only because the level shape needs one, and nothing shows it or the name. A map whose build spots or gate sockets fall outside run.json's `spots` and `sockets` gives null too (2.9). A null result is a data bug: `RunSession.start` returns null, and the App shows the damaged message of 2.12.

Drafts (RULES 14.4):

- Owed drafts are worked out from the battle, so nothing extra is saved. Wave index w (0 based) is cleared when `w < battle.waves_started` and `battle.running` does not hold w. Each cleared wave among waves 1 to 17 (indexes 0 to 16) owes one draft. Drafts are picked in wave order, so the open draft always follows wave `picks.size() + 1`, and `drafts_owed()` is the cleared waves among waves 1 to 17 less `picks.size()`, never below 0. In BUILD every started wave is cleared, so that is `mini(battle.waves_started, 17) - picks.size()`.
- `draft_open()`: a draft is owed (`drafts_owed() > 0`) and the battle is in BUILD. A draft with no build phase after it never opens.
- `start_next_wave()`: `&"draft_waiting"` while a draft is owed, in either phase; else `battle.start_next_wave()`. The UI says "Pick your card after this wave." during a wave and "Pick a card first." in a build phase.
- Eligible cards when a draft opens are the pool's cards, less every `once` card already picked, and:
  - a tower card only while its tower is not in the run. The run's towers are run.json `towers` plus the tower of every tower card picked;
  - a perk only while its tower is in the run;
  - a perk with an unlock condition (RULES 14.6) only while no perk without one is eligible;
  - a gate card only while the run's gates, placed and in hand, are fewer than `max_gates` and fewer than the map's sockets;
  - economy cards always;
  - a risk card only while `battle.risk_waiting` is empty and wave 17 has not started (`battle.waves_started < 17`). So the boss wave is never changed, even when wave 17 was called early and the draft after wave 16 opens after it.
- The draw, on generator `"draft"` w, slot by slot, at most 3 slots:
  1. Slot 1, while the run has fewer than 3 towers and a tower card is eligible: a tower card, with no type draw.
  2. Otherwise the types with an eligible card not yet offered, in the order tower, perk, gate, economy, risk, leaving out any type of weight 0: `r = randi_range(1, the sum of their weights)`, and the type is the first whose running sum of weights reaches r. After a risk card is offered, risk is left out for the rest of the draft.
  3. The card: `randi_range(0, n - 1)` over that type's eligible cards not yet offered, in cards.json order.
  4. When no type has a card left, the draft offers fewer than 3.
- A pool must hold at least one economy card that is not `once`. Economy cards are always eligible, and run.json's economy weight is at least 1 (2.10), so a draft is never empty. `RunSession.start` returns null and `RunSession.from_data` refuses a save whose pool lacks one. The real pools hold `gold_purse` and `tea_break`.
- Offers are worked out again whenever asked and are not saved. Nothing a player can do in a build phase changes eligibility before the pick, so a restored run shows the same offers.
- `pick(card_id)`: only a card in `offers()`. It calls `battle.add_effects(effects, risk)`, with `risk` true for a risk card, and when that returns `Battle.DONE` it appends the id to `picks`. It returns `Battle.DONE`, `&"not_offered"`, or the battle's refusal. `RunSession.from_data` also ties the battle to the picks (5.6).
- The pool is fixed when the run starts and is saved with it: the App passes `RunData.pool(progress.unlock_counters())` for a normal run and `RunData.card_ids()` for the daily (RULES 15). Since A12, at the run's tier (14.8).

```gdscript
class_name RunSeeds extends RefCounted                 # src/run/run_seeds.gd
static func derive(run_seed: int, tag: String, index: int) -> int
static func day_key(date: Dictionary) -> String        # a Time date dictionary to "2026-10-23"; "" without a whole year, month and
                                                       # day. Check the result with is_day_key().
static func is_day_key(text: String) -> bool           # a real calendar date from 2026-01-01 to 2200-12-31
static func daily_seed(day: String) -> int             # "2026-10-23" to 20261023; -1 when day is not a day key
static func day_number(day: String) -> int             # days since 1970-01-01, for "the day after"; -1 when day is not a day key

class_name RunData extends RefCounted                  # src/run/run_data.gd: segments, packs, run plan and cards, checked. Read only.
const BANDS: int = 6                                   # 3 waves each: 18 waves and 17 drafts (2.10)
static func check(files: Dictionary, catalog: Catalog) -> PackedStringArray   # files: 2.12
static func from_data(files: Dictionary, catalog: Catalog) -> RunData         # null when check() finds anything
# run.json (2.10)
var strength_start: int
var strength_step: int
var start_gold: int                                    # Normal
var gates: int
var towers: Array[StringName]                          # the towers a run starts with
var rows: Dictionary                                   # {"top": int, "middle": int, "bottom": int}
var spots_min: int                                     # spots [lo, hi]
var spots_max: int
var sockets_min: int                                   # sockets [lo, hi]
var sockets_max: int
var bands: Array[Array]                                # 6 lists of creature ids (StringName), band 1 first
var weights: Dictionary[StringName, int]               # card kind (&"tower", &"perk", &"gate", &"economy", &"risk") to its draft weight
# The other files, each in its file's order
var segment_ids: Array[StringName]                     # index.json
var packs: Array[Dictionary]                           # packs.json, in the pack shape below
var cards: Array[Dictionary]                           # cards.json, in the card shape below
func card(id: StringName) -> Dictionary                # the card shape; {} when unknown
func card_ids() -> Array[StringName]                   # cards.json order
func pool(counters: Dictionary) -> Array[StringName]   # 2.11, cards.json order; counters as Progress.unlock_counters(), a missing one is 0
func segment(id: StringName) -> Dictionary             # the segment shape; {} when unknown
func segments_of(kind: StringName) -> Array[Dictionary]   # &"top", &"middle" or &"bottom", in index order
func segments_under(upper_id: StringName) -> Array[Dictionary]   # the middles that fit under a top, or the bottoms under a middle (2.9),
                                                       # in index order; [] under a bottom or an unknown id
func packs_of(band: int, boss: StringName = &"") -> Array[Dictionary]   # one band's packs in packs.json order; with a boss, only the
                                                       # band 6 packs naming it
func boss_ids() -> Array[StringName]                   # the bosses that have a band 6 pack, in enemies.json order
# A12 adds MAX_TIERS, tiers, and a tier parameter (default 0) to pool, card_ids, segments_of, segments_under, packs_of
# and boss_ids (14.8)
# A13 adds NORMAL_TIERS and advanced, and MAX_TIERS becomes 12 (15.7); A13f adds boss_pct and advanced_boss_strength() (15.24)
# A13g adds BY_TIER_FIRST, STRENGTH_PCT_MIN, STRENGTH_PCT_MAX, strength_pct_by_tier and advanced_strength_pct(), and a
# tier parameter (default 0) to advanced_boss_strength() (15.29)

class_name MapAssembler extends RefCounted             # src/run/map_assembler.gd
static func assemble(run_seed: int, data: RunData, catalog: Catalog) -> LevelData   # plan(), then build(); null on a data bug or a seed
                                                       # outside 0 to 2^32 - 1
static func plan(run_seed: int, data: RunData) -> Dictionary   # steps 1 to 3: {"boss": StringName, "top": StringName, "middle": StringName,
                                                       # "bottom": StringName, "packs": Array[StringName] (one per band, band 1 first)};
                                                       # {} when data is null, the seed is outside 0 to 2^32 - 1, or a pick has
                                                       # nothing to choose from
static func build(data: RunData, catalog: Catalog, top_id: StringName, middle_id: StringName, bottom_id: StringName, pack_ids: Array[StringName]) -> LevelData
                                                       # steps 4 and 5 for these segments and one pack per band, band 1 first; null below
static func generator(run_seed: int, tag: String, index: int) -> RandomNumberGenerator   # seeded with RunSeeds.derive(run_seed, tag, index)
# A12 adds a tier parameter (default 0) to assemble and plan (14.8)
# A13 adds an advanced parameter to assemble, plan, build and RunSession.start, a tier parameter to build, and
# RunSession.advanced (15.7)

class_name RunCards extends RefCounted                 # src/run/run_cards.gd: the card checks of 2.11, internal except:
static func has_stat(tower: TowerType, stat: String) -> bool   # the tower's kind has the stat, as 2.11's perk rule reads it

class_name RunPacks extends RefCounted                 # src/run/run_packs.gd: the pack checks of 2.9, internal except:
static func spawn_total(groups: Array, catalog: Catalog, effects: Array[Dictionary]) -> int
                                                       # creatures one wave spawns, counting split_count for each splitter: groups in the
                                                       # pack shape, with a risk card's normalized effects ([] for none) applied as 2.8 says

class_name RunSession extends RefCounted               # src/run/run_session.gd: one run around its Battle
const FORMAT: int = 1
static func start(run_seed: int, day: String, relaxed: bool, pool: Array[StringName], data: RunData, catalog: Catalog) -> RunSession
                                                       # day "" for a normal run. A daily passes a day key, run_seed equal to
                                                       # RunSeeds.daily_seed(day), and relaxed false. null when the seed is
                                                       # outside 0 to 2^32 - 1, when a daily breaks its rules, when the pool is
                                                       # not 1 to 256 known cards with no repeats or holds no economy card that
                                                       # is not once, or when the map cannot be built.
var battle: Battle                                     # every field is read only
var run_seed: int
var daily: bool                                        # day is not ""
var day: String                                        # the day a daily belongs to; "" for a normal run
var pool: Array[StringName]
var picks: Array[StringName]                           # in pick order
func drafts_owed() -> int                              # the cleared waves among waves 1 to 17, less the picks made; never below 0
func draft_open() -> bool                              # drafts_owed() > 0 and the battle is in BUILD
func offers() -> Array[StringName]                     # the open draft's cards, 1 to 3; [] when no draft is open
func pick(card_id: StringName) -> StringName
func card(id: StringName) -> Dictionary                # the card's data from RunData (the card shape below); {} when unknown
func start_next_wave() -> StringName
func risk_card() -> StringName                         # the picked risk card still waiting for its wave; &"" for none
func result() -> Dictionary                            # {"won": bool, "waves": int, "lives": int, "reached": int, "risks": int}
func to_data() -> Dictionary                           # 5.5, without the battle
static func from_data(data: Variant, battle: Battle, run_data: RunData) -> RunSession   # 5.6; null when invalid, a pool with no
                                                       # economy card that is not once included
# A12 adds a tier parameter (default 0) to start, and var tier (14.8)

class_name Daily extends RefCounted                    # src/run/daily.gd: RULES 15
const STREAK_MAX: int = 100000                         # the streak ceiling of 5.5
static func is_better(a: Dictionary, b: Dictionary) -> bool   # a win beats a loss; between wins more lives; between losses more waves;
                                                       # a tie keeps b. An empty b is no result yet, which any a beats; an empty a
                                                       # never wins. A field of the wrong type counts as false or 0.
static func streak_after(streak: int, last_day: String, day: String) -> Dictionary   # {"streak": int, "day": String}
static func shown_streak(streak: int, last_day: String, today: String) -> int        # 0 unless last_day is today or yesterday
```

- The shapes RunData returns. Each getter returns a copy; `packs` and `cards` are the held arrays, read only.
  - Card: `{"id": StringName, "kind": StringName, "tower": StringName (&"" for none), "name": String, "text": String, "once": bool, "unlock": {} or {"counter": String, "at": int}, "effects": Array[Dictionary]}`, the effects as checked plain data (`Modifiers.normalize_all`).
  - Segment: `{"id": StringName, "kind": StringName, "grid": PackedStringArray, "top_ports": Array[int], "bottom_ports": Array[int], "spots": int, "sockets": int}`. Ports are columns (2.9). A top segment's `top_ports` and a bottom segment's `bottom_ports` are empty.
  - Pack: `{"id": StringName, "band": int, "boss": StringName (&"" in bands 1 to 5), "waves": Array}`, 3 waves, each `{"groups": Array}` of `{"enemy": String, "count": int, "entrance": int (1 or 2), "at_ms": int, "every_ms": int}`, in the file's units. A band 6 pack's third wave, the boss wave, also holds `"strength": int` (2.9).
- `MapAssembler.build()` returns null when data or the catalog is missing, a segment is unknown or of the wrong kind, `pack_ids` is not one known pack per band in band order, the band 6 pack's boss wave has no `strength`, the level fails `LevelData.check`, or its build spots or gate sockets fall outside run.json's `spots` and `sockets`. It does not check that the segments fit (2.9): pick them with `segments_under()`.
- `RunPacks.spawn_total()`: `count_pct` scales the given groups, and an `add_group` group comes at its card's count (2.8). This is the count 2.9's spawn bound limits.
- RunSegments (src/run/run_segments.gd) is internal to src/run/.
- `RunSession.result()`: `won` is true once the battle is WON; `waves` the waves cleared (`battle.result()["waves_cleared"]`); `lives` the lives left, at least 0; `reached` the highest wave number started (`battle.waves_started`); `risks` the risk cards picked. The App uses it for an abandoned run too, which counts as lost at its current wave (RULES 14.7).
- `Daily.streak_after`: the day after `last_day` adds 1 and moves the day; `last_day` itself or an earlier day changes nothing; anything else, `""` included, starts again at 1 on `day`. A `day` that is not a day key changes nothing. The streak never goes past `Daily.STREAK_MAX`.
- A daily run belongs to the day it started, even if it ends after midnight (RULES 15). If the phone's date is not a day key (before 2026-01-01 or after 2200-12-31), the Daily button says "Check the phone's date." and starts no new daily. A saved daily still resumes.

### 3.5 Files and saves: src/save/ (sim-engineer)

```gdscript
class_name JsonFile extends RefCounted                 # src/save/json_file.gd: the only JSON file reader and writer
## {"status": StringName, "data": Variant, "text": String}. Status: &"ok", &"missing", &"locked" (exists, cannot be opened)
## or &"bad" (over max_bytes, a NUL byte or a byte of 0x80 or above, or not valid JSON). "data" is null and "text" "" unless ok.
static func read(path: String, max_bytes: int) -> Dictionary
static func probe(path: String) -> StringName          # &"missing", &"locked" or &"ok" (it opens); reads nothing
static func is_ascii(bytes: PackedByteArray) -> bool   # no NUL byte and no byte of 0x80 or above
static func to_text(data: Dictionary) -> String        # JSON with sorted keys; "" when it is not plain ASCII
static func write_atomic(path: String, data: Dictionary, backup_of: String = "") -> bool   # section 5.3; only inside user://
                                                       # backup_of: the text the caller last wrote or loaded as valid at path
static func write_text(path: String, text: String, backup_of: String = "") -> bool   # write_atomic for text from to_text()
static func remove(path: String) -> bool               # true when no file is there afterwards

class_name GameData extends RefCounted                 # src/save/game_data.gd: every bundled data file, checked (2.12)
static func load_from(root: String = "res://data") -> GameData
var problems: PackedStringArray                        # empty when every file is valid
var catalog: Catalog
var campaign: Array[Dictionary]                        # [{"id": StringName, "name": String, "levels": Array[StringName]}]
var levels: Dictionary[StringName, LevelData]
var run: RunData                                       # from the files of 2.12; null when any run file has a problem

class_name SaveStore extends RefCounted                # src/save/save_store.gd: every save file (section 5)
func _init(dir: String = "user://") -> void            # tests pass a folder under user://tests/; one outside user:// is refused
func load_settings() -> Settings
func save_settings(settings: Settings) -> bool
func load_progress() -> Progress
func save_progress(progress: Progress) -> bool
func load_games(game: GameData) -> Array[SavedGame]    # every valid saved game, most recent first; an invalid one is deleted
func save_game(saved: SavedGame) -> bool               # gives it the next order number, then writes its mode's file; false when
                                                       # can_save() is false or the write failed
func delete_game(mode: StringName) -> void
func is_locked(file_name: String) -> bool              # true when this launch leaves that file alone (5.4), for example "progress.json"
func load_daily() -> DailyRecord
func save_daily(daily: DailyRecord) -> bool

class_name Settings extends RefCounted                 # src/save/settings.gd
var sound_on: bool = true                              # sound effects, and the master switch: off silences the music too
var music_on: bool = true                              # A12: the music, heard only while sound_on is on too (5.5)
func to_data() -> Dictionary
static func from_data(data: Variant) -> Settings       # any bad field falls back to its default

class_name Progress extends RefCounted                 # src/save/progress.gd
var levels: Dictionary[StringName, int]                # level id to star bits 0 to 7, the union of every win
var twists: Array[StringName]                          # levels whose Twist was won
var seen: Array[StringName]                            # towers, creatures and levels whose card or hint already showed by itself
var counters: Dictionary[StringName, int]              # the five counters of RULES 14.6 (5.5)
func record_level(id: StringName, bits: int) -> void
func record_twist(id: StringName) -> void
func mark_seen(id: StringName) -> void
func bump(counter: StringName, amount: int) -> void    # adds, saturating at the ceiling
func raise(counter: StringName, value: int) -> void    # keeps the larger value, for best_run_wave
func stars() -> int                                    # star marks over every recorded level, unknown ids included (5.5)
func cleared(id: StringName) -> bool                   # the level was won at least once (star bit 1)
func level_open(game: GameData, id: StringName) -> bool   # RULES 16
func region_open(game: GameData, index: int) -> bool
func runs_open(game: GameData) -> bool                 # the roguelite and the daily
func twist_open(id: StringName) -> bool                # 3 stars on that level
func unlock_counters() -> Dictionary                   # the counters plus "stars" and "twists_cleared", for RunData.pool (phase 7)
func tier(game: GameData) -> int                       # A12: the player's content tier (14.8)
func to_data() -> Dictionary
static func from_data(data: Variant) -> Progress

class_name SavedGame extends RefCounted                # src/save/saved_game.gd: one level or run in progress
const LEVEL: StringName = &"level"                     # the modes; also RUN (&"run") and DAILY (&"daily")
var mode: StringName                                   # &"level", &"run" or &"daily"
var order: int                                         # higher is more recent; SaveStore sets it
var level_id: StringName                               # the campaign level; &"" for runs
var twist: bool
var battle: Battle
var run: RunSession                                    # the RunSession around battle for modes run and daily; null for a campaign level
func can_save() -> bool                                # a known mode and a battle in BUILD or WAVE; a run or daily also needs its run
                                                       # around this battle, a daily with a day and a run without; a campaign level
                                                       # has no run
func to_data() -> Dictionary                           # the 5.5 shape
static func from_data(data: Variant, game: GameData) -> SavedGame   # null when any field is invalid (5.5, 5.6); a run or daily
                                                       # needs game.run

class_name DailyRecord extends RefCounted              # src/save/daily_record.gd
var day: String                                        # "" or the day of `best`
var best: Dictionary                                   # that day's best {"won": bool, "waves": int, "lives": int}; {} for none
var streak: int
var streak_day: String                                 # the last counted day
var tier: int                                          # A12: the content tier of day's daily (14.8)
func record_finish(day: String, result: Dictionary, tier: int = 0) -> void   # uses Daily.is_better and Daily.streak_after; tier: A12 (14.8)
func to_data() -> Dictionary
static func from_data(data: Variant) -> DailyRecord
# A13 adds Scores (scores.json), CustomMap with the map store in SaveStore, and SavedGame's mode CUSTOM (15.8, 15.9)
```

- `DailyRecord.record_finish(day, result)`: `day` is the day the finished daily belongs to, and `result` is `{"won", "waves", "lives"}` from `RunSession.result()`; other keys are ignored. A `day` that is not a day key changes nothing. The streak becomes `Daily.streak_after(streak, streak_day, day)`. The result is kept as a bool and two ints from 0 to 1,000: a missing field, or one of the wrong type, counts as false or 0, as `Daily.is_better` reads it. The best: a `day` later than the record's `day` (or a record with none) replaces it; the same day keeps the better of the two by `Daily.is_better`; an earlier day leaves it alone. Day keys compare as text, which is date order.
- The Daily button shows `best` only while the record's `day` is today, and the streak through `Daily.shown_streak`.

### 3.6 Screens and app glue: src/ui/, scenes/ui/ (ui-engineer)

```gdscript
class_name App extends Control                         # src/ui/app.gd, root of scenes/ui/app.tscn
## Creates GameData, SaveStore, Settings, Progress, the saved games and AudioService once and passes them down with setup().
## Routes between screens, saves on lifecycle notifications, handles the back button.
signal sound_changed(on: bool)                         # the Settings sound effects toggle
signal music_changed(on: bool)                         # A12: the music toggle, from Settings
signal continue_requested()                            # the mode screen's taps; the battle flow answers them (Roguelite and Daily from U3)
signal campaign_requested()
signal roguelite_requested()
signal daily_requested()
func build() -> void                                   # the layers and the front door; _ready calls it, tests may call it first
func apply_layout(window: Vector2, safe: Rect2) -> void   # lays out every screen and modal; called on every resize
func leave_app() -> void                               # the app is being left: BattleScreen.pause_for_leave(), else a save (step 4)
func handle_back() -> StringName                       # &"modal", &"page", or &"quit" when nothing is left (the caller quits)
func push_screen(screen: ScreenFrame) -> void          # only the top screen shows
func pop_screen() -> void                              # the front door is never removed
func current_screen() -> ScreenFrame
func open_modal(modal: Modal) -> void                  # above every screen; the App frees it when it closes
func top_modal() -> Modal                              # null for none
func open_mode() -> void
func open_info() -> void
func open_settings() -> void

class_name Layout extends RefCounted                   # src/ui/layout.gd (section 7); logical px of the 1080 wide base
const LANDSCAPE_BELOW: float = 1.5
const MIN_TOUCH: float = 160.0                         # at least 48 dp on every screen in 7.4
const PAD: float = 36.0                                # outer padding of every screen, inside the safe area
const CONTENT_MAX: float = 1100.0                      # text pages never get wider
const GESTURE_MARGIN: float = 64.0                     # Android: the least room kept clear under the safe area, for the gesture bar (7.4)
static func is_landscape(window_size: Vector2) -> bool # height < 1.5 x width
static func safe_rect(viewport: Viewport) -> Rect2     # the display safe area in viewport coordinates. On Android (OS.has_feature("android"))
                                                       # it keeps GESTURE_MARGIN clear at the bottom. A viewport that is not a Window gets
                                                       # its whole rect.
static func safe_in_viewport(full: Vector2, window_px: Vector2, window_pos: Vector2, safe_screen: Rect2, min_bottom: float = 0.0) -> Rect2
                                                       # the pure part of safe_rect, for tests: the safe area mapped into the viewport, or
                                                       # the whole viewport when the display reports nothing useful, then keep_bottom_clear()
static func keep_bottom_clear(safe: Rect2, full: Vector2, min_bottom: float) -> Rect2   # safe, shortened so at least min_bottom of the
                                                       # viewport stays clear below it. Unchanged when its bottom inset is already that big,
                                                       # or when it would be left shorter than MIN_TOUCH.
static func content_width(window_width: float, safe: Rect2) -> float   # the safe width less padding, capped at CONTENT_MAX

class_name BattleClock extends RefCounted              # src/ui/battle_clock.gd: real time to whole ticks, counted in whole microseconds
var speed: int = 1                                     # 1, 2 or 3; every level and run starts at 1 (RULES 4.8)
var paused: bool = false
const TICK_US: int = 50000                             # one tick, Sim.MS_PER_TICK
const MAX_FRAME_US: int = 250000                       # a long frame or a return from the background never bursts
const MAX_TICKS_PER_FRAME: int = 6
func advance(delta: float) -> int                      # whole ticks to run now; 0 while paused
func alpha() -> float                                  # 0 to 1: how far between the last tick and the next
func reset() -> void                                   # drops the leftover time

class_name BattleScreen extends ScreenFrame            # src/ui/battle_screen.gd: map, HUD, panels, input
signal save_requested()                                # a build phase began, a wave started or was called early (step 4), a card was picked,
                                                       # the HUD pause button paused the game, or Pause opened
signal ended(result: Dictionary)                       # won, lost, or abandoned from Pause after a confirm (then won is false). result is
                                                       # Battle.result() plus "abandoned", "relaxed" and "twist" (the battle has Twist effects)
signal left()                                          # "Back to menu" in Pause; the game stays saved
signal restart_confirmed()                             # A12: Restart in Pause, after a confirm; the App starts the game again (below)
signal sound_changed(on: bool)                         # U8: the HUD's sound button; on is what the sound should be now
var stars_in_play: bool = true                         # false in a run or daily (set_run sets it). Star lines and star warnings
                                                       # need it true and a battle with no Twist.
func setup(battle: Battle, audio: AudioService, progress: Progress, region: StringName = &"lantern_hill") -> void   # region: A12 (14.11)
func set_run(run: RunSession) -> void                  # after setup(): this battle is a run or daily (below)
func apply_layout(window: Vector2, safe: Rect2) -> void   # from ScreenFrame; the App calls it on every resize (7.5)
func pause() -> void                                   # freezes the clock and opens Pause
func is_paused() -> bool
func needs_pause_menu() -> bool                        # a wave is on, Pause is not open, and the clock runs or only the HUD's Paused strip
                                                       # holds it. False while a first sight card holds the wave.
func pause_for_leave() -> bool                         # the app is being left: when needs_pause_menu(), pause() and true (Pause's
                                                       # save_requested has saved). Else false and the caller saves. While a first sight
                                                       # card holds the wave, Pause opens when the card closes, as after a resize (7.5).
func set_sound_state(sound_on: bool) -> void           # U8: what the HUD's sound button shows (below)

class_name Links extends RefCounted                    # src/ui/links.gd (section 8)
```

- ScreenFrame (every full screen) and Modal (Settings, Pause, the confirm dialog) are the base classes in src/ui/. BattleScreen opens PausePanel with `App.open_modal()`, and Info and Settings with `open_info()` and `open_settings()`. Other App members are internal.
- The other screens are used only inside src/ui/, so their signals can change without a contract change: FrontDoor, ModeScreen (the Continue card, Campaign, Roguelite, Daily), LevelSelect, LevelCard (RULES 10.5: name, waves, gates, the three star lines, stars earned, the hint, Normal or Relaxed with Normal always preselected, the Twist once open), WavePreview, InfoCard (first sight), PausePanel (Resume, Info, Settings, "Back to menu" with the game kept saved, "Restart" (A12) and "Abandon" side by side, each after a confirm, the quiet coffee row), SettingsPanel (sound effects, music (A12), About), InfoScreen, AboutScreen, EndPanel, ConfirmDialog, and in phase 7 RunCard, DraftPanel and RunEndPanel.
- A13 (15.14): CampaignMap replaces LevelSelect, and ScoreScreen, MapsScreen and MapEditor join these screens. BattleScreen scrolls tall maps (15.4). The App gains `clock_source` (15.7).
- `BattleScreen.set_run(run)`: call it after `setup()`. It sets `stars_in_play` false, so Pause shows no star lines and nothing warns about stars. Every call of the next wave goes through `run.start_next_wave()`. While a card is owed, the call button says "Pick a card first" in a build phase or "Card due next" during a wave, with the locked look, and a tap shows the sentence of 3.4. Card names and texts come from `run.card()`, and the owed count from `run.drafts_owed()`.
- Phase 7 additions to those screens:
  - LevelCard: once `Progress.twist_open()`, a Twist part after the level's own: the Twist's name and text from the level file, whether it is cleared (a check mark and words), its own Normal or Relaxed choice with Normal preselected, and a button to play it. A saved game of the Twist offers Resume in that part, and a saved game of the level itself in the level's part.
  - Playing a Twist: the battle gets the level's `twist_effects` (step 3) and is saved with `twist` true. On every fresh start (tick 0, no wave started) the Twist's rule is the first hint, "Twist: " and its text, in place of the level's own hint and highlight. Closing it marks nothing seen, so the next fresh start shows it again. A Twist has no stars and no star warnings. A Twist win, on Normal or Relaxed, records the Twist (`Progress.record_twist`) and no stars (RULES 13). The Continue card says "Level 1-2 Twist" where a level says "Level 1-2".
  - PausePanel: in a campaign level that is not a Twist, the three star lines with Earned, Not yet or Lost (2.7). In a Twist, the Twist's name and text in their place. A run or daily shows neither.
  - EndPanel, for a campaign level or Twist: a Twist (`result["twist"]`) says "Twist cleared" or "Twist lost", with no stars and no next level. After a Normal loss of a campaign level that is not a Twist, one more line: "Stuck? Relaxed gives N lives and more gold.", with N worked out from rules.json (`start_lives * relaxed_lives_pct / 100`) (FUN_REVIEW_R1 item 9).
  - RunEndPanel, for a run or daily that was won or lost: "Run won", "Run lost", "Daily won" or "Daily lost", the waves cleared of 18 and the lives left (RULES 14.7). A daily also shows its day, the day's best and the shown streak, as they stand after this run is recorded. After a Normal loss of a normal run, EndPanel's Relaxed line. Then Try again (Play again after a win) and Menu.
  - RunCard: before a normal run, what a run is, then Normal or Relaxed with Normal preselected and the lives and gold each gives (from the sim), then Start. Before the daily: the day, its best result so far and the shown streak, then Start (always Normal). With a saved game of that mode, Resume comes first and Start says "Start over". When the phone's date is not a day key, the daily card says "Check the phone's date." and has no Start, though Resume still shows for a saved daily. The card reads no clock and no file: the App passes the day, the best and the streak in.
  - DraftPanel: opens by itself whenever `run.draft_open()`, in portrait as a sheet like the build panel and in landscape in the side column, so the map stays readable. It shows each offer's kind in words, name and text, with the tower's silhouette for tower and perk cards and a glyph for the other kinds (`Silhouettes.draw_glyph`: gate, coin for economy, moon for risk). A pick takes a tap on a card, then Take. It cannot be skipped, and the next draft owed opens after it. While it is open, taps on the map and gate drags do nothing, and no other battle panel opens. The back button never closes it: back opens Pause, as in a battle with no panel open.
  - WavePreview: in a run, the waiting risk card (`run.risk_card()`) shows first, as a row at the top of the open preview with its name and text, and as a chip at the start of the strip (RULES 9.1).
  - InfoScreen: every tower, creature and boss from the data, and the rules of Twists, runs, cards and the daily (RULES 13 to 15).
- A12 additions (Bart, 2026-10-28):
  - **Restart.** Pause has Restart beside Abandon. Each asks first, and the Restart question says in plain words what happens to this game. On a yes, BattleScreen sends `restart_confirmed`, and the App ends the game and starts it again. A campaign level or Twist starts over on the same difficulty and records nothing, like an abandoned one. A run or daily follows the start over rule (RULES 4.10, 14.7): it counts as lost at its current wave and records what an ended run records (step 5). Then a new run starts: after a normal run, a new one on the same difficulty, as the run card's Start makes it; after a daily, its own day's daily again, with the same seed and tier.
  - **The sound button (U8, Bart 2026-10-30).** The battle HUD has a small round button beside the call button: a speaker, crossed out when the sound is off, so it never relies on color. A tap turns the whole sound on or off, sound effects and music together: it flips the master switch `Settings.sound_on` (the "Sound effects" row in Settings), the App saves it and calls `AudioService.set_enabled()`, the same path the Settings row uses. It never changes `music_on`, so turning the sound back on restores the player's own music choice. The button is never dimmed or disabled. Settings keeps its two rows, "Sound effects" (`sound_on`, the master switch) and "Music" (`music_on`); a change made with the HUD button shows in the Settings row the next time it opens. The Music row keeps its value while sound effects are off.
  - **Finger scrolling.** Every button is a `TapButton` (src/ui/tap_button.gd). Once a finger that went down on one has moved 24 px (`DEADZONE`) up or down, the button scrolls the nearest ScrollContainer above it that scrolls vertically, following the finger, and lets go of its press, so the lift is not a tap. A finger that stays inside 24 px still taps. `BattlePanel` (src/ui/battle_panel.gd, the base of the HUD and every battle panel) uses `MOUSE_FILTER_PASS`, so a drag that starts on a panel's background reaches the scroll container above it too, while the map under the panel still gets no touch.

App flow:

1. **Launch.** `GameData.load_from()`. If it has problems, show the damaged message and stop. Load settings, progress and the saved games (an invalid one is deleted), and the daily record (U3). Create the AudioService (3.8). Apply `UiTheme.build()`. Show the front door. Set `get_tree().quit_on_go_back = false`.
2. **Play** opens ModeScreen. When any game is saved, the Continue card on top resumes the most recent one in one tap. A saved game also resumes from its own way in: the Roguelite or Daily button, or the saved level's card. Playing a different campaign level or Twist while one is saved asks first; a level and its own Twist count as different, since `SavedGame` has a `twist` flag. If the player confirms, the saved game ends as if abandoned from Pause, and nothing is recorded (RULES 4.10). Roguelite and Daily stay locked until `runs_open()`. Until U3 (section 13) sets `App.RUNS_BUILT` true, the Roguelite and Daily cards are locked with "Coming in a later update." whatever the stars, and tapping them does nothing. Until then the App also starts no run or daily, loads no daily record and resumes no saved run or daily, though `SaveStore.load_games()` loads and checks them.
3. **Battle.** A campaign level: `Battle.create(level, catalog, relaxed, effects)`, where `effects` is the level's `twist_effects` when playing its Twist and empty otherwise. A normal run (phase 7): the App draws the seed (3.4), then `RunSession.start(seed, "", relaxed, game.run.pool(progress.unlock_counters()), game.run, game.catalog)`. The daily: `RunSession.start(RunSeeds.daily_seed(today), today, false, game.run.card_ids(), game.run, game.catalog)`, where `today` is `RunSeeds.day_key(Time.get_date_dict_from_system())`. Then `BattleScreen.setup()`, and for a run or daily `set_run()`, after which every call of the next wave goes through `run.start_next_wave()`. Every battle starts at 1x, a resumed one too (Bart, hard stop B). A resumed game opens paused, on the Pause menu. Since A12 the App passes the region to `BattleScreen.setup()` (14.11), and runs and dailies start at a content tier (14.8).
4. **Saving.** On `save_requested` the App saves that mode's game. A new level, run or daily is also saved as soon as its battle opens. The HUD's call button is the only way to start a wave or call one early. When the battle takes the call, the HUD sends `wave_started` (BattleHud, internal to src/ui/) and BattleScreen sends `save_requested`, before any tick runs, so the save holds the moment the wave started. A refused call saves nothing (QA 2026-10-27 m1, section 6). `NOTIFICATION_APPLICATION_PAUSED`, `NOTIFICATION_APPLICATION_FOCUS_OUT` and `NOTIFICATION_WM_CLOSE_REQUEST` call `leave_app()`. With a game open, it calls `battle_screen.pause_for_leave()`. During a wave with no Pause menu up, whether the clock runs or only the HUD's Paused strip holds it, that opens the Pause menu, whose `save_requested` saves the game at that tick (QA 2026-10-26, p1). Otherwise (a build phase, Pause already open, or a first sight card holding the wave) the App saves the game itself, and a card that holds the wave opens Pause when it closes. Settings and progress save when they change.
5. **End.** On `ended` the App deletes that mode's saved game, then records and saves. A won campaign level records its stars (`Progress.record_level`). A won Twist, on Normal or Relaxed, records the Twist (`Progress.record_twist`) and no stars. A run or daily records the counters, and a daily the daily record (U3). Then EndPanel shows for a campaign level or Twist, and RunEndPanel for a run or daily (U3). An abandoned game shows no end panel: the App goes back to the front door. An abandoned campaign level or Twist records nothing. An abandoned run or daily counts as lost at its current wave (RULES 14.7). For a run or daily, from `run.result()` (RULES 14.6): `raise(&"best_run_wave", reached)`; on a win `bump(&"runs_won", 1)`, also `bump(&"runs_won_normal", 1)` when not Relaxed, and `bump(&"risky_wins", 1)` when `risks` is 3 or more; for a daily, won, lost or abandoned, `bump(&"dailies_finished", 1)` and `DailyRecord.record_finish(run.day, result, run.tier)` with `won`, `waves` and `lives` from `run.result()` (the tier since A12, 14.8).
6. **Back button.** One press does exactly one step. `handle_back()`: close or answer the top modal first (a first sight card closes whole and counts as read), then go back one screen. A page opened from a modal, such as About from Settings, goes back before that modal closes. In a battle, an open build, tower or creature panel closes first, and the next press opens Pause. In the short wait between a battle's end and its end panel, a press shows the panel at once. On the front door or the damaged message, quit; everything is already saved. `handle_back()` returns `&"modal"` for a closed modal, a closed battle panel, Pause opening, or the end panel shown at once. A back press from the go-back notification and one from `ui_cancel` go through one entry that ignores a second press within 150 ms.
7. **Resize.** The App connects its viewport's `size_changed` and calls `apply_layout(window, safe)` with `Layout.safe_rect()`, which lays out every screen and modal (7.5).
8. **Debug builds** (`OS.is_debug_build()`) add a `PerfProbe` (3.7) that watches the open battle and its map view through `watch()`. BattleScreen times each `battle.step()` with `Time.get_ticks_usec()` and passes it to `record_tick_usec()` (9.2). Release builds do none of this.

First sight (RULES 9.2, 9.6): a tower's card opens at the start of the first level that offers it, a creature's card in the build phase before the first wave that brings it, and also, with the wave paused, when a creature of a kind the player has not seen first appears on the map (a wave called early, a released creature). A level's hint shows at its first start and closes when the player taps it or the first wave starts. In a Twist the Twist's rule takes its place (Playing a Twist, above). A tower or creature goes into `Progress.seen` only when the player closes its card, and a level when its hint closes. A creature keeps its "New" tag in the preview until the wave that brings it starts. In a run (phase 7), a tower's card opens after the player picks the tower card that adds it, if the tower is not in `Progress.seen`.

### 3.7 Render: src/render/, shaders/ (render-engineer)

```gdscript
class_name MapView extends Node2D                      # src/render/map_view.gd
const CELL: float = 128.0                              # local px per cell; fit() scales the node
func setup(battle: Battle, region: StringName = &"lantern_hill") -> void   # builds the static map layer and the entity pools; region: A12 (14.10)
func fit(rect: Rect2) -> void                          # rect in the parent's coordinates; position and scale so the map fills it
func cell_at(global_point: Vector2) -> Vector2i        # a global canvas position to a cell; (-1, -1) outside the map
func enemy_at(global_point: Vector2) -> int            # the nearest creature within reach of a finger; -1 for none
func sync(alpha: float) -> void                        # every frame: adds, moves and frees entity nodes from battle state
func play_events(events: Array[Dictionary]) -> void    # projectiles, puffs, sparkles, gate effects; phase 7 adds heals,
                                                       # gate breaks and a small coin glint on each `defeated` with gold
func show_routes(routes: Array[Dictionary]) -> void    # Battle.routes() entries; [] hides the lines
func show_refused(cell: Vector2i) -> void              # the crossed out gate on that socket for 1.5 s (RULES 7.4)
func show_range(cell: Vector2i, reach: int, boost: bool) -> void   # reach in hundredths of a tile; boost: a Bakery's reach and the towers it would boost; (-1, -1) hides it
func show_selection(cell: Vector2i) -> void            # (-1, -1) hides it
func show_hint(cell: Vector2i) -> void                 # (-1, -1) hides it

class_name PerfProbe extends Node                      # src/render/perf_probe.gd: debug builds only (section 9)
func watch(battle: Battle, view: MapView = null) -> void   # what it reports on
func record_tick_usec(usec: int) -> void               # how long one Battle.step() took, from BattleScreen
```

- MapView draws in its own local space, where a cell is `CELL` pixels, with `MapArt` and `Silhouettes` (3.9). `fit()` changes only the node's position and scale, so a fold re-fits one transform and every child, particles in flight included, keeps its place.
- Towers and creatures draw in row order, lower on the screen in front, because a tower reaches up to 0.85 of a cell above its center. Creatures are drawn facing right; MapView flips a creature's node to face left. `frame` steps a 4 frame walk or flap cycle.
- A creature the sim has removed stays drawn until the shot that hit it lands, then puffs into sparkles. While a wave is paused (the game time, tick plus alpha, has not moved since the last `sync()`; MapView keeps this in `_frozen`), MapView hides such creatures at once (`_hide_dying()`), so a paused map shows only what the battle holds. They stay hidden after Resume and puff when their shot lands. `visible_ghost_count()` counts the ones still drawn whole, for tests; it is 0 while paused (QA 2026-10-26, p2).
- Gate looks (phase 7). A placed gate takes the first look that applies: `BROKEN` while it is broken, until it mends (RULES 9.7; a locked gate can break too, RULES 14.6); `OPEN` while `battle.gates_open` is true, even when the gate is fixed, because it blocks nothing then (4.2, `closed_cells()`); `FIXED` for a Twist's `fixed_gates` or a gate locked by `gates_stay`; else `CLOSED`. So OPEN wins over FIXED (DM, 2026-10-24). An empty socket is `SOCKET`, and a refused drop shows `REFUSED` (`show_refused()`).
- `MapAtlas.add_gates()` (src/render/map_atlas.gd) bakes every look: it loops over `MapArt.Gate.size()`, never a fixed count.
- A13: taller maps scroll in their slot (15.4), the atlas holds tiers up to 6, and tower damage draws bars and marks (15.13).

### 3.8 Audio: src/audio/ (audio-engineer)

```gdscript
class_name AudioService extends Node                   # src/audio/audio_service.gd
func _init(gated: bool = OS.has_feature("mobile")) -> void   # gated: silent until the app is in front (below); tests pass true on a desktop
func set_enabled(on: bool) -> void                     # the sound effects switch, and the master switch: off silences the music too
func set_music_on(on: bool) -> void                    # A12: the music switch; music plays only while both switches are on
func is_music_on() -> bool                             # A12: the music switch, whatever set_enabled says
func play_events(events: Array[Dictionary]) -> void    # battle events to sounds, with caps (section 9)
func play_ui(sound: StringName) -> void                # &"tap", &"refuse" (RULES 7.4) or &"star"
func set_music(track: StringName) -> void              # &"menu", &"battle", or &"" for silence
func is_in_front() -> bool                             # the app is in front, or the service is not gated
```

- The App creates the service with `AudioService.new()`, adds it as its own child (no autoload), and calls `set_enabled(settings.sound_on)` and, since A12, `set_music_on(settings.music_on)` once at boot, then again whenever either setting changes (3.6, the sound button). It passes the service down with `setup()`.
- AudioService makes its Sfx and Music buses at run time, so project.godot and the bus layout need nothing.
- A shot's sound comes from the `fired` event's `tower` and `spec` (3.1).
- A12 adds the sounds of 14.11, and A13 those of 15.14.
- Sound only in front, on phones (QA 2026-10-26). A service made on a phone (`OS.has_feature("mobile")`) is gated: it starts silent and comes to the front on `NOTIFICATION_APPLICATION_RESUMED` or `NOTIFICATION_APPLICATION_FOCUS_IN`. If neither arrives, its second frame counts as in front (`FRONT_FRAMES`), because a frame is drawn only once the activity has a surface. That fallback ends at the first leave. `NOTIFICATION_APPLICATION_PAUSED` and `NOTIFICATION_APPLICATION_FOCUS_OUT` stop every voice and the music at once, with no fade. Back in front, the music last asked for starts again. Sound plays only while it is on and in front (`_can_play()`). The node gets these notifications itself, so the App forwards nothing. On a desktop, such as Windows, the service is not gated unless a test passes `gated` true, so it is always in front. Why: Android logs "AudioHardening background playback" when audio starts a moment before the activity shows or plays on after it leaves, and a future Android may mute that.

### 3.9 Theme: src/theme/ (art-director)

The art director built this. Each file's doc comments give the details. Other areas use only the members below. `InkPen` and the draws that take one in place of a canvas (`MapArt.gate_into()` and the like) are internal to the art director's code (src/theme/, tests/theme/ and the review tool in tools/icon/), with one exception: MapAtlas (src/render/) records shapes into an `InkPen` with `Silhouettes.enemy_into()`, `mark_into()` and `growth_into()` to measure and bake its sheet (since V4; A13d, 15.26). Everything takes ids from 2.2 and draws onto any `CanvasItem`, so src/theme/ uses nothing outside Godot's core types.

```gdscript
class_name Palette extends RefCounted                  # src/theme/palette.gd: the color tokens of docs/art/THEME.md, as constants

class_name UiTheme extends RefCounted                  # src/theme/ui_theme.gd
const FONT_SMALL: int = 40                             # sizes in logical px; FONT_BODY 46, FONT_BUTTON 52, FONT_TITLE 76, FONT_HUGE 112
const WEIGHT_REGULAR: int = 450                        # WEIGHT_BOLD 650, WEIGHT_HEAVY 800
static func build() -> Theme                           # every screen's Theme, Outfit throughout
static func font(weight: int = WEIGHT_REGULAR) -> FontVariation   # Outfit at 100 to 900, shared; for text drawn outside a Control
## Type variations: Button, PrimaryButton, CardButton, QuietButton; PanelContainer, Panel, CardPanel;
## Label, TitleLabel, SoftLabel, CardLabel, CardMutedLabel. Labels never sit straight on the map.

class_name Silhouettes extends RefCounted              # src/theme/silhouettes.gd: every tower and creature
const TOWERS: Array[StringName]                        # also SPECS (tower id to its 2 path ids), CREATURES, BOSSES, FLYERS
const TOWER_GROUND: float = 0.30                       # a tower's ground line: center.y + 0.30 * size
const FEET: float = 0.36                               # a walker's feet: center.y + 0.36 * size
static func draw_tower(canvas: CanvasItem, type: StringName, tier: int, spec: int, center: Vector2, size: float, flat: Color = NO_FLAT) -> void   # center: the cell center; size: the cell side
static func draw_enemy(canvas: CanvasItem, type: StringName, center: Vector2, size: float, frame: int, flat: Color = NO_FLAT) -> void   # size from enemy_size(); faces right
static func enemy_size(type: StringName, cell: float) -> float
static func has_tower(type: StringName) -> bool        # also has_enemy(type) and is_flyer(type)
static func draw_bubble(canvas: CanvasItem, center: Vector2, size: float) -> void
static func draw_drowsy(canvas: CanvasItem, center: Vector2, size: float, frame: int) -> void
static func draw_boost(canvas: CanvasItem, center: Vector2, size: float) -> void
static func draw_glyph(canvas: CanvasItem, glyph: StringName, center: Vector2, size: float, flat: Color = NO_FLAT) -> void   # &"heart", &"coin", &"moon", &"star", &"gate"
# A12: SPECS, TOWERS, CREATURES and BOSSES hold the new ids too; also MARKS and draw_mark() (14.9)

class_name MapArt extends RefCounted                   # src/theme/map_art.gd: the map, in map local pixels
enum Gate { SOCKET, CLOSED, FIXED, BROKEN, REFUSED, OPEN }   # OPEN (phase 7): a placed gate standing open under gates_open;
                                                       # it comes last, so the older looks keep their numbers
enum Route { WALK, BREAK, FLY }
static func draw_ground(canvas: CanvasItem, grid: PackedStringArray, cell: float, font: Font = null, ground: StringName = &"lantern_hill") -> void
                                                       # all that never moves; grid is LevelData.grid; ground: A12 (14.9)
static func draw_spot(canvas: CanvasItem, center: Vector2, cell: float) -> void
static func draw_base(canvas: CanvasItem, center: Vector2, cell: float) -> void
static func draw_highlight(canvas: CanvasItem, at: Vector2i, cell: float, pulse: float = 1.0) -> void
static func draw_gate(canvas: CanvasItem, grid: PackedStringArray, at: Vector2i, cell: float, look: Gate) -> void
static func draw_gate_at(canvas: CanvasItem, center: Vector2, cell: float, across: bool, look: Gate, flat: Color = ...) -> void   # across: the road runs up and down
static func draw_route(canvas: CanvasItem, points: PackedVector2Array, cell: float, style: Route, phase: float = 0.0) -> void
static func route_points(cells: Array[Vector2i], cell: float) -> PackedVector2Array   # through cell centers with the roads' round turns
static func road_runs_vertically(grid: PackedStringArray, at: Vector2i) -> bool
# A12 adds GROUNDS, ROAD_CHARS, ground_of() and draw_features() (14.9)

class_name Wordmark extends Control                    # src/theme/wordmark.gd; static draw_into(canvas, rect) for store art

class_name IconArt extends RefCounted                  # src/theme/icon_art.gd: the launcher and store icon
enum Layer { FULL, FOREGROUND, BACKGROUND, MONOCHROME }
static func draw(size: int) -> Image                   # await it; needs a rendering display, not --headless
static func draw_layer(size: int, layer: Layer) -> Image   # await it; straight alpha
static func paint(canvas: CanvasItem, rect: Rect2, layer: Layer) -> void
```

- Map cell (column, row) covers `[column * cell, (column + 1) * cell]` by `[row * cell, (row + 1) * cell]`.
- A tower stays within 0.52 of a cell left and right of its center and reaches up to 0.85 of a cell above it. An entrance's thicket reaches about 0.6 of a cell outside the map edge; its letter sign stays inside the map. The UI either leaves that room outside the map or lets the HUD or the screen edge cover part of the thicket. Nothing a player needs is drawn out there.
- `Silhouettes.FLYERS` must match the `flying` field of enemies.json, and every tower, path and creature id in data/stats/ must have a silhouette, specs in the same order. tests/theme/ checks both.
- The font is src/theme/fonts/Outfit[wght].ttf with its OFL.txt beside it, both unmodified (Bart, hard stop A). Only src/theme/ preloads the font. Everyone else uses the Theme or `UiTheme.font()`.
- A13: tiers 4 to 6, the `damaged` and `knocked_out` marks, and grounds of any height (15.12).

## 4. Routing (RULES 7)

### 4.1 The road graph

Since A12 this is the graph of 14.3: nodes are road cells, plus a second node on each bridge, and steps join neighbors as bridges and slides allow, and twin stumps. Every step is one step long. `RoadMap` builds it once per battle.

### 4.2 Gates

- A closed gate closes its socket to walkers. Flyers ignore roads and gates (RULES 6.5).
- Gates in hand: the level's `gates` (or a Twist's `set_gates`), minus fixed gates, plus `add_gates` cards, minus the gates placed. A run never holds more than `max_gates` in all.
- Gate commands work only in BUILD (RULES 7.6). A move is one step: the gate leaves its socket and closes the new one at the same moment, and the seal check looks at the result (RULES 7.2).
- A broken gate is open to every walker until the next build phase begins. Then it mends, closed, on the same socket. Under `gates_open` every gate is open and cannot be broken until the next build phase.
- `closed_cells()` is the placed gates that are neither broken nor opened by `gates_open`.

### 4.3 The shortest open route and the tie break

- `RoadMap.distances(closed)` runs one breadth first search from the base over open nodes (14.3). The result is the number of steps to the base for each node, or -1 when cut off.
- A walker at a cell center steps to an open neighbor whose distance is exactly one less. When several qualify, it takes the first in this fixed order: **south, west, east, north** (row + 1, column - 1, column + 1, row - 1), and since A12 then the twin step. These are grid directions, the same in both layouts (RULES 7.3).
- A walker decides only at cell centers. Its first step is from its entrance's center.
- Distances are worked out again only when the closed set changes: a gate command in BUILD, a gate breaking, or `gates_open` starting or ending. One search covers at most 91 cells and the bridges' second nodes.
- When distances change during a wave, every walker except breakers uses the new distances from its next cell center, even if that turns it back (RULES 7.8).

### 4.4 The seal check

- A closed set seals when any entrance has distance -1. `place_gate` and `move_gate` refuse such a set with `&"would_seal"` and change nothing (RULES 7.4).
- In BUILD no creature is on the map, and gates never close during a wave, so checking the entrances is enough.
- A saved battle is refused when its placed gates seal, in a build phase or a wave, counting broken gates and gates opened by `gates_open`: they all close again when the next build phase begins (5.6). In play every placed gate came from a build phase, where placing or moving a gate never seals, so play never fails this.
- Level files and assembled run maps must have an open route from every entrance with no gates, and with only the fixed gates closed (2.3).

### 4.5 Gate breakers (RULES 7.7)

- A creature with `break_ms` walks the breaker route: the shortest route with no gates at all, with the same tie break. `RoadMap.distances([])` gives it, once per battle. Breakers never use any other distances.
- When the next cell on its route holds a closed gate, it stops at the center of the cell before the gate and breaks that gate: `break_ms` of breaking, slowed by its slow (3.1). Then it walks on, and it breaks every closed gate on its route in turn.
- Defeated while breaking: the gate stays closed and the breaking is lost. Each breaker keeps its own timer, and the first to finish breaks the gate. When another breaker breaks it first, it walks on.

### 4.6 Flyers

A flyer flies straight from its entrance's cell center, or from the spot where its release began (RULES 6.5), to the base's cell center. Its line length comes from `Sim.isqrt` once at spawn. Its position is `fly_from + (fly_to - fly_from) * flown / fly_length`, in integers.

### 4.7 Distance to the base, for targeting

- A walker: `dist[to_node] * UNIT + (UNIT - progress)`, on the distances it walks (the breaker route for a breaker), where `to_node` is the node it is heading to (A12, 14.3).
- A flyer: `fly_length - flown`.

First picks the smallest, Last the largest, and Strong the highest max health with ties by First. Any other tie goes to the lower id (RULES 8.2).

### 4.8 Route lines (RULES 7.5)

`Battle.routes(closed)` returns one entry per entrance, in entrance order:

```
{"entrance": int,              # 1 based
 "walk": Array[Vector2i],      # the walker route from the entrance to the base; empty when sealed
 "break": Array[Vector2i],     # the breaker route when the next wave has a breaker from this entrance; else empty
 "cracks": Array[Vector2i],    # the closed gates on the breaker route
 "fly": bool}                  # the next wave has flyers from this entrance
```

- A13c adds `steps` and `fly_via`, and lines for climbers and for flyers a vane bends (15.23).
- "The next wave" includes the Twist and a waiting risk card. With `gates_open` waiting, the lines show every gate open: `walk` ignores the gates and `cracks` is empty (RULES 14.5).
- The lines show during every build phase and hide during waves. The UI shows `routes(closed_cells())`. While a gate is dragged over a socket, it shows `routes()` for the would-be closed set; over a socket where `seals()` is true, it calls `MapView.show_refused()` instead.
- The render draws `walk` solid, `break` dashed with a crack on each gate in `cracks`, and `fly` as a dotted straight line from the entrance to the base (`MapArt.Route`).

## 5. Save format

### 5.1 Files

All in `user://` (the app's private storage, removed on uninstall). Each may have a `.tmp` and a `.bak` beside it.

| File | Holds | Written | Size cap |
|---|---|---|---|
| settings.json | sound effects and, since A12, music, each on or off | when it changes | 4 KB |
| progress.json | star bits per level, Twists won, seen ids, counters | when any of it changes | 64 KB |
| game_level.json, game_run.json, game_daily.json | one saved game per mode (Bart, hard stop A), at the exact moment | when a new level, run or daily opens, when a build phase begins, when a wave starts or is called early, after a card pick, when the HUD pause button pauses the game, when Pause opens, on focus loss, app pause and close request, and when leaving the battle. Deleted when that game ends. | 1 MB each |
| daily.json (phase 7) | the day's best daily result and the streak | when a daily ends | 4 KB |

A13 adds scores.json, game_custom.json and maps/map_1.json to maps/map_50.json (15.10).

Writes are synchronous on the main thread. The largest file is under 100 KB in the biggest wave, a few milliseconds to write. A write whose text equals the last text written to that file is skipped.

### 5.2 Reading

1. A missing file means defaults, or no saved game.
2. A file is **locked** when any of its three copies (`<name>.tmp`, `<name>`, `<name>.bak`) exists but cannot be opened. Its defaults are used in memory, and nothing in this launch writes, renames or deletes any of the three, because they may hold good data (5.4).
3. A file over its cap is refused before any of it is read.
4. A NUL byte or any byte of 0x80 or above is refused before parsing. Every saved string is an id, a day key, a mode or a number in a string, so the files are plain ASCII.
5. The text goes through `JSON.new().parse()`. A parse error means invalid. Godot's parser refuses nesting past its limit cleanly (checked with 4.7.2: 600 levels parse, 2,000 fail with an error, nothing crashes). Never `str_to_var`, `bytes_to_var`, `FileAccess.get_var`, `ConfigFile`, `load()`, `ResourceLoader` or anything that can make objects from file data.
6. Then every field is checked for type, range and shape.
7. A file whose `format` is higher than this build knows is treated like a locked file, so a newer save is never overwritten by an older build. A saved game is the exception: it is deleted.

### 5.3 Writing (atomic)

1. Build the dictionary with `to_data()`: only bool, int, String, Array and Dictionary values. Vector2i becomes `[x, y]`, StringName becomes String, and an enum value becomes its lowercase name.
2. `JSON.stringify(data)` (sorted keys). Refuse to write text that is not plain ASCII.
3. Write the text to `<name>.tmp`, flush, close. Read it back and compare. On any difference, delete the `.tmp` and return false.
4. If `<name>` holds exactly the text this store last wrote or loaded as valid, rename it to `<name>.bak`. SaveStore passes that text to `JsonFile.write_atomic` as `backup_of`. With no such text, there is no backup step. If that rename fails, carry on without a fresh backup.
5. Rename `<name>.tmp` to `<name>`.
6. **A failed rename** returns false and leaves the `.tmp` in place. It holds the newest complete save, and the next load uses it. The next write tries again. On Windows, Godot's rename removes the target, then moves the file in: it fails while another program holds the target (checked with 4.7.2: the old file stays, the `.tmp` stays), and SumUp saw it fail half way while the temp file was held (the target gone, the `.tmp` kept). On Android, Godot uses POSIX rename, which replaces the file in one step. In every case a kill at any moment leaves a complete newest save in `.tmp` or `<name>`, plus the `.bak`.
7. The App logs a failed save once per launch, not every time. No error shows to the player.

### 5.4 Loading order

First every copy is probed. If any of `<name>.tmp`, `<name>` and `<name>.bak` exists but cannot be opened, the whole file is locked for the rest of this launch. Its defaults are used, or no saved game for a game file, and nothing writes, renames or deletes any of the three copies. A newer `format` in a copy of settings, progress or daily locks the file the same way (5.2). `SaveStore.is_locked()` reports it.

Then try a valid `<name>.tmp` first (it is always the newest attempt); if it is valid, rename it into place. Then a valid `<name>`. Then a valid `<name>.bak` (one save behind). A `.tmp` that fails its check is deleted. For settings, progress and daily, "valid" means a JSON object with a known `format`, and any bad field inside falls back to its own default. For a saved game, "valid" means every check in 5.6 passes. When no copy of a saved game passes, all three are deleted (`.tmp`, then `.bak`, then the file), so a bad save never comes back.

### 5.5 Shapes and ceilings

Ceilings are far above anything a real player reaches. Counters saturate at their ceiling, so the game never writes a value its own check refuses.

```json
{"format": 1, "sound": true, "music": true}
```

- settings.json: `sound` is sound effects and the master switch, and `music` (A12), an optional key, is the music. Either one missing or bad means on, so a file from before `music` loads with music on. Music plays only while both are on.

```json
{"format": 1,
 "levels": {"r1_l1": 7, "r1_l2": 3},
 "twists": ["r1_l1"],
 "seen": ["sling_post", "pumpkin_catapult", "scamp", "r1_l1"],
 "counters": {"best_run_wave": 9, "runs_won": 1, "runs_won_normal": 0, "dailies_finished": 2, "risky_wins": 0}}
```

- `levels`: at most 512 entries, keys in id form, values 0 to 7. Unknown but well formed ids are kept, so a later version's progress survives, and `stars()` counts them too. Only an edited file or a downgrade can add them, and the 512 entry cap holds the total to 1,536 stars.
- `twists`, `seen`: at most 512 ids each, no repeats.
- `counters`: the five names of RULES 14.6, each 0 to 1,000,000,000. A missing one is 0, and an unknown one is dropped.

```json
{"format": 1, "mode": "run", "order": 41, "level_id": "", "twist": false,
 "battle": {},
 "run": {}}
```

- `mode` is `level`, `run` or `daily` and matches the file name. `order` is 0 to 10^12. `level_id` is a campaign level id for `level` and `""` otherwise. `battle` holds `Battle.to_data()` (5.6). `run` is null for `level`, and `RunSession.to_data()` for `run` and `daily`.

```json
{"format": 1, "seed": 3141592653, "day": "", "pool": ["tower_bakery", "sharp_pebbles", "spare_gate", "gold_purse"], "picks": ["sharp_pebbles"]}
```

- `RunSession.to_data()` (phase 7): the seed, the day (`""` for a normal run), the pool fixed at the start and the picks in order. A12 adds `tier` (14.7). Everything else (owed drafts, offers, the run's towers, the risk count) is worked out again from these and the battle.

```json
{"format": 1, "day": "2026-10-23", "best": {"won": false, "waves": 12, "lives": 0},
 "streak": 3, "streak_day": "2026-10-23"}
```

- daily.json (phase 7): `day` and `streak_day` are `""` or a real calendar date from 2026-01-01 to 2200-12-31. `best` is `{}` or the result shape with numbers 0 to 1,000. A `day` with no valid `best`, or a `best` with no valid `day`, loads as neither. `streak` is 0 to 100,000. DailyRecord keeps every number as an int, loaded or recorded, because `Daily.is_better` counts a number of any other type as 0. A12 adds `tier` (14.7).

### 5.6 The saved battle

`Battle.to_data()` and `Battle.from_data()` belong to the sim-engineer, and the shape inside is internal to src/sim/. The rules:

- It holds the level (`LevelData.to_data()`), so an assembled run map or a later data change never breaks a saved game. It also holds `relaxed`, the Twist's effects (`twist`), the kept card effects (`effects`), the waiting risk card (`risk`), and every field that affects a later tick: the tick, the phase, the waves started and running, the tick each started wave began, the risk card each running wave took (`wave_risk`), whether gates stand open (`gates_open`), gold, lives, the gates and how many gates cards added (`gates_added`), towers with their purchases, creatures with every timer, `heal_at` (the tick of the next heal) among them, plus `ups` (the speed ups taken) and `released` (whether the health release has begun), queued releases (`Battle.Release`), the next id, and what the star rules need.
- Rebuilt on load, not saved: positions between ticks, the distance fields, the folded effects, the spawn counters (worked out from each wave's start tick), and each creature's armor, speed, lives and bounty (worked out again from its type, its speed ups, its wave's strength and the effects).
- Every number that play makes grow is held at its load ceiling, or play stops before it passes it, as for the counters of 5.5. So a save made in play always passes these checks. Only a tampered save comes near any of these ceilings (security review 2026-10-29, L8).
- `from_data` checks everything, all or nothing:

| Field | Rule |
|---|---|
| level | passes `LevelData.check` |
| twist | at most 8 effects, passing `Modifiers.check` for `twist`; fixed gates on sockets of the level |
| effects | at most 128 kept card effects (`Modifiers.MAX_KEPT`, A13f; 64 before region 15, so older saves load), passing `Modifiers.check` for `card`, none of them instant. Play keeps at most 51: 17 picks of at most 3 kept effects each (2.11). |
| risk | the waiting risk card: at most 8 effects, passing `Modifiers.check` for `risk`, every `add_group` entrance on the map |
| wave_risk | at most one entry per running wave, in start order: the risk card that wave took, 1 to 8 effects checked the same way as `risk` |
| wave effects | each wave with the Twist and its risk card (its `wave_risk` entry while it runs, the waiting risk for the next wave to start, none otherwise): no group of its own above 4,000 (`MAX_ENEMIES`), added groups keeping their card's count; `speed_pct` effects together at most 1,000 percent (`MAX_SPEED_PCT`); and the catalog's largest health at the wave's strength, with its `health_pct` effects, at most 1,000,000,000, so every creature the wave can bring has a max health a save may hold |
| kept effect ceilings | with the kept card effects: every number of every stat block of every tower in the catalog (`cost` as a build and as an upgrade price, `reach`, `damage`, `reload_ms`, `splash`, `targets`, `boost_pct`, `boost_damage`) at most 1,000,000 (`MAX_TOWER_STAT`); and in every wave, the catalog's largest bounty and the clear bonus, at the wave's strength, at most 1,000,000 (`MAX_GAIN`) |
| tick | 0 to 1,000,000,000. A battle at that tick is lost on its next step (lives 0, the `lost` event) instead of passing it |
| phase | `build` or `wave` |
| waves | waves started 0 to the level's wave count; running waves in start order, at most `max_waves_running`; each start tick 0 to `tick` and not before the one before it |
| gold | 0 to 1,000,000,000. Play holds gold at most 1,000,000,000, so a save made in play always passes. |
| lives | 1 to 1,000,000, and `start_lives` the same. Lives may be above `start_lives` (a game saved before the cap of 2.8): load keeps them. |
| gates | each on a socket, at most one per socket; `gates_added` 0 to `max_gates`; placed and in hand add up to the gates given (the level's, or the Twist's `set_gates`) plus `gates_added`, at most `max_gates` in all; every fixed cell of the Twist holds a fixed gate, and any other gate is fixed only under `gates_stay`; a gate is broken only in `wave`; the placed gates do not seal, in `build` and in `wave`, counting every placed gate, broken or not, whatever `gates_open` says |
| gates_open | false in `build` |
| towers | at most the spot count; each on its own spot; a tower the battle offers (the level's, plus `add_tower`, less `ban_tower`); tier 1 to 3; spec matching the tier and inside any cap; a reload timer from 0 to its `reload_ms * 100`, with card effects (3.1); `spent_now` and `spent_before` each 0 to 1,000,000,000, held there in play as gold is |
| creatures | at most 4,000; ids 0 to 2^31 - 1, unique, in id order and below the next id, which is 0 to 2^31. Once the next id is 2^31 no creature appears: a group's creature or a release's is left out and the release goes on, so an id is never used twice; known types; each of a running wave; health 1 to max health, max health 1 to 1,000,000,000; walkers on joined road cells with progress 0 to UNIT; flyers inside the map; every timer inside its data range, `heal_at` included; `ups` at most the creature's number of speed up steps; `released` true only for a creature with a health release; creatures that summon and that heal: see "at once" |
| releases | at most 1,000; each a known creature of a running wave, 1 to 200 still to come, the next one due within one gap, starting as a creature would (walkers on joined road cells, flyers inside the map); live creatures plus every creature still to come from releases, each counted with what it can still let out (1 plus its `split_count`; plus its release `count` while a health release has not begun), at most 4,000 (`MAX_ENEMIES`). In play, a group's creature or a boss summon that would take this count past 4,000 is left out, and no release begins while 1,000 are under way |
| at once | Per wave, a tally of creatures that summon and a tally of creatures that heal: its live creatures, its creatures still to come from releases, and what its groups have not yet spawned at the saved tick (with the Twist and the wave's risk card). A wave not started holds all of its groups (the next wave with the waiting risk card). Each creature counts with what it can let out; summons are not counted. For each kind, the sum of the `max_waves_running` largest tallies is at most 8 that summon (`MAX_SUMMONERS`) and at most 40 that heal (`MAX_HEALERS`). |
| every number | whole, finite and in range, then converted to int |

A12 adds keys and checks: 14.7. A13 adds tiers up to 6, tower health and attack timers, and the run's `advanced` (15.2, 15.5, 15.7).

`RunSession.from_data` (phase 7) checks the run the same way, all or nothing: exact keys and `format` 1; a seed from 0 to 2^32 - 1; `day` either `""` or a day key whose `daily_seed()` is the seed, and then a battle that is not Relaxed; a pool of 1 to 256 known card ids with no repeats, holding at least one economy card that is not `once` (3.4); picks of 0 to 17 card ids from the pool, a `once` card at most once, and no more picks than the battle has cleared waves among waves 1 to 17. The battle's card effects must come from the picks. `RunSession.from_data` rebuilds the kept card effects from the picks, in pick order, from the card data (`Modifiers.normalize_all` of each non-risk card's effects, less the instant types), and refuses a run whose battle's `effects` differ in any key, value or order. A waiting risk card (`risk`) must be the effects of the last risk card picked, and the battle must be in `build` with fewer than 17 waves started. Each `wave_risk` entry must equal the effects of an earlier risk pick, matched in pick order, each pick used at most once, and never the pick still waiting. A save that breaks any of this is refused the same way as any other bad run. A saved campaign level is still matched to the bundled level only by its id. `SavedGame.from_data` checks that a campaign level's battle holds that level's Twist effects when `twist` is true and none otherwise, with no kept card effects, no waiting risk card, no `wave_risk` entry, `gates_added` 0 and `gates_open` false, because only cards and risk cards give those; that a run or daily battle holds no Twist; and that a daily battle is not Relaxed. It also checks that a campaign level's `run` is null, and that a run or daily has a `run` object. `RunSession.from_data` checks that object around the battle saved with it. Mode `daily` needs a day and mode `run` needs none, so neither can pass as the other. With no run data (`game.run` null), every saved run and daily is refused.

## 6. Resume after the app is killed (brief 3.10)

Bart chose the exact moment (hard stop A). From A13 a custom map resumes the same way, in its own saved game (15.9).

- Leaving the app always saves: focus loss and app pause come first, even when the app is later swiped away or killed in the background (3.6, step 4).
- After a forced stop with the app still in front, which brings no focus loss or app pause, the game resumes from its last save (5.1), by design, as Bart was told on 2026-10-26. During a wave that save is the start of the wave that was running, or a later early call or pause, so the wave comes back with the build it started with, never in the build phase before it. In a build phase it is that build phase, without the changes made since its last save. So a crash or an out of memory kill cannot replay a wave with a different build, but it can lose the seconds played since the last save, at most since that wave began (QA 2026-10-26 q1, 2026-10-27 m1).
- The saved game holds the whole battle: creatures, timers, towers, gates, gold, lives and effects (5.6). Killing the app cannot undo a loss the game has recorded or start a daily over. It can only go back to the last save point, at most to the start of the current wave, with the same build (security review 2026-10-29, N16).
- On launch the App loads every saved game. The Continue card resumes the most recent one; each mode's own way in resumes that mode's game (3.6, step 2). A resumed game opens paused, on the Pause menu.
- tests/sim/ proves it: snapshot at many ticks on levels with every creature, tower and effect, restore, play on, and compare with an uninterrupted run (section 10).

## 7. Orientation and layout (brief section 5)

### 7.1 What Android does now (researched 2026-10-23)

- **Android 16 (API 36).** For apps targeting API 36, on displays whose smallest width is 600 dp or more, Android ignores `screenOrientation`, `resizeableActivity`, `minAspectRatio`, `maxAspectRatio`, `setRequestedOrientation()` and `getRequestedOrientation()`. Apps fill the display. Exceptions: games, identified by `android:appCategory`; screens below sw600dp; and users who pick the app's default in the aspect ratio settings. A temporary opt-out, `android.window.PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY`, works only while targeting API 36. [1] [3]
- **Android 17 (API 37)** removes that opt-out. The game exception stays. Google Play will require API 37 for new apps and updates in August 2027. [2] [4]
- **Google Play** requires API 36 for new apps and updates since August 31, 2026. [5]
- **Configuration changes.** Rotation, fold, unfold and resizing recreate an activity unless it declares them in `android:configChanges`. Google's guide for games says to declare `orientation`, `screenSize`, `smallestScreenSize`, `screenLayout` and `density`, and to be resizable. On some devices an app that cannot handle a move between screens is offered a restart. [3] [6]
- **`android:appCategory`** takes `game` among other values. `android:isGame` is deprecated in its favor. [7]
- **Bart's Fold5** received One UI 8 (Android 16) in late 2025 and One UI 8.5 (Android 16 QPR2) from May 2026. [8] [9] Its screens: cover 904 x 2316 px, inner 1812 x 2176 px. [10] SumUp measured both at density 2.625 on this phone: the cover is 344 x 882 dp (smallest width 344, a small screen) and the inner screen is 690 x 829 dp (smallest width 690, a large screen). The inner screen also showed a 48 dp taskbar inset at the bottom.

### 7.2 What Godot 4.7.2 exports

Checked in the Godot 4.7.2 source [11] [12] and in the installed release template with `aapt2 dump xmltree --file AndroidManifest.xml %APPDATA%\Godot\export_templates\4.7.2.stable\android_release.apk`:

- `targetSdkVersion` 36 and `minSdkVersion` 24 by default (`gradle_build/target_sdk` and `min_sdk` empty).
- `package/app_category` defaults to Game. The export writes `android:appCategory="game"` and `android:isGame="true"`.
- `display/window/handheld/orientation` becomes `android:screenOrientation`. Our value 1 is `portrait`.
- `display/window/size/resizable` becomes `android:resizeableActivity`. The project default is true.
- The game activity declares `configChanges` 0x3ff4: `orientation`, `screenSize`, `smallestScreenSize`, `screenLayout`, `density`, `uiMode`, `keyboard`, `keyboardHidden`, `navigation`, `locale`, `layoutDirection`. So rotation, fold and unfold resize the running game. The activity and the engine are not recreated. Only `fontScale` is missing: a change of the system font size recreates the activity, and the save brings the player back.
- `screen/immersive_mode` defaults to true, `screen/edge_to_edge` to false.
- The two release presets (P2, 7.6) export through Godot's Gradle build, from the Android source template in the same export templates. Their manifest holds the same values: checked with `aapt2 dump xmltree` on the P2 release APK on 2026-10-27 (target 36, portrait, resizeable, `appCategory` game, `configChanges` 0x3ff4, `allowBackup` false, no permissions, not debuggable). scripts/check_aab.sh and `scripts/check_apk.sh --release` check these values in the built files (7.6).

### 7.3 What this means for Forkline

- Forkline is a game, so on Android 16 and 17 its portrait lock is still honored on the Fold5's inner screen. Unfolded and held normally, that screen is 1812 x 2176, already close to square, and the game fills it. The game shows its landscape layout there because the window is close to square, not because the phone turned.
- Bart chose no rotation on the unfolded phone (hard stop A): the portrait lock stays on every screen, and the landscape layout comes only from the window shape.
- The lock is not a guarantee. Split screen, pop-up windows, the user's aspect ratio setting, and future Android or Samsung changes can hand the game any window shape. So the layout never reads the orientation. It reads the window size, on every change.
- Folding mid-wave is a window resize inside the same running game. Nothing is rebuilt.

### 7.4 The layout rule and the map size

`Layout.is_landscape(size)` is true when the window's height is less than 1.5 times its width. It is a pure function of the window size, checked on every resize. No setting. (The theme slice switched at a width to height ratio of 0.8. This rule replaces it.)

| Window | Height / width | Layout |
|---|---|---|
| Fold5 cover, 904 x 2316 | 2.56 | portrait |
| 20:9 phone, 1080 x 2400 | 2.22 | portrait |
| 16:9 phone, 1080 x 1920 | 1.78 | portrait |
| 16:10 tablet upright, 1600 x 2560 | 1.60 | portrait |
| 4:3 tablet upright, 1536 x 2048 | 1.33 | landscape |
| Fold5 inner, 1812 x 2176 | 1.20 | landscape |
| Fold5 inner turned, 2176 x 1812 | 0.83 | landscape |

Why 1.5: every phone shape stays portrait, and the Fold5 inner screen gets the landscape layout, which shows the bigger map there. With the 360 px portrait HUD, portrait would show a slightly bigger map on rarer windows such as an upright 4:3 tablet: between ratios of about 1.25 and 1.5 for 11 rows, and 1.4 and 1.5 for 13 rows.

The map never rotates. The same 7 column grid shows in both layouts; only the HUD moves (RULES 3.1).

- **Portrait:** the HUD above the map and nothing else in the layout flow. The HUD is two rows of 48 dp controls, 360 logical px with its margins. The first row holds the numbers, the gate chip and the pause button; the second the speeds and the call button, and since A12 the round sound button after it (3.6). The map gets the rest of the safe area, as large as fits, aligned to the top. On the cover the width decides, so cells stay 154 px, 49 dp for any row count up to 13. The map never loses height to any state.
- **The gate chip** shows the gate picture and the number in hand, and a lock during a wave. Drag from it as from the landscape strip. A tap on it shows its sentence, "Drag one onto a marked road, or tap a marked road.", as a dock message (FUN_REVIEW_R1 item 6).
- **The call button** has the honey `PrimaryButton` look only as "Start wave N" in a build phase. An early call keeps the plain `Button` look with its "+N" and works the same (FUN_REVIEW_R1 item 3). The HUD never changes height or width with the call button's label (U7, QA 2026-10-29 L1): the call button has a fixed height of two lines at the button font plus padding (`BattleHud.call_button_height()`), and a longer label wraps to its width and takes the largest font size in `CALL_SIZES` that fits, never below 40 px (FONT_SMALL; U9, QA 2026-10-30 L1). The map and its area never move during a level. tests/ui/test_hud_steady.gd guards it.
- **The dock** floats at the bottom of the safe area, under the map or over its lowest rows. Top to bottom it holds the messages (the HUD's and the gate chip's), the Paused strip and the wave preview. The dock and the floating hint hide while a build, tower, creature or draft sheet is open. Messages last 3 s. Besides refusals they include "Wave 3 cleared: +35 gold." when a wave is cleared, from the `wave_cleared` event (FUN_REVIEW_R1 item 8).
- **The wave preview** (settled 2026-10-24, section 12) is folded into its strip during waves. When a build phase begins, and whenever the layout changes, it opens only if its open form fits in the room under the map: its top, with the dock's 12 px bottom gap, stays at or below the map's lowest row. Otherwise it starts that build phase folded. A tap on the strip opens it over the map and a tap on its header folds it, and that choice holds until the next build phase or layout change. The open form: with 3 or more groups and no boss, small upright cells about 190 px tall, up to 4 across as the names fit; a boss wave, or a row the player opened, uses full rows.
- **The strip** is always one line: per group its picture, count and entrance letter, with the New tag, in spawn order. When the chips do not fit one line, it shows as many as fit and then a "+N" chip for the rest; the open preview lists them all. On the cover it is 206 px tall above its 12 px gap.
- **The hint** takes no height and closes on a tap or at the first wave. It goes to the first of these that works: (1) at the top of the dock, when the dock with the hint still stays at or below the map's lowest row; (2) over a band of whole map rows, wholly above the dock, that hold no build spot, gate socket, entrance, home, highlighted cell, fork or join (a road cell with three or four road neighbors), nearest the highlight, or nearest the top of the map when the highlight is the call button, or nearest the bottom when nothing is highlighted; (3) at the top of the dock (FUN_REVIEW_R1 item 5).
- **The call button highlight** (`hint.button` `"call"`, RULES 12.4, level 2-1; settled 2026-10-24): the call button wears the highlight, a pulsing ring around it (a shape, not only a color), whenever it offers an early call, until the player first calls a wave early on this battle screen. It never glows in a build phase, so it never points at "Start wave N". The hint itself shows at the level's first start, as on every level.
- **What stays in sight.** On the Fold5 cover in portrait, every build spot, gate socket, entrance, the home and any tower stay fully visible in the default build state, during waves and with the hint, on maps of 8 to 13 rows: the preview folds when it does not fit, the strip is one line, and a 13 row map keeps its bottom row scenery only (2.4, 2.9). The Paused strip and messages may cover more of the lower map, but never the highlighted cell. Measured on 2026-10-24 with the real battle screen at the test insets (96 px top, 171 px bottom): the room under the map is 443 px at 11 rows, 289 px at 12 and 134 px at 13; the open preview is 364 px for 1 or 2 groups, 388 px for 3 or 4 compact groups, 588 px for 5 or more, and 478 to 830 px for boss waves. Shorter screens, such as 20:9 and 16:9 phones, are height limited: the map fills its slot there, and the dock can cover part of the lowest rows. The Fold5 cover is the design target.
- **Landscape:** the map at full height inside the safe area, and one side panel at least 720 logical px wide for the HUD, the build panel, the draft panel and the wave preview. The side column is a fixed 760 logical px slot (U6b), so no panel or scroll bar can widen it and move the map; the build panel there uses at most 4 columns of 160 px cards with an 8 px gap, and its Targeting buttons use a smaller font. The preview is always open there in a build phase, and the hint sits in the side panel. The call button highlight and look are the same as in portrait.
- The project keeps its 1080 x 2400 base with `canvas_items` stretch and `expand`, so the cover screen is 1080 x 2767 logical px and the inner screen 1998 x 2400.
- **The safe area and the gesture bar.** Every screen and modal lays out inside `Layout.safe_rect()`, which the App passes to `apply_layout` (3.6). The game runs in immersive mode (7.2). QA measured the Fold5 in that mode on 2026-10-26 (p4): on the cover the safe area leaves out only the camera cutout at the top (85 px), and the bottom inset reads 0, though the gesture bar still takes the bottom 39 px. The inner screen reports no cutout and has the same 39 px gesture strip. Godot 4.7.2 gives no gesture inset (`DisplayServer` has only `get_display_safe_area()` and `get_display_cutouts()`). So on Android `safe_rect()` keeps at least `Layout.GESTURE_MARGIN`, 64 logical px, clear at the bottom, on every screen: about 20 dp on the cover and 22 dp on the inner screen, where the strip is about 47 and 43 logical px. A larger bottom inset that the display reports stays as it is. A thumb near the bottom edge then does not start a system swipe. The tests still use the test insets above (96 px top, 171 px bottom on the cover), and tests/ui also lays out the battle screen at the cover's immersive safe area.
- An entrance thicket (3.9) that reaches past the map edge may sit under the HUD or the dock, or past the screen edge.

Touch size, with SumUp's measured densities and the same base viewport:

| Screen | Logical px per dp | 160 px (`MIN_TOUCH`) | Map cell, 7 columns |
|---|---|---|---|
| Fold5 cover | 3.14 | 51 dp | 154 px, 49 dp, in every state |
| 20:9 phone at 2.625 | 2.63 | 61 dp | height limited: 144 px, 55 dp at 13 rows |
| Fold5 inner, landscape | 2.89 | 55 dp | height limited: about 167 px, 58 dp |
| 16:9 phone at 2.625 | 3.28 | 49 dp | height limited: 144 px, 44 dp at 13 rows |

Bart approved 7 columns by 8 to 13 rows at hard stop A, so map cells stay at 48 dp on the Fold5 cover. A13 allows maps of up to 20 rows: they scroll, with cells of at least 48 dp on every screen in the table (15.4). The table assumes the 360 px portrait HUD and the measured insets: about 170 logical px on the cover and on phones, about 230 on the inner screen with its taskbar. Old 16:9 phones still fall short on tall maps: just under 48 dp at 12 rows and 44 dp at 13 (RULES 17). Taps on the map only select a cell or drag a gate; building, upgrading and selling happen on 48 dp buttons.

### 7.5 Folding and unfolding mid-wave

1. Android resizes the window. Godot keeps running (7.2).
2. The App gets `size_changed` and calls `apply_layout(window, safe)` on every screen, BattleScreen included.
3. During a wave, BattleScreen's `apply_layout` first calls `pause()` when `needs_pause_menu()` is true: the Pause menu is not open, and the clock runs or only the HUD's Paused strip holds it. So the game ends up on the Pause menu, never on the strip alone (QA 2026-10-26, p1). While a first sight card holds the wave, the card stays on top and the Pause menu opens when it closes. Leaving the app takes the same path through `pause_for_leave()` (step 5, 3.6 step 4). Bart chose the pause at hard stop A. Any size change during a wave pauses, so split screen and pop-up windows behave the same as a fold.
4. `apply_layout` picks the layout, moves the HUD parts into the portrait or landscape container and calls `map_view.fit(map_rect)`. It never frees a node that holds state and never touches the Battle. The selection, an open panel and the speed stay. A touch in progress (a gate drag, a held button) is cancelled. On a map that scrolls, the same rows stay in view (A13, 15.4).
5. If the fold comes with a focus loss (Samsung can ask whether to continue on the cover screen), `leave_app()` runs as for any focus loss (3.6 step 4), and the game is saved at that tick. The focus loss and the resize may come in either order, and only one Pause menu opens.
6. If Android ever recreates the activity anyway, the engine restarts and the exact moment save resumes the battle (section 6).

### 7.6 Settings for the DM and the release engineer

project.godot (DM):

- Keep `display/window/handheld/orientation=1` (portrait) on every screen.
- Keep `display/window/size/resizable` at its default, true. Never set it false: that would make the game non-resizable, and large screens may then show it in compatibility mode or offer a restart on fold.
- Keep the 1080 x 2400 base, `canvas_items` stretch and `expand`.
- Nothing else is needed for orientation. `application/run/max_fps` waits for the measurement in 9.4. Set `input_devices/pointing/emulate_touch_from_mouse=true` only if the ui-engineer asks for it to test map touches on Windows.

export_presets.cfg (release-engineer):

- Three presets: `Android`, the debug APK (scripts/build.sh); and since P2, `Android Release AAB`, the app bundle for Play, and `Android Release APK`, a signed release APK for side loading. The two release presets use Godot's Gradle build (`gradle_build/use_gradle_build=true`; scripts/build_release.sh). All three share the package and version, ship arm64-v8a native code only, and use every setting below.
- Signing (Bart, 2026-10-27): Play App Signing. Google will hold the app signing key. The release files are signed with an upload key that stays outside the repo; docs/release.md says where it lives and how it is backed up. export_presets.cfg holds no keystore path, user or password. scripts/build_release.sh passes the key to Godot through `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`, set only for the export commands, and never prints the password. git ignores android/, where the build script installs Godot's Android build template, and build/.
- `include_filter="LICENSE, NOTICE, data/*, src/theme/fonts/OFL.txt"`. LICENSE, NOTICE and the font license ship as plain files that About reads, and every data JSON ships.
- `exclude_filter="tools/*, tests/*, docs/*, prototypes/*, scripts/*"`.
- The font ships as Godot's imported font resource, which keeps the TTF's bytes unchanged, with OFL.txt beside it as a plain file. The raw .ttf is not added a second time (DM, 2026-10-23, recorded in CLAUDE.md, as in SumUp).
- Launcher icons from the art director's committed PNGs:
  - `launcher_icons/main_192x192="res://icons/icon_192.png"`
  - `launcher_icons/adaptive_foreground_432x432="res://icons/icon_foreground_432.png"`
  - `launcher_icons/adaptive_background_432x432="res://icons/icon_background_432.png"`
  - `launcher_icons/adaptive_monochrome_432x432="res://icons/icon_monochrome_432.png"`
- `package/app_category=2` (Game, the default).
- `screen/immersive_mode=true` and `screen/edge_to_edge=false` (the defaults). The UI uses the safe area, with the gesture margin at the bottom on Android (7.4). QA checks the cover screen's camera cutout and the inner screen's taskbar inset.
- `screen/support_small`, `support_normal`, `support_large` and `support_xlarge` all true.
- `gradle_build/target_sdk` and `min_sdk` empty (36 and 24).
- `user_data_backup/allow=false` and `package/retain_data_on_uninstall=false`. The app never sends saves anywhere, and they go with an uninstall. Cloud and adb backup are off, but some phones can still move app files in a device to device transfer [7] (security review N5).
- No permissions.
- The APK check (scripts/check_apk.sh) confirms: `targetSdkVersion` 36, `screenOrientation` 1, `resizeableActivity` true, `appCategory` game, `allowBackup` false, `configChanges` including 0x1d80 (orientation, screenLayout, screenSize, smallestScreenSize, density), no `uses-permission`, arm64-v8a native code only, the package and the version of export_presets.cfg, `assets/LICENSE`, `assets/NOTICE` and `assets/src/theme/fonts/OFL.txt` inside, and every file under data/ inside.
- `scripts/check_apk.sh --release` makes the same checks on the release APK, and fails it when it is debuggable or signed with the Android debug certificate.
- scripts/check_aab.sh makes the same checks on the bundle, where the game files sit in its install time asset pack. It also fails a bundle that is debuggable, unsigned, signed with the debug certificate, or whose signature does not verify, and one not signed with the upload key when the key's folder is on the machine.
- scripts/check_secrets.sh fails when a file git tracks, or would add, is a key file or holds a keystore path, user or password, or the upload password. build_release.sh runs it before it builds.

### 7.7 Sources

1. Android 16 behavior changes: https://developer.android.com/about/versions/16/behavior-changes-16
2. Android 17, restrictions on orientation and resizability are ignored: https://developer.android.com/about/versions/17/changes/ff-restrictions-ignored
3. App orientation, aspect ratio and resizability: https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability
4. Prepare your app for the resizability and orientation changes in Android 17 (2026-02-13): https://developer.android.com/blog/posts/prepare-your-app-for-the-resizability-and-orientation-changes-in-android-17
5. Google Play target API level requirements: https://developer.android.com/google/play/requirements/target-sdk
6. Support large screen resizability for games: https://developer.android.com/games/develop/multiplatform/support-large-screen-resizability
7. The application element, `appCategory`, `isGame` and `allowBackup` (checked again 2026-10-25): https://developer.android.com/guide/topics/manifest/application-element
8. Fold5 stable One UI 8: https://www.sammobile.com/news/galaxy-z-fold-5-flip-5-get-stable-one-ui-8-update/
9. Fold5 stable One UI 8.5: https://www.sammobile.com/news/galaxy-z-fold-5-flip-5-get-stable-one-ui-8-5-update
10. Samsung Galaxy Z Fold 5 screens: https://en.wikipedia.org/wiki/Samsung_Galaxy_Z_Fold_5
11. Godot 4.7.2 manifest code: https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/platform/android/export/gradle_export_util.cpp
12. Godot 4.7.2 export options and defaults: https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/platform/android/export/export_plugin.cpp and https://docs.godotengine.org/en/4.7/classes/class_editorexportplatformandroid.html

## 8. Outbound links

```gdscript
class_name Links extends RefCounted                    # src/ui/links.gd (ui-engineer)
const COFFEE_URL: String = "https://buymeacoffee.com/playinc"
const SOURCE_URL: String = "https://github.com/bartbasi/forkline"
const SOURCE_SHOWN: String = "github.com/bartbasi/forkline"   # how About writes it
const FEEDBACK_EMAIL: String = "bartbasi@gmail.com"
## Who opens a link. Empty means the phone (OS.shell_open). Tests put a recorder here.
static var opener: Callable = Callable()
static func open(url: String) -> void                  # only when is_ours(url): the opener if set, else OS.shell_open; a failure shows nothing
static func is_ours(url: String) -> bool               # COFFEE_URL, SOURCE_URL, or exactly feedback_url(version(), device_text())
static func open_coffee() -> void                      # open(COFFEE_URL)
static func open_source() -> void                      # open(SOURCE_URL)
static func send_feedback() -> void                    # open(feedback_url(version(), device_text()))
static func version() -> String                        # ProjectSettings application/config/version
static func device_text() -> String                    # "%s, %s %s" % [OS.get_model_name(), OS.get_name(), OS.get_version_alias()]
static func feedback_url(version: String, device: String) -> String
```

- Each address is a constant written once. Nothing is ever added to the coffee or source address. The feedback address is a constant too; only the subject and body of the draft carry the version and device.
- `is_ours()` accepts the two web addresses and exactly the draft `feedback_url(version(), device_text())` builds, so a draft with anything added or changed is refused (security review N2, commit 279500b). `open()` refuses every address for which `is_ours()` is false, so no other address can ever leave the app, whoever calls it.
- `feedback_url` returns `"mailto:%s?subject=%s&body=%s" % [FEEDBACK_EMAIL, subject.uri_encode(), body.uri_encode()]`, with subject `"Forkline feedback (version %s)" % version` and body `"\n\n\nSent from Forkline %s on %s" % [version, device]`, so the player writes above that line. `uri_encode` turns `&`, `?`, `#`, `=` and line breaks into escapes, so a strange model name cannot add a recipient or a header. The player sees and can edit everything before sending; the app sends nothing.
- Phone model: `OS.get_model_name()` (Build.MODEL, for example SM-F946B). Android version: `OS.get_version_alias()`, which on Android gives the marketing version plus the SDK and build; `OS.get_version()` gives only the SDK number and build.
- The coffee tap rules (look, deadzone, one hand-off per tap, coming back) are the playbook's section 5, applied by the ui-engineer.
- Only src/ui/links.gd calls `OS.shell_open` (checked by tests/project/). Tests set `Links.opener` to a recorder in `before_each()` and reset it to `Callable()` in `after_each()`. A lambda left in a static var crashed Updraft's engine on quit.

## 9. Performance budget

Target: 60 fps on the Fold5 (Snapdragon 8 Gen 2), on both screens, through the largest wave of the game at 3x.

### 9.1 Entity ceilings

| Thing | Budget | Held by |
|---|---|---|
| Live creatures at once, Puffs and releases included | 200 | The planned peak. The spawn bound (2.4) holds one wave to 120 counting splits, and at most `max_waves_running` (2) waves run at once, so a failing defense can see more: up to 240 plus boss summons. The bots report the real peak. |
| Towers | 24 | Build spots per map (2.3) |
| Drawn projectiles in flight | 96 | `MapShots.MAX_SHOTS`: a new shot past it drops the oldest. The sim has no shots: hits land at once. |
| Particles alive | 400 | Pooled emitters, at most 24, at most 16 particles per puff |
| Sound voices | 12 | At most 3 of the same sound at once |
| Draw calls per frame | up to about 270, as measured | The Fold5 rerun after the shot rework (2026-10-27, docs/render/perf-fold5-2026-10-27.md): 120 to 133 a frame in the middle of a big wave and up to 266 at a wave's start. Every run held 120 fps. Since then route marks are batched too (9.3), so a build phase is about 80: the bridge fixture's build phase reads 67, down from 431. V2, before the shot rework (docs/render/perf-fold5-2026-10-26.md), read 129 to 421. |

A13 raises the planned peak to 240 live creatures and 32 towers (15.15).

### 9.2 Time per frame on the Fold5 (16.7 ms)

- Sim: at most 2 ms per tick at the 99th percentile, at 3x with 200 live creatures. 3x is 60 ticks a second: one tick per frame at 60 Hz, half a tick at 120 Hz. On the Fold5 on 2026-10-27, before S10a made the tick cheaper, its 99th percentile was 1.96 to 2.16 ms over the whole wave at 114 live: at the line or just over it. 2 ms stays the target and a warning, while the frame budget is the trigger (the steps below), and V5 measures again on the phone (14.12).
- Render and UI scripts (`sync`, events, HUD): at most 3 ms.
- GPU: at most 8 ms.
- The 99th percentile frame over the whole wave: at most 20 ms. The slow frame near the start of the first wave on the Fold5 (2026-10-27) was the HUD making its first lock icon (`IconTex` in src/ui/, 33 ms), not render work. The ui-engineer is fixing it.

These Fold5 numbers are the budget. The dev PC number is only an early warning.

- **Dev PC, headless** (A12, 2026-10-28). tests/sim/test_battle_perf.gd steps three copies of each crowded case in lockstep and keeps each tick's fastest step. It divides their mean by the mean of a fixed piece of plain GDScript, the reference, timed between the steps, because a busy machine slows the reference about as much as the tick. Each case fails past 1.5 times its ratio measured on the dev PC on 2026-10-28, so a tick 2 times slower fails and a busy machine does not. Every limit is below a 2 ms mean on the idle dev PC, where the reference takes about 170 microseconds. The absolute means and the 99th percentile are printed, not asserted. After a lasting sim speedup the sim engineer lowers the bases by hand, so the margin stays.
- **The Fold5 decides, in phase 6.** The render engineer plays the largest region 1 wave at 3x on both screens and reads PerfProbe's wave summary (9.4):
  1. Mean frame at most 16.7 ms and 99th percentile frame at most 20 ms, on both screens: no more performance work, whatever the PC shows.
  2. Otherwise, if the sim's 99th percentile tick is over 2 ms: the sim engineer speeds up the sim before any more content.
  3. Otherwise: the render and UI scripts are sped up first.
- Phase 7 measures again with the largest wave of the game (brief section 11).
- A13 sets the same budget for a 20 row map while scrolling (15.15).

### 9.3 Draw approach

- The static map (`MapArt.draw_ground`) is drawn once into its own layer and redrawn only on a resize of the cell size. Gates, route lines and highlights draw on their own small layers.
- Every tower look, creature frame, status mark, gate look and shot piece is drawn once with `Silhouettes`, `MapArt` or `ShotPieces` into one sheet, `MapAtlas` (src/render/map_atlas.gd). The sheet is drawn again only when a new look joins it or the map's scale on screen calls for a different sharpness. A tower or a creature is one pooled `Sprite2D`, a region of that sheet. Each frame it only moves. Its region changes with its look or animation frame, and a tower grows in when it is built and kicks back for a moment when it fires.
- Health bars for hurt creatures, with the drowsy, bubble and boost marks, are one overlay node (`MapStatus`). Shots and their short marks are another (`MapShots`). Each is redrawn every frame while it has something to show.
- Shots (the shot rework, commit a68c16c, 2026-10-26). `MapShots` draws every shot and mark as tinted, scaled and turned quads of the sheet, so a frame of shots batches into very few draw calls. The pieces are `ShotPieces` (src/render/shot_pieces.gd), added to the sheet as `MapAtlas.Kind.PIECE` entries by `MapAtlas.add_shot_pieces()`, which loops over `ShotPieces.Piece.size()`. Each shot has a launch mark at the tower (`MapShots.Fx.MUZZLE`), a body with a short trail, and a landing mark. A catapult's lobbed shot (`MapShots.Look.PUMPKIN`, `JAM`, or `PRIZE` for the `prize_pumpkin` path) shows a dashed ring of its tower's real splash radius on the ground while it flies, and lands in a splash of that size (`Fx.SPLASH`). Since the shot polish (2026-10-27, QA 2026-10-27 p1 and p2), the shots that land on a spot (`MapShots.lands_on_spot()`: the catapult's three looks and the Firework Tower's `ROCKET` and `BLOOM`) slide toward their creature, which walks on while they fly, but stay at most `MapShots.AIM_REACH` (0.35) of the splash radius from the `at` of their `fired` event, the spot the sim hit (`aim_at()`). The splash or burst they land in, with its ring, is centered on that spot at the real radius, and its splat, chunks or flash come down where the shot did. A burst is made when its rocket lands. Other shots follow their creature while it is on the map (3.2). A single-target hit mark (`Fx.HIT`, which rockets and blooms also leave on their creature) lasts 0.18 s. Apart from an arrow that shows stuck there, it reaches at most 0.15 of a cell from where it lands, 0.19 for the Giant Bow and the Skyrocket (`hit_reach()`), so it is narrower than the smallest creature (0.4 of a cell). Flights: lobbed shots 0.11 to 0.17 s, rockets and blooms at most 0.13 s. A tower kicks back when it fires, by an amount set per shot look, and most looks also lean the tower away from its first target. At most 96 shots and 90 marks; a new one drops the oldest. Render only: the sim and its `fired` events did not change, and hits still land on the tick a tower fires.
- Route lines (the V3 follow-up, 2026-10-27). The lines stay polylines, a casing and a core for each walker line part. Their arrows, a breaker line's dashes and a flyer line's dots are `RoutePieces` (src/render/route_pieces.gd), added to the sheet as `MapAtlas.Kind.ROUTE` entries and drawn as turned quads in two mark layers per route layer, one under the polylines and one over. So route lines cost about 2 to 4 draw calls, plus 2 per walker line part, whatever their length. Render only.
- Sparkle puffs use pooled one-shot `CPUParticles2D` emitters (simulated in C++, predictable in the Compatibility renderer).
- No `Light2D`, no screen-reading shaders (`SCREEN_TEXTURE`, `BackBufferCopy`), no full-screen transparent layers beyond one sky gradient. Keep shared materials, so the Compatibility renderer can batch.
- Inside the sim: each tower keeps the list of road cells in its reach, rebuilt only when towers change. Walkers are bucketed by cell each tick, so targeting checks nearby creatures, not all of them. Flyers, being few, are checked directly. A12 adds rules for the new work (14.12).

### 9.4 How to measure

1. **Sim, headless:** a benchmark tool in tools/balance/ plays each level's largest wave with a bot's build and prints the mean and 99th percentile ms per tick and the peak live creatures.
2. **On the phone:** the same tool writes game_level.json through `SaveStore` just before the largest wave starts. Push it into a debug build's files folder: `adb push game_level.json /data/local/tmp/`, then `adb shell run-as io.github.bartbasi.forkline cp /data/local/tmp/game_level.json files/game_level.json`. Open the game, tap Continue, set 3x. This uses the normal resume path, so the test is the real game.
3. **PerfProbe** (debug builds only) prints one line every 2 seconds during a wave: fps, 99th percentile frame ms, process ms, the sim's tick time (3.6, step 8), draw calls, objects, live creatures. At the end of each wave it prints a summary: the mean, 99th percentile and worst frame, the tick's mean, 99th percentile and worst, and the peak live creatures. Read it with `adb logcat -s godot`. Measure on the cover screen, on the inner screen, and while folding mid-wave.
4. Godot renders at the display rate by default (`application/run/max_fps=0`), which can mean 120 fps on the Fold5. The render-engineer measures both, and the DM sets `application/run/max_fps=60` if 120 costs too much heat or paces badly.
5. The render-engineer reports the numbers and the device state (screen, speed, wave) in its report.

## 10. Tests per owner

General rules (CLAUDE.md "Writing tests" applies):

- Files are `tests/<area>/test_*.gd` and extend `res://tests/base_test.gd`. Fixtures live in `tests/<area>/fixtures/`.
- Every random generator is seeded. Save tests use a folder under `user://tests/<area>/`, removed in `after_each()`, never the real save files.
- Nodes a test adds to the tree (through `Engine.get_main_loop() as SceneTree`) are freed in the same test.
- Tests compare ids, never display names.
- Run one area with `godot --headless --path . --script res://tests/run_tests.gd -- --only=sim`.

| Folder | Owner | Covers |
|---|---|---|
| tests/project/ | DM | Source headers, the LICENSE MD5 and the NOTICE lines; no network code, no unsafe loaders, and only src/ui/links.gd calls `shell_open`. Suggested: no display name from data/ appears in a string literal under src/. |
| tests/sim/ | sim-engineer | Catalog and LevelData checks with good and hostile fixtures; every map rule; distances, the tie break, the seal check and route lines; every tower, creature and boss rule of RULES 5 to 8 that the built content uses; targeting modes; bounties, clear bonus, early call bonus and refunds; lives, win, loss and star bits; same commands give the same `to_data()`; snapshot, restore and continue equals an uninterrupted run, at many ticks; hostile battle data gives null; the real stat files load; no float or random calls in src/sim/. |
| tests/save/ | sim-engineer | Atomic write; a failed rename keeps the newest save in `.tmp`; `.tmp` wins on load; the `.bak` fallback; a locked file is never overwritten; a newer format is left alone; hostile files (empty, truncated, huge, NUL, high bytes, wrong types, out of range, deep nesting, numbers past ceilings); defaults per field; counters saturate; the three saved games stay separate and `load_games` orders them; saved game round trip; an invalid saved game is deleted; the unlock rules of RULES 16. |
| tests/levels/ | level-designer | Every file in data/levels/ (and data/segments/ in phase 7) loads through `GameData` with no problems and is listed; RULES 12: heights by region, gates, waves, strengths and starting gold as in 12.3, towers as in 12.2, only towers and creatures brought by then, a new creature's first wave holds only it, never two new things in one wave, a boss only in a final wave, no group of `puff`, star 3 as in 12.4 and leaving two kinds of attacking tower usable; the spawn bound; ASCII only; Twists (phase 7). |
| tests/run/ | roguelite-engineer (phase 7) | Card, pack and run plan checks; the pool and unlocks; the same seed gives the same map, waves and offers; every top segment can be finished into a valid map; derived seeds pinned; the daily seed from a date; streak and best rules; an owed draft blocks the next wave; run save and restore. |
| tests/ui/ | ui-engineer | The `Layout.is_landscape` table (7.4); a resize mid-wave pauses, keeps `battle.to_data()` identical and every state node alive; `BattleClock` tick counts at 1x, 2x, 3x, paused and at the burst cap; each link button hands its constant to the opener exactly once, and `open()` refuses any other address; feedback URL encoding (a model name with `&cc=` stays in the body); touch targets at least `MIN_TOUCH` in both layouts at the Fold5 sizes; focus loss pauses and saves; back button order; the Continue card resumes the most recent saved game; star sentences built from data (2.7). |
| tests/render/ | render-engineer | MapView sets up for every real level headless; `cell_at` and `fit` round trip at several sizes; `sync` adds and frees nodes as creatures spawn and go, with no leak after a full wave. |
| tests/audio/ | audio-engineer | Every sound renders, is not silent and never clips; voice caps hold; disabled means silent; every event kind in 3.1 has a sound or a deliberate silence. |
| tests/theme/ | art-director | Contrast: every text pair 4.5:1 and graphic pair 3:1, including every text color the UI theme puts on a background; Outfit everywhere and the font files unmodified; every tower tier and path and every creature draws inside its box, in one color when asked, and each silhouette stays distinct from the others; the catalog ids have silhouettes in spec order, and `FLYERS` matches `flying`; route points and gate looks; the launcher icons exist at their sizes with the right transparency. |

Phase 7 adds to these folders what the "Done when" column of section 13 lists. A12 adds the tests of 14.13, and A13 those of 15.17.

The balance bots in tools/balance/ are tools, not tests. They run on demand and write dated reports to docs/balance/.

## 11. Phase 5 build plan

Goal: region 1 playable (brief phase 5). Levels 1-1 to 1-6 with the Sling Post and Pumpkin Catapult (both tier 3 paths), the Scamp, Pip, Flitter and Grumblesack, gates and route lines, stars, every standard screen, saves and resume, sound, and the bots. The other towers and creatures, Twists, runs and the daily wait for phase 7. The DM runs at most four agents at once, so the work comes in three waves, and the DM integrates and runs every test after each wave.

Ready before wave 1:

- art-director: src/theme/ and tests/theme/ (done in phase 4).
- game-designer: data/stats/ for all 6 towers, 15 creatures and the rules, from RULES.md in the 2.6 shape, with the names agreed with the art director. Proof: the tests/theme/ catalog check passes, and tests/sim/ loads the files in wave 1.
- release-engineer, any time before phase 6: the export preset in 7.6. Proof: scripts/check_apk.sh exits 0 on a fresh debug APK.

**Wave 1** needs only this contract, src/theme/ and data/stats/.

| Agent | Builds | Depends on | Proves it with |
|---|---|---|---|
| sim-engineer | src/sim/ for region 1, in this order: Sim, Catalog (every field in 2.6), LevelData, RoadMap, Modifiers.check (every type in 2.8), then Battle: phases, waves and strength, spawns, walkers and flyers, the Sling Post and Pumpkin Catapult with both paths, targeting modes, damage and splash, Grumblesack's summons, economy and refunds, early calls, gates and the seal check, route lines, stars, events, `to_data` and `from_data` | 2, 3.1, 4, data/stats/ | tests/sim/ (section 10) |
| ui-engineer | The app shell: App (boot, screen switching, back button), FrontDoor, ModeScreen with Roguelite and Daily locked, InfoScreen, AboutScreen (LICENSE, NOTICE and OFL.txt), SettingsPanel, PausePanel, ConfirmDialog, Layout, Links, BattleClock | 3.6, 3.9, 7, 8 | tests/ui/ for Layout, Links, BattleClock and touch sizes; screenshots of each screen at both Fold5 sizes |
| audio-engineer | AudioService: a sound for every event kind in 3.1 and every UI sound in 3.8, menu and battle music, voice caps, the sound toggle | 3.1 event names, 3.8 | tests/audio/ |
| level-designer | data/levels/campaign.json and r1_l1 to r1_l6 from RULES 12, without Twists | 2.2 to 2.7, the ids in data/stats/ | Its tests in wave 2 |

**Wave 2** needs wave 1's src/sim/.

| Agent | Builds | Depends on | Proves it with |
|---|---|---|---|
| sim-engineer | src/save/: JsonFile, GameData (stats, levels, campaign), SaveStore (settings, progress, the three saved games), Settings, Progress with the unlock rules, SavedGame | 2.12, 3.5, 5 | tests/save/ |
| level-designer | tests/levels/, and fixes to whatever the checks refuse | LevelData.check, RoadMap, Battle | tests/levels/ |
| render-engineer | MapView and PerfProbe: the static map with MapArt, towers and creatures with Silhouettes in row order, drawn projectiles, puffs, health bars, drowsy and boost marks, route lines, the refused gate, range, selection and hint | Battle (read only), LevelData, 3.7, 3.9 | tests/render/; screenshots of each region 1 level mid-wave at both Fold5 sizes |
| ui-engineer | The battle panels: HUD (lives, gold, wave, speed, pause, the call button with its bonus), the build panel with range and cost, upgrades with before and after numbers and both paths, selling, inspect panels for towers and creatures, targeting, the wave preview | Battle commands and queries, Catalog | tests/ui/ panel tests on real Battle objects |

**Wave 3** needs wave 2.

| Agent | Builds | Depends on | Proves it with |
|---|---|---|---|
| ui-engineer | BattleScreen with MapView: taps, the gate drag with live route lines and refusal, hints and first sight cards; LevelSelect, LevelCard and EndPanel; the App flow with GameData and SaveStore: the Continue card, one saved game per mode, every save trigger in 5.1, resume paused, pause on a resize mid-wave | MapView, GameData, SaveStore, Progress | tests/ui/ (section 10); screenshots in both layouts |
| balance-analyst | The bots and the benchmark tool for region 1 | 3.3, 9.4, GameData, Battle | A dated report in docs/balance/ with seeds: each level won, three stars reached, no single tower type earning three stars alone, every tower type in some three star win, the same seed playing the same, the peak creatures and ms per tick |

Then phase 6: the DM integrates region 1 on Windows and the Fold5. The bot report goes to the game designer and level designer, who tune region 1. The render-engineer measures both Fold5 screens (9.4). The game designer does the fun review before hard stop B.

The roguelite-engineer builds nothing for region 1. Its first task is phase 7: src/run/, data/cards/, data/runs/ and tests/run/, alongside the phase 7 parts of src/save/ (sim-engineer), data/segments/ (level-designer) and src/ui/ (ui-engineer).

## 12. Open questions

Settled on 2026-10-24:

1. **The dock on 12 and 13 row maps.** The wave preview starts a build phase folded when its open form does not fit under the map, the strip is always one line, and a 13 row map keeps its bottom row scenery only (7.4, 2.4, 2.9). Why: with the test insets the room under a 13 row map on the cover is 134 px, less than any 48 dp control with its gap, so no form of the preview fits there, and the alternatives cost more. A smaller HUD cannot hold its 48 dp controls in one row, and keeping two free rows at the bottom of every tall map would waste a sixth of the map. The dock test covers every real level and the run maps (section 13).
2. **Level 2-1's call button highlight.** The call button glows whenever it offers an early call, until the first early call on that battle screen, and never in a build phase (7.4).
3. **The game designer's answers (G1).** RULES.md now matches this contract: Bubble Night's bubbles come back as a Bubbler's do (RULES 13); in portrait a build phase starts with the preview folded when it does not fit under the map (9.1); the star lines in Pause, "Normal only" on Relaxed, and the warnings (10.6); "Upgrade no towers." and the new hints of 1-2 and 1-3 (10.3, 12.4); no risk card once wave 17 has started (14.4); "reach wave N" means wave N starts (14.6); a 13 row map's bottom row is scenery only (3.1, 14.2). The G1 note at the top of RULES.md lists the approved wording that changed, for the DM to tell Bart.
4. **The plain mixed recipe and the checks for every region:** RULES 12.6.

Settled on 2026-10-25:

5. **Run targets.** Answered by G3: the bars for runs are RULES 14.8, and the bar for the daily is at the end of RULES 15.
6. **Ceilings on stacked effects.** Count, speed, health, tower stats and gold gains are clamped as they multiply and checked in `Battle.from_data` and `add_effects` (S6). A Twist on its own is checked in `Battle.create`, and starting gold is clamped too (S7). See 3.1 and 5.6. A per-wave ceiling was left out by the DM.

Open, with who answers and by when:

- **The coin glint.** DM: FUN_REVIEW_R1 item 8 calls the coin glint optional. Section 13 includes it in the render work; drop it there if Bart's approval did not cover it.

Suggestions, for the DM to decide. They are not part of the contract unless the DM takes them in:

- **A repeatable economy card in the base pool, checked on load** (architect, 2026-10-25). `RunData.check` could require a base card (`unlock` `{}`) of kind `economy` that is not `once`. Today a cards.json without one still loads, and a normal run whose unlocks add no such card cannot start: its pool fails the pool rule of 3.4, so `RunSession.start` returns null. Only tests/run/test_real_data.gd guards against this now, by pinning `gold_purse` and `tea_break`.
- **Heal marks within the heal event** (architect, 2026-10-25, for the render owner). The render's `MapView.HEAL_MARKS` should never exceed `Battle.HEAL_EVENT_IDS`, since a `healed` event lists no more ids than that (3.1). Both are 6 today. A test in tests/render/ could pin it.

## 13. Phase 7 build plan

Goal (brief phase 7): regions 2 to 4 with their bosses, a Twist for every campaign level, the roguelite mode and the daily challenge, with a balance pass after each region, and the fixes Bart approved at hard stop B (FUN_REVIEW_R1 items 2 to 6 and 8 to 10, and "Upgrade no towers."). The DM runs at most four agents at once. After each wave the DM integrates, runs every test and commits. Items have labels, such as **S1**, so later rows can name them.

Ground rules for the whole phase:

- **The region loop.** For regions 2, 3 and 4 in turn: the level designer builds the region's six levels and their Twists with tests/levels/ passing; the balance analyst runs a pass; the game designer tunes from it (RULES.md and data/stats/ in one step, and a list of level changes); the level designer applies the level changes. A region's levels may be built while the region before it is being tuned, but a region's pass starts only after that tuning has landed, so every pass measures the current numbers.
- **Every balance pass** covers every level and Twist built so far, because tuning can move older levels. Its dated report in docs/balance/, with seeds, gives every check of RULES 12.6, which defines the plain mixed recipe and each bar: for each level, the plain mixed recipe on Normal and on Relaxed, all three stars in one Normal win, no super tower, random play, length, and the largest wave, the peak live creatures and the ms per tick; for each Twist, a Normal win by some strategy; across the campaign, every tower type in some three-star win (brief section 11); and the same seed playing the same.
- **No new audio** beyond the four new event kinds. Every tower and path already has a sound (3.8), and neither RULES.md nor docs/art/THEME.md asks for region music or region sounds. S1 added four event kinds, now in 3.1: `released`, `break_started`, `sped_up` and `interest`. The audio engineer owes each one a sound or a deliberate silence, as a short task (done 2026-10-24). tests/audio/ checks every kind in 3.1, so its list of event kinds gains these four. V1 draws the ones it needs.
- **No new art** except the OPEN gate look (3.9). Every tower, path, creature and boss already has a silhouette, checked by tests/theme/.
- **DM checks on the Fold5,** both screens: region 2 after wave 2, including a fold mid-wave; a run and a daily after wave 4, including killing the app mid-wave and with a draft open, then Continue; everything at the end (the list below).

**Wave 1** is done (2026-10-24).

| Agent | Builds | Depends on | Done when |
|---|---|---|---|
| sim-engineer (done 2026-10-24) | **S1**: src/sim/ for phase 7. Every tower (Bell slows, Longbow armor piercing, Firework air splash, Bakery boosts), creature rule (bubbles, Puffball splits, heals, gate breakers), boss (Ironshell's speed ups, Moon Moth's flyer summons, Old Tusk's breaks and release), broken gates and mending, every Twist and card effect of 2.8 (Twists in `Battle.create`, cards and risk cards in `add_effects`), and save and restore for all of it. The DM adds this revision's sim items: `stars_possible()` and `loses_star3()` (3.1), and 2.8 as revised on 2026-10-24: which creatures each effect reaches, `add_group`'s order, `after_last` and entrance, the risk reward inside `wave_cleared` gold, the early call bonus from `bounty_pct` bounties, interest after the clear bonus, the floors, the `break_ms` check, and Bubble Night (RULES 13). Follow-ups, done 2026-10-24: the 0 to 1,000 checks of 2.8 on `add_gold` (`amount` and `per_wave`), `add_lives`, `reward_gold` and the `interest` max; and from G1, `count_pct` leaving added groups at their card's count (2.8), and at most one shot a tick with the reload timer 0 to `reload_ms * 100` between ticks and in saves (3.1, 5.6). | 2.6 to 2.8, 3.1, 4, 5.6 | tests/sim/: every rule and effect; both queries for every `star3` kind, including a tower sold after going above a tier cap; snapshot, restore and continue equal to an uninterrupted run on battles with every new tower, creature, boss and effect |
| game-designer (G1 done 2026-10-24), then art-director (A1 done 2026-10-24) | **G1**: answers the open questions of section 12 (now settled items 3 and 4), and brings RULES.md in line with this revision. Then **A1**: `MapArt.Gate.OPEN` (3.9). | this contract | G1: RULES.md updated, the DM checks it against this contract. A1: tests/theme/ with the OPEN look, and a picture of all six gate looks |
| roguelite-engineer (done 2026-10-24) | **R1**: src/run/ except RunSession: RunSeeds, RunData (every load check of 2.9 to 2.11), MapAssembler, Daily; data/runs/run.json and data/cards/cards.json (2.10, 2.11); tests/run/ with fixture segments and packs. Follow-up, with R2: `RunPacks.spawn_total` counts an added group at its card's count (2.8, 3.4). No card holds both `count_pct` and `add_group`, so no data changes. | 2.9 to 2.11, 3.4; LevelData and `Modifiers.check` (built) | tests/run/: good and hostile fixtures for every check; derived seeds pinned; the boss, segment and pack picks pinned for fixed seeds; the same seed gives an equal level; the daily seed from a date; `is_better`, `streak_after` and `shown_streak`; the real run.json and cards.json pass `RunData.check` |
| level-designer (done 2026-10-24) | **L1**: the Twists of region 1 (2.8 table); region 2, r2_l1 to r2_l6 with their Twists (RULES 12, 13), added to campaign.json; the hints of 1-2 and 1-3 (FUN_REVIEW_R1 items 6 and 10) | 2.3 to 2.8, RULES 12 and 13 | `GameData` loads every file with no problems, and the data checks in tests/levels/ pass. The checks that play levels run in wave 2. |

**Wave 2** needs S1, G1 and A1.

| Agent | Builds | Depends on | Done when |
|---|---|---|---|
| ui-engineer (done 2026-10-24) | **U1**: the approved fixes: star lines in Pause and the warnings (2.7, item 2) on the new queries, the call button look (item 3), "Upgrade no towers." in `StarText` (item 4), the hint placement (item 5), the gate chip's tap sentence (item 6), the wave cleared message (item 8), the Relaxed line on a loss (item 9); the preview that folds when it does not fit and the one line strip (7.4); the call button highlight (7.4). Also every region of campaign.json in LevelSelect with its unlock (RULES 16), the numbers of the Bell, the Bakery and the new creatures in the panels (RULES 9.3, 9.4), and the new towers and creatures in InfoScreen. | S1, G1, L1 | tests/ui/ for each item; the dock test (`_stays_in_sight`) on every real level and every wave, and on a 13 row fixture whose bottom row is scenery, checking that the strip is one line; screenshots at both Fold5 sizes: a region 2 build phase, a wave, Pause with star lines, 2-1 with the glowing call button |
| render-engineer (done 2026-10-24) | **V1**: MapView for what is new: the shots of the Longbow Loft and the Firework Tower and their paths (one arrow, the Giant Bow's, the Triple Bow's three; a burst, the Star Bloom's, the Skyrocket), Mender heals (`healed`), a gate being broken and the moment it breaks (`gate_broken`), the gate looks in the order of 3.7 (today MapView picks FIXED before BROKEN and has no OPEN), with `MapAtlas.add_gates()` looping over `MapArt.Gate.size()` (it loops over 5 today) so the OPEN look reaches the atlas, and the coin glint (item 8). Drowsy marks, boost marks, bubbles, splits, releases and the new creatures and bosses use what region 1 built; V1 checks each of them on fixtures. | S1, A1 | tests/render/ with a fixture for each new tower, path, creature and boss, and no node leak after a full wave of each; the gate look order of 3.7, including a broken locked gate and a locked gate under `gates_open`, and all six looks in the atlas; screenshots at both Fold5 sizes, mid-wave |
| level-designer (done 2026-10-24, with L1 in commit 05a22fd) | **L2**: tests/levels/ for region 2 and the Twists of regions 1 and 2 (RULES 12 and 13, the 13 row rule, two attacking towers left usable), and the fixes they need | S1, L1 | tests/levels/ |
| roguelite-engineer (done 2026-10-24) | **R2**: RunSession (3.4). Follow-up, done 2026-10-24: a pool must hold an economy card that is not `once`, and `card()` and `drafts_owed()` are public (3.4). | S1, R1 | tests/run/: owed drafts with early calls, including a wave cleared while another runs; the risk rule once wave 17 has started; eligibility; offers pinned for fixed seeds; a whole fixture run played twice with the same seed and picks ends in equal state; save and restore mid-wave and with a draft open equal to an uninterrupted run; hostile run data gives null |

**Wave 3** needs wave 2.

| Agent | Builds | Depends on | Done when |
|---|---|---|---|
| balance-analyst (done 2026-10-24, commit ec871fc) | **B1**: the region 2 pass (region 1 again, and the Twists of regions 1 and 2); the bots extended to the new towers and to Twists | L2; the checks of RULES 12.6 | the pass report described above |
| sim-engineer (done 2026-10-24) | **S2**: src/save/ for phase 7: `GameData.run` (2.12), `SavedGame.run`, `DailyRecord.record_finish` (3.5), `SaveStore.load_daily` and `save_daily`, the 5.5 and 5.6 rules | R2 | tests/save/: run and daily saves round trip; hostile seeds, days, pools and picks refused; the daily record with an earlier, the same and a later day; a daily resumed after midnight keeps its day |
| level-designer (done 2026-10-24) | **L4**: data/segments/: the segments, index.json and packs.json (2.9), with at least 4 packs a band and a band 6 pack for each boss | R1 | the real files pass `RunData.check`; tests/levels/: every file listed, every stack valid, every choice of packs keeps the new creature rule, every bottom segment's last row is scenery |
| ui-engineer (done 2026-10-24) | **U2**: Twists in the UI (LevelCard, playing one, EndPanel, `record_twist`) and the run screens on RunSession: RunCard, DraftPanel, `BattleScreen.set_run`, the risk row and chip, and the run and daily end panels (3.6) | S1, R2 | tests/ui/: a Twist starts with its effects and records its win; on a fixture run a draft blocks the next wave and back opens Pause instead of skipping it, a pick adds its card, the risk row shows; screenshots |

**Wave 4** needs wave 3.

| Agent | Builds | Depends on | Done when |
|---|---|---|---|
| game-designer (done 2026-10-24, commit c015b05) | **G2**: region 2 tuning from B1 (docs/design/TUNING_R2.md) | B1 | RULES.md and data/stats/ changed in one step, with a list of level changes |
| level-designer (done 2026-10-24, commit 57925ea) | **L3**: region 3, r3_l1 to r3_l6 with their Twists and tests/levels/. Region 2's level changes from G2 came with L6 (commit b1137be). | L2, G2 | tests/levels/ |
| ui-engineer (done 2026-10-24, commit cbd1e6c) | **U3**: the App flow for runs and the daily (3.6 steps 2, 3 and 5): seeds, pools, saves, the Continue card, counters and the daily record at the end, the Daily button's best and streak; `App.RUNS_BUILT` set true. BattleScreen takes card names and texts from `run.card()` and the owed count from `run.drafts_owed()`, so `set_run` takes the run only (3.6). | S2, U2 | tests/ui/: a run and a daily start, save, resume paused at 1x, end and record their counters and the daily record; Continue resumes the most recent of the three saved games; the dock test also on the run maps of 10 fixed seeds; screenshots |
| balance-analyst (done 2026-10-24, commit da1fc38) | **B2**: the first run and daily report, with the real segments, packs and cards | L4, R2 | for 50 seeds, the same seed plays the same (map, waves, offers, and equal state after equal picks); win rates by strategy on Normal and Relaxed, with no unlocks and with all; run length at 1x; the peak live creatures with each risk card; card pick and win rates; the daily seeds of the next 400 days and how many some strategy wins |

From wave 5 the work is the rest of the two loops. The DM starts each step when what it depends on is in, at most four agents at once.

| Step | Agent | Builds | Depends on | Done when |
|---|---|---|---|---|
| **B3** | balance-analyst (done 2026-10-25, commit 0edae2e) | The pass over all 24 levels and every Twist, which also confirms G2 (docs/balance/campaign-2026-10-25.md) | L3, L6 | the pass report |
| **G3** | game-designer (done 2026-10-25) | Run tuning from B2: the run targets of section 12 in RULES 14, and changes to cards, the run plan, packs and segments for their owners (docs/design/TUNING_RUNS.md). The two questions from the level designer's quick runs are settled: the final boss and the late gold by G3 (commit 3f202fb: each boss wave sets its own strength, and lives never rise above the start), and the run length by Bart on 2026-10-25 (RULES 14.1). | B2 | RULES.md and a list of changes |
| **S3** | sim-engineer (done 2026-10-25) | The lives cap of G3 (TUNING_RUNS 3.2): `add_lives` never lifts lives above `start_lives`, and a saved battle above it loads unchanged (2.8, 5.6) | G3 | tests/sim/ |
| **R3** | roguelite-engineer (done 2026-10-25) | G3's changes to data/cards/ and data/runs/, and in src/run/ the boss wave strength and the wave 17 limit (2.9, 2.10, 3.4) | G3 | tests/run/ |
| **L5** | level-designer (done 2026-10-25) | G3's changes to data/segments/ (commit fdbfec7; the differences from the plan are in TUNING_RUNS 3.4a) | G3 | tests/levels/ |
| **S4** | sim-engineer (done 2026-10-25) | Findings L1 and L2 of the security review (docs/reviews/security-2026-10-25.md) in `Battle.from_data`: live creatures plus creatures still to come from releases at most 4,000, at most 8 creatures that summon, and the seal check in a wave too (4.4, 5.6) | the security review | tests/save/: the review's two tampered saves are refused, and real play at its worst moments still loads |
| **R4** | roguelite-engineer (done 2026-10-25) | Finding N1 of the security review: `RunSession.from_data` ties the battle's kept card effects, its waiting risk card and each running wave's risk card to the picks (5.6) | the security review | tests/run/: the review's repro and each mismatch are refused, and real run and daily saves at every point load and play on the same |
| **S5** | sim-engineer (done 2026-10-25) | Findings L5, L6, N7 and N8 of the second security review (docs/reviews/security-2026-10-25-2.md) in `Battle.from_data`: the crowd counted with what each creature can still let out, at most 8 creatures that summon and 40 that heal on the map at once, the saved level's waves included, and the seal check on every placed gate. Also a heal event lists at most 6 ids, and a summoned creature cannot heal (2.4, 2.6, 3.1, 4.4, 5.6) | the second security review | tests/save/: the review's tampered saves are refused, a heal tick at the load ceiling stays cheap, real play at its worst moments still loads, and real levels and runs stay far below both ceilings; tests/sim/: the heal event's ids and the summon rule |
| **S6** | sim-engineer (done 2026-10-25) | The ceilings on stacked effects (section 12): stacked `count_pct`, `speed_pct`, `health_pct`, `bounty_pct`, `clear_bonus_pct` and `tower_pct` effects clamped as they multiply, so no product overflows; the wave effect and kept effect ceilings checked in `Battle.from_data` and `add_effects`; and gold held at most 1,000,000,000 at every gain (3.1, 5.6) | section 12 | tests/sim/: stacked effects clamp and never overflow; each ceiling is refused past its edge, at load and by `add_effects`, and a refused card gives nothing, not even its instant gold; gold stops at 1,000,000,000 and the save still loads; tests/save/: every real level with and without its Twist, every pack, every risk card and the whole card stack stay far below each ceiling, and they load |
| **S7** | sim-engineer (done 2026-10-25) | The two gaps the architect found after S6, in `Battle.create`: every wave with the Twist alone is checked against the wave effect ceilings of 5.6, so no battle starts that no save of could load, and starting gold is held at most BIG after each `start_gold_pct` step and after Relaxed (3.1) | S6 | tests/sim/: `create` refuses a Twist past a wave ceiling, also when only the last wave passes it, and starting gold stops at BIG and the battle still saves and loads, on Normal and Relaxed; tests/save/: every real level creates with and without its Twist, on Normal and Relaxed |
| **G4** | game-designer (done 2026-10-25, commit acd8263) | Region 3 tuning from B3, and new hints on 2-3, 3-4 and 4-1 (docs/design/TUNING_CAMPAIGN.md). No stat changes. Region 4 passed B3 and needed nothing else. | B3 | as G2 |
| **L6** | level-designer (done 2026-10-25, commit b1137be) | Region 4, r4_l1 to r4_l6 with their Twists and tests/levels/, and region 2's level changes from G2. Region 3's changes from G4 came as L7. | L3, G2 | tests/levels/ |
| **L7** | level-designer (done 2026-10-25, commit c6aa5e5) | G4's level changes: region 3's third stars, fewer Pips in 3-6 and the three hints | G4 | tests/levels/ |
| **B4** | balance-analyst (done 2026-10-26, commit 7a8139f) | The second run and daily report (docs/balance/runs-2026-10-26.md). The pass over all 24 levels ran as B3, and its recheck as B4b. | S3, R3, L5 | the report |
| **B4b** | balance-analyst (done 2026-10-26, commit 84a47ef) | The campaign recheck of region 3 after G4 and L7 (docs/balance/campaign-2026-10-26.md) | L7 | the report |
| **V2** | render-engineer (done 2026-10-26, commit 84a47ef) | The Fold5 measurement at 3x on both screens (docs/render/perf-fold5-2026-10-26.md). It ran before B5, on the most crowded waves of 2-2, 3-2 and 4-3 (at most 78 live), and did not measure a fold mid-wave. Every budget of 9.2 held. | L7 | the numbers within 9.2, in its report |
| **L8** | level-designer (done 2026-10-26, commit 496cd46) | From B4: mid_merge's four spots move, so no map stack with it loses too many runs by wave 6 | B4 | tests/levels/, then B5 |
| **G5** | game-designer (done 2026-10-26, with R5 in commit 0dbfe6d) | The last run tuning, from B4: a perk with an unlock condition is offered only while no perk without one is eligible (RULES 14.4), and three perks change (RULES 14.6, docs/design/TUNING_RUNS.md) | B4 | as G3 |
| **R5** | roguelite-engineer (done 2026-10-26, with G5 in commit 0dbfe6d) | G5's changes in src/run/ and data/cards/ (2.11, 3.4) | G5 | tests/run/ |
| **QA3** | qa-reviewer, then the ui, render and audio engineers (done 2026-10-26, commit 54c17df) | QA round 3, the first pass on the Fold5 (docs/reviews/qa-2026-10-26.md), and its polish fixes: a fold or leaving the app mid-wave always lands on the Pause menu (7.5), a creature that puffs away at a pause no longer stays drawn, audio plays only while the app is in front, hovered buttons draw as normal, and the gesture margin (7.4) | L8 | tests/ui/test_qa_round3.gd, and new cases in tests/render/test_map_view.gd and tests/audio/test_audio_service.gd |
| **The shot rework (commit a68c16c)** | render-engineer (done 2026-10-26) | Bart's ask after playing on his Fold5: every tower's shot easy to see, the catapult first. Launch, body and landing marks, the catapult's true splash area, and shots drawn from the atlas in one batch, at most 96 (9.3). Render only. | V1 | tests/render/test_shot_marks.gd |
| **B5** | balance-analyst (done 2026-10-26, commit 7062475) | The run report on 200 seeds that confirms G5, R5 and L8 (docs/balance/runs-2026-10-27.md). The campaign checks below come from B3 and B4b. Also the most crowded moment across all levels, Twists and run packs with the largest risk card: 2-2, wave 10 called early over wave 9, 116 live, written as a saved game for the phone (9.4). | G5, R5, L8 | every bar of RULES 14.8 and 15 met but two misses inside noise, accepted with no tuning change; the saved game file |
| **P2** | release-engineer (done 2026-10-27, commit 37ef65a) | Phase 9, approved by Bart on 2026-10-27: Play App Signing with an upload key that stays outside the repo, and two release presets on Godot's Gradle build, the app bundle (AAB) for Play and a signed release APK (7.6). Play Console still waits for the DUNS number. | Bart's approval | a signed release AAB and APK; scripts/check_aab.sh, `scripts/check_apk.sh --release` and scripts/check_secrets.sh pass |
| **The wave start save** | ui-engineer (done 2026-10-27, commit pending) | QA 2026-10-27 m1: starting a wave or calling one early is a save point, so a forced stop with the app in front comes back inside the wave that was running, never in the build phase before it (3.6 step 4, 5.1, section 6) | QA4's report | tests/ui/test_wave_start_save.gd |
| **The shot polish** | render-engineer (done 2026-10-27, commit pending) | QA 2026-10-27 p1 and p2: hit marks narrower than the smallest creature and quicker, pumpkins and rockets that come down on their creature while their splash area stays on the spot the sim hit, and shorter flights (9.3). Render only. | QA4's report, the shot rework | tests/render/test_shot_marks.gd |

In progress or next (2026-10-27):

| Step | Agent | Builds | Depends on | Done when |
|---|---|---|---|---|
| **QA4** | qa-reviewer | Runs and the daily on the Fold5, including the checks for a run and a daily in the list below. Round 3 left them out to keep Bart's records unchanged. | QA3 | a QA report in docs/reviews/ |
| **The Fold5 rerun** | render-engineer (done 2026-10-27, commit 69ef020, docs/render/perf-fold5-2026-10-27.md: every frame budget held on both screens, the tick at or just over 2 ms (9.2); a fold mid-wave not measured, it needs Bart) | V2 again at the most crowded moment B5 found: 2-2, wave 10 called early over wave 9, 116 live, from B5's saved game. Both screens at 3x and a fold mid-wave (9.4), with the draw calls since the shot rework (9.1). If the sim's 99th percentile tick is over 2 ms, the sim engineer speeds up the sim first (9.2). | B5, the shot rework | the numbers within 9.2, in its report |

Phase 7 is done when:

- All headless tests pass, exit code 0.
- The bots confirm every check of RULES 12.6 for every campaign level and Twist. That covers brief section 11: every level can be won and reach three stars, no single tower type gets three stars alone, every tower type appears in some three-star win, and every Twist can be won on Normal.
- The bots confirm runs and the daily seed are winnable to the run targets of section 12, and that the same seed always plays the same.
- 60 fps on the Fold5 during the largest wave of the game, on both screens (V2, then the Fold5 rerun at B5's moment).
- Killing the app mid-wave in a level, a run and a daily, then reopening, resumes at the exact moment, paused, at 1x.
- Folding and unfolding mid-wave switches the layout without losing state, in a level and in a run with a draft open.
- The dock test passes on every real level and on the run maps.

### Expansion build plan (A12)

Goal: the expansion Bart approved on 2026-10-27 (CLAUDE.md): regions 5 to 8 with 24 levels and their Twists, four towers, eight creatures, four bosses and four map features, grounds of their own for regions 2 to 8, and the new content in runs and the daily by content tier. Version 1 launches with all 48 levels. Everyone builds against section 14 and RULES.md, which holds the expansion and wins on every rule. EXPANSION.md keeps the reasons and EXPANSION_LOOK.md the look.

Ground rules:

- Engine first, then content. Each engine step proves itself on fixtures, so no real data needs a rule before it exists.
- Then the region loop of phase 7, one region at a time, 5 to 8: content, a balance pass, tuning, level changes. A region's content may be built while the region before it is tuned, but its pass waits for that tuning.
- After every step the tier 0 golden test (14.13) and S8's old save (14.7) still pass.
- The DM checks each new region on the Fold5, both screens, with a fold mid-wave, once V4, U5 and AU1 are in.
- The DM starts each step when what it depends on is in, at most four agents at once, and integrates, tests and commits after each. A good first wave: G6, S8, A2 and R6.
- Sizes: S is a short task, M a normal one, L a large one that the DM may split where the row says.

Engine steps:

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **G6** | game-designer (done 2026-10-27, commit f370ee9, with A12) | M | RULES.md with the expansion folded in, Yawner throughout | EXPANSION.md | The DM checks RULES.md against section 14. Any difference comes back as a contract change request |
| **S8** | sim-engineer (done 2026-10-27, commit b44f221) | L | First, with today's build: a mid-wave game_level.json as a test fixture (14.7). Then 14.2 and 14.3: the new characters, `Feature`, `feature_at`, `slide_dir`, `ROAD_CHARS`, the stump checks, `towers` up to 10; the node graph and the new RoadMap; walkers on nodes and twin steps, `prev_pos` at landings, out of reach in tunnels and on twin steps; `_load_step` | this contract | tests/sim/: the graph rows of 14.13 on fixture maps with each feature; the old save loads and plays on the same; every older test passes |
| **A2** | art-director (done 2026-10-27, commit d3b088f) | L | 14.9, the cast: the 4 towers in all 4 looks, the 8 creatures and the 4 bosses, `MARKS` and `draw_mark`, and their Palette fills | this contract | tests/theme/: boxes, distinct shapes, contrast; one sheet of every new look and mark |
| **R6** | roguelite-engineer (done 2026-10-27, commit c453b4a) | M | First, with today's code and data: the tier 0 golden fixture (14.13). Then 14.8 in src/run/: run.json `tiers` (empty until E5.1), the tiers of cards, packs and segments, every filter and `tier` parameter, the new RunData checks, `RunSession.tier` and its save, `RunSegments.ROAD_CHARS`, and `RunCards.has_stat` for pulse and line towers | this contract | tests/run/: tier fixtures for every check and filter, saves with and without `tier`, the golden test |
| **S9** | sim-engineer (done 2026-10-27, commit 8a8353b) | L | 14.4 and 14.5 for towers: the `fright` kind, pulses, lines with their integer method, lures and low flyers; Catalog's tower fields and checks; `fired` for pulses and lines; tower numbers; `no_aim`; the save keys these rules add (14.7) | S8 | tests/sim/: each rule at its edges; saves round trip |
| **A3** | art-director (done 2026-10-27, commit 8af8e61) | L | 14.9, the map: all 8 grounds with their scenery, Lantern Hill's two new values, `GROUNDS`, `ROAD_CHARS`, `ground_of`, the features in `draw_ground` and `draw_features`, and Palette's region and feature tokens. IconArt draws with `ROAD_EDGE`: say whether icons/ should be drawn again | A2 | tests/theme/: contrast on all 8 grounds and the feature pairs; one picture of all 8 grounds and the four features at true size |
| **S10** | sim-engineer (S10a done 2026-10-27, commit d9ff4c4: the faster tick and the rules of regions 5 and 6; S10b, the rules of regions 7 and 8, in progress) | L | 14.4 and 14.5 for creatures: mist and hiding, dazzle, nap, grow, yawn and doze, blink, wake, dig and regrow; Catalog's creature fields and the summoned waker check; the tick order; the new events; the enemy numbers; the save keys these rules add (14.7). The DM may split it after nap and grow | S9 | tests/sim/: each rule at its edges, the tick order, the events, statuses after load; saves round trip |
| **S11** | sim-engineer | M | The rest of 14.7 and 14.8: `MAX_WAKERS`, growth in the wave ceiling, hostile saves for every new key; `Progress.tier()`, `DailyRecord.tier`, GameData's checks of the tiers' levels; tests/sim/test_road_chars.gd; the crowded perf case (14.12) | S10, A3, R6 | the tests/sim/ and tests/save/ rows of 14.13 |
| **V3** | render-engineer (done 2026-10-27, commit 2891749; its follow-up of 9.3 and 14.10 is being verified) | L | 14.10, the map: `setup(battle, region)` and the grounds, the feature layer and the draw order at bridges, walkers in tunnels and on twin steps, jumps, route lines split at twin steps and over and under decks | S8, A3 | tests/render/ for these; screenshots of fixture maps with each feature at both Fold5 sizes |
| **V4** | render-engineer | L | 14.10, the cast: the new towers, creatures and bosses, the three new shots, a mark for every status, the nap pose, the dig mound, low flyers, growth, and the atlas budget | V3, S10, A2 | the other tests/render/ rows of 14.13; screenshots mid-wave at both Fold5 sizes |
| **U4** | ui-engineer (done 2026-10-27, commit b236021) | M | 14.11, part 1: the region through BattleScreen, the build panel with up to 10 towers, and tower panels for pulses, lines, lures, frights and dozing | S9, V3 | tests/ui/: a 10 tower build panel at both Fold5 sizes with every button at least `MIN_TOUCH`; screenshots |
| **U5** | ui-engineer | M | 14.11, part 2: creature panels with the statuses; InfoScreen with the new towers, creatures and bosses and the four map features; tiers in run and daily starts, the Daily button's regions line, and `record_finish` with the tier | U4, S10, S11 | the other tests/ui/ rows of 14.13; screenshots |
| **AU1** | audio-engineer | S | 14.11: `fired` sounds for the three new attacking towers and their paths, and a sound or a deliberate silence for each new event | S10 | tests/audio/ |
| **B6** | balance-analyst | M | The bots for the expansion: distances by node, the plain mixed recipe of RULES 12.6 for regions 5 to 8, lone searches for the Bramble Cottage and the Snow Fort, the Scarecrow counted as support, the Moth Lantern left out where walkers cost 6 lives or more, road seen counted outside tunnels, run and daily reports by tier, and the most crowded wave written as a saved game (9.4) | S10 | the bots play fixture levels with each feature, tower and creature; a trial report |

The region loop, for each region r from 5 to 8 (its tier is r - 4):

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **E{r}.1** | game-designer first, then roguelite-engineer and level-designer side by side | S, then S and L | The game designer puts region r's tower, creatures and boss into data/stats/ from RULES.md (in E5.1 also rules.json `region_stars` with 8 values). Then the roguelite engineer adds tier r - 4 to run.json, its creatures to run.json `bands` (RULES 14.3), and its tower card and base perk to cards.json; and the level designer builds levels r_l1 to r_l6 with their Twists, adds the region to campaign.json, and adds 2 or 3 middle segments with its feature and the packs with its creatures, 2 band 6 packs for its boss among them. The DM integrates the three as one step: until all three are in, the real data fails its checks (a new tower needs its card, a new boss its packs, a tier its level) | S11, A2; E{r-1}.1 | GameData loads with no problems; tests/levels/ for region r and for every stack and choice of packs at every tier; tests/run/, the golden test included |
| **E{r}.2** | balance-analyst | M | The pass: every level and Twist built so far (RULES 12.6), runs and the daily at tier 0 and at tier r - 4, and the most crowded new wave as a saved game | E{r}.1, B6, E{r-1}.3 | the report |
| **E{r}.3** | game-designer | M | Tuning from E{r}.2 | E{r}.2 | RULES.md and data/stats/ in one step, with a list of level changes |
| **E{r}.4** | level-designer | S | The level changes | E{r}.3 | tests/levels/ |

Last:

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **B7** | balance-analyst | M | The final reports: all 48 levels and every Twist (RULES 12.6), runs at tiers 0 and 4 on seeds 1 to 200 (RULES 14.8), and the daily at all five tiers (RULES 15) | E8.4 | every bar met, or the misses listed for the game designer |
| **V5** | render-engineer | S | The Fold5 at the most crowded wave B7 finds, at 3x on both screens, with a fold mid-wave (14.12) | V4, B7 | the numbers within 9.2 |
| **QA5** | qa-reviewer | M | The expansion on the Fold5: every feature, tower, creature and boss; a run and a daily at tier 4; killing the app mid-wave beside each feature, then resuming; an old save from the build before the expansion; and the watch items of EXPANSION_LOOK.md 6 (a gate beside a bridge, stump symbols at true size, the busiest tower cards on the cover screen, Burrowbelly's claws, the fen's faint boardwalk) | V4, U5, AU1, E8.4 | a QA report in docs/reviews/ |
| **SEC3** | security-reviewer | M | The new save keys, ceilings and tiers against tampered files (14.7, 14.8) | S11, R6 | a security report in docs/reviews/ |

The expansion is done when all tests pass; the bots meet RULES 12.6 for all 48 levels and their Twists, RULES 14.8 at tiers 0 and 4, and RULES 15 at all five tiers; the tier 0 golden test passes; the Fold5 holds 60 fps at the most crowded new wave on both screens; S8's old save loads; killing the app mid-wave beside every feature resumes at that moment; and every Critical and High review finding is fixed.

The second expansion's build plan is 15.18.

## 14. Change block A12: the expansion, regions 5 to 8

Bart approved docs/design/EXPANSION.md and docs/art/EXPANSION_LOOK.md on 2026-10-27, with the Snoozer renamed Yawner, the daily on content tiers, and grounds of their own for regions 2 to 4 (CLAUDE.md). RULES.md now holds every rule and number of the expansion, and it wins on every rule, as everywhere in this contract. This block holds every contract change the expansion needs. Where it differs from sections 1 to 13 it wins, and those sections point here with "A12". The build plan is at the end of section 13.

### 14.1 Ids (2.2)

From docs/art/NAMES.md (Bart, 2026-10-27):

| Kind | Ids |
|---|---|
| Towers | `bramble_cottage`, `scarecrow`, `snow_fort`, `moth_lantern` |
| Tier 3 paths, spec 0 then spec 1 | `bramble_cottage`: `wild_bramble`, `holly_crown`. `scarecrow`: `tall_scarecrow`, `crow_keeper`. `snow_fort`: `big_snowball`, `flurry`. `moth_lantern`: `beacon_lantern`, `lantern_garland` |
| Creatures | `mossbud`, `mistwisp`, `gleamer`, `sleepyhead`, `snowroller`, `yawner`, `blinker`, `hootling` |
| Bosses | `burrowbelly`, `old_hayrick`, `snowsnore`, `glimmertoad` |
| Regions | `hollow_lanes`, `russet_orchards`, `frostpine_ridge`, `starglen` |
| Levels | `r5_l1` to `r8_l6` |
| Cards | `tower_bramble_cottage`, `tower_scarecrow`, `tower_snow_fort`, `tower_moth_lantern`, and the perks `thorn_tips`, `big_hat`, `packed_snow`, `bright_wick` |

Map features have no ids. They are grid characters (14.2). Players read them as tunnel, bridge, ice slide and hollow stump, which may be fixed UI text, since they are none of the kinds that 2.1 keeps in data.

### 14.2 The map: grid characters and LevelData (2.3, 3.1)

Eight new grid characters. Each is a road tile: `kind_at()` gives `Kind.ROAD` for it, so `is_road()` holds and every road rule of 2.3 covers it (one tile wide, every entrance reaching the base). The `Kind` enum does not change.

| Char | Feature | For the sim |
|---|---|---|
| `T` | tunnel | A walker whose center is in it is out of reach (14.5) |
| `X` | bridge | Two nodes, a north-south road and an east-west road that cross without joining (14.3) |
| `^`, `v`, `<`, `>` | ice slide pointing north, south, west, east | One way out, the arrow's (14.3) |
| `P`, `Q` | hollow stump | The two stumps of a letter are twins, joined by a step (14.3) |

```gdscript
# LevelData additions (sim-engineer)
const GRID_CHARS: String = ".#Go1234BTX^v<>PQ"
const ROAD_CHARS: String = "#G1234BTX^v<>PQ"           # the characters kind_at() gives ROAD, SOCKET, ENTRANCE or BASE for
const MAX_TOWER_KINDS: int = 10                        # `towers` holds 1 to 10 (2.4)
enum Feature { NONE, TUNNEL, BRIDGE, SLIDE, STUMP }
func feature_at(cell: Vector2i) -> Feature            # NONE outside the map and on every character of 2.3
func slide_dir(cell: Vector2i) -> Vector2i            # a slide's way out: ^ (0, -1), v (0, 1), < (-1, 0), > (1, 0); (0, 0) on any other cell
```

Load checks, only what the sim needs (`LevelData.check`, so every saved level and assembled run map too):

- The new characters are accepted.
- `P` and `Q` each appear exactly twice or not at all, and the two of a letter are not neighbors (north, south, east or west). So a step between neighbors is always a walk, and a step between cells that are not neighbors is always a twin step.
- `towers` holds 1 to 10 tower ids.

Every other map rule of RULES 3.5 to 3.9 and 14.2 is a level design rule, checked by tests/levels/ on every level and every run stack (14.13), like the 13 row rule (2.4). A13b puts the hard ones among them in MapShape (15.9), which tests/levels/ and the custom map check share. They are still not load checks. Among them: a tunnel is a straight run of 1 to 4 tiles with no fork or bend, and a map has at most 6 tunnel tiles. `MapArt` and `MapView` draw each run as one straight mound. The sim works on any map that passes the load checks: a feature placed badly gives a dead end or an odd route, never a crash, because a walker only steps to a node with a smaller distance.

One list of road characters: `LevelData.ROAD_CHARS`, `MapArt.ROAD_CHARS` and `RunSegments.ROAD_CHARS` hold the same characters. tests/sim/test_road_chars.gd checks that, and that `kind_at()` gives a road kind exactly for them.

### 14.3 Routing on the node graph (section 4, RULES 7.3)

Nodes:

- Every road cell is a node, with its old distance index as its id: `row * 7 + column`. On a bridge this node is the north-south road.
- Each bridge also has an east-west node: the k-th bridge in cell order (row, then column, k from 0) has the id `rows * 7 + k`.

Steps, each one step long:

- A neighbor step from a road cell c to its road neighbor d in direction s (south, west, east or north). It leaves c's node on the axis of s (on a bridge: the north-south node for south and north, the east-west node for west and east) and arrives at d's node on that axis. There is no such step when c is a slide and s is not its arrow, or when d is a slide whose arrow points at c.
- A twin step from a stump to its twin, both ways.

Distances: one breadth first search from the base over the steps taken backwards, skipping closed nodes. A closed socket closes its one node (a socket is never a feature). A bridge cell passed in `closed` closes both its nodes; play never passes one (S8). The base has distance 0, and a node with no route -1. A node with a distance d above 0 always has a step to a node with distance d - 1, so a walker always moves on.

Next node, at a center: the first step, in the order south, west, east, north, then the twin step, that leads to a node whose distance is one less. A walker turns back only along a step that exists: never up a slide, never off its bridge's axis (RULES 7.8).

```gdscript
class_name RoadMap extends RefCounted                  # src/sim/road_map.gd (replaces the 3.1 listing)
func _init(level: LevelData) -> void
func node_count() -> int                               # rows * 7, plus the bridges
func node_of(cell: Vector2i, across: bool = false) -> int   # a road cell's node; on a bridge, across picks the east-west node; -1 off the road
func node_cell(node: int) -> Vector2i                  # the cell of a node
func arrival(from: Vector2i, to: Vector2i) -> int      # the node a step from cell `from` to cell `to` arrives at; from == to gives to's
                                                       # node; -1 when it is not a step
func is_step(from: Vector2i, to: Vector2i) -> bool     # a neighbor step or a twin step exists from `from` to `to`
func twin_of(cell: Vector2i) -> Vector2i               # a stump's twin; (-1, -1) for any other cell
func under_bridge(from: Vector2i, to: Vector2i) -> bool   # a step that runs north or south with a bridge at either end: it passes
                                                       # under the deck (render draw order, 14.10). It checks only the two
                                                       # cells, not that the step exists (S8)
func distances(closed: Array[Vector2i]) -> PackedInt32Array   # steps to the base per node, node_count() long; -1 when cut off or not road
func next_node(node: int, dist: PackedInt32Array) -> int      # one step closer, ties as above; the node itself when there is none
func route(from: Vector2i, dist: PackedInt32Array) -> Array[Vector2i]   # unchanged signature
func seals(closed: Array[Vector2i]) -> bool            # unchanged
```

- `next_step()` is gone. `next_node()` takes its place.
- `route()` starts from a cell that is not a bridge (an entrance in practice) and lists the cell of every node it passes, the base included. A bridge cell appears once for each time the route crosses it, over or under. Two cells in a row are neighbors or twins.
- On a map with no feature, `distances()` returns exactly what it did before. On any map, read a cell's distance at `node_of(cell)`.

Walkers on the graph (internal to src/sim/ unless named):

- `from_cell`, `to_cell` and `progress` stay. A walker's step is a graph step, or `from_cell == to_cell` at an entrance center with progress UNIT, as at spawn today.
- Battle keeps `to_node`, the node a walker is heading to: `map.arrival(from_cell, to_cell)`, worked out whenever the step changes and on load, never saved. Movement (`next_node` at each center), breaking (the gate on the node after `to_node` on the breaker route) and targeting (4.7) use it.
- A twin step takes one step's time at the walker's speed, `progress` 0 to UNIT as for any step. The walker stays at `from_cell`'s center until progress reaches UNIT, then it is at `to_cell`'s center. It is out of reach for the whole step (14.5). A release that begins on a twin step copies the step, so its walkers take it too (RULES 3.9).
- `EnemyState.prev_pos` is the position after the last tick, except that a creature that jumped in this tick (a twin step done, a blink or a hop) holds the point where it last landed. So drawing between `prev_pos` and `pos` (3.2) never crosses a jump.
- `_load_step` (5.6) accepts exactly: `is_step(from, to)` with progress 0 to UNIT, or `from == to` with progress UNIT on a road cell that is not a bridge (old saves, and releases at an entrance). In both cases neither cell is closed, and `to_node` has a distance of 0 or more on the distances the creature walks.

Unchanged: gates close sockets; the seal check and `&"would_seal"`; breakers walk the distances with no gates, now on the graph, so they follow slides and take twin steps; flyers; the route entries of 4.8; `Battle.routes()` and `Battle.seals()`.

### 14.4 Stats data (2.6; the game designer writes the data, the sim engineer the checks)

towers.json:

- `kind` adds `fright`, for the Scarecrow: a ring tower like the Bell. No reload, no targeting, no damage, never boosted by a Bakery, never dozing.
- New stat block fields:

| Field | Kinds | Limits | Meaning | RULES |
|---|---|---|---|---|
| hits | fright, required | `ground`, `air` or `both` | What it frightens | 5.13 |
| fright_pct, fright_ms | fright, both required | 1 to 1,000; 50 to 60,000 | The fright it gives every tick, with this much time left | 5.13 |
| pulse | attack, optional | true or false | Hits every creature it can hit in reach, with no aim (Bramble Cottage) | 5.12 |
| line | attack, optional | 1 to 500 | Line width in hundredths of a tile (Snow Fort) | 5.14 |
| lure_ms | attack, optional | 50 to 60,000 | A flyer it hits is low for this long (Moth Lantern) | 5.15 |

- Checks: a stat block holds at most one of `pulse`, `line` and `lure_ms`, none of them together with a `splash` above 0, and `targets` above 1 only without `pulse` and `line`. `lure_ms` needs `hits` `air`. `pulse`, `line` and `lure_ms` are on every stat block of a tower or on none, so a tower's way of attacking never changes with its tier.
- Card effects keep to this (S9): `Modifiers.tower_stats` leaves `splash` at 0 on a pulse, line or lure stat block, and `targets` at 1 on a pulse or line block, whatever `tower_add` adds. So no card gives a tower a number the sim never uses.
- `TowerStats` gains a field for each, and `numbers()` returns them too, 0 or false when absent. `TowerType.kind` may be `&"fright"`.

enemies.json, new optional fields:

| Field | Limits | Meaning | RULES |
|---|---|---|---|
| regrow, regrow_ms | 1 to 10,000; 50 to 600,000. Both or neither. | Every `regrow_ms`, the first time `regrow_ms` after it appears, it gains `regrow` (at strength 100), up to its max health | 6.2 |
| mist | true or false | Hides the creatures on its tile and the four next to it | 6.2 |
| dazzle | true or false | Towers that can aim at it aim at it first | 6.2 |
| nap_ms | 50 to 60,000 | Naps this long instead of its first defeat | 6.2 |
| grow_pct, grow_cap_pct | 1 to 100; 101 to 1,000. Both or neither. Walkers only. | Grows by `grow_pct` of its starting max health at each tile center, up to `grow_cap_pct` of it | 6.2 |
| yawn_ms, yawn_reach, doze_ms | 50 to 600,000; 1 to 1,000; 50 to 60,000. All three or none. | Every `yawn_ms`, the first time `yawn_ms` after it appears, attacking towers within `yawn_reach` doze for `doze_ms` | 6.2 |
| blink_ms, blink_tiles | 50 to 600,000; 1 to 10. Both or neither. Walkers only. | Every `blink_ms`, the first time `blink_ms` after it appears, it moves `blink_tiles` tiles along its route at once | 6.2 |
| wake_reach | 1 to 1,000 | It and every creature within this reach are awake | 6.2 |
| dig_first_ms, dig_every_ms, dig_ms | 50 to 600,000; 50 to 600,000; 50 to 60,000 and below `dig_every_ms`. All three or none. Walkers only. | Digs under `dig_first_ms` after it appears, then every `dig_every_ms`, for `dig_ms` each time | 6.3 |

- Release checks add: a summoned creature has no `wake_reach`, for the same reason it has no `heal` (2.6): summons are not counted in the save bounds, and `MAX_WAKERS` (14.7) bounds the wakers.
- A creature with `nap_ms` has no `heal` and no dig fields (DM, 2026-10-27; Catalog checks it from S10b), so a napping creature never heals or digs (14.5).
- `EnemyType` gains a field for each key.
- The bosses in these fields: Burrowbelly digs with `dig_first_ms` 6,000, `dig_every_ms` 8,000 and `dig_ms` 2,000, and its Mistwisps are its `summon` (2 every 8,000 ms, 300 ms apart), so they come as it comes up. Glimmertoad's hop is a blink of 3 tiles every 6,000 ms, no slow reaches it because its `wake_reach` of 200 wakes itself, and its Flitters are its `release`. Old Hayrick has `dazzle` and `nap_ms` 3,000. Snowsnore has `grow_pct` 2, `grow_cap_pct` 150, and a yawn of 6,000 ms, reach 200 and doze 3,000 ms.

rules.json: `region_stars` becomes `[0, 6, 12, 18, 24, 30, 36, 42]` (RULES 16), inside its limit of 8 values.

### 14.5 The sim: statuses, rules and tick order (3.1; sim-engineer)

New state, read only outside src/sim/:

| Status | Field | Saved | Worked out |
|---|---|---|---|
| Out of reach | `EnemyState.out_of_reach: bool` | no | Each time the sim buckets the creatures (14.12), and on load. A dig or a surfacing sets it at once |
| Hidden | `EnemyState.hidden: bool` | no | At the start of the towers step, and on load |
| Awake | `EnemyState.awake: bool` | no | Last in the timers step, and on load |
| Napping | `EnemyState.nap_ticks: int`, above 0 while napping; `napped: bool`, its one nap is used | yes | Defeats and timers steps |
| Frightened | `EnemyState.fright_pct: int` and `fright_ticks: int` | yes | Rings and timers steps |
| Low | `EnemyState.low_ticks: int` | yes | Towers and timers steps |
| Dug under | `EnemyState.dig_ticks: int`, above 0 while under | yes | Timers step |
| Dozing | `TowerState.doze_ticks: int` | yes | Timers step |

Also on EnemyState: `start_health`, the max health it had when it appeared (after strength and its wave's effects), worked out at spawn and on load and never saved; and, internal and saved, `regrow_at`, `yawn_at`, `blink_at` and `dig_at`, the tick of its next regrow, yawn, blink and dig. At spawn each is the spawn tick plus its time over 50 ms (`dig_first_ms` for `dig_at`). Every other new field starts at 0 or false.

Who can be aimed at and hit (RULES 8.2 to 8.4, 8.8):

- A creature can be hit when it is not out of reach and not napping. It can be aimed at when it can be hit and is not hidden.
- A tower can hit a walker when it hits ground, a flyer when it hits air, and a low flyer when it hits either. For every other rule a low flyer is still a flyer.
- Splash, pulses, lines, Bell slows and Scarecrow frights reach every creature they can hit, hidden or not. Aiming reaches only creatures that can be aimed at. So splash and Bells change too: they skip out of reach and napping creatures, and reach low flyers when they hit ground.

The rules (RULES 5.12 to 5.15, 6.2, 6.3, 8.8):

- **Out of reach.** A walker whose center is in a tunnel tile (`feature_at(Sim.cell_of(pos))` is TUNNEL), a walker on a twin step with progress below UNIT, or a creature whose `dig_ticks` is above 0. Never a flyer.
- **Hidden.** At the start of the towers step, the tile of every creature with `mist`, and its four neighbors inside the map, are misty. A creature without `mist` whose center is on a misty tile is hidden, a flyer too. With no creature with `mist` on the map, nothing is misty.
- **Awake.** Last in the timers step, every creature whose center is within `wake_reach` of the center of a creature with `wake_reach` is awake, that creature included, and out of reach and napping ones too. An awake creature's slow ends, and `_slow()` gives it none until the next timers step, whatever the source. Frights and lures still land.
- **Fright.** In the rings step every creature that a `fright` tower can hit, within its reach, gets `fright_pct` with `fright_ms / 50` ticks left, in one slot as for slows: a higher percent replaces, an equal one keeps the longer time. A frightened creature takes `Sim.pct_half_up(taken, 100 + fright_pct)`, where `taken` is the damage after armor (RULES 8.3). A bubble still blocks the whole hit.
- **Pulse.** An attacking tower with `pulse` reloads as any attacking tower does. When its timer is 0 or less, every creature it can hit within its reach takes the hit, in id order, and its reload starts. With none there, its timer waits at 0. It has no aim: `set_aim` refuses it with `&"no_aim"`.
- **Line.** An attacking tower with `line` picks one target as any attacking tower does. Then every creature it can hit whose center is within `line / 2` hundredths of a tile of this segment is hit, in id order, the target always among them. The integer method, in sub-units:
  1. A is the tower's center, T the target's position, and `D = T - A`. If D is (0, 0), only the target is hit.
  2. `n = Sim.isqrt(D.x * D.x + D.y * D.y)`, and `L = reach * 200`, with the tower's reach after card effects.
  3. `B = A + D * L / n` on each axis, truncated toward zero. If B lies outside the map, the rectangle from (0, 0) to (7 * UNIT, rows * UNIT), pull it back to the edge: on each axis where B is outside, the fraction p / q is (the edge it crossed - A) / (B - A) on that axis, both made positive; take the smallest fraction (compare `p1 * q2` with `p2 * q1`), and `B = A + (B - A) * p / q` on each axis, truncated.
  4. `r = line * 100` and `E = B - A`. For a creature at P: `V = P - A` and `t = V.x * E.x + V.y * E.y`. It is hit when `t <= 0` and `V.x * V.x + V.y * V.y <= r * r`; or when t is at least `E.x * E.x + E.y * E.y` and P's squared distance to B is at most `r * r`; or otherwise when `absi(V.x * D.y - V.y * D.x) <= r * n`.
  5. Candidates: the walkers bucketed in the cells that the box around A and B, widened by r, covers inside the map, and the low flyers (every flyer, if it hits air).

  Every product stays below 10^14: positions are below 3 * 10^5, L below 2.1 * 10^8 (reach is at most `MAX_TOWER_STAT`), and r at most 5 * 10^4. So each line shot takes one `Sim.isqrt`, the only root besides one per flyer path.
- **Lure.** An attacking tower with `lure_ms` aims at flyers that are not low first, in its mode's order, and at low ones only with targets to spare. A hit that no bubble blocks also sets `low_ticks = maxi(low_ticks, lure_ms / 50)`. It counts at once: towers later in the same towers step treat that flyer as low.
- **Dazzle.** When creatures with `dazzle` are among those a tower can aim at in its range, its first target is the best of them by its mode, and any further targets go by its mode as usual. For a Moth Lantern, dazzle decides first, then the rule of not-low first, then its mode.
- **Nap.** In the defeats step, a creature with `nap_ms` that is not `napped` and is at 0 health or less is not defeated. Its health becomes `Sim.pct_half_up(max_health, 50)`, `napped` becomes true, `nap_ticks` becomes `nap_ms / 50`, its slow and fright end, and `napped` is sent. No bounty, no release. While `nap_ticks` is above 0 it does not move, cannot be hit, no heal reaches it, and it does not regrow or blink. It also does not break a gate, summon, release or yawn (DM, 2026-10-27). Its break timer and its summon timer pause during the nap and go on from where they were when it wakes, and a speed up or health release that comes due waits until it wakes. A release begun before the nap still finishes (3.1). It never heals or digs, because Catalog refuses `nap_ms` with `heal` or digging (14.4). In the timers step `nap_ticks` runs down, and at 0 it wakes (`woke`) and walks on. The next time it falls to 0 or less it is defeated as usual.
- **Grow.** Each time a walker with `grow_pct` reaches a cell center while walking (the end of a twin step counts, its spawn at its entrance does not), and its `max_health` is below its cap, `start_health * grow_cap_pct / 100` truncated, both `max_health` and `health` rise by `mini(Sim.pct_half_up(start_health, grow_pct), cap - max_health)`.
- **Yawn and doze.** A yawn makes every attacking tower whose center is within `yawn_reach` of the yawner's center doze: `doze_ticks = maxi(doze_ticks, doze_ms / 50)`. A dozing tower skips the towers step: its reload timer does not run down, and it does not fire. Every doze ends when a build phase begins: `doze_ticks` becomes 0 on every tower. A wave cleared while another still runs starts no build phase, so dozes run on (2026-10-28, RULES 6.2).
- **Blink.** In the movement step, when `blink_at <= tick`, `blink_at` moves on by `blink_ms / 50`. Unless the creature is napping, it first walks `blink_tiles * UNIT` along its route with no slow (deciding at each center, a twin step counting as one tile, growing at centers, getting through at the base), sets `prev_pos` where it landed, sends `blinked`, and then walks its usual move. Glimmertoad's hop is a blink.
- **Dig.** In the timers step `dig_ticks` runs down, and at 0 the creature comes up (`surfaced`). Then, when `dig_at <= tick`, `dig_ticks` becomes `dig_ms / 50`, `dig_at` moves on by `dig_every_ms / 50`, and `burrowed` is sent.
- **Regrow.** In the timers step, when `regrow_at <= tick`, `regrow_at` moves on by `regrow_ms / 50`, and unless the creature is napping it gains `regrow` at its wave's strength (rounded half up, at least 1, as a heal), up to its max health.
- A regrow, yawn or blink timer moves on whether its effect happened or not, so a nap never bunches them.

Tick order (RULES 8.1; this grouping gives exactly its results, because every rule in 2b changes only its own creature):

1. Spawns: as today.
2. Timers. (a) Each creature in id order, as today: bubble, slow, heal (no heal reaches a napping creature), break timer. (b) Each creature in id order: regrow, nap, dig, then the fright and low timers. (c) Each tower in spot order: `doze_ticks` runs down. (d) Each creature in id order: a yawn that is due (`yawned`), then `yawn_at` moves on by `yawn_ms / 50`. (e) Wake.
3. Rings: towers in spot order. Bells slow, but never an awake creature. Scarecrows frighten.
4. Movement: each creature in id order. A napping one stays where it is. A due blink comes first, then the usual move. Twin steps and growth happen as it walks.
5. Towers: hiding first. Then attacking towers in spot order; a dozing one skips its turn. Pulses, lines and lures land at once.
6. Defeats: a creature that can still nap naps instead. Then bounties, splits and boss health events, as today.
7. Wave checks: as today. A napping or out of reach creature keeps its wave running.

Constant: `Battle.MAX_WAKERS` = 40 (14.7).

### 14.6 Events and queries (3.1)

New events:

| kind | Fields |
|---|---|
| `&"napped"`, `&"woke"` | `id: int`, `enemy: StringName`, `pos: Vector2i` |
| `&"burrowed"`, `&"surfaced"` | `id: int`, `enemy: StringName`, `pos: Vector2i` |
| `&"blinked"` | `id: int`, `enemy: StringName`, `from: Vector2i` (before the blink), `pos: Vector2i` (where it landed) |
| `&"yawned"` | `id: int`, `enemy: StringName`, `pos: Vector2i`, `cells: Array[Vector2i]` (the towers that doze, in spot order; may be empty) |

`no_lives_lost` is not an event. It is a star 3 kind (2.7), and the sim sends no event of that kind. AudioService maps an event of that kind to silence on purpose, because the won sound already says it, and tests/audio pins that (2026-10-28).

`fired` keeps its fields of 3.1. A pulse lists every creature it hit in `targets`, with each one's position in `at`, in id order. A line lists every creature it hit the same way, in id order, so its target is among them but not always first, and adds `to: Vector2i`, the end of its segment (B above). A Moth Lantern lists its targets as any shot does, in the order it picked them. One `fired` per pulse, line or shot.

Queries:

- `tower_numbers(cell)` adds `doze_ms`, the time left dozing. Every `numbers()` dictionary (build options, upgrade options, tower numbers) adds `pulse`, `line`, `lure_ms`, `fright_pct` and `fright_ms`.
- `enemy_numbers(id)` adds `out_of_reach`, `hidden` and `awake` (bools), `nap_ms` (the time left napping, 0 when awake), `fright_pct`, `fright_ms` (time left) and `low_ms` (time left). `max_health` is a grower's grown max health, and `health` a napping creature's wake value (RULES 9.4).

### 14.7 Saves (5.5, 5.6)

Saves made before the expansion keep loading (EXPANSION.md 11.2):

- Every `format` stays 1: `Battle.FORMAT`, `RunSession.FORMAT` and every file's.
- Keys for one kind of creature are required on that kind and refused on any other (exact keys, as today): `regrow_at` with `regrow`, `yawn_at` with a yawn, `blink_at` with a blink, `dig_at` and `dig_ticks` with digging, `napped` and `nap_ticks` with `nap_ms`. No save from before the expansion holds these kinds.
- Keys that any creature or tower may hold are optional on load, 0 when missing, and always written: `fright_pct` and `fright_ticks` on every creature, `low_ticks` on flyers (refused on walkers), and `doze_ticks` on every tower.
- Never saved, worked out on load: `to_node`, `start_health`, `out_of_reach`, `hidden`, `awake` and the misty tiles.

`Battle.from_data` adds these checks, all or nothing:

| Field | Rule |
|---|---|
| level | `LevelData.check` with 14.2 |
| walkers and releases | `_load_step` of 14.3 |
| regrow_at, yawn_at, blink_at | `tick` to `tick` plus the creature's time for it over 50 |
| dig_at, dig_ticks | `tick` to `tick` plus the larger of `dig_first_ms` and `dig_every_ms` over 50; 0 to `dig_ms / 50` |
| napped, nap_ticks | a bool; 0 to `nap_ms / 50`, above 0 only when napped |
| fright_pct, fright_ticks | 0 to 1,000 and 0 to 1,200; both 0 or both above 0 |
| low_ticks | 0 to 1,200 |
| a grower's max_health | from its `start_health` to its cap, `start_health * grow_cap_pct / 100` truncated (14.5), as play leaves it |
| towers' doze_ticks | 0 to 1,200; above 0 only on an attacking tower, and only in `wave`: a build phase ends every doze (14.5) |
| wave effects | The max health ceiling counts growers at their cap: for every creature type of the catalog, its health at the wave's strength with the wave's `health_pct` effects, times its `grow_cap_pct` over 100 (100 when it does not grow), is at most 1,000,000,000. `_wave_effects_problem` does this, so `Battle.create` and `add_effects` refuse the same, and play never makes a creature that a save cannot hold. |
| at once | A third tally beside the healers' and the summoners': creatures with `wake_reach`. The `max_waves_running` largest add up to at most `MAX_WAKERS`, 40. Real levels and runs stay far below: at most 6 Hootlings a wave (RULES 12.5). |

What keeps today's mid-wave saves loading: the expansion shortens no time and lowers no count that a saved battle is checked against. That is every current tower's `reload_ms`; every current creature's `heal_ms`, `summon.every_ms`, `break_ms` and number of `speed_up` steps; and rules.json's `bubble_ms`, `max_waves_running` and `max_gates`. A later change that needs one of these lower comes with its own save plan. tests/sim/ loads S8's fixture, saved mid-wave by the build before the expansion, and plays it on (14.13).

RunSession: `to_data()` adds `"tier": int`. `from_data` reads it as optional, 0 when missing, from 0 to `run_data.tiers.size()`, and refuses a pool that holds a card whose tier is above it.

daily.json adds `"tier": int`, the tier of `day`'s daily. Missing or bad means 0, and a record with no `day` has tier 0.

progress.json and the saved game file: no change. The new level and seen ids fit the 512 entry caps.

### 14.8 Runs and the daily: content tiers (2.10, 2.11, 3.4; roguelite-engineer)

run.json gains the key `tiers`, required like every run.json key: 0 to 4 entries, tier 1 first.

```json
"tiers": [
  {"level": "r5_l6", "towers": ["bramble_cottage"], "creatures": ["mossbud", "mistwisp"], "bosses": ["burrowbelly"], "grid": "T"},
  {"level": "r6_l6", "towers": ["scarecrow"], "creatures": ["gleamer", "sleepyhead"], "bosses": ["old_hayrick"], "grid": "X"},
  {"level": "r7_l6", "towers": ["snow_fort"], "creatures": ["snowroller", "yawner"], "bosses": ["snowsnore"], "grid": "^v<>"},
  {"level": "r8_l6", "towers": ["moth_lantern"], "creatures": ["blinker", "hootling"], "bosses": ["glimmertoad"], "grid": "PQ"}
]
```

- Keys exactly `level` (a level id), `towers` (0 to 10 tower ids, none of run.json `towers`), `creatures` (0 to 64 creature ids, no boss and no `puff`), `bosses` (0 to 8 boss ids) and `grid` (0 to 8 characters of `TX^v<>PQ`, no repeats). Each id and character appears in at most one tier. GameData checks that each tier's `level` is the last level of a campaign region, and that the tiers come in campaign order. When either check fails, GameData reports the problem and leaves `run` null, as for any run file problem (2.12).
- Tiers of things, as RULES 14.9 says: what a tier lists has that tier, and anything else tier 0. A card has its tower's tier, 0 without a tower. A pack has the highest tier among its creatures and its boss, counting what they summon, split into or release. A segment has the highest tier among its grid characters. RunData works these out at load and adds `"tier": int` to the card, pack and segment shapes (3.4).
- `RunData.check` adds: a card's effects never name a creature of a higher tier than the card's own, so no tier leaks in through a risk card; every band holds at least 4 packs of tier 0 (RULES 14.3); and the coverage of 2.9 holds at every tier from 0 to the tier count, over the segments of that tier and below.
- A tier 0 run is today's run. Things above a run's tier leave every list before any pick, and the picks walk the lists in file order as before (3.4), so new cards, packs and segments may sit anywhere in their files.

```gdscript
# RunData: each tier parameter defaults to 0, so a caller that passes none gets today's runs
const MAX_TIERS: int = 4
var tiers: Array[Dictionary]                           # {"level": StringName, "towers", "creatures", "bosses": Array[StringName], "grid": String}
func pool(counters: Dictionary, tier: int = 0) -> Array[StringName]     # as before, only cards of that tier or below
func card_ids(tier: int = 0) -> Array[StringName]      # every card of that tier or below: the daily's pool
func segments_of(kind: StringName, tier: int = 0) -> Array[Dictionary]
func segments_under(upper_id: StringName, tier: int = 0) -> Array[Dictionary]
func packs_of(band: int, boss: StringName = &"", tier: int = 0) -> Array[Dictionary]
func boss_ids(tier: int = 0) -> Array[StringName]      # the bosses with a band 6 pack of that tier or below
# MapAssembler
static func assemble(run_seed: int, data: RunData, catalog: Catalog, tier: int = 0) -> LevelData
static func plan(run_seed: int, data: RunData, tier: int = 0) -> Dictionary
# RunSession
static func start(run_seed: int, day: String, relaxed: bool, pool: Array[StringName], data: RunData, catalog: Catalog, tier: int = 0) -> RunSession
                                                       # also null when tier is outside 0 to data.tiers.size(), or a pool card is above it
var tier: int                                          # the run's tier, saved (14.7)
# Progress (sim-engineer)
func tier(game: GameData) -> int                       # how many of game.run's tiers have their `level` cleared (RULES 14.9); 0 without run data
# DailyRecord (sim-engineer)
var tier: int                                          # the tier of day's daily
func record_finish(day: String, result: Dictionary, tier: int = 0) -> void
                                                       # a later day replaces the tier along with the best; the same day keeps its tier
```

- `RunSegments` takes the new characters (`ROAD_CHARS`, 14.2). Which segments may hold features, and where, are level design rules (14.13).
- `RunCards.has_stat`: `splash` only for an attacking tower without `pulse`, `line` or `lure_ms`, and `targets` only without `pulse` or `line`, so no perk adds them where they mean nothing (14.4; the roguelite engineer fixes `splash` for lure towers in E5.1).

The App (3.6):

- A normal run: `tier` is `progress.tier(game)`, the pool `game.run.pool(progress.unlock_counters(), tier)`, then `RunSession.start(..., tier)`.
- The daily: its tier is the saved daily's tier when a daily of today is saved, else the daily record's `tier` when the record's `day` is today, else `progress.tier(game)`, and never above `game.run.tiers.size()` (2026-10-28). Its pool is `game.run.card_ids(tier)`. At its end, `record_finish(run.day, result, run.tier)`. So the day's first daily fixes the day's tier, and a tier earned later that day joins tomorrow's daily (RULES 15).
- The Daily button says "Regions 1 to N" (RULES 15). N is the number of the campaign region that holds the daily's tier's `level`; for tier 0, one less than the region of tier 1's `level`, or the number of regions when run.json has no tiers. Fixed UI text, with the number from the data.
- A13: a normal run and the daily take at most `RunData.NORMAL_TIERS` (4), so they never reach regions 9 to 16 (15.7).

### 14.9 Theme (3.9; art-director)

```gdscript
# MapArt
const GROUNDS: Array[StringName]                       # the 8 region ids, in campaign order
const ROAD_CHARS: String                               # equal to LevelData.ROAD_CHARS (14.2)
static func ground_of(region: StringName, grid: PackedStringArray) -> StringName
    # region, when it is one of GROUNDS; otherwise (a run map, region &"") the region of the first feature
    # character in reading order: T hollow_lanes, X russet_orchards, ^ v < > frostpine_ridge, P Q starglen;
    # with none, lantern_hill
static func draw_ground(canvas: CanvasItem, grid: PackedStringArray, cell: float, font: Font = null, ground: StringName = &"lantern_hill") -> void
    # as before, in that region's ground and scenery. Ice slides draw here, as ice with chevrons, and so do
    # the road under a bridge and the road through a tunnel
static func draw_features(canvas: CanvasItem, grid: PackedStringArray, cell: float) -> void
    # the feature layer only: tunnel mounds with their mouths, bridge decks, and stumps with their symbols
# Silhouettes (2026-10-28): TOWERS, CREATURES and BOSSES hold every drawn id, each in campaign order, and SPECS every
# tower's paths. FLYERS does not change. What the game shows comes from the catalog, never from these lists.
const MARKS: Array[StringName] = [&"hidden", &"napping", &"fright", &"awake", &"doze", &"low", &"dug"]
static func draw_mark(canvas: CanvasItem, mark: StringName, center: Vector2, size: float, frame: int = 0) -> void
```

- Grounds: all 8 regions as EXPANSION_LOOK.md 3 draws them, regions 2 to 4 included (Bart, 2026-10-27). Lantern Hill keeps the meadow, and so does a run map with no feature. Play never depends on the ground.
- Marks (RULES 8.8, EXPANSION_LOOK.md 5): `hidden` the small mist curl; `napping` the crescent over a creature lying on its side (the render lays the sprite down); `fright` the shiver lines; `awake` the open eye; `doze` the one big "z" over a tower; `low` the pale ring at a low flyer's shadow; `dug` the moving dirt mound with claw tips, drawn in place of the creature. Stump sparkles are the render's.
- Palette: the tokens of all 8 grounds and their scenery, the feature tokens, and the fills of the new towers and creatures (EXPANSION_LOOK.md 3). Lantern Hill changes two values: `ROAD_EDGE` becomes `#856143` and `MEADOW_LIGHT` becomes `#507458`, so its road on light grass passes 3:1. `text_pairs()` and `graphic_pairs()` gain every new pair, so tests/theme/ checks every region.
- `route_points()` does not change: it takes only cells that are neighbors. The render splits a route at its twin steps (14.10).
- src/theme/ may split MapArt into more files. Only the members above are public.

### 14.10 Render (3.7; render-engineer)

```gdscript
func setup(battle: Battle, region: StringName = &"lantern_hill") -> void   # MapView. region: the campaign region, or &"" for a run;
                                                       # the ground is MapArt.ground_of(region, level.grid)
```

- Layers, bottom to top: the ground; route lines; walkers under a bridge deck, that is, on a step where `battle.map.under_bridge(from_cell, to_cell)` is true, while inside the bridge cell; the feature layer (`MapArt.draw_features`, drawn once and kept, like the ground); the parts of route lines that cross a deck east to west, so they run on top of it; gates and marks; towers and the other creatures in row order; then shots and the rest as today.
- Out of reach: a walker in a tunnel fades out at one mouth and back in at the other. A walker on a twin step (`to_cell == battle.map.twin_of(from_cell)`, progress below UNIT) fades out at the stump over 0.15 s of game time, with a few sparkles at `from_cell`, is hidden for the rest of the step, and fades in at the twin over 0.15 s once it lands (the V3 follow-up). One first seen on a twin step, after a load or as a release, is hidden at once. A creature whose `dig_ticks` is above 0 is drawn as the `dug` mark. `enemy_at()` finds only creatures it draws.
- Statuses: a napping creature lies on its side with the `napping` mark. Hidden, frightened and awake creatures wear their marks, drawn small so a crowd stays readable. A low flyer is drawn just above its shadow with the `low` ring. A dozing tower wears the `doze` mark.
- Growth: a creature with `grow_pct` is drawn at 1 + 0.5 * (max_health - start_health) / (cap - start_health) times its size, 1.5 at its cap (cap as in 14.5).
- Jumps: `prev_pos` already holds the landing point (14.3). `blinked` shows sparkles at `from` and at `pos`.
- Shots, one drawn shot per `fired` for a pulse or a line, so the cap of 96 holds: the Bramble's ring of thorns out to its reach; the Snow Fort's snowball rolling from the tower's center to `to`, with a hit mark on each target; and the Moth Lantern's beam to each target, one shot per target as the Triple Bow's arrows. `yawned`, `burrowed` and `surfaced` get small effects of the render engineer's choice.
- Route lines: each `walk` and `break` route is split at its twin steps (two cells in a row that are not neighbors), so the line runs into a stump and starts again at its twin. Under a deck the deck cuts it; across a deck it runs on top.
- Atlas: every MapAtlas sheet stays within 2048 by 4096 texels at bake scale 2.0. If the largest real sheet would pass 4096 rows, `bake()` lowers the scale in steps of 0.25 until it fits. MapAtlas adds the marks by looping over `Silhouettes.MARKS`.

### 14.11 UI and audio (3.6, 3.8)

ui-engineer:

- `BattleScreen.setup(battle, audio, progress, region)` passes `region` to `MapView.setup`. The App passes the campaign region that holds the level or Twist (from `GameData.campaign`), and `&""` for a run or daily.
- The build panel offers up to 10 towers, every button at least `MIN_TOUCH`, in both layouts at both Fold5 sizes. Two rows in portrait is the suggested way. The dock rules of 7.4 still hold.
- Tower panels (RULES 9.3): no targeting row on a Bramble Cottage or a Scarecrow; the ring of a pulse, the width of a line, how long a lured flyer stays low, the fright percent with its range and linger; and dozing with the time left.
- Creature panels (RULES 9.4): frightened, low, hidden, out of reach, awake and napping, in words, from `enemy_numbers`.
- LevelSelect shows all 8 regions, as it reads campaign.json. InfoScreen adds the new towers, creatures and bosses from the data, and the four map features, whose names are fixed text (14.1).
- Tiers in run and daily starts, the Daily button's regions line, and `record_finish` with the tier (14.8).

audio-engineer:

- A `fired` sound for `bramble_cottage`, `snow_fort` and `moth_lantern` and their paths. The Scarecrow never fires.
- A sound or a deliberate silence for `napped`, `woke`, `burrowed`, `surfaced`, `blinked` and `yawned`.

### 14.12 Performance (section 9)

The sim's tick is the thinnest margin on the Fold5: a 99th percentile of 1.96 to 2.16 ms at 114 live creatures, measured before S10a (9.2, docs/render/perf-fold5-2026-10-27.md). The new rules must not widen it:

- Waves of regions 5 to 8 aim for 80 or fewer creatures, and bring at most 6 Hootlings and 6 Mistwisps (RULES 12.5). tests/levels/ checks the Hootlings and Mistwisps. The 200 live budget of 9.1 stays.
- Bucket reuse (S10a): never more than two bucket builds a tick. The rings step reuses the bucket of the last towers step when, in between, no creature left the map or started or stopped being out of reach, napping or low (a new creature joins the bucket). The towers step builds its bucket only when a tower is ready, unless out of reach and hidden must be worked out every tick: on a map with tunnels or stumps, or while a creature with `mist` is on the map. tests/sim/test_battle_tick_cost.gd plays battles with and without these shortcuts and gets equal states and events. The wake pass does not use the bucket and adds no bucket build: Hootlings walk in clumps, so it marks each cell with the wakers whose reach touches it and measures a creature only against its cell's wakers (2026-10-28).
- No cost when absent: no misty tiles without a creature with `mist`, no wake pass without a waker, no low flyer loop while no flyer is low, no dazzle ranking unless a dazzler is among a tower's candidates. The hot targeting loop reads one flag per creature, whether it can be aimed at, set when the sim buckets the creatures.
- A pulse reads the cells in its tower's reach, and a line the cells around its segment, as splash does. `MAX_WAKERS` bounds the wake pass of a tampered save.
- tests/sim/test_battle_perf.gd gains a crowded case: about 200 live over two waves, with Mistwisps, Hootlings, Yawners, Mossbuds, Gleamers, a lured flock and a digging Burrowbelly, on a fixture map with a tunnel, a bridge, a slide and stumps, against Bramble Cottages, Snow Forts, Scarecrows, Moth Lanterns and today's towers. Its bar is the ratio rule of 9.2, like every other case there.
- The Fold5 decides, as 9.2 says: the most crowded wave of regions 5 to 8 (the balance passes find it) at 3x on both screens, with a fold mid-wave. The frame budget is the trigger: only when it fails and the sim's 99th percentile tick is over 2 ms does the sim engineer speed up the sim before more content lands. Otherwise 2 ms is a target and a warning (DM, 2026-10-27).

### 14.13 Tests (section 10)

| Folder | Owner | Adds |
|---|---|---|
| tests/sim/ | sim-engineer | test_road_chars.gd (14.2); the graph: straight across bridges, one way on slides, a placement refused because the only way left runs up a slide, twin steps, the tie order with the twin last, turning back on a bridge after a gate breaks; `_load_step` takes every graph step and refuses the rest (from == to on a bridge, against a slide, cells that are neither neighbors nor twins); every rule of 14.5 at its edges; the tick order; the events; statuses after load; the line method at the reach ceiling; S8's old save loads and plays on the same; hostile saves for every new key; `MAX_WAKERS`; growth in the wave ceiling; snapshot, restore and continue equal to an uninterrupted run with every new tower, creature, boss and feature; the perf case (14.12) |
| tests/save/ | sim-engineer | daily.json without `tier`; `Progress.tier()`; GameData's tier checks; real levels and runs far below `MAX_WAKERS`, and below the max health ceiling with growers at their cap |
| tests/levels/ | level-designer | The map rules below on every level and every run stack at every tier; RULES 12 for regions 5 to 8; at most 6 Hootlings and 6 Mistwisps a wave; the pack rules of RULES 14.3, each tier creature shown as if new and no wave showing two creatures as new, for every choice of packs at every tier; 2 band 6 packs for each boss whose tier's level is in campaign.json |
| tests/run/ | roguelite-engineer | `tiers` and its checks; the tier of cards, packs and segments; each filter; plans at every tier; `RunSession.tier` saved, missing and refused; the tier 0 golden test |
| tests/theme/ | art-director | Silhouettes for every new id, inside their boxes and distinct; the marks; all 8 grounds and the feature pairs in contrast; `ground_of` |
| tests/render/ | render-engineer | Fixtures for every new tower, path, creature and boss, with no node leak; the draw order at a bridge (a walker under the deck below it, one on the deck above it); walkers hidden in tunnels and on twin steps; no slide across a jump; route lines split at twin steps; a run map's ground by its feature; the atlas budget |
| tests/ui/ | ui-engineer | The 10 tower build panel at both Fold5 sizes; tower and creature panels with the new numbers; the region reaching MapView; the tier reaching run and daily starts; the Daily button's regions line |
| tests/audio/ | audio-engineer | The six new event kinds; the new `fired` sounds |

Map rules for tests/levels/ (RULES 3.5 to 3.9, 14.2):

- Tunnels: straight runs of 1 to 4 tunnel tiles, in one row or one column, with no fork or bend: each tunnel tile has exactly two road neighbors, on opposite sides, in the line of its tunnel. At most 6 tunnel tiles a map; no tunnel tile next to a socket, across segment seams too; tunnels hold at most a quarter of the steps of any entrance's shortest route with no gates.
- Bridges: four road neighbors, so never on the map edge; at most 3 a map, with a plain road tile between two; each on the shortest route of some gate placement.
- Slides: straight runs of 2 or more, every arrow along the run; the tile an arrow points to is road; no slide is a dead end with no gates.
- Stumps: at most 2 pairs; each pair on the shortest route of some gate placement.
- Each region's levels use its own feature. Levels 5 and 6 of regions 6 to 8 may add one earlier feature, never two.
- Run segments: features only in middle segments, never in their top or bottom row, and at most one feature a segment.

A13b: the hard rules among these (a tunnel's shape, its sockets and the tile count; a bridge's four sides, its neighbors and the count; a slide's target and its run) live in MapShape (15.9). From L9 tests/levels/ calls it and keeps the rest.

The tier 0 golden test, tests/run/test_tier_zero.gd: before R6 changes any code, record with today's code and data, into tests/run/fixtures/tier0_golden.json, the plan (3.4) and the SHA-256 of `JSON.stringify(level.to_data())` for run seeds 1 to 200 and for the daily seeds of the 30 days from 2026-10-28, plus `pool()` with no unlocks and with every unlock, and `card_ids()`. Every later build gives the same at tier 0. Only a deliberate change to tier 0 runs, recorded by the DM, may record it again.

### 14.14 Owners

No new path. Every new file goes under a path its owner already holds (section 1). The untracked prototypes/expansion/ holds the art director's concept scripts, which EXPANSION_LOOK.md says are not committed. It is the DM's to keep out of git or delete, as prototypes/theme/ was.

## 15. Change block A13: the second expansion, regions 9 to 16

Bart asked on 2026-12-02 (CLAUDE.md, the three lines of that day) for:

- regions 9 to 16, each with 2 new towers, new creatures, longer maps and more difficulty;
- 6 tiers for every tower in regions 9 to 16;
- an Advanced run;
- a score on every won level, with the best kept;
- a drawn campaign map;
- a map maker;
- a scoreboard for each of campaign, roguelite, daily and custom maps, on this phone only;
- towers that creatures can damage in regions 9 to 16.

The game designers wrote docs/design/EXPANSION2.md (G8, whose contract requests A13c settles in 15.19 to 15.25), PROGRESSION.md (G9) and CUSTOM_MAPS.md (G10, whose contract requests A13b settles in 15.9), all drafts for Bart. RULES.md takes each in once it is approved (G12 and G11 in 15.18). RULES.md wins on every rule, as everywhere in this contract. A13d (15.26), A13e (15.27), A13f (15.28) and A13g (15.29) record the contract requests of the build itself.

This block holds the contract changes. It does not wait for the design numbers: it fixes shapes, ids, limits, classes, signals and save fields. Where a design detail is still open, it names an assumption and leaves a hook, marked **(assumption)**. G12 and G11 confirm each one or send a contract change request through the DM. A choice the architect made where the brief and the designs are silent is marked **(architect)**. Bart has not seen these yet. "PROGRESSION 3.2" means section 3.2 of PROGRESSION.md. Where this block differs from sections 1 to 14 it wins, and those sections point here with "A13". The build plan is 15.18.

### 15.1 Ids (2.2)

| Kind | Ids |
|---|---|
| Towers, tier 3 paths, creatures, bosses, regions | The EXPANSION2.md name in id form, as 2.2 says. Bart approved the names on 2026-12-03 (CLAUDE.md). An id is fixed when its region's data lands (E{r}.1 in 15.18), and it stays if the name changes later, as `prize_pumpkin` did. |
| Levels | `r9_l1` to `r16_l6` |
| Cards | `tower_` plus the tower id, and each perk's RULES name in id form |
| Custom maps | `map_1` to `map_50` (15.9). Players never see them. |

Tiers 4 to 6 have no ids and no names (PROGRESSION 1.1). They belong to their tier 3 path, and the UI writes "Tier 5: Quickshot".

### 15.2 Six tiers (2.6, 2.7, 2.8, 3.1)

towers.json (game-designer): each path in `specs` may hold `high_tiers`, exactly 3 stat blocks: tiers 4, 5 and 6 on that path, in that order. The numbers below are placeholders.

```json
{"id": "quickshot", "name": "Quickshot", "info": "Fires twice as fast.",
 "cost": 200, "reach": 300, "hits": "both", "damage": 8, "reload_ms": 200,
 "high_tiers": [
   {"cost": 250, "reach": 300, "hits": "both", "damage": 10, "reload_ms": 200},
   {"cost": 300, "reach": 350, "hits": "both", "damage": 12, "reload_ms": 150},
   {"cost": 400, "reach": 350, "hits": "both", "damage": 15, "reload_ms": 150}
 ]}
```

- Both paths of a tower hold `high_tiers`, or neither, so a tower has 3 tiers or 6. Each block follows its kind's stat block rules (2.6, 14.4), and `cost` is the price of that step. The rule that `pulse`, `line` and `lure_ms` are on every block or on none (14.4) covers these blocks too.
- Every tower has tiers 4 to 6 (PROGRESSION 1.1). So E9.1 gives `high_tiers` to the 10 towers of regions 1 to 8, and every new tower has them from the start.

The level's top tier **(architect: in the level, not in campaign.json or rules.json, because a saved battle holds its level, so a resumed game keeps its top tier)**. LevelData gains the optional key `top_tier`, 3 to 6, default 3. EXPANSION2 8.2, as the DM settled it on 2026-12-03, gives 4 on 9-1 and 9-2, 5 on 9-3 to 9-5, and 6 from 9-6 on (PROGRESSION 1.2 had 6 from 9-5). Regions 1 to 8 leave it out. `LevelData.to_data()` writes the key only when it is not 3, so regions 1 to 8, normal run maps and the tier 0 golden hashes do not change by a byte.

```gdscript
# TowerType (sim-engineer)
func top_tier() -> int                                 # 3, or 6 when its paths hold high_tiers
func stats(tier: int, spec: int) -> TowerStats         # tier 1 or 2 with spec -1; tier 3 to top_tier() with spec 0 or 1; else null
# TowerState
var tier: int                                          # 1 to 6
var spec: int                                          # -1 below tier 3; 0 or 1 from tier 3 on, kept by every later upgrade
# LevelData
var top_tier: int                                      # 3 to 6
```

Battle:

- A tower's full top is 3 on a level whose `top_tier` is 3, and `type.top_tier()` on any other level. The cap is the level's `top_tier`, lowered by a Twist's `tier_cap`.
- `upgrade_tower(cell, spec)`: spec 0 or 1 only on the step from tier 2 to 3. Every other step takes -1 and keeps the tower's spec. Refusals, in this order: `&"top_tier"` at the full top; `&"tier_cap"` when the next tier is above the cap; then the rest as today. So on a top tier of 3 every refusal is what it is today, a tower at 4 on a level whose top tier is 4 gets `&"tier_cap"`, and the UI's sentences follow (PROGRESSION 1.9): "Fully upgraded." for `top_tier`, and "At the tier cap. This level stops towers at tier 4." for `tier_cap`.
- `upgrade_options(cell)`: at tier 1, one entry with spec -1; at tier 2, the two paths; from tier 3 up, one entry with spec -1 for the next tier on the same path, or none at the full top. An entry above the cap carries `&"tier_cap"` as its refusal, as today.
- `stars_possible()` and `loses_star3(&"upgrade", &"", tier)` take any tier up to 6.
- Loading (5.6): `tier` 1 to the cap and to the full top; spec as above; `record.max_tier` 0 to the level's top tier. The kept effect ceilings of 5.6 cover the high tier blocks, as they cover every stat block.

Limits: star3 `tier_at_most` takes 1 to one below the level's `top_tier`, so 1 or 2 on regions 1 to 8 as today (`LevelData.check`). The Twist effect `tier_cap` takes 1 to 5. The sentences of 2.7: at 1 "Upgrade no towers.", from 2 to 5 "No tower above tier N.".

### 15.3 Taller maps: data and sim (2.3, 2.4, 3.1; sim-engineer)

- `Sim.MAP_ROWS_MAX` becomes 20 **(architect: a far bound; EXPANSION2.md picks each map's height within it)**. Maps stay 7 columns wide. Every check that reads it follows: the grid, `fixed_gates` cells and run.json `rows`. Run maps keep their heights, because run.json does not change.
- `LevelData.MAX_SPOTS` becomes 32, so a tall map can hold more build spots. Sockets stay at most 8, and entrances at most 4.
- Positions stay below 400,000 sub-units, where 3.1 said 300,000. Every product of 3.1 and 14.5 stays below 10^14, the line method's largest at about 8.4 * 10^13, far below 2^62.
- Nodes (14.3) are still `rows * 7` plus the bridges. One search covers at most 140 cells and the bridges.
- The 13 row rule of 2.4 and 2.9 (a 13 row map's bottom row is scenery only) stays for 13 row maps, custom maps included (15.9). Maps of 14 rows or more scroll (15.4), so they have no such rule.

### 15.4 Taller maps on screen (7.4; ui-engineer for the screen, render-engineer for the map view)

**(architect)** A map of 13 rows or fewer is sized as 7.4 says and looks and behaves exactly as today: it never scrolls. A taller map takes the cell a 13 row map would get (`Layout.FIT_ROWS`, 13), raised to at least `Layout.MIN_TOUCH` (160 px) where the slot's width allows. It fills its slot and scrolls up and down. So a tall map's cells are 154 px on the Fold5 cover (49 dp; the width allows no more), about 167 px on the inner screen in landscape (58 dp), 154 px on a 20:9 phone (58 dp) and 160 px on a 16:9 phone (49 dp). That is at least 48 dp on every screen in 7.4's table. A 13 row map on a 16:9 phone stays at 44 dp, as 7.4 accepted.

- **MapScroll** (src/ui/map_scroll.gd, ui-engineer, internal to src/ui/) is a pure RefCounted that holds the scroll. Its range runs from 0, with row 0 at the top of the slot, to the map's height plus the bottom room less the slot's height. The bottom room is 0 in landscape. In portrait it is what the foot of the screen can cover, so the last row can rise above it: the dock's folded strip and its gap; plus the Repair all bar on a level with `tower_damage` (U12a); plus the hint banner and its gap on a level with a hint, or in a Twist, whose rule shows in the same banner (U15, A13e). Each part is fixed for the level, so the range never changes when the bar or the banner comes and goes. For a map of 13 rows or fewer the range is 0. It keeps the offset in rows, so after a resize the same rows stay in view, clamped. The map editor does not use it: custom maps have at most 13 rows and never scroll (15.9, A13b).
- **Input.** A finger that moves 24 px (`TapButton.DEADZONE`) or more scrolls the map up and down, following the finger 1:1. The exception is a finger that went down on a socket where a gate drag can begin in a build phase: that stays a gate drag (`_maybe_begin_drag`). A finger that lifts within 24 px taps, as today, so tap to build does not change. No fling and no sideways scroll.
- **The view never moves on its own** and follows no creature. Two exceptions. The sheet pan of today (the selected cell stays above an open sheet) adds to the scroll and goes back when the sheet closes. At a level's first start, the hint's cell, if it has one, is scrolled into view.
- A level, fresh or resumed, opens with row 0 at the top of the slot.
- Route lines, range rings, the selection, the hint mark and creature taps live in the map's own space, so they scroll with it. `MapView.cell_at()` and `enemy_at()` already read the global transform.
- **The dock** (portrait). There is never room under a map that scrolls, so by 7.4's rule every build phase starts with the preview folded into its strip, and a tap opens it over the map as today. The hint goes to the top of the dock (7.4's choices 1 and 3), never over map rows, because rows move. For a map that scrolls, 7.4's promise of what stays in sight becomes: every cell can be scrolled fully into view between the HUD and the dock, the hint banner and the Repair all bar included when they show (A13e).
- **Folding**, or any resize during a wave, pauses as 7.5 says. `apply_layout` sets the scroll up again on the same rows, clamped.
- A gate goes only onto a socket in view: scroll first, then drag or tap.
- BattleScreen moves the map through the position it already sets for the sheet pan (`map_view.position`), so a scroll redraws nothing. The map area clips: nothing of the map draws over the HUD, the camera cutout or the side column.
- **MapView** (render-engineer): `fit(rect)` does not change. BattleScreen passes the whole map's rect at the cell size above. MapGround keeps its texture within 4096 texels on each side, lowering its bake scale in steps of 0.25 as MapAtlas does (14.10); a 20 row ground at the inner screen's scale is about 3,600 texels tall. No MapView node escapes its parent's clip: no CanvasLayer and no top level node.
- **Landscape**: the map fills the slot's height and scrolls the same way. The side column does not change.

### 15.5 Tower damage (2.4, 2.6, 3.1)

EXPANSION2 5 designs this, and A13c settles it against EXPANSION2 14.1 (15.19). S14 builds this section, except bursts (S19) and decoys and thorns (S17), which come with their regions (15.18). Each rule names the step that adds what it reads, when that is not S14.

**The switch.** LevelData gains the optional key `tower_damage`, true or false, default false, written by `to_data()` only when true. When it is false nothing in this section happens: no creature attacks towers or bursts, and none of its keys is saved. Following PROGRESSION 3.4, tower damage comes with the creatures that cause it: a level, run map or custom map has `tower_damage` exactly when some creature it can bring hurts towers, which `Catalog.hurts_towers()` says for each creature, counting what it summons, splits into or releases.

- Campaign levels: the level designer sets it, and tests/levels/ checks the rule above. EXPANSION2 8.3 puts it on every level from 9-4 on.
- Advanced run maps: MapAssembler sets it (15.7).
- Custom maps: `CustomMap.level_data(catalog)` sets it (15.9).
- `RunData.check` refuses a creature or boss of tiers 0 to `NORMAL_TIERS` that hurts towers (15.7). So regions 1 to 8, normal runs and the daily never have it, as Bart asked. The two run clauses need `hurts_towers()`, so they land with R7 when S14 is in, and otherwise with E9.1's roguelite part, before any data hurts towers.

**Data** (game-designer; the sim-engineer checks it):

- towers.json: `health`, 1 to 100,000, on every stat block of a tower or on none, and on every block of a `decoy` (15.21). EXPANSION2 5.3: 100 at every tier, more for the Gingerbread House. A level with `tower_damage` offers only towers with `health` (`LevelData.check`). In such a battle, `add_effects` refuses an `add_tower` for a tower without it (`&"bad_effect"`).
- enemies.json, optional (EXPANSION2 5.2, 7.3):

| Field | Limits | Meaning |
|---|---|---|
| tower_attack | `damage` 1 to 100,000; `reach` 1 to 1,000, in the units of tower reach; `every_ms` 50 to 600,000, a multiple of 50; `pick` `"nearest"`, `"costly"` or `"all"` | It attacks towers within `reach` of its center, on its timer (below) |
| burst | `damage` 1 to 100,000; `reach` 1 to 1,000 | When it is defeated, every working tower within `reach` takes `damage` (S19) |

- rules.json: `repair_pct`, 0 to 1,000 (EXPANSION2 5.5: 40).

**The rules** (EXPANSION2 5.2 to 5.6):

- **Health.** A tower is built with the full health of its tier. When its max health changes, by an upgrade or a card, the damage taken stays: health becomes the new max less the damage, at least 1 **(architect: only a card that lowers health could take it lower)**. A knocked out tower stays at 0.
- **Nothing scales.** Attack and burst damage are the same at every wave strength, and so is tower health. A hit takes its `damage` off a tower's health, never below 0. Working means not knocked out.
- **Reach** runs from the creature's center to the tower's cell center, compared squared: within reach is a squared distance of at most `(reach * 200)^2` sub-units.
- **Picks.** `nearest`: the working tower nearest the creature within reach, a tie to the first in spot order. `costly`: the working tower within reach with the most `spent_now + spent_before`, then the nearer, then spot order. `all`: every working tower within reach, in spot order. A `nearest` or `costly` pick takes a working `decoy` within reach first: the nearest one, a tie to spot order (S17).
- **The attack timer.** `EnemyState.attack_left`, in 1/100 ms, starts at `every_ms * 100` when the creature appears. In step 2(i) (15.22) of every tick, that one included, each creature with `tower_attack`, in id order, runs it down by `50 * (100 - slow_pct)`, as a breaker's timer runs (RULES 7.7), unless it is napping, held (S19) or hovering (S21). So with no slow the first attack comes in its `every_ms / 50`th tick. At 0 or less it adds `every_ms * 100`, so between ticks it is 1 to `every_ms * 100`, and a creature attacks at most once a tick. Then it attacks, unless it is out of reach or hushed (S22): then that attack is lost. A hushed one sends `hushed` only when the attack would have hit a tower (A13e). An attack with no tower within reach does nothing. Drums and stones never speed the timer.
- **Knocked out**, not destroyed. At 0 health a tower is knocked out at once: the `knocked_out` event, its build up and growth go to 0 (15.22), and the Bakery boosts, and from S20 the sturdy gates, are worked out again. It stays on its spot and still counts for every star rule. It does nothing: no shot, ring, boost, mend, hold, hush, crow, vane bend, sturdy gate or Well bonus, and as a decoy it draws no attack. It gets no boost, is never picked by an attack, and is never mended. Its reload timer waits. It can be repaired, sold and aimed. Upgrading it is refused with `&"knocked_out"`, which comes before `&"top_tier"`. The UI says "Repair it first."
- **Repair.** `repair_tower(cell)` works only in BUILD, and repairs fully. Its price is `repair_cost(cell)`: `(spent_now + spent_before) * repair_pct * (max health - health)` over `100 * max health`, rounded up, and 0 at full health. So a tower with more gold in it costs more to repair (PROGRESSION 1.7). The product stays below 2 * 10^18: the spent gold below 2 * 10^9, `repair_pct` at most 1,000 and max health at most `MAX_TOWER_STAT`. The price is not added to `spent_now` or `spent_before`, so refunds do not change. The score counts damage once: as the gold a repair took, or as a damaged tower's lower sell value (15.6). Repairing a knocked out tower works the boosts and the sturdy gates out again. Refusals, in this order: `&"over"`, `&"no_tower"`, `&"not_damaged"`, `&"repairs_locked"` (outside BUILD, paused or not; the UI says "Repairs wait until the wave is over."), `&"too_poor"`.
- **Repair all.** `repair_all()` repairs every damaged tower, knocked out ones included, all or nothing, for `repair_all_cost()`, the sum of their `repair_cost`. Refusals, in this order: `&"over"`, `&"not_damaged"` (no tower is damaged), `&"repairs_locked"`, `&"too_poor"`. It sends one `repaired` for each tower, in spot order.
- **Selling.** `sell_value(cell)` is today's refund less `repair_cost(cell)`, never below 0. So it pays what repairing and then selling would.
- **Nothing repairs by itself.** A build phase repairs nothing.
- **Bursts** (S19). In the defeats step, after its bounty, a defeated creature with `burst` sends `burst` and hits every working tower within the burst's reach, in spot order, unless it is hushed: then nothing lands, and `hushed` is sent in place of `burst`, whether or not a tower is in reach (A13e). A creature that naps, leaks or goes home does not burst. Bursts give no thorns.
- **Decoys and thorns** (S17): 15.22.

```gdscript
# TowerStats
var health: int                                        # 0 when the tower has none
# TowerState
var health: int                                        # with tower_damage: 0 (knocked out) to its max health; otherwise 0 and unused
var knocked_out: bool                                  # worked out: tower_damage is on and health is 0
# EnemyType
var tower_attack: Dictionary                           # {"damage": int, "reach": int, "every_ms": int, "pick": StringName}; {} for none
var burst: Dictionary                                  # {"damage": int, "reach": int}; {} for none (S19)
# EnemyState
var attack_left: int                                   # 1/100 ms to its next attack; saved with tower_damage (15.23)
# Catalog
func hurts_towers(id: StringName) -> bool              # the creature, or one it summons, splits into or releases, has tower_attack
                                                       # or (from S19) burst; each id looked at once; false for an unknown id
# Battle
func repair_tower(cell: Vector2i) -> StringName
func repair_cost(cell: Vector2i) -> int                # 0 at full health, with no tower, or without tower_damage
func repair_all() -> StringName
func repair_all_cost() -> int                          # the sum of repair_cost over every tower; 0 when none is damaged
```

- **Events:** `&"tower_hit"` with `cell: Vector2i`, `tower: StringName` (the type id of the tower hit, A13d), `id: int` (the creature), `enemy: StringName`, `damage: int` (the health lost) and `health: int` (what is left), for an attack or a burst; `&"knocked_out"` with `cell` and `tower: StringName`; `&"repaired"` with `cell`, `tower` and `gold: int`. 15.23 lists the rest of A13c's events.
- **Queries:** the tower numbers (`numbers`, `before`, `after` and `tower_numbers`) add `max_health`, the stat block's `health`. `tower_numbers(cell)` also adds `health` (now), `repair` (the price now) and `knocked_out`, 0 or false without `tower_damage`. The UI shows health only when `battle.level.tower_damage` is true.
- **Refusals** (3.1) add `&"not_damaged"`, `&"knocked_out"` and `&"repairs_locked"`.
- **Saves:** with `tower_damage`, every tower saves `health` (0 to its max) and every creature with `tower_attack` saves `attack_left` (1 to `every_ms * 100`). Both are required there and refused in any other battle, the exact key rule of 14.7. A save from before A13 has no `tower_damage`, so it loads unchanged.
- **Cost:** an attack loops over the towers, at most 32. A crowded wave makes a few hundred checks a tick, and a tampered save at most 4,000 times 32, so no new ceiling is needed.

### 15.6 The score (3.1)

The rule is PROGRESSION 2.2: lives left times a life's value, plus the gold held, plus what selling every tower would pay, halved on Relaxed.

- Computed in the sim **(architect)**: `Battle.score() -> int`. It is 0 unless the battle is WON. Then:
  - `life` is the level file's Normal `start_gold` times `score_life_pct` over 100, rounded down, whatever a Twist or Relaxed did to the battle's own gold;
  - the score is `lives * life + gold`, plus `sell_value()` of every tower, damaged ones at their damaged value;
  - on Relaxed, that times `score_relaxed_pct` over 100, rounded down;
  - it is never above `Battle.SCORE_MAX`, 99,999,999 (PROGRESSION 2.5), so play never makes a best that a save refuses.
- Integers only and no clock, so the same commands always give the same score, a game saved and loaded mid-wave included, and the bots can measure it.
- `Battle.result()` adds `"score": int`, `"score_life": int` (a life's value) and `"score_worth": int` (the gold plus the towers' sell values, before any halving), so the end panel can write "14 lives at 130 each, plus 2,680 in gold and towers." without working anything out itself. All three are 0 unless the battle is WON, as `score()` is (A13d).
- rules.json gains `score_life_pct`, 1 to 1,000 (PROGRESSION: 20, a fifth of the starting gold), and `score_relaxed_pct`, 1 to 100 (PROGRESSION: 50). They are required like every rules key, so the DM lands them with S14's code as one step.
- **Who scores** (PROGRESSION 2.1, 2.5): every win of a campaign level or of a Twist, on Normal or Relaxed. Each level keeps one best and each Twist its own, and a best only goes up. Runs and dailies have no score; their boards rank results (15.8). Custom maps score by the same rule (15.9).
- The end panel reads the result and the best from before this win, which the App passes in, and writes the lines of PROGRESSION 2.6. The level card shows the level's best and its Twist's best. Both come from `Scores` (15.8).

### 15.7 The Advanced run (2.10, 3.4; roguelite-engineer, with the App by the ui-engineer)

run.json gains an optional key, `advanced`. The values are PROGRESSION 3's, as the region 9 tuning (E9.3) set them:

```json
"advanced": {"level": "r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 175, "start_gold": 650}
```

In data/runs/run.json the block also holds `boss_pct` (A13f, 15.24) and `strength_pct_by_tier` (A13g, 15.29).

| Key | Limits | Meaning |
|---|---|---|
| level | a campaign level id (GameData checks it) | Advanced runs exist once it is cleared |
| window_s | 60 to 86,400 | How long after a counted run's end the offer stays open |
| slack_s | 0 to 3,600 | How far the clock may step back and the offer still be open |
| min_waves | 0 to 18 | A run counts for the offer only if it cleared this many waves |
| strength_pct | 100 to 1,000 | Every wave's strength times this over 100, rounded half up, boss waves included, in a run whose tier has no entry in `strength_pct_by_tier` (A13g). `RunData.check`: every wave stays at 1,000 or below, over the band 6 packs of every tier, those of tiers with an entry included. |
| start_gold | 0 to 100,000, a multiple of 10 | Normal starting gold. Relaxed follows `relaxed_gold_pct`, as for any level. |
| boss_pct | optional (A13f): boss ids to whole numbers, 100 to 1,000 | That boss's wave 18 in an Advanced run, times this over 100 after the tier's percent (`strength_pct`, or the tier's entry in `strength_pct_by_tier`), at most 1,000 (15.24) |
| strength_pct_by_tier | optional (A13g): tier numbers as strings, `"5"` to the number of tiers run.json lists, to whole numbers, 100 to 1,000 | An Advanced run of that tier takes this in place of `strength_pct`, for every strength. A tier with no entry takes `strength_pct`. `RunData.check`: every wave a run of that tier can meet stays at 1,000 or below before `boss_pct` (15.29). |

- Without the key, no Advanced run is offered. It lands with E9.1, beside r9_l6, so every build before that ships with runs as they are today.
- `RunData.check` adds: no creature or boss of tiers 0 to `NORMAL_TIERS` hurts towers (`Catalog.hurts_towers()`, 15.5); and when the `advanced` key is there, every tower a run can hold (run.json `towers`, and the tower of every tower card) has 6 tiers and `health`. So R7 can land before E9.1 with no data change.

**Tiers.** `RunData.MAX_TIERS` becomes 12: tiers 5 to 12 are regions 9 to 16, added at E9.1 to E16.1 in the shape of 14.8. `RunData.NORMAL_TIERS` is 4. Normal runs and the daily use at most tier 4, so nothing of regions 9 to 16 reaches them (Bart; PROGRESSION 3.3). `DailyRecord` checks its `tier` against `NORMAL_TIERS`, which is 4 as before. An Advanced run uses the player's whole tier, so tiers 5 to 12 as their regions are cleared, with their towers, creatures, bosses, cards and features.

**The clock and the offer** (PROGRESSION 3.1, 3.2):

- `App.clock_source: Callable`. Empty means `int(Time.get_unix_time_from_system())`, whole seconds since 1970. Tests put a stand-in here, as for `date_source`. src/save/ and src/run/ never read the clock; they take `now`.
- `Scores.last_run_end` (15.8) is the end of the last counted run, 0 for none. A run counts when it is a normal or Advanced run, not the daily, that cleared at least `min_waves` waves, and it ends when it is won, lost, abandoned, restarted or started over. Without the `advanced` key no run counts, since there is no offer to open.
- The offer is open when `game.run.advanced` is not empty, `progress.cleared(advanced.level)`, and `scores.advanced_open(now, window_s, slack_s)`: `last_run_end` is above 0 and `now - last_run_end` runs from `-slack_s` to `window_s`. A clock moved back further, a time past the window, or no record means closed. The next counted run writes the time again, so a wrong clock heals after one run.
- The run card checks once, when it opens, and the offer holds until the player leaves the card (PROGRESSION 3.2). A saved Advanced run resumes at any time: the offer only gates a new start.

**Starting one** (App, 3.6 step 3):

- Tier: an Advanced run takes `clampi(progress.tier(game), 0, game.run.tiers.size())`. A normal run and the daily also take at most `RunData.NORMAL_TIERS`. For an Advanced run the tier also picks the strength percent, which MapAssembler reads through `RunData.advanced_strength_pct(tier)` (A13g, 15.29).
- Pool: `game.run.pool(progress.unlock_counters(), tier)`, as 14.8.
- `RunSession.start(seed, "", relaxed, pool, game.run, game.catalog, tier, true)`. Normal and Relaxed both work, as for any run.
- Restart from Pause starts a new Advanced run on the same difficulty, whether or not the offer is still open **(architect: Restart repeats the game it ends)**.

```gdscript
# RunData
const MAX_TIERS: int = 12
const NORMAL_TIERS: int = 4
var advanced: Dictionary                               # the run.json key as checked plain data; {} without it. A13f keeps
                                                       # boss_pct apart (15.24), and A13g strength_pct_by_tier (15.29)
# MapAssembler
static func assemble(run_seed: int, data: RunData, catalog: Catalog, tier: int = 0, advanced: bool = false) -> LevelData
    # The same plan as a normal run's. Advanced: every strength times the tier's percent (rounded half up), which is
    # strength_pct unless strength_pct_by_tier has the tier (A13g, 15.29), start_gold from the key, "top_tier": 6, and
    # "tower_damage": true when a creature or boss of the run's tiers 0 to tier hurts towers (Catalog.hurts_towers());
    # from tier 5, band 3 draws only packs that hurt towers (A13c, 15.24; band 3 per RULES 14.3).
    # A13f: wave 18 also times its boss's boss_pct, at most 1,000 (15.24)
static func plan(run_seed: int, data: RunData, tier: int = 0, advanced: bool = false) -> Dictionary
    # assemble()'s picks (3.4). advanced changes only band 3's draw from tier 5 (15.24)
static func build(data: RunData, catalog: Catalog, top_id: StringName, middle_id: StringName, bottom_id: StringName, pack_ids: Array[StringName], advanced: bool = false, tier: int = 0) -> LevelData
    # assemble()'s level for these picks. advanced: the strengths, boss_pct, start_gold, top_tier and tower_damage
    # above; null without data.advanced. tier decides tower_damage and (A13g) the strengths' percent, so it matters
    # only with advanced
# RunSession
static func start(run_seed: int, day: String, relaxed: bool, pool: Array[StringName], data: RunData, catalog: Catalog, tier: int = 0, advanced: bool = false) -> RunSession
    # also null for an Advanced run with a day or without data.advanced, and for a normal run or daily above NORMAL_TIERS
var advanced: bool                                     # saved
```

- `to_data()` writes `"advanced": true` only when it is true. `from_data` reads it as optional, false when missing, and refuses: an Advanced run with a day, or with no `advanced` key in the run data, or whose level's `top_tier` is not 6; a normal run or daily whose level's `top_tier` is not 3 or that has `tower_damage`, or whose tier is above `NORMAL_TIERS`.
- Records: Advanced runs keep their own list on the roguelite board (15.8), and they count for the unlock counters like any run (PROGRESSION 3.6).
- The Continue card says "Advanced run. Wave 3 of 18." The daily is never Advanced.

### 15.8 Scores and scoreboards: scores.json (3.5, 5; sim-engineer)

**(architect)** Every new record lives in a new file, scores.json, not in new keys of progress.json, for three reasons. progress.json, which holds every star, keeps its shape and needs no migration. A damaged scores.json loses only scores. An older build never reads or rewrites it.

```json
{"format": 1,
 "levels": {"r1_l1": 1633, "r3_l6": 4500},
 "twists": {"r1_l1": 1210},
 "runs": [{"won": true, "waves": 18, "lives": 14, "relaxed": false, "day": "2026-12-02"}],
 "runs_advanced": [],
 "days": [{"day": "2026-12-02", "won": false, "waves": 9, "lives": 0}],
 "last_run_end": 1796256000}
```

- `levels` and `twists`: the best score of each level and of each level's Twist (15.6). At most 256 entries each, keys in id form, values 0 to `Battle.SCORE_MAX`. A bad entry is dropped, so that level has no best. Unknown but well formed ids are kept, as Progress keeps them.
- `runs` and `runs_advanced`: the 10 best normal and Advanced runs, best first. Each entry is exactly `won`, `waves` and `lives` (0 to 1,000), `relaxed`, and `day` (`""` or a day key: the phone's date when the run ended). The order is PROGRESSION 5.3's: a win beats a loss; between wins, more lives, where Relaxed lives count half, rounded down; between losses, more waves; a tie keeps the earlier result above.
- `days`: the daily's best result of each day played, newest first, at most 30, one entry per day: `day` (a day key), `won`, `waves` and `lives`.
- `last_run_end`: 0 to 7,258,118,400 seconds, the start of 2200 (15.7). Out of range means 0.
- Any bad field or entry falls back to its default or is dropped, and unknown keys are dropped. A file at every cap stays far under its 64 KB cap (15.16).

```gdscript
class_name Scores extends RefCounted                   # src/save/scores.gd (sim-engineer)
const FORMAT: int = 1
const MAX_ENTRIES: int = 256                           # each of levels and twists
const MAX_RUNS: int = 10                               # each of runs and runs_advanced
const MAX_DAYS: int = 30
const TIME_MAX: int = 7258118400
var levels: Dictionary[StringName, int]
var twists: Dictionary[StringName, int]
var runs: Array[Dictionary]                            # {"won": bool, "waves": int, "lives": int, "relaxed": bool, "day": String}, best first
var runs_advanced: Array[Dictionary]
var days: Array[Dictionary]                            # {"day": String, "won": bool, "waves": int, "lives": int}, newest first
var last_run_end: int
func best(id: StringName, twist: bool) -> int          # -1 for none
func record_level(id: StringName, twist: bool, score: int) -> void   # keeps the larger
func record_run(result: Dictionary, relaxed: bool, advanced: bool, day: String) -> int
                                                       # result: RunSession.result(). The rank it took, 1 to 10, or 0 when it did not
                                                       # make the list. The end panel's "Your 3rd best run." comes from this.
func record_day(day: String, result: Dictionary) -> void   # the same day keeps the better by Daily.is_better; newest
                                                       # first, and past 30 the oldest day drops
func end_run(now: int) -> void                         # last_run_end = now; a value outside 1 to TIME_MAX is not kept
func advanced_open(now: int, window_s: int, slack_s: int) -> bool   # 15.7
func total(game: GameData) -> int                      # the sum of the level bests over the campaign's levels; Twists are not added
func to_data() -> Dictionary
static func from_data(data: Variant) -> Scores
# SaveStore
func load_scores() -> Scores
func save_scores(scores: Scores) -> bool
```

**The four boards** are one ScoreScreen (ui-engineer, internal to src/ui/), opened by Scores on the mode screen, with the tabs, lines and strings of PROGRESSION 5:

- Campaign: the total and stars; each opened region with its score and stars; each opened level's best, and its Twist's best under it. Twists are not added to any total.
- Roguelite: "Runs" and "Advanced runs", the second once 9-6 is cleared (PROGRESSION 5.3, RULES 9.8). The tab shows once runs are open.
- Daily: `days`, and the streak from daily.json (`Daily.shown_streak`).
- My maps: each custom map's name and best, in the order of the map list (15.9), once the map maker is open (`runs_open`, CUSTOM_MAPS 1.1). No total.

**Migration.** Nothing is rewritten and nothing is lost. With no scores.json the boards start empty. Wins and runs from before this update have no score or list entry, and PROGRESSION 2.5 and 5.3 say so to the player. progress.json and daily.json keep their shapes and go on feeding the stars, counters, unlocks and the Daily button. At launch, when daily.json holds a best, the App calls `scores.record_day(record.day, record.best)`, so the day already played shows on the board. That is safe to repeat.

**Recording** (3.6 step 5), then `save_scores`:

- A won campaign level or Twist: `record_level` with the result's score. The App reads `best()` first, for the end panel.
- Every end of a normal or Advanced run: `record_run`, and `end_run(now)` when the run counts (15.7).
- Every end of a daily: `record_day(run.day, result)`, beside `DailyRecord.record_finish`.
- A won custom map: its own best, in its map file through `save_map`, not in scores.json, and only while the map still matches the battle (15.9).

### 15.9 Custom maps (3.5, 5)

A custom map is made of the level shape's own keys (2.4), so it becomes a level by adding fixed keys. `LevelData.check`, `Battle` and everything after them run it unchanged. docs/design/CUSTOM_MAPS.md gives the player's rules: the editor, waves, setup, checks, play and every string. This section is their contract, as A13b settled it on 2026-12-03. The answers to CUSTOM_MAPS 10 close this section.

```json
{"format": 1, "id": "map_3", "name": "Two Hills",
 "grid": ["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."],
 "start_gold": 300, "gates": 1, "top_tier": 3, "towers": ["sling_post", "pumpkin_catapult"],
 "waves": [{"strength": 100, "groups": [{"enemy": "scamp", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1500}]}],
 "best": 2750}
```

- `level_data(catalog)` adds `"format": 1`, `"id"` (the map's id, or `"map_0"` for a map never saved, which no saved game accepts), `"name"`, `"strength": 100`, `"star3": {"kind": "no_lives_lost"}` and `"top_tier"` when it is above 3. From S14 it also adds `"tower_damage": true` when a creature its waves bring hurts towers (`Catalog.hurts_towers()`, which counts what creatures summon, split into or release, and bursts; 15.5). No hint and no Twist. `star3` is there only because the level shape needs it, as on a run map: custom maps have no stars.
- Played on Normal only: 20 lives (rules.json `start_lives`) and the map's gold. No Relaxed, no stars, no hint and no Twist (CUSTOM_MAPS 4.4, 6.1).
- The play content of a map is its `grid`, `start_gold`, `gates`, `top_tier`, `towers` and `waves`: everything in `to_data()` but `format`, `id`, `name` and `best`.

**The load check**, `CustomMap.from_data`, accepts a map still being made, so a map that is not yet playable is kept. All or nothing:

- `format` 1. `id` is `map_<n>`, n from 1 to `MAX_MAPS` with no leading zero (`is_map_id()`), equal to its file's name. `name` follows the name rule below.
- `grid`: `ROWS_MIN` to `ROWS_MAX` rows, 8 to 13, of 7 characters of `CHARS` (A13c). `CHARS` is format 1's own list, the grid characters before A13c, and does not follow `LevelData.GRID_CHARS`, so A13c's `H` and `S` do not widen what a format 1 map may hold (the format rule below). The editor draws the whole map, so a taller one never reaches it. Nothing else about the map is checked here: not the routes, the entrances, the home or the counts.
- `start_gold` 0 to 100,000; `gates` 0 to 3; `top_tier` 3 to 6; `towers` 0 to `LevelData.MAX_TOWER_KINDS` ids with no repeats, at every top tier. The cap of 12 above tier 3 is the play check's (`towers`, `many`), so a map saved before it still loads and can be fixed (A13d).
- `waves`: 0 to `MAX_WAVES`, each with 0 to `MAX_GROUPS` groups and a `strength` of 50 to 1,000, read as 100 when missing and always written. Each group has the shape and limits of 2.4, except `entrance`: 1 to 4 here, because a map in progress may send creatures from an entrance it does not have yet. The play check matches it to the map.
- Ids must be well formed. Unknown ones load, and the play check refuses them.
- `best`, optional: 0 to `Battle.SCORE_MAX`. Missing means none.
- Unknown keys are ignored and dropped at the next write. A later build that widens what a map may hold (more rows, a new grid character, a new key) must raise the map format, so an older build leaves such a map alone (5.2) instead of refusing it.

**The play check**, `problems(catalog, unlocked)`, gives one entry for each code that applies, in the order of the table. Empty means playable. Inside a code the cases are tried in the table's order, and the first that applies makes the entry. "First" means first in reading order on the map, by an item's first cell (rows from the top, each from the left), or first in wave order, then group order. Every entry holds every key below, unused ones at their defaults, so the UI writes CUSTOM_MAPS 5.2's message and marks without working anything out:

| Key | Type | Default and meaning |
|---|---|---|
| code | StringName | |
| case | StringName | |
| cells | Array[Vector2i] | `[]`. The cells the editor marks. |
| wave | int | 0. The wave, counted from 1. |
| entrances | Array[int] | `[]`. Entrance numbers 1 to 4 (A to D). |
| id | StringName | `&""`. A tower or creature. |
| feature | StringName | `&""`. `tunnel`, `bridge`, `slide` or `stump`. |
| count | int | 0 |
| limit | int | 0 |

| Order | Code | Case | When | Details |
|---|---|---|---|---|
| 1 | `base` | `none` | No village | |
| 1 | `base` | `many` | More than one | cells: every village |
| 2 | `entrances` | `none` | No entrance | |
| 2 | `entrances` | `edge` | An entrance off the map edge | entrances, cells: that one |
| 2 | `entrances` | `gap` | A number missing below the highest | entrances: the lowest one missing |
| 2 | `entrances` | `twice` | A number used twice | entrances: that number; cells: its entrances |
| 3 | `wide_road` | `block` | A 2 by 2 block of road | cells: its 4 tiles |
| 4 | `bottom_row` | `row` | A 13 row map whose bottom row is not all scenery (2.4) | cells: those tiles |
| 5 | `no_route` | `cut` | With no gates, an entrance with no way home. Checked only when codes 1 and 2 found nothing. | entrances, cells: every such entrance, by number |
| 6 | `spots` | `none` | No build spot | |
| 6 | `spots` | `many` | More than `LevelData.MAX_SPOTS` | count, limit |
| 7 | `sockets` | `many` | More than `LevelData.MAX_SOCKETS` | count, limit |
| 7 | `sockets` | `short` | Fewer sockets than gates | count: the sockets; limit: the gates |
| 8 | `stumps` | `lone` | A stump letter that is not there exactly twice | cells: that letter's stumps |
| 8 | `stumps` | `touch` | Twin stumps that are neighbors | cells: both |
| 9 | `tunnels` | MapShape's | The first `tunnels` entry of `MapShape.problems()` (below) | cells |
| 10 | `bridges` | MapShape's | The first `bridges` entry | cells |
| 11 | `slides` | MapShape's | The first `slides` entry | cells |
| 12 | `towers` | `none` | No tower | |
| 12 | `towers` | `locked` | A tower not in `unlocked["towers"]` | id |
| 12 | `towers` | `many` | `top_tier` above 3 and more than `MAX_HIGH_TIER_TOWERS` towers (Bart, 2026-12-03; A13d) | count: the map's towers; limit: 12 |
| 13 | `tiers` | `locked` | `top_tier` above `unlocked["top_tier"]` | count: the map's top tier; limit: the unlocked one |
| 14 | `waves` | `none` | No wave | |
| 14 | `waves` | `empty` | A wave with no group | wave |
| 14 | `waves` | `entrance` | A group from an entrance number the grid lacks | wave; entrances: that number |
| 15 | `creatures` | `locked` | A creature or boss not in `unlocked["creatures"]` | wave, id |
| 16 | `features` | `locked` | A grid character not in `unlocked["chars"]` | feature: its kind; cells: every tile of that kind |
| 17 | `limits` | `bosses` | A wave whose groups bring more than `MAX_BOSSES` bosses | wave, count, limit |
| 17 | `limits` | `creature` | A wave whose groups bring more of one creature than `WAVE_LIMITS` allows. The creatures are tried in `WAVE_LIMITS` order (`mender`, `hootling`, `mistwisp`, as CUSTOM_MAPS 5.2 lists them, then A13c's `potlid` and `drumkin`, 15.24), each through the waves in order. | wave, id, count, limit |
| 18 | `crowded` | `spawn` | A wave that spawns more than `LevelData.SPAWN_BOUND`, counted as 2.4 counts | wave, count, limit |
| 18 | `crowded` | `save` | The last step: `Battle.create` refuses the level | |
| 19 | `invalid` | `level` | The last step: `LevelData.from_data` refuses the level. A bug. | |

- **The last step** runs only when the list is still empty. It makes the level, `LevelData.from_data(level_data(catalog), catalog)`, and null gives `invalid`. Then `Battle.create(level, catalog, false, [])`, and null gives `crowded` with case `save`. So every map that passes can be played and saved.
- An id the catalog does not know (a damaged file, or a map from a newer build) is `locked` too. The UI then writes the sentence without the name.
- `no_route` and the shape checks need a level for a grid that may break the load checks. `LevelData.of_grid` gives one (below).
- Codes 9 to 11 read MapShape's entries only for `SHAPE_CODES`, in that order. A custom map holds neither `H` nor `S`, so MapShape's later codes (`hilltops`, and from S20 `stones`, 15.20) never apply to one, and the play check never reads them (A13d).
- **Names in messages come from the data** (2.1; tests/project/ suggests a check). So the `limits` lines take the creature's name instead of a fixed plural. One way to say it: "Mender: wave 4 brings 22. A wave brings at most 20." And "Each Puffball counts as 4." is built from the data, for each creature in the wave with a `split_count` **(architect; the game designer may reword them within 2.1 in G11)**. The words "bosses", "Tunnel", "Bridge", "Ice slide" and "Hollow stumps" are fixed text, as 14.1 allows.

**MapShape** holds the hard map rules of RULES 3.6 to 3.8 that `LevelData.check` leaves out (14.2). The play check and tests/levels/ share it, so each rule is written once. It is not a load check: no saved battle or run map is checked against it in play.

```gdscript
class_name MapShape extends RefCounted                 # src/sim/map_shape.gd (sim-engineer): pure, and it never routes
const MAX_TUNNEL_TILES: int = 6
const MAX_TUNNEL_RUN: int = 4
const MAX_BRIDGES: int = 3
const MIN_SLIDE_RUN: int = 2
static func problems(level: LevelData) -> Array[Dictionary]
    # every break, each {"code": StringName, "case": StringName, "cells": Array[Vector2i]}, ordered by code as in the
    # table below, then by case, then by the reading order of the first cell. Each tunnel, bridge, pair of bridges,
    # slide or run appears once for each case it breaks.
# LevelData (sim-engineer)
static func of_grid(grid: PackedStringArray) -> LevelData
    # only the grid and what it gives (rows, base, entrances, sockets, spots, hilltops), unchecked, for MapShape and
    # RoadMap on a map in progress; never played. Null unless it has Sim.MAP_ROWS_MIN to Sim.MAP_ROWS_MAX rows of 7
    # GRID_CHARS. With two homes, the first; entrances by number, each number's first cell, up to the first number missing.
```

| Code | Case | Rule | cells |
|---|---|---|---|
| `tunnels` | `shape` | Tunnel tiles joined north, south, east or west are one tunnel. It is a straight run of 1 to `MAX_TUNNEL_RUN` tiles in one row or one column, and each of its tiles has exactly two road neighbors, on opposite sides, in the line of the tunnel (RULES 3.6). | the tunnel's tiles |
| `tunnels` | `socket` | No tunnel tile is next to a socket (3.6). | the tunnel tile, then the socket |
| `tunnels` | `many` | At most `MAX_TUNNEL_TILES` tunnel tiles (3.6). | none |
| `bridges` | `sides` | Road on all four sides, so never on the map edge (3.7). | the bridge |
| `bridges` | `touch` | No two bridges are neighbors (3.7). | both bridges |
| `bridges` | `many` | At most `MAX_BRIDGES` bridges (3.7). | none |
| `slides` | `target` | The tile a slide's arrow points to is road (3.8). | the slide |
| `slides` | `run` | Slide tiles joined north, south, east or west are one run: straight, `MIN_SLIDE_RUN` or more tiles long, every arrow the same and pointing along it (3.8). | the run's tiles |

The level design guides stay in tests/levels/ only: a tunnel's share of a route, each bridge, slide and stump pair on some route, no slide a dead end, and each region's own feature. The stump rules are `LevelData.check`'s (14.2). A map feature that EXPANSION2.md adds brings its hard rules here in its own amendment (15.11).

**Unlocks** (CUSTOM_MAPS 4.7). `CustomMap.unlocked(game, progress)` reads the campaign levels that `progress.cleared()`, won on Normal or Relaxed. Twists add nothing.

- `towers`: the towers those levels offer. `creatures`: the creatures and bosses their wave groups bring. Both in campaign order of first appearance (levels in campaign order, then `towers` in file order, groups in wave order), so the pickers need no sort.
- `chars`: `PLAIN` always (scenery, road, socket, spot, entrances 1 to 4, the home), plus every group in `FEATURES` that any of those grids uses, whole: the four slide arrows together, and both stump letters together.
- `top_tier`: the highest `top_tier` among those levels, and 3 when none is higher.
- `FEATURES` lists the features the map maker offers. A feature that EXPANSION2.md adds joins it only by amendment, with a tool (CUSTOM_MAPS 4.7). A13c adds none: `H` and `S` are not in `CHARS`, so no map holds them and a level with them cannot be copied (15.20). Adding them later takes a tool, `CHARS` and a new map format.

**The editor's limits** are CustomMap constants. `problems()` checks them, except the row count, which `from_data` checks because the editor draws the whole map. So a later change to the other limits never stops a saved map from loading.

| Constant | Value | Checked by |
|---|---|---|
| `ROWS_MIN`, `ROWS_MAX` | 8 and 13 (CUSTOM_MAPS 2.2) | `from_data` |
| `MAX_WAVES` | 40, as `LevelData.MAX_WAVES` | `from_data`; `waves` for none |
| `MAX_GROUPS` | 8, as `LevelData.MAX_GROUPS` | `from_data`; `waves` for none |
| `GROUP_MAX` | 120: the most one group's stepper offers | the UI; past it, `crowded` |
| `BOSS_GROUP_MAX` | 2: a boss group holds 1 or 2 | the UI; past it, `limits` |
| `MAX_BOSSES` | 2 bosses in one wave's groups | `limits` |
| `WAVE_LIMITS` | `mender` 20, `hootling` 6 and `mistwisp` 6 in one wave; A13c adds `potlid` 6 (S18) and `drumkin` 6 (S19), 15.24 | `limits` |
| `MAX_HIGH_TIER_TOWERS` | 12 towers on a map whose `top_tier` is above 3 (Bart, 2026-12-03; A13d) | `towers` (`many`). Setup refuses a tick that would pass 12, and a step of the top tier from 3 to 4 with more than 12 ticked. |

- They count a wave's own groups, not what a boss summons or releases (CUSTOM_MAPS 3.6). Two waves at once then stay inside every save tally of 5.6 and 14.7: at most 4 bosses, so at most 4 that summon (8 allowed); 40 healers (40 allowed); and 6 Hootlings and 2 Glimmertoads a wave, so 16 that wake (40 allowed).
- A creature with no row, such as a new healer from EXPANSION2.md, is still safe: the last step's `Battle.create` refuses a map that could pass a tally, as `crowded` (`save`). EXPANSION2.md adds a row for a creature that needs a message of its own (CUSTOM_MAPS 3.6).
- The value lists of CUSTOM_MAPS 3.5 and 4.1 (strength, times, gold) are the UI's. Each sits inside the level shape's limits (2.4), so neither check needs them.
- The painting refusals of CUSTOM_MAPS 2.5 read `Sim.MAX_ENTRANCES`, `LevelData.MAX_SPOTS`, `LevelData.MAX_SOCKETS`, `MapShape.MAX_TUNNEL_TILES` and `MapShape.MAX_BRIDGES`. The letters `P` and `Q` allow two stump pairs.
- **Every custom battle can be saved.** `Battle.create` gains S7's rule for the at once tallies: it returns null for a level whose waves, each with all its groups still to come, pass the tallies of 5.6 and 14.7 (8 that summon, 40 that heal, 40 that wake, and from S18 40 that lend or drum, 15.23), counted as `Battle.from_data` counts them. So no battle starts that a save of could not load. Real levels never come near them (tests/save/).

**New maps and copies** (CUSTOM_MAPS 1.4):

- `new_map(name, unlocked)`: 11 rows of scenery; one wave at strength 100 of 6 `scamp` from entrance 1, at 0 ms, 1,500 ms apart; every unlocked tower; the unlocked top tier, or 3 when more than `MAX_HIGH_TIER_TOWERS` towers are unlocked, so a new map starts inside the cap with every tower (DM, 2026-12-03; A13d); 300 gold; 0 gates; no best; id `&""`.
- `from_level(level, name)` is Copy a level: the level's grid, starting gold, gates, top tier, towers and waves, each wave's strength written out (its own, or else the level's), and no hint, star rule or Twist. It gives null for a level of more than `ROWS_MAX` rows or with a grid character outside `PLAIN` and `FEATURES`, so the UI also uses it to pick which cleared levels to list. A level it accepts copies to a map with no problems, since clearing the level unlocked everything in it (tests/save/).
- Copy, on a map card: `from_data(map.to_data())`, then id `&""`, no best and the new name. It needs no method of its own.
- The UI picks every name by CUSTOM_MAPS 1.5: "My map N", numbered copies, and a level's name through `clean_name`. Names are unique among the player's maps, ignoring case, by the UI's rule only. `from_data` never checks it.

**The best** belongs to the play content.

- `matches(level, catalog)` is true when `LevelData.from_data(level_data(catalog), catalog)` equals `level` in every key of `to_data()` but `name`.
- **The editor** keeps a copy of the map as it was when it opened. Each write keeps that best while the play content equals the copy's, and writes no best otherwise. So any change clears the best in the file at once, and undoing every change before leaving brings it back (CUSTOM_MAPS 2.7). Play closes the editor, and it opens fresh each time, with its copy and its Undo list starting over (CUSTOM_MAPS 2.6), so an old copy never writes back an old best.
- **A win**, however the battle began (the map card, the editor's Play, Play again, Try again or Continue): the App loads the maps and takes the one with the battle's level id. Only when there is one and it `matches(battle.level, catalog)` does the App keep the larger of its best and the score, and save the map. Otherwise nothing is recorded, and the end panel shows the score with no line about the best. So a map changed by any path, or an id freed and then taken by a new map, never gets a score that was not won on it. There is no test play (CUSTOM_MAPS 6.1).
- A loss, Restart and Abandon record nothing.

**Names.** The player types them: 1 to 24 characters after cleaning. Allowed: the letters A to Z and a to z, the digits 0 to 9, the space, and `' - . , ! ?`. `clean_name(text)` drops every other character, joins runs of spaces, trims both ends and cuts to 24. The editor runs it on every edit, and `from_data` refuses a name that it would change. A name shows only as plain Label text: never BBCode, never used as a format string, never in a file name or a path. The file name comes from the id. A sentence that puts a period after a name ending in `.`, `!` or `?` leaves that period out (CUSTOM_MAPS 1.5).

**Storage** (sim-engineer):

- `user://maps/map_<n>.json`, with its `.tmp` and `.bak`, written atomically (5.3), at most 64 KB each, at most 50 maps (CUSTOM_MAPS 1.6).
- `SaveStore.load_maps()` probes only the 50 possible names and never lists the folder. Each map loads as 5.4 loads a file. A locked copy or a newer format: the map is left out and left alone, and its slot stays taken. A map whose every copy fails: left out and every copy deleted, so it never comes back and its slot frees. It never crashes. The App calls it when the map maker or ScoreScreen opens and at a custom map's win, not at launch.
- `save_map(map)`: a map with id `&""` takes the lowest n with no copy of `map_<n>` on disk, and gets that id only when the write succeeds. False when all 50 are taken, the map would not load back through `from_data`, the file is locked or the write failed.
- New map, Copy and Copy a level make nothing when `save_map` returns false, and show CUSTOM_MAPS 1.2's line, so the editor only ever holds a map with an id. A later write that fails leaves the last good copy on disk and stops nothing. A win on content that never reached the file records no best (the best, above).
- `delete_map(id)` deletes every copy.
- **When a map is written.** A new map (New map, Copy, Copy a level) at once, so it takes its slot. In the editor, after every change and every Undo, once the touch that made it ends, and again on leaving, at Play, and in `leave_app()` (focus loss, app pause and close request). And when a win raises its best. There is no Save button. Writing after every change keeps every change through a crash or a forced stop with the app in front, which brings no focus loss (section 6). A write whose text equals the last text written to that file is skipped (5.1), so a touch that changed nothing costs no write.

```gdscript
class_name CustomMap extends RefCounted                # src/save/custom_map.gd (sim-engineer)
const FORMAT: int = 1
const MAX_MAPS: int = 50
const NAME_MAX: int = 24
const ROWS_MIN: int = 8
const ROWS_MAX: int = 13
const MAX_WAVES: int = 40
const MAX_GROUPS: int = 8
const GROUP_MAX: int = 120
const BOSS_GROUP_MAX: int = 2
const MAX_BOSSES: int = 2
const MAX_HIGH_TIER_TOWERS: int = 12                   # A13d: the most towers a map offers when its top_tier is above 3
const WAVE_LIMITS: Dictionary[StringName, int] = {&"mender": 20, &"hootling": 6, &"mistwisp": 6, &"potlid": 6, &"drumkin": 6}
                                                       # A13c: potlid came with S18 and drumkin with S19, in that order
const CHARS: String = ".#Go1234BTX^v<>PQ"              # A13c: the grid characters a format 1 map may hold; never follows GRID_CHARS
const PLAIN: String = ".#Go1234B"                      # always unlocked
const FEATURES: Array[String] = ["T", "X", "^v<>", "PQ"]   # the features the map maker offers, each unlocked whole
const SHAPE_CODES: Array[StringName] = [&"tunnels", &"bridges", &"slides"]   # A13d: MapShape's codes the play check reads, in order
var id: StringName                                     # &"map_1" to &"map_50"; &"" until first saved
var name: String
var grid: PackedStringArray
var start_gold: int
var gates: int
var top_tier: int                                      # 3 to 6
var towers: Array[StringName]
var waves: Array[Dictionary]                           # the wave shape of 2.4 as plain checked data, every strength written out
var best: int                                          # the best score; -1 for none
static func new_map(name: String, unlocked: Dictionary) -> CustomMap   # CUSTOM_MAPS 1.4's defaults
static func from_level(level: LevelData, name: String) -> CustomMap    # Copy a level; null when the map maker cannot hold it
static func clean_name(text: String) -> String
static func is_map_id(value: Variant) -> bool          # A13d: a String or StringName from map_1 to map_50, no leading zero;
                                                       # from_data, SaveStore, SavedGame and the App ask it
static func unlocked(game: GameData, progress: Progress) -> Dictionary
                                                       # {"towers": Array[StringName], "creatures": Array[StringName],
                                                       # "chars": String, "top_tier": int}
func problems(catalog: Catalog, unlocked: Dictionary) -> Array[Dictionary]   # the play check; empty means playable
func level_data(catalog: Catalog) -> Dictionary        # the level shape of 2.4
func matches(level: LevelData, catalog: Catalog) -> bool   # the same play content as level
func to_data() -> Dictionary                           # best only when it is 0 or more
static func from_data(data: Variant) -> CustomMap      # null when invalid
# SaveStore
func load_maps() -> Array[CustomMap]                   # every valid map, by id number
func save_map(map: CustomMap) -> bool
func delete_map(id: StringName) -> void
```

**Playing one** (App, ui-engineer):

- The Map maker button on ModeScreen opens with the roguelite, at rules.json `run_stars` (`progress.runs_open(game)`), and shows the roguelite's locked line until then (CUSTOM_MAPS 1.1). No new key. The My maps board shows from the same moment.
- A fourth saved game, mode `custom` (`SavedGame.CUSTOM`), in game_custom.json (1 MB), so a custom battle resumes at the exact moment like the others (brief 3.10, section 6). The Continue card resumes the most recent of the four. It says "Map: ", the name of the saved battle's level, then the wave as the other modes write it, with the period rule above. `SavedGame.from_data` for `custom`: `level_id` is a map id and equals the battle's level id; `twist` is false and `run` null; the battle holds no Twist, kept or risk effects and no `wave_risk`, has `gates_added` 0 and `gates_open` false, and is not Relaxed. Its level's `top_tier` may be 3 to 6, as any level's. It is not matched to a map file, because the battle holds its level.
- Start, from the map card or the editor's Play: `problems()` is empty (Play is off otherwise), and the map is written. Then `LevelData.from_data(map.level_data(catalog), catalog)`, `Battle.create(level, catalog, false, [])`, and BattleScreen with region `&""`, so the ground follows the map's features (14.9), and with `stars_in_play` false. Starting a map while a custom game is saved asks first, and a yes ends that game, recording nothing (CUSTOM_MAPS 6.2).
- Restart in Pause, and Play again and Try again on the end panel, start a new battle on the ended battle's level. The map still holds that level, because editing a map ends its saved game first (next line).
- Editing or deleting the map of the saved custom game asks first and ends that game, recording nothing (CUSTOM_MAPS 1.4, 2.7).
- The end panel is CUSTOM_MAPS 6.3's, with the best as above.
- `leave_app()` with the editor open has the editor write its map.
- No import, no export and no sharing.

**Screens** (ui-engineer, internal to src/ui/). MapsScreen: the list of CUSTOM_MAPS 1.2, by name from A to Z ignoring case, then by id; New map; Copy a level with its list of cleared levels; and the map card of 1.3, with Play or Resume and Start over, Edit, Copy and Delete. MapEditor: CUSTOM_MAPS 2 to 5. The editor draws with `MapArt` on its own Control, with the ground `MapArt.ground_of(&"", grid)`, and needs no Battle. The render engineer builds nothing for it.

- The editor shows the whole map and never scrolls, so a drag paints (CUSTOM_MAPS 2.3). `TapButton.DEADZONE`, 24 px, divides a tap from a drag. It does not use MapScroll.
- Its cells are the battle's for that row count on that screen (7.4), so at least 48 dp on the Fold5 cover. There a 12 or 13 row map leaves only about 289 or 134 px under it (7.4), less than the tools, the status line and Play need. So the editor may float controls over the map's lowest rows, as the battle's dock does, as long as every cell the player can paint stays reachable. A 13 row map's bottom row stays empty and cannot be painted (CUSTOM_MAPS 2.2), so controls may cover it. Every control is at least `MIN_TOUCH`. Landscape puts the controls in the side column (7.4).
- The status line, What to fix and the marks come from `problems()`, run after every change, with `unlocked()` read once when the editor opens.

**A13b: the answers to CUSTOM_MAPS 10** (2026-12-03, the architect, while Bart sleeps). Each follows the designer's recommendation in CUSTOM_MAPS 9, so Bart's answers there can still change it.

| # | Request | Answer | Why |
|---|---|---|---|
| 1 | 8 to 13 rows, no scrolling, drag painting | Accepted | The editor shows the whole map. A taller map would need a later format, which this build leaves alone. |
| 2 | No Save button | Accepted, plus a write after every change | A crash or a forced stop in front brings no focus loss, and CUSTOM_MAPS 2.7 promises every change is kept. |
| 3 | Whole features and the top tier from `unlocked()` | Accepted | `PLAIN`, `FEATURES` and `top_tier`. |
| 4 | The map's `top_tier` | Accepted | 3 to 6 in the file, in `level_data()` above 3, and in the `custom` saved game. |
| 5 | Codes `tunnels`, `bridges`, `slides`, `tiers` and `limits` | Accepted | In CUSTOM_MAPS 5.2's order. The hard rules move to MapShape in src/sim/; tests/levels/ uses it from L9, and the guides stay in the tests. |
| 6 | Details for each problem | Accepted, with a new signature | One Dictionary per code, with its case and every detail. `problems()` takes the catalog and `unlocked()`, read once. |
| 7 | The editor's limits as constants | Accepted, without fixed plurals | Constants in CustomMap. 2.1 keeps creature names in the data, so the `limits` lines use the name. |
| 8 | The best stays only with its content | Accepted | The editor's write rule, and `matches()` at every win. |
| 9 | A win from the editor's Play records | Accepted | There is no test play. |
| 10 | New map defaults | Accepted | `new_map(name, unlocked)` replaces `blank(rows)`. |
| 11 | Copy a level | Accepted | `from_level(level, name)`, null for a level the map maker cannot hold. |
| 12 | Opens at `run_stars` | Accepted | `runs_open()`; no new key. |
| 13 | 20 lives | Accepted | `start_lives`; no new key. |
| 14 | Continue card, button and title | Accepted | |
| 15 | MapsScreen with Copy, Copy a level and the map card | Accepted | |
| 16 | Names unique by the UI only | Accepted | |

Two fixes of the architect's own: `level_data()` takes the catalog, which `tower_damage` needs; and a group's `entrance` loads as 1 to 4, because a map in progress may send creatures from an entrance it does not have yet.

### 15.10 Saves and migration (section 5)

New files, all in `user://`, written atomically, read through the JSON parser only, with every field checked:

| File | Holds | Written | Cap |
|---|---|---|---|
| scores.json | 15.8 | after a level, Twist, run or daily is recorded. A custom map's best is in its own file (15.9). | 64 KB |
| game_custom.json | a custom map's battle (15.9) | as the other saved games (5.1) | 1 MB |
| maps/map_1.json to maps/map_50.json | one custom map each | when it is made; in the editor after every change and Undo, on leaving it, at Play, on focus loss, app pause and close request; and when a win raises its best (15.9) | 64 KB each |

What keeps every existing save loading:

- Every format stays 1. Every new key is optional on load, with a default that means "as before": a level's `top_tier` 3 and `tower_damage` false, a run's `advanced` false.
- progress.json, daily.json and settings.json do not change.
- A saved battle from before A13 holds no `top_tier` and no `tower_damage`, so its towers load at tiers up to 3 and with no health keys. S13 records a mid-wave save with today's build before it changes any code. tests/sim/ loads it and S8's, and plays both on equal to an uninterrupted run.
- 14.7's rule still holds: A13 shortens no time and lowers no count that a saved battle is checked against.
- Downgrades: an older build never reads scores.json, maps/ or game_custom.json. It refuses and deletes a saved battle with A13 keys (a tier 4 tower, an Advanced run), as it would any invalid saved game. Accepted: Play offers no downgrade, so only a side-loaded build can do this.

### 15.11 Campaign growth and limits

| Limit | Before | A13 |
|---|---|---|
| `Sim.MAP_ROWS_MAX` | 13 | 20 (15.3) |
| `LevelData.MAX_SPOTS` | 24 | 32 |
| `LevelData.MAX_TOWER_KINDS`, the towers a level offers | 10 | 32 |
| towers.json towers | 1 to 32 | no change: 26 towers |
| enemies.json creatures and bosses | 1 to 64 | 1 to 128 |
| rules.json `region_stars` | 1 to 8 values | 1 to 16 values (E9.1 writes 16) |
| `RunData.MAX_TIERS` | 4 | 12 |
| Progress entries | 512 | no change: 96 levels and about 200 seen ids |

- The build panel offers any number of towers in a grid that scrolls with a finger drag, every button at least `MIN_TOUCH`, in both layouts at both Fold5 sizes. At most 12 towers on a level, as EXPANSION2 8.2 accepts, checked by tests/levels/, because each offered tower takes up to ten looks in the map's atlas (15.13). A custom map whose top tier is above 3 has the same cap, `CustomMap.MAX_HIGH_TIER_TOWERS` (Bart, 2026-12-03; 15.9).
- EXPANSION2.md's new creature abilities and map features are A13c (15.19 to 15.25), landed region by region by the engine steps S16 to S23 before each region's E{r}.1 (15.18). `LevelData.GRID_CHARS` and `ROAD_CHARS`, `MapArt.ROAD_CHARS`, `RunSegments.ROAD_CHARS` and `RunData.TIER_FEATURES` grow with them (15.20).
- The campaign map needs nothing new from the data (15.14).

### 15.12 Theme (3.9; art-director)

- `Silhouettes.draw_tower` draws tiers 1 to 6, with spec 0 or 1 from tier 3 on. Recommendation (PROGRESSION suggestion S1): tiers 4 to 6 are the tier 3 path's look plus a mark that grows with the tier, one to three small pennants, so each tier reads by shape and the atlas grows little. The art director's call, in docs/art/EXPANSION2_LOOK.md.
- `MARKS` adds `&"damaged"`, for a tower at half health or less, and `&"knocked_out"`. Each is a shape, never only a color. A13c adds seven more, region by region, and two overlays (15.25).
- Each region's towers, paths, creatures and bosses join Silhouettes' `TOWERS`, `SPECS`, `CREATURES` and `BOSSES`, and its ground joins MapArt's `GROUNDS`, with their Palette tokens and contrast pairs (E{r}.0).
- `MapArt.draw_ground` and the other map draws handle any grid of 8 to 20 rows of `GRID_CHARS` without an error, valid map or not, because the editor draws maps in progress.

### 15.13 Render (3.7; render-engineer)

- Taller maps: 15.4.
- The atlas holds each offered tower's looks up to its full top in that battle (15.2), within the atlas budget of 14.10. With 6 tiers on two paths a tower has up to ten looks, so the tier mark of 15.12 and the cap of 12 towers a level in 15.11 keep the sheet sharp.
- Tower damage, only in a battle with `tower_damage`: a health bar over a damaged tower, in MapStatus with the creatures' bars; the `damaged` mark at half health or less; a knocked out tower drawn dim, with the `knocked_out` mark; and small effects for `tower_hit`, `knocked_out` and `repaired`. The bar's length and the marks carry the meaning, never color alone.

### 15.14 UI and audio (3.6, 3.8)

ui-engineer:

- **The campaign map** (U10, which the DM's brief called task U7; in the working tree on 2026-12-02). `CampaignMap` (src/ui/campaign_map.gd) replaces LevelSelect as the campaign screen. It has the same `populate(game, progress, saved_level)` and `signal level_chosen(id: StringName)`, so the App's flow does not change. It reads only `GameData.campaign` and `GameData.levels`, the Progress queries (`cleared`, `level_open`, `region_open`, the star bits in `levels`, `twist_open`, `twists`) and the saved level. `MapLayout` (src/ui/map_layout.gd) places every region and level in code, a pure function of the level counts and the width, so campaign.json needs no new field and 16 regions need no change. `MapRegion` draws each region once. `MapNode` is a TapButton, so a drag that starts on a level still scrolls. A region the art does not know yet takes a known ground in turn until E{r}.0 adds its own. These names belong to the campaign map. The battle's scroll is MapScroll, and the map maker's screens are MapsScreen and MapEditor, so nothing collides.
- **The tower panel**: the strings of PROGRESSION 1.9 for tiers 4 to 6. With tower damage: the health in words and numbers, a Repair button with its price, the sell price after damage, and a knocked out tower says so in words.
- **Star sentences** for `tier_at_most` 1 to 5 (15.2).
- **The build panel** scrolls (15.11).
- **The score** on EndPanel and LevelCard (15.6). The App loads `Scores` at launch with the other saves (3.6 step 1) and passes it down.
- **RunCard**: the Advanced choice and its lines (PROGRESSION 3.5). The App passes in whether the offer is open and the minutes left, as it passes the day. `App.clock_source` (15.7).
- **RunEndPanel**: "Advanced run won" or "lost", and the rank line from `record_run` (PROGRESSION 3.6, 5.3).
- **ModeScreen**: Map maker, and Scores at the bottom (PROGRESSION 5.1), beside Campaign, Roguelite and Daily. The Continue card names an Advanced run and a custom map (15.7, 15.9).
- **Taller maps** (15.4), **the map maker** (15.9) and **ScoreScreen** (15.8).
- InfoScreen adds the new towers, creatures and bosses, and the rules of tiers 4 to 6, tower damage, Advanced runs, custom maps and scoreboards, from RULES.

audio-engineer: a sound or a deliberate silence for `tower_hit`, `knocked_out` and `repaired`, and a `fired` sound for each region's new towers and paths (E{r}.0). A13c's events and the region by region UI: 15.25.

### 15.15 Performance (section 9)

The planned peak rises from 200 to 240 live creatures: two full waves of 120. Maps grow to 20 rows and 32 towers. EXPANSION2 7.8 takes the recommendation: at most 80 creatures a wave on maps of up to 16 rows and 100 on taller ones, counting splits. The bound stays 120 (2.4). A13c's costs: 15.25.

The budget on the Fold5, at 3x on both screens, on a 20 row map at its most crowded wave, while scrolling and through a fold mid-wave:

| Part | Budget |
|---|---|
| Frame, mean and 99th percentile | 16.7 ms and 20 ms. The trigger, as in 9.2. |
| Sim tick, 99th percentile | 2 ms: a target and a warning, as in 9.2 |
| Render and UI scripts | 3 ms |
| GPU | 8 ms |
| Draw calls | about 300 |

- A scroll moves one transform. The ground is one texture drawn once, and nothing else redraws for a scroll.
- Taller maps add little to the sim: a search covers at most 140 cells, and creatures are bucketed by cell as before. Tower attacks: 15.5.
- tests/sim/test_battle_perf.gd gains a case under the ratio rule of 9.2: a 20 row fixture, about 240 live over two waves, 32 towers at tiers 4 to 6, and tower attacks on.
- The campaign map draws each region once, and Godot culls what is off screen. QA6 checks that 16 regions scroll smoothly on the cover screen.
- Launch: GameData reads 96 level files. tests/save/ prints the time `GameData.load_from` takes on the dev PC, and QA6 times the launch on the Fold5.

### 15.16 Save sizes (section 5)

Checked in tests/save/:

- scores.json at every cap (256 and 256 entries with 32 character ids at `SCORE_MAX`, 10 and 10 runs, 30 days): about 27 KB, under its 64 KB cap.
- A custom map at every cap (13 rows, 40 waves of 8 groups with 32 character ids, 32 towers, a 24 character name): about 35 KB, under its 64 KB cap.
- progress.json with all 96 levels, their Twists and every seen id: far under 64 KB.
- A saved battle on a 20 row map at its most crowded moment: under 250 KB, far under 1 MB.

### 15.17 Tests and owners (section 10)

| Folder | Owner | Adds |
|---|---|---|
| tests/sim/ | sim-engineer | `high_tiers` and its checks; upgrades to tier 6, the refusal order at top tiers 3 to 6 and under a Twist cap, `upgrade_options` at every tier, the spec kept, the star queries; `top_tier` read, and written only when not 3; star3 caps below the top tier; 20 row maps: routing, the seal check and the line method at the far corner; tower damage: every rule of 15.5 at its edges, the tick order, the events, the queries, the repair and sell prices, `add_tower` refused in a damage battle; the score: every part, Relaxed, a Twist, 0 unless won, its ceiling, equal after a save and load mid-wave; `Battle.create` refusing the at once tallies; the pre-A13 fixture and S8's load and play on equal; hostile saves for every new key; snapshot, restore and continue equal to an uninterrupted run at tier 6 and with tower damage; MapShape (A13b): every case of its table at its edges (tunnels of 1, 4 and 5 tiles, a bend, a fork, a dead end, a socket beside, 6 and 7 tunnel tiles; a bridge on the edge, one short of road, two side by side, 3 and 4 bridges; a slide pointing off the map and at scenery, runs of 1 and 2 tiles, a bend, mixed arrows), its order, and no entry on any real level or run map; `LevelData.of_grid` on hostile grids, never a crash; the perf case (15.15) |
| tests/save/ | sim-engineer | Scores: shape, defaults, hostile files, every ceiling, the run order with Relaxed halves and ties, the same day kept once, the daily record merged at launch, `advanced_open` at both edges of the window and the slack; CustomMap (as A13b settled it): maps in progress load, 8 to 13 rows (7 and 14 refused), `top_tier`, a group's entrance 1 to 4, every strength written out; hostile maps; names (characters outside the set, runs of spaces, 25 characters); every `problems()` code and case with its details and in order, `no_route` only after codes 1 and 2, the last step only on an empty list, an unknown id as `locked`; a map at each editor limit and one past it; `unlocked()`: whole features, the plain characters, the top tier, campaign order; `new_map`'s defaults; `from_level` on every campaign level, each copy it makes with no problems when that level's content is unlocked, null for the rest; `matches()`: equal, after a rename, after a change to the play content, and a reused id; the map store: 50 slots, the lowest free id, the id set only on a good write, a damaged map skipped and deleted, a locked map and a newer format left alone, never a crash; the `custom` saved game round trip at top tiers 3 to 6 and its refusals; GameData with 16 regions and `advanced.level`; the sizes of 15.16 and the launch time |
| tests/levels/ | level-designer | `top_tier` as EXPANSION2 8.2 sets it (15.2), and none on regions 1 to 8; every tower a level offers has its tiers; `tower_damage` exactly when a creature the level can bring hurts towers (`Catalog.hurts_towers()`), with towers that have health; the row counts of EXPANSION2.md; at most 12 towers a level and the six rules of EXPANSION2 8.2; A13c's rows in 15.25; every map rule of 14.13 on taller maps; from L9, the hard rules of tunnels, bridges and slides through MapShape, with the guides kept in the fixture (15.9) |
| tests/run/ | roguelite-engineer | `advanced` and its checks; `NORMAL_TIERS`; `assemble` with and without `advanced`, strengths and gold included; `RunSession.advanced` saved, missing and refused; the golden test |
| tests/theme/ | art-director | Tiers 1 to 6 inside their boxes and distinct; the two marks; `draw_ground` on hostile grids; each region's cast and ground (E{r}.0) |
| tests/render/ | render-engineer | A 20 row fixture: clipping at the top, middle and bottom of the scroll, `cell_at` and `enemy_at` after a scroll, the ground under its texture cap; tier 4 to 6 looks; damage bars and marks only with `tower_damage`; no node leak |
| tests/ui/ | ui-engineer | Taller maps: the cell size on each screen of 7.4's table, a drag scrolls, a tap builds, a gate drag from a socket still drags, a resize keeps the rows, a fold mid-wave pauses; the dock test on maps that scroll, at both ends; the tier 4 to 6 and damage panels; the 32 tower build panel at both Fold5 sizes; the score lines on the end panel and level card; the Advanced offer with a stand-in clock (inside the window, at each edge, past it, in the slack, beyond the slack, no record, a run under `min_waves`); recording at every end; ScoreScreen; the map maker (A13b): a tap paints, a drag paints every tile it passes with no gap and never scrolls, the refusals, touch sizes, every paintable cell reachable on a 13 row map on the Fold5 cover, names unique ignoring case, a write after every change and on leaving, Play, focus loss and app pause, the best cleared by a change and back after undoing every change, a win from the editor's Play recorded, a win on a map that no longer matches not recorded, New map, Copy, Copy a level, Delete, play, Restart, resume, the questions before editing or deleting a map with a saved game, the Continue card's period rule; the campaign map |
| tests/audio/ | audio-engineer | The three new events; each region's `fired` sounds |

Owners: no new path. CustomMap, Scores and the store methods are the sim-engineer's, in src/save/. MapShape and `LevelData.of_grid` are the sim-engineer's, in src/sim/. MapScroll, MapsScreen, MapEditor and ScoreScreen are the ui-engineer's, in src/ui/. The design files are the game designer's in docs/design/, and docs/art/EXPANSION2_LOOK.md is the art director's.

A13b moves the hard map rules of tunnels, bridges and slides out of tests/levels/fixtures/map_rules.gd, the level-designer's, into MapShape, the sim-engineer's. So the owner of those rules changes from the level-designer to the sim-engineer. The fixture stays the level-designer's, keeps the level design guides and calls MapShape for the rest (L9). No path changes owner, so the table in CLAUDE.md stays as it is.

### 15.18 Build plan

Goal: Bart's requests of 2026-12-02 on main, region by region, with the game shippable after every step.

Ground rules:

- **Engine first, then content.** The engine steps prove themselves on fixtures, so no real data waits on them. Regions 1 to 8 play exactly as before after each one: the tier 0 golden test, S8's and S13's old saves and every older test pass.
- **Nothing new shows to a player until its data or screen is in.** An Advanced run needs run.json's `advanced` and U12b, a region needs campaign.json, and the map maker and the scoreboards show once U13 and U14 land. They need nothing from the regions, so they run beside the expansion.
- **Each region lands on its own** (A13c). Its own engine steps land before its content: a sim step, a render step, a UI step, and its looks and sounds. No step builds a rule before the region that first needs it.
- **The region loop** of A12 then runs for regions 9 to 16 in order. A region's content may be built while the region before it is tuned, but its pass waits for that tuning.
- Bart approved the names on 2026-12-03 (CLAUDE.md). An id is fixed when it lands and does not follow a later rename (15.1).
- The DM checks each new region on the Fold5, on both screens, scrolling and folding mid-wave, once U11, U12a, V6 and V7 are in.
- At most four agents at once. Sizes: S is a short task, M a normal one, L a large one that the DM may split where the row says.
- Labels: commits already use S12, G7, U6 to U9, A9 and L8, so this plan goes on at S13, U10, V6, A4, AU2, R7, B8, L9, QA6 and SEC4. The campaign map, the DM's task U7, is U10 here, because commit ed4ec27 is already called U7. The DM's commits call EXPANSION2.md G8 (dd9d84b), PROGRESSION.md G9 (9ac6343) and CUSTOM_MAPS.md G10 (6f6676e). So CUSTOM_MAPS.md's fold into RULES.md is G11, and the fold of EXPANSION2.md, PROGRESSION.md and tower damage is G12. A13c splits U12 into U12a and U12b, and adds S16 to S23, V9 to V16, U15 to U22 and SEC5.

Engine steps:

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **U10** | ui-engineer (done, 40e5372) | M | The campaign map (15.14) | this contract | its tests/ui/ rows; screenshots at both Fold5 sizes |
| **G8** | game-designer (done, dd9d84b) | L | docs/design/EXPANSION2.md. A13c settles its contract requests (15.19). | PROGRESSION.md | the DM checked it; A13c answered its 14.1 |
| **S13** | sim-engineer (done, 7debfce) | L | First, with today's build: a mid-wave game_level.json fixture. Then 15.2 and 15.3: `high_tiers`, `TowerType.top_tier()`, LevelData's `top_tier`, tiers in Battle, the new tier limits, `MAP_ROWS_MAX` 20, `MAX_SPOTS` 32, `MAX_TOWER_KINDS` 32, enemies 128, `region_stars` 16 | this contract | its tests/sim/ rows; both old saves load and play on equal |
| **A4** | art-director (done: the look file a83bc2a, the code 7debfce) | M | 15.12 for every region: tiers 4 to 6, the two marks, `draw_ground` on any grid. Then docs/art/EXPANSION2_LOOK.md, whose part two plans each region's E{r}.0 | this contract | tests/theme/; one sheet of tiers 1 to 6 of two towers, with both marks |
| **AU2** | audio-engineer (done, 7debfce) | S | Sounds or deliberate silences for the three events of 15.5. The names are fixed here, so it needs no sim | this contract | tests/audio/ |
| **R7** | roguelite-engineer (done, 74dba3e) | M | 15.7 in src/run/. Its two tower damage clauses land here when S14 is in, and otherwise with E9.1 (15.5). | S13 | the tests/run/ rows; the golden test |
| **V6** | render-engineer (done, 7debfce) | M | 15.4 and 15.13 for taller maps and the tier looks | S13, A4 | tests/render/; screenshots of a 20 row fixture scrolled to the middle, on both screens |
| **U11** | ui-engineer (done, 7debfce) | M | 15.4: MapScroll, scrolling in BattleScreen, the dock and hint on maps that scroll. The DM integrates it with V6. | S13, U10 | its tests/ui/ rows; screenshots at the top, middle and bottom, at both Fold5 sizes |
| **S14** | sim-engineer (done, 74dba3e) | L | 15.5 as A13c settled it, except bursts (S19) and decoys and thorns (S17): health, the three picks, the attack timer, knock-outs, `repair_tower`, `repair_all` and their prices and refusals, selling, the events, queries and save keys; `Catalog.hurts_towers()`; 15.6, the score; and the perf case (15.15). The DM lands it with three rules.json keys in one step, `repair_pct` 40, `score_life_pct` 20 and `score_relaxed_pct` 50, written by the game designer or granted in S14's brief. | S13 | its tests/sim/ and tests/save/ rows |
| **G12** (done 2026-12-03 as the DM's task G11, b79caf2) | game-designer | M | RULES.md with EXPANSION2.md, PROGRESSION.md and tower damage folded in, as section 15 settles them, with the requests of EXPANSION2_LOOK 14 to the designer (the knocked out wording, the marks, the vane, the acorns, and the Drumkin if Bart takes it) | G8, G9, this amendment | The DM checks RULES.md against section 15. Any difference is a contract change request. |
| **S15** | sim-engineer (done, 74dba3e) | L | 15.8 to 15.10 in src/save/: Scores; CustomMap as A13b and A13c settled it (the load check with `CHARS`, `problems()` with its cases and details, `unlocked()`, `new_map`, `from_level`, `matches`, `level_data(catalog)`); the map store; SavedGame `custom` at top tiers 3 to 6; GameData with 16 regions. In src/sim/: MapShape and `LevelData.of_grid`, and `Battle.create`'s at once rule (15.9). With S14 in, `level_data()` sets `tower_damage` through `hurts_towers()`; otherwise S14 adds that. The DM may split MapShape, `of_grid` and `problems()` off as S15b. | S13; G10 | the tests/save/ rows, and the tests/sim/ rows for MapShape and `of_grid` |
| **U13** | ui-engineer (done, 74dba3e) | M | ScoreScreen (15.8), read only, on fixture scores | S15 | its tests/ui/ rows; screenshots |
| **G10** | game-designer (done, 6f6676e) | S | docs/design/CUSTOM_MAPS.md. A13b settles its contract requests (15.9). | a free slot | the DM checked it; A13b answered section 10 |
| **G11** | game-designer (done with G12, b79caf2) | S | CUSTOM_MAPS.md's short section into RULES.md (its limits and unlock rule), and its `limits` lines reworded within 2.1 (15.9) | G10; Bart's answers to CUSTOM_MAPS 9, or the DM's go ahead | as G12 |
| **L9** | level-designer (done, 74dba3e) | S | tests/levels/fixtures/map_rules.gd takes its hard rules of tunnels, bridges and slides from MapShape and keeps the level design guides, so each rule is written once (15.9, 15.17) | S15 (or S15b) | tests/levels/ pass and check the same rules as before |
| **V7** | render-engineer (done, 74dba3e) | S | 15.13 for tower damage | S14, A4 | tests/render/ |
| **U12a** | ui-engineer (done, 5b79a96) | M | 15.14 for tiers and damage: the tower panel for tiers 4 to 6; with tower damage, the health row, Repair with its price, Repair all beside the call button, their refusal lines and the knocked out lines (EXPANSION2 5.9); the star sentences; the scrolling build panel; the level card's line "Creatures here can damage towers."; the How to play page "Repairs" | S14 | its tests/ui/ rows; screenshots |
| **U12b** | ui-engineer (done, 5b79a96) | M | 15.14 for scores and Advanced runs: the score on EndPanel and LevelCard, the Advanced offer on RunCard with `App.clock_source`, the run end lines, recording at every end (15.8), and the Continue card's name for an Advanced run | S14, S15, R7, U13 | its tests/ui/ rows; screenshots |
| **B8** | balance-analyst (done, 5b79a96) | M | The bots (PROGRESSION 6): tiers 4 to 6 in the plain mixed recipe, tall and wide searches, repairs as EXPANSION2 12.2 plays them (Repair all when it can pay, else in spot order) and selling under damage, the score in every report, Advanced runs at every tier | S14, R7 | the bots play fixtures with each; a trial report |
| **U14** | ui-engineer (done: U14a 74dba3e, U14b 5b79a96) | L | The map maker (15.9 and CUSTOM_MAPS.md): the Map maker button; MapsScreen with the list, the map card, Copy and Copy a level; MapEditor with tap and drag painting and no scrolling, the tools and their refusals, Waves, Setup, Undo, the status line, What to fix and the marks; the writes after every change; the best rule; playing, restarting and resuming a custom map, the `custom` saved game in the App, its Continue card and end panel, and the win check; and the My maps board. The DM may split it: the list, card and play first, then the editor. | S14, S15, U12b, U13; G10 with Bart's answers or the DM's go ahead | its tests/ui/ rows; screenshots of the editor at 8 and 13 rows on both Fold5 screens, with every tool and every paintable cell reachable on the cover, and of the list, the map card and a custom map's end panel |

**Each region's engine steps** (A13c). They land before the region's content, E{r}.1. Every sim step adds its region's rules with their tests/sim/ rows (15.25), its save keys to the hostile saves, a game saved mid-wave with its towers and creatures that plays on equal to an unbroken one, and its towers and creatures to the perf case (15.15). Every render step draws its region's shots, marks and effects from fixtures, with no node leak. Every UI step adds its numbers to the tower and creature panels (RULES 9.3 to 9.5) and its towers, creatures and feature to InfoScreen. E{r}.0 is the art director's part of EXPANSION2_LOOK.md for the region (M): its towers at every look, its creatures and boss, its scenery, and the extras below, with the audio engineer's sounds beside it (S).

| Region | Sim (sim-engineer) | Render (render-engineer) | UI (ui-engineer) | E{r}.0 extras |
|---|---|---|---|---|
| 9 | **S16** (M; done, 5b79a96): chain jumps (Firefly Jar); support kinds and beat towers, with kind `mend` (Tinker's Shed); GameData's check of `advanced.level` (15.7), which needs R7. The Gnawler and Rumblefoot need only S14 and today's release. | **V9** (S; done, 2729787): the spark's zigzag; hammer sparks on `mended`; bites and stomp rings | **U15** (S): jumps and mends; a creature's tower attack rows; the level card's tower list | spark, mend, bite and stomp sounds |
| 10 | **S17** (L; done, a8a670f): `H` and hilltops (15.20); the Lighthouse's build up; kind `decoy`, decoys first and thorns; cloak | **V10** (S; done, 2729787): the beam, wider with build up; crumb bursts and thorn stars; the Lobber's arc; range rings on hilltops | **U16** (S): the hilltop line; build up; thorns; cloak | MapArt's `H`; beam, thorn and throw sounds |
| 11 | **S18** (L; done, 2729787): pecks and `MAX_PECKS`; stings; lend, `MAX_AURAS` and `potlid` in `WAVE_LIMITS`; the hit cap | **V11** (S; done, 2729787): wood chips; stings; the three marks | **U17** (S): pecks, stings, lent armor, the cap | marks `stung`, `pecked`, `lent` |
| 12 | **S19** (L; done, b8f92fa): kind `well`; kind `hold` with its rest; bursts in `hurts_towers()`; drums, in `MAX_AURAS`, and `drumkin` in `WAVE_LIMITS`; steal and `lives` 0 | **V12** (S; done, 2729787): coins; bursts; the two marks | **U18** (S): extra gold, holds, bursts, drums, the steal | marks `held`, `drummed`; cuckoo, chime, burst and steal sounds |
| 13 | **S20** (L; done, e53a941): `S` and stepping stones (15.20); kind `guard` and sturdy gates; `whole_map`; climbing and `steps` in `routes()`. `ROAD_CHARS` gains `S`, and tests in tests/sim/, tests/run/ and tests/theme/ pin it to one value, so the DM lands S20 with the one line changes of `MapArt.ROAD_CHARS` and `RunSegments.ROAD_CHARS` in one step. | **V13** (M; done, 2729787): sturdy gates; the climb icon; climbs; dove streaks; no ring for the whole map | **U19** (S; done, a7037e1): "Whole map", sturdy gates, climbers | MapArt's `S`; `draw_sturdy`; `draw_climb` (A13d); the climb sound |
| 14 | **S21** (M; done, a7037e1): kind `vane`, bent lines, hovers and `fly_via` in `routes()`. The Kite Post is a `line` with `hits` `air`, which the data already allows. | **V14** (M; done, 2729787): bent flight lines and the hover ring; `held` while hovering; the kite ribbon; the Dropper's drop | **U20** (S; done, 06cde0d): the vane's reach and hover | none beyond the cast |
| 15 | **S22** (M; done, 06cde0d): kind `hush`; pounce; slippery. The Goldnose and Grabblepaws use S14's `costly` pick. | **V15** (S; done, 2729787): the hush mark and ring; the fox's streak | **U21** (S; done, 23b1954): hush, pounce, slippery | mark `hushed`; the "shh" |
| 16 | **S23** (M; done, 23b1954): kind `crow`, with `sent_home` carrying `tower` and `spec` (A13d, 15.23); Treehouse growth; fluff. Old Midnight needs only S14, today's dig and today's summon. | **V16** (S; done, 2729787): `night` for Old Midnight; acorns; going home; `draw_growth`; fluff | **U22** (S; done, 23b1954): crows, growth, fluff | mark `night`; `draw_growth`; crow and fluff sounds |

The region loop, for each region r from 9 to 16, at content tier r - 4:

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **E{r}.0** | art-director, with the audio-engineer beside | M, then S | The region's looks and sounds in the table above | A4 and AU2 | tests/theme/, tests/audio/ |
| **E{r}.1** | game-designer first, then roguelite-engineer and level-designer side by side | S, then S and L | As A12's E{r}.1, plus: the region's towers with `high_tiers` and `health`, and its creatures with the fields of 15.21. E9.1 also gives `high_tiers` and `health` to the 10 older towers and writes `region_stars` with 16 values. Levels r{r}_l1 to r{r}_l6 with their `top_tier`, `tower_damage` and tower lists (EXPANSION2 8.2), and tier r - 4 in run.json with its packs, cards and segments (EXPANSION2 11, 15.24). E9.1 also adds run.json's `advanced`; the offer shows once U12b is in too. The DM integrates the three as one step. | the region's sim, render and UI steps and E{r}.0; E{r-1}.1; for E9.1 also S14, S15, R7, V6, V7, U11 and U12a | GameData loads with no problems; tests/levels/ and tests/run/, the golden test included |
| **E{r}.2** | balance-analyst | M | The pass: every level and Twist so far (RULES 12.6), with scores and EXPANSION2 12.2's checks; runs at tiers 0 and 4; Advanced runs at tier r - 4; the daily; the most crowded new wave as a saved game | E{r}.1, B8, E{r-1}.3 | the report |
| **E{r}.3** | game-designer | M | Tuning from E{r}.2 | E{r}.2 | RULES.md and data/stats/ in one step, with a list of level changes |
| **E{r}.4** | level-designer | S | The level changes | E{r}.3 | tests/levels/ |

Done, where a commit message names the step: E9.2 (b3da30a), E9.3 (801ecab), and E10.1 to E14.1 (466d573, 82881d0, 23cc064, 9eb09c5, fdad8a1).

**Who works when.** One agent a column, so never more than four at once:

| Column | Steps, in order |
|---|---|
| sim-engineer | S13, S14, S15, S16, S17, S18, S19, S20, S21, S22, S23 |
| render-engineer | V6, V7, then V9 to V16 in region order, then V8 |
| ui-engineer | U11, U12a, U13, U12b, U15, then U14 and U16 to U22, each region's step before its E{r}.1 |
| the fourth slot | R7, AU2 (if not done), G12, B8, L9, G11, then E9.0 to E16.0 as slots free up, and each region's E{r}.1 to E{r}.4 |

What can run beside the steps now open:

| Step | Can run beside it | Waits for it |
|---|---|---|
| S14 | R7, V6 and U11; then G12, AU2, G11 and the E{r}.0 steps as slots free up | V7, U12a, B8 (with R7), U12b, and the rest of the sim column |
| S15 | R7, V6, U11, V7, U12a, B8, G12, G11, AU2 and the E{r}.0 steps | U13, L9, U12b, U14, and S16 onward |
| R7 | S14 or S15, V6, U11, G12, AU2, the E{r}.0 steps | B8, U12b, S16 (its GameData check), E9.1 |
| V6 | S14 or S15, R7, U11, G12, AU2, the E{r}.0 steps | V7 and the rest of the render column, E9.1 |
| U11 | S14 or S15, R7, V6, G12, AU2, the E{r}.0 steps | U12a and the rest of the ui column, E9.1 |

- **Right after S13** the sim engineer starts S14, which needs nothing else and opens V7, U12a and B8, the steps region 9 waits on. S15 needs only S13 and G10, so the DM may take it first to bring the map maker and scoreboards sooner; then S14 adds the `tower_damage` rule to `CustomMap.level_data()`.
- The E{r}.0 steps need only A4 and AU2, so the art director can run ahead of the sim column, region by region.
- The sim column stays ahead of the content: each region's sim step lands while the region before it is built and tuned. When a column has nothing ready, its slot goes to the fourth column's next step. E{r}.1's roguelite and level parts take two slots, so a small render or UI step waits then.

Last:

| Step | Agent | Size | Builds | Depends on | Done when |
|---|---|---|---|---|---|
| **B9** | balance-analyst | M | The final reports: all 96 levels and every Twist, runs at tiers 0 and 4, Advanced runs at every tier from 5 to 12, and the daily at tiers 0 to 4 | E16.4 | every bar met, or the misses listed for the game designer |
| **V8** | render-engineer | S | The Fold5 at the most crowded wave B9 finds, on a 20 row map, at 3x on both screens, scrolling, with a fold mid-wave (15.15) | V16, B9 | the numbers within 15.15 |
| **QA6** | qa-reviewer | M | All of A13 on the Fold5: taller maps, tiers, damage, scores, Advanced runs, the map maker, the scoreboards and the campaign map; every new tower, creature, boss and feature; a save from the build before A13; the launch time | U14, E16.4 | a QA report in docs/reviews/ |
| **SEC4** | security-reviewer (done, 9e33e4f) | M | Custom map files and names, the play check on hostile maps, scores.json, the clock and every new save key, against tampered files | S14, S15, R7, U14 | a security report in docs/reviews/ |
| **SEC5** | security-reviewer | M | Every save key and data field of A13c against tampered files: the creature and tower keys of 15.23, `fly_via`, `MAX_AURAS`, `MAX_PECKS`, and the checks of the new kinds and fields | S23 | a security report in docs/reviews/ |

The second expansion is done when all tests pass; the bots meet RULES 12.6 for all 96 levels and their Twists, the run bars at tiers 0 and 4, and PROGRESSION 6.3's bars for Advanced runs; the tier 0 golden test passes; the old saves load; the Fold5 holds 60 fps at the most crowded wave on a 20 row map on both screens while scrolling; killing the app mid-wave in every mode, custom maps included, resumes at that moment; and every Critical and High review finding is fixed.

### 15.19 A13c: the answers to EXPANSION2 14.1

The architect, 2026-12-03, with the DM's calls of that day, while Bart sleeps. The DM follows EXPANSION2 15's recommendations under Bart's approval of 2026-10-28 (CLAUDE.md), so Bart's answers can still change any of these. "EXPANSION2 5.2" means section 5.2 of EXPANSION2.md. Sections 15.20 to 15.25 hold the contract that follows from them.

| # | Request | Answer | Why |
|---|---|---|---|
| 1 | Repairs only in a build phase | Accepted. New refusal `&"repairs_locked"` (15.5). | Calm, one thumb play, the same rule as gates. |
| 2 | Repair all | Accepted: `repair_all()` and `repair_all_cost()`, all or nothing | One tap never leaves the player guessing. |
| 3 | Attack damage not scaled by strength | Accepted. Tower health does not scale either. | A bite means the same on every level. |
| 4 | A countdown attack timer | Accepted: `attack_left`, run as a breaker's timer, in place of `tower_at` | A slow stays neutral on bites per tile walked. |
| 5 | Three picks | Accepted: `pick` is `nearest`, `costly` or `all` | One field and one switch in the attack. |
| 6 | Bursts | Accepted: `burst`, counted by the switch through `Catalog.hurts_towers()` | It reuses the attack's hit and the defeats step. |
| 7 | Decoys and thorns | Accepted, with a change: a creature's owed thorns land as one hit of their sum, or are lost (15.22) | One number a creature, not a list. Only a stomp can hit two fences at once, and then the sum meets armor and the cap once. Owed thorns are always 0 between ticks, so they are never saved. |
| 8 | Knock-outs reset build up and growth | Accepted | A knocked out tower does nothing, so it keeps nothing it built. |
| 9 | `health` in `tower_add` | Accepted, at least 1 on a tower that has health | Extra Icing needs it, and the floor keeps 0 where a tower has no health. |
| 10 | A13's other assumptions | Confirmed. 15.5 now states them as rules. | The design keeps them as A13 assumed. |
| 11 | Lives 0 and a gold take | Accepted: `lives` 0 only with `steal` | Any other creature at 0 lives would be a data mistake. |
| 12 | Cloak | Accepted, as a check for each tower and creature when a tower aims | The same result as working it out with hiding, with no new state. |
| 13 | Lend and drum | Accepted: worked out in step 2(f), never saved, bounded by `MAX_AURAS` | Nothing to save, and the tally bounds a tampered save. |
| 14 | The hit cap | Accepted, applied last | One clamp at the end of each hit. |
| 15 | Climbing | Accepted, with two rules of the architect's: a `break` climber breaks the gate as it leaves the gate's center, and a climber breaking a gate that stops being sturdy stops and climbs it | Walkers decide at centers, and "a sturdy gate cannot be climbed" stays true at every tick. |
| 16 | Slippery | Accepted | Only a filter on which hits land. |
| 17 | Fluff | Accepted: `calm_ticks`, saved | The count must survive a resume. |
| 18 | Old Midnight's cloak | Accepted: today's dig fields, events and place in the tick (2(b)). The render draws the `night` mark for it by its id (15.25). | No new rule. |
| 19 | Sixteen towers | Accepted: 8 new kinds and the attack fields of 15.21 | Each is a branch on `kind` or an optional field, checked like today's. |
| 20 | A tower list for each level | Accepted with no new key: `towers` already holds it. tests/levels/ checks at most 12 and the six rules of EXPANSION2 8.2. | LevelData already lists what a level offers. |
| 21 | `H` and `S` | Accepted (15.20). The map maker does not offer them yet. | New map characters need a custom map format bump (15.9). |
| 22 | Speeds multiply | Accepted, in one integer product | Without drums and stones it is exactly today's move. |
| 23 | Flight lines bent by a vane | Accepted: fixed at spawn, two legs, `fly_via` saved | At most 3 roots a flyer. |
| 24 to 26 | Statuses, tick order, saves | Accepted (15.22, 15.23) | Nothing of regions 1 to 8 changes, so every older save loads. |

The DM's calls of 2026-12-03:

- Tier 6 first comes on 9-6, as EXPANSION2 8.2 says, not 9-5 (15.2).
- Both growth exceptions of EXPANSION2 6.18 stand: the Wishing Well grows slower, and the Tall Vane's reach grows past 0.5 tiles. They are data only, and the checks allow both.
- Everything else follows EXPANSION2 15's recommendations. None breaks a contract rule.

The designer's questions that touch the contract:

- **Q15, rows in view.** Full rows a tall map shows in portrait above the folded strip (7.4, 15.4): 12 on the Fold5 cover at the test insets and 13 in immersive mode; 13 on the inner screen, in landscape with no strip; 10 on a 20:9 phone, with 154 px cells; and 10 on a 16:9 phone, with 160 px cells. The Fold5 is the design target (7.4), so stretches stay within 11 rows **(architect)**. On other phones a stretch may need a short scroll.
- **Q14, dead cards.** The Tinker's Shed, Gingerbread House and Gatehouse cards are tiers 5, 6 and 9, so only Advanced runs hold them. Their content always has tower damage (the Gnawler, tier 5) and a gate breaker (the Gatecrasher, tier 0), so EXPANSION2 11.2's rule holds by itself. What keeps the first two useful in a given run is EXPANSION2 11.1's pack rule (15.24).
- **Q16 to Q18** (a hush never stops breaking, stones are not a slow, Treehouses grow only at full health): as recommended (15.22).

The requests of docs/art/EXPANSION2_LOOK.md 14 to the contract (the art director, a83bc2a):

| # | Request | Answer |
|---|---|---|
| L1 | Seven marks at the end of `Silhouettes.MARKS` | Accepted: `stung`, `pecked`, `held`, `hushed`, `lent`, `drummed` and `night`. Each E{r}.0 adds its own at the end, so older marks keep their numbers (15.25). A hovering creature shows `held`, so there is no hover mark. |
| L2 | A sturdy gate overlay | Accepted: `MapArt.draw_sturdy()`, drawn over a closed or fixed gate whose `sturdy_pct` is above 100 (15.25) |
| L3 | A Treehouse growth overlay | Accepted: `Silhouettes.draw_growth()`, 0 to 3 acorns (15.25) |
| L4 | `H` and `S` in the grid characters and in MapArt | Accepted (15.20) |

**Names.** EXPANSION2_LOOK 6 renames this creature to the Drumkin, id `drumkin` (DM, 2026-12-03; Bart approved it with the other names that day). No data held the old id, so this contract writes `drumkin` throughout.

### 15.20 Hilltops and stepping stones (2.3, 3.1, 14.2)

| Character | Kind | Feature | Rule |
|---|---|---|---|
| `H` | SPOT | NONE | A build spot on a knoll. A tower there has `Battle.HILLTOP_REACH`, 50, more on its `reach` (EXPANSION2 4.4). |
| `S` | ROAD | `STONES` | Stepping stones. A walker whose center is on one when its move starts moves at `Battle.STONE_PCT`, 50, percent (EXPANSION2 4.5). |

- `LevelData.GRID_CHARS` becomes `".#Go1234BTX^v<>PQHS"` and `ROAD_CHARS` `"#G1234BTX^v<>PQS"`. `H` joins with S17 and `S` with S20, so between the two `GRID_CHARS` is `".#Go1234BTX^v<>PQH"` and `ROAD_CHARS` does not change (A13d). `Feature.STONES` comes last, so the other features keep their numbers. LevelData gains `hilltops: Array[Vector2i]`, in cell order, and `is_hilltop(cell) -> bool`, false outside the map; `of_grid` fills `hilltops` too. A hilltop is in `spots` too, so `MAX_SPOTS` counts it. tests/sim/test_road_chars.gd learns that `H` is a spot.
- **Routing** does not change (EXPANSION2 4.2): a stone is one node with the usual steps, and a hilltop is not road.
- **The hilltop** goes into the tower's own `TowerState.stats.reach` when that reach is above 0, so it covers every reach a tower has: range, rings, boost reach, mends, holds, hushes, crows, Wells, vanes, the Gatehouse's reach and a line's length. A Dovecote and a Gingerbread House have no reach, so a hilltop gives them nothing, as EXPANSION2 4.4 says. Battle's stat cache key adds the hilltop. The `numbers()` of a cell (build options, upgrade options and tower numbers) count its hilltop, so the panels show the reach the tower has there, and the UI adds the hilltop line when `level.is_hilltop(cell)`.
- **Stones** are not a slow: no slow slot and no slow mark, a wake does not end them, and a Fox Den does not count them. Flyers fly over, and a blink ignores them (15.22, Speed).
- **MapShape** (15.9) adds two codes after `slides`, and the custom map play check reads neither:

| Code | Case | Rule | cells |
|---|---|---|---|
| `hilltops` | `many` | At most `MAX_HILLTOPS`, 4 | none |
| `hilltops` | `share` | At most a quarter of the map's spots, hilltops included, are hilltops | none |
| `stones` | `run` | Stone tiles joined north, south, east or west are one run: straight, 1 to `MAX_STONE_RUN`, 3, tiles | the run's tiles |
| `stones` | `touch` | No stone tile is next to a tunnel, bridge, slide or stump tile | the stone, then that tile |
| `stones` | `many` | At most `MAX_STONES`, 8, stone tiles | none |

- The level design guides stay in tests/levels/: each hilltop watches a fork or a bend; each stone run lies on some gate placement's shortest route; a stones map has a placement that keeps walkers off the stones and one that sends them over; region 15's two feature kinds never touch (EXPANSION2 4.4 to 4.7).
- **Run maps** (roguelite-engineer): `RunData.TIER_FEATURES` becomes `"TX^v<>PQHS"`. RunSegments counts `H` as a spot from E10.1, and its `ROAD_CHARS` takes `S` with S20.
- **MapArt** (art-director): `ROAD_CHARS` takes `S` with S20. `draw_ground` draws `H` as a knoll with a flat top that stands higher than a spot (E10.0) and `S` as round flat stones with water around them (E13.0). For a run map, `ground_of` takes `H` to `saltwind_heights` and `S` to `tenfords`, in 14.9's first feature character rule.
- **Custom maps** do not offer them: `CustomMap.CHARS` leaves them out (15.9).

### 15.21 Stats data (2.6, 14.4; the game designer writes the data, the sim engineer the checks)

towers.json `kind` adds 8 support kinds. A support tower has no targeting (`set_aim` refuses it with `&"no_aim"`), is never boosted by a Bakery and never dozes. Each block also holds `cost` and, as 15.5 says, `health`:

| Kind | Tower | Required | Optional |
|---|---|---|---|
| `mend` | Tinker's Shed | reach, reload_ms, mend (1 to 100,000) | mend_all (true or false) |
| `decoy` | Gingerbread House | health | thorns (1 to 100,000) |
| `well` | Wishing Well | reach, well_pct (1 to 1,000) | |
| `hold` | Cuckoo Clock | reach, hits, reload_ms, hold_ms (50 to 60,000, a multiple of 50) | |
| `guard` | Gatehouse | reach, sturdy_pct (101 to 1,000) | |
| `vane` | Weather Vane | reach | hover_ms (50 to 60,000, a multiple of 50) |
| `hush` | Library | reach, hits, hush_ms (50 to 60,000, a multiple of 50) | |
| `crow` | Rooster Coop | reach, reload_ms | targets (1 to 3) |

Attack blocks gain optional fields:

| Field | Limits | Tower | Meaning |
|---|---|---|---|
| jumps, jump_reach | 1 to 10; 1 to 1,000. Both or neither. | Firefly Jar | Its hit jumps on |
| build_step, build_max | 1 to 100,000 each. Both or neither. | Lighthouse | The build up |
| build_keep_ms | 50 to 60,000, a multiple of 50; only with build_step | Sweeping Lamp | The build up carries across creatures until this long with no hit |
| peck | 1 to 1,000 | Woodpecker Post | Armor each hit takes away for good |
| sting, sting_ms | 1 to 100,000; 500 to 60,000, a multiple of 500. Both or neither. | Nettle Hut | The sting a hit leaves |
| whole_map | true or false | Dovecote | Its range is the whole map. Its blocks have no `reach`. |
| pounce_pct | 101 to 1,000 | Fox Den | Damage times this over 100 against a slowed, held, hovering or frightened creature |
| growth_step, growth_max | 1 to 100; 1 to 1,000. Both or neither. | Treehouse | Growth, in percent of its damage, for each wave cleared |

Checks, beside those of 2.6, 14.4 and 15.2:

- `reach` is required on every kind but `decoy`, whose blocks hold none, and on attack blocks without `whole_map`. A `whole_map` block holds no `reach`.
- `jumps`, `build_step`, `peck`, `sting`, `whole_map`, `pounce_pct` and `growth_step` are on every block of a tower or on none, as `pulse`, `line` and `lure_ms` are, so a tower's way of attacking never changes with its tier. `mend_all`, `thorns`, `hover_ms` and `build_keep_ms` may belong to one path.
- `jumps` and `build_step` come with one target and none of `splash`, `pulse`, `line` and `lure_ms`, and a block holds at most one of the two, since a build up belongs to one hit on one creature (S17, A13d). `whole_map` comes with none of `splash`, `pulse`, `line` and `lure_ms`. A block holds at most one of `lure_ms`, `peck`, `sting` and `pounce_pct`, the fields that say whom a tower aims at first.
- `TowerStats` gains a field for each, and `numbers()` returns them, 0 or false when absent. `TowerType.kind` may be any of the 12 kinds.

enemies.json, new optional fields (EXPANSION2 7.1 to 7.3):

| Field | Limits | Meaning |
|---|---|---|
| tower_attack, burst | 15.5 | It hurts towers |
| steal | 1 to 100,000 | At the base it takes this much gold, at its wave's strength, rounded half up, at most the gold held. Only with `lives` 0, and `lives` 0 only with `steal`. |
| cloak | 1 to 1,000 | Only a tower within this reach of it can aim at it |
| lend | `armor` 1 to 1,000; `reach` 1 to 1,000 | Every other creature within `reach` has `armor` more |
| drum | `pct` 1 to 1,000; `reach` 1 to 1,000 | Every other creature within `reach` moves `pct` percent faster |
| cap_pct | 1 to 100 | No hit, sting tick or thorns take more than this percent of its max health |
| climb | `"over"` or `"break"`; needs `break_ms`; walkers only | It climbs closed gates that are not sturdy; `"break"` breaks each as it leaves it |
| slippery | true or false | Only aimed hits touch it |
| fluff_ms | 50 to 60,000, a multiple of 50; not with `nap_ms` (S23: a napping creature does nothing) | Back to full health after this long with no damage |

- `lives` becomes 0 to 1,000.
- Release checks add: a summoned creature has no `lend` and no `drum`, for the reason it has no `heal` (2.6): the save tallies do not count summons, and `MAX_AURAS` (15.23) bounds lenders and drummers.
- `EnemyType` gains a field for each, with `tower_attack`, `burst`, `lend` and `drum` as checked Dictionaries, {} for none, and `climb` as a StringName, `&""` for none.

rules.json gains only `repair_pct` (15.5). The hilltop's reach, the stones' pace and the hold's rest are Battle constants **(architect: RULES numbers no balance pass has to tune; a later amendment may move them to rules.json with a save plan)**.

**Cards.** `tower_add` takes the stat `health` (Extra Icing, EXPANSION2 11.2). `Modifiers.tower_stats` keeps `health` and `reach` at 0 on a block that has none, and at least 1 on a block that has them. `RunCards.has_stat` offers `health` and `reach` only for a tower whose blocks hold them. The kept effect ceilings of 5.6 count `health`.

### 15.22 The sim: rules and tick order (3.1, 14.5; sim-engineer)

New state, read only outside src/sim/:

| State | Field | Saved |
|---|---|---|
| Attack timer | `EnemyState.attack_left: int` | with `tower_damage` (15.5) |
| Held, resting | `hold_ticks`, `rest_ticks: int` | yes |
| Hushed | `hush_ticks: int` | yes |
| Bent line, hover | `fly_via: Vector2i`, the vane's cell, (-1, -1) for none; `hover_ticks: int` | yes |
| Hovering | `hovering: bool`: at the bend with `hover_ticks` above 0 | no: movement and load |
| Stung | `sting`, `sting_ticks: int` | yes |
| Pecked | `pecks: int` | yes |
| Calm | `calm_ticks: int` | yes |
| Lent, drummed | `lent`, `drum_pct: int` | no: step 2(f) and load |
| Owed thorns | `thorns: int`, internal | no: always 0 between ticks |
| Build up | `TowerState.build`, `build_id` (-1 for none), `build_idle: int` | yes |
| Growth | `TowerState.growth: int` | yes |
| Sturdy | `GateState.sturdy_pct: int`, 100 when not sturdy | no: worked out |

The rules (EXPANSION2 5 to 7). "Can be hit" keeps 14.5's meaning: not out of reach and not napping. A knocked out tower does nothing in any step.

- **Beat towers** (`mend`, `hold`, `crow`) act in the rings step on a timer kept in `TowerState.reload` and saved as today. It runs down 5,000 a tick (50 ms at rate 100; no boost), as an attacking tower's reload does. At 0 or less, a tower with something to act on acts and adds `reload_ms * 100`; one with nothing to act on waits at 0, as a pulse tower does (14.5).
- **Jumps.** After the hit on its target, the hit jumps up to `jumps` times. Each jump goes to the nearest creature to the center of the one just hit, within `jump_reach`, that the tower can hit, that can be hit, is not slippery, is above 0 health and was not hit by this shot; a tie goes to the lower id. Each jump is a full hit (bubble, armor, fright, cap), on hidden and cloaked creatures too, and a hit a bubble blocks still passes the spark on (S16). `fired` lists the target and the jumps in hit order, before the events the hits send.
- **Mend** (beat). It mends the working towers other than itself whose centers are within its reach and that are damaged: with `mend_all` every one, otherwise the one with the lowest health as a share of its max (compare `health * other_max`), a tie to spot order. Each gains `mend`, up to its max. `mended` lists them.
- **Build up** (Lighthouse). A hit continues the build up when the tower has `build_keep_ms` and its `build_idle` is above 0, or has none and its target is `build_id`. A continuing hit first raises `build` by `build_step`, up to `build_max`; any other hit sets `build` to 0. Then `build_id` becomes the target (no keep) or `build_idle` becomes `build_keep_ms / 50` (keep), and the hit deals its damage plus `build`. A hit a bubble blocks is still a hit on that creature: it raises the build up or starts it again, as any hit does, though it deals nothing (S17, A13d). In step 2(c), each keep tower's `build_idle` above 0 runs down by 1, and at 0 its `build` goes to 0. An upgrade keeps `build`, at most the new `build_max`; the step onto a keep path sets `build_id` to -1, and `build_idle` to `build_keep_ms / 50` when `build` is above 0 **(architect: EXPANSION2 6.3 says the Sweeping Lamp's build up stays from one creature to the next; this reads it as growing on every hit inside the keep time)**.
- **Decoys and thorns** (`decoy`). Decoys first: 15.5. Each time an attack hits a decoy with `thorns`, the hit that knocks it out included, the attacker owes `thorns`. Owed thorns land at the start of the towers step of the same tick as one hit of their sum. It is not a tower's hit (S17, A13d): a bubble pops and blocks it; otherwise the sum less armor, at least 1, then fright, then the cap. No slow, lure, peck, sting or Bakery bonus comes with it. `thorns` is sent only when they land, before the hit's own events, so a bubble that blocks them sends `thorns` and then `popped`. When the attacker is at 0 health or has left the map, cannot be hit, or is slippery, they are lost with no event **(architect)**. A tick whose movement step loses the battle ends before its towers step and drops what is owed, so nothing is ever owed between ticks.
- **Pecks.** A hit that no bubble blocks adds `peck` to the creature's `pecks` after its damage, at most `MAX_PECKS`, 3,000. Armor is `max(0, data armor + Twist armor_add + lent - pecks)`, worked out whenever one of them changes. A tower with `peck` aims at creatures with armor above 0 first.
- **Stings.** A hit that no bubble blocks, on a creature that is not slippery, leaves a sting: a stronger `sting` replaces the one it has, an equal one keeps the longer time, a weaker one changes nothing, and `sting_ticks` becomes `sting_ms / 50`. At the start of the towers step, each creature with `sting_ticks` above 0, in id order, runs it down by 1. When the result is a multiple of 10, a tick lands: `max(1, sting - armor)`, then fright and cap, never blocked by a bubble, and nothing while it cannot be hit. At 0 the sting ends. The Bakery bonus adds to the hit, not the ticks. A tower with `sting` aims at creatures with no sting first.
- **Wells** (`well`). A defeated creature (not one that naps) pays its bounty, after `bounty_pct` effects, plus `bounty * well_pct / 100`, rounded down, for the best working Well whose reach holds its center. Gold stays at most BIG. `defeated` carries the Well's part in `extra`.
- **Holds** (`hold`, beat). It acts on the creatures of its `hits` kind in its ring that can be hit and are not held, hovering or resting: each gets `hold_ticks = hold_ms / 50`, a boss `hold_ms / 100`. A boss whose `hold_ms / 100` is 0 is passed over: no hold, no rest and no place in `held` (S19, A13e). `held` lists the first `HEAL_EVENT_IDS` of them. While `hold_ticks` is above 0 the creature does not move, its attack and break timers stop, and a due blink is lost, as a napping one's. When `hold_ticks` reaches 0, `rest_ticks` becomes `REST_TICKS`, 40. A hold is not a slow: a wake does not end it.
- **Sturdy gates** (`guard`). A gate is sturdy with the best `sturdy_pct` of the working Gatehouses whose reach holds its socket's center, and 100 otherwise. `GateState.sturdy_pct`, and the same for any socket in `routes()`, are worked out whenever a tower or a gate changes (built, upgraded, sold, knocked out, repaired, a card, a gate placed or moved) and on load. A breaker's timer runs down by `50 * (100 - slow_pct) * 100 / sturdy_pct`, which is today's rate at 100 and never below 50, because slows stop at 90 and `sturdy_pct` at 1,000. A change mid-break changes the rate at once and keeps the time so far.
- **Whole map.** A tower with `whole_map` can aim at any creature on the map that it can hit and aim at, and every map cell is near it.
- **Vanes** (`vane`). When a flyer appears (from an entrance, a release or a summon), its straight line from A to the base's center B is fixed, with `n` its length. The first working vane whose center V is within its reach of that segment bends it. Within reach uses the line test of 14.5 step 4, with E = D = B - A and r = reach * 200. First means the smallest `(V - A) . D` clamped to 0 to `D . D`, a tie to spot order. A bent line has two legs, A to V and V to B, each measured with `Sim.isqrt`, and `fly_length` is their sum. A vane whose center is A or B would make a leg of 0, so the pick passes over it and the next vane may bend the line (S21, A13e): a flyer released at a vane's center flies on, and a vane further along can still bend it. `fly_via` holds V's cell. The flyer's place is on the first leg while `flown` is at most its length, then on the second. A vane with `hover_ms` also sets `hover_ticks` to `hover_ms / 50` (a boss `hover_ms / 100`). The flyer that reaches V with `hover_ticks` above 0 stops there for the rest of that move and is hovering. `hover_ticks` runs down in step 2(g) only while it hovers, and at 0 the flyer flies on. The line, the bend and the hover stay for the flyer's life, whatever happens to the vane. Targeting reads `fly_length - flown` (4.7).
- **Hushes** (`hush`). Every tick, each creature of its `hits` kind in its ring that can be hit gets `hush_ticks = maxi(hush_ticks, hush_ms / 50)`. A hushed creature's attacks and burst are lost (15.5). `hushed` is sent for a lost attack that would have hit a tower, and in place of `burst` (S22, A13e). Nothing else changes: it still moves, breaks gates, heals and summons.
- **Crows** (`crow`, beat). It acts on the walkers in its ring that can be hit and are not bosses, hidden, cloaked, slippery and held ones included: up to `targets` of them with the most health left, a tie to the lower id, go home. It never acts on a flyer, low ones included (S23, A13e). Going home removes the creature at once, with no bounty, no lives, no burst, split or release, and `sent_home` is sent. It is gone for its wave.
- **Pounce.** Against a creature that is slowed, held, hovering or frightened, a tower with `pounce_pct` deals `Sim.pct_half_up(damage + bonus, pounce_pct)` before armor. It aims at such creatures first.
- **Growth** (Treehouse). Every hit of its shots, of every kind (plain, splash, pulse, line or jump), deals `Sim.pct_half_up(damage, 100 + growth)`, card effects already in `damage`, and then the Bakery bonus (S23, A13e). When a wave is cleared, each tower with `growth_step` raises `growth` by `growth_step`, up to `growth_max`: always without `tower_damage`, and only at full health with it. An upgrade keeps it, at most the new `growth_max`.
- **Steal.** A creature with `steal` that reaches the base costs no lives and takes its steal (15.21). `leaked` carries it in `gold`, 0 for every other creature.
- **Cloak.** A cloak stops only aiming (S17, A13d). A tower can aim at a creature with `cloak` only when the creature's center is within `cloak` of the tower's center, compared squared; a hilltop adds nothing to that. Everything that does not aim still reaches it: splash, pulses, the rest of a line, jumps, rings, sting ticks and thorns. The creature's own attacks do not change.
- **Lend and drum** (step 2(f)). A creature's `lent` is the best `lend.armor` among the other creatures with `lend` whose reach holds its center, and its `drum_pct` the best `drum.pct` the same way. A lender out of reach still lends; a napping one gives nothing (DM, 2026-10-27: a napping creature does nothing). Load works them out from the loaded positions, so the panels read right. Nothing in a tick reads them before step 2(f) works them out again, so a loaded game plays on as an unbroken one.
- **Cap.** After armor, fright and pounce, the damage of one hit, sting tick or thorns is at most `maxi(1, Sim.pct_half_up(max_health, cap_pct))`.
- **Climb.** A climber walks the breaker route (`EnemyState.breaker` is true). At a center whose next node is a closed gate: when the gate's `sturdy_pct` is above 100 it stops and breaks it as a breaker does, in its `break_ms`; otherwise it walks on into the gate's cell, sending `climbed`, and the gate stays closed for everyone else. A `"break"` climber breaks the gate as it leaves that cell's center (`gate_broken`, distances worked out again). A climber breaking a gate that stops being sturdy stops breaking and climbs it.
- **Slippery.** Only the hits on a tower's own picks touch it. A splash's other victims, pulses, the rest of a line, jumps, sting ticks and thorns skip it, and an aimed hit leaves it no sting. Rings, holds, hushes and crows still reach it (A13e).
- **Fluff.** In step 2(h), `calm_ticks` rises by 1, at most `fluff_ms / 50`. Any damage of 1 or more sets it to 0. When it is at `fluff_ms / 50` and health is below max, health becomes its max and `fluffed` is sent.
- **Speed.** `amount = rate * (100 - slow_pct) * (100 + drum_pct) * stone / 100,000,000`, where `stone` is `STONE_PCT` for a walker whose center is on a stone when its move starts, and 100 otherwise. Without drums and stones this is exactly today's move, and the product stays below 1.3 * 10^15. A blink ignores drums and stones.

Constants: `Battle.MAX_AURAS` 40, `MAX_PECKS` 3,000, `HILLTOP_REACH` 50, `STONE_PCT` 50, `REST_TICKS` 40. `MapShape.MAX_HILLTOPS` 4, `MAX_STONE_RUN` 3, `MAX_STONES` 8.

Tick order (RULES 8.1, 14.5, EXPANSION2 7.5). Today's steps keep their letters, and the new ones come after them:

1. Spawns: as today. A flyer's line, bend and hover are fixed as it appears.
2. Timers. (a) Each creature in id order, as today: bubble, slow, heal, break timer; a held creature's break timer stops, and the rate counts `sturdy_pct`. (b) Each creature in id order, as today: regrow, nap, dig, then the fright and low timers. Old Midnight's cloak is a dig, so it runs here with Burrowbelly's (request 18). EXPANSION2 7.5 lists it later in step 2, and G12 writes it here in RULES.md. (c) Each tower in spot order: `doze_ticks`, and a keep lamp's `build_idle`, run down. (d) Yawns. (e) Wake. (f) Lends and drums. (g) Each creature in id order: hush, hold or rest, and hover timers. (h) Fluff. (i) Each creature with `tower_attack`, in id order: its attack timer and a due attack (15.5). A tower at 0 health is knocked out at once.
3. Rings: Bells and Scarecrows in spot order, as today. Then Libraries, Cuckoo Clocks, Tinker's Sheds and Rooster Coops, each kind in spot order. A creature sent home leaves at once.
4. Movement: each creature in id order. Napping, held and hovering creatures stay. A due blink comes first, then the move with drums and stones, climbs, and a flyer's legs and hover.
5. Towers: sting ticks, then owed thorns, each in creature id order. Then hiding. Then attacking towers in spot order, skipping dozing and knocked out ones.
6. Defeats: naps, then bounties with Wells, bursts, splits and boss health events.
7. Wave checks: a cleared wave grows the Treehouses, then as today.

### 15.23 Events, queries, refusals and saves (3.1, 4.8, 5.6, 14.6, 14.7)

New events:

| kind | Fields |
|---|---|
| `&"mended"` | `cell: Vector2i` (the Tinker's Shed), `cells: Array[Vector2i]` (the towers mended, in spot order) |
| `&"thorns"` | `id: int`, `enemy: StringName`, `pos: Vector2i`: owed thorns land on it |
| `&"held"` | `cell` (the clock), `ids: Array[int]` (the first `HEAL_EVENT_IDS` held, in id order) |
| `&"burst"` | `id`, `enemy`, `pos`. A `tower_hit` follows for each tower it reaches. |
| `&"hushed"` | `id`, `enemy`, `pos`: a hush took an attack that would have hit a tower, or took a burst. For a burst it is sent in place of `burst` (S22, A13e). |
| `&"climbed"` | `id`, `cell` (the gate): a climber starts its step onto a closed gate |
| `&"sent_home"` | `cell` (the Rooster Coop), `tower: StringName` and `spec: int` (-1 below tier 3), as `fired` has them (A13d), `id`, `enemy`, `pos` |
| `&"fluffed"` | `id`, `enemy`, `pos` |

- `defeated` always carries `extra: int`, the Well's part of `gold`, 0 for none. `leaked` always carries `gold: int`, what a steal took, 0 for none (S19, A13e).
- `gate_broken` always carries `sturdy: bool`, true when the gate's `sturdy_pct` was above 100 as it broke, for the heavier break sound (S23, A13e).
- `tower_hit` carries `tower: StringName`, the type id of the tower hit (15.5, A13d).
- `fired`: a Firefly Jar lists its target and its jumps in hit order. A Kite Post is a line, as 14.6 says.

Queries:

- Every `numbers()` dictionary adds the stat fields of 15.21, 0 or false when absent: `jumps`, `jump_reach`, `mend`, `mend_all`, `build_step`, `build_max`, `build_keep_ms`, `thorns`, `peck`, `sting`, `sting_ms`, `well_pct`, `hold_ms`, `sturdy_pct`, `whole_map`, `hover_ms`, `hush_ms`, `pounce_pct`, `growth_step` and `growth_max`, beside 15.5's `max_health`. `reach` counts the cell's hilltop (15.20).
- `tower_numbers(cell)` adds `build` and `growth`, now.
- `enemy_numbers(id)` adds `held_ms`, `hushed_ms` and `hover_ms` (time left, 0 when not; `hover_ms` is above 0 only while the flyer hovers, not while a hover still waits ahead of it), `sting` and `sting_ms` (left), `pecks`, `lent`, `drum_pct` and `steal`. `armor` is the armor now, with the lend and the pecks, and `speed` counts drums and stones.
- `wave_preview(index)` rows add `steal: int`, the take at that wave's strength, 0 for none (S19, A13e). `enemy_numbers` gives `steal` the same way, at the creature's wave.
- `routes(closed)` entries (4.8) add `steps: Array[Vector2i]` and `fly_via: Vector2i`, so an entry is `{"entrance", "walk", "break", "cracks", "steps", "fly", "fly_via"}`, in that order (S20, S21, A13e). routes() now reads the towers too (Gatehouses and vanes), so the UI asks again when one of those changes (built, upgraded, sold, knocked out or repaired). `break` also shows when the next wave has a climber from that entrance. On that route `cracks` holds the closed gates that a breaker or a `"break"` climber from that entrance would break, and the sturdy ones that an `"over"` climber must break; `steps` holds the other closed gates that an `"over"` climber would climb. So a gate that a climber and a breaker both reach shows the crack. `fly_via` is the cell of the vane that would bend a flyer from that entrance now, or (-1, -1).

Refusals: `&"repairs_locked"` (15.5). The support kinds refuse `set_aim` with `&"no_aim"`.

Saves keep 14.7's rules: exact keys, all or nothing, every format still 1.

- Creature keys that are optional, 0 when missing, and written only when not 0, so a battle with none of them saves byte for byte as before **(architect)**: `hold_ticks`, `rest_ticks`, `hush_ticks`, `pecks`, `sting` and `sting_ticks`; on flyers only, `fly_via` (written when the line bends) and `hover_ticks`.
- Creature keys required on their kind and refused on any other: `attack_left` on a creature with `tower_attack` in a battle with `tower_damage` (15.5); `calm_ticks` on a creature with `fluff_ms`.
- Tower keys: `health` (15.5). On towers with `build_step`, `build` and either `build_id` (without a keep) or `build_idle` (with one); on towers with `growth_step`, `growth`. Each is optional and written only when not 0, `build_id` when not -1.
- Never saved, worked out on load: `lent`, `drum_pct`, `hovering`, `thorns` (0), `sturdy_pct` and the hilltop's reach.

`Battle.from_data` adds these checks, all or nothing:

| Field | Rule |
|---|---|
| attack_left | 1 to the creature's `every_ms * 100` |
| calm_ticks | 0 to `fluff_ms / 50`; at `fluff_ms / 50` only at full health (A13e) |
| hold_ticks, rest_ticks | 0 to 1,200 and 0 to `REST_TICKS`, never both above 0 |
| hush_ticks | 0 to 1,200 |
| fly_via, hover_ticks | flyers only. `fly_via` a build spot inside the map (S21, A13e) whose bend gives two legs above 0, and `flown` then 0 to the bent `fly_length`. `hover_ticks` 0 to 1,200, only with `fly_via`, and above 0 only while `flown` is at most the first leg. A flyer with `flown` equal to the first leg and `hover_ticks` above 0 is hovering, and a hovering flyer holds no `hold_ticks` (S21, A13e). |
| sting, sting_ticks | 0 to 100,000 and 0 to 1,200; both 0 or both above 0; a slippery creature holds none (S22, A13e) |
| pecks | 0 to `MAX_PECKS` |
| towers' build, build_id, build_idle | on towers with `build_step` only. `build` 0 to `build_max`; `build_id` -1 to 2^31 - 1, only without `build_keep_ms`; `build_idle` 0 to `build_keep_ms / 50`, only with it. As play leaves them (S17, A13d): `build_id` below `next_id`; `build` above 0 only with `build_id` 0 or more (no keep) or `build_idle` above 0 (keep); a knocked out tower holds none of the three. |
| towers' growth | on towers with `growth_step` only; 0 to `growth_max`; a knocked out tower holds none (A13e) |
| walkers | `_load_step` (14.3): a climber may be on a step into a closed gate's cell, and an `"over"` climber on a step out of one too. A `"break"` climber broke the gate it stepped off, and no walker stands still at a closed gate's center. |
| at once | A fourth tally beside the summoners', healers' and wakers': creatures with `lend` or `drum`. The `max_waves_running` largest add up to at most `MAX_AURAS`, 40. `Battle.create` refuses a level past it, as for the others (15.9). Real levels and runs stay far below: at most 6 Potlids and 6 Drumkins a wave (EXPANSION2 7.8), and no risk card adds either. |

Older saves keep loading: they hold none of these keys, A13c shortens no time and lowers no count they are checked against, and the data of regions 1 to 8 does not change. S8's and S13's fixtures load and play on equal.

### 15.24 Runs, the daily and custom maps (2.10, 3.4, 15.7, 15.9)

roguelite-engineer:

- run.json's tiers 5 to 12 are EXPANSION2 11.1's, one at each E{r}.1. A tier's `grid` takes 0 to 10 characters of `RunData.TIER_FEATURES`: tier 6 `"H"`, tier 9 `"S"`.
- `RunData.check` refuses a creature or boss of tiers 0 to `NORMAL_TIERS` that hurts towers (15.5), and MapAssembler sets `tower_damage` when one of the run's tiers 0 to its tier holds one (15.7). Both ask `Catalog.hurts_towers()`.
- **A pack with tower damage** (EXPANSION2 11.1). An Advanced run of tier 5 or more draws its band 3 pack only from the band 3 packs whose creatures or boss hurt towers (DM: band 3, not 2, because a band 2 pack already shows three new creatures and RULES 14.3 allows one new creature a wave) **(architect: the simplest rule that guarantees one; the roguelite engineer may propose another through the DM)**. `RunData.check` makes sure tier 5 has one, the Gnawler's, so every higher tier does too. Normal runs and the daily do not change, so the golden test holds.
- Cards: the 16 tower cards and 16 perks of EXPANSION2 11.2, with today's effect types and `tower_add` `health` (15.21). No new effect type.
- The daily does not change (EXPANSION2 11.4).
- **Boss strength in Advanced runs** (A13f; E9.3, commits 801ecab and c4f7df7; RULES 14.10, PROGRESSION 3.3). The `advanced` block of 15.7 gains one optional key, `boss_pct`, for example `"boss_pct": {"grumblesack": 120, "burrowbelly": 125}`. PROGRESSION 3.3 holds the values (A13g: the regions 10 to 13 tuning moved each halfway to 100, docs/design/TUNING_R10_13.md 1.7).
  - Shape: an object whose keys are boss ids and whose values are whole numbers from 100 to 1,000. Absent means the same as `{}`. Each key names a boss that leads at least one band 6 pack in packs.json, of any tier, so the four bosses of tier 0 (regions 1 to 4) may have one. An object holds a key once, so a boss has at most one entry. The rest of the block keeps its keys and checks (15.7).
  - Checks: `RunData.check` reads the shape with run.json. It checks the keys against packs.json, which it reads later, at the end of its load, and only when run.json has no other problem. The problem lines: "run.json: advanced.boss_pct: must be an object"; "run.json: advanced.boss_pct: has a key that is not a boss id", for a key not in id form, which the line does not repeat; "run.json: advanced.boss_pct.<id>: must be a whole number"; "run.json: advanced.boss_pct.<id>: must be 100 to 1000"; "run.json: advanced.boss_pct.<id>: names no boss of a band 6 pack".
  - The rule: in an Advanced run only, wave 18 takes its band 6 pack's boss wave strength times the percent of the run's tier over 100, rounded half up: `strength_pct`, or the tier's entry in `strength_pct_by_tier` (15.7; A13g, 15.29). When that pack's boss has an entry, the result is then times the entry over 100, rounded half up, and at most 1,000 (`RunData.STRENGTH_CEILING`). `MapAssembler.build()` applies it. Every other wave is unchanged. 15.7's check that `strength_pct` alone keeps every boss wave at 1,000 or below stays, and 15.29 checks each tier's entry the same way, so the `boss_pct` result is capped, never refused.
  - A normal run and the daily never read `boss_pct`, so their levels at tiers 0 to 4 do not change and the golden tests hold.
  - Saves: nothing new. The saved battle holds its level (5.6), so a run in progress keeps its boss wave whatever run.json says later.

```gdscript
# RunData (A13f)
var boss_pct: Dictionary[StringName, int]              # the checked map, boss id to percent; {} without it. Not part of advanced.
func advanced_boss_strength(strength: int, boss: StringName, tier: int = 0) -> int
    # wave 18's strength in an Advanced run of that tier, from its pack's boss wave strength and that pack's boss, by
    # the rule above. Only with the advanced block. A13g adds tier, which picks the percent (15.29).
```

sim-engineer, custom maps (15.9):

- `CustomMap.CHARS` holds the 17 characters a map may hold, without `H` and `S`.
- `WAVE_LIMITS` gains `potlid` 6 with S18 and `drumkin` 6 with S19, after `mistwisp`, so the `limits` order is mender, hootling, mistwisp, potlid, drumkin. Two waves then bring at most 24 of them and 4 bosses, inside `MAX_AURAS`, and a player who adds too many reads a line about that creature, not `crowded`. G11 or a later fold adds the two lines to RULES.md.
- `level_data()` sets `tower_damage` through `hurts_towers()`, so bursts count.
- New towers and creatures unlock as any others (CUSTOM_MAPS 4.7).

### 15.25 Theme, render, UI, audio, performance and tests

**Theme** (art-director; each E{r}.0, as docs/art/EXPANSION2_LOOK.md part two plans it, its section 13 in order):

- Silhouettes' `TOWERS`, `SPECS`, `CREATURES`, `BOSSES` and `FLYERS` take each region's cast. The Dropper, Dartling and Squallwing are flyers. A tower at tier 6 has ten looks (15.13).
- `MARKS` gains, each at the end when its region lands, so older marks keep their numbers: `stung`, `pecked` and `lent` (E11.0); `held` and `drummed` (E12.0); `hushed` (E15.0); `night` (E16.0). Each is a shape, never only a color. Cloaked, slippery and capped creatures show it in their own look. `night`, like `dug` (14.9), is drawn in place of the creature: it stands on the feet line, in 4 frames (A13d). Every other creature mark has its own place, so any of them can show at once.
- MapArt draws `H` (E10.0) and `S` (E13.0) as part of the ground (15.20).

```gdscript
# MapArt (E13.0)
static func draw_sturdy(canvas: CanvasItem, center: Vector2, cell: float, across: bool) -> void
    # stone pillars at the gate posts; drawn over draw_gate_at's CLOSED or FIXED look; across as there
static func draw_climb(canvas: CanvasItem, center: Vector2, cell: float, dir: Vector2i) -> void
    # A13d: the climb icon, an arched arrow that hops over the gate in the cell centered at center and lands
    # on the side dir points to; dir is the step the route takes across the gate
# Silhouettes (E16.0)
const GROWTH_ACORNS: Array[Vector2]                    # A13d: the acorns' places in the crown, in tower units; its size,
                                                       # 3, is the most draw_growth() draws, and the render reads it
static func draw_growth(canvas: CanvasItem, center: Vector2, size: float, steps: int) -> void
    # acorns in a Treehouse's crown, over draw_tower; steps is growth / growth_step, any value from 0 up,
    # drawn as 0 to GROWTH_ACORNS.size() acorns; center and size as draw_tower's
```

`sturdy_into()`, `climb_into()` and `growth_into()` draw the same into an `InkPen`. They stay the theme's own, as 3.9 says, except that MapAtlas bakes the acorns with `growth_into()`.

**Render** (render-engineer; V9 to V16), from the sim's state and events only, as EXPANSION2_LOOK 13 and 14 ask:

- Shots, one drawn shot per `fired`, so the cap of 96 holds: the spark's zigzag through `at`; the Lighthouse's beam, wider and brighter with `build`; pecks with wood chips; stings; a dove's streak; the Kite's ribbon to `to`; the fox's pounce; acorns.
- Tower attacks, from `tower_hit` and its `enemy`: Gnawler bites, the Lobber's pebble arc, the Dropper's drop, and one stomp ring for each stomping creature in a tick, however many towers it hits. A crumb burst when a decoy is hit, known by the event's `tower`.
- Marks: `stung` while `sting_ticks` is above 0, `pecked` with `pecks` above 0, `lent` with `lent` above 0, `held` while `hold_ticks` is above 0 or while hovering, `drummed` with `drum_pct` above 0, `hushed` while `hush_ticks` is above 0. Old Midnight while dug is drawn as `night` in place of the creature, where a digger shows `dug`; the render knows it by its id, `old_midnight`.
- Effects: `mended` (a hammer spark on each tower), `thorns`, `burst`, `climbed`, `sent_home` (a hop away in a puff, never hurt), `fluffed`, and coins for a `defeated` with `extra` above 0. `draw_growth` on each Treehouse with `growth` above 0.
- Gates and lines: `draw_sturdy` on each gate whose `sturdy_pct` is above 100. The climb icon, `MapArt.draw_climb()` with `dir` the step the route takes across the gate, on each gate in a route's `steps`, as the crack is drawn on each gate in `cracks` (A13d: the theme draws the icon, not the render); `routes()` never lists a gate in both, so the crack wins where both creatures reach it. A flight line bent at `fly_via` shows only bent, with a small dotted ring at the bend when the vane there has `hover_ms`.
- A range ring counts the hilltop, since it reads `stats.reach`. A `whole_map` tower has none.

**UI** (ui-engineer; U12a, then U15 to U22): EXPANSION2 5.9's damage strings (U12a); a panel row for each new number, with before and after values on upgrades (RULES 9.5); the hilltop line; "Whole map" in the range row; "Growth" with "30% of 50%"; the creature panel's statuses from `enemy_numbers` and its tower attack rows from the data; the level card's tower list; InfoScreen's new towers, creatures and bosses from the data, and hilltops and stepping stones, whose names are fixed text (14.1).

**Audio** (audio-engineer; each E{r}.0): a `fired` sound for each new attacking tower and its paths, and a sound or a deliberate silence for `mended`, `thorns`, `held`, `burst`, `hushed`, `climbed`, `sent_home`, `fluffed`, and a `leaked` with `gold` above 0. Frequent ones stay quiet and limited, as pops are. As built (A13e): a `defeated` with `extra` above 0 is a coin pop, a `gate_broken` with `sturdy` true a heavier break, `sent_home` picks its crow by `spec`, `burst` and `spawned` may pick by `enemy`, and a burster's own `tower_hit` events are silent, because its `burst` sounds for them all.

**Performance** (section 9, 15.15):

- No cost when absent, as in 14.12: no aura pass without a lender or a drummer, no attack loop without an attacker, no sting loop while nothing is stung, no stone check on a map without stones, and a cloak check only for a cloaked creature already in reach.
- The aura pass marks each cell with the lenders and drummers whose reach touches it and measures a creature only against its cell's, as the wake pass does (14.12). `MAX_AURAS` bounds it in a tampered save.
- A jump reads only the bucket cells within its reach. A bend costs at most 3 roots, once per flyer. A Dovecote reads every bucket cell, as a tower whose reach covers the map would. A creature sent home has left the map, for S10a's bucket reuse rule (14.12).
- EXPANSION2 7.8's limits, checked by tests/levels/: at most 80 creatures a wave on maps of up to 16 rows and 100 on taller ones, counting splits, and at most 6 Potlids, 6 Drumkins and 6 Leafcloaks a wave.
- Each of S16 to S23 adds its region's towers and creatures to the perf case of 15.15. V8 measures the most crowded wave of regions 9 to 16 on the Fold5.

**Tests** (section 10), beside 15.17. Each sim, render and UI step adds the rows of its region.

| Folder | Owner | Adds |
|---|---|---|
| tests/sim/ | sim-engineer | Every rule of 15.5 and 15.22 at its edges: the picks and decoys; the attack timer under slows, holds, hovers and naps; lost attacks; knock-outs and both repairs with each refusal; bursts and hushes; thorns summed and lost; jumps; mends; build ups with and without a keep; pecks to `MAX_PECKS`; sting ticks; Wells; holds and rests; sturdy rates mid-break; the whole map; bends (none, one, two vanes in reach, a tie, a leg of 0) and hovers; crows; pounces; growth; steals; cloaks; lends and drums with `MAX_AURAS`; caps; climbs (over, break, sturdy, sturdy lost mid-break); slippery; fluff; speeds; hilltops, stones and MapShape's new codes; the tick order; the events; the queries; `hurts_towers()` through releases; hostile saves for every key of 15.23; games saved mid-wave and played on equal, with each region's towers and creatures; the perf case |
| tests/save/ | sim-engineer | `CustomMap.CHARS` refuses `H` and `S`; the new `WAVE_LIMITS` rows; `Battle.create` refusing a map past `MAX_AURAS`; real levels and runs far below `MAX_AURAS`, as for `MAX_WAKERS` |
| tests/levels/ | level-designer | EXPANSION2 3.3, 4.4 to 4.7, 7.8 and 8.2 on regions 9 to 16: rows, tower lists, `tower_damage` through `hurts_towers()`, hilltops and stones through MapShape with the guides, and the wave limits |
| tests/run/ | roguelite-engineer | Tiers 5 to 12; `TIER_FEATURES`; `H` as a spot in segments; the band 3 pack rule from tier 5; the golden test |
| tests/theme/ | art-director | Each region's cast and marks; `H` and `S`; `ground_of`; `draw_sturdy` across and side on; `draw_growth` at 0, 1, 3 and 1,000 steps |
| tests/render/ | render-engineer | Each region's shots, marks and effects; one stomp ring for a stomp on many towers; `night` for Old Midnight while dug; sturdy gates, the climb icon and bent flight lines with the hover ring; no node leak |
| tests/ui/ | ui-engineer | The damage panels, Repair and Repair all with each refusal line; each region's rows; the hilltop line; "Whole map"; the level card's tower list |
| tests/audio/ | audio-engineer | Each new event kind and `fired` sound |

Owners: no new path. Everything here lands in a path its owner already holds (15.17), so the table in CLAUDE.md does not change. S20's `ROAD_CHARS` lines in src/run/ and src/theme/ land by their owners, or by a grant in S20's brief (15.18).

### 15.26 A13d: the requests of the build of 2026-12-03

The architect, 2026-12-03. The DM listed the contract change requests of that night's build: S16 and S17 (regions 9 and 10), the map maker, the looks of E13.0 and E16.0, and the sounds of region 16. Each was checked against the code in the working tree, and the sections named were edited in place, marked A13d. Bart's decisions of that day (CLAUDE.md) are in too: the names are approved (15.1, 15.18, 15.19); a custom map above tier 3 offers at most 12 towers (row 4); and the score rule stays as written, so 15.6 keeps it.

| # | From | Request | Answer | Where |
|---|---|---|---|---|
| 1 | S16 | `tower_hit` carries `tower: StringName`, the type id of the tower hit | Accepted. Audio has no Battle, and a hit on a decoy sounds and looks different: a crunch and crumbs. | 15.5, 15.23, 15.25 |
| 2 | S14 | `result()`'s `score`, `score_life` and `score_worth` are 0 unless the battle is WON | Accepted, as `score()` is | 15.6 |
| 3 | S15 | `CustomMap.is_map_id(value)` | Accepted as public: `from_data`, SaveStore, SavedGame and the App share one rule for a map id | 15.9 |
| 4 | Bart | At most 12 towers on a custom map whose top tier is above 3 | `CustomMap.MAX_HIGH_TIER_TOWERS`, 12. Code 12, `towers`, gains the case `many` after `locked`. `from_data` keeps `LevelData.MAX_TOWER_KINDS` as its ceiling, so an older map with more still loads and can be fixed. `new_map` takes top tier 3 when more than 12 towers are unlocked (DM), and the highest unlocked otherwise. Setup refuses a step past the cap. A saved custom battle holds its level and is not checked against the cap, so one saved before it still resumes. | 15.9, 15.11 |
| 5 | S17 | The play check reads only MapShape's tunnels, bridges and slides | Accepted: `CustomMap.SHAPE_CODES`. A custom map never holds `H`, so the hilltop code never applies to one. | 15.9 |
| 6 | E13.0 | The climb icon in the theme, `MapArt.draw_climb()` | Accepted. The render calls it as it calls `draw_sturdy()`, where EXPANSION2_LOOK 10.4 and 15.25 had the render draw the icon itself. | 15.18, 15.25 |
| 7 | E16.0 | `Silhouettes.GROWTH_ACORNS` | Accepted: its size, 3, is the most acorns `draw_growth()` draws, and the render reads it | 15.25 |
| 8 | E16.0 | `night` takes Old Midnight's place, as `dug` takes a digger's | Accepted | 15.25 |
| 9 | S17 | `H` a spot in `GRID_CHARS`; `LevelData.hilltops` and `is_hilltop()`; `HILLTOP_REACH` 50; MapShape's `hilltops` with `many` and `share`, `MAX_HILLTOPS` 4 | Already the contract (15.20, 15.22), and the code matches. Added: `H` lands with S17 and `S` with S20, `is_hilltop()` is false outside the map, and `of_grid` finds hilltops. | 15.9, 15.20 |
| 10 | S17 | A hit a bubble blocks still counts for the build up | Accepted: it is still a hit on that creature, as it is for a spark's jump (S16) | 15.22 |
| 11 | S17 | No block holds both `jumps` and `build_step` | Accepted: a build up belongs to one hit on one creature | 15.21 |
| 12 | S17 | Load checks so that a saved build up is one that play can leave | Accepted: `build_id` below `next_id`; a build up above 0 belongs to a creature or is still fading; a knocked out tower built nothing | 15.23 |
| 13 | S17 | Thorns are a plain hit: a bubble blocks them, then armor (at least 1), fright and the cap; no slow or Bakery bonus; the event only when they land; dropped when the battle is lost in that tick | Accepted | 15.22 |
| 14 | S17 | Decoys first for `costly` as well as `nearest` | Already the contract, and the code matches | 15.5 |
| 15 | S17 | A cloak stops only aiming | Accepted and written out: whatever does not aim still reaches it, and its own attacks do not change | 15.22 |
| 16 | S16 | Kind `mend` with `mend` and optional `mend_all`; `jumps` and `jump_reach` on attack blocks; `mended` with `cell` and `cells`; run.json's `advanced.level` a campaign level | Already the contract (15.7, 15.21, 15.23), and the code matches | none |
| 17 | audio | `sent_home` carries `tower` and `spec`, as `fired` does | Accepted, for the reason `fired` carries them (3.1): the Rooster Coop's paths crow differently, and audio has no Battle. S23 sends both. The audio already reads `spec` and plays the plain crow when it is missing. | 15.18, 15.23 |

Found while checking, and fixed in place:

- Catalog takes `build_keep_ms` only as a multiple of 50, so `build_keep_ms / 50` is exact (15.21).
- A decoy's blocks hold no `reach`: Catalog refuses the key (15.21).
- `save_map` also returns false for a map that would not load back through `from_data` (15.9).
- 3.9 called `InkPen` internal to src/theme/, but MapAtlas has baked its sheet with it since V4. 3.9 now names that exception.

Two points where the DM's list and the code differ, and the contract follows the code: `draw_growth()` takes `size`, the cell side as `draw_tower()` takes it, where the list said `cell`; and `GROWTH_ACORNS` is an `Array[Vector2]` of 3 places, not a count.

Tests landed with the code: tests/sim/ `tower_hit`'s `tower` and region 10's rows; tests/save/ the `many` case at its edges and in its order, `new_map` past 12 unlocked towers, and `SHAPE_CODES`; tests/ui/ Setup's two refusals and an older map of 20 towers; tests/theme/ `draw_climb` in four directions; tests/audio/ the crow by `spec`. S23 adds `sent_home`'s fields to its tests/sim/ rows.

Owners: no new path, so the table in CLAUDE.md does not change.

### 15.27 A13e: the requests of regions 12 to 16

The architect, 2026-12-03. The DM listed the contract change requests of the sim steps S19 to S23 (regions 12 to 16), of U15, and of the sounds for those regions, and asked whether 15.24 already draws the Advanced run's pack with tower damage from band 3 (EXPANSION2 11.1). Each was checked against the code in the working tree, and the sections named were edited in place, marked A13e.

| # | From | Request | Answer | Where |
|---|---|---|---|---|
| 1 | S19 | `steal` in `wave_preview` rows and in `enemy_numbers` | Accepted: the take at that wave's strength, 0 for none | 3.1, 15.23 |
| 2 | S19 | A boss hold that rounds to 0 ticks is skipped | Accepted: no hold, no rest and no place in `held` | 15.22 |
| 3 | S19 | `hold_ms` is a multiple of 50 | Accepted. Catalog asks the same of `hover_ms`, `hush_ms` and `fluff_ms`, so every `/ 50` in 15.22 is exact. | 15.21 |
| 4 | S19 | `defeated` always carries `extra`, and `leaked` always carries `gold` | Accepted, 0 for none, so no reader needs a default | 15.23 |
| 5 | S20 | `routes()` entries hold `entrance`, `walk`, `break`, `cracks`, `steps` and `fly` | Accepted, in that order, with S21's `fly_via` last | 4.8, 15.23 |
| 6 | S21 | The vane pick passes over a vane that would make a leg of 0 | Accepted, as the code does it: the next vane along may bend the line, where the old words left it straight | 15.22 |
| 7 | S21 | A loaded `fly_via` must be a build spot | Accepted | 15.23 |
| 8 | S21 | `enemy_numbers`' `hover_ms` is above 0 only while the flyer hovers | Accepted: a hover still ahead shows 0 | 15.23 |
| 9 | S21 | A hovering flyer cannot be saved with a hold | Accepted: no clock holds a hovering creature | 15.23 |
| 10 | S22 | `hushed` is sent when a lost attack would have hit a tower, and in place of `burst` for a hushed burster | Accepted. A hushed attack with no tower in reach sends nothing, since it would have hit nothing. A hushed burster sends `hushed` even with no tower in reach. | 15.5, 15.22, 15.23 |
| 11 | S22 | A loaded slippery creature holds no sting | Accepted, as play leaves it | 15.23 |
| 12 | S23 | `gate_broken` gains `sturdy: bool` | Accepted: always sent, true when the gate was sturdy as it broke. The audio plays a heavier break for it. | 3.1, 15.23, 15.25 |
| 13 | S23 | Crows pass over flyers, low ones included | Accepted: RULES 5.15 keeps a low flyer a flyer for every rule but aiming and hitting, and crowing is neither | 15.22 |
| 14 | S23 | Growth multiplies the damage, rounded half up, before the Bakery bonus, for every shot kind | Accepted | 15.22 |
| 15 | U15 | On 14 and 15 row maps with a hint or Twist, the scroll's bottom room also holds the hint banner | Accepted, as the code does it: on every map that scrolls, in portrait. 15.4 also lacked U12a's room for the Repair all bar, now added. | 15.4 |
| 16 | audio | The sounds of regions 12 to 16 | 15.25 now says what was built: a coin pop for `extra`, the sturdy break, the crow by `spec`, `burst` and `spawned` by `enemy`, and a burster's own hits silent | 15.25 |

Already the contract, and the code matches, so nothing was edited for these: S19's `held_ms` and `drum_pct`, at most 6 Drumkins a wave on a custom map, and lenders and drummers sharing `MAX_AURAS` (15.9, 15.23); S20's stones (at most 8, straight runs of at most 3, never beside a tunnel, bridge, slide or stump tile, and none on a custom map), `sturdy_pct` worked out and never saved, the two climbs and `climbed`, a knocked out Gatehouse counting for nothing at once, and `whole_map` (15.20 to 15.23); S22's `hushed_ms`; S23's `sent_home` and `fluffed` fields and the `growth` and `calm_ticks` keys (15.23). The band 3 pack of EXPANSION2 11.1 has been the contract since b79caf2 (15.7, 15.24, 15.25), and src/run/ draws it that way. EXPANSION2.md still quotes the old band 2 words in its opening notes and in 11.1.

Found while checking, and fixed in place:

- Catalog refuses `fluff_ms` beside `nap_ms`, since a napping creature does nothing (15.21).
- Load refuses growth on a knocked out tower, and a creature at the full calm count below full health, as play leaves neither (15.23).
- The load row for walkers says what `_load_step` lets a climber do (15.23).
- Holds and hushes reach slippery creatures, as rings and crows do (15.22).
- Step 2(g) lists the timers in the order the code runs them. They touch different fields, so nothing played changes (15.22).
- routes() reads the towers now, so the UI draws the lines again when a vane or a Gatehouse changes (15.23).
- 15.4's promise for a map that scrolls now names the dock with the hint banner and the Repair all bar, not only the strip.
- 3.1 and 4.8 point to what A13 and A13c add: `steal`, the new state of TowerState, EnemyState and GateState, `gate_broken`'s field, and routes()'s keys. 15.9's `WAVE_LIMITS` line shows the Potlid and Drumkin entries as landed.

Two points where the DM's list and the code differ, and the contract follows the code: U15's bottom room holds the hint banner on every map taller than 13 rows, not only those of 14 and 15 (the only tall maps so far), and it holds the Repair all bar's room too; and Catalog asks a multiple of 50 of four times, not only of `hold_ms`.

Tests landed with the code: tests/sim/ region 12's boss hold that rounds to 0 and the `gold` of every other leak; region 13's `sturdy` on `gate_broken` and routes() with climbs and cracks; region 14's leg of 0, `fly_via` last in routes(), and hostile bends and hovers (a road cell, a hold while hovering); region 15's hushes with and without a tower in reach, the hushed burster, and a slippery creature with a sting; region 16's growth before the Bakery bonus, the creatures that go home and those that never do, and hostile growth and fluff saves; tests/audio/ the sturdy break; tests/ui/ the real tree check that every cell of a tall map scrolls clear of the dock and the hint.

Owners: no new path, so the table in CLAUDE.md does not change.

### 15.28 A13f: boss strength in Advanced runs and the kept effect limit

The architect, 2026-12-04. Two changes landed in code on main before the contract had them. Each was checked against the code, and the sections named were edited in place, marked A13f.

| # | From | Change | Where |
|---|---|---|---|
| 1 | E9.3 (801ecab), then c4f7df7 | run.json's `advanced.boss_pct`: a percent for each boss that leads a band 6 pack, of any tier, that scales its boss wave in Advanced runs only, after `strength_pct` and at most 1,000. `RunData.boss_pct` and `RunData.advanced_boss_strength()`. Nothing new is saved. | 3.4, 15.7, 15.24 |
| 2 | E15.1 (74330b4) | `Modifiers.MAX_KEPT` goes from 64 to 128: the most kept card effects a battle holds and a save loads, and the longest list `Modifiers.check` takes, which was also 64. The test that stacks every real card, past what play allows, had reached 65. Play keeps at most 51, and every older save loads. | 2.8, 3.1, 5.6 |

Where the DM's list and the code differ, the contract follows the code:

- The key rule is the revised one: a key names a boss that leads a band 6 pack, so the bosses of tier 0 may have one, and the real data gives them one. The first rule, a boss listed in some tier's `bosses`, is gone with its line "names no boss of a run tier".
- A key not in id form is a problem too, with its own line, and every problem line starts with "run.json: ".
- The keys are checked against packs.json only when run.json has no other problem.
- `Modifiers.check` takes a list of up to 128 effects for every use. The smaller limits of each use (a Twist 8, a risk card 8, a card 1 to 3) are kept where that use is checked, so 2.8 says where.

Tests landed with the code: tests/run/test_boss_pct.gd (the shape and each refusal with its line, the bosses of tier 0, the rounding and the cap, only the boss wave changing, normal runs and dailies at tiers 0 to 4 unchanged by it and tiers 1 to 4 equal to the golden file, a saved run that plays on equal and keeps its boss wave after the data changes); tests/sim/ 128 effects passing and 129 refused, a save at the old limit of 64 loading, and a check that the limit never drops below 64; tests/save/ a real run keeping at most half the limit.

Owners: no new path, so the table in CLAUDE.md does not change.

### 15.29 A13g: strength by tier

The architect, 2026-12-04. The roguelite engineer's step R12 added one optional key to run.json's `advanced` block, for the regions 10 to 13 tuning (E10-13.3, docs/design/TUNING_R10_13.md 1.7; RULES 14.10, PROGRESSION 3.3). It was in the code before the contract had it. It was checked against the code, and 3.4, 15.7 and 15.24 were edited in place, marked A13g. The same tuning moved each `boss_pct` value halfway to 100. That is data, not a rule, so only 15.24's example changed.

- **Shape.** For example `"strength_pct_by_tier": {"7": 100, "8": 100, "9": 100, "10": 100, "11": 100, "12": 100}`, as data/runs/run.json has it now. PROGRESSION 3.3 holds the values. It is an object whose keys are tier numbers and whose values are whole numbers from 100 to 1,000. A key is a whole number written plainly in at most 3 characters: no plus sign, leading zero, space or decimal point. It names a tier from `RunData.BY_TIER_FIRST`, 5, to the number of tiers run.json lists, at most `MAX_TIERS`, 12. Absent means the same as `{}`. An object holds a key once, and only the plain form passes, so a tier has at most one entry. `RunData.advanced` keeps its shape: the map is kept apart, as `boss_pct` is.
- **The rule.** An Advanced run takes the percent of its tier, `advanced_strength_pct(tier)`: the tier's entry, else `strength_pct`. Its tier is the one it started with, `clampi(progress.tier(game), 0, game.run.tiers.size())` (15.7), and the run saves it (14.8). `MapAssembler.build()` multiplies the level's own `strength` and waves 1 to 17 by it, rounded half up. Wave 18 takes its band 6 pack's boss wave strength times the same percent, rounded half up, then times its boss's `boss_pct` when the boss has one, at most 1,000 (15.24). So with the values above, tiers 5 and 6 keep `strength_pct`, and at tiers 7 to 12 waves 1 to 17 come at a normal run's strengths.
- **Checks.** `RunData.check` reads the shape with run.json, after `tiers`. At the end of its load, and only when run.json has no other problem, it checks each entry, lowest tier first, against what a run of that tier can meet: wave 17 (`strength_start` plus 16 times `strength_step`) and the boss wave of every band 6 pack of that tier or below. A percent that takes any of them above 1,000 is refused, never capped. 15.7's check of `strength_pct` stays as it was, over wave 17 and the band 6 packs of every tier. So before `boss_pct` every wave of every Advanced run is at 1,000 or below, and only the `boss_pct` step is capped.
- **The problem lines.** "run.json: advanced.strength_pct_by_tier: must be an object"; "run.json: advanced.strength_pct_by_tier: has a key that is not a tier number", for a key not written plainly, which the line does not repeat; "run.json: advanced.strength_pct_by_tier.<n>: names no tier above 4 that run.json lists", for a plain number outside 5 to the tier count, negative ones included; "run.json: advanced.strength_pct_by_tier.<n>: must be a whole number"; "run.json: advanced.strength_pct_by_tier.<n>: must be 100 to 1000"; "run.json: advanced.strength_pct_by_tier.<n>: wave 17 would be above 1000"; "run.json: advanced.strength_pct_by_tier.<n>: the boss wave of <pack id> would be above 1000". The two lines of the `strength_pct` check keep their old words, which do not start with "run.json: ".
- **Who uses it.** In play, only `MapAssembler.build()`, for an Advanced run, through `advanced_strength_pct()` and `advanced_boss_strength()`. A normal run and the daily build with 100 and stop at tier 4, below every key, so their levels at tiers 0 to 4 do not change and the golden tests hold.
- **Saves: nothing new.** The saved battle holds its level (5.6), and loading a run never builds its level again, so a run in progress keeps its strengths whatever run.json says later.

```gdscript
# RunData (A13g)
const BY_TIER_FIRST: int = NORMAL_TIERS + 1            # 5: the lowest tier a key may name
const STRENGTH_PCT_MIN: int = 100                      # the limits of strength_pct and of every entry
const STRENGTH_PCT_MAX: int = 1000
var strength_pct_by_tier: Dictionary[int, int]         # the checked map, tier to percent; {} without it. Not part of advanced.
func advanced_strength_pct(tier: int) -> int           # the tier's entry, else advanced.strength_pct; 100 without the advanced block
func advanced_boss_strength(strength: int, boss: StringName, tier: int = 0) -> int
    # 15.24's wave 18 at that tier's percent. The default, tier 0, never has an entry, so it gives A13f's result.
```

Tests landed with the code: tests/run/test_strength_by_tier.gd (no key, `{}` and good maps; `advanced` keeping its shape; bad shapes, keys and values refused, and the words of each line; the ceiling at each tier for wave 17 and for the boss waves of that tier and below, one percent over refused; `strength_pct` still checked over every pack; a tier with no entry taking `strength_pct`, and 100 without the block; the boss arithmetic by tier, with `boss_pct` on top and capped; every wave and the level's own strength at the tier's percent; a session reading its own tier's entry and no other; normal runs and dailies unchanged, and tiers 1 to 4 equal to the golden file with a map; the same seed giving the same level; a saved run keeping its level after the data changes). tests/run/test_advanced.gd, test_boss_pct.gd and test_tier_5.gd to test_tier_12.gd allow the key or read the tier's percent, and tests/save/test_content_tiers.gd drops the key when it cuts the tier list.

Owners: no new path, so the table in CLAUDE.md does not change.
