# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 13, Tenfords (docs/ARCHITECTURE.md 15.18 S20, 15.20 to 15.23; RULES 3.11, 5.17,
## 6.7, 7.5, 7.7, 8.5; EXPANSION2 4.5, 6.9, 6.10, 7.2, 7.3): stepping stones `S` and
## MapShape's stones code, the Gatehouse (kind guard) and its sturdy gates, the Dovecote's
## whole map, and climbing with `steps` in routes(); the Stiltwalker and Highstep. Their
## data checks, queries, events and saves. Proven on fixtures (region13_fixtures.gd): the
## real data lands with E13.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Mx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")

const GATEHOUSE: StringName = &"gatehouse"
const DOVECOTE: StringName = &"dovecote"
const SOCKET: Vector2i = Vector2i(1, 4)                # Mx.GATE_GRID's socket
const NEAR: Vector2i = Vector2i(2, 3)                  # 1.41 tiles from it
const MIDDLE: Vector2i = Vector2i(3, 4)                # 2 tiles from it
const FAR: Vector2i = Vector2i(4, 5)                   # 3.16 tiles from it
const CORNER: Vector2i = Vector2i(0, 7)                # far from every road but the base's
const NONE: Vector2i = Vector2i(-1, -1)

## Two branches from [3, 2] to [3, 6], the east one over two stepping stones; walkers take
## the west one through the socket [1, 4] while it is open. For games saved mid-wave.
const R13_GRID: Array = [
	"...1...",
	"...#...",
	".#####.",
	".#o.oS.",
	".G.o.S.",
	".#o.o#.",
	".#####.",
	"o..#..o",
	"o..#..o",
	"...B...",
]

var cat: Catalog = null


func before_each() -> void:
	cat = Mx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


func _place(b: Battle, cell: Vector2i, type: StringName, tier: int = 1, spec: int = 0) -> TowerState:
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "%s to tier %d" % [type, t])
	return b.tower_at(cell)


## A battle on `grid` with one creature of each type, spawned a tick apart, in its first
## wave, none shot at yet. Gates and towers come after unless `gate` closes the socket first.
func _start(grid: Array, types: Array, gate: bool = false, damage: bool = false) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Mx.battle(grid, [{"groups": groups}], damage, {"gates": 1 if grid.has(".G.o.#.") else 0}, cat)
	assert_not_null(b)
	if b == null:
		return null
	if gate:
		assert_eq(b.place_gate(SOCKET), Battle.DONE)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Fx.steps(b, types.size())
	b.take_events()
	assert_eq(b.enemies.size(), types.size(), "every creature is on the map")
	return b


## A walker mid-step from `from` to `to`, `progress` along it.
func _mid(b: Battle, e: EnemyState, from: Vector2i, to: Vector2i, progress: int) -> void:
	e.from_cell = from
	e.to_cell = to
	e.to_node = b.map.node_of(to)
	e.progress = progress
	e.step_dir = to - from
	b._place(e)
	e.prev_pos = e.pos
	b._bucket_ok = false


## Steps until an event of `kind` comes, at most `limit` ticks. Returns [ticks run, event],
## or [limit, {}].
func _cells(list: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	out.assign(list)
	return out


func _until(b: Battle, kind: StringName, limit: int = 800) -> Array:
	for i: int in limit:
		b.step()
		for event: Dictionary in b.take_events():
			if event["kind"] == kind:
				return [i + 1, event]
	return [limit, {}]


## A battle on Mx.GATE_GRID with one creature of each type (`gap_ms` apart) for the next
## wave, the socket closed, and a Gatehouse beside it when asked. Not started.
func _gated(types: Array, gatehouse: bool = false, damage: bool = false, gap_ms: int = 50) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * gap_ms))
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": groups}], damage, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return null
	assert_eq(b.place_gate(SOCKET), Battle.DONE)
	if gatehouse:
		_place(b, NEAR, GATEHOUSE)
	b.take_events()
	return b


# Data (15.21).

func test_the_fixture_reads_gatehouses_dovecotes_and_climbers() -> void:
	assert_not_null(cat, "the region 13 fixture loads")
	if cat == null:
		return
	assert_true(Catalog.TOWER_KINDS.has("guard"))
	var house: TowerStats = cat.tower(GATEHOUSE).stats(1, -1)
	assert_eq([cat.tower(GATEHOUSE).kind, house.sturdy_pct, house.reach, house.damage, house.whole_map, house.health],
		[&"guard", 200, 150, 0, false, 100])
	assert_eq([cat.tower(GATEHOUSE).stats(3, 0).sturdy_pct, cat.tower(GATEHOUSE).stats(6, 0).sturdy_pct,
		cat.tower(GATEHOUSE).stats(5, 1).reach], [400, 700, 400])
	var dove: TowerStats = cat.tower(DOVECOTE).stats(1, -1)
	assert_eq([cat.tower(DOVECOTE).kind, dove.whole_map, dove.reach, dove.damage, dove.reload_ms, dove.hits_air, dove.sturdy_pct],
		[&"attack", true, 0, 22, 2000, true, 0])
	assert_eq([cat.tower(DOVECOTE).stats(3, 1).targets, cat.tower(DOVECOTE).stats(6, 0).damage], [3, 225])
	var numbers: Dictionary = house.numbers()
	assert_eq([numbers["sturdy_pct"], numbers["whole_map"], numbers["reach"]], [200, false, 150])
	numbers = dove.numbers()
	assert_eq([numbers["sturdy_pct"], numbers["whole_map"], numbers["reach"]], [0, true, 0])
	assert_eq([house.copy().sturdy_pct, dove.copy().whole_map], [200, true], "copy() keeps them")
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["whole_map"], false, "absent is false")
	assert_eq([cat.enemy(&"stiltwalker").climb, cat.enemy(&"stiltwalker").break_ms], [&"over", 4000])
	assert_eq([cat.enemy(&"highstep").climb, cat.enemy(&"highstep").break_ms, cat.enemy(&"highstep").boss], [&"break", 2000, true])
	assert_eq([cat.enemy(&"gatecrasher").climb, cat.enemy(&"scamp").climb], [&"", &""], "absent")
	for id: StringName in [&"stiltwalker", &"highstep"]:
		assert_false(cat.hurts_towers(id), "%s does not hurt towers" % id)


func test_hostile_gatehouses_are_refused() -> void:
	for change: Dictionary in [{"sturdy_pct": 100}, {"sturdy_pct": 1001}, {"sturdy_pct": "200"}, {"sturdy_pct": 2.5},
			{"sturdy_pct": null}, {"reach": null}, {"hits": "ground"}, {"damage": 5}, {"reload_ms": 1000},
			{"whole_map": true}, {"health": null}]:
		assert_false(Mx.problems_with("gatehouse", 0, change).is_empty(), "a Gatehouse refuses %s" % str(change))
	assert_true(_has(Mx.problems_with("gatehouse", 0, {"whole_map": true}), "unknown key whole_map"))
	for edge: Dictionary in [{"sturdy_pct": 101}, {"sturdy_pct": 1000}, {"reach": 1}]:
		assert_true(Mx.problems_with("gatehouse", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# Only a Gatehouse holds sturdy_pct.
	assert_true(_has(Mx.problems_with("dovecote", 0, {"sturdy_pct": 200}), "unknown key sturdy_pct"))
	assert_true(_has(Mx.problems_with("firefly_jar", 0, {"sturdy_pct": 200}), "unknown key sturdy_pct"))
	var files: Array = Mx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "gatehouse":
			tower["kind"] = "wall"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_hostile_dovecotes_are_refused() -> void:
	assert_true(_has(Mx.problems_with("dovecote", 0, {"reach": 200}), "unknown key reach"), "a whole_map block has no reach")
	assert_true(_has(Mx.problems_with("dovecote", 0, {"whole_map": null}), "reach: is missing"))
	assert_true(_has(Mx.problems_with("dovecote", 0, {"whole_map": false}), "reach: is missing"))
	assert_true(_has(Mx.problems_with("dovecote", 0, {"whole_map": "yes"}), "whole_map: must be true or false"))
	assert_true(_has(Mx.problems_with("dovecote", 0, {"whole_map": 1}), "whole_map: must be true or false"))
	for change: Dictionary in [{"splash": 50}, {"pulse": true}, {"line": 50}]:
		assert_true(_has(Mx.problems_with("dovecote", 0, change), "whole_map comes without splash, pulse, line or lure_ms"),
			"refused: %s" % str(change))
	assert_false(Mx.problems_with("dovecote", 0, {"lure_ms": 500, "hits": "air"}).is_empty())
	# On every stat block or on none: tier 2 as a plain attack block.
	var mixed: PackedStringArray = Mx.problems_with("dovecote", 1, {"whole_map": null, "reach": 200})
	assert_true(_has(mixed, "whole_map is on every stat block or on none"))
	mixed = Mx.problems_with("dovecote", 9, {"whole_map": false, "reach": 200})
	assert_true(_has(mixed, "whole_map is on every stat block or on none"), "a high tier too")
	for edge: Dictionary in [{"targets": 3}, {"targets": 1}, {"hits": "ground"}]:
		assert_true(Mx.problems_with("dovecote", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# A plain attack block may say whole_map false and keep its reach.
	assert_true(Mx.problems_with("firefly_jar", 0, {"whole_map": false}).is_empty(), "whole_map false is a plain block")


func test_hostile_climbers_are_refused() -> void:
	for bad: Variant in ["up", "", 1, true, null, ["over"], "Over"]:
		if bad == null:
			continue
		assert_true(_has(Mx.creature_problems_with("stiltwalker", {"climb": bad}), "climb: must be over or break"), "refused: %s" % str(bad))
	assert_true(_has(Mx.creature_problems_with("stiltwalker", {"break_ms": null}), "climb needs break_ms"))
	assert_true(_has(Mx.creature_problems_with("stiltwalker", {"flying": true}), "only walkers climb"))
	for edge: Dictionary in [{"climb": "break"}, {"climb": "over"}, {"break_ms": 50}, {"climb": null}]:
		assert_true(Mx.creature_problems_with("stiltwalker", edge).is_empty(), "allowed: %s" % str(edge))
	# A climber breaks gates, so like a Gatecrasher it releases only flyers.
	var rel: Dictionary = {"release": {"at_pct": 50, "enemy": "scamp", "count": 2, "gap_ms": 300}}
	assert_true(_has(Mx.creature_problems_with("highstep", rel), "a gate breaker can release only flyers"))
	rel["release"]["enemy"] = "flitter"
	assert_true(Mx.creature_problems_with("highstep", rel).is_empty(), "a flyer may be released")


# Stepping stones (15.20, RULES 3.11).

func test_s_is_a_road_tile_of_stepping_stones() -> void:
	var level: LevelData = Fx.level(Mx.STONE_GRID, [{"groups": [Fx.group("scamp", 1)]}], {}, cat)
	assert_not_null(level)
	if level == null:
		return
	for cell: Vector2i in [Vector2i(3, 3), Vector2i(3, 4)]:
		assert_eq(level.kind_at(cell), LevelData.Kind.ROAD)
		assert_eq(level.feature_at(cell), LevelData.Feature.STONES)
		assert_true(level.is_road(cell))
	assert_eq(level.feature_at(Vector2i(3, 2)), LevelData.Feature.NONE)
	assert_eq(LevelData.Feature.STONES, 5, "last, so the other features keep their numbers")
	assert_true(LevelData.GRID_CHARS.contains("S") and LevelData.ROAD_CHARS.contains("S"))
	assert_true(level.sockets.is_empty() and level.spots.size() == 4, "a stone is never a socket or a spot")
	# Routing does not change: a stone is one node with the usual steps.
	var plain: Array = Mx.STONE_GRID.duplicate()
	plain[3] = "...#..."
	plain[4] = "...#..."
	var flat: LevelData = Fx.level(plain, [{"groups": [Fx.group("scamp", 1)]}], {}, cat)
	var none: Array[Vector2i] = []
	assert_eq(RoadMap.new(level).route(level.entrances[0], RoadMap.new(level).distances(none)),
		RoadMap.new(flat).route(flat.entrances[0], RoadMap.new(flat).distances(none)))
	assert_eq(LevelData.of_grid(PackedStringArray(Mx.STONE_GRID)).feature_at(Vector2i(3, 4)), LevelData.Feature.STONES)


func test_a_walker_whose_center_is_on_a_stone_moves_at_half_speed() -> void:
	var b: Battle = _start(Mx.STONE_GRID, ["test_wader", "test_stilt", "test_glider", "test_wader"])
	if b == null:
		return
	var wader: EnemyState = b.enemies[0]
	var stilt: EnemyState = b.enemies[1]
	var glider: EnemyState = b.enemies[2]
	var dry: EnemyState = b.enemies[3]
	Rx.put(b, wader, Vector2i(3, 3))
	Rx.put(b, stilt, Vector2i(3, 4))
	b._launch(glider, Sim.center(Vector2i(3, 3)))
	b._place(glider)
	Rx.put(b, dry, Vector2i(3, 1))
	var before: Array[Vector2i] = [wader.pos, stilt.pos, glider.pos, dry.pos]
	b.step()
	assert_eq(wader.pos - before[0], Vector2i(0, 500), "a walker on a stone: half of 1,000")
	assert_eq(stilt.pos - before[1], Vector2i(0, 500), "climbers too")
	assert_eq(glider.pos - before[2], Vector2i(0, 1000), "a flyer flies over")
	assert_eq(dry.pos - before[3], Vector2i(0, 1000), "off the stones, full speed")
	assert_eq([wader.slow_pct, wader.slow_ticks], [0, 0], "stones are not a slow")


func test_the_stone_counts_where_the_move_starts() -> void:
	var b: Battle = _start(Mx.STONE_GRID, ["test_wader"])
	if b == null:
		return
	var wader: EnemyState = b.enemies[0]
	# From [3, 2] to [3, 3]: the stone's edge is halfway, at progress 10,000.
	_mid(b, wader, Vector2i(3, 2), Vector2i(3, 3), 9500)
	b.step()
	assert_eq(wader.progress, 10500, "it started off the stones: a full move, across the edge")
	b.step()
	assert_eq(wader.progress, 11000, "now on a stone: half")
	# From [3, 4] off the last stone: half until its center leaves it.
	_mid(b, wader, Vector2i(3, 4), Vector2i(3, 5), 9800)
	b.step()
	assert_eq(wader.progress, 10300)
	b.step()
	assert_eq(wader.progress, 11300)


func test_stones_multiply_with_slows_and_drums_and_show_in_the_speed() -> void:
	var b: Battle = _start(Mx.STONE_GRID, ["test_wader", "test_drum"])
	if b == null:
		return
	var wader: EnemyState = b.enemies[0]
	Rx.put(b, wader, Vector2i(3, 3))
	Rx.put(b, b.enemies[1], Vector2i(3, 1))            # 2 tiles away: no drum from the next step 2(f)
	wader.drum_pct = 0                                 # as that step will find it
	assert_eq(b.enemy_numbers(wader.id)["speed"], 50, "a tile a second, halved on the stones")
	assert_eq(b.enemy_numbers(wader.id)["base_speed"], 100)
	wader.slow_pct = 50
	wader.slow_ticks = 100
	var at: Vector2i = wader.pos
	b.step()
	assert_eq(wader.pos - at, Vector2i(0, 250), "1,000 times 0.5 times 0.5")
	Rx.put(b, b.enemies[1], Vector2i(3, 2))            # 1 tile: drummed from the next step
	at = wader.pos
	b.step()
	assert_eq(wader.drum_pct, 30)
	assert_eq(wader.pos - at, Vector2i(0, 325), "1,000 times 1.3 times 0.5 times 0.5")
	assert_eq(b.enemy_numbers(wader.id)["speed"], 32, "100 times 1.3 times 0.5 times 0.5, rounded down")
	Rx.put(b, wader, Vector2i(3, 5))
	assert_eq(b.enemy_numbers(wader.id)["speed"], 65, "off the stones")


func test_stones_cost_a_walker_the_time_of_their_tiles_again() -> void:
	var plain: Array = Mx.STONE_GRID.duplicate()
	plain[3] = "...#..."
	plain[4] = "...#..."
	var leaked: Array[int] = []
	for grid: Array in [plain, Mx.STONE_GRID]:
		var b: Battle = Mx.battle(grid, [{"groups": [Fx.group("test_wader", 1)]}], false, {}, cat)
		assert_not_null(b)
		if b == null:
			return
		b.start_next_wave()
		leaked.append(_until(b, &"leaked")[0])
	assert_eq(leaked[0], 140, "7 tiles at a tile a second")
	assert_true(leaked[1] - leaked[0] >= 39 and leaked[1] - leaked[0] <= 41, "two stone tiles at half speed: %s" % str(leaked))


func test_a_map_without_stones_checks_none() -> void:
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": [Fx.group("scamp", 1)]}], false, {}, cat)
	assert_false(b._has_stones)
	var s: Battle = Mx.battle(Mx.STONE_GRID, [{"groups": [Fx.group("scamp", 1)]}], false, {}, cat)
	assert_true(s._has_stones)


func test_map_shape_checks_stone_runs_touches_and_count() -> void:
	assert_eq(MapShape.CODES, [&"tunnels", &"bridges", &"slides", &"hilltops", &"stones"] as Array[StringName], "after hilltops")
	assert_eq(MapShape.CASES[&"stones"], [&"run", &"touch", &"many"])
	assert_eq([MapShape.MAX_STONE_RUN, MapShape.MAX_STONES], [3, 8])
	assert_eq(MapShape.problems(LevelData.of_grid(PackedStringArray(Mx.STONE_GRID))), [] as Array[Dictionary])
	var rows: PackedStringArray = ["1SSS###", "......#", "......#", "......#", "......#", "......#", "......#", "......B"]
	assert_eq(MapShape.problems(LevelData.of_grid(rows)), [] as Array[Dictionary], "a run of 3 is fine")
	rows[0] = "1SSSS##"
	assert_eq(MapShape.problems(LevelData.of_grid(rows)), [{"code": &"stones", "case": &"run",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)] as Array[Vector2i]}], "a run of 4")
	var bend: PackedStringArray = ["1SS....", "..S....", "..#....", "..#....", "..#....", "..#....", "..#....", "..B...."]
	assert_eq(MapShape.problems(LevelData.of_grid(bend)), [{"code": &"stones", "case": &"run",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)] as Array[Vector2i]}], "a bent run")
	var touch: PackedStringArray = ["...1...", "...#...", "...T...", "..XS>..", "...P...", "...#...", "...#...", "...B..."]
	var found: Array[Dictionary] = []
	for entry: Dictionary in MapShape.problems(LevelData.of_grid(touch)):
		if entry["code"] == &"stones":
			found.append(entry)
	assert_eq(found, [
		{"code": &"stones", "case": &"touch", "cells": [Vector2i(3, 3), Vector2i(3, 2)] as Array[Vector2i]},
		{"code": &"stones", "case": &"touch", "cells": [Vector2i(3, 3), Vector2i(2, 3)] as Array[Vector2i]},
		{"code": &"stones", "case": &"touch", "cells": [Vector2i(3, 3), Vector2i(4, 3)] as Array[Vector2i]},
		{"code": &"stones", "case": &"touch", "cells": [Vector2i(3, 3), Vector2i(3, 4)] as Array[Vector2i]},
	] as Array[Dictionary], "a tunnel, a bridge, a slide and a stump, in reading order")
	var many: PackedStringArray = ["1SSS#SS", "......#", "SSS...#", "......#", "S.....#", "......#", "......#", "......B"]
	assert_eq(MapShape.problems(LevelData.of_grid(many)), [{"code": &"stones", "case": &"many", "cells": [] as Array[Vector2i]}],
		"9 stone tiles")
	many[4] = "......#"
	assert_eq(MapShape.problems(LevelData.of_grid(many)), [] as Array[Dictionary], "8 is the most")
	# Every case at once, in order, after a hilltop's.
	var all: PackedStringArray = ["1SSSSHH", "HHHo..#", "SSS.T.#", "...TS.#", "S.....#", "......#", "......#", "......B"]
	var codes: Array = []
	for entry: Dictionary in MapShape.problems(LevelData.of_grid(all)):
		codes.append([entry["code"], entry["case"]])
	assert_eq(codes, [[&"tunnels", &"shape"], [&"tunnels", &"shape"], [&"hilltops", &"many"], [&"hilltops", &"share"],
		[&"stones", &"run"], [&"stones", &"touch"], [&"stones", &"touch"], [&"stones", &"many"]])


# Sturdy gates (15.22, EXPANSION2 6.9).

func test_a_gate_is_sturdy_with_the_best_working_gatehouse_in_reach() -> void:
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": [Fx.group("test_post", 1)]}], true, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	assert_eq(b.place_gate(SOCKET), Battle.DONE)
	var gate: GateState = b.gates[0]
	assert_eq(gate.sturdy_pct, 100, "no Gatehouse")
	var near: TowerState = _place(b, NEAR, GATEHOUSE)
	assert_eq(gate.sturdy_pct, 200, "1.41 tiles, within 1.5")
	assert_eq(b.tower_numbers(NEAR)["sturdy_pct"], 200)
	var middle: TowerState = _place(b, MIDDLE, GATEHOUSE)
	assert_eq(gate.sturdy_pct, 200, "2 tiles is out of a tier 1 reach")
	assert_eq(b.upgrade_tower(MIDDLE), Battle.DONE)
	assert_eq(gate.sturdy_pct, 250, "tier 2 reaches 2.0, and the best counts")
	assert_eq(b.upgrade_tower(MIDDLE, 0), Battle.DONE)
	assert_eq(gate.sturdy_pct, 400, "Stone Gatehouse")
	assert_eq(b.sell_tower(MIDDLE), Battle.DONE)
	assert_eq(gate.sturdy_pct, 200, "sold: the next best")
	assert_eq(b.remove_gate(SOCKET), Battle.DONE)
	assert_eq(b.place_gate(SOCKET), Battle.DONE)
	assert_eq(b.gates[0].sturdy_pct, 200, "a gate placed again is worked out")
	gate = b.gates[0]
	_place(b, FAR, GATEHOUSE, 3, 1)
	assert_eq(gate.sturdy_pct, 300, "a Barbican reaches 3.5")
	assert_eq(b.start_next_wave(), Battle.DONE)
	Fx.steps(b, 2)
	b._hurt(b.tower_at(FAR), b.enemies[0], 1000)
	assert_eq(gate.sturdy_pct, 200, "a knocked out Gatehouse counts for nothing, at once")
	b._hurt(near, b.enemies[0], 1000)
	assert_eq(gate.sturdy_pct, 100)
	assert_eq(middle.cell, MIDDLE)


func test_a_hilltop_and_a_card_reach_count_for_a_gatehouse() -> void:
	var hill: Array = Mx.GATE_GRID.duplicate()
	hill[4] = ".G.H.#."
	var b: Battle = Mx.battle(hill, [{"groups": [Fx.group("test_post", 1)]}], false, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	b.place_gate(SOCKET)
	_place(b, MIDDLE, GATEHOUSE)
	assert_eq(b.tower_numbers(MIDDLE)["reach"], 200, "1.5 and a hilltop's 0.5")
	assert_eq(b.gates[0].sturdy_pct, 200, "2 tiles, within 2.0")
	var plain: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": [Fx.group("test_post", 1)]}], false, {"gates": 1}, cat)
	plain.place_gate(SOCKET)
	_place(plain, MIDDLE, GATEHOUSE)
	assert_eq(plain.gates[0].sturdy_pct, 100)
	var card: Array[Dictionary] = [{"type": "tower_add", "tower": "gatehouse", "stat": "reach", "amount": 100}]
	assert_eq(plain.add_effects(card, false), Battle.DONE)
	assert_eq(plain.gates[0].sturdy_pct, 200, "a card's reach is worked out at once")


func test_a_sturdy_gate_breaks_slower_and_slows_still_count() -> void:
	var b: Battle = _gated(["gatecrasher"], true)
	if b == null:
		return
	b.start_next_wave()
	var started: Array = _until(b, &"break_started")
	assert_eq(started[1].get("cell", NONE), SOCKET)
	var e: EnemyState = b.enemy_with_id(0)
	assert_eq(e.breaking, 400000)
	b.step()
	assert_eq(e.breaking, 400000 - 2500, "half the usual rate at 200")
	e.slow_pct = 50
	e.slow_ticks = 100
	b.step()
	assert_eq(e.breaking, 400000 - 2500 - 1250, "a slow still counts")
	e.slow_pct = 0
	e.slow_ticks = 0
	assert_eq(b.sell_tower(NEAR), Battle.DONE)
	assert_eq(b.gates[0].sturdy_pct, 100)
	b.step()
	assert_eq(e.breaking, 400000 - 3750 - 5000, "sold mid-break: the usual rate at once, the time so far kept")


func test_a_breaker_takes_the_gatehouses_times_as_long() -> void:
	for pair: Array in [[false, 80], [true, 160]]:
		var b: Battle = _gated(["gatecrasher"], pair[0])
		if b == null:
			return
		b.start_next_wave()
		_until(b, &"break_started")
		var broke: Array = _until(b, &"gate_broken")
		assert_eq(broke[0], pair[1], "4.0 s, times 2 beside a Gatehouse")
		assert_true(b.gates[0].broken)


# Climbers (15.22, EXPANSION2 7.2).

func test_a_climber_walks_over_a_closed_gate_at_its_usual_speed() -> void:
	var b: Battle = _gated(["test_stilt", "test_wader"], false, false, 0)
	if b == null:
		return
	b.start_next_wave()
	var stilt_id: int = 0
	var climbs: Array[Dictionary] = []
	var leaks: Dictionary = {}
	var kinds: Dictionary = {}
	var on_gate: bool = false
	for i: int in 400:
		b.step()
		var stilt: EnemyState = b.enemy_with_id(stilt_id)
		if stilt != null and stilt.to_cell == SOCKET and stilt.progress < Sim.UNIT:
			on_gate = true
		for event: Dictionary in b.take_events():
			kinds[event["kind"]] = true
			if event["kind"] == &"climbed":
				climbs.append(event)
				assert_eq([stilt.from_cell, stilt.to_cell, stilt.progress], [Vector2i(1, 3), SOCKET, 1000],
					"it stepped onto the gate this tick")
			if event["kind"] == &"leaked":
				leaks[event["id"]] = i
		if b.phase != Battle.Phase.WAVE:
			break
	assert_eq(climbs, [{"kind": &"climbed", "id": stilt_id, "cell": SOCKET}] as Array[Dictionary])
	assert_true(on_gate, "it walked through the gate's cell")
	assert_false(kinds.has(&"break_started") or kinds.has(&"gate_broken"), "a Stiltwalker never breaks a gate")
	assert_eq(b.closed_cells(), [SOCKET] as Array[Vector2i], "the gate stays closed for everyone else")
	assert_false(b.gates[0].broken)
	assert_eq(leaks.size(), 2)
	assert_eq(leaks.get(0, -1), leaks.get(1, -2), "the same length east and west, at the same speed: no time lost")


func test_a_climber_breaks_a_sturdy_gate_instead() -> void:
	var b: Battle = _gated(["test_stilt"], true)
	if b == null:
		return
	b.start_next_wave()
	var started: Array = _until(b, &"break_started")
	assert_eq(started[1], {"kind": &"break_started", "id": 0, "cell": SOCKET})
	assert_eq(b.enemy_with_id(0).breaking, 400000, "a Stiltwalker's 4.0 s")
	var kinds: Dictionary = {}
	var ticks: int = 0
	for i: int in 400:
		b.step()
		ticks += 1
		var done: bool = false
		for event: Dictionary in b.take_events():
			kinds[event["kind"]] = true
			done = done or event["kind"] == &"gate_broken"
		if done:
			break
	assert_eq(ticks, 160, "4.0 s times 2")
	assert_false(kinds.has(&"climbed"), "no climbing over a sturdy gate")


func test_a_climber_breaking_a_gate_that_stops_being_sturdy_climbs_it() -> void:
	var b: Battle = _gated(["test_stilt"], true, true)
	if b == null:
		return
	b.start_next_wave()
	_until(b, &"break_started")
	Fx.steps(b, 10)
	var stilt: EnemyState = b.enemy_with_id(0)
	assert_eq(stilt.breaking, 400000 - 25000)
	b._hurt(b.tower_at(NEAR), stilt, 1000)             # knocked out: no longer sturdy
	b.take_events()
	b.step()
	var events: Array[Dictionary] = b.take_events()
	assert_eq(Fx.events_of(events, &"climbed"), [{"kind": &"climbed", "id": 0, "cell": SOCKET}] as Array[Dictionary])
	assert_eq(stilt.breaking, 0)
	assert_eq([stilt.to_cell, stilt.progress], [SOCKET, 1000], "it climbs in the same tick, at its usual speed")
	assert_false(b.gates[0].broken, "and the gate stays closed")


func test_highstep_breaks_each_gate_as_it_leaves_its_center() -> void:
	var groups: Array = [Fx.group("test_step", 1), Fx.group("test_wader", 1, 7000)]
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": groups}], false, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	b.place_gate(SOCKET)
	b.start_next_wave()
	var climbed: Array = _until(b, &"climbed")
	assert_eq(climbed[1], {"kind": &"climbed", "id": 0, "cell": SOCKET})
	assert_eq(b.closed_cells(), [SOCKET] as Array[Vector2i], "closed while it stands on it")
	var broke: Array = _until(b, &"gate_broken")
	assert_eq(broke[1], {"kind": &"gate_broken", "cell": SOCKET, "sturdy": false})
	assert_true(broke[0] >= 20 and broke[0] <= 21, "a tile on, as it leaves the center: %d" % broke[0])
	var step: EnemyState = b.enemy_with_id(0)
	assert_eq(step.from_cell, SOCKET, "it has just stepped off")
	assert_true(b.gates[0].broken)
	assert_eq(b.closed_cells(), [] as Array[Vector2i])
	# The wader behind it decides at [3, 2] after the break, so it follows west.
	var west: bool = false
	for i: int in 400:
		b.step()
		var wader: EnemyState = b.enemy_with_id(1)
		if wader != null and wader.to_cell == SOCKET:
			west = true
		if b.phase != Battle.Phase.WAVE:
			break
	assert_true(west, "the walkers behind follow through")


func test_highstep_breaks_a_sturdy_gate_in_two_seconds_times_the_gatehouse() -> void:
	var b: Battle = _gated(["highstep"], true)
	if b == null:
		return
	b.start_next_wave()
	var started: Array = _until(b, &"break_started", 2000)
	assert_eq(started[1].get("cell", NONE), SOCKET)
	var broke: Array = _until(b, &"gate_broken")
	assert_eq(broke[0], 80, "2.0 s times 2")
	assert_eq(broke[1], {"kind": &"gate_broken", "cell": SOCKET, "sturdy": true}, "a sturdy gate breaks as one (S23)")


func test_routes_show_climbs_and_cracks() -> void:
	var cases: Array = [
		[["test_stilt"], false, [], [SOCKET]],
		[["test_stilt"], true, [SOCKET], []],
		[["test_step"], false, [SOCKET], []],
		[["highstep"], true, [SOCKET], []],
		[["test_stilt", "gatecrasher"], false, [SOCKET], []],
		[["gatecrasher"], false, [SOCKET], []],
	]
	for item: Array in cases:
		var b: Battle = _gated(item[0], item[1])
		if b == null:
			return
		var line: Dictionary = b.routes(b.closed_cells())[0]
		var label: String = "%s, Gatehouse %s" % [str(item[0]), str(item[1])]
		assert_true((line["break"] as Array).has(SOCKET), "%s: the dashed line runs west" % label)
		assert_eq(line["cracks"], _cells(item[2]), "%s: cracks" % label)
		assert_eq(line["steps"], _cells(item[3]), "%s: steps" % label)
	var walkers: Battle = _gated(["test_wader"])
	var plain: Dictionary = walkers.routes(walkers.closed_cells())[0]
	assert_eq([plain["break"], plain["cracks"], plain["steps"]], [[] as Array[Vector2i], [] as Array[Vector2i], [] as Array[Vector2i]])
	# A socket with no gate yet, as the drag preview asks; sturdy is read from the towers now.
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": [Fx.group("test_stilt", 1)]}], false, {"gates": 1}, cat)
	assert_eq(b.routes([SOCKET] as Array[Vector2i])[0]["steps"], [SOCKET] as Array[Vector2i])
	assert_eq(b.routes([] as Array[Vector2i])[0]["steps"], [] as Array[Vector2i])
	_place(b, NEAR, GATEHOUSE)
	assert_eq(b.routes([SOCKET] as Array[Vector2i])[0]["cracks"], [SOCKET] as Array[Vector2i])
	assert_eq(b.routes([SOCKET] as Array[Vector2i])[0]["steps"], [] as Array[Vector2i])


# The whole map (15.22, EXPANSION2 6.10).

func test_a_dovecote_reaches_the_whole_map() -> void:
	var b: Battle = _start(Mx.GATE_GRID, ["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(3, 0))                    # 7.6 tiles from the corner
	var dove: TowerState = _place(b, CORNER, DOVECOTE)
	var sling: TowerState = _place(b, Vector2i(6, 7), &"sling_post")
	var road: int = 0
	for r: int in b.level.rows:
		for c: int in Sim.MAP_COLUMNS:
			road += 1 if b.level.is_road(Vector2i(c, r)) else 0
	assert_eq(dove.near_cells.size(), road, "every road cell is near it")
	var numbers: Dictionary = b.tower_numbers(CORNER)
	assert_eq([numbers["whole_map"], numbers["reach"]], [true, 0])
	b.step()
	var fired: Array[Dictionary] = Fx.events_of(b.take_events(), &"fired")
	assert_eq(fired.size(), 1, "only the Dovecote can reach it")
	assert_eq([fired[0]["cell"], fired[0]["tower"], fired[0]["targets"]], [CORNER, DOVECOTE, [post.id]])
	assert_eq(post.health, post.max_health - 22)
	assert_eq(sling.reload, 0, "the Sling Post waits")


func test_a_dove_flock_picks_three_anywhere_and_a_hilltop_adds_nothing() -> void:
	var hill: Array = Mx.GATE_GRID.duplicate()
	hill[7] = "H..B..o"
	var b: Battle = Mx.battle(hill, [{"groups": [Fx.group("test_post", 3, 0, 50)]}], false, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 3)
	b.take_events()
	Rx.put(b, b.enemies[0], Vector2i(3, 0))
	Rx.put(b, b.enemies[1], Vector2i(5, 3))
	Rx.put(b, b.enemies[2], Vector2i(1, 6))
	var dove: TowerState = _place(b, CORNER, DOVECOTE, 3, 1)
	assert_eq(dove.stats.reach, 0, "a hilltop gives a whole map tower nothing")
	b.step()
	var fired: Array[Dictionary] = Fx.events_of(b.take_events(), &"fired")
	assert_eq(fired.size(), 1)
	assert_eq((fired[0]["targets"] as Array).size(), 3)


func test_a_cloak_still_limits_a_dovecote() -> void:
	var b: Battle = _start(Mx.GATE_GRID, ["leafcloak"])
	if b == null:
		return
	var cloak: EnemyState = b.enemies[0]
	Rx.put(b, cloak, Vector2i(3, 1))
	var dove: TowerState = _place(b, CORNER, DOVECOTE)
	b.step()
	assert_eq(Fx.events_of(b.take_events(), &"fired").size(), 0, "too far to aim at a Leafcloak")
	assert_eq(dove.reload, 0)
	Rx.put(b, cloak, Vector2i(1, 6))                   # 1.41 tiles: within its cloak of 2.0
	b.step()
	assert_eq(Fx.events_of(b.take_events(), &"fired").size(), 1)


func test_a_gatehouse_takes_no_aim_or_boost_and_a_dovecote_takes_both() -> void:
	var b: Battle = Mx.battle(Mx.GATE_GRID, [{"groups": [Fx.group("test_post", 1)]}], false, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	var house: TowerState = _place(b, NEAR, GATEHOUSE)
	var dove: TowerState = _place(b, FAR, DOVECOTE)
	var bakery: TowerState = _place(b, MIDDLE, &"bakery")
	assert_eq(b.set_aim(NEAR, TowerState.Aim.LAST), &"no_aim")
	assert_eq(b.set_aim(FAR, TowerState.Aim.STRONG), Battle.DONE)
	assert_eq([house.got_pct, dove.got_pct > 0, bakery.boosting], [0, true, 1], "a Bakery boosts the Dovecote only")


# Saves (15.23).

## A battle whose Stiltwalker stands on the closed gate's cell, or has just stepped off it.
func _climbing(off: bool) -> Battle:
	var b: Battle = _gated(["test_stilt", "test_wader"], false)
	if b == null:
		return null
	b.start_next_wave()
	for i: int in 400:
		b.step()
		var stilt: EnemyState = b.enemy_with_id(0)
		if stilt == null:
			break
		var cell: Vector2i = stilt.from_cell if off else stilt.to_cell
		if cell == SOCKET and stilt.progress > 0 and stilt.progress < Sim.UNIT:
			b.take_events()
			return b
	fail("the Stiltwalker never stood on the gate")
	return null


func test_a_climber_on_a_gate_saves_and_plays_on_equal() -> void:
	for off: bool in [false, true]:
		var b: Battle = _climbing(off)
		if b == null:
			return
		var copy: Battle = Fx.restored(b)
		assert_not_null(copy, "a climber %s the gate loads" % ("stepping off" if off else "on"))
		if copy == null:
			return
		assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
		var plain: Array = []
		var resumed: Array = []
		for i: int in 300:
			b.step()
			copy.step()
			plain.append_array(b.take_events())
			resumed.append_array(copy.take_events())
		assert_eq(resumed, plain)
		assert_eq(Fx.snapshot(copy), Fx.snapshot(b))


func test_hostile_climbing_saves_are_refused() -> void:
	var on: Battle = _climbing(false)
	var off: Battle = _climbing(true)
	if on == null or off == null:
		return
	var on_data: Dictionary = JSON.parse_string(JSON.stringify(on.to_data()))
	var off_data: Dictionary = JSON.parse_string(JSON.stringify(off.to_data()))
	assert_not_null(Battle.from_data(on_data, cat))
	assert_not_null(Battle.from_data(off_data, cat))
	# Only a climber stands on a closed gate; only an over climber steps off one.
	for row: Array in [[true, "test_wader", false], [true, "test_step", true], [false, "test_wader", false],
			[false, "test_step", false], [false, "test_stilt", true], [true, "gatecrasher", false]]:
		var item: Dictionary = (on_data if row[0] else off_data).duplicate(true)
		(item["enemies"][0] as Dictionary)["type"] = row[1]
		var loaded: Battle = Battle.from_data(item, cat)
		assert_eq(loaded != null, row[2], "%s %s the gate" % [row[1], "on" if row[0] else "stepping off"])
	# Standing still on a gate is not a step play makes.
	var still: Dictionary = on_data.duplicate(true)
	(still["enemies"][0] as Dictionary)["from"] = DataCheck.cell_data(SOCKET)
	(still["enemies"][0] as Dictionary)["progress"] = Sim.UNIT
	assert_null(Battle.from_data(still, cat), "from and to on the gate")
	# Sturdy is worked out, never saved.
	var sturdy: Dictionary = on_data.duplicate(true)
	(sturdy["gates"][0] as Dictionary)["sturdy_pct"] = 200
	assert_null(Battle.from_data(sturdy, cat), "a gate holds no sturdy_pct")


func test_sturdy_gates_are_worked_out_on_load() -> void:
	var b: Battle = _gated(["gatecrasher"], true)
	if b == null:
		return
	b.start_next_wave()
	_until(b, &"break_started")
	Fx.steps(b, 5)
	b.take_events()
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var keys: Array = (data["gates"][0] as Dictionary).keys()
	keys.sort()
	assert_eq(keys, ["broken", "cell", "fixed"], "the gate saves as before")
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(copy.gates[0].sturdy_pct, 200)
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	Fx.steps(b, 200)
	Fx.steps(copy, 200)
	assert_eq(copy.take_events(), b.take_events())
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))


## Region 13's towers and creatures on R13_GRID: a Dove Flock, Sling Posts and a catapult;
## Stiltwalkers climbing the gate in wave 1 while Scamps wade over the stones, and in wave 2,
## with a Gatehouse beside the gate, Stiltwalkers and Highstep breaking it.
func _region13_battle() -> Battle:
	var files: Array = Mx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "highstep":
			item.merge({"health": 400, "lives": 1}, true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"groups": [Fx.group("stiltwalker", 4, 0, 1500), Fx.group("scamp", 6, 500, 700)]},
		{"groups": [Fx.group("highstep", 1), Fx.group("stiltwalker", 3, 400, 1200), Fx.group("scamp", 4, 300, 900)]},
	]
	var b: Battle = Mx.battle(R13_GRID, waves, false, {"gates": 1}, stats)
	assert_not_null(b)
	if b == null:
		return null
	assert_eq(b.place_gate(SOCKET), Battle.DONE)
	_place(b, Vector2i(0, 8), DOVECOTE, 3, 1)
	_place(b, Vector2i(4, 3), &"sling_post", 2)
	_place(b, Vector2i(4, 5), &"pumpkin_catapult", 2)
	_place(b, Vector2i(3, 4), &"sling_post")
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region13_battle()
	if b == null:
		return
	b.start_next_wave()
	var saved: bool = false
	for i: int in 600:
		b.step()
		b.take_events()
		for e: EnemyState in b.enemies:
			if e.climb != &"" and (e.to_cell == SOCKET or e.from_cell == SOCKET) and e.progress < Sim.UNIT:
				saved = true
		if saved:
			break
	assert_true(saved, "saved with a Stiltwalker on the gate")
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the copy is the same game")
	var plain: Array = []
	var resumed: Array = []
	var kinds: Dictionary = {}
	for i: int in 4000:
		if b.phase == Battle.Phase.BUILD and b.waves_started < b.wave_count():
			if b.tower_at(NEAR) == null:
				_place(b, NEAR, GATEHOUSE)
				_place(copy, NEAR, GATEHOUSE)
			b.start_next_wave()
			copy.start_next_wave()
		if b.phase != Battle.Phase.WAVE:
			break
		b.step()
		copy.step()
		var one: Array[Dictionary] = b.take_events()
		plain.append_array(one)
		resumed.append_array(copy.take_events())
		for event: Dictionary in one:
			kinds[event["kind"]] = true
	assert_eq(resumed, plain, "the same events")
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the same state at the end")
	for kind: StringName in [&"climbed", &"break_started", &"gate_broken", &"fired", &"defeated", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region13_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 3000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])
