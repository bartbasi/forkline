# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Tiers 4 to 6 (contract 15.2 and 15.12, docs/art/EXPANSION2_LOOK.md): the
## tier 3 path's look plus one pennant per tier above 3, inside the tower's
## box, the count readable in the outline. Tiers 1 to 3, the older marks and
## the grounds of regions 1 to 8 stay exactly as they were drawn before A13.
## Recorded with InkPen and no canvas, so this runs headless.

const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
## The hashes of the drawings before A13 (see _hash). The drawings were
## checked equal to those of 9ac6343, before step A4 changed any code: every tower at tiers 1 to 3 in
## color and flat, the 7 older marks in 4 frames, and the 8 grounds and the
## feature layer on the FEATURES map. A deliberate change to an older look
## records them again.
const TIERS_1_TO_3: String = "63b1a0f4cc945590d53b91be0318fea43ec2836570581405b96eaa08fbe22835"
const OLDER_MARKS: String = "17f6ad342a0d9072b8a0f86b9d9a294c734a23e5190af82199223bc3112d935b"
const OLDER_GROUNDS: String = "7b8587f5e5b11b6442931d0712e80f7d640f42bd113c1d727fbfd722f4a12a7c"
## The cast of regions 1 to 8, drawn before A13. Later regions add to
## Silhouettes' lists; these stay as they are.
const OLDER_TOWERS: Array[StringName] = [&"sling_post", &"pumpkin_catapult", &"lullaby_bell", &"longbow_loft", &"firework_tower",
	&"bakery", &"bramble_cottage", &"scarecrow", &"snow_fort", &"moth_lantern"]
const OLDER_ENEMIES: Array[StringName] = [
	&"scamp", &"pip", &"skitter", &"flitter", &"shellback", &"bubbler", &"puffball", &"puff", &"mender", &"gatecrasher", &"dusk_moth",
	&"mossbud", &"mistwisp", &"gleamer", &"sleepyhead", &"snowroller", &"yawner", &"blinker", &"hootling",
	&"grumblesack", &"ironshell", &"moon_moth", &"old_tusk", &"burrowbelly", &"old_hayrick", &"snowsnore", &"glimmertoad"]
## Every creature and boss of regions 1 to 8 in 4 frames, in color and flat,
## recorded before step E9.0 changed any code.
const OLDER_CREATURES: String = "f17cc9e7755921575c3a1b1a9e96e96307a4c256d2cdf9708fe04934641a5f36"
const OLDER_MARK_IDS: Array[StringName] = [&"hidden", &"napping", &"fright", &"awake", &"doze", &"low", &"dug"]
const OLDER_GROUND_IDS: Array[StringName] = [&"lantern_hill", &"millbrook", &"willow_fen", &"moonspire_keep",
	&"hollow_lanes", &"russet_orchards", &"frostpine_ridge", &"starglen"]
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


func test_tiers_1_to_3_are_unchanged() -> void:
	assert_eq(Silhouettes.TOWERS.slice(0, OLDER_TOWERS.size()), OLDER_TOWERS, "the older towers keep their places")
	var all: HashingContext = _start()
	for type: StringName in OLDER_TOWERS:
		for look: Vector2i in LOOKS:
			for flat: bool in [false, true]:
				all.update(_hash(_tower(type, look.x, look.y, flat, Vector2(37.0, 51.0))).to_utf8_buffer())
	assert_eq(all.finish().hex_encode(), TIERS_1_TO_3, "every tower at tiers 1 to 3 draws as before")


func test_older_creatures_and_bosses_are_unchanged() -> void:
	var all: HashingContext = _start()
	for type: StringName in OLDER_ENEMIES:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	assert_eq(all.finish().hex_encode(), OLDER_CREATURES, "every creature and boss of regions 1 to 8 draws as before")


func test_older_marks_and_grounds_are_unchanged() -> void:
	var marks: HashingContext = _start()
	for mark: StringName in OLDER_MARK_IDS:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			marks.update(_hash(pen).to_utf8_buffer())
	assert_eq(marks.finish().hex_encode(), OLDER_MARKS, "the 7 older marks draw as before")
	var grounds: HashingContext = _start()
	for g: StringName in OLDER_GROUND_IDS:
		var pen: InkPen = InkPen.new(null)
		MapArt.ground_into(pen, FEATURES, 100.0, g)
		grounds.update(_hash(pen).to_utf8_buffer())
	var layer: InkPen = InkPen.new(null)
	MapArt.features_into(layer, FEATURES, 100.0)
	grounds.update(_hash(layer).to_utf8_buffer())
	assert_eq(grounds.finish().hex_encode(), OLDER_GROUNDS, "the grounds of regions 1 to 8 and the features draw as before")


func test_tiers_4_to_6_draw_inside_the_box() -> void:
	for type: StringName in Silhouettes.TOWERS:
		for tier: int in range(4, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var label: String = "%s tier %d spec %d%s" % [type, tier, spec, " flat" if flat else ""]
					var box: Rect2 = _bounds(_tower(type, tier, spec, flat))
					assert_true(box.position.x >= -54.0 and box.end.x <= 54.0, "%s stays within the cell width: %s" % [label, box])
					assert_true(box.position.y >= -86.0, "%s is not too tall: top %.1f" % [label, box.position.y])
					assert_true(box.end.y <= 42.0, "%s stays on its spot: bottom %.1f" % [label, box.end.y])


func test_each_tier_above_3_adds_one_pennant() -> void:
	for type: StringName in Silhouettes.TOWERS:
		for tier: int in range(1, 7):
			var spec: int = 1 if tier >= 3 else -1
			var pennants: Array[InkPen.Shape] = _pennants(_tower(type, tier, spec, false))
			assert_eq(pennants.size(), maxi(tier - 3, 0), "%s tier %d" % [type, tier])
			var xs: Array[float] = []
			for p: InkPen.Shape in pennants:
				var box: Rect2 = _shape_box(p)
				# The tip reaches below the steps' ground line (center + 30), so
				# the count shows in the outline.
				assert_true(box.end.y >= 38.0, "%s tier %d: a pennant hangs below the steps: %s" % [type, tier, box])
				assert_true(box.size.x >= 18.0 and box.size.y >= 20.0, "%s tier %d: a pennant is big enough to count: %s" % [type, tier, box])
				for x: float in xs:
					assert_true(absf(x - box.get_center().x) >= 20.0, "%s tier %d: pennants stand apart" % [type, tier])
				xs.append(box.get_center().x)


func test_tiers_4_to_6_keep_the_tier_3_look() -> void:
	for type: StringName in Silhouettes.TOWERS:
		for spec: int in 2:
			var three: InkPen = _tower(type, 3, spec, false)
			for tier: int in range(4, 7):
				var high: InkPen = _tower(type, tier, spec, false)
				assert_true(high.shapes.size() > three.shapes.size(), "%s tier %d draws more" % [type, tier])
				var same: bool = true
				for i: int in three.shapes.size():
					if three.shapes[i].points != high.shapes[i].points or three.shapes[i].color != high.shapes[i].color:
						same = false
						break
				assert_true(same, "%s tier %d spec %d is the tier 3 path's drawing, then its pennants" % [type, tier, spec])


## In one flat color, tiers 3 to 6 differ along the foot of the tower, where
## the pennants' tips show: 0, 1, 2 or 3 teeth below the steps.
func test_tiers_3_to_6_differ_in_outline() -> void:
	var foot: Rect2 = Rect2(-50.0, 30.0, 100.0, 12.0)
	for type: StringName in Silhouettes.TOWERS:
		for spec: int in 2:
			var counts: Array[int] = []
			for tier: int in range(3, 7):
				counts.append(_teeth(_tower(type, tier, spec, true), foot))
			assert_eq(counts, [0, 1, 2, 3] as Array[int], "%s spec %d: teeth below the steps at tiers 3 to 6" % [type, spec])


func test_tiers_clamp_and_specs_hold_at_high_tiers() -> void:
	assert_eq(Silhouettes.TOP_TIER, 6)
	for type: StringName in Silhouettes.TOWERS:
		assert_eq(_hash(_tower(type, 9, 0, false)), _hash(_tower(type, 6, 0, false)), "%s: above 6 draws tier 6" % type)
		assert_eq(_hash(_tower(type, 0, -1, false)), _hash(_tower(type, 1, -1, false)), "%s: below 1 draws tier 1" % type)
		assert_ne(_hash(_tower(type, 5, 0, false)), _hash(_tower(type, 5, 1, false)), "%s: the path still shows at tier 5" % type)


func test_pennant_colors_reach_contrast() -> void:
	assert_true(Palette.contrast(Palette.INK_LINE, Palette.PENNANT) >= 3.0, "the pennant in its outline")
	assert_true(Palette.contrast(Palette.INK_LINE, Palette.STONE) >= 3.0, "the outline on the steps")
	assert_true(Palette.contrast(Palette.INK_LINE, Palette.PAD) >= 3.0, "the outline on the spot")
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for pair: String in ["INK_LINE/PENNANT", "INK_LINE/STONE", "INK_LINE/PAD", "PLASTER/PENNANT", "INK_LINE/BONE"]:
		assert_true(listed.has(pair), "%s is a checked graphic pair" % pair)


# Helpers.

func _tower(type: StringName, tier: int, spec: int, flat: bool, at: Vector2 = Vector2.ZERO) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
	Silhouettes.tower_into(pen, type, tier, spec, at, 100.0)
	return pen


func _pennants(pen: InkPen) -> Array[InkPen.Shape]:
	var out: Array[InkPen.Shape] = []
	for s: InkPen.Shape in pen.shapes:
		if s.width <= 0.0 and s.color == Palette.PENNANT:
			out.append(s)
	return out


## Runs of covered points along a line just below the steps, at y 36.
func _teeth(pen: InkPen, foot: Rect2) -> int:
	var runs: int = 0
	var inside: bool = false
	var x: float = foot.position.x
	while x <= foot.end.x:
		var p: Vector2 = Vector2(x, 36.0)
		var hit: bool = false
		for s: InkPen.Shape in pen.shapes:
			if s.color.a >= 0.5 and _covers(s, p):
				hit = true
				break
		if hit and not inside:
			runs += 1
		inside = hit
		x += 0.5
	return runs


func _covers(s: InkPen.Shape, p: Vector2) -> bool:
	if s.width <= 0.0:
		return s.points.size() >= 3 and Geometry2D.is_point_in_polygon(p, s.points)
	var half: float = s.width * 0.5
	for i: int in s.points.size() - 1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, s.points[i], s.points[i + 1])) <= half:
			return true
	return false


func _shape_box(s: InkPen.Shape) -> Rect2:
	var box: Rect2 = Rect2(s.points[0], Vector2.ZERO)
	for p: Vector2 in s.points:
		box = box.expand(p)
	return box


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


func _start() -> HashingContext:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	return ctx


## A hash of every recorded shape: points rounded to 1/100 of a pixel, width
## and color, so it does not hang on the last bits of a float.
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
