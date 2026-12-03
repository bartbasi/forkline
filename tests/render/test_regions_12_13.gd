# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## What regions 12 and 13 need on the map (docs/ARCHITECTURE.md 15.18, 15.25; EXPANSION2_LOOK 19 and 20): the
## marks `held` and `drummed`, the Wishing Well's coins, the burst of a Popthorn or Boomtum as a ring of spines
## and a spine to each tower it hits, the steal that spills coins and no heart, the Cuckoo Clock's ring, sturdy
## gates, the climb icon and the climbed dust, the Dovecote's dove streak and no range ring for a tower that
## covers the whole map. The sim does not hold `hold_ticks`, `drum_pct`, `hovering`, `sturdy_pct` or `whole_map`
## yet, so those tests swap in subclasses (state_fixtures.gd). Drawing itself runs in tests/render/frames_checks.gd.

const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const St: GDScript = preload("res://tests/render/state_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")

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


# The tables.

func test_the_tables_have_a_row_for_every_look_and_mark() -> void:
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
	assert_eq(MapView.KICK_SQUASH.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_LEAN.size(), MapShots.Look.size())
	assert_eq(MapView.STATE_MARKS.size(), MapView.STATE_FIELDS.size())
	shots.free()


func test_the_dovecote_has_its_shot() -> void:
	for spec: int in [-1, 0, 1]:
		assert_eq(MapShots.look_for(&"dovecote", spec), MapShots.Look.DOVE)
	assert_false(MapShots.look_is_placed(MapShots.Look.DOVE), "its hit mark comes when it lands")
	assert_false(MapShots.has_sides(&"dovecote", 4, 1))


func test_the_new_pieces_are_on_the_sheet_inside_their_tiles() -> void:
	for piece: int in [ShotPieces.Piece.COIN, ShotPieces.Piece.DOVE]:
		var tile: Vector2 = ShotPieces.TILES[piece]
		var anchor: Vector2 = ShotPieces.ANCHORS[piece]
		assert_true(tile.x > 0.0 and tile.y > 0.0, "piece %d has a tile" % piece)
		assert_true(anchor.x > 0.0 and anchor.y > 0.0 and anchor.x < tile.x and anchor.y < tile.y, "piece %d anchor is inside" % piece)
	assert_eq(ShotPieces.TILES.size(), ShotPieces.Piece.size())
	assert_eq(ShotPieces.ANCHORS.size(), ShotPieces.Piece.size())
	var v: MapView = _view(Td.small("test_biter"))
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	for mark: StringName in [&"held", &"drummed"]:
		assert_not_null(atlas.entry_for(MapAtlas.mark_key(mark, 0)), "%s is on the sheet" % mark)
	for look: int in [MapArt.Gate.CLOSED, MapArt.Gate.FIXED]:
		for across: bool in [false, true]:
			assert_not_null(atlas.entry_for(MapAtlas.sturdy_key(look, across)), "a sturdy gate look %d" % look)
	assert_null(atlas.entry_for(MapAtlas.sturdy_key(MapArt.Gate.OPEN, false)), "only a closed or fixed gate is sturdy")


# The marks.

func _marked_creature() -> Array:
	var b: Battle = Td.small("test_biter")
	b.start_next_wave()
	for i: int in 20:
		b.step()
	var e: EnemyState = St.creature_with_aura(b, b.enemies[0].id)
	assert_not_null(e)
	var v: MapView = _view(b)
	return [b, v, e]


func _marks_of(v: MapView, id: int) -> int:
	return ((v.get("_creatures") as Dictionary)[id] as MapView.CreatureView).item.marks


func test_a_creature_wears_held_and_drummed_while_they_last() -> void:
	var m: Array = _marked_creature()
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	v.sync(0.0)
	assert_eq(_marks_of(v, e.id), 0, "nothing on it")
	var pairs: Array = [[&"held", &"hold_ticks", 5], [&"drummed", &"drum_pct", 40], [&"held", &"hovering", true]]
	for pair: Array in pairs:
		e.set(pair[1], pair[2])
		v.sync(0.0)
		assert_eq(_marks_of(v, e.id), _bit(pair[0]), "%s while %s" % [pair[0], pair[1]])
		e.set(pair[1], 0 if pair[2] is int else false)
		v.sync(0.0)
		assert_eq(_marks_of(v, e.id), 0, "%s ends with it" % pair[0])


func test_both_marks_show_together_and_with_the_old_ones() -> void:
	var m: Array = _marked_creature()
	var v: MapView = m[1]
	var e: EnemyState = m[2]
	e.set("hold_ticks", 10)
	e.set("hovering", true)
	e.set("drum_pct", 30)
	e.fright_ticks = 10
	v.sync(0.0)
	var marks: int = _marks_of(v, e.id)
	for mark: StringName in [&"held", &"drummed", &"fright"]:
		assert_true(marks & _bit(mark) != 0, "%s shows" % mark)
	assert_eq(marks & _bit(&"hidden"), 0, "and nothing else")
	var status: MapStatus = v.get("_status") as MapStatus
	assert_true(status.items.has((v.get("_creatures") as Dictionary)[e.id].item), "the creature is in the overlay")


func test_a_creature_with_no_state_fields_wears_no_marks() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.start_next_wave()
	for i: int in 20:
		b.step()
		v.sync(1.0)
	for id: int in (v.get("_creatures") as Dictionary):
		assert_eq(_marks_of(v, id), 0)


# Coins.

func test_a_defeat_with_extra_gold_throws_round_coins() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	v.sync(0.0)
	v.play_events([{"kind": &"defeated", "id": 9, "enemy": &"test_biter", "pos": Vector2i(60000, 60000), "gold": 8, "extra": 3}])
	var coins: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.COINS)
	assert_eq(coins.size(), 1, "one fountain")
	assert_eq(coins[0].hue, MapView.WELL_COINS, "its coins")
	assert_eq(_shots(v).marked[MapShots.Fx.COIN], 1, "beside the usual glint")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy(), "the coins end")


func test_a_defeat_with_no_extra_gold_throws_none() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	v.sync(0.0)
	v.play_events([
		{"kind": &"defeated", "id": 9, "enemy": &"test_biter", "pos": Vector2i(60000, 60000), "gold": 8, "extra": 0},
		{"kind": &"defeated", "id": 10, "enemy": &"test_biter", "pos": Vector2i(60000, 60000), "gold": 8},
	])
	assert_eq(_shots(v).marked[MapShots.Fx.COINS], 0)
	assert_eq(_shots(v).marked[MapShots.Fx.COIN], 2)


func test_a_creature_still_on_the_map_throws_its_coins_when_it_pops() -> void:
	var b: Battle = Td.small("test_biter")
	b.start_next_wave()
	for i: int in 30:
		b.step()
	var v: MapView = _view(b)
	v.sync(1.0)
	var id: int = b.enemies[0].id
	var at: Vector2i = b.enemies[0].pos
	v.play_events([{"kind": &"defeated", "id": id, "enemy": &"test_biter", "pos": at, "gold": 4, "extra": 2}])
	assert_eq(_shots(v).marked[MapShots.Fx.COINS], 1)


func test_coins_are_round_brass_and_stay_inside_the_caps() -> void:
	var shots: MapShots = MapShots.new()
	for i: int in 200:
		shots.add_coins(Vector2(100.0, 100.0), 0.0, 99)
	assert_true(shots.flashes.size() <= MapShots.MAX_FLASHES)
	for f: MapShots.Flash in shots.flashes:
		assert_true(f.hue <= MapShots.MAX_COINS, "at most MAX_COINS coins")
	shots.free()


func test_a_steal_spills_coins_and_shows_no_heart() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	v.sync(0.0)
	var leaks: MapLeaks = v.get("_leaks") as MapLeaks
	v.play_events([{"kind": &"leaked", "id": 4, "enemy": &"pickpocket", "lives": 0, "gold": 12}])
	assert_eq(leaks.started, 0, "no life lost, so no heart")
	assert_eq(_shots(v).marked[MapShots.Fx.COINS], 1, "the coins spill")
	v.play_events([{"kind": &"leaked", "id": 5, "enemy": &"test_biter", "lives": 1, "gold": 0}])
	assert_eq(leaks.started, 1, "an ordinary leak still shows its heart")
	assert_eq(_shots(v).marked[MapShots.Fx.COINS], 1)


# Bursts.

func _burst(id: int, enemy: StringName, at: Vector2i) -> Dictionary:
	return {"kind": &"burst", "id": id, "enemy": enemy, "pos": at}


func _hit(cell: Vector2i, id: int, enemy: StringName) -> Dictionary:
	return {"kind": &"tower_hit", "cell": cell, "tower": &"lullaby_bell", "id": id, "enemy": enemy, "damage": 5, "health": 95}


func test_a_burst_is_a_ring_of_spines_and_a_spine_flies_to_each_tower_hit() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	var at: Vector2i = Vector2i(60000, 60000)
	v.play_events([_burst(3, &"popthorn", at), _hit(Td.NEAR[0], 3, &"popthorn"), _hit(Td.NEAR[1], 3, &"popthorn")])
	assert_eq(_shots(v).marked[MapShots.Fx.SPINES], 1, "one ring")
	assert_eq(_shots(v).launched[MapShots.Look.SPINE], 2, "a spine to each tower")
	for s: MapShots.Shot in _shots(v).shots:
		assert_eq(s.look, MapShots.Look.SPINE)
		assert_eq(s.from, Vector2(at) * MapView.PX_PER_SUB, "from where it burst")
	assert_eq(_shots(v).marked[MapShots.Fx.HIT], 0, "the tower is hit when the spine lands")
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 0, "not bitten")
	var last: float = 0.0
	for s: MapShots.Shot in _shots(v).shots:
		last = maxf(last, s.t1)
	_shots(v).advance(last + 0.001)
	assert_eq(_flashes(v, MapShots.Fx.HIT, MapShots.Look.SPINE).size(), 2, "spines stuck in each tower")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy(), "every mark ends")


func test_boomtums_burst_is_wider_than_a_popthorns() -> void:
	var b: Battle = Td.small("cragback")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_burst(1, &"popthorn", Vector2i(60000, 60000))])
	var small: float = _flashes(v, MapShots.Fx.SPINES)[0].size
	v.advance_effects(3.0)
	v.play_events([_burst(2, &"cragback", Vector2i(60000, 60000))])
	var big: float = _flashes(v, MapShots.Fx.SPINES)[0].size
	assert_true(big > small, "a boss bursts wider")
	assert_near(small, MapView.BURST_RADIUS * MapView.CELL, 0.001)


func test_a_crowd_of_burst_hits_sends_only_a_few_spines() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	var events: Array[Dictionary] = [_burst(3, &"boomtum", Vector2i(60000, 60000))]
	for i: int in 30:
		events.append(_hit(Td.NEAR[i % 2], 3, &"boomtum"))
	v.play_events(events)
	assert_eq(_shots(v).launched[MapShots.Look.SPINE], MapView.BURST_FLIERS)


func test_a_hit_with_no_burst_is_as_before() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_hit(Td.NEAR[0], 3, &"test_biter")])
	assert_eq(_shots(v).launched[MapShots.Look.SPINE], 0)
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 1)


func test_a_burst_of_a_creature_that_is_gone_still_draws() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	v.sync(0.0)
	v.play_events([{"kind": &"defeated", "id": 3, "enemy": &"popthorn", "pos": Vector2i(60000, 60000), "gold": 2, "extra": 0}, _burst(3, &"popthorn", Vector2i(60000, 60000))])
	assert_eq(_shots(v).marked[MapShots.Fx.SPINES], 1)


func test_spines_are_never_red() -> void:
	var spine: Color = Palette.CREATURE_POP_SPINE
	assert_true(spine.r < 0.85 and spine.b > spine.g, "the spine color is pale violet, not red")
	var pop: Color = Palette.CREATURE_POP
	assert_true(pop.b > pop.r, "and the creature's blue")


# The Cuckoo Clock.

func test_a_held_event_jolts_the_clock_and_rings() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"held", "cell": Td.NEAR[0], "ids": [1, 2]}])
	assert_eq(_flashes(v, MapShots.Fx.PULSE, MapShots.Hue.HOLD).size(), 1, "a brass ring")
	var tv: MapView.TowerView = (v.get("_towers") as Dictionary)[Td.NEAR[0]]
	assert_true(tv.kick_t >= 0.0 and tv.kick_dur > 0.0, "the clock jolts")
	v.play_events([{"kind": &"held", "cell": Vector2i(0, 0), "ids": []}])
	assert_eq(_flashes(v, MapShots.Fx.PULSE, MapShots.Hue.HOLD).size(), 2, "a clock the view does not know still rings")


# The Dovecote.

func test_a_dovecote_fires_a_dove_streak() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"fired", "cell": Td.NEAR[0], "tower": &"dovecote", "spec": -1, "targets": [7, 8], "at": [Vector2i(60000, 90000), Vector2i(30000, 50000)]}])
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.DOVE], 2, "a dove for each target")
	assert_eq(shots.shots[0].from, MapShots.muzzle(&"dovecote", Td.NEAR[0], 1, -1, 0))
	shots.advance(shots.shots[0].t1 + 0.001)
	var hits: Array[MapShots.Flash] = _flashes(v, MapShots.Fx.HIT, MapShots.Look.DOVE)
	assert_true(hits.size() >= 1, "a soft puff where it lands")
	v.advance_effects(3.0)
	assert_false(shots.is_busy(), "every mark ends")


func test_the_dove_leaves_from_inside_its_cell_block() -> void:
	for tier: int in range(1, 7):
		for spec: int in ([-1] if tier < 3 else [0, 1]):
			var at: Vector2 = MapShots.muzzle(&"dovecote", Vector2i(3, 5), tier, spec, 0)
			assert_true(absf(at.x - 3.5 * MapShots.CELL) <= 0.5 * MapShots.CELL, "tier %d spec %d x" % [tier, spec])
			assert_true(at.y > 4.0 * MapShots.CELL and at.y < 6.0 * MapShots.CELL, "tier %d spec %d y" % [tier, spec])


func test_a_whole_map_tower_has_no_range_ring() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var marks: MapMarks = v.get("_marks") as MapMarks
	v.show_range(Td.NEAR[0], 200, false)
	assert_near(marks.range_radius, 2.0 * MapView.CELL, 0.001, "an ordinary tower keeps its ring")
	var tower: TowerState = St.tower_whole_map(b, Td.NEAR[0])
	assert_not_null(tower)
	assert_true(MapView.covers_whole_map(tower))
	v.show_range(Td.NEAR[0], 200, false)
	assert_eq(marks.range_radius, 0.0, "a tower that covers the map has none, whatever reach it is given")
	v.show_range(Td.NEAR[1], 150, false)
	assert_near(marks.range_radius, 1.5 * MapView.CELL, 0.001, "and the next tower's ring is its own")
	assert_false(MapView.covers_whole_map(null))
	assert_false(MapView.covers_whole_map(b.tower_at(Td.FAR[0])), "a tower with no such field")


# Sturdy gates.

func _arena() -> Battle:
	var b: Battle = Fx.arena([[Fx.group("scamp", 2, 400)]], 50, 2)
	assert_eq(b.place_gate(Fx.ARENA_SOCKETS[0]), Battle.DONE)
	assert_eq(b.place_gate(Fx.ARENA_SOCKETS[3]), Battle.DONE)
	return b


func test_a_sturdy_closed_gate_is_drawn_with_its_pillars() -> void:
	var b: Battle = _arena()
	var v: MapView = _view(b)
	var gates: MapGates = v.get("_gates") as MapGates
	v.sync(0.0)
	assert_false(gates.sturdy.has(true), "a sim with no sturdy share draws plain gates")
	St.gate_with_sturdy(b, Fx.ARENA_SOCKETS[0], 150)
	St.gate_with_sturdy(b, Fx.ARENA_SOCKETS[3], 100)
	v.sync(0.0)
	var i: int = gates.cells.find(Fx.ARENA_SOCKETS[0])
	var j: int = gates.cells.find(Fx.ARENA_SOCKETS[3])
	assert_true(gates.sturdy[i], "above 100 is sturdy")
	assert_false(gates.sturdy[j], "100 is not")
	assert_eq(b.gates.size(), 2)
	assert_true(MapView.is_sturdy(b.gates[0]) and not MapView.is_sturdy(b.gates[1]))


func test_the_sturdy_look_follows_the_gate_and_stays_in_step_with_it() -> void:
	var b: Battle = _arena()
	var gate: GateState = St.gate_with_sturdy(b, Fx.ARENA_SOCKETS[0], 200)
	var v: MapView = _view(b)
	var gates: MapGates = v.get("_gates") as MapGates
	v.sync(0.0)
	var drawn: int = gates.redraws
	v.sync(0.0)
	assert_eq(gates.redraws, drawn, "no redraw while nothing changes")
	gate.set("sturdy_pct", 100)
	v.sync(0.0)
	assert_true(gates.redraws > drawn, "a redraw when the share falls")
	assert_false(gates.sturdy[gates.cells.find(Fx.ARENA_SOCKETS[0])])
	gate.set("sturdy_pct", 300)
	gate.fixed = true
	v.sync(0.0)
	assert_true(gates.sturdy[gates.cells.find(Fx.ARENA_SOCKETS[0])], "a fixed gate can be sturdy")
	assert_eq(gates.looks[gates.cells.find(Fx.ARENA_SOCKETS[0])], MapArt.Gate.FIXED)


func test_a_gate_set_changes_only_when_its_sturdy_flags_change() -> void:
	var gates: MapGates = MapGates.new()
	var cells: Array[Vector2i] = [Vector2i(1, 5)]
	var looks: Array[int] = [MapArt.Gate.CLOSED]
	assert_true(gates.set_gates(cells, looks, [true]))
	assert_false(gates.set_gates(cells, looks, [true]))
	assert_true(gates.set_gates(cells, looks, [false]))
	assert_false(gates.set_gates(cells, looks), "no flags is all plain")
	gates.free()


# The climb icon.

func _routes(cracks: Array, steps_a: Array, steps_b: Array = []) -> Array[Dictionary]:
	var line: Array = [Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3)]
	return [
		{"entrance": 1, "walk": line, "break": line, "cracks": cracks, "steps": steps_a, "fly": false},
		{"entrance": 2, "walk": [], "break": [Vector2i(6, 3), Vector2i(5, 3), Vector2i(4, 3)], "cracks": [], "steps": steps_b, "fly": false},
	]


func test_a_gate_a_climber_crosses_wears_the_climb_icon_with_the_way_the_route_runs() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var gates: MapGates = v.get("_gates") as MapGates
	v.show_routes(_routes([], [Vector2i(2, 2), Vector2i(3, 3)]))
	assert_eq(gates.climb_cells, [Vector2i(2, 2), Vector2i(3, 3)] as Array[Vector2i])
	assert_eq(gates.climb_dirs[0], Vector2i(0, 1), "south down the column")
	assert_eq(gates.climb_dirs[1], Vector2i(1, 0), "east along the row")
	v.show_routes([])
	assert_true(gates.climb_cells.is_empty(), "the icons go with the lines")


func test_the_crack_wins_where_a_breaker_also_reaches_the_gate() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var gates: MapGates = v.get("_gates") as MapGates
	v.show_routes(_routes([Vector2i(3, 3)], [Vector2i(2, 2)], [Vector2i(3, 3)]))
	assert_eq(gates.climb_cells, [Vector2i(2, 2)] as Array[Vector2i], "no icon on the cracked gate, for any entrance")


func test_a_gate_two_entrances_climb_has_one_icon() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var gates: MapGates = v.get("_gates") as MapGates
	v.show_routes(_routes([], [Vector2i(4, 3)], [Vector2i(4, 3)]))
	assert_eq(gates.climb_cells.size(), 1)


func test_the_way_a_route_runs_across_a_gate() -> void:
	var line: Array[Vector2i] = [Vector2i(4, 3), Vector2i(3, 3), Vector2i(2, 3), Vector2i(2, 4)]
	var none: Array[Vector2i] = []
	assert_eq(MapRoutes.route_dir(Vector2i(3, 3), line, none), Vector2i(-1, 0), "west")
	assert_eq(MapRoutes.route_dir(Vector2i(2, 3), line, none), Vector2i(-1, 0), "a bend takes the step onto the gate")
	assert_eq(MapRoutes.route_dir(Vector2i(4, 3), line, none), Vector2i(-1, 0), "the first cell looks ahead")
	assert_eq(MapRoutes.route_dir(Vector2i(2, 4), line, none), Vector2i(0, 1), "the last cell comes from the one before")
	assert_eq(MapRoutes.route_dir(Vector2i(3, 3), none, line), Vector2i(-1, 0), "the walk when the break line has none")
	assert_eq(MapRoutes.route_dir(Vector2i(0, 0), line, line), Vector2i(1, 0), "east when the route does not hold it")


func test_a_routes_entry_with_no_steps_key_has_no_icons() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var gates: MapGates = v.get("_gates") as MapGates
	var line: Array = [Vector2i(3, 0), Vector2i(3, 1)]
	v.show_routes([{"entrance": 1, "walk": line, "break": line, "cracks": [], "fly": false}] as Array[Dictionary])
	assert_true(gates.climb_cells.is_empty())


# The climbed dust.

func test_a_climbed_event_puffs_at_the_gate() -> void:
	var b: Battle = _arena()
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"climbed", "id": 2, "cell": Fx.ARENA_SOCKETS[0]}])
	assert_eq(_flashes(v, MapShots.Fx.PULSE, MapShots.Hue.GATE).size(), 1, "a small hop ring")
	v.advance_effects(3.0)
	assert_false(_shots(v).is_busy())


# Cost.

func test_events_of_regions_12_and_13_leave_no_nodes_behind() -> void:
	var b: Battle = _arena()
	var v: MapView = _view(b)
	v.sync(0.0)
	var nodes: int = _count(v)
	var sprites: int = v.sprite_count()
	for i: int in 30:
		v.play_events([
			{"kind": &"defeated", "id": 9, "enemy": &"popthorn", "pos": Vector2i(60000, 60000), "gold": 2, "extra": 2},
			_burst(9, &"popthorn", Vector2i(60000, 60000)),
			_hit(Vector2i(4, 2), 9, &"popthorn"),
			{"kind": &"leaked", "id": 4, "enemy": &"pickpocket", "lives": 0, "gold": 12},
			{"kind": &"held", "cell": Vector2i(4, 2), "ids": [1]},
			{"kind": &"climbed", "id": 2, "cell": Fx.ARENA_SOCKETS[0]},
			{"kind": &"fired", "cell": Vector2i(4, 2), "tower": &"dovecote", "spec": -1, "targets": [7], "at": [Vector2i(60000, 90000)]},
		])
		v.show_routes(_routes([], [Vector2i(2, 2)]))
		v.advance_effects(2.0)
	v.show_routes([])
	v.sync(0.0)
	assert_eq(_count(v), nodes, "the same nodes after thirty rounds")
	assert_eq(v.sprite_count(), sprites)
	assert_false(_shots(v).is_busy(), "every effect ended")


func test_a_storm_of_the_new_effects_stays_within_the_caps() -> void:
	var shots: MapShots = MapShots.new()
	for i: int in 300:
		shots.launch(MapShots.Look.DOVE + i % 2, Vector2.ZERO, Vector2(300.0, 100.0), i, 0.0)
		shots.add_coins(Vector2(100.0, 100.0), 0.0, 3)
		shots.add_spines(Vector2(100.0, 100.0), 0.0, 100.0)
	assert_true(shots.shots.size() <= MapShots.MAX_SHOTS)
	assert_true(shots.flashes.size() <= MapShots.MAX_FLASHES)
	shots.free()
