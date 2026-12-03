# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 15, Blossomvale (step E15.0, docs/art/EXPANSION2_LOOK.md 7, 8, 9,
## 11 and 13): the Library and the Fox Den at every look, the Goldnose, the
## Slippet and Grabblepaws, the hushed mark, the region's scenery, its ground
## and their colors. Region 15 has no map feature of its own: its maps pair
## two earlier kinds, which MapArt already draws on every ground. The boxes,
## flat colors, tier steps and pennants of every listed tower and creature
## are also checked by test_silhouettes.gd and test_tiers.gd, and every
## mark's box and casing by test_marks.gd; this file adds the overlap of every
## look against every other tower and against region 16's,
## every frame against every other creature, the new mark in its place beside
## the older ones, the scenery, and a hash that keeps regions 9 to 14 as they
## were. Recorded with InkPen and no canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"library", &"fox_den"]
const NEW_CREATURES: Array[StringName] = [&"goldnose", &"slippet"]
const NEW_CAST: Array[StringName] = [&"goldnose", &"slippet", &"grabblepaws"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
const TEXT_MIN: float = 4.5
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Regions 9 to 14: their towers at tiers 1 to 6 on both paths, their
## creatures and bosses in 4 frames, each in color and flat, their marks
## (stung, pecked, lent, held, drummed) in 4 frames, and their six grounds on
## FEATURES, HILLS and STONES, recorded before step E15.0 changed any code.
const REGIONS_9_TO_14: String = "8ee1a97da0d60b714e6c07aa2bb2acac042f3790f6918c0aeef413fa07c319a2"
## The place kept for the hushed mark since E11.0 (test_region11.gd and
## test_region12.gd), for a box of 100 at (0, 0).
const HUSHED_SLOT: Rect2 = Rect2(28.0, -48.0, 30.0, 26.0)
## The drowsy "z z" over a slowed creature (Silhouettes.draw_drowsy): its two
## z's in every frame, with their casing.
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
## What Blossomvale's scenery must never draw (EXPANSION2_LOOK.md 11.1): no
## lantern light, walls, timber, roofs, honey, brass or pennant red, and none
## of the new towers' book or fox colors.
const VALE_NEVER: Array[Color] = [Palette.PENNANT, Palette.LANTERN, Palette.LANTERN_CORE, Palette.GLOW, Palette.PLASTER, Palette.TIMBER,
	Palette.WOOD, Palette.ROOF_CLAY, Palette.ROOF_SLATE, Palette.ROOF_MOSS, Palette.HONEY, Palette.BRASS, Palette.PAD, Palette.BOOK, Palette.FOX]


func test_region_15_ids_are_registered() -> void:
	var at: int = Silhouettes.TOWERS.find(&"kite_post") + 1
	assert_eq(Silhouettes.TOWERS.slice(at, at + 2), NEW_TOWERS, "after region 14's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"library"], [&"archive", &"rooftop_library"])
	assert_eq(Silhouettes.SPECS[&"fox_den"], [&"silver_fox", &"leaping_fox"])
	var after: int = Silhouettes.CREATURES.find(&"dartling") + 1
	assert_eq(Silhouettes.CREATURES.slice(after, after + 2), NEW_CREATURES, "after the Dartling")
	assert_eq(Silhouettes.BOSSES[Silhouettes.BOSSES.find(&"squallwing") + 1], &"grabblepaws", "after Squallwing")
	assert_near(Silhouettes.ENEMY_SIZE[&"goldnose"], 0.64, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"slippet"], 0.6, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"grabblepaws"], 1.2, 0.0001)
	for id: StringName in NEW_CAST:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_eq(Silhouettes.MARKS.find(&"hushed"), 14, "at the end, after region 12's marks")
	assert_false(Silhouettes.TOWER_MARKS.has(&"hushed"), "it goes over a creature")
	assert_false(Palette.PLAIN_GROUNDS.has(&"blossomvale"), "Blossomvale has its own scenery")


## Regions 9 to 14 draw exactly as they did before this step.
func test_regions_9_to_14_are_unchanged() -> void:
	assert_eq(_regions_9_to_14_hash(), REGIONS_9_TO_14, "the towers, creatures, marks and grounds of regions 9 to 14 draw as before")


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
	print("  library / gatehouse (the Archive against the Barbican): %.2f" % _overlap(masks["library 3/0"], masks["gatehouse 3/1"]))


## Region 16's Rooster Coop and Treehouse, at every look, stay clearly apart
## from each new look (EXPANSION2_LOOK.md 22). Until E16.0 this check used
## stand-ins drawn from the rows of 7.2; it now uses the real looks.
func test_new_towers_stay_apart_from_region_16() -> void:
	var real: Dictionary[String, PackedByteArray] = {}
	for type: StringName in [&"rooster_coop", &"treehouse"]:
		for look: Vector2i in LOOKS:
			real["%s %d/%d" % [type, look.x, look.y]] = _mask(_tower(type, look.x, look.y), TOWER_RECT)
	for type: StringName in NEW_TOWERS:
		var worst: float = 0.0
		for look: Vector2i in LOOKS:
			var a: PackedByteArray = _mask(_tower(type, look.x, look.y), TOWER_RECT)
			for key: String in real:
				var v: float = _overlap(a, real[key])
				assert_true(v < 0.75, "%s %s and %s overlap %.2f" % [type, look, key, v])
				worst = maxf(worst, v)
		print("  %s against region 16's towers: %.2f at most" % [type, worst])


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


## The Library's roof is an open book: a book red cover under two cream
## pages whose top edge dips at the spine and rises to the outer corners. Two
## tall arched lit windows. The Archive stands two uneven stacks of at least
## four books on its shelf, so they never read as a pair of battlements; the
## Rooftop Library raises a pavilion over the spine.
func test_the_library_wears_an_open_book() -> void:
	var plain: InkPen = _color_tower(&"library", 1, -1)
	assert_true(_uses(plain, Palette.BOOK), "a book cover")
	var pages: Array[InkPen.Shape] = _fills(plain, Palette.PLASTER, 20.0)
	assert_eq(pages.size(), 2, "two pages")
	for page: InkPen.Shape in pages:
		var box: Rect2 = _shape_box(page)
		var spine_x: float = box.end.x if box.get_center().x < 0.0 else box.position.x
		var outer_x: float = box.position.x if box.get_center().x < 0.0 else box.end.x
		assert_true(_top_at(page, outer_x) < _top_at(page, spine_x) - 12.0, "a page rises to its outer corner: %.1f against %.1f" % [_top_at(page, outer_x), _top_at(page, spine_x)])
	var windows: int = 0
	for s: InkPen.Shape in plain.shapes:
		if s.width <= 0.0 and s.color == Palette.LANTERN and _shape_box(s).size.y >= 2.0 * _shape_box(s).size.x:
			windows += 1
	assert_eq(windows, 2, "two tall lit windows")
	# The Archive's stacks: each side of the book, at least four books each,
	# of different heights.
	var archive: InkPen = _color_tower(&"library", 3, 0)
	var tops: Dictionary[float, float] = {-1.0: 0.0, 1.0: 0.0}
	var books: Dictionary[float, int] = {-1.0: 0, 1.0: 0}
	for s: InkPen.Shape in archive.shapes:
		var box: Rect2 = _shape_box(s)
		if s.width <= 0.0 and s.points.size() == 4 and absf(box.get_center().x) > 28.0 and box.end.y < 30.0 - 16.0 - 46.0:
			var side: float = signf(box.get_center().x)
			books[side] += 1
			tops[side] = minf(tops[side], box.position.y)
	assert_true(books[-1.0] >= 4 and books[1.0] >= 4, "two stacks of books: %s" % books)
	assert_true(absf(tops[-1.0] - tops[1.0]) >= 5.0, "of different heights: %s" % tops)
	var colors: Dictionary[Color, bool] = {}
	for s: InkPen.Shape in archive.shapes:
		if s.width <= 0.0 and s.points.size() == 4 and absf(_shape_box(s).get_center().x) > 28.0:
			colors[s.color] = true
	assert_true(colors.size() >= 4, "of many colors: %d" % colors.size())
	# The Rooftop Library's pavilion rises over the spine.
	assert_true(_width(&"library", 3, 1, -72.0) <= 40.0 and _width(&"library", 3, 1, -72.0) > 0.0, "a narrow pavilion over the book")
	assert_eq(_width(&"library", 2, -1, -72.0), 0.0, "where the plain library has none")


## The Fox Den is a low, wide mound with a fox on top, and the mound never
## changes. The Silver Fox is silver with its tail high; the Leaping Fox
## leaps off a rock, its body tilted up and to the right.
func test_the_fox_sits_on_a_low_wide_mound() -> void:
	for look: Vector2i in LOOKS:
		var pen: InkPen = _color_tower(&"fox_den", look.x, look.y)
		var mound: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.ROOF_MOSS:
				mound = _shape_box(s)
		assert_true(mound.size.x >= 1.5 * 2.0 * mound.size.y, "a low wide mound at %s: %s" % [look, mound])
		var fox: Color = Palette.FOX_SILVER if look == Vector2i(3, 0) else Palette.FOX
		var other: Color = Palette.FOX if look == Vector2i(3, 0) else Palette.FOX_SILVER
		assert_true(_uses(pen, fox), "a fox at %s" % look)
		assert_false(_uses(pen, other), "of one color at %s" % look)
		assert_true(_box_of(pen, fox).get_center().y < mound.position.y, "it sits on top of the mound at %s" % look)
	var mounds: Array[PackedVector2Array] = []
	for spec: int in 2:
		for s: InkPen.Shape in _color_tower(&"fox_den", 3, spec).shapes:
			if s.width <= 0.0 and (s.color == Palette.ROOF_MOSS or s.color == Palette.ROOF_CLAY):
				mounds.append(s.points)
	assert_eq(mounds.size(), 4, "a mound and a door on each path")
	if mounds.size() == 4:
		assert_eq(mounds[0], mounds[2], "the mound stays")
		assert_eq(mounds[1], mounds[3], "the door stays")
	# The Silver Fox's tail is raised: its cream tip, behind the fox, is
	# higher than the middle of the fox. The plain fox's tail tip lies low.
	var silver: Rect2 = _box_of(_color_tower(&"fox_den", 3, 0), Palette.FOX_SILVER)
	var plain: Rect2 = _box_of(_color_tower(&"fox_den", 2, -1), Palette.FOX)
	for s: InkPen.Shape in _color_tower(&"fox_den", 2, -1).shapes:
		if s.width <= 0.0 and s.color == Palette.PLASTER and _shape_box(s).get_center().x < -10.0:
			assert_true(_shape_box(s).get_center().y > plain.get_center().y, "the plain fox's tail lies low")
	var tip: Rect2 = Rect2()
	for s: InkPen.Shape in _color_tower(&"fox_den", 3, 0).shapes:
		if s.width <= 0.0 and s.color == Palette.PLASTER and _shape_box(s).get_center().x < -10.0:
			tip = _shape_box(s)
	assert_true(tip.get_center().y < silver.get_center().y, "its tail tip is raised high: %s" % tip)
	# The Leaping Fox: its body leans up to the right.
	var leap: InkPen = _color_tower(&"fox_den", 3, 1)
	var body: InkPen.Shape = null
	for s: InkPen.Shape in leap.shapes:
		if s.width <= 0.0 and s.color == Palette.FOX and s.points.size() == 12 and (body == null or _shape_box(s).size.x > _shape_box(body).size.x):
			body = s
	assert_not_null(body, "a leaping body")
	if body != null:
		var far: Vector2 = body.points[0]
		var center: Vector2 = Vector2.ZERO
		for p: Vector2 in body.points:
			center += p / float(body.points.size())
		var angle: float = rad_to_deg((far - center).angle())
		assert_true(angle < -20.0 and angle > -50.0, "the body leans up to the right: %.0f degrees" % angle)
	assert_true(_uses(leap, Palette.STONE), "a rock to leap from")


## Every frame of the new creatures against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = []
	for type: StringName in NEW_CREATURES:
		pairs.append([type, Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)])
	pairs.append([&"grabblepaws", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)])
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


## The motion changes the drawing: the Goldnose sniffs, the Slippet wiggles,
## Grabblepaws reaches.
func test_new_creatures_move() -> void:
	for type: StringName in NEW_CAST:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_ne(_points(_enemy(type, 1)), _points(_enemy(type, 3)), "%s frames 1 and 3 differ" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)


## The Goldnose's snout ends in a BONE tip, never gold: the tip is its
## frontmost point and above its body, and it lifts and dips as it sniffs.
## Walkers stand on their feet line.
func test_the_goldnose_sniffs_with_a_pale_tip() -> void:
	var ys: Dictionary[float, bool] = {}
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"goldnose", Vector2.ZERO, 100.0, frame)
		var tip: Rect2 = _box_of(pen, Palette.BONE)
		assert_true(tip.size.x > 0.0, "a pale tip")
		assert_true(tip.end.x >= _bounds(pen).end.x - 3.0, "at the front: %s" % tip)
		assert_true(tip.get_center().y < -5.0, "raised above the body: %s" % tip)
		ys[snappedf(tip.get_center().y, 0.5)] = true
		assert_false(_uses(pen, Palette.COIN) or _uses(pen, Palette.HONEY) or _uses(pen, Palette.BRASS), "no gold")
	assert_true(ys.size() >= 3, "the snout lifts and dips: %s" % [ys.keys()])
	for type: StringName in NEW_CAST:
		for frame: int in 4:
			var pen: InkPen = InkPen.new(null, FLAT)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, frame)
			var bottom: float = _bounds(pen).end.y
			assert_true(bottom >= 34.0 and bottom <= 42.0, "%s frame %d stands on its feet: %.1f" % [type, frame, bottom])


## Slippery shows in the creature's own look (EXPANSION2 7.4): glossy
## highlight streaks along the Slippet's back and over Grabblepaws' body in
## every frame. The Slippet is long and low; Grabblepaws' open hands reach
## forward and up, soft round fingers with no claws, unlike Burrowbelly's.
func test_slippery_creatures_are_glossy() -> void:
	for type: StringName in [&"slippet", &"grabblepaws"]:
		for frame: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, frame)
			var streaks: int = 0
			for s: InkPen.Shape in pen.shapes:
				if s.color == Palette.CREATURE_GLOSS and s.width > 0.0:
					streaks += 1
			assert_true(streaks >= 3, "%s frame %d shows its gloss: %d streaks" % [type, frame, streaks])
	for frame: int in 4:
		var box: Rect2 = _bounds(_enemy(&"slippet", frame))
		assert_true(box.size.x >= 2.2 * box.size.y, "the Slippet is long and low: %s" % box)
	var hands: Dictionary[float, bool] = {}
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"grabblepaws", Vector2.ZERO, 100.0, frame)
		assert_false(_uses(pen, Palette.BONE), "no claws")
		var front: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.BOSS_GRAB and _shape_box(s).size.x < 13.0:
				var c: Vector2 = _shape_box(s).get_center()
				if c.x > front.position.x:
					front = _shape_box(s)
		assert_true(front.get_center().x > 30.0 and front.get_center().y < -10.0, "frame %d: a hand reaches forward and up: %s" % [frame, front])
		hands[snappedf(front.get_center().x, 1.0)] = true
	assert_true(hands.size() >= 3, "the arms reach and pull back: %s" % [hands.keys()])


## The hushed mark: a pale speech bubble with a tail, crossed by an ink slash
## that runs past its edges, in the place kept for it at the right shoulder.
## It touches no other creature mark and not the drowsy "z z", differs from
## every creature mark by shape alone, and a creature wearing every mark at
## once stays in the mark box.
func test_the_hushed_mark() -> void:
	var pen: InkPen = _mark(&"hushed")
	assert_true(HUSHED_SLOT.encloses(_bounds(pen)), "in its place: %s" % _bounds(pen))
	var bubble: Rect2 = _box_of(pen, Palette.FLOUR)
	assert_true(bubble.size.x > 14.0 and bubble.size.y > 10.0, "a bubble: %s" % bubble)
	var slash: InkPen.Shape = null
	for s: InkPen.Shape in pen.shapes:
		if s.width > 0.0 and s.color == Palette.INK_LINE and s.points.size() == 2:
			slash = s
	assert_not_null(slash, "an ink slash")
	if slash != null:
		var box: Rect2 = _shape_box(slash).grow(slash.width * 0.5)
		assert_true(box.position.x < bubble.position.x and box.end.x > bubble.end.x, "the slash runs past the bubble's sides")
		assert_true(_shape_box(slash).size.y > 10.0, "and crosses it: %s" % _shape_box(slash))
	assert_false(_uses(pen, Palette.HEART) or _uses(pen, Palette.PENNANT), "the slash is ink, not red")
	var others: Dictionary[String, Array] = {}
	for mark: StringName in Silhouettes.MARKS:
		if mark != &"dug" and mark != &"night" and mark != &"hushed" and not Silhouettes.TOWER_MARKS.has(mark):
			others[String(mark)] = _boxes(_mark(mark))
	others["drowsy"] = DROWSY
	for other: String in others:
		assert_false(_touch(_boxes(pen), others[other]), "hushed and %s touch on one creature" % other)
	var worst: float = 0.0
	var a: PackedByteArray = _own_mask(_mark(&"hushed", FLAT))
	for other: StringName in Silhouettes.MARKS:
		if other == &"hushed" or Silhouettes.TOWER_MARKS.has(other):
			continue
		var v: float = _overlap(a, _own_mask(_mark(other, FLAT)))
		assert_true(v < MAX_OVERLAP, "hushed and %s overlap %.2f by shape" % [other, v])
		worst = maxf(worst, v)
	print("  hushed by shape: %.2f at most" % worst)
	for type: StringName in NEW_CAST:
		var all: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(all, type, Vector2.ZERO, 100.0, 0)
		for mark: StringName in Silhouettes.MARKS:
			if mark != &"dug" and mark != &"night" and not Silhouettes.TOWER_MARKS.has(mark):
				Silhouettes.mark_into(all, mark, Vector2.ZERO, 100.0, 0)
		assert_true(Rect2(-60.0, -70.0, 120.0, 130.0).encloses(_bounds(all)), "a %s wearing every mark: %s" % [type, _bounds(all)])


## Warm is ours, cool is theirs: the new creatures' colors are cool and the
## new tower colors warm. Each fill reaches contrast with its outline, for a
## deuteranope too, and is a checked graphic pair. The gloss streaks are a
## detail on the body, at 2:1.
func test_region_15_colors() -> void:
	for c: Color in [Palette.CREATURE_SNOUT, Palette.CREATURE_SLIP, Palette.BOSS_GRAB]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	for c: Color in [Palette.BOOK, Palette.FOX]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["BOOK", "FOX", "FOX_SILVER", "ROOF_MOSS", "CREATURE_SNOUT", "CREATURE_SLIP", "BOSS_GRAB"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)
	for token: String in ["STONE", "PLASTER", "LANTERN", "BONE", "WOOD", "ROOF_CLAY", "HONEY", "NETTLE"]:
		_check("INK_LINE", token, GRAPHIC_MIN)
	_check("CREATURE_GLOSS", "CREATURE_SLIP", 2.0)
	_check("CREATURE_GLOSS", "BOSS_GRAB", 2.0)
	_check("PLASTER", "FOX", 1.5)


## The dusky mauve vale, judged: every graphic pair on it (roads, spots,
## outlines, walls, route lines, features) reaches 3:1 and text 4.5:1, in
## normal vision and for a deuteranope.
func test_blossomvale_ground_reaches_contrast() -> void:
	var n: int = 0
	for pair: PackedStringArray in Palette.ground_pairs():
		if pair[2].begins_with("blossomvale:"):
			_check(pair[0], pair[1], GRAPHIC_MIN)
			n += 1
	assert_true(n >= 12, "every ground pair is checked: %d" % n)
	_check("TEXT_LIGHT", "BLOSSOM_GROUND", TEXT_MIN)
	_check("INK_LINE", "BLOSSOM_GROUND_LIGHT", GRAPHIC_MIN)


## The blossom crowns, trunks and primrose leaves stand out from the vale by
## 2:1, the light blossom, petals, primroses and grass by 3:1, in normal
## vision and for a deuteranope. The light blossom reads on the crown.
func test_blossomvale_scenery_colors() -> void:
	for token: String in ["BLOSSOM_TREE", "BLOSSOM_TRUNK", "BLOSSOM_LEAF"]:
		_check(token, "BLOSSOM_GROUND", SCENERY_BIG_MIN)
	for token: String in ["BLOSSOM_TREE_LIGHT", "BLOSSOM_PRIMROSE", "BLOSSOM_GRASS"]:
		_check(token, "BLOSSOM_GROUND", SCENERY_SMALL_MIN)
	_check("BLOSSOM_TREE_LIGHT", "BLOSSOM_TREE_SHADE", 1.5)
	_check("BLOSSOM_PRIMROSE", "BLOSSOM_LEAF", 1.5)


## Over many cells Blossomvale draws its blossom trees, primroses, petals and
## grass, never the provisional plain trees; trees and primroses only away
## from roads, where only grass and fallen petals lie.
func test_blossomvale_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.BLOSSOM_TREE, Palette.BLOSSOM_TRUNK, Palette.BLOSSOM_LEAF, Palette.BLOSSOM_PRIMROSE, Palette.BLOSSOM_TREE_LIGHT, Palette.BLOSSOM_GRASS]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"blossomvale")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.BLOSSOM_GROUND_LIGHT), "no plain bushes in the vale")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.BLOSSOM_TRUNK, Palette.BLOSSOM_LEAF, Palette.BLOSSOM_PRIMROSE]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), true, &"blossomvale")
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.BLOSSOM_TREE:
				assert_true(_shape_box(s).size.x <= 6.0, "beside a road only petals, never a crown: %s" % _shape_box(s))
	assert_true(seen.has("%s true" % Palette.BLOSSOM_GRASS.to_html(false)), "grass may stand beside a road")
	assert_true(seen.has("%s true" % Palette.BLOSSOM_TREE_LIGHT.to_html(false)), "and petals")


## Apart by shape from Heatherfold's birches, Tenfords' pollards and Breezy
## Downs' hawthorns (EXPANSION2_LOOK.md 11.2 and 11.3): a blossom tree is a
## round crown, about as wide as tall, centered over a short upright trunk,
## and the crown is bigger than the trunk is tall.
func test_blossom_trees_have_round_crowns() -> void:
	var trees: int = 0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"blossomvale")
		var trunks: Array[InkPen.Shape] = []
		var crowns: Array[Rect2] = []
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.BLOSSOM_TRUNK and s.points.size() == 4:
				trunks.append(s)
			if s.width <= 0.0 and s.color == Palette.BLOSSOM_TREE and _shape_box(s).size.x > 12.0:
				crowns.append(_shape_box(s))
		assert_eq(trunks.size(), crowns.size(), "a crown for each trunk")
		for k: int in mini(trunks.size(), crowns.size()):
			trees += 1
			var trunk: InkPen.Shape = trunks[k]
			var crown: Rect2 = crowns[k]
			var foot: Vector2 = (trunk.points[0] + trunk.points[1]) * 0.5
			var top: Vector2 = (trunk.points[2] + trunk.points[3]) * 0.5
			var lean: float = absf(rad_to_deg(atan2(top.x - foot.x, foot.y - top.y)))
			assert_true(lean < 5.0, "an upright trunk: %.0f degrees" % lean)
			var aspect: float = crown.size.x / crown.size.y
			assert_true(aspect >= 0.85 and aspect <= 1.25, "a round crown: %s" % crown)
			assert_true(absf(crown.get_center().x - foot.x) < 3.0, "centered over its trunk: %.1f against %.1f" % [crown.get_center().x, foot.x])
			assert_true(crown.size.y > foot.y - top.y, "bigger than the trunk is tall")
	assert_true(trees > 40, "blossom trees grow in the vale: %d" % trees)


## Nothing in the vale reads as a tower, a spot or a creature: no lantern
## light, walls, timber, roofs, honey, brass, book or fox colors; no blue or
## lilac (cool is the creatures'); every pale fill is a small dot, so no
## petal drift reads as a spot. Every piece stays in its cell.
func test_nothing_in_blossomvale_reads_as_something_else() -> void:
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"blossomvale")
			for c: Color in VALE_NEVER:
				assert_false(_uses(pen, c), "no #%s in the vale" % c.to_html(false))
			for s: InkPen.Shape in pen.shapes:
				if s.color.a < 0.5:
					continue
				var box: Rect2 = _shape_box(s)
				assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(box), "a piece stays in its cell: %s" % box)
				if s.color != Palette.INK_LINE:
					assert_false(s.color.b > s.color.r + 0.02 and s.color.b > s.color.g, "no blue: #%s" % s.color.to_html(false))
				if s.width <= 0.0 and Palette.luminance(s.color) > 0.5:
					assert_true(box.size.x <= 6.0 and box.size.y <= 6.0, "a pale fill is a small dot: #%s %s" % [s.color.to_html(false), box])


## Every filled shape of the new looks is a simple polygon the renderer can
## fill: a crossed outline fails to triangulate and draws nothing on a canvas.
func test_every_new_fill_triangulates() -> void:
	var pens: Dictionary[String, InkPen] = {}
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				pens["%s %d/%d" % [type, tier, spec]] = _color_tower(type, tier, spec)
	for type: StringName in NEW_CAST:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, f)
			pens["%s frame %d" % [type, f]] = pen
	pens["hushed"] = _mark(&"hushed")
	for i: int in 200:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"blossomvale")
		pens["blossomvale %d" % i] = pen
	for key: String in pens:
		for s: InkPen.Shape in pens[key].shapes:
			if s.width <= 0.0:
				assert_true(Geometry2D.triangulate_polygon(s.points).size() > 0, "%s: a fill of %d points triangulates" % [key, s.points.size()])


# Helpers.

func _regions_9_to_14_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"firefly_jar", &"tinkers_shed", &"lighthouse", &"gingerbread_house", &"woodpecker_post", &"nettle_hut",
			&"wishing_well", &"cuckoo_clock", &"gatehouse", &"dovecote", &"weather_vane", &"kite_post"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"gnawler", &"rumblefoot", &"lobber", &"leafcloak", &"cragback", &"potlid", &"wobbler", &"kettlehump",
			&"popthorn", &"drumkin", &"pickpocket", &"boomtum", &"stiltwalker", &"highstep", &"dropper", &"dartling", &"squallwing"]:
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
	for ground: StringName in [&"copper_gorge", &"saltwind_heights", &"heatherfold", &"fairmeadow", &"tenfords", &"breezy_downs"]:
		for grid: PackedStringArray in [FEATURES, HILLS, STONES]:
			var pen: InkPen = InkPen.new(null)
			MapArt.ground_into(pen, grid, 100.0, ground)
			all.update(_hash(pen).to_utf8_buffer())
	return all.finish().hex_encode()


## The box of every solid fill of color `c`.
func _box_of(pen: InkPen, c: Color) -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	for s: InkPen.Shape in pen.shapes:
		if s.color == c and s.width <= 0.0:
			box = _shape_box(s) if first else box.merge(_shape_box(s))
			first = false
	return box


## The fills of color `c` wider than `min_width`.
func _fills(pen: InkPen, c: Color, min_width: float) -> Array[InkPen.Shape]:
	var out: Array[InkPen.Shape] = []
	for s: InkPen.Shape in pen.shapes:
		if s.width <= 0.0 and s.color == c and _shape_box(s).size.x > min_width:
			out.append(s)
	return out


## The highest point of a fill near `x`.
func _top_at(s: InkPen.Shape, x: float) -> float:
	var top: float = INF
	for p: Vector2 in s.points:
		if absf(p.x - x) <= 1.0:
			top = minf(top, p.y)
	return top


## The width of a tower's flat silhouette along the row `y`, for a cell of
## 100 at (0, 0).
func _width(type: StringName, tier: int, spec: int, y: float) -> float:
	var mask: PackedByteArray = _mask(_tower(type, tier, spec), Rect2(-55.0, y - 0.5, 110.0, 1.0))
	var row: int = 0
	for x: int in MASK:
		row += mask[(MASK / 2) * MASK + x]
	return float(row) * 110.0 / float(MASK)


func _mark(mark: StringName, flat: Color = Color(0.0, 0.0, 0.0, 0.0)) -> InkPen:
	var pen: InkPen = InkPen.new(null, flat)
	Silhouettes.mark_into(pen, mark, Vector2.ZERO, 100.0, 0)
	return pen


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
