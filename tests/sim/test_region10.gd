# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 10, Saltwind Heights (docs/ARCHITECTURE.md 15.18 S17, 15.20 to 15.23; RULES 3.10,
## 5.17, 6.7, 8.9; EXPANSION2 4.4, 6.3, 6.4, 7.2, 7.3): hilltops `H` and their reach, the
## Lighthouse's build up with and without a keep, kind `decoy` with decoys first and thorns,
## and cloaks; the Lobber and Cragback on S14's tower attacks. Their data checks, events,
## queries and saves. Proven on fixtures (region10_fixtures.gd): the real data lands with
## E10.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")

const LAMP: StringName = &"lighthouse"
const HOUSE: StringName = &"gingerbread_house"
const LAMP_CELL: Vector2i = Vector2i(3, 1)             # on Rx.ROW_GRID, beside the road in row 2
const HILL: Vector2i = Vector2i(3, 0)                  # a hilltop on Hx.HILL_GRID, a plain spot on Rx.ROW_GRID

var cat: Catalog = null


func before_each() -> void:
	cat = Hx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## A battle in its first wave with still creatures of these types (one each, in order),
## none shot at yet. No tower damage unless asked.
func _crowd(types: Array, damage: bool = false, grid: Array = Rx.ROW_GRID) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Hx.battle(grid, [{"groups": groups}], damage, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	assert_eq(b.start_next_wave(), Battle.DONE)
	Fx.steps(b, types.size())
	b.take_events()
	assert_eq(b.enemies.size(), types.size(), "every creature is on the map")
	return b


func _place(b: Battle, cell: Vector2i, type: StringName, tier: int = 1, spec: int = 0) -> TowerState:
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "%s to tier %d" % [type, t])
	return b.tower_at(cell)


## The tower fires now: its timer is set to ready and the towers step runs once.
func _fire(b: Battle, tower: TowerState) -> Array[Dictionary]:
	tower.reload = 0
	b._tower_step()
	return b.take_events()


## How much health a creature lost in one shot of the tower.
func _hit_for(b: Battle, tower: TowerState, enemy: EnemyState) -> int:
	var before: int = enemy.health
	_fire(b, tower)
	return before - enemy.health


# Data (15.21).

func test_the_fixture_reads_build_ups_decoys_and_cloaks() -> void:
	assert_not_null(cat, "the region 10 fixture loads")
	if cat == null:
		return
	var lamp: TowerStats = cat.tower(LAMP).stats(1, -1)
	assert_eq([lamp.build_step, lamp.build_max, lamp.build_keep_ms, lamp.damage, lamp.reach, lamp.targets], [1, 7, 0, 3, 300, 1])
	assert_eq(cat.tower(LAMP).stats(3, 1).build_keep_ms, 2000, "the Sweeping Lamp keeps its build up")
	assert_eq(cat.tower(LAMP).stats(3, 0).build_keep_ms, 0, "build_keep_ms may belong to one path")
	assert_eq(cat.tower(LAMP).stats(6, 0).build_max, 67)
	var house: TowerType = cat.tower(HOUSE)
	assert_eq(house.kind, &"decoy")
	assert_eq(house.top_tier(), 6)
	var tier1: TowerStats = house.stats(1, -1)
	assert_eq([tier1.health, tier1.thorns, tier1.reach, tier1.damage, tier1.reload_ms, tier1.hits_ground, tier1.hits_air],
		[300, 0, 0, 0, 0, false, false])
	assert_eq([house.stats(3, 0).health, house.stats(3, 0).thorns], [800, 0])
	assert_eq([house.stats(3, 1).health, house.stats(3, 1).thorns], [450, 20])
	assert_eq(house.stats(6, 1).thorns, 50)
	var numbers: Dictionary = lamp.numbers()
	assert_eq([numbers["build_step"], numbers["build_max"], numbers["build_keep_ms"], numbers["thorns"]], [1, 7, 0, 0])
	numbers = house.stats(3, 1).numbers()
	assert_eq([numbers["build_step"], numbers["build_max"], numbers["build_keep_ms"], numbers["thorns"], numbers["max_health"]],
		[0, 0, 0, 20, 450])
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["build_max"], 0, "absent is 0")
	var copy: TowerStats = cat.tower(LAMP).stats(3, 1).copy()
	assert_eq([copy.build_step, copy.build_max, copy.build_keep_ms], [1, 15, 2000], "copy() keeps them")
	assert_eq(house.stats(3, 1).copy().thorns, 20)
	assert_eq(cat.enemy(&"leafcloak").cloak, 200)
	assert_eq(cat.enemy(&"cragback").cloak, 250)
	assert_eq(cat.enemy(&"gnawler").cloak, 0, "absent is 0")


func test_hostile_build_ups_are_refused() -> void:
	var cases: Array = [
		{"build_step": 0}, {"build_step": 100001}, {"build_step": 1.5}, {"build_step": "1"}, {"build_max": 0},
		{"build_max": 100001}, {"build_step": null}, {"build_max": null}, {"build_keep_ms": 25}, {"build_keep_ms": 75},
		{"build_keep_ms": 60050}, {"splash": 50}, {"targets": 2}, {"pulse": true}, {"line": 80},
		{"lure_ms": 1000, "hits": "air"}, {"jumps": 2, "jump_reach": 150},
	]
	for change: Dictionary in cases:
		assert_false(Hx.problems_with("lighthouse", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Hx.problems_with("lighthouse", 0, {"build_max": null}), "build_step and build_max come together"))
	assert_true(_has(Hx.problems_with("lighthouse", 0, {"build_step": null, "build_max": null}),
		"build_step is on every stat block or on none"), "the build up is part of the way of attacking")
	assert_true(_has(Hx.problems_with("lighthouse", 9, {"build_step": null, "build_max": null, "build_keep_ms": null}),
		"build_step is on every stat block or on none"), "tiers 4 to 6 too")
	assert_true(_has(Hx.problems_with("lighthouse", 0, {"splash": 50}), "build_step comes with one target"))
	assert_true(_has(Hx.problems_with("lighthouse", 0, {"jumps": 2, "jump_reach": 150}), "at most one of jumps and build_step"))
	var files: Array = Hx.stats_files()
	Rx._change(files, "lighthouse", 0, {"build_step": null, "build_max": null, "build_keep_ms": 2000})
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "build_keep_ms comes only with build_step"))
	for edge: Dictionary in [{"build_step": 1, "build_max": 1}, {"build_step": 100000, "build_max": 100000},
			{"build_keep_ms": 50}, {"build_keep_ms": 60000}, {"targets": 1}, {"splash": 0}]:
		assert_true(Hx.problems_with("lighthouse", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# Only attack blocks hold a build up.
	assert_true(_has(Hx.problems_with("tinkers_shed", 0, {"build_step": 1, "build_max": 5}), "unknown key build_step"))
	assert_true(_has(Hx.problems_with("gingerbread_house", 0, {"build_step": 1, "build_max": 5}), "unknown key build_step"))


func test_hostile_decoys_are_refused() -> void:
	var cases: Array = [
		{"health": null}, {"reach": 100}, {"damage": 3}, {"hits": "ground"}, {"reload_ms": 500}, {"thorns": 0},
		{"thorns": 100001}, {"thorns": "5"}, {"thorns": 2.5}, {"health": 0}, {"cost": 95},
	]
	for change: Dictionary in cases:
		assert_false(Hx.problems_with("gingerbread_house", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Hx.problems_with("gingerbread_house", 0, {"health": null}), "health: is missing"), "a decoy has health")
	assert_true(_has(Hx.problems_with("gingerbread_house", 0, {"reach": 100}), "unknown key reach"), "a decoy has no reach")
	for edge: Dictionary in [{"thorns": 1}, {"thorns": 100000}, {"health": 100000}]:
		assert_true(Hx.problems_with("gingerbread_house", 0, edge).is_empty(), "allowed: %s" % str(edge))
	assert_true(_has(Hx.problems_with("lighthouse", 0, {"thorns": 5}), "unknown key thorns"), "only a decoy has thorns")
	var files: Array = Hx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "gingerbread_house":
			tower["kind"] = "wall"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_hostile_cloaks_are_refused() -> void:
	for bad: Variant in [0, 1001, -5, 1.5, "200", true]:
		assert_false(Hx.creature_problems_with("leafcloak", {"cloak": bad}).is_empty(), "cloak %s refused" % str(bad))
	for good: Variant in [1, 1000, null]:
		assert_true(Hx.creature_problems_with("leafcloak", {"cloak": good}).is_empty(), "cloak %s allowed" % str(good))


func test_the_creatures_of_region_10() -> void:
	assert_eq(cat.enemy(&"lobber").tower_attack, {"damage": 8, "reach": 250, "every_ms": 3000, "pick": &"nearest"})
	assert_eq(cat.enemy(&"cragback").tower_attack, {"damage": 25, "reach": 300, "every_ms": 4000, "pick": &"nearest"})
	assert_true(cat.hurts_towers(&"lobber"))
	assert_true(cat.hurts_towers(&"cragback"))
	assert_false(cat.hurts_towers(&"leafcloak"), "the Leafcloak only hides from far towers")


# Hilltops (15.20).

func test_h_is_a_build_spot_on_a_hilltop() -> void:
	var level: LevelData = Fx.level(Hx.HILL_GRID, [{"groups": [Fx.group("scamp", 1)]}], {}, cat)
	assert_not_null(level)
	if level == null:
		return
	assert_eq(level.spots.size(), 14, "a hilltop is a spot")
	assert_true(level.spots.has(Vector2i(3, 0)) and level.spots.has(Vector2i(3, 3)))
	assert_eq(level.hilltops, [Vector2i(3, 0), Vector2i(3, 3)] as Array[Vector2i], "in cell order")
	assert_eq(level.kind_at(HILL), LevelData.Kind.SPOT)
	assert_true(level.is_hilltop(HILL))
	for cell: Vector2i in [Vector2i(1, 0), Vector2i(0, 0), Vector2i(-1, 0), Vector2i(3, -1), Vector2i(7, 0), Vector2i(3, 8)]:
		assert_false(level.is_hilltop(cell), "%s" % cell)
	assert_false(level.is_road(HILL))
	assert_eq(level.feature_at(HILL), LevelData.Feature.NONE, "a hilltop is not a map feature")
	var again: LevelData = LevelData.from_data(JSON.parse_string(JSON.stringify(level.to_data())), cat)
	assert_eq(again.hilltops, level.hilltops, "to_data keeps them in the grid")
	assert_eq(LevelData.of_grid(PackedStringArray(Hx.HILL_GRID)).hilltops, level.hilltops, "of_grid finds them too")
	assert_true(LevelData.GRID_CHARS.contains("H"))
	assert_false(LevelData.ROAD_CHARS.contains("H"), "routing does not change")


func test_max_spots_counts_hilltops() -> void:
	var rows: Array = ["1oooooo", "#oooooo", "#oooooo", "#oooooo", "#oooooo", "#HHH...", "#......", "B......"]
	var data: Dictionary = Fx.level_data(rows, [{"groups": [Fx.group("scamp", 1)]}])
	assert_true(_has(LevelData.check(data, cat), "holds more than 32 build spots"), "30 spots and 3 hilltops")
	data["grid"][5] = "#......"
	assert_false(_has(LevelData.check(data, cat), "build spots"), "30 spots")


func test_map_shape_counts_hilltops() -> void:
	assert_eq(MapShape.CODES.slice(0, 4), [&"tunnels", &"bridges", &"slides", &"hilltops"] as Array[StringName], "after slides")
	assert_eq(MapShape.CASES[&"hilltops"], [&"many", &"share"])
	assert_eq(MapShape.MAX_HILLTOPS, 4)
	assert_eq(MapShape.problems(LevelData.of_grid(PackedStringArray(Hx.HILL_GRID))), [] as Array[Dictionary])
	var many: PackedStringArray = ["1HHHHHo", "#oooooo", "#oooooo", "#oooooo", "#......", "#......", "#......", "B......"]
	assert_eq(MapShape.problems(LevelData.of_grid(many)), [{"code": &"hilltops", "case": &"many", "cells": [] as Array[Vector2i]}],
		"5 hilltops among 24 spots")
	many[0] = "1HHHHoo"
	assert_eq(MapShape.problems(LevelData.of_grid(many)), [] as Array[Dictionary], "4 is the most")
	var share: PackedStringArray = ["1HHo...", "#o.....", "#......", "#......", "#......", "#......", "#......", "B......"]
	assert_eq(MapShape.problems(LevelData.of_grid(share)), [{"code": &"hilltops", "case": &"share", "cells": [] as Array[Vector2i]}],
		"2 hilltops among 4 spots")
	share[0] = "1Hoo..."
	assert_eq(MapShape.problems(LevelData.of_grid(share)), [] as Array[Dictionary], "a quarter is allowed")
	# Both cases, and after a slide's problem.
	var both: PackedStringArray = ["1HHHHHH", "#^.....", "#......", "#......", "#......", "#......", "#......", "B......"]
	var found: Array[Dictionary] = MapShape.problems(LevelData.of_grid(both))
	var codes: Array = []
	for entry: Dictionary in found:
		codes.append([entry["code"], entry["case"]])
	assert_eq(codes, [[&"slides", &"target"], [&"slides", &"run"], [&"hilltops", &"many"], [&"hilltops", &"share"]])


func test_a_tower_on_a_hilltop_reaches_half_a_tile_further() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Fx.group("test_post", 1)]}], false, {}, cat)
	if b == null:
		return
	var hill: TowerState = _place(b, HILL, LAMP)
	var plain: TowerState = _place(b, Vector2i(5, 0), LAMP)
	assert_eq([hill.stats.reach, plain.stats.reach], [350, 300])
	assert_eq(cat.tower(LAMP).stats(1, -1).reach, 300, "the catalog's block is not changed")
	assert_eq(b.tower_numbers(HILL)["reach"], 350, "the panel shows the reach it has there")
	var options: Dictionary = {}
	for option: Dictionary in b.build_options(Vector2i(3, 3)):
		options[option["tower"]] = option["numbers"]
	assert_eq(options[LAMP]["reach"], 350, "an empty hilltop's build sheet counts it")
	assert_eq(options[HOUSE]["reach"], 0, "a Gingerbread House has no reach, so the hilltop gives it nothing")
	for option: Dictionary in b.build_options(Vector2i(1, 3)):
		if option["tower"] == LAMP:
			assert_eq(option["numbers"]["reach"], 300, "a plain spot")
	var up: Array[Dictionary] = b.upgrade_options(HILL)
	assert_eq([up[0]["before"]["reach"], up[0]["after"]["reach"]], [350, 400])
	for tier: int in range(2, 7):
		assert_eq(b.upgrade_tower(HILL, 1 if tier == 3 else -1), Battle.DONE)
		assert_eq(hill.stats.reach, Fx.stats(cat, LAMP, tier, -1 if tier < 3 else 1).reach + Battle.HILLTOP_REACH, "tier %d" % tier)
	var house: TowerState = _place(b, Vector2i(3, 3), HOUSE)
	assert_eq(house.stats.reach, 0)
	# A plain spot in the same place reaches fewer road cells.
	var flat: Battle = Hx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], false, {}, cat)
	var low: TowerState = _place(flat, HILL, LAMP)
	var high: TowerState = hill
	assert_eq(low.stats.reach, 300)
	for cell: int in low.near_cells:
		assert_true(high.near_cells.has(cell), "the hilltop's ring holds every cell of the plain one")
	# (On this road both rings hold every road cell; the next test shows the half tile.)


func test_a_hilltop_tower_aims_at_what_a_plain_one_cannot_reach() -> void:
	# A post 3.05 tiles from [3, 0]: within 3.5 on the hilltop, outside 3.0 on a plain spot.
	var spot: Vector2i = Vector2i(1, 2)
	var offset: Vector2i = Vector2i(-6000, 0)
	for grid: Array in [Hx.HILL_GRID, Rx.ROW_GRID]:
		var b: Battle = _crowd(["test_post"], false, grid)
		if b == null:
			return
		Rx.put(b, b.enemies[0], spot, offset)
		var tower: TowerState = _place(b, HILL, LAMP)
		var fired: Array[Dictionary] = Fx.events_of(_fire(b, tower), &"fired")
		assert_eq(fired.size(), 1 if grid == Hx.HILL_GRID else 0, "hilltop: %s" % str(grid == Hx.HILL_GRID))


func test_a_reach_card_and_a_hilltop_add_up_and_cache_apart() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Fx.group("test_post", 1)]}], false, {}, cat)
	if b == null:
		return
	var hill: TowerState = _place(b, HILL, LAMP)
	var plain: TowerState = _place(b, Vector2i(5, 0), LAMP)
	var card: Array[Dictionary] = [{"type": "tower_add", "tower": "lighthouse", "stat": "reach", "amount": 50}]
	assert_eq(b.add_effects(card, false), Battle.DONE)
	assert_eq([hill.stats.reach, plain.stats.reach], [400, 350])
	var house: TowerState = _place(b, Vector2i(3, 3), HOUSE)
	var walls: Array[Dictionary] = [{"type": "tower_add", "tower": "gingerbread_house", "stat": "reach", "amount": 50}]
	assert_eq(b.add_effects(walls, false), Battle.DONE)
	assert_eq(house.stats.reach, 0, "a card keeps reach at 0 on a block that has none (15.21)")
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy != null:
		assert_eq([copy.tower_at(HILL).stats.reach, copy.tower_at(Vector2i(5, 0)).stats.reach, copy.tower_at(Vector2i(3, 3)).stats.reach],
			[400, 350, 0], "load works the hilltop out again")


# The Lighthouse's build up (15.22).

func test_a_lamp_builds_up_on_the_same_creature_and_starts_again_on_another() -> void:
	var b: Battle = _crowd(["test_post", "test_post"])
	if b == null:
		return
	var back: EnemyState = b.enemies[0]
	var front: EnemyState = b.enemies[1]
	Rx.put(b, back, Vector2i(2, 2))
	Rx.put(b, front, Vector2i(4, 2))
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP)
	var dealt: Array = []
	var builds: Array = []
	for i: int in 10:
		dealt.append(_hit_for(b, lamp, front))
		builds.append(lamp.build)
	assert_eq(dealt, [3, 4, 5, 6, 7, 8, 9, 10, 10, 10], "first hit 3, plus 1 a hit, up to 7 more")
	assert_eq(builds, [0, 1, 2, 3, 4, 5, 6, 7, 7, 7])
	assert_eq([lamp.build_id, lamp.build_idle], [front.id, 0])
	assert_eq(b.tower_numbers(LAMP_CELL)["build"], 7)
	assert_eq(b.set_aim(LAMP_CELL, TowerState.Aim.LAST), Battle.DONE)
	assert_eq([_hit_for(b, lamp, back), _hit_for(b, lamp, back)], [3, 4], "a new creature starts again at 0")
	assert_eq([lamp.build, lamp.build_id], [1, back.id])
	assert_eq(b.set_aim(LAMP_CELL, TowerState.Aim.FIRST), Battle.DONE)
	assert_eq(_hit_for(b, lamp, front), 3, "and so does going back")


func test_a_bubble_blocked_hit_still_counts_for_the_build_up() -> void:
	var b: Battle = _crowd(["test_soap"])
	if b == null:
		return
	var soap: EnemyState = b.enemies[0]
	Rx.put(b, soap, Vector2i(4, 2))
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP)
	var events: Array[Dictionary] = _fire(b, lamp)
	assert_eq(Fx.events_of(events, &"popped").size(), 1)
	assert_eq([soap.health, lamp.build, lamp.build_id], [soap.max_health, 0, soap.id], "the pop is a hit on it")
	assert_eq(_hit_for(b, lamp, soap), 4, "so the next hit builds on it")


func test_the_bakery_bonus_comes_after_the_build_up() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(4, 2))
	var spec: int = 0 if Fx.stats(cat, &"bakery", 3, 0).boost_damage > 0 else 1
	_place(b, Vector2i(2, 1), &"bakery", 3, spec)
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP)
	assert_true(lamp.got_damage > 0, "the Bakery boosts the lamp's damage")
	assert_eq([_hit_for(b, lamp, post), _hit_for(b, lamp, post)], [3 + lamp.got_damage, 4 + lamp.got_damage])


func test_a_sweeping_lamp_carries_its_build_up_and_it_fades_after_two_seconds() -> void:
	var b: Battle = _crowd(["test_post", "test_post"])
	if b == null:
		return
	var back: EnemyState = b.enemies[0]
	var front: EnemyState = b.enemies[1]
	Rx.put(b, back, Vector2i(2, 2))
	Rx.put(b, front, Vector2i(4, 2))
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP, 3, 1)
	assert_eq(lamp.stats.build_keep_ms, 2000)
	assert_eq(_hit_for(b, lamp, front), 5, "the first hit has nothing to carry")
	assert_eq([lamp.build, lamp.build_id, lamp.build_idle], [0, -1, 40])
	assert_eq(b.set_aim(LAMP_CELL, TowerState.Aim.LAST), Battle.DONE)
	assert_eq(_hit_for(b, lamp, back), 6, "it carries on to the next creature")
	for i: int in 39:
		b._timer_step()
	assert_eq([lamp.build, lamp.build_idle], [1, 1])
	assert_eq(_hit_for(b, lamp, back), 7, "a hit within the keep time builds on")
	assert_eq(lamp.build_idle, 40)
	for i: int in 40:
		b._timer_step()
	assert_eq([lamp.build, lamp.build_idle], [0, 0], "2.0 s with no hit")
	assert_eq(_hit_for(b, lamp, back), 5)


func test_upgrades_keep_the_build_up() -> void:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(4, 2))
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP)
	for i: int in 9:
		_fire(b, lamp)
	assert_eq(lamp.build, 7)
	assert_eq(b.upgrade_tower(LAMP_CELL), Battle.DONE)
	assert_eq([lamp.build, lamp.build_id], [7, post.id], "kept, within the new most")
	for i: int in 5:
		_fire(b, lamp)
	assert_eq(lamp.build, 10)
	var storm: Battle = Fx.restored(b)
	assert_eq(storm.upgrade_tower(LAMP_CELL, 0), Battle.DONE)
	var storm_lamp: TowerState = storm.tower_at(LAMP_CELL)
	assert_eq([storm_lamp.build, storm_lamp.build_id, storm_lamp.build_idle], [10, post.id, 0], "Storm Lamp")
	assert_eq(b.upgrade_tower(LAMP_CELL, 1), Battle.DONE)
	assert_eq([lamp.build, lamp.build_id, lamp.build_idle], [10, -1, 40], "the step onto a keep path")
	assert_eq(_hit_for(b, lamp, post), 5 + 11, "and it carries on")
	assert_eq(b.upgrade_tower(LAMP_CELL), Battle.DONE)
	assert_eq([lamp.build, lamp.build_id, lamp.build_idle], [11, -1, 40], "tier 4 keeps the keep time")


func test_a_knock_out_puts_out_the_lamp() -> void:
	var b: Battle = _crowd(["test_chewer"], true)
	if b == null:
		return
	var chewer: EnemyState = b.enemies[0]
	Rx.put(b, chewer, Vector2i(4, 2))
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP, 3, 1)
	_fire(b, lamp)
	_fire(b, lamp)
	assert_eq([lamp.build, lamp.build_idle], [1, 40])
	b._hurt(lamp, chewer, 1000)
	assert_true(lamp.knocked_out)
	assert_eq([lamp.build, lamp.build_id, lamp.build_idle], [0, -1, 0], "it loses what it built up")
	var plain: TowerState = _place(b, Vector2i(5, 1), LAMP)
	_fire(b, plain)
	_fire(b, plain)
	b._hurt(plain, chewer, 1000)
	assert_eq([plain.build, plain.build_id], [0, -1])


# Decoys first (15.5) and thorns (15.22).

## A battle on Dx.PICK_GRID with one creature at the entrance and these towers: [cell,
## type, tier, spec]. Tower damage on.
func _pick_battle(enemy: String, towers: Array) -> Battle:
	var b: Battle = Hx.battle(Dx.PICK_GRID, Dx.wave_of(enemy), true, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	for item: Array in towers:
		_place(b, item[0], item[1], item[2] if item.size() > 2 else 1, item[3] if item.size() > 3 else 0)
	assert_eq(b.start_next_wave(), Battle.DONE)
	return b


## The cells the first attack of the battle hits, in order.
func _first_hits(b: Battle) -> Array:
	var cells: Array = []
	for event: Dictionary in Fx.events_of(Dx.step_until(b, &"tower_hit", 200), &"tower_hit"):
		cells.append(event["cell"])
	return cells


func test_an_attack_that_picks_one_tower_takes_a_decoy_first() -> void:
	var near: Vector2i = Vector2i(2, 1)                # 1.41 tiles from the entrance
	var far: Vector2i = Vector2i(5, 1)                 # 2.24 tiles
	assert_eq(_first_hits(_pick_battle("test_chewer", [[near, &"sling_post"], [far, HOUSE]])), [far], "nearest")
	assert_eq(_first_hits(_pick_battle("test_grabber", [[near, &"sling_post", 3, 1], [far, HOUSE]])), [far], "costly")
	assert_eq(_first_hits(_pick_battle("test_chewer", [[Vector2i(1, 1), HOUSE], [near, &"sling_post"], [far, HOUSE]])),
		[Vector2i(1, 1)], "two houses as near: spot order")
	assert_eq(_first_hits(_pick_battle("test_chewer", [[Vector2i(1, 1), HOUSE], [Vector2i(4, 1), HOUSE]])),
		[Vector2i(4, 1)], "the nearest house")
	assert_eq(_first_hits(_pick_battle("test_chewer", [[near, &"sling_post"], [Vector2i(4, 6), HOUSE]])), [near],
		"a house out of reach draws nothing")
	assert_eq(_first_hits(_pick_battle("test_stomper", [[near, &"sling_post"], [far, HOUSE]])), [near, far],
		"a stomp hits everything in reach, houses included")
	var b: Battle = _pick_battle("test_chewer", [[near, &"sling_post"], [far, HOUSE]])
	if b == null:
		return
	b.step()
	b._hurt(b.tower_at(far), b.enemies[0], 1000)
	b.take_events()
	assert_eq(_first_hits(b), [near], "a knocked out house draws nothing")


func test_a_candy_cane_fence_makes_the_biter_pay_in_the_same_tick() -> void:
	var b: Battle = _pick_battle("test_chewer", [[Vector2i(4, 1), HOUSE, 3, 1]])
	if b == null:
		return
	var events: Array[Dictionary] = Dx.step_until(b, &"tower_hit", 200)
	var chewer: EnemyState = b.enemies[0]
	var kinds: Array = []
	for event: Dictionary in events:
		kinds.append(event["kind"])
	assert_eq(kinds, [&"tower_hit", &"thorns"], "the bite in the timers step, the thorns in the towers step")
	assert_eq(Fx.events_of(events, &"thorns")[0], {"kind": &"thorns", "id": chewer.id, "enemy": &"test_chewer", "pos": chewer.pos})
	assert_eq(chewer.health, 100000 - 18, "20 thorns less 2 armor")
	assert_eq([chewer.thorns, b._owing.size()], [0, 0], "nothing is owed between ticks")
	var plain: Battle = _pick_battle("test_chewer", [[Vector2i(4, 1), HOUSE, 3, 0]])
	var quiet: Array[Dictionary] = Dx.step_until(plain, &"tower_hit", 200)
	assert_eq(Fx.events_of(quiet, &"thorns").size(), 0, "a Gingerbread Manor has no thorns")
	assert_eq(plain.enemies[0].health, 100000)


func test_thorns_a_stomp_owes_land_as_one_hit_of_their_sum() -> void:
	var fences: Array = []
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1)]:
		fences.append([cell, HOUSE, 3, 1])
	var b: Battle = _pick_battle("test_stomper", fences)
	if b == null:
		return
	var events: Array[Dictionary] = Dx.step_until(b, &"tower_hit", 200)
	assert_eq(Fx.events_of(events, &"tower_hit").size(), 3)
	assert_eq(Fx.events_of(events, &"thorns").size(), 1, "one hit")
	assert_eq(b.enemies[0].health, 100000 - 60)


func test_the_hit_that_knocks_out_a_fence_owes_thorns_too() -> void:
	var b: Battle = _pick_battle("test_chewer", [[Vector2i(4, 1), HOUSE, 3, 1]])
	if b == null:
		return
	b.tower_at(Vector2i(4, 1)).health = 5
	var events: Array[Dictionary] = Dx.step_until(b, &"tower_hit", 200)
	assert_eq(Fx.events_of(events, &"knocked_out").size(), 1)
	assert_eq(Fx.events_of(events, &"thorns").size(), 1)
	assert_eq(b.enemies[0].health, 100000 - 18)
	var later: Array[Dictionary] = Dx.step_until(b, &"tower_hit", 100)
	assert_eq(later, [] as Array[Dictionary], "a knocked out fence draws nothing more")


func test_thorns_meet_the_bubble_armor_and_fright_once() -> void:
	var b: Battle = _pick_battle("test_chewer", [[Vector2i(4, 1), HOUSE, 3, 1]])
	if b == null:
		return
	b.step()
	var chewer: EnemyState = b.enemies[0]
	chewer.fright_pct = 50
	chewer.fright_ticks = 1000
	Dx.step_until(b, &"tower_hit", 200)
	assert_eq(chewer.health, 100000 - 27, "18 after armor, half again for the fright")
	chewer.bubble = true
	var events: Array[Dictionary] = Dx.step_until(b, &"tower_hit", 200)
	assert_eq(Fx.events_of(events, &"thorns").size(), 1, "they land")
	assert_eq(Fx.events_of(events, &"popped").size(), 1, "and the bubble blocks them")
	assert_eq(chewer.health, 100000 - 27)


func test_owed_thorns_are_lost_when_the_attacker_cannot_be_hit() -> void:
	var b: Battle = Hx.battle(Dx.TUNNEL_GRID, Dx.wave_of("test_chewer"), true, {}, cat)
	if b == null:
		return
	_place(b, Vector2i(4, 1), HOUSE, 3, 1)
	assert_eq(b.start_next_wave(), Battle.DONE)
	b.step()
	b.take_events()
	var chewer: EnemyState = b.enemies[0]
	var attack: Dictionary = cat.enemy(&"test_chewer").tower_attack
	var cases: Array = ["in a tunnel", "napping", "gone"]
	for why: String in cases:
		Rx.put(b, chewer, Vector2i(3, 0))
		b._attack(chewer, attack)
		assert_eq(chewer.thorns, 20, "%s: owed" % why)
		var keep: int = chewer.health
		match why:
			"in a tunnel":
				Rx.put(b, chewer, Vector2i(3, 2))
			"napping":
				chewer.nap_ticks = 5
			"gone":
				chewer.health = 0
		b._tower_step()
		var events: Array[Dictionary] = b.take_events()
		assert_eq(Fx.events_of(events, &"thorns").size(), 0, "%s: lost" % why)
		assert_eq(chewer.thorns, 0, "%s: nothing left owed" % why)
		assert_eq(chewer.health, 0 if why == "gone" else keep, why)
		chewer.nap_ticks = 0


func test_a_decoy_takes_no_aim_boost_or_doze() -> void:
	var b: Battle = Hx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], true, {}, cat)
	if b == null:
		return
	var house: TowerState = _place(b, Vector2i(1, 1), HOUSE)
	var bakery: TowerState = _place(b, Vector2i(2, 1), &"bakery")
	assert_eq(b.set_aim(Vector2i(1, 1), TowerState.Aim.LAST), &"no_aim")
	assert_eq([house.got_pct, house.got_damage, bakery.boosting], [0, 0, 0], "a Bakery never boosts it")
	assert_eq(house.health, 300, "built at full health")
	assert_eq(b.upgrade_tower(Vector2i(1, 1)), Battle.DONE)
	assert_eq(house.health, 450)
	house.health = 200
	assert_eq(b.upgrade_tower(Vector2i(1, 1), 0), Battle.DONE)
	assert_eq(house.health, 550, "Manor: the damage taken stays")
	assert_eq(b.repair_cost(Vector2i(1, 1)), (350 * 40 * 250 + 79999) / 80000)


# Cloaks (15.22).

func test_only_a_tower_within_its_cloak_can_aim_at_it() -> void:
	var b: Battle = _crowd(["test_veil"])
	if b == null:
		return
	var veil: EnemyState = b.enemies[0]
	var lamp: TowerState = _place(b, LAMP_CELL, LAMP)
	Rx.put(b, veil, Vector2i(5, 2))                    # 2.24 tiles: in reach, outside the cloak
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 0)
	assert_eq(lamp.reload, 0, "nothing to aim at: it waits ready")
	Rx.put(b, veil, Vector2i(4, 2))                    # 1.41 tiles
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 1)
	# 2.0 tiles exactly (32,000 and 24,000 sub-units away), then one sub-unit further.
	Rx.put(b, veil, Vector2i(5, 2), Vector2i(-8000, 4000))
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 1, "exactly at the cloak counts")
	Rx.put(b, veil, Vector2i(5, 2), Vector2i(-7999, 4000))
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 0, "one sub-unit further does not")


func test_a_hilltop_does_not_change_a_cloak() -> void:
	var b: Battle = _crowd(["test_veil"], false, Hx.HILL_GRID)
	if b == null:
		return
	var veil: EnemyState = b.enemies[0]
	var lamp: TowerState = _place(b, HILL, LAMP)
	Rx.put(b, veil, Vector2i(3, 2))                    # 2.0 tiles
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 1)
	Rx.put(b, veil, Vector2i(4, 2))                    # 2.24 tiles, within 3.5
	assert_eq(Fx.events_of(_fire(b, lamp), &"fired").size(), 0)


func test_splash_and_jumps_still_reach_a_cloaked_creature() -> void:
	var b: Battle = _crowd(["test_post", "test_veil"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	var veil: EnemyState = b.enemies[1]
	Rx.put(b, post, Vector2i(3, 2))
	Rx.put(b, veil, Vector2i(3, 2), Vector2i(-3000, 0))   # 2.10 tiles from [1, 1], 0.15 from the post
	var catapult: TowerState = _place(b, Vector2i(1, 1), &"pumpkin_catapult")
	b._bucket(true)
	var picks: Array[int] = b._pick_targets(catapult, catapult.stats)
	assert_eq(picks, [0] as Array[int], "the catapult can aim only at the post")
	_fire(b, catapult)
	assert_true(veil.health < veil.max_health, "the splash reaches the cloaked one")
	var jar_battle: Battle = _crowd(["test_post", "test_veil"])
	if jar_battle == null:
		return
	Rx.put(jar_battle, jar_battle.enemies[0], Vector2i(4, 2))
	Rx.put(jar_battle, jar_battle.enemies[1], Vector2i(5, 2))   # 2.24 tiles from the jar, 1 from the post
	var jar: TowerState = _place(jar_battle, LAMP_CELL, &"firefly_jar")
	var fired: Array[Dictionary] = Fx.events_of(_fire(jar_battle, jar), &"fired")
	assert_eq(fired[0]["targets"], [jar_battle.enemies[0].id, jar_battle.enemies[1].id], "the spark jumps to it")


func test_cragback_hides_from_far_towers_and_throws_at_the_nearest() -> void:
	var b: Battle = Hx.battle(Rx.ROW_GRID, [{"strength": 50, "groups": [Fx.group("cragback", 1)]}], true, {}, cat)
	if b == null:
		return
	var near: TowerState = _place(b, Vector2i(1, 1), &"bakery")
	var lamp: TowerState = _place(b, Vector2i(3, 0), LAMP, 2)
	assert_eq(b.start_next_wave(), Battle.DONE)
	var log: Array = Fx.log_ticks(b, 80)
	var hits: Array = Fx.of_kind(log, &"tower_hit")
	assert_eq(Fx.ticks(hits), [79] as Array[int], "every 4.0 s")
	assert_eq([hits[0][1]["cell"], hits[0][1]["damage"], hits[0][1]["enemy"]], [near.cell, 25, &"cragback"])
	var crag: EnemyState = b.enemies[0]
	var gap: Vector2i = crag.pos - Sim.center(lamp.cell)
	var dist_sq: int = gap.x * gap.x + gap.y * gap.y
	assert_true(dist_sq > 50000 * 50000 and dist_sq <= 70000 * 70000, "outside its cloak, inside the lamp's reach")
	for entry: Array in Fx.of_kind(log, &"fired"):
		assert_ne(entry[1]["cell"], lamp.cell, "the far lamp never aims at it")


func test_a_lobber_throws_at_the_nearest_tower_every_three_seconds() -> void:
	var b: Battle = Hx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("lobber", 1)]}], true, {}, cat)
	if b == null:
		return
	_place(b, Vector2i(1, 1), &"bakery")
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 60), &"tower_hit")
	assert_eq(Fx.ticks(hits), [59] as Array[int])
	assert_eq([hits[0][1]["damage"], hits[0][1]["enemy"], hits[0][1]["health"]], [8, &"lobber", 292])


# Saves (15.23).

func _lamp_battle() -> Battle:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return null
	Rx.put(b, b.enemies[0], Vector2i(4, 2))
	var plain: TowerState = _place(b, LAMP_CELL, LAMP)
	var sweep: TowerState = _place(b, Vector2i(2, 1), LAMP, 3, 1)
	_place(b, Vector2i(1, 1), &"sling_post")
	for i: int in 3:
		plain.reload = 0
		sweep.reload = 0
		b._tower_step()
	b.take_events()
	return b


func test_a_lamp_saves_its_build_up_and_nothing_else_changes() -> void:
	var b: Battle = _lamp_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var items: Dictionary = {}
	for item: Dictionary in data["towers"]:
		var keys: Array = item.keys()
		keys.sort()
		var spec: int = int(item["spec"])
		items[String(item["type"]) + ("" if spec == -1 else "_%d" % spec)] = [keys, int(item.get("build", 0)),
			int(item.get("build_id", -1)), int(item.get("build_idle", 0))]
	var base_keys: Array = ["aim", "cell", "doze_ticks", "health", "reload", "spec", "spent_before", "spent_now", "tier", "type"]
	var with_id: Array = base_keys.duplicate()
	with_id.append_array(["build", "build_id"])
	with_id.sort()
	var with_idle: Array = base_keys.duplicate()
	with_idle.append_array(["build", "build_idle"])
	with_idle.sort()
	assert_eq(items["lighthouse"], [with_id, 2, b.enemies[0].id, 0])
	assert_eq(items["lighthouse_1"], [with_idle, 2, -1, 40])
	assert_eq(items["sling_post"], [base_keys, 0, -1, 0], "no new key on other towers")
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy != null:
		assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	# A lamp that has built nothing writes nothing new.
	var fresh: Battle = Hx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], true, {}, cat)
	_place(fresh, LAMP_CELL, LAMP, 3, 1)
	var keys: Array = (fresh.to_data()["towers"][0] as Dictionary).keys()
	keys.sort()
	assert_eq(keys, base_keys)


func test_hostile_build_up_saves_are_refused() -> void:
	var b: Battle = _lamp_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var plain: int = -1
	var sweep: int = -1
	var sling: int = -1
	for i: int in (data["towers"] as Array).size():
		var item: Dictionary = data["towers"][i]
		if item["type"] == "lighthouse":
			if int(item["spec"]) == -1:
				plain = i
			else:
				sweep = i
		else:
			sling = i
	assert_not_null(Battle.from_data(data, cat), "the save itself loads")
	var next_id: int = int(data["next_id"])
	var bad: Array = [
		[plain, {"build": -1}], [plain, {"build": 8}], [plain, {"build": "2"}], [plain, {"build": 1.5}], [plain, {"build": null}],
		[plain, {"build_id": -2}], [plain, {"build_id": 2147483648}], [plain, {"build_id": next_id}], [plain, {"build_id": "0"}],
		[plain, {"build_idle": 1}], [plain, {"build_idle": 0}], [plain, {"build_id": -1}], [plain, {"build_id": "DROP"}],
		[sweep, {"build_id": 0}], [sweep, {"build_idle": 41}], [sweep, {"build_idle": -1}], [sweep, {"build": 16}],
		[sweep, {"build_idle": "DROP"}], [sweep, {"build_idle": 0}],
		[sling, {"build": 0}], [sling, {"build_id": 0}], [sling, {"build_idle": 0}],
		[plain, {"health": 0}],
	]
	for entry: Array in bad:
		var item: Dictionary = data.duplicate(true)
		var tower: Dictionary = item["towers"][entry[0]]
		var change: Dictionary = entry[1]
		for key: String in change.keys():
			if change[key] is String and change[key] == "DROP":
				tower.erase(key)
			else:
				tower[key] = change[key]
		assert_null(Battle.from_data(item, cat), "refused: %s on tower %d" % [str(change), entry[0]])
	var good: Array = [
		[plain, {"build": 7}], [plain, {"build_id": next_id - 1}], [plain, {"build": 0, "build_id": 0}],
		[sweep, {"build": 15}], [sweep, {"build_idle": 1}],
	]
	for entry: Array in good:
		var item: Dictionary = data.duplicate(true)
		(item["towers"][entry[0]] as Dictionary).merge(entry[1], true)
		assert_not_null(Battle.from_data(item, cat), "allowed: %s on tower %d" % [str(entry[1]), entry[0]])
	var dark: Dictionary = data.duplicate(true)
	for key: String in ["build", "build_id"]:
		(dark["towers"][plain] as Dictionary).erase(key)
	dark["towers"][plain]["health"] = 0
	assert_not_null(Battle.from_data(dark, cat), "a knocked out lamp with nothing built loads")


## Region 10's towers and creatures on the hilltop map: lamps of both paths on the
## hilltops, a Candy Cane Fence and a Manor in front, Sling Posts and a Bakery; Lobbers,
## Leafcloaks and Cragback, whose throws the fence draws.
func _region10_battle() -> Battle:
	var waves: Array = [
		{"strength": 50, "groups": [Fx.group("cragback", 1), Fx.group("lobber", 8, 300, 700), Fx.group("leafcloak", 6, 500, 900)]},
		{"strength": 50, "groups": [Fx.group("lobber", 6, 0, 500), Fx.group("leafcloak", 6, 200, 500)]},
	]
	var b: Battle = Hx.battle(Hx.HILL_GRID, waves, true, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, HILL, LAMP, 3, 1)
	_place(b, Vector2i(3, 3), LAMP, 4, 0)
	_place(b, Vector2i(1, 1), HOUSE, 3, 1)
	_place(b, Vector2i(1, 3), HOUSE, 3, 0)
	_place(b, Vector2i(2, 1), &"sling_post", 2)
	_place(b, Vector2i(4, 1), &"bakery")
	_place(b, Vector2i(5, 1), LAMP, 2)
	_place(b, Vector2i(5, 3), &"sling_post", 3, 0)
	_place(b, Vector2i(2, 3), &"pumpkin_catapult")
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region10_battle()
	if b == null:
		return
	b.start_next_wave()
	var kinds: Dictionary = {}
	for entry: Array in Fx.log_ticks(b, 240):
		kinds[entry[1]["kind"]] = true
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the copy is the same game")
	var plain: Array = []
	var resumed: Array = []
	for i: int in 3000:
		if b.phase == Battle.Phase.BUILD and b.waves_started < b.wave_count():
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
	for kind: StringName in [&"fired", &"tower_hit", &"thorns", &"defeated"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])
	var built: bool = false
	for event: Dictionary in plain:
		built = built or (event["kind"] == &"fired" and event["tower"] == LAMP)
	assert_true(built, "the lamps fired")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region10_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 3000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])
