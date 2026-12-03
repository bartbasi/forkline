# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 14, Breezy Downs (docs/ARCHITECTURE.md 15.18 S21, 15.21 to 15.23; RULES 5.17, 7.5,
## 8.1; EXPANSION2 6.11, 6.12, 7.1, 7.3, 7.5): the Weather Vane (kind vane) with bent flight
## lines and hovers, `fly_via` in routes(), and the Kite Post, a line for flyers; the Dropper,
## the Dartling and Squallwing. Their data checks, queries and saves. Proven on fixtures
## (region14_fixtures.gd): the real data lands with E14.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Kx: GDScript = preload("res://tests/sim/fixtures/region14_fixtures.gd")

const VANE: StringName = &"weather_vane"
const KITE: StringName = &"kite_post"
const NONE: Vector2i = Vector2i(-1, -1)
## On Kx.SKY_GRID the straight line runs from A to B, 180,000 sub-units.
const A: Vector2i = Vector2i(70000, 10000)
const B: Vector2i = Vector2i(70000, 190000)
const STRAIGHT: int = 180000
## A vane 1 tile west of the line at row 5: legs of 101,980 and 82,462 sub-units.
const WEST: Vector2i = Vector2i(2, 5)
const WEST_LEG: int = 101980
const WEST_LENGTH: int = 184442

var cat: Catalog = null


func before_each() -> void:
	cat = Kx.catalog()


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


## A battle on `grid` with one creature of each type in its first wave, `gap_ms` apart, and
## the vanes [cell, tier, spec] built first. Not started.
func _sky(types: Array, vanes: Array = [], damage: bool = false, grid: Array = Kx.SKY_GRID, gap_ms: int = 50,
		stats: Catalog = null) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * gap_ms))
	var b: Battle = Kx.battle(grid, [{"groups": groups}], damage, {}, stats if stats != null else cat)
	assert_not_null(b)
	if b == null:
		return null
	for vane: Array in vanes:
		_place(b, vane[0], VANE, vane[1], vane[2] if vane.size() > 2 else 0)
	b.take_events()
	return b


## The cell the first creature's line bends at, once it has appeared.
func _via(vanes: Array, grid: Array = Kx.SKY_GRID) -> Vector2i:
	var b: Battle = _sky(["test_glider"], vanes, false, grid)
	if b == null:
		return Vector2i(-2, -2)
	b.start_next_wave()
	b.step()
	return b.enemies[0].fly_via


## Steps until an event of `kind` comes, at most `limit` ticks. Returns [ticks run, event],
## or [limit, {}].
func _until(b: Battle, kind: StringName, limit: int = 800) -> Array:
	for i: int in limit:
		b.step()
		for event: Dictionary in b.take_events():
			if event["kind"] == kind:
				return [i + 1, event]
	return [limit, {}]


# Data (15.21).

func test_the_fixture_reads_vanes_kites_and_the_new_flyers() -> void:
	assert_not_null(cat, "the region 14 fixture loads")
	if cat == null:
		return
	assert_true(Catalog.TOWER_KINDS.has("vane"))
	var vane: TowerStats = cat.tower(VANE).stats(1, -1)
	assert_eq([cat.tower(VANE).kind, vane.reach, vane.hover_ms, vane.damage, vane.hits_air, vane.health], [&"vane", 200, 0, 0, false, 100])
	assert_eq([cat.tower(VANE).stats(3, 0).reach, cat.tower(VANE).stats(6, 0).reach, cat.tower(VANE).stats(3, 0).hover_ms], [350, 500, 0])
	assert_eq([cat.tower(VANE).stats(3, 1).hover_ms, cat.tower(VANE).stats(6, 1).hover_ms, cat.tower(VANE).stats(6, 1).reach],
		[1500, 2600, 250])
	assert_eq(cat.tower(VANE).stats(3, 1).numbers()["hover_ms"], 1500)
	assert_eq(cat.tower(VANE).stats(3, 1).copy().hover_ms, 1500, "copy() keeps it")
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["hover_ms"], 0, "absent is 0")
	var kite: TowerStats = cat.tower(KITE).stats(1, -1)
	assert_eq([cat.tower(KITE).kind, kite.line, kite.hits_air, kite.hits_ground, kite.damage, kite.reach, kite.hover_ms],
		[&"attack", 80, true, false, 10, 300, 0])
	assert_eq([cat.tower(KITE).stats(3, 0).line, cat.tower(KITE).stats(6, 0).damage, cat.tower(KITE).stats(3, 1).reload_ms],
		[100, 113, 1000])
	var dropper: EnemyType = cat.enemy(&"dropper")
	assert_eq([dropper.flying, dropper.tower_attack["pick"], dropper.tower_attack["reach"]], [true, &"nearest", 150])
	assert_eq([cat.enemy(&"dartling").speed, cat.enemy(&"dartling").flying], [200, true])
	var squall: EnemyType = cat.enemy(&"squallwing")
	assert_eq([squall.boss, squall.flying, squall.tower_attack["pick"], squall.release["enemy"], squall.release["count"]],
		[true, true, &"all", &"dropper", 4])
	assert_eq([cat.hurts_towers(&"dropper"), cat.hurts_towers(&"squallwing"), cat.hurts_towers(&"dartling")], [true, true, false])


func test_hostile_vanes_are_refused() -> void:
	for change: Dictionary in [{"hover_ms": 0}, {"hover_ms": 49}, {"hover_ms": 60050}, {"hover_ms": 75}, {"hover_ms": "1500"},
			{"hover_ms": 1500.5}, {"hover_ms": true}, {"reach": null}, {"reach": 0}, {"hits": "air"}, {"damage": 5},
			{"reload_ms": 1000}, {"line": 80}, {"health": null}]:
		assert_false(Kx.problems_with("weather_vane", 0, change).is_empty(), "a Weather Vane refuses %s" % str(change))
	assert_true(_has(Kx.problems_with("weather_vane", 0, {"hover_ms": 75}), "must be a multiple of 50"))
	assert_true(_has(Kx.problems_with("weather_vane", 0, {"hits": "air"}), "unknown key hits"))
	for edge: Dictionary in [{"hover_ms": 50}, {"hover_ms": 60000}, {"reach": 1}, {"reach": 1000}]:
		assert_true(Kx.problems_with("weather_vane", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# hover_ms may belong to one path: a Tall Vane with none is fine, and only a vane holds it.
	assert_true(Kx.problems_with("weather_vane", 2, {"hover_ms": 500}).is_empty(), "a Tall Vane may hover too")
	assert_true(Kx.problems_with("weather_vane", 3, {"hover_ms": null}).is_empty(), "a Whirling Vane may lose it")
	for id: String in ["kite_post", "gatehouse", "cuckoo_clock"]:
		assert_true(_has(Kx.problems_with(id, 0, {"hover_ms": 500}), "unknown key hover_ms"), "%s holds no hover_ms" % id)
	var files: Array = Kx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "weather_vane":
			tower["kind"] = "wind"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_a_kite_post_is_a_line_for_flyers_in_the_data() -> void:
	assert_true(_has(Kx.problems_with("kite_post", 1, {"line": null}), "pulse, line and lure_ms are on every stat block or on none"))
	assert_true(_has(Kx.problems_with("kite_post", 0, {"targets": 2}), "pulse and line come with one target"))
	assert_true(_has(Kx.problems_with("kite_post", 0, {"splash": 50}), "pulse, line and lure_ms come without splash"))
	assert_true(Kx.problems_with("kite_post", 0, {"hits": "both"}).is_empty(), "a line may hit both, as the Snow Fort's")


func test_hostile_region_14_creatures_are_refused() -> void:
	# Squallwing flies, so it releases only flyers; a released Dropper releases nothing.
	var rel: Dictionary = {"release": {"at_pct": 50, "enemy": "scamp", "count": 4, "gap_ms": 300}}
	assert_true(_has(Kx.creature_problems_with("squallwing", rel), "a flyer can release only flyers"))
	var twice: Dictionary = {"release": {"at_pct": 50, "enemy": "dartling", "count": 2, "gap_ms": 300}}
	var files: Array = Kx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "dropper":
			item.merge(twice, true)
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "a released creature cannot release others"))
	for edge: Dictionary in [{"speed": 1000}, {"tower_attack": null}]:
		assert_true(Kx.creature_problems_with("dartling" if edge.has("speed") else "dropper", edge).is_empty(), "allowed: %s" % str(edge))


# Bent lines (15.22).

func test_no_vane_leaves_the_line_straight() -> void:
	var b: Battle = _sky(["test_glider"])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var e: EnemyState = b.enemies[0]
	assert_eq([e.fly_via, e.fly_leg, e.fly_length, e.hover_ticks, e.hovering], [NONE, 0, STRAIGHT, 0, false])
	assert_eq(e.pos, A + Vector2i(0, 1000), "a tile a second, straight down")


func test_a_vane_in_reach_bends_the_line_into_two_legs() -> void:
	var b: Battle = _sky(["test_glider"], [[WEST, 1]])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var e: EnemyState = b.enemies[0]
	assert_eq([e.fly_via, e.fly_leg, e.fly_length, e.hover_ticks], [WEST, WEST_LEG, WEST_LENGTH, 0])
	assert_eq([e.fly_from, e.fly_to], [A, B], "the line keeps its ends")
	var v: Vector2i = Sim.center(WEST)
	assert_eq(e.pos, A + Vector2i(-20000 * 1000 / WEST_LEG, 100000 * 1000 / WEST_LEG), "on the first leg, toward the vane")
	var seen_v: bool = false
	var second: bool = false
	for i: int in 200:
		b.step()
		if b.enemies.is_empty():
			break
		if e.flown == WEST_LEG:
			seen_v = e.pos == v
		if e.flown > WEST_LEG and not second:
			second = true
			var gone: int = e.flown - WEST_LEG
			assert_eq(e.pos, v + Vector2i(20000 * gone / (WEST_LENGTH - WEST_LEG), 80000 * gone / (WEST_LENGTH - WEST_LEG)),
				"then on the second, toward the base")
	assert_true(second, "it flew the second leg")
	assert_false(seen_v, "a tile a second never lands exactly on the bend here")


func test_a_bent_line_is_longer_and_first_reads_the_line_left() -> void:
	var leaks: Array[int] = []
	for vanes: Array in [[], [[WEST, 1]]]:
		var b: Battle = _sky(["test_glider"], vanes)
		if b == null:
			return
		b.start_next_wave()
		leaks.append(_until(b, &"leaked")[0])
	assert_eq(leaks, [180, 185] as Array[int], "180,000 and 184,442 sub-units at 1,000 a tick")
	# A Sling Post aims First: the flyer with the least line left, both legs counted.
	var s: Battle = _sky(["test_flier", "test_flier"], [[WEST, 1]], false, Kx.SKY_GRID, 50)
	if s == null:
		return
	s.start_next_wave()
	Fx.steps(s, 2)
	var bent: EnemyState = s.enemies[0]
	var straight: EnemyState = s.enemies[1]
	assert_eq([bent.fly_via, straight.fly_via], [WEST, WEST], "both bent as they appeared")
	# The bent one, 20,000 along its first leg, has 164,442 of line left but stands about
	# 160,436 from the base. A fresh straight line from 162,000 above the base lies between.
	bent.flown = 20000
	s._place(bent)
	Kx.fly_from(s, straight, B - Vector2i(0, 162000))
	assert_true((B - bent.pos).length_squared() < 162000 * 162000, "the bent one is nearer as the crow flies")
	_place(s, Vector2i(4, 1), &"sling_post")
	s.step()
	var fired: Array[Dictionary] = Fx.events_of(s.take_events(), &"fired")
	assert_eq(fired.size(), 1)
	assert_eq(fired[0]["targets"], [straight.id] as Array[int], "First reads the line left: 161,990 before 164,432")


func test_the_first_vane_along_the_line_bends_it() -> void:
	assert_eq(_via([[Vector2i(2, 7), 1], [Vector2i(4, 3), 1]]), Vector2i(4, 3), "row 3 comes before row 7")
	assert_eq(_via([[Vector2i(4, 3), 1], [Vector2i(2, 7), 1]]), Vector2i(4, 3), "whatever the build order")
	assert_eq(_via([[WEST, 1], [Vector2i(4, 5), 1]]), WEST, "a tie goes to spot order")
	assert_eq(_via([[Vector2i(4, 5), 1], [WEST, 1]]), WEST, "a tie goes to spot order, whatever the build order")
	# Only one vane bends each flyer: a second vane on the second leg does nothing more.
	var b: Battle = _sky(["test_glider"], [[WEST, 1], [Vector2i(4, 7), 1]])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	assert_eq([b.enemies[0].fly_via, b.enemies[0].fly_length], [WEST, WEST_LENGTH])


func test_the_reach_of_a_vane_and_its_edges() -> void:
	assert_eq(_via([[Vector2i(1, 5), 1]]), Vector2i(1, 5), "2 tiles off the line, a reach of 2.0: in")
	assert_eq(_via([[Vector2i(0, 3), 1]]), NONE, "3 tiles off")
	assert_eq(_via([[Vector2i(0, 3), 2]]), NONE, "3 tiles, a reach of 2.5")
	assert_eq(_via([[Vector2i(0, 3), 3, 0]]), Vector2i(0, 3), "a Tall Vane's 3.5")
	var hill: Array = Kx.SKY_GRID.duplicate()
	hill[3] = "H.o#o.o"
	assert_eq(_via([[Vector2i(0, 3), 2]], hill), Vector2i(0, 3), "a hilltop's 0.5 more: 3.0")
	# Beside the line's start, measured to its start; beside its end, to the base's center.
	assert_eq(_via([[Vector2i(0, 0), 1]]), NONE, "3 tiles from the entrance's center")
	var b: Battle = _sky(["test_glider"], [[Vector2i(0, 0), 3, 0]])
	b.start_next_wave()
	b.step()
	var e: EnemyState = b.enemies[0]
	assert_eq([e.fly_via, e.fly_leg, e.fly_length], [Vector2i(0, 0), 60000, 60000 + 189736], "before the start: a leg back")
	assert_eq(_via([[Vector2i(2, 9), 1]]), Vector2i(2, 9), "1 tile from the base: in")
	b = _sky(["test_glider"], [[Vector2i(2, 9), 1]])
	b.start_next_wave()
	b.step()
	e = b.enemies[0]
	assert_eq([e.fly_leg, e.fly_length], [181107, 181107 + 20000], "past the end: to the vane, then back to the base")
	# A vane nearer the start comes first even when another comes first in spot order: on
	# Fx.TRIPLE_GRID, entrance 2's diagonal line passes [4, 5] before [2, 5].
	var t: Battle = _sky(["test_glider"], [[Vector2i(2, 5), 2], [Vector2i(4, 5), 1]], false, Fx.TRIPLE_GRID)
	if t == null:
		return
	var lines: Array[Dictionary] = t.routes(t.closed_cells())
	assert_eq([lines[0]["fly_via"], lines[1]["fly_via"]], [Vector2i(2, 5), Vector2i(4, 5)])


func test_a_leg_of_0_bends_nothing() -> void:
	var b: Battle = _sky(["test_glider", "test_glider"], [[WEST, 1], [Vector2i(4, 7), 1]])
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 2)
	var e: EnemyState = b.enemies[1]
	# A flyer that appears at a vane's center, as one released at a hovering boss does: that
	# vane would give it a leg of 0, so the next vane along its line bends it.
	b._fly(e, Sim.center(WEST))
	assert_eq(e.fly_via, Vector2i(4, 7))
	var v: Vector2i = Sim.center(Vector2i(4, 7))
	assert_eq(e.fly_leg, Sim.isqrt((v - Sim.center(WEST)).length_squared()))
	assert_true(e.fly_leg > 0 and e.fly_length > e.fly_leg)
	var only: Battle = _sky(["test_glider"], [[WEST, 1]])
	only.start_next_wave()
	only.step()
	only._fly(only.enemies[0], Sim.center(WEST))
	assert_eq([only.enemies[0].fly_via, only.enemies[0].fly_length], [NONE, Sim.isqrt((B - Sim.center(WEST)).length_squared())],
		"with no other vane, straight")


func test_a_knocked_out_vane_bends_nothing_and_a_bend_stays_for_life() -> void:
	var b: Battle = _sky(["test_glider", "test_glider", "test_glider"], [[WEST, 1]], true, Kx.SKY_GRID, 1000)
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var first: EnemyState = b.enemies[0]
	assert_eq(first.fly_via, WEST)
	var vane: TowerState = b.tower_at(WEST)
	b._hurt(vane, first, 1000)
	assert_true(vane.knocked_out)
	Fx.steps(b, 20)
	var second: EnemyState = b.enemy_with_id(1)
	assert_eq(second.fly_via, NONE, "a knocked out vane bends nothing")
	assert_eq(first.fly_via, WEST, "the first keeps its bend")
	assert_eq(b.routes(b.closed_cells())[0]["fly_via"], NONE)
	assert_eq(b.sell_tower(WEST), Battle.DONE)
	assert_eq([first.fly_via, first.fly_length], [WEST, WEST_LENGTH], "sold: still bent")
	var at: int = _until(b, &"leaked")[0]
	assert_eq(at, 185 - 21, "it flew its bent line to the end")


func test_releases_are_bent_as_they_appear() -> void:
	var b: Battle = _sky(["squallwing"], [[WEST, 1]])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var boss: EnemyState = b.enemies[0]
	assert_eq(boss.fly_via, WEST, "the boss is bent")
	boss.health = boss.max_health / 2
	b.step()
	var released: Array[Dictionary] = Fx.events_of(b.take_events(), &"released")
	assert_eq(released.size(), 1)
	Fx.steps(b, 20)
	var droppers: Array[EnemyState] = []
	for e: EnemyState in b.enemies:
		if e.type == &"dropper":
			droppers.append(e)
	assert_eq(droppers.size(), 4)
	for e: EnemyState in droppers:
		assert_eq([e.fly_from, e.fly_via], [released[0]["pos"], WEST], "from the boss's spot, bent at the vane")


# Hovers (15.22).

func test_a_whirling_vane_makes_a_flyer_hover() -> void:
	var b: Battle = _sky(["test_glider"], [[WEST, 3, 1]])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var e: EnemyState = b.enemies[0]
	assert_eq([e.fly_via, e.hover_ticks, e.hovering], [WEST, 30, false], "1.5 s ahead")
	assert_eq(b.enemy_numbers(e.id)["hover_ms"], 0, "not hovering yet")
	Fx.steps(b, 101)
	assert_eq([e.flown, e.pos, e.hovering, e.hover_ticks], [WEST_LEG, Sim.center(WEST), true, 30], "it stops at the vane")
	assert_eq(b.enemy_numbers(e.id)["hover_ms"], 1500)
	b.step()
	assert_eq([e.pos, e.prev_pos, e.hover_ticks], [Sim.center(WEST), Sim.center(WEST), 29], "and stays")
	assert_eq(b.enemy_numbers(e.id)["hover_ms"], 1450)
	Fx.steps(b, 28)
	assert_eq([e.hovering, e.hover_ticks, e.flown], [true, 1, WEST_LEG])
	b.step()
	assert_eq([e.hovering, e.hover_ticks, e.flown], [false, 0, WEST_LEG + 1000], "at 0 it flies on in the same tick")
	assert_eq(b.enemy_numbers(e.id)["hover_ms"], 0)
	var leak: int = _until(b, &"leaked")[0]
	assert_eq(132 + leak, 214, "102 ticks to the vane, 30 hovering, then 82 more")


func test_a_boss_hovers_half_as_long_and_a_tall_vane_holds_none() -> void:
	var leaks: Array[int] = []
	for pair: Array in [["test_glide_boss", [[WEST, 3, 1]]], ["test_glider", [[WEST, 3, 0]]], ["test_glider", [[WEST, 6, 1]]]]:
		var b: Battle = _sky([pair[0]], pair[1])
		if b == null:
			return
		b.start_next_wave()
		b.step()
		leaks.append(b.enemies[0].hover_ticks)
		leaks.append(_until(b, &"leaked")[0] + 1)
	assert_eq(leaks, [15, 199, 0, 185, 52, 236] as Array[int], "a boss 0.75 s; a Tall Vane bends with no hover; 2.6 s at tier 6")


func test_a_hovering_flyer_is_never_held_and_its_attack_timer_stops() -> void:
	var b: Battle = _sky(["test_glide_drop"], [[WEST, 3, 1]], true)
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 102)
	var e: EnemyState = b.enemies[0]
	assert_true(e.hovering)
	var clock: TowerState = _place(b, Vector2i(4, 5), &"cuckoo_clock", 3, 1)        # a Town Clock holds flyers
	assert_true(clock.stats.hits_air)
	b.take_events()
	var left: int = e.attack_left
	b.step()
	assert_eq(e.attack_left, left, "the attack timer stops while it hovers")
	var held: Array = []
	for i: int in 28:
		b.step()
		held.append_array(Fx.events_of(b.take_events(), &"held"))
		assert_eq(e.hold_ticks, 0, "a clock holds no hovering creature")
	assert_eq([held.size(), e.hovering, clock.reload], [0, true, 0], "the clock waits at 0 with nothing to hold")
	assert_eq(e.attack_left, left)
	b.step()
	assert_false(e.hovering)
	assert_eq(Fx.events_of(b.take_events(), &"held"),
		[{"kind": &"held", "cell": Vector2i(4, 5), "ids": [e.id] as Array[int]}] as Array[Dictionary],
		"the hover ends first in the tick, then the clock holds it")
	assert_eq([e.flown, e.hold_ticks], [WEST_LEG, 15], "held at the vane, so it does not fly on")
	var expect: int = left - 5000 if left > 5000 else left - 5000 + 100000
	assert_eq(e.attack_left, expect, "the hover ended in step 2(g), before the attack timer ran in 2(i)")


func test_a_slowed_flyer_still_stops_at_the_vane() -> void:
	var b: Battle = _sky(["test_glider"], [[WEST, 3, 1]])
	if b == null:
		return
	b.start_next_wave()
	b.step()
	var e: EnemyState = b.enemies[0]
	e.flown = WEST_LEG - 300
	e.slow_pct = 50
	e.slow_ticks = 100
	b.step()
	assert_eq([e.flown, e.hovering], [WEST_LEG, true], "a move of 500 is cut at the vane")


# Support kind (15.21).

func test_a_vane_takes_no_aim_no_boost_and_never_dozes() -> void:
	var b: Battle = _sky(["test_glider"], [[WEST, 1]])
	if b == null:
		return
	var bakery: TowerState = _place(b, Vector2i(2, 3), &"bakery")
	var vane: TowerState = b.tower_at(WEST)
	assert_eq(b.set_aim(WEST, TowerState.Aim.LAST), &"no_aim")
	assert_eq([vane.got_pct, bakery.boosting], [0, 0], "a Bakery boosts no vane")
	assert_eq(vane.reload, 0)
	var numbers: Dictionary = b.tower_numbers(WEST)
	assert_eq([numbers["reach"], numbers["hover_ms"], numbers["damage"]], [200, 0, 0])
	var whirl: TowerState = _place(b, Vector2i(4, 5), VANE, 3, 1)
	assert_eq(b.tower_numbers(Vector2i(4, 5))["hover_ms"], 1500)
	var options: Array[Dictionary] = b.upgrade_options(Vector2i(4, 5))
	assert_eq([options[0]["before"]["hover_ms"], options[0]["after"]["hover_ms"]], [1500, 1900])
	assert_eq(whirl.kind, &"vane")
	# A card's reach counts at once for the next flyers and the route lines.
	var plain: Battle = _sky(["test_glider"], [[Vector2i(0, 3), 1]])
	assert_eq(plain.routes(plain.closed_cells())[0]["fly_via"], NONE)
	var card: Array[Dictionary] = [{"type": "tower_add", "tower": "weather_vane", "stat": "reach", "amount": 100}]
	assert_eq(plain.add_effects(card, false), Battle.DONE)
	assert_eq(plain.routes(plain.closed_cells())[0]["fly_via"], Vector2i(0, 3))


# Routes (15.23).

func test_routes_name_the_vane_that_would_bend_each_entrance() -> void:
	var b: Battle = _sky(["test_glider"], [], false, Fx.TRIPLE_GRID)
	if b == null:
		return
	var lines: Array[Dictionary] = b.routes(b.closed_cells())
	assert_eq([lines[0]["fly_via"], lines[1]["fly_via"]], [NONE, NONE], "no vane")
	_place(b, Vector2i(2, 5), VANE)
	lines = b.routes(b.closed_cells())
	assert_eq([lines[0]["fly_via"], lines[1]["fly_via"]], [Vector2i(2, 5), NONE], "only entrance 1's line passes near it")
	_place(b, Vector2i(4, 5), VANE)
	lines = b.routes(b.closed_cells())
	assert_eq([lines[0]["fly_via"], lines[1]["fly_via"]], [Vector2i(2, 5), Vector2i(4, 5)])
	assert_eq(lines[0].keys(), ["entrance", "walk", "break", "cracks", "steps", "fly", "fly_via"], "fly_via last")
	# The route lines show what a flyer that appears now gets.
	b.start_next_wave()
	b.step()
	assert_eq(b.enemies[0].fly_via, Vector2i(2, 5))


# Kite Post (15.23, EXPANSION2 6.12).

func test_a_kite_sweeps_every_flyer_in_its_line_and_no_walker() -> void:
	var b: Battle = _sky(["test_flier", "test_flier", "test_flier", "test_flier", "test_flier", "test_post"])
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 6)
	b.take_events()
	var spots: Array[Vector2i] = [Vector2i(70000, 70000), Vector2i(50000, 70000), Vector2i(30000, 70000), Vector2i(50000, 50000),
		Vector2i(10000, 70000)]
	for k: int in spots.size():
		Kx.fly_from(b, b.enemies[k], spots[k])
	Rx.put(b, b.enemies[5], Vector2i(3, 3))
	var kite: TowerState = _place(b, Vector2i(4, 3), KITE)
	b.step()
	var fired: Array[Dictionary] = Fx.events_of(b.take_events(), &"fired")
	assert_eq(fired.size(), 1)
	var ids: Array[int] = [b.enemies[0].id, b.enemies[1].id, b.enemies[2].id]
	assert_eq(fired[0]["targets"], ids, "the three flyers in its line, in id order: the one 1 tile off it and the one past its end are not")
	var to: Vector2i = fired[0]["to"]
	assert_true(absi(to.x - 30000) <= 10 and absi(to.y - 70000) <= 40, "3 tiles out: %s" % str(to))
	for k: int in 3:
		assert_eq(b.enemies[k].health, b.enemies[k].max_health - 10)
	assert_eq([b.enemies[3].health, b.enemies[4].health, b.enemies[5].health],
		[b.enemies[3].max_health, b.enemies[4].max_health, b.enemies[5].max_health], "the walker on the line is not hit")
	assert_eq(kite.reload, 2000 * 100 - 5000, "it fired the tick its timer ran down from 0")


# Saves (15.23).

## A battle whose glider, on WEST's Whirling Vane line, has flown `ticks` ticks.
func _flying(ticks: int) -> Battle:
	var b: Battle = _sky(["test_glider", "test_glider"], [[WEST, 3, 1]], false, Kx.SKY_GRID, 2000)
	if b == null:
		return null
	b.start_next_wave()
	Fx.steps(b, ticks)
	b.take_events()
	return b


func test_bends_and_hovers_save_and_play_on_equal() -> void:
	for ticks: int in [50, 102, 115, 150]:
		var b: Battle = _flying(ticks)
		if b == null:
			return
		var copy: Battle = Fx.restored(b)
		assert_not_null(copy, "saved after %d ticks" % ticks)
		if copy == null:
			return
		var e: EnemyState = b.enemies[0]
		var c: EnemyState = copy.enemies[0]
		assert_eq([c.fly_via, c.fly_leg, c.fly_length, c.flown, c.hover_ticks, c.hovering, c.pos],
			[e.fly_via, e.fly_leg, e.fly_length, e.flown, e.hover_ticks, e.hovering, e.pos], "after %d ticks" % ticks)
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
	var hovering: Battle = _flying(110)
	assert_true(hovering.enemies[0].hovering and Fx.restored(hovering).enemies[0].hovering, "hovering is worked out on load")
	assert_true(Fx.restored(hovering)._hovers_on)


func test_a_straight_flyer_and_a_walker_save_as_before() -> void:
	var b: Battle = _sky(["test_glider", "test_post"], [], false, Kx.SKY_GRID, 50)
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 5)
	var data: Dictionary = b.to_data()
	var flyer: Array = (data["enemies"][0] as Dictionary).keys()
	var walker: Array = (data["enemies"][1] as Dictionary).keys()
	assert_false(flyer.has("fly_via") or flyer.has("hover_ticks") or flyer.has("hovering") or flyer.has("fly_leg"))
	assert_false(walker.has("fly_via") or walker.has("hover_ticks"))
	var bent: Battle = _flying(50)
	var item: Dictionary = bent.to_data()["enemies"][0]
	assert_eq([item.get("fly_via", []), item.get("hover_ticks", 0)], [[2, 5], 30])
	var passed: Battle = _flying(150)
	item = passed.to_data()["enemies"][0]
	assert_eq([item.get("fly_via", []), item.has("hover_ticks")], [[2, 5], false], "a spent hover is not saved")


func test_hostile_bend_and_hover_saves_are_refused() -> void:
	var b: Battle = _flying(110)
	if b == null:
		return
	var good: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(good, cat))
	var rows: Array = [
		[{"fly_via": [7, 5]}, false, "outside the map"],
		[{"fly_via": [2, 10]}, false, "below the map"],
		[{"fly_via": [-1, -1]}, false, "no cell is not a cell"],
		[{"fly_via": [2.5, 5]}, false, "not whole"],
		[{"fly_via": "2,5"}, false, "not a pair"],
		[{"fly_via": [2]}, false, "one number"],
		[{"fly_via": [3, 5]}, false, "a road cell"],
		[{"fly_via": [4, 7], "hover_ticks": null}, true, "another spot, its hover gone"],
		[{"hover_ticks": 1201}, false, "past 1,200"],
		[{"hover_ticks": 1200}, true, "1,200"],
		[{"hover_ticks": -1}, false, "below 0"],
		[{"hover_ticks": "5"}, false, "text"],
		[{"hover_ticks": 2.5}, false, "not whole"],
		[{"fly_via": null}, false, "a hover with no bend"],
		[{"hovering": true}, false, "never saved"],
		[{"fly_leg": 101980}, false, "never saved"],
		[{"hold_ticks": 10}, false, "held while hovering"],
		[{"hold_ticks": 10, "flown": 50000}, true, "held before the vane, the hover still ahead"],
		[{"flown": WEST_LEG + 1}, false, "a hover ahead on the second leg"],
		[{"flown": WEST_LEG + 1, "hover_ticks": null}, true, "the second leg"],
		[{"flown": WEST_LENGTH - 1, "hover_ticks": null}, true, "the end of the bent line"],
		[{"flown": WEST_LENGTH, "hover_ticks": null}, false, "past it"],
		[{"flown": STRAIGHT + 10, "hover_ticks": null, "fly_via": null}, false, "past a straight line"],
		[{"flown": STRAIGHT + 10, "hover_ticks": null}, true, "but inside the bent one"],
		[{"fly_from": [50000, 110000], "flown": 0}, false, "a leg of 0: the line starts at the vane"],
	]
	for row: Array in rows:
		var data: Dictionary = good.duplicate(true)
		var item: Dictionary = data["enemies"][0]
		for key: String in (row[0] as Dictionary).keys():
			if row[0][key] == null:
				item.erase(key)
			else:
				item[key] = row[0][key]
		assert_eq(Battle.from_data(data, cat) != null, row[1], "%s: %s" % [row[2], str(row[0])])
	# Only flyers hold them.
	var walkers: Battle = _sky(["test_post"])
	walkers.start_next_wave()
	walkers.step()
	var w: Dictionary = JSON.parse_string(JSON.stringify(walkers.to_data()))
	for key: String in ["fly_via", "hover_ticks"]:
		var data: Dictionary = w.duplicate(true)
		(data["enemies"][0] as Dictionary)[key] = [2, 5] if key == "fly_via" else 0
		assert_null(Battle.from_data(data, cat), "a walker holds no %s" % key)


## Region 14's towers and creatures on SKY_GRID with tower damage: a Whirling Vane bending
## the flock over two Kite Posts of both paths and a Sling Post; Droppers, Dartlings and
## Squallwing (light enough to fall), whose Droppers come out at half health.
func _region14_battle() -> Battle:
	var files: Array = Kx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "squallwing":
			item.merge({"health": 600, "lives": 1}, true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"groups": [Fx.group("dropper", 5, 0, 900), Fx.group("dartling", 6, 300, 700), Fx.group("squallwing", 1, 2000)]},
		{"groups": [Fx.group("squallwing", 1), Fx.group("dropper", 4, 500, 800), Fx.group("dartling", 4, 200, 600)]},
	]
	var b: Battle = Kx.battle(Kx.SKY_GRID, waves, true, {}, stats)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, WEST, VANE, 3, 1)
	_place(b, Vector2i(2, 7), KITE, 3, 0)
	_place(b, Vector2i(2, 3), KITE, 3, 1)
	_place(b, Vector2i(4, 5), &"sling_post", 2)
	_place(b, Vector2i(1, 1), &"tinkers_shed")
	return b


func test_a_game_saved_mid_hover_plays_on_equal() -> void:
	var b: Battle = _region14_battle()
	if b == null:
		return
	b.start_next_wave()
	var saved: bool = false
	for i: int in 800:
		b.step()
		b.take_events()
		for e: EnemyState in b.enemies:
			saved = saved or (e.hovering and e.type == &"dropper")
		if saved:
			break
	assert_true(saved, "saved with a Dropper hovering")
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
	for kind: StringName in [&"fired", &"tower_hit", &"defeated", &"released", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region14_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 3000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])
