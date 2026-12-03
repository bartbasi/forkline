# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 9, Copper Gorge (docs/ARCHITECTURE.md 15.18 S16, 15.21 to 15.23; RULES 5.17;
## EXPANSION2 5.2, 6.1, 6.2, 7.3): the Firefly Jar's jumps, the Tinker's Shed as the first
## support kind and beat tower, the Gnawler and Rumblefoot on S14's tower attacks and
## today's release, their data checks, events, queries and saves. Proven on fixtures
## (region9_fixtures.gd): the real data lands with E9.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")

const JAR: StringName = &"firefly_jar"
const SHED: StringName = &"tinkers_shed"
const JAR_CELL: Vector2i = Vector2i(3, 1)              # reaches row 2 from column 1 to 5

var cat: Catalog = null


func before_each() -> void:
	cat = Rx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## A battle in its first wave with still creatures of these types (one each, in order),
## none shot at yet. No tower damage unless asked.
func _crowd(types: Array, damage: bool = false) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": groups}], damage, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	assert_eq(b.start_next_wave(), Battle.DONE)
	Fx.steps(b, types.size())
	b.take_events()
	assert_eq(b.enemies.size(), types.size(), "every creature is on the map")
	return b


## Runs the towers step once and returns its events.
func _shoot(b: Battle) -> Array[Dictionary]:
	b._tower_step()
	return b.take_events()


## The ids of the one `fired` among the events.
func _fired_ids(events: Array[Dictionary]) -> Array:
	var fired: Array[Dictionary] = Fx.events_of(events, &"fired")
	assert_eq(fired.size(), 1, "one shot")
	return fired[0]["targets"] if fired.size() == 1 else []


func _place(b: Battle, cell: Vector2i, type: StringName, tier: int = 1, spec: int = 0) -> TowerState:
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "%s to tier %d" % [type, t])
	return b.tower_at(cell)


# Data (15.21).

func test_the_fixture_reads_jumps_and_mends() -> void:
	assert_not_null(cat, "the region 9 fixture loads")
	if cat == null:
		return
	var jar: TowerStats = cat.tower(JAR).stats(1, -1)
	assert_eq([jar.jumps, jar.jump_reach, jar.damage, jar.targets, jar.splash, jar.health], [2, 150, 6, 1, 0, 100])
	assert_eq(cat.tower(JAR).stats(5, 0).jumps, 5, "Firefly Swarm's fifth jump at tier 5")
	assert_eq(cat.tower(JAR).stats(3, 1).jump_reach, 250, "Far Flicker")
	assert_eq(cat.tower(JAR).top_tier(), 6)
	var shed: TowerType = cat.tower(SHED)
	assert_eq(shed.kind, &"mend")
	var tier1: TowerStats = shed.stats(1, -1)
	assert_eq([tier1.mend, tier1.mend_all, tier1.reach, tier1.reload_ms, tier1.damage, tier1.hits_ground, tier1.hits_air],
		[3, false, 150, 1000, 0, false, false])
	assert_true(shed.stats(3, 1).mend_all, "Patch Crew mends every damaged tower")
	assert_false(shed.stats(3, 0).mend_all, "mend_all may belong to one path")
	assert_eq(shed.stats(6, 0).mend, 18)
	var numbers: Dictionary = tier1.numbers()
	assert_eq([numbers["mend"], numbers["mend_all"], numbers["jumps"], numbers["jump_reach"]], [3, false, 0, 0])
	numbers = jar.numbers()
	assert_eq([numbers["mend"], numbers["mend_all"], numbers["jumps"], numbers["jump_reach"]], [0, false, 2, 150])
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["jumps"], 0, "absent is 0")
	var copy: TowerStats = cat.tower(SHED).stats(3, 1).copy()
	assert_eq([copy.mend, copy.mend_all], [3, true], "copy() keeps them")
	assert_eq(cat.tower(JAR).stats(2, -1).copy().jumps, 2)


func test_hostile_jumps_are_refused() -> void:
	var cases: Array = [
		{"jumps": 0}, {"jumps": 11}, {"jumps": 1.5}, {"jumps": "2"}, {"jump_reach": 0}, {"jump_reach": 1001},
		{"jumps": null}, {"jump_reach": null}, {"splash": 50}, {"targets": 2}, {"pulse": true}, {"line": 80},
		{"lure_ms": 1000, "hits": "air"},
	]
	for change: Dictionary in cases:
		assert_false(Rx.problems_with("firefly_jar", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Rx.problems_with("firefly_jar", 0, {"jumps": null, "jump_reach": null}),
		"jumps are on every stat block or on none"), "jumps are part of the way of attacking")
	assert_true(_has(Rx.problems_with("firefly_jar", 9, {"jumps": null, "jump_reach": null}),
		"jumps are on every stat block or on none"), "tiers 4 to 6 too")
	assert_true(_has(Rx.problems_with("firefly_jar", 0, {"splash": 50}), "jumps come with one target"))
	for edge: Dictionary in [{"jumps": 1, "jump_reach": 1}, {"jumps": 10, "jump_reach": 1000}, {"targets": 1}, {"splash": 0}]:
		assert_true(Rx.problems_with("firefly_jar", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# Only attack blocks hold jumps.
	assert_true(_has(Rx.problems_with("tinkers_shed", 0, {"jumps": 2, "jump_reach": 150}), "unknown key jumps"))
	var files: Array = Rx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "lullaby_bell":
			tower["tiers"][0]["jumps"] = 2
			tower["tiers"][0]["jump_reach"] = 150
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "unknown key jumps"), "a Bell has no jumps")


func test_hostile_mends_are_refused() -> void:
	var cases: Array = [
		{"mend": null}, {"mend": 0}, {"mend": 100001}, {"mend": 2.5}, {"reload_ms": null}, {"reload_ms": 75},
		{"reach": null}, {"mend_all": "yes"}, {"mend_all": 1}, {"hits": "both"}, {"damage": 5}, {"boost_pct": 10},
		{"health": 0}, {"cost": 15},
	]
	for change: Dictionary in cases:
		assert_false(Rx.problems_with("tinkers_shed", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Rx.problems_with("tinkers_shed", 0, {"health": null}), "health is on every stat block or on none"))
	for edge: Dictionary in [{"mend": 1}, {"mend": 100000}, {"mend_all": false}, {"mend_all": true}]:
		assert_true(Rx.problems_with("tinkers_shed", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# An attack block holds no mend, and a kind no region has is refused.
	assert_true(_has(Rx.problems_with("firefly_jar", 0, {"mend": 3}), "unknown key mend"))
	assert_true(_has(Rx.problems_with("firefly_jar", 0, {"mend_all": true}), "unknown key mend_all"))
	var files: Array = Rx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "tinkers_shed":
			tower["kind"] = "lantern"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_cards_keep_a_jar_on_one_target_with_no_splash() -> void:
	var effects: Array[Dictionary] = [
		{"type": "tower_add", "tower": "firefly_jar", "stat": "targets", "amount": 2},
		{"type": "tower_add", "tower": "firefly_jar", "stat": "splash", "amount": 100},
		{"type": "tower_add", "tower": "firefly_jar", "stat": "damage", "amount": 4},
	]
	var out: TowerStats = Modifiers.tower_stats(cat.tower(JAR).stats(1, -1), JAR, Modifiers.normalize_all(effects), true)
	assert_eq([out.targets, out.splash, out.damage, out.jumps, out.jump_reach], [1, 0, 10, 2, 150])
	var shed_effects: Array[Dictionary] = [{"type": "tower_add", "tower": "tinkers_shed", "stat": "reach", "amount": 50}]
	var shed: TowerStats = Modifiers.tower_stats(cat.tower(SHED).stats(1, -1), SHED, Modifiers.normalize_all(shed_effects), true)
	assert_eq([shed.reach, shed.mend, shed.reload_ms], [200, 3, 1000], "a reach card widens a shed's mends")


func test_the_creatures_of_region_9_hurt_towers() -> void:
	assert_eq(cat.enemy(&"gnawler").tower_attack, {"damage": 5, "reach": 150, "every_ms": 2000, "pick": &"nearest"})
	assert_eq(cat.enemy(&"rumblefoot").tower_attack, {"damage": 20, "reach": 150, "every_ms": 5000, "pick": &"all"})
	assert_eq(cat.enemy(&"rumblefoot").release["enemy"], &"gnawler")
	assert_true(cat.hurts_towers(&"gnawler"))
	assert_true(cat.hurts_towers(&"rumblefoot"))
	assert_false(cat.hurts_towers(&"test_post"))


# Jumps (15.22).

func test_a_spark_hits_its_target_then_jumps_to_the_nearest() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post", "test_post"])
	if b == null:
		return
	for k: int in 4:
		Rx.put(b, b.enemies[k], Vector2i(1 + k, 2))
	_place(b, JAR_CELL, JAR)
	var ids: Array = _fired_ids(_shoot(b))
	# First aims at [4, 2]; the spark jumps to [3, 2], then [2, 2]; two jumps at tier 1.
	assert_eq(ids, [b.enemies[3].id, b.enemies[2].id, b.enemies[1].id])
	var healths: Array = []
	for e: EnemyState in b.enemies:
		healths.append(e.max_health - e.health)
	assert_eq(healths, [0, 6, 6, 6], "each jump is a full hit")


func test_a_jump_measures_from_the_one_just_hit_and_ties_go_to_the_lower_id() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post", "test_post"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(4, 2))                          # the target
	Rx.put(b, b.enemies[1], Vector2i(3, 2), Vector2i(0, 3000))       # 20,224 from it
	Rx.put(b, b.enemies[2], Vector2i(3, 2), Vector2i(0, -3000))      # 20,224 from it, and 6,000 from [1]
	Rx.put(b, b.enemies[3], Vector2i(2, 2))
	_place(b, JAR_CELL, JAR)
	var ids: Array = _fired_ids(_shoot(b))
	assert_eq(ids, [b.enemies[0].id, b.enemies[1].id, b.enemies[2].id], "the tie to the lower id, then the nearest to it")


func test_a_jump_reaches_exactly_its_jump_reach_and_never_comes_back() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(4, 2))                          # the target, at (90,000, 50,000)
	Rx.put(b, b.enemies[1], Vector2i(3, 2), Vector2i(-10000, 0))     # exactly 30,000 away
	Rx.put(b, b.enemies[2], Vector2i(5, 2), Vector2i(10001, 0))      # 30,001 away, and out of the jar's range
	_place(b, JAR_CELL, JAR)
	assert_eq(_fired_ids(_shoot(b)), [b.enemies[0].id, b.enemies[1].id], "30,001 is out of jump reach; no jump goes back")
	var lone: Battle = _crowd(["test_post"])
	if lone == null:
		return
	Rx.put(lone, lone.enemies[0], Vector2i(3, 2))
	_place(lone, JAR_CELL, JAR)
	assert_eq(_fired_ids(_shoot(lone)), [lone.enemies[0].id], "with nothing in jump reach the spark stops")


func test_a_bubble_blocks_a_jump_and_the_spark_jumps_on() -> void:
	var b: Battle = _crowd(["test_post", "test_soap", "test_shell"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(4, 2))
	Rx.put(b, b.enemies[1], Vector2i(3, 2))
	Rx.put(b, b.enemies[2], Vector2i(2, 2))
	_place(b, JAR_CELL, JAR)
	b.take_events()
	var events: Array[Dictionary] = _shoot(b)
	assert_eq(_fired_ids(events), [b.enemies[0].id, b.enemies[1].id, b.enemies[2].id])
	assert_eq(events[0]["kind"], &"fired", "the shot comes before what its hits send")
	assert_eq(Fx.events_of(events, &"popped").size(), 1)
	assert_eq(b.enemies[1].health, b.enemies[1].max_health, "the bubble took the hit")
	assert_false(b.enemies[1].bubble)
	assert_eq(b.enemies[2].max_health - b.enemies[2].health, 2, "armor counts: 6 less 4")


func test_jumps_reach_hidden_creatures_and_flyers_and_skip_the_downed() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "mistwisp", "test_flier"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(4, 2))
	Rx.put(b, b.enemies[1], Vector2i(3, 2))                          # beside the Mistwisp: hidden
	Rx.put(b, b.enemies[2], Vector2i(2, 2))
	b.enemies[3].pos = Sim.center(Vector2i(2, 2)) + Vector2i(0, -25000)   # a flyer 25,000 from the Mistwisp
	b.enemies[2].health = 0                                           # down this tick: no jump lands on it
	_place(b, JAR_CELL, JAR)
	var ids: Array = _fired_ids(_shoot(b))
	assert_true(b.enemies[1].hidden, "hidden by the mist")
	assert_eq(ids, [b.enemies[0].id, b.enemies[1].id], "the hidden one is hit; the downed Mistwisp is not")
	b.enemies[2].health = 50
	b.tower_at(JAR_CELL).reload = 0
	assert_eq(_fired_ids(_shoot(b)), [b.enemies[0].id, b.enemies[1].id, b.enemies[2].id], "two jumps at tier 1")
	b.upgrade_tower(JAR_CELL)
	b.upgrade_tower(JAR_CELL, 0)                                      # Firefly Swarm: 4 jumps
	b.tower_at(JAR_CELL).reload = 0
	assert_eq(_fired_ids(_shoot(b)), [b.enemies[0].id, b.enemies[1].id, b.enemies[2].id, b.enemies[3].id],
		"the spark jumps on to the flyer")


func test_a_jump_never_reaches_a_creature_the_jar_cannot_hit() -> void:
	var cat_ground: Catalog = Rx.catalog_with("firefly_jar", 0, {"hits": "ground"})
	assert_not_null(cat_ground)
	cat = cat_ground
	var b: Battle = _crowd(["test_post", "test_flier"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(4, 2))
	b.enemies[1].pos = Sim.center(Vector2i(4, 2)) + Vector2i(0, -5000)
	_place(b, JAR_CELL, JAR)
	assert_eq(_fired_ids(_shoot(b)), [b.enemies[0].id], "a jar that hits walkers never jumps to a flyer")


# The Tinker's Shed (15.22).

## A battle with tower damage in its first wave: one still creature that never attacks, a
## Tinker's Shed at [3, 1] and Bakeries (300 health, no shot) at `cells`.
func _shed_battle(cells: Array, tier: int = 1, spec: int = 0, damage: bool = true) -> Battle:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], damage, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, JAR_CELL, SHED, tier, spec)
	for cell: Vector2i in cells:
		_place(b, cell, &"bakery")
	assert_eq(b.start_next_wave(), Battle.DONE)
	return b


func test_a_shed_mends_the_most_hurt_tower_by_share_on_its_beat() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1), Vector2i(4, 1)])
	if b == null:
		return
	b.tower_at(Vector2i(2, 1)).health = 150                           # half
	b.tower_at(Vector2i(4, 1)).health = 141                           # 0.47
	var log: Array = Fx.log_ticks(b, 80)
	var mends: Array = Fx.of_kind(log, &"mended")
	assert_eq(Fx.ticks(mends), [0, 19, 39, 59, 79] as Array[int], "on its first tick, then every second")
	assert_eq(mends[0][1], {"kind": &"mended", "cell": JAR_CELL, "cells": [Vector2i(4, 1)] as Array[Vector2i]})
	var order: Array = []
	for entry: Array in mends:
		order.append(entry[1]["cells"][0])
	# [4, 1] climbs 141, 144, 147, 150; at 150 each it ties, and the tie goes to spot order.
	assert_eq(order, [Vector2i(4, 1), Vector2i(4, 1), Vector2i(4, 1), Vector2i(2, 1), Vector2i(4, 1)])
	assert_eq([b.tower_at(Vector2i(2, 1)).health, b.tower_at(Vector2i(4, 1)).health], [153, 153])


func test_a_share_compares_health_against_each_max() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1)])
	if b == null:
		return
	_place(b, Vector2i(4, 1), &"sling_post")
	b.tower_at(Vector2i(2, 1)).health = 120                           # a Bakery at 120 of 300: 0.40
	b.tower_at(Vector2i(4, 1)).health = 41                            # a Sling Post at 41 of 100: 0.41
	b.step()
	assert_eq(Fx.events_of(b.take_events(), &"mended")[0]["cells"], [Vector2i(2, 1)] as Array[Vector2i])
	assert_eq(b.tower_at(Vector2i(2, 1)).health, 123)


func test_a_shed_never_mends_itself_a_knocked_out_tower_or_one_out_of_reach() -> void:
	var b: Battle = _shed_battle([Vector2i(1, 1), Vector2i(2, 1)])
	if b == null:
		return
	var shed: TowerState = b.tower_at(JAR_CELL)
	shed.health = 50
	b.tower_at(Vector2i(1, 1)).health = 10                            # 2 tiles away, out of its 1.5
	var out: TowerState = b.tower_at(Vector2i(2, 1))
	out.health = 0
	out.knocked_out = true
	b._refresh_boosts()
	var log: Array = Fx.log_ticks(b, 30)
	assert_eq(Fx.of_kind(log, &"mended"), [], "nothing it may mend")
	assert_eq(shed.reload, 0, "with nothing to mend its timer waits at 0")
	assert_eq([shed.health, b.tower_at(Vector2i(1, 1)).health, out.health], [50, 10, 0])
	out.knocked_out = false
	out.health = 299
	b._refresh_boosts()
	b.step()
	assert_eq(Fx.events_of(b.take_events(), &"mended").size(), 1, "it acts the tick something can be mended")
	assert_eq(out.health, 300, "never above its max")


func test_a_knocked_out_shed_waits_and_gets_no_boost() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1), Vector2i(4, 1)])
	if b == null:
		return
	var shed: TowerState = b.tower_at(JAR_CELL)
	assert_eq([shed.got_pct, shed.got_damage], [0, 0], "a Bakery never boosts a support tower")
	assert_eq(b.tower_at(Vector2i(2, 1)).boosting, 0)
	b.tower_at(Vector2i(4, 1)).health = 200
	b.step()
	b.take_events()
	assert_eq(shed.reload, 95000)
	shed.health = 0
	shed.knocked_out = true
	b._refresh_boosts()
	var log: Array = Fx.log_ticks(b, 40)
	assert_eq(Fx.of_kind(log, &"mended"), [])
	assert_eq(shed.reload, 95000, "its timer waits")
	assert_eq(b.set_aim(JAR_CELL, TowerState.Aim.LAST), &"no_aim", "a support tower has no targeting")


func test_patch_crew_mends_every_damaged_tower_in_reach() -> void:
	var b: Battle = _shed_battle([Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1), Vector2i(5, 1)], 3, 1)
	if b == null:
		return
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(5, 1)]:
		b.tower_at(cell).health = 200
	b.tower_at(Vector2i(4, 1)).health = 299
	b.step()
	var mends: Array[Dictionary] = Fx.events_of(b.take_events(), &"mended")
	assert_eq(mends.size(), 1)
	assert_eq(mends[0]["cells"], [Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1), Vector2i(5, 1)] as Array[Vector2i],
		"every one in its 2.0 tiles, in spot order")
	assert_eq([b.tower_at(Vector2i(1, 1)).health, b.tower_at(Vector2i(4, 1)).health], [203, 300])


func test_two_sheds_mend_each_other() -> void:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], true, {}, cat)
	if b == null:
		return
	_place(b, Vector2i(2, 1), SHED)
	_place(b, JAR_CELL, SHED)
	b.tower_at(Vector2i(2, 1)).health = 60
	b.tower_at(JAR_CELL).health = 70
	b.start_next_wave()
	b.step()
	var mends: Array[Dictionary] = Fx.events_of(b.take_events(), &"mended")
	assert_eq(mends.size(), 2)
	assert_eq([mends[0]["cell"], mends[0]["cells"], mends[1]["cell"], mends[1]["cells"]],
		[Vector2i(2, 1), [JAR_CELL] as Array[Vector2i], JAR_CELL, [Vector2i(2, 1)] as Array[Vector2i]], "in spot order")
	assert_eq([b.tower_at(Vector2i(2, 1)).health, b.tower_at(JAR_CELL).health], [63, 73])


func test_a_shed_does_nothing_without_tower_damage_or_outside_a_wave() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1)], 1, 0, false)
	if b == null:
		return
	assert_eq(b.tower_at(Vector2i(2, 1)).health, 0, "no health without tower damage")
	assert_eq(Fx.of_kind(Fx.log_ticks(b, 60), &"mended"), [])
	assert_eq(b.tower_numbers(JAR_CELL)["mend"], 3, "its numbers still show")
	var c: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_post", 1)]}], true, {}, cat)
	if c == null:
		return
	_place(c, JAR_CELL, SHED)
	_place(c, Vector2i(2, 1), &"bakery")
	c.tower_at(Vector2i(2, 1)).health = 100
	c.step()
	assert_eq(c.tower_at(Vector2i(2, 1)).health, 100, "a build phase passes no time")


func test_card_and_upgrade_keep_the_beat_within_its_reload() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1)])
	if b == null:
		return
	b.tower_at(Vector2i(2, 1)).health = 100
	b.step()
	var shed: TowerState = b.tower_at(JAR_CELL)
	assert_eq(shed.reload, 95000)
	var card: Array[Dictionary] = [{"type": "tower_add", "tower": "tinkers_shed", "stat": "reload_ms", "amount": -500}]
	assert_eq(b.add_effects(card, false), Battle.DONE)
	assert_eq(shed.stats.reload_ms, 500)
	assert_eq(shed.reload, 50000, "a shorter reload never leaves the beat above it")
	assert_not_null(Fx.restored(b), "and the game saves and loads")


# The Gnawler and Rumblefoot (EXPANSION2 5.2, 7.3): S14's attacks and today's release.

func test_a_gnawler_bites_the_nearest_tower_on_its_fortieth_tick() -> void:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("gnawler", 1)]}], true, {}, cat)
	if b == null:
		return
	_place(b, Vector2i(1, 1), &"bakery")
	_place(b, Vector2i(3, 3), &"bakery")
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 40), &"tower_hit")
	assert_eq(Fx.ticks(hits), [39] as Array[int])
	var gnawler: EnemyState = b.enemies[0]
	assert_eq(hits[0][1], {"kind": &"tower_hit", "cell": Vector2i(1, 1), "tower": &"bakery", "id": gnawler.id,
		"enemy": &"gnawler", "damage": 5, "health": 295}, "5 at every strength, and the event names the tower")


func test_rumblefoot_stomps_every_tower_in_reach() -> void:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("rumblefoot", 1)]}], true, {}, cat)
	if b == null:
		return
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 3), Vector2i(2, 3)]:
		_place(b, cell, &"bakery")
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 200), &"tower_hit")
	var seen: Array = []
	for entry: Array in hits:
		seen.append([entry[0], entry[1]["cell"], entry[1]["damage"], entry[1]["enemy"]])
	assert_eq(seen, [
		[99, Vector2i(1, 1), 20, &"rumblefoot"],
		[199, Vector2i(1, 1), 20, &"rumblefoot"], [199, Vector2i(2, 1), 20, &"rumblefoot"],
		[199, Vector2i(1, 3), 20, &"rumblefoot"], [199, Vector2i(2, 3), 20, &"rumblefoot"],
	], "every 5 s, every tower within 1.5 tiles, in spot order")
	assert_eq(b.tower_at(Vector2i(1, 1)).health, 260)
	assert_eq(b.tower_at(Vector2i(3, 1)).health, 300, "[3, 1] stays out of reach")


func test_rumblefoot_lets_out_four_gnawlers_at_half_health_and_they_bite() -> void:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("rumblefoot", 1)]}], true, {}, cat)
	if b == null:
		return
	_place(b, Vector2i(1, 1), &"bakery")
	b.start_next_wave()
	Fx.steps(b, 10)
	var boss: EnemyState = b.enemies[0]
	boss.health = boss.max_health / 2
	var log: Array = Fx.log_ticks(b, 25)
	var released: Array = Fx.of_kind(log, &"released")
	assert_eq(released.size(), 1)
	assert_eq([released[0][1]["enemy"], released[0][1]["count"]], [&"gnawler", 4])
	var gnawlers: Array[EnemyState] = []
	for e: EnemyState in b.enemies:
		if e.type == &"gnawler":
			gnawlers.append(e)
	assert_eq(gnawlers.size(), 4, "0.3 s apart from the next tick")
	assert_eq(gnawlers[0].attack_left, 200000 - 5000 * 24, "each runs its own bite timer from when it appears")
	assert_eq(gnawlers[3].attack_left, 200000 - 5000 * 6)
	assert_not_null(Fx.restored(b), "the release saves and loads")


# Saves (15.23): nothing new is saved, the beat is checked, and a game saved mid-wave
# plays on equal.

func test_a_shed_save_keeps_its_beat_within_its_reload() -> void:
	var b: Battle = _shed_battle([Vector2i(2, 1)])
	if b == null:
		return
	b.tower_at(Vector2i(2, 1)).health = 100
	b.step()
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_eq(data["towers"][1]["type"], "tinkers_shed", "the shed is second in spot order")
	var keys: Array = (data["towers"][1] as Dictionary).keys()
	keys.sort()
	assert_eq(keys, ["aim", "cell", "doze_ticks", "health", "reload", "spec", "spent_before", "spent_now", "tier", "type"],
		"no new tower key")
	for good: int in [0, 100000]:
		var item: Dictionary = data.duplicate(true)
		item["towers"][1]["reload"] = good
		assert_not_null(Battle.from_data(item, cat), "reload %d" % good)
	for bad: Variant in [100001, -1]:
		var item: Dictionary = data.duplicate(true)
		item["towers"][1]["reload"] = bad
		assert_null(Battle.from_data(item, cat), "reload %s refused" % str(bad))
	var dozing: Dictionary = data.duplicate(true)
	dozing["towers"][1]["doze_ticks"] = 5
	assert_null(Battle.from_data(dozing, cat), "a support tower never dozes")


## Region 9's towers and creatures: a Firefly Jar and a Firefly Swarm, a Tinker's Shed and
## a Patch Crew, Bakeries and Sling Posts; Gnawlers and Rumblefoot, whose stomps and bites
## the sheds mend.
func _region9_battle() -> Battle:
	var waves: Array = [
		{"strength": 50, "groups": [Fx.group("rumblefoot", 1), Fx.group("gnawler", 12, 500, 600)]},
		{"strength": 50, "groups": [Fx.group("gnawler", 10, 0, 400)]},
	]
	var b: Battle = Rx.battle(Rx.ROW_GRID, waves, true, {}, cat)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, Vector2i(1, 1), SHED, 3, 1)
	_place(b, Vector2i(2, 1), &"bakery")
	_place(b, JAR_CELL, JAR, 2)
	_place(b, Vector2i(4, 1), SHED, 4, 0)
	_place(b, Vector2i(1, 3), &"sling_post", 2)
	_place(b, Vector2i(3, 3), JAR, 5, 0)
	_place(b, Vector2i(5, 3), &"sling_post")
	_place(b, Vector2i(5, 1), JAR, 6, 1)
	_place(b, Vector2i(2, 3), JAR, 3, 0)
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region9_battle()
	if b == null:
		return
	b.start_next_wave()
	var kinds: Dictionary = {}
	for entry: Array in Fx.log_ticks(b, 180):
		kinds[entry[1]["kind"]] = true
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the copy is the same game")
	var plain: Array = []
	var resumed: Array = []
	for i: int in 2000:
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
	for kind: StringName in [&"fired", &"mended", &"tower_hit", &"released", &"defeated"]:
		assert_true(kinds.has(kind), "the game had %s" % kind)
	var jumped: bool = false
	for event: Dictionary in plain:
		jumped = jumped or (event["kind"] == &"fired" and event["tower"] == JAR and (event["targets"] as Array).size() > 1)
	assert_true(jumped, "a spark jumped")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region9_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 3000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])
