# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 9, Copper Gorge (step E9.0, docs/art/EXPANSION2_LOOK.md 7, 8, 11
## and 13): the Firefly Jar and the Tinker's Shed at every look, the Gnawler
## and Rumblefoot, the region's scenery and their colors. The boxes, flat
## colors, tier steps and pennants of every listed tower and creature are
## checked by test_silhouettes.gd and test_tiers.gd; this file adds the
## overlap of every look against every other tower, every frame against every
## other creature, and the scenery. Recorded with InkPen and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"firefly_jar", &"tinkers_shed"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0


func test_region_9_ids_are_registered() -> void:
	var n: int = Silhouettes.TOWERS.size()
	assert_eq(Silhouettes.TOWERS.slice(10, 12), NEW_TOWERS, "after the 10 older towers, in campaign order")
	assert_true(n >= 12)
	assert_eq(Silhouettes.SPECS[&"firefly_jar"], [&"firefly_swarm", &"far_flicker"])
	assert_eq(Silhouettes.SPECS[&"tinkers_shed"], [&"master_tinker", &"patch_crew"])
	assert_eq(Silhouettes.CREATURES[19], &"gnawler", "after the 19 older creatures")
	assert_eq(Silhouettes.BOSSES[8], &"rumblefoot", "after the 8 older bosses")
	assert_near(Silhouettes.ENEMY_SIZE[&"gnawler"], 0.62, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"rumblefoot"], 1.16, 0.0001)
	assert_false(Silhouettes.is_flyer(&"gnawler"))
	assert_false(Silhouettes.is_flyer(&"rumblefoot"))
	assert_false(Palette.PLAIN_GROUNDS.has(&"copper_gorge"), "Copper Gorge has its own scenery")


## Every look of each new tower against every look of every other tower,
## old and new. The closest pairs are printed for docs/art/EXPANSION2_LOOK.md.
func test_every_new_look_differs_from_every_other_tower() -> void:
	var masks: Dictionary[String, PackedByteArray] = {}
	for type: StringName in Silhouettes.TOWERS:
		for look: Vector2i in LOOKS:
			masks["%s %d/%d" % [type, look.x, look.y]] = _mask(_tower(type, look.x, look.y), TOWER_RECT)
	var worst: Dictionary[String, float] = {}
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
	var keys: Array = worst.keys()
	keys.sort_custom(func(x: String, y: String) -> bool: return worst[x] > worst[y])
	for k: int in mini(6, keys.size()):
		print("  tower overlap %s: %.2f" % [keys[k], worst[keys[k]]])


## Every frame of the new walkers against every other creature and boss at
## its own size, as on the map.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = [[&"gnawler", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"rumblefoot", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)]]
	for pair: Array in pairs:
		var type: StringName = pair[0]
		var rect: Rect2 = pair[2]
		var worst: float = 0.0
		var closest: StringName = &""
		for frame: int in 4:
			var a: PackedByteArray = _mask(_enemy(type, frame), rect)
			for other: StringName in pair[1]:
				if other == type:
					continue
				var v: float = _overlap(a, _mask(_enemy(other, 0), rect))
				assert_true(v < MAX_OVERLAP, "%s frame %d and %s overlap %.2f" % [type, frame, other, v])
				if v > worst:
					worst = v
					closest = other
		print("  %s closest: %s %.2f" % [type, closest, worst])


## Rumblefoot raises one foot at a time and puts it down with dust: frames
## 1 and 3 lift a foot, so the outline changes.
func test_rumblefoot_stomps() -> void:
	var rect: Rect2 = Rect2(-75.0, -75.0, 150.0, 150.0)
	var down: PackedByteArray = _mask(_enemy(&"rumblefoot", 0), rect)
	for frame: int in [1, 3]:
		assert_true(_overlap(down, _mask(_enemy(&"rumblefoot", frame), rect)) < 0.97, "frame %d lifts a foot" % frame)
	assert_true(_overlap(_mask(_enemy(&"rumblefoot", 1), rect), _mask(_enemy(&"rumblefoot", 3), rect)) < 0.97, "a different foot each time")


## Warm is ours, cool is theirs: the towers' new color is warm, the new
## creatures' colors are cool. Each body reaches contrast with its outline,
## for a deuteranope too, and is a checked graphic pair.
func test_region_9_colors() -> void:
	assert_true(Palette.GLASS.r > Palette.GLASS.b, "the jar's glass is warm")
	for c: Color in [Palette.CREATURE_GNAW, Palette.CREATURE_GNAW_TAIL, Palette.BOSS_RUMBLE]:
		assert_true(c.b > c.r and c.b > c.g, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["GLASS", "CREATURE_GNAW", "CREATURE_GNAW_TAIL", "BOSS_RUMBLE"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)


## The crags and ferns stand out from the rust by 2:1, the small chips and
## tufts by 3:1, in normal vision and for a deuteranope.
func test_copper_gorge_scenery_colors() -> void:
	for token: String in ["COPPER_ROCK", "COPPER_FERN"]:
		_check(token, "COPPER_GROUND", SCENERY_BIG_MIN)
	for token: String in ["COPPER_CHIP", "COPPER_TUFT"]:
		_check(token, "COPPER_GROUND", SCENERY_SMALL_MIN)


## Over many cells Copper Gorge draws its crags, fern fans, chips and tufts,
## never the provisional round trees; crags only away from roads.
func test_copper_gorge_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"copper_gorge")
			for c: Color in [Palette.COPPER_ROCK, Palette.COPPER_FERN, Palette.COPPER_CHIP, Palette.COPPER_TUFT]:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.TIMBER), "no tree trunks in the gorge")
			assert_false(_uses(pen, Palette.COPPER_GROUND_LIGHT), "no plain bushes in the gorge")
	for c: Color in [Palette.COPPER_ROCK, Palette.COPPER_FERN, Palette.COPPER_CHIP, Palette.COPPER_TUFT]:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.COPPER_ROCK, Palette.COPPER_FERN]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))


## A crag is tall, a fern fan is low (EXPANSION2_LOOK.md 11.3: tall against
## Saltwind Heights' flat pieces).
func test_crags_are_tall_and_ferns_low() -> void:
	var crag: float = 0.0
	var fern: float = 0.0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"copper_gorge")
		for s: InkPen.Shape in pen.shapes:
			var h: float = _shape_box(s).size.y
			if s.color == Palette.COPPER_ROCK:
				crag = maxf(crag, h)
			elif s.color == Palette.COPPER_FERN:
				fern = maxf(fern, h)
	assert_true(crag >= 60.0, "a crag stands most of a cell tall: %.0f" % crag)
	assert_true(fern > 0.0 and fern <= 30.0, "a fern fan stays low: %.0f" % fern)


# Helpers.

func _tower(type: StringName, tier: int, spec: int) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT)
	Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
	return pen


func _enemy(type: StringName, frame: int) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT)
	Silhouettes.enemy_into(pen, type, Vector2.ZERO, Silhouettes.enemy_size(type, 100.0), frame)
	return pen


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
