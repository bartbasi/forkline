# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## What regions 14 to 16 need on the map (docs/ARCHITECTURE.md 15.18, 15.25; EXPANSION2_LOOK 21 to 23): flight lines bent
## at a Weather Vane with the Whirling Vane's dotted ring, the Kite Post's ribbon, the Fox Den's pounce, the Treehouse's
## acorn, the stone a Dropper or Squallwing lets fall and the Goldnose's nip and Grabblepaws' grab, the hush mark and
## ring, Old Midnight drawn as the night cloud while it is cloaked, the Treehouse's growth acorns, a creature sent home
## hopping off, and the puff of seeds. The sim does not hold `hush_ticks`, `growth`, `growth_step` or `hover_ms` yet, so
## those tests swap in subclasses (state_fixtures.gd), and the new creatures are copies of the test creatures
## (late_fixtures.gd). Drawing itself runs in tests/render/frames_checks.gd.

const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const St: GDScript = preload("res://tests/render/state_fixtures.gd")
const Lf: GDScript = preload("res://tests/render/late_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")

var _views: Array[MapView] = []
var _nodes: Array[Node] = []


## A MapRoutes that records its quads instead of drawing them.
class Recorder:
	extends MapRoutes
	var quads: Array[Dictionary] = []

	func _quad(_canvas: Node2D, e: MapAtlas.Entry, at: Vector2, angle: float, stretch: float) -> void:
		quads.append({"piece": e.frame, "at": at, "angle": angle, "stretch": stretch})

	func _end_marks(_canvas: Node2D) -> void:
		pass


func after_each() -> void:
	for v: MapView in _views:
		if is_instance_valid(v):
			if v.get_parent() != null:
				v.get_parent().remove_child(v)
			v.free()
	_views.clear()
	for n: Node in _nodes:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.free()
	_nodes.clear()


func _view(b: Battle) -> MapView:
	var v: MapView = MapView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(v)
	v.setup(b)
	_views.append(v)
	return v


func _shots(v: MapView) -> MapShots:
	return v.get("_shots") as MapShots


func _flashes(v: MapView, kind: int, hue: int = -1) -> Array[MapShots.Flash]:
	var out: Array[MapShots.Flash] = []
	for f: MapShots.Flash in _shots(v).flashes:
		if f.kind == kind and (hue < 0 or f.hue == hue):
			out.append(f)
	return out


func _bit(mark: StringName) -> int:
	return 1 << Silhouettes.MARKS.find(mark)


func _count(n: Node) -> int:
	var total: int = 1
	for c: Node in n.get_children():
		total += _count(c)
	return total


func _creature(v: MapView, id: int) -> MapView.CreatureView:
	return (v.get("_creatures") as Dictionary)[id] as MapView.CreatureView


## [battle, view, creature]: one `enemy` on the map, drawn.
func _with(enemy: String) -> Array:
	var b: Battle = Lf.small(enemy)
	b.start_next_wave()
	for i: int in 20:
		b.step()
	assert_eq(b.enemies.size(), 1, "one creature to draw")
	var v: MapView = _view(b)
	v.sync(1.0)
	return [b, v, b.enemies[0]]


func _atlas_of(v: MapView) -> MapAtlas:
	return v.get("_atlas") as MapAtlas


# The tables.

func test_the_new_looks_belong_to_their_towers_and_creatures() -> void:
	assert_eq(MapShots.look_for(&"kite_post", -1), MapShots.Look.KITE)
	assert_eq(MapShots.look_for(&"kite_post", 0), MapShots.Look.KITE)
	assert_eq(MapShots.look_for(&"fox_den", 0), MapShots.Look.POUNCE_SILVER, "the Silver Fox")
	assert_eq(MapShots.look_for(&"fox_den", 1), MapShots.Look.POUNCE, "the Leaping Fox")
	assert_eq(MapShots.look_for(&"fox_den", -1), MapShots.Look.POUNCE, "the sitting fox")
	assert_eq(MapShots.look_for(&"treehouse", -1), MapShots.Look.ACORN)
	assert_true(MapShots.is_line(MapShots.Look.KITE), "the ribbon follows the sim's line")
	assert_true(MapShots.look_is_placed(MapShots.Look.KITE), "its hit marks come as it passes")
	for look: int in [MapShots.Look.POUNCE, MapShots.Look.POUNCE_SILVER, MapShots.Look.ACORN]:
		assert_false(MapShots.look_is_placed(look), "look %d marks its hit when it lands" % look)
		assert_false(MapShots.is_line(look))
	assert_eq(MapShots.throw_look(&"dropper"), MapShots.Look.DROP)
	assert_eq(MapShots.throw_look(&"squallwing"), MapShots.Look.SACK)
	assert_eq(MapShots.throw_look(&"goldnose"), MapShots.Look.NIP)
	assert_eq(MapShots.throw_look(&"grabblepaws"), MapShots.Look.GRAB)
	assert_eq(MapShots.throw_look(&"lobber"), MapShots.Look.LOB, "the older throwers are as they were")
	assert_eq(MapShots.throw_look(&"test_biter"), -1)
	assert_eq(MapView.STATE_MARKS.size(), MapView.STATE_FIELDS.size())
	assert_true(&"hushed" in MapView.STATE_MARKS and &"hush_ticks" in MapView.STATE_FIELDS)
	assert_eq(MapView.STATE_MARKS.find(&"hushed"), MapView.STATE_FIELDS.find(&"hush_ticks"), "the mark and its field line up")


func test_every_new_tower_look_leaves_from_inside_its_cell_block() -> void:
	for tower: StringName in [&"kite_post", &"fox_den", &"treehouse"]:
		for tier: int in range(1, 7):
			for spec: int in ([-1] if tier < 3 else [0, 1]):
				var at: Vector2 = MapShots.muzzle(tower, Vector2i(3, 5), tier, spec, 0)
				assert_true(absf(at.x - 3.5 * MapShots.CELL) <= 0.5 * MapShots.CELL, "%s tier %d spec %d x" % [tower, tier, spec])
				assert_true(at.y > 4.0 * MapShots.CELL and at.y < 6.0 * MapShots.CELL, "%s tier %d spec %d y" % [tower, tier, spec])


func test_a_throw_leaves_from_the_part_of_the_creature_that_throws() -> void:
	var size: float = 100.0
	var drop: Vector2 = MapShots.throw_from(MapShots.Look.DROP, size, 1.0)
	assert_true(drop.y > 0.0 and drop.x == 0.0, "the Dropper lets go of the net below it")
	assert_true(MapShots.throw_from(MapShots.Look.SACK, size, 1.0).y > drop.y, "the sack hangs lower")
	var nip_right: Vector2 = MapShots.throw_from(MapShots.Look.NIP, size, 1.0)
	var nip_left: Vector2 = MapShots.throw_from(MapShots.Look.NIP, size, -1.0)
	assert_true(nip_right.x > 0.4 * size and nip_left.x < -0.4 * size, "the snout tip is far ahead of it, whichever way it faces")
	assert_eq(nip_right.y, nip_left.y)
	var grab: Vector2 = MapShots.throw_from(MapShots.Look.GRAB, size, -1.0)
	assert_true(grab.x < 0.0 and grab.y < 0.0, "the near hand is out to the side and a little up")
	assert_eq(MapShots.throw_from(MapShots.Look.LOB, size, 1.0), Vector2(20.0, -12.0), "the Lobber's raised hand is where it was")


func test_the_new_pieces_are_on_the_sheet_inside_their_tiles() -> void:
	var tile: Vector2 = ShotPieces.TILES[ShotPieces.Piece.ACORN]
	var anchor: Vector2 = ShotPieces.ANCHORS[ShotPieces.Piece.ACORN]
	assert_true(tile.x > 0.0 and tile.y > 0.0)
	assert_true(anchor.x > 0.0 and anchor.y > 0.0 and anchor.x < tile.x and anchor.y < tile.y, "the acorn's anchor is inside")
	assert_eq(ShotPieces.TILES.size(), ShotPieces.Piece.size())
	assert_eq(ShotPieces.ANCHORS.size(), ShotPieces.Piece.size())
	var shots: MapShots = MapShots.new()
	assert_eq(shots.launched.size(), MapShots.Look.size())
	assert_eq(shots.marked.size(), MapShots.Fx.size())
	assert_eq(MapShots.SPEED.size(), MapShots.Look.size())
	assert_eq(MapShots.SHORTEST.size(), MapShots.Look.size())
	assert_eq(MapShots.LONGEST.size(), MapShots.Look.size())
	assert_eq(MapShots.ARC.size(), MapShots.Look.size())
	assert_eq(MapShots.LIFE.size(), MapShots.Fx.size())
	assert_eq(MapShots.HUES.size(), MapShots.Hue.size())
	assert_eq(MapView.KICK_TIME.size(), MapShots.Look.size())
	shots.free()
	var v: MapView = _view(Lf.small("goldnose"))
	var atlas: MapAtlas = _atlas_of(v)
	assert_not_null(atlas.entry_for(ShotPieces.key(ShotPieces.Piece.ACORN)), "the acorn is on the sheet")
	assert_not_null(atlas.entry_for(MapAtlas.mark_key(&"hushed", 0)), "the hushed mark is on the sheet")
	for frame: int in 4:
		assert_not_null(atlas.entry_for(MapAtlas.mark_key(&"night", frame)), "night frame %d" % frame)
	for steps: int in range(1, 4):
		assert_not_null(atlas.entry_for(MapAtlas.growth_key(steps)), "growth acorns %d" % steps)
	assert_null(atlas.entry_for(MapAtlas.growth_key(0)))
	assert_null(atlas.entry_for(MapAtlas.growth_key(4)), "at most three")


# The hush mark and ring.

func test_a_creature_wears_hushed_while_it_is_hushed() -> void:
	var m: Array = _with("goldnose")
	var b: Battle = m[0]
	var v: MapView = m[1]
	var e: EnemyState = St.creature_with_hush(b, m[2].id)
	assert_not_null(e)
	# The view made its marks list when the creature first showed, so a swapped copy shows from a fresh view.
	_views.erase(v)
	v.get_parent().remove_child(v)
	v.free()
	v = _view(b)
	v.sync(1.0)
	var item: MapStatus.Item = _creature(v, e.id).item
	assert_eq(item.marks, 0, "nothing on it")
	e.set("hush_ticks", 12)
	v.sync(1.0)
	assert_eq(item.marks, _bit(&"hushed"), "hushed while hush_ticks is above 0")
	e.fright_ticks = 10
	v.sync(1.0)
	assert_eq(item.marks, _bit(&"hushed") | _bit(&"fright"), "it shows with the older marks")
	e.set("hush_ticks", 0)
	e.fright_ticks = 0
	v.sync(1.0)
	assert_eq(item.marks, 0, "and ends with the hush")


func test_a_hushed_event_rings_the_creature_even_when_it_is_gone() -> void:
	var m: Array = _with("goldnose")
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	v.play_events([{"kind": &"hushed", "id": e.id, "enemy": &"goldnose", "pos": e.pos}])
	var rings: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.PULSE, MapShots.Hue.HUSH)
	assert_eq(rings.size(), 1, "a pale ring")
	assert_eq(rings[0].at, _creature(v, e.id).center, "round the creature")
	v.play_events([{"kind": &"hushed", "id": 999, "enemy": &"old_midnight", "pos": Vector2i(60000, 60000)}])
	var all: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.PULSE, MapShots.Hue.HUSH)
	assert_eq(all.size(), 2, "a creature the view does not know is rung where the event says")
	assert_true(all[1].size > all[0].size, "a boss's ring is wider")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy(), "the rings end")
	assert_eq(MapShots.HUES[MapShots.Hue.HUSH], Palette.FLOUR, "pale, never red")


# Old Midnight.

func test_old_midnight_is_drawn_as_the_night_cloud_while_it_is_cloaked() -> void:
	var m: Array = _with("old_midnight")
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	var atlas: MapAtlas = _atlas_of(v)
	var cv: MapView.CreatureView = _creature(v, e.id)
	assert_eq(cv.look, MapView.LOOK_HIGH, "uncloaked it is itself")
	assert_eq(cv.sprite.region_rect, (atlas.enemy_rects[&"old_midnight"] as Array)[cv.frame])
	e.dig_ticks = 100
	v.sync(1.0)
	assert_eq(cv.look, MapView.LOOK_DUG, "cloaked is a dig")
	var night: MapAtlas.Entry = atlas.entry_for(MapAtlas.mark_key(&"night", cv.frame))
	assert_eq(cv.sprite.region_rect, night.rect, "drawn as the night cloud")
	assert_near(cv.sprite.scale.x * atlas.texel_scale, cv.grow * cv.size_px / MapView.CELL, 0.001, "at its enemy size, not a mark's")
	assert_near(cv.sprite.position.y, cv.center.y + cv.feet, 0.01, "its foot on the feet line, as a mound's")
	assert_eq(cv.item.marks & _bit(&"night"), 0, "no night mark is put round it")
	e.dig_ticks = 0
	v.sync(1.0)
	assert_eq(cv.look, MapView.LOOK_HIGH)
	assert_eq(cv.sprite.region_rect, (atlas.enemy_rects[&"old_midnight"] as Array)[cv.frame], "back to the boss")


func test_a_digger_is_still_its_mound() -> void:
	var m: Array = _with("goldnose")
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	e.dig_ticks = 100
	v.sync(1.0)
	var cv: MapView.CreatureView = _creature(v, e.id)
	assert_eq(cv.sprite.region_rect, _atlas_of(v).entry_for(MapAtlas.mark_key(&"dug", cv.frame)).rect, "any other digger is its mound")


func test_old_midnight_pulls_the_night_over_itself_with_no_dirt() -> void:
	var m: Array = _with("old_midnight")
	var v: MapView = m[1]
	var sparkles: MapSparkles = v.sparkles()
	var before: int = sparkles.bursts
	v.play_events([{"kind": &"burrowed", "id": m[2].id, "enemy": &"old_midnight", "pos": m[2].pos}])
	assert_eq(sparkles.bursts, before + 1, "one burst going under")
	v.play_events([{"kind": &"surfaced", "id": m[2].id, "enemy": &"old_midnight", "pos": m[2].pos}])
	assert_eq(sparkles.bursts, before + 3, "two coming up")


# Growth acorns.

func _treehouse(growth: int, step: int = 10) -> Array:
	var b: Battle = Lf.small("goldnose")
	var tower: TowerState = St.tower_with_growth(b, Td.NEAR[0], growth, step)
	assert_not_null(tower)
	var v: MapView = _view(b)
	v.sync(0.0)
	return [b, v, tower]


func _grown(v: MapView) -> Array[MapStatus.TowerItem]:
	var out: Array[MapStatus.TowerItem] = []
	for it: MapStatus.TowerItem in (v.get("_tower_items") as Array):
		if it.growth > 0:
			out.append(it)
	return out


func test_a_treehouse_wears_one_acorn_for_each_step_of_growth() -> void:
	var m: Array = _treehouse(0)
	var v: MapView = m[1]
	var t: TowerState = m[2]
	assert_eq(_grown(v).size(), 0, "no growth, no acorn")
	var wanted: Array = [[9, 0], [10, 1], [19, 1], [20, 2], [30, 3], [40, 3], [1000, 3]]
	for pair: Array in wanted:
		t.set("growth", pair[0])
		v.sync(0.0)
		var items: Array[MapStatus.TowerItem] = _grown(v)
		assert_eq(items.size(), 1 if pair[1] > 0 else 0, "growth %d shows an item or none" % pair[0])
		if pair[1] > 0 and not items.is_empty():
			assert_eq(items[0].growth, pair[1], "growth %d is %d acorns" % [pair[0], pair[1]])
			assert_false(items[0].bar, "an unhurt Treehouse has no health bar")
			assert_eq(items[0].mark, MapStatus.MARK_NONE)


func test_a_hurt_treehouse_shows_its_acorns_and_its_damage_together() -> void:
	var m: Array = _treehouse(20)
	var v: MapView = m[1]
	var t: TowerState = m[2]
	t.health = t.stats.health / 4
	v.sync(0.0)
	var items: Array[MapStatus.TowerItem] = _grown(v)
	assert_eq(items.size(), 1, "one item for the one tower")
	assert_eq(items[0].growth, 2)
	assert_eq(items[0].mark, MapStatus.MARK_DAMAGED, "the crack goes over the acorns")
	assert_true(items[0].bar, "and the bar shows")
	var listed: int = 0
	for it: MapStatus.TowerItem in (v.get("_tower_items") as Array):
		if it == items[0]:
			listed += 1
	assert_eq(listed, 1, "the tower is listed once")
	t.health = t.stats.health
	v.sync(0.0)
	items = _grown(v)
	assert_eq(items.size(), 1)
	assert_eq(items[0].mark, MapStatus.MARK_NONE)
	assert_false(items[0].bar, "mended, the bar goes and the acorns stay")


func test_a_tower_with_no_growth_is_never_listed_for_acorns() -> void:
	var b: Battle = Lf.small("goldnose")
	var v: MapView = _view(b)
	v.sync(0.0)
	assert_eq(_grown(v).size(), 0, "no tower has the field")
	assert_eq((v.get("_tower_items") as Array).size(), 0, "and a battle with no hurt tower lists none")
	var m: Array = _treehouse(50, 0)
	assert_eq(_grown(m[1]).size(), 0, "a growth step of 0 shows none, and divides by nothing")


# Bent flight lines and the hover ring.

func _fly(via: Variant, entrance: int = 1) -> Dictionary:
	return {"entrance": entrance, "walk": [], "break": [], "cracks": [], "steps": [], "fly": true, "fly_via": via}


func _routes_of(v: MapView) -> MapRoutes:
	return v.get("_routes") as MapRoutes


func test_a_flight_line_bends_at_the_vane_and_is_never_drawn_straight_as_well() -> void:
	var b: Battle = Lf.small("goldnose")
	var v: MapView = _view(b)
	var level: LevelData = b.level
	var routes: MapRoutes = _routes_of(v)
	var half: Vector2 = Vector2(0.5, 0.5)
	v.show_routes([_fly(Vector2i(-1, -1))] as Array[Dictionary])
	assert_eq(routes.lines[0].fly.size(), 2, "no vane: the straight line")
	v.show_routes([_fly(Vector2i(1, 3))] as Array[Dictionary])
	var fly: PackedVector2Array = routes.lines[0].fly
	assert_eq(fly.size(), 3, "a vane: two legs")
	assert_eq(fly[0], (Vector2(level.entrances[0]) + half) * MapRoutes.CELL, "from the entrance")
	assert_eq(fly[1], (Vector2(1, 3) + half) * MapRoutes.CELL, "through the vane")
	assert_eq(fly[2], (Vector2(level.base) + half) * MapRoutes.CELL, "to the base")
	assert_eq(routes.lines[0].fly_lengths.size(), 3, "its lengths follow")
	assert_eq(routes.lines.size(), 1, "one line, not a straight one beside it")
	var total: float = fly[0].distance_to(fly[1]) + fly[1].distance_to(fly[2])
	assert_near(routes.lines[0].fly_lengths[2], total, 0.01, "measured along both legs")
	v.show_routes([] as Array[Dictionary])
	assert_false(routes.is_showing(), "gone with the lines")


func test_a_bend_that_is_not_a_bend_draws_the_straight_line() -> void:
	var b: Battle = Lf.small("goldnose")
	var v: MapView = _view(b)
	var level: LevelData = b.level
	var routes: MapRoutes = _routes_of(v)
	var bad: Array = [level.entrances[0], level.base, Vector2i(-3, 4), Vector2i(2, -1), Vector2i(7, 2), Vector2i(2, level.rows), "nope", null, Vector2(2.0, 2.0)]
	for via: Variant in bad:
		v.show_routes([_fly(via)] as Array[Dictionary])
		assert_eq(routes.lines[0].fly.size(), 2, "%s bends nothing" % [via])
	v.show_routes([{"entrance": 1, "walk": [], "break": [], "cracks": [], "fly": true}] as Array[Dictionary])
	assert_eq(routes.lines[0].fly.size(), 2, "an entry with no fly_via (a sim before the vane) is straight")


func test_only_a_vane_that_holds_flyers_has_the_hover_ring() -> void:
	var b: Battle = Lf.small("goldnose")
	St.tower_with_hover(b, Td.NEAR[0], 1500)
	var v: MapView = _view(b)
	var routes: MapRoutes = _routes_of(v)
	v.show_routes([_fly(Td.NEAR[0])] as Array[Dictionary])
	assert_true(routes.lines[0].has_ring, "a Whirling Vane has the ring")
	assert_eq(routes.lines[0].ring, (Vector2(Td.NEAR[0]) + Vector2(0.5, 0.5)) * MapRoutes.CELL, "round the bend")
	v.show_routes([_fly(Td.NEAR[1])] as Array[Dictionary])
	assert_false(routes.lines[0].has_ring, "a tower with no hover time has none")
	v.show_routes([_fly(Vector2i(1, 3))] as Array[Dictionary])
	assert_false(routes.lines[0].has_ring, "nor does a bend with no tower")
	St.tower_with_hover(b, Td.NEAR[0], 0)
	v.show_routes([_fly(Td.NEAR[0])] as Array[Dictionary])
	assert_false(routes.lines[0].has_ring, "a hover time of 0 is a Tall Vane, which only bends")
	St.tower_with_hover(b, Td.NEAR[0], 1500)
	v.show_routes([_fly(Td.NEAR[0]), _fly(Td.NEAR[0])] as Array[Dictionary])
	assert_true(routes.lines[0].has_ring and not routes.lines[1].has_ring, "two lines bent at one vane share one ring")


func _recorder(atlas: MapAtlas) -> Recorder:
	var layer: Recorder = Recorder.new()
	_nodes.append(layer)
	layer.use_atlas(atlas, null)
	return layer


func test_the_hover_ring_is_a_ring_of_the_flight_lines_own_dots() -> void:
	var b: Battle = Lf.small("goldnose")
	var atlas: MapAtlas = MapAtlas.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(atlas)
	_nodes.append(atlas)
	atlas.add_route_pieces()
	atlas.bake(1.0)
	var with_ring: Recorder = _recorder(atlas)
	var without: Recorder = _recorder(atlas)
	var hovers: Array[Vector2i] = [Td.NEAR[0]]
	with_ring.set_routes([_fly(Td.NEAR[0])] as Array[Dictionary], b.level, hovers)
	without.set_routes([_fly(Td.NEAR[0])] as Array[Dictionary], b.level, [] as Array[Vector2i])
	with_ring.draw_marks(with_ring, false)
	without.draw_marks(without, false)
	assert_true(without.quads.size() > 0, "the bent line has its dots")
	assert_eq(with_ring.quads.size() - without.quads.size(), MapRoutes.HOVER_RING_DOTS, "the ring adds its dots")
	var center: Vector2 = (Vector2(Td.NEAR[0]) + Vector2(0.5, 0.5)) * MapRoutes.CELL
	var radius: float = MapRoutes.HOVER_RING_RADIUS * MapRoutes.CELL
	var on_ring: int = 0
	for q: Dictionary in with_ring.quads:
		if absf((q["at"] as Vector2).distance_to(center) - radius) < 0.05:
			on_ring += 1
	assert_true(on_ring >= MapRoutes.HOVER_RING_DOTS, "all on one circle round the vane (%d)" % on_ring)
	assert_true(MapRoutes.HOVER_RING_RADIUS < 0.75, "a small ring, inside the cells beside the vane")


# The kite, the fox and the acorn.

func _fired(tower: StringName, spec: int, cell: Vector2i = Td.NEAR[0]) -> Dictionary:
	return {"kind": &"fired", "cell": cell, "tower": tower, "spec": spec, "targets": [7, 8],
		"at": [Vector2i(60000, 90000), Vector2i(30000, 50000)], "to": Vector2i(60000, 120000)}


func _land_all(v: MapView) -> void:
	var last: float = 0.0
	for s: MapShots.Shot in _shots(v).shots:
		last = maxf(last, s.t1)
	_shots(v).advance(last + 0.001)


func test_a_kite_post_sweeps_one_ribbon_and_marks_each_creature_it_passes() -> void:
	var v: MapView = _view(Lf.small("goldnose"))
	v.sync(0.0)
	v.play_events([_fired(&"kite_post", -1)])
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.KITE], 1, "one ribbon, whatever it hits")
	var s: MapShots.Shot = shots.shots[0]
	assert_eq(s.from, MapShots.muzzle(&"kite_post", Td.NEAR[0], 1, -1, 0), "from the kite")
	assert_eq(s.to, Vector2(60000, 120000) * MapView.PX_PER_SUB, "to the end of the sim's line")
	assert_eq(s.hold, MapShots.RIBBON_HOLD, "it stays a moment, fading")
	assert_eq(shots.marked[MapShots.Fx.MUZZLE], 1, "a glint at the kite")
	v.advance_effects(3.0)
	assert_false(shots.is_busy(), "every mark ends")


func test_each_kite_post_path_sweeps_from_its_own_kite() -> void:
	var box: Vector2 = MapShots.muzzle(&"kite_post", Td.NEAR[0], 3, 0, 0)
	var train: Vector2 = MapShots.muzzle(&"kite_post", Td.NEAR[0], 3, 1, 0)
	var plain: Vector2 = MapShots.muzzle(&"kite_post", Td.NEAR[0], 1, -1, 0)
	assert_ne(box, train, "the box kite and the train are not at one place")
	assert_ne(box, plain)
	assert_ne(train, plain)


func test_the_fox_pounces_in_its_own_fur() -> void:
	var v: MapView = _view(Lf.small("goldnose"))
	v.sync(0.0)
	v.play_events([_fired(&"fox_den", 0)])
	assert_eq(_shots(v).launched[MapShots.Look.POUNCE_SILVER], 2, "a streak for each target, silver")
	assert_eq(_shots(v).launched[MapShots.Look.POUNCE], 0)
	v.play_events([_fired(&"fox_den", 1), _fired(&"fox_den", -1)])
	assert_eq(_shots(v).launched[MapShots.Look.POUNCE], 4)
	for s: MapShots.Shot in _shots(v).shots:
		assert_true(s.t1 - s.t0 <= 0.25, "a quick leap")
	_land_all(v)
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.POUNCE).size(), 4, "fur where it lands")
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.POUNCE_SILVER).size(), 2)
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy(), "every mark ends")
	assert_true(Palette.FOX.g > 0.4 and Palette.FOX.r > Palette.FOX.g, "orange, not red")
	assert_true(Palette.FOX_SILVER.r > 0.7 and Palette.FOX_SILVER.g > 0.7, "silver, not red")


func test_the_treehouse_lobs_an_acorn_from_its_window() -> void:
	var v: MapView = _view(Lf.small("goldnose"))
	v.sync(0.0)
	v.play_events([_fired(&"treehouse", -1)])
	assert_eq(_shots(v).launched[MapShots.Look.ACORN], 2)
	assert_eq(_shots(v).shots[0].from, MapShots.muzzle(&"treehouse", Td.NEAR[0], 1, -1, 0))
	assert_true(MapShots.ARC[MapShots.Look.ACORN] > 0.2, "an acorn is lobbed, not fired flat")
	_land_all(v)
	assert_true(_flashes(v, MapShots.Fx.HIT, MapShots.Look.ACORN).size() >= 1, "leaves fly where it lands")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy())


# Stones, nips and grabs on towers.

func _hit(cell: Vector2i, id: int, enemy: StringName) -> Dictionary:
	return {"kind": &"tower_hit", "cell": cell, "tower": &"lullaby_bell", "id": id, "enemy": enemy, "damage": 5, "health": 95}


func test_a_dropper_lets_a_stone_fall_on_the_tower_it_hits() -> void:
	var cases: Array = [["dropper", MapShots.Look.DROP], ["squallwing", MapShots.Look.SACK],
		["goldnose", MapShots.Look.NIP], ["grabblepaws", MapShots.Look.GRAB]]
	for row: Array in cases:
		var m: Array = _with(row[0])
		var v: MapView = m[1]
		var e: EnemyState = m[2]
		var cv: MapView.CreatureView = _creature(v, e.id)
		var at: Vector2 = (Vector2(Td.NEAR[0]) + Vector2(0.5, 0.5)) * MapView.CELL
		v.play_events([_hit(Td.NEAR[0], e.id, StringName(row[0]))])
		var shots: MapShots = _shots(v)
		assert_eq(shots.launched[row[1]], 1, "%s: one shot" % row[0])
		assert_eq(shots.marked[MapShots.Fx.BITE], 0, "%s: not the teeth of a bite" % row[0])
		var side: float = -1.0 if cv.left else 1.0
		if row[1] == MapShots.Look.GRAB:
			side = -1.0 if at.x < cv.center.x else 1.0
		assert_eq(shots.shots[0].from, cv.center + MapShots.throw_from(row[1], cv.size_px, side), "%s: from the right part of it" % row[0])
		var tv: MapView.TowerView = (v.get("_towers") as Dictionary)[Td.NEAR[0]]
		assert_eq(tv.kick_t, shots.shots[0].t1, "%s: the tower jolts when it lands" % row[0])
		_land_all(v)
		assert_eq(_flashes(v, MapShots.Fx.HIT, row[1]).size(), 1, "%s: a mark on the tower" % row[0])
		v.advance_effects(3.0)
		assert_false(shots.is_busy(), "%s: every mark ends" % row[0])
		_views.erase(v)
		v.get_parent().remove_child(v)
		v.free()


func test_the_new_marks_are_never_red() -> void:
	for color: Color in [Palette.BOSS_CRAG_ROCK, Palette.BONE, Palette.FLOUR, Palette.HONEY, Palette.ROOF_CLAY]:
		assert_true(color.g > 0.3 and color.b > 0.2, "%s is no red" % color.to_html())


# Sent home and fluff.

func test_a_walker_sent_home_hops_off_in_a_puff_and_is_never_hurt() -> void:
	var m: Array = _with("fluffle")
	var b: Battle = m[0]
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	var cv: MapView.CreatureView = _creature(v, e.id)
	var start: Vector2 = cv.sprite.position
	b.enemies.clear()
	var sparkles: MapSparkles = v.sparkles()
	var bursts: int = sparkles.bursts
	var leaks: MapLeaks = v.get("_leaks") as MapLeaks
	v.play_events([{"kind": &"sent_home", "cell": Td.NEAR[0], "id": e.id, "enemy": &"fluffle", "pos": e.pos}])
	assert_eq(sparkles.bursts, bursts + 1, "a small puff where it stood")
	assert_eq((v.get("_hops") as Array).size(), 1, "it hops")
	v.sync(1.0)
	assert_eq(v.creature_count(), 0, "it is no longer a creature on the map")
	assert_true(cv.sprite.visible)
	v.advance_effects(MapView.HOP_SECONDS * 0.25)
	var away: float = cv.sprite.position.x - start.x
	assert_true(absf(away) > 1.0, "off to one side")
	assert_eq(signf(away), cv.hop_side, "the way it chose")
	assert_true(cv.sprite.position.y <= start.y + 0.01, "and up on a hop, never below the ground")
	v.advance_effects(MapView.HOP_SECONDS * 0.6)
	assert_true(cv.sprite.modulate.a < 1.0, "fading near the end")
	v.advance_effects(MapView.HOP_SECONDS)
	assert_eq((v.get("_hops") as Array).size(), 0, "gone when the hops are done")
	assert_eq(sparkles.bursts, bursts + 2, "with a last puff")
	assert_eq(leaks.started, 0, "no heart: no life was lost")
	assert_eq(_shots(v).marked[MapShots.Fx.COIN], 0, "no coins: no bounty")
	assert_eq(_shots(v).marked[MapShots.Fx.RING], 0, "and no pop ring: it was not defeated")


func test_a_creature_the_view_does_not_know_sent_home_only_puffs() -> void:
	var v: MapView = _view(Lf.small("fluffle"))
	v.sync(0.0)
	var sparkles: MapSparkles = v.sparkles()
	var bursts: int = sparkles.bursts
	v.play_events([{"kind": &"sent_home", "cell": Td.NEAR[0], "id": 999, "enemy": &"fluffle", "pos": Vector2i(60000, 60000)}])
	assert_eq(sparkles.bursts, bursts + 1)
	assert_eq((v.get("_hops") as Array).size(), 0)


func test_a_fluffle_that_fluffs_back_puffs_pale_seeds() -> void:
	var m: Array = _with("fluffle")
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	v.play_events([{"kind": &"fluffed", "id": e.id, "enemy": &"fluffle", "pos": e.pos}])
	assert_eq(_shots(v).marked[MapShots.Fx.SEEDS], 1, "a puff of seeds")
	v.play_events([{"kind": &"fluffed", "id": 999, "enemy": &"fluffle", "pos": Vector2i(60000, 60000)}])
	assert_eq(_shots(v).marked[MapShots.Fx.SEEDS], 2, "also for a creature the view has lost")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy(), "the seeds end")
	assert_true(Palette.CREATURE_FLUFF_HEAD.b > Palette.CREATURE_FLUFF_HEAD.r - 0.2, "pale, not red")


func test_old_midnight_calling_fluffles_puffs_seeds_where_they_appear() -> void:
	var v: MapView = _view(Lf.small("old_midnight"))
	v.sync(0.0)
	var released: Dictionary = {"kind": &"released", "id": 1, "source": &"old_midnight", "enemy": &"fluffle", "count": 2, "pos": Vector2i(60000, 60000)}
	v.play_events([released])
	assert_eq(_shots(v).marked[MapShots.Fx.SEEDS], 1)
	assert_true(_flashes(v, MapShots.Fx.SEEDS)[0].size > 1.0, "a boss calls a bigger puff")
	var other: Dictionary = released.duplicate()
	other["enemy"] = &"goldnose"
	v.play_events([other])
	assert_eq(_shots(v).marked[MapShots.Fx.SEEDS], 1, "other releases are as they were")
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 2, "each with its ring")


# Cost.

func test_events_of_regions_14_to_16_leave_no_nodes_behind() -> void:
	var b: Battle = Lf.small("goldnose")
	St.tower_with_hover(b, Td.NEAR[1], 1500)
	var v: MapView = _view(b)
	v.sync(0.0)
	var nodes: int = _count(v)
	var sprites: int = v.sprite_count()
	for i: int in 30:
		v.play_events([
			_fired(&"kite_post", -1), _fired(&"fox_den", 0), _fired(&"treehouse", 1),
			_hit(Td.NEAR[0], 1, &"dropper"),
			{"kind": &"hushed", "id": 9, "enemy": &"goldnose", "pos": Vector2i(60000, 60000)},
			{"kind": &"sent_home", "cell": Td.NEAR[0], "id": 9, "enemy": &"fluffle", "pos": Vector2i(60000, 60000)},
			{"kind": &"fluffed", "id": 9, "enemy": &"fluffle", "pos": Vector2i(60000, 60000)},
			{"kind": &"released", "id": 9, "source": &"old_midnight", "enemy": &"fluffle", "count": 2, "pos": Vector2i(60000, 60000)},
		])
		v.show_routes([_fly(Td.NEAR[1]), _fly(Vector2i(1, 3))] as Array[Dictionary])
		v.advance_effects(2.0)
	v.show_routes([] as Array[Dictionary])
	v.advance_effects(5.0)
	assert_eq(_count(v), nodes, "the same nodes after thirty rounds")
	assert_eq(v.sprite_count(), sprites)
	assert_false(_shots(v).is_busy(), "every effect ended")


func test_a_storm_of_the_new_effects_stays_within_the_caps() -> void:
	var shots: MapShots = MapShots.new()
	for i: int in 300:
		shots.launch(MapShots.Look.KITE + i % 8, Vector2.ZERO, Vector2(300.0, 100.0), i, 0.0)
		shots.add_seeds(Vector2(100.0, 100.0), 0.0, 1.6)
		shots.add_pulse(Vector2(100.0, 100.0), 0.0, 60.0, MapShots.Hue.HUSH)
	assert_true(shots.shots.size() <= MapShots.MAX_SHOTS)
	assert_true(shots.flashes.size() <= MapShots.MAX_FLASHES)
	shots.free()


func test_every_new_look_flies_for_a_short_time_and_lands_once() -> void:
	for look: int in range(MapShots.Look.KITE, MapShots.Look.GRAB + 1):
		var shots: MapShots = MapShots.new()
		var from: Vector2 = Vector2(2.0, 2.0) * MapShots.CELL
		var hold: float = MapShots.RIBBON_HOLD if look == MapShots.Look.KITE else 0.0
		var arrives: float = shots.launch(look, from, from + Vector2(3.0, 1.0) * MapShots.CELL, 1, 0.0, 96.0, 0.0, hold)
		assert_true(arrives <= 0.4, "look %d flies for %.2f s" % [look, arrives])
		assert_eq(shots.marked[MapShots.Fx.MUZZLE], 1, "look %d: a mark where it leaves" % look)
		shots.advance(arrives + 0.5)
		assert_eq(shots.shots.size(), 0, "look %d: it landed" % look)
		shots.advance(arrives + 3.0)
		assert_false(shots.is_busy(), "look %d: every mark ends" % look)
		shots.free()
