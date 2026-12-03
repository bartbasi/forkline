# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 10, Saltwind Heights (step E10.0, docs/art/EXPANSION2_LOOK.md 7, 8,
## 10.1, 11 and 13): the Lighthouse and the Gingerbread House at every look,
## the Lobber, the Leafcloak and Cragback, the hilltop `H`, the region's
## scenery and their colors. The boxes, flat colors, tier steps and pennants
## of every listed tower and creature are also checked by test_silhouettes.gd
## and test_tiers.gd; this file adds the overlap of every look against every
## other tower, every frame against every other creature, the hilltop, the
## scenery, and a hash that keeps region 9 as it was. Recorded with InkPen
## and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"lighthouse", &"gingerbread_house"]
const NEW_CREATURES: Array[StringName] = [&"lobber", &"leafcloak"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Region 9's towers at tiers 1 to 6 on both paths, its creature and boss in
## 4 frames, each in color and flat, and Copper Gorge's ground on FEATURES,
## recorded before step E10.0 changed any code (see _region_9_hash).
const REGION_9: String = "e8744514c40e242d887411efdd3ecec3832bf6a1d7d342bc0375195575f8e6e2"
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
## A small map with two hilltops beside plain spots.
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


func test_region_10_ids_are_registered() -> void:
	assert_eq(Silhouettes.TOWERS.slice(12, 14), NEW_TOWERS, "after region 9's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"lighthouse"], [&"storm_lamp", &"sweeping_lamp"])
	assert_eq(Silhouettes.SPECS[&"gingerbread_house"], [&"gingerbread_manor", &"candy_cane_fence"])
	assert_eq(Silhouettes.CREATURES.slice(20, 22), NEW_CREATURES, "after the Gnawler")
	assert_eq(Silhouettes.BOSSES[9], &"cragback", "after Rumblefoot")
	assert_near(Silhouettes.ENEMY_SIZE[&"lobber"], 0.64, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"leafcloak"], 0.62, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"cragback"], 1.2, 0.0001)
	for id: StringName in [&"lobber", &"leafcloak", &"cragback"]:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_false(Palette.PLAIN_GROUNDS.has(&"saltwind_heights"), "Saltwind Heights has its own scenery")


## Region 9 draws exactly as it did before this step.
func test_region_9_is_unchanged() -> void:
	assert_eq(_region_9_hash(), REGION_9, "region 9's towers, creatures and ground draw as before")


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
	_print_top("tower overlap", worst, 6)
	_print_top("tier 1 overlap", tier_1, 3)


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
## flat, stays in the tower box (Silhouettes' header).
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


## Every frame of the new walkers against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = [[&"lobber", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"leafcloak", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"cragback", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)]]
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


## The motion changes the outline: the Lobber's arm swings, the Leafcloak's
## cloak sways, Cragback lifts its boulder.
func test_new_creatures_move() -> void:
	for type: StringName in [&"lobber", &"leafcloak", &"cragback"]:
		var rect: Rect2 = Rect2(-75.0, -75.0, 150.0, 150.0)
		var rest: PackedByteArray = _mask(_enemy(type, 0), rect)
		assert_true(_overlap(rest, _mask(_enemy(type, 2), rect)) < 0.97, "%s moves between frames 0 and 2" % type)
	assert_true(_bounds(_enemy(&"cragback", 2)).position.y < _bounds(_enemy(&"cragback", 0)).position.y - 3.0, "the boulder lifts")


## Warm is ours, cool is theirs: the towers' new colors are warm, the new
## creatures' colors cool (blue to teal). Each fill reaches contrast with its
## outline, for a deuteranope too, and is a checked graphic pair.
func test_region_10_colors() -> void:
	for c: Color in [Palette.GINGER, Palette.GINGER_DARK, Palette.GUMDROP_A, Palette.GUMDROP_B]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	for c: Color in [Palette.CREATURE_LOB, Palette.CREATURE_LOB_POUCH, Palette.CREATURE_LEAF, Palette.BOSS_CRAG, Palette.BOSS_CRAG_ROCK]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["GINGER", "GINGER_DARK", "ICING", "CANE", "CREATURE_LOB", "CREATURE_LOB_POUCH", "CREATURE_LEAF", "BOSS_CRAG", "BOSS_CRAG_ROCK", "KNOLL"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)
	for pair: PackedStringArray in [PackedStringArray(["EYE", "CREATURE_LEAF_SHADE"]), PackedStringArray(["KNOLL_FACE", "KNOLL"])]:
		assert_true(listed.has(pair[0] + "/" + pair[1]), "%s/%s is a checked graphic pair" % [pair[0], pair[1]])
		_check(pair[0], pair[1], GRAPHIC_MIN)


## A hilltop is a build spot raised on a knoll: the spot stands higher than a
## plain one, the knoll is wider than the spot, and a dark cliff face drops to
## the bottom of the cell. All of it stays in its cell, and no scenery grows
## on it.
func test_hilltops_stand_on_a_knoll() -> void:
	var pen: InkPen = InkPen.new(null)
	MapArt.ground_into(pen, HILLS, 100.0, &"saltwind_heights")
	var plain: Rect2 = _pad_in(pen, Rect2(100, 300, 100, 100))
	var hill: Rect2 = _pad_in(pen, Rect2(100, 100, 100, 100))
	assert_true(plain.has_area() and hill.has_area(), "both cells draw a pad")
	assert_near(plain.get_center().y - 300.0 - (hill.get_center().y - 100.0), MapArt.HILL_RISE * 100.0, 0.5, "the hilltop's spot stands higher")
	var knoll: Rect2 = _color_in(pen, Palette.KNOLL, Rect2(100, 100, 100, 100))
	var face: Rect2 = _color_in(pen, Palette.KNOLL_FACE, Rect2(100, 100, 100, 100))
	assert_true(knoll.size.x > hill.size.x + 6.0, "the knoll is wider than the spot: %s and %s" % [knoll, hill])
	assert_true(knoll.position.y < hill.position.y, "the knoll rises behind the spot")
	assert_true(face.end.y >= 198.0 and face.position.y > knoll.position.y, "the cliff face drops to the bottom of the cell: %s" % face)
	assert_false(_color_in(pen, Palette.KNOLL, Rect2(400, 300, 100, 100)).has_area(), "a plain spot has no knoll")
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.KNOLL or s.color == Palette.KNOLL_FACE:
			var box: Rect2 = _shape_box(s)
			var cell: Rect2 = Rect2(floorf(box.get_center().x / 100.0) * 100.0, floorf(box.get_center().y / 100.0) * 100.0, 100.0, 100.0)
			assert_true(cell.grow(1.0).encloses(box), "a hilltop stays in its cell: %s" % box)
	for c: Color in [Palette.SALTWIND_GORSE, Palette.SALTWIND_SLATE, Palette.SALTWIND_THRIFT_LEAF]:
		assert_false(_color_in(pen, c, Rect2(100, 100, 100, 100)).has_area(), "no scenery on a hilltop")


## In one flat color a hilltop still reads: its outline reaches above a
## plain spot's and down to the bottom of the cell.
func test_a_hilltop_reads_by_shape() -> void:
	var hill: Rect2 = _flat_extent(PackedStringArray(["H"]))
	var spot: Rect2 = _flat_extent(PackedStringArray(["o"]))
	assert_true(hill.position.y < spot.position.y - 8.0, "it rises above a spot: %s and %s" % [hill, spot])
	assert_true(hill.end.y >= 49.0, "it reaches the bottom of its cell: %s" % hill)
	assert_true(hill.size.x > spot.size.x, "it is wider than a spot")


## A run map's ground follows its first feature character; a hilltop takes it
## to Saltwind Heights (contract 15.20), and every ground draws a hilltop on
## a map of 20 rows.
func test_hilltops_on_any_ground() -> void:
	assert_eq(MapArt.ground_of(&"", HILLS), &"saltwind_heights")
	assert_eq(MapArt.ground_of(&"", PackedStringArray(["..T....", ".H.#..."])), &"hollow_lanes", "the first feature wins")
	assert_eq(MapArt.ground_of(&"copper_gorge", HILLS), &"copper_gorge", "a region wins")
	var tall: PackedStringArray = PackedStringArray()
	for r: int in 20:
		tall.append(HILLS[r % HILLS.size()])
	for g: StringName in MapArt.GROUNDS:
		var pen: InkPen = InkPen.new(null)
		MapArt.ground_into(pen, tall, 100.0, g)
		assert_true(_color_in(pen, Palette.KNOLL, Rect2(100, 1900, 100, 100)).has_area() or _color_in(pen, Palette.KNOLL, Rect2(500, 1900, 100, 100)).has_area() or _color_in(pen, Palette.KNOLL, Rect2(100, 1700, 100, 100)).has_area(), "%s draws hilltops down a tall map" % g)


## The gorse cushions, thrift cushions and slate slabs stand out from the sea
## grass by 2:1, the small flowers and grass streaks by 3:1, in normal vision
## and for a deuteranope.
func test_saltwind_scenery_colors() -> void:
	for token: String in ["SALTWIND_GORSE", "SALTWIND_THRIFT_LEAF", "SALTWIND_SLATE"]:
		_check(token, "SALTWIND_GROUND", SCENERY_BIG_MIN)
	for token: String in ["SALTWIND_GORSE_FLOWER", "SALTWIND_THRIFT", "SALTWIND_GRASS"]:
		_check(token, "SALTWIND_GROUND", SCENERY_SMALL_MIN)


## Over many cells Saltwind Heights draws its gorse, thrift, slabs and grass,
## never the provisional round trees; cushions and slabs only away from roads.
func test_saltwind_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.SALTWIND_GORSE, Palette.SALTWIND_THRIFT_LEAF, Palette.SALTWIND_SLATE, Palette.SALTWIND_GRASS, Palette.SALTWIND_GORSE_FLOWER, Palette.SALTWIND_THRIFT]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"saltwind_heights")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.TIMBER), "no tree trunks on the heights")
			assert_false(_uses(pen, Palette.SALTWIND_GROUND_LIGHT), "no plain bushes on the heights")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.SALTWIND_GORSE, Palette.SALTWIND_THRIFT_LEAF, Palette.SALTWIND_SLATE]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.SALTWIND_GRASS.to_html(false)), "grass streaks may stand beside a road")


## Nothing on the heights is tall (EXPANSION2_LOOK.md 11.3: flat against
## Copper Gorge's crags): every piece stays under a third of a cell, and a
## gorse cushion is more than twice as wide as it is tall.
func test_saltwind_scenery_is_low_and_flat() -> void:
	var tallest: float = 0.0
	var gorse_tallest: float = 0.0
	var gorse_narrowest: float = 1000.0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"saltwind_heights")
		for s: InkPen.Shape in pen.shapes:
			if s.color.a < 0.5:
				continue
			var box: Rect2 = _shape_box(s)
			tallest = maxf(tallest, box.size.y)
			if s.color == Palette.SALTWIND_GORSE and s.width <= 0.0:
				gorse_tallest = maxf(gorse_tallest, box.size.y)
				gorse_narrowest = minf(gorse_narrowest, box.size.x)
	assert_true(tallest <= 33.0, "every piece stays low: %.0f" % tallest)
	assert_true(gorse_tallest > 0.0 and gorse_narrowest > 2.0 * gorse_tallest, "gorse is wide and low: %.0f by %.0f" % [gorse_narrowest, gorse_tallest])


# Helpers.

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


## The box of the filled PAD shape whose center lies in `cell`.
func _pad_in(pen: InkPen, cell: Rect2) -> Rect2:
	for s: InkPen.Shape in pen.shapes:
		if s.width <= 0.0 and s.color == Palette.PAD and cell.has_point(_shape_box(s).get_center()):
			return _shape_box(s)
	return Rect2()


## The box of every shape of color `c` whose center lies in `cell`.
func _color_in(pen: InkPen, c: Color, cell: Rect2) -> Rect2:
	var out: Rect2 = Rect2()
	for s: InkPen.Shape in pen.shapes:
		if s.color == c and cell.has_point(_shape_box(s).get_center()):
			out = _shape_box(s) if not out.has_area() else out.merge(_shape_box(s))
	return out


## The flat outline of a one cell map, relative to the cell center, without
## the ground fill and its light patches.
func _flat_extent(grid: PackedStringArray) -> Rect2:
	var pen: InkPen = InkPen.new(null, FLAT)
	MapArt.ground_into(pen, grid, 100.0, &"saltwind_heights")
	var out: Rect2 = Rect2()
	var first: bool = true
	for s: InkPen.Shape in pen.shapes:
		if s.color.a < 0.9:
			continue
		var box: Rect2 = _shape_box(s).grow(s.width * 0.5)
		if box.size.x >= 99.0:
			continue
		out = box if first else out.merge(box)
		first = false
	return Rect2(out.position - Vector2(50, 50), out.size)


func _region_9_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"firefly_jar", &"tinkers_shed"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"gnawler", &"rumblefoot"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	var ground: InkPen = InkPen.new(null)
	MapArt.ground_into(ground, FEATURES, 100.0, &"copper_gorge")
	all.update(_hash(ground).to_utf8_buffer())
	return all.finish().hex_encode()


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
