# Regions 10 to 13 tuning (E10-13.3), with the Advanced run's strength by tier

Owner: game designer. 2026-12-04 (task E10-13.3a). Answers the regions 10 to 13 balance report, docs/balance/regions10-13-2026-12-04.md (E10-13.2). RULES.md, PROGRESSION.md and EXPANSION2.md hold the rules and numbers; this file says what changed, why, and how it was checked. Section 5 lists every text a player sees that changes. Bart left tuning to the DM (CLAUDE.md, 2026-10-28 and 2026-12-02), and the DM made the calls in the task brief. Where the brief left me a choice, this file says what I chose. The level designer worked the report's level items in the same step, and the roguelite engineer added the strength by tier (contract change A). The DM's follow-up on my first report, the same day, made more calls: the older bosses' percents halfway to 100, Swift Doves at +5, Potlid camp's Shellbacks, and the packs of the three late bosses (1.5 to 1.8). Every table here is with all of them unless it says otherwise.

Every number of mine was measured on clean copies of 6050715 in the session's scratch folder, with the analyst's E10-13.2 tools, from the copy's root after `godot --headless --path . --import`. Tower and level variants came in through `towers=` and `level_file=`, and Advanced variants through `data=` (a whole data folder), so no data file of a copy changed while the bots played. Levels are 6050715's unless a check says it used the level designer's version from this step. Normal unless it says otherwise.

## 1. Decisions

### 1.1 The Dovecote: every damage times 0.6

The analyst's recommendation 1, as the DM decided. data/stats/towers.json, `dovecote`:

| Tier or path | Before | Now |
|---|---|---|
| Dovecote, tiers 1 and 2 | 22, 36 | 13, 22 |
| Royal Dovecote, tiers 3 to 6 | 90, 130, 170, 225 | 54, 78, 102, 135 |
| Dove Flock, tiers 3 to 6 | 32, 46, 61, 80 | 19, 28, 37, 48 |

Prices, reloads, targets and the whole-map reach stay.

- By the rough model the Dovecote dealt 60% to 70% of other attackers' damage for its price, yet it was the better buy on every map that offered it: each Dovecote fires at every creature for its whole walk, where another tower fires only while a creature passes it. It was in every three-star build the report found on 13-4 to 13-6, and with no other attacking tower it earned three stars on all three, with all 20 lives (131, 137 and 90 of 300 builds).
- At 0.6 the model gives it about a third of a Sling Post's damage per gold against small creatures, and 40% of a Longbow Loft's against Shellbacks (EXPANSION2 6.20).
- 13-6 is closed: a lone Dovecote wins no game in 600 builds at seed 943606, and at seed 973606 it wins 113 but never without losing a life, which its third star asks (3.1).
- **13-4 and 13-5 are not closed.** At seeds 943406 and 973406 a lone Dovecote still earns three stars on 13-4 in 13 and 169 of 600 builds, and at seeds 943506 and 973506 on 13-5 in 62 and 3 (3.1). The report's searches stopped at 150 and 300 builds; these went on to 600. At 0.5, 13-4 still gives 0 and 70, so a deeper cut would not close 13-4 either, and it would leave the tower a poor buy in a mix. The Dovecote stays at 0.6, and both levels go to the level designer (2.2).
- Mixed play still earns three stars on all three, but not with the same builds (3.2). The report's best builds leaned on Dove Flocks.
- The hinted recipe with the region's attackers in its turn (`hinted=6`, the Dovecote in it), the recipe region 13's levels answer to, wins all three (3.3).
- No level of regions 14 to 16 offers the Dovecote, so none of them changes. Advanced runs from tier 9 on have it (1.7).

### 1.2 The Firefly Jar's paths: every damage times 0.8

The analyst's recommendation 6, on the Jar's paths only. The DM's call 2 left me the choice between the Jar's damage and wave changes on 10-1, 10-2 and 11-1, as long as the plain and hinted recipes of regions 9 and 14 still win with sane lives. data/stats/towers.json, `firefly_jar`:

| Tier or path | Before | Now |
|---|---|---|
| Firefly Jar, tiers 1 and 2 | 6, 9 | 6, 9, no change |
| Firefly Swarm, tiers 3 to 6 | 12, 14, 14, 20 | 10, 11, 11, 16 |
| Far Flicker, tiers 3 to 6 | 14, 16, 21, 28 | 11, 13, 17, 22 |

Prices, reloads, reach, jumps and jump reach stay. Each new number is 0.8 times the old one, rounded to the nearest whole one.

Why the damage and not the waves:

- The lone Jar is a pattern, not one level. Region 9's pass found it on five levels and slowed the Jar once (TUNING_R9.md 1.3). This pass found it on three more: 10-2 (67 and 28 of 300 builds), 10-1 (13 of 600) and 11-1 (2 of 600). A wave fix covers only the levels it is tried on.
- A tower number holds on every Jar level at once: all of regions 10 to 14 and 9-2 to 9-6 offer it.

Why the paths and not tiers 1 and 2:

- The report's what-if took every damage times 0.8. That closed the lone Jar on all three levels, but it broke region 9's hinted recipe, which puts the Jar in the attackers' turn and is the recipe region 9's bar reads (TUNING_R9.md 3.3). It lost every placement of 9-5 (as built it wins 2 of 14, the best with 3 lives) and kept 2 lives on 9-6 (as built 9). Tier 1 is the break: at 5, as also with every damage times 0.9, the recipe loses 9-5 in its first waves. With tier 1 at 6 and tier 2 at 8, 9-6 keeps 5 lives. At 6 and 9 the recipe plays exactly as built on 9-2 to 9-6 (3.3).
- Lone Jar builds win on their paths. The report's best lone three-star builds held 3 to 7 Swarms and Far Flickers each, up to tier 5 or 6: a long chain at a high tier is what makes a crowd pay. With the paths at 0.8 and tiers 1 and 2 as built, a lone Jar wins no game at all in 600 builds on 10-1 and 11-1, at the seeds where the report found its three-star builds (3.1).
- A tier 1 or 2 Jar keeps its place in an early mix. By the rough model a full chain still gives about a Sling Post's worth per gold against small creatures at tier 1 (EXPANSION2 6.20), and a short chain less.
- Its job stays: chains for crowds and flyers, and jumps that reach hidden and cloaked creatures. A path is now a smaller step in damage (9 to 10 or 11) and a bigger one in reach: two more jumps, or jumps across the grass.

On 10-2 a lone Jar still wins at a gate placement (139 and 219 of 600 builds at two seeds, the best with 20 lives), as lone Sling Posts do. The level designer made 10-2's third star "Use no gates." in this step (EXPANSION2 8.4). With no gates a lone Jar won no game there in 600 builds at either of two seeds, so it earns no three stars (3.1). They also made 10-1's "No tower above tier 4." (the report's recommendation 3).

### 1.3 Twin Beaks: tiers 5 and 6 deal 7 and 8

The analyst's recommendation 11, as the DM decided. data/stats/towers.json, `woodpecker_post`, spec `twin_beaks`, `high_tiers`: tier 5's damage 10 becomes 7, tier 6's 13 becomes 8. Tier 4 stays 7, and the third target still comes at tier 5.

- With its third target, tier 5 at 10 had 3.0 times tier 3's power (three pecks of 10 against two of 5), and the most value per gold of any tier 5 path: 1.27 of its tier 3, against a mean of 0.72 (report 4.4). At 7 and 8 it has 2.1 and 2.4 times tier 3's power, and the value is 0.88 and 0.71.
- The bots seldom bought it (80, 24 and 9 builds at tiers 4, 5 and 6 of 3,364), so no level result rests on it. The plain and hinted recipes take each tower's first path, and Twin Beaks is the Woodpecker's second.

### 1.4 The Lobber: no change

The DM's call 6: the Lobber's tower damage down about a quarter, if the repair share check agreed. It does not, so data/stats/enemies.json does not change, and 10-3's repairs go to the level designer instead (2.2).

- 10-3 is the only level over its band: the plain recipe spends 11.9% of its gold on repairs, and region 10's band is about 3.7% to 9% (EXPANSION2 12.2 gives 3% to 8% in region 9 and 8% to 15% in region 16; the report reads the band in between on a straight line).
- With the Lobber's throw at 6, not 8, the plain recipe still spends 9.9% on 10-3. With a throw of 1, as a measure of the Lobbers' part, it spends 5.9%: the Lobbers make half of 10-3's repairs, so a quarter off their throw moves the level only 2 points.
- Every other Lobber level is inside its band or under it, and the same cut moves each down: 10-4 from 7.1% to 6.6%, 11-2 from 9.8% to 9.3%, 12-3 from 10.7% to 10.3%, and 10-5 from 2.4% to 2.2%, near the 2% where tower damage is too weak. The Lobber is region 10's tower damage creature. A smaller throw everywhere would thin every level to fix one.
- Fewer Lobbers on 10-3 fixes it. 10-3 brings 31 Lobbers in five waves. A copy with waves 4, 7, 9 and 12 at 3, 3, 4 and 4 Lobbers (from 6, 6, 7 and 8; wave 2, the first sight, keeps its 4) brings 18. Its plain recipe spends 8.8% on repairs and still wins 2 of 8 placements, the best with 8 lives (as built: 2 of 8, 9 lives).
- Each share is the report's measure: the plain recipe's best Normal placement, its repairs over all the gold it took in, compared on the same gate placement.

### 1.5 The new bosses' packs

The analyst's recommendation 5, as the DM decided (call 4), at numbers measured with this step's towers and strengths. data/segments/packs.json, the boss wave's strength in both packs of each boss:

| Boss | Packs | Before | The report's fit | Now |
|---|---|---|---|---|
| Cragback | `b6_crag_cliffs`, `b6_crag_harbor` | 60, 50 | 140 | 130 |
| Kettlehump | `b6_kettle_moor`, `b6_kettle_camp` | 50, 50 | 230 | 190 |
| Boomtum | `b6_boom_green`, `b6_boom_fair` | 60, 50 | 230 | 200 |
| Highstep | `b6_highstep_ford`, `b6_highstep_hamlet` | 55, 50 | about 215 | 180 |

- Measured as the report did: the boss's first pack forced into every run (`pack=`), at the tier of the boss's region, the second reading, 15 seeds of the 16 strategies, and the share of the runs that started wave 18 that won. The bar is 45% to 70%. Each ran at its tier's strength (1.7): 1.75 at tier 6, 1.0 from tier 7.
- At the report's numbers, Kettlehump, Boomtum and Highstep won only 41%, 39% and 36%. So I measured a second, lower number for each and took the number between the two that gives about 60%, a little above the band's middle, because every tier from 6 on is under its whole-run bar (1.7). Then I played that number to check it. These ran with 1.2's first Jar (3.5):

| Boss, tier | First point | Second point | Now | Check at the number now |
|---|---|---|---|---|
| Cragback, 6 | 140: 51.9% | 115: 72.1% | 130 | 58.9% (76 of 129) |
| Kettlehump, 7 | 230: 41.3% | 170: 71.0% | 190 | 61.3% (95 of 155) |
| Boomtum, 8 | 230: 39.2% | 170: 79.1% | 200 | 58.8% (87 of 148) |
| Highstep, 9 | 215: 35.5% | 160: 74.2% | 180 | 58.7% (91 of 155) |

- Each boss's two packs get the same number, as the DM asked. A boss wave then follows its tier's strength like every wave: Cragback's comes at 228 at tier 6 (130 times 1.75, rounded half up) and at 130 from tier 7.
- Only Advanced runs draw these packs, so no normal run or daily changes.
- At 50 to 60, the report found these bosses beaten in 80% to 100% of the runs that reached them.

The DM's follow-up added the bosses of regions 14 to 16, fitted the same way at their own tiers (10, 11 and 12). The points at 180 and 120 ran on this step's data before the follow-up's Potlid camp change (1.6), and the later points and the checks on the final data:

| Boss | Packs | Before | Now |
|---|---|---|---|
| Squallwing | `b6_squall_downs`, `b6_squall_mills` | 60, 55 | 105 |
| Grabblepaws | `b6_grabble_abbey`, `b6_grabble_orchard` | 55, 50 | 120 |
| Old Midnight | `b6_midnight_field`, `b6_midnight_wall` | 50, 50 | 100 |

| Boss, tier | First point | Second point | Third point | Now | Check at the number now |
|---|---|---|---|---|---|
| Squallwing, 10 | 180: 14.2% | 120: 48.5% | 100: 64.9% | 105 | 60.4% (81 of 134) |
| Grabblepaws, 11 | 180: 26.0% | 120: 62.5% | | 120 | the second point, 62.5% (60 of 96) |
| Old Midnight, 12 | 180: 8.8% | 120: 39.5% | 90: 76.3% | 100 | 63.2% (72 of 114) |

- At 50 to 60 the runs that met them at tiers 10 to 12 won 90% (27 of 30), 93% (27 of 29) and 100% (17 of 17), in the whole runs of 1.7 before the follow-up.
- Grabblepaws's second point was already about 60%, so I took it. It ran on the data before Potlid camp's change (1.6), which only moves how many runs reach wave 18, not who wins there.
- These three bosses have no `boss_pct` and come at their tier's plain strength (1.0), so each pack's number is its boss wave's strength. Squallwing comes with 3,150 health, Grabblepaws with 4,800 and Old Midnight with 5,000 (health times strength / 100). Each has its own way to hurt a run, so the numbers differ.

### 1.6 The four packs that bring a new creature

The analyst's recommendation 2 (c), as the DM decided. data/segments/packs.json, the new creature's count in every wave of the pack, halved and rounded half up:

| Pack | Creature | Before | Now |
|---|---|---|---|
| `b4_potlid_camp` | Potlid | 3, 3 | 2, 2, and 2 Shellbacks in its first wave, not 4 (below) |
| `b3_thistle_stalls` | Popthorn | 5, 4, 4 | 3, 2, 2 |
| `b4_wobbly_watch` | Wobbler | 4, 3 | 2, 2 |
| `b3_pebble_throw` | Lobber | 5, 4, 5 | 3, 2, 3 |

Every other group, the packs' strengths and their tiers stay. Only Advanced runs draw them (from run tier 6, 7 or 8, by their creatures), so no normal run or daily changes (3.6).

What it did. The share is the runs that lost in the pack's three waves, of the runs that reached its first wave; the bar is at most 10% (RULES 14.8). Before: the report's tier 9 column (as built, strength 1.75). Now: this step's numbers and strengths (1.7), the second reading, 30 seeds a tier (3.5), summed over tiers 6 to 12.

| Pack | Before, tier 9 | Now, tiers 6 to 12 together | Now, its worst tier |
|---|---|---|---|
| `b4_potlid_camp` | 76% (16 of 21) | 28.8% (34 of 118); 35.6% (42) with its first wave's 4 Shellbacks | 41% at tier 9 (13 of 32); 47% (15) with 4 Shellbacks |
| `b3_thistle_stalls` | 56% (64 of 115) | 7.7% (27 of 352) | 19% at tier 12 (6 of 32) |
| `b4_wobbly_watch` | 55% (11 of 20) | 13.2% (31 of 235) | 31% at tier 9 (10 of 32) |
| `b3_pebble_throw` | 42% (52 of 124) | 10.1% (63 of 624) | 22.5% at tier 11 (18 of 80) |

- Thistle stalls is under the bar, Pebble throw at it, and Wobbly watch near it (10.9% over tiers 6 to 10). Potlid camp was still far over. In the reading with 1.2's first Jar, 28 of its 44 losses came in its first wave, where two Potlids walk 1.5 s ahead of four Shellbacks and lend them armor. Halving its Potlids again would leave one a wave, too few to teach the creature, so the Shellbacks are the lever.

The DM's follow-up took that lever: Potlid camp's first wave brings 2 Shellbacks, not 4 (`b4_potlid_camp`, wave 1's Shellback group; nothing else in the pack changes). Measured with the pack forced into every run's band 4 (`pack=b4_potlid_camp`) at tier 9, its worst tier, 30 seeds of the 16 strategies, the second reading, each run stopped after wave 12 (`stop=12`). Of the 454 runs that reached its first wave (wave 10):

| Shellbacks in its first wave | Lost in its three waves | Lost in its first wave |
|---|---|---|
| 4, before | 30.6% (139 of 454) | 84 |
| 3 | 27.8% (126) | 67 |
| 2, now | 22.9% (104) | 51 |

- For comparison, in the whole runs of tier 9 the band 4 packs together lose 21.4% of the runs that reach wave 10 (97 of 454). With 2 Shellbacks Potlid camp is about as hard as the band 4 packs it is drawn with, and over the fair pack bar as most of them are (2.5). 3 Shellbacks still left it 6 points above them.
- The Potlids still lend their armor to the Shellbacks that walk behind them, so the first wave still teaches the creature.
- Most packs lose more at tiers 11 and 12, where the creatures of regions 14 to 16 wear the runs down. Of the 58 packs of bands 1 to 5 that tiers 6 to 12 drew, 37 are over the bar summed over those tiers, among them `b4_gold_abbey` (51%), `b4_glowing_watch` (36%), `b4_stilt_ford` (36%) and `b5_wobbly_siege` (32%). Those are not this step's (2.5).
- The samples are small: 10 to 128 runs a pack and tier.

### 1.7 The Advanced run's strength by tier, and the older bosses

The DM's call 7, through contract change A (the roguelite engineer's `strength_pct_by_tier`), and the DM's follow-up on the older bosses. data/runs/run.json, block `advanced`:

`"strength_pct_by_tier": {"7": 100, "8": 100, "9": 100, "10": 100, "11": 100, "12": 100}`

Tiers 5 and 6 have no entry and keep `strength_pct`, 175. From tier 7 every wave, boss waves included, has a normal run's size.

The older bosses' percents, `advanced.boss_pct`: the DM's follow-up moved each halfway to 100, rounded half up, the same at every tier. The DM chose this over the percent by tier my first report asked for, so the contract does not change.

| Boss | Before | Now |
|---|---|---|
| Grumblesack | 140 | 120 |
| Ironshell | 130 | 115 |
| Moon Moth | 140 | 120 |
| Old Tusk | 130 | 115 |
| Burrowbelly | 150 | 125 |
| Old Hayrick | 155 | 128 |
| Snowsnore | 160 | 130 |
| Glimmertoad | 145 | 123 |

What the bots win, Normal, the second reading, 30 seeds of the 16 strategies (480 runs a tier), with all of this step's final numbers. "Before the follow-up" is the same reading with the old percents, Potlid camp's 4 Shellbacks, Swift Doves at 8 and the three late bosses at 50 to 60. As built is the report's second reading, at 175 on c4f7df7's data, which had no tier above 9:

| Run tier | Factor | Best strategy (bar 45% to 65%) | The 16 together (bar 25% to 45%) | Before the follow-up | As built |
|---|---|---|---|---|---|
| 5 | 1.75 | economy_wide_early 63.3% | 41.5%, in the band | 34.2% | 31.9% |
| 6 | 1.75 | risk_wide_early 53.3% | 27.1%, in the band | 24.0% | 29.0% |
| 7 | 1.0 | economy_wide 53.3% | 31.3%, in the band | 22.1% | 15.4% |
| 8 | 1.0 | random_tall 53.3% | 29.0%, in the band | 22.3% | 11.9% |
| 9 | 1.0 | economy_wide and random_tall 60.0% | 33.1%, in the band | 25.6% | 16.0% |
| 10 | 1.0 | random_tall 50.0% | 25.6%, in the band | 19.2% | |
| 11 | 1.0 | random_tall 50.0% | 17.5%, 7.5 points under | 19.8% | |
| 12 | 1.0 | random_tall 36.7%, under | 14.8%, 10.2 points under | 16.0% | |

- Tiers 5 to 10 are in both bands. Tier 5 stays under 45%, so it needs no entry of its own above 175, and tier 6's flag of 1 point is gone.
- Tiers 11 and 12 are under. Their runs end mostly in waves 10 to 17, not at the boss (below), and they lost a little because their late bosses are real bosses now (1.5): at tier 11 the runs that met Squallwing won 27 of 30 before and 12 of 30 now, and those that met Grabblepaws 13 of 15 before and 5 of 14 now. The DM's next step for them, the report's 2 (b), is below.
- Won runs average 11.9 to 12.7 minutes on Normal, at the bar's low end (tier 10's 11.9 a hair under it). Repairs take 10.5% to 12.8% of all gold.
- Tall strategies win less often than wide ones at tiers 5 and 6, by 23 and 16 points (the report's "tiers 4 to 6" flag, which it raised as built too), and more often at tiers 7 to 9, by 12, 13 and 13 points. These are flags, above 10 points. At tiers 10 to 12 the gap is 5 to 9 points.

Where the runs end, and the runs that start wave 18 and win (the boss pack bar is 45% to 70%):

| Run tier | Lost in waves 1 to 9 | 10 to 17 | Wave 18 | Runs that start wave 18 and win | Before the follow-up |
|---|---|---|---|---|---|
| 5 | 69 | 131 | 81 | 71.1% (199 of 280), 1.1 points over: a flag | 58.6% |
| 6 | 101 | 150 | 99 | 56.8% (130 of 229) | 50.2% |
| 7 | 35 | 134 | 161 | 48.2% (150 of 311) | 34.2% |
| 8 | 41 | 137 | 163 | 46.0% (139 of 302) | 35.7% |
| 9 | 26 | 155 | 140 | 53.2% (159 of 299) | 41.0% |
| 10 | 53 | 156 | 148 | 45.4% (123 of 271) | 33.8% |
| 11 | 56 | 212 | 128 | 39.6% (84 of 212) | 44.6% |
| 12 | 57 | 234 | 118 | 37.6% (71 of 189) | 40.3% |

The bosses, in the same files (the runs that start wave 18 against each, and how many win):

- The nine older bosses together: 66% at tiers 5 and 6 (301 of 457) and 46% at tiers 7 to 12 (557 of 1,220). Before the follow-up: 55% and 32%. So the halfway percents put them in the band at every tier, near its top at tiers 5 and 6 and near its bottom from tier 7, as one number a boss for every tier can.
- Glimmertoad is now too soft: 79% over tiers 5 to 12 (165 of 208), and 90% at tier 5 (61 of 68). Before the follow-up it was 62.5% (130 of 208), in the band. Section 6 asks about it (question 2).
- Rumblefoot, whose strength is in its packs and not in `boss_pct`, is now the strongest of the older bosses: 61% at tiers 5 and 6 (34 of 56) and 23% at tiers 7 to 12 (38 of 164). Section 7 says what its packs could do.
- The later bosses: 54% at tier 6 (Cragback, 28 of 52) and 46% at tiers 7 to 12 (169 of 364). Old Midnight's runs won 5 of 17 at tier 12, Squallwing's 12 of 30 at tier 11 and Grabblepaws's 5 of 14 at tier 11 and 11 of 14 at tier 12. The samples are small, and 1.5's forced checks (96 to 155 runs each) are the better measure of a boss at its own tier.

The report's 2 (b) for tiers 11 and 12. The DM asked for lower offer weights on the four tower cards of regions 11 and 12 (Woodpecker Post, Nettle Hut, Wishing Well, Cuckoo Clock), in cards.json or in run.json's `weights`, if a tier stayed under 25%. No data file can do that:

- cards.json gives a card no weight. A draft picks a card kind by run.json's `weights`, one weight a kind (tower 30, perk 25, gate 10, economy 20, risk 15), and then one card of that kind, each equally likely (src/run/run_session.gd, `offers`).
- run.json's `weights` is read by every run. A lower tower weight would offer every tower card less often, in normal runs and the daily too, and in an Advanced run would cut the old tower cards as much as these four.

So I changed no weight. What the lever could do at most, with the four cards out of the pool (`pool=minus:`, the same seeds; a lower weight would do less):

| Run tier | The 16 together, now | With the four cards out | Best strategy with them out | Runs that start wave 18 and win, with them out |
|---|---|---|---|---|
| 11 | 17.5% | 24.2%, 0.8 points under: a flag | random_tall 40.0%, under | 52.7% (116 of 220) |
| 12 | 14.8% | 22.5%, 2.5 points under: a flag | random_wide 46.7% | 46.0% (108 of 235) |

- Even at its fullest the lever leaves both tiers just under the band. More runs start wave 18 (220 and 235, against 212 and 189 now). At tier 11 the losses in waves 10 to 17 do not fall (212 now, 218 with the cards out); at tier 12 they fall from 234 to 203.
- It would need a contract change (6, question 1). The rest of the gap at tiers 11 and 12 lies in the middle waves, where the packs of regions 14 to 16 have had no pass (the same question).

Relaxed, 30 seeds of the 16 strategies (480 runs a tier). The bars are at least 85% for the best strategy and 70% for the 16 together:

| Run tier | Factor | Best strategy (bar at least 85%) | The 16 together (bar at least 70%) | Before the follow-up, 10 seeds |
|---|---|---|---|---|
| 5 | 1.75 | economy_wide_early 96.7% | 86.5% | 86.2% |
| 6 | 1.75 | economy_wide_early 86.7% | 68.1%, 1.9 points under: a flag | 70.0% |
| 7 | 1.0 | economy_wide 96.7% | 81.3% | 85.0% |
| 8 | 1.0 | economy_tall 96.7% | 75.8% | 81.2% |
| 9 | 1.0 | economy_tall 96.7% | 81.5% | 86.9% |
| 10 | 1.0 | random_tall 96.7% | 73.3% | 73.1% |
| 11 | 1.0 | random_tall 86.7% | 63.8%, 6.2 points under | 60.0% |
| 12 | 1.0 | random_wide 86.7% | 59.6%, 10.4 points under | 68.1% |

- The best strategy meets its bar at every tier. The 16 together meet theirs at tiers 5 and 7 to 10. Tier 6 is a flag. Tiers 11 and 12 miss, as Normal does there: most runs end in waves 10 to 17 (6, question 1).
- On the same 10 seeds as the last column, the follow-up's Relaxed runs win up to 4.4 points more at tiers 5 to 10 (tier 6: 73.8% against 70.0%; tier 8 0.6 points less) and within a point at tiers 11 and 12. Seeds 11 to 30 are harder, so the 30-seed reading is lower than the 10-seed one at tiers 6 to 9 and 12.
- Won Relaxed runs average 11.9 to 12.5 minutes, at the bar's low end (tiers 7 and 8 a hair under 12). Repairs take 9.5% to 13.8% of all gold.

The ceiling: with these numbers wave 17 is at most 455 (175 at tiers 5 and 6, 260 from tier 7), and the largest boss wave of any pack is Grumblesack's: 610 at tiers 5 and 6 and 348 from tier 7, all under 1,000. RunData's check passes with the real files (3.7).

Why 100 from tier 7 (from the first part of this step):

- At tiers 7 to 9 the lower the factor, the more runs the bots win. The report's sweep at tier 8: 150 gives 15.2%, 135 gives 16.6%, 120 gives 19.6% and 100 gives 25.2% (its section 7.2, with the new bosses still at 50 to 60). A bigger wave brings more gold, but its health and the new creatures cost more than the gold buys. 100 is the least a tier may have: the contract allows 100 to 1,000 (ARCHITECTURE 15.7, and 15.29 for the map by tier).
- Tiers 5 and 6 keep 175, as the DM asked. At tier 6 a lower factor did not help: 150 won 21.3% where 175 won 22.3% (with the report's boss numbers of 1.5, before I set them, and the first Jar of 1.2).

The levers I measured at tier 8 before the follow-up, on this step's data with the old percents (Normal, the second reading, 30 seeds, the same seeds). The DM took the second row:

| At tier 8 | The 16 together (bar 25% to 45%) | Best strategy (bar 45% to 65%) | Runs that start wave 18 and win (bar 45% to 70%) |
|---|---|---|---|
| Before the follow-up | 22.3% | economy_tall 50.0% | 35.7% (107 of 300) |
| Each older boss's `boss_pct` halfway to 100 | 28.8% | random_tall 53.3% | 46.0% (138 of 300) |
| No `boss_pct`: the older bosses at their packs' own strengths | 38.5% | economy_tall 73.3%, over | 61.7% (185 of 300) |
| The four tower cards of regions 11 and 12 out of the pool (the report's 2 (b)) | 28.1% | random_tall_early 46.7% | 37.6% (135 of 359) |

With every number of the follow-up, tier 8 gives 29.0%, as the second row did.

### 1.8 Swift Doves: 5 more damage per hit

The DM's follow-up took my suggestion. data/cards/cards.json, card `swift_doves`, granted for its effect and text only: its `tower_add` of damage 8 becomes 5, and its text says so (5).

- Before: "Dovecotes deal 8 more damage per hit." Now: "Dovecotes deal 5 more damage per hit."
- With the Dovecote at 0.6 (1.1), 8 was 62% more for a tier 1 Dovecote (8 on 13). 5 is 38% more, near the card's old share of 36% (8 on 22). On a tier 6 Royal Dovecote it is 4%, as before (5 on 135, 8 on 225).
- Only Advanced runs from tier 9 hold the Dovecote and its card, so no level, normal run or daily changes. The whole runs of 1.7 at tiers 9 to 12 played with it.

### 1.9 Not changed, on purpose

- Regions 1 to 8, normal runs and the daily: no number they read changes (3.6).
- The plain recipe (the report's recommendation 12). On 13-4 to 13-6 its only tower that hits flyers is the Sling Post, so it loses every placement there on Normal, as it did before this step. The cut changes nothing for it, since it never builds a Dovecote. The DM asked whether it still has a flyer answer: no, and it never had one there. EXPANSION2 12.2 sets no plain recipe bar from region 13 on, because the region's new towers carry those levels. The recipe those levels answer to is the hinted one with the region's attackers in its turn, and it wins all three with the Dovecote at 0.6 (3.3). So no rule changes.
- The Giant Bow (the report's note to recommendation 11): weak against Pips at tier 6 by design. It is a boss tower.
- The Lobber (1.4) and every other creature.
- Card numbers other than Swift Doves (1.8). More Fireflies adds 3 to every Jar: the same at tiers 1 and 2, and a little more of a path's damage than before (3 on 10 against 3 on 12).

## 2. Changes per owner

### 2.1 Game designer (done in this step)

- data/stats/towers.json: `dovecote` (1.1), `firefly_jar` (1.2), and `woodpecker_post`'s `twin_beaks` tiers 5 and 6 (1.3).
- data/segments/packs.json, granted for these only: the boss waves of the two packs of Cragback, Kettlehump, Boomtum, Highstep, Squallwing, Grabblepaws and Old Midnight (1.5); the new creature's counts in `b4_potlid_camp`, `b3_thistle_stalls`, `b4_wobbly_watch` and `b3_pebble_throw`, and the Shellbacks of Potlid camp's first wave (1.6). Nothing else in the file changes.
- data/runs/run.json, granted for these keys only: `advanced.strength_pct_by_tier` and `advanced.boss_pct` (1.7).
- data/cards/cards.json, granted for this only: Swift Doves's effect and text (1.8).
- RULES.md (the change note, 14.10), PROGRESSION.md (3.3, 3.5, 5.6, 8), EXPANSION2.md (the change note, 6.1, 6.10, 6.18, 6.20, 11.2, 11.3) and this file. PROGRESSION 3.3's table of boss percents also lost its "planned" marks: the four percents of regions 1 to 4 have been in run.json since contract A13f.

### 2.2 Level designer

- **13-4 and 13-5: a lone Dovecote still earns three stars** (1.1, 3.1), and their third stars (at most 4 kinds of tower, at most 2 gates) do not stop it. The DM passed this to the level designer, who owns both levels. What I tried, for them to use or not: creatures the Dovecote cannot aim at from afar. A Leafcloak can be aimed at only from within 2 tiles (RULES 6.7), so Leafcloaks make a lone Dovecote need a tower by the road, while a mix with a Dovecote has its answer. One copy of 13-4, with this step's towers: wave 8 gains the group `{"enemy": "leafcloak", "count": 6, "entrance": 2, "at_ms": 8800, "every_ms": 1300}` after its Potlids, with its strength unchanged (wave 7 already brings 5 Leafcloaks the same way).
  - A lone Dovecote wins 30 and 218 of 600 builds at seeds 943406 and 973406, the best with 14 lives, so never the second star (15 lives). On 13-4 as it is, at the same seeds, it earns three stars in 13 and 169 (3.1).
  - The hinted recipe (`hinted=6`) wins 12 of 41 placements, the best with 17 lives (without the Leafcloaks 19 of 41, 17), and every placement on Relaxed, with 39 lives at best.
  - Mixed play keeps its three stars. A four-kind search (Dovecote, Sling Post, Pumpkin Catapult, Bakery, seed 963402) finds 245 three-star builds of 600, the first at build 17 and the best with 20 lives (without the Leafcloaks 223). The report's 12 kept three-star builds, made for the waves as they are, win 7 times and keep no three stars (4 without the Leafcloaks): a player who built for the old wave 8 would need a tower by the road.
  - The lone searches of 3.1 should run again on the changed levels. 13-5 was not tried.
- **10-3's repairs** (1.4): fewer Lobbers, for example waves 4, 7, 9 and 12 at 3, 3, 4 and 4. The copy measured in 3.4 kept the plain recipe's wins.
- **12-5's third star** (3.2): the level designer is changing it, so I leave it to them. My deep search at the report's seed found no three-star build on the level as it was, with this step's towers or with 6050715's.
- Potlid camp (1.6) is done: the DM gave me its first wave's Shellbacks.
- Regions 10 to 13 were measured here on 6050715's levels, and the hinted recipes on a copy of the working tree's levels (3.3). The level designer's own checks of the levels they changed use this step's tower numbers already: tests/levels/test_level_smoke.gd's written builds for 11-6 and 13-6 were mended for them.

### 2.3 Roguelite engineer and architect

- **The boss percent by tier is withdrawn.** The DM chose the older bosses' percents halfway to 100 at every tier (1.7), which needs no contract change. Tiers 5 to 10 are now in the bar; tiers 11 and 12 are not (17.5% and 14.8%). The report's 2 (b), which the DM asked for there, needs a weight per card, and no file has one. With the four tower cards of regions 11 and 12 out of the pool, the most such a weight could do, tiers 11 and 12 reach 24.2% and 22.5% (1.7). Section 6 (question 1) recommends a pack pass first and says what a card weight would need, if the DM wants one.
- The tests that pinned the old single strength, and "bigger waves" in src/run/run_session.gd line 40, the DM fixes (3.7). The comment already says "harder waves" in the working tree.
- tests/run/test_tier_9.gd pins Swift Doves's old 8 (1.8): line 134 its text, line 135 its effect's amount, and line 169 the damage it adds. Each becomes 5, and the text "Dovecotes deal 5 more damage per hit." (3.7).

### 2.4 UI engineer

- The DM fixes the UI string and its pins (3.7): src/ui/score_text.gd line 70 and tests/ui/test_scores_flow.gd line 585 say "harder waves" ("Advanced run: towers up to tier 6, the new towers and creatures, and harder waves."), and tests/ui/test_u15_regions_9_to_12.gd line 219 shows "10 -> 11". Lines 222 and 223 still hold: tier 5 keeps tier 4's damage (11), so no Damage line shows, and "Jumps 4 -> 5" stays.
- tests/ui/test_u19_region_13.gd pins the Dovecote's old numbers (22, 36, 90) but plays on the sim's fixtures (tests/sim/fixtures/region13_fixtures.gd), not on data/, so it passes. Nothing to do unless those tests move to the real data.

### 2.5 Balance analyst

- Repeat the lone searches of 13-4 and 13-5 once the level designer has changed them, at 600 builds with no dry stop and two seeds (3.1).
- The fair packs from tier 6 on: most packs of bands 1 to 5 lose more than 10% of the runs that reach them at tiers 6 to 12 (1.6). A pack pass for the Advanced run would find the worst.
- The bosses of regions 14 to 16 are fitted (1.5). The passes of regions 14 to 16 should check them again with their regions' other numbers.

### 2.6 Sim engineer

- tests/save/test_content_tiers.gd: `_set_tiers()` (lines 44 to 53) kept `strength_pct_by_tier`'s keys 7 to 12 in a copy with fewer tiers. The DM fixes it (3.7).
- tests/sim/fixtures/region13_fixtures.gd keeps the Dovecote's old numbers. That is allowed, since fixtures are their own data, and no test of tests/sim reads them against data/.

### 2.7 Everyone else

The art director and the render and audio engineers: nothing to do. No rule, id, name or look changes.

## 3. Evidence

### 3.1 The lone searches

A lone search plays one attacking tower with the level's Bells and Bakeries (`only=solo:TOWER`, RULES 12.6, No super tower). Each of mine ran 600 builds with no dry stop, with this step's tower numbers. A weaker tower can only lose lone three-star builds, and no other tower's lone search builds a Jar or a Dovecote, so the levels to check are the six where the report found a lone three-star win: 10-1, 10-2 and 11-1 for the Jar, 13-4 to 13-6 for the Dovecote.

| Level | Tower | Seed | Builds | Wins | Three-star builds | First at | Best lives, three stars |
|---|---|---|---|---|---|---|---|
| 13-4 | Dovecote | 943406 | 600 | 33 | 13 | 515 | 16 |
| 13-4 | Dovecote | 973406 | 600 | 232 | 169 | 286 | 19 |
| 13-5 | Dovecote | 943506 | 600 | 221 | 62 | 312 | 15 |
| 13-5 | Dovecote | 973506 | 600 | 181 | 3 | 580 | 15 |
| 13-6 | Dovecote | 943606 | 600 | 0 | 0 | | |
| 13-6 | Dovecote | 973606 | 600 | 113 | 0 | | (16 lives, two stars) |
| 13-4 | Dovecote at 0.5 (a what-if) | 943406 | 600 | 4 | 0 | | |
| 13-4 | Dovecote at 0.5 (a what-if) | 973406 | 600 | 148 | 70 | 404 | 16 |
| 10-1, third star "No tower above tier 4." | Firefly Jar | 8101008, the report's (as built 13 three-star builds) | 600 | 0 | 0 | | |
| 10-1, the same | Firefly Jar | 940108 | 600 | 1 | 0 | | (one star) |
| 10-2, third star "Use no gates." | Firefly Jar | 940208, the report's (as built 67 of 300) | 600 | 139 | 0 | | (20 lives, two stars; no win with no gates) |
| 10-2, the same | Firefly Jar | 970208 | 600 | 219 | 0 | | (20 lives, two stars; no win with no gates) |
| 11-1 | Firefly Jar | 8111008, the report's (as built 2) | 600 | 0 | 0 | | |
| 11-1 | Firefly Jar | 941108 | 600 | 0 | 0 | | |

- The analyst's own what-ifs at 0.6 found no lone Dovecote win on 13-4 and 13-5 in 150 and 300 builds (seeds 9134060, 8134060, 9135060, 8135060). The searches above went on to 600 builds at other seeds and found them, as the report warned (its section 8, call 3): a zero is evidence, not proof.
- The Jar rows are with this step's Jar: the paths at 0.8, tiers 1 and 2 as built. The first try, every damage times 0.8, gave no win at all on 10-1 (seeds 7101080, the analyst's, then 940108 and 970108 on the level designer's 10-1) and on 11-1 (7111080, 941108, 971108), and on 10-2 8 wins with one star (7102080). It was dropped for region 9's recipe (1.2).
- The level designer's searches of 10-2 found lone Jars and lone Sling Posts earning three stars at a gate placement, and none with no gates, so 10-2's third star is now "Use no gates." (EXPANSION2 8.4).
- 13-4's third star asks for at most 4 kinds of tower and 13-5's for at most 2 gates. A lone Dovecote with Bells and Bakeries meets both, so neither star stops it.

### 3.2 Mixed play still earns three stars

The report's kept three-star builds (`three_star_best`, at most 12 a level, from its any-tower searches) replayed with this step's towers on 6050715's levels and star rules. The level designer's changes of the same step are not in these. Where fewer keep three stars, the same builds replayed with 6050715's towers are in brackets.

| Level | Kept | Still three stars | | Level | Kept | Still three stars |
|---|---|---|---|---|---|---|
| 9-2 | 12 | 12 | | 11-4 | 12 | 12 |
| 9-3 | 12 | 12 | | 11-5 | 12 | 12 |
| 9-4 | 12 | 11 (as built 12) | | 11-6 | 12 | 11 (as built 12) |
| 9-5 | 12 | 10 (as built 11) | | 12-1 | 12 | 11 (as built 12) |
| 9-6 | 12 | 12 | | 12-2 | 10 | 10 |
| 10-1 | 12 | 12 | | 12-3 | 12 | 12 |
| 10-2 | 12 | 12 | | 12-4 | 12 | 12 |
| 10-3 | 12 | 12 | | 12-5 | 1 | 0 (as built 1) |
| 10-4 | 12 | 12 | | 13-1 | 12 | 12 |
| 10-6 | 12 | 12 | | 13-2 | 12 | 12 |
| 11-1 | 12 | 12 | | 13-3 | 12 | 12 |
| 11-2 | 12 | 10 (as built 12) | | 13-4 | 12 | 4 (as built 12) |
| 11-3 | 12 | 12 | | 13-5 | 12 | 11 (as built 12) |
| | | | | 13-6 | 12 | 0 (as built 12) |

- 10-5 and 12-6 had no three-star build to replay (their third stars change in this step, 2.2).
- 12-5's one kept build, the only three-star build of the report's deep search (1,500 builds, seed 9512500), wins with 6050715's towers and with the first Jar of 1.2, and loses its last wave with this step's: a near thing either way. The level designer made 12-5's third star "Call 5 waves early." in this step (it was 6). The same deep search on that level, at the same seed: with this step's towers no three-star build, 8 wins with five calls, the best with 14 lives; with 6050715's towers no three-star build and no win with five calls. So the third star stays rare for the bots with either set of towers. EXPANSION2 8.4 cites 39 builds with five calls and 15 lives from the level designer's own search; a second seed with this step's towers would settle it (2.2).
- On 13-4 and 13-6 the report's best builds leaned on Dove Flocks. Fresh any-tower searches of 1,000 builds at the report's seeds, with this step's towers:
  - 13-6 (seed 933600): 295 three-star builds, the first at build 428, all with 20 lives. Every one holds a Dovecote, a Dove Flock, a Lullaby Bell and Pumpkin Catapults, and 285 a Gatehouse.
  - 13-4 (seed 933400): 463 wins, 309 of them with two stars and the best with all 20 lives, but none with at most 4 kinds of tower, which the third star asks. A search that may only use four kinds finds them: with the Dovecote, Sling Post, Pumpkin Catapult and Bakery (seed 963402), 223 three-star builds of 600, the first at build 17 and the best with 20 lives; with the Sling Post, Pumpkin Catapult, Bakery and Gingerbread House and no Dovecote (seed 963401), 10. So the star stays in reach, and the Dovecote helps a mix there.

### 3.3 The plain and hinted recipes

Which recipes this step's towers can reach (tools/balance/bot.gd):

- **The plain recipe** builds from a fixed list of attackers that holds neither the Jar nor the Dovecote, and takes every tower up its first path, so never Twin Beaks (the Woodpecker's second). No plain result changes on any level, Normal, Relaxed or Twist. The level designer's level changes are theirs to check.
- **The hinted recipes of regions 10 to 13** (`hinted=5` and `6`, the report's) add the hint's tower and, in 6, the region's new attackers. Of this step's towers they build only the Dovecote: 13-4's hint names it, and it is region 13's new attacker. The Woodpecker Post joins region 11's turn on its first path. No hint of regions 10 to 14 names the Jar.
- **Region 9's hinted recipe** (`hinted=2`, E9.2's) puts the Jar in the turn on every level that offers it. It is the recipe region 9's bar reads (TUNING_R9.md 3.3).

Placements won of all, and the best placement's lives, Normal. "As built" is 6050715's towers, "now" this step's.

| Level | Recipe | As built | Now |
|---|---|---|---|
| 13-4 | `hinted=6` | 41 of 41, 19 | 19 of 41, 17 |
| 13-5 | `hinted=6` | 34 of 34, 20 | 26 of 34, 20 |
| 13-6 | `hinted=6` | 57 of 57, 20 | 57 of 57, 19 |
| 13-4 | `hinted=5` | 41 of 41, 19 | 19 of 41, 17 |
| 9-2 | `hinted=2` | 4 of 11, 13 | 4 of 11, 13 |
| 9-3 | `hinted=2` | 3 of 10, 13 | 3 of 10, 13 |
| 9-4 | `hinted=2` | 4 of 9, 18 | 4 of 9, 18 |
| 9-5 | `hinted=2` | 2 of 14, 3 | 2 of 14, 3 |
| 9-6 | `hinted=2` | 4 of 15, 9 | 4 of 15, 9 |
| 14-1 | `hinted=2` | 11 of 13, 14 | 11 of 13, 14 |
| 14-2 | `hinted=2` | 10 of 13, 19 | 10 of 13, 19 |
| 14-3 | `hinted=2` | 10 of 27, 17 | 10 of 27, 17 |
| 14-4 | `hinted=2` | 6 of 15, 12 | 4 of 15, 12 |
| 14-5 | `hinted=2` | 34 of 34, 19 | 34 of 34, 19 |
| 14-6 | `hinted=2` | 1 of 44, 8 | 1 of 44, 8 |

- Region 13's `hinted=6` rows now are the analyst's what-if, `x/towers_dove60.json` in the report's raw folder, whose Dovecote is exactly this step's and whose other changed numbers these recipes do not build there. The `hinted=5` row of 13-4 is mine. 13-5's change in this step is its Twist only, so its Normal rows hold.
- The hinted recipe still wins all three levels of region 13 with 17 to 20 lives. It wins fewer placements on 13-4 and 13-5: with a weaker Dovecote the gates matter more there, as they should.
- Region 9 plays exactly as built: the same placements win with the same lives, Normal and Relaxed (every placement wins every level on Relaxed with 40 lives). The first try, every Jar damage times 0.8, lost every placement of 9-5 (lost in wave 4) and kept 12 lives on 9-4 and 2 on 9-6 (1.2).
- Region 14 offers the Jar on every level, but none of its hints names it, so its own hinted recipe (`hinted=5` and `6`) never builds one, and neither does its plain recipe: both play as built. As a check with the Jar in the turn anyway (`hinted=2`), region 14 plays as built but for two placements of 14-4, whose best keeps the same 12 lives. On Relaxed every placement wins every level with 37 to 40 lives, as built. The first try at every damage times 0.8 cost 14-1 8 lives at best and 7 placements. Regions 15 and 16 offer no Jar.

### 3.4 Repairs and the Lobber

The report's measure: the plain recipe's best Normal placement, its repairs over all the gold it took in. Each variant is compared on the same gate placement. Region 10's band is about 3.7% to 9%, region 11's 4.4% to 10%, region 12's 5.1% to 11% (the report's straight line between EXPANSION2 12.2's ends).

| Level | As built | Lobber's throw 6 (was 8) | Throw 1 |
|---|---|---|---|
| 10-3 | 11.9% (9 lives) | 9.9% (11 lives) | 5.9% (12 lives) |
| 10-4 | 7.1% | 6.6% | |
| 10-5 | 2.4% | 2.2% | |
| 11-2 | 9.8% | 9.3% | |
| 12-3 | 10.7% | 10.3% | |

10-3 with 18 Lobbers in place of 31 (1.4): 8.8%, 2 of 8 placements won, the best with 8 lives. These ran with `enemies=` set to a copy of enemies.json with the Lobber's `tower_attack.damage` at 6 or 1, and `level_file=` for the 10-3 copy.

### 3.5 The Advanced run

The tables are in 1.5 to 1.7. How they were read:

- `tools/balance/runs.gd mode=rates advanced=1`, the 16 named strategies, the second reading (the three newer tower cards of RULES 14.8 out of the pool), 30 seeds a tier on Normal and on Relaxed, seeds 1 up. The report and the first part of this step played Relaxed with 10 seeds; the DM's follow-up asked for 30. A forced boss pack (1.5) is 15 seeds with `pack=`, and the forced Potlid camp (1.6) 30 seeds with `pack=` and `stop=12`.
- Each data folder was a copy of this step's data/ with `advanced.strength_pct` at the tier's factor (3.8). The clean load of the real files (3.7) gives the same factors through `strength_pct_by_tier`.
- The final whole runs of tiers 5 to 9 played on a folder made before the three late bosses' numbers were set. Those packs are of tiers 10 to 12, so no run of tier 9 or below can draw them: the same 48 runs of tier 9 (seeds 1 to 3) played with and without them give identical rows. Tiers 10 to 12 played on the final folder.
- The four bosses' checks of 1.5 were played with the first Jar of 1.2 (every damage at 0.8), and with the old percents of the older bosses, which a run with a forced boss pack never meets. The whole runs of 1.7, with the final Jar, agree with them within their small samples.
- Bars: PROGRESSION 6.3 (the 16 together 25% to 45%, the best strategy 45% to 65%, Relaxed at least 70% and 85%), RULES 14.8 (a fair pack loses at most 10% of the runs that reach it; a boss pack wins 45% to 70% of the runs that start wave 18). RULES 14.8 reads the bars at tiers 5, 8 and 12; the DM asked for every tier from 5 to 12.

### 3.6 Regions 1 to 8, normal runs and the daily

- Every level of regions 1 to 8 on Normal, Relaxed and its Twist, three fixed strategies each, played with 6050715's stat files and with this step's, every event, save and result compared, and a third game per pair that switches files at a save (a scratch script outside the repo, as in E12.1a and E9.3): 48 levels, 1,296 games, 432 pairs, 0 differ. It ran last, with the stat files as they are in this step.
- Normal runs at tiers 0 and 4 (`pool=base`, seeds 1 to 4, the 16 strategies), with 6050715's data folder and with this step's final data, the follow-up's included: 64 runs each, every row identical. The first part's check, with the first Jar of 1.2 and the report's boss numbers, was identical too.
- Why nothing else can change: the changed towers belong to tiers 5, 7 and 9 (the Jar, the Woodpecker Post and the Dovecote); the changed packs need a creature of tier 6 or more; Swift Doves is a card of the Dovecote's tier, 9; and `strength_pct_by_tier` and `boss_pct` are read only by Advanced runs. Normal runs and the daily use tiers 0 to 4 only (RULES 14.10, 15).

### 3.7 The test suite

`godot --headless --path . --script res://tests/run_tests.gd` on a copy of the working tree as of 20:30, with every file of this step, the follow-up's included, and the other owners' files of the same step, among them the DM's fixes of the pins below. It ran in two parts, because the first stopped at the one hour limit I gave it while the bots shared the machine: audio, levels, project, render and run (1,177 tests in 59 files), then `-- --only=save,sim,theme,ui` (2,046 tests in 142 files). Of 3,223 tests in 201 files, 3,221 pass and 2 fail, both in one file of the roguelite engineer's, and both pin Swift Doves's old 8 (1.8):

| Test | Line | Pins | The fix |
|---|---|---|---|
| tests/run/test_tier_9.gd, `test_the_perks_of_region_13` | 134 | the text "Dovecotes deal 8 more damage per hit." | "Dovecotes deal 5 more damage per hit." |
| the same | 135 | the effect `["tower_add", "damage", 8]` | 5 |
| tests/run/test_tier_9.gd, `test_swift_doves_adds_damage_to_the_dovecote_only_and_keeps_the_whole_map` | 169 | `base.damage + 8` | `base.damage + 5` |

The pins my first report listed (tests/run/test_boss_pct.gd, tests/run/test_tier_5.gd, tests/save/test_content_tiers.gd, tests/ui/test_u15_regions_9_to_12.gd and the "harder waves" line of tests/ui/test_scores_flow.gd) pass with the DM's fixes. All of tests/levels passes, the smoke test's written builds included.

The clean load of the real files (GameData, a scratch script outside the repo, on the same copy) reports no problem. `advanced_strength_pct` gives 175 at tiers 5 and 6 and 100 at tiers 7 to 12, so wave 17 comes at 455 and 260. Grumblesack's boss wave is still the largest: 610 at tiers 5 and 6 and 348 from tier 7 (290 times 1.75, then times 1.2). The late bosses' waves come at their packs' numbers (105, 120 and 100), and Rumblefoot's at 525 and 300 (its 300 times 1.75, and 300).

### 3.8 How to repeat

From the root of a clean copy of 6050715, after `godot --headless --path . --import`. Each job is a line for `bash tools/balance/run_list.sh LIST 1`, as in E10-13.2, and at most two of mine ran at a time. NOC stands for `pool=minus:tower_scarecrow,big_hat,tower_snow_fort,packed_snow,tower_moth_lantern,bright_wick`, the second reading. TOWERS is a copy of this step's data/stats/towers.json. LEVEL is a copy of a level file of this step. DATA is a copy of this step's whole data folder with run.json's `advanced.strength_pct` set to the run's tier's factor, 175 or 100: 6050715's code has no `strength_pct_by_tier`, and for runs of one tier the two give the same waves. E10 is the analyst's raw folder, docs/balance/raw/2026-12-04-e10.

```
# 3.1, lone searches: Dovecote seeds 943406, 973406, 943506, 973506, 943606, 973606 (13-4 to 13-6)
mode=search level=r13_l4 seed=943406 evals=600 budget_s=1800 towers=TOWERS only=solo:dovecote out=OUT.json
# Jar seeds 8101008 and 940108 (10-1), 940208 and 970208 (10-2), each with its level file of this step; 8111008 and 941108 (11-1)
mode=search level=r10_l1 level_file=LEVEL seed=8101008 evals=600 budget_s=1800 towers=TOWERS only=solo:firefly_jar out=OUT.json
# 3.2, replays and fresh searches
mode=replay level=r13_l4 from=E10/s/r13_l4_search_any.json pick=three_star_best towers=TOWERS out=OUT.json
mode=search level=r13_l6 seed=933600 evals=1000 budget_s=3600 towers=TOWERS out=OUT.json
mode=search level=r13_l4 seed=963402 evals=600 budget_s=3600 towers=TOWERS only=dovecote,sling_post,pumpkin_catapult,bakery out=OUT.json
mode=search level=r12_l5 level_file=LEVEL seed=9512500 evals=1500 budget_s=5400 towers=TOWERS out=OUT.json
# 2.2, a copy of 13-4 with 6 Leafcloaks in wave 8 (CLOAK), the same jobs as above with level_file=CLOAK
mode=search level=r13_l4 level_file=CLOAK seed=943406 evals=600 budget_s=1800 towers=TOWERS only=solo:dovecote out=OUT.json
mode=plain level=r13_l4 level_file=CLOAK hinted=6 towers=TOWERS out=OUT.json
# 3.3 and 3.4, recipes (hinted=2 on 9-2 to 9-6 and 14-1 to 14-6, hinted=5 on 13-4)
mode=plain level=r9_l2 hinted=2 towers=TOWERS out=OUT.json
mode=plain level=r10_l3 towers=TOWERS enemies=ENEMIES_LOBBER_6.json out=OUT.json
# 1.5, a boss pack forced into every run at its own tier and a trial strength (Squallwing at tier 10, Grabblepaws 11, Old Midnight 12)
SCRIPT=runs.gd mode=rates first=1 count=15 NOC relaxed=0 advanced=1 tier=7 leaks=1 pack=b6_kettle_moor tweak=pack_strength:b6_kettle_moor;190 data=DATA out=OUT.json
SCRIPT=runs.gd mode=rates first=1 count=15 NOC relaxed=0 advanced=1 tier=10 leaks=1 pack=b6_squall_downs tweak=pack_strength:b6_squall_downs;105 data=DATA out=OUT.json
# 1.6, Potlid camp forced into band 4 at tier 9, each run stopped after wave 12, with DATA holding 4, 3 or 2 Shellbacks in its first wave
SCRIPT=runs.gd mode=rates first=1 count=30 NOC relaxed=0 advanced=1 tier=9 leaks=1 pack=b4_potlid_camp stop=12 data=DATA out=OUT.json
# 1.6 and 1.7, Advanced runs, Normal and Relaxed, 30 seeds each, tiers 5 to 12
SCRIPT=runs.gd mode=rates first=1 count=30 NOC relaxed=0 advanced=1 tier=8 leaks=1 data=DATA out=OUT.json
SCRIPT=runs.gd mode=rates first=1 count=30 NOC relaxed=1 advanced=1 tier=8 leaks=1 data=DATA out=OUT.json
# 1.7, the levers at tier 8 before the follow-up: DATA with `boss_pct` emptied or each percent halfway to 100, or the four cards out (also at tiers 11 and 12 on the final DATA)
SCRIPT=runs.gd mode=rates first=1 count=30 NOC,tower_woodpecker_post,tower_nettle_hut,tower_wishing_well,tower_cuckoo_clock relaxed=0 advanced=1 tier=8 leaks=1 data=DATA out=OUT.json
# 3.6, normal runs, with 6050715's data folder and with this step's
SCRIPT=runs.gd mode=rates first=1 count=4 pool=base relaxed=0 tier=4 leaks=1 data=DATA out=OUT.json
```

- The tables of 1.7 are `godot --headless --path . --script res://tools/balance/adv_summary.gd -- dir=FOLDER` over the result files.
- The files of 1.6 and 1.7 were played whole with this step's final data. An earlier set, with 1.2's first Jar, is only quoted where the text says so.
- The A/B of regions 1 to 8 (3.6) and the share of each pack's losses (1.6) came from scratch scripts outside the repo that drive the same public API, as in E9.3.

## 4. For Bart

These change what Bart approved, so the DM tells him. Under the DM's rule of 2026-10-28 they go ahead once the DM accepts them.

1. **The Dovecote hits for 0.6 times what it did** on every tier: 13 at tier 1 (was 22), up to 135 for a tier 6 Royal Dovecote (was 225). Why: it reaches the whole map, so each one fires at every creature for its whole walk, and Dovecotes with no other attacking tower earned all three stars on 13-4 to 13-6. Now a mix does better. On 13-4 and 13-5 a lone Dovecote can still earn three stars, and the level designer looks at those two levels.
2. **The Firefly Jar's two paths hit for 0.8 times what they did**: a Firefly Swarm 10 to 16 (was 12 to 20), a Far Flicker 11 to 22 (was 14 to 28). A tier 1 or 2 Jar keeps 6 and 9. Why: a crowd keeps every one of a chain's jumps busy, and Jars with no other attacking tower still earned three stars on 10-1, 10-2 and 11-1 on their paths. Cutting tiers 1 and 2 as well made region 9's levels too hard for players who follow their hints, so those stay.
3. **Twin Beaks**, the Woodpecker Post's second path, hits for 7 and 8 at tiers 5 and 6 (was 10 and 13). Its third target came with too big a step.
4. **Advanced runs from tier 7 have waves of normal size**, not 1.75 times: from tier 7 the new creatures make the run hard enough on their own. Tiers 5 and 6 stay at 1.75.
5. **The bosses of regions 1 to 9 are softer in Advanced runs**: each one's extra strength there is halved, at every tier. Grumblesack's boss wave was 1.4 times the size its tier gives it and is now 1.2 times, Snowsnore's was 1.6 times and is now 1.3, and so on. They had been sized at tier 5 and stopped about two thirds of the runs that reached them from tier 7. With 4 and 5, the bots win 26% to 42% of runs at tiers 5 to 10, inside the aim of 25% to 45%. Tiers 11 and 12 are still harder than the aim, 17.5% and 15%: most of those runs end in the middle waves, which no pass has sized yet.
6. **The bosses of regions 10 to 16 are real bosses in Advanced runs.** Their packs held placeholder strengths of 50 to 60, so the bots beat them in 80% to 100% of runs. Now Cragback 130, Kettlehump 190, Boomtum 200, Highstep 180, Squallwing 105, Grabblepaws 120 and Old Midnight 100, and about 60% of the runs that reach one at its own tier win.
7. **Four Advanced packs bring half as many of their new creature** (the Potlid, Popthorn, Wobbler and Lobber), because those packs ended 42% to 76% of the runs that met them, and the Potlid's pack brings 2 Shellbacks in its first wave, not 4. Each now ends about as many runs as the packs drawn with it.
8. The Roguelite card's Advanced line says "harder waves", not "bigger waves", since from tier 7 the waves are not bigger (5).
9. **The Swift Doves card adds 5 damage per hit, not 8**, so it keeps its old share of the weaker Dovecote's hit (5).

## 5. Every text a player sees that changes

The DM tells Bart each one (CLAUDE.md, 2026-10-28).

1. The numbers in the panels of the Dovecote and its paths, the Firefly Jar's two paths, and Twin Beaks at tiers 5 and 6: the "Now" columns of 1.1 to 1.3.
2. The before and after numbers on upgrades (RULES 9.5). An unchanged number is not listed.

| Upgrade | Before E10-13.3 | Now |
|---|---|---|
| Dovecote, tier 1 to 2 | Damage 22 -> 36 | Damage 13 -> 22 |
| Dovecote to Royal Dovecote | Damage 36 -> 90 | Damage 22 -> 54 |
| Dovecote to Dove Flock | Damage 36 -> 32 | Damage 22 -> 19 |
| Royal Dovecote, tiers 3 to 6 | Damage 90 -> 130, 130 -> 170, 170 -> 225 | Damage 54 -> 78, 78 -> 102, 102 -> 135 |
| Dove Flock, tiers 3 to 6 | Damage 32 -> 46, 46 -> 61, 61 -> 80 | Damage 19 -> 28, 28 -> 37, 37 -> 48 |
| Firefly Jar to Firefly Swarm | Damage 9 -> 12 | Damage 9 -> 10 |
| Firefly Jar to Far Flicker | Damage 9 -> 14 | Damage 9 -> 11 |
| Firefly Swarm, tiers 3 to 6 | Damage 12 -> 14, none at tier 5, 14 -> 20 | Damage 10 -> 11, none at tier 5, 11 -> 16 |
| Far Flicker, tiers 3 to 6 | Damage 14 -> 16, 16 -> 21, 21 -> 28 | Damage 11 -> 13, 13 -> 17, 17 -> 22 |
| Twin Beaks, tier 4 to 5 | Damage 7 -> 10 | No Damage line: it stays 7 |
| Twin Beaks, tier 5 to 6 | Damage 10 -> 13 | Damage 7 -> 8 |

The other lines of each offer (rate, targets, jumps, reaches) do not change.

3. In an Advanced run of tier 7 or more, the wave preview's health and bounty numbers follow strength 1.0, not 1.75. The boss waves of Cragback, Kettlehump, Boomtum, Highstep, Squallwing, Grabblepaws and Old Midnight are much bigger in every Advanced run, and those of the bosses of regions 1 to 8 smaller (1.7). Potlid camp's first wave shows 2 Shellbacks, not 4.
4. The Roguelite run card, with the Advanced offer open. Before: "Advanced run: towers up to tier 6, the new towers and creatures, and bigger waves. Open for 42 more minutes." Now: "Advanced run: towers up to tier 6, the new towers and creatures, and harder waves. Open for 42 more minutes." My call, made in RULES 14.10 and PROGRESSION 3.5 and 5.6, and taken by the DM, who fixes the code and its test (2.4).
5. The Swift Doves card, in an Advanced run's draft from tier 9 (1.8). Before: "Dovecotes deal 8 more damage per hit." Now: "Dovecotes deal 5 more damage per hit." A Dovecote's panel shows 5 more damage with it, not 8.

No other card line, hint, name or info card changes in my part. The level designer's part changes some third stars, hints and Twists (EXPANSION2 8.4 and 10).

## 6. Open questions

The DM answered the first round on 2026-12-04: no percent by tier, each older boss's percent halfway to 100 instead (1.7); Swift Doves at +5 (1.8); Potlid camp's Shellbacks (1.6); the late bosses fitted (1.5); "harder waves" taken, with the pins it and this step broke fixed by the DM; 13-4 and 13-5 with the level designer (2.2); 12-5's third star with the level designer. Tier 6's flag on Normal is gone: it now wins 27.1% (1.7). On Relaxed, now read with 30 seeds, tier 6 is a flag instead (question 3). What is left:

1. **Tiers 11 and 12 stay under the bar** (1.7): 17.5% and 14.8% (bar 25% to 45%). The report's 2 (b) cannot be set in data, since no file gives a card its own weight. With the four tower cards of regions 11 and 12 out of the pool, the most a weight could do, the tiers reach 24.2% and 22.5%, flags. The rest of the gap is in the middle waves: at tiers 11 and 12 the band 4 packs lose 30% of the runs that reach them (254 of 847), band 3 17% and band 5 19%, against the fair pack bar of 10%, and no pass has sized the packs of regions 14 to 16. I recommend a pack pass for the Advanced run first (2.5), since it needs no contract change and those packs miss their own bar. If the tiers are still under after it, a card weight:
   - The contract change it needs: an optional `advanced.card_pct` in run.json, a card id to a percent from 1 to 100 that scales how likely that card is when an Advanced run draws a card of its kind. Normal runs and the daily never read it, as with `boss_pct`. My first values would be 25 for `tower_woodpecker_post`, `tower_nettle_hut`, `tower_wishing_well` and `tower_cuckoo_clock`, to be measured at every tier. A percent of 0 would take the towers out of Advanced runs, against Bart's rule that new towers join the roguelite.
2. **Glimmertoad is too soft at 123** (1.7). The runs that meet it win 79% over tiers 5 to 12 (90% at tier 5), against the boss pack bar of 45% to 70%. At 145 they won 62.5%, in the band. I followed the DM's call for every older boss. I recommend Glimmertoad back at 145: one number in run.json. It would also clear most of tier 5's boss flag (3): without Glimmertoad, tier 5's runs that start wave 18 win 65.1% (138 of 212).
3. **The flags of tiers 5 and 6** (1.7). Tier 5's 16 strategies are in the band (41.5%), so it needs no entry above 175. But its runs that start wave 18 win 71.1%, 1.1 points over the boss pack bar, and its tall strategies win 23 points less than its wide ones (16 at tier 6; from tier 7 tall wins more, by 12, 13 and 13 points at tiers 7 to 9). The report raised the tall and wide flag as built too. Tier 6 on Relaxed wins 68.1%, 1.9 points under its bar of 70% (70.0% with the first part's 10 seeds; 73.8% on those 10 seeds now). Are these flags all right?
4. **The Dovecote and "New towers in use"** (EXPANSION2 12.2): each new tower should show up in a bot three-star win in its region and in the region after. It shows up in region 13's (3.2), but no level of region 14 offers it, so the second half cannot pass. A Dovecote on a region 14 level is the level designer's call (EXPANSION2 8.2), or the DM accepts the flag. The DM's brief noted that no level of regions 14 to 16 offers it.

## 7. Suggestions beyond the task

- **No dry stop in lone searches.** Two of this step's three tower findings came from searches that went past the report's dry stop (3.1). RULES 12.6's official check is two searches of at least 6,000 builds; a 600-build search with no stop and two seeds is the least that caught these.
- **Rumblefoot from tier 7.** The runs that meet it win 61% at tiers 5 and 6 and 23% at tiers 7 to 12 (1.7). Its strength is in its packs (300 and 250), one number for every tier, so it has the older bosses' trade: lower packs help tiers 7 to 12 and soften tiers 5 and 6, where it is in the band. A pack pass could try a little lower and read both.
- **The fair packs at tiers 6 to 12**: most packs of bands 3 to 5 lose more than 10% of the runs that reach them there, the worst at tiers 11 and 12 (6, question 1). A pack pass for the Advanced run, by the analyst, would find the worst of them.
- **Relaxed run length**: won Relaxed runs at tiers 7 to 12 average 11.9 to 12.1 minutes, at the 12 minute bar's edge, since the waves are a normal run's size (1.7). Watch it in the next pass.
