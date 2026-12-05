# Forkline progression: tiers 4 to 6, the level score, the Advanced run and the scoreboards

Draft for Bart, 2026-12-02. Game designer. It covers four things Bart asked for on 2026-12-02:

- Towers climb from 3 tiers to 6 in the eight new regions (9 to 16). Regions 1 to 8 keep tier 3 as the top.
- A second roguelite run started within an hour of the last one can be an Advanced run, with tiers 4 to 6 and the new towers.
- Every campaign level gets a score made of lives and gold at the win, so a player can see if they did better or worse.
- Four scoreboards, kept on the phone only: campaign, roguelite, daily and custom maps.

Where Bart's words left a choice open, the choice made here is marked **Provisional** and listed again in section 8 with the recommendation. Every number is a starting target until each region's balance pass, as in RULES.md. docs/design/EXPANSION2.md (regions 9 to 16, written in parallel) builds its towers on sections 1 and 4. docs/design/CUSTOM_MAPS.md uses the score of section 2.

Folded into RULES.md, 2026-12-03 (task G11). The DM accepted this file for the build, provisional until Bart sees it, and docs/design/RULES.md now holds its rules: sections 5.16, 9.8, 10.7 and 14.10, and lines in 2, 4.6, 5.2, 10.3, 11, 12.6 and 16. Everyone builds from RULES.md. Where the two differ, RULES.md wins. This file keeps the tier tables of 1.10, the framework of 4, the strings and the reasons. Changed here in G11: tier 6 first comes on 9-6, not 9-5 (1.2, 1.9, 5.6, question 1; the DM's call); the two growth exceptions of EXPANSION2 6.18 are accepted (1.4, 1.5); repairs follow the gold paid in, as EXPANSION2 5.5 settled (1.7, 4.2); the tier marks are pennants (1.1, S1); custom maps are always Normal, open at 12 stars and have no test play (5.1, 5.5); every Advanced run has tower damage, as contract block A13c settled (3.3, 3.4); and section 7 is answered by contract block A13.

## Contents

1. Tiers 4 to 6
2. The level score
3. The Advanced run
4. Tiers 4 to 6 for the new towers: the framework for EXPANSION2.md
5. Scoreboards
6. Targets for the balance bots
7. What the contract needs
8. Open questions

## 1. Tiers 4 to 6

### 1.1 Where they exist

- In every level of regions 9 to 16, up to the level's top tier (1.2), and in the Advanced run (3).
- Regions 1 to 8, normal runs and the daily keep tier 3 as the top, exactly as today. Nothing there changes.
- A tower climbs on the path it picked at tier 3. Tiers 4, 5 and 6 are three more upgrades on that path. There is no second choice. Selling stays the only way to pick again (RULES 4.6).
- Every tower has them: the ten towers of regions 1 to 8 (1.10) and the new towers of regions 9 to 16 (EXPANSION2.md, built to section 4).
- No new names. A tier 5 Quickshot is still a Quickshot. The art director marks tiers 4 to 6 by shape: one, two or three red pennants under the tower's steps (docs/art/EXPANSION2_LOOK.md 1).

### 1.2 The top tier of each level

- Each level has a top tier from 3 to 6. A level file that does not set one has 3, so regions 1 to 8 need no change.
- Region 9 opens one tier at a time, so each new tier comes alone first, like each new creature (the DM's call, 2026-12-03, provisional for Bart):

| Levels | Top tier |
|---|---|
| 1-1 to 8-6 | 3 |
| 9-1, 9-2 | 4 |
| 9-3 to 9-5 | 5 |
| 9-6 to 16-6 | 6 |

- Tier 6 comes on 9-6, the boss level of region 9, one level later than this file first had it, so 9-5 teaches only the Tinker's Shed (EXPANSION2 8.2). Tier 6 is a bigger number, not a new rule. The Advanced run opens once 9-6 is cleared (3.1), when the player has met all six tiers, so it needs no teaching of its own.
- A first-sight hint marks each step. Suggested lines, for EXPANSION2.md to merge with its own hints (one hint per level, RULES 9.6):
  - 9-1: "Tier 3 towers can now go on to tier 4."
  - 9-3: "Towers can now reach tier 5."
  - 9-6: "Towers can now reach tier 6, the top." EXPANSION2 8.4 adds the boss's line after it.
- A Twist or a third star can set a lower cap inside a level (1.8). That is separate from the top tier.

### 1.3 Prices

- Tier 4 costs 1.25 times the path's tier 3 price. Tier 5 costs 1.5 times. Tier 6 costs 2 times. Each is rounded to the nearest 10, and a 5 rounds up.
- Both paths of one tower cost the same at each tier, as they do at tier 3.
- So a tier 6 tower costs about 3.3 times a tier 3 tower in all.

| Tower | Tier 3 price | Tier 4 | Tier 5 | Tier 6 | Total at tier 3 | Total at tier 6 |
|---|---|---|---|---|---|---|
| Sling Post | 200 | 250 | 300 | 400 | 410 | 1360 |
| Pumpkin Catapult | 230 | 290 | 350 | 460 | 480 | 1580 |
| Lullaby Bell | 170 | 210 | 260 | 340 | 350 | 1160 |
| Longbow Loft | 280 | 350 | 420 | 560 | 590 | 1920 |
| Firework Tower | 210 | 260 | 320 | 420 | 440 | 1440 |
| Bakery | 240 | 300 | 360 | 480 | 510 | 1650 |
| Bramble Cottage | 230 | 290 | 350 | 460 | 480 | 1580 |
| Scarecrow | 190 | 240 | 290 | 380 | 390 | 1300 |
| Snow Fort | 260 | 330 | 390 | 520 | 550 | 1790 |
| Moth Lantern | 200 | 250 | 300 | 400 | 420 | 1370 |

### 1.4 How much stronger

- Attacking paths: the path's main number grows to about 1.45, 1.9 and 2.5 times its tier 3 value at tiers 4, 5 and 6.
- Support paths (Bells, Scarecrows, Bakeries, and the lure of a Moth Lantern): the effect grows to about 1.25, 1.5 and 1.75 times. A support multiplies the towers around it, and those grow too, so its own growth stays smaller.
- The main number is the one the path's card line names: rate for the Quickshot, damage for the Stone Sling, the slow for a Bell, and so on. The tables in 1.10 give it for every path.
- Two paths of EXPANSION2.md grow differently, accepted by the DM on 2026-12-03: the Wishing Well's extra gold grows slower than a support's, because gold compounds, and the Tall Vane's reach grows 1.5 tiles, because reach is its whole job (EXPANSION2 6.18).
- Five more, from the region 9 balance pass (E9.3, docs/design/TUNING_R9.md). The four paths of the Sling Post and the Firefly Jar grow to about 1.15, 1.5 and 2.0 times their tier 3 power, at the usual prices. Both towers hit walkers and flyers, and at the usual growth seven to nine of either one, with no other attacking tower, earned three stars on five of region 9's six levels (RULES 12.6, No super tower). The Master Tinker mends one tower at a time, so its mends grow like an attacker's main number (1.5, 1.9 and 2.3 times); the Patch Crew stays a support (EXPANSION2 6.18).
- So damage for each 100 gold falls to about 0.9, 0.8 and 0.75 of tier 3's. Prices and main numbers move by the same factors on every path, so the tier 3 standings of RULES 5.10 carry over: each path stays the right answer where it was, and none becomes best everywhere (1.11).
- Why the value falls: a tier 6 tower puts a lot of power on one spot. While spots are free, building wide is the better buy. When spots run out, or one spot sees most of the road, going tall wins. Both are real choices, and that is the point.
- Tier 6 is strong, but it does not make regions 9 to 16 easy. Their waves are built and tuned with tiers 4 to 6 in play, and the bots check them that way (6.1).

### 1.5 What grows

1. The path's own job. Grow its main number first.
2. Keep the weakness. A tower that cannot hit flyers still cannot at tier 6. Armor still blunts a tower that does not ignore it. Bells and Scarecrows still deal no damage.
3. Reach grows little: at most 0.5 tiles from tier 3 to tier 6, in one step, usually at tier 5. Maps are only 7 columns wide. The Tall Vane is the one exception (1.4).
4. A tier 6 capstone is allowed only when it sharpens the job. It uses a stat that already exists (targets, splash, slow on hit, a wider line or ring) and never removes a weakness. It shows in the upgrade as one more changed number, so it needs no new text. None of the ten towers needs one: in the rough model (1.11), a second Quickshot target and a wider Prize Pumpkin splash both took columns from the Triple Bow, so both were left out.
5. Small steps are fine. A tier may change one number only.

### 1.6 Limits

| Number | Limit |
|---|---|
| Reload | A multiple of 0.05 s, never below 0.15 s. Only the Quickshot goes below 0.2 s. |
| Rate boosts | At most 70% from a Bakery (Grand Oven tier 6). So the biggest boost takes 0.085 s off a reload timer in one tick, below the shortest reload, and RULES 5.2's "a tower fires at most once a tick" still holds. |
| Targets per shot | At most 3 in data. Cards can still add more, as Volley does today. |
| Slow | At most 75% in data (Hush Bell tier 6). Deep Lullaby adds 10, which stays inside the 90% ceiling. |
| Fright | At most 70% (Tall Scarecrow tier 6). |
| Pulse, line and lure | As today: one target, no splash; a lure only on a tower that hits flyers only. |

RULES 2 and 5.2 now say this (G11): every time is a multiple of 0.05 s, the shortest reload is 0.15 s, and the biggest boost takes 0.085 s off in one tick. The data check already accepts multiples of 0.05 s.

### 1.7 Selling, repairs and tower damage

- Selling is unchanged (RULES 4.6). Each purchase is remembered, so a tier 6 tower refunds the full price of every purchase made in the current build phase and 70% of every other one, rounded down.
- In regions 9 to 16 towers can be damaged, need gold to repair, and sell for less while damaged (RULES 8.9, EXPANSION2 5). Repairs cost in proportion to the gold paid into the tower, as EXPANSION2 5.5 settled, so a tier 6 tower costs more to repair. That is the fair price of putting much gold on one spot, and no tier price is lowered for it. The bots still check tall against wide (6.1).
- A damaged tower sells for its usual refund less its repair price (RULES 8.9). The score counts that value (2.2).

### 1.8 Third stars and Twists with six tiers

- The tier cap third star keeps its sentences. A cap of 1 reads "Upgrade no towers." A cap of 2 to 5 reads "No tower above tier N.", for example "No tower above tier 4."
- A third star's cap must be below the level's top tier, or every win would meet it.
- The warning "Loses the third star." works as today on an upgrade above the cap (RULES 10.6).
- A Twist that caps tiers keeps the same form: "No tower can go above tier 4." The existing Tier 2 Cap Twists stay as they are.

### 1.9 What the player sees

All strings below already exist, now with higher numbers. No new screen.

- Tower panel heading: "Tier 5: Quickshot", the same form as "Tier 3: Quickshot" today.
- Next upgrade: "Upgrade to tier 4", then the before and after numbers with the arrow (RULES 9.5), then the button "Upgrade for 250".
- At the level's top tier of 6, or of 3 in regions 1 to 8: "Fully upgraded."
- At a top tier of 4 or 5 (9-1 to 9-5): "At the tier cap. This level stops towers at tier 4." (the existing sentence with the level's number).
- At a Twist's cap: the same sentence, as today.
- The tier 3 path choice is unchanged: "Pick a path for tier 3. The choice is permanent."

### 1.10 The numbers for the ten towers

Main number: the path's job, against its tier 3 value. Damage per second is per target hit, before armor, with no boosts. Range, splash and line width are in tiles. "Low for" is how long a lured flyer stays low.

**Sling Post** (both paths hit walkers and flyers)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Rate per s | Range | Other | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Quickshot | 200 | 410 | 8 | 0.2 | 5.0 | 3.0 | | 40 damage per s (1.0) |
| 4 | Quickshot | 250 | 660 | 9 | 0.2 | 5.0 | 3.0 | | 45 (1.13) |
| 5 | Quickshot | 300 | 960 | 9 | 0.15 | 6.7 | 3.5 | | 60 (1.5) |
| 6 | Quickshot | 400 | 1360 | 12 | 0.15 | 6.7 | 3.5 | | 80 (2.0) |
| 3 | Stone Sling | 200 | 410 | 20 | 0.5 | 2.0 | 3.0 | | 40 (1.0), 32 through armor 4 |
| 4 | Stone Sling | 250 | 660 | 22 | 0.5 | 2.0 | 3.0 | | 44 (1.1), 36 through armor 4 (1.13) |
| 5 | Stone Sling | 300 | 960 | 29 | 0.5 | 2.0 | 3.5 | | 58 (1.45), 50 through armor 4 (1.56) |
| 6 | Stone Sling | 400 | 1360 | 40 | 0.5 | 2.0 | 3.5 | | 80 (2.0), 72 through armor 4 (2.25) |

- Both paths grow slower than other attackers: about 1.15, 1.5 and 2.0 times tier 3's power, not 1.45, 1.9 and 2.5 (1.4). Set in the region 9 balance pass (E9.3, docs/design/TUNING_R9.md). The Sling Post hits walkers and flyers, and at the first numbers (Quickshot 9, 11, 15 with a reload of 0.15 s from tier 4; Stone Sling 28, 36, 50) seven to nine Sling Posts, with no other attacking tower, earned three stars on four of region 9's six levels.
- The Quickshot stays the quick, light shooter. Its reload drops to 0.15 s at tier 5, and armor still blunts it: 12 damage loses 4 to a Shellback, a third.
- The Stone Sling gets no armor piercing. A Stone Sling that ignored armor and hit flyers would be the best answer to nearly everything. Its damage grows faster than armor, which is its job.

**Pumpkin Catapult** (walkers only)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Rate per s | Range | Other | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Prize Pumpkin | 230 | 480 | 50 | 2.5 | 0.4 | 3.5 | splash 1.5 | 20 per s on each walker hit (1.0) |
| 4 | Prize Pumpkin | 290 | 770 | 72 | 2.5 | 0.4 | 3.5 | splash 1.5 | 28.8 (1.44) |
| 5 | Prize Pumpkin | 350 | 1120 | 95 | 2.5 | 0.4 | 4.0 | splash 1.5 | 38 (1.9) |
| 6 | Prize Pumpkin | 460 | 1580 | 125 | 2.5 | 0.4 | 4.0 | splash 1.5 | 50 (2.5) |
| 3 | Jam Pot | 230 | 480 | 24 | 1.5 | 0.7 | 3.0 | splash 1.25, slow 40% for 3.0 s | slow 40% (1.0) |
| 4 | Jam Pot | 290 | 770 | 34 | 1.5 | 0.7 | 3.0 | splash 1.25, slow 45% for 3.0 s | slow 45% |
| 5 | Jam Pot | 350 | 1120 | 44 | 1.5 | 0.7 | 3.0 | splash 1.5, slow 50% for 3.0 s | slow 50% |
| 6 | Jam Pot | 460 | 1580 | 60 | 1.5 | 0.7 | 3.5 | splash 1.5, slow 55% for 3.0 s | slow 55%: walkers take 1.33 times as long to cross as at tier 3 |

- The Prize Pumpkin's splash stays 1.5. Wider, it would take the Triple Bow's place against Menders and Skitters (1.11).
- The Jam Pot's damage grows like an attacking path (2.5 at tier 6). Its splash is part of its job, since it sets how many walkers the jam slows. Its slow stays below the Hush Bell's at every tier, so the Bell keeps the strongest slow.

**Lullaby Bell** (no damage)

| Tier | Path | Price | Total spent | Slow | Range | Affects | Main number |
|---|---|---|---|---|---|---|---|
| 3 | Hush Bell | 170 | 350 | 60% | 2.5 | walkers | walkers take 2.5 times as long to cross the ring (1.0) |
| 4 | Hush Bell | 210 | 560 | 65% | 2.5 | walkers | 2.86 (1.14) |
| 5 | Hush Bell | 260 | 820 | 70% | 3.0 | walkers | 3.33 (1.33), wider ring |
| 6 | Hush Bell | 340 | 1160 | 75% | 3.0 | walkers | 4.0 (1.6) |
| 3 | Night Bell | 170 | 350 | 45% | 3.0 | walkers and flyers | 1.82 (1.0) |
| 4 | Night Bell | 210 | 560 | 50% | 3.0 | walkers and flyers | 2.0 (1.1) |
| 5 | Night Bell | 260 | 820 | 55% | 3.5 | walkers and flyers | 2.22 (1.22), wider ring |
| 6 | Night Bell | 340 | 1160 | 60% | 3.5 | walkers and flyers | 2.5 (1.38) |

- Slow growth is counted as time in the ring, which is what it buys. With the wider ring the Bells land near 1.75 at tier 6.

**Longbow Loft** (walkers only, ignores armor)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Rate per s | Range | Other | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Giant Bow | 280 | 590 | 180 | 3.0 | 0.3 | 5.0 | | 60 per s (1.0) |
| 4 | Giant Bow | 350 | 940 | 260 | 3.0 | 0.3 | 5.0 | | 86.7 (1.44) |
| 5 | Giant Bow | 420 | 1360 | 340 | 3.0 | 0.3 | 5.5 | | 113 (1.89) |
| 6 | Giant Bow | 560 | 1920 | 450 | 3.0 | 0.3 | 5.5 | | 150 (2.5) |
| 3 | Triple Bow | 280 | 590 | 70 | 2.5 | 0.4 | 4.5 | 3 targets | 28 per s on each of 3 (1.0) |
| 4 | Triple Bow | 350 | 940 | 100 | 2.5 | 0.4 | 4.5 | 3 targets | 40 (1.43) |
| 5 | Triple Bow | 420 | 1360 | 130 | 2.5 | 0.4 | 5.0 | 3 targets | 52 (1.86) |
| 6 | Triple Bow | 560 | 1920 | 175 | 2.5 | 0.4 | 5.0 | 3 targets | 70 (2.5) |

**Firework Tower** (flyers only)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Rate per s | Range | Other | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Star Bloom | 210 | 440 | 30 | 1.0 | 1.0 | 3.5 | splash 1.25 | 30 per s on each flyer hit (1.0) |
| 4 | Star Bloom | 260 | 700 | 44 | 1.0 | 1.0 | 3.5 | splash 1.25 | 44 (1.47) |
| 5 | Star Bloom | 320 | 1020 | 57 | 1.0 | 1.0 | 4.0 | splash 1.25 | 57 (1.9) |
| 6 | Star Bloom | 420 | 1440 | 75 | 1.0 | 1.0 | 4.0 | splash 1.5 | 75 (2.5), wider bursts |
| 3 | Skyrocket | 210 | 440 | 90 | 1.5 | 0.7 | 4.0 | ignores armor | 60 per s (1.0) |
| 4 | Skyrocket | 260 | 700 | 130 | 1.5 | 0.7 | 4.0 | ignores armor | 86.7 (1.44) |
| 5 | Skyrocket | 320 | 1020 | 170 | 1.5 | 0.7 | 4.5 | ignores armor | 113 (1.89) |
| 6 | Skyrocket | 420 | 1440 | 225 | 1.5 | 0.7 | 4.5 | ignores armor | 150 (2.5) |

**Bakery** (reach 1.5 at every tier, 2.5 with Warm Ovens)

| Tier | Path | Price | Total spent | Rate boost | Damage bonus | Main number |
|---|---|---|---|---|---|---|
| 3 | Grand Oven | 240 | 510 | 40% | 0 | boost 40 (1.0) |
| 4 | Grand Oven | 300 | 810 | 50% | 0 | 1.25 |
| 5 | Grand Oven | 360 | 1170 | 60% | 0 | 1.5 |
| 6 | Grand Oven | 480 | 1650 | 70% | 0 | 1.75 |
| 3 | Spice Kitchen | 240 | 510 | 25% | +2 | boost 25 and +2 (1.0) |
| 4 | Spice Kitchen | 300 | 810 | 30% | +2 | boost 1.2 |
| 5 | Spice Kitchen | 360 | 1170 | 35% | +3 | boost 1.4, bonus 1.5 |
| 6 | Spice Kitchen | 480 | 1650 | 40% | +4 | boost 1.6, bonus 2.0 |

- The reach stays 1.5 tiles: a Bakery's job is its eight neighbors. A wider reach would let one Bakery feed a whole map.
- The Spice Kitchen stays the better partner for quick, light hitters (Quickshot, Moth Lanterns, Bramble rings), the Grand Oven for everything else.

**Bramble Cottage** (walkers only, hits every walker in its ring once a second)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Ring | Other | Main number |
|---|---|---|---|---|---|---|---|---|
| 3 | Wild Bramble | 230 | 480 | 20 | 1.0 | 3.0 | | 20 per s on every walker in the ring (1.0) |
| 4 | Wild Bramble | 290 | 770 | 28 | 1.0 | 3.0 | | 28 (1.4) |
| 5 | Wild Bramble | 350 | 1120 | 36 | 1.0 | 3.0 | | 36 (1.8) |
| 6 | Wild Bramble | 460 | 1580 | 44 | 1.0 | 3.5 | | 44 (2.2), wider ring: about 2.5 with the extra road it covers |
| 3 | Holly Crown | 230 | 480 | 24 | 1.0 | 2.5 | ignores armor | 24 (1.0) |
| 4 | Holly Crown | 290 | 770 | 35 | 1.0 | 2.5 | ignores armor | 35 (1.46) |
| 5 | Holly Crown | 350 | 1120 | 46 | 1.0 | 3.0 | ignores armor | 46 (1.92) |
| 6 | Holly Crown | 460 | 1580 | 60 | 1.0 | 3.0 | ignores armor | 60 (2.5) |

**Scarecrow** (no damage)

| Tier | Path | Price | Total spent | Fright | Range | Affects | Main number |
|---|---|---|---|---|---|---|---|
| 3 | Tall Scarecrow | 190 | 390 | 40% | 2.5 | walkers | fright 40 (1.0) |
| 4 | Tall Scarecrow | 240 | 630 | 50% | 2.5 | walkers | 1.25 |
| 5 | Tall Scarecrow | 290 | 920 | 60% | 3.0 | walkers | 1.5 |
| 6 | Tall Scarecrow | 380 | 1300 | 70% | 3.0 | walkers | 1.75 |
| 3 | Crow Keeper | 190 | 390 | 25% | 3.0 | walkers and flyers | fright 25 (1.0) |
| 4 | Crow Keeper | 240 | 630 | 30% | 3.0 | walkers and flyers | 1.2 |
| 5 | Crow Keeper | 290 | 920 | 35% | 3.5 | walkers and flyers | 1.4 |
| 6 | Crow Keeper | 380 | 1300 | 40% | 3.5 | walkers and flyers | 1.6 |

**Snow Fort** (walkers and low flyers, every one in the line)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Rate per s | Range | Line width | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Big Snowball | 260 | 550 | 64 | 3.5 | 0.3 | 4.0 | 1.0 | 18.3 per s on each walker hit (1.0) |
| 4 | Big Snowball | 330 | 880 | 92 | 3.5 | 0.3 | 4.0 | 1.0 | 26.3 (1.44) |
| 5 | Big Snowball | 390 | 1270 | 120 | 3.5 | 0.3 | 4.5 | 1.0 | 34.3 (1.88) |
| 6 | Big Snowball | 520 | 1790 | 160 | 3.5 | 0.3 | 4.5 | 1.0 | 45.7 (2.5) |
| 3 | Flurry | 260 | 550 | 24 | 1.5 | 0.7 | 3.5 | 0.8 | 16 (1.0) |
| 4 | Flurry | 330 | 880 | 35 | 1.5 | 0.7 | 3.5 | 0.8 | 23.3 (1.46) |
| 5 | Flurry | 390 | 1270 | 45 | 1.5 | 0.7 | 4.0 | 0.8 | 30 (1.88) |
| 6 | Flurry | 520 | 1790 | 60 | 1.5 | 0.7 | 4.0 | 0.8 | 40 (2.5) |

- The line is as long as the range (RULES 5.14), so the tier 5 range also lengthens the line.

**Moth Lantern** (flyers only)

| Tier | Path | Price | Total spent | Damage | Reload (s) | Range | Targets | Low for (s) | Main number |
|---|---|---|---|---|---|---|---|---|---|
| 3 | Beacon Lantern | 200 | 420 | 8 | 1.0 | 4.5 | 1 | 4.0 | low for 4.0 s (1.0) |
| 4 | Beacon Lantern | 250 | 670 | 10 | 1.0 | 4.5 | 1 | 5.0 | 1.25 |
| 5 | Beacon Lantern | 300 | 970 | 12 | 1.0 | 5.0 | 1 | 6.0 | 1.5 |
| 6 | Beacon Lantern | 400 | 1370 | 14 | 1.0 | 5.0 | 1 | 7.0 | 1.75 |
| 3 | Lantern Garland | 200 | 420 | 6 | 1.0 | 3.5 | 3 | 3.0 | 3 flyers lured per s, 3.0 s each (1.0) |
| 4 | Lantern Garland | 250 | 670 | 7 | 0.9 | 3.5 | 3 | 3.5 | 3.3 per s, 3.5 s |
| 5 | Lantern Garland | 300 | 970 | 8 | 0.8 | 4.0 | 3 | 3.5 | 3.75 per s, 3.5 s |
| 6 | Lantern Garland | 400 | 1370 | 9 | 0.7 | 4.0 | 3 | 4.0 | 4.3 per s, 4.0 s (about 1.75 together) |

### 1.11 The rough model at tier 6

The same rough model as RULES 5.10: useful damage per second for every 100 gold, against a steady stream of one creature type, wasted damage on kills counted, no support towers. Each value is the average over strengths 300, 350, 400, 450 and 500, the likely range of regions 9 to 16, because at one strength a single kill breakpoint can swing a cell. Boss columns use one huge target with armor 0, 4 and 10, and a flying one with armor 3. The best value in each column has a star. The balance bots on real maps have the final word.

Tier 3, for comparison:

| Path | Scamp | Pip | Skitter | Flitter | Shellback | Bubbler | Mender | Gatecrasher | Dusk Moth | Boss, armor 0 | Boss, armor 4 | Boss, armor 10 | Flying boss, armor 3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Quickshot | 9.7 | 9.3 | 9.5 | 9.5 | 4.9 | 8.7* | 8.5 | 7.3 | 3.7 | 9.8 | 4.9 | 1.2 | 6.1 |
| Stone Sling | 9.8 | 8.5 | 9.1 | 9.1 | 7.6 | 7.5 | 9.0 | 8.7 | 7.3 | 9.8 | 7.8 | 4.9 | 8.3 |
| Prize Pumpkin | 11.1 | 28.9* | 3.6 | 0 | 11.2 | 0 | 11.3 | 3.9 | 0 | 4.2 | 3.8 | 3.3 | 0 |
| Jam Pot | 9.6 | 20.5 | 3.1 | 0 | 8.2 | 4.6 | 9.1 | 3.0 | 0 | 3.3 | 2.8 | 1.9 | 0 |
| Giant Bow | 7.9 | 4.8 | 6.8 | 0 | 8.6 | 0 | 7.9 | 9.0 | 0 | 10.2* | 10.2* | 10.2* | 0 |
| Triple Bow | 12.6* | 9.8 | 11.2* | 0 | 13.1* | 0 | 13.6* | 13.6* | 0 | 4.7 | 4.7 | 4.7 | 0 |
| Star Bloom | 0 | 0 | 0 | 32.6* | 0 | 0 | 0 | 0 | 5.6 | 0 | 0 | 0 | 6.1 |
| Skyrocket | 0 | 0 | 0 | 10.5 | 0 | 0 | 0 | 0 | 13.0* | 0 | 0 | 0 | 13.6* |

Tier 6:

| Path | Scamp | Pip | Skitter | Flitter | Shellback | Bubbler | Mender | Gatecrasher | Dusk Moth | Boss, armor 0 | Boss, armor 4 | Boss, armor 10 | Flying boss, armor 3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Quickshot | 7.1 | 6.9 | 7.4 | 7.4 | 5.3 | 6.7* | 6.8 | 6.3 | 4.9 | 7.4 | 5.4 | 2.5 | 5.9 |
| Stone Sling | 6.5 | 5.7 | 6.3 | 6.3 | 6.6 | 5.6 | 6.7 | 6.9 | 6.4 | 7.4 | 6.8 | 5.9 | 6.9 |
| Prize Pumpkin | 7.0 | 19.2* | 2.3 | 0 | 8.0 | 0 | 8.2 | 2.9 | 0 | 3.2 | 3.1 | 2.9 | 0 |
| Jam Pot | 6.8 | 16.0 | 2.1 | 0 | 6.5 | 3.3 | 6.8 | 2.3 | 0 | 2.5 | 2.4 | 2.1 | 0 |
| Giant Bow | 2.8 | 1.5 | 2.1 | 0 | 6.2 | 0 | 4.9 | 5.6 | 0 | 7.8* | 7.8* | 7.8* | 0 |
| Triple Bow | 7.6* | 5.3 | 7.5* | 0 | 8.7* | 0 | 8.8* | 9.6* | 0 | 3.6 | 3.6 | 3.6 | 0 |
| Star Bloom | 0 | 0 | 0 | 29.2* | 0 | 0 | 0 | 0 | 4.6 | 0 | 0 | 0 | 5.0 |
| Skyrocket | 0 | 0 | 0 | 5.6 | 0 | 0 | 0 | 0 | 8.6* | 0 | 0 | 0 | 10.4* |

What it shows:

- Every column has the same winner at tier 6 as at tier 3. Six paths share the 13 columns: the Triple Bow 5, the Giant Bow 3, the Skyrocket 2, and the Prize Pumpkin, Quickshot and Star Bloom 1 each. No path is best everywhere.
- Per 100 gold, the middle path and column gives 0.90 of its tier 3 value at tier 4, 0.79 at tier 5 and 0.76 at tier 6, as planned (1.4).
- The only cells above 1.0 are towers that do not ignore armor, against armor: the Quickshot against a boss with armor 10 gives 2.0 times its tier 3 value, the Stone Sling 1.2. Bigger hits lose a smaller share to armor. Both still trail the column's winner. EXPANSION2.md should set the armor of new creatures with tier 4 to 6 hits in mind (4.2).
- The Giant Bow and the Triple Bow fall furthest on small creatures (0.31 to 0.6), because their big arrows waste more on each kill. Their jobs are bosses and strong walkers, where they keep 0.77.
- The Stone Sling and the Jam Pot win no column, as at tier 3: the Stone Sling is the all-rounder that hits armor and flyers, the Jam Pot a slow that also hurts.

The tables above use the Sling Post's first tier 4 to 6 numbers. The region 9 balance pass slowed them (1.4, 1.10). At the new numbers the two tier 6 rows read as below; the Bubbler cells are scaled from the table above, the rest computed the same way.

| Path | Scamp | Pip | Skitter | Flitter | Shellback | Bubbler | Mender | Gatecrasher | Dusk Moth | Boss, armor 0 | Boss, armor 4 | Boss, armor 10 | Flying boss, armor 3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Quickshot | 5.8 | 5.6 | 5.7 | 5.7 | 3.9 | about 5.5* | 5.3 | 4.9 | 3.4 | 5.9 | 3.9 | 1.0 | 4.4 |
| Stone Sling | 5.6 | 4.8 | 5.2 | 5.2 | 5.1 | about 4.8 | 5.3 | 5.5 | 5.0 | 5.9 | 5.3 | 4.4 | 5.4 |

- Every column keeps its winner, and the Quickshot still wins the Bubbler column. Neither row has a cell above 1.0 times its tier 3 value any more: against a boss with armor 10 the Quickshot gives 0.8 times, the Stone Sling 0.9.

## 2. The level score

### 2.1 Where there is a score

- Every win of a campaign level or a Twist, on Normal or Relaxed. Custom maps use the same rule (5.5).
- Not runs and not the daily. They already rank results by win, lives and waves (5.3, 5.4), and a second number would only say the same thing.
- A loss has no score. Restart and Abandon record nothing, as today.

### 2.2 The rule

Score = lives left × life value + gold + tower value.

| Part | What it is |
|---|---|
| Lives left | Lives at the win. |
| Life value | The level's Normal starting gold (RULES 12.3) divided by 5, rounded down. The same on Relaxed and in the level's Twist. 1-1 starts with 200 gold, so each life is worth 40. 8-6 starts with 1000, so each life is worth 200. |
| Gold | The gold held at the win, the last wave's clear bonus included. |
| Tower value | What the Sell button would pay for every tower on the map at the win (RULES 4.6). No build phase is open at the win, so that is 70% of everything paid for them, rounded down per tower. A damaged tower counts at its damaged sell value (RULES 8.9). |
| Relaxed | The whole score is halved, rounded down. Bart kept this rule on 2026-12-03: a clean Relaxed win may outscore a Normal win that kept few lives. |

All of it is whole numbers, so the same game always gives the same score.

Why it is built this way:

- Lives are what the player protects, so they count first.
- Towers count at their sell value, so selling everything in the last seconds changes nothing. Nobody has to learn a trick to score well.
- Gold left over counts in full, a tower at 70% of its price. So every 100 gold spent on towers costs 30 points, and every life lost costs its life value. On 3-6 a life is worth 130, about what 430 gold of towers costs in score. Spending to save a life pays. Towers that save nothing cost a little.
- Early calls add their bonus gold. A creature that gets through pays no bounty. In regions 9 to 16, repairs are gold spent that buys no tower, so each repair lowers the score by its full price, and a damaged tower counts at its lower sell value. None of this needs a rule of its own.
- The life value follows the starting gold because gold grows with each region. A fixed value per life would make lives matter less in every region. With starting gold divided by 5, at full lives the lives part is about half the score on every level (2.4).

### 2.3 Worked example: 3-6, Moon Moth

The plain mixed recipe (RULES 12.6) on Normal, with its best gates, wins with 14 lives and 370 gold. Its towers cost 3300 in all. It never sells.

| Part | Value |
|---|---|
| Life value | 650 / 5 = 130 |
| Lives | 14 × 130 = 1820 |
| Gold | 370 |
| Tower value | 70% of 3300 = 2310 |
| Score | 1820 + 370 + 2310 = 4500 |

- Had it sold every tower in the last second, it would hold 2680 gold and no towers. Still 4500.
- With no life lost, the lives part would be 2600, plus the bounties of the creatures that got through: about 5300.
- On Relaxed the same recipe wins with all 40 lives, 509 gold and 3530 spent: (40 × 130 + 509 + 2471) / 2 = 4090. That is below the Normal win with 14 lives.

### 2.4 Lives and gold, early and late

The plain mixed recipe's best Normal win on nine levels, measured on 2026-12-02 with the balance bot as it is (a scratch probe that plays the recipe at every gate placement, then reads lives, gold and spending). "At 20 lives" is the lives part's share if the same game had lost no life.

| Level | Start gold | Life value | Lives | Lives part | Gold | Tower value | Score | Lives share | At 20 lives | Relaxed score |
|---|---|---|---|---|---|---|---|---|---|---|
| 1-1 | 200 | 40 | 16 | 640 | 370 | 623 | 1633 | 39% | 45% | 1337 |
| 1-4 | 300 | 60 | 20 | 1200 | 774 | 791 | 2765 | 43% | 43% | 2057 |
| 2-3 | 400 | 80 | 9 | 720 | 640 | 1701 | 3061 | 24% | 41% | 2616 |
| 3-6 | 650 | 130 | 14 | 1820 | 370 | 2310 | 4500 | 40% | 49% | 4090 |
| 4-6 | 800 | 160 | 10 | 1600 | 468 | 2660 | 4728 | 34% | 51% | 4259 |
| 5-6 | 850 | 170 | 8 | 1360 | 473 | 2534 | 4367 | 31% | 53% | 4292 |
| 6-2 | 800 | 160 | 20 | 3200 | 577 | 2513 | 6290 | 51% | 51% | not measured |
| 8-1 | 850 | 170 | 18 | 3060 | 968 | 3143 | 7171 | 43% | 45% | 5500 |
| 8-6 | 1000 | 200 | 18 | 3600 | 351 | 2821 | 6772 | 53% | 56% | 5785 |

What it shows:

- At 20 lives the lives part is 41% to 56% of the score on every level, from 1-1 to 8-6. Neither part swamps the other, early or late.
- Within one level, lives move the score most: each life is a fixed step. Gold moves with how much the player builds, how often they call early and, later, how much they repair. A player who already keeps every life finds the next points in spending less and calling early. That is a second layer to master, not a second chore.
- The Relaxed score is below the Normal score on every level measured, even where the Normal win lost 12 lives (5-6, close).

### 2.5 Bests

- Each level keeps one best score: the highest of all its wins, Normal or Relaxed.
- Each Twist keeps its own best. A Twist changes the level's rule, so its scores do not compare with the level's.
- A best only goes up. A worse game changes nothing.
- Wins from before this update have no score. The level shows none until it is won again. Nothing saved today can rebuild one.
- If a later tuning changes a level, its best stays as it was earned.
- Saved bests are whole numbers from 0 to 99,999,999. Real scores stay far below: about 7,200 at most in 2.4, and regions 9 to 16 should stay under 100,000. A value outside the range is refused for that level, which then has no best.

### 2.6 What the player sees

On the end panel after a win, under "Lives left: 14":

| Case | Lines |
|---|---|
| Every win | "Score: 4,500" and under it "14 lives at 130 each, plus 2,680 in gold and towers." |
| On Relaxed | "Score: 4,090" and under it "40 lives at 130 each, plus 2,980 in gold and towers, halved on Relaxed." |
| First score on this level or Twist | "New best." |
| Above the best | "New best: 320 more than before." |
| Equal to the best | "Same as your best." |
| Below the best | "320 below your best of 4,820." |

- The level card shows "Best score: 4,500" under the star lines, and nothing before the first scored win. Once the Twist has a score: "Twist best: 3,960".
- The loss panel does not change.
- Numbers of 1,000 and more are written with commas: 4,500 and 12,450. The HUD's short form (RULES 4.5, "100K") is not used for scores.
- The words carry the meaning ("New best", "below your best"), so color is never the only signal. The UI may add an icon or color on top.
- No score shows during play. The HUD and the Pause menu do not change.

## 3. The Advanced run

### 3.1 When it is offered

- It exists once 9-6 is cleared, on Normal or Relaxed. Before that, nothing about it shows.
- It is offered for 60 minutes after the end of the last run that counts.
- A run ends when it is won, lost, abandoned from Pause, or started over (RULES 14.7). Normal and Advanced runs both count.
- **Provisional:** a run counts only if it cleared at least 3 waves. A run abandoned on wave 1 or 2 leaves the stored time as it was. Why: the offer should follow real play, not a tap on Start and then Abandon. Three waves take about 2 minutes. Nothing is lost if someone gets around it, since Advanced brings variety and challenge, not power.
- **Provisional:** a daily run does not count. Bart's words were "a second game of roguelite", and the daily is its own mode with its own record.
- A saved Advanced run resumes at any time, offer or not. The 60 minutes matter only when a new run starts.
- Normal and Advanced runs share the roguelite's one saved game (one per mode, CLAUDE.md). Starting either over a saved run ends the saved one, as today.

### 3.2 The clock

- The phone's own clock, read when a run ends and when the run card opens. No network, ever.
- The game keeps one time: when the last counted run ended, in whole seconds since 1970 (Unix time). It is valid from 0 to 7,258,118,400 (the start of 2200, the same far edge the daily uses). Missing or out of range means no offer.
- The offer is open when now minus that time is from minus 600 to 3600 seconds. The 10 minutes before forgive a clock that steps back a little when the phone syncs its time.
- If the clock moved back further, or jumped ahead, the offer is closed. The next counted run writes the time again, so a wrong clock heals after one run.
- Time zones and summer time change nothing, because the time is counted in seconds since 1970.
- The run card checks once, when it opens. If the card stays open past the hour, the offer stays until the player leaves the card.

### 3.3 What is different

Everything in RULES 14 holds, except:

| | Normal run | Advanced run |
|---|---|---|
| Opens | 12 stars | 9-6 cleared, and a counted run ended within the hour |
| Content | The player's tier, 0 to 4: regions 1 to 8 | Everything of tier 4, plus each region of 9 to 16 whose boss level is cleared (tiers 5 to 12) |
| Top tier | 3 | 6, for every tower |
| Strength | RULES 14.1 and 14.3 | Every wave's strength, boss waves included, times the factor of the run's tier (below): 1.75 at tiers 5 and 6, 1.0 from tier 7. Rounded half up. A boss wave is then multiplied by its boss's percent (below), rounded half up, and never above 1000. **Provisional** |
| Starting gold | 300, Relaxed 450 | 650, Relaxed 980. **Provisional** |
| Lives, gates, waves, drafts | RULES 14 | Same |
| Cards | As today | The same pool, plus the tower cards and base perks of the new towers in its content |
| Tower damage | Never | Whenever its content has a creature that damages towers (3.4). So always: tier 5 brings the Gnawler |

- One factor for the run's tier sets every wave's size: health, bounties, clear bonuses and risk card rewards all follow strength. The new creatures and tower damage are what make the run harder, and the bars of 6.3 set how much. run.json's `advanced.strength_pct` is the factor in percent, and `advanced.strength_pct_by_tier` replaces it for each tier it lists (100 to 1000):

| Run tier | Factor | Wave 1 and wave 17 | Where it is set |
|---|---|---|---|
| 5 and 6 | 1.75 | 175 and 455 | `strength_pct` 175 |
| 7 to 12 | 1.0 | 100 and 260, as in a normal run | `strength_pct_by_tier`, 100 for each |

- At 1.75 the extra gold pays for tiers 4 to 6, and the waves stay big enough to need them. It was 1.5 until the region 9 balance pass found the Advanced run far too easy (docs/design/TUNING_R9.md). From tier 7 the new creatures make the run hard enough on their own: at 1.75 the bots won only 12% to 16% of runs at tiers 7 to 9, and the lower the factor, the more they won. So the regions 10 to 13 pass gave tiers 7 to 12 the lowest factor a tier may have, and moved the older bosses' percents halfway to 100 (below; docs/design/TUNING_R10_13.md 1.7). With both, the bots win 26% to 42% of runs at tiers 5 to 10, inside the bar of 6.3, and 17.5% and 15% at tiers 11 and 12, under it (8, question 16).
- Bosses get a second factor, because one factor left them far too soft: the band 6 packs were tuned for normal runs, and the Advanced run's tiers 4 to 6 pop a boss much faster. run.json's `advanced.boss_pct` gives each boss its percent, applied after the tier's factor, the same at every tier. Normal runs never read it. The percents were fitted at tier 5 in the region 9 pass (docs/design/TUNING_R9.md). From tier 7 those bosses meet runs worn down by the new creatures and tower damage, and they stopped about two thirds of the runs that reached them, so the regions 10 to 13 pass moved each percent halfway to 100 (docs/design/TUNING_R10_13.md 1.7). The bosses of regions 9 to 16 get no percent: only Advanced runs draw their packs, so each pack's boss wave carries the strength in packs.json instead. Rumblefoot's are 300 and 250. Cragback's are 130, Kettlehump's 190, Boomtum's 200, Highstep's 180, Squallwing's 105, Grabblepaws's 120 and Old Midnight's 100, the same in both packs of each, so a run that reaches one of them at its own tier wins about 60% of the time (docs/design/TUNING_R10_13.md 1.5).

| Boss | `advanced.boss_pct` |
|---|---|
| Grumblesack | 120 |
| Ironshell | 115 |
| Moon Moth | 120 |
| Old Tusk | 115 |
| Burrowbelly | 125 |
| Old Hayrick | 128 |
| Snowsnore | 130 |
| Glimmertoad | 123 |
| The bosses of regions 9 to 16 | none: their packs carry it |

- Starting gold is 650 at every tier, a little over twice a normal run's: at tiers 5 and 6 wave 1 is stronger than in a normal run, and a starting Sling Post's first steps past tier 3 are small (1.4), so the run gives the gold to build wider early. It was 450 until the region 9 balance pass, where the bots lost 93 of 800 runs in waves 1 to 6 at 450 and 13 at 650. Relaxed is 1.5 times that, rounded up to 10, as in RULES 11.
- An Advanced run's tier is the player's when it starts and is kept to its end, like a normal run's. Regions 9 to 16 join one at a time, when their boss level is cleared, as in RULES 14.9.
- The daily does not change: content tiers 0 to 4, tier 3 the top, no Advanced.
- Normal runs do not change either. They never show tiers 4 to 6 or anything of regions 9 to 16.

### 3.4 Tower damage in Advanced runs

Recommendation: yes. Tower damage comes with the creatures that cause it, everywhere. An Advanced run whose content has such a creature has the whole mechanic: damage, repairs at the campaign's prices, and damaged sell values. If its content has none, nothing changes. Why: a creature without its rule would not match its info card, and one rule everywhere is simpler to learn and to build.

Settled by contract block A13c (docs/ARCHITECTURE.md 15.24): every Advanced run's content holds the Gnawler, tier 5, so every Advanced run has tower damage, and one of its packs always brings a creature that hurts towers (EXPANSION2 11.1, RULES 14.10).

### 3.5 How the choice appears

On the Roguelite run card, below the difficulty choice:

| State | What the card shows |
|---|---|
| 9-6 not cleared | Nothing new. |
| Offer open, no saved run | Two buttons: "Start the run" and "Start an Advanced run". Above them: "Advanced run: towers up to tier 6, the new towers and creatures, and harder waves. Open for 42 more minutes." |
| Offer open, a saved run | "Resume", then "Start over" and "Start over as Advanced". |
| Offer closed | One quiet line: "Clear 3 waves in a run, then start the next within an hour to play an Advanced run." |

- The minutes are counted when the card opens, rounded up, from 1 to 60. "1 more minute" in the singular.
- Normal and Relaxed work as for any run. The card never remembers Relaxed.
- Starting over a saved run that cleared 3 or more waves ends it and counts it. The card still shows only what was true when it opened, which keeps it simple. The next visit shows the offer.
- The mode screen's Roguelite button does not change. The Continue card names a saved Advanced run "Advanced run. Wave 3 of 18." where a normal run says "Roguelite run. Wave 3 of 18."

### 3.6 Results

- A result is the same as any run's: won or lost, waves cleared, lives left.
- The run end panel's heading says "Advanced run won" or "Advanced run lost" in place of "Run won" or "Run lost". The other lines stay, plus the board line of 5.3.
- Advanced keeps its own list on the roguelite board (5.3), apart from normal runs.
- Advanced runs count toward the card unlocks of RULES 14.6 like any run. Why: they are runs, and separate counters would add saves and rules for nothing.

## 4. Tiers 4 to 6 for the new towers: the framework for EXPANSION2.md

The new towers of regions 9 to 16 follow section 1 exactly. This section is the short form, so EXPANSION2.md can build each tower's tiers 4 to 6 without guessing.

### 4.1 Steps

1. Set tiers 1 to 3 first, with RULES 5's rules: one clear job, two tier 3 paths that split it, each path the right answer somewhere. Their value per gold should sit near the old towers' at the same tier.
2. Prices for tiers 4, 5 and 6: 1.25, 1.5 and 2 times the path's tier 3 price, each rounded to the nearest 10 (a 5 rounds up). Both paths cost the same at each tier.
3. Name each path's main number: the one its card line promises.
4. Grow it. An attacking path reaches about 1.45, 1.9 and 2.5 times its tier 3 value at tiers 4, 5 and 6. A support path (a slow, a fright, a boost, a lure, or any new effect that makes other towers better) reaches about 1.25, 1.5 and 1.75 times. A path that both hurts and supports, like the Jam Pot, grows its damage like an attacker and its effect like a support.
5. Keep the weakness at every tier (1.5, rule 2).
6. Reach: at most 0.5 tiles more from tier 3 to tier 6, in one step, usually at tier 5.
7. Capstone: optional, at tier 6 only, at most one per path. It must sharpen the job, use a stat that already exists and never remove the weakness. It shows only as a changed number in the upgrade. It must not take a column of the rough model (step 9) from another path. Leave it out when in doubt.
8. Respect the limits of 1.6. A new kind of stat, or any number past a limit, is a contract change: ask the DM first.
9. Check the result in the rough model of 1.11, averaged over strengths 300 to 500: each column keeps the winner it has at tier 3, no tier 6 path is best everywhere, and outside its job a path gives 0.6 to 0.9 of its own tier 3 value per 100 gold.
10. Write each tower in the table form of 1.10, with the main number column.

### 4.2 Tower damage

Regions 9 to 16 bring creatures that damage towers (EXPANSION2.md). For tiers 4 to 6 this means:

- Repair cost follows the gold paid into the tower, so a tall tower costs more to keep up (EXPANSION2 5.5 settled this). The prices of 4.1 assume it.
- Tower health does not grow with tier, as recommended here: EXPANSION2 5.3 settled 100 at every tier, so a tier 6 tower is as easy to hurt as a tier 1, and going tall keeps a real risk. The Gingerbread House, whose job is to be hit, is the one exception.
- A damaged tower's sell value feeds the score (2.2). Repairs are gold spent, so they lower the score with no extra rule.

### 4.3 Armor

Bigger hits lose a smaller share to armor. A Shellback's armor 4 takes half of a tier 3 Quickshot's 8 damage, but only a third of a tier 6 Quickshot's 12 (1.10). A new creature meant to shrug off light hits in regions 9 to 16 needs more armor than the old ones, and the armor towers (the Stone Sling, the Longbow paths, the Skyrocket, the Holly Crown) should stay its answer.

### 4.4 Checklist

- [ ] Each path has its main number and the factors of 4.1 step 4.
- [ ] Prices follow 1.25, 1.5 and 2 times tier 3, and both paths match.
- [ ] The weakness is still there at tier 6.
- [ ] Reach grows by 0.5 tiles at most.
- [ ] Reloads are multiples of 0.05 s and at least 0.15 s. Rate boosts stay at or below 70%. Targets at most 3. Slow at most 75%. Fright at most 70%.
- [ ] At most one capstone, on an existing stat.
- [ ] In the rough model, averaged over strengths 300 to 500, every column keeps its tier 3 winner at tier 6.
- [ ] Every number that changes has a row in the tower panel today (RULES 9.3). A new row needs the UI owner, through the DM.
- [ ] The level's top tier (1.2) is set for every level that should allow more than tier 3.

## 5. Scoreboards

Bart asked for four scoreboards on 2026-12-02: campaign, roguelite, daily and custom maps. They hold the player's own best results on this phone. Nothing is ever sent anywhere, and there is nothing online to compare with.

### 5.1 One screen, four boards

- **Provisional:** one screen, "Scores", opened by a "Scores" button at the bottom of the Play screen (the mode screen). Tabs: "Campaign", "Roguelite", "Daily" and "My maps".
- The Roguelite and Daily tabs show once the roguelite is open (12 stars). "My maps" shows once the map maker is open, at the same 12 stars (CUSTOM_MAPS 1.1).
- Under the tabs, one line: "Your best results on this phone."
- A board with nothing on it yet says "No scores yet."
- The boards are read only. They show what the records already hold and add no choices.
- Numbers of 1,000 and more use commas. Ranks, bests and better or worse are always in words or numbers, never color alone.

### 5.2 Campaign

- Top line: "Total: 45,210. Stars: 96 of 288." The total adds every level's best. The stars count every level of the campaign.
- Then one block per region the player has opened, in campaign order:
  - Heading: "Region 3: Willow Fen".
  - Under it: "Score: 14,520. Stars: 16 of 18." The region's score adds its six level bests.
  - One row per opened level: "3-4", the level's name, its stars as today's star icons with the words "2 of 3 stars", and "Best: 4,500" or "No score yet".
  - Under a level whose Twist is open, a second row: "Twist: Twice the Wings" and "Best: 3,960" or "No score yet".
- **Provisional:** Twists are listed but not added to any total. Totals and stars describe the campaign, and Twists are extras on top.
- Order: campaign order, fixed. Every opened level has its row, so nothing is ever dropped.
- Better or worse: the board shows bests only. Each game's comparison is on its end panel (2.6).

### 5.3 Roguelite

- Two lists: "Runs" and "Advanced runs". The second shows once 9-6 is cleared.
- Each list keeps the 10 best results.
- Order, best first. A win beats a loss. Between wins, more lives left is better, and Relaxed lives count half, rounded down. Between losses, more waves cleared is better. A tie keeps the earlier result above. This is the daily's best rule (RULES 15) plus the Relaxed half, which matches the level score's halving.
- Row: "1. Won with 14 lives left." and under it "Normal, 2026-12-02". A loss reads "4. Lost with 9 of 18 waves cleared." The date is the phone's date when the run ended, written as the daily writes its days.
- A new result goes in when it ranks inside the 10, and the 11th drops off.
- Better or worse: the run end panel adds one line. "New best run." when it ranks first. "Your 3rd best run." when it ranks 2nd to 10th. Nothing below that. An Advanced run says "New best Advanced run." and "Your 3rd best Advanced run."
- Runs played before this update are not on the board. Nothing was saved for them.

### 5.4 Daily

- One row per day played, newest first. It keeps the last 30 days played.
- Row: "2026-12-02: Won with 14 lives left." or "2026-12-01: Lost with 9 of 18 waves cleared." It shows that day's best (RULES 15), so a retry on the same day can improve its own row.
- Top line: the streak, the same text as the Daily card ("Streak: 3 days", "No streak yet.").
- Better or worse: every day is a different run, so days are not ranked against each other. The end panel already compares each try with the day's best ("Best today: ...").
- A daily that ends after midnight belongs to the day it started (RULES 15).
- The daily's record of today stays as it is. The board keeps its own list of past days.

### 5.5 My maps

- One row per custom map, in the order of the player's map list (CUSTOM_MAPS.md).
- Row: the map's name and "Best: 4,500" or "No score yet".
- The score is section 2's rule. The life value is the map's starting gold divided by 5, rounded down. Custom maps are always Normal (CUSTOM_MAPS 6.1), so their scores are never halved.
- Editing a map in any way that can change play clears its best, since the old score was made on a different map. Undoing every change before leaving the editor brings it back (CUSTOM_MAPS 2.7). Deleting a map deletes its row.
- No total: maps differ in size and length, so a total would mean nothing.
- Better or worse: the end panel lines of 2.6, the same as on a campaign level.

### 5.6 Every new string in this file

| Where | Text |
|---|---|
| Tower panel, at a top tier of 4 or 5 | "At the tier cap. This level stops towers at tier 4." (the existing sentence) |
| Level hints, region 9 | "Tier 3 towers can now go on to tier 4." (9-1) "Towers can now reach tier 5." (9-3) "Towers can now reach tier 6, the top." (9-6, with the boss's line after it) |
| Third star, tier caps 2 to 5 | "No tower above tier 4." (the existing form) |
| End panel, a win | "Score: 4,500" |
| End panel, the parts | "14 lives at 130 each, plus 2,680 in gold and towers." On Relaxed the sentence ends "..., halved on Relaxed." |
| End panel, compared | "New best." "New best: 320 more than before." "Same as your best." "320 below your best of 4,820." |
| Level card | "Best score: 4,500" and "Twist best: 3,960" |
| Run card, offer open | "Advanced run: towers up to tier 6, the new towers and creatures, and harder waves. Open for 42 more minutes." Buttons "Start the run", "Start an Advanced run", "Start over", "Start over as Advanced". |
| Run card, offer closed | "Clear 3 waves in a run, then start the next within an hour to play an Advanced run." |
| Continue card | "Advanced run. Wave 3 of 18." |
| Run end panel | "Advanced run won", "Advanced run lost", "New best run.", "Your 3rd best run.", "New best Advanced run.", "Your 3rd best Advanced run." |
| Scores screen | "Scores", tabs "Campaign", "Roguelite", "Daily", "My maps", "Your best results on this phone.", "No scores yet." |
| Campaign board | "Total: 45,210. Stars: 96 of 288." "Region 3: Willow Fen" "Score: 14,520. Stars: 16 of 18." "2 of 3 stars" "Best: 4,500" "No score yet" "Twist: Twice the Wings" |
| Roguelite board | "Runs", "Advanced runs", "1. Won with 14 lives left.", "4. Lost with 9 of 18 waves cleared.", "Normal, 2026-12-02", "Relaxed, 2026-12-02" |
| Daily board | "2026-12-02: Won with 14 lives left." "2026-12-01: Lost with 9 of 18 waves cleared." |

Ordinals for ranks 2 to 10: 2nd, 3rd, 4th to 10th.

## 6. Targets for the balance bots

### 6.1 Tiers 4 to 6 in the campaign

| Check | Bar |
|---|---|
| The rough model | Recomputed in each region's pass, new towers included, averaged over strengths 300 to 500 (1.11). Outside its job, a tier 6 path gives 0.6 to 0.9 of its own tier 3 value per 100 gold. Each column keeps its tier 3 winner at tier 6; a change is a flag for the designer, not a failed check. No tier 6 path is best everywhere. |
| The plain mixed recipe | RULES 12.6 step 5 goes on in regions 9 to 16: after tier 3, upgrade every attacking tower to tier 4 in spot order, then to tier 5, then to tier 6, up to the level's top tier. Bells, Scarecrows and Bakeries stay at tier 2. The bars of RULES 12.6 stay: 15 lives or more on each region's first two levels, and a win on the other four. |
| Tall and wide | On every level whose top tier is 5 or 6, both win on Normal: a search that builds on at most half the level's spots (rounded down), and a search that takes no tower above tier 4. The report gives each one's best score. Neither style may be the only way to win. |
| Tiers in use | The report counts each tier 4, 5 and 6 path in three-star wins. A path that never shows up is a flag for the game designer, not a failed check. |
| No super tower | As RULES 12.6, with towers allowed up to the level's top tier. |
| Tower damage | The report gives what the plain recipe and the best search spend on repairs, so the designer sees what tall play costs to keep up (1.7). |

### 6.2 The level score

| Check | Bar |
|---|---|
| Both parts matter | For the plain recipe's best Normal win on every level, the lives part at 20 lives is 35% to 65% of the score. Today: 41% to 56% (2.4). |
| Relaxed stays below | On every level where the plain recipe wins on Normal with 15 lives or more, its best Relaxed score is below its best Normal score. |
| Same game, same score | A game played again from the same inputs, or saved and loaded mid-wave, gives the same score. |
| Scores in every report | Each level report gives the plain recipe's score and the best search's score, so the spread can be seen. |

### 6.3 The Advanced run

The checks of RULES 14.8, on seeds 1 to 200, at each Advanced tier as its region joins (5 to 12), with these bars. All **Provisional** until the first Advanced pass.

| Check | Bar |
|---|---|
| Every run can be won | As RULES 14.8. |
| Normal | The best named strategy wins 45% to 65% of its runs. The 16 together win 25% to 45%. |
| Relaxed | The best named strategy wins at least 85%. The 16 together win at least 70%. |
| The boss | For each band 6 pack, 45% to 70% of the named strategies' runs that start wave 18 win. |
| Tiers pay off | The report gives how much gold the named strategies put into tiers 4 to 6. If tall strategies win less often than wide ones by more than 10 points, tiers 4 to 6 are flagged. |
| Length | Won runs average about 12 to 18 minutes at 1x. |
| Same seed, same run | As RULES 14.8. A normal run and a daily play exactly as they did before Advanced joined. Tests pin this. |

The named strategies need a rule for tiers 4 to 6. A starting point for the balance analyst: the tall strategies take their best placed tower to the top tier first; the wide ones build on every spot before going past tier 3. The balance analyst writes it into docs/balance/README.md.

## 7. What the contract needs

For the architect's A13. Each is a change request through the DM. None is decided here beyond the rule it serves. Contract block A13 (docs/ARCHITECTURE.md 15.2 to 15.8) answers all eleven. RULES.md 17.2 lists where G11 differs (task G11).

1. Tower data: three more stat blocks for each path (tiers 4 to 6), checked like the others. Both paths' prices match at each tier. Reloads stay multiples of 50 ms, which the check already demands.
2. TowerState and saves: tier 1 to 6. A loaded tier above the level's top tier is refused.
3. Level data: a top tier, 3 to 6, absent meaning 3. The third star's tier cap may be 1 to one below the top tier. A Twist's tier cap may be 1 to 5.
4. Refusals: "Fully upgraded." when a tower is at tier 6, or at tier 3 in a level whose top tier is 3. "At the tier cap." otherwise at the level's top tier, and at a Twist's cap.
5. RULES 2 and 5.2: times may be multiples of 0.05 s. The shortest reload is 0.15 s and the biggest boost takes 0.085 s off in one tick. RULES.md has these lines since G11.
6. Score: worked out at the win from lives, gold, every tower's sell value at that tick, the level's Normal starting gold and Relaxed, in whole numbers. The sim's result is the natural home, so a test can check it. Saved per level and per Twist as a best, 0 to 99,999,999, absent meaning none.
7. Tower damage: the score reads the damaged sell value (RULES 8.9). Advanced runs switch the mechanic on with their content, as levels do (3.4).
8. Advanced run: the run save says whether it is Advanced. Its tier goes from 5 to 12. Its strength factor (150%) and starting gold come from run data, so they can be tuned without code. The daily and normal runs stay at tiers 0 to 4 and play as before.
9. The clock: one saved time, the end of the last counted run, in Unix seconds, 0 to 7,258,118,400. The App reads the clock and passes the value in, as it does for the daily's date, so nothing under src/run reads the clock.
10. Scoreboards: the two run lists (10 rows each: won, waves 0 to 18, lives 0 to 40, Relaxed, the day it ended as a day key), and the daily history (30 rows: day key, won, waves, lives). Custom map bests keyed by map, cleared when the map changes. Every field validated with far ceilings, written atomically, like every save.
11. Old saves: a progress file without any of these fields loads as today, with no scores, no lists and no stored run time.

## 8. Open questions

Each has the answer this file uses. Bart decides.

1. The top tier rises through region 9 (4, then 5, then 6 from 9-6), or is 6 from 9-1? **Recommend rising.** Each new tier comes alone first, as each creature does, and region 9 still ends at 6. The DM decided on 2026-12-03: rising, with tier 6 on 9-6 (EXPANSION2 8.2), provisional for Bart.
2. Relaxed halves the score, and each level keeps one best? **Recommend yes.** One plain rule, and a good Normal win stays above a Relaxed one (2.4). Bart decided on 2026-12-03: as written (2.2).
3. Twists keep their own best and stay out of the totals? **Recommend yes.**
4. The Advanced run first appears once 9-6 is cleared, when the player has used all six tiers? **Recommend yes.** It then needs no teaching of its own.
5. Does a daily run open the Advanced offer? **Recommend no**, to follow Bart's words "a second game of roguelite". The other answer is harmless too.
6. A run must clear 3 waves to open the offer? **Recommend yes.** It keeps the offer tied to real play and costs about 2 minutes.
7. The Advanced run makes every strength and the starting gold 1.5 times, with win bars of 45% to 65%? **Recommend yes, as starting numbers** for the first Advanced balance pass. The first pass (E9.3) raised strength to 1.75 times and gave each boss a percent of its own, and starting gold to 650, a little over twice a normal run's (3.3). The regions 10 to 13 pass (E10-13.3) gave each run tier its own strength: 1.75 at tiers 5 and 6, 1.0 from tier 7.
8. Advanced runs have tower damage when their content has the creatures that cause it? **Recommend yes** (3.4).
9. Advanced runs count toward card unlocks? **Recommend yes.**
10. Relaxed lives count half on the roguelite board? **Recommend yes**, to match the level score.
11. The daily board keeps the last 30 days played? **Recommend yes.** Longer lists are hard to read on a phone.
12. The score counts towers at their sell value, not gold alone? **Recommend yes.** Gold alone would reward selling every tower in the last second.
13. The run card says how many minutes the offer has left? **Recommend yes.** It shows why the button comes and goes, with no surprise.
14. The Scores button sits on the Play screen? **Recommend yes.** All four boards are about play, and the Play screen is where each mode starts.
15. Editing a custom map clears its best? **Recommend yes.** The old score was made on a different map.
16. Advanced runs from tier 7 on are harder than the bar of 6.3, even at the lowest strength a tier may have (1.0, as a normal run's waves)? At tiers 7 to 10 about half of the lost runs ended at the boss, mostly at the bosses of regions 1 to 9, whose percents and packs were sized for tier 5. **Recommended** a boss percent by tier. The DM decided on 2026-12-04: no percent by tier; each older boss's percent moves halfway to 100, the same at every tier (3.3). With it the bots win 26% to 42% of runs at tiers 5 to 10, inside the bar, and 17.5% and 15% at tiers 11 and 12, under it (docs/design/TUNING_R10_13.md 1.7). There most runs end in the middle waves, where the packs of regions 14 to 16 have had no pass. Fewer offers of the region 11 and 12 tower cards would need a weight per card, which no file has; with those four cards out of the pool the two tiers reach 24% and 22.5%. **Recommend** a pack pass for the Advanced run first, then a card weight (a contract change) if the two tiers are still under.

### Suggestions for Bart, outside this file's rules

- S1. Taken up: the art director marks tiers 4, 5 and 6 by shape, with one to three red pennants under the tower's steps, so a tall tower reads at a glance (docs/art/EXPANSION2_LOOK.md 1).
- S2. Region 9's balance pass should play the score through every level once and read the bests on the board, before any of it ships.
