# Forkline second expansion: regions 9 to 16

Owner: game designer. 2026-12-03. Draft for Bart.

Status: complete draft. Bart approved its names on 2026-12-03 (13). He has not yet approved the rest, and every number in this file is provisional until he has seen it. The calls I made while Bart was asleep are in 15, each with my recommendation. Numbers are starting targets for the balance bots, as the first numbers of RULES.md and EXPANSION.md were.

Folded into RULES.md, 2026-12-03 (task G11). The DM accepted this file for the build, provisional until Bart sees it, and docs/design/RULES.md now holds its rules: sections 3.10, 3.11, 5.17, 6.7 and 8.9, and lines added across the rest, among them 3.1, 3.4, 3.5, 7, 8.1 to 8.8, 12, 13, 14.2, 14.3 and 14.9. Everyone builds from RULES.md. Where the two differ, RULES.md wins. This file keeps the long tables RULES.md points to (6, 7, 8, 10, 11) and the reasons. Changed here in G11:

- The creature this file first named otherwise is now the Drumkin, id `drumkin`, everywhere (art director, DM), because its first name belongs to a character in a children's book series.
- Tier 6 first comes on 9-6, as 8.2 already planned (DM, 15 question 11). PROGRESSION.md now agrees.
- Both growth exceptions of 6.18 are accepted (DM, 15 question 12): the Wells grow slower, and the Tall Vane's reach grows past 0.5 tiles. The Tall Vane's fallback is gone.
- The looks follow docs/art/EXPANSION2_LOOK.md (art director, DM): knocked out towers sit dim, cracked and seeing stars (2, 5.9, 7.4); the Weather Vane has a swallowtail arrow and no crescent (6.11); a hovering creature shows the held mark, a peck shows a notched shield and a hush a crossed out speech bubble (6.5, 6.13, 7.4); acorns appear in a Treehouse's crown, one per growth step (6.16, 7.4); a Lighthouse's beam grows wider with its build up (6.3); sturdy gates have stone pillars, and climbers show a climb icon (6.9, 7.2).
- Contract block A13c (docs/ARCHITECTURE.md 15.19 to 15.25) answered every request of 14.1 and every question of 15 that touches the contract. This file now agrees with it: thorns owed in one tick land as one hit of their sum (6.4); Old Midnight's cloak runs with the digs in tick step 2(b) (7.5); the map maker does not offer hilltops or stepping stones yet (4.8); the Wishing Well's extra gold rounds down, an exception RULES 2 now lists (6.7); and the dead card question needs no rule of its own (11.2, 15 question 14).
- My own calls while folding, each listed in the G11 report: 4.6 now says which maps may hold two feature kinds; the Gnawler, Pickpocket and Dartling first come in band 3 packs, since a band 2 pack has no room to show one as new (11.3), so the pack with tower damage that A13c 15.24 puts in band 2 must come in band 3, a contract change request (11.1); the check of 12.2 points to RULES 12.6.

Changed in E9.1, when region 9's numbers went into data/stats/ (2026-12-03): the Patch Crew's tiers 4 to 6 mend 4, 4 and 5, not 4, 5 and 5, so tier 6 changes a number (6.18).

Changed in E10.1, when region 10's numbers went into data/stats/ (2026-12-03): the Storm Lamp's tier 5 top hit is 56, not about 57, so the Giant Bow keeps the boss column at every tier (6.3, 6.18).

Changed in E9.3, the region 9 balance pass (2026-12-03, docs/design/TUNING_R9.md, from docs/balance/region9-2026-12-03.md): Rumblefoot's stomp deals 30, not 20 (5.2, 7.3); the Firefly Jar costs 140 and then 150, and the Far Flicker deals 14, not 18 (6.1, 6.20); the tiers 4 to 6 of the Sling Post and the Firefly Jar grow slower, and the Master Tinker's mends faster (6.18, PROGRESSION 1.4 and 1.10); the late waves of 9-2, 9-5 and 9-6 and the last wave of 9-4 are stronger (2.9); 9-5 has a new hint (8.4); and the Advanced run is stronger, its bosses most, and starts with 650 gold, not 450 (PROGRESSION 3.3).

Changed after Bart's decisions of 2026-12-03: he approved every name in 13, so 13 and question 1 of 15 no longer call them provisional.

Changed in E14.1, when region 14's numbers went into data/stats/ (2026-12-04): the Dartling flies at 2.2 tiles a second, not 2.0 (7.1). The Skitter already walks at 2.0, so a Dartling at 2.0 would only tie it, and 7.1 and its card line (7.6) say it is faster than anything else. The card line stays as written.

Changed in E16.1, when region 16's numbers went into data/stats/ (2026-12-04): Old Midnight's stomp deals 40, not 25 (5.2, 7.3). At 25 every 6.0 s it dealt about 4.2 a second to each tower in reach, under a tier 6 Patch Crew's 5, the gap the region 9 pass closed for Rumblefoot (docs/design/TUNING_R9.md 7 suggested about 36). But a stomp that comes due while Old Midnight is cloaked is lost (RULES 8.9), and its cloak takes one stomp in five, so 36 would deal 4.8 a second on average, still under 5. At 40 it deals about 5.3. The Rooster Coop's paths keep their rings at tiers 4 to 6, as every support path does whose row in 6.18 names no ring step (6.18). And 6.20's Giant Bow gives about 10.2 against armor 4, not 9.9: its arrows pierce armor.

Changed in E10-13.3, the regions 10 to 13 balance pass (2026-12-04, docs/design/TUNING_R10_13.md, from docs/balance/regions10-13-2026-12-04.md): the Dovecote deals 0.6 times what it did, on every tier and path (6.10, 6.18, 6.20), and the Firefly Jar's two paths 0.8 times (6.1, 6.18); Twin Beaks deals 7 and 8 at tiers 5 and 6, not 10 and 13 (6.18); the packs of every boss of regions 10 to 16 carry their boss waves' strength, four packs that bring a new creature bring half as many of it, and Potlid camp's first wave brings 2 Shellbacks, not 4 (11.3, PROGRESSION 3.3); the Swift Doves card adds 5 damage, not 8 (11.2); and the Advanced run's strength follows its tier, 1.75 at tiers 5 and 6 and 1.0 from tier 7, while the older bosses' percents move halfway to 100 (PROGRESSION 3.3). The level designer's part of the same step changed some third stars, hints, Twists and waves (8.4, 10).

Bart's request, 2026-12-02: "add another 8 Regions in addition to the 8 regions we have (doubling the size of the campaign). In the additional 8 regions each region should introduce 2 new tower types, longer maps, new enemies, and each progressive region should be more difficult requiring a more logical strategy." He also asked that in regions 9 to 16 every tower can upgrade through 6 tiers instead of 3, and that towers can be damaged there: a damaged tower needs gold to repair, and sells for less.

The work is split in two files:

- docs/design/PROGRESSION.md (the other game designer): the rules for tiers 4 to 6, tiers 4 to 6 of the 10 existing towers, the level score, the Advanced run and the scoreboards. This file follows it. Where the two differ on those subjects, PROGRESSION.md wins.
- This file: the regions, maps, map features, tower damage, the 16 new towers (tiers 1 to 3 in full, and one line each for tiers 4 to 6), the new creatures and bosses, the 48 levels and their Twists, and how the new content reaches the Advanced run.

The contract block A13 (docs/ARCHITECTURE.md 15) already plans maps up to 20 rows, six tiers, tower damage fields and the score. Where this file needs something A13 does not have, section 14 asks for it.

"RULES 7.3" means section 7.3 of RULES.md. "EXPANSION 3.4" means EXPANSION.md. "PROGRESSION 1.4" means PROGRESSION.md. "A13" means docs/ARCHITECTURE.md section 15.

Regions 1 to 8, normal roguelite runs and the daily do not change at all.

## Contents

1. Summary
2. Regions 9 to 16
3. Longer maps
4. Map features
5. Tower damage
6. New towers
7. New creatures and bosses
8. Campaign plan
9. Stars and unlocks
10. Twists
11. Roguelite and daily
12. Balance targets, and what the level designer needs
13. Names
14. Engineering impact
15. Open questions
16. Suggestions beyond the task

## 1. Summary

| Region | Name | Map feature | Towers | Creatures | Boss |
|---|---|---|---|---|---|
| 9 | Copper Gorge | None. Tiers 4 to 6 and tower damage are the new things | Firefly Jar: its hit jumps from creature to creature. Tinker's Shed: mends nearby towers | Gnawler (bites towers) | Rumblefoot |
| 10 | Saltwind Heights | Hilltops: a tower on one reaches 0.5 tiles further | Lighthouse: hits harder the longer it shines on one creature. Gingerbread House: draws creature attacks to itself | Lobber (throws at towers from afar), Leafcloak (can only be aimed at from close by) | Cragback |
| 11 | Heatherfold | None | Woodpecker Post: every hit takes armor away for good. Nettle Hut: stings that hurt over time | Potlid (lends armor to its neighbors), Wobbler (no single hit takes much off it) | Kettlehump |
| 12 | Fairmeadow | None | Wishing Well: pops in its ring pay more gold. Cuckoo Clock: holds walkers in place on a beat | Popthorn (scratches towers when popped), Drumkin (drums its neighbors faster), Pickpocket (takes gold, not lives) | Boomtum |
| 13 | Tenfords | Stepping stones: walkers cross them at half speed | Gatehouse: gates near it are much harder to break or climb. Dovecote: reaches the whole map | Stiltwalker (climbs over closed gates) | Highstep |
| 14 | Breezy Downs | None | Weather Vane: bends the flight of flyers that pass near it. Kite Post: hits every flyer in a line | Dropper (a flyer that drops stones on towers), Dartling (a very fast flyer) | Squallwing |
| 15 | Blossomvale | Earlier features meet: two kinds on one map | Library: creatures in its ring cannot hurt towers. Fox Den: hits three times as hard on slowed, held or frightened creatures | Goldnose (bites the most costly tower), Slippet (only aimed hits touch it) | Grabblepaws |
| 16 | Dawnreach | None. The longest maps | Rooster Coop: sends the biggest walker in its ring home. Treehouse: grows stronger after every wave it ends at full health | Fluffle (fluffs back to full health if left alone) | Old Midnight, the final boss |

Totals: 16 towers, 14 creatures and 8 bosses. Regions 9, 13 and 16 bring one creature each, because region 9 already teaches three tiers and tower damage, region 13 a map feature and a gate rule, and region 16 is the final exam.

Each region keeps the shape of regions 2 to 8: one new thing per level and the boss on level 6. Regions 11 and 13 to 15 have a level with nothing new near the end, and region 16 has two. Regions 9, 10 and 12 have more to teach, so every level brings something. In region 9, the first, third and last levels bring tiers 4, 5 and 6 (PROGRESSION 1.2).

Goals:

- Each region asks for one new kind of thinking, said in a sentence in 2. The decisions build on each other: by region 16 the player routes the road with gates, routes the sky with vanes, places towers by reach and risk, pairs counters, and times calls and repairs.
- Every new tower has one job no other tower has. Every new creature has one job no other creature has. Each one is the clear answer to something and a poor answer to something else.
- Tower damage is a decision, never a chore: repairs happen only between waves, all at once with one tap if the player wants (5).
- The shortest open route rule (RULES 7.3) stays the only routing rule for walkers. Stepping stones change speed, never routes.
- No new randomness. Combat stays deterministic.
- Maps stay 7 columns wide. They grow taller, to 20 rows (3).
- Still no mid-wave gate switch (Bart, hard stop A and 2026-10-27).

## 2. Regions 9 to 16

All eight stay in the cozy storybook dusk of the village and the country around it. Creatures are mischievous night creatures that pop into sparkles. Towers that are knocked out sit dim, cracked and seeing stars, never broken apart or burning. No blood, nothing scary beyond a gentle storybook shiver, rating Everyone. Each region gets its own ground and scenery so it reads at a glance. The theme's rules hold: warm is ours, cool is theirs, ink outlines on everything that matters (docs/art/THEME.md). The looks below are starting ideas. The art director picks the colors and shapes, keeping each region clear of the grounds already in use.

### 2.1 Region 9: Copper Gorge (`copper_gorge`)

- Setting: a long, winding gorge beyond Starglen, where a stream runs between warm red rock walls. Rope bridges and cliff stairs in the backdrop, reeds full of fireflies along the water.
- Look idea: rust red rock ground, pale sandy roads, ferns and reeds, a waterfall in the backdrop.
- Teaches: tiers 4, 5 and 6, tower damage and repair, the Firefly Jar and the Tinker's Shed.
- New decision: deep or wide. Spend on a few tall towers or many short ones, and stand them where biters cannot reach them. A tall tower costs more to repair (5.4), so it wants a safe spot or a Tinker's Shed beside it.
- Difficulty: the first maps of 14 and 15 rows. One or two entrances, one or two gates. Bites are light. A careless build loses a tower or two on 9-6, never the level.

### 2.2 Region 10: Saltwind Heights (`saltwind_heights`)

- Setting: grassy sea cliffs and headlands above a fishing harbor. Rocky knolls stand above the roads. The harbor lights and gull cliffs are in the backdrop.
- Look idea: windswept olive sea grass, grey rock knolls with flat tops for the hilltop spots, slate stone walls.
- Teaches: hilltops, the Lighthouse and the Gingerbread House.
- New decision: who gets the high ground. A map has only two to four hilltops. Lobbers throw from 2.5 tiles, so a tower set back from the road is no longer safe. Leafcloaks can only be aimed at from within 2 tiles, so far snipers lose them. A tower close to the road sees Leafcloaks but takes the throws.
- Difficulty: two entrances on most maps, one or two gates. Tower damage now comes from two kinds of creature with different reach.

### 2.3 Region 11: Heatherfold (`heatherfold`)

- Setting: a purple heather moor with dry stone walls, peat stacks, lone birches and an old tinkers' camp. The creatures have raided it for pots, lids and kettles.
- Look idea: heather purple and moss brown ground, grey stone walls, peat stacks in the backdrop.
- Teaches: the Woodpecker Post and the Nettle Hut.
- New decision: pair your counters. Potlids make the creatures around them armored, so small hits stop working. Wobblers take no more than a small share of their health from any one hit, so big hits stop working. No single tower answers both. Woodpecker Posts strip armor so small, quick hits work again. Nettle stings are many small hits.
- Difficulty: two entrances, two gates, and waves that mix both problems by 11-5. Earlier features return where they help (4.7).

### 2.4 Region 12: Fairmeadow (`fairmeadow`)

- Setting: a harvest fair on the meadow outside a market town at night. Striped tents, bunting, a wishing well, and the town clock in the backdrop. The night parade drums.
- Look idea: trampled gold and green fairground grass, striped tents and bunting in the backdrop, paper lanterns.
- Teaches: the Wishing Well and the Cuckoo Clock.
- New decision: timing and gold. Where creatures pop matters: Popthorns scratch towers near where they pop, and Wells pay more for pops in their ring. When to call early matters more: an early call skips a build phase, and repairs happen only in build phases. Pickpockets cost gold, not lives, so letting one through is a real choice.
- Difficulty: two entrances, two gates. Drumkins make crowds faster, so slows and holds are needed, not optional.

### 2.5 Region 13: Tenfords (`tenfords`)

- Setting: water meadows where a river splits into many shallow streams, crossed by stepping stones. An old walled hamlet with its gatehouse stands on the hill.
- Look idea: lush water meadow green, blue grey streams, flat round stepping stones with a white wash of water around them, willows.
- Teaches: stepping stones, the Gatehouse and the Dovecote.
- New decision: defend two routes at once. Stiltwalkers climb over closed gates and walk the gateless route, while the rest walk the gated one. The player must cover both, or put a Gatehouse at the gate that matters. Stepping stones slow walkers, so a gate that sends walkers over the stones buys time.
- Difficulty: two or three entrances, two or three gates, more sockets than before.

### 2.6 Region 14: Breezy Downs (`breezy_downs`)

- Setting: rolling chalk downs with windmills, hedgerows and kites on long strings. Big evening skies.
- Look idea: pale chalk green ground, white chalk roads, windmills and kites in the backdrop.
- Teaches: the Weather Vane and the Kite Post.
- New decision: route the sky. Flyers come often and in numbers. Weather Vanes bend their flight, as gates bend the road, so the player chooses where flyers pass: over the killing ground, and away from costly towers that Droppers would hit.
- Difficulty: two or three entrances. Flyers from several entrances, Dartlings too fast for slow towers, and Droppers that hurt whatever they fly over.

### 2.7 Region 15: Blossomvale (`blossomvale`)

- Setting: a vale of fruit blossom around an old stone abbey with a great library. Petals drift in the lantern light.
- Look idea: soft blossom pink and grass green ground, stone paths, blossom trees and the abbey in the backdrop.
- Teaches: the Library and the Fox Den, and maps with two earlier features each.
- New decision: protect your value, and combine towers. Goldnoses bite the most costly tower they can reach, so tall towers need cover: a Gingerbread House to draw the bites, a Library to stop them, or a Tinker's Shed to mend them. Slippets slip past splash, rings, lines, chains and stings, so every wave needs some aimed hits. The Fox Den rewards pairing it with a Bell, a Cuckoo Clock or a Scarecrow.
- Difficulty: three gates, two or three entrances, two feature kinds on most maps.

### 2.8 Region 16: Dawnreach (`dawnreach`)

- Setting: the high fields east of the village on the longest night. The sky in the backdrop pales from deep blue to the first gold of dawn, level by level, until the sun rises after 16-6.
- Look idea: deep blue green field ground that warms toward gold over the region, hay stooks, a long stone wall, a weather cock on a far farm.
- Teaches: the Rooster Coop and the Treehouse.
- New decision: plan the whole map. Maps of 19 and 20 rows, three entrances and three gates. Fluffles fluff back to full health after 3 s with no damage, so a gap in coverage undoes the work before it. The player plans which stretch each tower covers, with no holes.
- Difficulty: the highest strength in the game, every earlier creature, and Old Midnight, who hurts towers, cloaks itself and calls Fluffles.

### 2.9 How difficulty rises

| Region | Rows | Wave strength (Normal) | Entrances | Gates | Sockets | Spots | Tower damage |
|---|---|---|---|---|---|---|---|
| 9 | 14 to 15 | 310 to 335 | 1 to 2 | 1 to 2 | 2 to 4 | 12 to 15 | From 9-4: light bites |
| 10 | 15 to 16 | 340 to 365 | 2 | 1 to 2 | 3 to 4 | 13 to 16 | Bites and throws |
| 11 | 15 to 16 | 370 to 395 | 2 | 2 | 3 to 5 | 14 to 16 | Bites and throws in mixes |
| 12 | 16 to 17 | 400 to 425 | 2 | 2 | 4 to 5 | 14 to 17 | Bursts on pop |
| 13 | 16 to 18 | 430 to 455 | 2 to 3 | 2 to 3 | 4 to 6 | 15 to 18 | As before |
| 14 | 17 to 18 | 460 to 485 | 2 to 3 | 2 to 3 | 4 to 6 | 16 to 19 | Drops from the sky |
| 15 | 18 to 19 | 490 to 515 | 2 to 3 | 3 | 5 to 7 | 17 to 20 | Bites on the most costly tower |
| 16 | 19 to 20 | 520 to 550 | 3 | 3 | 5 to 8 | 18 to 22 | All kinds |

Strength continues from 8-6 (300). The column gives each level's strength. A wave may set its own: region 9's balance pass (E9.3) raised waves 9, 11 and 12 of 9-2 to 345, above the level's 315, and the late waves of 9-5 and 9-6 that bring no crowd by about 10%, inside their levels' 330 and 335. It also made 9-4's last wave stronger and more armored: strength 235, not 215, with 14 Shellbacks, not 8, and 3 Gatecrashers, not 2 (docs/design/TUNING_R9.md). Strength alone does not make a region harder to think about. Each region adds a decision (above), and the bots check that the plain recipe (RULES 12.6, extended in 12) does worse in each later region while a thoughtful plan still wins (12).

## 3. Longer maps

### 3.1 Heights

Maps stay 7 columns wide (Bart, 2026-10-27; A13 15.3). Longer means taller.

| Region | Rows | Longest entrance route with the hinted gates |
|---|---|---|
| 9 | 14 to 15 | about 24 to 28 steps |
| 10, 11 | 15 to 16 | about 26 to 30 steps |
| 12, 13 | 16 to 18 | about 28 to 33 steps |
| 14 | 17 to 18 | about 30 to 34 steps |
| 15 | 18 to 19 | about 32 to 36 steps |
| 16 | 19 to 20 | about 34 to 40 steps |

Why these numbers:

- Region 9 starts at 14 and 15 rows, just past today's 13. The player meets scrolling on a map that is nearly whole on screen.
- Heights rise by about one row a region, to 19 and 20 in region 16. 20 is A13's ceiling.
- A taller map holds more forks in a row and more spots. The extra length is for decisions, not for walking: every stretch of road has a fork, a feature or a gate choice (3.2).
- A level of 12 waves takes about 8 minutes at 1x in region 9 and about 12 in region 16. Saves resume at the exact moment (brief 3.10), so a long level can be played in pieces.

### 3.2 What the player must see at once

The architect decides how a tall map fits the screen (A13 15.4: cells stay at least 48 dp, except about 47 dp on a 16:9 phone, a known limit the DM accepted on 2026-12-03, and the map scrolls up and down, with about 12 rows in view in portrait on the Fold5 cover). This design does not depend on how. It needs only this:

- A map is built from stretches. A stretch is one fork with both its branches until they meet again, reach the base or reach the next fork, every gate socket on those branches, and the spots that watch both branches.
- Every stretch fits within 11 consecutive rows. So the whole of one decision is on screen at once on the smallest screen, with a row to spare. If the architect's view shows fewer rows on some screen, the level designer takes the new number from the architect.
- Route lines run the whole map and scroll with it. A gate can change the route far below the rows in view: the line shows it when the player scrolls, and the wave preview already names each entrance's creatures.
- A hilltop, and the fork or bend it is meant to watch, sit in the same stretch.
- A Weather Vane's bent flight lines (6.11) run the whole map. Only the vane and the flight line near it need to share a view, and they do, because the line passes within the vane's reach.

### 3.3 Map rules for regions 9 to 16

- Roads one tile wide, four ways only, exactly one base (RULES 3).
- 1 to 3 entrances. A13 allows 4, but four entrances crowd a 7 column map.
- Spots and sockets as in 2.9. A13 allows up to 32 spots and 8 sockets.
- Each level offers at most 12 tower kinds (8.2). With 26 towers in the game, a level picks its list.
- 12 waves on every level. The boss comes in wave 12 of each region's level 6, as in regions 5 to 8.
- The 13 row bottom rule does not apply to these maps (A13 15.3).
- Every map keeps today's rule: with no gates placed, every entrance reaches the base.

## 4. Map features

### 4.1 What I weighed

| Candidate | Verdict | Why |
|---|---|---|
| Hilltops: a build spot where a tower reaches 0.5 tiles further | Picked, region 10 | A spot decision, not a routing one: which tower gets the best seat. It reads at a glance and pairs with the region's throwers and cloaked creatures. |
| Stepping stones: road tiles where walkers move at half speed | Picked, region 13 | Gives gates a second reason in the gate region: close the dry road and walkers must wade. It changes time, never routes. |
| Wind lanes that bend flights | Not picked | The Weather Vane does this as a tower the player places. A fixed lane would be a puzzle solved once. |
| Fog banks that hide creatures | Not picked | The Mistwisp and the Leafcloak already hide. A third hiding rule would muddle all three. |
| Drawbridges, tides, roads that open by wave | Not picked | Routes that change during or between waves without a build phase break "plan in the calm, then watch" (EXPANSION 3.1). |
| Crumbling roads | Not picked | A timer on map tiles is a hidden clock the player cannot see coming. |
| Toll roads that cost gold | Not picked | Gold already has three uses in these regions: towers, upgrades and repairs. |
| Wider maps | Not picked | Maps stay 7 wide (Bart, 2026-10-27). |
| A limited mid-wave gate switch | Not picked | Bart decided: no mid-wave gate switch (CLAUDE.md, hard stop A and 2026-10-27). |

Regions 9, 11, 12, 14 and 16 add no feature. Their new decision comes from towers and creatures, and earlier features return (4.7).

### 4.2 Routing

RULES 7.3 does not change. Hilltops are build spots, not road. Stepping stones are road tiles: one node each, with the usual steps. They change how fast a walker crosses, never which way it goes, because distances count steps, not time. So the route line still shows the way, and a route over stones can be the shortest in steps and the slowest in time.

### 4.3 Out of reach

Tunnels, stump steps, Burrowbelly's digging and Old Midnight's cloak (7.3) share one status. RULES 8.8 holds. For the new towers and creatures:

- Chain jumps, Kite lines, Dovecote shots and every new hit skip a creature that is out of reach.
- A sting it holds keeps running down, but its ticks do no damage while it is out of reach.
- No ring reaches it: Library hush, Cuckoo hold and the Rooster Coop.
- It does not attack towers. Its attack timer keeps running, and an attack that comes due while it is out of reach is lost (5.2).
- Its own auras still work: a Potlid out of reach still lends armor and a Drumkin still drums, as a Mistwisp out of reach still hides.
- Camouflage (the Leafcloak) is not this status. Splash, pulses, lines, chains and rings still reach a Leafcloak.
- A flyer is never out of reach because of a map feature.

### 4.4 Region 10: hilltops

- **Map.** New tile `H`: a build spot on a rocky knoll. It is a spot in every way (RULES 3), plus the hilltop rule. At most 4 hilltops per map, and never more than a quarter of its spots (A13c 15.20 checks both).
- **The rule.** A tower on a hilltop has 0.5 tiles (50) more on each of its reach numbers: range, ring, boost reach, mend reach, vane reach, Gatehouse reach and Kite line length. Not the Dovecote, whose range is the whole map. A Gingerbread House's draw depends on the attacker's reach, not the house's, so a hilltop does not change it.
- **Tower damage.** A hilltop gives no shelter. A tower on it is hurt like any other.
- **On screen.** The knoll stands higher than the spots around it, with a flat top, so it reads by shape. The tower panel's range row shows the reach with the hilltop included, and one line under it: "On a hilltop: reaches 0.5 tiles further." Tapping an empty hilltop shows the same line on the build sheet. Range rings are drawn with the bonus.
- **Why it is fun.** Every map asks once: who gets the best seat? A Bell on a hilltop slows a wider ring, a Longbow on one can watch both branches of a fork, a Library on one hushes a longer stretch.
- **Level guide.** Each hilltop watches a fork or a bend that matters. Never put a hilltop where only one tower kind can use it well.

### 4.5 Region 13: stepping stones

- **Map.** New tile `S`: a road tile of flat stones across a stream. Stones come in straight runs of 1 to 3 tiles, all in one row or all in one column. A stone tile is never a socket, entrance, base or spot, and never next to a tunnel, bridge, slide or stump tile. At most 8 stone tiles per map.
- **Movement.** A walker whose center is on a stone tile moves at half its speed. This multiplies with the other speed changes: speed = base speed, times 1.3 if drummed (7.2), times 0.5 on stones, times (1 minus the slow). Stones are not a slow. They use no slow slot, show no slow mark, a wake does not end them, and the Fox Den does not count them.
- **Routing.** No change (4.2).
- **Flyers** fly over. **Breakers, climbers and bosses** cross at half speed too.
- **Attack timers** run as usual on stones, because stones are not a slow. A biter on the stones beside your towers bites more often per tile. The stones give your towers time and give the biters time.
- **Route line.** No change. The stones read by shape: round flat stones with water around them.
- **Why it is fun.** In the gate region, a gate gains a second reason: send walkers over the stones, where they are slow and your towers wait. The Stiltwalker ignores gates, so it may take the dry road anyway.
- **Level guide.** Every stone run lies on some gate placement's shortest route. On each stones map, at least one sensible placement keeps walkers off the stones and one sends them over.

### 4.6 Region 15: two features on one map

Region 15 is the first region with no feature of its own whose maps may use two earlier feature kinds, never three. (Levels 5 and 6 of regions 6 to 8 and 13 may already pair the region's own feature with one earlier kind, as 13-5 does. Hilltops are not a kind, 4.7.) Every limit of each feature holds (EXPANSION 3.4 to 3.7, and 4.4, 4.5 here). Feature tiles of different kinds are never next to each other, so each reads on its own. Region 15's maps use two kinds on 15-1, 15-3, 15-5 and 15-6.

### 4.7 Features after their region

- Regions 9, 11, 12 and 14 use one earlier feature per map at most. Region 9 uses none on 9-1 to 9-3, so tiers and scrolling come first.
- Regions 10 and 13 use their own feature on every level. Their levels 5 and 6 may add one earlier feature.
- Regions 15 and 16 may use two kinds on one map.
- Hilltops do not count as a feature kind, because they change no road. Any map from region 10 on may have them.

### 4.8 In the map maker

CUSTOM_MAPS 4.7 asks this file which new features the map maker offers. None yet: contract block A13c keeps `H` and `S` out of custom maps (15.19 answer 21, 15.20), because a new map character needs a new custom map format. Both would fit a tool as plain as those of CUSTOM_MAPS 2.4, so offering them later is a suggestion for Bart (16). No level of regions 9 to 16 can be copied in the map maker either, because all have 14 rows or more (CUSTOM_MAPS 1.4). Their towers, creatures and bosses unlock for custom maps as any others do (CUSTOM_MAPS 4.7).

## 5. Tower damage

Bart asked for this on 2026-12-02: in regions 9 to 16 the player's towers can be damaged. A damaged tower needs gold to repair, and if sold, it sells for less. It is a core part of the new regions. It is taught on 9-4 and matters more in every region after.

Regions 1 to 8, normal roguelite runs and the daily never have it (A13 15.5). The Advanced run has it whenever its content has a creature that hurts towers (11.1, PROGRESSION 3.4).

### 5.1 In short

- Some creatures hurt towers: they bite, throw, drop, stomp or burst.
- A tower has 100 health at every tier. At 0 it is knocked out: it stays on its spot, dim, and does nothing until repaired.
- Repairs cost gold, happen only in build phases, are instant, and always mend fully. One tap repairs one tower, or all of them.
- A damaged tower sells for its usual refund less the price of its repair.
- The Tinker's Shed mends, the Gingerbread House draws attacks, and the Library stops them.

### 5.2 Which creatures hurt towers

| Creature | How | Damage | Reach (tiles) | Every | Which tower |
|---|---|---|---|---|---|
| Gnawler (9) | Bite | 5 | 1.5 | 2.0 s | The nearest |
| Lobber (10) | Throw | 8 | 2.5 | 3.0 s | The nearest |
| Popthorn (12) | Burst when popped | 15 | 1.5 | Once | Every tower in reach |
| Dropper (14), flying | Drop | 8 | 1.5 | 2.0 s | The nearest |
| Goldnose (15) | Bite | 10 | 2.0 | 2.0 s | The most costly |
| Rumblefoot (9 boss) | Stomp | 30 | 1.5 | 5.0 s | Every tower in reach |
| Cragback (10 boss) | Throw | 25 | 3.0 | 4.0 s | The nearest |
| Boomtum (12 boss) | Burst when popped | 40 | 2.0 | Once | Every tower in reach |
| Squallwing (14 boss), flying | Drop | 20 | 1.5 | 5.0 s | Every tower in reach |
| Grabblepaws (15 boss) | Grab | 30 | 2.5 | 3.0 s | The most costly |
| Old Midnight (16 boss) | Stomp | 40 | 2.0 | 6.0 s | Every tower in reach |

No other creature hurts towers. The new creatures not in this table (Leafcloak, Potlid, Wobbler, Drumkin, Pickpocket, Stiltwalker, Dartling, Slippet, Fluffle) and the bosses Kettlehump and Highstep do not.

Rules:

- **Reach** runs from the creature's center to the tower's tile center. A spot beside the road is 1 tile from the road tile next to it, 1.41 across a corner. So reach 1.5 hits towers right beside the road, 2.0 and 2.5 reach one more tile back, and 3.0 reaches two tiles back.
- **The nearest:** the working tower whose center is nearest the creature's center, within reach. A tie goes to the tower first in spot order.
- **The most costly:** the working tower in reach with the most gold paid into it (all its purchases). A tie goes to the nearer, then to spot order.
- **Every tower in reach:** each working tower within reach takes the damage.
- **Decoys first.** An attack that picks one tower (the nearest or the most costly) takes a working Gingerbread House in its reach first, the nearest one if there are more (6.4). Stomps and bursts hit everything in reach, houses included.
- **Damage is the same at every wave strength.** A Gnawler bite is 5 on 9-4 and 5 on 16-6. Tower health does not scale either, so the player can learn what a bite means. Strength still scales how long biters live, so harder waves still bite more. This changes A13's assumption, which scaled damage by strength (14.1).
- **Working** means not knocked out. A knocked out tower is never picked and takes no more damage. Health never goes below 0.
- **The attack timer** counts down from the creature's appearance, so the first attack comes a full "every" after it appears. It runs as gate breaking does (RULES 7.7): a slow slows it by the same percent, and it stops while the creature is held (6.8, Cuckoo Clock), hovering (6.11, Whirling Vane) or napping. When it reaches 0 it starts again, and the creature attacks if it can. It cannot attack while out of reach (4.3) or hushed (6.13, Library), or when no working tower is in its reach: then that attack is lost. The timer never waits at 0. This changes A13's fixed beat (14.1). Why: with a fixed beat, a Bell near your towers would make biters bite more of them, since a slow creature stays in reach longer. With this timer, a slow is neutral on bites per tile walked, which is what a player expects.
- **Bursts** happen when the creature is popped by a tower (defeated), never when it reaches the base, is sent home by a Rooster Coop, or is popped while hushed.

### 5.3 Tower health

- Every tower has 100 health at every tier, regular and tier 3 paths alike, tiers 4 to 6 too. Health does not grow with tier, so a tier 6 tower is as easy to hurt as a tier 1, and going tall keeps a real risk (PROGRESSION 4.2).
- The Gingerbread House is the one exception, because its job is to be hit: 300 at tier 1, 450 at tier 2, 800 as Gingerbread Manor, 450 as Candy Cane Fence. At tiers 4 to 6 its health grows as its main number (6.4).
- An upgrade keeps the damage taken (A13's assumption, confirmed). For towers at 100 it changes nothing. A Gingerbread House at 200 of 300 upgraded to tier 2 has 350 of 450.
- Health shows only on levels with tower damage.

### 5.4 Knocked out

At 0 health a tower is knocked out, not destroyed (A13's assumption, confirmed).

- It stays on its spot and still counts for every star rule: it is still built.
- It does nothing. No shots, pulses, rings, boosts, mends, holds, hushes, vane bends, Gatehouse effect, decoy draw or Well bonus. It gets no boosts. Its reload waits.
- It loses what it built up: a Lighthouse's build up and a Treehouse's growth go back to 0.
- It can be repaired in a build phase, sold at any time, and its targeting can change. It cannot be upgraded until it is repaired.
- Flight lines already bent by a Weather Vane stay as they are. A flyer's line is fixed when it appears (6.11).
- Why knocked out and not destroyed: losing a tower and its spot in one moment feels harsh and makes one bad wave snowball. A dim tower that sees stars is a clear, fair signal, and mending it costs less than building again.

### 5.5 Repair

- **When.** Only in a build phase. Not during a wave, even while paused, the same as gates (RULES 7.6). Why: the wave is for watching. A one thumb game should never ask for quick taps under pressure, and a repair that waits for the build phase is a plan, not a reflex.
- **How much.** Always to full. Instant.
- **Price.** `repair = round up(paid * repair_pct * missing / (100 * max))`, where `paid` is all the gold paid into the tower (every purchase, as for refunds), `missing` is max health less health, and `repair_pct` is 40 (rules.json). So a knocked out tower costs 40% of the gold in it, and one at half health costs 20%. This is A13's formula.
- **Examples.** A Sling Post (100 paid) at 50 of 100: 20 gold. A Giant Bow (590 paid) knocked out: 236 gold. A tier 6 Giant Bow (1920 paid, PROGRESSION 1.3) at 40 of 100: 461 gold.
- **Tall costs more.** Repairs follow the gold in the tower, so a tall tower costs more to keep up, as PROGRESSION 1.7 assumes. A tall tower deserves a safe spot, a Gingerbread House in front, a Tinker's Shed beside it, or a Library on the road below.
- **Repair all.** One button repairs every damaged and knocked out tower at once. It is all or nothing: if the gold is short, the button is off and says how much more is needed. A player short of gold repairs one tower at a time from its panel and chooses which. Why all or nothing: one tap never leaves the player guessing which towers were mended.
- **Not added to the tower.** A repair is not gold paid into the tower, so refunds do not change (A13). It lowers the level score by its full price (PROGRESSION 2).
- **Nothing repairs by itself.** A build phase repairs nothing on its own (A13's assumption, confirmed).
- **Early calls** skip a build phase, so they skip a chance to repair. A player who calls early with damaged towers takes the bonus and the risk.

### 5.6 Selling a damaged tower

- Sell value = the usual refund (RULES 4.6) less the repair price, never below 0 (A13's assumption, confirmed). That is exactly what repairing and then selling would pay, so the player never needs to repair before selling.
- Example: a Giant Bow (590 paid in earlier build phases) at 40 of 100. Refund 413, repair 142, so it sells for 271.
- A knocked out tower bought in an earlier build phase sells for 30% of what was paid.
- Selling a damaged tower and building it again always costs 30% of what was paid more than repairing it: the sale pays 70% of the price less the repair price, and the new tower costs the full price.

### 5.7 What mends and what protects

| Answer | How | Limits |
|---|---|---|
| Placement | Spots one or two tiles back from the road are out of reach of short attacks | Lobbers, Cragback and Grabblepaws reach further. Leafcloaks punish far towers (7.2) |
| Popping biters fast | A dead Gnawler bites nothing | Burst creatures hurt towers when popped near them |
| Tinker's Shed (9) | Mends damaged towers in reach during waves (6.2) | Never mends a knocked out tower: that needs gold |
| Gingerbread House (10) | Takes single-target attacks first (6.4) | Stomps and bursts hit everything in reach |
| Library (15) | Creatures in its ring cannot hurt towers (6.13) | It does no damage. Bursts outside its ring still land |
| Repairs | Gold between waves | Only in build phases. Tall towers cost more |

### 5.8 Why it is a decision, not a chore

- **Where to build.** A spot beside the road sees more road but takes bites. A spot further back is safe from Gnawlers, not from Lobbers. Each region adds a creature with a different reach or pick rule, so the safe spots move.
- **What to protect.** A cheap Gingerbread House or a short tower in front shields a tall tower behind it. Goldnoses and Grabblepaws go for the most costly tower, so going tall invites them.
- **Prevent or repair.** A Library or a Gingerbread House costs gold up front. Repairs cost gold later. The player picks.
- **Repairs or upgrades.** Each build phase, gold goes to repairs or to upgrades. A tower at 70 of 100 still works fully, so the player may wait.
- **Calls or repairs.** An early call pays a bonus and skips a repair chance.
- **Never a chore.** No repairs during waves. "Repair all" takes one tap. A tower works at full strength until it is knocked out, so a scratch never needs attention. Nothing breaks for good.

### 5.9 On screen

Health always shows by more than color (RULES 9.7).

| Where | What it shows |
|---|---|
| Map, damaged tower | A short health bar above the tower. Its filled length is the health left, so it reads without color. A crack mark on the tower at half health or less. No bar at full health |
| Map, knocked out tower | Drawn dim, with a crack and a ring of stars over it (the knocked out mark). No bar |
| Tower panel, row | "Health" with "60 of 100", or "Knocked out" |
| Tower panel, line when knocked out | "Knocked out. Repair it in the next build phase." |
| Tower panel, button in a build phase | "Repair for 45" |
| Build phase, button beside the call button, when any tower is damaged | "Repair all for 120" |
| Repair or Repair all, too poor | Button off, and "Need 12 more gold." (the existing sentence) |
| Repair during a wave | Button off, and "Repairs wait until the wave is over." |
| Upgrade while knocked out | Button off, and "Repair it first." |
| Sell button | The existing "Sell for 271", with the damaged value |
| Creature panel, rows | "Tower damage" with "5 every 2.0 s", and "Tower reach" with "1.5" |
| Creature card line | Says which tower it picks, for example "Bites the nearest tower." (7.6) |
| Level card, levels with tower damage | One line: "Creatures here can damage towers." |
| How to play, new page "Repairs" | "Some creatures hurt towers. A tower at 0 health is knocked out until repaired." "Repair between waves. It costs more for towers with more gold in them." "A damaged tower sells for less: what it would pay after a repair." |

Sounds: a soft thud when a tower is hit, a deflating sigh when one is knocked out, and a hammer tap and chime on repair (audio engineer). Hits are frequent on later maps, so the hit sound is quiet and limited, as pops are.

## 6. New towers

Sixteen towers, two per region. Each has one job no other tower has. Prices and numbers for tiers 1 to 3 are in full below, in the RULES 5.1 format. Tiers 4 to 6 follow PROGRESSION 4.1: prices by formula and one line on what grows (6.18). The second pass sets their numbers.

| Tower | Id | Its one job | Hits | The right answer for | Weak against |
|---|---|---|---|---|---|
| Firefly Jar | `firefly_jar` | Its hit jumps from creature to creature | Walkers and flyers | Long, close strings of creatures, flocks, hidden and cloaked creatures in a crowd | Lone creatures and bosses, Slippets, armor |
| Tinker's Shed | `tinkers_shed` | Mends damaged towers during waves | Nothing | Steady bites, stomps on towers you cannot move | Knock-outs (it never mends those), levels with no tower damage |
| Lighthouse | `lighthouse` | Hits harder each time it hits the same creature | Walkers and flyers | Big creatures, Wobblers, bosses at middle tiers | Crowds of small creatures, Leafcloaks |
| Gingerbread House | `gingerbread_house` | Draws attacks that pick one tower | Nothing | Gnawlers, Lobbers, Droppers, Goldnoses and Grabblepaws near costly towers | Stomps and bursts, which hit everything |
| Woodpecker Post | `woodpecker_post` | Every hit takes armor away for good | Walkers | Potlids, Kettlehump, armored bosses, and every tower aiming at the same creature | Flyers, Wobblers, crowds without armor |
| Nettle Hut | `nettle_hut` | Stings that hurt a walker over 3 s | Walkers | Wobblers, Fluffles, crowds that walk a long road | Armor, flyers, Slippets |
| Wishing Well | `wishing_well` | Pops in its ring pay more gold | Nothing | The killing ground of a long level | Short levels, leaks, spots where biters reach it |
| Cuckoo Clock | `cuckoo_clock` | Holds walkers in place on a beat | Nothing | Drumkins, Hootlings (a hold is not a slow), gate breakers, bunching walkers for splash | Spread-out walkers, flyers (except Town Clock) |
| Gatehouse | `gatehouse` | Gates near it are hard to break and cannot be climbed | Nothing | Gatecrashers, Old Tusk, Stiltwalkers, Highstep | Levels without breakers or climbers |
| Dovecote | `dovecote` | Reaches the whole map | Walkers and flyers | Leaks near the base, long maps, a safe spot no creature can reach | Its low damage for the gold, Leafcloaks |
| Weather Vane | `weather_vane` | Bends the flight of flyers that pass near it | Nothing | Routing flocks over your anti-air and away from costly towers | Walkers, flyers whose line passes far from it |
| Kite Post | `kite_post` | Hits every flyer in a straight line | Flyers | Flocks flying in file, flight lines a vane has bent toward it | Walkers, flyers that cross its line |
| Library | `library` | Creatures in its ring cannot hurt towers | Nothing | Goldnoses, Grabblepaws, Popthorns, bosses that stomp | Levels with no tower damage. It deals no damage |
| Fox Den | `fox_den` | Hits three times as hard on slowed, held or frightened walkers | Walkers (Leaping Fox: flyers too) | Walkers in a Bell's, Cuckoo's or Scarecrow's ring | Fighting alone, awake creatures |
| Rooster Coop | `rooster_coop` | Sends the walker with the most health in its ring home | Nothing | Wobblers, Fluffles, Shellbacks, any big walker | Swarms of small creatures, bosses (never sent home) |
| Treehouse | `treehouse` | Grows stronger after each wave it ends at full health | Walkers and flyers | Long levels where it is kept safe | Early waves, spots where creatures hurt it |

Why no current tower does these jobs: no tower today chains, mends, builds up on one target, draws attacks, strips armor, hurts over time, makes gold, stops creatures dead, guards gates, reaches the whole map, steers flyers, sweeps the sky in a line, stops attacks, multiplies on a status, removes a creature, or grows over a level.

### 6.1 Firefly Jar

A glass jar of fireflies on a post. Each shot is a spark that jumps from creature to creature. Hits walkers and flyers.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Jumps | Jump reach |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Firefly Jar | `firefly_jar` | 140 | 140 | 6 | 1.0 | 2.5 | 2 | 1.5 |
| 2 | Firefly Jar | `firefly_jar` | 150 | 290 | 9 | 1.0 | 3.0 | 2 | 1.5 |
| 3 | Firefly Swarm | `firefly_swarm` | 230 | 520 | 10 | 1.0 | 3.0 | 4 | 1.5 |
| 3 | Far Flicker | `far_flicker` | 230 | 520 | 11 | 1.0 | 3.0 | 2 | 2.5 |

- It aims by its targeting mode. The spark hits the target, then jumps to the nearest creature it can hit within jump reach of the creature it just hit, and not yet hit by this shot. A tie goes to the lowest spawn number. It stops after its jumps, or when nothing is in jump reach.
- Every jump is a full hit with the same damage: a bubble blocks it (the bubble pops and the spark still jumps on), and armor and fright count as usual (RULES 8.3).
- Jumps are not aimed. They reach hidden and cloaked creatures, but never a Slippet (7.2), a creature out of reach, or a napping one. A jump may land outside the tower's range.
- Firefly Swarm: more jumps, for long crowds. Far Flicker: a bigger spark whose jumps cross the grass between two roads.
- Set in E9.3 (docs/design/TUNING_R9.md): the prices were 120 and 130 and the Far Flicker's damage 18. Seven to nine Jars, with no other attacking tower, earned three stars on four of region 9's levels. When both jumps land, a tier 1 Jar at 120 gave 15 damage a second for each 100 gold, against a Sling Post's 12. At 140 and 150 a full chain gives about a Sling Post's value at tiers 1 and 2 (12.9 and 9.3, against 12 and 9.5), and a short chain less. At 18 the Far Flicker's three hits gave nearly the Swarm's power (54 against 60) on top of its long jumps. At 14 (42) it pays for the long jumps, which are its job.
- Set again in E10-13.3 (docs/design/TUNING_R10_13.md): both paths deal 0.8 times what they did, from 12 and 14 here and from the numbers of 6.18 there. Tiers 1 and 2 keep 6 and 9. Jars with no other attacking tower still earned three stars on 10-1, 10-2 and 11-1, whose waves are mostly crowds, while a lone Sling Post won none of 600 builds on 10-1 and 11-1. Their builds won on long chains of Swarms and Far Flickers, up to tier 5 or 6. With the paths at 0.8 a lone Jar wins one game in 1,200 builds on 10-1 (with 1 life) and none on 11-1, at two seeds each. Every damage times 0.8 did that too, but then region 9's hinted recipe, with the Jar in its turn, lost 9-5 in its first waves and kept 2 lives on 9-6: the first tiers carry region 9. On 10-2 lone Jars and lone Sling Posts still win at a gate placement, so its third star is now "Use no gates." (8.4).
- Look idea: a big lidded jar on a wooden post with warm sparks inside. A cluster of jars as Firefly Swarm, one tall jar on a high pole as Far Flicker. The spark zigzags between creatures.

### 6.2 Tinker's Shed

A small workshop with a crank on the side. Mends damaged towers near it while a wave runs. Deals no damage.

| Tier | Name | Id | Price | Total spent | Mends | Every (s) | Reach | Towers mended |
|---|---|---|---|---|---|---|---|---|
| 1 | Tinker's Shed | `tinkers_shed` | 100 | 100 | 3 | 1.0 | 1.5 | 1 |
| 2 | Tinker's Shed | `tinkers_shed` | 100 | 200 | 5 | 1.0 | 2.0 | 1 |
| 3 | Master Tinker | `master_tinker` | 190 | 390 | 10 | 1.0 | 2.5 | 1 |
| 3 | Patch Crew | `patch_crew` | 190 | 390 | 3 | 1.0 | 2.0 | Every damaged tower in reach |

- Each time its timer runs out, it mends the most hurt working tower whose center is within its reach: the lowest health as a share of its max health. A tie goes to spot order. Never itself, and never a knocked out tower (5.4). Health never goes above max.
- With no damaged tower in reach, its timer waits at 0, so it never saves up mends.
- Two Tinker's Sheds can mend each other.
- It mends only while a wave runs, because no time passes in a build phase (RULES 4.2).
- Master Tinker: fast mending for one precious tower. Patch Crew: a little for everyone, against stomps and bursts.
- Look idea: a small timber shed with a crank wheel, a toolbox and a ladder. A bigger workshop with a chimney as Master Tinker, two sheds joined by a plank as Patch Crew. A tiny hammer spark on the tower it mends.

### 6.3 Lighthouse

A short lighthouse with a warm lamp. Its beam hits harder every time it hits the same creature. Hits walkers and flyers.

| Tier | Name | Id | Price | Total spent | First hit | Reload (s) | Build up per hit | Most build up | Top hit | Range |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Lighthouse | `lighthouse` | 150 | 150 | 3 | 0.5 | 1 | 7 | 10 | 3.0 |
| 2 | Lighthouse | `lighthouse` | 160 | 310 | 4 | 0.5 | 1 | 10 | 14 | 3.5 |
| 3 | Storm Lamp | `storm_lamp` | 280 | 590 | 5 | 0.5 | 2 | 25 | 30 | 3.5 |
| 3 | Sweeping Lamp | `sweeping_lamp` | 280 | 590 | 5 | 0.5 | 1 | 15 | 20 | 3.5 |

- The lamp keeps a build up and the creature it belongs to. When it hits that same creature again, the build up first grows by its step, up to its most. When it hits a different creature, the build up goes back to 0 and now belongs to the new one. Hit damage = first hit + build up.
- Sweeping Lamp: the build up stays when it turns to a new creature. It goes back to 0 when the lamp has hit nothing for 2.0 s.
- A knock-out sets the build up to 0.
- Storm Lamp: a huge build up for long fights. Sweeping Lamp: stays bright from one creature to the next, for a stream of big walkers.
- The Giant Bow keeps the boss column (6.20): the Storm Lamp's top hit loses more to armor and takes 6.5 s to build.
- Look idea: a short white and warm-red lighthouse on a rock, its lamp glowing. A taller tower with a storm glass as Storm Lamp, a turning lamp with two beams as Sweeping Lamp. The beam grows wider as the build up grows, and may brighten too, so it reads by shape.

### 6.4 Gingerbread House

A gingerbread cottage with sugar icing. Creatures that pick one tower to hurt go for it first. Deals no damage.

| Tier | Name | Id | Price | Total spent | Health | Thorns |
|---|---|---|---|---|---|---|
| 1 | Gingerbread House | `gingerbread_house` | 90 | 90 | 300 | none |
| 2 | Gingerbread House | `gingerbread_house` | 90 | 180 | 450 | none |
| 3 | Gingerbread Manor | `gingerbread_manor` | 170 | 350 | 800 | none |
| 3 | Candy Cane Fence | `candy_cane_fence` | 170 | 350 | 450 | 20 |

- Decoy: an attack that picks one tower (the nearest or the most costly, 5.2) takes a working Gingerbread House in its reach first, the nearest one if there are more. A tie goes to spot order. Stomps and bursts hit everything in reach, houses included.
- Thorns: each time an attack hits a Candy Cane Fence, the hit that knocks it out included, the attacker owes 20 damage. What one attacker owes in a tick lands at the start of that tick's towers step (7.5) as one hit of the sum, so a bubble, armor, fright and the cap count once. It is lost if the attacker has left the map, cannot be hit, or is slippery (A13c 15.22). It is not an attacking tower: no Bakery boost, no targeting.
- It is cheap to repair, because repairs follow the gold in it: a knocked out tier 1 house costs 36.
- Offered only on levels with tower damage (8.2).
- Gingerbread Manor: soaks far more. Candy Cane Fence: makes every bite cost the biter.
- Look idea: a small gingerbread cottage with white icing on the roof edges and gumdrop buttons. A two-floor house as Manor, the cottage ringed by a candy cane fence as Candy Cane Fence. It must not read as a Bramble Cottage: icing and gumdrops, no thorns.

### 6.5 Woodpecker Post

A tall post with a birdhouse and a busy woodpecker. Each peck takes armor away for good. Cannot hit flyers.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Armor taken per hit | Targets |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Woodpecker Post | `woodpecker_post` | 110 | 110 | 4 | 0.5 | 2.5 | 1 | 1 |
| 2 | Woodpecker Post | `woodpecker_post` | 120 | 230 | 5 | 0.4 | 3.0 | 1 | 1 |
| 3 | Ironbeak | `ironbeak` | 220 | 450 | 8 | 0.4 | 3.0 | 2 | 1 |
| 3 | Twin Beaks | `twin_beaks` | 220 | 450 | 5 | 0.4 | 3.0 | 1 | 2 |

- Each hit that is not blocked by a bubble takes armor away after the damage: the creature's armor goes down by the number in the table, for the rest of its life, never below 0.
- A creature's armor = its own armor, plus a Potlid's or Kettlehump's lend (7.2), less all pecks taken, never below 0. So pecks also cancel lent armor.
- It aims at walkers with armor left first, in its mode's order. With none in range, it aims by its mode.
- Ironbeak: strips armor twice as fast, for Kettlehump. Twin Beaks: strips two walkers at once, for a Potlid's crowd.
- Look idea: a tall wooden post with a round birdhouse near the top and a woodpecker clinging to it. A metal-capped beak as Ironbeak, two birds as Twin Beaks. Small wood chips fly on each peck, and the pecked creature shows a notched shield mark.

### 6.6 Nettle Hut

A low hut thatched with nettles. Its hit leaves a sting that hurts over 3 s. Cannot hit flyers.

| Tier | Name | Id | Price | Total spent | Hit damage | Reload (s) | Range | Sting per tick | Sting length (s) | Splash |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Nettle Hut | `nettle_hut` | 120 | 120 | 2 | 1.0 | 2.5 | 2 | 3.0 | none |
| 2 | Nettle Hut | `nettle_hut` | 130 | 250 | 3 | 1.0 | 3.0 | 3 | 3.0 | none |
| 3 | Great Nettle | `great_nettle` | 230 | 480 | 4 | 1.0 | 3.0 | 7 | 3.0 | none |
| 3 | Nettle Patch | `nettle_patch` | 230 | 480 | 4 | 1.0 | 3.0 | 3 | 3.0 | 1.0 |

- A hit that is not blocked by a bubble leaves a sting. A sting ticks every 0.5 s for its length, 6 ticks, starting 0.5 s after the hit. Each tick does its damage less armor, at least 1, with fright added (RULES 8.3). Ticks never pop a bubble: a creature with its bubble up still takes them.
- One sting per creature. A stronger sting replaces it. An equal one keeps the longer time left. A weaker one changes nothing.
- It aims at walkers that are not stung first, in its mode's order.
- Nettle Patch: every walker within 1.0 of the target takes the hit and the sting, as splash (RULES 8.4).
- The Bakery's damage bonus adds to the hit, not to the ticks. A rate boost makes it fire more often.
- Great Nettle: a much stronger sting for Wobblers and Fluffles. Nettle Patch: stings a crowd.
- Look idea: a low round hut whose thatch is broad, toothed nettle leaves, with two round puffs of smoke. A tall nettle crown as Great Nettle, a ring of nettle clumps as Nettle Patch. It must not read as a Bramble Cottage: broad soft leaves, no thorny tangle. A stung creature shows small pin marks.

### 6.7 Wishing Well

A stone well with a little roof. Creatures popped in its ring pay more gold. Deals no damage.

| Tier | Name | Id | Price | Total spent | Extra gold | Ring |
|---|---|---|---|---|---|---|
| 1 | Wishing Well | `wishing_well` | 100 | 100 | 20% | 2.0 |
| 2 | Wishing Well | `wishing_well` | 100 | 200 | 30% | 2.5 |
| 3 | Golden Well | `golden_well` | 190 | 390 | 50% | 2.5 |
| 3 | Deep Well | `deep_well` | 190 | 390 | 30% | 3.5 |

- When a tower pops a creature whose center is within a working Well's ring, the bounty paid grows by the Well's percent of it, rounded down. That is an exception to RULES 2, which rounds other percent changes to gold half up: a Well never pays extra gold that its percent does not earn. Wells never add up: the best one counts.
- Only pops pay. A creature that reaches the base, or is sent home by a Rooster Coop, pays nothing.
- The Well counts the bounty after run cards (Fat Bounties).
- Golden Well: the most gold for the busiest spot. Deep Well: a wide ring for a long stretch.
- Look idea: a round stone well with a little shingled roof and a bucket on a rope. A gilded roof as Golden Well, a wider well with two buckets as Deep Well. Small coins sparkle up from pops in its ring.

### 6.8 Cuckoo Clock

A carved clock on a post with a little door. On the hour, the cuckoo pops out and walkers in its ring stand still for a moment. Deals no damage.

| Tier | Name | Id | Price | Total spent | Every (s) | Hold (s) | Ring | Affects |
|---|---|---|---|---|---|---|---|---|
| 1 | Cuckoo Clock | `cuckoo_clock` | 110 | 110 | 4.0 | 0.5 | 2.0 | Walkers |
| 2 | Cuckoo Clock | `cuckoo_clock` | 110 | 220 | 4.0 | 0.75 | 2.5 | Walkers |
| 3 | Grandfather Clock | `grandfather_clock` | 200 | 420 | 5.0 | 1.25 | 2.5 | Walkers |
| 3 | Town Clock | `town_clock` | 200 | 420 | 3.0 | 0.75 | 3.0 | Walkers and flyers |

- When its timer runs out and at least one creature it can hold is in its ring, it chimes: every such creature is held for the hold time. Then its timer starts again. With nothing to hold, its timer waits at 0.
- A held creature does not move. Its attack timer and gate breaking stop (5.2). It can still be hit.
- A creature can be held only by one hold at a time, and not again until 2.0 s after its hold ends, by any clock. So two clocks never hold a creature for good.
- Bosses are held half as long, rounded down to a multiple of 50 ms.
- A hold is not a slow. It takes no slow slot, and a wake (RULES 6.2, Hootling) does not end it. The Fox Den counts it (6.14).
- Held creatures bunch up, because those behind keep walking until they enter the ring. Splash and lines love that.
- Grandfather Clock: long holds. Town Clock: frequent holds over a wide ring, flyers too.
- Look idea: a carved wooden clock on a post with a small door above the face. A tall case clock as Grandfather Clock, a small clock tower as Town Clock. A held creature shows a small clock face mark, a shape, not a color.

### 6.9 Gatehouse

A small stone gatehouse. Gates near it are much harder to break, and climbers cannot step over them. Deals no damage.

| Tier | Name | Id | Price | Total spent | Break time | Reach |
|---|---|---|---|---|---|---|
| 1 | Gatehouse | `gatehouse` | 100 | 100 | 2 times | 1.5 |
| 2 | Gatehouse | `gatehouse` | 100 | 200 | 2.5 times | 2.0 |
| 3 | Stone Gatehouse | `stone_gatehouse` | 190 | 390 | 4 times | 2.0 |
| 3 | Barbican | `barbican` | 190 | 390 | 3 times | 3.5 |

- A closed gate whose socket center is within a working Gatehouse's reach is sturdy. Breaking it takes the time in the table times the usual: a Gatecrasher's 4.0 s becomes 8.0 s at 2 times. Sturdy gates never add up: the best Gatehouse counts.
- Climbers (Stiltwalker, Highstep, 7.2) cannot climb a sturdy gate. They break it instead, as a Gatecrasher does (RULES 7.7), in 4.0 s times the Gatehouse's number for a Stiltwalker and 2.0 s times it for Highstep.
- Breaking runs at the usual rate divided by the number, and slows still apply (RULES 7.7). If the Gatehouse is knocked out or sold mid-break, the rate goes back to usual at once, and the progress so far stays.
- A sturdy gate shows square stone pillars at the foot of both gate posts, on the map in every phase. The dashed line of breakers and climbers shows a crack icon on a gate they will break (RULES 7.5) and a climb icon, an arched arrow hopping over the gate, on a gate they will climb.
- Offered only on levels whose waves bring breakers or climbers (8.2).
- Stone Gatehouse: the toughest gate. Barbican: guards gates far apart.
- Look idea: a small stone gatehouse with an arched door and a flag. Thick buttressed walls as Stone Gatehouse, twin round towers as Barbican.

### 6.10 Dovecote

A round dovecote on a pole. Its doves fly to any creature on the map. Hits walkers and flyers.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Targets |
|---|---|---|---|---|---|---|---|---|
| 1 | Dovecote | `dovecote` | 140 | 140 | 13 | 2.0 | Whole map | 1 |
| 2 | Dovecote | `dovecote` | 150 | 290 | 22 | 2.0 | Whole map | 1 |
| 3 | Royal Dovecote | `royal_dovecote` | 260 | 550 | 54 | 2.5 | Whole map | 1 |
| 3 | Dove Flock | `dove_flock` | 260 | 550 | 19 | 2.0 | Whole map | 3 |

- Every creature on the map that a tower could aim at is in its range. Its targeting modes work as usual. A hidden creature cannot be aimed at, and a Leafcloak only from within 2.0 (7.2), so the Dovecote rarely hits Leafcloaks.
- Its doves land at once, like every attack (RULES 8.1).
- It can stand on any spot, so it can stand where no creature can reach it (5.8). It pays for that with low damage for its price: about 40% of other attackers (6.20).
- Set in E10-13.3 (docs/design/TUNING_R10_13.md): every damage times 0.6, from 22, 36, 90 and 32 here and from the numbers of 6.18 there. At 60 to 70% of other attackers it was the better buy on every map of 13-4 to 13-6: each Dovecote fires at every creature for its whole walk, where another tower fires only while a creature passes it. It was in every three-star build the bots found there, and with no other attacking tower it earned three stars on all three levels with all 20 lives.
- No range ring is drawn. The panel's range row says "Whole map".
- Royal Dovecote: one big hit, for leaks near the base. Dove Flock: three doves, for a long map with creatures everywhere.
- Look idea: a round white dovecote with many little doors on a pole. A crowned roof as Royal Dovecote, a wider cote with more doors as Dove Flock. A dove's flight is a quick soft streak across the map.

### 6.11 Weather Vane

A tall pole with a turning arrow. Flyers whose straight line passes near it turn to fly over it, then on to the base. Deals no damage.

| Tier | Name | Id | Price | Total spent | Reach | Hover (s) |
|---|---|---|---|---|---|---|
| 1 | Weather Vane | `weather_vane` | 100 | 100 | 2.0 | none |
| 2 | Weather Vane | `weather_vane` | 100 | 200 | 2.5 | none |
| 3 | Tall Vane | `tall_vane` | 190 | 390 | 3.5 | none |
| 3 | Whirling Vane | `whirling_vane` | 190 | 390 | 2.5 | 1.5 |

- When a flyer appears (from an entrance, a release or a summon), its flight line is fixed: the straight line from where it appears to the base. If that line passes within a working vane's reach of the vane's center, the line becomes two straight legs: to the vane's center, then to the base. If several vanes qualify, the first one along the line bends it (the one whose nearest point on the line comes first; a tie goes to spot order). Only one vane bends each flyer.
- The line is fixed for the flyer's life. A vane built, sold or knocked out later does not change flyers already flying.
- Whirling Vane: a flyer it bent hovers over its center for 1.5 s (bosses 0.75 s), then flies on. Hovering counts as held (6.8): it does not move, its attack timer stops, and the Fox Den counts it.
- For targeting, a bent flyer's distance to the base is the length of its line left: to the vane, then to the base (RULES 8.2).
- Lured flyers (Moth Lantern) keep their line and fly it low.
- In every build phase, the dotted flyer lines (RULES 7.5) show the bends of the vanes already built.
- Tall Vane: catches flight lines from far away. Whirling Vane: holds flyers over a killing ground.
- Look idea: a tall pole with a turning arrow with a swallowtail tail. Never a rooster (the Rooster Coop has the rooster) and never a crescent (the Lullaby Bell, the stumps and the napping mark have it). A taller pole as Tall Vane, a spinning pinwheel as Whirling Vane.

### 6.12 Kite Post

A post with a kite on a long string. Its kite sweeps a straight line, and every flyer in it is hit. Cannot hit walkers.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Line width |
|---|---|---|---|---|---|---|---|---|
| 1 | Kite Post | `kite_post` | 120 | 120 | 10 | 2.0 | 3.0 | 0.8 |
| 2 | Kite Post | `kite_post` | 130 | 250 | 18 | 2.0 | 3.5 | 0.8 |
| 3 | Box Kite | `box_kite` | 240 | 490 | 45 | 2.5 | 4.0 | 1.0 |
| 3 | Kite Train | `kite_train` | 240 | 490 | 16 | 1.0 | 3.5 | 0.8 |

- The Snow Fort's line (RULES 5.14), for flyers: it aims at a flyer in range by its mode, and every flyer, low or not, whose center is within half the line width of the segment from the post through the target, out to its range, is hit.
- A vane-bent flight line that runs toward or away from the post puts a whole flock in one sweep.
- Box Kite: one big wide sweep, for Squallwing and Dusk Moths. Kite Train: quick sweeps, for Dartlings and Flitters.
- Look idea: a wooden post with a diamond kite high on a string. A box kite as Box Kite, a string of small kites as Kite Train. The sweep is a quick ribbon along the line.

### 6.13 Library

A small stone library with a book over the door. The librarian hushes every creature in its ring, and a hushed creature cannot hurt towers. Deals no damage.

| Tier | Name | Id | Price | Total spent | Ring | Affects |
|---|---|---|---|---|---|---|
| 1 | Library | `library` | 110 | 110 | 2.0 | Walkers |
| 2 | Library | `library` | 110 | 220 | 2.5 | Walkers |
| 3 | Archive | `archive` | 200 | 420 | 3.5 | Walkers |
| 3 | Rooftop Library | `rooftop_library` | 200 | 420 | 3.0 | Walkers and flyers |

- Every tick, each creature of the right kind in its ring is hushed, with 1.0 s left, so the hush lingers 1.0 s after it leaves the ring, as a Bell's slow does.
- A hushed creature cannot bite, throw, drop, stomp or grab: an attack that comes due is lost (5.2). A hushed creature that is popped does not burst.
- Hushing does nothing else. Hushed creatures still move, break gates, heal and summon. Why: a hush that stopped gate breaking could leave a creature waiting at a gate forever.
- Bosses are hushed too.
- Archive: a long quiet stretch. Rooftop Library: hushes Droppers and Squallwing too.
- Look idea: a small stone library with tall windows and a book carved over the door. A wider building with stacked book towers as Archive, a reading balcony on the roof as Rooftop Library. A hushed creature shows a crossed out speech bubble, with no letters.

### 6.14 Fox Den

A cozy den under a mossy mound with a round door. The fox pounces on walkers that are slowed, held or frightened, and hits them three times as hard. Cannot hit flyers, except as Leaping Fox.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Against slowed, held or frightened | Hits |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Fox Den | `fox_den` | 130 | 130 | 8 | 1.0 | 2.5 | 3 times | Walkers |
| 2 | Fox Den | `fox_den` | 130 | 260 | 11 | 1.0 | 3.0 | 3 times | Walkers |
| 3 | Silver Fox | `silver_fox` | 240 | 500 | 20 | 1.0 | 3.0 | 3 times | Walkers |
| 3 | Leaping Fox | `leaping_fox` | 240 | 500 | 12 | 1.0 | 3.0 | 3 times | Walkers and flyers |

- Against a creature that is slowed (RULES 8.5), held or hovering (6.8, 6.11) or frightened (RULES 5.13) when the hit lands, hit damage is three times the usual, before armor: (damage + Bakery bonus + card bonus) times 3, then armor, then fright (RULES 8.3).
- It aims at creatures that are slowed, held or frightened first, in its mode's order. With none in range, it aims by its mode.
- Stepping stones are not a slow (4.5). A hush is not a hold.
- Silver Fox: hits much harder. Leaping Fox: reaches flyers, which a Town Clock holds, a Whirling Vane hovers, or a Crow Keeper frightens.
- Look idea: a mossy mound with a round wooden door, a fox tail curled at the entrance. A silver grey fox as Silver Fox, a fox on a tall rock as Leaping Fox. A pounce is a quick orange streak.

### 6.15 Rooster Coop

A red-roofed coop with a proud rooster. When it crows, the walker with the most health in its ring runs home. Deals no damage.

| Tier | Name | Id | Price | Total spent | Every (s) | Walkers sent home | Ring |
|---|---|---|---|---|---|---|---|
| 1 | Rooster Coop | `rooster_coop` | 150 | 150 | 20.0 | 1 | 2.0 |
| 2 | Rooster Coop | `rooster_coop` | 150 | 300 | 15.0 | 1 | 2.5 |
| 3 | Loud Rooster | `loud_rooster` | 280 | 580 | 10.0 | 1 | 2.5 |
| 3 | Dawn Chorus | `dawn_chorus` | 280 | 580 | 15.0 | 2 | 3.0 |

- When its timer runs out and a walker it can send is in its ring, it crows: the walker with the most health left goes home. A tie goes to the lowest spawn number. Dawn Chorus sends the two with the most. With none in its ring, its timer waits at 0.
- Going home: the creature leaves the map at once. It pays no bounty, costs no lives, does not burst, release or split, and counts as gone for the wave.
- Never a boss. Never a creature out of reach or napping. Hidden, cloaked and slippery walkers can be sent: crowing is not a hit.
- Why it is fair: it costs the bounty of every creature it sends, and a swarm of small walkers makes it nearly useless.
- Loud Rooster: crows twice as often. Dawn Chorus: two at once, from a wider ring.
- Look idea: a small coop with a warm red roof and a rooster on the ridge. A bigger rooster with a tall comb as Loud Rooster, three roosters on the ridge as Dawn Chorus. The sent creature hops away with a puff, never hurt.

### 6.16 Treehouse

A treehouse in a young oak. It throws acorns, and it grows stronger after every wave it ends at full health. Hits walkers and flyers.

| Tier | Name | Id | Price | Total spent | Damage | Reload (s) | Range | Growth per wave | Most growth |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Treehouse | `treehouse` | 140 | 140 | 16 | 1.5 | 3.0 | 10% | 50% |
| 2 | Treehouse | `treehouse` | 150 | 290 | 26 | 1.5 | 3.5 | 10% | 50% |
| 3 | Mighty Oak | `mighty_oak` | 260 | 550 | 38 | 1.5 | 3.5 | 10% | 100% |
| 3 | Acorn Storm | `acorn_storm` | 260 | 550 | 13 | 0.5 | 3.5 | 10% | 50% |

- When a wave is cleared (RULES 4.1) and the Treehouse is at full health and not knocked out, its growth goes up by 10, to its most.
- Its damage is its tier's damage times (100 + growth) / 100, rounded half up. Run card changes come first, the Bakery bonus after.
- An upgrade keeps the growth. A knock-out sets it to 0. Selling loses it.
- On a level or run with no tower damage, it grows after every wave.
- The tower panel shows a row "Growth" with "30% of 50%".
- Mighty Oak: grows twice as far. Acorn Storm: three times the throws.
- Look idea: a small plank treehouse with a rope ladder in a young oak. A great broad oak as Mighty Oak, baskets of acorns on every branch as Acorn Storm. Acorns appear in the crown, one per growth step.

### 6.17 Rules for all sixteen

- Attacking towers: Firefly Jar, Lighthouse, Woodpecker Post, Nettle Hut, Dovecote, Kite Post, Fox Den and Treehouse. Reload timers, Bakery boosts, run perks, targeting modes and the tick order work as RULES 5.2 and 8 say.
- Support towers: Tinker's Shed, Gingerbread House, Wishing Well, Cuckoo Clock, Gatehouse, Weather Vane, Library and Rooster Coop. No reload, no targeting. Bakeries never boost them, and they never boost anything.
- Every new hit is a hit: chain jumps, Kite lines, Dovecote doves, Candy Cane thorns. A bubble blocks one, armor counts, a fright adds (RULES 8.3). Sting ticks are the one exception: they never pop a bubble (6.6).
- Ring towers with a beat (Tinker's Shed, Cuckoo Clock, Rooster Coop) wait at 0 when nothing in reach can be affected, as the Bramble Cottage does.
- Every tower has 100 health at every tier, except the Gingerbread House (5.3).
- Hilltops add 0.5 to their reach numbers (4.4).
- Prices are multiples of 10. Refunds, upgrades and the before and after numbers follow RULES 4.6 and 9.5.
- Run perks (11.2) use the existing `tower_add` stats: damage, reload_ms, reach and targets. The Gingerbread House's perk adds health, a new stat (14.1).

### 6.18 Tiers 4 to 6

PROGRESSION 4.1: tier 4 costs 1.25 times the path's tier 3 price, tier 5 1.5 times, tier 6 2 times, each rounded to the nearest 10 (a 5 rounds up). An attacking path's main number grows to about 1.45, 1.9 and 2.5 times its tier 3 value. A support path's grows to about 1.25, 1.5 and 1.75 times. Reach grows at most 0.5 tiles, in one step, usually at tier 5 (PROGRESSION 1.5). The second pass sets the exact numbers.

| Path | Tier 4, 5, 6 prices | Main number | What grows |
|---|---|---|---|
| Firefly Swarm | 290, 350, 460 | Damage | Damage, 10 to 11, 11, 16, with a fifth jump and reach 3.5 at tier 5: power 1.1, 1.3 and 1.9 times tier 3's. Set in E9.3, not about 17, 23, 30, and not the balance report's 19 and 25 either: the Jar's paths grow slower than other attackers' (PROGRESSION 1.4). At 15 for tier 5, a lone Jar build still earned three stars on 9-4 with all 20 lives. Even at 14 one did, until 9-4's last wave grew (2.9). E10-13.3 took both paths' damage times 0.8 (6.1): these were 12 to 14, 14, 20 |
| Far Flicker | 290, 350, 460 | Damage | Damage, 11 to 13, 17, 22, with reach 3.5 and jump reach 3.0 at tier 5: 1.18, 1.55 and 2.0 times. Set in E9.3, not about 26, 34, 45, for the same reason, and times 0.8 in E10-13.3: they were 14 to 16, 21, 28 |
| Master Tinker | 240, 290, 380 | Mends | Mends, 10 to 15, 19, 23 a second. Set in E9.3, not about 12, 15, 18: it mends one tower a second, so its mends grow like an attacker's damage, not a support's. At 12, 15, 18 a Patch Crew of the same tier mended more in all once three or four towers were hurt, and the bots almost never built a Master Tinker (12 of 400 three-star builds at tier 6). Now it takes four or five. Tier 6's 23 stays just below what one Rumblefoot stomp deals to four towers in a second (24), as the note below asks |
| Patch Crew | 240, 290, 380 | Mends | Mends for each tower, 3 to 4, 4, 5. Reach 2.5 at tier 5. Corrected in E9.1 from 4, 5, 5, which left tier 6 changing no number for 380 gold. Tier 5 now takes the reach step alone, and tier 6 ends where it did |
| Storm Lamp | 350, 420, 560 | Top hit | Top hit, 30 to 43, 56, 75, through a bigger step and most: first hit 6, 7, 8; step 3, 4, 5; most 37, 49, 67. Set in E10.1 at 56, not 57: two hits a second of 57 pass the tier 5 Giant Bow (114 against 113 damage a second), and the Giant Bow keeps the boss column (6.3). Tier 6 ties it on a boss with no armor, as tier 3 does |
| Sweeping Lamp | 350, 420, 560 | Top hit | Top hit, 20 to 29, 38, 50: first hit 6, 7, 8; step 2, 2, 3; most 23, 31, 42. Keep time 2.0 s at every tier |
| Gingerbread Manor | 210, 260, 340 | Health | Health, 800 to 1000, 1200, 1400 |
| Candy Cane Fence | 210, 260, 340 | Thorns | Thorns grow like an attacker, 20 to about 29, 38, 50. Health like a support, 450 to about 560, 680, 790 |
| Ironbeak | 280, 330, 440 | Damage | Damage, 8 to about 12, 15, 20. Takes 3 armor a hit at tier 5 |
| Twin Beaks | 280, 330, 440 | Damage | Damage, 5 to 7, 7, 8, with a third target at tier 5: power 1.4, 2.1 and 2.4 times tier 3's. Set in E10-13.3, not 10 and 13: with the third target those gave 3.0 and 3.9 times, and tier 5 the most value per gold of any tier 5 path (docs/design/TUNING_R10_13.md) |
| Great Nettle | 290, 350, 460 | Sting | Sting per tick, 7 to about 10, 13, 18 |
| Nettle Patch | 290, 350, 460 | Sting | Sting per tick, 3 to about 4, 6, 8. Splash 1.5 at tier 5 |
| Golden Well | 240, 290, 380 | Extra gold | Extra gold, 50% to 55%, 60%, 70%. Slower than a support, because gold compounds (an exception to PROGRESSION 4.1 step 4, accepted by the DM on 2026-12-03) |
| Deep Well | 240, 290, 380 | Extra gold | Extra gold, 30% to 35%, 40%, 45%. Ring 4.0 at tier 5 |
| Grandfather Clock | 250, 300, 400 | Hold | Hold, 1.25 s to about 1.55, 1.9, 2.2 s |
| Town Clock | 250, 300, 400 | Hold | Hold, 0.75 s to about 0.95, 1.1, 1.3 s. Ring 3.5 at tier 5 |
| Stone Gatehouse | 240, 290, 380 | Break time | 4 times to 5, 6, 7 times |
| Barbican | 240, 290, 380 | Break time | 3 times to about 3.75, 4.5, 5.25 times. Reach 4.0 at tier 5 |
| Royal Dovecote | 330, 390, 520 | Damage | Damage, 54 to 78, 102, 135. Times 0.6 in E10-13.3 (6.10): they were 90 to about 130, 170, 225 |
| Dove Flock | 330, 390, 520 | Damage | Damage, 19 to 28, 37, 48. Targets stay 3, the limit (PROGRESSION 4.4). Times 0.6 in E10-13.3: they were 32 to about 46, 61, 80 |
| Tall Vane | 240, 290, 380 | Reach | Reach, 3.5 to 4.0, 4.5, 5.0. Reach is this path's whole job, so it grows past PROGRESSION's 0.5 (an exception to PROGRESSION 4.1 step 6, accepted by the DM on 2026-12-03) |
| Whirling Vane | 240, 290, 380 | Hover | Hover, 1.5 s to about 1.9, 2.25, 2.6 s |
| Box Kite | 300, 360, 480 | Damage | Damage, 45 to about 65, 86, 113 |
| Kite Train | 300, 360, 480 | Damage | Damage, 16 to about 23, 30, 40 |
| Archive | 250, 300, 400 | Linger | The hush lingers 1.0 s to about 1.25, 1.5, 1.75 s. Ring 4.0 at tier 5 |
| Rooftop Library | 250, 300, 400 | Linger | Linger as Archive. Ring 3.5 at tier 5 |
| Silver Fox | 300, 360, 480 | Damage | Damage, 20 to about 29, 38, 50 |
| Leaping Fox | 300, 360, 480 | Damage | Damage, 12 to about 17, 23, 30 |
| Loud Rooster | 350, 420, 560 | Beat | Crows 1.25, 1.5, 1.75 times as often: every 8.0, 6.65, 5.7 s. Ring stays 2.5 |
| Dawn Chorus | 350, 420, 560 | Beat | Crows every 12.0, 10.0, 8.55 s. Three walkers at tier 6. Ring stays 3.0 |
| Mighty Oak | 330, 390, 520 | Damage | Damage, 38 to about 55, 72, 95. Most growth stays 100% |
| Acorn Storm | 330, 390, 520 | Damage | Damage, 13 to about 19, 25, 33 |

The Tinker's Shed's growth is checked by the bots against tower damage, not damage dealt: mends per second should stay below what one boss stomp deals per second to the towers in its reach, so repairs stay part of the game.

### 6.19 One-line tower cards (RULES 5.9 format)

| Tower or path | Line |
|---|---|
| Firefly Jar | Its spark jumps from creature to creature. Hits walkers and flyers. |
| Tinker's Shed | Mends damaged towers near it during waves. Deals no damage. |
| Lighthouse | Hits harder each time it hits the same creature. Hits walkers and flyers. |
| Gingerbread House | Creatures that pick one tower to hurt go for it first. Deals no damage. |
| Woodpecker Post | Each peck takes 1 armor away for good. Can't hit flyers. |
| Nettle Hut | Its sting hurts a walker over 3 s. Armor blunts each sting. Can't hit flyers. |
| Wishing Well | Creatures popped in its ring pay 20% more gold. Deals no damage. |
| Cuckoo Clock | Every 4 s, walkers in its ring stand still for a moment. Deals no damage. |
| Gatehouse | Gates near it take twice as long to break, and climbers must break them. |
| Dovecote | Its doves reach anywhere on the map. Hits walkers and flyers. |
| Weather Vane | Flyers that pass near it turn to fly over it. Deals no damage. |
| Kite Post | Its kite sweeps a straight line. Every flyer in it is hit. Can't hit walkers. |
| Library | Creatures in its ring can't hurt towers. Deals no damage. |
| Fox Den | Hits three times as hard on slowed, held or frightened walkers. |
| Rooster Coop | Now and then, sends the biggest walker in its ring home. No gold for it. |
| Treehouse | Grows 10% stronger after each wave it ends at full health, up to 50%. |
| Firefly Swarm | Its spark jumps four times. |
| Far Flicker | A bigger spark that jumps further, even across the grass. |
| Master Tinker | Mends faster and reaches further. |
| Patch Crew | Mends every damaged tower in reach at once. |
| Storm Lamp | Builds up much bigger hits on one creature. |
| Sweeping Lamp | Keeps its build up when it turns to the next creature. |
| Gingerbread Manor | A much tougher house. |
| Candy Cane Fence | Pokes every creature that attacks it. |
| Ironbeak | Each peck takes 2 armor away. |
| Twin Beaks | Pecks two walkers at once. |
| Great Nettle | A much stronger sting. |
| Nettle Patch | Stings every walker near its target. |
| Golden Well | Pops in its ring pay 50% more gold. |
| Deep Well | A much wider ring. |
| Grandfather Clock | Holds walkers much longer. |
| Town Clock | Chimes more often over a wider ring, and holds flyers too. |
| Stone Gatehouse | Gates near it take four times as long to break. |
| Barbican | Guards gates much further away. |
| Royal Dovecote | One big hit. |
| Dove Flock | Hits three creatures at once. |
| Tall Vane | Catches flyers from much further away. |
| Whirling Vane | Flyers circle over it for a moment before flying on. |
| Box Kite | One big, wide sweep. |
| Kite Train | Quick sweeps, twice as often. |
| Archive | A much wider ring. |
| Rooftop Library | A wider ring that hushes flyers too. |
| Silver Fox | Hits much harder. |
| Leaping Fox | Hits flyers too. |
| Loud Rooster | Crows twice as often. |
| Dawn Chorus | Sends two walkers home at once, from a wider ring. |
| Mighty Oak | Grows up to twice as strong. |
| Acorn Storm | Throws acorns three times as often. |

Plurals, for "Build no ...": Firefly Jars, Tinker's Sheds, Lighthouses, Gingerbread Houses, Woodpecker Posts, Nettle Huts, Wishing Wells, Cuckoo Clocks, Gatehouses, Dovecotes, Weather Vanes, Kite Posts, Libraries, Fox Dens, Rooster Coops, Treehouses.

### 6.20 Why no tower is best everywhere (RULES 5.10)

The same rough model as RULES 5.10: useful damage per second for every 100 gold, tier 1, strength 100, a steady stream of one creature, with overkill counted. The boss column is one huge target with armor 4. Sling Post and Longbow Loft are the yardsticks.

| Tower | Note | Scamp | Pip | Skitter | Shellback | Boss, armor 4 |
|---|---|---|---|---|---|---|
| Sling Post | RULES 5.10 | 11.4 | 10.5 | 12.0 | 4.0 | 4.0 |
| Longbow Loft | RULES 5.10 | 10.7 | 5.6 | 8.0 | 8.0 | 9.6 |
| Firefly Jar | one target, at 140 (E9.3) | 4.1 | 3.8 | 4.3 | 1.4 | 1.4 |
| Firefly Jar | both jumps land, at 140 | 12.2 | 11.3 | 12.9 | 4.3 | 1.4 |
| Lighthouse | | 7.6 | 5.6 | 6.7 | 6.0 | 8.0 |
| Woodpecker Post | alone | 7.3 | 6.4 | 6.8 | 6.5 | 7.3 once armor is gone |
| Nettle Hut | always a fresh walker to sting | 11.1 | 8.8 | 8.3 | 5.8 | 2.5 |
| Dovecote | damage 13 (E10-13.3) | 3.6 | 3.8 | 3.6 | 3.2 | 3.2 |
| Fox Den | alone | 6.2 | 5.4 | 5.8 | 3.0 | 3.1 |
| Fox Den | target slowed, held or frightened | 15.4 | 16.2 | 11.5 | 13.8 | 15.4 |
| Treehouse | no growth | 6.3 | 5.0 | 7.1 | 5.4 | 5.7 |
| Treehouse | 50% growth | 9.5 | 10.0 | 7.1 | 8.6 | 9.5 |

The Kite Post against a stream of Flitters gives 4.2 for one flyer per sweep, against the Firework Tower's 9.1. A sweep that catches three flyers in file gives 12.6.

What the table shows:

- Alone, in a plain placement, no new attacker tops a column. Each needs the map read right or a partner: the Firefly Jar a close string, the Fox Den a slow, hold or fright, the Woodpecker other towers on the same target, the Treehouse safety.
- The paired Fox Den tops the Shellback and boss columns, but needs a Bell, Cuckoo Clock or Scarecrow, which costs gold and a spot. Counting a Bell's 90 gold shared by two Fox Dens, a pair still leads against armor, which is the reward for pairing.
- Among towers alone, the Giant Bow keeps the boss column at tier 3: about 10.2 against armor 4, which its arrows pierce, where the Storm Lamp gives about 8.8, the Silver Fox about 3.2, and a fully grown Mighty Oak about 8.7. A Silver Fox with a Bell beside it gives 11.2, or about 9.5 counting the Bell's 90 gold. That is the Fox's reward for pairing, and it never works alone.
- The Dovecote is weak per gold everywhere: about a third of the Sling Post against small creatures and 40% of the Longbow Loft against armor. It was 60 to 70% of the others until E10-13.3 (6.10). It pays for reaching the whole map and for standing where nothing bites it: on a real map every Dovecote fires at every creature for its whole walk.
- The Nettle Hut matches the Sling Post on Scamps at tier 1, but only with a fresh walker to sting each second. Against armor its ticks shrink to 1.
- The supports (Tinker's Shed, Gingerbread House, Wishing Well, Cuckoo Clock, Gatehouse, Weather Vane, Library, Rooster Coop) deal no damage. Like the Bell and the Bakery, the bots judge them on real maps (12).

### 6.21 Pairs players can discover (RULES 5.11 additions)

| Pair | Why it works |
|---|---|
| Woodpecker Post and Sling Post Quickshot | Pecks take the armor off, and many small hits do their full damage again. |
| Woodpecker Post and Nettle Hut | Stings lose armor on every tick. Pecked creatures take them whole. |
| Fox Den and Lullaby Bell | Every slowed walker takes triple damage. |
| Fox Den and Cuckoo Clock | The clock holds a crowd, the fox pounces on each of them. |
| Fox Den and Scarecrow | Triple damage, then the fright adds its percent on top. |
| Cuckoo Clock and Pumpkin Catapult | Held walkers bunch up for the splash. |
| Cuckoo Clock and Snow Fort | A held column lines up for the snowball. |
| Weather Vane and Kite Post | The vane bends a flock into a line that runs down the kite's sweep. |
| Weather Vane and Moth Lantern | Bend the flock over the lantern, and the ground towers below take their turn. |
| Whirling Vane and Leaping Fox | Hovering flyers count as held: triple damage in the sky. |
| Gingerbread House and a tall tower | The house in front takes the bites meant for the costly tower behind it. |
| Tinker's Shed and Treehouse | Mended back to full before the wave ends, the Treehouse keeps growing. |
| Library and Wishing Well | The Well wants pops near the road, where biters are. The Library makes that safe. |
| Lighthouse and Lullaby Bell | A slow keeps a big creature in the beam longer, so the build up climbs. |
| Firefly Jar and Cuckoo Clock | Held walkers bunch inside one jump of each other. |
| Gatehouse and Snow Fort or Bramble Cottage | A breaker stuck at a sturdy gate stands still in the line or the ring. |
| Rooster Coop and Wishing Well | They pull against each other: one sends the big ones home for nothing, the other pays more for pops. Choosing is the puzzle. |

## 7. New creatures and bosses

### 7.1 Creature numbers (RULES 6.1 format)

Numbers at strength 100. Strength scales health, bounty and the Pickpocket's take (RULES 6.4). Armor, speed, lives, lends, drums and tower damage never scale (5.2).

| Creature | Id | Region | Health | Armor | Speed | Moves | Lives lost | Bounty | Special |
|---|---|---|---|---|---|---|---|---|---|
| Gnawler | `gnawler` | 9 | 70 | 0 | 0.9 | Walks | 1 | 10 | Bites the nearest tower within 1.5: 5 every 2.0 s (5.2). |
| Lobber | `lobber` | 10 | 90 | 0 | 0.8 | Walks | 1 | 12 | Throws at the nearest tower within 2.5: 8 every 3.0 s (5.2). |
| Leafcloak | `leafcloak` | 10 | 110 | 1 | 0.85 | Walks | 1 | 12 | Cloaked: only towers within 2.0 can aim at it (7.2). |
| Potlid | `potlid` | 11 | 120 | 3 | 0.7 | Walks | 2 | 14 | Lends 3 armor to other creatures within 1.5 (7.2). |
| Wobbler | `wobbler` | 11 | 200 | 0 | 0.8 | Walks | 2 | 18 | No hit takes more than 5% of its max health (7.2). |
| Popthorn | `popthorn` | 12 | 100 | 0 | 1.0 | Walks | 1 | 12 | When popped, every tower within 1.5 takes 15 (5.2). |
| Drumkin | `drumkin` | 12 | 110 | 1 | 0.8 | Walks | 1 | 14 | Other creatures within 1.5 move 30% faster (7.2). |
| Pickpocket | `pickpocket` | 12 | 60 | 0 | 1.3 | Walks | 0 | 15 | Costs no lives. Getting through, it takes 20 gold (7.2). |
| Stiltwalker | `stiltwalker` | 13 | 130 | 1 | 0.8 | Walks | 1 | 14 | Climbs over closed gates on the gateless route (7.2). |
| Dropper | `dropper` | 14 | 80 | 1 | 0.9 | Flies | 1 | 12 | Drops on the nearest tower within 1.5: 8 every 2.0 s (5.2). |
| Dartling | `dartling` | 14 | 50 | 0 | 2.2 | Flies | 1 | 8 | The fastest creature in the game. |
| Goldnose | `goldnose` | 15 | 120 | 2 | 0.9 | Walks | 1 | 15 | Bites the most costly tower within 2.0: 10 every 2.0 s (5.2). |
| Slippet | `slippet` | 15 | 100 | 0 | 1.0 | Walks | 1 | 12 | Slippery: only aimed hits touch it (7.2). |
| Fluffle | `fluffle` | 16 | 150 | 1 | 0.8 | Walks | 1 | 15 | After 3.0 s with no damage, back to full health (7.2). |

That makes 32 creature types and 16 bosses, plus the Puff. No two share a job:

- Four hurt towers, each differently: the Gnawler bites close, the Lobber throws from afar, the Popthorn bursts when popped, the Dropper drops from the sky, and the Goldnose picks the most costly tower.
- The Leafcloak hides from far towers, where the Mistwisp hides others from all aim.
- The Potlid protects others with armor, where the Shellback only has its own.
- The Wobbler beats big hits, where armor beats small ones.
- The Drumkin speeds others, the Pickpocket steals gold, the Stiltwalker climbs gates, the Dartling is pure speed in the air, the Slippet beats area damage, and the Fluffle beats gaps in coverage.

Armor is set with tier 4 to 6 hits in mind (PROGRESSION 4.3). A Potlid has 3 armor and lends 3 to every creature beside it: two Potlids walking together have 6 each, and a Shellback beside one has 7. Light hits stop working there, so the armor towers and the Woodpecker Post stay the answer.

Flyers: the Dropper and the Dartling are the first new flyer types since the Dusk Moth. Region 14 needs them, because the Weather Vane and the Kite Post change how flyers are fought.

### 7.2 Special rules

**Tower attacks (Gnawler, Lobber, Popthorn, Dropper, Goldnose and five bosses).** 5.2 has every rule: reach, which tower each picks, decoys, the attack timer, and bursts.

**Cloak (Leafcloak, Cragback).**
- A cloaked creature can be aimed at only by a tower whose center is within 2.0 tiles of its center (Cragback: 2.5). A hilltop does not change this.
- Splash, pulses, lines, chain jumps, stings and rings reach it as usual. Only aiming from afar stops.
- Cloaking is worked out at the start of the towers step, with hiding (EXPANSION 5.2, Mist).
- Why: it punishes the safest answer to tower damage, standing far back. A tower close enough to aim at it is close enough to be bitten.

**Lend (Potlid, Kettlehump).**
- Every other creature whose center is within 1.5 tiles of a Potlid's center has 3 more armor. Kettlehump lends 4 within 2.0. Walkers and flyers alike.
- Lends never add up: the best one counts. A Potlid does not lend to itself, but two Potlids lend to each other.
- A creature's armor = its own, plus the best lend, less its pecks (6.5), never below 0.
- Worked out once a tick, in the timers step, from where creatures stand then. A lender out of reach still lends.

**Cap (Wobbler, Kettlehump).**
- Damage taken from any one hit, sting tick or thorn is at most 5% of its max health (Kettlehump: 2%), rounded half up, at least 1.
- The cap comes last, after armor and fright (RULES 8.3).
- Example: at strength 380 a Wobbler has 760 health. The cap is 38, so a Giant Bow's 180 does 38, and a Quickshot's 8 does 8.

**Burst (Popthorn, Boomtum).** 5.2. In the defeats step, every working tower in its burst reach takes its burst damage. A creature that is hushed when it is popped does not burst (6.13).

**Drum (Drumkin, Boomtum).**
- Every other creature whose center is within 1.5 tiles of a Drumkin's center moves 30% faster: speed times 1.3. Boomtum drums within 3.0. Bosses can be drummed.
- Drums never add up. Two Drumkins drum each other.
- Worked out once a tick in the timers step. Drums change speed only: attack timers and gate breaking do not speed up.
- Speed = base speed, times 1.3 if drummed, times 0.5 on stepping stones (4.5), times (1 minus the slow).

**Steal (Pickpocket).**
- It costs no lives. When it reaches the base it is removed and takes 20 gold times strength / 100, rounded half up, or all the gold the player has if that is less.
- It never takes gold already spent, and gold never goes below 0.
- The "no lives lost" star and the second star do not count it.
- The level score counts the gold it takes, so letting it through costs points (PROGRESSION 2).

**Climb (Stiltwalker, Highstep).**
- A climber walks the gateless route, the dashed line of RULES 7.7, with the same tie break.
- When the next tile on its route has a closed gate, it walks over the gate at its usual speed, as if the gate were open. The gate stays closed for everyone else. A Stiltwalker never breaks a gate.
- Highstep: when it steps off a gate's tile, that gate breaks (RULES 7.6), so the walkers behind it can follow.
- A sturdy gate (6.9) cannot be climbed. A climber stops before it and breaks it as a Gatecrasher does (RULES 7.7): a Stiltwalker in 4.0 s times the Gatehouse's number, Highstep in 2.0 s times it.
- Route line: a wave with climbers shows the dashed line (RULES 7.5), with a climb icon (an arched arrow hopping over the gate) on each closed gate it would climb, and a crack icon on each gate it would break. A gate that a climber and a breaker both reach shows the crack.

**Slippery (Slippet, Grabblepaws).**
- Only aimed hits touch it: the hit on a tower's own target. Splash on others, Bramble pulses, the rest of a Snow Fort or Kite line, chain jumps, sting ticks and Candy Cane thorns skip it.
- An aimed hit on it lands in full, but leaves no sting.
- Rings still work: Bells slow it, Scarecrows frighten it, clocks hold it, Libraries hush it, a Rooster Coop can send a Slippet home.
- Why: every wave with Slippets needs some aimed towers, so a build of only splash and rings has a gap.

**Fluff (Fluffle).**
- When 3.0 s pass with no damage taken, its health goes back to its max. The count starts when it appears and starts again with any damage of 1 or more, sting ticks included. A bubble pop is not damage.
- Checked once a tick in the timers step.
- Out of reach or napping, it takes no damage, so the count runs.
- Why: on long maps, a gap between two groups of towers lets it undo the first group's work. Coverage must be continuous, or the second group must pop it alone.

### 7.3 Bosses (RULES 6.3 format)

| Boss | Id | Region | Health | Armor | Speed | Moves | Lives lost | Bounty | Special |
|---|---|---|---|---|---|---|---|---|---|
| Rumblefoot | `rumblefoot` | 9 | 3600 | 2 | 0.35 | Walks | 20 | 400 | Stomps towers within 1.5 every 5.0 s for 30. At half health, 4 Gnawlers come out. |
| Cragback | `cragback` | 10 | 3600 | 3 | 0.35 | Walks | 20 | 400 | Throws 25 at the nearest tower within 3.0 every 4.0 s. Cloaked beyond 2.5. |
| Kettlehump | `kettlehump` | 11 | 4000 | 6 | 0.3 | Walks | 20 | 450 | Lends 4 armor within 2.0. No hit takes more than 2% of its max health. |
| Boomtum | `boomtum` | 12 | 3600 | 2 | 0.35 | Walks | 20 | 450 | Drums creatures within 3.0. When popped, towers within 2.0 take 40. |
| Highstep | `highstep` | 13 | 4000 | 3 | 0.3 | Walks | 20 | 500 | Climbs closed gates and breaks each one behind it. |
| Squallwing | `squallwing` | 14 | 3000 | 3 | 0.3 | Flies | 20 | 500 | Drops on towers within 1.5 every 5.0 s for 20. At half health, 4 Droppers fly out. |
| Grabblepaws | `grabblepaws` | 15 | 4000 | 4 | 0.35 | Walks | 20 | 550 | Grabs the most costly tower within 2.5 every 3.0 s for 30. Slippery. |
| Old Midnight | `old_midnight` | 16 | 5000 | 4 | 0.3 | Walks | 20 | 600 | Stomps towers within 2.0 every 6.0 s for 40. Cloaks out of reach. Calls Fluffles. |

Exact rules:

- **Rumblefoot.** Its stomp is a tower attack (5.2) on every tower in reach. The first time its health falls to 50% or below, 4 Gnawlers appear at its spot, 0.3 s apart, starting on the next tick. This is a release, as Old Tusk's, and happens even if the same hit defeats it.
- **Cragback.** It throws at the nearest tower (5.2). It is cloaked beyond 2.5 (7.2). So the towers that can aim at it stand inside its throwing reach: decoys and Libraries earn their place.
- **Kettlehump.** Its own armor is 6. It lends 4 to others within 2.0 (7.2) and is capped at 2% a hit (7.2). The answer is pecks: a Woodpecker strips its armor, and then many medium hits beat the cap.
- **Boomtum.** It drums within 3.0 (7.2). When popped for good, every working tower within 2.0 takes 40 (5.2). Pop it away from your best towers, or inside a Library's ring.
- **Highstep.** It climbs (7.2) and breaks every gate it climbs, so the walkers behind it follow through. A Gatehouse makes it stop and break the gate, under fire.
- **Squallwing.** It flies. Its drop hits every tower in reach (5.2). Weather Vanes bend its line, and a Whirling Vane makes it hover 0.75 s. The first time its health falls to 50% or below, 4 Droppers fly out at its spot, 0.3 s apart. A release.
- **Grabblepaws.** It grabs the most costly tower in reach (5.2), decoys first. It is slippery (7.2), so only aimed hits touch it.
- **Old Midnight.** It stomps every tower within 2.0 every 6.0 s for 40 (5.2). 8.0 s after it appears, and every 10.0 s after that, it wraps itself in night for 2.0 s: out of reach (4.3), as Burrowbelly digs. Every 8.0 s, starting 8.0 s after it appears, 2 Fluffles appear at its spot, 0.3 s apart. A summon, as Grumblesack's. It stomps neither while cloaked nor while hushed.
- A boss that reaches the base costs 20 lives (RULES 6.3). Bosses can be slowed, held (half as long, 6.8), hushed and frightened, and can never be sent home.

Starting boss wave strengths. Players face these bosses with tiers 4 to 6, so the strengths run higher than 8-6's 55: 9-6 at 100 (3600 health), 10-6 at 105, 11-6 at 100 (4000, with the cap and armor), 12-6 at 115, 13-6 at 115, 14-6 at 130 (Squallwing, 3900), 15-6 at 125, 16-6 at 140 (Old Midnight, 7000). The level designer tunes them with the bots.

### 7.4 Statuses and stacking

| Status | Who | Shown as, never by color alone | Stacks? |
|---|---|---|---|
| Damaged | Towers | A health bar above it, its length the health left. A crack at half health or less | Health only goes down by attacks and up by mends and repairs |
| Knocked out | Towers at 0 health | Drawn dim, with a crack and a ring of stars over it (the knocked out mark) | On or off |
| Stung | Hit by a Nettle Hut | Small pin marks | One sting. The stronger wins, an equal one keeps the longer time |
| Pecked | Hit by a Woodpecker Post | A notched shield mark. The panel's armor row shows the armor now | Pecks add up, to its armor |
| Held | Cuckoo Clock, Whirling Vane | A small clock face mark, for a hover too | One hold, then 2.0 s of rest |
| Hushed | In a Library's ring | A crossed out speech bubble, with no letters | On or off, lingers 1.0 s |
| Lent armor | Near a Potlid or Kettlehump | A small pot lid shield mark | The best lend counts |
| Drummed | Near a Drumkin or Boomtum | Two beat arcs behind it | The best drum counts. Multiplies with stones and slows |
| Cloaked | Leafcloak, Cragback | Its own look: a leafy cloak | Always |
| Slippery | Slippet, Grabblepaws | Its own look: a glossy body | Always |
| Capped | Wobbler, Kettlehump | Its own look: a jelly wobble | Always |

Tower states that build up: a Lighthouse's beam grows wider with its build up, and acorns appear in a Treehouse's crown, one per growth step. A sturdy gate shows stone pillars at the foot of its posts. Old Midnight, while cloaked, is drawn as a dark night cloud with two pale eyes. The marks and looks are the art director's (docs/art/EXPANSION2_LOOK.md 7.5, 9, 10 and 12).

### 7.5 Tick order additions (RULES 8.1)

1. **Spawns.** A flyer's line is fixed as it appears, bends included (6.11). Rumblefoot's Gnawlers and Squallwing's Droppers come as releases, Old Midnight's Fluffles as summons.
2. **Timers.** Everything RULES 8.1 and A13 list, plus, in this order: lends and drums are worked out; hold, hush and hover timers run down; Fluffles that have gone 3.0 s without damage go back to full; then, last, after the wake: attack timers run down and due attacks land (5.2). A tower at 0 health is knocked out at once. Old Midnight's cloak is a dig, so it starts or ends with Burrowbelly's digging, earlier in this step (A13c 15.22, step 2(b)). RULES 8.1 holds the full order.
3. **Rings.** Bells and Scarecrows as before, then Libraries hush, Cuckoo Clocks hold, Tinker's Sheds mend, and Rooster Coops crow. Each kind in spot order. A creature sent home leaves at once.
4. **Movement.** Held and hovering creatures stay put. Speed is base, drum, stones and slow (7.2). Climbers walk over closed gates that are not sturdy, and a gate Highstep steps off breaks. Flyers fly their legs, and a Whirling Vane's hover starts when the flyer reaches its center.
5. **Towers.** First, in creature id order: sting ticks that are due, then thorns owed by Candy Cane Fences. Then hidden and cloaked creatures are worked out. Then towers act in spot order, with build ups, chains, pecks, stings, the Fox Den's triple damage and the Treehouse's growth. For each creature a hit reaches, slippery is checked first and the cap comes last. A creature at 0 health or less is down, as today.
6. **Defeats.** Bursts land on towers. Wishing Well bonuses are paid with the bounty. Releases queue for the next tick.
7. **Wave checks.** When a wave is cleared, every Treehouse at full health grows.

### 7.6 One-line creature cards (RULES 6.6 format)

| Creature | Line |
|---|---|
| Gnawler | Bites the nearest tower within 1.5 tiles. Keep towers back, or pop it fast. |
| Lobber | Throws pebbles at the nearest tower up to 2.5 tiles away. |
| Leafcloak | Only towers within 2 tiles can aim at it. Splash and rings still hit it. |
| Potlid | Creatures beside it get 3 more armor. Strip it with pecks or big hits. |
| Wobbler | No single hit takes more than 5% of its health. Many small hits beat it. |
| Popthorn | When popped, it scratches every tower within 1.5 tiles. |
| Drumkin | Its drum makes creatures beside it 30% faster. |
| Pickpocket | Costs no lives. If it gets through, it takes some of your gold. |
| Stiltwalker | Steps over closed gates and walks the dashed route. A Gatehouse stops that. |
| Dropper | A flyer that drops stones on the nearest tower below it. |
| Dartling | A tiny flyer, faster than anything else. |
| Goldnose | Bites the most costly tower within 2 tiles. |
| Slippet | Only aimed hits touch it. Splash, rings, lines, jumps and stings slip off. |
| Fluffle | After 3 seconds with no damage, it fluffs back to full health. |
| Rumblefoot | Stomps towers near it every 5 seconds. At half health, 4 Gnawlers come out. |
| Cragback | Throws rocks at towers. Only towers within 2.5 tiles can aim at it. |
| Kettlehump | Creatures near it get 4 more armor. No hit takes more than 2% of its health. |
| Boomtum | Drums creatures near it faster. When popped, it hurts towers near it. |
| Highstep | Steps over closed gates and breaks each one behind it. |
| Squallwing | Drops on towers below it. At half health, 4 Droppers fly out. |
| Grabblepaws | Grabs at the most costly tower near it. Only aimed hits touch it. |
| Old Midnight | Stomps towers, vanishes now and then, and calls Fluffles. |

### 7.7 What each one counters and rewards

| Creature | It punishes | It rewards |
|---|---|---|
| Gnawler | Towers packed beside the road | Towers set back, Gingerbread Houses, fast pops |
| Lobber | The "stand back" answer to Gnawlers | Decoys, Libraries, popping it before it settles in |
| Leafcloak | Far snipers: Longbows, Dovecotes | Splash, rings, chains, towers close to the road |
| Potlid | Many small hits | Woodpecker Posts, big hits, popping the Potlid first |
| Wobbler | Big single hits | Quickshots, chains, stings, Lighthouse build ups, Rooster Coops |
| Popthorn | Popping crowds beside your best towers | Killing grounds away from costly towers, Libraries |
| Drumkin | Builds that rely on time in range | Bells, Cuckoo Clocks, popping the drummer first |
| Pickpocket | Leaks, a full purse | Fast towers near the base, Dovecotes |
| Stiltwalker | Trusting gates alone | Gatehouses, towers on the dashed route |
| Dropper | Costly towers under flight lines | Weather Vanes, Rooftop Libraries, Kite Posts |
| Dartling | Slow flyer defense | Kite Trains, Town Clocks, Whirling Vanes |
| Goldnose | Going tall without cover | Gingerbread Houses, Libraries, spreading gold wide |
| Slippet | Builds of only splash and rings | Aimed towers in every stretch |
| Fluffle | Gaps in coverage on long roads | Continuous coverage, Nettle stings, Rooster Coops |
| Rumblefoot | Towers right by its road | Range, Tinker's Sheds, popping its Gnawlers |
| Cragback | Far towers that cannot see it and near towers it hits | Decoys and Libraries beside its road |
| Kettlehump | Big hits and small hits alike | Woodpecker Posts, then medium hits |
| Boomtum | Tight clusters where it pops | Popping it in a Library's ring or away from towers |
| Highstep | Gate plans with no backup | Gatehouses, towers on both routes |
| Squallwing | Costly towers under its line | Weather Vanes, Box Kites, Rooftop Libraries |
| Grabblepaws | One tall tower carrying the level | Decoys, aimed damage, spreading gold |
| Old Midnight | Everything at once | A plan for the whole map |

### 7.8 Performance

- New bodies: Rumblefoot's 4 Gnawlers and Squallwing's 4 Droppers, once each, and Old Midnight's 2 Fluffles every 8 s. No regular creature adds bodies.
- Per tick, the new work is local and bounded. Lends, drums and cloaks check the creatures within 1.5 to 3.0 tiles of each lender, drummer or cloaked creature, with the sim's per-cell buckets. A tower attack loops over at most 32 towers (A13). Chains check jump reach from each creature hit. Rings check one tower's reach.
- Limits for the level designer: at most 80 creatures per wave on maps of 16 rows or fewer, and at most 100 on maps of 17 rows or more (A13 allows 120). At most 6 Potlids, 6 Drumkins and 6 Leafcloaks in any wave. At most 2 boss summoners on the map at once, as today.
- Two waves at once (RULES 4.9) on a 20 row map can mean about 200 creatures, below A13's peak of 240. Measure the most crowded wave of each region on the Fold5 before release, as EXPANSION 5.8 asked.
- Shots: chain jumps draw as one zigzag shot, a Kite sweep and a dove as one shot each, so the 96 shot cap holds.
- Saves: holds, hushes, stings, pecks, Fluffle counts, attack timers, Lighthouse build ups and Treehouse growth are new saved fields. 14.1 lists them.

## 8. Campaign plan

### 8.1 Regions (RULES 12.1 format)

| Region | Name | Id | Setting | Towers it brings | Creatures it brings | Boss | Map feature |
|---|---|---|---|---|---|---|---|
| 9 | Copper Gorge | `copper_gorge` | A long gorge of warm red rock with a firefly stream | Firefly Jar, Tinker's Shed | Gnawler | Rumblefoot | None (tiers 4 to 6, tower damage) |
| 10 | Saltwind Heights | `saltwind_heights` | Sea cliffs and rocky knolls above a harbor | Lighthouse, Gingerbread House | Lobber, Leafcloak | Cragback | Hilltops |
| 11 | Heatherfold | `heatherfold` | A heather moor with stone walls and a tinkers' camp | Woodpecker Post, Nettle Hut | Potlid, Wobbler | Kettlehump | None |
| 12 | Fairmeadow | `fairmeadow` | A harvest fair at night outside a market town | Wishing Well, Cuckoo Clock | Popthorn, Drumkin, Pickpocket | Boomtum | None |
| 13 | Tenfords | `tenfords` | Water meadows, streams, stepping stones and a walled hamlet | Gatehouse, Dovecote | Stiltwalker | Highstep | Stepping stones |
| 14 | Breezy Downs | `breezy_downs` | Chalk downs with windmills and kites | Weather Vane, Kite Post | Dropper, Dartling | Squallwing | None |
| 15 | Blossomvale | `blossomvale` | A blossom vale around an old abbey library | Library, Fox Den | Goldnose, Slippet | Grabblepaws | Two earlier features per map |
| 16 | Dawnreach | `dawnreach` | High fields on the longest night, turning to dawn | Rooster Coop, Treehouse | Fluffle | Old Midnight | None. The longest maps |

### 8.2 Unlock order (RULES 12.2 format) and towers offered

Each line is one new thing, in the order the player meets it.

| Level | New |
|---|---|
| 9-1 | Tier 4, and the first map that scrolls |
| 9-2 | Firefly Jar |
| 9-3 | Tier 5 |
| 9-4 | Gnawler, and with it tower damage and repairs |
| 9-5 | Tinker's Shed |
| 9-6 | Rumblefoot, and tier 6 |
| 10-1 | Hilltops |
| 10-2 | Lighthouse |
| 10-3 | Lobber |
| 10-4 | Gingerbread House |
| 10-5 | Leafcloak |
| 10-6 | Cragback |
| 11-1 | Woodpecker Post |
| 11-2 | Potlid |
| 11-3 | Nettle Hut |
| 11-4 | Wobbler |
| 11-5 | Nothing new |
| 11-6 | Kettlehump |
| 12-1 | Wishing Well |
| 12-2 | Popthorn |
| 12-3 | Cuckoo Clock |
| 12-4 | Drumkin |
| 12-5 | Pickpocket |
| 12-6 | Boomtum |
| 13-1 | Stepping stones |
| 13-2 | Gatehouse |
| 13-3 | Stiltwalker |
| 13-4 | Dovecote |
| 13-5 | Nothing new |
| 13-6 | Highstep |
| 14-1 | Weather Vane |
| 14-2 | Dropper |
| 14-3 | Kite Post |
| 14-4 | Dartling |
| 14-5 | Nothing new |
| 14-6 | Squallwing |
| 15-1 | Library, and maps with two features |
| 15-2 | Goldnose |
| 15-3 | Fox Den |
| 15-4 | Slippet |
| 15-5 | Nothing new |
| 15-6 | Grabblepaws |
| 16-1 | Rooster Coop |
| 16-2 | Fluffle |
| 16-3 | Treehouse |
| 16-4 | Nothing new |
| 16-5 | Nothing new |
| 16-6 | Old Midnight, the final boss |

9-6 brings two things, the boss and tier 6. Tier 6 is a bigger number, not a new rule, and it arrives as the player meets the region's hardest fight. PROGRESSION 1.2 lets a tier step move by one level.

**Towers offered.** RULES 12.2 offers every tower brought so far. With 26 towers that is too many for one build sheet and one decision, so this replaces RULES 12.2 for regions 9 to 16 (provisional): each level offers at most 12 tower kinds, the architect's recommended limit (A13 15.11). The level card shows which (14.1). The level designer picks each list by these rules:

1. The region's new towers, from the level that teaches each one.
2. The Tinker's Shed and Gingerbread House only on levels with tower damage, from the level that teaches each one.
3. The Gatehouse only where waves bring breakers or climbers.
4. When waves bring flyers, at least three towers that can hit them.
5. For each new creature of the level, at least two towers that answer it (7.7).
6. Every star 3 ban still leaves at least two attacking kinds (RULES 12.4).

Starting lists. Each line is the region's list, with the levels that differ:

| Region | Starting list | Changes |
|---|---|---|
| 9 | The 10 towers of regions 1 to 8 | Plus Firefly Jar from 9-2, plus Tinker's Shed from 9-5 (12) |
| 10 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Bramble Cottage, Scarecrow, Snow Fort, Firefly Jar, Tinker's Shed, Moth Lantern | Lighthouse replaces Moth Lantern from 10-2. Gingerbread House replaces Snow Fort from 10-4 |
| 11 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Scarecrow, Firefly Jar, Tinker's Shed, Lighthouse, Gingerbread House, Woodpecker Post | Nettle Hut replaces Firework Tower from 11-3 |
| 12 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Firefly Jar, Tinker's Shed, Gingerbread House, Woodpecker Post, Nettle Hut, Wishing Well | Cuckoo Clock replaces Firework Tower from 12-3 |
| 13 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Snow Fort, Firefly Jar, Tinker's Shed, Gingerbread House, Cuckoo Clock, Woodpecker Post | Gatehouse replaces Woodpecker Post from 13-2. Dovecote replaces Firework Tower from 13-4 |
| 14 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Moth Lantern, Firefly Jar, Tinker's Shed, Gingerbread House, Lighthouse, Weather Vane | Kite Post replaces Lighthouse from 14-3 |
| 15 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Scarecrow, Tinker's Shed, Gingerbread House, Cuckoo Clock, Lighthouse, Library | Fox Den replaces Lighthouse from 15-3 |
| 16 | Sling Post, Pumpkin Catapult, Lullaby Bell, Longbow Loft, Firework Tower, Bakery, Tinker's Shed, Gingerbread House, Nettle Hut, Library, Lighthouse, Rooster Coop | Treehouse replaces Lighthouse from 16-3 |

The level designer may swap a tower or two per level for its map and waves, keeping the six rules. The bots check each list (12).

### 8.3 Levels (RULES 12.3 format)

"First wave" is the wave where the new creature first comes, alone. Sockets and spots are suggestions for the level designer. Every level has 12 waves, with the boss in wave 12 on the boss levels. Lives are 20 on Normal and 40 on Relaxed, as today. Relaxed gold is 1.5 times Normal, rounded up to a multiple of 10 (RULES 11). "Top tier" is the highest tier towers can reach (PROGRESSION 1.2). Every level from 9-4 on has tower damage: its waves always bring at least one creature that hurts towers.

Region 9, Copper Gorge:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 9-1 | Gorge Road | Towers go on to tier 4. A long road gives them time. | Tier 4 | none | 14 | 1 | 1 (3) | 12 | 4 | 310 | 1100 | 1650 |
| 9-2 | Firefly Reeds | A spark jumps along a close string of creatures. | Firefly Jar | none | 14 | 1 | 2 (4) | 13 | 4 | 315 | 1100 | 1650 |
| 9-3 | Twin Falls | Tier 5: a few tall towers, or many short ones. | Tier 5 | none | 15 | 2 | 2 (4) | 13 | 5 | 320 | 1150 | 1730 |
| 9-4 | Gnawing Bend | Some creatures bite towers. Stand back, or repair. | Gnawler | 3 | 15 | 2 | 2 (4) | 14 | 5 | 325 | 1150 | 1730 |
| 9-5 | Tinker's Ledge | A shed mends towers near it during waves. | Tinker's Shed | none | 15 | 2 | 2 (5) | 14 | 5 | 330 | 1200 | 1800 |
| 9-6 | Rumblefoot | Tier 6, and a boss that stomps nearby towers. | Rumblefoot | 12 | 15 | 2 | 2 (5) | 15 | 6 | 335 | 1250 | 1880 |

Region 10, Saltwind Heights:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 10-1 | Headland Knolls | A hilltop adds reach. Choose who gets it. | Hilltops | none | 15 | 1 | 2 (3) | 13 | 6 | 340 | 1250 | 1880 |
| 10-2 | Harbor Light | The longer a beam stays on one creature, the harder it hits. | Lighthouse | none | 15 | 2 | 2 (4) | 14 | 6 | 345 | 1300 | 1950 |
| 10-3 | Pebble Cove | Throwers reach towers set back from the road. | Lobber | 2 | 16 | 2 | 2 (4) | 14 | 6 | 350 | 1300 | 1950 |
| 10-4 | Gingerbread Point | A cheap decoy takes the bites meant for costly towers. | Gingerbread House | none | 16 | 2 | 2 (5) | 15 | 6 | 355 | 1350 | 2030 |
| 10-5 | Fern Gully | Cloaked creatures need towers close to the road, or splash. | Leafcloak | 3 | 16 | 2 | 2 (5) | 15 | 6 | 360 | 1350 | 2030 |
| 10-6 | Cragback | A boss that throws at towers and hides from far ones. | Cragback | 12 | 16 | 2 | 2 (5) | 16 | 6 | 365 | 1400 | 2100 |

Region 11, Heatherfold:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 11-1 | Birch Knock | Pecks strip armor for every tower. | Woodpecker Post | none | 15 | 2 | 2 (4) | 14 | 6 | 370 | 1400 | 2100 |
| 11-2 | Tin Pot Camp | One creature can armor its friends. Pop it first. | Potlid | 2 | 16 | 2 | 2 (5) | 14 | 6 | 375 | 1450 | 2180 |
| 11-3 | Nettle Moor | Stings hurt over time. Armor blunts every tick. | Nettle Hut | none | 16 | 2 | 2 (5) | 15 | 6 | 380 | 1450 | 2180 |
| 11-4 | Wobbly Tor | Big hits fail on a Wobbler. Many small hits win. | Wobbler | 3 | 16 | 2 | 2 (5) | 15 | 6 | 385 | 1500 | 2250 |
| 11-5 | Peat Stacks | Three entrances, armor and caps mixed. Pair your counters. | none | none | 16 | 3 | 2 (5) | 16 | 6 | 390 | 1500 | 2250 |
| 11-6 | Kettlehump | A boss that armors its crowd and shrugs off big hits. | Kettlehump | 12 | 16 | 2 | 2 (5) | 16 | 6 | 395 | 1550 | 2330 |

Region 12, Fairmeadow:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 12-1 | Wishing Green | Where creatures pop decides your gold. | Wishing Well | none | 16 | 2 | 2 (4) | 14 | 6 | 400 | 1500 | 2250 |
| 12-2 | Thistle Fair | Some creatures hurt towers when popped. Pop them away. | Popthorn | 2 | 16 | 2 | 2 (5) | 15 | 6 | 405 | 1550 | 2330 |
| 12-3 | Cuckoo Corner | A clock stops walkers on a beat. Splash loves a crowd. | Cuckoo Clock | none | 17 | 2 | 2 (5) | 15 | 6 | 410 | 1550 | 2330 |
| 12-4 | Drum Parade | A drummer speeds its crowd. Pop the drummer first. | Drumkin | 3 | 17 | 2 | 2 (5) | 16 | 6 | 415 | 1600 | 2400 |
| 12-5 | Pickpocket Alley | Some leaks cost gold, not lives. Choose what to stop. | Pickpocket | 2 | 17 | 3 | 2 (5) | 16 | 6 | 420 | 1600 | 2400 |
| 12-6 | Boomtum | A boss that drums its crowd and bursts when popped. | Boomtum | 12 | 17 | 2 | 2 (5) | 17 | 6 | 425 | 1650 | 2480 |

Region 13, Tenfords:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 13-1 | Stepping Stones | Walkers wade slowly. A gate can send them over the stones. | Stepping stones | none | 16 | 1 | 2 (4) | 15 | 6 | 430 | 1600 | 2400 |
| 13-2 | Old Gatehouse | A Gatehouse makes the gate it guards hard to break. | Gatehouse | none | 17 | 2 | 3 (6) | 15 | 6 | 435 | 1650 | 2480 |
| 13-3 | Stilt Meadow | Climbers ignore gates. Guard both routes. | Stiltwalker | 2 | 17 | 2 | 3 (6) | 16 | 6 | 440 | 1650 | 2480 |
| 13-4 | Dovecote Mill | A tower that reaches the whole map can stand where nothing bites. | Dovecote | none | 18 | 3 | 3 (7) | 17 | 6 | 445 | 1700 | 2550 |
| 13-5 | Otter Shallows | Three entrances, stones and a tunnel. | none | none | 18 | 3 | 3 (7) | 18 | 6 | 450 | 1700 | 2550 |
| 13-6 | Highstep | A boss that climbs and breaks every gate it meets. | Highstep | 12 | 18 | 3 | 3 (7) | 18 | 6 | 455 | 1750 | 2630 |

Region 14, Breezy Downs:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 14-1 | Windmill Rise | A vane bends flyers. Route the sky over your anti-air. | Weather Vane | none | 17 | 2 | 2 (5) | 16 | 6 | 460 | 1700 | 2550 |
| 14-2 | Stone Drop Downs | Flyers can hurt towers too. Bend them away. | Dropper | 2 | 17 | 2 | 2 (5) | 16 | 6 | 465 | 1750 | 2630 |
| 14-3 | Kite Hill | A kite sweeps a line of flyers. Bend the flock into it. | Kite Post | none | 18 | 3 | 3 (6) | 17 | 6 | 470 | 1750 | 2630 |
| 14-4 | Swift Skies | The fastest flyers need quick or holding towers. | Dartling | 3 | 18 | 3 | 3 (6) | 17 | 6 | 475 | 1800 | 2700 |
| 14-5 | Windy Gap | Three entrances, flyers from all of them, and a bridge. | none | none | 18 | 3 | 3 (7) | 18 | 6 | 480 | 1800 | 2700 |
| 14-6 | Squallwing | A flying boss that hurts the towers under its line. | Squallwing | 12 | 18 | 3 | 3 (7) | 18 | 6 | 485 | 1850 | 2780 |

Region 15, Blossomvale:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 15-1 | Abbey Library | A Library stops attacks on towers in its ring. | Library | none | 18 | 2 | 3 (6) | 17 | 6 | 490 | 1800 | 2700 |
| 15-2 | Gold Blossom | Some creatures go for your most costly tower. Cover it. | Goldnose | 2 | 18 | 3 | 3 (6) | 17 | 6 | 495 | 1850 | 2780 |
| 15-3 | Fox Hollow | Triple damage on slowed, held or frightened walkers. | Fox Den | none | 19 | 3 | 3 (7) | 18 | 6 | 500 | 1850 | 2780 |
| 15-4 | Slippery Orchard | Some creatures only take aimed hits. | Slippet | 3 | 19 | 3 | 3 (7) | 18 | 6 | 505 | 1900 | 2850 |
| 15-5 | Petal Fall | Two features, three entrances, everything so far. | none | none | 19 | 3 | 3 (7) | 19 | 6 | 510 | 1900 | 2850 |
| 15-6 | Grabblepaws | A boss that grabs your most costly tower and slips off splash. | Grabblepaws | 12 | 19 | 3 | 3 (7) | 19 | 6 | 515 | 1950 | 2930 |

Region 16, Dawnreach:

| Level | Name | The one idea it teaches | New | First wave | Rows | Entrances | Gates (sockets) | Spots | Top tier | Strength | Gold, Normal | Gold, Relaxed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 16-1 | Cockcrow Fields | Send the biggest walkers home, for no gold. | Rooster Coop | none | 19 | 3 | 3 (7) | 18 | 6 | 520 | 1900 | 2850 |
| 16-2 | Dandelion Field | Gaps in coverage let creatures fluff back up. | Fluffle | 2 | 19 | 3 | 3 (7) | 19 | 6 | 525 | 1900 | 2850 |
| 16-3 | Oak Rise | A tower that grows when kept safe. | Treehouse | none | 20 | 3 | 3 (7) | 20 | 6 | 530 | 1950 | 2930 |
| 16-4 | Long Wall | The longest road, three entrances, three gates. | none | none | 20 | 3 | 3 (8) | 21 | 6 | 535 | 1950 | 2930 |
| 16-5 | First Light | Two features and every creature. | none | none | 20 | 3 | 3 (8) | 22 | 6 | 540 | 2000 | 3000 |
| 16-6 | Old Midnight | The final boss stomps, vanishes and calls Fluffles. | Old Midnight | 12 | 20 | 3 | 3 (8) | 22 | 6 | 550 | 2000 | 3000 |

Per region:

| Region | Target minutes at 1x | Earlier feature on levels 5 and 6 (4.7) |
|---|---|---|
| 9 | 8 to 9 | Tunnels on 9-4 to 9-6 at most |
| 10 | 8 to 10 | Bridges on 10-5 or 10-6 |
| 11 | 9 to 10 | Ice slides on 11-5 |
| 12 | 9 to 10 | Hollow stumps on 12-5 |
| 13 | 9 to 11 | A tunnel on 13-5 |
| 14 | 10 to 11 | A bridge on 14-5 |
| 15 | 10 to 11 | Two kinds on 15-1, 15-3, 15-5 and 15-6 |
| 16 | 11 to 12 | Two kinds on 16-4 and 16-5 |

- As in regions 2 to 8, most waves set their own strength below the level's. Pip waves stay where a tier 2 Catapult pops a Pip in one hit (RULES 12.5). Boss waves set their own (7.3).
- A creature's first wave brings it alone, as its own group, never with another new thing (RULES 12.5).
- Tower damage: from 9-4 on, at least one wave in four brings a creature that hurts towers, so repairs stay part of every level.

Typical gaps for the new creatures (RULES 12.5 additions):

| Creature | Gap (s) |
|---|---|
| Gnawler | 0.8 to 1.2 |
| Lobber | 1.5 to 2.5 |
| Leafcloak | 1.0 to 1.5 |
| Potlid | 2.0 to 3.0, as a group that starts inside another group's time, so the lids walk among them |
| Wobbler | 1.5 to 2.5 |
| Popthorn | 0.8 to 1.2 |
| Drumkin | 2.0 to 4.0, inside another group's time, like the Potlid |
| Pickpocket | 1.0 to 2.0 |
| Stiltwalker | 1.5 to 2.5 |
| Dropper | 1.0 to 1.5 |
| Dartling | 0.5 to 0.8 |
| Goldnose | 1.5 to 2.5 |
| Slippet | 1.0 to 1.5 |
| Fluffle | 1.0 to 2.0 |

### 8.4 Level cards: star 3, hint and highlight (RULES 12.4 format)

Star 2 stays "Keep 15 lives." on every level. Each star 3 is a starting target the bots confirm (RULES 12.6). No two levels in a row share a kind, including 8-6 and 9-1. No level's Twist repeats its star 3. Every hint is at most 80 characters. The tier hints are PROGRESSION's sentences.

| Level | Star 3 | Hint | Highlight |
|---|---|---|---|
| 9-1 | Have at most 7 towers. | Tier 3 towers can now go on to tier 4. | The spot that sees the most road |
| 9-2 | Build no Pumpkin Catapults. | A Firefly Jar's spark jumps between creatures. Build where they walk close. | A spot beside a long, tight bend |
| 9-3 | No tower above tier 4. | Towers can now reach tier 5. | The spot that watches both branches of the fork |
| 9-4 | Have at most 8 towers. | Gnawlers bite towers beside the road. Repair them between waves. | A spot two tiles from the road |
| 9-5 | Use at most 1 gate. | Keep towers back from Gnawlers. A Tinker's Shed mends the ones you can't. | A spot beside the two spots nearest the road |
| 9-6 | Lose no lives. | Towers can now reach tier 6, the top. Rumblefoot stomps nearby towers. | A spot two tiles from its road |
| 10-1 | No tower above tier 4. | A tower on a hilltop reaches 0.5 tiles further. Pick who gets it. | The hilltop that watches the fork |
| 10-2 | Use no gates. | Lighthouses hit harder each time they hit the same creature. | A spot beside a long straight road |
| 10-3 | Have at most 9 towers. | Lobbers throw at towers up to 2.5 tiles away. Pop them early. | A spot near the entrance |
| 10-4 | Build no Sling Posts. | Creatures that bite one tower go for a Gingerbread House first. | A spot beside the road, in front of the best spots |
| 10-5 | No tower above tier 5. | Only towers within 2 tiles can aim at Leafcloaks. Splash still hits them. | A spot right beside the road |
| 10-6 | Have at most 10 towers. | Cragback throws at towers and can only be aimed at from 2.5 tiles. | A hilltop beside its road |
| 11-1 | Build no Longbow Lofts. | Each Woodpecker peck takes armor away for good. Other towers hit harder. | A spot where several towers aim |
| 11-2 | Have at most 9 towers. | Potlids lend armor to creatures beside them. A Longbow pops the Potlid first. | A spot beside the road, for a Longbow |
| 11-3 | No tower above tier 4. | Nettle Huts sting walkers over 3 s, never flyers. Armor blunts each sting. | A spot beside a long road |
| 11-4 | Use at most 4 kinds of tower. | No single hit takes much off a Wobbler. Many small hits beat it. | A spot beside the longest stretch |
| 11-5 | Call 6 waves early. | none | none |
| 11-6 | Lose no lives. | Kettlehump lends armor and shrugs off big hits. One Woodpecker pecks it bare. | A spot beside its road for a Woodpecker |
| 12-1 | Have at most 10 towers. | Pops near a Wishing Well pay more gold. Build it where most pops happen. | A spot beside the killing ground |
| 12-2 | No tower above tier 5. | Popthorns scratch towers near where they pop. Pop them away from your best. | A spot well back from the road |
| 12-3 | Build no Lullaby Bells. | Every 4 s, a Cuckoo Clock holds walkers in its ring for a moment. | A spot whose ring covers a bend |
| 12-4 | Use at most 1 gate. | Drumkins drum creatures near them faster. Pop the drummer first. | A spot near the entrance |
| 12-5 | Call 5 waves early. | Pickpockets cost no lives, but each one that gets through takes gold. | A spot near the base |
| 12-6 | Have at most 12 towers. | Boomtum drums its crowd faster and hurts towers near it when popped. | A spot two tiles from its road |
| 13-1 | Build no Sling Posts. | Walkers cross stepping stones at half speed. Send them over with a gate. | The socket that sends walkers over the stones |
| 13-2 | Use every gate and keep them whole. | Gates near a Gatehouse take twice as long to break. | A spot beside the socket the breakers reach first |
| 13-3 | Have at most 9 towers. | Stiltwalkers step over closed gates and walk the dashed line. | A spot on the dashed route |
| 13-4 | Use at most 4 kinds of tower. | Dovecotes reach the whole map. Build them where nothing can bite them. | A spot far from every road |
| 13-5 | Use at most 2 gates. | none | none |
| 13-6 | Lose no lives. | Highstep climbs your gates and breaks them. A Gatehouse makes it stop. | A spot beside the first gate on its route |
| 14-1 | Build no Firework Towers. | Flyers that pass near a Weather Vane turn to fly over it. | A spot beside the flight line, near the anti-air spots |
| 14-2 | Have at most 10 towers. | Droppers drop stones on towers below them. Bend their flight with a vane. | A spot for a vane, away from the costly spots |
| 14-3 | No tower above tier 5. | A Kite Post hits every flyer in a line. Bend the flock down its line. | A spot at the end of a long flight leg |
| 14-4 | Use at most 4 kinds of tower. | Dartlings are the fastest flyers. Hold them or hit them early. | A spot near the flyer entrance |
| 14-5 | Call 6 waves early. | none | none |
| 14-6 | Have at most 11 towers. | Squallwing drops on towers below it. Bend its flight away from your best. | A spot for a vane |
| 15-1 | No tower above tier 5. | Creatures in a Library's ring can't hurt towers. | A spot whose ring covers the road beside the best spots |
| 15-2 | Have at most 10 towers. | Goldnoses bite the most costly tower they can reach. Cover your tall towers. | A spot in front of the best spot |
| 15-3 | Use at most 4 kinds of tower. | Fox Dens hit three times as hard on slowed, held or frightened walkers. | A spot inside a Bell's reach |
| 15-4 | Build no Sling Posts. | Only aimed hits touch a Slippet, not splash or lines. | A spot beside the road for an aimed tower |
| 15-5 | Use at most 2 gates. | none | none |
| 15-6 | Lose no lives. | Grabblepaws grabs your most costly tower. Only aimed hits touch it. | A spot in front of its road |
| 16-1 | Have at most 11 towers. | When a Rooster Coop crows, the biggest walker in its ring runs home. | A spot beside a long stretch |
| 16-2 | No tower above tier 3. | Fluffles heal fully after 3 s unhurt. Leave no gaps between your towers. | A spot in the gap between two groups of spots |
| 16-3 | Use at most 4 kinds of tower. | A Treehouse grows stronger after each wave it ends at full health. | A spot set back from the road |
| 16-4 | Use at most 2 gates. | none | none |
| 16-5 | Have at most 12 towers. | none | none |
| 16-6 | Lose no lives. | Old Midnight stomps towers, vanishes now and then, and calls Fluffles. | A spot two tiles from its road |

Why some of these:

- **Tower limits** ("Have at most 7 towers.") ask for tall play: few towers, high tiers. **Tier caps** ("No tower above tier 4.") ask for wide play. They alternate, so a player who likes one style still meets the other (PROGRESSION 6.1, tall and wide).
- **9-2, "Build no Pumpkin Catapults."** The Catapult is the crowd answer today. Without it, the Firefly Jar has to prove itself.
- **10-2, "Use no gates."** The walkers keep the long straight road the Lighthouse watches. In E10-13.3 Sling Posts alone and Firefly Jars alone each earned three stars here at a gate placement (up to 129 of 600 builds of one bot search), and neither won a single build with no gates, while 222 of 600 mixed builds earned three stars with none. It was "Build no Longbow Lofts." before.
- **10-4, "Build no Sling Posts."** In E10-13.3 Sling Posts alone earned three stars here under "Use at most 4 kinds of tower." (26 of 600 builds of one bot search). Without them, 254 of 600 builds of a search still earned three stars.
- **11-1, "Build no Longbow Lofts."** The Longbow ignores armor and is the big single hitter. Without it, the Woodpecker's pecks are the answer the level teaches.
- **12-3, "Build no Lullaby Bells."** Holds instead of slows, on the level that teaches holds.
- **13-1, "Build no Sling Posts."** Under a tier 5 cap a lone Sling Post at tier 5 earned three stars (144 of 600 builds of one bot search), so the star bans it, as on 15-4. Without it, 197 of 600 builds of a search still earned three stars. A lone Firefly Jar also earned three stars (3 of 600 builds on one seed), so wave 12 brings 5 Potlids, not 3. After that, lone Jar searches on two seeds found no win, and 187 of 600 builds of a search still earned three stars.
- **13-3, "Have at most 9 towers."** At 10, ten Sling Posts alone earned three stars once in 1200 builds of two bot searches (E10-13.3). At 9 none did in another 1200, while 149 of 600 mixed builds still earned three stars.
- **14-1, "Build no Firework Towers."** Flyers fall to towers the vane bends them over.
- **15-4, "Build no Sling Posts."** Splash slips off Slippets, so aimed towers are the answer. The region 15 level pass found a lone Sling Post earning three stars under a Catapult ban, so the star bans the Sling Post and asks for the other aimed towers.
- **16-2, "No tower above tier 3."** The region 16 level pass found Sling Posts alone at tier 5 or lower earning three stars, so the cap is tier 3.
- **Call 6 waves early** on 11-5 and 14-5, and 5 on 12-5: in these regions an early call also skips a repair chance, so the star is a real trade. On 12-5 six calls earned three stars in 1 bot build of 1500. Five calls did in 5 of 1500 with E10-13.3's final numbers, and the star 3 test's recipe earns it, so the star is hard but in reach.
- **Lose no lives** on 9-6, 11-6, 13-6, 15-6 and 16-6. If the bots find one tower kind buying it, the fallback is "Have at most 12 towers."

## 9. Stars and unlocks

| Unlock | Needs |
|---|---|
| Region 9 | Level 8-6 cleared and 48 stars |
| Region 10 | Level 9-6 cleared and 54 stars |
| Region 11 | Level 10-6 cleared and 60 stars |
| Region 12 | Level 11-6 cleared and 66 stars |
| Region 13 | Level 12-6 cleared and 72 stars |
| Region 14 | Level 13-6 cleared and 78 stars |
| Region 15 | Level 14-6 cleared and 84 stars |
| Region 16 | Level 15-6 cleared and 90 stars |
| The Advanced run | Level 9-6 cleared (PROGRESSION 3.1) |
| Regions 1 to 8, runs, the daily, Twists | Unchanged (RULES 16, EXPANSION 7) |

rules.json `region_stars` becomes `[0, 6, 12, 18, 24, 30, 36, 42, 48, 54, 60, 66, 72, 78, 84, 90]`, 16 values (A13 15.11 allows 16).

No grind walls. The argument of RULES 16 still holds: every cleared level gives at least 1 star, on Normal or Relaxed, and clearing every level of a region once gives exactly 6 stars. So clearing regions 1 to 8 once gives exactly the 48 stars region 9 needs, and so on up to 90 for region 16. A one-star player reaches the end of the campaign. Relaxed is always there.

The game holds 288 stars. The card unlocks at 24, 36, 48, 60 and 72 stars do not move, for the reasons in EXPANSION 7.

## 10. Twists

Every Twist uses an effect type the game already has (contract 2.8), with A13's wider `tier_cap` (1 to 5). No new effect type is needed. Each fits its level's lesson and none repeats its level's star 3. Card text is at most 80 characters. RULES 13 still applies: a Twist unlocks with 3 stars on its level, has no stars, and the bots must win it on Normal.

| Level | Twist | The one rule changed | Card text | Effect |
|---|---|---|---|---|
| 9-1 | No Gates | The level gives 0 gates. | You get no gates. | `set_gates` 0 |
| 9-2 | No Sling Posts | The Sling Post cannot be built. | Sling Posts cannot be built. | `ban_tower` `sling_post` |
| 9-3 | Thin Purse | Start with half the gold. | Start with half the gold. | `start_gold_pct` 50 |
| 9-4 | No Selling | Towers cannot be sold. | Towers cannot be sold. | `no_selling` |
| 9-5 | Tier 4 Cap | No tower can go above tier 4. | No tower can go above tier 4. | `tier_cap` 4 |
| 9-6 | Double Trouble | Every group in the final wave has twice as many. Two bosses. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 10-1 | Stuck Gates | Both gates start on sockets the level sets, and stay there. | Both gates are stuck on their sockets for the whole level. | `fixed_gates`, two cells |
| 10-2 | Hurry | Every creature moves 20% faster. | Every creature moves 20% faster. | `speed_pct` 120 |
| 10-3 | Thick Shells | Every creature has 2 more armor. | Every creature has 2 more armor. | `armor_add` 2 |
| 10-4 | No Bells | The Lullaby Bell cannot be built. | Lullaby Bells cannot be built. | `ban_tower` `lullaby_bell` |
| 10-5 | Five Lives | Start with 5 lives. | Start with 5 lives, or 10 on Relaxed. | `set_lives` 5 |
| 10-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 11-1 | Tier 3 Cap | No tower can go above tier 3. | No tower can go above tier 3. | `tier_cap` 3 |
| 11-2 | Bubble Night | Every creature carries a bubble. | Every creature carries a bubble that comes back 2 seconds after it pops. | `all_bubbles` |
| 11-3 | No Sling Posts | The Sling Post cannot be built. | Sling Posts cannot be built. | `ban_tower` `sling_post` |
| 11-4 | Thick Shells | Every creature has 2 more armor. | Every creature has 2 more armor. | `armor_add` 2 |
| 11-5 | No Longbows | The Longbow Loft cannot be built. | Longbow Lofts cannot be built. | `ban_tower` `longbow_loft` |
| 11-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 12-1 | No Selling | Towers cannot be sold. | Towers cannot be sold. | `no_selling` |
| 12-2 | Hurry | Every creature moves 20% faster. | Every creature moves 20% faster. | `speed_pct` 120 |
| 12-3 | One Gate | The level gives 1 gate instead of 2. | You get 1 gate instead of 2. | `set_gates` 1 |
| 12-4 | Five Lives | Start with 5 lives. | Start with 5 lives, or 10 on Relaxed. | `set_lives` 5 |
| 12-5 | Thin Purse | Start with half the gold. | Start with half the gold. | `start_gold_pct` 50 |
| 12-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 13-1 | One Gate | The level gives 1 gate instead of 2. | You get 1 gate instead of 2. | `set_gates` 1 |
| 13-2 | Quick Crashers | Gatecrashers break gates in 2.0 s. | Gatecrashers break gates in 2 seconds. | `break_ms` `gatecrasher` 2000 |
| 13-3 | Stuck Gates | All three gates start on sockets the level sets, and stay there. | All three gates are stuck on their sockets for the whole level. | `fixed_gates`, three cells |
| 13-4 | No Longbows | The Longbow Loft cannot be built. | Longbow Lofts cannot be built. | `ban_tower` `longbow_loft` |
| 13-5 | Tier 4 Cap | No tower can go above tier 4. | No tower can go above tier 4. | `tier_cap` 4 |
| 13-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 14-1 | Twice the Wings | Every group of flyers has twice as many. | Twice as many flyers in every wave. | `count_pct` 200, flyers |
| 14-2 | No Fireworks | The Firework Tower cannot be built. | Firework Towers cannot be built. | `ban_tower` `firework_tower` |
| 14-3 | Hurry | Every creature moves 20% faster. | Every creature moves 20% faster. | `speed_pct` 120 |
| 14-4 | Thick Shells | Every creature has 2 more armor. | Every creature has 2 more armor. | `armor_add` 2 |
| 14-5 | Five Lives | Start with 5 lives. | Start with 5 lives, or 10 on Relaxed. | `set_lives` 5 |
| 14-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 15-1 | No Selling | Towers cannot be sold. | Towers cannot be sold. | `no_selling` |
| 15-2 | Tier 4 Cap | No tower can go above tier 4. | No tower can go above tier 4. | `tier_cap` 4 |
| 15-3 | No Bells | The Lullaby Bell cannot be built. | Lullaby Bells cannot be built. | `ban_tower` `lullaby_bell` |
| 15-4 | Bubble Night | Every creature carries a bubble. | Every creature carries a bubble that comes back 2 seconds after it pops. | `all_bubbles` |
| 15-5 | Thin Purse | Start with half the gold. | Start with half the gold. | `start_gold_pct` 50 |
| 15-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |
| 16-1 | Hurry | Every creature moves 20% faster. | Every creature moves 20% faster. | `speed_pct` 120 |
| 16-2 | No Sling Posts | The Sling Post cannot be built. | Sling Posts cannot be built. | `ban_tower` `sling_post` |
| 16-3 | Twice the Wings | Every group of flyers has twice as many. | Twice as many flyers in every wave. | `count_pct` 200, flyers |
| 16-4 | Thick Shells | Every creature has 2 more armor. | Every creature has 2 more armor. | `armor_add` 2 |
| 16-5 | Five Lives | Start with 5 lives. | Start with 5 lives, or 10 on Relaxed. | `set_lives` 5 |
| 16-6 | Double Trouble | As 9-6. | The final wave is twice as big, with two bosses. | `count_pct` 200, last wave |

Why some of these fit:

- **9-1 No Gates.** The first long road with no choice: the player learns what a long road and tier 4 do before gates come back.
- **9-5 Tier 4 Cap**, **13-5 Tier 4 Cap** and **15-2 Tier 4 Cap.** Wide play on levels whose star asks for something else. 13-5 had Bubble Night until E10-13.3, when no bot build won it.
- **11-5 No Longbows.** Thin Purse left no winning build here. Without the Longbow the player pairs the other counters. It had Thin Purse until E10-13.3.
- **10-1 Stuck Gates.** The level sets the gates so the road passes the hilltops. The player only chooses who sits on them.
- **13-2 Quick Crashers.** The Gatehouse level, with breakers twice as quick: a Gatehouse turns 2 seconds back into 4 or more.
- **13-3 Stuck Gates.** Climbers ignore the gates anyway. The player cannot move them, only guard both routes.
- **15-3 No Bells.** The Fox Den must pair with a Cuckoo Clock or a Scarecrow.
- **Double Trouble** on every boss level, as in regions 1 and 3 to 8. On 10-6 the second Cragback comes 30 s after the first (the wave's `every_ms`), since two at once won no bot build. As on 8-6, this changes nothing on Normal. Two Rumblefoots release 8 Gnawlers, two Squallwings 8 Droppers, inside the spawn bound. Two Old Midnights are two summoners, inside the bound of 7.8.
- A "No Repairs" Twist would fit tower damage well, but it needs a new effect type, so it is a suggestion (16).

## 11. Roguelite and daily

Normal runs and the daily do not change at all: content tiers 0 to 4, tier 3 the top, no tower damage, today's balance (PROGRESSION 3.3, A13 15.7). Everything of regions 9 to 16 reaches the roguelite only through the Advanced run (PROGRESSION 3).

### 11.1 Content tiers for the Advanced run

Each region of 9 to 16 joins the Advanced run when its boss level is cleared, as RULES 14.9 and PROGRESSION 3.3 say. run.json's `tiers` list grows from 4 to 12 entries (A13 15.7, `RunData.MAX_TIERS` 12).

| Tier | Boss level | Towers | Creatures | Bosses | Grid characters |
|---|---|---|---|---|---|
| 5 | `r9_l6` | `firefly_jar`, `tinkers_shed` | `gnawler` | `rumblefoot` | none |
| 6 | `r10_l6` | `lighthouse`, `gingerbread_house` | `lobber`, `leafcloak` | `cragback` | `H` |
| 7 | `r11_l6` | `woodpecker_post`, `nettle_hut` | `potlid`, `wobbler` | `kettlehump` | none |
| 8 | `r12_l6` | `wishing_well`, `cuckoo_clock` | `popthorn`, `drumkin`, `pickpocket` | `boomtum` | none |
| 9 | `r13_l6` | `gatehouse`, `dovecote` | `stiltwalker` | `highstep` | `S` |
| 10 | `r14_l6` | `weather_vane`, `kite_post` | `dropper`, `dartling` | `squallwing` | none |
| 11 | `r15_l6` | `library`, `fox_den` | `goldnose`, `slippet` | `grabblepaws` | none |
| 12 | `r16_l6` | `rooster_coop`, `treehouse` | `fluffle` | `old_midnight` | none |

- `RunData.check` already refuses tower attacks on anything of tiers 0 to 4 (A13 15.5), so normal runs and the daily can never get tower damage.
- Tower damage in the Advanced run: yes, as PROGRESSION 3.4 recommends. Every Advanced run of tier 5 or more includes the Gnawler in its content, so it has tower damage, with repairs at the campaign's prices (A13c 15.24).
- Every Advanced run of tier 5 or more draws its band 3 pack from the band 3 packs with a creature or boss that hurts towers, so its waves always bring one and the Tinker's Shed and Gingerbread House cards are never dead. Tier 5's band 3 packs include at least one with the Gnawler. A13c 15.24 puts this pack in band 2, but a band 2 pack has no room to show a new creature (11.3, RULES 14.3), so G11 asks the DM to change the contract to band 3.

### 11.2 Cards

- Sixteen tower cards, `tower_firefly_jar` to `tower_treehouse`, like today's tower cards (RULES 14.5): "You can build Firefly Jars for the rest of the run."
- Sixteen base perks, one per new tower, each once per run, base perks of their tier as in EXPANSION 9.2. All but one use the stats the cards already use:

| Card | Tower | Effect | Effect data |
|---|---|---|---|
| More Fireflies | Firefly Jar | Deals 3 more damage per hit. | `tower_add` damage 3 |
| Long Arms | Tinker's Shed | Reaches 1 tile further. | `tower_add` reach 100 |
| Polished Lens | Lighthouse | Reaches 1 tile further. | `tower_add` reach 100 |
| Extra Icing | Gingerbread House | Has 150 more health. | `tower_add` health 150 (a new stat, 14.1) |
| Sharp Beak | Woodpecker Post | Deals 2 more damage per hit. | `tower_add` damage 2 |
| Tall Nettles | Nettle Hut | Reaches 0.5 tiles further. | `tower_add` reach 50 |
| Lucky Coins | Wishing Well | Its ring reaches 0.5 tiles further. | `tower_add` reach 50 |
| Loud Cuckoo | Cuckoo Clock | Its ring reaches 0.5 tiles further. | `tower_add` reach 50 |
| Stout Hinges | Gatehouse | Reaches 1 tile further. | `tower_add` reach 100 |
| Swift Doves | Dovecote | Deals 5 more damage per hit. | `tower_add` damage 5. It was 8 until E10-13.3 (6.10): with the Dovecote at 0.6, 5 keeps the card's old share of a tier 1 Dovecote's hit |
| High Pole | Weather Vane | Reaches 1 tile further. | `tower_add` reach 100 |
| Long String | Kite Post | Deals 6 more damage per hit. | `tower_add` damage 6 |
| Quiet Please | Library | Its ring reaches 0.5 tiles further. | `tower_add` reach 50 |
| Sharp Teeth | Fox Den | Deals 3 more damage per hit. | `tower_add` damage 3 |
| Early Bird | Rooster Coop | Its ring reaches 0.5 tiles further. | `tower_add` reach 50 |
| Deep Roots | Treehouse | Deals 4 more damage per hit, more as it grows. | `tower_add` damage 4 |

- No eligibility rule is needed for the Tinker's Shed, Gingerbread House and Gatehouse cards (A13c 15.19, question 14). They are tiers 5, 6 and 9, so only Advanced runs at those tiers hold them. Such a run always has tower damage (11.1), and every band 5 pack shows the Gatecrasher (RULES 14.3). The pack rule of 11.1 keeps the first two useful in every run.
- No new gate, economy or risk cards.

### 11.3 Waves and maps

- New creatures join these run bands: Gnawler, Pickpocket and Dartling in band 2; Lobber, Leafcloak, Popthorn, Stiltwalker, Dropper and Slippet in band 3; Potlid, Wobbler, Drumkin, Goldnose and Fluffle in band 4. A band 2 pack has no room to show another creature as new (RULES 14.3), so the three band 2 creatures first come in band 3 packs, as the Mossbud and the Sleepyhead do.
- Each region adds packs that use its creatures, at least one in each band from its creatures' bands on, plus two band 6 packs for its boss, as EXPANSION 9.3. A pack is eligible only when its tier is at most the run's tier, and only in Advanced runs.
- New creatures in packs show as new, exactly as EXPANSION 9.3 says.
- Each boss pack's third wave carries its boss wave's strength. Rumblefoot's two packs have 300 and 250 (docs/design/TUNING_R9.md). Every later boss has one number for both its packs, fitted so about 60% of the runs that reach it at its own tier win: Cragback 130, Kettlehump 190, Boomtum 200, Highstep 180, Squallwing 105, Grabblepaws 120 and Old Midnight 100 (PROGRESSION 3.3, docs/design/TUNING_R10_13.md 1.5).
- A pack that brings a new creature brings few of them, so the pack teaches it without ending the run. The regions 10 to 13 pass halved the new creature in Potlid camp, Thistle stalls, Wobbly watch and Pebble throw, and Potlid camp's first wave brings 2 Shellbacks behind its Potlids, not 4 (docs/design/TUNING_R10_13.md 1.6).
- Run maps keep their heights (A13 15.3). Tier 6 adds two or three middle segments with hilltops, and tier 9 two or three with stepping stones, using today's ports. A segment holds at most one feature kind. A hilltop segment takes Saltwind Heights' ground and a stones segment Tenfords'.
- Same seed, same tier, same run (RULES 14.8).

### 11.4 The daily

No change. Its content tiers stay 0 to 4 and its top tier stays 3 (PROGRESSION 3.3). A player who has finished region 16 still gets a tier 4 daily, the same as every player who has finished region 8, so the daily stays comparable.

### 11.5 Balance risks

- **Draft dilution.** At tier 12 an Advanced run has 26 tower cards and 26 base perks. Each tower is offered rarely. The bots read PROGRESSION 6.3's bars at tiers 5, 8 and 12. If tier 12 misses them, RULES 14.8's second reading (newer tower cards out of the pool) applies, and a suggestion in 16 offers a fix.
- **Support cards with nothing to do.** 11.2's recommendation covers tower damage and gates. A Weather Vane in a run with few flyers is weak, but flyers come in every band, so it stays.
- **Rooster Coops and packs.** A run's big walkers are its pack leaders. If a Loud Rooster sends too many home, the lever is its beat.
- **Run length.** Repairs are instant and happen in build phases, so they add taps, not minutes. Fluffles and Wobblers add hidden health. Watch the run length bar.

## 12. Balance targets, and what the level designer needs

### 12.1 Win targets

Thoughtful first tries on Normal, as RULES 12.5 sets for later regions:

| Region | First level | Boss level |
|---|---|---|
| 9 | about 80% | about 60% |
| 10 | about 78% | about 58% |
| 11 | about 76% | about 56% |
| 12 | about 74% | about 54% |
| 13 | about 72% | about 52% |
| 14 | about 70% | about 50% |
| 15 | about 68% | about 48% |
| 16 | about 66% | about 45% |

### 12.2 Bot checks

RULES 12.6 and PROGRESSION 6.1 hold, with these additions. Together they show that each later region needs more thinking: a fixed recipe does worse, while a plan that reads the level still wins.

| Check | What it does | Bar |
|---|---|---|
| Plain recipe | RULES 12.6, with tiers 4 to 6 (PROGRESSION 6.1) and repairs: at the start of each build phase, "Repair all" if it can pay, otherwise repair towers in spot order while gold lasts. Then build and upgrade as before | Regions 9 and 10: 15 lives on levels 1 and 2, a win on the rest (RULES 12.6). Regions 11 and 12: a win on levels 1 and 2. Regions 13 to 16: no bar. The report gives how far it gets |
| Hinted recipe | The plain recipe, but its first tower goes on the highlighted spot: the tower the hint names, or for a creature or feature hint, the first tower in 7.7's "It rewards" that the level offers. The region's new towers join its rotation, and it tries every gate placement | Wins every level on Normal |
| Best search | As RULES 12.6 | A three-star win on Normal on every level. No single tower kind earns three stars alone (RULES 12.6, No super tower) |
| Gates matter | With the best search's towers, the share of gate placements that still win | Falls from region to region: about 60% in region 9, about 25% in region 16 |
| Tall and wide | PROGRESSION 6.1 | Both win on every level with a top tier of 5 or 6 |
| Tower damage | What the plain recipe and the best search spend on repairs, as a share of all gold the level gives | Plain recipe: 3 to 8% in region 9, rising to 8 to 15% in region 16. Above 20% on any level, tower damage is too strong there. Below 2% from region 10 on, too weak |
| New towers in use | Each new tower shows up in a bot three-star win in its region and in the region after | A tower that never shows up is a flag for the game designer |
| First sight | A new creature's first wave, alone | Costs the plain recipe at most 2 lives |
| Twists | RULES 13 | The bots win every Twist on Normal |
| Length | Minutes at 1x | Within 8.3's targets |
| Advanced run | PROGRESSION 6.3 | At tiers 5, 8 and 12 |

### 12.3 What the level designer needs

- The tables of 8.3 and 8.4, the starting tower lists and six rules of 8.2, the Twists of 10, and the boss strengths of 7.3.
- Map rules: 3.2 (each fork's stretch within 11 rows), 3.3, and the features in 4.4 to 4.7.
- **Reach matters.** From 9-4 on, every map has spots right beside the road, spots one tile back and spots two tiles back, so the reach of each attacker (5.2) decides which spots are safe. On 9-4 the highlight shows a spot two tiles back.
- **Hilltops** (region 10 on): 2 to 4 per map, each watching a fork or a bend that matters.
- **Flight lines** (region 14 on): spots under each entrance's straight flight line, and spots where a vane can bend a line over anti-air and away from the costly spots.
- **Waves:** each new creature first alone; the gaps of 8.3; the limits of 7.8; and from 9-4 on, a creature that hurts towers in at least one wave in four.
- **Ids:** `r9_l1` to `r16_l6`. campaign.json gets regions 9 to 16 with the ids of 13.1.
- **Level cards:** the line "Creatures here can damage towers." shows on every level from 9-4 on (5.9).

## 13. Names

Bart approved these names on 2026-12-03. Ids are lowercase with underscores, as today. I checked each against docs/art/NAMES.md and the ids in data/stats/: none is in use, and none shares a first word with a tower, path or creature already in the game, except where noted.

### 13.1 Regions

| Region | Name | Id |
|---|---|---|
| 9 | Copper Gorge | `copper_gorge` |
| 10 | Saltwind Heights | `saltwind_heights` |
| 11 | Heatherfold | `heatherfold` |
| 12 | Fairmeadow | `fairmeadow` |
| 13 | Tenfords | `tenfords` |
| 14 | Breezy Downs | `breezy_downs` |
| 15 | Blossomvale | `blossomvale` |
| 16 | Dawnreach | `dawnreach` |

### 13.2 Towers and their tier 3 paths

| Region | Tower | Id | Path 1 | Path 2 |
|---|---|---|---|---|
| 9 | Firefly Jar | `firefly_jar` | Firefly Swarm (`firefly_swarm`) | Far Flicker (`far_flicker`) |
| 9 | Tinker's Shed | `tinkers_shed` | Master Tinker (`master_tinker`) | Patch Crew (`patch_crew`) |
| 10 | Lighthouse | `lighthouse` | Storm Lamp (`storm_lamp`) | Sweeping Lamp (`sweeping_lamp`) |
| 10 | Gingerbread House | `gingerbread_house` | Gingerbread Manor (`gingerbread_manor`) | Candy Cane Fence (`candy_cane_fence`) |
| 11 | Woodpecker Post | `woodpecker_post` | Ironbeak (`ironbeak`) | Twin Beaks (`twin_beaks`) |
| 11 | Nettle Hut | `nettle_hut` | Great Nettle (`great_nettle`) | Nettle Patch (`nettle_patch`) |
| 12 | Wishing Well | `wishing_well` | Golden Well (`golden_well`) | Deep Well (`deep_well`) |
| 12 | Cuckoo Clock | `cuckoo_clock` | Grandfather Clock (`grandfather_clock`) | Town Clock (`town_clock`) |
| 13 | Gatehouse | `gatehouse` | Stone Gatehouse (`stone_gatehouse`) | Barbican (`barbican`) |
| 13 | Dovecote | `dovecote` | Royal Dovecote (`royal_dovecote`) | Dove Flock (`dove_flock`) |
| 14 | Weather Vane | `weather_vane` | Tall Vane (`tall_vane`) | Whirling Vane (`whirling_vane`) |
| 14 | Kite Post | `kite_post` | Box Kite (`box_kite`) | Kite Train (`kite_train`) |
| 15 | Library | `library` | Archive (`archive`) | Rooftop Library (`rooftop_library`) |
| 15 | Fox Den | `fox_den` | Silver Fox (`silver_fox`) | Leaping Fox (`leaping_fox`) |
| 16 | Rooster Coop | `rooster_coop` | Loud Rooster (`loud_rooster`) | Dawn Chorus (`dawn_chorus`) |
| 16 | Treehouse | `treehouse` | Mighty Oak (`mighty_oak`) | Acorn Storm (`acorn_storm`) |

Notes:

- "Kite Post" shares "Post" with the Sling Post and the Woodpecker Post. That is a building word, like "Cottage", and the shapes differ.
- "Tinker's Shed" has an apostrophe. Its id has none.
- I avoided "Pepper" (the Spice Kitchen is a pepper mill), "Beacon" (the Beacon Lantern), "Loft" (the Longbow Loft), "Night" (the Night Bell), "Hush" (the Hush Bell) and "Great Bow" style names that echo the Giant Bow.
- The Rooster Coop has the region 16 rooster. The Weather Vane must not carry a rooster on top, so the two never look alike (art director).

### 13.3 Creatures and bosses

| Region | Creature | Id | Boss | Id |
|---|---|---|---|---|
| 9 | Gnawler | `gnawler` | Rumblefoot | `rumblefoot` |
| 10 | Lobber, Leafcloak | `lobber`, `leafcloak` | Cragback | `cragback` |
| 11 | Potlid, Wobbler | `potlid`, `wobbler` | Kettlehump | `kettlehump` |
| 12 | Popthorn, Drumkin, Pickpocket | `popthorn`, `drumkin`, `pickpocket` | Boomtum | `boomtum` |
| 13 | Stiltwalker | `stiltwalker` | Highstep | `highstep` |
| 14 | Dropper, Dartling | `dropper`, `dartling` | Squallwing | `squallwing` |
| 15 | Goldnose, Slippet | `goldnose`, `slippet` | Grabblepaws | `grabblepaws` |
| 16 | Fluffle | `fluffle` | Old Midnight | `old_midnight` |

Notes:

- Drumkin and Boomtum go together on purpose: the boss is the big drummer of the parade the Drumkins march in. Drumkin replaced my first name, which belongs to a character in a children's book series (art director, DM, 2026-12-03).
- "Old Midnight" joins Old Tusk and Old Hayrick as an "Old" boss. It is the final boss, and the name says what it is: the last of the night.
- Names I set aside: Flinger (too close to Flitter), Burrbag (too close to Burrowbelly), Pilferer (too close to Pickpocket), Huffer (it sat badly next to the Puffball), and several "-ling" names (Hootling already has one).

## 14. Engineering impact

### 14.1 Contract changes (architect)

A13 already plans six tiers, maps of 20 rows, 32 spots, 32 tower kinds, 16 region thresholds, 12 run tiers and the tower damage engine. These are the changes this design asks for. Each region's new abilities can come as their own amendment (E9.1 to E16.1), as A13 15.11 plans. Contract block A13c answered every one (docs/ARCHITECTURE.md 15.19 to 15.25), and RULES.md 17.2 lists where the rules now stand.

Tower damage (A13 15.5):

1. **Repairs only in a build phase.** A13 allowed BUILD and WAVE. In a wave, `repair_tower` refuses, with a new refusal the architect names, and the UI says "Repairs wait until the wave is over." (5.5).
2. **"Repair all."** A command that repairs every damaged and knocked out tower, all or nothing, refused with `&"too_poor"` when the gold is short, and a query for its total price (5.5).
3. **Attack damage does not scale with strength** (5.2). A13 assumed it did.
4. **The attack timer is a countdown,** run like gate breaking: slowed by a slow, stopped while held, hovering or napping (5.2). An attack due while out of reach or hushed is lost. The save keeps the time left in place of `tower_at`.
5. **`tower_attack` gains a pick:** the nearest tower (A13's), the most costly tower (most gold paid in; ties by distance, then spot order), or every tower in reach (stomps and drops).
6. **Bursts:** a new creature field, damage and reach, landing on every tower in reach when the creature is popped, not when hushed. The `tower_damage` switch counts bursts as well as `tower_attack`.
7. **Decoys:** the Gingerbread House is taken first by single-target attacks (6.4). **Thorns:** the Candy Cane Fence hits each attacker back, landing at the start of the next towers step (7.5).
8. **Knock-outs reset** a Lighthouse's build up and a Treehouse's growth (5.4).
9. **Health in `tower_add`,** for the Extra Icing perk (11.2).
10. Confirmed as A13 assumed: an upgrade keeps the damage taken; knocked out, not destroyed; the repair price formula with `repair_pct` 40; sell value is the refund less the repair price; nothing repairs by itself; `&"knocked_out"` refuses upgrades.

Creatures (7):

11. `lives` 0 (the Pickpocket) and a gold take that scales with strength (7.2, Steal).
12. Cloak reach (Leafcloak, Cragback), worked out with hiding.
13. Lend armor (Potlid, Kettlehump) and drum speed (Drumkin, Boomtum), each with an amount and a reach, worked out once a tick.
14. A hit cap in percent of max health (Wobbler, Kettlehump), applied last.
15. Climbing (Stiltwalker, Highstep) on the breaker route, Highstep breaking the gates it climbs, and sturdy gates stopping climbs.
16. Slippery (Slippet, Grabblepaws).
17. Fluff (Fluffle): back to full after a time with no damage.
18. Old Midnight's cloak can reuse Burrowbelly's dig timing, with its own look.

Towers (6):

19. Sixteen new tower kinds and their fields: chain jumps and jump reach; mends; build up step, most and keep; decoy; thorns; pecks; stings; the Well's percent; holds; the Gatehouse's factor and reach; whole-map range; vanes and hovers; flyer lines; hushes; the Fox Den's multiplier; crowing; growth.
20. **A per-level tower list,** at most 12 kinds, replacing RULES 12.2's "every tower brought so far" for regions 9 to 16, and the level card shows the list (8.2). LevelData already holds a `towers` list (contract 2.4), so no new key is needed: tests/levels/ checks the limit of 12.

Map and movement:

21. Grid characters `H` (a hilltop spot) and `S` (a stepping stone road tile), with the checks of 4.4 and 4.5.
22. Speed: drums, stones and slows multiply (7.2).
23. Flyer lines with one bend at a vane, fixed when the flyer appears, and the remaining line length for targeting (6.11).

Statuses, ticks and saves:

24. New creature statuses: stung, pecks, held (with its 2.0 s rest), hushed, lent armor, drummed, cloaked, and the Fluffle's count. New tower state: health, build up, growth, and each beat tower's timer.
25. The tick order of 7.5.
26. Save fields and far ceilings for all of the above, the A13 way. Nothing in regions 1 to 8 changes, so every save from before A13 loads as today.


### 14.2 Per area

| Area | Work |
|---|---|
| game-designer | data/stats: 16 towers (tiers 1 to 3 now, 4 to 6 in the second pass), 14 creatures, 8 bosses, `health` on every tower block, `repair_pct` and `region_stars` in rules.json. After the contract defines the fields |
| sim-engineer | Every rule of 5, 6 and 7, the tick order of 7.5, saves |
| level-designer | 48 levels, campaign.json, tests/levels/ for the new map rules (4.4, 4.5, 4.6), tower lists (8.2) and the tower damage switch |
| ui-engineer | Repair and Repair all, the health row, the knocked out line, the hilltop line, the Growth row, "Whole map", the tower list on the level card, the How to play page (5.9). Tower panel rows for each new number in 6, with before and after values on upgrades (RULES 9.5): jumps, build up, mends, health, thorns, pecks, sting, extra gold, hold, break time, hover, growth |
| render-engineer | Health bars, cracks, knocked out towers, hilltops, stepping stones, bent dotted flight lines, sturdy gates, the climb icon, new shots (chain, beam, sweep, dove, acorn) and status marks |
| art-director | 8 grounds, 16 tower silhouettes with 6 tier marks each, 14 creatures, 8 bosses, status marks, the knocked out mark, names check (13) |
| audio-engineer | Tower hit, knock-out and repair sounds, a crow, a cuckoo, a chime for holds, bursts, a "shh" |
| roguelite-engineer | Run tiers 5 to 12, 16 tower cards and 16 perks, packs and segments, the dead card rules of 11.2 |
| balance-analyst | The checks of 12.2, the tower damage report, the Advanced bars at tiers 5, 8 and 12 |

## 15. Open questions

Each has my recommendation. Bart is asleep, so I made each call and marked it provisional.

1. **Names.** Recommended: Bart sees the list of 13 with the art director's silhouettes, as at hard stop B. Bart approved every name on 2026-12-03, the Drumkin included.
2. **One creature in regions 9, 13 and 16.** Recommended: keep. Region 9 already teaches three tiers and tower damage, region 13 a feature and a gate rule, and region 16 is the exam. Fourteen creatures and eight bosses is close to Bart's "new enemies" in every region.
3. **Repairs only between waves.** A13 assumed during waves too. Recommended: build phases only, for one thumb play and calm planning (5.5).
4. **Tower attack damage not scaled by strength.** Recommended: yes, so a bite means the same everywhere (5.2).
5. **Slows slow the attack timer.** Recommended: yes, or a Bell would make biters bite more (5.2).
6. **Knocked out, not destroyed.** Recommended: knocked out (5.4).
7. **Health 100 at every tier.** Recommended: yes, as PROGRESSION 4.2 recommends. The Gingerbread House is the one exception.
8. **Repair price 40% of the gold in the tower when knocked out.** Recommended: 40, tuned in region 9's balance pass against the repair share targets of 12.2.
9. **Repair all is all or nothing.** Recommended: yes (5.5).
10. **At most 12 towers per level, hand-picked.** Recommended: yes, replacing RULES 12.2 for regions 9 to 16, with the list on the level card (8.2).
11. **Tier 6 on 9-6, one level after PROGRESSION's 9-5.** Recommended: 9-6, so 9-5 teaches only the Tinker's Shed (8.2). Decided by the DM on 2026-12-03, provisional for Bart. PROGRESSION 1.2 now agrees.
12. **Two exceptions to PROGRESSION's growth:** Wells grow slower, because gold compounds, and the Tall Vane's reach grows past 0.5, because reach is its whole job (6.18). Recommended: yes. Decided by the DM on 2026-12-03, provisional for Bart.
13. **The daily never gets regions 9 to 16.** Recommended: yes, as the DM's task says. A finished player's daily stays tier 4.
14. **Dead cards in Advanced runs.** Answered by A13c 15.19: no rule is needed, because only Advanced runs at tiers 5 to 9 hold these cards, and those always have tower damage and a gate breaker. The pack rule of 11.1 keeps the first two useful (11.2).
15. **Rows in view.** The 11 row stretch rule assumes about 12 rows show on the Fold5 cover. Recommended: the architect confirms the number for every screen of A13 15.4. Answered by A13c 15.19: 12 full rows on the Fold5 cover (13 in immersive mode), 13 on the inner screen, and 10 on 20:9 and 16:9 phones. The Fold5 is the design target, so stretches stay within 11 rows, and on other phones a stretch may need a short scroll (RULES 3.1).
16. **Hush does not stop gate breaking.** Recommended: right, because a hushed breaker waiting at a gate could keep a wave running forever (6.13). A13c 15.19: as recommended.
17. **Stepping stones are not a slow.** Recommended: right, so they never fight the slow slot, a wake or the Fox Den (4.5). A13c 15.19: as recommended.
18. **Treehouse growth needs full health at the wave's end.** Recommended: yes, it ties the tower to tower damage, and a Tinker's Shed can mend it in time (6.16). A13c 15.19: as recommended.
19. **Level length of 8 to 12 minutes at 1x.** Recommended: keep, with saves that resume at the exact moment.

## 16. Suggestions beyond the task

These go beyond Bart's request, so none is in the plan above.

- **A "No Repairs" Twist.** Tower damage with no repairs at all. It needs a new effect type.
- **A run card "Repairs cost half."** A new economy card for Advanced runs. It needs a new effect type.
- **A small mark in the wave preview for creatures that hurt towers.** Useful, but it goes beyond brief 3.5, like the "packed" mark Bart was not asked about.
- **Fewer new tower cards per Advanced run.** If tier 12 dilutes the draft, an Advanced run could draw its new tower cards from its three newest tiers only.
- **Showing a creature's attack reach when it is tapped,** as a dashed ring, like a tower's range ring.
- **Hilltops and stepping stones in the map maker.** Each fits a tool as plain as those of CUSTOM_MAPS 2.4: a Hilltop tool that paints spots on knolls (at most 4, within a quarter of the spots) and a Stones tool that paints stone road (runs of 1 to 3, at most 8, never beside another feature). They need a new custom map format (A13c 15.20), so they wait for Bart.
