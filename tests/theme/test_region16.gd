# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 16, Dawnreach (step E16.0, docs/art/EXPANSION2_LOOK.md 7, 8, 9,
## 11, 13 and 23): the Rooster Coop and the Treehouse at every look, the
## Treehouse's growth acorns (draw_growth), the Fluffle and Old Midnight, the
## night mark, the region's scenery, its ground and their colors. Region 16
## has no map feature. The boxes, flat colors, tier steps and pennants of
## every listed tower and creature are also checked by test_silhouettes.gd and
## test_tiers.gd, and every mark's box, casing and colors by test_marks.gd;
## this file adds the overlap of every look against every other tower, every
## frame against every other creature, the night mark, the scenery, and a
## hash that keeps regions 9 to 15 as they were. Recorded with InkPen and no
## canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const NO_FLAT: Color = Color(0.0, 0.0, 0.0, 0.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"rooster_coop", &"treehouse"]
const NEW_CAST: Array[StringName] = [&"fluffle", &"old_midnight"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
const TEXT_MIN: float = 4.5
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Regions 9 to 15: their towers at tiers 1 to 6 on both paths, their
## creatures and bosses in 4 frames, each in color and flat, their marks
## (stung, pecked, lent, held, drummed, hushed) in 4 frames, and their seven
## grounds on FEATURES, HILLS and STONES, recorded before step E16.0 changed
## any code.
const REGIONS_9_TO_15: String = "630532e1713ddcdd13bf58bbabc9bfa7a04523fd11d1034e22f83dc1aa263b05"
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
## What Dawnreach's scenery must never draw (EXPANSION2_LOOK.md 11.1): no
## lantern light, walls, timber, roofs, honey, brass, thatch, pennant red or
## Russet Orchards' hay, and none of the new towers' oak or acorn colors.
const DAWN_NEVER: Array[Color] = [Palette.PENNANT, Palette.LANTERN, Palette.LANTERN_CORE, Palette.GLOW, Palette.PLASTER, Palette.TIMBER,
	Palette.WOOD, Palette.ROOF_CLAY, Palette.ROOF_SLATE, Palette.ROOF_MOSS, Palette.HONEY, Palette.BRASS, Palette.PAD, Palette.THATCH,
	Palette.OAK, Palette.OAK_LIGHT, Palette.ACORN, Palette.ACORN_CAP, Palette.ORCHARD_HAY]


func test_region_16_ids_are_registered() -> void:
	var at: int = Silhouettes.TOWERS.find(&"fox_den") + 1
	assert_eq(Silhouettes.TOWERS.slice(at, at + 2), NEW_TOWERS, "after region 15's towers, in campaign order")
	assert_eq(Silhouettes.TOWERS.size(), at + 2, "the last of the 26")
	assert_eq(Silhouettes.SPECS[&"rooster_coop"], [&"loud_rooster", &"dawn_chorus"])
	assert_eq(Silhouettes.SPECS[&"treehouse"], [&"mighty_oak", &"acorn_storm"])
	assert_eq(Silhouettes.CREATURES[Silhouettes.CREATURES.find(&"slippet") + 1], &"fluffle", "after the Slippet")
	assert_eq(Silhouettes.BOSSES[Silhouettes.BOSSES.find(&"grabblepaws") + 1], &"old_midnight", "after Grabblepaws")
	assert_near(Silhouettes.ENEMY_SIZE[&"fluffle"], 0.62, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"old_midnight"], 1.24, 0.0001)
	for id: StringName in NEW_CAST:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_eq(Silhouettes.MARKS.find(&"night"), 15, "at the end, after region 15's hushed")
	assert_eq(Silhouettes.MARKS.size(), 16)
	assert_false(Silhouettes.TOWER_MARKS.has(&"night"), "it goes in place of a creature")
	assert_eq(Palette.PLAIN_GROUNDS.size(), 0, "Dawnreach was the last ground on plain scenery")


## Regions 9 to 15 draw exactly as they did before this step.
func test_regions_9_to_15_are_unchanged() -> void:
	assert_eq(_regions_9_to_15_hash(), REGIONS_9_TO_15, "the towers, creatures, marks and grounds of regions 9 to 15 draw as before")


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


## The Rooster Coop owns the rooster and the Weather Vane the arrow
## (EXPANSION2_LOOK.md 6 and 7.2): every coop look is far from every vane
## look by shape, and the vane draws no comb and no cream bird.
func test_the_rooster_coop_is_not_the_weather_vane() -> void:
	var worst: float = 0.0
	for look: Vector2i in LOOKS:
		var coop: PackedByteArray = _mask(_tower(&"rooster_coop", look.x, look.y), TOWER_RECT)
		for o: Vector2i in LOOKS:
			worst = maxf(worst, _overlap(coop, _mask(_tower(&"weather_vane", o.x, o.y), TOWER_RECT)))
		var vane: InkPen = _color_tower(&"weather_vane", look.x, look.y)
		assert_false(_uses(vane, Palette.HEART), "no comb on the vane at %s" % look)
		assert_false(_uses(vane, Palette.PLASTER), "no cream bird on the vane at %s" % look)
	assert_true(worst < 0.6, "coop and vane by shape: %.2f" % worst)
	print("  rooster_coop / weather_vane: %.2f at most" % worst)


## The coop is a wide box under a clay roof, and the roosters stand on its
## ridge: the plain looks have one comb, the Loud Rooster one bigger rooster
## with a taller comb, the Dawn Chorus three. The coop never changes.
func test_roosters_stand_on_the_coop() -> void:
	var combs: Dictionary[Vector2i, int] = {}
	var heights: Dictionary[Vector2i, float] = {}
	var coops: Array[PackedVector2Array] = []
	for look: Vector2i in LOOKS:
		var pen: InkPen = _color_tower(&"rooster_coop", look.x, look.y)
		var roof: Rect2 = _box_of(pen, Palette.ROOF_CLAY)
		var walls: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.WOOD and s.points.size() == 4 and _shape_box(s).size.x > 50.0:
				walls = _shape_box(s)
				coops.append(_from_first(s.points))
		assert_true(walls.size.x >= 2.0 * walls.size.y, "a wide coop at %s: %s" % [look, walls])
		combs[look] = 0
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.HEART and _shape_box(s).size.x > 6.0:
				combs[look] += 1
				assert_true(_shape_box(s).end.y < roof.position.y, "a comb above the roof at %s" % look)
				heights[look] = maxf(heights.get(look, 0.0), _shape_box(s).size.y)
		var bird: Rect2 = _box_of(pen, Palette.PLASTER)
		assert_true(bird.end.y <= roof.position.y + 1.0, "the rooster stands on the ridge at %s: %s over %s" % [look, bird, roof])
	assert_eq(combs[Vector2i(1, -1)], 1, "one rooster")
	assert_eq(combs[Vector2i(2, -1)], 1, "one rooster at tier 2")
	assert_eq(combs[Vector2i(3, 0)], 1, "one Loud Rooster")
	assert_eq(combs[Vector2i(3, 1)], 3, "three roosters in the Dawn Chorus")
	assert_true(heights[Vector2i(3, 0)] > 1.4 * heights[Vector2i(1, -1)], "a taller comb when it crows")
	var loud: float = _box_of(_color_tower(&"rooster_coop", 3, 0), Palette.PLASTER).size.y
	var plain: float = _box_of(_color_tower(&"rooster_coop", 1, -1), Palette.PLASTER).size.y
	assert_true(loud > 1.15 * plain, "a bigger rooster: %.1f against %.1f" % [loud, plain])
	assert_eq(coops.size(), 4, "the coop's walls in every look")
	for k: int in coops.size():
		assert_eq(coops[k], coops[0], "the coop never changes, only stands higher")


## The Treehouse: a lobed oak crown, a house with a clay roof poking out of
## the crown to the right, and a rope ladder below its platform. The Mighty
## Oak's crown is broader and taller than the tier 2 crown on screen; the
## Acorn Storm hangs at least three baskets of acorns low under the crown.
## The house never changes.
func test_the_treehouse_stands_in_a_young_oak() -> void:
	var houses: Array[PackedVector2Array] = []
	var crowns: Dictionary[Vector2i, Rect2] = {}
	for look: Vector2i in LOOKS:
		var pen: InkPen = _color_tower(&"treehouse", look.x, look.y)
		var crown: Rect2 = _box_of(pen, Palette.OAK)
		crowns[look] = crown
		var roof: Rect2 = _box_of(pen, Palette.ROOF_CLAY)
		assert_true(roof.end.x > crown.end.x + 3.0, "the house pokes out of the crown at %s: %s against %s" % [look, roof, crown])
		assert_true(_uses(pen, Palette.BARK), "an oak trunk at %s" % look)
		var ropes: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.width > 0.0 and s.color == Palette.THATCH and _shape_box(s).size.y > 30.0:
				ropes += 1
			if s.width <= 0.0 and s.color == Palette.ROOF_CLAY:
				houses.append(_from_first(s.points))
		assert_eq(ropes, 2, "a rope ladder at %s" % look)
		var lobed: Array[InkPen.Shape] = _fills(pen, Palette.OAK, 40.0)
		assert_eq(lobed.size(), 1, "one crown at %s" % look)
		if lobed.size() == 1:
			assert_true(lobed[0].points.size() >= 40, "a lobed crown, not a plain ball")
	assert_eq(houses.size(), 4)
	for k: int in houses.size():
		assert_eq(houses[k], houses[0], "the house never changes, only stands higher")
	# On screen, tier 3 stands one step higher than tier 2.
	var tier_2: Rect2 = Rect2(crowns[Vector2i(2, -1)].position + Vector2(0, -8), crowns[Vector2i(2, -1)].size)
	var mighty: Rect2 = Rect2(crowns[Vector2i(3, 0)].position + Vector2(0, -16), crowns[Vector2i(3, 0)].size)
	assert_true(mighty.size.x >= tier_2.size.x + 8.0 and mighty.position.y <= tier_2.position.y - 6.0, "a broader, taller crown: %s against %s" % [mighty, tier_2])
	var baskets: int = 0
	var storm: InkPen = _color_tower(&"treehouse", 3, 1)
	for s: InkPen.Shape in storm.shapes:
		if s.width <= 0.0 and s.color == Palette.THATCH:
			baskets += 1
			assert_true(_shape_box(s).position.y > crowns[Vector2i(3, 1)].get_center().y, "a basket hangs low in the crown: %s" % _shape_box(s))
	assert_true(baskets >= 3, "baskets of acorns: %d" % baskets)
	assert_true(_uses(storm, Palette.ACORN), "with acorns in them")
	assert_false(_uses(_color_tower(&"treehouse", 3, 0), Palette.ACORN), "no acorns drawn on the Mighty Oak itself")


## draw_growth (contract 15.25): one acorn per growth step, at most 3, none
## at 0 or less. Each sits inside the crown of every look, tiers 1 to 6 on
## both paths, clear of the house and the baskets, inside the tower box and
## clear of the damage crack.
func test_growth_acorns_count_and_sit_in_every_crown() -> void:
	for steps: int in [-4, 0, 1, 2, 3, 4, 1000]:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.growth_into(pen, Vector2.ZERO, 100.0, steps)
		var nuts: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.ACORN:
				nuts += 1
		assert_eq(nuts, clampi(steps, 0, 3), "%d steps" % steps)
	var grown: InkPen = InkPen.new(null)
	Silhouettes.growth_into(grown, Vector2.ZERO, 100.0, 3)
	var acorns: Array[Rect2] = []
	for s: InkPen.Shape in grown.shapes:
		if s.width <= 0.0:
			acorns.append(_shape_box(s))
	assert_true(Rect2(-54.0, -86.0, 108.0, 128.0).encloses(_bounds(grown)), "in the tower box: %s" % _bounds(grown))
	for crack: InkPen.Shape in _mark(&"damaged").shapes:
		for i: int in crack.points.size() - 1:
			for s: InkPen.Shape in grown.shapes:
				for p: Vector2 in s.points:
					var near: Vector2 = Geometry2D.get_closest_point_to_segment(p, crack.points[i], crack.points[i + 1])
					assert_true(p.distance_to(near) > crack.width * 0.5 + 1.0, "clear of the damage crack at %s" % p)
	for tier: int in range(1, 7):
		for spec: int in 2:
			var pen: InkPen = _color_tower(&"treehouse", tier, spec)
			var crown: Array[InkPen.Shape] = _fills(pen, Palette.OAK, 40.0)
			assert_eq(crown.size(), 1, "one crown at tier %d spec %d" % [tier, spec])
			if crown.size() != 1:
				continue
			for box: Rect2 in acorns:
				for p: Vector2 in [box.position, box.end, Vector2(box.position.x, box.end.y), Vector2(box.end.x, box.position.y)]:
					assert_true(Geometry2D.is_point_in_polygon(p, crown[0].points), "tier %d spec %d: an acorn in the crown at %s" % [tier, spec, p])
			for s: InkPen.Shape in pen.shapes:
				if s.width <= 0.0 and (s.color == Palette.ROOF_CLAY or s.color == Palette.WOOD or s.color == Palette.THATCH):
					for box: Rect2 in acorns:
						assert_false(_shape_box(s).intersects(box), "tier %d spec %d: an acorn clear of the house and baskets" % [tier, spec])


## Each new tower's own looks differ from each other.
func test_each_new_towers_looks_differ() -> void:
	for type: StringName in NEW_TOWERS:
		var worst: float = 0.0
		for i: int in LOOKS.size():
			for j: int in range(i + 1, LOOKS.size()):
				var a: PackedByteArray = _mask(_tower(type, LOOKS[i].x, LOOKS[i].y), TOWER_RECT)
				var v: float = _overlap(a, _mask(_tower(type, LOOKS[j].x, LOOKS[j].y), TOWER_RECT))
				assert_true(v < 0.97, "%s %s and %s differ: %.2f" % [type, LOOKS[i], LOOKS[j], v])
				worst = maxf(worst, v)
		print("  %s own looks: %.2f at most" % [type, worst])


## Every look of the new towers, tiers 1 to 6 on both paths, in color and
## flat, stays in the tower box (Silhouettes' header), and nothing but the
## pennants goes below the ground line.
func test_new_towers_stay_in_their_box() -> void:
	for type: StringName in NEW_TOWERS:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else NO_FLAT)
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


## Every frame of the new creatures against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = [[&"fluffle", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"old_midnight", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)]]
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


## The motion changes the drawing and loops in 4 frames, and both walkers
## stand on their feet line.
func test_new_creatures_move_and_stand() -> void:
	for type: StringName in NEW_CAST:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_ne(_points(_enemy(type, 1)), _points(_enemy(type, 3)), "%s frames 1 and 3 differ" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)
		for frame: int in 4:
			var pen: InkPen = InkPen.new(null, FLAT)
			Silhouettes.enemy_into(pen, type, Vector2.ZERO, 100.0, frame)
			var bottom: float = _bounds(pen).end.y
			assert_true(bottom >= 34.0 and bottom <= 42.0, "%s frame %d stands on its feet: %.1f" % [type, frame, bottom])


## The Fluffle: a big round pale clock head over a smaller body, its eyes on
## the body and none in the clock. The clock rises and sinks.
func test_the_fluffle_wears_a_dandelion_clock() -> void:
	var tops: Dictionary[float, bool] = {}
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"fluffle", Vector2.ZERO, 100.0, frame)
		var head: Rect2 = _box_of(pen, Palette.CREATURE_FLUFF_HEAD)
		var body: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.CREATURE_FLUFF:
				body = _shape_box(s)
		assert_true(absf(head.size.x - head.size.y) < 4.0 and head.size.x >= 44.0, "a round clock: %s" % head)
		assert_true(head.size.x > 1.4 * body.size.x, "bigger than the body: %s against %s" % [head, body])
		assert_true(head.end.y <= body.position.y + 1.0, "above the body: %s over %s" % [head, body])
		for s: InkPen.Shape in pen.shapes:
			if s.color == Palette.EYE and s.width <= 0.0:
				assert_true(body.grow(1.0).encloses(_shape_box(s)), "the eyes are on the body, never in the clock")
		tops[snappedf(head.position.y, 0.5)] = true
	assert_true(tops.size() >= 3, "the clock floats up and down: %s" % [tops.keys()])


## Old Midnight: a four legged beast with twig antlers over its head at the
## front, a tail tuft over its back in the Fluffle's own pale, and plain
## round cream dots in its coat, never four point sparkles.
func test_old_midnight_has_antlers_a_tuft_and_dots() -> void:
	var tufts: Dictionary[float, bool] = {}
	for frame: int in 4:
		var pen: InkPen = InkPen.new(null)
		Silhouettes.enemy_into(pen, &"old_midnight", Vector2.ZERO, 100.0, frame)
		var antlers: Rect2 = _box_of_lines(pen, Palette.BOSS_MIDNIGHT_TWIG)
		var tuft: Rect2 = _box_of(pen, Palette.CREATURE_FLUFF_HEAD)
		var body: Rect2 = Rect2()
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.BOSS_MIDNIGHT and _shape_box(s).size.x > body.size.x:
				body = _shape_box(s)
		assert_true(antlers.size.y >= 20.0 and antlers.position.y < body.position.y - 10.0, "antlers rise over it: %s" % antlers)
		assert_true(antlers.get_center().x > body.get_center().x + 20.0, "at the front: %s against %s" % [antlers, body])
		assert_true(tuft.end.y < body.position.y + 4.0 and tuft.get_center().x < body.get_center().x, "a tuft over the back: %s" % tuft)
		tufts[snappedf(tuft.get_center().x, 0.5)] = true
		var dots: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.color == Palette.BONE:
				assert_true(s.width <= 0.0 and s.points.size() >= 8, "a plain round dot, never a sparkle")
				dots += 1
		assert_true(dots >= 6, "dots in its coat: %d" % dots)
		var legs: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.points.size() == 7 and _shape_box(s).end.y > 25.0:
				legs += 1
		assert_eq(legs, 4, "four legs")
	assert_true(tufts.size() >= 3, "the tuft sways: %s" % [tufts.keys()])


## The night mark: a big dark cloud in place of Old Midnight, about its
## size, with a pale rim inside its outline and two pale eyes. It rests on
## the feet line, differs by shape from every other creature mark, and
## swells with the frame.
func test_the_night_cloud() -> void:
	var pen: InkPen = _mark_frame(&"night", 0)
	var cloud: Rect2 = _box_of(pen, Palette.NIGHT_CLOUD)
	assert_true(cloud.size.x >= 80.0 and cloud.size.y >= 50.0, "a big cloud: %s" % cloud)
	assert_true(cloud.end.y >= 28.0 and cloud.end.y <= 37.0, "its foot on the feet line: %.1f" % cloud.end.y)
	var rim: int = 0
	var eyes: int = 0
	for s: InkPen.Shape in pen.shapes:
		if s.color == Palette.MOON and s.width > 0.0 and _shape_box(s).size.x > 60.0:
			rim += 1
		if s.color == Palette.EYE and s.width <= 0.0:
			eyes += 1
	assert_eq(rim, 1, "a pale rim inside the outline")
	assert_eq(eyes, 2, "two pale eyes")
	var size: float = Silhouettes.enemy_size(&"old_midnight", 100.0)
	var night: InkPen = InkPen.new(null)
	Silhouettes.mark_into(night, &"night", Vector2.ZERO, size, 0)
	var boss: Rect2 = _bounds(_enemy(&"old_midnight", 0))
	assert_true(_bounds(night).size.x >= 0.7 * boss.size.x, "about as wide as Old Midnight: %s against %s" % [_bounds(night), boss])
	assert_ne(_points(_mark_frame(&"night", 0)), _points(_mark_frame(&"night", 2)), "it swells")
	assert_eq(_points(_mark_frame(&"night", 4)), _points(_mark_frame(&"night", 0)), "and loops")
	# Every creature mark as drawn over the same box.
	var rect: Rect2 = Rect2(-60.0, -70.0, 120.0, 130.0)
	var a: PackedByteArray = _mask(_mark(&"night", FLAT), rect)
	var worst: float = 0.0
	for other: StringName in Silhouettes.MARKS:
		if other == &"night" or Silhouettes.TOWER_MARKS.has(other):
			continue
		var v: float = _overlap(a, _mask(_mark(other, FLAT), rect))
		assert_true(v < MAX_OVERLAP, "night and %s overlap %.2f" % [other, v])
		worst = maxf(worst, v)
	print("  night against the other creature marks: %.2f at most" % worst)


## Warm is ours, cool is theirs: the new creatures' colors and the night
## cloud are cool, the new tower and scenery colors warm. Each fill reaches
## 3:1 with its outline, for a deuteranope too, and is a checked graphic
## pair. The night cloud reaches 3:1 on the road, its rim and eyes on it.
func test_region_16_colors() -> void:
	for c: Color in [Palette.CREATURE_FLUFF, Palette.CREATURE_FLUFF_HEAD, Palette.BOSS_MIDNIGHT, Palette.BOSS_MIDNIGHT_TWIG, Palette.NIGHT_CLOUD]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	for c: Color in [Palette.OAK, Palette.ACORN, Palette.ACORN_CAP, Palette.DAWN_STOOK, Palette.DAWN_POPPY]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["OAK", "ACORN", "ACORN_CAP", "CREATURE_FLUFF", "CREATURE_FLUFF_HEAD", "BOSS_MIDNIGHT", "BOSS_MIDNIGHT_TWIG"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)
	for pair: String in ["NIGHT_CLOUD/ROAD", "MOON/NIGHT_CLOUD", "EYE/NIGHT_CLOUD"]:
		assert_true(listed.has(pair), "%s is a checked graphic pair" % pair)
	_check("NIGHT_CLOUD", "DAWN_ROAD", GRAPHIC_MIN)
	_check("MOON", "NIGHT_CLOUD", GRAPHIC_MIN)
	_check("EYE", "NIGHT_CLOUD", GRAPHIC_MIN)
	_check("ACORN", "OAK", 1.5)
	_check("CREATURE_FLUFF_HEAD", "CREATURE_FLUFF", 1.5)


## The deep blue dawn fields, judged: every graphic pair on them (roads,
## spots, outlines, walls, route lines, features) reaches 3:1 and text 4.5:1,
## in normal vision and for a deuteranope.
func test_dawnreach_ground_reaches_contrast() -> void:
	var n: int = 0
	for pair: PackedStringArray in Palette.ground_pairs():
		if pair[2].begins_with("dawnreach:"):
			_check(pair[0], pair[1], GRAPHIC_MIN)
			n += 1
	assert_true(n >= 12, "every ground pair is checked: %d" % n)
	_check("TEXT_LIGHT", "DAWN_GROUND", TEXT_MIN)
	_check("INK_LINE", "DAWN_GROUND_LIGHT", GRAPHIC_MIN)


## The stooks and poppy leaves stand out from the fields by 2:1, the poppies,
## grass, gold tips and the stooks' shading by 3:1, in normal vision and for
## a deuteranope. The poppy cups stand above the leaves, on the ground.
func test_dawnreach_scenery_colors() -> void:
	for token: String in ["DAWN_STOOK", "DAWN_POPPY_LEAF"]:
		_check(token, "DAWN_GROUND", SCENERY_BIG_MIN)
	for token: String in ["DAWN_POPPY", "DAWN_GRASS", "DAWN_GRASS_TIP", "DAWN_STOOK_SHADE"]:
		_check(token, "DAWN_GROUND", SCENERY_SMALL_MIN)
	_check("DAWN_STOOK_BAND", "DAWN_STOOK", 1.5)


## Over many cells Dawnreach draws its stooks, poppies and gold tipped grass,
## never the provisional plain bushes; stooks and poppy patches only away
## from roads, where only grass lies.
func test_dawnreach_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.DAWN_STOOK, Palette.DAWN_POPPY_LEAF, Palette.DAWN_POPPY, Palette.DAWN_GRASS, Palette.DAWN_GRASS_TIP]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"dawnreach")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.DAWN_GROUND_LIGHT), "no plain bushes in the fields")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.DAWN_STOOK, Palette.DAWN_POPPY_LEAF]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.DAWN_GRASS_TIP.to_html(false)), "gold tipped grass may stand beside a road")


## Apart by shape from every earlier region and from the Treehouse
## (EXPANSION2_LOOK.md 11.2): stooks come in pairs, each an upright sheaf
## much taller than wide, tied at the waist (narrower there than at its foot
## and its head); poppy patches are at least twice as wide as tall. No round
## crown, no tree at all.
func test_stooks_stand_in_pairs_and_no_tree_grows() -> void:
	var pairs: int = 0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"dawnreach")
		var stooks: Array[InkPen.Shape] = []
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color == Palette.DAWN_STOOK:
				stooks.append(s)
			if s.width <= 0.0 and s.color == Palette.DAWN_POPPY_LEAF:
				var leaves: Rect2 = _shape_box(s)
				assert_true(leaves.size.x >= 2.0 * leaves.size.y, "a low poppy patch: %s" % leaves)
		assert_true(stooks.size() == 0 or stooks.size() == 2, "stooks in pairs: %d" % stooks.size())
		if stooks.size() == 2:
			pairs += 1
		for s: InkPen.Shape in stooks:
			var box: Rect2 = _shape_box(s)
			assert_true(box.size.y >= 1.7 * box.size.x, "an upright sheaf: %s" % box)
			var foot: float = _width_at(s, box.end.y - 1.0)
			var waist: float = _width_at(s, box.end.y - 0.42 * box.size.y)
			var head: float = _width_at(s, box.position.y + 0.2 * box.size.y)
			assert_true(waist < 0.7 * foot and waist < 0.75 * head, "tied at the waist: %.1f, %.1f, %.1f" % [foot, waist, head])
		for s: InkPen.Shape in pen.shapes:
			if s.width <= 0.0 and s.color.a >= 0.5 and s.color != Palette.DAWN_STOOK:
				var box: Rect2 = _shape_box(s)
				assert_false(box.size.x > 14.0 and box.size.y > 14.0, "no round crown or bush: #%s %s" % [s.color.to_html(false), box])
	assert_true(pairs > 60, "stooks stand in the fields: %d pairs" % pairs)


## Nothing in the fields reads as a tower, a spot or a creature: none of the
## colors in DAWN_NEVER, no blue or lilac (cool is the creatures'), no filled
## triangle (the pennants), and every pale fill is a small dot. Every piece
## stays in its cell.
func test_nothing_in_dawnreach_reads_as_something_else() -> void:
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"dawnreach")
			for c: Color in DAWN_NEVER:
				assert_false(_uses(pen, c), "no #%s in the fields" % c.to_html(false))
			for s: InkPen.Shape in pen.shapes:
				if s.color.a < 0.5:
					continue
				var box: Rect2 = _shape_box(s)
				assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(box), "a piece stays in its cell: %s" % box)
				if s.color != Palette.INK_LINE:
					assert_false(s.color.b > s.color.r + 0.02 and s.color.b > s.color.g, "no blue: #%s" % s.color.to_html(false))
				if s.width <= 0.0:
					assert_true(s.points.size() > 3, "no filled triangle")
					if Palette.luminance(s.color) > 0.5:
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
	for f: int in 4:
		pens["night %d" % f] = _mark_frame(&"night", f)
	var growth: InkPen = InkPen.new(null)
	Silhouettes.growth_into(growth, Vector2.ZERO, 100.0, 3)
	pens["growth"] = growth
	for i: int in 200:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"dawnreach")
		pens["dawnreach %d" % i] = pen
	for key: String in pens:
		for s: InkPen.Shape in pens[key].shapes:
			if s.width <= 0.0:
				assert_true(Geometry2D.triangulate_polygon(s.points).size() > 0, "%s: a fill of %d points triangulates" % [key, s.points.size()])


# Helpers.


## A mark for a box of 100 at (0, 0), in `frame`.
func _mark_frame(mark: StringName, frame: int) -> InkPen:
	var pen: InkPen = InkPen.new(null)
	Silhouettes.mark_into(pen, mark, Vector2.ZERO, 100.0, frame)
	return pen


## The box of every line of color `c`, grown by half its width.
func _box_of_lines(pen: InkPen, c: Color) -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	for s: InkPen.Shape in pen.shapes:
		if s.color == c and s.width > 0.0:
			var grown: Rect2 = _shape_box(s).grow(s.width * 0.5)
			box = grown if first else box.merge(grown)
			first = false
	return box


## The points of a shape less its first point, so a shape that only moved
## compares equal.
func _from_first(points: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		out.append(p - points[0])
	return out


## The width of a filled shape along the row `y`.
func _width_at(s: InkPen.Shape, y: float) -> float:
	var lo: float = INF
	var hi: float = -INF
	var n: int = s.points.size()
	for i: int in n:
		var a: Vector2 = s.points[i]
		var b: Vector2 = s.points[(i + 1) % n]
		if (a.y - y) * (b.y - y) <= 0.0 and a.y != b.y:
			var x: float = lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
			lo = minf(lo, x)
			hi = maxf(hi, x)
	return maxf(hi - lo, 0.0)


func _regions_9_to_15_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"firefly_jar", &"tinkers_shed", &"lighthouse", &"gingerbread_house", &"woodpecker_post", &"nettle_hut",
			&"wishing_well", &"cuckoo_clock", &"gatehouse", &"dovecote", &"weather_vane", &"kite_post", &"library", &"fox_den"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"gnawler", &"rumblefoot", &"lobber", &"leafcloak", &"cragback", &"potlid", &"wobbler", &"kettlehump",
			&"popthorn", &"drumkin", &"pickpocket", &"boomtum", &"stiltwalker", &"highstep", &"dropper", &"dartling", &"squallwing",
			&"goldnose", &"slippet", &"grabblepaws"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	for mark: StringName in [&"stung", &"pecked", &"lent", &"held", &"drummed", &"hushed"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			all.update(_hash(pen).to_utf8_buffer())
	for ground: StringName in [&"copper_gorge", &"saltwind_heights", &"heatherfold", &"fairmeadow", &"tenfords", &"breezy_downs", &"blossomvale"]:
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
