# Forkline second expansion: the look of regions 9 to 16

Art director, 2026-12-03. Build step A4 (contract 15.12 and 15.18), in two parts.

- **Part one (sections 1 to 5)** covers what the contract fixes before the region designs: how tiers 4 to 6 look, the two tower damage marks, and the ground colors of regions 9 to 16. It is in src/theme/ and tests/theme/.
- **Part two (sections 6 to 15)** covers the rest, from docs/design/EXPANSION2.md: names, the 16 new towers, the 14 creatures and 8 bosses, the new status marks, the map features, each region's scenery, the knocked out look and the build order. It is a plan with concept drawings, and each region's step E{r}.0 builds its part, with tests. Regions 9 to 11 are in the code: sections 16 to 18.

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
| 9 | Firefly Jar | A big round glass jar with a lid and a wire bail, on a short post over a wide, low plank crate. It glows. Reads as a "light bulb" shape | Firefly Swarm: three jars side by side on a shelf, the middle one biggest | Far Flicker: one tall long-necked jar with a spark on its tip | GLASS jar with a firefly glow, INK bail, TIMBER crate |
| 9 | Tinker's Shed | A plank shed with a one-sided slate roof sloping down to the right, a long ladder up its tall left wall, and a spoked crank wheel on its low right wall | Master Tinker: a chimney, and a big iron cogwheel on a post above the roof | Patch Crew: the crank wheel gives way to a second, smaller shed up on posts, joined to the first by a plank | TIMBER walls, SLATE roof, STONE_DARK cog |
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

## 16. Region 9 as built (E9.0)

Steps 1 to 3 and 5 of section 13. Region 9 needs no new marks or map features.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists so the older ones keep their places:

- `TOWERS`: `firefly_jar` (specs `firefly_swarm`, `far_flicker`), `tinkers_shed` (specs `master_tinker`, `patch_crew`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `gnawler`, size 0.62. `BOSSES`: `rumblefoot`, size 1.16. Neither flies.
- Copper Gorge has its own scenery and is off `Palette.PLAIN_GROUNDS`.

**Changes from the plan above**, all mine:

- The Tinker's Shed's roof slopes down to the right, not the left, with the ladder up the tall left wall. With the high side on the right, the shed met the Bakery's dome and chimney at 0.80; now 0.70.
- Patch Crew's second shed stands on posts, so the pair has a gap under it.
- The Firefly Jar stands on a short post over a wide, low crate. A wider crate alone took it to 0.80 against the Night Bell; the post's waist brings that to 0.71. Against a stand-in drawn from the Gatehouse row of 7.2 it is 0.61 at most, so risk 1 of section 15 is met; E13.0 checks it against the real Gatehouse.
- Copper Gorge's crags: two angular slabs leaning together and a small one at their foot, no bands and no cap.

**Colors** (palette.gd, contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| GLASS | `#f3e2b0` | 13.03 on INK_LINE |
| CREATURE_GNAW, CREATURE_GNAW_TAIL | `#9a8fc0`, `#7a6fa6` | 5.62 and 3.69 on INK_LINE |
| BOSS_RUMBLE | `#8478b8` | 4.25 on INK_LINE |
| COPPER_ROCK, COPPER_ROCK_SHADE | `#d9a07c`, `#c08a68` | rock 2.95 on the ground (big, outlined: 2:1) |
| COPPER_FERN, COPPER_FERN_DARK | `#a3b866`, `#7d9147` | fern 2.89 (big, outlined: 2:1) |
| COPPER_CHIP, COPPER_TUFT | `#e8b896`, `#bccf7d` | 3.69 and 3.73 (small accents: 3:1) |

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region9.gd holds every look of each new tower against every look of every other tower under 0.80, a stricter check than the older towers meet (their closest pair in that check is Lullaby Bell and Bramble Cottage at 0.82). The closest new pairs: Tinker's Shed and Snow Fort 0.76 (both at tier 2), Firefly Jar and Lullaby Bell 0.71, Tinker's Shed and Firework Tower 0.71. Tier 1 against tier 1: Tinker's Shed and Snow Fort 0.71, Firefly Jar and Lullaby Bell 0.53. Each tower's own looks differ at 0.82 at most. Creatures: the Gnawler's closest is the Yawner at 0.50; Rumblefoot's is Ironshell at 0.74.

**Unchanged by a pixel:** tests/theme/test_tiers.gd hashes every older tower at tiers 1 to 3, every older creature and boss in 4 frames, the older marks and the grounds of regions 1 to 8.

**For the render engineer** (V9): the spark's zigzag, the hammer spark on `mended`, Gnawler bites and Rumblefoot's stomp ring and dust, as section 13 lists. Rumblefoot's own frames already lift one foot at a time (frames 1 and 3) and puff dust where it lands (frames 0 and 2).

## 17. Region 10 as built (E10.0)

Steps 1 to 5 of section 13. Region 10 needs no new status marks. Its one map feature, the hilltop `H`, is in MapArt.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists so the older ones keep their places:

- `TOWERS`: `lighthouse` (specs `storm_lamp`, `sweeping_lamp`), `gingerbread_house` (specs `gingerbread_manor`, `candy_cane_fence`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `lobber`, size 0.64, and `leafcloak`, size 0.62. `BOSSES`: `cragback`, size 1.2. None flies.
- Saltwind Heights has its own scenery and is off `Palette.PLAIN_GROUNDS`.
- `MapArt` draws `H` as part of the ground, and `ground_of` takes a run map whose first feature character is `H` to `saltwind_heights` (contract 15.20). `S` waits for E13.0.

**Changes from the plan above**, all mine:

- **Gingerbread Manor.** The second storey is narrower than the ground floor, under its own wide iced gable. With a storey as wide as the walls the Manor met the Night Bell at 0.83; now 0.76.
- **Candy Cane Fence.** On each side a tall cane rises in front of the roof and a short one stands under the eave, hooks turned outward. Two short canes beside the walls added too little to the outline (0.78 against Patch Crew); now 0.74.
- **GINGER_DARK** is `#966138`, a little lighter than the plan's `#8f5a2e` (2.93), because the roof is the house's outline and needs 3:1.
- **Gorse** is `#9ea862` (2.54 on the ground). The plan's `#7d8a4c` (1.73) shades the cushions' lee side.
- **The Lighthouse's rock** is STONE_DARK, so it does not merge with the stone steps.
- **The Lobber's pebble** is Cragback's rock color, so the two throwers share a look.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| GINGER, GINGER_DARK | `#b8783f`, `#966138` | 4.63 and 3.25 on INK_LINE |
| ICING, CANE | `#fbf3e6`, `#f6efe2` | 15.23 and 14.67 on INK_LINE |
| GUMDROP_A, GUMDROP_B | `#e0644f`, `#f2c14e` | small details |
| CREATURE_LOB, CREATURE_LOB_POUCH | `#86a0d6`, `#c4cfe6` | 6.19 and 10.59 on INK_LINE |
| CREATURE_LEAF, CREATURE_LEAF_SHADE | `#7fb3a2`, `#2f4a52` | 6.86 on INK_LINE; EYE on the shade 9.22 |
| BOSS_CRAG, BOSS_CRAG_ROCK | `#7d8fb0`, `#a3acc2` | 5.02 and 7.29 on INK_LINE |
| KNOLL, KNOLL_FACE | `#b5ab94`, `#4f4a42` | INK_LINE on the knoll 7.36, the face on the knoll 3.86 |
| SALTWIND_GORSE, SALTWIND_GORSE_SHADE | `#9ea862`, `#7d8a4c` | gorse 2.54 on the ground (big, outlined: 2:1) |
| SALTWIND_THRIFT_LEAF, SALTWIND_SLATE | `#a3b08f`, `#b3b6b0` | 2.80 and 3.14 (big, outlined: 2:1) |
| SALTWIND_GORSE_FLOWER, SALTWIND_THRIFT, SALTWIND_GRASS | `#eec356`, `#e7a3b6`, `#c9cc95` | 3.88, 3.18 and 3.87 (small accents: 3:1) |

The creature colors are cool (blue to teal), the tower colors warm, as the test checks.

**The hilltop.** The spot stands 8 units higher on a flat knoll 47 by 27 units, a little wider than the spot. Below the knoll's front edge a dark cliff face with four cracks drops to the bottom of the cell. In one flat color the hilltop rises above a plain spot and reaches the bottom of its cell, so it reads by shape. A tower on it is drawn as on a spot, and its pennants hang over the cliff face. No scenery grows on it. Risk 3 of section 15 stands: on the light patches the knoll is 2.31 against the ground, and the ink outline (3.19) and the dark face carry it.

**Saltwind Heights' scenery.** Low gorse cushions bent by the wind: a long smooth rise on the windward left, the crown pushed to the right, yellow flowers. Small thrift cushions with pink heads, flat angular slate slabs (never an oval, never a dark front face), and long low grass streaks lying over to the right. Every piece stays under a third of a cell tall, against Copper Gorge's crags of 60 units and more. Cushions and slabs keep off cells beside a road; grass streaks may stand there.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region10.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Gingerbread Manor and Night Bell 0.76, Gingerbread House and Scarecrow 0.75, Lighthouse and Firefly Jar 0.74, and the Gingerbread House at 0.74 against the Firework Tower, the Tinker's Shed and the Snow Fort. Tier 1 against tier 1: Gingerbread House and Bakery 0.69, Lighthouse and Firefly Jar 0.62. Each tower's own looks differ at 0.82 at most (the Lighthouse) and 0.72 (the Gingerbread House). Creatures: the Lobber's closest is the Sleepyhead at 0.66, the Leafcloak's the Scamp at 0.71, Cragback's Rumblefoot at 0.70.

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box. Measured with a display (tests/render/tower_extent.gd), the worst reach of all towers is 1.159 of a cell (limit 1.17) and the widest 0.539 (limit 0.55).

**Unchanged by a pixel:** test_tiers.gd's hashes of regions 1 to 8, and a new hash in test_region10.gd of region 9's towers at tiers 1 to 6, the Gnawler and Rumblefoot in 4 frames, and Copper Gorge's ground.

**For the render engineer** (V10), as section 13 lists: the Lighthouse beam, wider with build up and not only brighter; the Gingerbread crumb burst when a decoy is hit (GINGER and ICING crumbs); the candy cane thorn star (CANE with HEART); the Lobber's pebble arc (BOSS_CRAG_ROCK, Cragback's throw the same, bigger); range rings that count the hilltop. The Lobber's own frames swing its arm and Cragback's lift its boulder, so the throw can start from the raised hand.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e10\`: e10_towers.png (both towers at tiers 1, 2, both tier 3 paths, 4, 5 and 6, in color and flat, with gray and deuteranope copies), e10_creatures.png (4 frames, flat, and at 48 and 96 px a cell), e10_map.png (Saltwind Heights beside Copper Gorge on the same map, with hilltops, towers, creatures and a gate, plus gray and deuteranope copies) and e10_true_size.png (154 px and 48 px a cell).

## 18. Region 11 as built (E11.0)

Steps 1 to 5 of section 13. Region 11 has no map feature. Its three status marks are in Silhouettes.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists so the older ones keep their places:

- `TOWERS`: `woodpecker_post` (specs `ironbeak`, `twin_beaks`), `nettle_hut` (specs `great_nettle`, `nettle_patch`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `potlid`, size 0.62, and `wobbler`, size 0.7. `BOSSES`: `kettlehump`, size 1.2. None flies.
- `MARKS`: `stung`, `pecked` and `lent`, at the end after `knocked_out` (indices 9, 10 and 11). All three go over a creature, not a tower.
- Heatherfold has its own scenery and is off `Palette.PLAIN_GROUNDS`.

**The marks.** Each is pale (FLOUR or BONE) in an ink casing and has its own place in the creature box, so they show together with fright, hidden, napping, awake, low and the drowsy "z z":

| Mark | Place | Look |
|---|---|---|
| `stung` | Front, low, below the fright lines | Three pins with round heads stuck in at an angle |
| `pecked` | On the body's front | A flat topped shield, pointed below, with a V notch knocked out of its top edge off center |
| `lent` | Left shoulder, above the fright lines | The Potlid's lid from the side: a low dome on a rim with a knob on top |

Places kept free for the later marks: the crown's left (`held`), the right shoulder (`hushed`) and behind, low (`drummed`). The test checks that no new mark touches any other mark or those places.

**Changes from the plan above**, all mine:

- **Lent** is the lid seen from the side, not face on. Face on, a disc with a rim and a knob read as an eye at small sizes.
- **Pecked**: the notch sits off center. With a center notch the shield read as a heart.
- **Ironbeak** stands on the log's broken top, a few units into it, so it stays inside the tower box. The other looks keep the bird clinging to the log's right side; Twin Beaks adds a second one low on the left, under the birdhouse branch.
- **The Nettle Hut's** five leaves fan wider than in the sketch, with gaps between them. With the leaves close together the crown read as one dome, and the Great Nettle met the Night Bell at 0.78; now 0.74.
- **Kettlehump** is long and low: a wide body on four short legs, the kettle set back on it, the handle arching high and the spout out behind. My first, rounder build met Rumblefoot at 0.76; now Kettlehump's closest boss is Ironshell at 0.67.
- **Birches**: their leaves are small hanging tufts on short twigs up the top half of each trunk, with no outline. Tufts only at the top read as palm trees.
- **Heather flowers** are `#e9b3d6`, lighter than the plan's `#cf8bb8`, which was 1.20 against the heather mound (now 1.75). The birch's darker leaf is `#9aa651`, so it reaches 3:1 for a deuteranope too.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| NETTLE, NETTLE_DARK | `#86a24a`, `#5d7a34` | 5.79 on INK_LINE; the dark one for veins only |
| BARK (the log, an existing token) | `#8c603e` | 3.08 on INK_LINE |
| CREATURE_POT, CREATURE_POT_TIN | `#8f99c9`, `#b4bdd6` | 5.95 and 8.87 on INK_LINE |
| CREATURE_WOBBLE | `#9cc3e6` | 8.81 on INK_LINE |
| BOSS_KETTLE, BOSS_KETTLE_TIN | `#7a86b8`, `#aeb7d0` | 4.66 and 8.31 on INK_LINE |
| FLOUR, BONE (the marks) | | 14.63 and 13.52 on INK_LINE |
| HEATHER_BIRCH, HEATHER_MOUND, HEATHER_PEAT | `#efe6d2`, `#c27aaa`, `#9a7a62` | 7.22, 2.95 and 2.33 on the ground (big, outlined: 2:1) |
| HEATHER_BIRCH_LEAF, HEATHER_BIRCH_LEAF_DARK, HEATHER_FLOWER, HEATHER_GRASS | `#b5c063`, `#9aa651`, `#e9b3d6`, `#c9b98a` | 4.54, 3.37, 5.19 and 4.64 (small accents: 3:1) |
| HEATHER_BIRCH_DASH | `#4a3442` | 9.00 on the birch |
| HEATHER_MOUND_SHADE, HEATHER_PEAT_CUT | `#a8638f`, `#c4a283` | details inside an outline |

The creature colors are cool, the tower colors warm, as the test checks. The woodpecker is cream PLASTER with CROW wings and head and a HEART crest; its beak is STONE_DARK, Ironbeak's IRON.

**Heatherfold's scenery.** Two or three thin white birches with dark dashes, leaning a little, their leaves in small separate tufts. Low, wide heather mounds with a shaded lee side and flower dots. Small stacks of cut peat, three bricks, two, one, with square edges. Moor grass tufts and heather chips, which may stand beside a road; birches, mounds and peat never do. Against Blossomvale for a deuteranope (11.3), the test holds the shape: every outlined piece more than 12 units either way is a trunk at least four times as tall as wide or a mound at least twice as wide as tall, and no leaf tuft is more than 10 units across. So the moor has no round crown at all. A birch is a thin pale trunk, never a thick bark log, so it does not read as a Woodpecker Post.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region11.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Nettle Hut and Bakery 0.75 (the Nettle Patch against Grand Oven), Nettle Hut and Gingerbread House 0.75 (both at tier 2), Nettle Hut and Lullaby Bell 0.74, Nettle Hut and Firework Tower 0.73, Woodpecker Post and Lullaby Bell 0.73. Tier 1 against tier 1: Nettle Hut and Gingerbread House 0.72, Nettle Hut and Bakery 0.62. Each tower's own looks differ at 0.79 at most. Creatures: the Potlid's closest is the Leafcloak at 0.72, the Wobbler's the Puffball at 0.73, Kettlehump's Ironshell at 0.67. The new marks against every creature mark by shape alone, each in a mask of its own box: 0.66 at most.

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and every creature frame in its box. A creature wearing every creature mark at once stays in the mark box of draw_mark().

**Unchanged by a pixel:** test_tiers.gd's hashes of regions 1 to 8 and the 7 older marks, test_region10.gd's hash of region 9, and new hashes in test_region11.gd of region 10's towers at tiers 1 to 6, its creatures and boss in 4 frames, Saltwind Heights' ground with hilltops, and the `damaged` and `knocked_out` marks in 4 frames.

**For the render engineer** (V11), as section 13 lists: wood chips on a peck (TIMBER and BARK_TOP flecks), a sting (a few FLOUR pins or a small NETTLE leaf flick), and the three marks on creatures from `MARKS`, in their slots: `stung` while `sting_ticks` is above 0, `pecked` with `pecks` above 0, `lent` with `lent` above 0 (15.25). MapAtlas.add_status_marks() already bakes every mark in `MARKS`, so the three join the sheet with no change. The Potlid's own frames hold its lid up and Kettlehump's rattle its lid.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e11\`: e11_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat, with gray and deuteranope copies), e11_creatures.png (4 frames, flat, at 96 and 48 px a cell, each new mark alone and every creature mark at once on a Potlid, a Wobbler and a Scamp), e11_map.png (Heatherfold beside Saltwind Heights and Copper Gorge on the same map, with towers, creatures, marks and a gate, plus gray and deuteranope copies) and e11_true_size.png (154 px and 48 px a cell).

## 19. Region 12 as built (E12.0)

Steps 1 to 5 of section 13. Region 12 has no map feature. Its two status marks are in Silhouettes.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists so the older ones keep their places:

- `TOWERS`: `wishing_well` (specs `golden_well`, `deep_well`), `cuckoo_clock` (specs `grandfather_clock`, `town_clock`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `popthorn`, size 0.6, `drumkin`, size 0.64, and `pickpocket`, size 0.6. `BOSSES`: `boomtum`, size 1.2. None flies.
- `MARKS`: `held` and `drummed`, at the end after `lent` (indices 12 and 13). Both go over a creature, not a tower.
- Fairmeadow has its own scenery and is off `Palette.PLAIN_GROUNDS`.

**The marks.** Each is pale in an ink casing and has its own place in the creature box, so they show together with every older creature mark and the drowsy "z z":

| Mark | Place | Look |
|---|---|---|
| `held` | The crown's left | A small round clock face with two ink hands and a winding knob on top |
| `drummed` | Behind, low, under the fright lines | Two beat arcs opening backward, like sound leaving a drum |

The right shoulder stays free for `hushed` (E15.0). The test checks that neither new mark touches any other mark or that place.

**Changes from the plan above**, all mine:

- **Golden Well.** The canopy is a low, wide brass awning with round scallops and the coin on a short spike above it, not a dome. A dome met the Hush Bell's onion dome at 0.78; now 0.76.
- **Grandfather Clock.** A slim trunk under a hood much wider than it, with a brass ball at each shoulder. My first case, straight up and down, met the Storm Lamp at 0.87; now 0.75.
- **Town Clock.** The face is big (26 units across each way), wider than the Lighthouse's top, for the same reason.
- **Deep Well.** The posts stand taller, and a lantern sits on the middle of the beam.
- **Drumkin.** Short arms and long thin sticks spread wide in a V with knobs at the tips, so in flat the sticks never read as ears. The test holds the two knobs more than 55 units apart.
- **Boomtum.** Its eyes sit high, so a mallet coming down on the drum's top never crosses them. The bass drum's near head faces forward.
- **Ironbeak (region 11).** At the DM's request its bird stands 4 units lower on the broken top. Its reach was 1.187 of a cell, over MapAtlas.TOWER_REACH (1.17); now 1.109. Its overlap numbers are unchanged; the Woodpecker Post's own looks now differ at 0.80 at most.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| BRASS | `#d6a43e` | 7.38 on INK_LINE |
| WOOD (the clock cases, an existing token) | `#94633f` | 3.29 on INK_LINE |
| CREATURE_POP, CREATURE_POP_SPINE | `#8f9fd0`, `#c3a7e8` | 6.27 and 8.00 on INK_LINE |
| CREATURE_DRUM, CREATURE_DRUM_SKIN | `#7d88c9`, `#bcc7ee` | 4.85 and 9.87 on INK_LINE |
| CREATURE_PICK, CREATURE_PICK_POUCH | `#98a9dc`, `#c4c9e6` | 7.05 and 10.17 on INK_LINE |
| BOSS_BOOM, BOSS_BOOM_DRUM, BOSS_BOOM_MALLET | `#6f7cc0`, `#b7c0e6`, `#dfe4f7` | 4.12, 9.21 and 13.16 on INK_LINE |
| FLOUR, BONE (the marks) | | 14.54 and 13.52 on INK_LINE |
| FAIR_SUNFLOWER, FAIR_LEAF, FAIR_MARIGOLD_LEAF | `#f2c14e`, `#8aa64a`, `#6f8a3a` | 6.00, 3.60 and 2.53 on the ground (big, outlined: 2:1) |
| FAIR_MARIGOLD, FAIR_STRAW | `#f08a3c`, `#e6cf8f` | 4.03 and 6.56 (small accents: 3:1) |
| FAIR_SUNFLOWER_SEED | `#6b4a26` | 4.75 on the petals |

The creature colors are cool (blue to violet), the tower colors warm, as the test checks.

**The ground, judged.** Fairmeadow's deep gold green (`#45440e`, light patches `#716e31`) stays as part one set it. Every ground pair reaches 3:1 for a deuteranope too: the road on the ground 6.35 and on a light patch 3.33, an empty spot 5.95, a flyer's line 9.14, cottage walls 7.87, ink outlines on a light patch 3.18 (the lowest), and text 8.52. The warm sunflowers and marigolds did not pull the eye from the towers on the sketch sheet, so risk 6 of section 15 needs no change.

**Fairmeadow's scenery.** Clumps of three sunflowers on stems of different heights, each with a leaf, their heads tilted ovals of pointed petals round a dark seed disc, so no head reads as a round eye. Low marigold cushions with ruffled orange heads along the top. Straw flecks lying every way, now and then a fallen petal. The fair itself stays off the map: the test holds that the scenery never uses pennant red, lantern light, cottage walls, timber, roofs, honey or brass, and never draws a filled triangle, so nothing reads as a tier pennant, a tent, a lantern or a tower. Sunflowers and marigolds keep off cells beside a road; straw may lie there.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region12.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Wishing Well and Lullaby Bell 0.76 (the Golden Well against the Hush Bell), Wishing Well and Firework Tower 0.75, Cuckoo Clock and Lighthouse 0.75, Cuckoo Clock and Longbow Loft 0.74, Cuckoo Clock and Firefly Jar 0.73. Tier 1 against tier 1: Wishing Well and Firework Tower 0.70, Wishing Well and Lullaby Bell 0.66. Each tower's own looks differ at 0.78 at most (the Cuckoo Clock) and 0.71 (the Wishing Well). Creatures: the Popthorn's closest is the Leafcloak at 0.72, the Drumkin's the Bubbler at 0.69, the Pickpocket's the Blinker at 0.56, Boomtum's Rumblefoot at 0.74. The new marks against every creature mark by shape alone, each in a mask of its own box: 0.75 at most (held against drummed).

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and every creature frame in its box. A Drumkin, a Pickpocket or a Popthorn wearing every creature mark at once stays in the mark box of draw_mark(). Measured with a display (tests/render/tower_extent.gd), the new towers reach 1.144 of a cell at most and the worst of all towers is 1.159 (limit 1.17); the widest is 0.539 (limit 0.55). Tiers 4 to 6 add only the pennants, which hang below the steps, so they reach no higher than tier 3.

**Fills.** A new test checks that every filled shape of the new looks, creatures, marks and scenery triangulates. My first Popthorn leaf arm crossed itself: InkPen recorded it, but a real canvas drew nothing and logged an error.

**Unchanged by a pixel:** test_tiers.gd's hashes of regions 1 to 8, test_region10.gd's of region 9, test_region11.gd's of region 10 and the damage marks, and a new hash in test_region12.gd of region 11's towers at tiers 1 to 6, its creatures and boss in 4 frames, its three marks in 4 frames and Heatherfold's ground. That hash was taken after the Ironbeak trim above, the only change to an older look.

**For the render engineer** (V12), as section 13 lists: coins sparkling up from a `defeated` with `extra` above 0 (BRASS and COIN, round, never four point sparkles, which are the creatures'); the burst when a Popthorn or Boomtum is popped (`burst`: a small ring of CREATURE_POP_SPINE spines flying out toward the towers it hits, never red); and the two marks from `MARKS` in their slots: `held` while `hold_ticks` is above 0 or while hovering, `drummed` with `drum_pct` above 0 (15.25). MapAtlas.add_status_marks() already bakes every mark in `MARKS`, so both join the sheet with no change. The Drumkin's and Boomtum's own frames bring one stick down on frames 1 and 3, and the Pickpocket's hand twitches.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e12\`: e12_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat, with gray and deuteranope copies), e12_creatures.png (4 frames, flat, at 96 and 48 px a cell, each new mark alone and every creature mark at once on a Drumkin, a Pickpocket and a Scamp), e12_map.png (Fairmeadow beside Heatherfold and Saltwind Heights on the same map, with towers, creatures, marks and a gate, plus gray and deuteranope copies) and e12_true_size.png (154 px and 48 px a cell).

## 20. Region 13 as built (E13.0)

Steps 1 to 5 of section 13, and the two theme pieces the region's features need.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists so the older ones keep their places:

- `TOWERS`: `gatehouse` (specs `stone_gatehouse`, `barbican`), `dovecote` (specs `royal_dovecote`, `dove_flock`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `stiltwalker`, size 0.7. `BOSSES`: `highstep`, size 1.16. Neither flies.
- No new mark. Tenfords has its own scenery and is off `Palette.PLAIN_GROUNDS`.
- MapArt: the stepping stone tile `S`, `draw_sturdy(canvas, center, cell, across)` with `sturdy_into(pen, center, cell, across)`, and `draw_climb(canvas, center, cell, dir)` with `climb_into(pen, center, cell, dir)`.

**Changes from the plan above**, all mine:

- **Barbican.** The two round turrets hang on corbels at the tower's upper corners under their cone caps, instead of standing full height either side. Full height turrets made a wide block that met the Firework Tower's Skyrocket at 0.84. Now the foot stays narrow (under 40 units) and the top grows wide.
- **Stone Gatehouse.** The arched passage is wide (14 units each side, 34 high), so it still shows through the squat walls. A narrower one met the Bakery and the Skyrocket at 0.78; now 0.74.
- **Highstep.** The raised knee stays inside the creature box in every frame (risk noted in 8.4). The raised leg comes forward at the body's middle, knee first, with its foot below the knee, so the high step still reads.
- **Dovecote.** No new color: PLASTER drum, ROOF_CLAY roof, TIMBER pole, BRASS crown, PLASTER doves with a clay beak.
- **Climb icon.** Drawn by a theme function, `MapArt.draw_climb()`, so the render calls it as it calls the overlays (see the requests below). The contract had the render draw it itself.
- **Iris leaf** is `#7aa06a`, not `#6f9a5a`: 3.38 on the ground for a deuteranope, up from 3.09.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| CREATURE_STILT, CREATURE_STILT_POLE | `#9b8fd6`, `#7f7bb0` | 5.77 and 4.23 on INK_LINE |
| BOSS_HIGH | `#9686cf` | 5.24 on INK_LINE |
| STREAM | `#2b4a5a` | 5.94 on Tenfords' road; every ground's road is in the contrast test (5.49 the lowest measured) |
| STEP_STONE, STEP_STONE_SIDE | `#b9b2a3`, `#7a7266` | stone on the stream 4.47, ink on the stone 7.96 |
| RIPPLE | `#a3cad6` | 5.37 on the stream; ROUTE on the stream 8.55 |
| TENFORDS_POLLARD | `#b08a64` | 3.19 on the ground (big, outlined: 2:1) |
| TENFORDS_SWITCH, TENFORDS_SWITCH_DARK | `#a9bd6a`, `#8fae5f` | 4.87 and 4.02 |
| TENFORDS_IRIS, TENFORDS_IRIS_LEAF | `#f2cf4e`, `#7aa06a` | 6.61 and 3.38 |
| TENFORDS_TUFT | `#c2d08a` | 6.07 (small accents: 3:1) |

Walkers on the stream: the Gnawler 3.17, the Stiltwalker 3.27. The creature colors stay cool, the tower colors warm.

**Stepping stones `S`.** On a stepping stone tile the road's sand inside its edges is stream water, following the road's line straight or round a bend. Three flat round stones sit along the line, each with a darker side below and a pale highlight, with ripple arcs round them. The ink bank lines run along the road's edge where the next tile is not stones, so a run of `S` reads as one ford. The stones draw on every ground (the stream is checked against every road), and the route lines draw over them unchanged. Until S20, MapArt treats `S` as road itself (`_STONES`), so nothing changes when the grid characters gain it.

**Sturdy gate.** Square STONE pillars with a wider STONE_DARK capstone and two IRON straps stand round the foot of both gate posts: at 33 units either side across the road, and at 13 side on (far pillar first, near pillar over it). The pillars are wider than the posts, so a sturdy gate reads in flat. A fixed gate's padlock still shows (more than 60% of it side on). `draw_sturdy()` draws over a gate and never changes the gate itself: every gate look hashes the same as before.

**Climb icon.** A FLOUR arch in an ink casing hopping over the gate, with an arrowhead where it lands. `dir` is the way the route runs: east or west hops from one side of a side on gate to the other; south or north hops from the near side of a gate across the road to the far side, landing low for south and high for north. The arch always rises more than 38 units above the cell center, over the gate's top. Against the breakers' crack, drawn as map_routes.gd draws it, the overlap is 0.10 (side on) and 0.35 (across).

**Tenfords' scenery.** Pollarded willows: a short knobbed trunk with a broom of eight or more thin upright switches, one or two to a cell. Small round pools with a leafy bank, ripples and a few reeds. Flag iris clumps of sword leaves with two or three yellow flowers. Iris tips and leaf tufts as fillers. Nothing is a round crown: every outlined piece over 12 units is at least twice as tall as wide or twice as wide as tall, which keeps it apart from Blossomvale's round trees. Pool water never touches a road (risk 4 of section 15). Big pieces and pools keep off cells beside a road.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region13.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Dovecote and Lullaby Bell 0.76 (the Royal Dovecote against the Hush Bell), Dovecote and Bramble Cottage 0.76, Gatehouse and Bramble Cottage 0.75, Gatehouse and Dovecote 0.75 (the Barbican against the Dove Flock), Gatehouse and Bakery 0.74. Tier 1 against tier 1: Gatehouse and Lighthouse 0.63, Dovecote and Lullaby Bell 0.62. Firefly Jar and the real Gatehouse: 0.64 at most (risk 1 of section 15, under 0.73). Each tower's own looks differ at 0.72 at most (the Dovecote) and 0.65 (the Gatehouse). Creatures: the Stiltwalker's closest is the Popthorn at 0.67, Highstep's Rumblefoot at 0.59. A sturdy gate against the plain one, by shape: 0.96, so the pillars change the outline.

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and every creature frame in its box. Measured with a display (tests/render/tower_extent.gd), the new towers reach 1.128 of a cell at most (the Royal Dovecote's crown) and the worst of all towers stays 1.159 (limit 1.17); the widest new look is 0.496 (the Dove Flock), the widest of all still 0.539 (limit 0.55).

**Fills.** Every filled shape of the new looks, creatures, stones, sturdy pillars, climb icons and scenery triangulates.

**Unchanged by a pixel:** the older hashes in test_tiers.gd and test_region10 to 12, and two new hashes in test_region13.gd: region 12's towers at tiers 1 to 6, its creatures and boss in 4 frames, its two marks and Fairmeadow's ground; and every gate look, across and side on.

**For the render engineer** (V13): `draw_sturdy()` over CLOSED and FIXED gates with a sturdy share above 100 (EXPANSION2 6.9); `draw_climb()` where a climber's route crosses a gate, with `dir` the way the route runs there, and the crack instead when a breaker also reaches it; dove streaks for the Dovecote's shots (PLASTER, soft, never four point sparkles); no range ring for a whole map tower. The Stiltwalker's frames stride its stilts and Highstep lifts one knee on frames 1 and 3.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e13\`: e13_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat, with gray and deuteranope copies), e13_creatures.png (4 frames, flat, at 96 and 48 px a cell; every gate look plain and sturdy, across and side on, in color and flat; the climb icon for 4 directions beside the crack), e13_map.png (Tenfords beside Fairmeadow and Heatherfold on the same map with stones, a sturdy gate, the climb icon, towers and creatures, plus gray and deuteranope copies) and e13_true_size.png (154 px and 48 px a cell).

## 21. Region 14 as built (E14.0)

Steps 1 to 3 and 5 of section 13. Region 14 has no map feature and no new mark: a creature hovering at a Whirling Vane wears `held` (section 9). The bent flight lines and the hover ring are the render's (10.5).

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists after region 13's so the older ones keep their places:

- `TOWERS`: `weather_vane` (specs `tall_vane`, `whirling_vane`), `kite_post` (specs `box_kite`, `kite_train`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `dropper`, size 0.6, and `dartling`, size 0.5. `BOSSES`: `squallwing`, size 1.2.
- `FLYERS` gains `dropper`, `dartling` and `squallwing` at the end, the first new flyers since the first expansion (contract 15.25).
- Breezy Downs has its own scenery and is off `Palette.PLAIN_GROUNDS`.

**The Weather Vane.** A stone plinth, a narrow wooden cupola with louvres and a lit window under a round slate cap, an iron mast through a cross of compass arms with brass balls, and at the top a long brass arrow pointing right, its tail a fletched swallowtail. No rooster, no crescent. In flat it is a thin mast with a long arrow over a short base, nothing like the Rooster Coop's wide plank box with a bird on its ridge (region 16). The Tall Vane sets a longer arrow (97 units) higher, over a second, wider cross of arms.

**The Kite Post.** A plaster hut with a clay roof and a lit window, a timber winch post with a reel and a crank, and from the reel a string to a honey and clay diamond kite at the upper right with a bow tie tail. The Box Kite flies a square box kite, honey band over clay band, open between them, on two sticks. The Kite Train flies three small diamonds on one string. The hut and the winch never change. No kite is red and none hangs below the steps, so nothing reads as a tier pennant.

**Changes from the plan above**, all mine:

- **Whirling Vane.** The pinwheel spins at the front of the arrow's shaft, where the head was, with the swallowtail still behind: a whirligig vane. On top of the mast it sat inside the Storm Lamp's outline and met it at 0.85; now 0.74 at most against any Lighthouse.
- **Tall Vane.** Its tail is a little slimmer (17 units tall, not 22) and its second cross of arms wider (54 units). With the full tail it met the Sweeping Lamp's reflectors at 0.78; now 0.74.
- **The cupola** is WOOD with TIMBER louvres, not TIMBER: ink on TIMBER is 1.36, too low for an outlined body. WOOD is 3.29.
- **Bow ties** on the kite's tail have no ink outline. Outlined at this size they filled with ink and their knots read as two eyes.
- **Dartling.** The forked tail sticks out well behind the wingtips and the head well ahead of the wings. My first swift swept its wings so far back that its flat outline was a crescent moon, which the napping mark owns.
- **The stones** the Dropper carries and Squallwing's sack spills are BOSS_CRAG_ROCK, Cragback's rock and the Lobber's pebble, so every thrown or dropped stone looks the same.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision). The towers bring no new token.

| Token | Value | Check |
|---|---|---|
| CREATURE_DROP | `#7aa6cf` | 6.27 on INK_LINE |
| CREATURE_DART | `#69b8c8` | 7.04 on INK_LINE |
| BOSS_SQUALL, BOSS_SQUALL_WING, BOSS_SQUALL_SACK | `#7f94c8`, `#b9c7ea`, `#98a2c6` | 5.40, 9.76 and 6.54 on INK_LINE |
| DOWNS_HAWTHORN, DOWNS_THORN_TRUNK, DOWNS_COWSLIP_LEAF | `#8fa06e`, `#a08c76`, `#8fa65c` | 3.54, 3.10 and 3.70 on the ground (big, outlined: 2:1) |
| DOWNS_MAY, DOWNS_COWSLIP, DOWNS_GRASS | `#f6efe2`, `#f2c14e`, `#aab58a` | 8.75, 5.97 and 4.62 (small accents: 3:1) |
| DOWNS_HAWTHORN_SHADE | `#74865a` | the crown's lee side, a detail inside its outline |

The creature colors are cool (blue to teal), the tower colors warm, as the test checks. On the downs the flyers stand out too: the Dropper 3.76, the Dartling 4.22, Squallwing 3.24 against the ground.

**The ground, judged.** Breezy Downs' grey-green turf (`#3d4533`, light patches `#666f5a`) and its pale chalk road (`#efdfc4`, paler than the cart track of the other regions) stay as part one set them. Every ground pair reaches 3:1 for a deuteranope too: the road on the ground 7.64 and on a light patch 4.02, its border 3.24, an empty spot 5.92, a flyer's line 9.09, cottage walls 7.83, ink outlines on a light patch 3.17 (the lowest), and text 8.48.

**Flyers.** All three hover above their shadow with a clear gap in every frame (4 units at least, for a box of 100), as the Flitter and the moths do, so flying shows by shape. The Dropper is a round flyer with stubby wings that flap and a stone in a net bag on a short cord that swings. The Dartling is a swift seen from above: crescent wings swept back, a forked tail, the wings flicking. Squallwing has wide cloud wings with scalloped lower edges, a fan tail, a puff of cloud on its head and a stone sack below; its wings beat slowly and its sack swings. No lightning, no hooked beak. Its wingtips stay at least 1 unit inside the box in every frame (the risk of section 8.4).

**Breezy Downs' scenery.** The wind blows from the left, as on Saltwind Heights. Hawthorns lean their trunks hard downwind (about 38 degrees) and stream a long, flat, lobed crown off to the right of the trunk's top, clipped short upwind, with May blossom dots along it. The test holds that the crown is at least twice as wide as tall and centered well right of the trunk, so it never sits level like a toadstool. Low cowslip clusters: a rosette of leaves and nodding heads of yellow bells. Turf tufts combed to the right, with a low streak behind each, as fillers. No chalk patch, no sheep and no blue flower: the test holds that no fill is blue, every pale fill is a dot under 5 units, and the scenery never uses lantern light, walls, timber, roofs, honey, brass or pennant red. Hawthorns and cowslips keep off cells beside a road; tufts may stand there.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region14.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Weather Vane and Cuckoo Clock 0.74 (the Tall Vane against the Grandfather Clock), Weather Vane and Lighthouse 0.74 (the Tall Vane against the Sweeping Lamp), Weather Vane and Longbow Loft 0.71, Kite Post and Bakery 0.64. Tier 1 against tier 1: Weather Vane and Longbow Loft 0.65, Weather Vane and Lighthouse 0.60, Kite Post and Pumpkin Catapult 0.45. Against the Gatehouse, the other tall narrow tower with a swallowtail, the vane is 0.60 at most. Each tower's own looks differ at 0.73 at most (the Weather Vane) and 0.80 (the Kite Post). Creatures, every frame against the whole cast at its own size: the Dropper's closest is the Popthorn at 0.54, the Dartling's the Dropper at 0.42, Squallwing's Old Hayrick at 0.58 (the Moon Moth, the other flying boss, is further).

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and nothing but the pennants goes below the ground line; every creature frame stays in its box. Measured with a display (tests/render/tower_extent.gd), the new towers reach 1.148 of a cell at most (the Tall Vane) and the worst of all towers stays 1.159 (limit 1.17); the widest new look is 0.512 (the Tall Vane's arrow), the widest of all still 0.539 (limit 0.55).

**Fills.** Every filled shape of the new looks, the three flyers in 4 frames and the scenery triangulates.

**Unchanged by a pixel:** the older hashes in test_tiers.gd and test_region10 to 13, and a new hash in test_region14.gd of regions 9 to 12: their towers at tiers 1 to 6, their creatures and bosses in 4 frames, their five marks, and their four grounds with features and hilltops. Region 13 is left out of it because it was built beside this step; test_region13.gd keeps region 12.

**For the render engineer** (V14), as section 13 lists: the vane-bent flight lines and the Whirling Vane's small dotted hover ring (10.5), and `held` on a hovering flyer; the kite's sweep, a quick ribbon along the line in HONEY and ROOF_CLAY, never red; the Dropper's and Squallwing's drop, a BOSS_CRAG_ROCK stone falling from the creature onto the tower it hits, with a small dust puff. The flyers come from `Silhouettes.is_flyer()`, which now holds all three, so MapAtlas and the render draw them as flyers with no other change. The Dropper's own frames swing its stone and Squallwing's its sack, so a drop can start from the stone.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e14\`: e14_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat), e14_creatures.png (the three flyers in 4 frames, flat, and at 48 px a cell with `held` for a hover, beside the older flyers in flat), e14_map.png (Breezy Downs beside Tenfords and Fairmeadow on the same map, with the new towers, the Lighthouse, the Grandfather Clock and the Gatehouse, walkers, the three flyers on a bent flight line, and a hovering Dropper) and e14_true_size.png (154 px and 48 px a cell), each with gray and deuteranope copies.

## 22. Region 15 as built (E15.0)

Steps 1 to 5 of section 13. Region 15 has no map feature of its own: its maps pair two earlier kinds, which MapArt already draws on every ground, so MapArt and `ROAD_CHARS` do not change. Its one status mark is in Silhouettes.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists after region 14's so the older ones keep their places:

- `TOWERS`: `library` (specs `archive`, `rooftop_library`), `fox_den` (specs `silver_fox`, `leaping_fox`). Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `goldnose`, size 0.64, and `slippet`, size 0.6. `BOSSES`: `grabblepaws`, size 1.2. None flies.
- `MARKS`: `hushed`, at the end after `drummed` (index 14). It goes over a creature, not a tower.
- Blossomvale has its own scenery and is off `Palette.PLAIN_GROUNDS`.

**The Library.** A stone hall on a dark stone cornice, with two tall arched lit windows and a door under a small open book sign. Its roof is a giant open book: a book red cover under two cream pages whose top edge dips at the spine and rises 24 units to the outer corners, so the roof reads as a shallow V, unlike any peak or dome. The Archive sets a smaller open book on a wide wooden shelf between two uneven stacks of colored books, five on the left and four on the right, each book with a band at both ends of its spine. The Rooftop Library puts a small reading pavilion on the spine: two posts, a lantern between them and a round clay cap with a brass finial. The hall never changes.

**The Fox Den.** A low, wide moss mound (96 by 30 units) with an arched clay door and a lantern hung beside it, and an orange fox with a cream chest sitting on top, its bushy tail draped down the mound behind it, a cream tip on it. No clothes. The Silver Fox is a bigger silver fox with its tail raised high behind it in a curve. The Leaping Fox leaps up and to the right off a rock on the mound, its body tilted about 34 degrees, forelegs ahead, tail streaming back. The mound and door never change.

**The marks.** `hushed`, at the right shoulder, the place kept for it since E11.0: a small pale speech bubble with rounded corners and a tail toward the creature, crossed by an ink slash that runs past its sides. No letters, nothing red. It touches no other creature mark and not the drowsy "z z".

**Changes from the plan above**, all mine:

- **The Fox Den's door** is a tall arched door, planked, set off center with the lantern beside it, not a round door with a knob in its middle. A round door in a grassy mound is a famous fantasy home's look; an arched burrow door keeps the den a den.
- **Fox tails.** My first tails were thin bands with a round tip and read as cats' tails. Now each is bushy, full in the middle and pointed, with a cream tip.
- **Rooftop Library.** The pavilion is small (a cap 26 units across), and the pages rise 24 units, not 18. With a wider cap and lower corners it met the Gingerbread Manor at 0.77; now 0.75.
- **The Goldnose's snout** runs mostly forward and turns up at its BONE tip. My first snout rose steeply from the head and read as an elephant's trunk in flat. Its small round ear sits behind the eyes; beside them it read as goggles.
- **Grabblepaws** is a pear of a body, wider low down, on small feet. A plain round ball on wide feet was too close to a famous round game hero. Its hands are soft palms with three round fingers each, no claws, nothing BONE, so it never reads as Burrowbelly's spade paws.
- **Primroses** are a low leafy cushion with a loose cluster of four to six pale flowers of different sizes. My first rosette of narrow outlined leaves was mostly ink at map size, and two flowers side by side on it read as a pair of eyes.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| BOOK | `#b0607a` | 3.83 on INK_LINE |
| FOX, FOX_SILVER | `#d97a3a`, `#cfc6bd` | 5.43 and 9.96 on INK_LINE |
| ROOF_MOSS (the mound, an existing token) | `#71844a` | 4.05 on INK_LINE |
| CREATURE_SNOUT (the Goldnose) | `#8c84c4` | 4.91 on INK_LINE; its tip is BONE |
| CREATURE_SLIP, BOSS_GRAB | `#5fb0c4`, `#5f9fbf` | 6.42 and 5.46 on INK_LINE |
| CREATURE_GLOSS (the slippery streaks) | `#e6fbff` | 2.31 on the Slippet and 2.72 on Grabblepaws, a detail on the body (2:1) |
| FLOUR (the hushed bubble) | | 14.54 on INK_LINE |
| BLOSSOM_TREE, BLOSSOM_TRUNK, BLOSSOM_LEAF | `#eaa6bb`, `#a07a66`, `#8fa65c` | 4.75, 2.43 and 3.42 on the ground (big, outlined: 2:1) |
| BLOSSOM_TREE_LIGHT, BLOSSOM_PRIMROSE, BLOSSOM_GRASS | `#f6cdd8`, `#f4e6a0`, `#aab58a` | 6.52, 7.42 and 4.28 (small accents: 3:1) |
| BLOSSOM_TREE_SHADE | `#cf8aa1` | the crown's lower edge, a detail inside its outline |

The creature colors are cool (lilac to teal), the tower colors warm, as the test checks.

**The ground, judged.** Blossomvale's dusky mauve (`#4d444c`, light patches `#736972`) stays as part one set it. Every ground pair reaches 3:1 for a deuteranope too: the road on the ground 5.90 and on a light patch 3.32, its border 3.48, an empty spot 5.52, a flyer's line 8.49, cottage walls 7.31, ink outlines on a light patch 3.19 (the lowest), and text 7.91.

**Blossomvale's scenery.** One round blossom tree, or two smaller ones, on a short upright trunk that forks into the crown: a scalloped pink crown about as wide as tall with a darker lower edge, light blossom dots, and a few petals falling beside the trunk. Low primrose cushions with a drift of fallen petals. Grass tufts and fallen petals as fillers. The test holds the shape apart from Heatherfold, Tenfords and Breezy Downs (11.2, 11.3): every tree's trunk stands upright (under 5 degrees), its crown is between 0.85 and 1.25 times as wide as tall, centered over the trunk and taller than the trunk. No pale fill is more than 6 units across, so no drift reads as a spot, and no dot has a dark center. The scenery never uses lantern light, walls, timber, roofs, honey, brass, pennant red, or the book and fox colors, and no fill is blue. Trees and primroses keep off cells beside a road; grass and fallen petals may lie there.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region15.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Library and Gingerbread House 0.75 (the Rooftop Library against the Gingerbread Manor), Library and Scarecrow 0.74, Library and Dovecote 0.74, Fox Den and Bakery 0.73 (both at tier 2), Library and Lullaby Bell 0.73. Tier 1 against tier 1: Fox Den and Bakery 0.70, Library and Wishing Well 0.61. Risk 2 of section 15: the Archive against the Barbican is 0.62. Each tower's own looks differ at 0.80 at most (the Library) and 0.79 (the Fox Den). Against stand-ins for region 16's towers, drawn in the test from the rows of 7.2 (a plank coop on legs with a ramp, a clay roof and a bird on the ridge; a young oak with a lobed crown and a plank house to the right), the Library is 0.49 at most and the Fox Den 0.59; the test holds both under 0.75, so E16.0 starts with room. Creatures, every frame against the whole cast at its own size: the Goldnose's closest is the Gnawler at 0.54, the Slippet's the Gnawler at 0.57, Grabblepaws' Old Hayrick at 0.64. The hushed mark against every creature mark by shape alone: 0.68 at most.

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and nothing but the pennants goes below the ground line; every creature frame stays in its box, and a Goldnose, a Slippet or Grabblepaws wearing every creature mark at once stays in the mark box. Measured with a display (tests/render/tower_extent.gd), the new towers reach 1.136 of a cell at most (the Leaping Fox) and the worst of all towers stays 1.159 (limit 1.17); the widest new look is 0.512 (the Archive's shelf), the widest of all still 0.539 (limit 0.55).

**Fills.** Every filled shape of the new looks, the three creatures in 4 frames, the hushed mark and the scenery triangulates.

**Unchanged by a pixel:** the older hashes in test_tiers.gd and test_region10 to 14, and a new hash in test_region15.gd of regions 9 to 14: their towers at tiers 1 to 6, their creatures and bosses in 4 frames, their five marks, and their six grounds with features, hilltops and stepping stones.

**For the render engineer** (V15), as section 13 lists: the `hushed` mark from `MARKS` in its slot while `hush_ticks` is above 0 (MapAtlas.add_status_marks() already bakes every mark in `MARKS`, so it joins the sheet with no change; it is bit 14 of a creature's marks); the Library's ring; the fox's pounce, a quick streak from the den to its target in FOX, or FOX_SILVER for the Silver Fox, never red. The Goldnose's own frames lift and dip its snout and Grabblepaws' reach its arms out and back, so a bite can start from the BONE tip and a grab from the near hand.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e15\`: e15_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat), e15_creatures.png (the three in 4 frames, flat, at 96 and 48 px a cell, the hushed mark alone and every creature mark at once on a Goldnose, a Slippet, a Scamp and Grabblepaws), e15_map.png (Blossomvale beside Tenfords and Breezy Downs on the same map, with the new towers, creatures, a hushed Goldnose and a gate), e15_scenery.png (the three regions' scenery side by side, at 120 px a cell) and e15_true_size.png (154 px and 48 px a cell), each with gray and deuteranope copies.

## 23. Region 16 as built (E16.0)

Steps 1 to 5 of section 13. Region 16 has no map feature of its own, so MapArt and `ROAD_CHARS` do not change. Its one status mark and the Treehouse's growth acorns are in Silhouettes.

**Ids**, under docs/design/EXPANSION2.md, appended to Silhouettes' lists after region 15's so the older ones keep their places:

- `TOWERS`: `rooster_coop` (specs `loud_rooster`, `dawn_chorus`), `treehouse` (specs `mighty_oak`, `acorn_storm`), the last of the 26. Every look of 15.13: tiers 1 and 2, both paths at tiers 3 to 6.
- `CREATURES`: `fluffle`, size 0.62. `BOSSES`: `old_midnight`, size 1.24. Both walk.
- `MARKS`: `night`, at the end after `hushed` (index 15). It is drawn in place of the creature, as `dug` is, so it has no slot around a creature and is not in `TOWER_MARKS`.
- `Silhouettes.draw_growth(canvas, center, size, steps)` and `growth_into()` (contract 15.25).
- Dawnreach has its own scenery and is off `Palette.PLAIN_GROUNDS`, which is now empty: every region draws its own scenery.

**The Rooster Coop.** A wide plank coop (60 by 25 units) on two short legs, a small lit window, an arched door and a ramp down to the right, under a clay roof. A cream rooster stands on the ridge: one round body and neck in a single outline, a brass plume tail, a comb of three round bumps and a wattle in HEART, a honey beak. The Loud Rooster is bigger (1.3 times) and crows: its comb is 1.6 times taller and its beak open. The Dawn Chorus stands three roosters on the ridge, the middle one a little bigger. The coop never changes. Nothing in it is an arrow, a mast or a cupola, so it stays apart from the Weather Vane (0.50 at most by shape), and the vane draws no comb and no cream bird, as the test checks.

**The Treehouse.** A young oak on a BARK trunk with a root flare and a brace, its crown a lobed OAK shape (seven or nine uneven lobes, a lighter top, a few leaf curls), and a plank house with a clay gable on a platform to the right, poking out of the crown, with a rope ladder down to the ground. The Mighty Oak has a stouter trunk and a broader, taller crown with nine lobes. The Acorn Storm hangs three baskets of acorns low in the crown on the left. The house never changes. Each look moves its crown so that, with the tier steps, it always covers the place where the growth acorns go.

**Growth acorns.** `draw_growth` draws one acorn per step, at most 3, none at 0 or less, over `draw_tower()` with the same center and size. They sit as a small bunch in the left of the crown (tower units, ground at 0: (-36, -74), (-28, -77), (-31, -67)), inside the crown at every look, tiers 1 to 6 on both paths, clear of the house, the baskets and the damage crack, inside the tower box. Each acorn is an ACORN nut under an ACORN_CAP cap with a stem, with a thinner outline so a nut this small keeps its color. They read by count, never by color.

**The Fluffle.** A small round lilac body on two feet, with a short neck up to a big round pale dandelion clock (50 units across) with a soft scalloped edge and fine radiating seed lines. Its eyes are on the body, never in the clock. The clock floats up and down over 4 frames and two loose seeds drift beside it.

**Old Midnight.** A big shaggy four legged night beast: a wide fuzzy night blue body with plain round cream dots in its coat (round fills, never four point sparkles), four short thick legs, a soft head held low in front with a round muzzle, twig antlers with side shoots in BOSS_MIDNIGHT_TWIG, sleepy pale eyes under heavy lids, and a tail arching up over its back to a soft round tuft in the Fluffle's own pale. No teeth, no claws. The tuft sways and the legs lift in turn.

**The mark.** `night`, in place of Old Midnight while it is cloaked: a scalloped NIGHT_CLOUD cloud about as wide as the boss, its foot on the feet line, a pale MOON rim inside its ink outline, two pale eyes and five small MOON dots. Its bumps swell a little over 4 frames. Against every other creature mark, drawn over the same box: 0.24 at most.

**Changes from the plan above**, all mine:

- **The rooster's tail is BRASS, not ink.** An ink tail vanished into the outline and into the dark grounds; the brass plume reads at 48 dp. Brass on the coop is only the tails on the ridge, never an arrow.
- **The comb** is three round bumps, not points. Pointed, it read as a crown or a flame at map size.
- **The Fluffle's eyes are on its body**, not in the clock: eyes in a pale disc read as a face on a sun or a clock. Its clock has a soft scalloped edge; a zigzag edge read as a starburst or a sparkle.
- **Old Midnight** is low and shaggy with short legs and its head low in front. My first one, tall on column legs with its head up, read as a deer or a llama and looked stiff.
- **Acorns are at most 3**, as the contract says, in a fixed bunch. Growth can reach 50% (5 steps of 10%); see the suggestion in my report.
- **Stooks are tied sheaves**, an hourglass with a band at the waist and a bushy head of gold tipped ears, not tents. A tent shape read as a tower roof or a pennant.
- **Poppies have no dark centers.** A dark center in a red cup read as an eye.
- **Dawnreach's dawn gold** is in the stooks and the grass tips (section 11.5), not the ground.
- **No `ROAD_CHARS` change.** Region 16 has no map feature.

**Colors** (palette.gd; contrast is the lower of normal and deuteranope vision):

| Token | Value | Check |
|---|---|---|
| OAK, OAK_LIGHT | `#6f8a3f`, `#8fa653` | 4.25 and 6.15 on INK_LINE |
| ACORN, ACORN_CAP | `#d9a65e`, `#8f6a3e` | 7.64 and 3.43 on INK_LINE; the acorn 1.78 on the crown, an outlined fill |
| Rooster: PLASTER, HEART, BRASS (existing tokens) | | 13.11, 5.39 and 7.38 on INK_LINE |
| CREATURE_FLUFF, CREATURE_FLUFF_HEAD | `#8ea0d8`, `#e4eaff` | 6.35 and 13.89 on INK_LINE; the clock 2.14 on the body |
| BOSS_MIDNIGHT, BOSS_MIDNIGHT_TWIG | `#5a68ab`, `#aaa6d4` | 3.09 and 7.22 on INK_LINE |
| NIGHT_CLOUD (the night mark) | `#2c2f5a` | 7.98 on Dawnreach's road, 7.37 on the darkest road of any ground; its MOON rim 11.24 and eyes 12.33 on it |
| DAWN_STOOK, DAWN_POPPY_LEAF | `#d8b264`, `#7f9a55` | 5.02 and 3.19 on the ground (big, outlined: 2:1) |
| DAWN_POPPY, DAWN_GRASS, DAWN_GRASS_TIP, DAWN_STOOK_SHADE | `#f0705a`, `#8aa77f`, `#f2c14e`, `#b8914c` | 3.44, 3.80, 6.00 and 3.45 (small accents: 3:1) |
| DAWN_STOOK_BAND | `#7d6040` | 2.89 on the stook, a detail inside its outline |

The creature colors and the night cloud are cool (lilac to night blue), the tower and scenery colors warm, as the test checks. The stook band is not ACORN_CAP's brown, so no scenery uses a tower color.

**The ground, judged.** Dawnreach's deep blue night fields (`#2a4556`, light patches `#516f84`) stay as part one set them. Every ground pair reaches 3:1 for a deuteranope too: the road on the ground 6.36 and on a light patch 3.35, its border 3.48, an empty spot 5.95, a flyer's line 9.15, cottage walls 7.88, a bridge deck on the road 3.12, ink outlines on a light patch 3.06 (the lowest), and text 8.53.

**Dawnreach's scenery.** Gold hay stooks in pairs, leaning a little toward each other, each an upright sheaf at least 1.7 times as tall as wide, tied at the waist with a dark band, its head a bush of ears with gold tips. Low poppy patches, a feathery leaf clump at least twice as wide as tall with three to five red cups on thin stems and a nodding bud. Gold tipped grass tufts and, away from roads, now and then a fallen petal, as fillers. No tree at all, no round crown and no fill over 14 units both ways but the stooks, so nothing reads as the Treehouse (11.2). No pale fill over 6 units, no blue, no filled triangle. The scenery never uses lantern light, walls, timber, roofs, honey, brass, thatch, pennant red, Russet Orchards' hay, or the oak and acorn colors. Stooks and poppies keep off cells beside a road; grass may stand there.

**Overlap**, 40 by 40 masks as in 7.3. tests/theme/test_region16.gd holds every look of each new tower against every look of every other tower under 0.80. The closest new pairs: Rooster Coop and Firework Tower 0.76, Rooster Coop and Lullaby Bell 0.75, Treehouse and Dovecote 0.74, Rooster Coop and Bramble Cottage 0.73, Rooster Coop and Gatehouse 0.73. Tier 1 against tier 1: Rooster Coop and Firework Tower 0.65, Lullaby Bell 0.60, Gingerbread House 0.60. Rooster Coop and Weather Vane: 0.50 at most. Each tower's own looks differ at 0.83 at most (the Rooster Coop) and 0.81 (the Treehouse). test_region15.gd now uses the real looks instead of its stand-ins: the Library meets them at 0.70 at most and the Fox Den at 0.68, both under its 0.75. Creatures, every frame against the whole cast at its own size: the Fluffle's closest is the Popthorn at 0.65, Old Midnight's the Cragback at 0.65. From the other side, the Stiltwalker's closest is now the Fluffle at 0.79 (test_region13.gd, under 0.80): see risks below.

**Box.** Every look at tiers 1 to 6, in color and flat, stays in the tower box, and nothing but the pennants goes below the ground line; every creature frame stays in its box and both walkers stand on their feet line. Measured with a display (tests/render/tower_extent.gd), the new towers reach 1.128 of a cell at most (the Loud Rooster) and the worst of all towers stays 1.159 (limit 1.17); the widest new look is 0.531 (the Mighty Oak), the widest of all still 0.539 (limit 0.55).

**Fills.** Every filled shape of the new looks at tiers 1 to 6, the two creatures in 4 frames, the night mark in 4 frames, the growth acorns and the scenery triangulates.

**Unchanged by a pixel:** the older hashes in test_tiers.gd and test_region10 to 15, and a new hash in test_region16.gd of regions 9 to 15: their towers at tiers 1 to 6, their creatures and bosses in 4 frames, their six marks, and their seven grounds with features, hilltops and stepping stones.

**Risks.** The Stiltwalker meets the Fluffle at 0.79 in its own test: a tall thin figure with a big top. It passes, and the two never look alike in color (a stilted walker against a pale dandelion clock), but a future change to either should watch that pair.

**For the render engineer** (V16), as section 13 lists: draw `night` from `MARKS` in place of Old Midnight while it is cloaked, as `dug` is drawn for a digger (MapAtlas.add_status_marks() bakes every mark in `MARKS` but `dug`; `night` should be baked like `dug` or drawn live, at Old Midnight's size from `enemy_size()`, never at a creature mark's slot); `draw_growth(canvas, center, cell, steps)` over each Treehouse with `steps` = growth / growth_step, after draw_tower() and before the damage marks; acorn shots in ACORN with an ACORN_CAP cap; a creature the rooster sends home hops off with a small puff and reappears at its entrance; a soft puff of pale seeds (CREATURE_FLUFF_HEAD) when a Fluffle fluffs back to full health, and when Old Midnight's Fluffles appear at its spot. Its stomp uses the tower damage effects already in place.

**For the audio engineer:** a short cozy crow for the Rooster Coop (a bigger one for the Loud Rooster, a three voice one for the Dawn Chorus), a soft acorn pop, and a feathery puff when a Fluffle fluffs back to full health or Old Midnight calls Fluffles. Never a scream.

The sketch sheets, drawn by a throwaway script from the real code, are in `%TEMP%\forkline_e16\`: e16_towers.png (both towers at tiers 1, 2, 3 on both paths, 4, 5 and 6, in color and flat, beside the Weather Vane), e16_creatures.png (the Fluffle and Old Midnight in 4 frames and flat, the night mark in 4 frames, and the new creatures beside the cast at map size), e16_map.png (Dawnreach beside Blossomvale and Breezy Downs on the same map, with the new towers, creatures, the night cloud and a gate) and e16_true.png (154 px and 64 px a cell), each with gray and deuteranope copies.
