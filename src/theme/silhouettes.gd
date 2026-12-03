# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name Silhouettes
extends RefCounted
## Draws every tower and creature in the dusk storybook look (docs/art/THEME.md).
## Ids and names are in docs/art/NAMES.md.
##
## Towers: `center` is the cell center and `size` the cell side, in canvas
## pixels. The building stands on the build spot with its ground line at
## center.y + 0.30 * size. It stays within 0.52 * size left and right of the
## center and reaches at most 0.85 * size above it, so a tall tower may cover
## the lower part of the cell above. Tiers and specs follow one rule:
## - Tier 1 is the plain building.
## - Each tier above 1 adds one stone step under the building (tier 2: one,
##   tier 3: two), so the building stands higher and its base gets wider.
## - At tier 3 the spec replaces the tower's signature piece (roof, arm, bell
##   top, bow, rockets, chimney). The building below it never changes.
## - Tiers 4 to 6 (contract 15.12, docs/art/EXPANSION2_LOOK.md) are the tier
##   3 path's look plus one pennant per tier above 3: tier 4 one, tier 5 two,
##   tier 6 three. They hang from a cord across the front of the stone steps,
##   and their tips reach below the steps onto the spot, so the count reads by
##   shape. Tiers 1 to 3 are drawn exactly as before.
##
## Creatures: `center` is the creature's position and `size` the side of its
## drawing box (enemy_size() gives the box for a map cell). Walkers stand with
## their feet at center.y + 0.36 * size, facing right; flip the node to face
## left. Flyers hover above a separate shadow, so flying never shows by color
## alone. `frame` steps the walk or flap cycle (4 frames, any int works).
##
## Every draw function takes an optional `flat` color. With it, the whole
## drawing is that one color: the silhouette.
##
## Status marks (draw_mark) are drawn over a creature or tower by the render,
## each a shape of its own, so no status shows by color alone.

## Every tower, creature and boss with a drawing, each list in campaign order:
## the first four regions' cast, then the expansion's (contract 14.1), then the
## second expansion's, region by region (contract 15.25, docs/art/EXPANSION2_LOOK.md). What the
## game shows comes from the catalog (data/stats/), not from these lists.
const TOWERS: Array[StringName] = [&"sling_post", &"pumpkin_catapult", &"lullaby_bell", &"longbow_loft", &"firework_tower", &"bakery", &"bramble_cottage", &"scarecrow", &"snow_fort", &"moth_lantern",
	&"firefly_jar", &"tinkers_shed", &"lighthouse", &"gingerbread_house", &"woodpecker_post", &"nettle_hut",
	&"wishing_well", &"cuckoo_clock", &"gatehouse", &"dovecote",
	&"weather_vane", &"kite_post",
	&"library", &"fox_den",
	&"rooster_coop", &"treehouse"]
## Spec ids per tower: index 0 and 1 are the `spec` argument at tier 3.
const SPECS: Dictionary[StringName, Array] = {
	&"sling_post": [&"quickshot", &"stone_sling"],
	&"pumpkin_catapult": [&"prize_pumpkin", &"jam_pot"],
	&"lullaby_bell": [&"hush_bell", &"night_bell"],
	&"longbow_loft": [&"giant_bow", &"triple_bow"],
	&"firework_tower": [&"star_bloom", &"skyrocket"],
	&"bakery": [&"grand_oven", &"spice_kitchen"],
	&"bramble_cottage": [&"wild_bramble", &"holly_crown"],
	&"scarecrow": [&"tall_scarecrow", &"crow_keeper"],
	&"snow_fort": [&"big_snowball", &"flurry"],
	&"moth_lantern": [&"beacon_lantern", &"lantern_garland"],
	&"firefly_jar": [&"firefly_swarm", &"far_flicker"],
	&"tinkers_shed": [&"master_tinker", &"patch_crew"],
	&"lighthouse": [&"storm_lamp", &"sweeping_lamp"],
	&"gingerbread_house": [&"gingerbread_manor", &"candy_cane_fence"],
	&"woodpecker_post": [&"ironbeak", &"twin_beaks"],
	&"nettle_hut": [&"great_nettle", &"nettle_patch"],
	&"wishing_well": [&"golden_well", &"deep_well"],
	&"cuckoo_clock": [&"grandfather_clock", &"town_clock"],
	&"gatehouse": [&"stone_gatehouse", &"barbican"],
	&"dovecote": [&"royal_dovecote", &"dove_flock"],
	&"weather_vane": [&"tall_vane", &"whirling_vane"],
	&"kite_post": [&"box_kite", &"kite_train"],
	&"library": [&"archive", &"rooftop_library"],
	&"fox_den": [&"silver_fox", &"leaping_fox"],
	&"rooster_coop": [&"loud_rooster", &"dawn_chorus"],
	&"treehouse": [&"mighty_oak", &"acorn_storm"],
}
const CREATURES: Array[StringName] = [
	&"scamp", &"pip", &"skitter", &"flitter", &"shellback", &"bubbler", &"puffball", &"puff", &"mender", &"gatecrasher", &"dusk_moth",
	&"mossbud", &"mistwisp", &"gleamer", &"sleepyhead", &"snowroller", &"yawner", &"blinker", &"hootling",
	&"gnawler", &"lobber", &"leafcloak", &"potlid", &"wobbler",
	&"popthorn", &"drumkin", &"pickpocket",
	&"stiltwalker",
	&"dropper", &"dartling",
	&"goldnose", &"slippet",
	&"fluffle",
]
const BOSSES: Array[StringName] = [&"grumblesack", &"ironshell", &"moon_moth", &"old_tusk", &"burrowbelly", &"old_hayrick", &"snowsnore", &"glimmertoad",
	&"rumblefoot", &"cragback", &"kettlehump", &"boomtum", &"highstep",
	&"squallwing",
	&"grabblepaws",
	&"old_midnight"]
const FLYERS: Array[StringName] = [&"flitter", &"dusk_moth", &"moon_moth",
	&"dropper", &"dartling", &"squallwing"]
## Drawing box per creature, as a fraction of the map cell. On the Fold5 cover
## screen a cell is about 49 dp, so a Scamp is about 28 dp and a boss about 57 dp.
## A Snowroller or Snowsnore that grows is drawn up to 1.5 times this (the render scales it).
const ENEMY_SIZE: Dictionary[StringName, float] = {
	&"scamp": 0.58, &"pip": 0.4, &"skitter": 0.6, &"flitter": 0.56, &"shellback": 0.72,
	&"bubbler": 0.6, &"puffball": 0.68, &"puff": 0.4, &"mender": 0.62, &"gatecrasher": 0.76,
	&"dusk_moth": 0.68, &"grumblesack": 1.16, &"ironshell": 1.16, &"moon_moth": 1.2, &"old_tusk": 1.2,
	&"mossbud": 0.6, &"mistwisp": 0.56, &"gleamer": 0.66, &"sleepyhead": 0.6, &"snowroller": 0.6,
	&"yawner": 0.7, &"blinker": 0.56, &"hootling": 0.6,
	&"burrowbelly": 1.16, &"old_hayrick": 1.16, &"snowsnore": 1.2, &"glimmertoad": 1.2,
	&"gnawler": 0.62, &"rumblefoot": 1.16,
	&"lobber": 0.64, &"leafcloak": 0.62, &"cragback": 1.2,
	&"potlid": 0.62, &"wobbler": 0.7, &"kettlehump": 1.2,
	&"popthorn": 0.6, &"drumkin": 0.64, &"pickpocket": 0.6, &"boomtum": 1.2,
	&"stiltwalker": 0.7, &"highstep": 1.16,
	&"dropper": 0.6, &"dartling": 0.5, &"squallwing": 1.2,
	&"goldnose": 0.64, &"slippet": 0.6, &"grabblepaws": 1.2,
	&"fluffle": 0.62, &"old_midnight": 1.24,
}
## The status marks of the expansion (contract 14.9, docs/art/EXPANSION_LOOK.md 5),
## then the tower damage marks (contract 15.12, docs/art/EXPANSION2_LOOK.md),
## then the second expansion's, region by region at the end, so older marks
## keep their numbers (contract 15.25, EXPANSION2_LOOK.md 9): region 11's
## stung, pecked and lent, then region 12's held and drummed, then region
## 15's hushed, then region 16's night.
const MARKS: Array[StringName] = [&"hidden", &"napping", &"fright", &"awake", &"doze", &"low", &"dug", &"damaged", &"knocked_out",
	&"stung", &"pecked", &"lent", &"held", &"drummed", &"hushed", &"night"]
## The marks drawn over a tower, sized to the cell like draw_tower(). Every
## other mark goes over a creature.
const TOWER_MARKS: Array[StringName] = [&"doze", &"damaged", &"knocked_out"]
## The highest tier a tower is drawn at (contract 15.2).
const TOP_TIER: int = 6
## Tower ground line below the cell center, as a fraction of the cell.
const TOWER_GROUND: float = 0.30
## Creature feet below the creature center, as a fraction of its box.
const FEET: float = 0.36
const STEP_HEIGHT: float = 8.0
## Where draw_growth() puts a Treehouse's acorns, in tower units with the
## ground line at y 0: inside the crown of every look, tiers 1 to 6 on both
## paths, left of the house and clear of the damage crack.
const GROWTH_ACORNS: Array[Vector2] = [Vector2(-36, -74), Vector2(-28, -77), Vector2(-31, -67)]

const NO_FLAT: Color = Color(0.0, 0.0, 0.0, 0.0)


# Public API (contract 3.9).

static func draw_tower(canvas: CanvasItem, type: StringName, tier: int, spec: int, center: Vector2, size: float, flat: Color = NO_FLAT) -> void:
	tower_into(InkPen.new(canvas, flat), type, tier, spec, center, size)


static func draw_enemy(canvas: CanvasItem, type: StringName, center: Vector2, size: float, frame: int, flat: Color = NO_FLAT) -> void:
	enemy_into(InkPen.new(canvas, flat), type, center, size, frame)


## The drawing box side for a creature on a map with cells of `cell` pixels.
static func enemy_size(type: StringName, cell: float) -> float:
	var k: float = ENEMY_SIZE.get(type, 0.6)
	return k * cell


static func has_tower(type: StringName) -> bool:
	return TOWERS.has(type)


static func has_enemy(type: StringName) -> bool:
	return CREATURES.has(type) or BOSSES.has(type)


static func is_flyer(type: StringName) -> bool:
	return FLYERS.has(type)


## The bubble ring around a Bubbler while its bubble is up.
static func draw_bubble(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var pen: InkPen = InkPen.new(canvas)
	pen.line_px = clampf(size * 0.03, 1.5, 4.0)
	pen.begin(center, size / 100.0)
	pen.path(_closed(InkPen.ellipse_pts(Vector2(0, 0), 50.0, 50.0, 40)), 4.0, Palette.BUBBLE)
	pen.detail_path(InkPen.arc_pts(Vector2(0, 0), 40.0, 40.0, -2.6, -1.9, 6), 4.0, Palette.BUBBLE)


## The drowsy "z z" mark over a slowed creature.
static func draw_drowsy(canvas: CanvasItem, center: Vector2, size: float, frame: int) -> void:
	var pen: InkPen = InkPen.new(canvas)
	pen.line_px = clampf(size * 0.035, 1.5, 4.0)
	pen.begin(center, size / 100.0)
	var lift: float = float(frame % 4) * 2.0
	for i: int in 2:
		var s: float = 13.0 - float(i) * 4.0
		var o: Vector2 = Vector2(6.0 + float(i) * 18.0, -62.0 - float(i) * 14.0 - lift)
		pen.path(PackedVector2Array([o, o + Vector2(s, 0), o + Vector2(0, s), o + Vector2(s, s)]), 4.0, Palette.FLOUR)


## The double chevron beside a tower that a Bakery boosts.
static func draw_boost(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var pen: InkPen = InkPen.new(canvas)
	pen.line_px = clampf(size * 0.025, 1.5, 4.0)
	pen.begin(center, size / 100.0)
	for i: int in 2:
		var y: float = -8.0 - float(i) * 10.0
		pen.path(PackedVector2Array([Vector2(36, y + 6), Vector2(43, y), Vector2(50, y + 6)]), 4.0, Palette.LANTERN)


## A status mark from MARKS (contract 14.9). The render picks which marks a
## creature or tower wears.
##
## Every mark but &"doze" goes over a creature: `center` and `size` are its
## position and box, as for draw_enemy(). Each stays within 0.6 * size left and
## right of the center, 0.7 * size above it and 0.6 * size below it.
## - &"hidden": the Mistwisp's curl, small, above the head.
## - &"napping": a small crescent moon above the head. The render lays the
##   creature on its side.
## - &"fright": two zigzag shiver lines on each side.
## - &"awake": a small open eye above the head.
## - &"low": a pale ring on the shadow line, center.y + 0.40 * size. The render
##   draws the lured flyer just above it.
## - &"dug": a dirt mound with claw tips standing on the feet line, drawn in
##   place of the creature. `frame` (4 frames) moves its clods and claws.
## - &"stung": three pins with round heads stuck in at an angle, at the
##   front, low (a Nettle Hut's sting).
## - &"pecked": a small pale shield with a V notch knocked out of its top, on
##   the body's front (a Woodpecker Post's pecks).
## - &"lent": a small pot lid from the side, a low dome on a rim with a knob,
##   at the left shoulder (armor lent by a Potlid or Kettlehump).
## - &"held": a small clock face with two hands and a winding knob, at the
##   crown's left (held by a Cuckoo Clock, or hovering at a Whirling Vane).
## - &"drummed": two beat arcs opening backward, behind and low (drummed by
##   a Drumkin or Boomtum).
## - &"hushed": a small speech bubble with a tail, crossed out by an ink
##   slash that runs past its edges, at the right shoulder (in a Library's
##   ring). No letters, so nothing to translate.
## - &"night": a dark night cloud with a pale rim, two sleepy pale eyes and a
##   few plain dots, drawn in place of Old Midnight while it is cloaked, as
##   &"dug" is drawn in place of a digger. Its foot rests on the feet line.
##   `frame` (4 frames) swells its bumps a little.
## Each creature mark but &"dug" and &"night" (drawn in place of the
## creature) has its own place, so any of them can show at once.
## The marks in TOWER_MARKS go over a tower: `center` and `size` are the cell
## center and side, as for draw_tower(). Each stays inside the tower's box.
## - &"doze": one big "z" at the top right.
## - &"damaged" (at half health or less): a jagged crack with a fork, dark in
##   a pale rim and an ink casing, on the left of the tower's body.
## - &"knocked_out" (no health left): the same crack, and a tilted ring of
##   three small five point stars over the tower's top: it sees stars. `frame`
##   (4 frames) turns the ring a third of the way round, so it loops. The
##   render draws one of the two damage marks, never both, and dims a knocked
##   out tower.
static func draw_mark(canvas: CanvasItem, mark: StringName, center: Vector2, size: float, frame: int = 0) -> void:
	mark_into(InkPen.new(canvas), mark, center, size, frame)


## A Treehouse's growth (contract 15.25): acorns in its crown, drawn over
## draw_tower() with the same `center` and `size`. `steps` is growth /
## growth_step: one acorn per step, at most 3; 0 or less draws nothing. The
## acorns sit where the crown is in every look, tiers 1 to 6 on both paths,
## so the render needs no tier. They count by shape, never by color.
static func draw_growth(canvas: CanvasItem, center: Vector2, size: float, steps: int) -> void:
	growth_into(InkPen.new(canvas), center, size, steps)


## Small icons for the HUD and cards: &"heart", &"coin", &"moon", &"star",
## &"gate". `size` is the icon's box side.
static func draw_glyph(canvas: CanvasItem, glyph: StringName, center: Vector2, size: float, flat: Color = NO_FLAT) -> void:
	var pen: InkPen = InkPen.new(canvas, flat)
	pen.line_px = clampf(size * 0.06, 1.0, 4.0)
	pen.begin(center, size / 100.0)
	match glyph:
		&"heart":
			var pts: PackedVector2Array = PackedVector2Array()
			for i: int in 32:
				var a: float = TAU * float(i) / 32.0
				pts.append(Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * 2.6 + Vector2(0, -4))
			pen.poly(pts, Palette.HEART)
		&"coin":
			pen.circle(Vector2.ZERO, 40.0, Palette.COIN)
			pen.detail_path(_closed(InkPen.ellipse_pts(Vector2.ZERO, 28.0, 28.0, 24)), 5.0, Palette.ROOF_CLAY)
			pen.star(Vector2.ZERO, 17.0, Palette.ROOF_CLAY)
		&"moon":
			var outer: PackedVector2Array = InkPen.arc_pts(Vector2.ZERO, 40.0, 40.0, 1.016, TAU - 1.016, 24)
			var inner: PackedVector2Array = InkPen.arc_pts(Vector2(20.0, 0.0), 34.0, 34.0, -1.5384, -4.7448, 18)
			outer.append_array(inner.slice(1, inner.size() - 1))
			pen.poly(outer, Palette.MOON)
		&"star":
			var pts: PackedVector2Array = PackedVector2Array()
			for i: int in 10:
				var a: float = TAU * float(i) / 10.0 - PI / 2.0
				var r: float = 44.0 if i % 2 == 0 else 19.0
				pts.append(Vector2(cos(a), sin(a)) * r + Vector2(0, 3))
			pen.poly(pts, Palette.HONEY)
		&"gate":
			pen.box(-34, -18, 34, 18, Palette.WOOD)
			for x: float in [-17.0, 0.0, 17.0]:
				pen.detail(Vector2(x, -15), Vector2(x, 15), 3.0, Palette.TIMBER)
			pen.stroke(Vector2(-40, 30), Vector2(-40, -34), 8.0, Palette.TIMBER)
			pen.stroke(Vector2(40, 30), Vector2(40, -34), 8.0, Palette.TIMBER)
			pen.circle(Vector2(-40, -40), 7.0, Palette.LANTERN)
			pen.circle(Vector2(40, -40), 7.0, Palette.LANTERN)
		_:
			pen.circle(Vector2.ZERO, 30.0, Palette.STONE)


# Drawing into a pen. Used by the public functions above and by the tests.

static func tower_into(pen: InkPen, type: StringName, tier: int, spec: int, center: Vector2, size: float) -> void:
	var top: int = clampi(tier, 1, TOP_TIER)
	var t: int = mini(top, 3)
	var s: int = spec if t == 3 else -1
	var scale: float = size / 100.0
	var ground: Vector2 = center + Vector2(0.0, TOWER_GROUND * size)
	pen.line_px = clampf(size * 0.03, 1.2, 5.0)
	pen.begin(ground, scale)
	pen.shadow(Vector2(0, -1), 44.0)
	# Stone steps: one per tier above 1, each narrower than the one below.
	for i: int in t - 1:
		var half: float = 45.0 - float(i) * 6.0
		var y0: float = -STEP_HEIGHT * float(i)
		pen.box(-half, y0 - STEP_HEIGHT, half, y0, Palette.STONE)
		pen.detail(Vector2(-half + 4.0, y0 - STEP_HEIGHT * 0.5), Vector2(half - 4.0, y0 - STEP_HEIGHT * 0.5), 1.2, Palette.STONE_DARK)
	pen.begin(ground + Vector2(0.0, -STEP_HEIGHT * float(t - 1) * scale), scale)
	match type:
		&"sling_post":
			_sling_post(pen, s)
		&"pumpkin_catapult":
			_pumpkin_catapult(pen, s)
		&"lullaby_bell":
			_lullaby_bell(pen, s)
		&"longbow_loft":
			_longbow_loft(pen, s)
		&"firework_tower":
			_firework_tower(pen, s)
		&"bakery":
			_bakery(pen, s)
		&"bramble_cottage":
			_bramble_cottage(pen, s)
		&"scarecrow":
			_scarecrow(pen, s)
		&"snow_fort":
			_snow_fort(pen, s)
		&"moth_lantern":
			_moth_lantern(pen, s)
		&"firefly_jar":
			_firefly_jar(pen, s)
		&"tinkers_shed":
			_tinkers_shed(pen, s)
		&"lighthouse":
			_lighthouse(pen, s)
		&"gingerbread_house":
			_gingerbread_house(pen, s)
		&"woodpecker_post":
			_woodpecker_post(pen, s)
		&"nettle_hut":
			_nettle_hut(pen, s)
		&"wishing_well":
			_wishing_well(pen, s)
		&"cuckoo_clock":
			_cuckoo_clock(pen, s)
		&"gatehouse":
			_gatehouse(pen, s)
		&"dovecote":
			_dovecote(pen, s)
		&"weather_vane":
			_weather_vane(pen, s)
		&"kite_post":
			_kite_post(pen, s)
		&"library":
			_library(pen, s)
		&"fox_den":
			_fox_den(pen, s)
		&"rooster_coop":
			_rooster_coop(pen, s)
		&"treehouse":
			_treehouse(pen, s)
		_:
			pen.box(-30, -60, 30, 0, Palette.STONE)
	if top > 3:
		pen.begin(ground, scale)
		_pennants(pen, top - 3)


## The tier mark of tiers 4 to 6: `count` pennants (1 to 3) on a cord across
## the front of the stone steps. Local units with the ground line at y 0. Each
## pennant hangs 23 units, so its tip reaches 10 below the steps, onto the
## spot: the count shows in the outline as well as inside it.
static func _pennants(pen: InkPen, count: int) -> void:
	var xs: Array[float] = []
	match count:
		1:
			xs = [0.0]
		2:
			xs = [-14.0, 14.0]
		_:
			xs = [-26.0, 0.0, 26.0]
	var cord: PackedVector2Array = PackedVector2Array()
	for i: int in 9:
		var x: float = lerpf(-40.0, 40.0, float(i) / 8.0)
		cord.append(Vector2(x, _cord_y(x)))
	pen.path(cord, 2.0, Palette.TIMBER)
	for x: float in xs:
		var y: float = _cord_y(x)
		pen.poly(PackedVector2Array([Vector2(x - 10.0, y), Vector2(x + 10.0, y), Vector2(x, 10.0)]), Palette.PENNANT)
		pen.detail(Vector2(x - 7.0, y + 3.0), Vector2(x + 7.0, y + 3.0), 2.4, Palette.PLASTER)


## The pennant cord's height at `x`: it sags a little in the middle.
static func _cord_y(x: float) -> float:
	return -14.0 + 2.5 * (1.0 - (x / 40.0) * (x / 40.0))


static func enemy_into(pen: InkPen, type: StringName, center: Vector2, size: float, frame: int) -> void:
	var f: int = posmod(frame, 4)
	pen.line_px = clampf(size * 0.045, 1.2, 5.0)
	pen.begin(center, size / 100.0)
	match type:
		&"scamp":
			_scamp(pen, f)
		&"pip":
			_pip(pen, f)
		&"skitter":
			_skitter(pen, f)
		&"flitter":
			_flitter(pen, f)
		&"shellback":
			_shellback(pen, f, false)
		&"bubbler":
			_bubbler(pen, f)
		&"puffball":
			_puffball(pen, f)
		&"puff":
			_puff(pen, f)
		&"mender":
			_mender(pen, f)
		&"gatecrasher":
			_gatecrasher(pen, f)
		&"dusk_moth":
			_moth(pen, f, false)
		&"grumblesack":
			_grumblesack(pen, f)
		&"ironshell":
			_shellback(pen, f, true)
		&"moon_moth":
			_moth(pen, f, true)
		&"old_tusk":
			_old_tusk(pen, f)
		&"mossbud":
			_mossbud(pen, f)
		&"mistwisp":
			_mistwisp(pen, f)
		&"gleamer":
			_gleamer(pen, f)
		&"sleepyhead":
			_sleepyhead(pen, f)
		&"snowroller":
			_snowroller(pen, f)
		&"yawner":
			_yawner(pen, f)
		&"blinker":
			_blinker(pen, f)
		&"hootling":
			_hootling(pen, f)
		&"burrowbelly":
			_burrowbelly(pen, f)
		&"old_hayrick":
			_old_hayrick(pen, f)
		&"snowsnore":
			_snowsnore(pen, f)
		&"glimmertoad":
			_glimmertoad(pen, f)
		&"gnawler":
			_gnawler(pen, f)
		&"rumblefoot":
			_rumblefoot(pen, f)
		&"lobber":
			_lobber(pen, f)
		&"leafcloak":
			_leafcloak(pen, f)
		&"cragback":
			_cragback(pen, f)
		&"potlid":
			_potlid(pen, f)
		&"wobbler":
			_wobbler(pen, f)
		&"kettlehump":
			_kettlehump(pen, f)
		&"popthorn":
			_popthorn(pen, f)
		&"drumkin":
			_drumkin(pen, f)
		&"pickpocket":
			_pickpocket(pen, f)
		&"boomtum":
			_boomtum(pen, f)
		&"stiltwalker":
			_stiltwalker(pen, f)
		&"highstep":
			_highstep(pen, f)
		&"dropper":
			_dropper(pen, f)
		&"dartling":
			_dartling(pen, f)
		&"squallwing":
			_squallwing(pen, f)
		&"goldnose":
			_goldnose(pen, f)
		&"slippet":
			_slippet(pen, f)
		&"grabblepaws":
			_grabblepaws(pen, f)
		&"fluffle":
			_fluffle(pen, f)
		&"old_midnight":
			_old_midnight(pen, f)
		_:
			pen.circle(Vector2(0, 6), 28.0, Palette.CREATURE_BASIC)


## A Treehouse's growth acorns into a pen. See draw_growth().
static func growth_into(pen: InkPen, center: Vector2, size: float, steps: int) -> void:
	var n: int = clampi(steps, 0, GROWTH_ACORNS.size())
	if n == 0:
		return
	pen.line_px = clampf(size * 0.03, 1.2, 5.0)
	pen.begin(center + Vector2(0.0, TOWER_GROUND * size), size / 100.0)
	for k: int in n:
		_acorn(pen, GROWTH_ACORNS[k], 1.15)


## A status mark into a pen. See draw_mark().
static func mark_into(pen: InkPen, mark: StringName, center: Vector2, size: float, frame: int) -> void:
	var f: int = posmod(frame, 4)
	pen.line_px = clampf(size * 0.035, 1.5, 4.0)
	pen.begin(center, size / 100.0)
	match mark:
		&"hidden":
			# The Mistwisp's own curl, small, above the head: it teaches the link.
			pen.path(PackedVector2Array([Vector2(-8, -48), Vector2(-4, -60), Vector2(6, -64), Vector2(12, -57), Vector2(6, -51), Vector2(2, -56)]), 4.0, Palette.CREATURE_MIST_CURL)
		&"napping":
			# A small crescent moon above the head.
			var moon: PackedVector2Array = InkPen.arc_pts(Vector2(10, -50), 9.0, 9.0, 1.016, TAU - 1.016, 12)
			var inner: PackedVector2Array = InkPen.arc_pts(Vector2(14.5, -50), 7.7, 7.7, -1.5384, -4.7448, 10)
			moon.append_array(inner.slice(1, inner.size() - 1))
			pen.poly(moon, Palette.MOON)
		&"fright":
			# Two small zigzag shiver lines on each side.
			for side: float in [-1.0, 1.0]:
				for k: int in 2:
					var x: float = (40.0 + 8.0 * float(k)) * side
					pen.path(PackedVector2Array([Vector2(x, -16), Vector2(x + 4 * side, -10), Vector2(x, -4), Vector2(x + 4 * side, 2)]), 3.5, Palette.FLOUR)
		&"awake":
			# A small open eye above the head.
			var lid: PackedVector2Array = InkPen.arc_pts(Vector2(0, -54), 14.0, 8.0, PI, TAU, 10)
			lid.append_array(InkPen.arc_pts(Vector2(0, -54), 14.0, 8.0, 0.0, PI, 10))
			pen.poly(lid, Palette.FLOUR)
			pen.detail_circle(Vector2(0, -54), 4.5, Palette.INK_LINE)
		&"doze":
			# One big "z" at the tower's top right, unlike a slowed creature's
			# smaller "z z". It stays inside the tower's box.
			var o: Vector2 = Vector2(22, -80)
			var s: float = 18.0
			pen.path(PackedVector2Array([o, o + Vector2(s, 0), o + Vector2(0, s), o + Vector2(s, s)]), 5.0, Palette.FLOUR)
		&"damaged":
			_crack(pen)
		&"knocked_out":
			_crack(pen)
			_dizzy_ring(pen, f)
		&"low":
			# A pale ring at the shadow line, under a flyer pulled low.
			pen.path(_closed(InkPen.ellipse_pts(Vector2(0, 40), 26.0, 8.0, 24)), 3.5, Palette.BUBBLE)
		&"stung":
			_stung(pen)
		&"pecked":
			_pecked(pen)
		&"lent":
			_lent(pen)
		&"held":
			_held(pen)
		&"drummed":
			_drummed(pen)
		&"hushed":
			_hushed(pen)
		&"night":
			_night(pen, f)
		&"dug":
			# A dirt mound with claw tips, in place of the creature. The clods
			# and claws shift as it moves.
			var hop: float = -3.0 if f % 2 == 1 else 0.0
			var dig: float = 2.0 if f >= 2 else 0.0
			pen.poly(InkPen.arc_pts(Vector2(0, 34), 34.0, 22.0, PI, TAU, 16), Palette.DIRT)
			var clods: PackedVector2Array = PackedVector2Array([Vector2(-30, 30), Vector2(30, 32), Vector2(-14, 18), Vector2(12, 16)])
			for k: int in clods.size():
				pen.circle(clods[k] + Vector2(0, hop if k % 2 == 0 else 0.0), 5.0, Palette.DIRT.darkened(0.2))
			for k: int in 3:
				var x: float = 16.0 + float(k) * 6.0 + dig
				pen.poly(PackedVector2Array([Vector2(x, 14), Vector2(x + 5, 14), Vector2(x + 4, 4)]), Palette.BONE)
		_:
			pass


## The crack of the damage marks, in cell units around the cell center: a
## jagged split down the left of the tower's body with a fork to the right.
## Dark inside a pale rim, in an ink casing, so it reads on light plaster and
## dark wood alike.
static func _crack(pen: InkPen) -> void:
	var main: PackedVector2Array = PackedVector2Array([Vector2(-6, -60), Vector2(-11, -52), Vector2(-7, -45), Vector2(-15, -37),
		Vector2(-10, -29), Vector2(-17, -19), Vector2(-13, -8)])
	var fork: PackedVector2Array = PackedVector2Array([Vector2(-10, -29), Vector2(-2, -25), Vector2(1, -17), Vector2(6, -13)])
	pen.path(main, 7.5, Palette.BONE)
	pen.path(fork, 5.5, Palette.BONE)
	pen.path(main, 7.5, Palette.BONE, false)
	pen.detail_path(main, 4.0, Palette.INK_LINE)
	pen.detail_path(fork, 2.8, Palette.INK_LINE)


## The ring of a knocked out tower: a tilted ellipse over the tower's top with
## three five point stars on it, turned by `frame` (0 to 3).
static func _dizzy_ring(pen: InkPen, frame: int) -> void:
	var c: Vector2 = Vector2(0, -64)
	var back: PackedVector2Array = InkPen.arc_pts(c, 30.0, 8.0, PI, TAU, 16)
	var front: PackedVector2Array = InkPen.arc_pts(c, 30.0, 8.0, 0.0, PI, 16)
	pen.path(back, 3.0, Palette.FLOUR)
	pen.path(front, 3.0, Palette.FLOUR)
	for k: int in 3:
		var a: float = float(frame) * TAU / 12.0 + float(k) * TAU / 3.0
		var at: Vector2 = c + Vector2(cos(a) * 30.0, sin(a) * 8.0)
		var pts: PackedVector2Array = PackedVector2Array()
		for i: int in 10:
			var b: float = TAU * float(i) / 10.0 - PI / 2.0
			var r: float = 10.0 if i % 2 == 0 else 4.4
			pts.append(at + Vector2(cos(b), sin(b)) * r)
		pen.poly(pts, Palette.MOON)


## The stung mark: three pins with round heads stuck in at an angle, at the
## front, low. Pale in an ink casing.
static func _stung(pen: InkPen) -> void:
	for p: Vector4 in [Vector4(36, 19, 49, 14), Vector4(39, 27, 53, 25), Vector4(36, 34, 48, 36)]:
		pen.stroke(Vector2(p.x, p.y), Vector2(p.z, p.w), 2.4, Palette.BONE)
		pen.circle(Vector2(p.z, p.w), 3.6, Palette.FLOUR)


## The pecked mark: a small pale shield on the body's front, flat topped and
## pointed below, a V notch knocked out of its top edge off center, so it
## never reads as a heart.
static func _pecked(pen: InkPen) -> void:
	pen.poly(PackedVector2Array([Vector2(8, -12), Vector2(19, -12), Vector2(22.5, -5), Vector2(26, -12), Vector2(28, -12),
		Vector2(28, 0), Vector2(18, 11), Vector2(8, 0)]), Palette.FLOUR)
	pen.detail_path(PackedVector2Array([Vector2(14, -8), Vector2(14, 4)]), 1.6, Palette.INK_LINE)


## The lent mark: a small pot lid, the Potlid's own, seen from the side at
## the left shoulder: a low dome on a rim with a knob on top. Never a face on
## disc, which could read as an eye.
static func _lent(pen: InkPen) -> void:
	pen.poly(InkPen.arc_pts(Vector2(-42, -30), 11.0, 8.0, PI, TAU, 10), Palette.BONE)
	pen.box(-54, -30, -30, -26, Palette.BONE)
	pen.circle(Vector2(-42, -40), 3.0, Palette.FLOUR)


## The held mark: a small clock face at the crown's left, two hands and a
## winding knob on top, so it is never a round eye or a moon. Pale in an ink
## outline.
static func _held(pen: InkPen) -> void:
	pen.box(-33, -68, -29, -64, Palette.BONE)
	pen.circle(Vector2(-31, -56), 8.5, Palette.FLOUR)
	pen.detail_path(PackedVector2Array([Vector2(-31, -62), Vector2(-31, -56), Vector2(-26, -54)]), 1.8, Palette.INK_LINE)


## The drummed mark: two beat arcs behind the creature, low, opening
## backward like sound leaving a drum. Pale in an ink casing.
static func _drummed(pen: InkPen) -> void:
	for a: Vector2 in [Vector2(6.0, 6.0), Vector2(19.0, 13.0)]:
		pen.path(InkPen.arc_pts(Vector2(-35, 24), a.x, a.y, PI * 0.62, PI * 1.38, 8), 2.0, Palette.FLOUR)


## The hushed mark: a small speech bubble at the right shoulder, rounded,
## with a tail toward the creature, crossed out by an ink slash that runs
## past its corners, so it reads as "no talking" and never as an eye. Pale in
## an ink outline. No letters.
static func _hushed(pen: InkPen) -> void:
	var bubble: PackedVector2Array = PackedVector2Array()
	bubble.append_array(InkPen.arc_pts(Vector2(38, -40), 4.0, 4.0, PI, PI * 1.5, 4))
	bubble.append_array(InkPen.arc_pts(Vector2(49, -40), 4.0, 4.0, PI * 1.5, TAU, 4))
	bubble.append_array(InkPen.arc_pts(Vector2(49, -35), 4.0, 4.0, 0.0, PI * 0.5, 4))
	bubble.append(Vector2(42, -31))
	bubble.append(Vector2(36, -25))
	bubble.append_array(InkPen.arc_pts(Vector2(38, -35), 4.0, 4.0, PI * 0.5, PI, 4))
	pen.poly(bubble, Palette.FLOUR)
	pen.stroke(Vector2(34, -42), Vector2(53, -28), 1.6, Palette.INK_LINE)


# Towers. Local units: 100 is one cell, ground at y 0, up is negative.

static func _sling_post(pen: InkPen, spec: int) -> void:
	pen.poly(PackedVector2Array([Vector2(-38, 0), Vector2(-28, 0), Vector2(-16, -46), Vector2(-25, -46)]), Palette.WOOD)
	pen.poly(PackedVector2Array([Vector2(28, 0), Vector2(38, 0), Vector2(25, -46), Vector2(16, -46)]), Palette.WOOD)
	pen.stroke(Vector2(-29, -8), Vector2(18, -40), 4.0, Palette.TIMBER)
	pen.stroke(Vector2(29, -8), Vector2(-18, -40), 4.0, Palette.TIMBER)
	pen.box(-33, -52, 33, -45, Palette.WOOD)
	pen.box(-23, -70, 23, -52, Palette.PLASTER)
	pen.window(-8, -67, 8, -55)
	if spec == 0:
		# Quickshot: two cabins side by side, a double peak.
		pen.poly(PackedVector2Array([Vector2(-34, -68), Vector2(4, -68), Vector2(-15, -92)]), Palette.ROOF_CLAY)
		pen.poly(PackedVector2Array([Vector2(-4, -68), Vector2(34, -68), Vector2(15, -92)]), Palette.ROOF_CLAY)
		pen.stroke(Vector2(-23, -58), Vector2(-33, -58), 3.0, Palette.TIMBER, false)
		pen.lantern(Vector2(-36, -48), 4.5)
		pen.stroke(Vector2(23, -58), Vector2(33, -58), 3.0, Palette.TIMBER, false)
		pen.lantern(Vector2(36, -48), 4.5)
	elif spec == 1:
		# Stone Sling: a boulder in a net hangs from a beam off the roof.
		pen.poly(PackedVector2Array([Vector2(-31, -68), Vector2(31, -68), Vector2(0, -92)]), Palette.ROOF_CLAY)
		pen.stroke(Vector2(-6, -86), Vector2(38, -76), 4.0, Palette.TIMBER)
		pen.stroke(Vector2(36, -76), Vector2(36, -66), 1.5, Palette.TIMBER, false)
		pen.circle(Vector2(36, -56), 11.0, Palette.STONE)
		pen.detail_path(PackedVector2Array([Vector2(26, -60), Vector2(36, -50), Vector2(46, -60)]), 1.4, Palette.TIMBER)
		pen.detail(Vector2(36, -67), Vector2(36, -45), 1.4, Palette.TIMBER)
		pen.stroke(Vector2(-23, -58), Vector2(-33, -58), 3.0, Palette.TIMBER, false)
		pen.lantern(Vector2(-36, -48), 4.5)
	else:
		pen.poly(PackedVector2Array([Vector2(-31, -68), Vector2(31, -68), Vector2(0, -92)]), Palette.ROOF_CLAY)
		pen.stroke(Vector2(23, -58), Vector2(33, -58), 3.0, Palette.TIMBER, false)
		pen.lantern(Vector2(36, -48), 4.5)


static func _pumpkin_catapult(pen: InkPen, spec: int) -> void:
	# The arm first, so the shed sits in front of its lower end.
	var cup: Vector2 = Vector2(30, -58)
	pen.stroke(Vector2(28, 0), Vector2(20, -30), 5.0, Palette.WOOD)
	pen.stroke(Vector2(44, 0), Vector2(22, -30), 5.0, Palette.WOOD)
	pen.stroke(Vector2(2, -20), cup, 6.0, Palette.WOOD)
	pen.circle(Vector2(21, -31), 4.0, Palette.TIMBER)
	if spec == 0:
		# Prize Pumpkin: a huge pumpkin in a bigger cup.
		_pumpkin(pen, cup + Vector2(0, -15), 17.0, 14.0)
	elif spec == 1:
		# Jam Pot: a jar with a tied cloth lid.
		var c: Vector2 = cup + Vector2(0, -12)
		pen.poly(PackedVector2Array([c + Vector2(-11, -9), c + Vector2(11, -9), c + Vector2(13, 4), c + Vector2(8, 12), c + Vector2(-8, 12), c + Vector2(-13, 4)]), Palette.JAM)
		pen.poly(PackedVector2Array([c + Vector2(-16, -9), c + Vector2(16, -9), c + Vector2(11, -17), c + Vector2(-11, -17)]), Palette.PLASTER)
		pen.circle(c + Vector2(0, -21), 4.5, Palette.PLASTER)
		pen.detail_circle(c + Vector2(-4, 1), 2.6, Palette.LANTERN_CORE)
		pen.detail_circle(c + Vector2(9, 14), 2.0, Palette.JAM)
	else:
		_pumpkin(pen, cup + Vector2(0, -10), 12.0, 10.0)
	pen.box(-44, -30, 10, 0, Palette.PLASTER)
	pen.detail(Vector2(-44, -15), Vector2(10, -15), 2.0, Palette.TIMBER)
	pen.box(-24, -15, -12, 0, Palette.TIMBER)
	pen.window(-38, -26, -28, -17)
	pen.window(-8, -26, 2, -17)
	pen.poly(PackedVector2Array([Vector2(-50, -27), Vector2(16, -27), Vector2(-17, -54)]), Palette.ROOF_MOSS)


static func _pumpkin(pen: InkPen, c: Vector2, rx: float, ry: float) -> void:
	pen.stroke(c + Vector2(0, -ry), c + Vector2(3, -ry - 6.0), 3.0, Palette.ROOF_MOSS)
	pen.ellipse(c, rx, ry, Palette.PUMPKIN)
	pen.detail_path(InkPen.arc_pts(c, rx * 0.45, ry * 0.95, -PI * 0.5, PI * 0.5, 8), 1.5, Palette.ROOF_CLAY)
	pen.detail_path(InkPen.arc_pts(c, rx * 0.45, ry * 0.95, PI * 0.5, PI * 1.5, 8), 1.5, Palette.ROOF_CLAY)


static func _lullaby_bell(pen: InkPen, spec: int) -> void:
	pen.box(-26, -32, 26, 0, Palette.PLASTER)
	pen.door(Vector2(0, 0), 7.0, 18.0, Palette.TIMBER)
	pen.window(-20, -26, -11, -17)
	pen.window(11, -26, 20, -17)
	pen.box(-31, -39, 31, -32, Palette.TIMBER)
	var bell_lip: float = 15.0 if spec == 0 else 12.0
	if spec == 0:
		# Hush Bell: a wide onion dome over posts and a bigger bell.
		pen.stroke(Vector2(-24, -39), Vector2(-24, -60), 5.0, Palette.WOOD)
		pen.stroke(Vector2(24, -39), Vector2(24, -60), 5.0, Palette.WOOD)
		_bell(pen, Vector2(0, -62), bell_lip, 22.0)
		var dome: PackedVector2Array = PackedVector2Array([Vector2(-33, -60), Vector2(33, -60)])
		dome.append_array(InkPen.arc_pts(Vector2(0, -60), 33.0, 26.0, 0.0, -PI, 14))
		pen.poly(dome, Palette.ROOF_PLUM)
		pen.poly(PackedVector2Array([Vector2(-6, -84), Vector2(6, -84), Vector2(0, -96)]), Palette.ROOF_PLUM)
	elif spec == 1:
		# Night Bell: a tall pointed spire with a star on the tip.
		pen.stroke(Vector2(-20, -39), Vector2(-20, -60), 5.0, Palette.WOOD)
		pen.stroke(Vector2(20, -39), Vector2(20, -60), 5.0, Palette.WOOD)
		_bell(pen, Vector2(0, -60), bell_lip, 18.0)
		pen.poly(PackedVector2Array([Vector2(-27, -58), Vector2(27, -58), Vector2(0, -86)]), Palette.ROOF_SLATE)
		pen.glow(Vector2(0, -90), 12.0, Palette.MOON)
		pen.star(Vector2(0, -90), 7.0, Palette.MOON)
	else:
		# Tier 1 and 2: an open round arch with the bell inside, a moon on top.
		pen.stroke(Vector2(-22, -39), Vector2(-22, -58), 5.0, Palette.WOOD)
		pen.stroke(Vector2(22, -39), Vector2(22, -58), 5.0, Palette.WOOD)
		pen.path(InkPen.arc_pts(Vector2(0, -58), 22.0, 20.0, 0.0, -PI, 12), 5.0, Palette.WOOD)
		_bell(pen, Vector2(0, -74), bell_lip, 30.0)
		var moon: PackedVector2Array = InkPen.arc_pts(Vector2(0, -86), 7.0, 7.0, 1.016, TAU - 1.016, 12)
		var inner: PackedVector2Array = InkPen.arc_pts(Vector2(3.5, -86), 6.0, 6.0, -1.5384, -4.7448, 10)
		moon.append_array(inner.slice(1, inner.size() - 1))
		pen.poly(moon, Palette.MOON)


## A bell hanging from `top`, its lip `half` units each side, `height` tall.
static func _bell(pen: InkPen, top: Vector2, half: float, height: float) -> void:
	var lip: float = top.y + height
	var pts: PackedVector2Array = InkPen.arc_pts(Vector2(0, top.y + half * 0.55), half * 0.55, half * 0.55, PI, TAU, 8)
	pts.append(Vector2(half * 0.7, lip - height * 0.35))
	pts.append(Vector2(half, lip))
	pts.append(Vector2(-half, lip))
	pts.append(Vector2(-half * 0.7, lip - height * 0.35))
	pen.poly(pts, Palette.HONEY)
	pen.detail(Vector2(-half * 0.8, lip - 3.0), Vector2(half * 0.8, lip - 3.0), 1.6, Palette.GLOW)
	pen.circle(Vector2(0, lip + 2.5), 3.0, Palette.TIMBER)


static func _longbow_loft(pen: InkPen, spec: int) -> void:
	pen.poly(PackedVector2Array([Vector2(-19, 0), Vector2(19, 0), Vector2(15, -58), Vector2(-15, -58)]), Palette.STONE)
	for row: int in 4:
		var y: float = -12.0 - float(row) * 12.0
		var off: float = 6.0 if row % 2 == 0 else -5.0
		pen.detail(Vector2(-10 + off, y), Vector2(2 + off, y), 1.6, Palette.STONE_DARK)
	pen.door(Vector2(0, 0), 6.5, 15.0, Palette.TIMBER)
	pen.glow(Vector2(0, -38), 14.0, Palette.GLOW)
	pen.box(-3, -46, 3, -30, Palette.LANTERN)
	pen.box(-21, -66, 21, -57, Palette.STONE)
	pen.box(-21, -72, -14, -66, Palette.STONE)
	pen.box(-3.5, -72, 3.5, -66, Palette.STONE)
	pen.box(14, -72, 21, -66, Palette.STONE)
	if spec == 0:
		# Giant Bow: one huge bow, wider than the tower.
		_bow(pen, Vector2(0, -76), 46.0, 10.0, 6.5)
	elif spec == 1:
		# Triple Bow: three small bows side by side, the middle one higher.
		_bow(pen, Vector2(-30, -74), 16.0, 6.0, 4.0)
		_bow(pen, Vector2(30, -74), 16.0, 6.0, 4.0)
		_bow(pen, Vector2(0, -80), 16.0, 6.0, 4.0)
	else:
		_bow(pen, Vector2(0, -76), 42.0, 10.0, 5.5)


## A bow lying across at `mid`, `half` units each side, bending `bend` up,
## with an arrow standing up from its middle.
static func _bow(pen: InkPen, mid: Vector2, half: float, bend: float, width: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		mid + Vector2(-half, 0), mid + Vector2(-half * 0.6, -bend * 0.8), mid + Vector2(0, -bend),
		mid + Vector2(half * 0.6, -bend * 0.8), mid + Vector2(half, 0)])
	pen.detail(mid + Vector2(-half, 0), mid + Vector2(0, -bend * 0.3), 1.2, Palette.PLASTER)
	pen.detail(mid + Vector2(half, 0), mid + Vector2(0, -bend * 0.3), 1.2, Palette.PLASTER)
	pen.path(pts, width, Palette.WOOD)
	var tip: float = mid.y - bend - 2.0
	pen.stroke(mid + Vector2(0, 2), Vector2(mid.x, tip), width * 0.45, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(mid.x - width * 0.8, tip), Vector2(mid.x + width * 0.8, tip), Vector2(mid.x, tip - width * 1.4)]), Palette.LANTERN_CORE)


static func _firework_tower(pen: InkPen, spec: int) -> void:
	var colors: Array[Color] = [Palette.ROOF_CLAY, Palette.HONEY, Palette.ROOF_SLATE, Palette.HONEY, Palette.ROOF_CLAY]
	if spec == 0:
		# Star Bloom: five small rockets in a wide fan.
		for i: int in 5:
			pen.rotate_about(Vector2(0, -44), (float(i) - 2.0) * 0.36)
			_rocket(pen, Vector2(0, -64), 0.8, colors[i])
			pen.unrotate()
	elif spec == 1:
		# Skyrocket: one big rocket upright in a launch frame.
		pen.stroke(Vector2(-20, -44), Vector2(-9, -74), 4.0, Palette.TIMBER)
		pen.stroke(Vector2(20, -44), Vector2(9, -74), 4.0, Palette.TIMBER)
		_rocket(pen, Vector2(0, -66), 1.2, Palette.ROOF_CLAY)
	else:
		for i: int in 3:
			pen.rotate_about(Vector2(0, -44), (float(i) - 1.0) * 0.5)
			_rocket(pen, Vector2(0, -66), 1.0, colors[i + 1])
			pen.unrotate()
	pen.box(-36, -38, 36, 0, Palette.PLASTER)
	pen.detail(Vector2(-36, -19), Vector2(36, -19), 2.0, Palette.TIMBER)
	pen.box(-7, -18, 7, 0, Palette.TIMBER)
	pen.window(-29, -32, -18, -22)
	pen.window(18, -32, 29, -22)
	pen.poly(PackedVector2Array([Vector2(-43, -35), Vector2(43, -35), Vector2(37, -48), Vector2(-37, -48)]), Palette.ROOF_PLUM)


## One rocket centered on `c`, standing up, `k` times the normal size.
static func _rocket(pen: InkPen, c: Vector2, k: float, body: Color) -> void:
	var w: float = 6.0 * k
	var h: float = 15.0 * k
	pen.poly(PackedVector2Array([c + Vector2(-w, h * 0.3), c + Vector2(-w * 2.0, h + 4.0 * k), c + Vector2(-w, h)]), Palette.TIMBER)
	pen.poly(PackedVector2Array([c + Vector2(w, h * 0.3), c + Vector2(w * 2.0, h + 4.0 * k), c + Vector2(w, h)]), Palette.TIMBER)
	pen.box(c.x - w, c.y - h, c.x + w, c.y + h, body)
	pen.poly(PackedVector2Array([c + Vector2(-w, -h), c + Vector2(w, -h), c + Vector2(0, -h - w * 1.9)]), Palette.ROOF_PLUM)
	pen.star(c + Vector2(0, -h * 0.2), w * 0.7, Palette.PLASTER)


static func _bakery(pen: InkPen, spec: int) -> void:
	if spec == 0:
		# Grand Oven: two tall chimneys.
		_chimney(pen, 4.0, 16.0, -80.0)
		_chimney(pen, 22.0, 33.0, -66.0)
	elif spec == 1:
		# Spice Kitchen: a pepper mill turret with a round knob.
		pen.box(10, -64, 32, -24, Palette.ROOF_CLAY)
		pen.detail(Vector2(10, -44), Vector2(32, -44), 2.0, Palette.TIMBER)
		pen.ellipse(Vector2(21, -66), 15.0, 8.0, Palette.TIMBER)
		pen.circle(Vector2(21, -79), 5.5, Palette.TIMBER)
	else:
		_chimney(pen, 16.0, 29.0, -76.0)
	var dome: PackedVector2Array = InkPen.arc_pts(Vector2(-4, 0), 42.0, 54.0, PI, TAU, 22)
	pen.poly(dome, Palette.PLASTER_SHADE)
	for row: int in 3:
		var y: float = -14.0 - float(row) * 13.0
		var half: float = 42.0 * sqrt(maxf(0.0, 1.0 - pow(y / 54.0, 2.0)))
		pen.detail(Vector2(-4.0 - half + 4.0, y), Vector2(-4.0 + half - 4.0, y), 1.4, Palette.STONE_DARK)
	var mouth: PackedVector2Array = InkPen.arc_pts(Vector2(-4, -12), 14.0, 14.0, PI, TAU, 10)
	mouth.append(Vector2(10, 0))
	mouth.append(Vector2(-18, 0))
	pen.poly(mouth, Palette.INK_LINE)
	pen.glow(Vector2(-4, -7), 24.0, Palette.GLOW, 1.4)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-4, -5), 9.0, 5.0, 12), Palette.GLOW)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-4, -4), 5.0, 3.0, 10), Palette.LANTERN_CORE)
	pen.window(-34, -30, -23, -20)


static func _chimney(pen: InkPen, x0: float, x1: float, top: float) -> void:
	pen.box(x0, top + 6.0, x1, -24, Palette.ROOF_CLAY)
	pen.box(x0 - 3.0, top, x1 + 3.0, top + 6.0, Palette.STONE_DARK)
	if not pen.is_flat():
		for i: int in 2:
			var k: float = float(i) * 0.5 + 0.25
			pen.detail_circle(Vector2((x0 + x1) * 0.5 + 4.0 * float(i), top - 7.0 - 9.0 * float(i)), 4.0 + 3.0 * k, Color(Palette.SMOKE, 0.45 - 0.15 * float(i)))


# Creatures. Local units: the box is 100 across, centered on the position,
# feet at y 36, facing right.

static func _bob(frame: int, amount: float) -> float:
	return -amount if frame % 2 == 1 else 0.0


static func _feet(pen: InkPen, xs: Array[float], col: Color, frame: int, rx: float) -> void:
	for i: int in xs.size():
		var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.ellipse(Vector2(xs[i], 33.0 + lift), rx, rx * 0.55, col)


static func _scamp(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 28.0)
	var b: float = _bob(frame, 4.0)
	_feet(pen, [-12.0, 12.0], Palette.CREATURE_BASIC.darkened(0.2), frame, 10.0)
	pen.poly(PackedVector2Array([Vector2(-24, -14 + b), Vector2(-14, -46 + b), Vector2(-3, -20 + b)]), Palette.CREATURE_BASIC)
	pen.poly(PackedVector2Array([Vector2(5, -21 + b), Vector2(19, -47 + b), Vector2(25, -12 + b)]), Palette.CREATURE_BASIC)
	pen.poly(_fuzzy(Vector2(0, 6 + b), 30.0, 28.0, 24, 3.5), Palette.CREATURE_BASIC)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(3, 18 + b), 16.0, 9.0, 14), Palette.CREATURE_BASIC.lightened(0.25))
	pen.eye(Vector2(7, 0 + b), 6.5)
	pen.eye(Vector2(21, 0 + b), 5.8)
	pen.detail_path(InkPen.arc_pts(Vector2(15, 11 + b), 5.0, 4.0, 0.3, PI - 0.3, 6), 2.0, Palette.INK_LINE)


static func _pip(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 20.0)
	var b: float = _bob(frame, 8.0)
	pen.stroke(Vector2(-8, 26 + b), Vector2(-12, 36), 3.0, Palette.CREATURE_SWARM.darkened(0.3), false)
	pen.stroke(Vector2(8, 26 + b), Vector2(12, 36), 3.0, Palette.CREATURE_SWARM.darkened(0.3), false)
	pen.stroke(Vector2(-6, -6 + b), Vector2(-16, -36 + b), 3.5, Palette.INK_LINE, false)
	pen.stroke(Vector2(6, -6 + b), Vector2(16, -38 + b), 3.5, Palette.INK_LINE, false)
	pen.glow(Vector2(0, -38 + b), 18.0, Palette.SPARKLE_LILAC, 0.8)
	pen.circle(Vector2(-16, -38 + b), 6.5, Palette.SPARKLE_LILAC)
	pen.circle(Vector2(16, -40 + b), 6.5, Palette.SPARKLE_LILAC)
	pen.circle(Vector2(0, 12 + b), 21.0, Palette.CREATURE_SWARM)
	pen.eye(Vector2(8, 8 + b), 7.0)


static func _skitter(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 34.0)
	var reach: float = 1.0 if frame % 2 == 0 else 0.0
	var leg: Color = Palette.CREATURE_FAST.darkened(0.25)
	pen.stroke(Vector2(-22, 12), Vector2(-40 - 8.0 * reach, 33), 6.0, leg)
	pen.stroke(Vector2(-10, 14), Vector2(-22 + 8.0 * reach, 35), 6.0, leg)
	pen.stroke(Vector2(14, 12), Vector2(30 + 9.0 * reach, 30), 6.0, leg)
	pen.stroke(Vector2(22, 10), Vector2(42 + 5.0 * reach, 24), 6.0, leg)
	pen.circle(Vector2(-38, -2), 10.0, Palette.CREATURE_FAST.lightened(0.3))
	pen.ellipse(Vector2(-4, 4), 34.0, 18.0, Palette.CREATURE_FAST)
	pen.poly(PackedVector2Array([Vector2(16, -14), Vector2(-16, -48), Vector2(-7, -48), Vector2(26, -16)]), Palette.CREATURE_FAST)
	pen.poly(PackedVector2Array([Vector2(24, -16), Vector2(4, -52), Vector2(13, -52), Vector2(33, -16)]), Palette.CREATURE_FAST)
	pen.poly(PackedVector2Array([Vector2(12, -14), Vector2(36, -18), Vector2(49, -2), Vector2(36, 8), Vector2(14, 6)]), Palette.CREATURE_FAST)
	pen.detail_circle(Vector2(48, -2), 3.0, Palette.INK_LINE)
	pen.eye(Vector2(30, -6), 6.0)


static func _flitter(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 40), 20.0)
	var up: bool = frame % 2 == 0
	var tip_y: float = -38.0 if up else -10.0
	var b: float = -6.0 if up else 0.0
	for side: float in [-1.0, 1.0]:
		# The lower edge runs from the tip back to the body, with two finger
		# tips pushed out, so the edge between them reads as scallops.
		var shoulder: Vector2 = Vector2(10 * side, -14 + b)
		var tip: Vector2 = Vector2(48 * side, tip_y + b)
		var root: Vector2 = Vector2(12 * side, 2 + b)
		var out: Vector2 = Vector2(0, 1).rotated(-0.5 * side) * 7.0
		var w: PackedVector2Array = PackedVector2Array([shoulder, tip])
		for k: int in 5:
			var p: Vector2 = tip.lerp(root, float(k + 1) / 6.0)
			w.append(p + out if k % 2 == 1 else p)
		w.append(root)
		pen.poly(w, Palette.CREATURE_FLY.darkened(0.2))
	pen.poly(PackedVector2Array([Vector2(-14, -18 + b), Vector2(-12, -36 + b), Vector2(-3, -24 + b)]), Palette.CREATURE_FLY)
	pen.poly(PackedVector2Array([Vector2(3, -24 + b), Vector2(12, -36 + b), Vector2(14, -18 + b)]), Palette.CREATURE_FLY)
	pen.poly(_fuzzy(Vector2(0, -6 + b), 19.0, 19.0, 16, 2.0), Palette.CREATURE_FLY)
	pen.eye(Vector2(-6, -8 + b), 5.0)
	pen.eye(Vector2(7, -8 + b), 5.0)


static func _shellback(pen: InkPen, frame: int, boss: bool) -> void:
	var shell_col: Color = Palette.BOSS_SHELL if boss else Palette.CREATURE_ARMOR_SHELL
	var skin: Color = Palette.CREATURE_ARMOR
	pen.shadow(Vector2(0, 37), 46.0)
	for i: int in 4:
		var x: float = -30.0 + float(i) * 19.0
		var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.ellipse(Vector2(x, 31 + lift), 8.0, 6.0, skin.darkened(0.25))
	pen.poly(PackedVector2Array([Vector2(44, 6), Vector2(50, -2), Vector2(48, 10)]), skin)
	pen.circle(Vector2(38, 14), 13.0, skin)
	pen.eye(Vector2(42, 11), 4.5)
	if boss:
		# Ironshell: three tall plates along its back.
		for k: int in 3:
			var x: float = -24.0 + float(k) * 22.0
			var h: float = 34.0 if k == 1 else 26.0
			pen.poly(PackedVector2Array([Vector2(x - 11, -2), Vector2(x + 11, -2), Vector2(x + 2, -2 - h - 8.0)]), Palette.IRON)
	var shell: PackedVector2Array = InkPen.arc_pts(Vector2(-4, 22), 44.0, 40.0, PI, TAU, 22)
	pen.poly(shell, shell_col)
	pen.detail_path(InkPen.arc_pts(Vector2(-40, 22), 34.0, 34.0, -0.95, -0.05, 8), 2.4, Color(Palette.INK_LINE, 0.7))
	pen.detail_path(InkPen.arc_pts(Vector2(32, 22), 34.0, 34.0, PI + 0.05, PI + 0.95, 8), 2.4, Color(Palette.INK_LINE, 0.7))
	pen.detail(Vector2(-4, -16), Vector2(-4, 20), 2.4, Color(Palette.INK_LINE, 0.7))
	pen.box(-48, 18, 40, 26, skin)
	if not boss:
		pen.circle(Vector2(-10, -16), 6.0, Palette.MEADOW_LIGHT)
		pen.circle(Vector2(0, -18), 5.0, Palette.MEADOW_LIGHT)


static func _bubbler(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 28.0)
	var b: float = _bob(frame, 3.0)
	_feet(pen, [-12.0, 12.0], Palette.CREATURE_BUBBLE.darkened(0.25), frame, 9.0)
	# A bubble wand held up: the ring is open, so it reads as a ring.
	pen.stroke(Vector2(18, 4 + b), Vector2(26, -26 + b), 4.0, Palette.TIMBER)
	pen.path(_closed(InkPen.ellipse_pts(Vector2(28, -38 + b), 11.0, 11.0, 18)), 4.5, Palette.WOOD)
	pen.ellipse(Vector2(-2, 12 + b), 28.0, 23.0, Palette.CREATURE_BUBBLE)
	pen.ellipse(Vector2(20, 6 + b), 7.0, 6.0, Palette.CREATURE_BUBBLE)
	pen.eye(Vector2(-6, 2 + b), 6.0)
	pen.eye(Vector2(8, 2 + b), 5.5)
	pen.detail_path(_closed(InkPen.ellipse_pts(Vector2(2, 16 + b), 4.0, 3.5, 10)), 2.0, Palette.INK_LINE)
	pen.detail_path(_closed(InkPen.ellipse_pts(Vector2(16, -48 + b), 4.0, 4.0, 10)), 1.6, Palette.BUBBLE)
	pen.detail_path(_closed(InkPen.ellipse_pts(Vector2(8, -40 + b), 2.6, 2.6, 8)), 1.4, Palette.BUBBLE)


static func _puffball(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 32.0)
	var b: float = _bob(frame, 3.0)
	_feet(pen, [-14.0, 14.0], Palette.CREATURE_PUFF.darkened(0.25), frame, 8.0)
	pen.stroke(Vector2(0, -26 + b), Vector2(4, -42 + b), 3.0, Palette.ROOF_MOSS)
	pen.ellipse(Vector2(12, -44 + b), 9.0, 5.0, Palette.ROOF_MOSS)
	pen.poly(_scalloped(Vector2(0, 4 + b), 36.0, 32.0, 11, 0.12), Palette.CREATURE_PUFF)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-4, 14 + b), 20.0, 10.0, 14), Palette.CREATURE_PUFF.lightened(0.3))
	pen.detail_path(InkPen.arc_pts(Vector2(4, 0 + b), 5.0, 3.0, 0.2, PI - 0.2, 6), 2.4, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(Vector2(18, 0 + b), 5.0, 3.0, 0.2, PI - 0.2, 6), 2.4, Palette.INK_LINE)


static func _puff(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 20.0)
	var b: float = _bob(frame, 7.0)
	# A small round fluff with seven soft bumps and tiny feet: a Puffball's
	# child, without its sprout.
	_feet(pen, [-9.0, 9.0], Palette.CREATURE_PUFF.darkened(0.25), frame, 6.0)
	pen.poly(_scalloped(Vector2(0, 10 + b), 25.0, 23.0, 7, 0.16), Palette.CREATURE_PUFF)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-3, 18 + b), 12.0, 6.0, 12), Palette.CREATURE_PUFF.lightened(0.3))
	pen.eye(Vector2(-3, 6 + b), 5.0)
	pen.eye(Vector2(10, 6 + b), 4.6)


static func _mender(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 30.0)
	var b: float = _bob(frame, 3.0)
	_feet(pen, [-10.0, 10.0], Palette.CREATURE_MEND.darkened(0.25), frame, 8.0)
	# A leafy staff in front.
	pen.stroke(Vector2(38, 34), Vector2(40, -24 + b), 3.5, Palette.TIMBER)
	pen.ellipse(Vector2(34, -30 + b), 7.0, 4.0, Palette.ROOF_MOSS)
	pen.ellipse(Vector2(46, -32 + b), 7.0, 4.0, Palette.ROOF_MOSS)
	pen.poly(PackedVector2Array([Vector2(-16, -4 + b), Vector2(16, -4 + b), Vector2(18, 30), Vector2(-18, 30)]), Palette.CREATURE_MEND)
	pen.stroke(Vector2(14, 10 + b), Vector2(36, 6 + b), 4.0, Palette.CREATURE_MEND)
	pen.eye(Vector2(-3, 4 + b), 5.0)
	pen.eye(Vector2(9, 4 + b), 4.6)
	# The wide mushroom cap.
	var cap: PackedVector2Array = InkPen.arc_pts(Vector2(0, -6 + b), 38.0, 34.0, PI, TAU, 18)
	cap.append(Vector2(30, -2 + b))
	cap.append(Vector2(-30, -2 + b))
	pen.poly(cap, Palette.CREATURE_MEND_CAP)
	for spot: Vector2 in [Vector2(-16, -22), Vector2(4, -30), Vector2(20, -16)]:
		pen.detail_circle(spot + Vector2(0, b), 4.5, Palette.FLOUR)


static func _gatecrasher(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 42.0)
	var dark: Color = Palette.CREATURE_BRUTE.darkened(0.25)
	for i: int in 4:
		var x: float = -30.0 + float(i) * 17.0
		var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.box(x - 6.0, 18 + lift, x + 6.0, 34 + lift, dark)
	pen.poly(_fuzzy(Vector2(-8, 4), 36.0, 26.0, 22, 3.0), Palette.CREATURE_BRUTE)
	pen.circle(Vector2(28, 12), 16.0, Palette.CREATURE_BRUTE)
	pen.ellipse(Vector2(40, 18), 8.0, 6.0, Palette.CREATURE_BRUTE.lightened(0.2))
	pen.eye(Vector2(32, 6), 4.6)
	# Two big horns curving up from the head: a "U" above it.
	pen.path(PackedVector2Array([Vector2(32, -2), Vector2(42, -10), Vector2(46, -24), Vector2(42, -36)]), 7.0, Palette.BONE)
	pen.path(PackedVector2Array([Vector2(20, -2), Vector2(12, -14), Vector2(12, -28), Vector2(18, -38)]), 7.0, Palette.BONE)
	pen.detail(Vector2(-28, -14), Vector2(-14, -18), 2.0, dark)
	pen.detail(Vector2(-22, -6), Vector2(-6, -10), 2.0, dark)


static func _moth(pen: InkPen, frame: int, boss: bool) -> void:
	var col: Color = Palette.BOSS_MOON if boss else Palette.CREATURE_MOTH
	pen.shadow(Vector2(0, 42), 26.0)
	var spread: float = 1.0 if frame % 2 == 0 else 0.82
	for side: float in [-1.0, 1.0]:
		if boss:
			# Long tail streamers from the hind wings.
			pen.path(PackedVector2Array([Vector2(16 * side, 12), Vector2(26 * side, 26), Vector2(22 * side, 40), Vector2(30 * side, 48)]), 6.0, col.darkened(0.15))
		var fore: PackedVector2Array = PackedVector2Array([Vector2(5 * side, -20), Vector2(30 * side * spread, -40), Vector2(48 * side * spread, -32), Vector2(42 * side * spread, -6), Vector2(6 * side, -4)])
		var hind: PackedVector2Array = PackedVector2Array([Vector2(5 * side, -4), Vector2(36 * side * spread, 4), Vector2(30 * side * spread, 22), Vector2(10 * side, 16)])
		if side < 0.0:
			fore.reverse()
			hind.reverse()
		pen.poly(hind, col.darkened(0.12))
		pen.poly(fore, col)
		if boss:
			var c: Vector2 = Vector2(28 * side * spread, -22)
			pen.detail_poly(InkPen.arc_pts(c, 7.0, 7.0, PI * 0.3, PI * 1.7, 8), Palette.MOON)
		else:
			# Plated wings: the armor shows as ridge lines.
			pen.detail(Vector2(10 * side, -14), Vector2(40 * side * spread, -30), 2.0, Color(Palette.INK_LINE, 0.6))
			pen.detail(Vector2(10 * side, -9), Vector2(40 * side * spread, -12), 2.0, Color(Palette.INK_LINE, 0.6))
	pen.ellipse(Vector2(0, -2), 8.0, 20.0, col.darkened(0.3))
	pen.circle(Vector2(0, -24), 8.0, col.darkened(0.3))
	for side: float in [-1.0, 1.0]:
		pen.path(PackedVector2Array([Vector2(3 * side, -30), Vector2(10 * side, -42), Vector2(20 * side, -48)]), 3.0, col.darkened(0.3))
		for k: int in 3:
			var p: Vector2 = Vector2(3 * side, -30).lerp(Vector2(20 * side, -48), float(k + 1) / 4.0)
			pen.detail(p, p + Vector2(4 * side, 4), 1.6, col.darkened(0.3))
	pen.eye(Vector2(-4, -25), 3.2)
	pen.eye(Vector2(4, -25), 3.2)


static func _grumblesack(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 42.0)
	var b: float = _bob(frame, 3.0)
	_feet(pen, [-18.0, 18.0], Palette.BOSS_SACK.darkened(0.3), frame, 11.0)
	# A lumpy sack, wide below and tied at the neck.
	var body: PackedVector2Array = PackedVector2Array()
	for i: int in 28:
		var a: float = TAU * float(i) / 28.0
		var r: float = 1.0 + 0.05 * sin(a * 5.0)
		var p: Vector2 = Vector2(cos(a) * 42.0 * r, sin(a) * 32.0 * r)
		if p.y < 0.0:
			p.x *= 1.0 + p.y / 50.0
			p.y *= 1.35
		body.append(p + Vector2(0, 6 + b))
	pen.poly(body, Palette.BOSS_SACK)
	pen.poly(PackedVector2Array([Vector2(-8, -34 + b), Vector2(8, -34 + b), Vector2(18, -50 + b), Vector2(6, -44 + b), Vector2(0, -52 + b), Vector2(-6, -44 + b), Vector2(-18, -50 + b)]), Palette.BOSS_SACK.darkened(0.15))
	pen.box(-10, -38 + b, 10, -31 + b, Palette.TIMBER)
	pen.detail_poly(PackedVector2Array([Vector2(-30, 14 + b), Vector2(-16, 12 + b), Vector2(-17, 26 + b), Vector2(-31, 26 + b)]), Palette.BOSS_SACK.darkened(0.2))
	pen.eye(Vector2(2, -4 + b), 6.5)
	pen.eye(Vector2(20, -4 + b), 6.0)
	pen.detail(Vector2(-6, -16 + b), Vector2(8, -11 + b), 3.0, Palette.INK_LINE)
	pen.detail(Vector2(28, -16 + b), Vector2(15, -11 + b), 3.0, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(Vector2(12, 14 + b), 7.0, 4.0, PI + 0.4, TAU - 0.4, 6), 2.4, Palette.INK_LINE)


static func _old_tusk(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-4, 37), 46.0)
	var dark: Color = Palette.BOSS_TUSK.darkened(0.3)
	for i: int in 4:
		var x: float = -36.0 + float(i) * 18.0
		var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.box(x - 7.0, 16 + lift, x + 7.0, 34 + lift, dark)
	pen.poly(_fuzzy(Vector2(-12, 0), 38.0, 30.0, 26, 4.5), Palette.BOSS_TUSK)
	pen.poly(PackedVector2Array([Vector2(14, -12), Vector2(34, -6), Vector2(42, 12), Vector2(30, 20), Vector2(16, 16)]), Palette.BOSS_TUSK)
	pen.eye(Vector2(26, -2), 4.0)
	# Two long tusks curving up from the snout, clear of the head.
	for k: int in 2:
		var o: Vector2 = Vector2(-8.0 * float(k), 3.0 * float(k))
		var pts: PackedVector2Array = PackedVector2Array([Vector2(34, 16) + o, Vector2(44, 12) + o, Vector2(50, -2) + o, Vector2(47, -22) + o])
		pen.path(pts, 7.0 - float(k), Palette.BONE)
	pen.detail(Vector2(-38, -18), Vector2(-24, -26), 2.4, dark)
	pen.detail(Vector2(-22, -22), Vector2(-8, -28), 2.4, dark)


# Expansion towers (docs/art/EXPANSION_LOOK.md 2). Local units as above.

## A cottage whose whole roof is a great tangle of thorny bramble, with canes
## drooping to the ground on both sides: a wide, bristly crown over a small
## house. Tier 3 replaces the tangle: wilder and wider (Wild Bramble), or a
## holly bush crowned with holly leaves and berries (Holly Crown).
static func _bramble_cottage(pen: InkPen, spec: int) -> void:
	var cane: Color = Palette.ROOF_MOSS.darkened(0.3)
	var reach: float = 48.0 if spec == 0 else 46.0
	if spec != 1:
		for side: float in [-1.0, 1.0]:
			var pts: PackedVector2Array = PackedVector2Array([Vector2(26 * side, -42), Vector2(reach * side, -28), Vector2((reach - 1.0) * side, -12), Vector2((reach - 7.0) * side, 0)])
			pen.path(pts, 4.0, cane)
			for k: int in 3:
				var p: Vector2 = pts[k].lerp(pts[k + 1], 0.5)
				pen.detail_poly(PackedVector2Array([p + Vector2(-2, 0), p + Vector2(2, 0), p + Vector2(4 * side, -4)]), Palette.PLASTER_SHADE)
	pen.box(-20, -32, 20, 0, Palette.PLASTER)
	pen.detail(Vector2(-20, -16), Vector2(20, -16), 1.6, Palette.TIMBER)
	pen.door(Vector2(-8, 0), 6.0, 17.0, Palette.TIMBER)
	pen.window(3, -27, 14, -17)
	if spec == 0:
		# Wild Bramble: a wider, spikier tangle with canes looping over the top.
		for side: float in [-1.0, 1.0]:
			pen.path(PackedVector2Array([Vector2(8 * side, -78), Vector2(16 * side, -92), Vector2(32 * side, -93), Vector2(38 * side, -83), Vector2(30 * side, -76)]), 4.0, cane)
		_tangle(pen, Vector2(0, -64), 24.0, 6.5)
		_tangle(pen, Vector2(-27, -46), 21.0, 6.5)
		_tangle(pen, Vector2(27, -46), 21.0, 6.5)
	elif spec == 1:
		# Holly Crown: a rounder holly bush with a crown of spiky leaves.
		for i: int in 5:
			var a: float = deg_to_rad(-150.0 + 30.0 * float(i))
			_holly_leaf(pen, Vector2(0, -62), a, 28.0, 7.0)
		pen.ellipse(Vector2(0, -50), 30.0, 20.0, Palette.HOLLY)
		pen.ellipse(Vector2(-24, -38), 16.0, 12.0, Palette.HOLLY)
		pen.ellipse(Vector2(24, -38), 16.0, 12.0, Palette.HOLLY)
		for p: Vector2 in [Vector2(-5, -66), Vector2(5, -66), Vector2(0, -73)]:
			pen.circle(p, 5.0, Palette.JAM)
		pen.detail_circle(Vector2(-6, -67), 1.6, Palette.LANTERN_CORE)
		for p: Vector2 in [Vector2(-16, -50), Vector2(12, -44), Vector2(26, -40), Vector2(-28, -38)]:
			pen.detail_circle(p, 2.6, Palette.JAM)
	else:
		_tangle(pen, Vector2(0, -60), 22.0, 4.5)
		_tangle(pen, Vector2(-24, -44), 19.0, 4.5)
		_tangle(pen, Vector2(24, -44), 19.0, 4.5)


static func _tangle(pen: InkPen, c: Vector2, r: float, depth: float) -> void:
	pen.poly(_fuzzy(c, r, r * 0.92, 24, depth), Palette.ROOF_MOSS)
	pen.detail_path(InkPen.arc_pts(c + Vector2(-2, 2), r * 0.6, r * 0.5, PI * 0.9, PI * 1.9, 8), 1.6, Palette.ROOF_MOSS.darkened(0.3))
	pen.detail_path(InkPen.arc_pts(c + Vector2(3, -1), r * 0.45, r * 0.4, 0.2, PI * 1.1, 8), 1.6, Palette.ROOF_MOSS.darkened(0.3))
	for k: int in 3:
		var a: float = 1.1 + 1.9 * float(k)
		var p: Vector2 = c + Vector2(cos(a), sin(a)) * r * 0.55
		pen.detail_circle(p, r * 0.13, Palette.JAM if k != 1 else Palette.PLASTER)


static func _holly_leaf(pen: InkPen, base: Vector2, angle: float, length: float, width: float) -> void:
	var l: float = length
	var w: float = width
	var local: Array[Vector2] = [
		Vector2(0, 0), Vector2(l * 0.2, -w * 0.95), Vector2(l * 0.35, -w * 0.55), Vector2(l * 0.5, -w * 1.15),
		Vector2(l * 0.65, -w * 0.55), Vector2(l * 0.8, -w * 0.95), Vector2(l, 0), Vector2(l * 0.8, w * 0.95),
		Vector2(l * 0.65, w * 0.55), Vector2(l * 0.5, w * 1.15), Vector2(l * 0.35, w * 0.55), Vector2(l * 0.2, w * 0.95)]
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in local:
		pts.append(base + p.rotated(angle))
	pen.poly(pts, Palette.HOLLY.lightened(0.08))
	pen.detail(base, base + Vector2(l * 0.9, 0).rotated(angle), 1.4, Palette.HOLLY.darkened(0.35))


## A straw scarecrow standing on its post behind a small hut, arms spread in a
## patched coat, a lantern hanging from one hand: a cross over a house. Tier 3
## replaces the figure: taller with a wide hat (Tall Scarecrow), or with a
## crow on each arm, one flapping (Crow Keeper).
static func _scarecrow(pen: InkPen, spec: int) -> void:
	var y: float = -2.0 if spec == 0 else 0.0
	var coat: Color = Palette.ROOF_PLUM
	pen.stroke(Vector2(0, -30), Vector2(0, -60 + y), 5.0, Palette.TIMBER)
	pen.box(-30, -24, 30, 0, Palette.PLASTER)
	pen.detail(Vector2(-30, -12), Vector2(30, -12), 1.6, Palette.TIMBER)
	pen.door(Vector2(-13, 0), 6.0, 16.0, Palette.TIMBER)
	pen.window(6, -20, 17, -11)
	pen.poly(PackedVector2Array([Vector2(-36, -22), Vector2(36, -22), Vector2(0, -42)]), Palette.ROOF_CLAY)
	for side: float in [-1.0, 1.0]:
		var sleeve: PackedVector2Array = PackedVector2Array([Vector2(4 * side, -66 + y), Vector2(38 * side, -62 + y), Vector2(38 * side, -52 + y), Vector2(4 * side, -55 + y)])
		if side < 0.0:
			sleeve.reverse()
		pen.poly(sleeve, coat)
		var cuff: PackedVector2Array = PackedVector2Array([Vector2(37 * side, -63 + y), Vector2(47 * side, -64 + y), Vector2(44 * side, -58 + y), Vector2(48 * side, -53 + y), Vector2(37 * side, -51 + y)])
		if side < 0.0:
			cuff.reverse()
		pen.poly(cuff, Palette.THATCH)
	pen.poly(PackedVector2Array([Vector2(-12, -67 + y), Vector2(12, -67 + y), Vector2(15, -41 + y), Vector2(-15, -41 + y)]), coat)
	pen.detail_poly(PackedVector2Array([Vector2(-8, -56 + y), Vector2(0, -56 + y), Vector2(0, -48 + y), Vector2(-8, -48 + y)]), Palette.HONEY)
	pen.detail(Vector2(-15, -44 + y), Vector2(15, -44 + y), 2.0, Palette.THATCH)
	pen.circle(Vector2(0, -75 + y), 9.0, Palette.PLASTER_SHADE)
	pen.detail_circle(Vector2(-3, -76 + y), 1.6, Palette.INK_LINE)
	pen.detail_circle(Vector2(4, -76 + y), 1.6, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(Vector2(0, -73 + y), 4.0, 2.5, 0.3, PI - 0.3, 6), 1.2, Palette.INK_LINE)
	var brim: float = 30.0 if spec == 0 else 20.0
	var crown: float = 12.0 if spec == 0 else 10.0
	pen.poly(PackedVector2Array([Vector2(-9, -82 + y), Vector2(9, -82 + y), Vector2(7, -82 - crown + y), Vector2(-6, -84 - crown + y)]), Palette.WOOD)
	pen.ellipse(Vector2(0, -82 + y), brim, 4.5, Palette.WOOD)
	pen.detail(Vector2(-8, -86 + y), Vector2(8, -86 + y), 2.4, Palette.HONEY)
	pen.stroke(Vector2(42, -52 + y), Vector2(42, -46 + y), 1.5, Palette.TIMBER, false)
	pen.lantern(Vector2(42, -40 + y), 5.0)
	if spec == 1:
		# Crow Keeper: a crow on each arm; the right one flaps.
		for side: float in [-1.0, 1.0]:
			var c: Vector2 = Vector2(28 * side, -69 + y)
			pen.poly(PackedVector2Array([c + Vector2(-9 * side, 1), c + Vector2(-15 * side, 4), c + Vector2(-8 * side, -2)]), Palette.CROW)
			pen.ellipse(c, 8.0, 5.5, Palette.CROW)
			pen.circle(c + Vector2(6 * side, -5), 4.5, Palette.CROW)
			pen.poly(PackedVector2Array([c + Vector2(9 * side, -6), c + Vector2(15 * side, -4), c + Vector2(9 * side, -3)]), Palette.HONEY)
			pen.detail_circle(c + Vector2(7 * side, -6), 1.2, Palette.LANTERN_CORE)
			if side > 0.0:
				pen.poly(PackedVector2Array([c + Vector2(-4, -3), c + Vector2(-2, -18), c + Vector2(6, -12), c + Vector2(4, -3)]), Palette.CROW)


## A wide wall of snow bricks with round merlons, a glowing door and a flag,
## and a big snowball resting in the gap on top. Tier 3 replaces the snowball:
## one huge snowball (Big Snowball), or a stack of six small ones (Flurry).
static func _snow_fort(pen: InkPen, spec: int) -> void:
	pen.stroke(Vector2(-34, -36), Vector2(-34, -82), 3.0, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(-34, -82), Vector2(-10, -76), Vector2(-34, -68)]), Palette.ROOF_CLAY)
	if spec == 0:
		_snowball(pen, Vector2(0, -50), 22.0)
	elif spec == 1:
		for p: Vector2 in [Vector2(-15, -37), Vector2(0, -37), Vector2(15, -37), Vector2(-7.5, -50), Vector2(7.5, -50), Vector2(0, -63)]:
			_snowball(pen, p, 7.5)
	else:
		_snowball(pen, Vector2(0, -42), 14.0)
	pen.box(-40, -30, 40, 0, Palette.SNOW_WARM)
	for x: float in [-34.0, -18.0, 18.0, 34.0]:
		pen.poly(_round_top(x, -30.0, 7.0, 10.0), Palette.SNOW_WARM)
	for row: int in 2:
		var yy: float = -10.0 - float(row) * 10.0
		pen.detail(Vector2(-38, yy), Vector2(38, yy), 1.4, Palette.SNOW_WARM_SHADE)
		for k: int in 5:
			var xx: float = -32.0 + float(k) * 16.0 + (8.0 if row == 1 else 0.0)
			pen.detail(Vector2(xx, yy), Vector2(xx, yy + 10.0), 1.4, Palette.SNOW_WARM_SHADE)
	pen.glow(Vector2(0, -8), 20.0, Palette.GLOW, 1.2)
	pen.door(Vector2(0, 0), 9.0, 20.0, Palette.LANTERN)
	pen.detail(Vector2(0, -18), Vector2(0, 0), 1.6, Palette.TIMBER)


static func _snowball(pen: InkPen, c: Vector2, r: float) -> void:
	pen.circle(c, r, Palette.SNOW_WARM)
	pen.detail_path(InkPen.arc_pts(c, r * 0.6, r * 0.6, PI * 0.2, PI * 1.1, 8), 1.6, Palette.SNOW_WARM_SHADE)
	pen.detail_circle(c + Vector2(-r * 0.35, -r * 0.4), r * 0.18, Color.WHITE)


static func _round_top(x: float, base: float, half: float, h: float) -> PackedVector2Array:
	var pts: PackedVector2Array = InkPen.arc_pts(Vector2(x, base - h + half), half, half, PI, TAU, 8)
	pts.append(Vector2(x + half, base))
	pts.append(Vector2(x - half, base))
	return pts


## A lamplighter's booth with a tall post that curls over at the top, a big
## lantern hanging from the curl and two small cream moths in its light: a
## question mark over a hut. Tier 3 replaces the curl and lantern: one big
## lantern standing on a straight post (Beacon Lantern), or a string of three
## small lanterns draped from the curl to a short post (Lantern Garland).
static func _moth_lantern(pen: InkPen, spec: int) -> void:
	if spec == 0:
		pen.stroke(Vector2(8, -32), Vector2(8, -70), 6.0, Palette.TIMBER)
		# Centered a little below the lantern and kept small enough that the
		# whole glow stays under MapAtlas.TOWER_REACH (tests/render/tower_extent.gd).
		pen.glow(Vector2(8, -72), 29.0, Palette.GLOW, 1.6)
		pen.box(-6, -70, 22, -66, Palette.TIMBER)
		pen.box(-3, -88, 19, -70, Palette.LANTERN)
		pen.detail_circle(Vector2(8, -79), 6.0, Palette.LANTERN_CORE)
		pen.detail(Vector2(8, -87), Vector2(8, -71), 1.6, Palette.TIMBER)
		pen.poly(PackedVector2Array([Vector2(-7, -88), Vector2(23, -88), Vector2(8, -97)]), Palette.ROOF_SLATE)
	else:
		pen.stroke(Vector2(8, -32), Vector2(8, -80), 5.0, Palette.TIMBER)
		pen.path(InkPen.arc_pts(Vector2(19, -80), 11.0, 11.0, PI, TAU, 10), 5.0, Palette.TIMBER)
		if spec == 1:
			pen.stroke(Vector2(46, 0), Vector2(46, -40), 4.0, Palette.TIMBER)
			var rope: PackedVector2Array = PackedVector2Array([Vector2(30, -80), Vector2(31, -66), Vector2(36, -54), Vector2(42, -46), Vector2(46, -40)])
			pen.path(rope, 1.6, Palette.TIMBER, false)
			for c: Vector2 in [Vector2(30, -70), Vector2(35, -52), Vector2(44, -34)]:
				pen.lantern(c + Vector2(0, 6), 4.2)
		else:
			pen.stroke(Vector2(30, -80), Vector2(30, -74), 2.0, Palette.TIMBER, false)
			pen.lantern(Vector2(30, -61), 7.0, 1.3)
			for m: Vector2 in [Vector2(18, -64), Vector2(42, -72)]:
				pen.detail_poly(PackedVector2Array([m, m + Vector2(-4, -3), m + Vector2(-4, 2)]), Palette.LANTERN_CORE)
				pen.detail_poly(PackedVector2Array([m, m + Vector2(4, -3), m + Vector2(4, 2)]), Palette.LANTERN_CORE)
	pen.box(-24, -32, 12, 0, Palette.PLASTER)
	pen.detail(Vector2(-24, -16), Vector2(12, -16), 1.6, Palette.TIMBER)
	pen.door(Vector2(2, 0), 5.0, 15.0, Palette.TIMBER)
	pen.window(-18, -26, -8, -17)
	pen.poly(PackedVector2Array([Vector2(-30, -30), Vector2(18, -30), Vector2(-6, -48)]), Palette.ROOF_SLATE)


# Expansion creatures. Local units as for the creatures above.

## A walking flower bud: round below, pointed and curled at the tip, a frill
## of leaves around its middle, moss on its lower half.
static func _mossbud(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 26.0)
	var b: float = _bob(frame, 3.0)
	_feet(pen, [-10.0, 10.0], Palette.CREATURE_MOSS.darkened(0.3), frame, 7.0)
	var body: PackedVector2Array = PackedVector2Array()
	for i: int in 33:
		var a: float = TAU * float(i) / 32.0
		var s: float = sin(a)
		var y: float = s * (20.0 if s > 0.0 else 30.0 + 14.0 * pow(absf(s), 8.0))
		var x: float = cos(a) * 23.0 * (1.0 - (0.25 * pow(absf(s), 2.0) if s < 0.0 else 0.0))
		body.append(Vector2(x, 14.0 + y + b))
	body.remove_at(body.size() - 1)
	for side: float in [-1.0, 1.0]:
		_leaf(pen, Vector2(10 * side, 10 + b), Vector2(36 * side, -2 + b), 9.0, Palette.ROOF_MOSS.darkened(0.05).lerp(Palette.CREATURE_MOSS, 0.6))
	pen.poly(body, Palette.CREATURE_MOSS)
	pen.detail_poly(PackedVector2Array([Vector2(-12, -6 + b), Vector2(0, -26 + b), Vector2(12, -6 + b), Vector2(0, 0 + b)]), Palette.CREATURE_MOSS_BUD)
	pen.path(PackedVector2Array([Vector2(1, -28 + b), Vector2(6, -36 + b), Vector2(12, -34 + b)]), 3.0, Palette.CREATURE_MOSS)
	for p: Vector2 in [Vector2(-14, 22), Vector2(-4, 28), Vector2(10, 26), Vector2(-18, 12)]:
		pen.detail_circle(p + Vector2(0, b), 3.2, Palette.CREATURE_MOSS.darkened(0.2))
	pen.eye(Vector2(4, 10 + b), 5.0)
	pen.eye(Vector2(15, 10 + b), 4.5)


static func _leaf(pen: InkPen, base: Vector2, tip: Vector2, width: float, c: Color) -> void:
	var d: Vector2 = (tip - base)
	var n: Vector2 = Vector2(-d.y, d.x).normalized() * width
	pen.poly(PackedVector2Array([base, base + d * 0.5 + n, tip, base + d * 0.5 - n * 0.6]), c)
	pen.detail(base, tip, 1.2, c.darkened(0.3))


## A small bean of a creature with a tall curl of mist rising from its head.
## The curl is its shape; the same curl, small, marks the creatures it hides.
static func _mistwisp(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = _bob(frame, 3.0)
	var sway: float = 2.0 if frame >= 2 else -2.0
	_feet(pen, [-8.0, 8.0], Palette.CREATURE_MIST.darkened(0.25), frame, 6.0)
	pen.ellipse(Vector2(0, 19 + b), 18.0, 15.0, Palette.CREATURE_MIST)
	var curl: PackedVector2Array = PackedVector2Array([Vector2(-1, 6 + b), Vector2(-6, -6 + b)])
	var hub: Vector2 = Vector2(5 + sway, -22 + b)
	for i: int in 15:
		var t: float = float(i) / 14.0
		var a: float = PI * 0.95 + t * PI * 1.75
		curl.append(hub + Vector2(cos(a), sin(a)) * lerpf(13.0, 4.5, t))
	pen.path(curl.slice(0, 9), 10.0, Palette.CREATURE_MIST_CURL)
	pen.path(curl.slice(8), 6.5, Palette.CREATURE_MIST_CURL)
	pen.eye(Vector2(4, 17 + b), 5.0)
	pen.eye(Vector2(14, 17 + b), 4.4)


## A plump creature with a fan of five shimmering feathers raised behind it,
## each tipped with a round gleam.
static func _gleamer(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 30.0)
	var b: float = _bob(frame, 3.0)
	var pivot: Vector2 = Vector2(-8, 6 + b)
	var spread: float = 0.0 if frame % 2 == 0 else 0.05
	for i: int in 5:
		var a: float = deg_to_rad(195.0 + 27.0 * float(i)) + spread * (float(i) - 2.0)
		var tip: Vector2 = pivot + Vector2(cos(a), sin(a)) * 34.0
		pen.stroke(pivot, tip, 4.5, Palette.CREATURE_GLEAM_FAN)
		pen.glow(tip, 12.0, Palette.BUBBLE, 0.7)
		pen.circle(tip, 7.5, Palette.CREATURE_GLEAM_FAN)
		pen.detail_circle(tip, 3.6, Palette.BUBBLE)
	_feet(pen, [-11.0, 11.0], Palette.CREATURE_GLEAM.darkened(0.25), frame, 8.0)
	pen.ellipse(Vector2(2, 15 + b), 26.0, 21.0, Palette.CREATURE_GLEAM)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(4, 22 + b), 15.0, 8.0, 12), Palette.CREATURE_GLEAM.lightened(0.3))
	pen.eye(Vector2(10, 9 + b), 5.5)
	pen.eye(Vector2(22, 9 + b), 5.0)
	pen.star(Vector2(-30, -26 + b), 4.0, Palette.SPARKLE)


## A round creature in a long floppy nightcap that bends back, a pompom on
## its tip. Its eyes are half shut.
static func _sleepyhead(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 28.0)
	var b: float = _bob(frame, 2.0)
	_feet(pen, [-11.0, 11.0], Palette.CREATURE_SLEEPY.darkened(0.25), frame, 8.5)
	pen.ellipse(Vector2(0, 12 + b), 26.0, 23.0, Palette.CREATURE_SLEEPY)
	var cap: PackedVector2Array = PackedVector2Array([Vector2(-22, -2 + b), Vector2(20, -5 + b), Vector2(12, -24 + b), Vector2(0, -36 + b), Vector2(-14, -40 + b), Vector2(-28, -34 + b), Vector2(-36, -22 + b), Vector2(-27, -25 + b), Vector2(-15, -26 + b), Vector2(-12, -14 + b)])
	pen.poly(cap, Palette.CREATURE_SLEEPY_CAP)
	pen.detail(Vector2(4, -26 + b), Vector2(-8, -14 + b), 2.4, Palette.CREATURE_SLEEPY_CAP.darkened(0.15))
	pen.poly(PackedVector2Array([Vector2(-25, -7 + b), Vector2(23, -10 + b), Vector2(23, -1 + b), Vector2(-25, 2 + b)]), Palette.CREATURE_SLEEPY_CAP.lightened(0.2))
	pen.circle(Vector2(-36, -17 + b), 7.0, Palette.FLOUR)
	for e: Vector2 in [Vector2(4, 10), Vector2(16, 10)]:
		pen.ellipse(e + Vector2(0, b), 5.0, 5.5, Palette.EYE)
		pen.detail_circle(e + Vector2(1.5, 2 + b), 2.4, Palette.INK_LINE)
		pen.detail_poly(InkPen.arc_pts(e + Vector2(0, b), 6.0, 6.0, PI, TAU, 8), Palette.CREATURE_SLEEPY.darkened(0.15))
		pen.detail(e + Vector2(-6, b), e + Vector2(6, b), 1.6, Palette.INK_LINE)


## A little creature running on top of a snowball it rolls along. The render
## scales the whole drawing up to 1.5 times as it grows.
static func _snowroller(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 26.0)
	var r: float = 21.0
	var bc: Vector2 = Vector2(0, 36 - r)
	for p: Vector3 in [Vector3(-26, 30, 6.0), Vector3(-36, 32, 4.5), Vector3(-44, 33, 3.0)]:
		pen.circle(Vector2(p.x, p.y), p.z, Palette.CREATURE_SNOWBALL)
	pen.circle(bc, r, Palette.CREATURE_SNOWBALL)
	var turn: float = float(frame) * 0.6
	for k: int in 3:
		var a: float = turn + TAU * float(k) / 3.0
		pen.detail_path(InkPen.arc_pts(bc, r * 0.62, r * 0.62, a, a + 1.2, 6), 1.8, Palette.CREATURE_SNOWBALL.darkened(0.15))
	var top: float = bc.y - r
	var lean: float = 3.0 if frame % 2 == 0 else 1.0
	pen.ellipse(Vector2(-5, top - 1), 4.5, 3.0, Palette.CREATURE_ROLLER.darkened(0.25))
	pen.ellipse(Vector2(6, top), 4.5, 3.0, Palette.CREATURE_ROLLER.darkened(0.25))
	pen.path(PackedVector2Array([Vector2(-8, top - 12), Vector2(-16, top - 10), Vector2(-20, top - 16)]), 3.0, Palette.CREATURE_ROLLER)
	pen.stroke(Vector2(-4 + lean, top - 14), Vector2(-27, top - 18), 3.5, Palette.CREATURE_ROLLER)
	pen.stroke(Vector2(6 + lean, top - 14), Vector2(29, top - 20), 3.5, Palette.CREATURE_ROLLER)
	pen.circle(Vector2(-27, top - 18), 3.8, Palette.CREATURE_ROLLER.lightened(0.25))
	pen.circle(Vector2(29, top - 20), 3.8, Palette.CREATURE_ROLLER.lightened(0.25))
	pen.circle(Vector2(-4 + lean, top - 24), 4.5, Palette.CREATURE_ROLLER)
	pen.circle(Vector2(9 + lean, top - 25), 4.5, Palette.CREATURE_ROLLER)
	pen.ellipse(Vector2(2 + lean, top - 14), 11.0, 10.0, Palette.CREATURE_ROLLER)
	pen.eye(Vector2(7 + lean, top - 16), 3.6)


## A droopy creature with long hanging ears, a thick patched quilt over its
## back trailing to the ground, its mouth open in a big yawn.
static func _yawner(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-6, 37), 40.0)
	var b: float = _bob(frame, 2.0)
	_feet(pen, [-14.0, 10.0], Palette.CREATURE_YAWN.darkened(0.3), frame, 9.0)
	pen.ellipse(Vector2(-2, 18 + b), 26.0, 15.0, Palette.CREATURE_YAWN)
	var quilt: PackedVector2Array = PackedVector2Array([Vector2(14, -8 + b), Vector2(0, -10 + b), Vector2(-20, -2 + b), Vector2(-36, 12 + b), Vector2(-46, 26), Vector2(-49, 35), Vector2(-26, 35), Vector2(-18, 24 + b), Vector2(-4, 14 + b), Vector2(10, 8 + b)])
	for k: int in 4:
		var tx: float = -47.0 + float(k) * 6.5
		pen.poly(PackedVector2Array([Vector2(tx - 2.5, 34), Vector2(tx + 2.5, 34), Vector2(tx, 39)]), Palette.CREATURE_QUILT.darkened(0.15))
	pen.poly(quilt, Palette.CREATURE_QUILT)
	pen.detail_path(PackedVector2Array([Vector2(-6, -18 + b), Vector2(-16, 14 + b)]), 1.6, Palette.FLOUR)
	pen.detail_path(PackedVector2Array([Vector2(-30, -2 + b), Vector2(-36, 30)]), 1.6, Palette.FLOUR)
	pen.detail_path(PackedVector2Array([Vector2(-14, -16 + b), Vector2(-42, 18)]), 1.6, Palette.FLOUR)
	pen.circle(Vector2(24, -10 + b), 14.0, Palette.CREATURE_YAWN)
	for side: float in [-1.0, 1.0]:
		var x: float = 24.0 + 12.0 * side
		var ear: PackedVector2Array = PackedVector2Array([Vector2(x - 4.0 * side, -20 + b), Vector2(x + 4.0 * side, -16 + b), Vector2(x + 5.0 * side, 10 + b), Vector2(x + 0.0 * side, 14 + b), Vector2(x - 3.0 * side, 0 + b)])
		if side < 0.0:
			ear.reverse()
		pen.poly(ear, Palette.CREATURE_YAWN.darkened(0.12))
	pen.detail_poly(InkPen.ellipse_pts(Vector2(27, -3 + b), 5.0, 6.5, 12), Palette.INK_LINE)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(27, 1 + b), 3.0, 2.0, 8), Palette.HEART.darkened(0.2))
	pen.detail_path(InkPen.arc_pts(Vector2(19, -14 + b), 3.5, 2.5, 0.2, PI - 0.2, 5), 1.6, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(Vector2(30, -14 + b), 3.5, 2.5, 0.2, PI - 0.2, 5), 1.6, Palette.INK_LINE)


## A small upright hopper with a big round head, two huge eyes bulging from
## its brow, long feet and a thin tail ending in a sparkle.
static func _blinker(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = -6.0 if frame % 2 == 1 else 0.0
	pen.path(PackedVector2Array([Vector2(-8, 24 + b), Vector2(-24, 22 + b), Vector2(-34, 10 + b), Vector2(-32, -6 + b), Vector2(-26, -12 + b)]), 3.5, Palette.CREATURE_BLINK.darkened(0.15))
	pen.poly(_four_star(Vector2(-24, -20 + b), 10.0), Palette.SPARKLE)
	pen.ellipse(Vector2(-6, 34), 9.0, 3.5, Palette.CREATURE_BLINK.darkened(0.3))
	pen.ellipse(Vector2(10, 34), 9.0, 3.5, Palette.CREATURE_BLINK.darkened(0.3))
	pen.stroke(Vector2(-4, 24 + b), Vector2(-4, 32), 4.0, Palette.CREATURE_BLINK.darkened(0.3))
	pen.stroke(Vector2(10, 24 + b), Vector2(10, 32), 4.0, Palette.CREATURE_BLINK.darkened(0.3))
	pen.ellipse(Vector2(2, 18 + b), 14.0, 13.0, Palette.CREATURE_BLINK)
	pen.circle(Vector2(6, -3 + b), 17.0, Palette.CREATURE_BLINK)
	for e: Vector2 in [Vector2(-1, -15), Vector2(16, -13)]:
		pen.glow(e + Vector2(0, b), 14.0, Palette.EYE, 0.6)
		pen.ellipse(e + Vector2(0, b), 8.5, 9.5, Palette.EYE)
		pen.detail_circle(e + Vector2(2.5, 1 + b), 4.2, Palette.INK_LINE)
		pen.detail_circle(e + Vector2(0.5, -2 + b), 1.4, Palette.EYE)
	pen.detail_path(InkPen.arc_pts(Vector2(10, 4 + b), 4.0, 3.0, 0.3, PI - 0.3, 5), 1.6, Palette.INK_LINE)


## A small owlish creature standing upright: a tall egg of a body, wings
## folded at its sides, a heart-shaped top and a pale round face.
static func _hootling(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = _bob(frame, 2.0)
	for x: float in [-7.0, 7.0]:
		pen.poly(PackedVector2Array([Vector2(x - 6, 36), Vector2(x + 6, 36), Vector2(x, 28)]), Palette.BONE.darkened(0.25))
	pen.poly(PackedVector2Array([Vector2(-6, 26 + b), Vector2(6, 26 + b), Vector2(0, 36 + b)]), Palette.CREATURE_HOOT.darkened(0.2))
	pen.circle(Vector2(-8, -21 + b), 7.5, Palette.CREATURE_HOOT)
	pen.circle(Vector2(8, -21 + b), 7.5, Palette.CREATURE_HOOT)
	pen.ellipse(Vector2(0, 4 + b), 17.0, 29.0, Palette.CREATURE_HOOT)
	for side: float in [-1.0, 1.0]:
		pen.ellipse(Vector2(14 * side, 9 + b), 6.5, 18.0, Palette.CREATURE_HOOT.darkened(0.15))
	var face: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var t: float = TAU * float(i) / 24.0
		face.append(Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * 0.9 + Vector2(0, -8 + b))
	pen.detail_poly(face, Palette.CREATURE_HOOT_FACE)
	pen.eye(Vector2(-5, -10 + b), 5.0)
	pen.eye(Vector2(6, -10 + b), 5.0)
	pen.poly(PackedVector2Array([Vector2(-2, -4 + b), Vector2(3, -4 + b), Vector2(0.5, 2 + b)]), Palette.BONE.darkened(0.15))
	for k: int in 3:
		pen.detail_path(PackedVector2Array([Vector2(-6 + 6 * k, 18 + b), Vector2(-3 + 6 * k, 21 + b), Vector2(0 + 6 * k, 18 + b)]), 1.4, Palette.CREATURE_HOOT.darkened(0.25))


static func _four_star(c: Vector2, r: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var a: float = TAU * float(i) / 8.0 - PI / 2.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.4))
	return pts



# Expansion bosses.

## A big round digger with a pot belly, a pointed snout and two huge spade
## paws held out wide, claws first.
static func _burrowbelly(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 44.0)
	var b: float = _bob(frame, 2.0)
	var dark: Color = Palette.BOSS_BURROW.darkened(0.3)
	_feet(pen, [-16.0, 14.0], dark, frame, 10.0)
	_paw(pen, Vector2(-36, 2 + b), -1.0)
	pen.circle(Vector2(-14, -22 + b), 6.0, Palette.BOSS_BURROW)
	pen.circle(Vector2(8, -24 + b), 6.0, Palette.BOSS_BURROW)
	pen.ellipse(Vector2(-2, 6 + b), 32.0, 29.0, Palette.BOSS_BURROW)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(2, 15 + b), 19.0, 15.0, 16), Palette.BOSS_BURROW.lightened(0.25))
	pen.poly(PackedVector2Array([Vector2(20, -12 + b), Vector2(44, -2 + b), Vector2(42, 5 + b), Vector2(22, 8 + b)]), Palette.BOSS_BURROW.lightened(0.1))
	pen.circle(Vector2(44, 1 + b), 5.0, Palette.BOSS_BURROW_NOSE)
	pen.eye(Vector2(20, -9 + b), 3.6)
	_paw(pen, Vector2(30, 20 + b), 1.0)


static func _paw(pen: InkPen, c: Vector2, side: float) -> void:
	for k: int in 3:
		var a: float = deg_to_rad(-35.0 + 35.0 * float(k))
		var d: Vector2 = Vector2(cos(a) * side, sin(a))
		var base: Vector2 = c + d * 9.0
		pen.poly(PackedVector2Array([base + Vector2(-d.y, d.x) * 3.5, base + d * 11.0, base - Vector2(-d.y, d.x) * 3.5]), Palette.BONE)
	pen.ellipse(c, 12.0, 11.0, Palette.BOSS_BURROW.darkened(0.1))


## A walking haystack with two twisted straw arms raised high, two glowing
## eyes peeking under a straw fringe, and a small sheaf of seed heads on top
## (its dazzle, like the Gleamer's fan).
static func _old_hayrick(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 38.0)
	var b: float = _bob(frame, 2.0)
	var wave: float = 3.0 if frame % 2 == 0 else -3.0
	_feet(pen, [-11.0, 11.0], Palette.BOSS_HAY_DARK.darkened(0.25), frame, 9.0)
	for side: float in [-1.0, 1.0]:
		var hand: Vector2 = Vector2(42 * side, -32 + b + wave * side)
		pen.path(PackedVector2Array([Vector2(22 * side, -2 + b), Vector2(34 * side, -12 + b), hand]), 6.0, Palette.BOSS_HAY_DARK)
		pen.poly(_fuzzy(hand + Vector2(2 * side, -4), 8.0, 7.0, 12, 3.0), Palette.BOSS_HAY)
	for i: int in 3:
		var ang: float = deg_to_rad(-90.0 + 22.0 * (float(i) - 1.0))
		var root: Vector2 = Vector2(0, -24 + b)
		var tip: Vector2 = root + Vector2(cos(ang), sin(ang)) * 18.0
		pen.stroke(root, tip, 2.6, Palette.BOSS_HAY_DARK)
		pen.rotate_about(tip, ang + PI / 2.0)
		pen.ellipse(tip, 3.4, 6.5, Palette.BOSS_HAY)
		pen.unrotate()
		pen.glow(tip, 8.0, Palette.BUBBLE, 0.6)
	var hay: PackedVector2Array = PackedVector2Array()
	for i: int in 9:
		hay.append(Vector2(-29.0 + float(i) * 7.25, (31.0 if i % 2 == 0 else 26.0) + b))
	for p: Vector2 in [Vector2(29, 16), Vector2(31, 4), Vector2(27, -4), Vector2(28, -10), Vector2(18, -20), Vector2(6, -27), Vector2(-6, -27), Vector2(-18, -20), Vector2(-28, -10), Vector2(-27, -4), Vector2(-31, 4), Vector2(-29, 16)]:
		hay.append(p + Vector2(0, b))
	pen.poly(hay, Palette.BOSS_HAY)
	for k: int in 6:
		var x: float = -22.0 + float(k) * 9.0
		pen.detail(Vector2(x, 26 + b), Vector2(x * 0.7, 8 + b), 1.4, Palette.BOSS_HAY_DARK)
	pen.detail(Vector2(-29, 14 + b), Vector2(29, 14 + b), 2.4, Palette.BOSS_HAY_DARK)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(2, -4 + b), 17.0, 8.0, 14), Palette.BOSS_HAY_DARK)
	pen.eye(Vector2(-5, -4 + b), 4.6)
	pen.eye(Vector2(9, -4 + b), 4.6)
	for k: int in 7:
		var x: float = -16.0 + float(k) * 5.5
		pen.detail(Vector2(x, -18 + b), Vector2(x + 1.0, -9 + b), 1.6, Palette.BOSS_HAY.darkened(0.08))


## A huge, slow, droopy-eared beast walking low, a big snowball riding on
## its back like a snail's shell. The render scales it up to 1.5 times as it
## grows.
static func _snowsnore(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 46.0)
	var dark: Color = Palette.BOSS_SNORE.darkened(0.3)
	for i: int in 4:
		var x: float = -28.0 + float(i) * 17.0
		var lift: float = -3.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.box(x - 6.0, 26 + lift, x + 6.0, 35 + lift, dark)
	pen.poly(_fuzzy(Vector2(0, 21), 40.0, 13.0, 26, 3.0), Palette.BOSS_SNORE)
	pen.circle(Vector2(-18, -6), 23.0, Palette.CREATURE_SNOWBALL)
	pen.detail_path(InkPen.arc_pts(Vector2(-18, -6), 14.0, 14.0, 0.4 + float(frame) * 0.4, 2.2 + float(frame) * 0.4, 8), 2.0, Palette.CREATURE_SNOWBALL.darkened(0.15))
	pen.detail_path(InkPen.arc_pts(Vector2(-18, -6), 7.0, 7.0, 3.2, 5.0, 6), 2.0, Palette.CREATURE_SNOWBALL.darkened(0.15))
	pen.circle(Vector2(34, 14), 13.0, Palette.BOSS_SNORE)
	for side: float in [-1.0, 1.0]:
		var ex: float = 34.0 + 11.0 * side
		var ear: PackedVector2Array = PackedVector2Array([Vector2(ex - 3.0 * side, 4), Vector2(ex + 4.0 * side, 6), Vector2(ex + 5.0 * side, 26), Vector2(ex + 1.0 * side, 31), Vector2(ex - 2.0 * side, 18)])
		if side < 0.0:
			ear.reverse()
		pen.poly(ear, dark)
	pen.detail_path(InkPen.arc_pts(Vector2(30, 11), 3.0, 2.2, 0.2, PI - 0.2, 5), 1.8, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(Vector2(38, 11), 3.0, 2.2, 0.2, PI - 0.2, 5), 1.8, Palette.INK_LINE)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(36, 20), 3.6, 2.8, 10), Palette.INK_LINE)
	for x: float in [-6.0, 2.0]:
		pen.detail_poly(PackedVector2Array([Vector2(x - 2.5, 8), Vector2(x + 2.5, 8), Vector2(x, 14)]), Palette.BUBBLE)


## A huge, low, squat toad: two tall eye bumps on top, big folded haunches,
## and glowing spots on its back.
static func _glimmertoad(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 48.0)
	var b: float = -4.0 if frame % 2 == 1 else 0.0
	var dark: Color = Palette.BOSS_TOAD.darkened(0.25)
	pen.ellipse(Vector2(-36, 24 + b), 15.0, 11.0, dark)
	pen.ellipse(Vector2(26, 32), 9.0, 4.0, dark)
	pen.ellipse(Vector2(-6, 18 + b), 44.0, 17.0, Palette.BOSS_TOAD)
	pen.ellipse(Vector2(26, 13 + b), 20.0, 13.0, Palette.BOSS_TOAD)
	pen.circle(Vector2(16, -2 + b), 10.0, Palette.BOSS_TOAD)
	pen.circle(Vector2(35, 0 + b), 9.0, Palette.BOSS_TOAD)
	pen.eye(Vector2(17, -3 + b), 5.0)
	pen.eye(Vector2(36, -1 + b), 4.6)
	pen.detail_path(InkPen.arc_pts(Vector2(30, 11 + b), 15.0, 7.0, 0.2, 1.4, 8), 2.0, Palette.INK_LINE)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(26, 23 + b), 13.0, 5.0, 12), Palette.BOSS_TOAD.lightened(0.25))
	for p: Vector2 in [Vector2(-28, 10), Vector2(-12, 6), Vector2(-34, 20), Vector2(2, 10), Vector2(-18, 18)]:
		pen.glow(p + Vector2(0, b), 9.0, Palette.BOSS_TOAD_SPOT, 0.9)
		pen.detail_circle(p + Vector2(0, b), 3.6, Palette.BOSS_TOAD_SPOT)


# Region 9, Copper Gorge (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A big round glass jar of fireflies with a lid and a wire bail, standing on
## a wide plank crate: a light bulb on a box. Tier 3 replaces the jar: three
## jars side by side on a shelf, the middle one biggest (Firefly Swarm), or one
## tall long-necked jar with a spark on its tip (Far Flicker). The crate is
## wider than any jar, so the tower never reads as a tall narrow tower.
static func _firefly_jar(pen: InkPen, spec: int) -> void:
	pen.box(-42, -12, 42, 0, Palette.WOOD)
	for x: float in [-34.0, 34.0]:
		pen.detail(Vector2(x, -9), Vector2(x, -3), 1.6, Palette.TIMBER)
	pen.detail(Vector2(-31, -9), Vector2(31, -3), 1.4, Palette.TIMBER)
	if spec == 0:
		# The shelf reaches past the crate, so the small jars stand out wide.
		pen.box(-5, -24, 5, -12, Palette.TIMBER)
		pen.box(-51, -30, 51, -24, Palette.TIMBER)
		_jar(pen, Vector2(-39, -43), 12.0, 0.0)
		_jar(pen, Vector2(39, -43), 12.0, 0.0)
		_jar(pen, Vector2(0, -52), 21.0, 0.0)
	elif spec == 1:
		pen.box(-5, -22, 5, -12, Palette.TIMBER)
		_jar(pen, Vector2(0, -43), 20.0, 14.0)
		pen.glow(Vector2(0, -92), 8.0, Palette.GLOW, 1.0)
		pen.star(Vector2(0, -92), 6.5, Palette.LANTERN_CORE)
	else:
		pen.box(-6, -32, 6, -12, Palette.TIMBER)
		_jar(pen, Vector2(0, -53), 24.0, 0.0)


## One jar of fireflies: a round glass body centered on `c`, `r` units tall
## each way and `wide` times that across, a neck `neck` units long (0: a short
## one), a wooden lid and, on a short neck, a wire bail over the lid.
static func _jar(pen: InkPen, c: Vector2, r: float, neck: float, wide: float = 1.0) -> void:
	var body_top: float = c.y - r * 1.05
	var neck_top: float = body_top - r * 0.3 - neck
	var half: float = r * (0.3 if neck > 0.0 else 0.5)
	pen.glow(c, r * 0.95, Palette.GLOW, 1.3)
	pen.ellipse(c, r * wide, r * 1.05, Palette.GLASS)
	pen.box(-half + c.x, neck_top, half + c.x, body_top + r * 0.1, Palette.GLASS)
	var lid: float = half + r * 0.12
	pen.box(c.x - lid, neck_top - r * 0.26, c.x + lid, neck_top, Palette.TIMBER)
	if neck <= 0.0:
		pen.path(InkPen.arc_pts(Vector2(c.x, neck_top - r * 0.12), half * 1.05, half * 1.05, PI, TAU, 10), maxf(2.0, r * 0.12), Palette.IRON)
	pen.detail_path(InkPen.arc_pts(c, r * wide * 0.72, r * 0.76, PI * 1.05, PI * 1.45, 6), maxf(1.4, r * 0.1), Palette.LANTERN_CORE)
	for k: int in 3:
		var a: float = 0.9 + 2.1 * float(k)
		var p: Vector2 = c + Vector2(cos(a) * wide, sin(a)) * r * (0.35 + 0.12 * float(k))
		pen.glow(p, r * 0.3, Palette.LANTERN, 1.2)
		pen.detail_circle(p, maxf(1.6, r * 0.1), Palette.LANTERN)


## A plank workshop under a one-sided slate roof that slopes down to the
## right, a long ladder leaning up its tall left wall and a spoked crank wheel
## on its low right wall. Tier 3 adds a chimney and a big iron cogwheel on a
## post above the roof (Master Tinker), or swaps the crank wheel for a second,
## smaller shed up on posts, joined to the first by a plank (Patch Crew).
static func _tinkers_shed(pen: InkPen, spec: int) -> void:
	if spec == 0:
		pen.box(14, -54, 25, -32, Palette.ROOF_CLAY)
		pen.box(11, -60, 28, -54, Palette.STONE_DARK)
		pen.stroke(Vector2(-12, -62), Vector2(-12, -76), 4.0, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(-28, 0), Vector2(32, 0), Vector2(32, -26), Vector2(-28, -66)]), Palette.WOOD)
	for x: float in [-16.0, -4.0, 8.0, 20.0]:
		var top: float = -66.0 + (x + 28.0) * 40.0 / 60.0
		pen.detail(Vector2(x, -2), Vector2(x, top + 3.0), 1.4, Palette.TIMBER)
	pen.door(Vector2(10, 0), 7.0, 22.0, Palette.TIMBER)
	pen.window(-18, -40, -7, -30)
	pen.poly(PackedVector2Array([Vector2(-36, -71.3), Vector2(36, -23.3), Vector2(36, -31.3), Vector2(-36, -79.3)]), Palette.ROOF_SLATE)
	pen.detail(Vector2(-32, -76.6), Vector2(32, -28.6), 1.4, Palette.ROOF_SLATE.lightened(0.2))
	if spec == 0:
		_cog(pen, Vector2(-12, -84), 9.0, 8)
	if spec == 1:
		# Patch Crew: a second, smaller shed up on posts to the right, a
		# plank from the first one's roof to its door.
		for x: float in [39.0, 48.0]:
			pen.stroke(Vector2(x, 0), Vector2(x, -30), 3.0, Palette.TIMBER)
		pen.stroke(Vector2(39, -10), Vector2(48, -22), 2.0, Palette.TIMBER, false)
		pen.stroke(Vector2(26, -40), Vector2(37, -38), 3.0, Palette.WOOD)
		pen.box(36, -46, 51, -30, Palette.WOOD)
		pen.poly(PackedVector2Array([Vector2(34, -44), Vector2(52, -44), Vector2(43, -56)]), Palette.ROOF_SLATE)
		pen.window(39, -41, 47, -34)
	else:
		var hub: Vector2 = Vector2(40, -11)
		for k: int in 4:
			var a: float = PI * 0.25 + PI * 0.5 * float(k)
			pen.stroke(hub, hub + Vector2(cos(a), sin(a)) * 9.0, 2.0, Palette.TIMBER, false)
		pen.path(_closed(InkPen.ellipse_pts(hub, 9.0, 9.0, 16)), 3.5, Palette.WOOD)
		pen.circle(hub, 2.8, Palette.IRON)
		pen.stroke(hub + Vector2(5, 5), hub + Vector2(8, 9), 3.0, Palette.TIMBER)
	# The ladder leans up the tall left wall, in front of it.
	pen.stroke(Vector2(-47, 0), Vector2(-33, -60), 2.6, Palette.WOOD)
	pen.stroke(Vector2(-39, 0), Vector2(-25, -60), 2.6, Palette.WOOD)
	for k: int in 6:
		var y: float = -8.0 - 10.0 * float(k)
		var x: float = -47.0 - y * 14.0 / 60.0
		pen.stroke(Vector2(x, y), Vector2(x + 8.0, y), 2.0, Palette.TIMBER, false)


## A cogwheel centered on `c`: `teeth` square teeth round a ring of radius
## `r`, with a hub.
static func _cog(pen: InkPen, c: Vector2, r: float, teeth: int) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in teeth * 4:
		var a: float = TAU * (float(i) - 0.5) / float(teeth * 4)
		var out: bool = (i % 4) < 2
		pts.append(c + Vector2(cos(a), sin(a)) * (r + 4.0 if out else r))
	pen.poly(pts, Palette.STONE_DARK)
	pen.detail_circle(c, r * 0.55, Palette.IRON)
	pen.detail_circle(c, r * 0.22, Palette.STONE)


## A low rodent: a long body, a small round ear, two big flat buck teeth under
## its snout and a flat paddle tail behind. It scurries; the tail flaps.
static func _gnawler(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-4, 37), 32.0)
	var b: float = _bob(frame, 2.0)
	var flap: float = 3.0 if frame % 2 == 1 else -2.0
	var tail: PackedVector2Array = PackedVector2Array([Vector2(-22, 22 + b), Vector2(-34, 24 + flap * 0.4), Vector2(-50, 25 + flap),
		Vector2(-56, 30 + flap), Vector2(-51, 35 + flap), Vector2(-34, 33), Vector2(-22, 31 + b)])
	pen.poly(tail, Palette.CREATURE_GNAW_TAIL)
	for k: int in 3:
		var x: float = -48.0 + 7.0 * float(k)
		pen.detail(Vector2(x, 26 + flap), Vector2(x + 4.0, 33 + flap * 0.5), 1.2, Palette.CREATURE_GNAW_TAIL.darkened(0.25))
	_feet(pen, [-14.0, 12.0], Palette.CREATURE_GNAW.darkened(0.3), frame, 8.0)
	pen.circle(Vector2(14, 0 + b), 6.0, Palette.CREATURE_GNAW)
	pen.ellipse(Vector2(-4, 19 + b), 27.0, 15.0, Palette.CREATURE_GNAW)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-2, 25 + b), 16.0, 6.0, 12), Palette.CREATURE_GNAW.lightened(0.25))
	pen.box(31, 20 + b, 35.5, 29 + b, Palette.BONE)
	pen.box(35.5, 20 + b, 40, 29 + b, Palette.BONE)
	pen.circle(Vector2(22, 11 + b), 13.0, Palette.CREATURE_GNAW)
	pen.ellipse(Vector2(34, 15 + b), 8.0, 6.5, Palette.CREATURE_GNAW.lightened(0.1))
	pen.detail_circle(Vector2(41, 13 + b), 2.6, Palette.CREATURE_GNAW.darkened(0.35))
	pen.detail_circle(Vector2(14, 0 + b), 3.0, Palette.CREATURE_GNAW.lightened(0.3))
	pen.eye(Vector2(25, 7 + b), 5.0)


## A big round body on two huge flat feet, one raised mid stomp, and a small
## low head at the front with big eyes. No ears, no chest marks, no grin.
## Dust puffs where a foot has just come down.
static func _rumblefoot(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 48.0)
	var lifting: int = -1 if frame % 2 == 0 else (0 if frame == 1 else 1)
	var dark: Color = Palette.BOSS_RUMBLE.darkened(0.25)
	var b: float = -3.0 if lifting >= 0 else 0.0
	for k: int in 2:
		var x: float = -22.0 if k == 0 else 18.0
		var lift: float = -12.0 if lifting == k else 0.0
		pen.box(x - 8.0, 14.0 + b, x + 8.0, 28.0 + lift, dark)
		pen.ellipse(Vector2(x, 31.0 + lift), 21.0, 6.5, dark)
		pen.detail(Vector2(x - 14.0, 31.0 + lift), Vector2(x + 14.0, 31.0 + lift), 1.4, dark.darkened(0.3))
	if lifting < 0:
		# A foot has just come down: dust puffs at its ends.
		var x: float = 18.0 if frame == 0 else -22.0
		for p: Vector3 in [Vector3(x - 25.0, 31.0, 5.0), Vector3(x - 31.0, 25.0, 3.5), Vector3(x + 25.0, 31.0, 5.0), Vector3(x + 31.0, 25.0, 3.5)]:
			pen.detail_circle(Vector2(p.x, p.y), p.z, Palette.FLOUR)
	pen.circle(Vector2(-6, -10 + b), 35.0, Palette.BOSS_RUMBLE)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-18, -28 + b), 14.0, 8.0, 14), Palette.BOSS_RUMBLE.lightened(0.25))
	pen.circle(Vector2(33, 12 + b), 14.0, Palette.BOSS_RUMBLE)
	pen.eye(Vector2(33, 8 + b), 5.0)
	pen.eye(Vector2(43, 9 + b), 4.4)


# Region 10, Saltwind Heights (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A short tapering lighthouse of plaster with two clay bands, standing on a
## low sea rock: a railed gallery, a glowing glass lantern room and a domed
## slate cap. Tier 3 replaces the top above the gallery: a bigger, taller
## storm lantern room under a wider cap (Storm Lamp), or a small lamp with two
## hooded reflectors raised in a Y above it, one to each side (Sweeping Lamp).
## Its beam is the render's (EXPANSION2_LOOK.md 7.5).
static func _lighthouse(pen: InkPen, spec: int) -> void:
	pen.poly(PackedVector2Array([Vector2(-34, 0), Vector2(-30, -7), Vector2(-20, -12), Vector2(-6, -10), Vector2(8, -14),
		Vector2(22, -11), Vector2(31, -6), Vector2(35, 0)]), Palette.STONE_DARK)
	pen.detail_path(PackedVector2Array([Vector2(-24, -9), Vector2(-20, -4), Vector2(-24, -1)]), 1.4, Palette.IRON)
	pen.detail_path(PackedVector2Array([Vector2(24, -8), Vector2(27, -3)]), 1.4, Palette.IRON)
	pen.poly(PackedVector2Array([Vector2(-15, -9), Vector2(15, -9), Vector2(10, -58), Vector2(-10, -58)]), Palette.PLASTER)
	for band: Vector2 in [Vector2(-21.0, -29.0), Vector2(-40.0, -48.0)]:
		var lo: float = _lighthouse_half(band.x)
		var hi: float = _lighthouse_half(band.y)
		pen.poly(PackedVector2Array([Vector2(-lo, band.x), Vector2(lo, band.x), Vector2(hi, band.y), Vector2(-hi, band.y)]), Palette.ROOF_CLAY)
	pen.door(Vector2(0, -9), 4.5, 11.0, Palette.TIMBER)
	pen.window(-2.5, -38, 2.5, -32)
	var gallery: float = 21.0 if spec == 0 else 18.0
	pen.box(-gallery, -63, gallery, -58, Palette.STONE_DARK)
	if spec == 0:
		# Storm Lamp: a big storm glass under a wide cap.
		_lamp_room(pen, 12.0, -63.0, -84.0)
		_lamp_cap(pen, 15.0, -84.0, 8.0)
		pen.circle(Vector2(0, -94), 2.2, Palette.IRON)
	elif spec == 1:
		# Sweeping Lamp: two hooded reflectors on a Y over a small lamp.
		_lamp_room(pen, 7.0, -63.0, -73.0)
		_lamp_cap(pen, 9.0, -73.0, 5.0)
		pen.stroke(Vector2(0, -77), Vector2(0, -82), 3.0, Palette.IRON)
		for side: float in [-1.0, 1.0]:
			pen.stroke(Vector2(0, -82), Vector2(16 * side, -88), 3.0, Palette.IRON)
			var hood: PackedVector2Array = PackedVector2Array([Vector2(14 * side, -84), Vector2(14 * side, -92), Vector2(31 * side, -98), Vector2(33 * side, -78)])
			if side < 0.0:
				hood.reverse()
			pen.poly(hood, Palette.ROOF_SLATE)
			pen.glow(Vector2(31 * side, -88), 9.0, Palette.GLOW, 1.0)
			pen.detail_poly(PackedVector2Array([Vector2(29 * side, -95), Vector2(31 * side, -80), Vector2(27 * side, -82), Vector2(26 * side, -93)]), Palette.GLASS)
	else:
		_lamp_room(pen, 8.0, -63.0, -77.0)
		_lamp_cap(pen, 11.0, -77.0, 8.0)
		pen.circle(Vector2(0, -87), 2.2, Palette.IRON)
	# The gallery's railing: a rail on short posts.
	pen.stroke(Vector2(-gallery + 2.0, -69), Vector2(gallery - 2.0, -69), 1.6, Palette.IRON)
	for k: int in 5:
		var x: float = lerpf(-gallery + 3.0, gallery - 3.0, float(k) / 4.0)
		pen.detail(Vector2(x, -69), Vector2(x, -63), 1.4, Palette.IRON)


## The lighthouse body's half width at height `y`: it tapers from 15 at the
## rock to 10 under the gallery.
static func _lighthouse_half(y: float) -> float:
	return lerpf(15.0, 10.0, (y + 9.0) / -49.0)


## A glass lantern room `half` units each side, from `bottom` up to `top`,
## glowing, with iron glazing bars.
static func _lamp_room(pen: InkPen, half: float, bottom: float, top: float) -> void:
	var mid: Vector2 = Vector2(0, (bottom + top) * 0.5)
	pen.glow(mid, half * 2.4, Palette.GLOW, 1.3)
	pen.box(-half, top, half, bottom, Palette.GLASS)
	pen.detail_circle(mid, half * 0.45, Palette.LANTERN_CORE)
	for x: float in [-half * 0.5, half * 0.5]:
		pen.detail(Vector2(x, top + 1.0), Vector2(x, bottom - 1.0), 1.4, Palette.IRON)
	if top - bottom < -16.0:
		pen.detail(Vector2(-half + 1.0, mid.y), Vector2(half - 1.0, mid.y), 1.4, Palette.IRON)


## A domed slate cap over a lantern room: `half` units each side, `rise` tall,
## its base at `base`.
static func _lamp_cap(pen: InkPen, half: float, base: float, rise: float) -> void:
	var dome: PackedVector2Array = InkPen.arc_pts(Vector2(0, base), half, rise, PI, TAU, 12)
	pen.poly(dome, Palette.ROOF_SLATE)


## A low gingerbread cottage under a wide overhanging roof iced along its
## edges, icing drips under the eaves, a gumdrop on each eave and one on the
## peak, and a peppermint round window: a wide roof on a short base. Tier 3
## replaces the roof: a narrower second storey under its own wide iced gable
## (Gingerbread Manor), or keeps it and stands two hooked candy canes on each
## side, hooks turned outward: a tall one rising past the roof and a short one
## under the eave (Candy Cane Fence). No thorns: those are the Bramble
## Cottage's.
static func _gingerbread_house(pen: InkPen, spec: int) -> void:
	pen.box(-28, -28, 28, 0, Palette.GINGER)
	pen.door(Vector2(11, 0), 7.0, 18.0, Palette.GINGER_DARK)
	pen.detail_path(InkPen.arc_pts(Vector2(11, -11), 5.0, 5.0, PI, TAU, 8), 1.6, Palette.ICING)
	_peppermint(pen, Vector2(-12, -14), 6.5)
	if spec == 0:
		# Gingerbread Manor: an iced ledge, then a narrower second storey
		# under a wide iced gable of its own.
		pen.box(-34, -32, 34, -27, Palette.GINGER_DARK)
		_drips(pen, -34.0, 34.0, -27.0)
		pen.box(-14, -52, 14, -32, Palette.GINGER)
		pen.window(3, -46, 12, -37)
		_peppermint(pen, Vector2(-9, -42), 5.0)
		_iced_roof(pen, 46.0, -50.0, -78.0)
	else:
		_iced_roof(pen, 44.0, -26.0, -62.0)
	if spec == 1:
		# Candy Cane Fence: on each side a tall cane rises in front of the
		# roof, and a short one stands under the eave.
		for side: float in [-1.0, 1.0]:
			_cane(pen, 26.0 * side, -74.0, side)
			_cane(pen, 40.0 * side, -30.0, side)


## A gingerbread roof from eave to eave at `eave`, `half` units each side,
## its peak at `peak`: iced along both slopes, icing drips under the eave
## line, a gumdrop on each eave and one on the peak.
static func _iced_roof(pen: InkPen, half: float, eave: float, peak: float, at: Vector2 = Vector2.ZERO) -> void:
	pen.poly(PackedVector2Array([at + Vector2(-half, eave), at + Vector2(half, eave), at + Vector2(0, peak)]), Palette.GINGER_DARK)
	_drips(pen, at.x - half + 2.0, at.x + half - 2.0, eave)
	pen.path(PackedVector2Array([at + Vector2(-half + 1.0, eave - 1.5), at + Vector2(0, peak + 1.0), at + Vector2(half - 1.0, eave - 1.5)]), 3.5, Palette.ICING)
	for x: float in [-half * 0.5, 0.0, half * 0.5]:
		pen.detail_circle(at + Vector2(x, lerpf(eave, peak, 0.45) + absf(x) * 0.2), 1.8, Palette.GUMDROP_B)
	for x: float in [-half, half]:
		_gumdrop(pen, at + Vector2(x, eave - 1.0), 5.5, Palette.GUMDROP_A)
	_gumdrop(pen, at + Vector2(0, peak - 1.0), 5.5, Palette.GUMDROP_B)


## Icing hanging under an eave from `x0` to `x1`: a band with round drips.
static func _drips(pen: InkPen, x0: float, x1: float, y: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array([Vector2(x0, y - 1.0), Vector2(x1, y - 1.0)])
	var n: int = 7
	for i: int in n + 1:
		var x: float = lerpf(x1, x0, float(i) / float(n))
		pts.append(Vector2(x, y + (6.5 if i % 2 == 1 else 2.5)))
	pen.poly(pts, Palette.ICING)


## A gumdrop sitting on `foot`: a dome `r` units wide each side.
static func _gumdrop(pen: InkPen, foot: Vector2, r: float, c: Color) -> void:
	var dome: PackedVector2Array = InkPen.arc_pts(foot, r, r * 1.1, PI, TAU, 10)
	pen.poly(dome, c)
	pen.detail_circle(foot + Vector2(-r * 0.35, -r * 0.6), r * 0.2, Palette.ICING)


## A peppermint round window: an iced disc with red stripes turning about it.
static func _peppermint(pen: InkPen, c: Vector2, r: float) -> void:
	pen.circle(c, r, Palette.ICING)
	for k: int in 4:
		var a: float = TAU * float(k) / 4.0 + 0.4
		pen.detail_poly(PackedVector2Array([c, c + Vector2(cos(a), sin(a)) * r * 0.85, c + Vector2(cos(a + 0.7), sin(a + 0.7)) * r * 0.85]), Palette.HEART)


## A candy cane standing at `x` on the steps, up to `top`, its hook turned
## toward `side` (1 right, -1 left), with red stripes.
static func _cane(pen: InkPen, x: float, top: float, side: float) -> void:
	var r: float = 4.0
	var c: Vector2 = Vector2(x + r * side, top)
	var pts: PackedVector2Array = PackedVector2Array([Vector2(x, 0)])
	pts.append_array(InkPen.arc_pts(c, r, r, PI if side > 0.0 else 0.0, TAU if side > 0.0 else -PI, 8))
	pts.append(Vector2(x + 2.0 * r * side, top + 4.0))
	pen.path(pts, 4.0, Palette.CANE)
	var y: float = -4.0
	while y > top + 2.0:
		pen.detail(Vector2(x - 2.0, y + 1.5), Vector2(x + 2.0, y - 1.5), 1.6, Palette.HEART)
		y -= 6.0


## A tall bean with one arm wound far back over its head, a pebble in its
## hand, and a pouch on its belly. The throwing arm swings back and forth.
static func _lobber(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 24.0)
	var b: float = _bob(frame, 2.0)
	var dark: Color = Palette.CREATURE_LOB.darkened(0.25)
	_feet(pen, [-8.0, 10.0], dark, frame, 7.5)
	# The throwing arm: elbow, hand and pebble for each frame of the swing.
	var swing: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-18, -22), Vector2(-33, -31), Vector2(-40, -38)]),
		PackedVector2Array([Vector2(-15, -26), Vector2(-27, -39), Vector2(-32, -46)]),
		PackedVector2Array([Vector2(-11, -28), Vector2(-17, -41), Vector2(-20, -48)]),
		PackedVector2Array([Vector2(-15, -26), Vector2(-27, -39), Vector2(-32, -46)])]
	var arm: PackedVector2Array = swing[frame]
	pen.path(PackedVector2Array([Vector2(-6, -6 + b), arm[0] + Vector2(0, b), arm[1] + Vector2(0, b)]), 8.0, Palette.CREATURE_LOB)
	pen.circle(arm[2] + Vector2(0, b), 8.0, Palette.BOSS_CRAG_ROCK)
	pen.detail_circle(arm[2] + Vector2(-2.5, -2.5 + b), 2.2, Palette.FLOUR)
	pen.circle(arm[1] + Vector2(0, b), 5.5, Palette.CREATURE_LOB)
	pen.ellipse(Vector2(2, 6 + b), 19.0, 27.0, Palette.CREATURE_LOB)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-5, -6 + b), 6.0, 12.0, 12), Palette.CREATURE_LOB.lightened(0.2))
	# The belly pouch bulges out in front.
	var pouch: PackedVector2Array = InkPen.arc_pts(Vector2(14, 14 + b), 11.0, 10.0, -PI * 0.5, PI * 0.5, 10)
	pouch.append(Vector2(8, 24 + b))
	pouch.append(Vector2(8, 4 + b))
	pen.poly(pouch, Palette.CREATURE_LOB_POUCH)
	pen.detail(Vector2(9, 8 + b), Vector2(22, 8 + b), 1.4, dark)
	pen.detail_circle(Vector2(18, 16 + b), 2.4, Palette.BOSS_CRAG_ROCK)
	pen.stroke(Vector2(10, 0 + b), Vector2(16, 6 + b), 4.5, Palette.CREATURE_LOB)
	pen.eye(Vector2(8, -8 + b), 5.0)
	pen.eye(Vector2(18, -8 + b), 4.4)


## A creature wrapped in three big leaves: one behind, one across its front,
## and the top one bent forward as a hood with its point out in front, two
## eyes in the hood's shadow. The veins and the hood's point show, so it never
## reads as a sheet ghost. The cloak sways.
static func _leafcloak(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 26.0)
	var b: float = _bob(frame, 2.0)
	_feet(pen, [-9.0, 9.0], Palette.CREATURE_LEAF.darkened(0.35), frame, 7.0)
	var sway: Array[float] = [0.06, 0.0, -0.06, 0.0]
	pen.rotate_about(Vector2(0, 32), sway[frame])
	var back: Color = Palette.CREATURE_LEAF.darkened(0.15)
	var vein: Color = Palette.CREATURE_LEAF.darkened(0.4)
	# The back leaf, standing up behind, its tip up and back.
	pen.poly(PackedVector2Array([Vector2(-4, 32 + b), Vector2(-26, 14 + b), Vector2(-30, -10 + b), Vector2(-24, -34 + b), Vector2(-8, -12 + b), Vector2(4, 12 + b)]), back)
	pen.detail_path(PackedVector2Array([Vector2(-4, 30 + b), Vector2(-16, 4 + b), Vector2(-24, -30 + b)]), 1.6, vein)
	# The hood: a leaf arched over the head, its point bent forward.
	var hood: PackedVector2Array = PackedVector2Array([Vector2(-20, 4 + b), Vector2(-22, -18 + b), Vector2(-12, -34 + b), Vector2(4, -40 + b),
		Vector2(20, -34 + b), Vector2(32, -20 + b), Vector2(38, -8 + b), Vector2(26, -14 + b), Vector2(16, -18 + b), Vector2(2, -18 + b), Vector2(-8, -8 + b)])
	pen.poly(hood, Palette.CREATURE_LEAF)
	pen.detail_path(PackedVector2Array([Vector2(-16, -2 + b), Vector2(-14, -24 + b), Vector2(2, -35 + b), Vector2(22, -28 + b), Vector2(36, -10 + b)]), 1.6, vein)
	for p: Vector4 in [Vector4(-15, -18, -22, -14), Vector4(-6, -31, -10, -38), Vector4(12, -34, 14, -40), Vector4(26, -24, 30, -29)]:
		pen.detail(Vector2(p.x, p.y + b), Vector2(p.z, p.w + b), 1.2, vein)
	# The shadow under the hood, with the eyes in it.
	pen.detail_poly(PackedVector2Array([Vector2(-6, -8 + b), Vector2(2, -17 + b), Vector2(16, -17 + b), Vector2(26, -13 + b), Vector2(24, 0 + b), Vector2(2, 2 + b)]), Palette.CREATURE_LEAF_SHADE)
	pen.eye(Vector2(10, -8 + b), 4.0)
	pen.eye(Vector2(19, -8 + b), 3.6)
	# The front leaf, wrapped across the body from low behind to high in front.
	pen.poly(PackedVector2Array([Vector2(-18, 30 + b), Vector2(-10, 12 + b), Vector2(8, 0 + b), Vector2(28, -4 + b), Vector2(24, 12 + b), Vector2(10, 26 + b)]), Palette.CREATURE_LEAF)
	pen.detail_path(PackedVector2Array([Vector2(-16, 28 + b), Vector2(4, 12 + b), Vector2(26, -2 + b)]), 1.6, vein)
	for p: Vector4 in [Vector4(-6, 20, -4, 12), Vector4(6, 10, 12, 18), Vector4(14, 6, 14, 0)]:
		pen.detail(Vector2(p.x, p.y + b), Vector2(p.z, p.w + b), 1.2, vein)
	pen.unrotate()


## A low beast with a stack of square rocks on its back for a cloak, and one
## arm raising a round boulder over its head. It lumbers; the boulder lifts.
static func _cragback(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-2, 37), 48.0)
	var dark: Color = Palette.BOSS_CRAG.darkened(0.3)
	for i: int in 4:
		var x: float = -36.0 + float(i) * 19.0
		var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.box(x - 7.0, 16 + lift, x + 7.0, 34 + lift, dark)
	var lifts: Array[float] = [0.0, -5.0, -10.0, -5.0]
	var raise: float = lifts[frame]
	pen.ellipse(Vector2(-6, 12), 40.0, 19.0, Palette.BOSS_CRAG)
	pen.circle(Vector2(36, 12), 13.0, Palette.BOSS_CRAG)
	pen.eye(Vector2(39, 8), 4.6)
	pen.eye(Vector2(47, 9), 3.8)
	# The rocks on its back: square blocks, stacked and a little askew.
	var rocks: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-40, -2), Vector2(-16, -4), Vector2(-14, -26), Vector2(-38, -24)]),
		PackedVector2Array([Vector2(-16, -2), Vector2(6, -3), Vector2(8, -22), Vector2(-14, -23)]),
		PackedVector2Array([Vector2(-32, -24), Vector2(-10, -25), Vector2(-9, -42), Vector2(-30, -41)]),
		PackedVector2Array([Vector2(-26, -41), Vector2(-13, -42), Vector2(-13, -51), Vector2(-25, -50)])]
	for k: int in rocks.size():
		pen.poly(rocks[k], Palette.BOSS_CRAG_ROCK)
		var r: PackedVector2Array = rocks[k]
		var m: Vector2 = (r[0] + r[1] + r[2] + r[3]) * 0.25
		pen.detail_path(PackedVector2Array([m + Vector2(-4, -4), m + Vector2(0, 0), m + Vector2(-2, 5)]), 1.4, Palette.BOSS_CRAG)
	# The raised arm and its boulder.
	pen.path(PackedVector2Array([Vector2(24, 2), Vector2(30, -10), Vector2(30, -22 + raise)]), 8.0, Palette.BOSS_CRAG)
	pen.circle(Vector2(31, -33 + raise), 12.0, Palette.BOSS_CRAG_ROCK)
	pen.detail_path(InkPen.arc_pts(Vector2(31, -33 + raise), 7.0, 7.0, PI * 1.1, PI * 1.6, 6), 1.6, Palette.FLOUR)


# Region 11, Heatherfold (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A thick bark log with roots flaring at its foot and a jagged broken top. A
## branch on its left holds a small birdhouse, with a lantern hanging from the
## branch's tip, and a woodpecker clings to the log's right side. Tier 3 moves
## the bird: up onto the broken top, standing tall, its beak iron (Ironbeak),
## or adds a second one clinging low on the left (Twin Beaks).
static func _woodpecker_post(pen: InkPen, spec: int) -> void:
	pen.poly(PackedVector2Array([Vector2(-25, 0), Vector2(-14, -7), Vector2(-12, -64), Vector2(-9, -74), Vector2(-5, -67),
		Vector2(-1, -78), Vector2(3, -69), Vector2(8, -75), Vector2(12, -64), Vector2(14, -7), Vector2(25, 0)]), Palette.BARK)
	for x: float in [-6.0, 1.0, 7.0]:
		pen.detail(Vector2(x, -8), Vector2(x + 1.0, -60), 1.4, Palette.TIMBER)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-3, -26), 3.0, 4.5, 10), Palette.TIMBER)
	pen.detail_path(InkPen.arc_pts(Vector2(0, -70), 7.0, 3.0, PI * 0.1, PI * 0.9, 6), 1.4, Palette.BARK_TOP)
	# The branch, the birdhouse sitting on it and the lantern at its tip.
	pen.stroke(Vector2(-11, -44), Vector2(-45, -50), 4.0, Palette.BARK)
	pen.box(-38, -64, -22, -50, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(-42, -62), Vector2(-18, -62), Vector2(-30, -75)]), Palette.ROOF_CLAY)
	pen.detail_circle(Vector2(-30, -57), 3.0, Palette.INK_LINE)
	pen.stroke(Vector2(-44, -50), Vector2(-44, -44), 1.5, Palette.TIMBER, false)
	pen.lantern(Vector2(-44, -38), 4.5)
	if spec == 0:
		# Set into the broken top, so the bird's crest stays inside
		# MapAtlas.TOWER_REACH (tests/render/tower_extent.gd).
		_woodpecker_perched(pen, Vector2(0, -65))
	else:
		_woodpecker_clinging(pen, Vector2(12, -50), 1.0)
	if spec == 1:
		_woodpecker_clinging(pen, Vector2(-13, -22), -1.0)


## A woodpecker clinging to a log's side at `at`, its body upright and away
## from the log on `side` (1 right, -1 left), its beak to the wood, its stiff
## tail propped below: a cream body, a dark head and wings, a red crest.
static func _woodpecker_clinging(pen: InkPen, at: Vector2, side: float) -> void:
	var body: Vector2 = at + Vector2(8.0 * side, 2.0)
	var tail: PackedVector2Array = PackedVector2Array([body + Vector2(-4.0 * side, 8), body + Vector2(2.0 * side, 9), body + Vector2(-3.0 * side, 20)])
	if side < 0.0:
		tail.reverse()
	pen.poly(tail, Palette.CROW)
	pen.ellipse(body, 7.0, 11.0, Palette.PLASTER)
	pen.detail_poly(PackedVector2Array([body + Vector2(1.0 * side, -8), body + Vector2(7.0 * side, -2), body + Vector2(5.0 * side, 9), body + Vector2(0.0, 5)]), Palette.CROW)
	var head: Vector2 = body + Vector2(-1.0 * side, -13)
	var beak: PackedVector2Array = PackedVector2Array([head + Vector2(-4.0 * side, -2), head + Vector2(-11.0 * side, 0), head + Vector2(-4.0 * side, 2)])
	if side < 0.0:
		beak.reverse()
	pen.poly(beak, Palette.STONE_DARK)
	pen.circle(head, 6.0, Palette.CROW)
	pen.detail_poly(InkPen.arc_pts(head + Vector2(1.0 * side, -1), 5.5, 5.0, PI * 1.1, PI * 1.9, 6), Palette.HEART)
	pen.detail_circle(head + Vector2(-3.0 * side, 2), 2.4, Palette.PLASTER)
	pen.detail_circle(head + Vector2(-2.0 * side, -1), 1.3, Palette.LANTERN_CORE)


## A woodpecker standing tall on a broken top at `foot`, facing right, its
## long iron beak out in front and its tail down behind.
static func _woodpecker_perched(pen: InkPen, foot: Vector2) -> void:
	pen.poly(PackedVector2Array([foot + Vector2(-6, -6), foot + Vector2(-13, 3), foot + Vector2(-9, 4), foot + Vector2(-2, -3)]), Palette.CROW)
	pen.ellipse(foot + Vector2(0, -10), 8.0, 11.0, Palette.PLASTER)
	pen.detail_poly(PackedVector2Array([foot + Vector2(-7, -16), foot + Vector2(-2, -19), foot + Vector2(1, -6), foot + Vector2(-6, -3)]), Palette.CROW)
	var head: Vector2 = foot + Vector2(3, -22)
	pen.poly(PackedVector2Array([head + Vector2(4, -3), head + Vector2(19, 0), head + Vector2(4, 3)]), Palette.IRON)
	pen.circle(head, 6.5, Palette.CROW)
	pen.detail_poly(InkPen.arc_pts(head + Vector2(-1, -1), 6.0, 5.5, PI * 1.1, PI * 1.9, 6), Palette.HEART)
	pen.detail_circle(head + Vector2(3, 2), 2.4, Palette.PLASTER)
	pen.detail_circle(head + Vector2(2, -1), 1.3, Palette.LANTERN_CORE)
	pen.detail(head + Vector2(8, -1), head + Vector2(17, 0), 1.2, Palette.STONE)


## A low round plaster hut under a crown of five broad, upright, toothed
## nettle leaves fanned from its top, and two round puffs of smoke, never a
## curl. Broad leaves, never thin thorny canes: those are the Bramble
## Cottage's. Tier 3 adds a nettle stalk with paired leaves rising from the
## crown (Great Nettle), or a clump of leaves on each side of the hut (Nettle
## Patch).
static func _nettle_hut(pen: InkPen, spec: int) -> void:
	if spec == 1:
		for side: float in [-1.0, 1.0]:
			for k: int in 3:
				var a: float = (float(k) - 1.0) * 0.5 + 0.15 * side
				_nettle_leaf(pen, Vector2(38.0 * side, 0), a, 22.0 if k == 1 else 17.0, 6.0)
	if spec == 0:
		pen.stroke(Vector2(0, -50), Vector2(0, -93), 3.4, Palette.NETTLE_DARK)
		for pair: Vector2 in [Vector2(-70.0, 15.0), Vector2(-84.0, 12.0)]:
			for side: float in [-1.0, 1.0]:
				_nettle_leaf(pen, Vector2(0, pair.x), 0.95 * side, pair.y, 5.0)
		_nettle_leaf(pen, Vector2(0, -88), 0.0, 9.0, 4.0)
	var angles: Array[float] = [-1.2, 1.2, -0.6, 0.6, 0.0]
	var lengths: Array[float] = [31.0, 31.0, 37.0, 37.0, 40.0]
	for i: int in angles.size():
		_nettle_leaf(pen, Vector2(angles[i] * 13.0, -24), angles[i], lengths[i], 8.0)
	var top: PackedVector2Array = PackedVector2Array([Vector2(-25, 0), Vector2(25, 0)])
	top.append_array(InkPen.arc_pts(Vector2(0, -20), 25.0, 9.0, 0.0, -PI, 12))
	pen.poly(top, Palette.PLASTER)
	pen.detail(Vector2(-24, -20), Vector2(24, -20), 1.6, Palette.PLASTER_SHADE)
	pen.door(Vector2(8, 0), 6.0, 16.0, Palette.TIMBER)
	pen.window(-17, -15, -8, -7)
	for p: Vector3 in [Vector3(31, -58, 5.0), Vector3(39, -69, 6.5)]:
		pen.circle(Vector2(p.x, p.y), p.z, Palette.SMOKE)


## One broad toothed nettle leaf from `base`, leaning `angle` radians from
## upright (positive to the right), `length` long and `half` wide each side
## at its widest, with a vein and teeth along both edges.
static func _nettle_leaf(pen: InkPen, base: Vector2, angle: float, length: float, half: float) -> void:
	var up: Vector2 = Vector2(sin(angle), -cos(angle))
	var side: Vector2 = Vector2(cos(angle), sin(angle))
	var n: int = 8
	var right: PackedVector2Array = PackedVector2Array()
	var left: PackedVector2Array = PackedVector2Array()
	for i: int in range(1, n):
		var t: float = float(i) / float(n)
		var w: float = half * sin(PI * pow(t, 0.75)) * (1.0 if i % 2 == 1 else 0.72)
		right.append(base + up * length * t + side * w)
		left.append(base + up * length * t - side * w)
	var pts: PackedVector2Array = PackedVector2Array([base])
	pts.append_array(right)
	pts.append(base + up * length)
	left.reverse()
	pts.append_array(left)
	pen.poly(pts, Palette.NETTLE)
	pen.detail(base + up * 2.0, base + up * length * 0.85, 1.4, Palette.NETTLE_DARK)
	for t: float in [0.35, 0.6]:
		var m: Vector2 = base + up * length * t
		pen.detail(m, m + (up * 0.6 + side) * half * 0.6, 1.0, Palette.NETTLE_DARK)
		pen.detail(m, m + (up * 0.6 - side) * half * 0.6, 1.0, Palette.NETTLE_DARK)


## Round, marching with a cooking pot for a helmet, its two handles out to
## the sides, and holding a pot lid face on in front of it as a shield, with a
## knob in its middle. The lid is held up and bobs as it marches.
static func _potlid(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 26.0)
	var b: float = _bob(frame, 3.0)
	var dark: Color = Palette.CREATURE_POT.darkened(0.25)
	_feet(pen, [-9.0, 9.0], dark, frame, 8.0)
	pen.circle(Vector2(-2, 12 + b), 23.0, Palette.CREATURE_POT)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-6, 22 + b), 12.0, 7.0, 12), Palette.CREATURE_POT.lightened(0.2))
	# The pot: two handles, a deep body over the head, a rolled rim.
	for side: float in [-1.0, 1.0]:
		pen.path(InkPen.arc_pts(Vector2(-2 + 23.0 * side, -14 + b), 5.0, 4.0, -PI * 0.5 * side, PI * 0.5 * side, 6), 2.6, Palette.CREATURE_POT_TIN)
	var pot: PackedVector2Array = PackedVector2Array([Vector2(-23, -24 + b), Vector2(19, -24 + b), Vector2(19, -9 + b)])
	pot.append_array(InkPen.arc_pts(Vector2(-2, -9 + b), 21.0, 5.0, 0.0, PI, 8))
	pen.poly(pot, Palette.CREATURE_POT_TIN)
	pen.box(-26, -28 + b, 22, -22 + b, Palette.CREATURE_POT_TIN)
	pen.detail(Vector2(-18, -14 + b), Vector2(14, -14 + b), 1.4, Palette.CREATURE_POT_TIN.darkened(0.25))
	pen.eye(Vector2(4, 0 + b), 5.0)
	pen.eye(Vector2(14, 0 + b), 4.4)
	# The arm and the lid, held up in front.
	var lift: float = -2.0 if frame == 1 else (2.0 if frame == 3 else 0.0)
	var lid: Vector2 = Vector2(31, 8 + b + lift)
	pen.stroke(Vector2(14, 16 + b), lid + Vector2(-6, 4), 5.5, Palette.CREATURE_POT)
	pen.circle(lid, 15.0, Palette.CREATURE_POT_TIN)
	pen.detail_path(_closed(InkPen.ellipse_pts(lid, 10.5, 10.5, 16)), 1.4, Palette.CREATURE_POT_TIN.darkened(0.3))
	pen.circle(lid, 3.6, Palette.CREATURE_POT_TIN.lightened(0.2))
	pen.detail_path(InkPen.arc_pts(lid, 12.5, 12.5, PI * 1.1, PI * 1.45, 5), 1.6, Palette.FLOUR)


## A jelly in two fluted tiers: a wide lower tier with the eyes, a narrower
## upper tier and a knob on top, the flutes shown as scallops and grooves. It
## wobbles: it squashes and stretches from its base.
static func _wobbler(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 32.0)
	var squash: Array[Vector2] = [Vector2(1.0, 1.0), Vector2(1.08, 0.9), Vector2(1.0, 1.0), Vector2(0.94, 1.08)]
	var k: Vector2 = squash[frame]
	var dark: Color = Palette.CREATURE_WOBBLE.darkened(0.2)
	# Each tier: its foot's y, half width at the base and at the top, height,
	# scallops and grooves.
	for tier: Array in [[35.0, 34.0, 30.0, 33.0, 5, 4], [3.0, 22.0, 18.0, 25.0, 4, 3]]:
		var foot: float = tier[0]
		var height: float = tier[3]
		pen.poly(_squashed(_flutes(Vector2(0, foot), tier[1], tier[2], height, tier[4]), k), Palette.CREATURE_WOBBLE)
		var grooves: int = tier[5]
		for i: int in grooves:
			var x: float = lerpf(-0.7, 0.7, float(i) / float(grooves - 1)) * float(tier[2])
			pen.detail_path(_squashed(PackedVector2Array([Vector2(x * 1.1, foot - 3.0), Vector2(x, foot - height * 0.8)]), k), 1.6, dark)
	pen.circle(_squash(Vector2(0, -28), k), 6.0, Palette.CREATURE_WOBBLE)
	pen.detail_path(_squashed(InkPen.arc_pts(Vector2(-12, 18), 14.0, 12.0, PI * 1.05, PI * 1.4, 5), k), 2.0, Palette.FLOUR)
	pen.detail_path(_squashed(InkPen.arc_pts(Vector2(-6, -8), 9.0, 8.0, PI * 1.05, PI * 1.4, 5), k), 2.0, Palette.FLOUR)
	pen.eye(_squash(Vector2(6, 18), k), 5.0)
	pen.eye(_squash(Vector2(18, 18), k), 4.4)


## One fluted jelly tier standing on `foot`: `bottom` units wide each side at
## its base, `top` at its top, `height` tall, its top edge in `bumps` round
## scallops.
static func _flutes(foot: Vector2, bottom: float, top: float, height: float, bumps: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array([foot + Vector2(-bottom, 0), foot + Vector2(bottom, 0)])
	pts.append(foot + Vector2(top + 2.0, -height * 0.55))
	var n: int = bumps * 4
	for i: int in n + 1:
		var t: float = float(i) / float(n)
		var lift: float = absf(sin(t * PI * float(bumps))) * 4.0
		pts.append(foot + Vector2(lerpf(top, -top, t), -height * 0.85 - lift - 4.0 * sin(t * PI)))
	pts.append(foot + Vector2(-top - 2.0, -height * 0.55))
	return pts


## Points squashed by `k` toward the jelly's base line at y 35.
static func _squashed(pts: PackedVector2Array, k: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		out.append(_squash(p, k))
	return out


static func _squash(p: Vector2, k: Vector2) -> Vector2:
	return Vector2(p.x * k.x, 35.0 + (p.y - 35.0) * k.y)


## A low beast on four stubby legs carrying a huge round kettle on its back:
## a handle arching over it, a spout out behind and a lid with a knob. No
## steam. It plods; the lid rattles.
static func _kettlehump(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 52.0)
	var dark: Color = Palette.BOSS_KETTLE.darkened(0.3)
	for i: int in 4:
		var x: float = -36.0 + float(i) * 22.0
		var lift: float = -3.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
		pen.box(x - 7.0, 22 + lift, x + 7.0, 34 + lift, dark)
	pen.ellipse(Vector2(-2, 19), 46.0, 14.0, Palette.BOSS_KETTLE)
	pen.circle(Vector2(44, 21), 12.0, Palette.BOSS_KETTLE)
	pen.eye(Vector2(47, 17), 4.4)
	pen.eye(Vector2(54, 18), 3.6)
	# The kettle: spout out behind, a round body with a seam.
	var tin: Color = Palette.BOSS_KETTLE_TIN
	pen.poly(PackedVector2Array([Vector2(-34, 2), Vector2(-50, -22), Vector2(-57, -24), Vector2(-55, -18), Vector2(-40, 10)]), tin)
	pen.ellipse(Vector2(-12, -2), 28.0, 18.0, tin)
	pen.detail(Vector2(-38, 4), Vector2(14, 4), 1.6, tin.darkened(0.25))
	pen.detail_path(InkPen.arc_pts(Vector2(-18, -5), 16.0, 11.0, PI * 1.1, PI * 1.35, 5), 2.0, Palette.FLOUR)
	# The handle arches high over the lid; the lid rattles.
	pen.path(InkPen.arc_pts(Vector2(-12, -16), 15.0, 30.0, PI, TAU, 12), 4.0, Palette.IRON)
	var rattle: Array[Vector2] = [Vector2(0, 0), Vector2(-2, -3), Vector2(0, 0), Vector2(2, -2)]
	var r: Vector2 = rattle[frame]
	pen.poly(InkPen.arc_pts(Vector2(-12, -18) + r, 12.0, 4.5, PI, TAU, 10), tin)
	pen.circle(Vector2(-12, -25) + r, 3.6, tin.lightened(0.15))


## A round stone well, low and wide, its dark mouth at the top, with two
## posts holding a windlass and a bucket on a rope over the mouth, under a
## small low slate roof with a lantern hanging from its eave. Tier 3 swaps the
## roof for a scalloped brass canopy with a big coin on top (Golden Well), or
## takes the roof away: one long beam across taller posts, the windlass under
## it and a bucket hanging outside each post (Deep Well).
static func _wishing_well(pen: InkPen, spec: int) -> void:
	var post_top: float = -72.0 if spec == 1 else (-66.0 if spec == 0 else -60.0)
	for side: float in [-1.0, 1.0]:
		pen.stroke(Vector2(25.0 * side, -20), Vector2(25.0 * side, post_top), 5.0, Palette.TIMBER)
	if spec == 1:
		pen.box(-50, -80, 50, -72, Palette.TIMBER)
		pen.detail(Vector2(-46, -76), Vector2(46, -76), 1.4, Palette.WOOD)
		for side: float in [-1.0, 1.0]:
			pen.stroke(Vector2(44.0 * side, -72), Vector2(44.0 * side, -50), 1.4, Palette.TIMBER, false)
			_well_bucket(pen, Vector2(44.0 * side, -44))
		pen.lantern(Vector2(0, -86), 4.5)
	# The windlass: a roller between the posts, a crank out past the right one.
	var roll: float = -54.0 if spec == 1 else -46.0
	pen.box(-22, roll - 4.0, 22, roll + 4.0, Palette.WOOD)
	pen.path(PackedVector2Array([Vector2(26, roll), Vector2(33, roll), Vector2(33, roll + 8.0)]), 2.4, Palette.IRON)
	if spec != 1:
		pen.stroke(Vector2(0, roll + 4.0), Vector2(0, -36), 1.4, Palette.TIMBER, false)
		_well_bucket(pen, Vector2(0, -31))
	if spec == 0:
		# A low, wide brass awning, its lower edge in scallops, and a big coin
		# on a short spike above it: never a dome, which is the Hush Bell's.
		pen.stroke(Vector2(0, -74), Vector2(0, -80), 2.4, Palette.IRON)
		var canopy: PackedVector2Array = InkPen.arc_pts(Vector2(0, -64), 41.0, 12.0, PI, TAU, 16)
		for i: int in 10:
			var x: float = lerpf(41.0, -41.0, (float(i) + 0.5) / 10.0)
			canopy.append_array(InkPen.arc_pts(Vector2(x, -64), 4.1, 4.5, 0.0, PI, 4))
		pen.poly(canopy, Palette.BRASS)
		pen.detail_path(InkPen.arc_pts(Vector2(0, -64), 34.0, 8.0, PI * 1.15, PI * 1.45, 6), 2.0, Palette.LANTERN_CORE)
		pen.circle(Vector2(0, -88), 9.0, Palette.BRASS)
		pen.star(Vector2(0, -88), 5.0, Palette.ROOF_CLAY)
		pen.stroke(Vector2(36, -62), Vector2(36, -56), 1.4, Palette.TIMBER, false)
		pen.lantern(Vector2(36, -50), 4.5)
	elif spec != 1:
		pen.poly(PackedVector2Array([Vector2(-38, -56), Vector2(38, -56), Vector2(0, -80)]), Palette.ROOF_SLATE)
		for k: int in 2:
			var y: float = -63.0 - 7.0 * float(k)
			var half: float = 38.0 * (y + 80.0) / 24.0 - 4.0
			pen.detail(Vector2(-half, y), Vector2(half, y), 1.2, Palette.INK_LINE)
		pen.stroke(Vector2(34, -57), Vector2(34, -50), 1.4, Palette.TIMBER, false)
		pen.lantern(Vector2(34, -44), 4.5)
	# The stone drum, its mouth dark, its stones in staggered rows.
	pen.box(-34, -24, 34, 0, Palette.STONE)
	pen.ellipse(Vector2(0, -24), 36.0, 6.0, Palette.STONE)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(0, -24), 28.0, 3.2, 16), Palette.INK_LINE)
	for row: int in 2:
		var y: float = -8.0 - float(row) * 8.0
		pen.detail(Vector2(-31, y), Vector2(31, y), 1.2, Palette.STONE_DARK)
		for k: int in 4:
			var x: float = -24.0 + float(k) * 16.0 + (8.0 if row == 1 else 0.0)
			pen.detail(Vector2(x, y), Vector2(x, y + 8.0), 1.2, Palette.STONE_DARK)


## A small wooden bucket centered on `c`, with an iron band and a handle.
static func _well_bucket(pen: InkPen, c: Vector2) -> void:
	pen.path(InkPen.arc_pts(c + Vector2(0, -5), 6.0, 5.0, PI, TAU, 6), 1.4, Palette.IRON, false)
	pen.poly(PackedVector2Array([c + Vector2(-7, -5), c + Vector2(7, -5), c + Vector2(5.5, 6), c + Vector2(-5.5, 6)]), Palette.WOOD)
	pen.detail(c + Vector2(-6.5, -1), c + Vector2(6.5, -1), 1.4, Palette.IRON)


## A slim carved clock house on a braced post: a steep clay roof, a round
## cream face, a little door above it with the cuckoo peeking out, and two
## pinecone weights hanging beside the post. A lantern hangs from the eave.
## Tier 3 replaces it: a tall case clock with an arched hood and a pendulum
## window (Grandfather Clock), or a big round brass face on a tall post under
## a small cap (Town Clock).
static func _cuckoo_clock(pen: InkPen, spec: int) -> void:
	if spec == 0:
		_grandfather_clock(pen)
		return
	for side: float in [-1.0, 1.0]:
		pen.stroke(Vector2(19.0 * side, 0), Vector2(3.0 * side, -24), 4.0, Palette.WOOD)
	if spec == 1:
		pen.box(-4, -56, 4, 0, Palette.TIMBER)
		pen.stroke(Vector2(4, -40), Vector2(18, -40), 2.4, Palette.TIMBER)
		pen.stroke(Vector2(17, -40), Vector2(17, -36), 1.4, Palette.TIMBER, false)
		pen.lantern(Vector2(17, -30), 4.5)
		pen.circle(Vector2(0, -67), 26.0, Palette.BRASS)
		_clock_face(pen, Vector2(0, -67), 20.5)
		pen.poly(PackedVector2Array([Vector2(-9, -91), Vector2(9, -91), Vector2(0, -97)]), Palette.ROOF_CLAY)
		return
	pen.box(-4, -44, 4, 0, Palette.TIMBER)
	for x: float in [-10.0, 10.0]:
		pen.stroke(Vector2(x, -42), Vector2(x, -26), 1.2, Palette.IRON, false)
		pen.ellipse(Vector2(x, -20), 3.6, 6.5, Palette.BARK)
		pen.detail(Vector2(x - 2.5, -22), Vector2(x + 2.5, -18), 1.0, Palette.TIMBER)
		pen.detail(Vector2(x + 2.5, -22), Vector2(x - 2.5, -18), 1.0, Palette.TIMBER)
	pen.box(-16, -74, 16, -42, Palette.WOOD)
	pen.detail(Vector2(-13, -46), Vector2(13, -46), 1.4, Palette.TIMBER)
	_clock_face(pen, Vector2(0, -56), 9.5)
	# The steep roof, carved at the eaves, and the cuckoo's door under its peak.
	pen.poly(PackedVector2Array([Vector2(-23, -72), Vector2(23, -72), Vector2(0, -98)]), Palette.ROOF_CLAY)
	pen.detail_path(PackedVector2Array([Vector2(-19, -75), Vector2(-16, -78), Vector2(-13, -75), Vector2(-10, -78), Vector2(-7, -75)]), 1.2, Palette.PLASTER)
	pen.detail_path(PackedVector2Array([Vector2(7, -75), Vector2(10, -78), Vector2(13, -75), Vector2(16, -78), Vector2(19, -75)]), 1.2, Palette.PLASTER)
	pen.box(-4, -88, 4, -80, Palette.TIMBER)
	pen.circle(Vector2(6, -85), 3.4, Palette.PLASTER)
	pen.poly(PackedVector2Array([Vector2(9, -86), Vector2(14, -85), Vector2(9, -84)]), Palette.ROOF_CLAY)
	pen.stroke(Vector2(-22, -72), Vector2(-22, -66), 1.4, Palette.TIMBER, false)
	pen.lantern(Vector2(-22, -60), 4.5)


## A tall case clock: a plinth on bracket feet, a slim trunk with a lit
## window and a brass pendulum, and a hood much wider than the trunk, with
## the face, an arched top and a brass ball at each shoulder. The wide hood
## over a slim waist keeps it apart from the Lighthouse's tapering tower.
static func _grandfather_clock(pen: InkPen) -> void:
	pen.poly(PackedVector2Array([Vector2(-19, 0), Vector2(-19, -4), Vector2(-16, -16), Vector2(16, -16), Vector2(19, -4), Vector2(19, 0),
		Vector2(12, 0), Vector2(10, -4), Vector2(-10, -4), Vector2(-12, 0)]), Palette.WOOD)
	pen.box(-9, -60, 9, -16, Palette.WOOD)
	pen.glow(Vector2(0, -38), 14.0, Palette.GLOW, 0.8)
	pen.box(-5, -54, 5, -22, Palette.GLASS)
	pen.detail(Vector2(0, -52), Vector2(0, -32), 1.4, Palette.BRASS)
	pen.circle(Vector2(0, -29), 3.6, Palette.BRASS)
	var hood: PackedVector2Array = PackedVector2Array([Vector2(-16, -58), Vector2(16, -58), Vector2(28, -64), Vector2(28, -82)])
	hood.append_array(InkPen.arc_pts(Vector2(0, -82), 28.0, 13.0, 0.0, -PI, 14))
	hood.append(Vector2(-28, -64))
	pen.poly(hood, Palette.WOOD)
	pen.detail_path(InkPen.arc_pts(Vector2(0, -82), 22.0, 9.0, PI * 1.1, PI * 1.9, 8), 1.2, Palette.TIMBER)
	for side: float in [-1.0, 1.0]:
		pen.circle(Vector2(31.0 * side, -84), 3.6, Palette.BRASS)
	_clock_face(pen, Vector2(0, -72), 11.0)


## A round cream clock face centered on `c`, `r` units across, with hour
## ticks and two ink hands.
static func _clock_face(pen: InkPen, c: Vector2, r: float) -> void:
	pen.circle(c, r, Palette.PLASTER)
	for k: int in 4:
		var a: float = float(k) * PI * 0.5
		var d: Vector2 = Vector2(cos(a), sin(a))
		pen.detail(c + d * r * 0.72, c + d * r * 0.9, 1.2, Palette.INK_LINE)
	pen.detail_path(PackedVector2Array([c + Vector2(0, -r * 0.68), c, c + Vector2(r * 0.5, r * 0.15)]), 1.6, Palette.INK_LINE)


## A thistle shaped creature: a round scaly bulb with the eyes, a narrow neck
## and a cup holding a brush of spines, and spiky leaf arms out to the sides.
## It bobs; the spines shiver.
static func _popthorn(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = _bob(frame, 3.0)
	var dark: Color = Palette.CREATURE_POP.darkened(0.25)
	_feet(pen, [-8.0, 8.0], dark, frame, 7.0)
	# Spiky leaf arms: smooth below, toothed along the top edge.
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(12.0 * side, 12 + b)
		var tip: Vector2 = Vector2(38.0 * side, -10 + b)
		var d: Vector2 = (tip - base).normalized()
		var n: Vector2 = Vector2(d.y, -d.x) * side
		var length: float = base.distance_to(tip)
		var pts: PackedVector2Array = PackedVector2Array([base])
		for i: int in range(1, 8):
			var t: float = float(i) / 8.0
			var w: float = 6.0 * sin(PI * t) + (4.0 if i % 2 == 1 else 0.0)
			pts.append(base + d * length * t + n * w)
		pts.append(tip)
		for i: int in range(7, 0, -1):
			var t: float = float(i) / 8.0
			pts.append(base + d * length * t - n * 4.0 * sin(PI * t))
		if side < 0.0:
			pts.reverse()
		pen.poly(pts, dark)
	# The spine brush, shivering a little each frame.
	var shiver: float = [0.0, 0.05, 0.0, -0.05][frame]
	var c: Vector2 = Vector2(0, -12 + b)
	var brush: PackedVector2Array = PackedVector2Array([c + Vector2(-13, -2)])
	for i: int in 9:
		var a: float = lerpf(-1.05, 1.05, float(i) / 8.0) + shiver
		brush.append(c + Vector2(sin(a), -cos(a)) * 31.0)
		if i < 8:
			var m: float = a + 1.05 / 8.0
			brush.append(c + Vector2(sin(m), -cos(m)) * 19.0)
	brush.append(c + Vector2(13, -2))
	pen.poly(brush, Palette.CREATURE_POP_SPINE)
	pen.poly(PackedVector2Array([Vector2(-8, 0 + b), Vector2(8, 0 + b), Vector2(16, -15 + b), Vector2(-16, -15 + b)]), Palette.CREATURE_POP)
	pen.circle(Vector2(0, 15 + b), 20.0, Palette.CREATURE_POP)
	for k: int in 3:
		var y: float = 8.0 + 7.0 * float(k)
		pen.detail_path(PackedVector2Array([Vector2(-14, y + b), Vector2(-9, y - 3 + b), Vector2(-4, y + b)]), 1.4, dark)
	pen.detail(Vector2(-14, -10 + b), Vector2(14, -10 + b), 1.4, dark)
	pen.eye(Vector2(5, 10 + b), 5.0)
	pen.eye(Vector2(15, 10 + b), 4.4)


## Stout, a small drum strapped on its belly and two thin sticks raised high
## and spread wide, knobs at their tips. Never long ears: the sticks start at
## its hands, not its head. The sticks beat in turn.
static func _drumkin(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 26.0)
	var b: float = _bob(frame, 2.5)
	var dark: Color = Palette.CREATURE_DRUM.darkened(0.25)
	_feet(pen, [-11.0, 11.0], dark, frame, 9.0)
	pen.circle(Vector2(-2, 10 + b), 25.0, Palette.CREATURE_DRUM)
	pen.eye(Vector2(6, -4 + b), 5.0)
	pen.eye(Vector2(16, -4 + b), 4.4)
	# Each stick: raised high, or down on the drum on its beat.
	for k: int in 2:
		var side: float = -1.0 if k == 0 else 1.0
		var down: bool = (frame == 1 and k == 0) or (frame == 3 and k == 1)
		var shoulder: Vector2 = Vector2(-2.0 + 20.0 * side, 0 + b)
		var hand: Vector2 = shoulder + (Vector2(2.0 * side, 6) if down else Vector2(4.0 * side, -11))
		var tip: Vector2 = Vector2(6.0 * side, 12 + b) if down else hand + Vector2(13.0 * side, -27)
		pen.stroke(shoulder, hand, 6.0, Palette.CREATURE_DRUM)
		pen.stroke(hand, tip, 2.4, Palette.TIMBER)
		pen.circle(tip, 4.4, Palette.CREATURE_DRUM_SKIN)
		pen.circle(hand, 4.0, Palette.CREATURE_DRUM)
	# The drum: a short cylinder on the belly, its lacing in a zigzag.
	pen.box(-14, 16 + b, 22, 30 + b, Palette.CREATURE_DRUM_SKIN)
	pen.ellipse(Vector2(4, 16 + b), 18.0, 4.0, Palette.CREATURE_DRUM_SKIN)
	var lace: PackedVector2Array = PackedVector2Array()
	for i: int in 7:
		lace.append(Vector2(-12.0 + 5.5 * float(i), (21.0 if i % 2 == 0 else 28.0) + b))
	pen.detail_path(lace, 1.4, dark)


## A hunched sneak on tiptoe, leaning forward: one long arm reaching out in
## front, a pouch at its hip and a tail curling up behind into a hook. No mask
## and no stripes. It tiptoes; the reaching hand twitches.
static func _pickpocket(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(2, 37), 24.0)
	var b: float = _bob(frame, 2.0)
	var dark: Color = Palette.CREATURE_PICK.darkened(0.25)
	pen.path(PackedVector2Array([Vector2(-10, 20 + b), Vector2(-26, 18 + b), Vector2(-36, 8 + b), Vector2(-37, -4 + b), Vector2(-32, -10 + b), Vector2(-27, -6 + b)]), 4.5, Palette.CREATURE_PICK)
	# Legs on tiptoe, stepping in turn.
	for k: int in 2:
		var x: float = -4.0 + 14.0 * float(k)
		var step: float = 3.0 if (frame + k) % 2 == 1 else -1.0
		pen.stroke(Vector2(x, 18 + b), Vector2(x + step, 31), 4.5, dark)
		pen.poly(PackedVector2Array([Vector2(x + step - 3, 30), Vector2(x + step + 6, 33), Vector2(x + step + 1, 36), Vector2(x + step - 3, 35)]), dark)
	pen.rotate_about(Vector2(2, 14 + b), 0.55)
	pen.ellipse(Vector2(2, 6 + b), 15.0, 21.0, Palette.CREATURE_PICK)
	pen.unrotate()
	pen.circle(Vector2(20, -9 + b), 12.0, Palette.CREATURE_PICK)
	pen.eye(Vector2(23, -11 + b), 4.6)
	pen.eye(Vector2(31, -10 + b), 3.9)
	# The pouch at its hip, tied at the top.
	var pouch: PackedVector2Array = InkPen.arc_pts(Vector2(-6, 20 + b), 8.0, 7.0, -PI * 0.15, PI * 1.15, 10)
	pouch.append(Vector2(-9, 12 + b))
	pouch.append(Vector2(-3, 12 + b))
	pen.poly(pouch, Palette.CREATURE_PICK_POUCH)
	pen.detail(Vector2(-10, 14 + b), Vector2(-2, 14 + b), 1.4, dark)
	# The long reaching arm and its open hand, which twitches.
	var twitch: Vector2 = [Vector2(0, 0), Vector2(2, -2), Vector2(0, 0), Vector2(1, 2)][frame]
	var hand: Vector2 = Vector2(42, 4 + b) + twitch
	pen.path(PackedVector2Array([Vector2(16, 4 + b), Vector2(30, 6 + b), hand]), 4.5, Palette.CREATURE_PICK)
	for d: Vector2 in [Vector2(6, -5), Vector2(7, 0), Vector2(5, 4)]:
		pen.stroke(hand, hand + d + Vector2(0, twitch.y * 0.5), 2.4, Palette.CREATURE_PICK)
	pen.circle(hand, 4.0, Palette.CREATURE_PICK)


## A huge round drummer: a big bass drum on its belly sticking out in front,
## and two mallets with round heads raised high over its head. The mallets
## beat the drum in turn.
static func _boomtum(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 48.0)
	var dark: Color = Palette.BOSS_BOOM.darkened(0.3)
	for k: int in 2:
		var x: float = -22.0 + 32.0 * float(k)
		var lift: float = -3.0 if (frame + k) % 2 == 1 and frame % 2 == 1 else 0.0
		pen.ellipse(Vector2(x, 32 + lift), 12.0, 5.5, dark)
	pen.circle(Vector2(-6, 2), 32.0, Palette.BOSS_BOOM)
	pen.eye(Vector2(4, -21), 5.6)
	pen.eye(Vector2(17, -20), 4.8)
	# Each mallet: raised high, or down on the drum's top on its beat, under
	# the eyes.
	for k: int in 2:
		var side: float = -1.0 if k == 0 else 1.0
		var down: bool = (frame == 1 and k == 0) or (frame == 3 and k == 1)
		var shoulder: Vector2 = Vector2(-6.0 + 26.0 * side, -8)
		var hand: Vector2 = shoulder + Vector2(4.0 * side, -22)
		var head: Vector2 = hand + Vector2(8.0 * side, -18)
		if down:
			hand = Vector2(-12, 0) if k == 0 else Vector2(36, -14)
			head = Vector2(12, -4) if k == 0 else Vector2(30, -4)
		pen.stroke(shoulder, hand, 9.0, Palette.BOSS_BOOM)
		pen.stroke(hand, head, 3.0, Palette.TIMBER)
		pen.circle(head, 7.0, Palette.BOSS_BOOM_MALLET)
		pen.circle(hand, 5.5, Palette.BOSS_BOOM)
	# The bass drum: a deep shell on the belly, its near head toward the front.
	pen.box(10, 3, 36, 32, Palette.BOSS_BOOM_DRUM)
	pen.ellipse(Vector2(36, 17.5), 7.0, 14.5, Palette.BOSS_BOOM_DRUM)
	pen.detail_path(_closed(InkPen.ellipse_pts(Vector2(36, 17.5), 4.0, 11.0, 14)), 1.4, dark)
	var lace: PackedVector2Array = PackedVector2Array()
	for i: int in 6:
		lace.append(Vector2(13.0 + 4.6 * float(i), (7.0 if i % 2 == 0 else 28.0)))
	pen.detail_path(lace, 1.4, dark)


# Region 13, Tenfords (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A tall narrow stone tower with an arched passage right through its foot,
## a slate pyramid roof and a small honey swallowtail flag on the peak. The
## passage is cut out of the wall's outline, so it shows in one flat color.
## No merlons. Tier 3 turns it wide and squat: sloping buttresses on both
## sides under a low hipped roof (Stone Gatehouse), or keeps the tower and
## hangs a round turret with a cone cap on each of its upper corners
## (Barbican).
static func _gatehouse(pen: InkPen, spec: int) -> void:
	if spec == 0:
		for side: float in [-1.0, 1.0]:
			var buttress: PackedVector2Array = PackedVector2Array([Vector2(-44.0 * side, 0), Vector2(-24.0 * side, 0),
				Vector2(-24.0 * side, -40), Vector2(-30.0 * side, -40)])
			if side > 0.0:
				buttress.reverse()
			pen.poly(buttress, Palette.STONE)
			pen.detail(Vector2(-36.0 * side, -14), Vector2(-26.0 * side, -14), 1.2, Palette.STONE_DARK)
			pen.detail(Vector2(-33.0 * side, -28), Vector2(-26.0 * side, -28), 1.2, Palette.STONE_DARK)
		# A wide arch, so the passage still shows through the squat walls.
		_gate_wall(pen, 26.0, -50.0, 14.0, -34.0)
		pen.window(-4, -48, 4, -41)
		pen.poly(PackedVector2Array([Vector2(-33, -48), Vector2(33, -48), Vector2(21, -64), Vector2(-21, -64)]), Palette.ROOF_SLATE)
		pen.detail(Vector2(-26, -56), Vector2(26, -56), 1.2, Palette.INK_LINE)
		_swallowtail(pen, Vector2(0, -64))
		return
	var top: float = -58.0 if spec == 1 else -64.0
	var rise: float = 24.0 if spec == 1 else 26.0
	_gate_wall(pen, 16.0, top, 8.0, -24.0)
	pen.window(-4, top + 12.0, 4, top + 22.0)
	if spec == 1:
		# Round turrets on corbels at the tower's upper corners, each under a
		# cone cap: the tower stays narrow at its foot and grows wide at the
		# top, never a wide house under a roof.
		for side: float in [-1.0, 1.0]:
			var x: float = 26.0 * side
			pen.poly(PackedVector2Array([Vector2(x - 9.0, -36), Vector2(x + 9.0, -36), Vector2(x + 2.0, -24), Vector2(x - 2.0, -24)]), Palette.STONE)
			pen.box(x - 9.0, -56, x + 9.0, -36, Palette.STONE)
			pen.detail(Vector2(x - 7.0, -46), Vector2(x + 7.0, -46), 1.2, Palette.STONE_DARK)
			pen.detail(Vector2(x, -50), Vector2(x, -42), 2.0, Palette.INK_LINE)
			pen.poly(PackedVector2Array([Vector2(x - 12.0, -54), Vector2(x + 12.0, -54), Vector2(x, -78)]), Palette.ROOF_SLATE)
	pen.poly(PackedVector2Array([Vector2(-22, top + 2.0), Vector2(22, top + 2.0), Vector2(0, top - rise)]), Palette.ROOF_SLATE)
	pen.detail(Vector2(-13, top - 8.0), Vector2(13, top - 8.0), 1.2, Palette.INK_LINE)
	_swallowtail(pen, Vector2(0, top - rise + 2.0))


## A stone wall `half` units each side, from the ground up to `top`, with an
## arched passage `gap` units each side through its foot, up to `arch`. The
## passage is a notch in the outline, dark inside, with stone courses round it.
static func _gate_wall(pen: InkPen, half: float, top: float, gap: float, arch: float) -> void:
	var arc: PackedVector2Array = InkPen.arc_pts(Vector2(0, arch + gap), gap, gap, PI, TAU, 10)
	var wall: PackedVector2Array = PackedVector2Array([Vector2(-half, 0), Vector2(-gap, 0)])
	wall.append_array(arc)
	wall.append_array(PackedVector2Array([Vector2(gap, 0), Vector2(half, 0), Vector2(half, top), Vector2(-half, top)]))
	pen.poly(wall, Palette.STONE)
	var passage: PackedVector2Array = arc.duplicate()
	passage.append(Vector2(gap, 0))
	passage.append(Vector2(-gap, 0))
	pen.detail_poly(passage, Palette.THICKET)
	pen.detail_path(InkPen.arc_pts(Vector2(0, arch + gap), gap + 3.0, gap + 3.0, PI, TAU, 10), 1.4, Palette.STONE_DARK)
	var y: float = -12.0
	var row: int = 0
	while y > top + 4.0:
		var x0: float = -half + 2.0
		var x1: float = half - 2.0
		if y > arch - 3.0:
			pen.detail(Vector2(x0, y), Vector2(-gap - 3.0, y), 1.2, Palette.STONE_DARK)
			pen.detail(Vector2(gap + 3.0, y), Vector2(x1, y), 1.2, Palette.STONE_DARK)
		else:
			pen.detail(Vector2(x0, y), Vector2(x1, y), 1.2, Palette.STONE_DARK)
		var jx: float = -half * 0.5 if row % 2 == 0 else half * 0.5
		if y - 12.0 > top + 1.0 and (y < arch - 2.0 or absf(jx) > gap + 4.0):
			pen.detail(Vector2(jx, y), Vector2(jx, y - 12.0), 1.2, Palette.STONE_DARK)
		y -= 12.0
		row += 1


## A small honey swallowtail flag on an iron pole standing on `foot`: a
## notched cloth, never a red triangle, which is a tier pennant.
static func _swallowtail(pen: InkPen, foot: Vector2) -> void:
	var tip: Vector2 = foot + Vector2(0, -14)
	pen.stroke(foot, tip, 1.6, Palette.IRON)
	pen.poly(PackedVector2Array([tip + Vector2(1, 0), tip + Vector2(15, 0), tip + Vector2(11, 4), tip + Vector2(15, 8), tip + Vector2(1, 8)]), Palette.HONEY)


## A wide white drum on a short braced pole, two rows of little arched doors
## with a perch under each row, under a wide clay mushroom roof with a small
## cupola. Two doves sit on the roof's rim. Tier 3 swaps the roof for a brass
## crown (Royal Dovecote), or widens the drum and brings four doves (Dove
## Flock).
static func _dovecote(pen: InkPen, spec: int) -> void:
	var half: float = 33.0 if spec == 1 else 26.0
	var bottom: float = -28.0
	var top: float = -58.0
	pen.box(-4, bottom, 4, 0, Palette.TIMBER)
	for side: float in [-1.0, 1.0]:
		pen.stroke(Vector2(17.0 * side, 0), Vector2(3.0 * side, -18), 3.0, Palette.TIMBER)
	var drum: PackedVector2Array = PackedVector2Array([Vector2(-half, top), Vector2(half, top)])
	drum.append_array(InkPen.arc_pts(Vector2(0, bottom), half, 5.0, 0.0, PI, 12))
	pen.poly(drum, Palette.PLASTER)
	pen.detail(Vector2(-half + 2.0, top + 3.0), Vector2(half - 2.0, top + 3.0), 1.4, Palette.PLASTER_SHADE)
	for row: int in 2:
		var foot: float = bottom - 3.0 - 13.0 * float(row)
		var n: int = 5 if spec == 1 else 4
		for k: int in n:
			var x: float = (float(k) - float(n - 1) * 0.5) * 11.0 + (5.5 if row == 1 and n == 4 else 0.0)
			if absf(x) + 4.0 > half:
				continue
			var door: PackedVector2Array = InkPen.arc_pts(Vector2(x, foot - 5.0), 2.8, 2.8, PI, TAU, 6)
			door.append(Vector2(x + 2.8, foot))
			door.append(Vector2(x - 2.8, foot))
			pen.detail_poly(door, Palette.THICKET)
		pen.detail(Vector2(-half + 3.0, foot + 1.0), Vector2(half - 3.0, foot + 1.0), 1.4, Palette.TIMBER)
	if spec == 0:
		_crown(pen, top)
		for side: float in [-1.0, 1.0]:
			_dove(pen, Vector2((half - 3.0) * side, top), side)
		return
	var rx: float = half + 12.0
	var cap: PackedVector2Array = InkPen.arc_pts(Vector2(0, top + 2.0), rx, 22.0, PI, TAU, 18)
	cap.append_array(InkPen.arc_pts(Vector2(0, top + 2.0), rx, 4.0, 0.0, PI, 12).slice(1, 12))
	pen.poly(cap, Palette.ROOF_CLAY)
	pen.detail_path(InkPen.arc_pts(Vector2(0, top + 2.0), rx - 8.0, 14.0, PI * 1.15, PI * 1.4, 6), 1.6, Palette.ROOF_CLAY.lightened(0.25))
	# The cupola on the crown of the roof.
	pen.box(-5, top - 26.0, 5, top - 18.0, Palette.PLASTER)
	pen.detail_poly(InkPen.arc_pts(Vector2(0, top - 21.0), 2.0, 2.0, PI, TAU, 4) + PackedVector2Array([Vector2(2, top - 18.5), Vector2(-2, top - 18.5)]), Palette.THICKET)
	pen.poly(InkPen.arc_pts(Vector2(0, top - 26.0), 7.0, 6.0, PI, TAU, 8), Palette.ROOF_CLAY)
	pen.circle(Vector2(0, top - 34.0), 2.0, Palette.TIMBER)
	var sits: Array[float] = [-1.0, 1.0]
	for side: float in sits:
		var x: float = (half + 6.0) * side
		var y: float = top + 2.0 - 22.0 * sqrt(maxf(0.0, 1.0 - (x / rx) * (x / rx)))
		_dove(pen, Vector2(x, y + 1.0), side)
	if spec == 1:
		# Two more doves on perches out from the drum.
		for side: float in sits:
			var x: float = (half + 2.0) * side
			pen.stroke(Vector2((half - 2.0) * side, bottom - 8.0), Vector2((half + 8.0) * side, bottom - 8.0), 1.6, Palette.TIMBER)
			_dove(pen, Vector2(x + 3.0 * side, bottom - 9.0), side)


## The Royal Dovecote's brass crown over the drum, its band on `top`: five
## points with a ball on each, the middle one tallest.
static func _crown(pen: InkPen, top: float) -> void:
	var tips: Array[Vector2] = [Vector2(-30, top - 26.0), Vector2(-15, top - 28.0), Vector2(0, top - 32.0), Vector2(15, top - 28.0), Vector2(30, top - 26.0)]
	var pts: PackedVector2Array = PackedVector2Array([Vector2(-28, top + 2.0), Vector2(28, top + 2.0)])
	for i: int in range(tips.size() - 1, -1, -1):
		pts.append(tips[i])
		if i > 0:
			pts.append(Vector2((tips[i].x + tips[i - 1].x) * 0.5, top - 12.0))
	pen.poly(pts, Palette.BRASS)
	pen.box(-28, top - 6.0, 28, top + 2.0, Palette.BRASS)
	for k: int in 3:
		pen.detail_circle(Vector2(-14.0 + 14.0 * float(k), top - 2.0), 2.2, Palette.ROOF_CLAY)
	for t: Vector2 in tips:
		pen.circle(t + Vector2(0, -2.5), 3.0, Palette.BRASS)


## A small cream dove sitting with its feet on `foot`, facing `side` (1 right,
## -1 left): a round body, a small head with a beak, a tail behind.
static func _dove(pen: InkPen, foot: Vector2, side: float) -> void:
	var tail: PackedVector2Array = PackedVector2Array([foot + Vector2(-3.0 * side, -5), foot + Vector2(-12.0 * side, -8), foot + Vector2(-11.0 * side, -3)])
	tail.append(foot + Vector2(-3.0 * side, -2))
	if side < 0.0:
		tail.reverse()
	pen.poly(tail, Palette.PLASTER)
	pen.ellipse(foot + Vector2(0, -4.5), 6.5, 4.5, Palette.PLASTER)
	pen.circle(foot + Vector2(5.0 * side, -10), 3.2, Palette.PLASTER)
	pen.detail(foot + Vector2(8.0 * side, -10), foot + Vector2(10.0 * side, -9.5), 1.4, Palette.ROOF_CLAY)
	pen.detail_path(PackedVector2Array([foot + Vector2(-3.0 * side, -6), foot + Vector2(0, -3), foot + Vector2(3.0 * side, -5)]), 1.2, Palette.PLASTER_SHADE)


## A small round body high on two long stilts, holding their tops, its short
## legs standing on the stilts' foot pegs. The stilts stride in turn: the
## lifted one swings forward.
static func _stiltwalker(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = _bob(frame, 2.0)
	var dark: Color = Palette.CREATURE_STILT.darkened(0.25)
	# Each stilt's foot: x on the ground and how high it is lifted.
	var feet: Array[Vector3] = [Vector3(-14, 14, 0), Vector3(-6, 10, -5), Vector3(14, -14, 0), Vector3(10, -6, 5)]
	var f: Vector3 = feet[frame]
	for k: int in 2:
		var x: float = f.x if k == 0 else f.y
		var lift: float = maxf(0.0, f.z * (1.0 if k == 0 else -1.0)) * 1.2
		var side: float = -1.0 if k == 0 else 1.0
		var hand: Vector2 = Vector2(13.0 * side, -12 + b)
		var foot: Vector2 = Vector2(x, 35.0 - lift)
		var peg: Vector2 = hand.lerp(foot, 0.48)
		pen.stroke(hand + (hand - foot).normalized() * 6.0, foot, 3.2, Palette.CREATURE_STILT_POLE)
		pen.box(foot.x - 3.5, foot.y - 2.0, foot.x + 3.5, foot.y + 1.5, Palette.CREATURE_STILT_POLE)
		pen.stroke(peg + Vector2(-4, 0), peg + Vector2(4, 0), 2.4, Palette.CREATURE_STILT_POLE)
		pen.stroke(Vector2(5.0 * side, -8 + b), peg + Vector2(0, -2), 3.6, dark)
	pen.circle(Vector2(0, -22 + b), 15.0, Palette.CREATURE_STILT)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-4, -30 + b), 6.0, 3.5, 10), Palette.CREATURE_STILT.lightened(0.25))
	for side: float in [-1.0, 1.0]:
		pen.stroke(Vector2(10.0 * side, -20 + b), Vector2(13.0 * side, -13 + b), 3.6, Palette.CREATURE_STILT)
	pen.eye(Vector2(5, -25 + b), 4.4)
	pen.eye(Vector2(13, -24 + b), 3.8)


## A round body on two long jointed legs with knobbly knees and long flat
## feet. It high steps: on frames 1 and 3 one knee comes up high in front of
## the body, the foot hanging below it, and the body rises. The raised knee
## stays inside the box.
static func _highstep(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 40.0)
	var raised: int = -1 if frame % 2 == 0 else (0 if frame == 1 else 1)
	var b: float = -3.0 if raised >= 0 else 0.0
	var dark: Color = Palette.BOSS_HIGH.darkened(0.3)
	var stride: float = 8.0 if frame == 0 else -8.0
	for k: int in 2:
		if k == raised:
			continue
		var hip: Vector2 = Vector2(-10.0 + 20.0 * float(k), 8 + b)
		var foot: Vector2 = Vector2(hip.x + (stride if k == 0 else -stride) * (0.0 if raised >= 0 else 1.0), 33)
		_jointed_leg(pen, hip, (hip + foot) * 0.5 + Vector2(7, 0), foot, dark)
	pen.circle(Vector2(0, -14 + b), 27.0, Palette.BOSS_HIGH)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-9, -26 + b), 11.0, 6.0, 12), Palette.BOSS_HIGH.lightened(0.25))
	for d: Vector2 in [Vector2(-6, -40), Vector2(0, -42), Vector2(6, -40)]:
		pen.detail(Vector2(d.x * 0.6, -36 + b), Vector2(d.x, d.y + b), 2.0, dark)
	pen.eye(Vector2(10, -20 + b), 5.6)
	pen.eye(Vector2(21, -19 + b), 4.8)
	if raised >= 0:
		var hip: Vector2 = Vector2(-10.0 + 20.0 * float(raised), 8 + b)
		var knee: Vector2 = Vector2(hip.x + 24.0, -2 + b)
		_jointed_leg(pen, hip, knee, knee + Vector2(3, 21), dark)


## One long leg: a thigh from `hip` to a knobbly `knee`, a shin down to a long
## flat foot whose toes point forward.
static func _jointed_leg(pen: InkPen, hip: Vector2, knee: Vector2, foot: Vector2, col: Color) -> void:
	pen.stroke(hip, knee, 6.0, col)
	pen.stroke(knee, foot, 5.0, col)
	pen.circle(knee, 4.6, col)
	pen.ellipse(foot + Vector2(5, 0), 9.5, 3.4, col)


# Region 14, Breezy Downs (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A narrow wooden cupola with louvres and a small lit window, on a stone
## plinth under a round lead cap. From the cap an iron mast rises through
## small compass arms ending in brass balls to a long brass arrow with a
## fletched swallowtail tail, pointing right. A thin mast with a long arrow on
## a short base: nothing like the Rooster Coop's wide box with a bird. No
## rooster and no crescent. Tier 3 sets a longer arrow higher over a second,
## wider cross of arms (Tall Vane), or swaps the arrow's head for a big four
## blade pinwheel spinning at the front of the shaft (Whirling Vane). The
## pinwheel stands out to the side: on top of the mast it sat inside the
## outline of the Lighthouse's Storm Lamp.
static func _weather_vane(pen: InkPen, spec: int) -> void:
	pen.box(-18, -12, 18, 0, Palette.STONE)
	pen.detail(Vector2(-15, -6), Vector2(15, -6), 1.2, Palette.STONE_DARK)
	pen.box(-11, -42, 11, -12, Palette.WOOD)
	for k: int in 3:
		var y: float = -15.0 - 4.0 * float(k)
		pen.detail(Vector2(-8, y), Vector2(8, y - 2.0), 1.6, Palette.TIMBER)
	pen.window(-4, -38, 4, -29)
	pen.poly(InkPen.arc_pts(Vector2(0, -41), 14.0, 11.0, PI, TAU, 12), Palette.ROOF_SLATE)
	var top: float = -80.0 if spec == 1 else (-89.0 if spec == 0 else -82.0)
	pen.stroke(Vector2(0, -51), Vector2(0, top), 2.6, Palette.IRON)
	_vane_arms(pen, -60.0, 15.0)
	if spec == 0:
		_vane_arms(pen, -73.0, 27.0)
		_vane_arrow(pen, -89.0, -48.0, 49.0, 8.5)
	elif spec == 1:
		_vane_arrow(pen, -80.0, -42.0, 27.0, 11.0, false)
		_pinwheel(pen, Vector2(27, -80), 22.0)
	else:
		_vane_arrow(pen, -82.0, -38.0, 40.0, 11.0)


## A cross of compass arms on the mast at `y`, `half` units each side, with a
## brass ball at each end.
static func _vane_arms(pen: InkPen, y: float, half: float) -> void:
	pen.stroke(Vector2(-half, y), Vector2(half, y), 1.8, Palette.IRON)
	for x: float in [-half, half]:
		pen.circle(Vector2(x, y), 3.2, Palette.BRASS)


## The vane's brass arrow along `y`, from its tail at `back` to its head's tip
## at `front`: a shaft, a pointed head, and a fletched swallowtail tail
## `half` units above and below the shaft, notched at the back. With no
## `head` the shaft runs to `front`, for the Whirling Vane's pinwheel.
static func _vane_arrow(pen: InkPen, y: float, back: float, front: float, half: float, head: bool = true) -> void:
	pen.stroke(Vector2(back + 12.0, y), Vector2(front - (12.0 if head else 0.0), y), 2.4, Palette.BRASS)
	if head:
		pen.poly(PackedVector2Array([Vector2(front - 15.0, y - 7.0), Vector2(front, y), Vector2(front - 15.0, y + 7.0)]), Palette.BRASS)
	pen.poly(PackedVector2Array([Vector2(back + 22.0, y - 3.0), Vector2(back + 10.0, y - half), Vector2(back, y - half), Vector2(back + 9.0, y),
		Vector2(back, y + half), Vector2(back + 10.0, y + half), Vector2(back + 22.0, y + 3.0)]), Palette.BRASS)
	for side: float in [-1.0, 1.0]:
		for k: int in 2:
			var x: float = back + 8.0 + 6.0 * float(k)
			pen.detail(Vector2(x + 6.0, y + 2.0 * side), Vector2(x, y + (half - 2.0) * side), 1.2, Palette.WOOD)


## A four blade pinwheel on its hub at `c`, `r` units across: blades turned to
## the diagonals, each sweeping round the same way, brass and clay in turn,
## so it reads as a pinwheel, never as a four point sparkle.
static func _pinwheel(pen: InkPen, c: Vector2, r: float) -> void:
	for k: int in 4:
		var a: float = PI * 0.25 + PI * 0.5 * float(k)
		var blade: PackedVector2Array = PackedVector2Array([c, c + Vector2(cos(a), sin(a)) * r,
			c + Vector2(cos(a + 0.8), sin(a + 0.8)) * r * 0.72, c + Vector2(cos(a + 1.35), sin(a + 1.35)) * r * 0.3])
		pen.poly(blade, Palette.BRASS if k % 2 == 0 else Palette.ROOF_CLAY)
	pen.circle(c, 3.4, Palette.IRON)


## A small plaster hut with a clay roof and a lit window, a timber winch post
## beside it with a reel and a crank, and from the reel a string rising to a
## honey and clay diamond kite at the upper right, with a bow tie tail. Tier 3
## flies a square box kite (Box Kite) or three small diamonds on one string
## (Kite Train). The hut and the winch never change.
static func _kite_post(pen: InkPen, spec: int) -> void:
	pen.box(-38, -24, -8, 0, Palette.PLASTER)
	pen.poly(PackedVector2Array([Vector2(-43, -22), Vector2(-3, -22), Vector2(-23, -42)]), Palette.ROOF_CLAY)
	pen.door(Vector2(-29, 0), 4.5, 13.0, Palette.WOOD)
	pen.window(-19, -18, -12, -11)
	pen.box(5, -40, 11, 0, Palette.TIMBER)
	pen.circle(Vector2(8, -30), 7.5, Palette.WOOD)
	for k: int in 3:
		var a: float = PI * float(k) / 3.0
		pen.detail(Vector2(8, -30) + Vector2(cos(a), sin(a)) * 6.0, Vector2(8, -30) - Vector2(cos(a), sin(a)) * 6.0, 1.2, Palette.TIMBER)
	pen.path(PackedVector2Array([Vector2(8, -30), Vector2(17, -26), Vector2(17, -20)]), 2.0, Palette.IRON)
	var string: PackedVector2Array = PackedVector2Array()
	if spec == 0:
		string = PackedVector2Array([Vector2(12, -36), Vector2(15, -52), Vector2(19, -67)])
	elif spec == 1:
		string = PackedVector2Array([Vector2(12, -36), Vector2(16, -50), Vector2(27, -68), Vector2(40, -86)])
	else:
		string = PackedVector2Array([Vector2(12, -36), Vector2(17, -52), Vector2(22, -65)])
	pen.path(string, 1.4, Palette.INK_LINE, false)
	if spec == 0:
		_box_kite(pen, 18.0, -96.0, 28.0)
	elif spec == 1:
		for c: Vector2 in [Vector2(16, -55), Vector2(28, -71), Vector2(40, -87)]:
			_kite(pen, c, 7.5, 9.0)
	else:
		_kite(pen, Vector2(32, -76), 14.0, 20.0)
		var tail: PackedVector2Array = PackedVector2Array([Vector2(33, -56), Vector2(37, -49), Vector2(34, -42), Vector2(39, -35), Vector2(36, -28)])
		pen.path(tail, 1.2, Palette.INK_LINE, false)
		_tail_bow(pen, Vector2(37, -49), Palette.HONEY)
		_tail_bow(pen, Vector2(36.5, -38.5), Palette.PLASTER)


## A diamond kite centered on `c`, `half_w` units each side and `half_h` up
## and down, leaning a little: honey, with two opposite quarters in clay and
## its two cross spars.
static func _kite(pen: InkPen, c: Vector2, half_w: float, half_h: float) -> void:
	var top: Vector2 = c + Vector2(-1.0, -half_h)
	var right: Vector2 = c + Vector2(half_w, -half_h * 0.1)
	var bottom: Vector2 = c + Vector2(1.0, half_h)
	var left: Vector2 = c + Vector2(-half_w, half_h * 0.1)
	pen.poly(PackedVector2Array([top, right, bottom, left]), Palette.HONEY)
	var mid: Vector2 = Vector2((left.x + right.x) * 0.5, (top.y + bottom.y) * 0.5 - half_h * 0.2)
	pen.detail_poly(PackedVector2Array([mid, top, right]), Palette.ROOF_CLAY)
	pen.detail_poly(PackedVector2Array([mid, bottom, left]), Palette.ROOF_CLAY)
	pen.detail(top, bottom, 1.2, Palette.TIMBER)
	pen.detail(left, right, 1.2, Palette.TIMBER)


## A small bow tie on a kite's tail, centered on `c`. No outline: at this
## size an ink outline would fill it and its knot would read as two eyes.
static func _tail_bow(pen: InkPen, c: Vector2, col: Color) -> void:
	pen.poly(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(0, -1), c + Vector2(6, -4), c + Vector2(6, 4), c + Vector2(0, 1), c + Vector2(-6, 4)]), col, false)


## A square box kite from the side, its top left corner at (`x`, `y`), `side`
## units each way: a honey band at the top and a clay band at the bottom,
## open between them, on two timber sticks.
static func _box_kite(pen: InkPen, x: float, y: float, side: float) -> void:
	var band: float = side * 0.3
	for stick: float in [x + 1.5, x + side - 1.5]:
		pen.stroke(Vector2(stick, y), Vector2(stick, y + side), 2.0, Palette.TIMBER)
	pen.box(x, y, x + side, y + band, Palette.HONEY)
	pen.box(x, y + side - band, x + side, y + side, Palette.ROOF_CLAY)
	pen.detail(Vector2(x + side * 0.5, y + 1.0), Vector2(x + side * 0.5, y + band - 1.0), 1.2, Palette.TIMBER)
	pen.detail(Vector2(x + side * 0.5, y + side - band + 1.0), Vector2(x + side * 0.5, y + side - 1.0), 1.2, Palette.TIMBER)
	pen.detail(Vector2(x + 2.0, y + band), Vector2(x + side - 2.0, y + side - band), 1.0, Palette.TIMBER)


## A round flyer with stubby wings that flap, its eyes to the front, and
## below it a stone in a net bag on a short cord, which swings as it flies.
## Its shadow lies well below the stone, so it reads as flying.
static func _dropper(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 42), 18.0)
	var up: bool = frame % 2 == 0
	var b: float = -4.0 if up else 0.0
	var swings: Array[float] = [0.0, 5.0, 0.0, -5.0]
	var swing: float = swings[frame]
	var dark: Color = Palette.CREATURE_DROP.darkened(0.22)
	var stone: Vector2 = Vector2(swing, 18.0 + b)
	pen.stroke(Vector2(0, b), stone + Vector2(0, -9), 1.8, dark)
	pen.circle(stone, 9.5, Palette.BOSS_CRAG_ROCK)
	# The net: a few cords across the stone each way, gathered at the top.
	for k: int in 3:
		var d: float = -5.0 + 5.0 * float(k)
		for dir: Vector2 in [Vector2(1, 1).normalized(), Vector2(1, -1).normalized()]:
			var n: Vector2 = Vector2(-dir.y, dir.x)
			var t: float = sqrt(maxf(0.0, 9.0 * 9.0 - d * d))
			pen.detail(stone + n * d - dir * t, stone + n * d + dir * t, 1.2, Palette.INK_LINE)
	pen.detail_circle(stone + Vector2(0, -9), 2.2, Palette.INK_LINE)
	for side: float in [-1.0, 1.0]:
		var tip_y: float = (-30.0 if up else -6.0) + b
		var wing: PackedVector2Array = PackedVector2Array([Vector2(12.0 * side, -24.0 + b), Vector2(28.0 * side, tip_y - 6.0),
			Vector2(36.0 * side, tip_y), Vector2(32.0 * side, tip_y + 7.0), Vector2(14.0 * side, -8.0 + b)])
		pen.poly(wing, dark)
		pen.detail(Vector2(18.0 * side, -16.0 + b), Vector2(30.0 * side, tip_y + 1.0), 1.4, Palette.CREATURE_DROP)
	pen.poly(PackedVector2Array([Vector2(-6, -30 + b), Vector2(-3, -40 + b), Vector2(1, -31 + b), Vector2(5, -39 + b), Vector2(6, -29 + b)]), dark)
	pen.circle(Vector2(0, -14 + b), 19.0, Palette.CREATURE_DROP)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-2, -4 + b), 11.0, 6.0, 12), Palette.CREATURE_DROP.lightened(0.25))
	pen.eye(Vector2(5, -17 + b), 5.0)
	pen.eye(Vector2(15, -16 + b), 4.4)


## A swift seen from above, flying right: a small teardrop body with its eyes
## at the front, a deeply forked tail behind, and two long crescent wings
## swept back, one up and one down. The wings flick, sweeping back and
## opening again. Its shadow lies far below.
static func _dartling(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-4, 44), 18.0)
	var sweeps: Array[float] = [0.0, 0.35, 0.1, 0.5]
	var sweep: float = sweeps[frame]
	var y0: float = -14.0
	var dark: Color = Palette.CREATURE_DART.darkened(0.2)
	# The forked tail sticks out well behind the wingtips, and the head well
	# ahead of the wings, so the outline is a bird, never a crescent moon.
	pen.poly(PackedVector2Array([Vector2(-10, y0 - 4), Vector2(-40, y0 - 13), Vector2(-29, y0), Vector2(-40, y0 + 13), Vector2(-10, y0 + 4)]), dark)
	for side: float in [-1.0, 1.0]:
		var front: Vector2 = Vector2(8, y0 + 4.0 * side)
		var tip: Vector2 = Vector2(-8.0 - 10.0 * sweep, y0 + (42.0 - 8.0 * sweep) * side)
		var back: Vector2 = Vector2(-4, y0 + 4.0 * side)
		var wing: PackedVector2Array = _bezier(front, Vector2(10, y0 + 30.0 * side), tip, 8)
		var trailing: PackedVector2Array = _bezier(tip, Vector2(-2, y0 + 22.0 * side), back, 8)
		wing.append_array(trailing.slice(1))
		pen.poly(wing, dark)
	pen.ellipse(Vector2(4, y0), 19.0, 9.0, Palette.CREATURE_DART)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-1, y0 + 1.0), 10.0, 3.5, 10), Palette.CREATURE_DART.lightened(0.3))
	pen.eye(Vector2(14, y0 - 3.8), 3.2)
	pen.eye(Vector2(14, y0 + 3.8), 3.2)


## A big flyer with wide cloud wings, each a long soft band with a scalloped
## lower edge, a fan tail below its round body, a puff of cloud on its head,
## and a stone sack hanging on a cord below. The wings beat slowly; the sack
## swings. The wingtips stay inside the box. No lightning, no hooked beak.
static func _squallwing(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 51), 30.0)
	var lifts: Array[float] = [0.0, -5.0, -10.0, -5.0]
	var swings: Array[float] = [0.0, 3.0, 0.0, -3.0]
	var lift: float = lifts[frame]
	var b: float = lift * 0.2
	var sx: float = swings[frame]
	var dark: Color = Palette.BOSS_SQUALL.darkened(0.2)
	# The stone sack on its cord, stones peeking from its neck.
	pen.stroke(Vector2(0, 6 + b), Vector2(sx, 21 + b), 2.0, dark)
	pen.circle(Vector2(sx - 4.0, 22 + b), 4.5, Palette.BOSS_CRAG_ROCK)
	pen.circle(Vector2(sx + 4.0, 21 + b), 4.0, Palette.BOSS_CRAG_ROCK)
	pen.ellipse(Vector2(sx, 29 + b), 11.0, 7.5, Palette.BOSS_SQUALL_SACK)
	pen.detail(Vector2(sx - 8.0, 24 + b), Vector2(sx + 8.0, 24 + b), 1.6, Palette.INK_LINE)
	# The fan tail, five rounded feathers below the body.
	var fan: PackedVector2Array = PackedVector2Array([Vector2(0, -2 + b)])
	for i: int in 21:
		var a: float = lerpf(PI * 0.2, PI * 0.8, float(i) / 20.0)
		var r: float = 21.0 + 4.0 * absf(sin(float(i) * PI / 4.0))
		fan.append(Vector2(0, -2 + b) + Vector2(cos(a), sin(a)) * r)
	pen.poly(fan, dark)
	for side: float in [-1.0, 1.0]:
		var tip: Vector2 = Vector2(55.0 * side, -30.0 + lift)
		var root: Vector2 = Vector2(14.0 * side, -4.0 + b)
		var wing: PackedVector2Array = PackedVector2Array([Vector2(10.0 * side, -30.0 + b), Vector2(24.0 * side, -38.0 + lift * 0.5),
			Vector2(42.0 * side, -38.0 + lift * 0.8), tip])
		wing.append_array(_scallops(tip, root, 4))
		pen.poly(wing, Palette.BOSS_SQUALL_WING)
		pen.detail_path(PackedVector2Array([Vector2(20.0 * side, -24.0 + b), Vector2(36.0 * side, -28.0 + lift * 0.6), Vector2(48.0 * side, -30.0 + lift * 0.9)]), 1.6, Palette.BOSS_SQUALL)
	pen.ellipse(Vector2(0, -14 + b), 20.0, 22.0, Palette.BOSS_SQUALL)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-3, -2 + b), 12.0, 7.0, 12), Palette.BOSS_SQUALL.lightened(0.25))
	for p: Vector3 in [Vector3(-8, -35, 6.0), Vector3(1, -39, 7.0), Vector3(9, -35, 5.5)]:
		pen.circle(Vector2(p.x, p.y + b), p.z, Palette.BOSS_SQUALL_WING)
	pen.eye(Vector2(5, -18 + b), 6.0)
	pen.eye(Vector2(16, -17 + b), 5.2)


## The scalloped lower edge of a cloud wing, from `from` to `to` (both left
## out), in `n` round scallops bulging down.
static func _scallops(from: Vector2, to: Vector2, n: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var d: Vector2 = (to - from) / float(n)
	var normal: Vector2 = Vector2(-d.y, d.x).normalized()
	if normal.y < 0.0:
		normal = -normal
	for j: int in n:
		var s0: Vector2 = from + d * float(j)
		var mid: Vector2 = s0 + d * 0.5
		for k: int in range(1, 7):
			var t: float = PI * float(k) / 6.0
			pts.append(mid - d * 0.5 * cos(t) + normal * sin(t) * d.length() * 0.42)
	return pts


## Points along a quadratic curve from `a` to `c` bending toward `b`, both
## ends included.
static func _bezier(a: Vector2, b: Vector2, c: Vector2, n: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in n + 1:
		var t: float = float(i) / float(n)
		pts.append(a.lerp(b, t).lerp(b.lerp(c, t), t))
	return pts


# Region 15, Blossomvale (docs/art/EXPANSION2_LOOK.md 7 and 8).

## A stone hall with two tall arched lit windows and a door under a small
## book sign, on a dark stone cornice. Its roof is a giant open book: a book
## red cover under two cream pages rising from the spine to the outer
## corners, so the roof dips in the middle and lifts at both ends, unlike any
## peak or dome. Tier 3 puts a smaller open book between two uneven stacks of
## colored books on a wide shelf (Archive), or a small reading pavilion with
## a clay cap on the book's spine (Rooftop Library). The hall never changes.
static func _library(pen: InkPen, spec: int) -> void:
	pen.box(-28, -42, 28, 0, Palette.STONE)
	for y: float in [-14.0, -28.0]:
		pen.detail(Vector2(-25, y), Vector2(-22, y), 1.2, Palette.STONE_DARK)
		pen.detail(Vector2(22, y), Vector2(25, y), 1.2, Palette.STONE_DARK)
	_arched_window(pen, -16.0, -8.0, 5.0, 26.0)
	_arched_window(pen, 16.0, -8.0, 5.0, 26.0)
	pen.door(Vector2(0, 0), 6.0, 17.0, Palette.WOOD)
	# The sign over the door: a small open book.
	pen.poly(PackedVector2Array([Vector2(-7, -27), Vector2(0, -25), Vector2(7, -27), Vector2(7, -33), Vector2(0, -31), Vector2(-7, -33)]), Palette.BOOK)
	pen.detail(Vector2(0, -25.5), Vector2(0, -30.5), 1.2, Palette.PLASTER)
	if spec == 0:
		pen.box(-50, -47, 50, -42, Palette.WOOD)
		_book_stack(pen, -38.0, [22.0, 18.0, 21.0, 16.0, 19.0], [8.0, 7.0, 8.0, 6.0, 7.0], [0.0, 1.5, -1.0, 2.0, -0.5], 0)
		_book_stack(pen, 38.0, [20.0, 22.0, 17.0, 19.0], [7.0, 8.0, 7.0, 6.0], [0.5, -1.0, 1.5, 0.0], 2)
		_open_book(pen, 22.0, -47.0, 12.0)
		return
	pen.box(-32, -47, 32, -42, Palette.STONE_DARK)
	_open_book(pen, 44.0, -47.0, 24.0)
	if spec == 1:
		# The reading pavilion: a floor on the spine, two posts, a lantern
		# hanging between them and a round clay cap with a brass finial.
		pen.box(-12, -59, 12, -55, Palette.WOOD)
		pen.stroke(Vector2(-8, -59), Vector2(-8, -80), 2.6, Palette.TIMBER)
		pen.stroke(Vector2(8, -59), Vector2(8, -80), 2.6, Palette.TIMBER)
		pen.lantern(Vector2(0, -68), 3.4)
		var cap: PackedVector2Array = PackedVector2Array([Vector2(-13, -79), Vector2(13, -79)])
		cap.append_array(InkPen.arc_pts(Vector2(0, -79), 13.0, 10.0, 0.0, -PI, 12))
		pen.poly(cap, Palette.ROOF_CLAY)
		pen.circle(Vector2(0, -92), 2.4, Palette.BRASS)


## A tall lit window with a round arched top, its foot center at (`x`,
## `bottom`), `half` units each side and `height` tall.
static func _arched_window(pen: InkPen, x: float, bottom: float, half: float, height: float) -> void:
	var top: float = bottom - height
	pen.glow(Vector2(x, bottom - height * 0.5), half * 3.0, Palette.GLOW, 0.8)
	var pts: PackedVector2Array = InkPen.arc_pts(Vector2(x, top + half), half, half, PI, TAU, 8)
	pts.append(Vector2(x + half, bottom))
	pts.append(Vector2(x - half, bottom))
	pen.poly(pts, Palette.LANTERN)
	pen.detail(Vector2(x, top + 1.5), Vector2(x, bottom - 1.5), 1.4, Palette.TIMBER)
	pen.detail(Vector2(x - half + 1.0, bottom - height * 0.45), Vector2(x + half - 1.0, bottom - height * 0.45), 1.4, Palette.TIMBER)


## An open book lying with its spine's foot at (0, `base`), its pages
## `half` units each side: a BOOK cover a little wider than the pages, and
## two cream pages whose top edges rise `rise` units from the spine to the
## outer corners, with page lines.
static func _open_book(pen: InkPen, half: float, base: float, rise: float) -> void:
	var n: int = 8
	var cover: PackedVector2Array = PackedVector2Array()
	for i: int in 2 * n + 1:
		var x: float = lerpf(-half - 3.0, half + 3.0, float(i) / float(2 * n))
		cover.append(Vector2(x, _page_foot(x, half, base) + 4.0))
	for i: int in 2 * n + 1:
		var x: float = lerpf(half + 3.0, -half - 3.0, float(i) / float(2 * n))
		cover.append(Vector2(x, _page_top(x, half, base, rise) + 1.0))
	pen.poly(cover, Palette.BOOK)
	for side: float in [-1.0, 1.0]:
		var page: PackedVector2Array = PackedVector2Array()
		for i: int in n + 1:
			var x: float = side * half * float(i) / float(n)
			page.append(Vector2(x, _page_top(x, half, base, rise)))
		for i: int in n + 1:
			var x: float = side * half * float(n - i) / float(n)
			page.append(Vector2(x, _page_foot(x, half, base)))
		if side > 0.0:
			page.reverse()
		pen.poly(page, Palette.PLASTER)
		for k: int in 2:
			var line: PackedVector2Array = PackedVector2Array()
			for i: int in range(1, n):
				var x: float = side * half * float(i) / float(n)
				var t: float = 0.35 + 0.3 * float(k)
				line.append(Vector2(x, lerpf(_page_top(x, half, base, rise), _page_foot(x, half, base), t)))
			pen.detail_path(line, 1.0, Palette.PLASTER_SHADE)
	pen.detail(Vector2(0, base - 0.5), Vector2(0, _page_top(0.0, half, base, rise) + 0.5), 1.4, Palette.STONE_DARK)


## The foot of an open book's pages at `x`: it lifts a little toward the
## outer corners.
static func _page_foot(x: float, half: float, base: float) -> float:
	return base - 0.25 * half * absf(x) / half


## The top edge of an open book's pages at `x`: it rises from the spine to
## the outer corners.
static func _page_top(x: float, half: float, base: float, rise: float) -> float:
	var t: float = absf(x) / half
	return base - 8.0 - rise * pow(t, 1.5)


## A stack of closed books standing on a shelf at y -47, centered on `x`,
## from the bottom up: each book's width, height and sideways shift, in
## colors that turn through the stack from `turn`. A band at each end of a
## book's spine, so they read as books, never as battlements.
static func _book_stack(pen: InkPen, x: float, widths: Array[float], heights: Array[float], shifts: Array[float], turn: int) -> void:
	var colors: Array[Color] = [Palette.BOOK, Palette.ROOF_MOSS, Palette.HONEY, Palette.ROOF_CLAY, Palette.NETTLE]
	var y: float = -47.0
	for i: int in widths.size():
		var x0: float = x + shifts[i] - widths[i] * 0.5
		var x1: float = x + shifts[i] + widths[i] * 0.5
		pen.box(x0, y - heights[i], x1, y, colors[(i + turn) % colors.size()])
		pen.detail(Vector2(x0 + 3.0, y - heights[i] + 1.5), Vector2(x0 + 3.0, y - 1.5), 1.2, Palette.PLASTER)
		pen.detail(Vector2(x1 - 3.0, y - heights[i] + 1.5), Vector2(x1 - 3.0, y - 1.5), 1.2, Palette.PLASTER)
		y -= heights[i]


## A low, wide, mossy mound with an arched clay door and a lantern hung
## beside it, and an orange fox sitting on top with a cream chest, its tail
## draped down the mound behind it. No clothes. Tier 3 brings a bigger silver
## fox with its tail raised high in a curve (Silver Fox), or a fox leaping
## up and right off a rock on the mound (Leaping Fox). The mound never
## changes.
static func _fox_den(pen: InkPen, spec: int) -> void:
	pen.poly(InkPen.arc_pts(Vector2(0, 0), 48.0, 30.0, PI, TAU, 24), Palette.ROOF_MOSS)
	for p: Vector3 in [Vector3(-30, -12, 6.0), Vector3(26, -14, 7.0), Vector3(-6, -24, 5.0), Vector3(34, -4, 5.0)]:
		pen.detail_path(InkPen.arc_pts(Vector2(p.x, p.y), p.z, p.z * 0.5, PI * 1.1, PI * 1.9, 6), 1.4, Palette.NETTLE)
	pen.door(Vector2(-16, 0), 8.5, 19.0, Palette.ROOF_CLAY)
	for x: float in [-19.0, -13.0]:
		pen.detail(Vector2(x, -2), Vector2(x, -14), 1.2, Palette.TIMBER)
	pen.detail_circle(Vector2(-10, -8), 1.4, Palette.BRASS)
	pen.stroke(Vector2(-4, -21), Vector2(4, -21), 2.0, Palette.TIMBER, false)
	pen.lantern(Vector2(4, -13), 3.8)
	if spec == 0:
		_fox_sitting(pen, Vector2(8, -29), 1.12, Palette.FOX_SILVER, true)
	elif spec == 1:
		var rock: PackedVector2Array = PackedVector2Array([Vector2(-26, -26), Vector2(-24, -38), Vector2(-15, -45), Vector2(-5, -42),
			Vector2(-1, -32), Vector2(-3, -26)])
		pen.poly(rock, Palette.STONE)
		pen.detail_poly(PackedVector2Array([Vector2(-5, -41), Vector2(-1, -32), Vector2(-3, -27), Vector2(-9, -30)]), Palette.STONE_DARK)
		_fox_leaping(pen, Vector2(2, -64), -0.6)
	else:
		_fox_sitting(pen, Vector2(6, -29), 1.0, Palette.FOX, false)


## A fox sitting up, facing right, its feet at `foot`, `k` times its usual
## size: a haunch, an upright body with a cream chest, a round head with a
## pointed snout and two tall pointed ears. Its tail drapes down behind it,
## or with `tail_up` rises high behind its back in a curve, a cream tip on
## either.
static func _fox_sitting(pen: InkPen, foot: Vector2, k: float, col: Color, tail_up: bool) -> void:
	var dark: Color = col.darkened(0.2)
	if tail_up:
		_fox_tail(pen, _bezier(Vector2(-8, -10), Vector2(-40, -16), Vector2(-26, -54), 12), foot, k, col)
	else:
		_fox_tail(pen, _bezier(Vector2(-6, -8), Vector2(-24, -12), Vector2(-36, 2), 12), foot, k, col)
	pen.circle(foot + Vector2(-4, -9) * k, 10.0 * k, col)
	pen.ellipse(foot + Vector2(-1, -18) * k, 10.0 * k, 15.0 * k, col)
	pen.detail_poly(InkPen.ellipse_pts(foot + Vector2(5, -19) * k, 4.5 * k, 9.0 * k, 12), Palette.PLASTER)
	for x: float in [3.0, 8.0]:
		pen.stroke(foot + Vector2(x, -10) * k, foot + Vector2(x + 1.0, 0) * k, 3.2 * k, dark)
	pen.poly(PackedVector2Array([foot + Vector2(-2, -40) * k, foot + Vector2(-1, -53) * k, foot + Vector2(5, -43) * k]), col)
	pen.poly(PackedVector2Array([foot + Vector2(4, -43) * k, foot + Vector2(9, -54) * k, foot + Vector2(12, -40) * k]), col)
	pen.circle(foot + Vector2(5, -36) * k, 9.0 * k, col)
	pen.poly(PackedVector2Array([foot + Vector2(10, -40) * k, foot + Vector2(23, -34) * k, foot + Vector2(11, -30) * k]), col)
	pen.detail_poly(PackedVector2Array([foot + Vector2(8, -33) * k, foot + Vector2(20, -33) * k, foot + Vector2(11, -30) * k]), Palette.PLASTER)
	pen.detail_circle(foot + Vector2(22.5, -34) * k, 1.6 * k, Palette.INK_LINE)
	pen.detail_path(InkPen.arc_pts(foot + Vector2(7, -38) * k, 2.4 * k, 1.6 * k, 0.2, PI - 0.2, 5), 1.3, Palette.INK_LINE)


## A fox leaping, its body stretched along a line turned by `turn` around
## `c`: forelegs reaching ahead, hind legs pushing off behind, the tail
## streaming back, head and ears up front.
static func _fox_leaping(pen: InkPen, c: Vector2, turn: float) -> void:
	var dark: Color = Palette.FOX.darkened(0.2)
	pen.rotate_about(c, turn)
	_fox_tail(pen, _bezier(Vector2(-12, -1), Vector2(-28, -8), Vector2(-44, -3), 12), c, 1.0, Palette.FOX)
	pen.stroke(c + Vector2(-10, 3), c + Vector2(-25, 10), 3.4, dark)
	pen.stroke(c + Vector2(-6, 4), c + Vector2(-20, 13), 3.4, dark)
	pen.stroke(c + Vector2(12, 3), c + Vector2(27, 9), 3.4, dark)
	pen.stroke(c + Vector2(9, 4), c + Vector2(22, 12), 3.4, dark)
	pen.ellipse(c, 17.0, 8.5, Palette.FOX)
	pen.detail_poly(InkPen.ellipse_pts(c + Vector2(6, 4), 8.0, 3.5, 12), Palette.PLASTER)
	pen.poly(PackedVector2Array([c + Vector2(13, -9), c + Vector2(15, -21), c + Vector2(19, -10)]), Palette.FOX)
	pen.poly(PackedVector2Array([c + Vector2(18, -10), c + Vector2(23, -21), c + Vector2(25, -8)]), Palette.FOX)
	pen.circle(c + Vector2(19, -4), 8.0, Palette.FOX)
	pen.poly(PackedVector2Array([c + Vector2(23, -8), c + Vector2(34, -2), c + Vector2(24, 2)]), Palette.FOX)
	pen.detail_circle(c + Vector2(33.5, -2), 1.5, Palette.INK_LINE)
	pen.detail_circle(c + Vector2(21, -6), 1.5, Palette.INK_LINE)
	pen.unrotate()


## A bushy fox tail along the points `pts` (local to `at`, scaled by `k`):
## narrow at the root, full in the middle and coming to a point, with a
## cream tip.
static func _fox_tail(pen: InkPen, pts: PackedVector2Array, at: Vector2, k: float, col: Color) -> void:
	var left: PackedVector2Array = PackedVector2Array()
	var right: PackedVector2Array = PackedVector2Array()
	var n: int = pts.size() - 1
	for i: int in pts.size():
		var a: Vector2 = pts[maxi(i - 1, 0)]
		var b: Vector2 = pts[mini(i + 1, n)]
		var d: Vector2 = (b - a).normalized()
		var normal: Vector2 = Vector2(-d.y, d.x)
		var t: float = float(i) / float(n)
		var w: float = (5.0 * (1.0 - t) + 11.0 * pow(sin(PI * t), 0.7)) * 0.5
		left.append(at + (pts[i] + normal * w) * k)
		right.append(at + (pts[i] - normal * w) * k)
	var outline: PackedVector2Array = left.duplicate()
	var back: PackedVector2Array = right.duplicate()
	back.reverse()
	outline.append_array(back.slice(1))
	pen.poly(outline, col)
	var from: int = int(float(n) * 0.72)
	var tip: PackedVector2Array = left.slice(from)
	var tip_back: PackedVector2Array = right.slice(from, n)
	tip_back.reverse()
	tip.append_array(tip_back)
	pen.detail_poly(tip, Palette.PLASTER)


## A low body on short legs with a long snout curving up at the front to a
## pale BONE tip with a glint (never gold: gold is ours), a small round ear
## and a short tail. It sniffs: the snout lifts and dips.
static func _goldnose(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-2, 37), 30.0)
	var b: float = _bob(frame, 2.0)
	var lifts: Array[float] = [0.0, -4.0, 0.0, 2.5]
	var lift: float = lifts[frame]
	var dark: Color = Palette.CREATURE_SNOUT.darkened(0.25)
	pen.path(PackedVector2Array([Vector2(-30, 16 + b), Vector2(-40, 12 + b), Vector2(-44, 5 + b)]), 3.5, Palette.CREATURE_SNOUT)
	_feet(pen, [-18.0, -2.0, 12.0], dark, frame, 6.5)
	pen.ellipse(Vector2(-6, 17 + b), 27.0, 15.0, Palette.CREATURE_SNOUT)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-6, 24 + b), 17.0, 6.0, 12), Palette.CREATURE_SNOUT.lightened(0.25))
	var tip: Vector2 = Vector2(48, -8 + lift + b)
	var top: PackedVector2Array = _bezier(Vector2(22, -2 + b), Vector2(38, 0 + b + lift * 0.3), tip + Vector2(-3, -2), 6)
	var bottom: PackedVector2Array = _bezier(tip + Vector2(3, 3), Vector2(40, 10 + b + lift * 0.3), Vector2(24, 13 + b), 6)
	top.append_array(bottom)
	pen.poly(top, Palette.CREATURE_SNOUT)
	pen.circle(Vector2(8, -5 + b), 4.0, dark)
	pen.circle(Vector2(18, 5 + b), 12.0, Palette.CREATURE_SNOUT)
	pen.circle(tip, 5.0, Palette.BONE)
	pen.detail(tip + Vector2(-2.5, -1.5), tip + Vector2(0.5, -3.0), 1.4, Palette.EYE)
	for k: int in 2:
		var x: float = 31.0 + 5.0 * float(k)
		pen.detail(Vector2(x, 3 + b + lift * 0.3), Vector2(x + 1.5, 8 + b + lift * 0.3), 1.1, dark)
	pen.eye(Vector2(20, 0 + b), 4.4)
	pen.eye(Vector2(27, 1 + b), 3.8)


## A sleek, low newt: a long body tapering to a thin tail, a flat round head
## with its eyes on top, four small splayed legs, and glossy highlight
## streaks along its back, which show it is slippery. It slides, wiggling:
## the wave runs down its body frame by frame.
static func _slippet(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-6, 37), 34.0)
	var phase: float = float(frame) * PI * 0.5
	var spine: PackedVector2Array = PackedVector2Array()
	for i: int in 15:
		var t: float = float(i) / 14.0
		var x: float = lerpf(-52.0, 24.0, t)
		spine.append(Vector2(x, 24.0 + 4.0 * (1.0 - t) * sin(phase + t * 5.0)))
	var widths: Array[float] = []
	for i: int in 15:
		var t: float = float(i) / 14.0
		widths.append(lerpf(1.5, 17.0, smoothstep(0.0, 0.6, t)) if t < 0.85 else 15.0)
	var dark: Color = Palette.CREATURE_SLIP.darkened(0.25)
	# Legs, front and back pairs stepping in turn.
	for k: int in 4:
		var at: Vector2 = spine[10 if k < 2 else 6]
		var side: float = 1.0 if k % 2 == 0 else -1.0
		var step: float = 3.0 if (frame + k) % 2 == 0 else -2.0
		var foot: Vector2 = Vector2(at.x + 6.0 * side + step, 34.0)
		pen.stroke(at + Vector2(0, 3), foot, 3.2, dark)
		pen.ellipse(foot, 3.6, 2.0, dark)
	var body: PackedVector2Array = PackedVector2Array()
	var under: PackedVector2Array = PackedVector2Array()
	for i: int in spine.size():
		var a: Vector2 = spine[maxi(i - 1, 0)]
		var c: Vector2 = spine[mini(i + 1, spine.size() - 1)]
		var d: Vector2 = (c - a).normalized()
		var n: Vector2 = Vector2(-d.y, d.x)
		body.append(spine[i] - n * widths[i] * 0.5)
		under.append(spine[i] + n * widths[i] * 0.5)
	under.reverse()
	body.append_array(under)
	pen.poly(body, Palette.CREATURE_SLIP)
	var head: Vector2 = spine[spine.size() - 1] + Vector2(10, -1)
	pen.ellipse(head, 15.0, 9.5, Palette.CREATURE_SLIP)
	pen.detail_poly(InkPen.ellipse_pts(head + Vector2(2, 4), 9.0, 3.0, 10), Palette.CREATURE_SLIP.lightened(0.25))
	# Glossy streaks along the back and a shine on the head.
	for k: int in 2:
		var streak: PackedVector2Array = PackedVector2Array()
		for i: int in range(4 + k * 3, 11 + k * 2):
			streak.append(spine[i] + Vector2(0, -widths[i] * (0.28 - 0.08 * float(k))))
		pen.detail_path(streak, 1.6, Palette.CREATURE_GLOSS)
	pen.detail_path(InkPen.arc_pts(head + Vector2(-2, -1), 9.0, 5.0, PI * 1.15, PI * 1.55, 4), 1.6, Palette.CREATURE_GLOSS)
	pen.eye(head + Vector2(2, -7), 4.4)
	pen.eye(head + Vector2(10, -6), 3.8)


## A big glossy round body on short legs, with two long arms reaching
## forward and up, each ending in a soft open hand of three round fingers:
## no claws. Glossy highlight streaks show it is slippery. The arms reach out
## and pull back in turn. Unlike Burrowbelly's low, wide spade paws.
static func _grabblepaws(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-4, 37), 44.0)
	var b: float = _bob(frame, 2.0)
	var reaches: Array[float] = [1.0, 0.6, 0.15, 0.45]
	var r: float = reaches[frame]
	var r2: float = reaches[(frame + 2) % 4]
	var dark: Color = Palette.BOSS_GRAB.darkened(0.25)
	_feet(pen, [-20.0, 8.0], dark, frame, 9.5)
	# The far arm, drawn first, behind the body.
	_grab_arm(pen, Vector2(10, -12 + b), Vector2(28, -32).lerp(Vector2(40, -44), r2) + Vector2(0, b), dark)
	# A pear of a body, wider low down, so it is never a plain ball.
	var body: PackedVector2Array = PackedVector2Array()
	for i: int in 36:
		var a: float = TAU * float(i) / 36.0
		body.append(Vector2(-6.0 + cos(a) * (29.0 + 7.0 * sin(a)), 1.0 + b + sin(a) * 33.0))
	pen.poly(body, Palette.BOSS_GRAB)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(-5, 18 + b), 22.0, 10.0, 14), Palette.BOSS_GRAB.lightened(0.22))
	for k: int in 3:
		var rr: float = 25.0 - 5.0 * float(k)
		pen.detail_path(InkPen.arc_pts(Vector2(-6, 0 + b), rr * 0.9, rr, PI * 1.12, PI * (1.32 + 0.03 * float(k)), 5), 2.0 - 0.3 * float(k), Palette.CREATURE_GLOSS)
	pen.eye(Vector2(2, -17 + b), 6.0)
	pen.eye(Vector2(14, -16 + b), 5.2)
	pen.detail_path(InkPen.arc_pts(Vector2(9, -4 + b), 5.0, 3.0, 0.3, PI - 0.3, 6), 2.0, Palette.INK_LINE)
	# The near arm, in front.
	_grab_arm(pen, Vector2(18, 4 + b), Vector2(34, -12).lerp(Vector2(45, -26), r) + Vector2(0, b), Palette.BOSS_GRAB)


## A long arm from `shoulder` to an open hand at `hand`: a soft palm and
## three round fingers spread forward and up. No claws.
static func _grab_arm(pen: InkPen, shoulder: Vector2, hand: Vector2, col: Color) -> void:
	var elbow: Vector2 = shoulder.lerp(hand, 0.5) + Vector2(2, 6)
	pen.path(PackedVector2Array([shoulder, elbow, hand]), 7.0, col)
	var d: Vector2 = (hand - elbow).normalized()
	for a: float in [-0.7, 0.0, 0.7]:
		pen.circle(hand + d.rotated(a) * 6.5, 3.2, col)
	pen.circle(hand, 5.5, col)


# Region 16 (docs/art/EXPANSION2_LOOK.md 7, 8, 9 and 22). Local units as
# above.

## A plank coop on short legs with a clay roof, a lit window, a small arched
## pop door and a ramp down to the ground on the right, and a cream rooster
## with a red comb and a golden plume tail standing on the ridge. A wide box
## with a bird on top: no mast and no arrow, so it never looks like the
## Weather Vane. Tier 3 brings a bigger rooster with a tall comb and its beak
## open (Loud Rooster), or three roosters on the ridge (Dawn Chorus). The
## coop never changes.
static func _rooster_coop(pen: InkPen, spec: int) -> void:
	for x: float in [-24.0, 20.0]:
		pen.stroke(Vector2(x, 0), Vector2(x, -11), 3.4, Palette.TIMBER)
	pen.stroke(Vector2(26, -12), Vector2(46, -1), 4.5, Palette.WOOD)
	for k: int in 3:
		var at: Vector2 = Vector2(26, -12).lerp(Vector2(46, -1), 0.25 + 0.25 * float(k))
		pen.detail(at + Vector2(-1.6, -2.4), at + Vector2(1.6, 2.4), 1.4, Palette.TIMBER)
	pen.box(-32, -36, 28, -11, Palette.WOOD)
	for y: float in [-17.0, -24.0, -31.0]:
		pen.detail(Vector2(-30, y), Vector2(26, y), 1.2, Palette.TIMBER)
	pen.window(-23, -31, -13, -21)
	pen.door(Vector2(17, -11), 5.5, 15.0, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(-39, -34), Vector2(35, -34), Vector2(26, -48), Vector2(-30, -48)]), Palette.ROOF_CLAY)
	for x: float in [-24.0, -12.0, 0.0, 12.0]:
		pen.detail(Vector2(x - 2.0, -36), Vector2(x + 1.0, -46), 1.2, Palette.ROOF_CLAY.lightened(0.25))
	match spec:
		0:
			_rooster(pen, Vector2(-2, -48), 1.3, true)
		1:
			_rooster(pen, Vector2(-19, -48), 0.85, false)
			_rooster(pen, Vector2(19, -48), 0.85, false)
			_rooster(pen, Vector2(0, -48), 1.0, false)
		_:
			_rooster(pen, Vector2(0, -48), 1.1, false)


## A cream rooster standing with its feet on `foot`, facing right, `k` times
## its usual size: a plume tail of golden sickle feathers arching up and back,
## a round body, a neck rising to a small head with a red comb of three
## bumps, a wattle and a beak. With `loud` the comb is taller and the beak
## open: it crows.
static func _rooster(pen: InkPen, foot: Vector2, k: float, loud: bool) -> void:
	# A thinner outline, so the small comb, beak and head keep their color.
	var ink_px: float = pen.line_px
	pen.line_px = ink_px * 0.6
	var outer: PackedVector2Array = _bezier(Vector2(-5, -13), Vector2(-12, -40), Vector2(-26, -17), 10)
	var inner: PackedVector2Array = _bezier(Vector2(-25, -14), Vector2(-16, -20), Vector2(-7, -5), 8)
	outer.append_array(inner)
	pen.poly(_at(outer, foot, k), Palette.BRASS)
	for t: float in [0.45, 0.7]:
		var line: PackedVector2Array = _bezier(Vector2(-7, -10), Vector2(-12, -40 * t - 6.0), Vector2(-24, -16 + 4.0 * t), 6)
		pen.detail_path(_at(line.slice(2, 6), foot, k), 1.2, Palette.ROOF_CLAY)
	# The body and neck in one outline: round body, the neck rising in front.
	var body: PackedVector2Array = InkPen.arc_pts(Vector2(0, -9), 11.0, 8.0, -0.45, PI * 1.55, 18)
	body.append_array(PackedVector2Array([Vector2(4.5, -25), Vector2(11, -25.5), Vector2(12.5, -15)]))
	pen.poly(_at(body, foot, k), Palette.PLASTER)
	pen.detail_path(_at(InkPen.arc_pts(Vector2(-1, -9), 6.0, 4.0, 0.2, PI - 0.4, 6), foot, k), 1.3, Palette.PLASTER_SHADE)
	# The comb: three round bumps side by side, taller on a crowing rooster.
	var rise: float = 1.6 if loud else 1.0
	var comb: PackedVector2Array = PackedVector2Array()
	var heights: Array[float] = [3.6, 5.0, 4.0]
	for i: int in 3:
		var bump: PackedVector2Array = InkPen.arc_pts(Vector2(5.0 + 4.0 * float(i), -29), 2.0, heights[i] * rise, PI, TAU, 6)
		comb.append_array(bump if i == 0 else bump.slice(1))
	pen.poly(_at(comb, foot, k), Palette.HEART)
	pen.circle(foot + Vector2(9, -26) * k, 5.0 * k, Palette.PLASTER)
	if loud:
		pen.poly(_at(PackedVector2Array([Vector2(13.5, -28.5), Vector2(19.5, -30), Vector2(13.5, -25.8)]), foot, k), Palette.HONEY)
		pen.poly(_at(PackedVector2Array([Vector2(13.5, -25), Vector2(18.5, -21.5), Vector2(13.5, -23)]), foot, k), Palette.HONEY)
	else:
		pen.poly(_at(PackedVector2Array([Vector2(13.5, -27.5), Vector2(19, -25.5), Vector2(13.5, -24)]), foot, k), Palette.HONEY)
	pen.ellipse(foot + Vector2(12.5, -20.5) * k, 1.8 * k, 2.6 * k, Palette.HEART, false)
	pen.detail_circle(foot + Vector2(10.5, -27) * k, 1.1 * k, Palette.INK_LINE)
	for x: float in [-3.0, 2.0]:
		pen.detail(foot + Vector2(x, -2) * k, foot + Vector2(x, 0), 1.4, Palette.HONEY)
	pen.line_px = ink_px


## Points `pts`, scaled by `k` and placed at `at`.
static func _at(pts: PackedVector2Array, at: Vector2, k: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		out.append(at + p * k)
	return out


## A young oak with a lobed crown, a plank house with a clay roof and a lit
## window poking out of the crown to the right on a platform, a brace from
## the trunk, and a rope ladder hanging from the platform to the ground. Tier
## 3 brings a broader, taller crown on a stouter trunk (Mighty Oak), or
## baskets of acorns hung under the crown (Acorn Storm). The house never
## changes. draw_growth() adds an acorn in the crown per growth step.
static func _treehouse(pen: InkPen, spec: int) -> void:
	var stout: float = 1.3 if spec == 0 else 1.0
	var trunk: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in [Vector2(-17, 0), Vector2(-10, -4), Vector2(-8, -22), Vector2(-7, -48), Vector2(3, -48), Vector2(3, -22), Vector2(6, -4), Vector2(12, 0)]:
		trunk.append(Vector2(-2.0 + (p.x + 2.0) * stout, p.y))
	pen.poly(trunk, Palette.BARK)
	pen.detail(Vector2(-4, -6), Vector2(-3, -30), 1.2, Palette.BARK.darkened(0.3))
	pen.detail(Vector2(0, -14), Vector2(0, -40), 1.2, Palette.BARK.darkened(0.3))
	pen.stroke(Vector2(3, -18), Vector2(24, -36), 2.6, Palette.TIMBER)
	# The crown. Tier 3 stands 8 units higher on its steps than tier 2, so
	# its crowns sit 8 lower on the tree, and every look keeps the crown
	# where draw_growth() puts the acorns.
	var c: Vector2 = Vector2(-15, -66)
	var r: Vector2 = Vector2(37, 26)
	if spec == 0:
		c = Vector2(-10, -62)
		r = Vector2(42, 31)
	elif spec == 1:
		c = Vector2(-15, -58)
	pen.poly(_lobed(c, r.x, r.y, 9 if spec == 0 else 7), Palette.OAK)
	pen.detail_poly(InkPen.arc_pts(c + Vector2(-2, -2), r.x * 0.72, r.y * 0.62, PI * 1.12, PI * 1.88, 10), Palette.OAK_LIGHT)
	for a: float in [0.5, 1.9, 2.6]:
		var at: Vector2 = c + Vector2(cos(a) * r.x * 0.55, sin(a) * r.y * 0.4)
		pen.detail_path(InkPen.arc_pts(at, 5.0, 3.0, PI * 1.1, PI * 1.9, 5), 1.2, Palette.OAK.darkened(0.25))
	if spec == 1:
		for b: Vector3 in [Vector3(-42, -32, 0.0), Vector3(-30, -27, 1.0), Vector3(-18, -30, 2.0)]:
			_acorn_basket(pen, Vector2(b.x, b.y), int(b.z))
	# The platform, the house on it and the ladder.
	pen.box(-4, -40, 46, -36, Palette.WOOD)
	pen.path(PackedVector2Array([Vector2(37, -36), Vector2(37, 0)]), 1.3, Palette.THATCH)
	pen.path(PackedVector2Array([Vector2(44, -36), Vector2(44, 0)]), 1.3, Palette.THATCH)
	for k: int in 5:
		var y: float = -6.0 - 6.5 * float(k)
		pen.stroke(Vector2(37, y), Vector2(44, y), 1.3, Palette.THATCH, false)
	pen.box(10, -55, 40, -40, Palette.WOOD)
	for y: float in [-45.0, -50.0]:
		pen.detail(Vector2(12, y), Vector2(38, y), 1.2, Palette.TIMBER)
	pen.window(15, -52, 23, -44)
	pen.door(Vector2(32, -40), 4.0, 11.0, Palette.TIMBER)
	pen.poly(PackedVector2Array([Vector2(6, -54), Vector2(44, -54), Vector2(25, -69)]), Palette.ROOF_CLAY)


## An oak crown: an ellipse `rx` by `ry` around `c` with `lobes` round lobes,
## uneven in size, so it reads as leaves and never as a plain ball.
static func _lobed(c: Vector2, rx: float, ry: float, lobes: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var n: int = lobes * 6
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		var size: float = 1.0 if (i / 6) % 2 == 0 else 0.93
		var k: float = (0.84 + 0.16 * absf(sin(a * float(lobes) * 0.5))) * size
		pts.append(c + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	return pts


## An acorn centered on `c`, `k` times its usual size: a round nut under a
## darker cap, with a short stalk.
static func _acorn(pen: InkPen, c: Vector2, k: float) -> void:
	# A thinner outline, so small a nut keeps its color.
	var ink_px: float = pen.line_px
	pen.line_px = ink_px * 0.55
	pen.ellipse(c + Vector2(0, 1.5) * k, 3.6 * k, 4.4 * k, Palette.ACORN)
	var cap: PackedVector2Array = InkPen.arc_pts(c + Vector2(0, -0.2) * k, 4.3 * k, 3.4 * k, PI, TAU, 8)
	pen.poly(cap, Palette.ACORN_CAP)
	pen.detail(c + Vector2(0, -3.4) * k, c + Vector2(1.2, -5.4) * k, 1.2, Palette.ACORN_CAP)
	pen.line_px = ink_px


## A woven basket of acorns hanging from the crown on a short rope, its rim
## at `top` and a heap of acorns showing over it. `turn` varies the heap.
static func _acorn_basket(pen: InkPen, top: Vector2, turn: int) -> void:
	pen.path(PackedVector2Array([top + Vector2(0, -16), top + Vector2(0, -4)]), 1.0, Palette.THATCH)
	for k: int in 3:
		_acorn(pen, top + Vector2(-3.5 + 3.5 * float(k), -3.0 - (2.0 if (k + turn) % 3 == 1 else 0.0)), 0.75)
	pen.poly(PackedVector2Array([top + Vector2(-7, 0), top + Vector2(7, 0), top + Vector2(5, 9), top + Vector2(-5, 9)]), Palette.THATCH)
	pen.detail(top + Vector2(-6, 3.5), top + Vector2(6, 3.5), 1.0, Palette.WOOD)
	pen.detail(top + Vector2(-5.5, 6.5), top + Vector2(5.5, 6.5), 1.0, Palette.WOOD)


## A small round body on two little feet with a big dandelion clock for a
## head: a round, pale puff of seeds on a short neck, with a soft fringe and
## its seeds drawn as fine lines from a hidden middle, no center dot. The
## eyes are on the body, so the clock never reads as a face or an eye. It
## floats and bobs: the clock rises and sinks a little, and two loose seeds
## drift off behind it.
static func _fluffle(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(0, 37), 22.0)
	var b: float = _bob(frame, 2.0)
	var floats: Array[float] = [0.0, -3.0, -5.0, -2.0]
	var c: Vector2 = Vector2(-3, -20 + floats[frame])
	var dark: Color = Palette.CREATURE_FLUFF.darkened(0.25)
	_feet(pen, [-9.0, 9.0], dark, frame, 7.0)
	pen.stroke(Vector2(0, 10 + b), c + Vector2(2, 22), 3.0, Palette.CREATURE_FLUFF)
	pen.ellipse(Vector2(0, 21 + b), 16.0, 13.0, Palette.CREATURE_FLUFF)
	pen.detail_poly(InkPen.ellipse_pts(Vector2(0, 27 + b), 10.0, 4.0, 12), Palette.CREATURE_FLUFF.lightened(0.25))
	pen.poly(_scalloped(c, 25.0, 24.0, 22, 0.07), Palette.CREATURE_FLUFF_HEAD)
	for i: int in 12:
		var a: float = TAU * float(i) / 12.0 + 0.2
		var d: Vector2 = Vector2(cos(a), sin(a))
		var tip: Vector2 = c + d * 18.0
		pen.detail(c + d * 5.0, tip, 1.0, Palette.CREATURE_FLUFF_SEED)
		pen.detail(tip, tip + d.rotated(0.6) * 3.5, 1.0, Palette.CREATURE_FLUFF_SEED)
		pen.detail(tip, tip + d.rotated(-0.6) * 3.5, 1.0, Palette.CREATURE_FLUFF_SEED)
	var f: float = float(frame)
	_seed(pen, Vector2(-37 - 2.0 * f, -40 - 3.0 * f), -0.5)
	_seed(pen, Vector2(-42 - 2.5 * f, -22 - 3.0 * f), -0.8)
	pen.eye(Vector2(5, 18 + b), 4.2)
	pen.eye(Vector2(12, 19 + b), 3.6)
	pen.detail_path(InkPen.arc_pts(Vector2(9, 26 + b), 3.0, 2.0, 0.3, PI - 0.3, 5), 1.6, Palette.INK_LINE)


## One loose dandelion seed drifting, its stalk turned by `turn`: a short
## stalk with a little fan of hairs at its top. Thin lines, never a sparkle.
static func _seed(pen: InkPen, at: Vector2, turn: float) -> void:
	var up: Vector2 = Vector2(0, -1).rotated(turn)
	var top: Vector2 = at + up * 5.0
	pen.detail(at, top, 1.0, Palette.CREATURE_FLUFF_HEAD)
	for a: float in [-0.7, 0.0, 0.7]:
		pen.detail(top, top + up.rotated(a) * 3.5, 1.0, Palette.CREATURE_FLUFF_HEAD)


## Old Midnight, the last boss: a big four legged night beast, shaggy and
## night blue, with plain cream dots in its coat (never sparkles), twig
## antlers, sleepy half shut pale eyes, and a tail arching up over its back to
## a soft round tuft in the Fluffle's own pale, where its Fluffles come from.
## It walks slowly, and the tuft sways.
static func _old_midnight(pen: InkPen, frame: int) -> void:
	pen.shadow(Vector2(-4, 37), 48.0)
	var b: float = _bob(frame, 1.5)
	var sways: Array[float] = [0.0, 3.0, 0.0, -3.0]
	var s: float = sways[frame]
	var col: Color = Palette.BOSS_MIDNIGHT
	var dark: Color = col.darkened(0.3)
	_midnight_leg(pen, -22.0, frame, 1, dark)
	_midnight_leg(pen, 20.0, frame, 3, dark)
	# The tail, from the rump up over the back to its tuft.
	var tuft: Vector2 = Vector2(-16 + s, -42 + b)
	pen.path(_bezier(Vector2(-40, -4 + b), Vector2(-60, -46 + b), tuft + Vector2(-8, 6), 10), 5.0, col)
	pen.poly(_scalloped(tuft, 11.0, 10.0, 9, 0.12), Palette.CREATURE_FLUFF_HEAD)
	# A big shaggy body.
	pen.poly(_fuzzy(Vector2(-6, 3 + b), 38.0, 24.0, 40, 3.0), col)
	for k: int in 4:
		var x: float = -32.0 + 13.0 * float(k)
		pen.detail_path(PackedVector2Array([Vector2(x, 19 + b), Vector2(x + 2.0, 24 + b), Vector2(x + 4.0, 19 + b)]), 1.4, dark)
	for d: Vector2 in [Vector2(-32, -6), Vector2(-21, -13), Vector2(-25, 5), Vector2(-11, -4), Vector2(-4, 10), Vector2(2, -12),
			Vector2(10, 2), Vector2(-36, 12), Vector2(-14, 16)]:
		pen.detail_circle(d + Vector2(0, b), 1.6, Palette.BONE)
	_midnight_leg(pen, -34.0, frame, 0, col)
	_midnight_leg(pen, 8.0, frame, 2, col)
	# The head, low and forward, with a soft muzzle.
	pen.ellipse(Vector2(32, -5 + b), 15.0, 13.0, col)
	pen.ellipse(Vector2(45, 2 + b), 8.5, 7.0, col)
	pen.detail_circle(Vector2(51, 0 + b), 1.8, Palette.INK_LINE)
	pen.detail_path(_fuzzy(Vector2(28, -14 + b), 9.0, 4.0, 12, 1.6).slice(6, 12), 1.4, dark)
	# Twig antlers, each a crooked twig with two side shoots.
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(31.0 + 5.0 * side, -16 + b)
		var mid: Vector2 = root + Vector2(4.0 * side, -14)
		var tip: Vector2 = mid + Vector2(-3.0 + 2.0 * side, -13)
		pen.path(PackedVector2Array([root, mid, tip]), 2.6, Palette.BOSS_MIDNIGHT_TWIG)
		pen.path(PackedVector2Array([mid, mid + Vector2(9.0 * side, -5)]), 2.2, Palette.BOSS_MIDNIGHT_TWIG)
		var fork: Vector2 = mid.lerp(tip, 0.55)
		pen.path(PackedVector2Array([fork, fork + Vector2(-5.0 * side, -6)]), 2.0, Palette.BOSS_MIDNIGHT_TWIG)
	# Sleepy eyes: pale, the lids half down.
	for e: Vector3 in [Vector3(30, -6, 3.8), Vector3(39, -5, 3.3)]:
		var at: Vector2 = Vector2(e.x, e.y + b)
		pen.eye(at, e.z)
		pen.detail_poly(InkPen.arc_pts(at + Vector2(0, 0.6), e.z * 1.25, e.z * 1.35, PI, TAU, 8), col)
		pen.detail_path(InkPen.arc_pts(at + Vector2(0, 0.6), e.z * 1.1, e.z * 0.5, 0.0, PI, 6), 1.2, Palette.INK_LINE)


## One of Old Midnight's short, shaggy legs at `x`, with a soft foot at its
## end, lifted in turn with the walk.
static func _midnight_leg(pen: InkPen, x: float, frame: int, i: int, col: Color) -> void:
	var lift: float = -4.0 if (i + frame) % 2 == 0 and frame % 2 == 1 else 0.0
	pen.poly(PackedVector2Array([Vector2(x - 8, 12), Vector2(x + 7, 12), Vector2(x + 7, 30 + lift), Vector2(x + 3, 27 + lift),
		Vector2(x, 30 + lift), Vector2(x - 3, 27 + lift), Vector2(x - 7, 30 + lift)]), col)
	pen.ellipse(Vector2(x, 33 + lift), 7.5, 3.5, col.darkened(0.15))


## The night cloud of Old Midnight's cloak, in place of the creature: a dark
## cloud with soft bumps over its top and sides and a flat foot on the feet
## line, a pale MOON rim inside its ink outline (the cloud itself is too dark
## for the ink alone), two sleepy pale eyes and a few plain dots.
static func _night(pen: InkPen, frame: int) -> void:
	var swell: Array[float] = [0.0, 1.5, 3.0, 1.5]
	var c: Vector2 = Vector2(0, 2)
	var cloud: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in _scalloped(c, 44.0 + swell[frame], 32.0, 9, 0.14):
		cloud.append(Vector2(p.x, minf(p.y, 30.0)))
	pen.poly(cloud, Palette.NIGHT_CLOUD)
	var rim: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in cloud:
		rim.append(c + (p - c) * 0.9)
	pen.detail_path(_closed(rim), 1.8, Palette.MOON)
	for e: Vector3 in [Vector3(6, -4, 4.6), Vector3(20, -3, 4.0)]:
		pen.ellipse(Vector2(e.x, e.y), e.z, e.z * 0.62, Palette.EYE)
		pen.detail_circle(Vector2(e.x + 1.0, e.y + 0.6), e.z * 0.35, Palette.INK_LINE)
	for k: int in 5:
		var d: Vector2 = [Vector2(-28, -8), Vector2(-16, 10), Vector2(-32, 14), Vector2(30, 12), Vector2(-8, -16)][k]
		pen.detail_circle(d, 1.4 + (0.6 if (k + frame) % 2 == 0 else 0.0), Palette.MOON)


# Shape helpers.

static func _fuzzy(c: Vector2, rx: float, ry: float, n: int, depth: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		var k: float = 1.0 if i % 2 == 0 else 1.0 - depth / maxf(rx, ry)
		pts.append(c + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	return pts


## An ellipse with `bumps` round bumps around it.
static func _scalloped(c: Vector2, rx: float, ry: float, bumps: int, depth: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var n: int = bumps * 6
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		var k: float = 1.0 - depth + depth * absf(sin(a * float(bumps) * 0.5))
		pts.append(c + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	return pts


static func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = pts.duplicate()
	out.append(pts[0])
	return out
