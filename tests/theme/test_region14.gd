# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 14, Breezy Downs (step E14.0, docs/art/EXPANSION2_LOOK.md 7, 8, 11
## and 13): the Weather Vane and the Kite Post at every look, the Dropper, the
## Dartling and Squallwing, the region's scenery, its ground and their colors.
## The boxes, flat colors, tier steps and pennants of every listed tower and
## creature are also checked by test_silhouettes.gd and test_tiers.gd; this
## file adds the overlap of every look against every other tower, every frame
## against every other creature, the flyers' read, the scenery, and a hash
## that keeps regions 9 to 12 as they were. Region 13 is left out of the hash:
## it was being built beside this step. Recorded with InkPen and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"weather_vane", &"kite_post"]
const NEW_CREATURES: Array[StringName] = [&"dropper", &"dartling"]
const NEW_FLYERS: Array[StringName] = [&"dropper", &"dartling", &"squallwing"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
const TEXT_MIN: float = 4.5
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Regions 9 to 12: their towers at tiers 1 to 6 on both paths, their
## creatures and bosses in 4 frames, each in color and flat, their marks
## (stung, pecked, lent, held, drummed) in 4 frames, and their four grounds on
## FEATURES and HILLS, recorded before step E14.0 changed any code.
const REGIONS_9_TO_12: String = "22776f3ec67fa2d6c64fa8aff1cf51dfb95130f1ad3a3be0ebda052894b999d4"
const FEATURES: PackedStringArray = [
	"...1...",
	".o.T.o.",
	".P.T...",
	".#.#.Q.",
	".##X##.",
	"...#.#.",
	"...v.>#",
	"...v..#",
	".###TT#",
	".#.o...",
	".P.#.Q.",
	"...B...",
]
const HILLS: PackedStringArray = [
	"...1...",
	".H.#.o.",
	"...#...",
	".o.#.H.",
	"...#...",
	"...#...",
	"...#...",
	"...B...",
]
## What Breezy Downs must never draw (EXPANSION2_LOOK.md 11.1 and 11.2): no
## lantern light, walls, timber or roofs, and no kite or pennant colors.
const DOWNS_NEVER: Array[Color] = [Palette.PENNANT, Palette.LANTERN, Palette.LANTERN_CORE, Palette.GLOW, Palette.PLASTER, Palette.TIMBER,
	Palette.WOOD, Palette.ROOF_CLAY, Palette.ROOF_SLATE, Palette.HONEY, Palette.BRASS, Palette.PAD]


func test_region_14_ids_are_registered() -> void:
	var at: int = Silhouettes.TOWERS.find(&"dovecote") + 1
	assert_eq(Silhouettes.TOWERS.slice(at, at + 2), NEW_TOWERS, "after region 13's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"weather_vane"], [&"tall_vane", &"whirling_vane"])
	assert_eq(Silhouettes.SPECS[&"kite_post"], [&"box_kite", &"kite_train"])
	var after: int = Silhouettes.CREATURES.find(&"stiltwalker") + 1
	assert_eq(Silhouettes.CREATURES.slice(after, after + 2), NEW_CREATURES, "after the Stiltwalker")
	assert_eq(Silhouettes.BOSSES[Silhouettes.BOSSES.find(&"highstep") + 1], &"squallwing", "after Highstep")
	assert_near(Silhouettes.ENEMY_SIZE[&"dropper"], 0.6, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"dartling"], 0.5, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"squallwing"], 1.2, 0.0001)
	for id: StringName in NEW_FLYERS:
		assert_true(Silhouettes.is_flyer(id), "%s flies (contract 15.25)" % id)
	assert_eq(Silhouettes.FLYERS.slice(0, 3), [&"flitter", &"dusk_moth", &"moon_moth"] as Array[StringName], "the older flyers keep their places")
	assert_eq(Silhouettes.MARKS.find(&"drummed"), 13, "region 14 brings no status mark: a hover shows held")
	assert_true(Silhouettes.MARKS.size() == 14 or Silhouettes.MARKS[14] == &"hushed", "the next mark is region 15's")
	assert_false(Palette.PLAIN_GROUNDS.has(&"breezy_downs"), "Breezy Downs has its own scenery")


## Regions 9 to 12 draw exactly as they did before this step.
func test_regions_9_to_12_are_unchanged() -> void:
	assert_eq(_regions_9_to_12_hash(), REGIONS_9_TO_12, "the towers, creatures, marks and grounds of regions 9 to 12 draw as before")


## Every look of each new tower against every look of every other tower,
## old and new. The closest pairs are printed for docs/art/EXPANSION2_LOOK.md.
func test_every_new_look_differs_from_every_other_tower() -> void:
	var masks: Dictionary[String, PackedByteArray] = {}
	for type: StringName in Silhouettes.TOWERS:
		for look: Vector2i in LOOKS:
			masks["%s %d/%d" % [type, look.x, look.y]] = _mask(_tower(type, look.x, look.y), TOWER_RECT)
	var worst: Dictionary[String, float] = {}
	var tier_1: Dictionary[String, float] = {}
	for type: StringName in NEW_TOWERS:
		for look: Vector2i in LOOKS:
			var a: PackedByteArray = masks["%s %d/%d" % [type, look.x, look.y]]
			for other: StringName in Silhouettes.TOWERS:
				if other == type:
					continue
				for o: Vector2i in LOOKS:
					var v: float = _overlap(a, masks["%s %d/%d" % [other, o.x, o.y]])
					assert_true(v < MAX_OVERLAP, "%s %s and %s %s overlap %.2f" % [type, look, other, o, v])
					var key: String = "%s / %s" % [type, other]
					worst[key] = maxf(worst.get(key, 0.0), v)
					if look.x == 1 and o.x == 1:
						tier_1[key] = v
	_print_top("tower overlap", worst, 8)
	_print_top("tier 1 overlap", tier_1, 4)


## Each new tower's own looks differ from each other.
func test_each_new_towers_looks_differ() -> void:
	for type: StringName in NEW_TOWERS:
		var worst: float = 0.0
		for i: int in LOOKS.size():
			for j: int in range(i + 1, LOOKS.size()):
				var v: float = _overlap(_mask(_tower(type, LOOKS[i].x, LOOKS[i].y), TOWER_RECT), _mask(_tower(type, LOOKS[j].x, LOOKS[j].y), TOWER_RECT))
				assert_true(v < 0.97, "%s %s and %s differ: %.2f" % [type, LOOKS[i], LOOKS[j], v])
				worst = maxf(worst, v)
		print("  %s own looks: %.2f at most" % [type, worst])


## Every look of the new towers, tiers 1 to 6 on both paths, in color and
## flat, stays in the tower box (Silhouettes' header), and nothing but the
## pennants goes below the steps.
func test_new_towers_stay_in_their_box() -> void:
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
					var box: Rect2 = _bounds(pen)
					var label: String = "%s tier %d spec %d%s" % [type, tier, spec, " flat" if flat else ""]
					assert_true(box.position.x >= -54.0 and box.end.x <= 54.0, "%s stays within the cell width: %s" % [label, box])
					assert_true(box.position.y >= -86.0, "%s is not too tall: top %.1f" % [label, box.position.y])
					assert_true(box.end.y <= 42.0, "%s stays on its spot: bottom %.1f" % [label, box.end.y])
		for spec: int in [-1, 0, 1]:
			var tier: int = 1 if spec < 0 else 3
			for s: InkPen.Shape in _color_tower(type, tier, spec).shapes:
				if s.color.a >= 0.5:
					assert_true(_shape_box(s).end.y <= 30.0 + s.width * 0.5 + 0.01, "%s tier %d puts nothing below the ground line" % [type, tier])


## The Weather Vane is a thin mast over a short base, never a wide box: above
## its cap the flat silhouette is a few units wide, but for the arms and the
## arrow or pinwheel. Its arrow points right with a notched tail. The Tall
## Vane's arrow is longer and higher, over two crosses of arms; the Whirling
## Vane's arrow ends in four blades instead of a head.
func test_the_weather_vane_is_a_mast_with_an_arrow() -> void:
	var mast_y: float = 30.0 - 8.0 - 66.0
	assert_true(_width(&"weather_vane", 2, -1, mast_y) <= 12.0, "a thin mast between the arms and the arrow: %.1f" % _width(&"weather_vane", 2, -1, mast_y))
	var arrow: Rect2 = _brass_box(_color_tower(&"weather_vane", 2, -1))
	var tall: Rect2 = _brass_box(_color_tower(&"weather_vane", 3, 0))
	assert_true(arrow.size.x >= 70.0, "a long arrow: %s" % arrow)
	assert_true(tall.size.x >= arrow.size.x + 12.0, "the Tall Vane's arrow is longer: %s against %s" % [tall, arrow])
	assert_true(tall.position.y < arrow.position.y - 4.0, "and set higher: %.1f against %.1f" % [tall.position.y, arrow.position.y])
	assert_eq(_count_balls(_color_tower(&"weather_vane", 2, -1)), 2, "one cross of arms")
	assert_eq(_count_balls(_color_tower(&"weather_vane", 3, 0)), 4, "the Tall Vane has a second cross")
	# The head is the rightmost brass, the notched tail the leftmost.
	var head: Rect2 = Rect2()
	var tail: InkPen.Shape = null
	for s: InkPen.Shape in _color_tower(&"weather_vane", 2, -1).shapes:
		if s.color == Palette.BRASS and s.width <= 0.0 and _shape_box(s).size.x > 12.0:
			if _shape_box(s).get_center().x > 0.0:
				head = _shape_box(s)
			else:
				tail = s
	assert_true(head.end.x > 35.0, "the arrow points right: %s" % head)
	assert_not_null(tail, "a fletched tail")
	if tail != null:
		assert_eq(tail.points.size(), 7, "the tail is notched: a swallowtail")
		assert_true(tail.points[3].x > tail.points[2].x + 6.0, "the notch cuts into the tail")
	var blades: int = 0
	for s: InkPen.Shape in _color_tower(&"weather_vane", 3, 1).shapes:
		if s.width <= 0.0 and s.points.size() == 4 and (s.color == Palette.BRASS or s.color == Palette.ROOF_CLAY) and _shape_box(s).position.y < -50.0:
			blades += 1
	assert_eq(blades, 4, "the Whirling Vane's four blades")
	for s: InkPen.Shape in _color_tower(&"weather_vane", 3, 1).shapes:
		assert_false(s.color == Palette.BRASS and s.width <= 0.0 and s.points.size() == 3, "and no arrowhead")


## The Kite Post's hut and winch never change; its kite does: a diamond with a
## bow tie tail, a square box kite, or three small diamonds on one string.
func test_the_kite_changes_with_the_path() -> void:
	assert_eq(_count_kites(_color_tower(&"kite_post", 2, -1)), 1, "one diamond kite")
	assert_eq(_count_kites(_color_tower(&"kite_post", 3, 1)), 3, "the Kite Train's three diamonds")
	assert_eq(_count_kites(_color_tower(&"kite_post", 3, 0)), 0, "the Box Kite is no diamond")
	var box: Rect2 = Rect2()
	var bands: int = 0
	for s: InkPen.Shape in _color_tower(&"kite_post", 3, 0).shapes:
		if s.width <= 0.0 and (s.color == Palette.HONEY or s.color == Palette.ROOF_CLAY) and _shape_box(s).position.y < -60.0:
			box = _shape_box(s) if bands == 0 else box.merge(_shape_box(s))
			bands += 1
	assert_eq(bands, 2, "two bands")
	assert_true(absf(box.size.x - box.size.y) < 1.0, "the box kite is square: %s" % box)
	# Everything below the kites is the same hut and winch.
	var low: Rect2 = Rect2(-55.0, -45.0, 57.0, 75.0)
	for spec: int in 2:
		assert_eq(_low_points(_tower(&"kite_post", 3, spec), low), _low_points(_tower(&"kite_post", 3, 1 - spec), low), "the hut and winch stay")


## Every frame of the new creatures against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = []
	for type: StringName in NEW_CREATURES:
		pairs.append([type, Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)])
	pairs.append([&"squallwing", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)])
	for pair: Array in pairs:
		var type: StringName = pair[0]
		var rect: Rect2 = pair[2]
		var worst: float = 0.0
		var closest: StringName = &""
		var size: float = Silhouettes.enemy_size(type, 100.0)
		var limit: Rect2 = Rect2(-0.6 * size, -0.6 * size, 1.2 * size, 1.2 * size)
		for frame: int in 4:
			var pen: InkPen = _enemy(type, frame)
			assert_true(limit.encloses(_bounds(pen)), "%s frame %d stays in its box %s: %s" % [type, frame, limit, _bounds(pen)])
			var a: PackedByteArray = _mask(pen, rect)
			for other: StringName in pair[1]:
				if other == type:
					continue
				var v: float = _overlap(a, _mask(_enemy(other, 0), rect))
				assert_true(v < MAX_OVERLAP, "%s frame %d and %s overlap %.2f" % [type, frame, other, v])
				if v > worst:
					worst = v
					closest = other
		print("  %s closest: %s %.2f" % [type, closest, worst])


## Squallwing's wingtips stay inside its box with room to spare in every
## frame (EXPANSION2_LOOK.md 8.4 found them 0.25 over in the sketch).
func test_squallwings_wingtips_stay_inside() -> void:
	var size: float = Silhouettes.enemy_size(&"squallwing", 100.0)
	for frame: int in 4:
		var box: Rect2 = _bounds(_enemy(&"squallwing", frame))
		assert_true(box.position.x >= -0.6 * size + 1.0 and box.end.x <= 0.6 * size - 1.0, "frame %d: %s inside %.1f" % [frame, box, 0.6 * size])


## Flyers read as flying by shape: the shadow lies apart below the drawing,
## with a clear gap, in every frame. Walkers' feet stand on theirs.
func test_new_flyers_hover_above_their_shadows() -> void:
	for type: StringName in NEW_FLYERS:
		for frame: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, frame)
			var shadow: Rect2 = Rect2()
			for s: InkPen.Shape in pen.shapes:
				if s.color == Palette.SHADOW:
					shadow = _shape_box(s)
			assert_true(shadow.size.x > 0.0, "%s has a shadow" % type)
			var gap: float = shadow.position.y - _bounds(pen).end.y
			assert_true(gap >= 4.0, "%s frame %d flies %.1f above its shadow" % [type, frame, gap])


## The motion changes the drawing: the Dropper flaps and its stone swings,
## the Dartling's wings flick, Squallwing's wings beat slowly and its sack
## swings.
func test_new_creatures_move() -> void:
	for type: StringName in NEW_FLYERS:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_ne(_points(_enemy(type, 1)), _points(_enemy(type, 3)), "%s frames 1 and 3 differ" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)


## The Dropper and Squallwing carry Cragback's rock, the stone every thrower
## and dropper shares, below their bodies.
func test_droppers_carry_a_stone_below() -> void:
	for type: StringName in [&"dropper", &"squallwing"]:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, 0)
		var found: bool = false
		for s: InkPen.Shape in pen.shapes:
			if s.color == Palette.BOSS_CRAG_ROCK and s.width <= 0.0:
				found = true
				assert_true(_shape_box(s).get_center().y > 10.0, "%s's stone hangs below its body: %s" % [type, _shape_box(s)])
		assert_true(found, "%s carries a stone" % type)


## Warm is ours, cool is theirs: the new creatures' colors are cool. Each fill
## reaches contrast with its outline, for a deuteranope too, and is a checked
## graphic pair.
func test_region_14_colors() -> void:
	for c: Color in [Palette.CREATURE_DROP, Palette.CREATURE_DART, Palette.BOSS_SQUALL, Palette.BOSS_SQUALL_WING, Palette.BOSS_SQUALL_SACK]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["CREATURE_DROP", "CREATURE_DART", "BOSS_SQUALL", "BOSS_SQUALL_WING", "BOSS_SQUALL_SACK", "BOSS_CRAG_ROCK", "BRASS", "WOOD", "HONEY", "ROOF_CLAY", "PLASTER", "STONE"]:
		if token.begins_with("CREATURE") or token.begins_with("BOSS"):
			assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)


## The grey-green downland, judged: every graphic pair on it (the chalk road,
## spots, outlines, walls, route lines, features) reaches 3:1 and text 4.5:1,
## in normal vision and for a deuteranope.
func test_breezy_downs_ground_reaches_contrast() -> void:
	var n: int = 0
	for pair: PackedStringArray in Palette.ground_pairs():
		if pair[2].begins_with("breezy_downs:"):
			_check(pair[0], pair[1], GRAPHIC_MIN)
			n += 1
	assert_true(n >= 12, "every ground pair is checked: %d" % n)
	_check("TEXT_LIGHT", "DOWNS_GROUND", TEXT_MIN)
	_check("INK_LINE", "DOWNS_GROUND_LIGHT", GRAPHIC_MIN)
	assert_true(Palette.luminance(Palette.DOWNS_ROAD) > Palette.luminance(Palette.ROAD), "the chalk road is paler than the cart track")


## The hawthorns, cowslip leaves and trunks stand out from the turf by 2:1,
## the small flowers and grass by 3:1, in normal vision and for a
## deuteranope. The blossom reads on the crown.
func test_breezy_downs_scenery_colors() -> void:
	for token: String in ["DOWNS_HAWTHORN", "DOWNS_THORN_TRUNK", "DOWNS_COWSLIP_LEAF"]:
		_check(token, "DOWNS_GROUND", SCENERY_BIG_MIN)
	for token: String in ["DOWNS_MAY", "DOWNS_COWSLIP", "DOWNS_GRASS"]:
		_check(token, "DOWNS_GROUND", SCENERY_SMALL_MIN)
	_check("DOWNS_MAY", "DOWNS_HAWTHORN", 2.0)
	_check("DOWNS_COWSLIP", "DOWNS_COWSLIP_LEAF", 1.5)


## Over many cells Breezy Downs draws its hawthorns, cowslips and wind
## streaks, never the provisional round trees; hawthorns and cowslip
## clusters only away from roads.
func test_breezy_downs_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.DOWNS_HAWTHORN, Palette.DOWNS_COWSLIP_LEAF, Palette.DOWNS_COWSLIP, Palette.DOWNS_GRASS]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"breezy_downs")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.DOWNS_GROUND_LIGHT), "no plain bushes on the downs")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.DOWNS_HAWTHORN, Palette.DOWNS_COWSLIP_LEAF]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.DOWNS_GRASS.to_html(false)), "wind streaks may lie beside a road")


## A hawthorn is never a toadstool (EXPANSION2_LOOK.md 11.2): its trunk leans
## hard downwind, and its crown is flat, much wider than tall, and streams
## off to the right of the trunk's top instead of sitting level on it.
func test_hawthorns_lean_downwind() -> void:
	var trees: int = 0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"breezy_downs")
		var trunk: InkPen.Shape = null
		var crown: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.DOWNS_THORN_TRUNK and s.points.size() == 4:
				trunk = s
			if s.width <= 0.0 and s.color == Palette.DOWNS_HAWTHORN:
				crown = _shape_box(s)
		if trunk == null:
			continue
		trees += 1
		var foot: Vector2 = (trunk.points[0] + trunk.points[1]) * 0.5
		var top: Vector2 = (trunk.points[2] + trunk.points[3]) * 0.5
		var lean: float = rad_to_deg(atan2(top.x - foot.x, foot.y - top.y))
		assert_true(lean >= 30.0, "the trunk leans hard downwind: %.0f degrees" % lean)
		assert_true(crown.size.x >= 2.0 * crown.size.y, "a flat crown: %s" % crown)
		assert_true(crown.get_center().x >= top.x + 15.0, "the crown streams off to the right of the trunk: %.1f against %.1f" % [crown.get_center().x, top.x])
		assert_true(crown.position.x >= top.x - 12.0, "and is clipped short upwind: %.1f against %.1f" % [crown.position.x, top.x])
	assert_true(trees > 40, "hawthorns grow on the downs: %d" % trees)


## Nothing on the downs reads as a tower, a spot, a sheep or a creature: no
## lantern light, walls, timber, roofs, honey, brass or kite colors; no blue
## or lilac (cool is the creatures'); every pale fill is a small dot, so no
## chalk patch reads as a spot and nothing pale and round reads as a
## Puffball. Every piece stays in its cell.
func test_nothing_on_the_downs_reads_as_something_else() -> void:
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"breezy_downs")
			for c: Color in DOWNS_NEVER:
				assert_false(_uses(pen, c), "no #%s on the downs" % c.to_html(false))
			for s: InkPen.Shape in pen.shapes:
				if s.color.a < 0.5:
					continue
				var box: Rect2 = _shape_box(s)
				assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(box), "a piece stays in its cell: %s" % box)
				if s.color != Palette.INK_LINE:
					assert_false(s.color.b > s.color.r + 0.02 and s.color.b > s.color.g, "no blue: #%s" % s.color.to_html(false))
				if s.width <= 0.0 and Palette.luminance(s.color) > 0.5:
					assert_true(box.size.x <= 5.0 and box.size.y <= 5.0, "a pale fill is a small dot: #%s %s" % [s.color.to_html(false), box])


## Every filled shape of the new looks is a simple polygon the renderer can
## fill: a crossed outline fails to triangulate and draws nothing on a canvas.
func test_every_new_fill_triangulates() -> void:
	var pens: Dictionary[String, InkPen] = {}
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				pens["%s %d/%d" % [type, tier, spec]] = _color_tower(type, tier, spec)
	for type: StringName in NEW_FLYERS:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, f)
			pens["%s frame %d" % [type, f]] = pen
	for i: int in 200:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"breezy_downs")
		pens["breezy_downs %d" % i] = pen
	for key: String in pens:
		for s: InkPen.Shape in pens[key].shapes:
			if s.width <= 0.0:
				assert_true(Geometry2D.triangulate_polygon(s.points).size() > 0, "%s: a fill of %d points triangulates" % [key, s.points.size()])


# Helpers.

func _regions_9_to_12_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"firefly_jar", &"tinkers_shed", &"lighthouse", &"gingerbread_house", &"woodpecker_post", &"nettle_hut",
			&"wishing_well", &"cuckoo_clock"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"gnawler", &"rumblefoot", &"lobber", &"leafcloak", &"cragback", &"potlid", &"wobbler", &"kettlehump",
			&"popthorn", &"drumkin", &"pickpocket", &"boomtum"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	for mark: StringName in [&"stung", &"pecked", &"lent", &"held", &"drummed"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			all.update(_hash(pen).to_utf8_buffer())
	for ground: StringName in [&"copper_gorge", &"saltwind_heights", &"heatherfold", &"fairmeadow"]:
		for grid: PackedStringArray in [FEATURES, HILLS]:
			var pen: InkPen = InkPen.new(null)
			MapArt.ground_into(pen, grid, 100.0, ground)
			all.update(_hash(pen).to_utf8_buffer())
	return all.finish().hex_encode()


## The width of a tower's flat silhouette along the row `y`, for a cell of
## 100 at (0, 0).
func _width(type: StringName, tier: int, spec: int, y: float) -> float:
	var mask: PackedByteArray = _mask(_tower(type, tier, spec), Rect2(-55.0, y - 0.5, 110.0, 1.0))
	var row: int = 0
	for x: int in MASK:
		row += mask[(MASK / 2) * MASK + x]
	return float(row) * 110.0 / float(MASK)


## The box of every brass fill wider than a ball: the vane's arrow or blades.
func _brass_box(pen: InkPen) -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.BRASS and _shape_box(s).size.x > 8.0:
			box = _shape_box(s) if first else box.merge(_shape_box(s))
			first = false
	return box


## Brass balls at the ends of the compass arms.
func _count_balls(pen: InkPen) -> int:
	var n: int = 0
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.BRASS and s.width <= 0.0 and _shape_box(s).size.x < 8.0 and absf(_shape_box(s).get_center().x) > 10.0:
			n += 1
	return n


## Honey diamonds: four point honey fills.
func _count_kites(pen: InkPen) -> int:
	var n: int = 0
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.HONEY and s.width <= 0.0 and s.points.size() == 4 and _shape_box(s).size.y > 12.0:
			n += 1
	return n


## The flat mask cells inside `rect`.
func _low_points(pen: InkPen, rect: Rect2) -> PackedByteArray:
	return _mask(pen, rect)


func _color_tower(type: StringName, tier: int, spec: int) -> InkPen:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
	return pen


func _points(pen: InkPen) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for s: InkPen.Shape in pen.shapes:
		out.append(s.points)
	return out


func _tower(type: StringName, tier: int, spec: int) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT)
	Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
	return pen


func _enemy(type: StringName, frame: int) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT)
	Silhouettes.enemy_into(pen, type, Vector2.ZERO, Silhouettes.enemy_size(type, 100.0), frame)
	return pen


func _print_top(label: String, worst: Dictionary[String, float], n: int) -> void:
	var keys: Array = worst.keys()
	keys.sort_custom(func(x: String, y: String) -> bool: return worst[x] > worst[y])
	for k: int in mini(n, keys.size()):
		print("  %s %s: %.2f" % [label, keys[k], worst[keys[k]]])


func _start() -> HashingContext:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	return ctx


## As test_tiers.gd: every recorded shape, points rounded to 1/100 of a pixel.
func _hash(pen: InkPen) -> String:
	var ctx: HashingContext = _start()
	for s: InkPen.Shape in pen.shapes:
		var nums: PackedInt64Array = PackedInt64Array()
		for p: Vector2 in s.points:
			nums.append(roundi(p.x * 100.0))
			nums.append(roundi(p.y * 100.0))
		nums.append(roundi(s.width * 100.0))
		nums.append(s.color.to_rgba32())
		ctx.update(nums.to_byte_array())
	return ctx.finish().hex_encode()


func _check(fg: String, bg: String, minimum: float) -> void:
	var a: Color = Palette.token(fg)
	var b: Color = Palette.token(bg)
	assert_eq(a.a, 1.0, "%s exists" % fg)
	assert_eq(b.a, 1.0, "%s exists" % bg)
	var ratio: float = Palette.contrast(a, b)
	assert_true(ratio >= minimum, "%s on %s %.2f:1, needs %.1f:1" % [fg, bg, ratio, minimum])
	var deut: float = Palette.contrast(_deuteranope(a), _deuteranope(b))
	assert_true(deut >= minimum, "%s on %s for a deuteranope %.2f:1, needs %.1f:1" % [fg, bg, deut, minimum])


## As tests/theme/test_grounds.gd: Machado, Oliveira and Fernandes 2009.
func _deuteranope(c0: Color) -> Color:
	var c: Color = c0.srgb_to_linear()
	var r: float = 0.367322 * c.r + 0.860646 * c.g - 0.227968 * c.b
	var g: float = 0.280085 * c.r + 0.672501 * c.g + 0.047413 * c.b
	var b: float = -0.011820 * c.r + 0.042940 * c.g + 0.968881 * c.b
	return Color(clampf(r, 0.0, 1.0), clampf(g, 0.0, 1.0), clampf(b, 0.0, 1.0)).linear_to_srgb()


func _mix(i: int) -> int:
	var h: int = (i * 1274126177) ^ 0x5bd1
	return (h ^ (h >> 13)) & 0x7fffffff


func _uses(pen: InkPen, c: Color) -> bool:
	for s: InkPen.Shape in pen.shapes:
		if s.color.r == c.r and s.color.g == c.g and s.color.b == c.b and s.color.a >= 0.5:
			return true
	return false


func _shape_box(s: InkPen.Shape) -> Rect2:
	var box: Rect2 = Rect2(s.points[0], Vector2.ZERO)
	for p: Vector2 in s.points:
		box = box.expand(p)
	return box


## The box around every solid shape (soft shadows and glows left out).
func _bounds(pen: InkPen) -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	for s: InkPen.Shape in pen.shapes:
		if s.color.a < 0.5:
			continue
		for p: Vector2 in s.points:
			var r: Rect2 = Rect2(p, Vector2.ZERO).grow(s.width * 0.5)
			box = r if first else box.merge(r)
			first = false
	return box


## A MASK x MASK coverage grid of the recorded shapes over `rect`, as in
## test_silhouettes.gd.
func _mask(pen: InkPen, rect: Rect2) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	out.resize(MASK * MASK)
	var boxes: Array[Rect2] = []
	for s: InkPen.Shape in pen.shapes:
		boxes.append(_shape_box(s).grow(s.width * 0.5))
	var step: Vector2 = rect.size / float(MASK)
	for y: int in MASK:
		for x: int in MASK:
			var p: Vector2 = rect.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * step
			for k: int in pen.shapes.size():
				if not boxes[k].has_point(p) or pen.shapes[k].color.a < 0.5:
					continue
				if _covers(pen.shapes[k], p):
					out[y * MASK + x] = 1
					break
	return out


func _covers(s: InkPen.Shape, p: Vector2) -> bool:
	if s.width <= 0.0:
		return s.points.size() >= 3 and Geometry2D.is_point_in_polygon(p, s.points)
	var half: float = s.width * 0.5
	for i: int in s.points.size() - 1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, s.points[i], s.points[i + 1])) <= half:
			return true
	return false


func _overlap(a: PackedByteArray, b: PackedByteArray) -> float:
	var both: int = 0
	var either: int = 0
	for i: int in a.size():
		if a[i] == 1 and b[i] == 1:
			both += 1
		if a[i] == 1 or b[i] == 1:
			either += 1
	return 0.0 if either == 0 else float(both) / float(either)
