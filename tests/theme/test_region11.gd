# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 11, Heatherfold (step E11.0, docs/art/EXPANSION2_LOOK.md 7, 8, 9,
## 11 and 13): the Woodpecker Post and the Nettle Hut at every look, the
## Potlid, the Wobbler and Kettlehump, the stung, pecked and lent marks, the
## region's scenery and their colors. The boxes, flat colors, tier steps and
## pennants of every listed tower and creature are also checked by
## test_silhouettes.gd and test_tiers.gd, and every mark's box and casing by
## test_marks.gd; this file adds the overlap of every look against every
## other tower, every frame against every other creature, the new marks in
## their places beside the older ones, the scenery, and a hash that keeps
## region 10 and the damage marks as they were. Recorded with InkPen and no
## canvas.

const MASK: int = 40
const MAX_OVERLAP: float = 0.8
const FLAT: Color = Color(1.0, 0.0, 1.0, 1.0)
const TOWER_RECT: Rect2 = Rect2(-55.0, -90.0, 110.0, 135.0)
const NEW_TOWERS: Array[StringName] = [&"woodpecker_post", &"nettle_hut"]
const NEW_CREATURES: Array[StringName] = [&"potlid", &"wobbler"]
const NEW_MARKS: Array[StringName] = [&"stung", &"pecked", &"lent"]
## Every look up to tier 3: tiers 4 to 6 are these plus pennants.
const LOOKS: Array[Vector2i] = [Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(3, 1)]
const GRAPHIC_MIN: float = 3.0
## Scenery is never a game signal: big outlined pieces need 2:1 on the
## ground, small light accents 3:1 (EXPANSION2_LOOK.md 11.1).
const SCENERY_BIG_MIN: float = 2.0
const SCENERY_SMALL_MIN: float = 3.0
## Region 10's towers at tiers 1 to 6 on both paths, its creatures and boss
## in 4 frames, each in color and flat, and Saltwind Heights' ground on
## FEATURES and HILLS, recorded before step E11.0 changed any code (see
## _region_10_hash).
const REGION_10: String = "c296dc6923551bb6c4fee54ba2ebcf5c29fb60cad63ed63314c3f9f5b8b83d9e"
## The damaged and knocked_out marks in 4 frames, recorded before step E11.0.
## test_tiers.gd keeps the 7 marks before them.
const DAMAGE_MARKS: String = "fb369c1fcd5be5d6f020db4cb3e216e32b77e8df1698bb80bb6c4f9a48da9703"
## The places kept free in a creature's box for the later marks of
## EXPANSION2_LOOK.md 9, for a box of 100 at (0, 0).
const FREE_SLOTS: Dictionary[String, Rect2] = {
	"held, at the crown's left": Rect2(-44.0, -70.0, 26.0, 22.0),
	"hushed, at the right shoulder": Rect2(28.0, -48.0, 30.0, 26.0),
	"drummed, behind and low": Rect2(-60.0, 6.0, 30.0, 30.0),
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


func test_region_11_ids_are_registered() -> void:
	assert_eq(Silhouettes.TOWERS.slice(14, 16), NEW_TOWERS, "after region 10's towers, in campaign order")
	assert_eq(Silhouettes.SPECS[&"woodpecker_post"], [&"ironbeak", &"twin_beaks"])
	assert_eq(Silhouettes.SPECS[&"nettle_hut"], [&"great_nettle", &"nettle_patch"])
	assert_eq(Silhouettes.CREATURES.slice(22, 24), NEW_CREATURES, "after the Leafcloak")
	assert_eq(Silhouettes.BOSSES[10], &"kettlehump", "after Cragback")
	assert_near(Silhouettes.ENEMY_SIZE[&"potlid"], 0.62, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"wobbler"], 0.7, 0.0001)
	assert_near(Silhouettes.ENEMY_SIZE[&"kettlehump"], 1.2, 0.0001)
	for id: StringName in [&"potlid", &"wobbler", &"kettlehump"]:
		assert_false(Silhouettes.is_flyer(id), "%s walks" % id)
	assert_eq(Silhouettes.MARKS.slice(9, 12), NEW_MARKS, "at the end, after the damage marks")
	assert_false(Silhouettes.TOWER_MARKS.has(&"stung") or Silhouettes.TOWER_MARKS.has(&"pecked") or Silhouettes.TOWER_MARKS.has(&"lent"), "they go over creatures")
	assert_false(Palette.PLAIN_GROUNDS.has(&"heatherfold"), "Heatherfold has its own scenery")


## Region 10 and the damage marks draw exactly as they did before this step.
func test_region_10_and_the_damage_marks_are_unchanged() -> void:
	assert_eq(_region_10_hash(), REGION_10, "region 10's towers, creatures and ground draw as before")
	var marks: HashingContext = _start()
	for mark: StringName in [&"damaged", &"knocked_out"]:
		for f: int in 4:
			var pen: InkPen = InkPen.new(null)
			Silhouettes.mark_into(pen, mark, Vector2(37.0, 51.0), 100.0, f)
			marks.update(_hash(pen).to_utf8_buffer())
	assert_eq(marks.finish().hex_encode(), DAMAGE_MARKS, "the damage marks draw as before")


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
## Ironbeak's bird stands on top of the log, so the tower is taller; Twin
## Beaks and the Nettle Patch reach wider; the Great Nettle's stalk rises
## above the crown.
func test_the_paths_change_the_signature_piece() -> void:
	var post: Rect2 = _bounds(_tower(&"woodpecker_post", 2, -1))
	var nettle: Rect2 = _bounds(_tower(&"nettle_hut", 2, -1))
	var step: float = Silhouettes.STEP_HEIGHT
	assert_true(_bounds(_tower(&"woodpecker_post", 3, 0)).position.y < post.position.y - step - 10.0, "Ironbeak stands on top")
	assert_true(_bounds(_tower(&"nettle_hut", 3, 0)).position.y < nettle.position.y - step - 15.0, "the Great Nettle's stalk rises")
	assert_true(_area(_tower(&"nettle_hut", 3, 1)) > _area(_tower(&"nettle_hut", 2, -1)) + 40, "the Nettle Patch adds its clumps")
	assert_true(_area(_tower(&"woodpecker_post", 3, 1)) > _area(_tower(&"woodpecker_post", 2, -1)), "Twin Beaks adds a bird")


## Every frame of the new walkers against every other creature and boss at
## its own size, as on the map, and inside their boxes.
func test_every_new_frame_differs_from_the_cast() -> void:
	var pairs: Array = [[&"potlid", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"wobbler", Silhouettes.CREATURES, Rect2(-50.0, -50.0, 100.0, 100.0)],
		[&"kettlehump", Silhouettes.BOSSES, Rect2(-75.0, -75.0, 150.0, 150.0)]]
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


## The motion changes the drawing: the Potlid marches with its lid up, the
## Wobbler squashes and stretches, Kettlehump plods and its lid rattles.
func test_new_creatures_move() -> void:
	for type: StringName in [&"potlid", &"wobbler", &"kettlehump"]:
		assert_ne(_points(_enemy(type, 0)), _points(_enemy(type, 1)), "%s moves between frames 0 and 1" % type)
		assert_eq(_points(_enemy(type, 4)), _points(_enemy(type, 0)), "%s loops in 4 frames" % type)
	var rest: Rect2 = _bounds(_enemy(&"wobbler", 0))
	assert_true(_bounds(_enemy(&"wobbler", 1)).size.y < rest.size.y - 3.0, "the Wobbler squashes")
	assert_true(_bounds(_enemy(&"wobbler", 3)).size.y > rest.size.y + 2.0, "and stretches")
	assert_true(_bounds(_enemy(&"wobbler", 1)).size.x > rest.size.x + 2.0, "and spreads as it squashes")
	assert_true(absf(_bounds(_enemy(&"wobbler", 1)).end.y - rest.end.y) < 0.5, "from its base, which stays on the ground")


## Warm is ours, cool is theirs: the towers' new color is warm, the new
## creatures' colors cool (blue to teal). Each fill reaches contrast with its
## outline, for a deuteranope too, and is a checked graphic pair.
func test_region_11_colors() -> void:
	for c: Color in [Palette.NETTLE, Palette.NETTLE_DARK, Palette.BARK]:
		assert_true(c.r > c.b, "#%s is warm" % c.to_html(false))
	for c: Color in [Palette.CREATURE_POT, Palette.CREATURE_POT_TIN, Palette.CREATURE_WOBBLE, Palette.BOSS_KETTLE, Palette.BOSS_KETTLE_TIN]:
		assert_true(c.b > c.r and c.h >= 0.4 and c.h <= 0.75, "#%s is cool" % c.to_html(false))
	var listed: Dictionary[String, bool] = {}
	for pair: PackedStringArray in Palette.graphic_pairs():
		listed[pair[0] + "/" + pair[1]] = true
	for token: String in ["BARK", "NETTLE", "CREATURE_POT", "CREATURE_POT_TIN", "CREATURE_WOBBLE", "BOSS_KETTLE", "BOSS_KETTLE_TIN"]:
		assert_true(listed.has("INK_LINE/" + token), "INK_LINE/%s is a checked graphic pair" % token)
		_check("INK_LINE", token, GRAPHIC_MIN)
	for token: String in ["FLOUR", "BONE"]:
		assert_true(listed.has(token + "/INK_LINE") or listed.has("INK_LINE/" + token), "%s in its ink casing is a checked pair" % token)
		_check(token, "INK_LINE", GRAPHIC_MIN)


## The new marks are pale shapes in an ink casing, as the older ones, and
## only FLOUR and BONE: none is told by color.
func test_new_marks_are_pale_shapes_in_ink() -> void:
	for mark: StringName in NEW_MARKS:
		for s: InkPen.Shape in _mark(mark).shapes:
			if s.color.a < 0.5:
				continue
			assert_true(s.color == Palette.INK_LINE or s.color == Palette.FLOUR or s.color == Palette.BONE, "%s draws in ink, flour and bone: #%s" % [mark, s.color.to_html(false)])
	var heads: int = 0
	for s: InkPen.Shape in _mark(&"stung").shapes:
		if s.width <= 0.0 and s.color == Palette.FLOUR:
			heads += 1
	assert_eq(heads, 3, "three pins with round heads")
	# The pecked shield's top edge has a V notch: a point below its two top corners.
	var shield: PackedVector2Array = _mark(&"pecked").shapes[0].points
	var box: Rect2 = _shape_box(_mark(&"pecked").shapes[0])
	var notch: bool = false
	for p: Vector2 in shield:
		if p.y > box.position.y + 4.0 and p.y < box.get_center().y and p.x > box.position.x + 2.0 and p.x < box.end.x - 2.0:
			notch = true
	assert_true(notch, "the shield has a notch knocked out of its top")
	# The lent lid is seen from the side: a low dome on a rim, a knob on top,
	# wider than tall, so it is never a round disc that could read as an eye.
	var lid: Rect2 = _bounds(_mark(&"lent"))
	assert_true(lid.size.x > lid.size.y * 1.3, "the lid is wide and low: %s" % lid)
	var knob: Rect2 = _shape_box(_mark(&"lent").shapes[_mark(&"lent").shapes.size() - 2])
	assert_true(knob.get_center().y < lid.get_center().y - 4.0, "the knob sits on top")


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
## has its own place and touches no other mark, and none takes a place kept for
## the later marks.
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
	# Drawn over a real creature, every mark at once stays in the creature box.
	var pen: InkPen = InkPen.new(null)
	Silhouettes.enemy_into(pen, &"potlid", Vector2.ZERO, 100.0, 0)
	for mark: StringName in Silhouettes.MARKS:
		if mark != &"dug" and mark != &"night" and not Silhouettes.TOWER_MARKS.has(mark):
			Silhouettes.mark_into(pen, mark, Vector2.ZERO, 100.0, 0)
	assert_true(Rect2(-60.0, -70.0, 120.0, 130.0).encloses(_bounds(pen)), "a creature wearing every mark: %s" % _bounds(pen))


## The birches, heather mounds and peat stand out from the moor by 2:1, the
## small flowers, leaves and grass by 3:1, in normal vision and for a
## deuteranope. The flower dots also read on their mound.
func test_heatherfold_scenery_colors() -> void:
	for token: String in ["HEATHER_BIRCH", "HEATHER_MOUND", "HEATHER_PEAT"]:
		_check(token, "HEATHER_GROUND", SCENERY_BIG_MIN)
	for token: String in ["HEATHER_BIRCH_LEAF", "HEATHER_BIRCH_LEAF_DARK", "HEATHER_FLOWER", "HEATHER_GRASS"]:
		_check(token, "HEATHER_GROUND", SCENERY_SMALL_MIN)
	_check("HEATHER_BIRCH_DASH", "HEATHER_BIRCH", SCENERY_SMALL_MIN)
	_check("HEATHER_FLOWER", "HEATHER_MOUND", 1.5)


## Over many cells Heatherfold draws its birches, mounds, peat, grass and
## heather, never the provisional round trees; birches, mounds and peat only
## away from roads.
func test_heatherfold_draws_its_own_scenery() -> void:
	var seen: Dictionary[String, bool] = {}
	var pieces: Array[Color] = [Palette.HEATHER_BIRCH, Palette.HEATHER_BIRCH_LEAF, Palette.HEATHER_MOUND, Palette.HEATHER_PEAT, Palette.HEATHER_GRASS, Palette.HEATHER_FLOWER]
	for i: int in 400:
		for near_road: bool in [false, true]:
			var pen: InkPen = InkPen.new()
			SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), near_road, &"heatherfold")
			for c: Color in pieces:
				if _uses(pen, c):
					seen["%s %s" % [c.to_html(false), near_road]] = true
			assert_false(_uses(pen, Palette.TIMBER), "no bark trunks on the moor")
			assert_false(_uses(pen, Palette.HEATHER_GROUND_LIGHT), "no plain bushes on the moor")
	for c: Color in pieces:
		assert_true(seen.has("%s false" % c.to_html(false)), "#%s shows away from roads" % c.to_html(false))
	for c: Color in [Palette.HEATHER_BIRCH, Palette.HEATHER_MOUND, Palette.HEATHER_PEAT]:
		assert_false(seen.has("%s true" % c.to_html(false)), "#%s never stands beside a road" % c.to_html(false))
	assert_true(seen.has("%s true" % Palette.HEATHER_GRASS.to_html(false)), "grass may stand beside a road")


## Apart from Blossomvale by shape (EXPANSION2_LOOK.md 11.3, for a
## deuteranope the two grounds look alike): nothing on the moor is a round
## crown. Every outlined piece more than 12 units either way is tall and thin
## (a birch trunk, at least 4 times as tall as wide) or low and wide (a mound,
## at least twice as wide as tall), and the birches' leaves are small separate
## tufts. Every piece stays in its cell.
func test_heatherfold_has_no_round_crowns() -> void:
	var trunks: int = 0
	var mounds: int = 0
	for i: int in 400:
		var pen: InkPen = InkPen.new()
		SceneryArt.draw(pen, Vector2(50, 50), 100.0, _mix(i), false, &"heatherfold")
		var leaves: int = 0
		for s: InkPen.Shape in pen.shapes:
			if s.color.a < 0.5:
				continue
			var box: Rect2 = _shape_box(s)
			assert_true(Rect2(0, 0, 100, 100).grow(1.0).encloses(box), "a piece stays in its cell: %s" % box)
			if s.width > 0.0:
				continue
			if s.color == Palette.HEATHER_BIRCH_LEAF or s.color == Palette.HEATHER_BIRCH_LEAF_DARK:
				leaves += 1
				assert_true(box.size.x <= 10.0 and box.size.y <= 10.0, "a birch's leaf tuft is small: %s" % box)
				continue
			var tall: bool = box.size.y >= 4.0 * box.size.x
			var low: bool = box.size.x >= 2.0 * box.size.y
			if box.size.x > 12.0 or box.size.y > 12.0:
				assert_true(tall or low, "#%s is not a round crown: %s" % [s.color.to_html(false), box])
			if tall and s.color == Palette.HEATHER_BIRCH:
				trunks += 1
			if low and s.color == Palette.HEATHER_MOUND:
				mounds += 1
		if _uses(pen, Palette.HEATHER_BIRCH):
			assert_true(leaves >= 8, "a crown of several tufts, not one: %d" % leaves)
	assert_true(trunks > 0 and mounds > 0, "birches and mounds are drawn: %d %d" % [trunks, mounds])


# Helpers.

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


func _region_10_hash() -> String:
	var all: HashingContext = _start()
	for type: StringName in [&"lighthouse", &"gingerbread_house"]:
		for tier: int in range(1, 7):
			for spec: int in 2:
				for flat: bool in [false, true]:
					var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
					Silhouettes.tower_into(pen, type, tier, spec, Vector2(37.0, 51.0), 100.0)
					all.update(_hash(pen).to_utf8_buffer())
	for type: StringName in [&"lobber", &"leafcloak", &"cragback"]:
		for f: int in 4:
			for flat: bool in [false, true]:
				var pen: InkPen = InkPen.new(null, FLAT if flat else Color(0.0, 0.0, 0.0, 0.0))
				Silhouettes.enemy_into(pen, type, Vector2(37.0, 51.0), Silhouettes.enemy_size(type, 100.0), f)
				all.update(_hash(pen).to_utf8_buffer())
	for grid: PackedStringArray in [FEATURES, HILLS]:
		var ground: InkPen = InkPen.new(null)
		MapArt.ground_into(ground, grid, 100.0, &"saltwind_heights")
		all.update(_hash(ground).to_utf8_buffer())
	return all.finish().hex_encode()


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
