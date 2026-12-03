# Forkline map maker: custom maps

Bart's request of 2026-12-02: "add a new thing where users can design their own maps. This is a separate section, they can define the map, the bad guys per level, and towers available for their map. They can save these and replay them, and there will be a scoreboard."

This file gives the player-facing rules of the map maker. It keeps the DM's calls:

- No network, so no sharing, import or export. Maps live in the app's own storage on this phone.
- Only towers and creatures the player has unlocked in the campaign can be used.
- The My maps board uses the level score of docs/design/PROGRESSION.md, section 2.
- Editing a map clears its best (PROGRESSION open question 15).

The data shape, storage and load checks are in docs/ARCHITECTURE.md, change block A13, section 15.9. Where this file needs that section to change, the request is in section 10. Where Bart's words left a choice open, the choice made here is marked **Provisional** and listed again in section 9 with a recommendation. Every number is a starting target. Folded into RULES.md, 2026-12-03 (task G11). The DM accepted this file for the build, provisional until Bart sees it. RULES 20 now holds the map maker's rules of play, its limits and its unlock rule, and points here for the screens, the editor, the checks and the strings. Everyone builds from RULES.md. Where the two differ, RULES.md wins. Changed here in G11: the `limits` and `crowded` lines take creature names from the data (3.3, 5.2, and 5.2's notes); the Potlid and the Drumkin get per-wave limits, as contract block A13c sets them (3.6, 5.2); hilltops and stepping stones are not offered yet, as A13c decided (4.7); no level of regions 9 to 16 can be copied (1.4); tower damage counts creatures that burst (1.3, 4.1, 4.6, 8); and sections 9 and 10 are answered by contract blocks A13b and A13c.

Changed after Bart's decisions of 2026-12-03 and the editor's build (U14b, U14c). A map whose top tier is above 3 allows at most 12 towers (Bart), with its play check row (5.2) and Setup's two refusals (4.1, 4.2). A new map starts at tier 3 when more than 12 towers are unlocked (the DM's call; 1.4, 4.1, 4.3, 9 question 15). The strings the editor added join 2.1, 2.7, 4.1 and 8: the lines for a failed write, "Not unlocked yet", the tower limit lines, the sheets' Close, Done and Cancel buttons, and the place of the Info section. Contract block A13d builds the limit (docs/ARCHITECTURE.md 15.9, 15.26).

## Contents

1. Where it lives
2. The editor
3. Waves
4. Setup
5. Checks
6. Playing a custom map
7. Fair play
8. Every player-facing string
9. Open questions
10. What the contract needs

## 1. Where it lives

### 1.1 Opening the map maker

- A fourth button on the Play screen (the mode screen), under Daily: "Map maker", with the line "Make your own maps, then play them." The Scores button stays at the bottom (PROGRESSION 5.1).
- **Provisional:** it opens with the roguelite, at 12 stars (rules.json `run_stars`). Until then it shows the roguelite's locked line: "Locked. Needs 12 stars, you have 3."
- Why 12 stars: by then the player has cleared at least four levels and met gates, so there is enough to build with. It is the same bar as the other extra modes, so there is one rule to learn. A player with two stars a level gets there after region 1, and a player with one star a level after region 2 (RULES 16). There is no grind wall.
- The "My maps" tab of the Scores screen shows from the same moment.

### 1.2 The My maps screen

- The Map maker button opens a screen titled "My maps".
- At the top: the buttons "New map" and "Copy a level" (1.4), and the line "Maps: 7 of 50."
- Then one row per map. **Provisional:** sorted by name, A to Z, ignoring case. Names are unique (1.5), so the order is fixed and a map is easy to find. The My maps board (PROGRESSION 5.5) uses the same order.
- Each row: the name, then "11 rows. 10 waves." and one of "Best: 4,500", "No score yet" or "Not ready to play". The map with the saved custom game also shows "Saved game: wave 3 of 10." or "Saved game: ready to start."
- A tap on a row opens its map card (1.3).
- With no maps: "No maps yet. Tap New map to make one, or copy a level you have cleared."
- With no room left: New map, Copy a level and Copy make nothing and say "There is no room for another map. Delete one to make another."

### 1.3 The map card

A sheet over the list, like a level card.

- Title: the map's name.
- "11 rows. 3 entrances. 12 waves."
- "650 gold. 2 gates. Towers up to tier 3."
- The allowed towers, by silhouette.
- When its waves bring a creature that hurts towers (4.6): "Towers can be damaged on this map."
- "Best score: 4,500" or "No score yet".
- Buttons: "Play" (the main button), "Edit", "Copy" and "Delete".
- A map that is not ready says "Not ready to play. Edit it to see what to fix." Play is turned off and Edit is the main button.
- The map with the saved custom game says "Your saved game is on wave 3 of 10." or "Your saved game is ready to start." Its buttons are "Resume" (the main button) and "Start over" in place of Play, then Edit, Copy and Delete. Start over asks the question of 6.2.
- There is no Normal or Relaxed choice. Custom maps are always Normal (6.1).
- Counts use the plain plural: "1 entrance", "0 gates", "1 wave".

### 1.4 New map, Copy a level, Copy and Delete

**New map** makes a map with these defaults and opens it in the editor on the Map tab.

| Part | Default |
|---|---|
| Name | "My map 1", or the next free number (1.5) |
| Rows | 11, all ground |
| Waves | One: 6 Scamps from entrance A, starting at 0 s, 1.5 s apart, strength 100% |
| Towers | Every unlocked tower allowed |
| Top tier | The highest the player has unlocked, or 3 when more than 12 towers are unlocked (4.3) |
| Starting gold | 300 |
| Gates | 0 |

**Copy a level** (**Provisional**) opens a screen titled "Copy a level", with the line "Pick a level you have cleared. Its map, waves and setup become a new map of yours." It lists every cleared campaign level, by region, under headings such as "Region 1: Lantern Hill", each row with the level's number and name as the campaign shows them. A tap makes a new map and opens it in the editor.

- It copies the grid, the waves, the towers, the starting gold, the gates and the top tier. Each wave's strength is written out on the wave: the wave's own strength, or else the level's.
- It does not copy the hint, the star rules or the Twist. Twists are not offered.
- The name is the level's name, numbered if taken (1.5).
- Only levels of 13 rows or fewer, whose features the map maker offers (2.2, 4.7). Every level of regions 1 to 8 qualifies. No level of regions 9 to 16 does: each has 14 rows or more (EXPANSION2 3.1).
- A copied level is ready to play at once, since every campaign level passes the checks of section 5.

**Copy**, on a map card, makes a copy with the next free name (1.5) and no best, and opens the copy in the editor.

**Delete**, on a map card, asks first. Title "Delete this map?", line "The map and its best score are gone for good." When the saved custom game is on this map, the line goes on: "Your saved game on it ends too." Buttons "Delete map" and "Keep map". There is no undo afterwards.

### 1.5 Names

- 1 to 24 characters. Allowed: the letters A to Z and a to z, the digits 0 to 9, the space, and `' - . , ! ?` (A13 15.9). Other characters do not appear when typed. A run of spaces becomes one space, and spaces at either end are dropped.
- **Provisional:** names are unique among the player's maps, ignoring case.
- Rename: tap the name at the top of the editor. A box opens with the title "Rename map", the name field, the line "Letters, numbers, spaces and ' - . , ! ? only. Up to 24.", and the buttons "Rename" and "Cancel".
  - Empty after cleaning: "Give the map a name." The old name stays.
  - Already used: "You already have a map with that name." The old name stays.
- New maps: "My map N", with the lowest N from 1 whose name is free.
- Copies: if the name ends in a space and a number, the number goes up by one until the name is free. Otherwise " 2" is added, then " 3" and so on. If that makes the name longer than 24, the part before the number is cut short, and any space at its end dropped, until it fits. "Twin Forks" copies to "Twin Forks 2", and that copies to "Twin Forks 3".
- Copy a level uses the level's name, numbered the same way if taken. Every level name fits these rules: all are 16 characters or fewer, from the allowed set.
- A name only ever shows as plain text. When a sentence puts a period right after a name that ends in ".", "!" or "?", that period is left out: "Map: Help! Wave 3 of 10."

### 1.6 Where maps are kept

- In the app's own storage, on this phone only. Nothing is sent anywhere. There is no import, export or sharing.
- At most 50 maps (A13 15.9).
- Each map keeps its name, grid, waves, allowed towers, top tier, starting gold, gates and best.

## 2. The editor

### 2.1 The screen

| Part | What it does |
|---|---|
| "Done" | Leaves to My maps. Android back does the same, or closes an open sheet first. |
| The name | Tap to rename (1.5). |
| "Undo" | Takes back the last change (2.6). Off when there is nothing to undo. |
| Tabs | "Map", "Waves" and "Setup". |
| Status line | On every tab. "Ready to play." or the first problem (section 5), with "+2 more" when there are more. A tap opens "What to fix" (5.1). After a write fails, it says so instead (2.7). |
| "Play" | Starts the map (6.1). Off until the map is ready. |
| Best line | Only while the map has a best: "Changing this map clears its best score of 4,500." |

- The editor is built for one thumb, portrait first. On the Map tab the whole map is in view and never scrolls (2.2). The tools, Undo and Play sit low on the screen, in reach of a thumb, as far as the layout allows. Every control is at least 48 dp (`Layout.MIN_TOUCH`). The ui-engineer places the parts. The landscape layout shows the same parts.
- There is no tutorial. On a new map the status line leads the way, because the checks come in a useful order: add the village, add an entrance, join them with road, add a build spot.

### 2.2 The Map tab

- 7 columns and 8 to 13 rows (set in Setup, 4.1). **Provisional:** never more than 13, so the map never scrolls and a drag can paint (2.3). Its cells are the size the battle gives a map of that height (contract 7.4).
- The map shows in the game's own map art, as in play: ground with its scenery, roads, build spots, sockets, entrances with their letter signs, the village and map features. The ground's look follows the first map feature on the map, as on run maps.
- On a 13 row map the bottom row stays empty (RULES 3.1). It is shaded with a pattern, never by color alone.
- Under the map, the tools. Each has an icon and its name. The picked tool has an outline, so it reads by shape. Road is picked when the editor opens.

| Tool | Shown |
|---|---|
| "Road" | Always |
| "Build spot" | Always |
| "Socket" | Always |
| "Entrance" | Always |
| "Village" | Always |
| "Erase" | Always |
| "Tunnel" | Once unlocked (4.7) |
| "Bridge" | Once unlocked |
| "Ice slide" | Once unlocked |
| "Stumps" | Once unlocked |

- Picking a tool shows its hint in the status line until the next touch on the map (section 8).
- **Provisional:** the editor draws no route lines. Play shows them in every build phase (RULES 7.5).

### 2.3 Taps and drags

- A finger that lifts within 24 px of where it went down is a tap, the same deadzone buttons and the battle map use. A finger that moves 24 px or more is a drag.
- A tap paints the tile under the finger.
- With Road, Build spot, Socket, Erase, Tunnel and Ice slide, a drag paints the tile where it began and then every tile the finger passes over, in order. Each tile it paints joins the one before it to the north, south, east or west. When the finger cuts across a corner, or moves faster than the touch updates, the tiles in between are painted too, first along the row, then along the column. So a road drawn in one drag never has a gap.
- With Entrance, Village, Bridge and Stumps, a drag acts once, on the tile where the finger lifts.
- A drag that stays on one tile acts as a tap.
- A drag skips, with no message, any tile its tool cannot paint. If it skipped one because of a limit (2.5), that limit's message shows when the finger lifts.
- A tap on a tile its tool cannot paint changes nothing and shows why (2.5).
- One tap or one drag is one change for Undo.

### 2.4 The tools

Plain tiles are ground, road and build spots. Marked tiles are sockets, entrances, the village and feature tiles (tunnel, bridge, ice slide and stump).

| Tool | What it does |
|---|---|
| Road | Turns a plain tile into road. |
| Build spot | Turns a plain tile into a build spot. |
| Socket | Turns a plain tile into road with a gate socket. |
| Entrance | Turns a plain tile on the map edge into an entrance. It takes the first free letter, A to D. |
| Village | Turns a plain tile into the village. If the map has one already, it moves, and its old tile becomes road. |
| Erase | Turns any tile back into ground. |
| Tunnel | Turns a plain tile into a tunnel tile. |
| Bridge | Turns a plain tile that is not on the map edge into a bridge. |
| Ice slide | A drag lays slide tiles that point the way the finger went: each tile toward the next one, and the last tile the same way as the one before it. It also turns any slide tile it passes. A tap on a plain tile lays one slide pointing south. A tap on a slide turns it a quarter turn clockwise: south, west, north, east. |
| Stumps | A tap lays one stump. The first two are the crescent pair and the next two the star pair. If a pair has lost a stump, the next tap lays that stump's twin. |

- "Next to" always means north, south, east or west.
- **Provisional:** a letter stays with its entrance. Erasing an entrance frees its letter, and the next entrance added takes the first free letter. So erasing entrance B and adding an entrance elsewhere makes a new B, and the wave groups from B now come from there. Letters never shift by themselves.
- A map with entrances A and C has a gap in its letters. The check says so (section 5), and adding an entrance fills B.
- Changing the number of rows (4.1) can leave an entrance off the edge. The check says so.

### 2.5 Refusals while painting

A refusal changes nothing. Its message shows in the status line until the next touch on the map, and the game's short refusal sound plays.

| When | Message |
|---|---|
| A tool that paints plain tiles, on a marked tile | "Erase this tile first." |
| An entrance off the map edge | "Entrances go on the edge of the map." |
| A fifth entrance | "A map has at most 4 entrances." |
| A 33rd build spot | "A map has at most 32 build spots." |
| A ninth socket | "A map has at most 8 sockets." |
| A socket next to a tunnel tile | "A socket can't go next to a tunnel." |
| A tunnel tile next to a socket | "A tunnel can't go next to a socket." |
| A seventh tunnel tile | "A map has at most 6 tunnel tiles." |
| A bridge on the map edge | "A bridge can't go on the edge of the map." |
| A fourth bridge | "A map has at most 3 bridges." |
| A bridge next to a bridge | "Two bridges need a road tile between them." |
| A fifth stump | "A map has at most 2 pairs of stumps." |
| A stump next to its twin | "Twin stumps can't be next to each other." |
| Any tool but Erase on the bottom row of a 13 row map | "On a 13 row map the bottom row stays empty." |

- When more than one refusal applies, the first in the table shows.
- Erase never refuses. The Ice slide tool may paint over slides. The Village tool moves the village instead of refusing.
- The limits: 4 entrances, 32 build spots (`LevelData.MAX_SPOTS`, A13 15.3), 8 sockets, 6 tunnel tiles, 3 bridges and 2 pairs of stumps, as RULES 3.2 to 3.9 and the contract set them.

### 2.6 Undo

- Undo takes back the last change. A tap, a drag, a rename, and one change in Waves or Setup are each one change.
- It goes back up to 50 changes. There is no redo.
- Undo opens the tab of the change it takes back.
- The list of changes starts empty each time the editor opens.

### 2.7 Keeping changes

- **Provisional:** there is no Save button. The map keeps every change by itself. It is written when the player leaves the editor, taps Play, or the phone switches away from the game. If the app closes during an edit, the map keeps every change up to that moment.
- A map that is not ready is kept as it is, and shows "Not ready to play" in the list.
- If a write fails, the last good copy stays on disk, and the editor keeps the changes while it is open. Until a later write works, the status line says "This map could not be saved. Your changes stay while this editor is open." Play writes the map first, so it does not start then, and the status line says the same.
- Done and the back button write the map too. If that write fails, they ask first. Title "Leave without saving?", line "This map could not be saved. If you leave, your latest changes are lost.", buttons "Leave" and "Keep editing".
- Any change to the map, its waves or its setup clears the map's best score. Renaming does not. If every change is undone before the player leaves, the best stays.
- Opening the editor on the map with the saved custom game asks first. Title "Edit this map?", line "Your saved game on it ends. Nothing from it is recorded.", buttons "Edit map" and "Keep saved game". So a score never lands on a changed map.

## 3. Waves

### 3.1 What a wave is

A map has 1 to 40 waves. A wave has a strength and 1 to 8 groups. A group is one kind of creature, how many, the entrance, when the group starts and the gap between its creatures. Waves play exactly as campaign waves do (RULES 12.5): each group's first creature comes at its start time after the wave starts, then one more every gap. Groups run side by side.

### 3.2 The Waves tab

- One row per wave: "Wave 3", then its groups as the folded wave preview shows them (silhouette, how many, entrance letter), then "Strength 120%" when the strength is not 100%.
- "Add a wave" at the end of the list. It adds a copy of the last wave, one strength step higher (3.5). With no waves, it adds the default wave (3.7). At 40 waves it says "A map has at most 40 waves."
- A tap on a row opens that wave.

### 3.3 One wave

- Title: "Wave 3".
- "Strength", with minus and plus buttons, shown as "120%". Under it: "Creatures have 120% of their usual health and gold." At 100%: "Creatures have their usual health and gold." Strength works as RULES 6.4 says: it scales health, heal and regrow amounts, bounties and the clear bonus, and never armor or speed.
- "Creatures: 46 of at most 120." The number counts a creature that splits as itself and what it splits into, so each Puffball counts as 4. For each such creature in the wave, the line adds a sentence built from the data: its name and 1 plus its split count, as in "Each Puffball counts as 4."
- The groups, in order. Each row: silhouette, the creature's name, and "12 from entrance A. Starts at 6 s, 1.5 s apart." A tap opens the group (3.4).
- "Add a group" adds the default group (3.7). At 8 groups it says "A wave has at most 8 groups."
- "Copy wave" puts a copy right after this wave, with the same strength.
- "Delete wave" deletes it at once. Undo brings it back.

### 3.4 One group

A sheet titled "Group".

| Row | Control | Shown as |
|---|---|---|
| "Creature" | Tap to pick | Silhouette and name |
| "How many" | Minus and plus buttons | "12" |
| "Entrance" | One button per entrance letter on the map | "A" |
| "Starts" | Minus and plus buttons | "6 s into the wave" |
| "Gap" | Minus and plus buttons | "1.5 s apart" |

- Under the rows: "The last one comes at 13.5 s." That is the start plus the gap times one less than how many.
- Buttons "Delete group" and "Done".
- The picker is titled "Pick a creature". It shows every unlocked creature in the order the campaign brings them (RULES 12.2), with "Flies" under each flyer. Then comes the heading "Bosses" and every unlocked boss, in region order. The Puff is never offered: it only comes out of Puffballs.
- How many: 1 to 120. A boss group holds 1 or 2. Picking a boss sets how many to 1.
- On a map with no entrance, the Entrance row shows "A" alone.

### 3.5 Value lists

Each minus and plus button moves along a list. Holding one repeats it. A value that is not on its list, such as one from a copied level, is kept and shown as it is, and the next step goes to the nearest listed value in that direction.

| Value | List |
|---|---|
| Strength | 50% to 200% by 10; then 225, 250, 275 and 300; then 350 to 500 by 50; then 600 to 1,000 by 100 |
| Starts | 0 to 10 s by 0.5; then 11 to 20 s by 1; then 22 to 30 s by 2; then 35 to 60 s by 5 |
| Gap | 0.05 to 0.5 s by 0.05; then 0.6 to 2 s by 0.1; then 2.5 to 6 s by 0.5; then 8, 10, 12, 15 and 20 s |
| How many | 1 to 120 by 1. A boss: 1 or 2. |

- Times show in seconds with no trailing zeros: "0.05 s", "1.5 s", "12 s".
- Every listed time is a whole number of milliseconds and a multiple of 50, as level data needs (contract 2.4).
- Every campaign gap except 2.4 s, and most campaign start times, are on the lists.

### 3.6 Limits for one wave

| What | At most in one wave | Why |
|---|---|---|
| Creatures, each Puffball counting as 4 (itself and its 3 Puffs) | 120 | The game's limit for any wave (RULES 12.5) |
| Bosses | 2 | Two bosses at once is the most the campaign brings, in Double Trouble |
| Menders | 20 | Two waves can run at once, and a game holds at most 40 healers on the map (contract 5.6) |
| Hootlings | 6 | As in the campaign, so the wake checks stay cheap (RULES 12.5) |
| Mistwisps | 6 | As in the campaign, so the mist stays readable (RULES 12.5) |
| Potlids | 6 | As in the campaign, so two waves stay inside the game's limit of 40 creatures that lend armor or drum (EXPANSION2 7.8, contract 15.23) |
| Drumkins | 6 | As for Potlids |

- As in the campaign, these count the wave's own groups, not what a boss drops or sends out.
- With these limits, two waves together stay inside every limit the game checks when it saves (contract 5.6, 14.7 and 15.23): at most 4 bosses, 40 healers, 16 creatures that wake others, and 24 that lend armor or drum.
- EXPANSION2.md and contract block A13c added the last two rows (G11, contract 15.24). No other new creature needs one: no new creature heals or wakes others, and Old Midnight's Fluffles are a boss's summons, which the boss limit covers. The campaign's limit of 6 Leafcloaks a wave is a level guide for readability, which a custom map does not need.
- **Provisional:** a boss can come in any wave. The campaign keeps bosses for its last waves. A custom map is the player's to shape.
- Each limit is a check (section 5), not a stop on a button, except a boss group's 1 or 2.

### 3.7 Defaults

| What | Default |
|---|---|
| A new map's waves | One wave: 6 Scamps from entrance A, starting at 0 s, 1.5 s apart, strength 100% |
| Add a wave | A copy of the last wave, one strength step higher |
| Add a group | 5 Scamps from entrance A, starting at 0 s, 1 s apart |

## 4. Setup

### 4.1 The Setup tab

| Row | Choices | New map |
|---|---|---|
| "Rows" | 8 to 13 | 11 |
| "Starting gold" | 100 to 1,000 by 50; then 1,500 to 10,000 by 500; then 15,000 to 50,000 by 5,000 | 300 |
| "Gates" | 0 to 3 | 0 |
| "Towers up to tier" | 3 to the highest unlocked tier (4.3). The row shows only once tier 4 is unlocked. | The highest unlocked, or 3 when more than 12 towers are unlocked |
| "Lives" | None. Always 20. | 20 |
| "Towers" | On or off for each unlocked tower. At most 12 on while the top tier is above 3 (4.2). | All on |

- Under Rows: "Rows are added and taken away at the bottom." Taking rows away removes what was on them. Undo brings it back.
- Under Gates: "Each gate needs a socket on the map."
- Under Lives: "Every map starts with 20 lives."
- Under the Towers heading: "Pick the towers you can build on this map." Each tower shows its silhouette, its name and a check box whose tick is a shape. They come in the campaign's order.
- While the top tier is above 3, the next line says "Above tier 3, a map allows at most 12 towers." (4.2).
- A tower row that cannot be ticked because of that limit shows a lock in place of its check box, and the line "Limit of 12 towers reached" under the tower's name.
- A tower the map allows that the player has not unlocked, which only a changed file can hold, is listed after the others with the line "Not unlocked yet" under its name, so the player can untick it. Once unticked, it leaves the list.
- When the waves bring a creature that hurts towers (4.6): "Towers can be damaged on this map, because its waves bring creatures that hurt towers."
- A starting gold that is not on the list, such as one from a file, is kept, as in 3.5.

### 4.2 Towers

- Any unlocked tower can be allowed. At least one must be (section 5).
- While the top tier is above 3, a map allows at most 12 towers, as a level of regions 9 to 16 offers at most 12 (RULES 12.2), so the tower pictures stay sharp (Bart, 2026-12-03). At tier 3 there is no such limit.
- Setup keeps a map inside the limit with two refusals. A refusal changes nothing and is not a change for Undo. Its reason shows under the Towers heading until the next change, and the refusal sound plays, once for a held plus. In the second message, 13 stands for the count.
  - A tick that would make a 13th tower while the top tier is above 3: "That would be tower 13. Untick one first."
  - A step of the top tier from 3 to 4 while more than 12 towers are ticked: "13 towers are ticked. Above tier 3, a map allows at most 12. Untick some first." The plus stays on, so a tap can say why. Lowering the tier is always allowed.
- A map saved with more than 12 towers above tier 3 before this limit still loads. The play check says what to fix (5.2).
- Allowed towers play exactly as in the campaign, up to the map's top tier.

### 4.3 Top tier

- Towers go up to tier 3 unless the map says more. Tiers 4, 5 and 6 can be picked once unlocked (4.7).
- A new map takes the highest tier the player has unlocked, or 3 when more than 12 towers are unlocked, so it allows every unlocked tower and starts inside the limit of 4.2 (the DM's call, 2026-12-03). A copied level keeps its own top tier.
- There is no cap below tier 3. Lower caps come from Twists and third stars, which custom maps do not have.

### 4.4 Lives

**Provisional:** every custom map starts with 20 lives, as every Normal level does. There is no lives setting. Why: the level shape has no lives key, the score's life part stays as it is on campaign levels, and the starting gold and wave strengths already set how hard a map is.

### 4.5 Gates

0 to 3, as in the campaign. Gates go on sockets, so a map needs at least as many sockets as it gives gates (section 5). Gates work as in play: placed in build phases, locked during waves, and refused when they would close every road (RULES 7).

### 4.6 Tower damage

There is no switch. As everywhere (RULES 8.9), towers can be damaged on a map exactly when its waves bring a creature that hurts towers: one that attacks towers or bursts when popped, counting what creatures summon, split into or release. Those creatures come in regions 9 to 16 (EXPANSION2.md), so a player can only use them after clearing a level there. Damage, repairs and damaged sell values then work as in those regions.

### 4.7 What is unlocked

A tower, creature, boss or map feature can be used once the player has cleared a campaign level that has it. Cleared means won at least once, on Normal or Relaxed. Twists open nothing. The pickers and the tools show only what is unlocked.

| What | Unlocked by clearing | In the campaign |
|---|---|---|
| Road, build spots, sockets, entrances A to D, the village, and gates 0 to 3 | Nothing: always unlocked | |
| A tower | The first level that offers it | 1-1 Sling Post and Pumpkin Catapult, 2-2 Lullaby Bell, 2-3 Longbow Loft, 3-1 Firework Tower, 4-1 Bakery, 5-2 Bramble Cottage, 6-2 Scarecrow, 7-2 Snow Fort, 8-2 Moth Lantern, and each tower of regions 9 to 16 at the level that brings it (EXPANSION2 8.2) |
| A creature or boss | The first level whose waves bring it | As RULES 12.2 and EXPANSION2 8.2 list them |
| A map feature, whole | The first level whose map has it | 5-1 tunnels, 6-1 bridges, 7-1 ice slides, 8-1 stumps |
| Towers up to tier 4, 5 or 6 | The first level with that top tier | 9-1, 9-3 and 9-6 (RULES 5.16) |

- A feature unlocks whole. Ice slides unlock in all four directions, though no campaign map has a slide pointing north. Stumps unlock with both pairs, though 8-1 has only the crescent pair.
- Entrance D is always there, though no campaign level has four entrances.
- Regions 9 to 16 follow the same rule for towers, creatures, bosses and tiers. Their map features, hilltops and stepping stones, are not offered yet: a new map character needs a new custom map format (contract 15.20, EXPANSION2 4.8). Their levels have 14 rows or more, so none can be copied (1.4).

## 5. Checks

### 5.1 How the checks show

- A map can be played once it passes every check. A map that fails is kept as it is (2.7) and cannot be played.
- The status line shows the first problem in the order of 5.2, and "+2 more" when there are more.
- A tap on the status line opens a list titled "What to fix", with one line per problem in that order. A tap on a line closes the list and opens its tab. A map problem marks its tiles on the map. A wave problem opens its wave. Marks have a shape of their own, never color alone, and go away at the next touch on the map.
- With no problems the status line says "Ready to play." and Play turns on.
- Each code below is listed once, with the first case found: in reading order on the map (row by row from the top, left to right), or in wave order.
- Only the hard map rules of RULES 3.2 to 3.9 are checked. The level design guides are not, such as tunnels holding at most a quarter of a route, every bridge, slide or stump pair lying on some route, or levels with at most 4 groups a wave. A custom map is the player's to shape.

### 5.2 Every check

"From a file only" marks a case the editor cannot make. It can only come from a changed or damaged file, so it still needs words.

| Order | Code | When | Message | Marks |
|---|---|---|---|---|
| 1 | `base` | No village | "Add the village. It is where the creatures are headed." | None |
| 1 | `base` | More than one village (from a file only) | "A map has one village. Erase the others." | The villages |
| 2 | `entrances` | No entrance | "Add an entrance on the edge of the map." | None |
| 2 | `entrances` | An entrance off the map edge | "Entrance B is not on the edge of the map. Erase it and add it again on the edge." | That entrance |
| 2 | `entrances` | A letter skipped | "Entrance letters skip B. Add an entrance to fill the gap." | None |
| 2 | `entrances` | A letter used twice, or more than 4 entrances (from a file only) | "Each entrance letter can be used once, A to D. Erase the extra entrances." | Those entrances |
| 3 | `wide_road` | A 2 by 2 block of road | "Roads are one tile wide. Break up the marked block." | Its 4 tiles |
| 4 | `bottom_row` | Anything but ground on the bottom row of a 13 row map (from a file only) | "On a 13 row map the bottom row stays empty. Clear the marked tiles." | Those tiles |
| 5 | `no_route` | An entrance with no way to the village, with no gates placed | "No road leads from entrance A to the village." With more: "No road leads from entrances A and C to the village." | Those entrances |
| 6 | `spots` | No build spot | "Add at least one build spot." | None |
| 6 | `spots` | More than 32 (from a file only) | "A map has at most 32 build spots. Erase some." | None |
| 7 | `sockets` | More than 8 (from a file only) | "A map has at most 8 sockets. Erase some." | None |
| 7 | `sockets` | Fewer sockets than gates | "This map gives 2 gates but has 1 socket. Add sockets or give fewer gates." | None |
| 8 | `stumps` | A stump with no twin | "Each stump needs its twin. Add another crescent stump." For the star pair: "Each stump needs its twin. Add another star stump." | The lone stump |
| 8 | `stumps` | Twins next to each other | "Twin stumps can't be next to each other." | Both stumps |
| 9 | `tunnels` | A tunnel tile that is a fork, a bend or a dead end, a tunnel that bends, or one longer than 4 | "A tunnel is a straight run of 1 to 4 tiles. Road goes in at one end and out at the other." | That tunnel |
| 9 | `tunnels` | A socket next to a tunnel tile | "A socket can't be next to a tunnel." | Both tiles |
| 9 | `tunnels` | More than 6 tunnel tiles (from a file only) | "A map has at most 6 tunnel tiles." | None |
| 10 | `bridges` | A bridge without road on all four sides | "A bridge needs road on all four sides." | That bridge |
| 10 | `bridges` | Two bridges next to each other | "Two bridges need a road tile between them." | Both bridges |
| 10 | `bridges` | More than 3 bridges (from a file only) | "A map has at most 3 bridges." | None |
| 11 | `slides` | A slide that does not point at road | "An ice slide must point at road." | That slide |
| 11 | `slides` | A slide that is not in a straight run of 2 or more, all pointing along the run | "Ice slides come in straight runs of 2 or more, all pointing along the run." | That run |
| 12 | `towers` | No tower allowed | "Allow at least one tower in Setup." | None |
| 12 | `towers` | A tower that is not unlocked | "This map allows a tower you have not unlocked: Snow Fort." | None |
| 12 | `towers` | A top tier above 3 and more than 12 towers allowed (a map saved before the limit of 4.2, or a changed file) | "Above tier 3, a map allows at most 12 towers. This one allows 13. Turn some off in Setup." | None |
| 13 | `tiers` | A top tier above the highest unlocked | "This map lets towers reach tier 5, which you have not unlocked." | None |
| 14 | `waves` | No wave | "Add a wave." | None |
| 14 | `waves` | A wave with no group | "Wave 3 has no creatures. Add a group or delete the wave." | Opens wave 3 |
| 14 | `waves` | A group from an entrance the map does not have | "Wave 3 sends creatures from entrance C, which the map does not have." | Opens wave 3 |
| 15 | `creatures` | A creature or boss that is not unlocked | "Wave 5 brings a creature you have not unlocked: Gleamer." | Opens wave 5 |
| 16 | `features` | A map feature that is not unlocked | "This map has a feature you have not unlocked: Ice slide." | Its tiles |
| 17 | `limits` | Too many bosses | "Wave 4 brings 3 bosses. A wave brings at most 2." | Opens wave 4 |
| 17 | `limits` | Too many of one creature that 3.6 limits: Menders, Hootlings, Mistwisps, Potlids or Drumkins, tried in that order | "Mender: wave 4 brings 22. A wave brings at most 20." The creature's name comes from the data. | Opens wave 4 |
| 18 | `crowded` | More than 120 creatures in a wave | "Wave 4 brings 132 creatures. A wave brings at most 120." Then, for each creature in the wave that splits, a sentence built from the data, as in 3.3: "Each Puffball counts as 4." | Opens wave 4 |
| 18 | `crowded` | The game refuses the waves as too crowded to save (contract 5.6, 14.7, 15.23) | "These waves are too crowded to play. Bring fewer creatures." | None |
| 19 | `invalid` | Anything else the level check finds. A bug. | "This map cannot be played because of a fault in Forkline. Please report it with Send feedback in About." | None |

- Inside one code, the cases are tried in the order of the table, and the first that applies gives the message.
- Plurals: "1 socket", "2 sockets", "has no socket". Entrance lists: "A and C", "A, B and C".
- The names in the messages are the singular names of towers, creatures and features (data/stats/, and "Tunnel", "Bridge", "Ice slide" and "Hollow stumps" from the Info screen). No creature's plural is fixed text: the `limits` and `crowded` lines take the creature's name from the data (A13 15.9). The words "bosses" and "creatures" are fixed text.
- With the limits of 3.6, the second `crowded` case cannot happen with any creature of regions 1 to 16: two waves bring at most 24 Potlids and Drumkins and 4 bosses, inside the game's limit of 40 creatures that lend armor or drum. It stays for safety, and for creatures a later file adds.

## 6. Playing a custom map

### 6.1 Rules of play

- Play, on the map card or in the editor, starts the map from its first build phase. Both count the same. **Provisional:** there is no separate test play.
- Every rule of play is the campaign's: build phases with no timer, gates and route lines, calling early and its bonus, bounties and clear bonuses, selling and refunds, speeds from 1x, at most 2 waves at once, and the numbers shown when a tower or creature is tapped.
- Always Normal: 20 lives and the map's starting gold. There is no Relaxed (A13 15.9 assumed this, and it is kept): the player already sets the gold.
- No stars, no third star rule, no hint and no Twist. Info cards work as always.
- The ground follows the map's first feature, as on run maps.

### 6.2 Pause, Restart, Abandon and Continue

- Pause is the campaign's: "Resume", "Info", "Settings", "Back to menu", "Restart", "Abandon" and the quiet coffee row. It shows no star lines.
- Restart asks with the line "This map starts over from the beginning. Nothing from this game is recorded." Abandon asks as it does today. Neither records anything.
- "Back to menu" keeps the game saved, as in every mode.
- One custom game is saved, beside the saved campaign level, run and daily (A13 15.9). Killing the app and opening it again returns to the exact moment. Speed goes back to 1x after Continue.
- The Continue card: "Map: Twin Forks. Wave 3 of 10." or "Map: Twin Forks. Ready to start."
- Starting any map while a custom game is saved asks first. Title "Start a new game?", line "Your saved game on the map Twin Forks ends. Nothing from it is recorded.", buttons "Start new game" and "Keep saved game".
- Editing or deleting the map of the saved game asks first (1.4, 2.7).

### 6.3 The end panel

| | Win | Loss |
|---|---|---|
| Title | "Map won" | "Map lost" |
| Under it | The map's name, "Lives left: 14", then the score lines of PROGRESSION 2.6 | The map's name, "Lives left: 0" |
| Buttons | "Play again" (the main button), "Edit map", "My maps" | "Try again" (the main button), "Edit map", "My maps" |

- There is no Relaxed hint after a loss.
- "Edit map" opens the editor on this map. "My maps" opens the list.

### 6.4 The score and the best

- A win scores by PROGRESSION 2.2. The life value is the map's starting gold divided by 5, rounded down, so 300 gold makes each life worth 60.
- Each map keeps one best. It shows on the map card, the list row and the My maps board. It only goes up.
- Only a win scores. A loss, Restart and Abandon record nothing.
- The best belongs to the map as it is now. Changes clear it (2.7).

## 7. Fair play

- A map can be as easy as its maker likes. That is fine, because a score is only ever compared with earlier wins on the same map.
- There is no total, no ranking across maps, and nothing online.
- Changes clear the best, so a best always belongs to the map as it stands. Winning an easy version and then making it hard keeps nothing.
- Nothing from a custom map counts anywhere else: not stars, region or mode unlocks, map maker unlocks, card unlocks, the daily, the Advanced run offer, or the other boards. Only its own best.
- Only unlocked content can be used, so the map maker never shows anything before the campaign does.
- Scores stay far below the saved ceiling of 99,999,999 (PROGRESSION 2.5). At 50,000 starting gold a life is worth 10,000, so 20 lives give 200,000.

## 8. Every player-facing string

Numbers of 1,000 and more are written with commas, as everywhere. Sample values (Twin Forks, 4,500, wave 3 of 10) stand for the real ones.

| Where | Text |
|---|---|
| Play screen button | "Map maker" |
| Its line | "Make your own maps, then play them." |
| Its locked line | "Locked. Needs 12 stars, you have 3." (the roguelite's existing line) |
| My maps title | "My maps" |
| My maps buttons | "New map", "Copy a level" |
| My maps count | "Maps: 7 of 50." |
| My maps, empty | "No maps yet. Tap New map to make one, or copy a level you have cleared." |
| My maps, full | "There is no room for another map. Delete one to make another." |
| Map row | "11 rows. 10 waves." and one of "Best: 4,500", "No score yet", "Not ready to play" |
| Map row, saved game | "Saved game: wave 3 of 10." or "Saved game: ready to start." |
| Map card | "11 rows. 3 entrances. 12 waves." "650 gold. 2 gates. Towers up to tier 3." "Towers can be damaged on this map." "Best score: 4,500" "No score yet" |
| Map card, not ready | "Not ready to play. Edit it to see what to fix." |
| Map card, saved game | "Your saved game is on wave 3 of 10." or "Your saved game is ready to start." |
| Map card buttons | "Play", "Resume", "Start over", "Edit", "Copy", "Delete" |
| Copy a level title | "Copy a level" |
| Copy a level line | "Pick a level you have cleared. Its map, waves and setup become a new map of yours." |
| Copy a level headings | "Region 1: Lantern Hill" (the campaign's form) |
| Delete question | "Delete this map?" "The map and its best score are gone for good." With the saved game on it, the line goes on: "Your saved game on it ends too." Buttons "Delete map", "Keep map". |
| Edit question | "Edit this map?" "Your saved game on it ends. Nothing from it is recorded." Buttons "Edit map", "Keep saved game". |
| Rename box | "Rename map", "Letters, numbers, spaces and ' - . , ! ? only. Up to 24.", buttons "Rename", "Cancel" |
| Rename refusals | "Give the map a name." "You already have a map with that name." |
| Default names | "My map 1" |
| Editor top | "Done", "Undo" |
| Editor tabs | "Map", "Waves", "Setup" |
| Editor bottom | "Play", "Ready to play.", "+2 more" |
| Problems list | "What to fix", "Close" |
| Best line | "Changing this map clears its best score of 4,500." |
| A failed write | "This map could not be saved. Your changes stay while this editor is open." |
| Leaving after a failed write | "Leave without saving?" "This map could not be saved. If you leave, your latest changes are lost." Buttons "Leave", "Keep editing". |
| Tools | "Road", "Build spot", "Socket", "Entrance", "Village", "Erase", "Tunnel", "Bridge", "Ice slide", "Stumps" |
| Hint: Road | "Tap or drag to lay road. Roads are one tile wide." |
| Hint: Build spot | "Tap or drag to add build spots for towers." |
| Hint: Socket | "Tap or drag to add gate sockets, where gates can go." |
| Hint: Entrance | "Tap an edge tile to add an entrance. Creatures come in there." |
| Hint: Village | "Tap a tile to put the village there. Creatures head for it." |
| Hint: Erase | "Tap or drag to clear tiles." |
| Hint: Tunnel | "Tap or drag to lay a straight tunnel of 1 to 4 tiles." |
| Hint: Bridge | "Tap a tile with road on all four sides to cross two roads." |
| Hint: Ice slide | "Drag the way walkers should slide. Tap a slide to turn it." |
| Hint: Stumps | "Tap two tiles, not side by side, for a pair of twin stumps." |
| Painting refusals | The 14 messages of 2.5 |
| Waves tab | "Wave 3", "Strength 120%", "Add a wave", "A map has at most 40 waves." |
| One wave | "Wave 3", "Strength", "120%", "Creatures have 120% of their usual health and gold." "Creatures have their usual health and gold." "Creatures: 46 of at most 120." "Each Puffball counts as 4." (built from the data, 3.3) |
| One wave, groups | "12 from entrance A. Starts at 6 s, 1.5 s apart." |
| One wave, buttons | "Add a group", "Copy wave", "Delete wave", "Done", "A wave has at most 8 groups." |
| Group sheet | "Group", "Creature", "How many", "Entrance", "Starts", "Gap", "6 s into the wave", "1.5 s apart", "The last one comes at 13.5 s.", "Delete group", "Done" |
| Creature picker | "Pick a creature", "Flies", "Bosses", "Cancel" |
| Setup rows | "Rows", "Starting gold", "Gates", "Towers up to tier", "Lives", "Towers" |
| Setup lines | "Rows are added and taken away at the bottom." "Each gate needs a socket on the map." "Every map starts with 20 lives." "Pick the towers you can build on this map." "Towers can be damaged on this map, because its waves bring creatures that hurt towers." |
| Setup, tower rows | "Not unlocked yet" (a tower the player has not unlocked). "Limit of 12 towers reached" (a row that cannot be ticked, with a lock) |
| Setup, the tower limit | "Above tier 3, a map allows at most 12 towers." Refusals: "That would be tower 13. Untick one first." "13 towers are ticked. Above tier 3, a map allows at most 12. Untick some first." |
| Checks | The messages of 5.2 |
| Continue card | "Map: Twin Forks. Wave 3 of 10." or "Map: Twin Forks. Ready to start." |
| Start over question | "Start a new game?" "Your saved game on the map Twin Forks ends. Nothing from it is recorded." Buttons "Start new game", "Keep saved game" (the existing question and buttons) |
| Restart line | "This map starts over from the beginning. Nothing from this game is recorded." |
| End panel | "Map won", "Map lost", "Lives left: 14", the score lines of PROGRESSION 2.6, "Play again", "Try again", "Edit map", "My maps" |
| Scores, My maps tab | As PROGRESSION 5.5: the name, then "Best: 4,500" or "No score yet" |

**Provisional:** the Info screen's last section, after "The daily", titled "Map maker":

- "Once you have 12 stars, the map maker lets you make your own maps. Lay roads, build spots, sockets, entrances and the village, then set the waves, the towers and the starting gold."
- "You can use every tower, creature and map feature from the campaign levels you have cleared. The editor's status line says what a map still needs before you can play it."
- "Custom maps have no stars and are always Normal. A win gives a score, and each map keeps its best. Changing a map clears its best. Your maps stay on this phone."

The 12 comes from rules.json `run_stars`, as the Info screen's other star counts do.

## 9. Open questions

Each has the answer this file uses. Bart decides. Until he does, the DM accepted every recommendation below for the build (2026-12-03), and contract block A13b follows each (docs/ARCHITECTURE.md 15.9). RULES 20 holds the rules that follow.

1. The map maker opens with the roguelite, at 12 stars (1.1)? **Recommend yes.** One bar for every extra mode, and by then there is enough to build with.
2. Custom maps are 8 to 13 rows and never scroll, so a drag paints roads (2.2, 2.3)? A13 15.9 instead lets the editor go to 20 rows with scrolling, where a drag scrolls and only a tap paints. **Recommend 8 to 13 rows with drag painting.** Painting a road with one drag is the natural way to draw one, and the whole map stays in view while it is made. Taller custom maps can come later (suggestion S1).
3. Every map has 20 lives, with no lives setting (4.4)? **Recommend yes.** Gold and strength already set the difficulty, and the level shape needs no new key.
4. A boss can come in any wave, at most 2 a wave (3.6)? **Recommend yes.** It allows maps with a boss in every wave, and it stays inside every limit the game checks.
5. No Save button: the map keeps every change by itself, and undoing every change keeps the best (2.7)? **Recommend yes.** Nothing can be lost, and there is one less button on a crowded screen.
6. Copy a level, from cleared levels only, as the one ready-made start (1.4)? **Recommend yes.** It needs no new data, it is playable at once, and it shows by example how good waves look.
7. Normal only, a score only, and no stars (6.1)? **Recommend yes.** Custom maps then never touch campaign progress, unlocks or the daily.
8. At most 50 maps (1.6)? **Recommend yes**, as A13 assumed.
9. Names are unique, ignoring case (1.5)? **Recommend yes.** The list and the board show names only.
10. Play inside the editor counts like Play on the map card, with no separate test play (6.1)? **Recommend yes.** One kind of play is simpler, and editing clears the best anyway.
11. The list is sorted by name (1.2)? **Recommend yes.** It needs no date in the map file, and a freed slot never shuffles the list.
12. An entrance keeps its letter, and a new one takes the first free letter (2.4)? **Recommend yes.** Wave groups never change entrance by surprise.
13. The editor shows no route lines (2.2)? **Recommend yes for now.** The `no_route` check catches a broken map, and the first build phase of Play shows every line. Lines in the editor are suggestion S2.
14. Starting gold up to 50,000 (4.1)? **Recommend yes.** Tier 6 towers cost about 1,500 each in all (PROGRESSION 1.3), so filling all 32 build spots at tier 6 costs about 48,000. A sandbox map can afford it.
15. A new map's top tier is the highest the player has unlocked (4.3)? **Recommend yes.** A player who has reached tier 6 expects to use it. Since Bart's limit of 12 towers above tier 3 (2026-12-03), a new map starts at tier 3 when more than 12 towers are unlocked, so it allows every tower and starts inside the limit (the DM's call, 4.3).
16. The hard shape rules of tunnels, bridges and slides are checked, but the level design guides are not (5.1)? **Recommend yes.** RULES 3.6 to 3.8 state them as rules of the map, every map the player has met keeps them, and the socket rule keeps a gate breaker from working out of reach inside a tunnel. The map art already draws any grid safely (docs/art/EXPANSION2_LOOK.md), so this is about maps that read right, not about crashes. The guides are about campaign puzzles.
17. Levels taller than 13 rows cannot be copied (1.4)? **Recommend yes** while custom maps stop at 13 rows. That leaves out all 48 levels of regions 9 to 16, which have 14 to 20 rows (EXPANSION2 3.1).
18. PROGRESSION 5.5's provisional line, "a test play inside the map maker records nothing", no longer applies, since there is no test play. **Recommend** dropping that line when Bart approves this file. Dropped in G11, on the DM's call.

### Suggestions for Bart, outside this file's rules

- S1. Taller custom maps, 14 to 20 rows, once the editor has a way to scroll that does not fight drag painting.
- S2. Route lines in the editor, as the build phase draws them, so a player sees where walkers go while laying slides and stumps.
- S3. A lives setting, 1 to 40, for maps that want a one life challenge. It needs a lives key in the level shape.
- S4. A soft note in the editor when the waves bring flyers but no allowed tower can hit them. It would never block play.
- S5. Moving a wave up or down in the list. Copy wave and Delete wave cover it for now.

## 10. What the contract needs

For the architect's A13 15.9. Each is a change request through the DM.

Answered by A13b on 2026-12-03 (docs/ARCHITECTURE.md 15.9): all sixteen accepted, with two fixes of the architect's own: `level_data()` takes the catalog, and a group's entrance loads as 1 to 4. Contract block A13c (15.24) adds `potlid` 6 and `drumkin` 6 to `WAVE_LIMITS`, after `mistwisp`, and keeps `H` and `S` out of custom maps (`CustomMap.CHARS`). G11 rewords the `limits` and `crowded` lines of 5.2 within contract 2.1, as A13b invited. No request is left open here.

1. **Rows and input.** Custom maps are 8 to 13 rows. Please make `CustomMap.from_data` accept 8 to 13 rows for format 1, so the editor never needs to scroll. A taller custom map would come with a later map format, as 15.9 already plans. The editor then needs no MapScroll, and a drag paints (2.3) instead of scrolling.
2. **No Save button.** The editor writes the map when it closes, at Play, on focus loss and on app pause, as 15.9 says, but there is no Save button.
3. **Unlocks by feature.** `CustomMap.unlocked()` should give whole features, not single characters: all four slide arrows together, and both stump letters together. Plain characters (`.`, `#`, `G`, `o`, `1` to `4`, `B`) are always allowed, even entrance 4, which no level uses. It should also give the highest top tier among cleared levels, for the `tiers` check and the Setup row.
4. **Top tier.** The map holds a `top_tier` of 3 to 6. `level_data()` writes it when above 3. `SavedGame.from_data` for `custom` then accepts the level's `top_tier` from 3 to 6, where 15.9 says 3.
5. **More check codes.** Add `tunnels`, `bridges` and `slides` (the hard rules of RULES 3.6 to 3.8, which `LevelData.check` does not cover today), `tiers` (a top tier above what is unlocked) and `limits` (the per-wave limits of 3.6), in the order of 5.2. The shape rules already live in tests/levels/fixtures/map_rules.gd as `tunnel_problems`, `bridge_problems` and `slide_problems`. Their hard parts would need a home under src/ that both the play check and the level tests can use. Their level design guides stay out of the play check.
6. **Details with each problem.** For the messages and marks of 5.2, each code needs the details of its first case: the wave number, the entrance letters, the tower, creature or feature, the count and its limit, and the cells to mark. For `no_route`, every entrance without a way.
7. **The editor's limits** as CustomMap constants for the play check: 1 to 40 waves, 1 to 8 groups a wave, at most 2 bosses, 20 Menders, 6 Hootlings and 6 Mistwisps a wave, and a boss group of 1 or 2. The 120 creature bound and 32 build spots are the contract's own.
8. **The best.** A best stays only while the map's play content, everything but the name, is what it was earned on. The editor clears it in the file as soon as it writes a change, and writes it back if every change is undone before the editor closes. At a win, the App records the best only if the map with that id still holds the battle's content, so a freed and reused id never gets another map's score.
9. **A win from the editor's Play** records the best like a win from the map list, since there is no test play. 15.9 says "a win started from the map list".
10. **New map defaults** (1.4): `CustomMap.blank(rows)` gives no towers and no waves. Either it takes these defaults or the editor sets them right after.
11. **Copy a level** (1.4): the grid, waves, towers, starting gold, gates and top tier of a cleared level, each wave's strength written out, with no hint, star rule or Twist.
12. **The map maker opens** at rules.json `run_stars`, as the roguelite does.
13. **Lives** stay at rules.json `start_lives` (20). No new key.
14. **Continue card**: "Map: " and the name, then the wave as the other modes write it, with the period rule of 1.5. Mode screen button: "Map maker", as 15.14 has it. The list screen's title is "My maps".
15. **MapsScreen** (15.9 "Screens"): also Copy, Copy a level and the map card of 1.3, besides New, Play, Edit and Delete.
16. **Names** stay as 15.9 has them. Uniqueness (1.5) is a UI rule only and needs no load check.
