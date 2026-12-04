# Region 9 tuning (E9.3), with the Advanced run's first numbers

Owner: game designer. 2026-12-03 (task E9.3). Answers the region 9 balance report, docs/balance/region9-2026-12-03.md (E9.2). RULES.md, PROGRESSION.md and EXPANSION2.md hold the rules and numbers; this file says what changed, why, and how it was checked. Section 5 lists every text a player sees that changes. Bart left tuning to the DM (CLAUDE.md, 2026-10-28 and 2026-12-02), and the DM made the calls in the task brief. Where the brief left me a choice, this file says what I chose.

Every number of mine was measured on clean copies of 82881d0 (regions 9, 10 and 11 in), with the balance analyst's E9.2 tools from the working tree and, for the Advanced run, the roguelite engineer's `advanced.boss_pct` code from the same working tree. The seeds are the analyst's, so each row compares with the report's.

## 1. Decisions

### 1.1 Rumblefoot's stomp: 30, not 20

The analyst's recommendation 2, as the DM decided. data/stats/enemies.json, `rumblefoot`, `tower_attack.damage` 20 becomes 30. Reach 1.5 and every 5.0 s stay.

- At 20 the stomp dealt 4 a second to each tower in reach, and a Patch Crew mends 3, 4, 4 and 5 a second for each tower, so from tier 4 it cancelled the stomp. At 30 the stomp deals 6 a second, above every Patch Crew tier, as EXPANSION2 6.18 wants.
- No level result depends on it: 9-6's plain and hinted recipes win the same placements with the same lives (3.3).
- The panel line reads "Tower damage 30 every 5.0 s". The card line has no number and stays.

### 1.2 The Advanced run: strength 1.75, Rumblefoot's packs, a percent for each boss, and 650 gold to start

The analyst's recommendation 3, as the DM decided, with two changes of mine. Both answer this step's Sling Post and Jar numbers, which the analyst's fit did not have (3.6).

- data/runs/run.json, `advanced.strength_pct`: 150 becomes 175.
- data/segments/packs.json, the boss wave of `b6_rumble_gorge`: 60 becomes 300, and of `b6_rumble_stones`: 50 becomes 250. Only Advanced runs draw them (run tier 5), so no normal run changes. At 1.75 they play at 525 and 438 (rounded half up).
- data/runs/run.json, a new `advanced.boss_pct` map (contract 15.24, added by the roguelite engineer in this task): `burrowbelly` 150, `glimmertoad` 145, `old_hayrick` 155, `snowsnore` 160. A boss wave's strength becomes min(round(round(pack times 1.75) times the percent), 1000), each rounding half up. The analyst fitted 155, 170, 175 and 180 with the old tower numbers. With this step's, those gave Glimmertoad 30% and Old Hayrick 41% of the runs that reached them (bar 45% to 70%): a bot's run leans on the Sling Post and the Jar, flyers included, and both now grow slower past tier 3. With the lower percents the four win 52%, 48%, 64% and 45%.
- data/runs/run.json, `advanced.start_gold`: 450 becomes 650, so Relaxed starts with 980, not 680 (RULES 11's rule). This one is mine, not the report's. At 450, with the slower Sling Post, the 16 strategies together won 24.3% (bar 25% to 45%), and 93 runs of 800 ended in waves 1 to 6 (the analyst's fit: 37), 87 of them tall: a tall strategy takes its starting Sling Post up first, and that Sling Post's first steps are now small. More gold at the start is the lever in the Advanced block that reaches those waves. At 650 the 16 win 39.1%, the best strategy 62%, 13 runs end in waves 1 to 6, and won runs last 12.6 minutes (bar 12 to 18).
- The other four bosses get no percent yet. The data check takes only a boss that a run tier of run.json lists, and these four, the bosses of regions 1 to 4, belong to tier 0, which run.json does not list. I measured them with copies of packs.json instead (3.6). The analyst's percents (`grumblesack` 160, `ironshell` 130, `moon_moth` 195, `old_tusk` 155) put three of them under the band with this step's towers (42%, 22% and 32%). Refitted to 140, 130, 140 and 130, all nine bosses land inside it (45% to 64%), and the 16 together win 32.3%, the best strategy 56%. A contract change request asks that the check take every boss of a band 6 pack, and that run.json then get the refitted four (2.2). Until then those four come at 1.75 alone and win 76% to 86%.
- Rumblefoot gets no percent: its packs already carry its strength.
- **Tiers 4 to 6 stay flagged** (PROGRESSION 6.3): tall strategies win 30.0% and wide ones 48.3%, more than 10 points apart. The analyst's fit had them 4.5 apart. The gap opens in waves 7 to 10: band 3, which in an Advanced run is always one of the two Gnawler packs (RULES 14.10), and the first wave of band 4. 169 tall runs of 400 end there, and 26 wide ones. Section 6 (question 3) gives the cause and the options; none is in my files.

### 1.3 No lone attacker on region 9

The largest miss of the report: a lone Sling Post or a lone Firefly Jar (with Bells, Scarecrows and Bakeries, and no other attacking tower) earned three stars on 9-1, 9-2, 9-4, 9-5 and 9-6 (RULES 12.6, No super tower). The DM ruled out the analyst's 4a, because it changes the Quickshot's and Stone Sling's tier 3 numbers, which regions 1 to 8 use, and 4b as tested, because it took the hinted recipe on 9-6 down to 3 lives. The levers left were the Sling Post's tiers 4 to 6, the Firefly Jar at any tier, region 9's waves, spots and gold, and tier caps.

What changed (data/stats/towers.json and four level files):

| Path or level | Before | Now |
|---|---|---|
| Quickshot, tiers 4, 5, 6 | damage 9, 11, 15, reload 0.15 s from tier 4 | damage 9, 9, 12, reload 0.2 s at tier 4 and 0.15 s from tier 5 |
| Stone Sling, tiers 4, 5, 6 | damage 28, 36, 50 | damage 22, 29, 40 |
| Firefly Jar, tiers 1 and 2 | price 120, 130 | price 140, 150 |
| Far Flicker, tier 3 | damage 18 | damage 14 |
| Firefly Swarm, tiers 4, 5, 6 | damage 17, 23, 30 | damage 14, 14, 20 |
| Far Flicker, tiers 4, 5, 6 | damage 26, 34, 45 | damage 16, 21, 28 |
| 9-2, waves 9, 11, 12 | strength 315 | 345 |
| 9-5, waves 9, 10, 12 | strength 245, 250, 260 | 270, 275, 285 |
| 9-6, waves 9, 11 | strength 280, 295 | 310, 325 |
| 9-4, wave 12 (the last) | strength 215, 8 Shellbacks, 2 Gatecrashers | strength 235, 14 Shellbacks, 3 Gatecrashers |

Prices of tiers 4 to 6, reach, jumps, jump reach and reloads not named above stay. The crowd waves (9-2 wave 10, 9-5 wave 11, 9-6 wave 10, the Pips at 210), 9-6's boss wave and 9-4's other waves stay, and so do 9-1 and 9-3.

Why each:

- **The Sling Post's and the Jar's tiers 4 to 6 grow slower than other attackers'**: about 1.15, 1.5 and 2.0 times tier 3's power at the usual prices, not 1.45, 1.9 and 2.5. Both towers hit walkers and flyers, and the report found that at the usual growth "a pair of paths of one tower is enough" for region 9's waves. Every kept lone three-star build held a tier 4 path or more. For the Sling Post this is the one lever that leaves regions 1 to 8 alone, and it reaches every lone build. It is a new exception to PROGRESSION 1.4, now written there and in RULES 5.16.
- **The Quickshot's reload stays 0.2 s at tier 4.** Its rate was the biggest single jump (from 5.0 to 6.7 shots a second at tier 4). Now tier 4 adds damage, tier 5 the rate and the reach, tier 6 damage.
- **The Jar costs 140 and 150.** When both jumps land, a tier 1 Jar at 120 gave 15 damage a second for each 100 gold, against a Sling Post's 12. At 140 and 150 a full chain gives about a Sling Post's value (12.9 and 9.3 against 12 and 9.5), and a short chain less. The total to tier 3 is 520, not 480.
- **The Far Flicker deals 14 at tier 3.** At 18 its three hits gave nearly the Swarm's power (54 against 60) on top of its long jumps, and every lone Jar build paired the two paths. At 14 (42) the long jumps are what it pays for.
- **The Firefly Swarm's tier 5 stays at 14 damage**, with its fifth jump and reach 3.5. At 15 a kept lone Jar build still earned three stars on 9-4 with all 20 lives; at 14 the best kept 10 (3.2). The upgrade to tier 5 shows "Jumps 4 -> 5" and the reach, not damage.
- **The DM's call 1, the Swarm's 19 and 25 at tiers 5 and 6, is replaced** by these numbers. The brief allowed it ("unless your lone-Jar lever below makes it unneeded"). With 19 and 25, the Sling Post change, and even the Far Flicker cut to 16, a lone Jar still earned three stars in 23 of 28 kept builds on 9-2 and 19 of 28 on 9-5 (3.2).
- **The late waves of 9-2, 9-5 and 9-6 are about 10% stronger** (9-2's three late waves by 30 points, to 345). Tower numbers alone did not close every level without taking the recipes down. A lone build needs 15 lives at the end for its third star, while a recipe only needs to win, so stronger late waves took the third star from lone builds and nothing from the recipes on these three levels (3.2, 3.3). 9-2's late waves are now above its level strength of 315 and region 9's band of 310 to 335 (EXPANSION2 2.9). That column gives each level's strength, and a wave may set its own (RULES 6.4, 12.5). The crowds stay, because one Prize Pumpkin pops a Pip up to strength 250.
- **9-4's last wave is harder, and only that wave.** The replays said the Swarm's tier 5 at 14 was enough, but the fresh lone search on seed a still found 39 three-star Jar builds (six Jars and one or two Scarecrows, a Far Flicker at tier 5, 15 to 20 lives). The 14 builds it kept held 20 lives to the start of wave 12 and lost their only lives there, while the recipes lose all of theirs before wave 7. So wave 12 is the lever: strength 235 and more armor (14 Shellbacks, 3 Gatecrashers), which a chain of sparks handles worst. The same search then found no three-star build, and both recipes keep exactly what they had (3.2, 3.3). Neither part alone was enough: with only the extra armor, or only the strength, 8 of the 14 still earned three stars. Raising waves 9 and 11 too cost the hinted recipe 4 lives (18 to 14). A top tier of 4 on 9-4 also closed the kept builds, but would be a step back after 9-3 teaches tier 5, and changes the DM's tier table (PROGRESSION 1.2).

### 1.4 9-5's hint

The analyst's suggestion S1: the hint sent players to a Tinker's Shed early, and a recipe that builds one as its seventh tower lost every placement. data/levels/r9_l5.json and EXPANSION2 8.4:

- Before: "Tinker's Sheds mend damaged towers near them during waves."
- Now: "Keep towers back from Gnawlers. A Tinker's Shed mends the ones you can't." (73 characters; the cell and the highlight stay.)

It teaches the order that wins: reach first, the Shed for the towers that must stand by the road. The highlighted spot beside the two spots nearest the road still suits a Shed.

### 1.5 The Master Tinker

The analyst's suggestion S2: the Master Tinker was almost never built (10, 13 and 12 of 400 kept three-star builds at tiers 4, 5 and 6, against the Patch Crew's 243, 54 and 20). The DM left the fix to me: two targets from tier 5, or a lower price.

- data/stats/towers.json, `master_tinker`, `high_tiers` mend 12, 15, 18 becomes 15, 19, 23. Prices and reach stay.
- Why mends, not targets: a second target makes it a small Patch Crew, and blurs the two jobs (one tower mended fast, or every tower slowly). It mends one tower a second, like an attacker hitting one creature, so its mends now grow like an attacker's damage (1.5, 1.9 and 2.3 times tier 3's 10), another exception to PROGRESSION 1.4.
- At 12, 15, 18 a Patch Crew of the same tier mended more in all once three or four towers were hurt. Now it takes four towers at tier 4 and five at tiers 5 and 6. Tier 6's 23 stays just below what one stomp at 30 deals to four towers in a second (24), as EXPANSION2 6.18 asks of a Shed: it can save one precious tower, which is its job, but not a whole cluster.
- Not a lower price: the Shed's tier 1 and 2 are shared with the Patch Crew, and tier 4 to 6 prices follow PROGRESSION 4.1 on every path.

### 1.6 Not changed, on purpose

- Regions 1 to 8, normal runs and the daily: no number they read changes (3.7).
- The tier 3 numbers of the Sling Post, and the Quickshot's and Stone Sling's card lines.
- The tiers 4 to 6 prices of every path, and the Patch Crew.
- Creature counts. The analyst's count lever (+25%) broke the recipes on 9-5 and 9-6.
- The fair pack bar of the Advanced run (S3 of the report) and Triple Bow's lead at tier 6 (S4): design calls beyond this task, in section 7.

## 2. Changes per owner

### 2.1 Game designer (done in this step)

- data/stats/enemies.json: `rumblefoot` `tower_attack.damage` 30.
- data/stats/towers.json: the numbers of 1.3 and 1.5.
- data/levels/r9_l2.json, r9_l5.json, r9_l6.json: the wave strengths of 1.3; r9_l4.json: wave 12 of 1.3; r9_l5.json: the hint of 1.4. Nothing else in them changes.
- data/segments/packs.json: `b6_rumble_gorge` and `b6_rumble_stones` boss waves, 300 and 250.
- data/runs/run.json, the `advanced` block: `strength_pct` 175, `start_gold` 650, and `boss_pct` with four bosses.
- RULES.md (the change note, 5.2, 5.16, 5.17, 6.7, 11, 14.10), PROGRESSION.md (1.4, 1.10, 1.11, 3.3, 8), EXPANSION2.md (the change note, 2.9, 5.2, 6.1, 6.18, 6.20, 7.3, 8.4) and this file.

### 2.2 Roguelite engineer and architect

- Contract change request, through the DM: `boss_pct` for the bosses of regions 1 to 4. `RunData._read_boss_pct` refuses a key that names no boss of a run tier, so `grumblesack`, `ironshell`, `moon_moth` and `old_tusk` cannot be keyed. Please let it take any boss that a band 6 pack of packs.json names (the same typo guard, wider). Then run.json's `advanced.boss_pct` gets `"grumblesack": 140, "ironshell": 130, "moon_moth": 140, "old_tusk": 130` (PROGRESSION 3.3 lists them as planned; 3.6 has the evidence). The game designer can add them once the check takes them. Normal runs never read the map, so they do not change.
- tests/run/test_tier_5.gd line 276 expects a Relaxed Advanced run to start with 680 gold. It is now 980 (650 times 1.5, rounded up to 10). The same test's message, "Relaxed is 1.5 times that, rounded up to 10", still holds.

### 2.3 Level designer

- tests/levels/test_level_smoke.gd, `test_a_star3_recipe_earns_star_3_from_region_10`, fails at line 345 for r11_l6: the written build for "no lives lost" (`FLAWLESS`, lines 272 to 279) takes six Sling Posts to tiers 5 and 6 and a Jar to tier 4, and with this step's numbers it loses lives. It needs a new written build, and one is easy to find: the any-tower search on 11-6 (3.9, seed 831600, 1,500 builds) finds 405 builds that lose no lives with this step's numbers, and keeps its 12 best (`three_star_best`). Every one holds a Sling Post, a Firefly Jar and a Pumpkin Catapult, and 400 of them a Woodpecker Post, so the star stays in reach (3.5).
- No level of regions 10 and 11 needs a change for its plain recipe: it wins the same placements with the same lives on all twelve (3.3). Region 9's hinted recipe, which adds Jars, does worse on nine of them, down to no win on 11-6 (was 2 of 13), mostly from the Jar's new price. No region 10 or 11 hint names the Jar (11-5 has no hint, and 11-6's is about the Woodpecker Post), so I changed nothing there. Each region's pass should look at its own Jar levels (2.5).
- data/levels/r9_l2.json, r9_l4.json, r9_l5.json and r9_l6.json changed in this step (granted to me for it, 2.1). Please keep their new waves and hint in any later edit.

### 2.4 UI engineer

tests/ui/test_u15_regions_9_to_12.gd pins three of the changed numbers (3.8). Nothing else of theirs changes: the new numbers and the hint come from the data files.

- Line 219: the offer of tier 4 on a Firefly Swarm now shows "12 -> 14", not "12 -> 17".
- Line 222: the offer of tier 5 shows no Damage line any more, because the Swarm keeps 14 at tier 5 and an unchanged number is not listed (RULES 9.5). Line 223, "Jumps 4 -> 5", still holds.
- Line 291: Rumblefoot's panel shows "30 every 5.0 s", not "20 every 5.0 s".

### 2.5 Balance analyst

- Regions 10 and 11 were tuned with the first Sling Post and Jar numbers. Their passes should read them with these. The plain recipe does not change there, but region 9's hinted recipe, which adds Jars, does worse on nine of the twelve levels, mostly from the Jar's price (3.3). If a region 10 or 11 level is meant to be a Jar level, its pass should check it. Look at 11-4 first: its hint asks for many small hits, which the Jar gives, and its hinted recipe fell from 12 to 5 of 15 placements (best 10 lives either way).
- Cragback's and Kettlehump's packs (`b6_crag_cliffs` 60, `b6_crag_harbor` 50, `b6_kettle_moor` 50, `b6_kettle_camp` 50) are drawn only by Advanced runs, as Rumblefoot's were at 60 and 50. Their tiers' passes should size them the same way.
- The Master Tinker's new mends (1.5) have little bot evidence yet (3.5). Please count the Shed's paths in the three-star builds of the region 10 and 11 passes.

### 2.6 Sim engineer

tests/save/test_content_tiers.gd: 9 of its 11 tests fail (3.8). Its `_set_tiers` (lines 43 to 50) gives a copy of run.json tiers that list no bosses, so the copy's `advanced.boss_pct` names no boss of a run tier, the copy fails its data check, and every tier count reads 0. Two lines after line 49 fix it: `var advanced: Dictionary = data["advanced"]` and `advanced.erase("boss_pct")`. I checked that in a scratch copy: tests/save, 248 of 248 pass. The wider check of 2.2 should also let the copy load, since its packs.json still names those bosses; I did not run that one.

### 2.7 Everyone else

The art director, the render and audio engineers: nothing to do. No rule, id, name or look changes.

## 3. Evidence

All runs are mine, on clean copies of 82881d0 in the session's scratch folder, with the working tree's tools/balance and src/run, from the copy's root after `godot --headless --path . --import`. Tower and level variants came in through `towers=`, `enemies=` and `level_file=`, and Advanced variants through `data=` (a whole data folder), so no data file of a copy changed while the bots played. "Plain" is the plain mixed recipe of RULES 12.6 over every gate placement, and "hinted" the analyst's hinted recipe (`hinted=2`: the hint spot first, the Firefly Jar in the attackers' turn). Normal unless it says otherwise.

### 3.1 The lone searches

The analyst's lone search (`only=solo:TOWER`: that tower and the helpers, no other attacker) on this step's data, at the seeds of 3.9. A cell gives the three-star builds found, then the wins of the builds tried. A search stops early ("dry") when its first 750 builds bring no win at all. "As built" is E9.2's run (docs/balance/raw/2026-12-03-e92/l). 9-1 offers no Jar.

| Level | Tower | As built, seed a | As built, seed b | Now, seed a | Now, seed b |
|---|---|---|---|---|---|
| 9-1 | Sling Post | 0 (681 of 1,500) | **257** (491 of 1,500) | 0 (573 of 1,500) | 0 (692 of 1,500) |
| 9-2 | Sling Post | 0 (dry) | **479** (632 of 1,500) | 0 (dry) | 0 (dry) |
| 9-2 | Firefly Jar | **613** (722 of 1,500) | **536** (710 of 1,500) | 0 (dry) | 0 (dry) |
| 9-3 | Sling Post | 0 (dry) | 0 (dry) | 0 (dry) | 0 (dry) |
| 9-3 | Firefly Jar | 0 (493 of 1,500) | 0 (dry) | 0 (dry) | 0 (dry) |
| 9-4 | Sling Post | 0 (410 of 1,500) | 0 (dry) | 0 (dry) | 0 (dry) |
| 9-4 | Firefly Jar | 0 (728 of 1,500) | **357** (746 of 1,500) | 0 (447 of 1,500) | 0 (dry) |
| 9-5 | Sling Post | **345** (532 of 1,500) | **296** (546 of 1,500) | 0 (dry) | 0 (dry) |
| 9-5 | Firefly Jar | **558** (754 of 1,500) | **527** (763 of 1,500) | 0 (386 of 1,500) | 0 (dry) |
| 9-6 | Sling Post | **349** (568 of 1,500) | **237** (519 of 1,500) | 0 (dry) | 0 (dry) |
| 9-6 | Firefly Jar | **448** (680 of 1,500) | **420** (623 of 1,500) | 0 (dry) | 0 (dry) |

- The aim is met: no lone Sling Post and no lone Jar earns three stars on any level of region 9, at either seed.
- Where a lone tower still wins, no win meets the level's third star rule: on 9-1 no lone win uses at most 7 towers, on 9-4 none uses at most 8, and on 9-5 the best keeps 13 lives (star 2 needs 15).
- 9-4 took two rounds. With this step's tower numbers and its waves as built, seed a found 39 three-star Jar builds (393 wins of 1,500, 203 of them with at most 8 towers); seed b and both Sling Post seeds found none. With the stronger last wave (1.3) the same seed finds none, and no win with at most 8 towers. The other levels' "now" runs used the same tower numbers; 9-4's wave does not reach them.
- A search's path depends on every result before it, so one seed can find builds the other misses (as built, 9-4's seed a found no three-star Jar build and seed b 357). That is why both seeds count, and why I checked 9-4's kept builds as well (3.2).

### 3.2 How the numbers were chosen: the kept lone builds, replayed

Each of E9.2's lone searches kept its best builds. I replayed all of them (both seeds, `pick=all`) under each variant: fast, and the builds are the ones that earned three stars before. A cell gives the three-star builds of the kept builds, and in brackets the most lives a winning build kept when none earned three stars. 9-3 has no row: no kept lone build earned three stars there as built (0 of 2 and 0 of 3).

| Variant | 9-1 Sling | 9-2 Sling | 9-2 Jar | 9-4 Jar | 9-5 Sling | 9-5 Jar | 9-6 Sling | 9-6 Jar |
|---|---|---|---|---|---|---|---|---|
| As built | 14 of 16 | 14 of 15 | 28 of 28 | 14 of 16 | 28 of 28 | 28 of 28 | 28 of 28 | 28 of 28 |
| Sling Post tiers 4 to 6 at about 80% (Quickshot 7, 9, 12 at 0.15 s; Stone Sling 22, 29, 40) | 0 | 0 (12) | 28 | 14 | 2 | 28 | 1 | 28 |
| Slower Sling Post (Quickshot 8, 10, 12; Stone Sling 24, 30, 38) | 0 | 11 | 28 | 14 | 23 | 28 | 3 | 28 |
| Sling Post as now, Swarm 17, 19, 25 (the DM's call 1), Far Flicker 16 at tier 3 | 0 | 3 | 23 | 10 | 2 | 19 | 1 | 4 |
| The same, late waves of 9-2, 9-4, 9-5 and 9-6 10% stronger | | 0 (8) | 15 | 0 | 0 (14) | 17 | 0 (19) | 4 |
| And the Jar at 140 and 150, Far Flicker 14 at tier 3 (20, 27, 35 above) | | 0 (8) | 0 (11) | 1 | 0 (14) | 0 (10) | 0 (19) | 0 (16) |
| And Swarm 14, 15, 20, Far Flicker 16, 21, 28; 9-4's waves as built | | 0 (8) | 0 (2) | 1 | 0 (14) | 0 (-) | | |
| The same with Swarm 14 at tier 5 | | | | 0 (10) | | | | |
| **Now (every level, this step's data, 9-4's last wave included)** | **0** | **0 (8)** | **0 (2)** | **0 (1)** | **0 (14)** | **0 (-)** | **0 (19)** | **0 (-)** |
| Rejected: a bigger first step (Quickshot 10, 11 at 0.2 s and 12 at 0.15 s; Stone Sling 25, 29, 40) | 0 | 4 | | | 12 | | 0 (19) | |

- A lone build uses both paths of its tower: of the 1,963 lone three-star builds E9.2 found with the Sling Post, 1,962 held a Quickshot and 1,926 a Stone Sling; of the 3,459 with the Jar, 3,436 held a Far Flicker and 3,180 a Swarm. So both paths had to come down, not one.
- The stronger late waves cost 9-4's hinted recipe 4 lives (18 to 14) and 9-2's, 9-5's and 9-6's recipes nothing (3.3), so 9-4 kept its waves 9 to 11 and took the Swarm's tier 5 lever. A top tier of 4 on 9-4 also closed it (0 of 16, best 12 lives); 1.3 says why I did not take it.
- The kept builds were not enough on 9-4. With every number above, the fresh lone search on seed a (3.1) found 39 new three-star Jar builds there. I replayed the 14 it kept under each version of wave 12 (`level_file=`), every row with this step's tower numbers:

| 9-4's wave 12 | The 14 new builds: three stars | Most lives | Plain recipe | Hinted recipe |
|---|---|---|---|---|
| As built: strength 215, 12 Gnawlers, 8 Shellbacks, 2 Gatecrashers, 3 Dusk Moths | 14 of 14 | 20 | 5 of 9, 9 | 4 of 9, 18 |
| 14 Shellbacks and 3 Gatecrashers | 8 of 14 | 15 | 5 of 9, 9 | 4 of 9, 18 |
| 16 Shellbacks and 3 Gatecrashers | 8 of 14 | 15 | 5 of 9, 9 | 4 of 9, 18 |
| Strength 235, counts as built | 8 of 14 | 16 | 5 of 9, 9 | 4 of 9, 18 |
| **Now: strength 235, 14 Shellbacks and 3 Gatecrashers** | **0 of 14** | **12** | **5 of 9, 9** | **4 of 9, 18** |

- Every winning placement of both recipes on 9-4 loses its lives in waves 1 to 6 and none after, so a harder wave 12 costs them nothing. Relaxed still wins all 9 placements in every version.
- On 9-1, two kept builds still win with 20 and 15 lives, with more than 7 towers, so without the third star. On 9-6 the best lone Sling Post keeps 19 lives, one short of "Lose no lives".
- The rejected row tried to make the Sling Post's first step past tier 3 feel bigger ("Damage 8 -> 10" instead of "8 -> 9"). It gave three stars back on 9-2 and 9-5, so the first step stays small (section 4). The Quickshot's reload must be a multiple of 50 ms (the data check), so its rate can step from 0.2 s to 0.15 s once and nothing between.

### 3.3 The plain and hinted recipes

Placements won of all, and the best placement's lives, Normal. "As built" is 82881d0's data, "now" this step's. Relaxed: every placement still wins every level of regions 9, 10 and 11, as built and now.

| Level | Plain, as built | Plain, now | Hinted, as built | Hinted, now |
|---|---|---|---|---|
| 9-1 | 4 of 4, 18 | 4 of 4, 18 | 4 of 4, 18 | 4 of 4, 18 |
| 9-2 | 4 of 11, 17 | 4 of 11, 17 | 4 of 11, 13 | 4 of 11, 13 |
| 9-3 | 7 of 10, 10 | 7 of 10, 10 | 3 of 10, 13 | 3 of 10, 13 |
| 9-4 | 5 of 9, 9 | 5 of 9, 9 | 5 of 9, 18 | 4 of 9, 18 |
| 9-5 | 2 of 14, 9 | 2 of 14, 9 | 2 of 14, 3 | 2 of 14, 3 |
| 9-6 | 1 of 15, 7 | 1 of 15, 7 | 4 of 15, 9 | 4 of 15, 9 |
| 10-1 | 4 of 6, 16 | 4 of 6, 16 | 2 of 6, 10 | 2 of 6, 10 |
| 10-2 | 10 of 10, 16 | 10 of 10, 16 | 9 of 10, 15 | 9 of 10, 12 |
| 10-3 | 2 of 8, 9 | 2 of 8, 9 | 2 of 8, 7 | 2 of 8, 7 |
| 10-4 | 4 of 15, 15 | 4 of 15, 15 | 15 of 15, 18 | 15 of 15, 18 |
| 10-5 | 13 of 15, 14 | 13 of 15, 14 | 13 of 15, 16 | 10 of 15, 16 |
| 10-6 | 2 of 16, 11 | 2 of 16, 11 | 8 of 16, 19 | 5 of 16, 12 |
| 11-1 | 9 of 9, 18 | 9 of 9, 18 | 9 of 9, 16 | 5 of 9, 16 |
| 11-2 | 13 of 13, 18 | 13 of 13, 18 | 10 of 13, 8 | 7 of 13, 8 |
| 11-3 | 6 of 15, 16 | 6 of 15, 16 | 10 of 15, 14 | 11 of 15, 10 |
| 11-4 | 5 of 15, 5 | 5 of 15, 5 | 12 of 15, 10 | 5 of 15, 10 |
| 11-5 | 4 of 14, 4 | 4 of 14, 4 | 2 of 14, 4 | 1 of 14, 1 |
| 11-6 | 6 of 13, 8 | 6 of 13, 8 | 2 of 13, 8 | 0 of 13, 0 |

- Region 9: the stronger late waves and the tower numbers cost the recipes nothing but one hinted placement on 9-4 (its best keeps 18 lives). Region 9's late waves are not where a mixed build loses its lives; they are where a lone build loses its third star.
- Regions 10 and 11: the plain recipe wins the same placements with the same lives on all twelve levels, Normal and Relaxed. It builds no Jar and takes almost nothing past tier 3. The hinted recipe, region 9's, puts the Jar in the attackers' turn on every level, and it does worse on nine of the twelve: fewer placements won on 10-5, 10-6, 11-1, 11-2, 11-4, 11-5 and 11-6 (none of 13), and fewer lives at best on 10-2 and 11-3 (which wins one placement more). Both recipes keep almost every tower at tier 3 or below, so this is mostly the Jar's new price (140 and 150): a Jar in the rotation now delays the next tower. The Jar keeps its place in a mix: every one of the 405 builds that lose no lives on 11-6 holds one (2.3).
- The hinted recipe with a Tinker's Shed on the seventh spot (`hinted=4`, the analyst's test of the old 9-5 hint): 9-5 still loses every placement on Normal (0 of 14; Relaxed 6 of 14), as built. The bot builds the Shed at a fixed turn, which the new hint no longer asks for (1.4). On 9-6 it wins 1 of 15 with 16 lives (15 as built), and all 15 on Relaxed.

### 3.4 Gates matter

E9.2's measure (EXPANSION2 12.2, about 60% in region 9): the 12 best three-star builds of each level's any-tower search, each played at every gate placement that seals no entrance; the share of the plays that win. The same 756 plays, as built and now.

| Level | Plays won, as built | Plays won, now | Three-star plays, as built | Three-star plays, now | Builds with a three-star placement, now |
|---|---|---|---|---|---|
| 9-1 | 48 of 48 | 48 of 48 | 47 | 47 | 12 of 12 |
| 9-2 | 108 of 132 | 88 of 132 | 95 | 88 | 8 of 12 |
| 9-3 | 120 of 120 | 120 of 120 | 114 | 107 | 12 of 12 |
| 9-4 | 108 of 108 | 100 of 108 | 108 | 24 | 6 of 12 |
| 9-5 | 163 of 168 | 159 of 168 | 68 | 64 | 12 of 12 |
| 9-6 | 172 of 180 | 165 of 180 | 137 | 104 | 12 of 12 |
| All | 719 of 756, 95.1% | 680 of 756, 89.9% | 569 | 434 | |

- Gates matter a little more: 89.9% of the plays win, from 95.1%. Still far from about 60%. The analyst's reading holds: a search that spends well needs gates less than the plain recipe, which loses at no gates on four levels. The levers that would close the rest (stronger waves everywhere) cost the plain recipe, so I stopped here.
- As built, all 12 builds earned three stars somewhere on every level. Now every level keeps 6 to 12 of them, so three stars stay in reach (3.5 has fresh searches).
- 9-4's third star got harder for mixed builds too: 6 of its 12 builds keep it. Four of the other six hold two or three Jars, Firework Towers and Pumpkin Catapults, and lose 7 to 10 lives before wave 12 to this step's Jar numbers. The last two lose 6 lives in the new last wave and keep 14, one short of star 2. The hinted recipe keeps its 18 lives (3.3).

### 3.5 Three stars, the Twists and the Master Tinker

- **Three stars stay in reach on every level.** Every level keeps E9.2 builds that earn them (3.4). Fresh any-tower searches at the analyst's seeds, with fewer builds than E9.2's 2,000: 9-6 (1,000 builds) finds 214 three-star builds, all keeping 20 lives (as built 722 of 2,000), the first after 529 builds (as built 729). 9-4 (1,000 builds, with its new last wave) finds 258 (as built 786), the first after 401 builds; 250 of them hold a Jar, beside Pumpkin Catapults and Firework Towers. 9-2 (1,000 builds) finds 430 (as built 885), but only 26 of them hold a Jar (as built 879): this search found a family built on Bramble Cottages, Firework Towers and Longbow Lofts. 11-6 finds 405 in 1,500 (2.3). So the Jar is still the core of three-star builds on 9-4, 9-6 and 11-6, but 9-2, the level that brings it, no longer needs it for three stars.
- **First sight.** A new creature's first wave still costs the plain recipe nothing: 9-4's Gnawlers in wave 3 and 9-6's Rumblefoot in wave 12 (bar: at most 2 lives).
- **The Twists stay winnable.** I replayed the builds E9.2's Twist searches kept (`twist=1`, `pick=all`). As built every one won, with 20 lives.

| Twist | Builds | Won now | Lives of the wins now |
|---|---|---|---|
| 9-1, No Gates | 2 | 2 | 20, 20 |
| 9-2, No Sling Posts | 2 | 2 | 20, 20 |
| 9-3, Thin Purse | 3 | 3 | 18, 18, 16 |
| 9-4, No Selling | 9 | 4 | 18, 12, 6, 6 |
| 9-5, Tier 4 Cap | 14 | 14 | 16 to 20 |
| 9-6, Double Trouble | 14 | 11 | 18 to 20 |

- 9-4's Twist is the one that got clearly harder: five of its nine builds now lose in the last wave, where no selling means no rebuilding for its armor. The best still wins with 18 lives.
- **The Master Tinker.** The bots cannot say much yet. The fresh 9-6 search found a family of builds whose Sheds stay at tiers 1 and 2 (no Master Tinker and no Patch Crew in its 214 three-star builds; as built, 37 and 613 of 722). On 11-6, 15 of the 405 three-star builds take the Shed to the Master Tinker and 2 to the Patch Crew. The change rests on the numbers of 1.5; the region 10 and 11 passes should count it again (2.5).

### 3.6 The Advanced run

Tier 5, the second reading of RULES 14.8 (the pool without the three newer tower cards), the 16 strategies of `runs.gd`, Normal on seeds 151 to 200 (800 runs) and Relaxed on seeds 101 to 150. "This step's towers" are the numbers of 1.3. Every row but the first has Rumblefoot's packs at 300 and 250 and `strength_pct` 175.

| Data | The 16 together (25% to 45%) | Best strategy (45% to 65%) | Tall / wide (at most 10 apart) | Runs lost in waves 1 to 6 | Bosses in 45% to 70%, of 9 | Won runs, minutes (12 to 18) |
|---|---|---|---|---|---|---|
| As built (E9.2) | 69.4% | 86% | 70.4% / 68.4% | | 2 of 18 packs | 12.2 |
| The analyst's fit: all eight percents, 450 gold, E9.2's towers | 38.0% | 52% | 35.8% / 40.3% | 37 | 6 | 12.7 |
| The four keyed percents as the analyst fitted them, 450 gold, this step's towers | 24.3% | 50% | 13.5% / 35.0% (flag) | 93 | 2 | 12.7 |
| The same at 650 gold | 35.8% | 60% | 27.5% / 44.0% (flag) | 13 | 2 | 12.6 |
| **Now: 650 gold, the four keyed percents refitted** | **39.1%** | **62%** | **30.0% / 48.3% (flag)** | **13** | **5** | **12.6** |
| Now, plus the analyst's percents for the other four (2.2) | 26.8% | 48% | 19.8% / 33.8% (flag) | 13 | 6 | 12.7 |
| Now, plus percents refitted for the other four (2.2) | 32.3% | 56% | 23.8% / 40.8% (flag) | 13 | 9 | 12.7 |

Each boss's win rate among the runs that started wave 18 (bar 45% to 70%), with its percent in brackets. The samples are small: 9 to 117 runs a boss.

| Boss | The analyst's fit | The analyst's percents, this step's towers, 650 gold | Now | Now, plus the analyst's four | Now, plus the refitted four |
|---|---|---|---|---|---|
| Burrowbelly | 70.9% (155) | 49.4% (155) | 51.9% (150) | 51.9% (150) | 51.9% (150) |
| Glimmertoad | 50.4% (170) | 29.8% (170) | 48.1% (145) | 48.1% (145) | 48.1% (145) |
| Old Hayrick | 69.6% (175) | 40.9% (175) | 63.6% (155) | 63.6% (155) | 63.6% (155) |
| Snowsnore | 52.4% (180) | 42.5% (180) | 45.0% (160) | 45.0% (160) | 45.0% (160) |
| Rumblefoot | 66.7% | 55.6% | 55.6% | 55.6% | 55.6% |
| Grumblesack | 66.0% (160) | 86.0% (none) | 86.0% (none) | 41.9% (160) | 62.8% (140) |
| Ironshell | 74.6% (130) | 76.2% (none) | 76.2% (none) | 58.7% (130) | 58.7% (130) |
| Moon Moth | 42.6% (195) | 80.5% (none) | 80.5% (none) | 21.8% (195) | 54.0% (140) |
| Old Tusk | 49.0% (155) | 81.1% (none) | 81.1% (none) | 32.4% (155) | 51.4% (130) |

- **Why the percents came down.** A run's bots lean on the Sling Post and the Jar, the two attackers that hit flyers and walkers, and both now grow slower past tier 3. With the analyst's percents every keyed boss but Burrowbelly fell under the band. I lowered each toward the middle of the band from its measured rates, and checked the result: the "now" column. The same for the four bosses of regions 1 to 4, through packs.json (2.2): the analyst's percents left Grumblesack, Moon Moth and Old Tusk under the band, and 140, 130, 140 and 130 bring all nine inside it (the last column). The boss wave is a run's last, so a boss's percent changes nothing before it, and the other bosses' rates do not move between the last three columns.
- **Why 650 gold.** At 450, 93 runs of 800 ended in waves 1 to 6, 87 of them tall: a tall strategy puts its first gold into its starting Sling Post, whose tier 4 is now a small step. 650 brings that to 13, below the analyst's fit (37), and lifts the 16 together into the bar. It is the one lever in the Advanced block that reaches the early waves.
- **The flag, tiers 4 to 6.** Tall strategies lose in the middle: 169 of 400 tall runs end in waves 7 to 10, against 26 wide ones (the analyst's fit: 109 and 55). Tall runs that reach wave 18 win more often than wide ones (120 of 173, against 193 of 311), so the bosses are not the cause. At wave 7 a tall strategy holds 5.2 towers (tier sum 12.4) and a wide one 8.7 (18.9), the same as in the analyst's fit. What changed is the tower a tall strategy pushes first, usually the starting Sling Post. To check, I played the same run with the Sling Post's old tiers 4 to 6 and everything else as now: tall and wide win 61.3% and 63.8%, 2.5 points apart, and 48 tall runs end in waves 7 to 10, not 169. So the gap is the Sling Post's slower growth, as the bots play it. The old numbers are no answer either: with them the 16 together win 62.5%, far over the bar.
- **Relaxed, now** (980 gold, seeds 101 to 150): the 16 together win 87.8% (bar: at least 70%) and the best strategy 96.0% (at least 85%); tall 83.8%, wide 91.8%; won runs last 12.5 minutes. The analyst's fit: 91.3% and 100%.
- **The first reading, now** (every tower card, seeds 151 to 200): the 16 together win 30.1% and the best strategy 60%, both inside their bars; tall 21.8%, wide 38.5%. Its bosses, which the bars do not read: Burrowbelly 46%, Glimmertoad 42%, Grumblesack 69%, Ironshell 75%, Moon Moth 89%, Old Hayrick 63%, Old Tusk 68%, Rumblefoot 17% (12 runs), Snowsnore 26% (19 runs). The analyst's fit had the same pattern on this reading, with Snowsnore, Glimmertoad, Grumblesack and Rumblefoot under the band.
- **Fair packs** (`adv_packs.gd`, first reading: in bands 1 to 5, at most 10% of the runs that reach a pack lose in its three waves): 14 of 32 packs over the bar, against 8 as built, 11 in the analyst's fit and 22 at 450 gold. All 14 are in bands 3 to 5: both band 3 Gnawler packs (24% and 29%), nine of band 4 (17% to 46%, b4_gnaw_watch the worst) and three of band 5 (11% to 13%). These are where tall strategies end. Most of them are also normal-run packs, so their own numbers must not move for Advanced runs. The lever is the report's S3, a gentler middle for Advanced runs only (section 7).

### 3.7 Regions 1 to 8

Every level of regions 1 to 8 (48) on Normal, Relaxed and its Twist, three fixed strategies each, played once with the committed stat files (82881d0) and once with this step's, plus a third game per pair that saves at wave 6 with the old files and plays on with the new: 1,296 games, 432 pairs, "0 pairs differ". Every event, every save and every result is the same. Normal runs and the daily read none of the changed numbers either: the Jar, the Shed, Rumblefoot and tiers 4 to 6 belong to tier 5 and up, and the Advanced block and Rumblefoot's packs to Advanced runs. To check, I played normal runs at tiers 0 and 4 (`pool=base`, seeds 1 to 6, all 16 strategies: 96 runs each) with 82881d0's whole data folder and with this step's: the result files are the same apart from timing.

### 3.8 The test suite

The full suite on a copy of the working tree (this step's data with the roguelite engineer's `boss_pct` code), after `godot --headless --path . --import`: `godot --headless --path . --script res://tests/run_tests.gd` exits 1. 3,017 tests in 193 files, 3,004 passed, 13 failed. Each failure pins a number or a data shape this step changes. None is in my area, so I did not edit them:

| Test | Where it fails | Owner | Why | Fix |
|---|---|---|---|---|
| `test_a_star3_recipe_earns_star_3_from_region_10` | tests/levels/test_level_smoke.gd:345, r11_l6 | level designer | The written build for "no lives lost" (lines 272 to 279) loses lives with the slower Stone Sling | A new written build (2.3) |
| `test_an_advanced_run_of_tier_5_starts_and_its_pool_has_the_cards` | tests/run/test_tier_5.gd:276 | roguelite engineer | Expects Relaxed Advanced gold 680; it is now 980 | 980 (2.2) |
| 9 tests of tests/save/test_content_tiers.gd (below) | `_set_tiers`, lines 43 to 50 | sim engineer | The copy's tiers list no bosses, so `advanced.boss_pct` fails the data check | Two lines (2.6) |
| `test_the_jar_panel_and_its_upgrades_show_jumps_before_and_after` | tests/ui/test_u15_regions_9_to_12.gd:219 and 222 | UI engineer | The Swarm's new damage | 2.4 |
| `test_the_boss_panel_shows_its_stomp` | tests/ui/test_u15_regions_9_to_12.gd:291 | UI engineer | The stomp's 30 | 2.4 |

The nine content tier tests: `test_tiers_on_the_last_levels_of_regions_in_campaign_order_load`, `test_a_tier_level_that_is_not_the_last_of_a_region_is_a_problem`, `test_tiers_out_of_campaign_order_are_a_problem`, `test_a_tier_problem_names_its_tier`, `test_the_tier_counts_the_tier_levels_cleared`, `test_the_tier_only_grows`, `test_the_tier_counts_cleared_levels_not_a_prefix`, `test_the_tier_is_never_above_the_tier_count` and `test_the_tier_comes_back_from_progress_json`.

Every other test passes, among them the roguelite engineer's tests/run/test_boss_pct.gd (19) and test_advanced.gd (41), the other test of test_level_smoke.gd, the level design and route checks of tests/levels, and all 49 files of tests/sim.

### 3.9 How to repeat

From the root of a clean copy of 82881d0 with this step's data/, the working tree's tools/balance and src/run (the `boss_pct` code), after `godot --headless --path . --import`. Every job is a line for `bash tools/balance/run_list.sh LIST 1`, as in E9.2; at most two of mine ran at a time. N is the level's number, S = 100000 + (90 + N) times 100, and IDX is 1 for the Sling Post and 8 for the Firefly Jar (the seeds of run_e92.sh).

```
mode=search level=r9_lN seed=730000+S+IDX evals=1500 stop_dry=0750 budget_s=2400 only=solo:TOWER out=OUT.json
mode=search level=r9_lN seed=760000+S+IDX evals=1500 stop_dry=0750 budget_s=2400 only=solo:TOWER out=OUT.json
mode=replay level=r9_l4 from=SEARCH_A.json pick=all level_file=WAVE12.json out=OUT.json
mode=plain level=rR_lN out=OUT.json
mode=plain level=rR_lN hinted=2 out=OUT.json
mode=replay level=r9_lN from=E92/s/r9_lN_search_any.json pick=three_star_best all_gates=1 out=OUT.json
mode=search level=r9_l6 seed=829600 evals=1000 budget_s=1800 only=any out=OUT.json
mode=search level=r9_l2 seed=829200 evals=1000 budget_s=1200 only=any out=OUT.json
mode=search level=r9_l4 seed=829400 evals=1000 budget_s=1200 only=any out=OUT.json
mode=replay level=r9_lN twist=1 from=E92/s/r9_lN_search_twist.json pick=all out=OUT.json
mode=search level=r11_l6 seed=831600 evals=1500 budget_s=2400 only=any out=OUT.json
SCRIPT=runs.gd mode=rates first=151 count=50 pool=base relaxed=0 advanced=1 tier=5 leaks=1 data=ADV out=OUT.json
SCRIPT=runs.gd mode=rates first=151 count=50 pool=minus:tower_scarecrow,big_hat,tower_snow_fort,packed_snow,tower_moth_lantern,bright_wick relaxed=0 advanced=1 tier=5 leaks=1 data=ADV out=OUT.json
SCRIPT=runs.gd mode=rates first=1 count=6 pool=base relaxed=0 tier=T leaks=1 data=DATA out=OUT.json
```

E92 is the analyst's raw folder, docs/balance/raw/2026-12-03-e92. The Relaxed runs are the same two Advanced lines with `first=101 relaxed=1`. The last line is the normal-run check of 3.7: T is 0 or 4, and DATA is 82881d0's data folder or this step's. ADV is a copy of this step's data/ (`data=` reads a whole data folder): as is ("now"), with other `start_gold` and `boss_pct` values for the rows of 3.6, with the committed `sling_post` entry in stats/towers.json (the check of the tall flag), or with a packs.json that multiplies the boss wave of each band 6 pack of the four bosses of 2.2 by a percent, rounded half up ("plus the analyst's four" and "plus the refitted four"). The tables of 3.6 come from `tools/balance/adv_summary.gd dir=FOLDER` with one variant a folder, and the fair packs from `tools/balance/adv_packs.gd`. That copy applies the four percents before the 1.75 instead of after, about one strength point apart. The "as built" rows of the recipes on regions 10 and 11 are the same plain jobs with `towers=` and `enemies=` set to the committed data/stats files. The replays of 3.2 replay the kept lone builds of E9.2's searches (`from=E92/l/r9_lN_solo_TOWER_a.json,E92/l/r9_lN_solo_TOWER_b.json pick=all`) with `towers=` and `enemies=` set to each step's files and the level files of the step. Regions 1 to 8 were compared with a scratch script outside the repo, as in E12.1a: every level of regions 1 to 8 on Normal, Relaxed and its Twist, three fixed strategies each, played with the committed stat files and with this step's, every event, save and result compared. For 3.2's second table, SEARCH_A is 9-4's lone Jar search on seed a with wave 12 as built, and WAVE12 a copy of r9_l4.json with one version of wave 12.

## 4. For Bart

These change what Bart approved, so the DM tells him. Under the DM's rule of 2026-10-28 they go ahead once the DM accepts them.

1. **The Sling Post and the Firefly Jar grow less past tier 3.** Their tiers 4 to 6 give about 1.15, 1.5 and 2 times tier 3's power, where other towers give about 1.45, 1.9 and 2.5. The Sling Post's first step is small: "Damage 8 -> 9" on a Quickshot, "Damage 20 -> 22" on a Stone Sling. Why: both hit walkers and flyers, and with their old growth seven to nine of either one, with only helpers beside them, earned all three stars on five of region 9's six levels. Now the third star needs a mix. A bigger first step gave three stars back on 9-2 and 9-5. Tier 3 and below do not change, so regions 1 to 8 play exactly as before.
2. **The Firefly Jar costs 140, then 150** (was 120 and 130), and the Far Flicker hits for 14 (was 18).
3. **The Master Tinker mends faster at tiers 4 to 6** (15, 19, 23 a second, was 12, 15, 18), so it has a job: keeping one precious tower standing. The bots almost never built it before.
4. **Rumblefoot's stomp deals 30** (was 20), so a Patch Crew can no longer cancel it.
5. **Some late waves are stronger:** waves 9, 11 and 12 of 9-2, the late waves of 9-5 and 9-6 that bring no crowd, and 9-4's last wave, which also brings 14 Shellbacks and 3 Gatecrashers instead of 8 and 2. The plain and hinted mixed builds win these levels as before. 9-4's third star and its No Selling Twist did get harder: of the twelve strongest builds a search found there, six still earn three stars.
6. **9-5's hint** now reads "Keep towers back from Gnawlers. A Tinker's Shed mends the ones you can't." The old one sent players to a Shed first, and a Shed built early lost the level.
7. **Advanced runs are harder and start richer:** every wave at 1.75 times (was 1.5), the bosses bigger again, and 650 gold to start (980 on Relaxed; was 450 and 680). Why: the bots won 69% of Advanced runs as built, against a target of 25% to 45%. Now 39%, and 32% once the bosses of regions 1 to 4 get their own percents too (6.1).

## 5. Every text a player sees that changes

The DM tells Bart each one (CLAUDE.md, 2026-10-28).

1. 9-5's hint. Before: "Tinker's Sheds mend damaged towers near them during waves." Now: "Keep towers back from Gnawlers. A Tinker's Shed mends the ones you can't."
2. Rumblefoot's numbers when tapped: "Tower damage 30 every 5.0 s" (was 20). Its card line has no number and stays.
3. The Firefly Jar's prices: "Build for 140" (was 120) and the tier 2 upgrade for 150 (was 130). Its tier 3 prices stay 230.
4. The before and after numbers on upgrades (RULES 9.5). An unchanged number is not listed.

| Upgrade | Before E9.3 | Now |
|---|---|---|
| Firefly Jar to Far Flicker | Damage 9 -> 18 | Damage 9 -> 14 |
| Quickshot, tier 3 to 4 | Damage 8 -> 9, Rate 5.0 -> 6.7 | Damage 8 -> 9 |
| Quickshot, tier 4 to 5 | Damage 9 -> 11, Reach 3 tiles -> 3.5 tiles | Rate 5.0 -> 6.7, Reach 3 tiles -> 3.5 tiles |
| Quickshot, tier 5 to 6 | Damage 11 -> 15 | Damage 9 -> 12 |
| Stone Sling, tiers 3 to 6 | Damage 20 -> 28, 28 -> 36 (and the reach), 36 -> 50 | Damage 20 -> 22, 22 -> 29 (and the reach), 29 -> 40 |
| Firefly Swarm, tier 3 to 4 | Damage 12 -> 17 | Damage 12 -> 14 |
| Firefly Swarm, tier 4 to 5 | Damage 17 -> 23, Jumps 4 -> 5, Reach 3 tiles -> 3.5 tiles | Jumps 4 -> 5, Reach 3 tiles -> 3.5 tiles |
| Firefly Swarm, tier 5 to 6 | Damage 23 -> 30 | Damage 14 -> 20 |
| Far Flicker, tiers 3 to 6 | Damage 18 -> 26, 26 -> 34 (and both reaches), 34 -> 45 | Damage 14 -> 16, 16 -> 21 (and both reaches), 21 -> 28 |
| Master Tinker, tiers 3 to 6 | Mends 10 a second -> 12 a second, 12 -> 15, 15 -> 18 | Mends 10 a second -> 15 a second, 15 -> 19, 19 -> 23 |

5. The wave preview of 9-4's wave 12 counts 14 Shellbacks and 3 Gatecrashers (were 8 and 2). The preview's numbers (health, bounty) for that wave, waves 9, 11 and 12 of 9-2, waves 9, 10 and 12 of 9-5 and waves 9 and 11 of 9-6, which follow the new strengths.
6. In an Advanced run: the gold shown at the start, 650 (980 on Relaxed; were 450 and 680). Every wave's numbers follow 1.75 instead of 1.5, and the boss waves of Burrowbelly, Old Hayrick, Snowsnore, Glimmertoad and Rumblefoot are bigger again.

## 6. Open questions

1. **`boss_pct` for the bosses of regions 1 to 4** (2.2). Until the data check takes them, Grumblesack, Ironshell, Moon Moth and Old Tusk come at 1.75 alone in Advanced runs and win 76% to 86%. With the check widened and the refitted percents (140, 130, 140, 130), all nine bosses are in the band and the 16 together win 32.3% (3.6). Is the contract change all right?
2. **9-2's late waves at 345**, above its level strength (315) and region 9's band (310 to 335). The level strength field is only a default and a label; nothing reads it as a cap. If the DM wants waves inside the band, the other lever is a smaller raise there with a second step on the Jar, which I did not need elsewhere.
3. **The tall flag of the Advanced run** (3.6). Tall strategies win 30% and wide ones 48%, more than the 10 points PROGRESSION 6.3 allows. The bots' tall strategies push their best placed tower first, usually the starting Sling Post, and its first steps past tier 3 are small on purpose (1.3). With the old Sling Post and everything else as now, tall and wide come within 2.5 points (3.6), so the Sling Post is the whole gap. The levers are outside my files: the balance analyst's tall rule (push the best attacker, not the first tower), the level designer's two band 3 Gnawler packs, which only Advanced runs draw and which were already over the fair pack bar as built, or the report's S3 (a gentler start and middle for Advanced runs only, which would help the fair packs too). Or the DM accepts the flag: in a run the Sling Post is where a player starts, not the tower to grow. Which does the DM want?
4. **9-2 no longer needs its new tower for three stars** (3.5). The fresh search there finds 430 three-star builds, and only 26 hold a Jar (as built, 879 of 885). The Jar still wins 9-2 when a player follows the hint (the hinted recipe: 4 of 11 placements, 13 lives, as before), and it is the core of three-star builds on 9-4, 9-6 and 11-6. If the DM wants 9-2 itself to reward the Jar, the level designer could bring its creatures closer together (the Jar's spark jumps 1.5 tiles), though that helps splash towers too. I would rather not lower the Jar's price again: 120 is what let a lone Jar earn three stars there.

## 7. Suggestions beyond the task

- **A lone search for every tower that hits walkers and flyers, in every region's pass.** The rule failed in region 9 because a hits-both attacker grew 2.5 times at tier 6. The Lighthouse (region 10) hits both too, at the usual growth. Region 10's and 11's passes should run the lone search on it, as E9.2 did here.
- **Cragback's and Kettlehump's packs** (2.5): Advanced-only packs at 50 and 60, as Rumblefoot's were.
- The report's S3 (the Advanced run's early and middle waves, now also 3.6's fair packs and tall flag), S4 (Triple Bow's lead at tier 6), S5, S6 and S7 stay open. None is a number of this task.
- **The hinted recipe should follow each level's own hint.** The bots add the Jar to the attackers on every level, so outside region 9 the "hinted" rows measure the plain recipe with Jars (2.3), not the hint.
- **Old Midnight's stomp** (region 16, EXPANSION2 5.2): 25 every 6.0 s is about 4.2 a second, under the Patch Crew's 5 at tier 6, the gap the report found in Rumblefoot. When region 16's numbers go in, about 36 every 6.0 s keeps it above every Patch Crew, as Rumblefoot's 30 every 5.0 s now does. Not changed here: region 16 is not built yet.
