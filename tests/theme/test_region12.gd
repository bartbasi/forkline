# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 12, Fairmeadow (step E12.0, docs/art/EXPANSION2_LOOK.md 7, 8, 9,
## 11 and 13): the Wishing Well and the Cuckoo Clock at every look, the
## Popthorn, the Drumkin, the Pickpocket and Boomtum, the held and drummed
## marks, the region's scenery, its ground and their colors. The boxes, flat
## colors, tier steps and pennants of every listed tower and creature are also
## checked by test_silhouettes.gd and test_tiers.gd, and every mark's box and
## casing by test_marks.gd; this file adds the overlap of every look against
## every other tower, every frame against every other creature, the new marks
## in their places beside the older ones, the scenery, and a hash that keeps
## region 11 as it was. Recorded with InkPen and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"wishing_well", &"cuckoo_clock"]
const NEW_CREATURES: Array[StringName] = [&"popthorn", &"drumkin", &"pickpocket"]
const NEW_MARKS: Array[StringName] = [&"held", &"drummed"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
const TEXT_MIN: float = 4.5
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Region 11's towers at tiers 1 to 6 on both paths, its creatures and boss
## in 4 frames, each in color and flat, its stung, pecked and lent marks in 4
## frames, and Heatherfold's ground on FEATURES, recorded before step E12.0
## changed any code but one: the Ironbeak's bird stands 4 units lower, so it
## stays inside MapAtlas.TOWER_REACH (tests/render/tower_extent.gd). The hash
## before that trim was 1a0f9d24...
const REGION_11: String = "a64133c9ac62c51c9bafb1a33a6ee1ecf60a00fae28e923a3ba179245b42b8ba"
## The place kept free for the later mark of EXPANSION2_LOOK.md 9, for a box
## of 100 at (0, 0).
const FREE_SLOTS: Dictionary[String, Rect2] = {
	"hushed, at the right shoulder": Rect2(28.0, -48.0, 30.0, 26.0),
}
## The drowsy "z z" over a slowed creature (Silhouettes.draw_drowsy, which
## draws straight to a canvas): its two z's in every frame, with their casing.
const DROWSY: Array = [Rect2(2.0, -72.0, 21.0, 27.0), Rect2(20.0, -86.0, 17.0, 23.0)]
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
## Colors the fair would bring and that the scenery must never use: pennant
## red, lantern light, cottage walls, timber and roofs, honey.
const FAIR_ONLY: Array[Color] = [Palette.PENNANT, Palette.LANTERN, Palette.LANTERN_CORE, Palette.GLOW, Palette.PLASTER, Palette.TIMBER,
	Palette.WOOD, Palette.ROOF_CLAY, Palette.ROOF_SLATE, Palette.ROOF_PLUM, Palette.HONEY, Palette.BRASS]


func test_region_12_ids_are_registered() -> void:
	assert_eq(Silhouettes.TOWERS.slice(16, 18), NEW_TOWERS, "after region 11's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"wishing_well"], [&"golden_well", &"deep_well"])
	assert_eq(Silhouettes.SPECS[&"cuckoo_clock"], [&"grandfather_clock", &"town_clock"])
	assert_eq(Silhouettes.CREATURES.slice(24, 27), NEW_CREATURES, "after the Wobbler")
	assert_eq(Silhouettes.BOSSES[11], &"boomtum", "after Kettlehump")
	assert_near(Silhouettes.ENEMY_SIZE[&"popthorn"], 0.6, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"drumkin"], 0.64, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"pickpocket"], 0.6, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"boomtum"], 1.2, 0.0001)
	for id: StringName in [&"popthorn", &"drumkin", &"pickpocket", &"boomtum"]:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_eq(Silhouettes.MARKS.slice(12, 14), NEW_MARKS, "at the end, after region 11's marks")
	assert_false(Silhouettes.TOWER_MARKS.has(&"held") or Silhouettes.TOWER_MARKS.has(&"drummed"), "they go over creatures")
	assert_false(Palette.PLAIN_GROUNDS.has(&"fairmeadow"), "Fairmeadow has its own scenery")


## Region 11 draws exactly as it did before this step, but for the Ironbeak
## trim noted at REGION_11.
func test_region_11_is_unchanged() -> void:
	assert_eq(_region_11_hash(), REGION_11, "region 11's towers, creatures, marks and ground draw as before")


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


## The tier 3 paths change the signature piece where the plan puts it: the
## Golden Well's roof turns to brass with a coin rising above it, the Deep
## Well loses its roof and reaches wider with a bucket outside each post; the
## Grandfather Clock is a case with a lit pendulum window and no clay roof,
## and the Town Clock a big brass face.
func test_the_paths_change_the_signature_piece() -> void:
	var well: Rect2 = _bounds(_tower(&"wishing_well", 2, -1))
	var step: float = Silhouettes.STEP_HEIGHT
	assert_true(_bounds(_tower(&"wishing_well", 3, 0)).position.y < well.position.y - step - 8.0, "the Golden Well's coin rises above the old roof")
	assert_true(_bounds(_tower(&"wishing_well", 3, 1)).size.x > well.size.x + 8.0, "the Deep Well's beam reaches past the steps")
	assert_true(_uses(_color_tower(&"wishing_well", 2, -1), Palette.ROOF_SLATE), "the well has a slate roof")
	assert_false(_uses(_color_tower(&"wishing_well", 3, 0), Palette.ROOF_SLATE), "the Golden Well's roof is brass")
	assert_true(_uses(_color_tower(&"wishing_well", 3, 0), Palette.BRASS))
	assert_false(_uses(_color_tower(&"wishing_well", 3, 1), Palette.ROOF_SLATE), "the Deep Well has no roof")
	assert_true(_uses(_color_tower(&"cuckoo_clock", 2, -1), Palette.ROOF_CLAY), "the cuckoo clock has a steep clay roof")
	assert_false(_uses(_color_tower(&"cuckoo_clock", 3, 0), Palette.ROOF_CLAY), "the Grandfather Clock has an arched hood")
	assert_true(_uses(_color_tower(&"cuckoo_clock", 3, 0), Palette.GLASS), "and a lit pendulum window")
	assert_true(_uses(_color_tower(&"cuckoo_clock", 3, 1), Palette.BRASS), "the Town Clock's face is brass")
	var hood: Rect2 = _bounds(_tower(&"cuckoo_clock", 3, 0))
	assert_true(hood.position.y < _bounds(_tower(&"cuckoo_clock", 2, -1)).position.y - step + 6.0, "the case clock stands about as tall as the clock house")


## Every frame of the new walkers against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = []
	for type: StringName in NEW_CREATURES:
		pairs.append([type, Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)])
	pairs.append([&"boomtum", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)])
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


## The motion changes the drawing: the Popthorn bobs and its spines shiver,
## the Drumkin's and Boomtum's sticks beat in turn, the Pickpocket tiptoes and
## its hand twitches.
func test_new_creatures_move() -> void:
	for type: StringName in [&"popthorn", &"drumkin", &"pickpocket", &"boomtum"]:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_ne(_points(_enemy(type, 1)), _points(_enemy(type, 3)), "%s frames 1 and 3 differ" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)
	for pair: Array in [[&"drumkin", Palette.CREATURE_DRUM_SKIN], [&"boomtum", Palette.BOSS_BOOM_MALLET]]:
		assert_eq(_raised(pair[0], pair[1], 0), 2, "%s holds both sticks high" % pair[0])
		assert_eq(_raised(pair[0], pair[1], 1), 1, "%s brings one down on the beat" % pair[0])
		assert_eq(_raised(pair[0], pair[1], 3), 1, "then the other")


## The Drumkin is not a rabbit: its two sticks rise from its hands, spread
## wide, so the two highest points stand far apart, wider than its body.
func test_the_drumkin_has_no_long_ears() -> void:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.enemy_into(pen, &"drumkin", Vector2.ZERO, 100.0, 0)
	var tips: Array[Vector2] = []
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.CREATURE_DRUM_SKIN and s.width <= 0.0 and _shape_box(s).size.x < 9.0:
			tips.append(_shape_box(s).get_center())
	assert_eq(tips.size(), 2, "two stick knobs")
	if tips.size() == 2:
		assert_true(absf(tips[0].x - tips[1].x) > 55.0, "the knobs are spread wide: %s" % [tips])
		assert_true(tips[0].y < -30.0 and tips[1].y < -30.0, "and raised high: %s" % [tips])


## Warm is ours, cool is theirs: the towers' new color is warm, the new
## creatures' colors cool (blue to violet). Each fill reaches contrast with
## its outline, for a deuteranope too, and is a checked graphic pair.
func test_region_12_colors() -> void:
	for c: Color in [Palette.BRASS, Palette.WOOD]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	for c: Color in [Palette.CREATURE_POP, Palette.CREATURE_POP_SPINE, Palette.CREATURE_DRUM, Palette.CREATURE_DRUM_SKIN, Palette.CREATURE_PICK,
			Palette.CREATURE_PICK_POUCH, Palette.BOSS_BOOM, Palette.BOSS_BOOM_DRUM, Palette.BOSS_BOOM_MALLET]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["BRASS", "WOOD", "CREATURE_POP", "CREATURE_POP_SPINE", "CREATURE_DRUM", "CREATURE_DRUM_SKIN", "CREATURE_PICK",
			"CREATURE_PICK_POUCH", "BOSS_BOOM", "BOSS_BOOM_DRUM", "BOSS_BOOM_MALLET"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)


## The new marks are pale shapes in an ink casing, as the older ones, and
## only FLOUR and BONE: none is told by color. The held mark is a round face
## with a knob on top; the drummed mark is two arcs behind the creature,
## opening backward.
func test_new_marks_are_pale_shapes_in_ink() -> void:
	for mark: StringName in NEW_MARKS:
		for s: InkPen.Shape in _mark(mark).shapes:
			if s.color.a < 0.5:
				continue
			assert_true(s.color == Palette.INK_LINE or s.color == Palette.FLOUR or s.color == Palette.BONE, "%s draws in ink, flour and bone: #%s" % [mark, s.color.to_html(false)])
	var face: Rect2 = Rect2()
	var knob: Rect2 = Rect2()
	for s: InkPen.Shape in _mark(&"held").shapes:
		if s.width <= 0.0 and s.color == Palette.FLOUR:
			face = _shape_box(s)
		if s.width <= 0.0 and s.color == Palette.BONE:
			knob = _shape_box(s)
	assert_true(absf(face.size.x - face.size.y) < 0.5 and face.size.x > 14.0, "a round face: %s" % face)
	assert_true(knob.end.y <= face.position.y + 1.0 and absf(knob.get_center().x - face.get_center().x) < 0.5, "the knob sits on top: %s" % knob)
	var arcs: int = 0
	for s: InkPen.Shape in _mark(&"drummed").shapes:
		if s.color != Palette.FLOUR:
			continue
		arcs += 1
		var box: Rect2 = _shape_box(s)
		assert_true(box.end.x < 0.0, "the arcs are behind the creature: %s" % box)
		# Opening backward: the middle of each arc is its leftmost point.
		var mid: Vector2 = s.points[s.points.size() / 2]
		assert_near(mid.x, box.position.x, 0.01)
	assert_eq(arcs, 2, "two beat arcs")


## By shape alone, each new mark differs from every creature mark: each is
## drawn into a mask of its own box, so its place does not count.
func test_new_marks_differ_by_shape() -> void:
	var worst: float = 0.0
	for mark: StringName in NEW_MARKS:
		var a: PackedByteArray = _own_mask(_mark(mark, FLAT))
		for other: StringName in Silhouettes.MARKS:
			if other == mark or Silhouettes.TOWER_MARKS.has(other):
				continue
			var v: float = _overlap(a, _own_mask(_mark(other, FLAT)))
			assert_true(v < MAX_OVERLAP, "%s and %s overlap %.2f by shape" % [mark, other, v])
			worst = maxf(worst, v)
	print("  new marks by shape: %.2f at most" % worst)


## On one creature, every creature mark that can show at once (all but dug
## and night, which replace the creature) and the drowsy "z z": each new mark
## has its own place and touches no other mark, and none takes the place kept
## for the hushed mark.
func test_new_marks_keep_their_own_places() -> void:
	var others: Dictionary[String, Array] = {}
	for mark: StringName in Silhouettes.MARKS:
		if mark != &"dug" and mark != &"night" and not Silhouettes.TOWER_MARKS.has(mark):
			others[String(mark)] = _boxes(_mark(mark))
	others["drowsy"] = DROWSY
	for mark: StringName in NEW_MARKS:
		var mine: Array = others[String(mark)]
		for other: String in others:
			if other == String(mark):
				continue
			assert_false(_touch(mine, others[other]), "%s and %s touch on one creature" % [mark, other])
		for slot: String in FREE_SLOTS:
			assert_false(_touch(mine, [FREE_SLOTS[slot]]), "%s keeps clear of the place for %s" % [mark, slot])
	# Drawn over real creatures, every mark at once stays in the creature box.
	for type: StringName in [&"drumkin", &"pickpocket", &"popthorn"]:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, 0)
		for mark: StringName in Silhouettes.MARKS:
			if mark != &"dug" and mark != &"night" and not Silhouettes.TOWER_MARKS.has(mark):
				Silhouettes.mark_into(pen, mark, Vector2.ZERO, 100.0, 0)
		assert_true(Rect2(-60.0, -70.0, 120.0, 130.0).encloses(_bounds(pen)), "a %s wearing every mark: %s" % [type, _bounds(pen)])


## The deep gold green ground, judged: every graphic pair on it (roads,
## spots, outlines, walls, route lines, features) reaches 3:1 and text 4.5:1,
## in normal vision and for a deuteranope.
func test_fairmeadow_ground_reaches_contrast() -> void:
	var n: int = 0
	for pair: PackedStringArray in Palette.ground_pairs():
		if pair[2].begins_with("fairmeadow:"):
			_check(pair[0], pair[1], GRAPHIC_MIN)
			n += 1
	assert_true(n >= 12, "every ground pair is checked: %d" % n)
	_check("TEXT_LIGHT", "FAIR_GROUND", TEXT_MIN)
	_check("INK_LINE", "FAIR_GROUND_LIGHT", GRAPHIC_MIN)


## The sunflowers' petals and leaves and the marigold cushions stand out from
## the meadow by 2:1, the small flowers and straw by 3:1, in normal vision and
## for a deuteranope. The seed disc reads on its petals, the flowers on their
## leaves.
func test_fairmeadow_scenery_colors() -> void:
	for token: String in ["FAIR_SUNFLOWER", "FAIR_LEAF", "FAIR_MARIGOLD_LEAF"]:
		_check(token, "FAIR_GROUND", SCENERY_BIG_MIN)
	for token: String in ["FAIR_MARIGOLD", "FAIR_STRAW"]:
		_check(token, "FAIR_GROUND", SCENERY_SMALL_MIN)
	_check("FAIR_SUNFLOWER_SEED", "FAIR_SUNFLOWER", SCENERY_SMALL_MIN)
	_check("FAIR_MARIGOLD", "FAIR_MARIGOLD_LEAF", 1.5)


## Over many cells Fairmeadow draws its sunflowers, marigolds and straw,
## never the provisional round trees; sunflowers and marigold cushions only
## away from roads.
func test_fairmeadow_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.FAIR_SUNFLOWER, Palette.FAIR_LEAF, Palette.FAIR_MARIGOLD_LEAF, Palette.FAIR_MARIGOLD, Palette.FAIR_STRAW]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"fairmeadow")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.FAIR_GROUND_LIGHT), "no plain bushes on the meadow")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.FAIR_SUNFLOWER, Palette.FAIR_LEAF, Palette.FAIR_MARIGOLD_LEAF]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.FAIR_STRAW.to_html(false)), "straw may lie beside a road")


## The fair stays off the map (EXPANSION2_LOOK.md 11.2): no pennant red, no
## lantern light, no walls, timber, roofs, honey or brass, and no filled
## three point shape, so nothing reads as a tier pennant, a tent, a lantern
## or a tower. Every piece stays in its cell.
func test_nothing_in_fairmeadow_reads_as_the_fair() -> void:
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"fairmeadow")
			for c: Color in FAIR_ONLY:
				assert_false(_uses(pen, c), "no #%s in the meadow" % c.to_html(false))
			for s: InkPen.Shape in pen.shapes:
				if s.color.a < 0.5:
					continue
				assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(_shape_box(s)), "a piece stays in its cell: %s" % _shape_box(s))
				if s.width <= 0.0:
					assert_true(s.points.size() > 3, "no filled triangle, which could read as a pennant")


## Every filled shape of the new looks is a simple polygon the renderer can
## fill: a crossed outline fails to triangulate and draws nothing on a canvas.
func test_every_new_fill_triangulates() -> void:
	var pens: Dictionary[String, InkPen] = {}
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				pens["%s %d/%d" % [type, tier, spec]] = _color_tower(type, tier, spec)
	for type: StringName in NEW_CREATURES + [&"boomtum"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, f)
			pens["%s frame %d" % [type, f]] = pen
	for mark: StringName in NEW_MARKS:
		pens[String(mark)] = _mark(mark)
	for i: int in 200:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"fairmeadow")
		pens["fairmeadow %d" % i] = pen
	for key: String in pens:
		for s: InkPen.Shape in pens[key].shapes:
			if s.width <= 0.0:
				assert_true(Geometry2D.triangulate_polygon(s.points).size() > 0, "%s: a fill of %d points triangulates" % [key, s.points.size()])


# Helpers.

func _region_11_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"woodpecker_post", &"nettle_hut"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"potlid", &"wobbler", &"kettlehump"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	for mark: StringName in [&"stung", &"pecked", &"lent"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			all.update(_hash(pen).to_utf8_buffer())
	var ground: InkPen = InkPen.new(null)
	MapArt.ground_into(ground, FEATURES, 100.0, &"heatherfold")
	all.update(_hash(ground).to_utf8_buffer())
	return all.finish().hex_encode()


## How many stick knobs or mallet heads of `knob` color are raised above the
## head, for a box of 100.
func _raised(type: StringName, knob: Color, frame: int) -> int:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, frame)
	var n: int = 0
	for s: InkPen.Shape in pen.shapes:
		var box: Rect2 = _shape_box(s)
		if s.color == knob and s.width <= 0.0 and box.size.x < 16.0 and box.get_center().y < -25.0:
			n += 1
	return n


func _color_tower(type: StringName, tier: int, spec: int) -> InkPen:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.tower_into(pen, type, tier, spec, Vector2.ZERO, 100.0)
	return pen


func _mark(mark: StringName, flat: Color = Color(0.0, 0.0, 0.0, 0.0)) -> InkPen:
	var pen: InkPen = InkPen.new(null, flat)
	Silhouettes.mark_into(pen, mark, Vector2.ZERO, 100.0, 0)
	return pen


func _points(pen: InkPen) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for s: InkPen.Shape in pen.shapes:
		out.append(s.points)
	return out


## The box of each solid shape, grown by its line width.
func _boxes(pen: InkPen) -> Array:
	var out: Array = []
	for s: InkPen.Shape in pen.shapes:
		if s.color.a >= 0.5:
			out.append(_shape_box(s).grow(s.width * 0.5))
	return out


func _touch(a: Array, b: Array) -> bool:
	for x: Rect2 in a:
		for y: Rect2 in b:
			if x.intersects(y):
				return true
	return false


## A mask of a drawing over its own box, so only its shape counts.
func _own_mask(pen: InkPen) -> PackedByteArray:
	var box: Rect2 = _bounds(pen)
	var side: float = maxf(box.size.x, box.size.y)
	return _mask(pen, Rect2(box.get_center() - Vector2(side, side) * 0.5, Vector2(side, side)))


## The covered cells of a drawing's mask over the tower rect.
func _area(pen: InkPen) -> int:
	var n: int = 0
	for v: int in _mask(pen, TOWER_RECT):
		n += v
	return n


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
