# Forkline second expansion: the look of regions 9 to 16

Art director, 2026-12-03. Build step A4 (contract 15.12 and 15.18), in two parts.

- **Part one (sections 1 to 5)** covers what the contract fixes before the region designs: how tiers 4 to 6 look, the two tower damage marks, and the ground colors of regions 9 to 16. It is in src/theme/ and tests/theme/.
- **Part two (sections 6 to 15)** covers the rest, from docs/design/EXPANSION2.md: names, the 16 new towers, the 14 creatures and 8 bosses, the new status marks, the map features, each region's scenery, the knocked out look and the build order. It is a plan with concept drawings only, and nothing of it is in the code yet. Each region's step E{r}.0 builds its part, with tests.

Bart has not seen any of this yet. All names are provisional.

The pictures are drawn by throwaway scripts and are not committed. They are in `%TEMP%\forkline_a4\`:

| File | What it shows |
|---|---|
| a4_tiers_sheet.png | Sling Post (Quickshot), Bakery (Spice Kitchen) and Snow Fort (Big Snowball) at tiers 1 to 6, in color and in one flat color; the damage marks on a tier 4 tower |
| a4_true_size.png, a4_48dp_zoom.png | Tiers 1 to 6 and both damage marks at a tall map's cell on the Fold5 cover (154 px), at one pixel per dp (48 px), and in grayscale |
| a4_grounds_16.png | All 16 grounds side by side, each with the same small map, towers at tiers 4 and 5, a gate, a tunnel and a bridge |
| b1_towers.png | Part two: the 16 new towers at tier 1, tier 2, both tier 3 paths and tier 6, in color and in one flat color |
| b2_creatures.png | The 14 new creatures and 8 bosses, in color, flat, and smaller |
| b3_whole_cast_flat.png | All 26 towers and all creatures and bosses in one flat color, old and new together |
| b4_true_size.png | The new towers at 154 px a cell and at 48 px (one pixel per dp), and the new cast at true size |
| b5_marks.png | The six new status marks, all six at once with fright, hidden and slowed, at 48 dp, and Old Midnight wrapped in night |
| b6_features.png, b6_features_gray.png | Hilltops, stepping stones, sturdy gates, the climb icon and vane-bent flight lines, at 110 px and 48 px a cell, in color and grayscale |
| b7_regions.png, b7_regions_deuteranope.png | Each region's concept scenery on the same small map with its towers and creatures, and as a deuteranope sees it |

## 1. Tiers 4 to 6

PROGRESSION suggestion S1, placed where every tower has room:

- Tiers 1 to 3 do not change at all. A test compares them with the drawings from before A13.
- Tiers 4 to 6 are the tier 3 path's drawing, unchanged, plus one red pennant per tier above 3: tier 4 one, tier 5 two, tier 6 three.
- The pennants hang from a cord across the front of the stone steps. Their tips reach about a tenth of a cell below the steps, onto the build spot.

Why there and not on the roof: at tier 3 the towers already reach 0.85 of a cell above the center, the contract's limit, and each roof is a different shape. The steps are the one part every tower shares, so the mark sits in the same place on all 26 towers and never covers a tower's signature piece.

Reads by shape, not color:

- In one flat color the tips show as 0, 1, 2 or 3 teeth under the steps (tested on every tower and path).
- In color each pennant is cloth red `PENNANT #b8483a` with a cream band, in an ink outline, on grey stone. In grayscale the count still reads (a4_true_size.png).
- At 48 px a cell the three pennants are still three separate teeth.

The atlas grows by the looks, not by new art: a tower at tier 6 has ten looks (tiers 1 and 2, then 3 to 6 on two paths), as 15.13 expects. Tiers above 6 draw as 6, below 1 as 1. `Silhouettes.TOP_TIER` is 6.

## 2. Tower damage marks

`Silhouettes.MARKS` gains `damaged` and `knocked_out` at the end, so the older marks keep their numbers. `Silhouettes.TOWER_MARKS` lists the marks that go over a tower (`doze`, `damaged`, `knocked_out`); they take the cell center and side, as `draw_tower()` does, and stay inside the tower's box.

| Mark | When | Look |
|---|---|---|
| `damaged` | Half health or less (15.13) | A jagged crack with a fork down the left of the tower's body: dark, in a pale rim, in an ink casing, so it reads on cream plaster and dark wood alike. It stays clear of the doze "z" at the top right. |
| `knocked_out` | No health left | The same crack, and a tilted ring of three small five point stars over the tower's top: it sees stars. `frame` 0 to 3 turns the ring a third of the way round, so 4 frames loop. Frame 0 alone is fine. |

For the render (V7):

- Draw one of the two, never both. A knocked out tower is also drawn dim (15.13), and it does not need the doze mark.
- The health bar's length carries the amount. The marks carry the state. Neither depends on color.
- The stars are five pointed and pale (`MOON`), unlike a creature's four point sparkle and the gold stars of the star rating.

## 3. Grounds for regions 9 to 16

docs/design/EXPANSION2.md landed on disk while this step ran. Its section 13.1 names the regions, so the grounds use those ids, and its section 2 gives each setting, which the colors follow. The names are provisional until Bart sees them. An id stays fixed once its region's data lands (contract 15.1).

- The campaign map shows them now: `MapLayout.ground_of` finds each region id in `Palette.GROUND_PREFIX`.
- A battle on a region 9 to 16 map draws its own ground once campaign.json lists the region.
- The scenery is plain for now: round trees, bushes and tufts in the ground's own colors (`Palette.PLAIN_GROUNDS`). Each region gets its own scenery from part two of this file in its step E{r}.0, which also takes it off that list.

| Region | Id | Ground | Light | Dark | Road, border | The setting in color |
|---|---|---|---|---|---|---|
| 9 Copper Gorge | `copper_gorge` | `#804f46` | `#955d53` | `#71443c` | `#e8c99a`, `#85603e` | Rust red rock |
| 10 Saltwind Heights | `saltwind_heights` | `#5e6049` | `#6c6e54` | `#52543f` | as 9 | Windswept olive sea grass |
| 11 Heatherfold | `heatherfold` | `#653951` | `#905c78` | `#572e45` | as 9 | Wine heather moor |
| 12 Fairmeadow | `fairmeadow` | `#45440e` | `#716e31` | `#393905` | as 9 | Deep gold-green fair grass at night |
| 13 Tenfords | `tenfords` | `#244845` | `#4a736f` | `#1a3c3a` | as 9 | Deep green water meadow; the streams go in the scenery |
| 14 Breezy Downs | `breezy_downs` | `#3d4533` | `#666f5a` | `#323a29` | `#efdfc4`, `#8a7764` | Grey-green downland turf with white chalk roads |
| 15 Blossomvale | `blossomvale` | `#4d444c` | `#736972` | `#413940` | as 9 | Dusky mauve; the blossom pink goes in the scenery |
| 16 Dawnreach | `dawnreach` | `#2a4556` | `#516f84` | `#203a49` | as 9 | Deep blue night fields; the dawn gold goes in the scenery (section 11.5) |

The rules of EXPANSION_LOOK.md 3 still hold. One addition: the new grounds are as dark as the meadow or darker, never lighter, so roads, spots and outlines keep their contrast. Three settings asked for a light ground: "pale chalk green" (Breezy Downs), "soft blossom pink" (Blossomvale) and a field that "warms toward gold" (Dawnreach). A light ground cannot hold a light road, as with Frostpine's snow. So the chalk is in the road, the blossom in the scenery and the dawn in the scenery and on the campaign map (section 11.5). All new grounds share Russet Orchards' cart track, except Breezy Downs, which takes Frostpine's pale road as chalk. All 8 are in `Palette.FEATURE_GROUNDS`, so their bridge, slide and stump pairs are checked too.

### Contrast

WCAG 2, from the script. Each value is the lower of normal vision and a deuteranope's (Machado, Oliveira and Fernandes 2009). Graphic pairs need 3:1, text 4.5:1. tests/theme/ checks every one.

| Pair | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|
| ROAD on GROUND | 4.12 | 4.08 | 5.78 | 6.35 | 6.35 | 7.64 | 5.90 | 6.36 |
| ROAD on GROUND_LIGHT | 3.23 | 3.32 | 3.26 | 3.33 | 3.34 | 4.02 | 3.32 | 3.35 |
| ROAD_EDGE on ROAD | 3.48 | 3.48 | 3.48 | 3.48 | 3.48 | 3.24 | 3.48 | 3.48 |
| INK_LINE on GROUND_LIGHT | 3.17 | 3.19 | 3.19 | 3.18 | 3.07 | 3.17 | 3.19 | 3.06 |
| PAD on GROUND | 3.79 | 3.82 | 5.31 | 5.95 | 5.94 | 5.92 | 5.52 | 5.95 |
| ROUTE on GROUND | 5.82 | 5.87 | 8.16 | 9.14 | 9.13 | 9.09 | 8.49 | 9.15 |
| ICE on GROUND_LIGHT | 3.93 | 4.14 | 3.97 | 4.12 | 4.25 | 4.18 | 4.13 | 4.26 |
| WOOD on ROAD (bridge deck) | 3.12 | 3.12 | 3.12 | 3.12 | 3.12 | 3.72 | 3.12 | 3.12 |
| BARK on ROAD (stump) | 3.35 | 3.35 | 3.35 | 3.35 | 3.35 | 3.99 | 3.35 | 3.35 |
| TEXT_LIGHT on GROUND (text) | 5.43 | 5.48 | 7.62 | 8.52 | 8.52 | 8.48 | 7.91 | 8.53 |

### Apart from each other

As CIEDE2000 color difference, the closest pairs with a new ground are Moonspire Keep and Blossomvale at 8.7, Willow Fen and Saltwind Heights at 9.0, and Moonspire Keep and Copper Gorge at 9.1. That is above the closest approved pair today, Lantern Hill and Hollow Lanes at 7.8. The test uses the simpler CIE Lab distance and asks for 10 between any two of the 16 grounds; the closest is 10.2. For a deuteranope some grounds look alike: Heatherfold and Blossomvale (1.2), Copper Gorge and Saltwind Heights (2.1), Tenfords and Blossomvale (2.4). As before, that is fine because the region is never a game signal, and their scenery will tell them apart. Part two should keep those three pairs' scenery clearly different in shape.

## 4. Taller maps

`MapArt.draw_ground`, `draw_features`, `draw_gate`, `road_runs_vertically` and `ground_of` take any grid, valid or not: 8 to 20 rows, ragged rows, empty rows, any mix of grid characters, entrances and bases in the middle, slides pointing off the map, lone bridges and tunnels that turn. tests/theme/test_any_grid.gd draws 60 random grids and a set of broken ones on every ground, and checks that a 20 row map fills all 20 rows and nothing reaches more than a cell outside the map. No code had to change for this: the drawing already followed the grid's own size.

## 5. Risks

1. **Pennants and creatures below.** The tips reach 0.40 of a cell below the tower's center, still inside its cell. A creature on the road in the row below can cover them for a moment. The count is back as soon as it passes.
2. **The crack at one pixel per dp.** At 48 px a cell the crack is a few pixels of stripes. It reads as "something wrong", and the health bar beside it says how much. On the Fold5 (154 px a cell on tall maps) it reads as a crack.
3. **Settings that want a light ground.** Breezy Downs, Blossomvale and Dawnreach carry their light color in the road or the scenery, not the ground (section 3). If that does not read as chalk, blossom or dawn on the phone, E{r}.0 can tune the hue inside the same tests, never the lightness.
4. **Dark grounds.** Fairmeadow, Tenfords, Breezy Downs, Blossomvale and Dawnreach are darker than any ground today. Roads and spots stand out more there, not less, but scenery outlines are harder to see on them. Scenery in E{r}.0 should use light fills on those grounds.

# Part two: the new cast, features and regions

## 6. Names

I checked every name in EXPANSION2.md 13 for look and for clashes: with our own names (docs/art/NAMES.md), with well known characters, and with other games' names as far as I know them. One fails.

| Name | Verdict | Why |
|---|---|---|
| Tumtum (`tumtum`) | **Rename to Drumkin (`drumkin`)** | Tumtum is the name of a main character in a long running children's book series. A creature with that name could read as borrowed. "Drumkin" says what it does (it drums), is a plain made word, and still pairs with its boss Boomtum. I avoided "Boomkin", a well known nickname in a big online game |
| Boomtum | Keep | A plain made word. With Drumkin it still reads as "the big drummer" |
| Pickpocket | Keep, with a look rule | A plain word. Never draw it with a bandit mask, a striped shirt or a sack marked with a sign: those are a famous cartoon burglar's look |
| Gingerbread House | Keep, with a look rule | A folk tale image, free to use. No witch, no children, no oven |
| Rumblefoot | Keep, with a look rule | Its round body must never look like a famous round forest spirit from a film: no tall ears, no chest marks, no wide grin (section 8) |
| Weather Vane | Keep, with a look rule | No rooster on top: the Rooster Coop owns the rooster |
| Wobbler | Keep | A plain word |
| Kite Post | Keep | "Post" is a building word, like "Cottage", and the three Posts look nothing alike |
| Old Midnight | Keep | Joins Old Tusk and Old Hayrick |
| All others | Keep | No clash found |

If Bart accepts Drumkin, docs/design/EXPANSION2.md and every later file use "Drumkin" and `drumkin` before any data file uses the name (request to the designer, section 14). The names go into docs/art/NAMES.md when Bart has seen them, as for the first expansion. Until then, this file is the list.

## 7. The 16 new towers

### 7.1 Rules for all sixteen

The rules of EXPANSION_LOOK.md hold. In short:

- **Warm is ours.** Every tower is a lantern-lit building, post or den of the village, in warm wood, plaster, clay roof tiles and brass, with an ink outline. Creatures are cool.
- **One signature piece.** Each tower has one big piece that names it in a flat silhouette (the jar, the lighthouse, the leaf dome). Tier 3 swaps or grows that piece. Small details never carry the identity.
- **Tiers 1 to 3** step up as today: each tier above 1 adds one 8 unit stone step under the building, so the building itself is at most about 100 units tall at tier 3. Every look stays in the tower box: x within 54 of the center, top at most 86 above it.
- **Tiers 4 to 6** add the red pennants under the steps (section 1). No new tower puts anything below the steps or across their front, so the pennants always read as teeth.
- **No borrowed signatures.** No new tower uses a piece an older tower owns: no merlons (Gatehouse; the old cast has none either, but they read as a famous castle tower), no red triangle flag (the pennants), no crescent (the Lullaby Bell, the stump `P` and the napping mark), no rooster outside the Rooster Coop, no curl of smoke or wind (the Mistwisp and the hidden mark), no snowballs, no bows.

### 7.2 Silhouettes

"Path 1" is spec 0, "Path 2" is spec 1. Colors are palette tokens where they exist; new concept tokens are in 7.4.

| Region | Tower | Tiers 1 and 2 | Path 1 | Path 2 | Materials and colors |
|---|---|---|---|---|---|
| 9 | Firefly Jar | A big round glass jar with a lid and a wire bail, standing on a plank crate. It glows. Reads as a "light bulb" shape | Firefly Swarm: three jars side by side on a shelf, the middle one biggest | Far Flicker: one tall long-necked jar with a spark on its tip | GLASS jar with a firefly glow, INK bail, TIMBER crate |
| 9 | Tinker's Shed | A plank shed with a one-sided slate roof sloping down to the left, a ladder leaning on it, and a spoked crank wheel on its right wall | Master Tinker: a chimney, and a big iron cogwheel on a post above the roof | Patch Crew: a second, smaller shed joined to the first by a plank | TIMBER walls, SLATE roof, STONE_DARK cog |
| 10 | Lighthouse | A tapering plaster tower with two clay bands, on a small rock, with a railed gallery, a glowing lantern room and a domed cap | Storm Lamp: a bigger, taller lantern room | Sweeping Lamp: two hooded reflectors raised in a Y above the gallery | PLASTER and CLAY bands, GLASS lamp, SLATE cap |
| 10 | Gingerbread House | Low gingerbread walls under a wide overhanging roof with white icing drips, a gumdrop at each eave and one on the peak, and a peppermint round window | Gingerbread Manor: a second storey with its own iced gable | Candy Cane Fence: two hooked candy canes on each side, hooks turned outward, standing on the steps beside the walls | GINGER walls, GINGER_DARK roof, ICING trim, GUMDROP_A and GUMDROP_B, CANE with HEART stripes |
| 11 | Woodpecker Post | A thick bark log with a jagged broken top, a small birdhouse on a side branch, a woodpecker clinging to the log, a lantern hanging from the branch | Ironbeak: one woodpecker perched on the top of the log, its beak iron | Twin Beaks: two woodpeckers on the log, one each side | BARK log, TIMBER birdhouse with a CLAY roof, INK and cream bird with a HEART crest |
| 11 | Nettle Hut | A round plaster hut under a dome of five broad upright toothed leaves, fanned like a crown, with two puffs of smoke (round puffs, never a curl) | Great Nettle: a nettle stalk with paired leaves rising from the dome | Nettle Patch: leaf clumps on both sides of the hut | PLASTER hut, NETTLE leaves with NETTLE_DARK veins, SMOKE puffs |
| 12 | Wishing Well | A round stone well with two posts, a small slate roof, a bucket on a rope and a lantern | Golden Well: the roof becomes a scalloped brass canopy with a big coin on top | Deep Well: no roof; one long beam across the posts with a windlass, and a bucket hanging outside each post | STONE drum, TIMBER posts, SLATE roof, BRASS canopy and coin |
| 12 | Cuckoo Clock | A slim carved clock house on a braced post: steep roof, round face, a little door for the bird, two pinecone weights hanging below | Grandfather Clock: a tall case clock with an arched hood and a pendulum window | Town Clock: a big round face on a tall post with a small cap | TIMBER case, CLAY or OAK roof, cream face with INK hands, BRASS pendulum |
| 13 | Gatehouse | A tall narrow stone tower with an arched passage through its foot, a pyramid roof and a small honey swallowtail flag | Stone Gatehouse: sloping buttresses on both sides and a low hipped roof, so it turns wide and squat | Barbican: twin round turrets with cone caps either side of the tower | STONE walls, SLATE roof, HONEY flag |
| 13 | Dovecote | A wide white drum with rows of little arched doors on a short braced pole, a wide clay mushroom roof with a cupola, doves on the rim | Royal Dovecote: the roof becomes a brass crown | Dove Flock: a wider drum and four doves | PLASTER drum, CLAY roof, TIMBER pole, BRASS crown, cream doves |
| 14 | Weather Vane | A narrow louvred cupola on a stone plinth, an iron mast with small compass arms ending in brass balls, and a long arrow with a brass fletched swallowtail tail. No rooster, no crescent | Tall Vane: a longer arrow set higher, with a second cross of arms | Whirling Vane: the arrow becomes a four blade pinwheel | STONE plinth, TIMBER cupola, INK mast, BRASS arrow |
| 14 | Kite Post | A small hut, a winch post with a reel, and a string rising to a honey and clay diamond kite with a bow tie tail at the upper right | Box Kite: a square box kite | Kite Train: three small diamonds on one string | PLASTER hut, CLAY roof, TIMBER winch, HONEY and CLAY kite |
| 15 | Library | A stone hall with two tall arched lit windows and a book sign over the door. Its roof is a giant open book, pages rising at the outer corners | Archive: two stacks of colored books stand on both sides of the roof | Rooftop Library: a small reading pavilion sits on the open book roof | STONE hall, BOOK cover, cream pages, GLASS windows |
| 15 | Fox Den | A low, wide, mossy mound with a round clay door and a lantern, and an orange fox sitting on top. No clothes | Silver Fox: a silver fox, tail raised high in a curve | Leaping Fox: the fox leaps diagonally off a rock on the mound | MOSS mound, CLAY door, FOX or FOX_SILVER fox with a cream chest |
| 16 | Rooster Coop | A plank coop on short legs with a ramp and a clay roof, a cream rooster with a plume tail on the ridge | Loud Rooster: a bigger rooster with a tall comb, beak open | Dawn Chorus: three roosters on the ridge | TIMBER coop, CLAY roof, cream rooster with a HEART comb and an INK tail |
| 16 | Treehouse | A young oak with a lobed crown and a plank house with a clay roof poking out to the right on a platform, a rope ladder down the trunk | Mighty Oak: a broader, taller crown | Acorn Storm: baskets of acorns hung in the crown | BARK trunk, OAK crown with a lighter top, TIMBER house, CLAY roof |

Why the shapes differ from the risky pairs the designer flagged:

- **Nettle Hut and Bramble Cottage.** The Bramble Cottage is a cottage under a tangle of thorny canes. The Nettle Hut is a round hut under a crown of five broad, upright, toothed leaves. Broad leaves against thin canes: different in flat. My first Nettle Hut was a cone of leaves and read as a pine tree, so the leaves now fan out like a crown.
- **Gingerbread House and the cottages.** The Gingerbread House is low and wide, with a roof overhanging the walls on both sides and three gumdrop bumps at its corners and peak. No cottage has an overhang or bumps. In flat it is a wide roof on a short base.
- **Weather Vane and Rooster Coop.** The vane is a thin mast with a long horizontal arrow at the top, on a narrow cupola. The coop is a wide plank box with a bird on its ridge. Nothing shared.
- **Gatehouse and the gates.** The Gatehouse stands on a spot and has a roof and a flag. A gate has two lantern posts and planks across the road. They never sit on the same kind of tile.
- **Treehouse and scenery trees.** Scenery trees are round blobs. The Treehouse has a lobed crown with a house sticking out to the right, a rope ladder, and the build spot under it.

### 7.3 Overlap

The same check as tests/theme/test_silhouettes.gd: 40 by 40 coverage masks, every look of every tower, all 26 towers. The test fails at 0.80. The closest pairs that include a new tower:

| Pair | Overlap |
|---|---|
| Firefly Jar and Gatehouse | 0.73 |
| Gingerbread House and Nettle Hut | 0.71 |
| Bakery and Library | 0.70 |
| Lullaby Bell and Firefly Jar | 0.70 |
| Firework Tower and Gingerbread House | 0.70 |
| Bakery and Fox Den | 0.69 |
| Lullaby Bell and Gingerbread House | 0.69 |
| Bakery and Nettle Hut | 0.69 |

The closest pair today is 0.72, and the first expansion kept its new pairs at 0.71 or below. Firefly Jar and Gatehouse are both tall and narrow; the jar is round with a bail on top, the Gatehouse square with a pointed roof and a flag. E9.0 should push that pair lower (a wider crate under the jar).

Fixes made while sketching: Bakery and Fox Den were 0.79 until the den became a lower, wider mound with a bigger fox. Cuckoo Clock and Dovecote were 0.78 until the Dovecote got its wide drum and mushroom roof and the clock became slim. Gingerbread House and Lullaby Bell were 0.76 until the roof overhang. Gatehouse and Gingerbread House were 0.75 until the Gatehouse became a tall narrow tower.

Inside each tower, the looks must differ at under 0.97. The closest are the Treehouse's (0.89; its paths change the crown, not the trunk), then the Dovecote 0.85 and the Lighthouse 0.84. The rest are between 0.69 and 0.83.

Box: every look fits, except Acorn Storm's top basket, 2.5 units too high in the sketch. E16.0 lowers it.

### 7.4 New concept colors

Starting values, put into palette.gd with tests in each region's E{r}.0. Each fill's contrast with the ink outline, lower of normal and deuteranope vision:

| Token | Value | On INK_LINE | Used by |
|---|---|---|---|
| GLASS | `#f3e2b0` | 13.03 | Firefly Jar, Lighthouse lamp, Library windows |
| GINGER | `#b8783f` | 4.63 | Gingerbread House walls |
| GINGER_DARK | `#8f5a2e` | (inside the house's outline) | Gingerbread House roof |
| ICING | `#fbf3e6` | 15.23 | Icing drips |
| GUMDROP_A, GUMDROP_B | `#e0644f`, `#f2c14e` | (small details) | Gumdrops |
| CANE | `#f6efe2` | 14.67 | Candy Cane Fence, with HEART stripes |
| NETTLE | `#86a24a` | 5.76 | Nettle leaves |
| NETTLE_DARK | `#5d7a34` | (veins, detail only) | Nettle veins |
| BRASS | `#d6a43e` | 7.38 | Golden Well, Royal Dovecote, vane arrow, pendulum |
| BOOK | `#b0607a` | 3.83 | Library roof cover. Raised from my first `#8c4a5e`, which was 2.60 |
| FOX | `#d97a3a` | 5.43 | Fox |
| FOX_SILVER | `#cfc6bd` | 9.96 | Silver Fox |
| OAK | `#6f8a3f` | 4.25 | Treehouse crown |

Warm is ours: none of these is a creature color.

### 7.5 Tower states drawn by shape

- **Lighthouse build up.** EXPANSION2 says the beam brightens. Brightness alone is a color signal. The render widens the beam with the build up, and may brighten it as well (request, section 14).
- **Treehouse growth.** EXPANSION2 says the crown fills out. A fuller crown per growth step would multiply the atlas looks. Instead: a small overlay of acorns in the crown, one acorn per growth step, drawn by a new theme function (request to the architect, section 14). It reads by count.
- **Gingerbread House as a decoy, Candy Cane thorns, Tinker's mending.** Their effects are shots and sparks, drawn by the render: a crumb burst, a small star of thorns, a hammer spark.

## 8. The 14 creatures and 8 bosses

### 8.1 Rules

As EXPANSION_LOOK.md: cool colors (blues, lilacs, teals), big friendly eyes, ink outlines, feet at the bottom of the box, facing right, 4 frames of motion, puff into sparkles. No teeth shown except the Gnawler's two flat buck teeth, no claws, no weapons beyond pebbles, sticks and pot lids. Every frame stays within the box (60 units each way from the center for creatures, at 100 a cell before the size).

### 8.2 Creatures

| Region | Creature | Size (cells) | Silhouette | Color | Motion |
|---|---|---|---|---|---|
| 9 | Gnawler | 0.62 | A low rodent with big buck teeth and a flat paddle tail behind | `#9a8fc0` | Scurries; the tail flaps |
| 10 | Lobber | 0.64 | A tall bean with one arm wound far back over its head holding a pebble, and a belly pouch | `#86a0d6` | The throwing arm swings back and forth |
| 10 | Leafcloak | 0.62 | Wrapped in three big leaves, the top one bent forward as a hood, eyes in its shadow. Never a sheet ghost: the leaf veins and the hood point show | `#7fb3a2` | The cloak sways |
| 11 | Potlid | 0.62 | Round, wearing a cooking pot as a helmet with two handles, holding a pot lid face on as a shield | `#8f99c9`, pot `#b4bdd6` | Marches, lid held up |
| 11 | Wobbler | 0.7 | A two tier fluted jelly with a knob on top and eyes in the lower tier | `#9cc3e6` | Wobbles: squashes and stretches |
| 12 | Popthorn | 0.6 | A thistle shaped vase body with a brush of spines on top and spiky leaf arms | `#8f9fd0`, spines `#c3a7e8` | Bobs; the spines shiver |
| 12 | Drumkin (was Tumtum) | 0.64 | Stout, a drum on its belly, two sticks raised high. Not a rabbit: no long ears | `#7d88c9`, drum `#bcc7ee` | The sticks beat |
| 12 | Pickpocket | 0.6 | A hunched sneak on tiptoe, one long arm reaching forward, a pouch at its hip, a hooked tail. No mask, no stripes | `#98a9dc` | Tiptoes, the reaching hand twitches |
| 13 | Stiltwalker | 0.7 | A small round body high on two long stilts | `#9b8fd6` | The stilts stride |
| 14 | Dropper | 0.6 | A round flyer with stubby wings and a netted stone hanging below | `#7aa6cf` | Flaps; the stone swings |
| 14 | Dartling | 0.5 | A swift: crescent wings swept back, a forked tail | `#69b8c8` | Darts; wings flick |
| 15 | Goldnose | 0.64 | A low body with a long upturned snout ending in a pale tip with a glint. The tip is BONE, not gold: gold is ours | `#8c84c4` | Sniffs; the snout lifts and dips |
| 15 | Slippet | 0.6 | A sleek, low, glossy newt shape with highlight streaks along its back | `#5fb0c4` | Slides, wiggling |
| 16 | Fluffle | 0.62 | A dandelion clock head, round and pale, on a small body | `#8ea0d8`, head `#e4eaff` | Floats and bobs; a few seeds drift |

Contrast of each body color with the ink outline: 4.91 (Goldnose) to 9.08 (Wobbler).

### 8.3 Bosses

| Region | Boss | Size (cells) | Silhouette | Color | Motion |
|---|---|---|---|---|---|
| 9 | Rumblefoot | 1.16 | A big round body on two huge flat feet, one raised mid stomp, a small low head with big eyes. No ears, no chest marks, no grin | `#8478b8` | Stomps; dust puffs at the feet |
| 10 | Cragback | 1.2 | A low beast with a stack of square rocks on its back and one arm raising a round boulder. The rocks are its cloak | `#7d8fb0`, rocks `#a3acc2` | Lumbers; the boulder lifts |
| 11 | Kettlehump | 1.2 | A low beast carrying a huge kettle on its back: handle arch, spout, lid knob. No steam curl | `#7a86b8`, kettle `#aeb7d0` | Plods; the lid rattles |
| 12 | Boomtum | 1.2 | A huge round drummer with a bass drum on its belly and two mallets raised high | `#6f7cc0` | Mallets beat |
| 13 | Highstep | 1.16 | A round body on two long jointed legs, one knee high | `#9686cf` | High steps |
| 14 | Squallwing | 1.2 | A flyer with wide scalloped cloud wings, a fan tail and a stone sack below. No lightning, no thunderbird | `#7f94c8`, wings `#b9c7ea` | Wings beat slowly |
| 15 | Grabblepaws | 1.2 | Glossy and round, with two long arms reaching forward and up, hands open. Unlike Burrowbelly's low, wide spade paws | `#5f9fbf` | Arms reach and pull back |
| 16 | Old Midnight | 1.24 | A big four legged, night blue, shaggy beast with small cream dots in its coat (plain dots, not sparkles), twig antlers, sleepy pale eyes, and a tail arching over its back to a soft round tuft, where its Fluffles come from | `#5a68ab` | Walks slowly; the tuft sways |

Old Midnight's blue is the darkest creature color. At 3.20 with the ink outline it is the lowest of the cast; a darker night blue (`#3e4a86`, 1.9) would lose its outline.

Three statuses EXPANSION2 7.4 gives their own looks, and these are always drawn: **cloaked** is the Leafcloak's leaves and the Cragback's rocks, **slippery** is the Slippet's and Grabblepaws' glossy highlight streaks, **capped** is the Wobbler's jelly tiers and the Kettlehump's kettle.

### 8.4 Overlap

Same test as 7.3, every creature against every creature and every boss against every boss, old and new:

| Pair | Overlap |
|---|---|
| Scamp and Popthorn | 0.73 |
| Potlid and Drumkin | 0.73 |
| Scamp and Potlid | 0.73 |
| Puffball and Wobbler | 0.72 |
| Grumblesack and Kettlehump | 0.72 |
| Cragback and Boomtum | 0.71 |
| Popthorn and Fluffle | 0.71 |

All under 0.80. Small creatures share the same round body, so the 0.73 pairs are about that body. They differ in the piece on top: the Scamp's ears, the Popthorn's spine brush, the Potlid's pot and lid, the Drumkin's raised sticks. Fixes made while sketching: Old Tusk and Rumblefoot were 0.78 until Rumblefoot stood on two huge feet; the Wobbler first read as a bell and became two jelly tiers.

Box: Highstep's raised knee (frames 1 and 3) is 2 units over the top, and Squallwing's wingtips 0.25 over the sides. E13.0 and E14.0 trim them.

## 9. New status marks

EXPANSION2 7.4 lists six new statuses that need marks. Each is a shape in its own place around the creature, so any number can show at once with the old marks (fright on both sides, hidden and awake at the crown, drowsy at the upper right, low health below). Proposed ids, added to the end of `Silhouettes.MARKS` so the old marks keep their numbers: `stung`, `pecked`, `held`, `hushed`, `lent`, `drummed`, and `night` (below).

| Mark | Status | Place in the creature box | Look |
|---|---|---|---|
| `stung` | Stung by a Nettle Hut | Front, low | Three pins with round heads stuck in at an angle |
| `pecked` | Pecked by a Woodpecker Post | On the body's front | A small pale shield with a V notch knocked out of its top |
| `held` | Held by a Cuckoo Clock, or hovering at a Whirling Vane | Crown, left | A small clock face with two hands |
| `hushed` | In a Library's ring | Right shoulder | A speech bubble with a tail, crossed by an ink slash. No letters, so nothing to translate |
| `lent` | Lent armor by a Potlid or Kettlehump | Left shoulder | A small pot lid with a knob, the Potlid's own lid |
| `drummed` | Drummed by a Drumkin or Boomtum | Behind, low | Two beat arcs opening backward |
| `night` | Old Midnight while cloaked | In place of the creature | A dark night cloud with two pale eyes and a few dots, drawn instead of the boss, as `dug` is drawn instead of a digger |

Two changes to EXPANSION2 7.4's ideas:

- **Held at a vane.** 7.4 suggests "a curl of wind for a hover". A curl is the hidden mark (and the Mistwisp). A hovering creature is held, so it shows the same clock face. The Whirling Vane's dotted ring (section 10.5) tells where.
- **Pecked.** "A dent on its shell": the notched shield is that dent, drawn so it reads on any creature, shell or not.

All six together, with fright, hidden and slowed, stay apart on b5_marks.png. At 48 dp each is a few pixels: the panel row and the effect carry the detail, the mark says "something is on it".

Contrast: every mark is pale (FLOUR or BONE) in an ink casing, like the old marks, so it reads on any ground and any creature. The hushed slash is ink, not red. The `night` cloud is `#2c2f5a`, too dark for its ink outline (1.33), so it gets a pale MOON rim inside the outline; on the road it is 7.98, its eyes 12.33.

## 10. Map features

### 10.1 Hilltop `H` (region 10)

A build spot raised on a rocky knoll.

- **Shape.** The spot sits about 8 units higher than a plain spot, on a flat topped knoll a little wider than the spot. Below the spot's front edge a dark cliff face drops to the bottom of the cell, with a few crack lines. So in flat a hilltop is "a spot on a ledge", taller than any spot around it.
- **The tower** on it is drawn exactly as on a spot. The cell center does not move, so the render needs no offset. The pennants hang over the cliff face.
- **Scenery** never has a cliff face and never has rocks this big, in any region.
- **Colors.** KNOLL `#b5ab94`, KNOLL_FACE `#4f4a42`. Ink on the knoll 7.36, the face on the knoll 3.86. The knoll on the ground is 2.84 to 4.42 (lowest on Saltwind Heights), and the ink outline around it carries the shape there, at least 3.06 on any new ground (section 3).
- **Who draws it:** MapArt, as part of the ground, once `H` is a grid character (engine amendment, 15.11).

### 10.2 Stepping stones `S` (region 13)

A road tile where a stream crosses.

- **Shape.** The road's sand inside its edges becomes dark stream water. Three flat round stones sit along the road's line, smaller and darker than spots, each with a darker side below. Pale ripple arcs around each stone. The ink bank lines keep the road's outline, so the road still reads as one road.
- **Never** pale dots or chevrons on the water (slides and flight lines own those).
- **Route lines** draw over it unchanged: ROUTE on the water is 8.55.
- **Colors.** STREAM `#2b4a5a`, STEP_STONE `#b9b2a3`, STEP_STONE_SIDE `#7a7266`, RIPPLE `#a3cad6`. Stream on road 5.94, stones on the stream 4.47, ripples 5.37. Walkers crossing it: 3.17 (Gnawler) to 4.06 against the water.
- **In Tenfords' scenery** water never touches a road, so the only water on a road is a stepping stone tile.
- **Who draws it:** MapArt, once `S` is a grid character.

### 10.3 Sturdy gate

A Gatehouse makes gates near it sturdy (EXPANSION2 6.9). EXPANSION2 asks for "a stone band".

- **Shape.** Square stone pillars around the foot of both gate posts, with a wider capstone on each, and iron straps as detail. Across the road the posts are at 33 units from the center; side on at 13. The pillars are wider than the wooden posts, so a sturdy gate reads in flat. With a fixed gate the padlock still shows; side on it overlaps the near pillar slightly.
- **Colors.** STONE with ink, 6.57; STONE_DARK capstones.
- **Who draws it:** a new MapArt overlay over CLOSED and FIXED gates (request, section 14).

### 10.4 Climb icon

A Stiltwalker steps over gates. EXPANSION2 asks for a step icon where its line crosses a gate, beside the breakers' crack.

- **Shape.** An arched arrow hopping over the gate: from the near side, up over the gate's top and down on the far side, with an arrowhead, pointing the way the route runs. FLOUR in an ink casing, the same weight as the crack (FLOUR on INK 14.65).
- The crack is a zigzag going down; the hop is an arch going over. Different in flat.
- If both a breaker and a climber reach a gate, the render shows the crack. The climb is in the route line.
- **Who draws it:** the render, as it draws the crack today (src/render/map_routes.gd).

### 10.5 Vane-bent flight lines

A Weather Vane bends flyers toward it (EXPANSION2 6.11).

- The flyer's dotted line runs in two legs: from the entrance to the vane, then from the vane to the base. Only the bent line shows, never the straight one as well.
- A Whirling Vane, which also holds flyers, adds a small dotted ring around the bend.
- The dots are the flight line's own, so nothing new to learn.
- **Who draws it:** the render.

## 11. Region scenery

### 11.1 Rules for all eight

- No building, lantern, moon, star, mist curl, red triangle, bunting, kite, well, clock, lighthouse or weathercock in the scenery. Those are towers, marks or effects.
- Scenery is never a game signal, so it needs no fixed contrast. It still gets light fills on the dark grounds (risk 4), and the E{r}.0 test asks 2:1 for big outlined shapes and 3:1 for small light accents.
- Nothing in scenery looks like a spot (flat pale oval), a hilltop (cliff face), a stepping stone tile (water on a road) or a creature (no eyes).
- Each region has one big piece, one low piece and small fillers. Big pieces stay off cells next to the road, as today.

### 11.2 Per region

| Region | Big piece | Low piece | Fillers | Kept apart from |
|---|---|---|---|---|
| 9 Copper Gorge | Split rock crags: two or three angular rust slabs leaning together | Fern fans, bright against the rust | Rust chips and fern tufts | Saltwind Heights (tall and vertical against low and flat); the Lighthouse (no stripes, no cap) |
| 10 Saltwind Heights | Gorse cushions with yellow flowers, low and bent by the wind: nothing in this region is tall | Thrift cushions with pink heads, flat slate slabs | Wind bent grass streaks | Copper Gorge |
| 11 Heatherfold | Thin white birches with dark dashes and small airy crowns | Low, wide heather mounds with flower dots | Peat stacks, heather chips | Blossomvale (thin white trunks and low mounds against round pink crowns) |
| 12 Fairmeadow | Sunflower clumps, three heads on tall stems | Marigold patches | Straw flecks | The fair itself (bunting, tents, lanterns, the well, the clock) stays off the map, so nothing reads as tier pennants or a tower |
| 13 Tenfords | Pollarded willows: a short trunk with a broom of upright switches, unlike Willow Fen's weeping willows | Small round pools within one cell, with ripples; flag iris clumps | Iris tips and leaf tufts | Blossomvale (water and spiky leaves against round crowns) |
| 14 Breezy Downs | Wind shaped hawthorns: trunk leaning hard downwind, the flat crown streaming off to one side | Cowslip clusters | Wind streaks | No pale chalk patches (they look like spots), no sheep (they look like Puffballs), no blue flowers (cool is theirs) |
| 15 Blossomvale | Round pink blossom trees on dark trunks, a few petals falling | Petal drifts, primroses | Petals | Heatherfold, Tenfords |
| 16 Dawnreach | Gold hay stooks in pairs | Poppy patches | Gold tipped grass | No oaks (the Treehouse is an oak) |

Two looks the sketch rejected:

- **Copper Gorge's hoodoos.** My first tall piece was a banded pillar of stacked rock. Next to a Lighthouse it read as one: tall, tapering, striped. The crags have no bands and lean.
- **Breezy Downs' hawthorns.** In the sketch the crown sat level on the trunk and read as a toadstool, which Starglen owns. The real one leans its trunk hard and puts the crown downwind.

### 11.3 For a deuteranope

Part one found three pairs of grounds that look alike to a deuteranope. b7_regions_deuteranope.png shows them with their scenery:

- **Heatherfold and Blossomvale.** Thin straight birches, low wide mounds and stacked peat against round crowns on short trunks and scattered petals. Vertical lines against round blobs.
- **Copper Gorge and Saltwind Heights.** Tall leaning crags and fern fans against low cushions, flat slabs and horizontal streaks. Tall against flat.
- **Tenfords and Blossomvale.** Pools, broom shaped willows and spiky iris against round crowns and petals.

### 11.4 Colors

Starting values, with contrast on the region's ground (lower of normal and deuteranope vision). E{r}.0 tunes them inside the test.

| Region | Token | Value | On ground |
|---|---|---|---|
| 9 | Rock | `#d9a07c` | 2.97 |
| 9 | Fern | `#a3b866` | 2.89 |
| 10 | Gorse | `#7d8a4c` | 1.73, too low: E10.0 lightens it |
| 10 | Gorse flower | `#eec356` | 3.88 |
| 10 | Thrift | `#e7a3b6` | 3.18 |
| 10 | Slate slab | `#b3b6b0` | 3.14 |
| 11 | Heather | `#c27aaa` | 2.95 |
| 11 | Heather flower | `#cf8bb8` | 3.56 |
| 11 | Birch | `#efe6d2` | 7.23 |
| 11 | Birch leaf | `#b5c063` | 4.55 |
| 11 | Peat | `#9a7a62` | 2.34 |
| 12 | Sunflower | `#f2c14e` | 6.00 |
| 12 | Marigold | `#f08a3c` | 4.03 |
| 12 | Straw | `#e6cf8f` | 6.56 |
| 13 | Pollard | `#b08a64` | 3.19 |
| 13 | Willow switch | `#a9bd6a` | 4.87 |
| 13 | Iris | `#f2cf4e` | 6.61 |
| 13 | Iris leaf | `#6f9a5a` | 3.09 |
| 14 | Hawthorn | `#8fa06e` | 3.54 |
| 14 | May blossom | `#f6efe2` | 8.75 |
| 14 | Cowslip | `#f2c14e` | 5.97 |
| 15 | Blossom | `#eaa6bb` | 4.75 |
| 15 | Blossom light | `#f6cdd8` | 6.52 |
| 15 | Trunk | `#a07a66` | 2.43 |
| 15 | Primrose | `#f4e6a0` | 7.42 |
| 16 | Stook | `#dcb767` | 5.28 |
| 16 | Stook band | `#c79a52` | 3.92 |
| 16 | Poppy | `#f0705a` | 3.44 |
| 16 | Grass tip | `#f2c14e` | 6.00 |

### 11.5 Backdrops

EXPANSION2 section 2 puts several things "in the backdrop": a waterfall, peat stacks, tents and bunting, windmills and kites, an abbey, a far weathercock. There is no region backdrop in battle: src/ui/backdrop.gd is one dusk sky for every region, and the map fills the screen. Those things are not drawn in battle. Where one matters it moves into the scenery (peat stacks, Heatherfold) or stays out (tents, bunting, kites, windmills and the weathercock would all read as towers or pennants). Stone walls stay out too: on a map they read as roads or gates.

Part one said Dawnreach's dawn gold goes "in the sky behind the map". It goes in the gold stooks and grass tips instead, and in Dawnreach's corner of the campaign map, where the ui-engineer can warm the sky (suggestion, section 14). Part one's text is corrected to match.

## 12. Knocked out towers

EXPANSION2 says knocked out towers "sit dark and dented" (section 2) and are "drawn dim and slumped" (5.9 and 7.4).

The look, already in the code from part one: **the tower drawn dim, with the crack and a tilted ring of three pale five point stars over its top.** It "sees stars". No slump: a tilted or squashed tower would need a new atlas look for each of the 26 towers at 10 looks each, and the stars already say "knocked out" by shape.

Request to the designer: change both phrases to match.

- Section 2: "Towers that are knocked out sit dim, cracked and seeing stars, never broken apart or burning."
- 5.9 and 7.4: "Drawn dim, with a crack and a ring of stars over it (the knocked out mark)."

## 13. Build order per region

Each region's step E{r}.0 does the art before the region's rules land:

1. The region's scenery and color tokens in palette.gd and scenery_art.gd, with contrast tests. Take the region off `Palette.PLAIN_GROUNDS`.
2. Its two towers at every look (tiers 1 and 2, both paths at tiers 3 to 6), in the silhouette and box tests.
3. Its creatures and boss, in the silhouette tests.
4. Its new marks and map features, with tests.
5. A sketch sheet for Bart, from the real code.

| Step | Theme work beyond steps 1 to 3 | What the render needs from it, and draws |
|---|---|---|
| E9.0 | None | Firefly spark chain (a zigzag between targets), the Tinker's hammer spark when it mends, Gnawler bites, Rumblefoot's stomp ring and dust |
| E10.0 | Hilltop `H` in MapArt | The Lighthouse beam, widening with build up; Gingerbread crumb burst; candy cane thorn star; the Lobber's pebble arc |
| E11.0 | Marks `stung`, `pecked`, `lent` | Wood chips on a peck; the marks on creatures |
| E12.0 | Marks `held`, `drummed` | Coins sparkling up from pops in the Wishing Well's ring; the marks |
| E13.0 | Stepping stones `S` in MapArt, the sturdy gate overlay | The climb icon beside the crack; dove streaks; the sturdy overlay on gates in reach of a Gatehouse |
| E14.0 | None (held covers the hover) | Vane-bent flight lines and the hover ring; the kite ribbon; the Dropper's stone drop |
| E15.0 | Mark `hushed` | The Library's ring; the fox's pounce, a quick orange streak |
| E16.0 | Mark `night`, the Treehouse acorn overlay | Old Midnight drawn as `night` while cloaked; acorn shots; a creature the rooster sends back hops off with a puff; the acorn overlay by growth step |

## 14. Requests

**To the game designer (EXPANSION2.md):**

1. Tumtum becomes Drumkin (`drumkin`) everywhere, if Bart agrees (section 6). Boomtum stays.
2. Knocked out wording, sections 2, 5.9 and 7.4 (section 12).
3. 7.4: a hovering creature shows the held mark, not a curl of wind (section 9). The pecked mark is "a notched shield mark". The hushed mark is "a crossed out speech bubble", no letters.
4. 6.11: the Weather Vane has no crescent and no rooster: an arrow with a swallowtail tail.
5. 7.4 "a Treehouse's crown fills out with its growth" becomes "acorns appear in a Treehouse's crown, one per growth step".

**To the render engineer:**

1. Draw the six new marks and `night` from Silhouettes when they land, in their slots (section 9). `night` replaces Old Midnight while cloaked.
2. The climb icon beside the crack, and the crack wins (10.4).
3. Bent flight lines and the Whirling Vane's hover ring (10.5).
4. The Lighthouse beam widens with build up, not only brightens (7.5).
5. The shots and sparks in section 13.
6. The sturdy gate overlay and the Treehouse acorns, from theme functions.

**To the architect, through the DM (contract):**

1. `Silhouettes.MARKS` gains `stung`, `pecked`, `held`, `hushed`, `lent`, `drummed`, `night` at the end.
2. A sturdy gate overlay, for example `MapArt.draw_sturdy(canvas, center, cell, across)`, drawn over CLOSED or FIXED gates.
3. A Treehouse growth overlay, for example `Silhouettes.draw_growth(canvas, center, cell, steps)`, 0 to 3 acorns. A tower mark cannot carry a step count, because its frame is for animation.
4. `H` and `S` in the grid characters and in MapArt's road and spot handling, with the engine amendment (15.11).

**Suggestion for Bart, through the DM:** the campaign map could warm the sky over Dawnreach's corner toward dawn. It is the ui-engineer's map, and nothing in battle changes.

## 15. Risks

1. **Firefly Jar and Gatehouse at 0.73.** Highest new tower pair. E9.0 widens the jar's crate; the test catches any drift past 0.80.
2. **Library Archive in flat.** Its two book stacks on the roof are square blocks, close to battlements in flat. The colored books show it in color, and the open book roof between them stays. E15.0 checks it against the Barbican, the only other tower with two raised side pieces.
3. **Hilltops on light ground.** The knoll is 2.84 on Saltwind Heights' ground and lower on its light patches. The ink outline and dark cliff face carry it. If it does not read on the phone, E10.0 darkens the face, not the knoll.
4. **Stepping stones next to Tenfords' pools.** Both are water. The rule that scenery water never touches a road keeps them apart; the stones and bank lines are only on roads.
5. **Small marks at 48 dp.** Six new marks are a few pixels each on the cover screen. The creature panel and the effects carry the detail.
6. **Warm scenery in Fairmeadow and Dawnreach.** Sunflowers, marigolds and stooks are warm, as towers are. They have no windows, no lantern, no build spot, and they stay off road cells, so they read as fields. If they pull the eye from towers, E12.0 and E16.0 make them smaller.
7. **Pickpocket and Rumblefoot.** Easy to draw too close to famous characters by accident. The look rules in section 6 stand; the DM checks the E12.0 and E9.0 sketches with that in mind.
8. **Old Midnight's contrast.** 3.20 with its outline, the lowest of the cast. It is never smaller than 1.24 cells, so its outline is wide.
