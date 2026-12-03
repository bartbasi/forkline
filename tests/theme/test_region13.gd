# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 13, Tenfords (step E13.0, docs/art/EXPANSION2_LOOK.md 7, 8, 10, 11
## and 13): the Gatehouse and the Dovecote at every look, the Stiltwalker and
## Highstep, stepping stones `S` in MapArt, the sturdy gate's pillars, the
## climb icon, the region's scenery and their colors. The boxes, flat colors,
## tier steps and pennants of every listed tower and creature are also checked
## by test_silhouettes.gd and test_tiers.gd; this file adds the overlap of
## every look against every other tower, every frame against every other
## creature, the map pieces, the scenery, and hashes that keep region 12 and
## every gate look as they were. Recorded with InkPen and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
## EXPANSION2_LOOK.md 7.3 and 16 asked E13.0 to keep the Firefly Jar and the
## real Gatehouse under the sketch's 0.73.
const JAR_GATEHOUSE_MAX: float = 0.73
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const CELL_RECT: Rect2 = Rect2(-50.0, -50.0, 100.0, 100.0)
const NEW_TOWERS: Array[StringName] = [&"gatehouse", &"dovecote"]
const NEW_CREATURES: Array[StringName] = [&"stiltwalker"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Region 12's towers at tiers 1 to 6 on both paths, its creatures and boss
## in 4 frames, each in color and flat, its held and drummed marks in 4
## frames, and Fairmeadow's ground on FEATURES, recorded before step E13.0
## changed any code.
const REGION_12: String = "91a74bfa09dd47571be5324303193bf0883ee6e4099c0e50dfe7f5933768d223"
## Every gate look, across and side on, recorded before step E13.0: the
## sturdy pillars are drawn over a gate, never into it.
const GATES: String = "07d41e6143219c793505c34975497096d8bbaa6a1137012d93a0a730b936ea25"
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
## A run of two stones on a road that runs up and down, and one of three on a
## road that runs across.
const STONES: PackedStringArray = [
	"...1...",
	".o.#.o.",
	"...S...",
	"...S...",
	"...#...",
	".o.#...",
	"...####",
	"......#",
	"#SSS###",
	"#.o.o..",
	"B......",
]
## The breakers' crack as the render draws it (src/render/map_routes.gd),
## in units of a 100 cell around the gate's center: the climb icon must
## differ from it by shape.
const CRACK: PackedVector2Array = [Vector2(-2, -44), Vector2(6, -32), Vector2(-4, -22), Vector2(5, -10), Vector2(-1, 2)]


func test_region_13_ids_are_registered() -> void:
	assert_eq(Silhouettes.TOWERS.slice(18, 20), NEW_TOWERS, "after region 12's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"gatehouse"], [&"stone_gatehouse", &"barbican"])
	assert_eq(Silhouettes.SPECS[&"dovecote"], [&"royal_dovecote", &"dove_flock"])
	assert_eq(Silhouettes.CREATURES.slice(27, 28), NEW_CREATURES, "after the Pickpocket")
	assert_eq(Silhouettes.BOSSES[12], &"highstep", "after Boomtum")
	assert_near(Silhouettes.ENEMY_SIZE[&"stiltwalker"], 0.7, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"highstep"], 1.16, 0.0001)
	for id: StringName in [&"stiltwalker", &"highstep"]:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_eq(Silhouettes.MARKS.find(&"drummed"), 13, "region 13 brings no status mark")
	assert_true(Silhouettes.MARKS.size() == 14 or Silhouettes.MARKS[14] == &"hushed", "the next mark is region 15's")
	assert_false(Palette.PLAIN_GROUNDS.has(&"tenfords"), "Tenfords has its own scenery")


## Region 12 draws exactly as it did before this step.
func test_region_12_is_unchanged() -> void:
	assert_eq(_region_12_hash(), REGION_12, "region 12's towers, creatures, marks and ground draw as before")


## Every gate look draws exactly as before: the sturdy gate is an overlay.
func test_gate_looks_are_unchanged() -> void:
	var all: HashingContext = _start()
	for look: int in 6:
		for across: bool in [true, false]:
			var pen: InkPen = InkPen.new(null)
			MapArt.gate_into(pen, Vector2(37.0, 51.0), 100.0, across, look as MapArt.Gate)
			all.update(_hash(pen).to_utf8_buffer())
	assert_eq(all.finish().hex_encode(), GATES)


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
	_print_top("tier 1 overlap", tier_1, 3)


## Risk 1 of EXPANSION2_LOOK.md 15: the Firefly Jar against the real
## Gatehouse, every look of each, stays under the sketch's 0.73.
func test_the_firefly_jar_and_the_gatehouse_stay_apart() -> void:
	var worst: float = 0.0
	for a: Vector2i in LOOKS:
		for b: Vector2i in LOOKS:
			var v: float = _overlap(_mask(_tower(&"firefly_jar", a.x, a.y), TOWER_RECT), _mask(_tower(&"gatehouse", b.x, b.y), TOWER_RECT))
			assert_true(v < JAR_GATEHOUSE_MAX, "Firefly Jar %s and Gatehouse %s overlap %.2f" % [a, b, v])
			worst = maxf(worst, v)
	print("  firefly jar / gatehouse: %.2f at most" % worst)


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


## The Gatehouse's arched passage is cut out of its outline, so it shows in
## one flat color at every look, and the tower has no merlons: its top is a
## roof. The tier 3 paths change the signature piece: the Stone Gatehouse is
## wide and squat, the Barbican adds a turret with a cone cap on each side.
## The Dovecote's tier 3 paths: the Royal Dovecote's roof is a brass crown,
## the Dove Flock has a wider drum and four doves.
func test_the_paths_change_the_signature_piece() -> void:
	for look: Vector2i in LOOKS:
		var m: PackedByteArray = _mask(_tower(&"gatehouse", look.x, look.y), TOWER_RECT)
		var step: float = Silhouettes.STEP_HEIGHT * float(mini(look.x, 3) - 1)
		# A point inside the passage, just above the ground line of the building.
		assert_eq(_mask_at(m, Vector2(0.0, 30.0 - step - 6.0)), 0, "the passage shows in flat at %s" % look)
		assert_eq(_mask_at(m, Vector2(-18.0 if look.y == 0 else -12.0, 30.0 - step - 6.0)), 1, "beside the passage is wall at %s" % look)
	# Widths above the steps, at a height in the building's own units.
	var tall: Rect2 = _bounds(_tower(&"gatehouse", 2, -1))
	var squat: Rect2 = _bounds(_tower(&"gatehouse", 3, 0))
	assert_true(_width(&"gatehouse", 3, 0, -20.0) > _width(&"gatehouse", 2, -1, -20.0) + 30.0, "the Stone Gatehouse is wide")
	assert_true(squat.position.y > tall.position.y + 10.0, "and squat: %s and %s" % [squat, tall])
	assert_true(_width(&"gatehouse", 3, 1, -46.0) > _width(&"gatehouse", 2, -1, -46.0) + 20.0, "the Barbican's turrets stand out on both sides")
	assert_true(_width(&"gatehouse", 3, 1, -12.0) < 40.0, "and its foot stays narrow")
	assert_true(_uses(_color_tower(&"gatehouse", 1, -1), Palette.HONEY), "a honey flag")
	assert_false(_uses(_color_tower(&"gatehouse", 1, -1), Palette.PENNANT), "never the pennants' red")
	assert_eq(_count_fills(_color_tower(&"gatehouse", 3, 1), Palette.ROOF_SLATE), 3, "the Barbican: a roof and two cone caps")
	assert_true(_uses(_color_tower(&"dovecote", 2, -1), Palette.ROOF_CLAY), "a clay mushroom roof")
	assert_false(_uses(_color_tower(&"dovecote", 2, -1), Palette.BRASS))
	assert_true(_uses(_color_tower(&"dovecote", 3, 0), Palette.BRASS), "the Royal Dovecote's crown is brass")
	assert_true(_width(&"dovecote", 3, 1, -45.0) > _width(&"dovecote", 2, -1, -45.0) + 8.0, "the Dove Flock's drum is wider")
	assert_eq(_doves(_color_tower(&"dovecote", 2, -1)), 2, "two doves on the rim")
	assert_eq(_doves(_color_tower(&"dovecote", 3, 0)), 2)
	assert_eq(_doves(_color_tower(&"dovecote", 3, 1)), 4, "the Dove Flock brings four")


## Every frame of the new creature and boss against every other creature or
## boss at its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = []
	for type: StringName in NEW_CREATURES:
		pairs.append([type, Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)])
	pairs.append([&"highstep", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)])
	for pair: Array in pairs:
		var type: StringName = pair[0]
		var rect: Rect2 = pair[2]
		var worst: float = 0.0
		var closest: StringName = &""
		var size: float = Silhouettes.enemy_size(type, 100.0)
		var limit: Rect2 = Rect2(-0.6 * size, -0.6 * size, 1.2 * size, 1.2 * size)
		for frame: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2.ZERO, size, frame)
				assert_true(limit.encloses(_bounds(pen)), "%s frame %d stays in its box %s: %s" % [type, frame, limit, _bounds(pen)])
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


## The motion changes the drawing: the stilts stride, and Highstep lifts one
## knee and then the other.
func test_new_creatures_move() -> void:
	for type: StringName in [&"stiltwalker", &"highstep"]:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_ne(_points(_enemy(type, 1)), _points(_enemy(type, 3)), "%s frames 1 and 3 differ" % type)
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 2)), "%s frames 0 and 2 differ" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)


## The Stiltwalker is a small round body high on two long stilts: two poles,
## each longer than the body is wide, reaching the feet line.
func test_the_stiltwalker_stands_on_two_long_stilts() -> void:
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"stiltwalker", Vector2.ZERO, 100.0, frame)
		var poles: int = 0
		var body: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.color == Palette.CREATURE_STILT_POLE and s.width > 0.0 and s.points.size() == 2 and s.points[0].distance_to(s.points[1]) > 40.0:
				poles += 1
				assert_true(maxf(s.points[0].y, s.points[1].y) > 25.0, "a stilt reaches down to the feet: %s" % s.points)
			if s.color == Palette.CREATURE_STILT and s.width <= 0.0 and _shape_box(s).size.x > body.size.x:
				body = _shape_box(s)
		assert_eq(poles, 2, "two long stilts in frame %d" % frame)
		assert_true(body.end.y < 0.0, "the body rides high, above the middle of the box: %s" % body)


## Highstep high steps: on frames 1 and 3 one knee comes up high, above the
## hips, and its foot leaves the ground; on frames 0 and 2 both feet are down.
## The raised knee stays inside the box (EXPANSION2_LOOK.md 8.4).
func test_highsteps_knee_comes_up_inside_its_box() -> void:
	var dark: Color = Palette.BOSS_HIGH.darkened(0.3)
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"highstep", Vector2.ZERO, 100.0, frame)
		var knees: Array[Vector2] = []
		var feet: Array[Vector2] = []
		for s: InkPen.Shape in pen.shapes:
			if s.color != dark or s.width > 0.0:
				continue
			var box: Rect2 = _shape_box(s)
			if absf(box.size.x - box.size.y) < 0.5:
				knees.append(box.get_center())
			elif box.size.x > 2.0 * box.size.y:
				feet.append(box.get_center())
		assert_eq(knees.size(), 2, "two knees in frame %d" % frame)
		assert_eq(feet.size(), 2, "two feet in frame %d" % frame)
		var high: int = 0
		for k: Vector2 in knees:
			if k.y < 0.0:
				high += 1
		var lifted: int = 0
		for f: Vector2 in feet:
			if f.y < 28.0:
				lifted += 1
		assert_eq(high, 1 if frame % 2 == 1 else 0, "one knee high on frames 1 and 3, frame %d: %s" % [frame, knees])
		assert_eq(lifted, 1 if frame % 2 == 1 else 0, "and its foot off the ground, frame %d: %s" % [frame, feet])
		assert_true(Rect2(-60, -60, 120, 120).encloses(_bounds(pen)), "frame %d in the box: %s" % [frame, _bounds(pen)])


## Warm is ours, cool is theirs: the towers are stone, slate, plaster, clay,
## honey and brass; the new creatures' colors are cool (blue to violet). Each
## fill reaches contrast with its outline, for a deuteranope too, and is a
## checked graphic pair.
func test_region_13_colors() -> void:
	for c: Color in [Palette.STONE, Palette.PLASTER, Palette.ROOF_CLAY, Palette.HONEY, Palette.BRASS, Palette.TIMBER]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	for c: Color in [Palette.CREATURE_STILT, Palette.CREATURE_STILT_POLE, Palette.BOSS_HIGH]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["STONE", "HONEY", "PLASTER", "BRASS", "CREATURE_STILT", "CREATURE_STILT_POLE", "BOSS_HIGH"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)


## A stepping stone tile: the sand inside the road's edges becomes dark
## water, no wider than the road and inside its cell, with the road's border
## still running along both sides; three outlined stones along the road's
## line, each inside the water; ripples are open arcs. Never pale dots or
## chevrons. A plain road has none of it.
func test_stepping_stones_are_water_and_three_stones() -> void:
	var pen: InkPen = InkPen.new(null)
	MapArt.ground_into(pen, STONES, 100.0, &"tenfords")
	for at: Vector2i in [Vector2i(3, 2), Vector2i(3, 3), Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8)]:
		var cell: Rect2 = Rect2(Vector2(at) * 100.0, Vector2(100, 100))
		var vertical: bool = at.y < 6
		var water: int = 0
		var stones: Array[Vector2] = []
		for s: InkPen.Shape in pen.shapes:
			var box: Rect2 = _shape_box(s)
			if not cell.has_point(box.get_center()):
				continue
			if s.color == Palette.STREAM:
				water += 1
				assert_true(s.width <= MapArt.ROAD_WIDTH * 100.0 + 0.01, "the water is no wider than the road at %s" % at)
				assert_true(cell.grow(0.5).encloses(box), "the water stays in its cell at %s: %s" % [at, box])
			elif s.color == Palette.STEP_STONE and s.width <= 0.0:
				stones.append(box.get_center())
				var off: float = absf(box.get_center().x - cell.get_center().x) if vertical else absf(box.get_center().y - cell.get_center().y)
				assert_true(off + MapArt.STONE_RX <= MapArt.ROAD_WIDTH * 50.0, "a stone sits inside the water at %s" % at)
				assert_true(box.size.x < MapArt.SPOT_RX * 100.0, "a stone is smaller than a spot")
				assert_true(_outlined(pen, box), "a stone has an ink outline at %s" % at)
			elif s.color == Palette.RIPPLE:
				assert_true(s.width > 0.0 and not s.closed, "ripples are open arcs at %s" % at)
			for c: Color in [Palette.ROUTE, Palette.FLOUR, Palette.ICE, Palette.ICE_DEEP, Palette.ROAD_DOT, Palette.TENFORDS_ROAD_DOT]:
				assert_false(s.color == c and box.size.x < 12.0, "no pale dots or chevrons on the water at %s" % at)
		assert_true(water >= 1, "water on the stones at %s" % at)
		assert_eq(stones.size(), 3, "three stones at %s" % at)
		assert_true(_covered_by(pen, Palette.TENFORDS_ROAD_EDGE, cell.get_center() + (Vector2(28, 0) if vertical else Vector2(0, 28))), "the road's border runs beside the water at %s" % at)
	var plain: Rect2 = Rect2(300, 400, 100, 100)
	for s: InkPen.Shape in pen.shapes:
		assert_false((s.color == Palette.STREAM or s.color == Palette.STEP_STONE) and plain.has_point(_shape_box(s).get_center()), "a plain road has no stones")


## A bank line marks each end of a run of stones, where the water meets the
## sand, and none between two stone tiles, so a run reads as one stream.
func test_banks_close_each_run_of_stones() -> void:
	var pen: InkPen = InkPen.new(null)
	MapArt.ground_into(pen, STONES, 100.0, &"tenfords")
	var banks: Array[Vector2] = []
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.TENFORDS_ROAD_EDGE and s.width > 0.0 and s.width < 4.0:
			banks.append(_shape_box(s).get_center())
	var want: Array[Vector2] = [Vector2(350, 201), Vector2(350, 399), Vector2(101, 850), Vector2(399, 850)]
	assert_eq(banks.size(), want.size(), "two banks for each run: %s" % [banks])
	for w: Vector2 in want:
		var found: bool = false
		for b: Vector2 in banks:
			found = found or b.distance_to(w) < 1.5
		assert_true(found, "a bank at %s: %s" % [w, banks])


## A run map's ground follows its first feature character: stepping stones
## take it to Tenfords (contract 15.20). Every ground draws the stones on a map
## of 20 rows, and the stones' colors read on every road.
func test_stones_on_any_ground() -> void:
	assert_eq(MapArt.ground_of(&"", STONES), &"tenfords")
	assert_eq(MapArt.ground_of(&"", PackedStringArray(["..T....", "...S..."])), &"hollow_lanes", "the first feature wins")
	assert_eq(MapArt.ground_of(&"fairmeadow", STONES), &"fairmeadow", "a region wins")
	var tall: PackedStringArray = PackedStringArray()
	for r: int in 20:
		tall.append(STONES[r % STONES.size()])
	for g: StringName in MapArt.GROUNDS:
		var pen: InkPen = InkPen.new(null)
		MapArt.ground_into(pen, tall, 100.0, g)
		var n: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.color == Palette.STEP_STONE and s.width <= 0.0:
				n += 1
		assert_eq(n, 30, "%s draws three stones on each of ten stone tiles" % g)
		_check("STREAM", Palette.ground_token(g, "ROAD"), GRAPHIC_MIN)


## The stones read on the water, the ripples too, and a route line over it.
func test_stepping_stone_colors() -> void:
	_check("STEP_STONE", "STREAM", GRAPHIC_MIN)
	_check("INK_LINE", "STEP_STONE", GRAPHIC_MIN)
	_check("RIPPLE", "STREAM", GRAPHIC_MIN)
	_check("ROUTE", "STREAM", GRAPHIC_MIN)
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for key: String in ["STEP_STONE/STREAM", "INK_LINE/STEP_STONE", "RIPPLE/STREAM", "ROUTE/STREAM", "STREAM/TENFORDS_ROAD"]:
		assert_true(listed.has(key), "%s is a checked graphic pair" % key)


## A sturdy gate (contract 15.25): a stone pillar with a wider dark capstone
## at the foot of each post, across and side on, wider than the wooden post,
## inside the cell. In one flat color the gate's outline grows at the posts'
## feet, so a sturdy gate never shows by color alone.
func test_sturdy_pillars_stand_at_the_post_feet() -> void:
	for across: bool in [true, false]:
		var pen: InkPen = InkPen.new(null)
		MapArt.sturdy_into(pen, Vector2.ZERO, 100.0, across)
		var pillars: Array[Rect2] = []
		var caps: Array[Rect2] = []
		for s: InkPen.Shape in pen.shapes:
			if s.width > 0.0:
				continue
			if s.color == Palette.STONE:
				pillars.append(_shape_box(s))
			elif s.color == Palette.STONE_DARK:
				caps.append(_shape_box(s))
		assert_eq(pillars.size(), 2, "two pillars, across %s" % across)
		assert_eq(caps.size(), 2, "two capstones, across %s" % across)
		var posts: Array[float] = [-33.0, 33.0]
		if not across:
			posts = [13.0, -13.0]
		for i: int in mini(pillars.size(), caps.size()):
			assert_near(pillars[i].get_center().x, posts[i], 0.01, "a pillar on its post")
			assert_true(pillars[i].size.x > 12.0, "wider than the post and its casing: %s" % pillars[i])
			assert_true(caps[i].size.x > pillars[i].size.x and caps[i].end.y <= pillars[i].position.y + 0.01, "a wider capstone on top")
		assert_true(CELL_RECT.encloses(_bounds(pen)), "inside the cell: %s" % _bounds(pen))
		var plain: InkPen = _gate(across, MapArt.Gate.CLOSED, true)
		var sturdy: InkPen = _gate(across, MapArt.Gate.CLOSED, true)
		MapArt.sturdy_into(sturdy, Vector2.ZERO, 100.0, across)
		var a: PackedByteArray = _mask(plain, CELL_RECT)
		var b: PackedByteArray = _mask(sturdy, CELL_RECT)
		var outside: Vector2 = Vector2(43, -8) if across else Vector2(-21.5, 1.5)
		assert_eq(_mask_at_rect(a, CELL_RECT, outside), 0, "the plain gate leaves %s empty" % outside)
		assert_eq(_mask_at_rect(b, CELL_RECT, outside), 1, "the sturdy gate covers %s" % outside)
		print("  sturdy against plain, across %s: %.2f" % [across, _overlap(a, b)])


## A fixed gate's padlock still shows on a sturdy gate: across, no pillar
## touches it; side on, the near pillar covers only its right edge.
func test_a_fixed_gates_padlock_still_shows() -> void:
	for across: bool in [true, false]:
		var gate: InkPen = _gate(across, MapArt.Gate.FIXED, false)
		var lock: Rect2 = Rect2()
		for s: InkPen.Shape in gate.shapes:
			if s.color == Palette.IRON and s.width <= 0.0:
				lock = _shape_box(s)
		assert_true(lock.has_area(), "the padlock's body")
		var pen: InkPen = InkPen.new(null)
		MapArt.sturdy_into(pen, Vector2.ZERO, 100.0, across)
		var left: float = lock.end.x
		for s: InkPen.Shape in pen.shapes:
			if s.width > 0.0 or s.color.a < 0.5:
				continue
			var box: Rect2 = _shape_box(s)
			if across:
				assert_false(box.intersects(lock), "no pillar touches the padlock: %s" % box)
			elif box.intersects(lock):
				left = minf(left, box.position.x)
		assert_true(left - lock.position.x >= 0.6 * lock.size.x, "most of the padlock shows: %.1f of %.1f" % [left - lock.position.x, lock.size.x])


## The climb icon: an arch of FLOUR in an ink casing, its middle well above
## its feet, with an arrowhead on the side the route goes, inside the cell. By
## shape it differs from the breakers' crack.
func test_the_climb_icon_hops_over_the_gate() -> void:
	var heads: Dictionary[Vector2i, Vector2] = {}
	for dir: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var pen: InkPen = InkPen.new(null)
		MapArt.climb_into(pen, Vector2.ZERO, 100.0, dir)
		assert_true(CELL_RECT.grow(1.0).encloses(_bounds(pen)), "inside the cell for %s: %s" % [dir, _bounds(pen)])
		var arch: PackedVector2Array = PackedVector2Array()
		for s: InkPen.Shape in pen.shapes:
			assert_true(s.color == Palette.FLOUR or s.color == Palette.INK_LINE, "flour in ink: #%s" % s.color.to_html(false))
			if s.color == Palette.FLOUR and s.width > 0.0:
				arch = s.points
			elif s.color == Palette.FLOUR:
				heads[dir] = _shape_box(s).get_center()
		assert_true(arch.size() > 4, "an arch for %s" % dir)
		if arch.size() > 4 and heads.has(dir):
			var top: float = 0.0
			for p: Vector2 in arch:
				top = minf(top, p.y)
			assert_true(top < minf(arch[0].y, heads[dir].y) - 20.0, "the arch rises over the gate from both feet for %s: %.1f" % [dir, top])
			assert_true(top < -38.0, "above the gate's top for %s: %.1f" % [dir, top])
		assert_true(_uses(pen, Palette.INK_LINE), "an ink casing for %s" % dir)
	assert_true(heads[Vector2i(1, 0)].x > 15.0 and heads[Vector2i(-1, 0)].x < -15.0, "the arrowhead points the way across: %s" % [heads])
	assert_true(heads[Vector2i(0, 1)].y > 15.0 and heads[Vector2i(0, -1)].y < 0.0, "and up or down: %s" % [heads])
	var crack: InkPen = InkPen.new(null, FLAT)
	crack.line_px = 2.5
	crack.begin(Vector2.ZERO, 1.0)
	crack.path(CRACK, 5.0, Palette.FLOUR)
	for dir: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var climb: InkPen = InkPen.new(null, FLAT)
		MapArt.climb_into(climb, Vector2.ZERO, 100.0, dir)
		var v: float = _overlap(_own_mask(climb), _own_mask(crack))
		assert_true(v < 0.5, "the climb icon and the crack differ by shape: %.2f" % v)
		print("  climb %s against the crack: %.2f" % [dir, v])


## The pollards, the pools' banks and the iris leaves stand out from the
## water meadow by 2:1, the switches, flowers and tufts by 3:1, in normal
## vision and for a deuteranope.
func test_tenfords_scenery_colors() -> void:
	for token: String in ["TENFORDS_POLLARD", "TENFORDS_IRIS_LEAF"]:
		_check(token, "TENFORDS_GROUND", SCENERY_BIG_MIN)
	for token: String in ["TENFORDS_SWITCH", "TENFORDS_SWITCH_DARK", "TENFORDS_IRIS", "TENFORDS_TUFT"]:
		_check(token, "TENFORDS_GROUND", SCENERY_SMALL_MIN)
	_check("RIPPLE", "STREAM", SCENERY_SMALL_MIN)


## Over many cells Tenfords draws its willows, pools, irises and tufts, never
## the provisional round trees; willows, pools and iris clumps only away from
## roads. Water never stands beside a road.
func test_tenfords_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.TENFORDS_POLLARD, Palette.TENFORDS_SWITCH, Palette.STREAM, Palette.TENFORDS_IRIS_LEAF, Palette.TENFORDS_IRIS, Palette.TENFORDS_TUFT]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"tenfords")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.TENFORDS_GROUND_LIGHT), "no plain bushes in the water meadow")
			assert_false(_uses(pen, Palette.TIMBER), "no bark trunks")
			assert_false(_uses(pen, Palette.STEP_STONE), "no stones in a pool")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.TENFORDS_POLLARD, Palette.TENFORDS_SWITCH, Palette.STREAM, Palette.RIPPLE]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.TENFORDS_TUFT.to_html(false)), "tufts may stand beside a road")


## Apart from Blossomvale by shape (EXPANSION2_LOOK.md 11.3): nothing in the
## water meadow is a round crown. Every outlined piece more than 12 units
## either way is at least twice as tall as wide (a trunk or a sword leaf) or
## twice as wide as tall (a pool's bank or a pollard's knuckle), and a willow
## is a broom of at least eight thin switches. Every piece stays in its cell.
func test_tenfords_has_no_round_crowns() -> void:
	var leaves: int = 0
	var pools: int = 0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"tenfords")
		var switches: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.color.a < 0.5:
				continue
			var box: Rect2 = _shape_box(s)
			assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(box), "a piece stays in its cell: %s" % box)
			if s.width > 0.0:
				if s.color == Palette.TENFORDS_SWITCH or s.color == Palette.TENFORDS_SWITCH_DARK:
					switches += 1
				continue
			var tall: bool = box.size.y >= 2.0 * box.size.x
			var low: bool = box.size.x >= 2.0 * box.size.y
			if box.size.x > 12.0 or box.size.y > 12.0:
				assert_true(tall or low, "#%s is not a round crown: %s" % [s.color.to_html(false), box])
			if tall and s.color == Palette.TENFORDS_IRIS_LEAF:
				leaves += 1
			if low and s.color == Palette.TENFORDS_IRIS_LEAF and box.size.x > 50.0:
				pools += 1
		if _uses(pen, Palette.TENFORDS_POLLARD):
			assert_true(switches >= 8, "a broom of switches: %d" % switches)
	assert_true(leaves > 0 and pools > 0, "iris leaves and pools are drawn: %d %d" % [leaves, pools])


## On a whole map, water off the roads stands only on ground cells with no
## road beside them, so the only water on or by a road is a stepping stone
## tile (EXPANSION2_LOOK.md 10.2).
func test_tenfords_water_never_touches_a_road() -> void:
	var tall: PackedStringArray = PackedStringArray()
	for r: int in 20:
		tall.append(STONES[r % STONES.size()])
	var pen: InkPen = InkPen.new(null)
	MapArt.ground_into(pen, tall, 100.0, &"tenfords")
	var pools: int = 0
	for s: InkPen.Shape in pen.shapes:
		if s.color != Palette.STREAM:
			continue
		var at: Vector2i = Vector2i(floori(_shape_box(s).get_center().x / 100.0), floori(_shape_box(s).get_center().y / 100.0))
		if tall[at.y][at.x] == "S":
			continue
		pools += 1
		assert_eq(tall[at.y][at.x], ".", "a pool at %s is on a ground cell" % at)
		for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			var n: Vector2i = at + d
			if n.y >= 0 and n.y < tall.size() and n.x >= 0 and n.x < 7:
				assert_true(tall[n.y][n.x] == "." or tall[n.y][n.x] == "o", "no road beside the pool at %s" % at)
	print("  pools on a 20 row Tenfords map: %d" % pools)


## Every filled shape of the new looks is a simple polygon the renderer can
## fill: a crossed outline fails to triangulate and draws nothing on a canvas.
func test_every_new_fill_triangulates() -> void:
	var pens: Dictionary[String, InkPen] = {}
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				pens["%s %d/%d" % [type, tier, spec]] = _color_tower(type, tier, spec)
	for type: StringName in NEW_CREATURES + [&"highstep"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, f)
			pens["%s frame %d" % [type, f]] = pen
	for i: int in 200:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"tenfords")
		pens["tenfords %d" % i] = pen
	var ground: InkPen = InkPen.new(null)
	MapArt.ground_into(ground, STONES, 100.0, &"tenfords")
	pens["stones"] = ground
	for across: bool in [true, false]:
		var pen: InkPen = InkPen.new(null)
		MapArt.sturdy_into(pen, Vector2.ZERO, 100.0, across)
		pens["sturdy %s" % across] = pen
	for dir: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var pen: InkPen = InkPen.new(null)
		MapArt.climb_into(pen, Vector2.ZERO, 100.0, dir)
		pens["climb %s" % dir] = pen
	for key: String in pens:
		for s: InkPen.Shape in pens[key].shapes:
			if s.width <= 0.0:
				assert_true(Geometry2D.triangulate_polygon(s.points).size() > 0, "%s: a fill of %d points triangulates" % [key, s.points.size()])


# Helpers.

func _region_12_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"wishing_well", &"cuckoo_clock"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"popthorn", &"drumkin", &"pickpocket", &"boomtum"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	for mark: StringName in [&"held", &"drummed"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			all.update(_hash(pen).to_utf8_buffer())
	var ground: InkPen = InkPen.new(null)
	MapArt.ground_into(ground, FEATURES, 100.0, &"fairmeadow")
	all.update(_hash(ground).to_utf8_buffer())
	return all.finish().hex_encode()


func _gate(across: bool, look: MapArt.Gate, flat: bool) -> InkPen:
	var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
	MapArt.gate_into(pen, Vector2.ZERO, 100.0, across, look)
	return pen


## The doves of a Dovecote: small cream heads, each a round fill about 6
## units across.
func _doves(pen: InkPen) -> int:
	var n: int = 0
	for s: InkPen.Shape in pen.shapes:
		var box: Rect2 = _shape_box(s)
		if s.color == Palette.PLASTER and s.width <= 0.0 and absf(box.size.x - box.size.y) < 0.2 and box.size.x > 5.0 and box.size.x < 8.0:
			n += 1
	return n


## How wide a tower's flat look spans at `y` units above its building's
## ground line (above the steps), from its leftmost to its rightmost covered
## sample, in units. A passage in the middle does not make it narrower.
func _width(type: StringName, tier: int, spec: int, y: float) -> float:
	var pen: InkPen = _tower(type, tier, spec)
	var at: float = 30.0 - Silhouettes.STEP_HEIGHT * float(mini(tier, 3) - 1) + y
	var left: float = INF
	var right: float = -INF
	for i: int in 220:
		var p: Vector2 = Vector2(-55.0 + 0.5 * (float(i) + 0.5), at)
		for s: InkPen.Shape in pen.shapes:
			if s.color.a >= 0.5 and _shape_box(s).grow(s.width * 0.5).has_point(p) and _covers(s, p):
				left = minf(left, p.x)
				right = maxf(right, p.x)
				break
	return maxf(right - left, 0.0)


func _count_fills(pen: InkPen, c: Color) -> int:
	var n: int = 0
	for s: InkPen.Shape in pen.shapes:
		if s.color == c and s.width <= 0.0:
			n += 1
	return n


## True when an ink outline closes round `box`.
func _outlined(pen: InkPen, box: Rect2) -> bool:
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.INK_LINE and s.width > 0.0 and _shape_box(s).grow(0.5).encloses(box) and _shape_box(s).size.x < box.size.x + 1.0:
			return true
	return false


func _covered_by(pen: InkPen, c: Color, p: Vector2) -> bool:
	for s: InkPen.Shape in pen.shapes:
		if s.color == c and _shape_box(s).grow(s.width * 0.5).has_point(p) and _covers(s, p):
			return true
	return false


func _mask_at(mask: PackedByteArray, p: Vector2) -> int:
	return _mask_at_rect(mask, TOWER_RECT, p)


func _mask_at_rect(mask: PackedByteArray, rect: Rect2, p: Vector2) -> int:
	var cell: Vector2 = (p - rect.position) / rect.size * float(MASK)
	return mask[clampi(int(cell.y), 0, MASK - 1) * MASK + clampi(int(cell.x), 0, MASK - 1)]


func _color_tower(type: StringName, tier: int, spec: int) -> InkPen:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
	return pen


func _points(pen: InkPen) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for s: InkPen.Shape in pen.shapes:
		out.append(s.points)
	return out


## A mask of a drawing over its own box, so only its shape counts.
func _own_mask(pen: InkPen) -> PackedByteArray:
	var box: Rect2 = _bounds(pen)
	var side: float = maxf(box.size.x, box.size.y)
	return _mask(pen, Rect2(box.get_center() - Vector2(side, side) * 0.5, Vector2(side, side)))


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
