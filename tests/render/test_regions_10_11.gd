# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## What regions 10 and 11 need on the map (docs/ARCHITECTURE.md 15.18, 15.25; EXPANSION2_LOOK 17 and 18): the
## Lighthouse's beam, as wide as its build up; the crumbs of a hit Gingerbread House and the candy cane star
## of its thorns; the Lobber's and Cragback's thrown rocks; the Woodpecker Post's chip and the Nettle Hut's leaf;
## and the marks `stung`, `pecked` and `lent`. The sim does not hold `build`, `sting_ticks`, `pecks` or `lent`
## yet, so those tests swap in subclasses (state_fixtures.gd). An event the sim never sends draws nothing.
## Drawing itself runs in tests/render/frames_checks.gd.

const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const St: GDScript = preload("res://tests/render/state_fixtures.gd")
const Tier: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")

var _views: Array[MapView] = []


func after_each() -> void:
	for v: MapView in _views:
		if is_instance_valid(v):
			if v.get_parent() != null:
				v.get_parent().remove_child(v)
			v.free()
	_views.clear()


func _view(b: Battle) -> MapView:
	var v: MapView = MapView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(v)
	v.setup(b)
	_views.append(v)
	return v


func _shots(v: MapView) -> MapShots:
	return v.get("_shots") as MapShots


func _tick(b: Battle, v: MapView) -> Array[Dictionary]:
	b.step()
	var events: Array[Dictionary] = b.take_events()
	v.sync(1.0)
	v.play_events(events)
	return events


func _until(b: Battle, v: MapView, kind: StringName, limit: int = 800) -> Array[Dictionary]:
	for i: int in limit:
		var events: Array[Dictionary] = _tick(b, v)
		for e: Dictionary in events:
			if e["kind"] == kind:
				return events
	return []


func _flashes(v: MapView, kind: int, hue: int = -1) -> Array[MapShots.Flash]:
	var out: Array[MapShots.Flash] = []
	for f: MapShots.Flash in _shots(v).flashes:
		if f.kind == kind and (hue < 0 or f.hue == hue):
			out.append(f)
	return out


func _fired(cell: Vector2i, tower: StringName, spec: int, at: Vector2i) -> Dictionary:
	return {"kind": &"fired", "cell": cell, "tower": tower, "spec": spec, "targets": [7], "at": [at]}


# The tables.

func test_every_new_tower_has_its_shot() -> void:
	for spec: int in [-1, 0, 1]:
		assert_eq(MapShots.look_for(&"lighthouse", spec), MapShots.Look.LIGHT)
		assert_eq(MapShots.look_for(&"woodpecker_post", spec), MapShots.Look.PECK)
		assert_eq(MapShots.look_for(&"nettle_hut", spec), MapShots.Look.STING)
	assert_true(MapShots.look_is_placed(MapShots.Look.LIGHT), "its hit mark comes with the beam")
	assert_false(MapShots.look_is_placed(MapShots.Look.PECK))
	assert_false(MapShots.look_is_placed(MapShots.Look.STING))
	assert_eq(MapShots.throw_look(&"lobber"), MapShots.Look.LOB)
	assert_eq(MapShots.throw_look(&"cragback"), MapShots.Look.BOULDER)
	assert_eq(MapShots.throw_look(&"scamp"), -1, "a creature that does not throw")
	assert_eq(MapShots.throw_look(&"test_biter"), -1)


func test_every_look_and_mark_has_its_row() -> void:
	var shots: MapShots = MapShots.new()
	assert_eq(shots.launched.size(), MapShots.Look.size(), "a count for every look")
	assert_eq(shots.marked.size(), MapShots.Fx.size(), "a count for every mark")
	assert_eq(MapShots.SPEED.size(), MapShots.Look.size())
	assert_eq(MapShots.LIFE.size(), MapShots.Fx.size())
	assert_eq(MapView.KICK_TIME.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_SQUASH.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_LEAN.size(), MapShots.Look.size())
	shots.free()


func test_the_new_pieces_are_on_the_sheet_inside_their_tiles() -> void:
	for piece: int in [ShotPieces.Piece.ROCK, ShotPieces.Piece.CHIP, ShotPieces.Piece.PIN, ShotPieces.Piece.LEAF]:
		var tile: Vector2 = ShotPieces.TILES[piece]
		var anchor: Vector2 = ShotPieces.ANCHORS[piece]
		assert_true(tile.x > 0.0 and tile.y > 0.0, "piece %d has a tile" % piece)
		assert_true(anchor.x > 0.0 and anchor.y > 0.0 and anchor.x < tile.x and anchor.y < tile.y, "piece %d anchor is inside" % piece)


# The Lighthouse's beam.

func test_the_beam_widens_with_the_build_up() -> void:
	var last: float = 0.0
	for power: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var w: float = MapShots.light_width(power)
		assert_true(w > last, "wider at %.2f" % power)
		last = w
	assert_near(MapShots.light_width(0.0), MapShots.CELL * MapShots.LIGHT_WIDTH_MIN, 0.001)
	assert_near(MapShots.light_width(1.0), MapShots.CELL * MapShots.LIGHT_WIDTH_MAX, 0.001)
	assert_near(MapShots.light_width(7.0), MapShots.light_width(1.0), 0.001, "never past the full width")
	assert_near(MapShots.light_width(-1.0), MapShots.light_width(0.0), 0.001)


func test_light_power_is_build_over_build_max() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"lighthouse")
	var state: TowerState = St.tower_with_build(b, Vector2i(2, 6), 20)
	assert_not_null(state)
	assert_eq(MapView.light_power(state), 0.0, "nothing built up")
	state.set("build", 5)
	assert_near(MapView.light_power(state), 0.25, 0.0001)
	state.set("build", 20)
	assert_near(MapView.light_power(state), 1.0, 0.0001)
	state.set("build", 90)
	assert_near(MapView.light_power(state), 1.0, 0.0001, "never past 1")
	assert_eq(MapView.light_power(null), 0.0, "no tower, no power")
	assert_eq(MapView.light_power(b.towers[0]), 0.0, "a tower with no build up fields")


func test_a_lighthouse_fires_one_beam_as_wide_as_its_build() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"lighthouse")
	var state: TowerState = St.tower_with_build(b, Vector2i(2, 6), 10)
	var v: MapView = _view(b)
	v.sync(0.0)
	var widths: Array[float] = []
	for build: int in [0, 5, 10]:
		state.set("build", build)
		v.play_events([_fired(Vector2i(2, 6), &"lighthouse", -1, Vector2i(60000, 90000))])
		var s: MapShots.Shot = _shots(v).shots[_shots(v).shots.size() - 1]
		assert_eq(s.look, MapShots.Look.LIGHT)
		assert_near(s.power, float(build) / 10.0, 0.0001, "the beam holds the build up")
		widths.append(MapShots.light_width(s.power))
		assert_true(s.hold > 0.0, "it stays a moment")
		v.advance_effects(1.0)
	assert_true(widths[0] < widths[1] and widths[1] < widths[2], "wider as it builds")
	assert_eq(_shots(v).launched[MapShots.Look.LIGHT], 3)


func test_a_beam_goes_from_the_lamp_to_the_creature_with_a_mark_there() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"lighthouse")
	var v: MapView = _view(b)
	v.sync(0.0)
	var at: Vector2i = Vector2i(60000, 90000)
	v.play_events([_fired(Vector2i(2, 6), &"lighthouse", -1, at)])
	var shots: MapShots = _shots(v)
	assert_eq(shots.shots.size(), 1, "one beam")
	var s: MapShots.Shot = shots.shots[0]
	assert_eq(s.from, MapShots.muzzle(&"lighthouse", Vector2i(2, 6), 1, -1, 0), "from the lamp")
	assert_eq(s.to, Vector2(at) * MapView.PX_PER_SUB, "to the creature")
	assert_eq(shots.marked[MapShots.Fx.HIT], 1, "a mark on the creature at once")
	assert_eq(shots.marked[MapShots.Fx.MUZZLE], 1, "a flare at the lamp")
	assert_eq(v.handled.get(&"fired", 0), 1)
	shots.advance(s.t1 + s.hold * 0.5)
	assert_eq(shots.shots.size(), 1, "still drawn while it fades")
	shots.advance(s.t1 + s.hold + 0.01)
	assert_eq(shots.shots.size(), 0, "gone after the hold")


func test_a_sweeping_lamp_beam_leaves_the_reflector_on_the_targets_side() -> void:
	var b: Battle = Td.small("test_biter")
	Tier.build(b, Vector2i(2, 6), &"lighthouse", 3, 1)
	var v: MapView = _view(b)
	v.sync(0.0)
	var center: float = (2.5) * MapView.CELL
	v.play_events([_fired(Vector2i(2, 6), &"lighthouse", 1, Vector2i(10000, 80000))])
	v.play_events([_fired(Vector2i(2, 6), &"lighthouse", 1, Vector2i(120000, 80000))])
	var shots: Array[MapShots.Shot] = _shots(v).shots
	assert_eq(shots.size(), 2)
	assert_true(shots[0].from.x < center, "a target on the left: the left reflector")
	assert_true(shots[1].from.x > center, "a target on the right: the right one")
	assert_eq(shots[0].from, MapShots.muzzle(&"lighthouse", Vector2i(2, 6), 3, 1, 1))
	assert_eq(shots[1].from, MapShots.muzzle(&"lighthouse", Vector2i(2, 6), 3, 1, 0))


func test_a_beam_with_no_target_draws_nothing() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"lighthouse")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"fired", "cell": Vector2i(2, 6), "tower": &"lighthouse", "spec": -1, "targets": [], "at": []}])
	assert_eq(_shots(v).launched[MapShots.Look.LIGHT], 0)
	assert_false(_shots(v).is_busy())


func test_the_lamp_sits_above_the_tower_at_every_look() -> void:
	for tier: int in range(1, 7):
		for spec: int in ([-1] if tier < 3 else [0, 1]):
			var cell: Vector2i = Vector2i(2, 6)
			var ground: float = (6.0 + 0.5 + Silhouettes.TOWER_GROUND) * MapShots.CELL
			for index: int in 2:
				var at: Vector2 = MapShots.muzzle(&"lighthouse", cell, tier, spec, index)
				assert_true(at.y < ground - 0.3 * MapShots.CELL, "tier %d spec %d: the lamp is high" % [tier, spec])
				assert_true(absf(at.x - 2.5 * MapShots.CELL) < 0.4 * MapShots.CELL, "tier %d spec %d: over the tower" % [tier, spec])


# The Woodpecker Post and the Nettle Hut.

func test_a_peck_flies_and_leaves_chips() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"woodpecker_post")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_fired(Vector2i(2, 6), &"woodpecker_post", -1, Vector2i(60000, 90000))])
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.PECK], 1)
	var s: MapShots.Shot = shots.shots[0]
	assert_eq(s.from, MapShots.muzzle(&"woodpecker_post", Vector2i(2, 6), 1, -1, 0))
	assert_eq(shots.marked[MapShots.Fx.MUZZLE], 1, "a tap at the beak")
	assert_eq(shots.marked[MapShots.Fx.HIT], 0, "nothing on the creature until it lands")
	shots.advance(s.t1 + 0.001)
	var hits: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.HIT, MapShots.Look.PECK)
	assert_eq(hits.size(), 1, "the chips fly where it lands")
	assert_eq(hits[0].at, s.to)
	shots.advance(s.t1 + 0.4)
	assert_false(shots.is_busy(), "every mark ends")


func test_a_sting_flies_as_a_leaf_and_leaves_pins() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"nettle_hut")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_fired(Vector2i(2, 6), &"nettle_hut", -1, Vector2i(60000, 90000))])
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.STING], 1)
	var s: MapShots.Shot = shots.shots[0]
	shots.advance(s.t1 + 0.001)
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.STING).size(), 1, "pins where it lands")
	shots.advance(s.t1 + 0.4)
	assert_false(shots.is_busy())


func test_twin_beaks_and_the_nettle_patch_shoot_from_the_targets_side() -> void:
	for tower: StringName in [&"woodpecker_post", &"nettle_hut"]:
		assert_true(MapShots.has_sides(tower, 3, 1), "%s tier 3 path 2" % tower)
		assert_false(MapShots.has_sides(tower, 3, 0), "%s path 1 has one place" % tower)
		assert_false(MapShots.has_sides(tower, 2, -1), "%s tier 2" % tower)
		var right: Vector2 = MapShots.muzzle(tower, Vector2i(2, 6), 3, 1, 0)
		var left: Vector2 = MapShots.muzzle(tower, Vector2i(2, 6), 3, 1, 1)
		assert_true(left.x < right.x, "%s: the second place is on the left" % tower)
	var b: Battle = Td.small("test_biter")
	Tier.build(b, Vector2i(2, 6), &"woodpecker_post", 3, 1)
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_fired(Vector2i(2, 6), &"woodpecker_post", 1, Vector2i(10000, 80000))])
	v.play_events([_fired(Vector2i(2, 6), &"woodpecker_post", 1, Vector2i(120000, 80000))])
	var shots: Array[MapShots.Shot] = _shots(v).shots
	assert_true(shots[0].from.x < shots[1].from.x, "the left bird for the left target")


func test_every_new_shot_leaves_from_inside_its_cell_block() -> void:
	for tower: StringName in [&"lighthouse", &"woodpecker_post", &"nettle_hut"]:
		for tier: int in range(1, 7):
			for spec: int in ([-1] if tier < 3 else [0, 1]):
				for index: int in 2:
					var at: Vector2 = MapShots.muzzle(tower, Vector2i(3, 5), tier, spec, index)
					assert_true(absf(at.x - 3.5 * MapShots.CELL) <= 0.5 * MapShots.CELL, "%s tier %d spec %d x" % [tower, tier, spec])
					assert_true(at.y > 4.0 * MapShots.CELL and at.y < 6.0 * MapShots.CELL, "%s tier %d spec %d y" % [tower, tier, spec])


# A hit Gingerbread House, and its thorns.

func test_a_hit_on_a_gingerbread_house_gives_crumbs() -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"gingerbread_house")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"tower_hit", "cell": Vector2i(2, 6), "tower": &"gingerbread_house", "id": 1, "enemy": &"test_biter", "damage": 5, "health": 95}])
	assert_eq(_shots(v).marked[MapShots.Fx.CRUMBS], 1, "a shower of crumbs")
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 1, "and the bite, as for any tower")
	v.play_events([{"kind": &"tower_hit", "cell": Td.NEAR[0], "tower": &"lullaby_bell", "id": 1, "enemy": &"test_biter", "damage": 5, "health": 95}])
	assert_eq(_shots(v).marked[MapShots.Fx.CRUMBS], 1, "no crumbs from any other tower")
	v.advance_effects(2.0)
	assert_false(_shots(v).is_busy(), "the crumbs end")


func test_a_stomp_that_hits_a_gingerbread_house_gives_it_crumbs_once() -> void:
	var b: Battle = Td.small("test_stomper")
	b.place_tower(Vector2i(2, 6), &"gingerbread_house")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([
		{"kind": &"tower_hit", "cell": Vector2i(2, 6), "tower": &"gingerbread_house", "id": 3, "enemy": &"test_stomper", "damage": 20, "health": 80},
		{"kind": &"tower_hit", "cell": Td.NEAR[0], "tower": &"lullaby_bell", "id": 3, "enemy": &"test_stomper", "damage": 20, "health": 80},
	])
	assert_eq(_shots(v).marked[MapShots.Fx.CRUMBS], 1)
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 1, "one stomp ring")


func test_thorns_open_a_star_on_the_creature() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.start_next_wave()
	for i: int in 30:
		_tick(b, v)
	assert_eq(b.enemies.size(), 1)
	var e: EnemyState = b.enemies[0]
	v.play_events([{"kind": &"thorns", "id": e.id, "enemy": e.type, "pos": e.pos}])
	assert_eq(v.handled.get(&"thorns", 0), 1)
	var stars: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.THORN_STAR)
	assert_eq(stars.size(), 1)
	assert_eq(stars[0].at, v.creature_center(e.id), "on the creature")
	v.advance_effects(1.0)
	assert_false(_shots(v).is_busy(), "the star ends")


func test_thorns_on_a_creature_that_is_gone_still_draw_where_it_stood() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"thorns", "id": 4242, "enemy": &"test_biter", "pos": Vector2i(3 * Sim.UNIT + Sim.UNIT / 2, Sim.UNIT / 2)}])
	assert_eq(_shots(v).marked[MapShots.Fx.THORN_STAR], 1)
	v.play_events([{"kind": &"thorns", "id": 4243, "enemy": &"nobody", "pos": Vector2i(500, 500)}])
	assert_eq(_shots(v).marked[MapShots.Fx.THORN_STAR], 2, "an unknown creature is no reason to draw nothing")


# The Lobber and Cragback.

func test_a_lobber_heaves_a_rock_that_arcs_to_the_tower() -> void:
	var b: Battle = Td.small("lobber")
	var v: MapView = _view(b)
	b.start_next_wave()
	var events: Array[Dictionary] = _until(b, v, &"tower_hit")
	assert_false(events.is_empty(), "the lobber hit a tower")
	var cell: Vector2i = Vector2i(-1, -1)
	for e: Dictionary in events:
		if e["kind"] == &"tower_hit":
			cell = e["cell"]
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.LOB], 1, "one rock")
	assert_eq(shots.marked[MapShots.Fx.BITE], 0, "teeth are for creatures that bite")
	var s: MapShots.Shot = shots.shots[0]
	assert_eq(s.to, v.call("_tower_center", cell), "it lands on the tower")
	assert_true(s.from.distance_to(s.to) > 0.5 * MapShots.CELL, "from the creature's hand")
	assert_true(MapShots.ARC[MapShots.Look.LOB] > 0.0, "it arcs")
	var tv: MapView.TowerView = (v.get("_towers") as Dictionary)[cell]
	assert_true(tv.kick_t > float(v.get("_fx_time")) - 0.001, "the tower jolts when the rock lands")
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.LOB).size(), 0, "no rubble before it lands")
	shots.advance(s.t1 + 0.001)
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.LOB).size(), 1, "rubble when it lands")
	shots.advance(s.t1 + 1.0)
	assert_false(shots.is_busy())


func test_cragback_throws_a_bigger_boulder() -> void:
	var b: Battle = Td.small("cragback")
	var v: MapView = _view(b)
	b.start_next_wave()
	assert_false(_until(b, v, &"tower_hit").is_empty())
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.BOULDER], 1)
	assert_eq(shots.launched[MapShots.Look.LOB], 0)
	assert_true(MapShots.ARC[MapShots.Look.BOULDER] >= MapShots.ARC[MapShots.Look.LOB])
	assert_true(MapShots._hit_scale(MapShots.Look.BOULDER) > MapShots._hit_scale(MapShots.Look.LOB), "bigger rubble")


func test_a_throw_from_an_unseen_creature_is_a_plain_knock() -> void:
	var b: Battle = Td.small("lobber")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"tower_hit", "cell": Td.NEAR[0], "tower": &"lullaby_bell", "id": 9999, "enemy": &"lobber", "damage": 5, "health": 95}])
	assert_eq(v.handled.get(&"tower_hit", 0), 1)
	assert_eq(_shots(v).launched[MapShots.Look.LOB], 0, "no hand to throw from")
	assert_eq(_shots(v).marked[MapShots.Fx.HIT], 1, "a small knock on the tower")


func test_a_thrown_rock_that_hits_a_gingerbread_house_gives_crumbs_when_it_lands() -> void:
	var b: Battle = Td.small("lobber")
	b.place_tower(Vector2i(2, 6), &"gingerbread_house")
	var v: MapView = _view(b)
	v.sync(0.0)
	b.start_next_wave()
	for i: int in 20:
		_tick(b, v)
	var lobber: EnemyState = b.enemies[0]
	v.play_events([{"kind": &"tower_hit", "cell": Vector2i(2, 6), "tower": &"gingerbread_house", "id": lobber.id, "enemy": &"lobber", "damage": 5, "health": 95}])
	assert_eq(_shots(v).marked[MapShots.Fx.CRUMBS], 1)
	var crumbs: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.CRUMBS)
	assert_true(crumbs[0].t0 > float(v.get("_fx_time")), "they fly when the rock lands")


# The marks.

func test_the_three_marks_are_in_the_atlas() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	for mark: StringName in [&"stung", &"pecked", &"lent"]:
		assert_true(Silhouettes.MARKS.has(mark), "%s is a mark" % mark)
		assert_not_null(atlas.entry_for(MapAtlas.mark_key(mark, 0)), "%s is on the sheet" % mark)


func _bit(mark: StringName) -> int:
	return 1 << Silhouettes.MARKS.find(mark)


func _marked_creature() -> Array:
	var b: Battle = Td.small("test_biter")
	b.start_next_wave()
	for i: int in 20:
		b.step()
	var e: EnemyState = St.creature_with_state(b, b.enemies[0].id)
	assert_not_null(e)
	# The view sees the creature for the first time here, as it does in play.
	var v: MapView = _view(b)
	return [b, v, e]


func _marks_of(v: MapView, id: int) -> int:
	return ((v.get("_creatures") as Dictionary)[id] as MapView.CreatureView).item.marks


func test_a_creature_wears_each_mark_while_its_state_lasts() -> void:
	var m: Array = _marked_creature()
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	v.sync(0.0)
	assert_eq(_marks_of(v, e.id), 0, "nothing on it")
	var pairs: Array = [[&"stung", &"sting_ticks"], [&"pecked", &"pecks"], [&"lent", &"lent"]]
	for pair: Array in pairs:
		e.set(pair[1], 5)
		v.sync(0.0)
		assert_eq(_marks_of(v, e.id), _bit(pair[0]), "%s while %s is above 0" % [pair[0], pair[1]])
		e.set(pair[1], 0)
		v.sync(0.0)
		assert_eq(_marks_of(v, e.id), 0, "%s ends with it" % pair[0])


func test_all_three_marks_show_together_and_with_the_old_ones() -> void:
	var m: Array = _marked_creature()
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	e.set("sting_ticks", 10)
	e.set("pecks", 20)
	e.set("lent", 30)
	e.fright_ticks = 10
	v.sync(0.0)
	var marks: int = _marks_of(v, e.id)
	for mark: StringName in [&"stung", &"pecked", &"lent", &"fright"]:
		assert_true(marks & _bit(mark) != 0, "%s shows" % mark)
	assert_eq(marks & _bit(&"hidden"), 0, "and nothing else")
	var status: MapStatus = v.get("_status") as MapStatus
	assert_true(status.items.has((v.get("_creatures") as Dictionary)[e.id].item), "the creature is in the overlay")


func test_a_creature_with_no_state_fields_wears_no_marks() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.start_next_wave()
	for i: int in 20:
		_tick(b, v)
	for id: int in (v.get("_creatures") as Dictionary):
		assert_eq(_marks_of(v, id), 0)


# Hilltops.

func test_a_range_ring_is_as_wide_as_the_reach_it_is_given() -> void:
	# The panels give the reach the cell has, hilltop included (15.20): 150 plus 50 is 200.
	var v: MapView = _view(Td.small("test_biter"))
	v.show_range(Vector2i(2, 6), 200, false)
	var marks: MapMarks = v.get("_marks") as MapMarks
	assert_near(marks.range_radius, 2.0 * MapView.CELL, 0.001)
	v.show_range(Vector2i(2, 6), 0, false)
	assert_eq(marks.range_radius, 0.0, "no ring for a tower with no reach")


func test_a_hilltop_is_ground_the_view_can_bake() -> void:
	var grid: PackedStringArray = PackedStringArray(["...1...", ".oH#Ho.", "...#...", "...B..."])
	assert_eq(MapArt.ground_of(&"", grid), &"saltwind_heights", "a run map with a hilltop")
	assert_eq(MapArt.ground_of(&"saltwind_heights", grid), &"saltwind_heights")


# Cost.

func test_events_of_regions_10_and_11_leave_no_nodes_behind() -> void:
	var b: Battle = Td.small("lobber")
	b.place_tower(Vector2i(2, 6), &"gingerbread_house")
	b.place_tower(Vector2i(4, 6), &"lighthouse")
	var v: MapView = _view(b)
	v.sync(0.0)
	var nodes: int = _count(v)
	var sprites: int = v.sprite_count()
	for i: int in 30:
		v.play_events([
			_fired(Vector2i(4, 6), &"lighthouse", -1, Vector2i(60000, 90000)),
			_fired(Vector2i(4, 6), &"woodpecker_post", -1, Vector2i(60000, 90000)),
			_fired(Vector2i(4, 6), &"nettle_hut", -1, Vector2i(60000, 90000)),
			{"kind": &"tower_hit", "cell": Vector2i(2, 6), "tower": &"gingerbread_house", "id": 1, "enemy": &"test_biter", "damage": 5, "health": 95},
			{"kind": &"thorns", "id": 1, "enemy": &"test_biter", "pos": Vector2i(60000, 90000)},
		])
		v.advance_effects(2.0)
	v.sync(0.0)
	assert_eq(_count(v), nodes, "the same nodes after thirty rounds")
	assert_eq(v.sprite_count(), sprites)
	assert_false(_shots(v).is_busy(), "every effect ended")


func test_a_storm_of_the_new_effects_stays_within_the_caps() -> void:
	var shots: MapShots = MapShots.new()
	for i: int in 300:
		shots.launch(MapShots.Look.LIGHT + i % 5, Vector2.ZERO, Vector2(300.0, 100.0), i, 0.0, 0.0, 0.5, 0.14)
		shots.add_crumbs(Vector2(100.0, 100.0), 0.0)
		shots.add_thorn_star(Vector2(100.0, 100.0), 0.0)
	assert_true(shots.shots.size() <= MapShots.MAX_SHOTS)
	assert_true(shots.flashes.size() <= MapShots.MAX_FLASHES)
	shots.free()


func _count(n: Node) -> int:
	var total: int = 1
	for c: Node in n.get_children():
		total += _count(c)
	return total
