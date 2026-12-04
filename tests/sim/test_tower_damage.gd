# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Tower damage (docs/ARCHITECTURE.md 15.5, 15.22 step 2(i), 15.23; EXPANSION2 5): the data
## and its checks, the switch, health, the attack timer, the three picks, knock-outs,
## repairs, selling, the events, queries and save keys. Proven on test creatures
## (damage_fixtures.gd): no real creature attacks towers yet.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")

const NEAR_W: Vector2i = Vector2i(2, 1)                # 1.41 tiles from the entrance's center
const NEAR_E: Vector2i = Vector2i(4, 1)
const FAR_W: Vector2i = Vector2i(1, 1)                 # 2.24 tiles
const FAR_E: Vector2i = Vector2i(5, 1)

var cat: Catalog = null


func before_each() -> void:
	cat = Dx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## The ticks (before each step) on which `kind` was sent, over n ticks.
func _ticks(b: Battle, kind: StringName, n: int) -> Array[int]:
	return Fx.ticks(Fx.of_kind(Fx.log_ticks(b, n), kind))


func _place(b: Battle, cells: Array, type: StringName) -> void:
	for cell: Vector2i in cells:
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])


# Data (15.5, 15.21).

func test_the_fixture_catalog_loads_and_reads_the_attack() -> void:
	assert_not_null(cat, "the damage fixture loads")
	if cat == null:
		return
	assert_eq(cat.enemy(&"test_biter").tower_attack, {"damage": 5, "reach": 150, "every_ms": 2000, "pick": &"nearest"})
	assert_eq(cat.enemy(&"test_grabber").tower_attack["pick"], &"costly")
	assert_eq(cat.enemy(&"test_stomper").tower_attack["pick"], &"all")
	assert_eq(cat.enemy(&"scamp").tower_attack, {}, "none is {}")
	assert_eq(cat.tower(&"sling_post").stats(1, -1).health, 100)
	assert_eq(cat.tower(&"sling_post").stats(6, 1).health, 100)
	assert_eq(cat.tower(&"bakery").stats(2, -1).health, 450)
	assert_eq(cat.tower(StringName(Dx.NO_HEALTH)).stats(1, -1).health, 0, "no health is 0")
	assert_eq(cat.tower(&"sling_post").stats(1, -1).numbers()["max_health"], 100, "numbers() hold max_health")
	assert_eq(cat.tower(StringName(Dx.NO_HEALTH)).stats(1, -1).numbers()["max_health"], 0, "no health: max_health 0")


func test_hostile_tower_attacks_are_refused() -> void:
	var cases: Array = [
		{"damage": 0}, {"damage": 100001}, {"damage": 1.5}, {"damage": "5"},
		{"reach": 0}, {"reach": 1001}, {"every_ms": 75}, {"every_ms": 0}, {"every_ms": 600050},
		{"pick": "far"}, {"pick": 1}, {"pick": null}, {"extra": 1},
	]
	for change: Dictionary in cases:
		var files: Array = Dx.stats_files()
		for item: Dictionary in files[1]["enemies"]:
			if item["id"] == "test_biter":
				(item["tower_attack"] as Dictionary).merge(change, true)
		assert_false(Catalog.check(files[0], files[1], files[2]).is_empty(), "refused: %s" % str(change))
	for bad: Variant in [{"damage": 5, "reach": 150, "every_ms": 2000}, [], "bite", 5, null]:
		var files: Array = Dx.stats_files()
		for item: Dictionary in files[1]["enemies"]:
			if item["id"] == "test_biter":
				item["tower_attack"] = bad
		assert_false(Catalog.check(files[0], files[1], files[2]).is_empty(), "refused: %s" % str(bad))
	var edges: Array = [{"damage": 1, "reach": 1, "every_ms": 50}, {"damage": 100000, "reach": 1000, "every_ms": 600000}]
	for change: Dictionary in edges:
		assert_not_null(Dx.catalog_with("test_biter", {}, change), "allowed: %s" % str(change))


func test_tower_health_is_on_every_block_or_none() -> void:
	var files: Array = Dx.stats_files()
	files[0]["towers"][0]["specs"][1]["high_tiers"][2].erase("health")
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "health is on every stat block or on none"))
	for bad: Variant in [0, 100001, -5, 2.5, "100", true]:
		files = Dx.stats_files()
		files[0]["towers"][0]["tiers"][0]["health"] = bad
		assert_false(Catalog.check(files[0], files[1], files[2]).is_empty(), "health %s refused" % str(bad))
	files = Dx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "sling_post":
			for t: Dictionary in tower["tiers"]:
				t["health"] = 100000
	assert_true(Catalog.check(files[0], files[1], files[2]).is_empty(), "100,000 is allowed")


func test_rules_hold_the_repair_and_score_keys() -> void:
	var rules: GameRules = Fx.catalog().rules
	assert_eq([rules.repair_pct, rules.score_life_pct, rules.score_relaxed_pct], [40, 20, 50])
	for key: String in ["repair_pct", "score_life_pct", "score_relaxed_pct"]:
		var files: Array = Fx.stats_files()
		files[2].erase(key)
		assert_true(_has(Catalog.check(files[0], files[1], files[2]), key), "%s is required" % key)
	var bad: Array = [["repair_pct", -1], ["repair_pct", 1001], ["score_life_pct", 0], ["score_life_pct", 1001],
		["score_relaxed_pct", 0], ["score_relaxed_pct", 101], ["repair_pct", 4.5]]
	for item: Array in bad:
		var files: Array = Fx.stats_files()
		files[2][item[0]] = item[1]
		assert_false(Catalog.check(files[0], files[1], files[2]).is_empty(), "%s %s refused" % item)
	var good: Array = [["repair_pct", 0], ["repair_pct", 1000], ["score_life_pct", 1], ["score_relaxed_pct", 100]]
	for item: Array in good:
		var files: Array = Fx.stats_files()
		files[2][item[0]] = item[1]
		assert_true(Catalog.check(files[0], files[1], files[2]).is_empty(), "%s %s allowed" % item)


func test_hurts_towers_follows_splits_summons_and_releases() -> void:
	for id: StringName in [&"test_biter", &"test_grabber", &"test_stomper", &"test_dropper"]:
		assert_true(cat.hurts_towers(id), "%s attacks" % id)
	assert_true(cat.hurts_towers(&"test_puffbiter"), "splits into biters")
	assert_true(cat.hurts_towers(&"test_biter_boss"), "summons biters")
	assert_true(cat.hurts_towers(&"test_moth_mother"), "releases droppers")
	for id: StringName in [&"scamp", &"puffball", &"grumblesack", &"old_tusk", &"nobody", &""]:
		assert_false(cat.hurts_towers(id), "%s does not" % id)
	# Regions 1 to 8 never have tower damage (Bart, 2026-12-02): no creature they bring hurts towers.
	var real: Catalog = Fx.catalog()
	for id: StringName in real.enemy_ids():
		# The region 9, 10, 12, 14, 15 and 16 creatures that do (EXPANSION2 4.1, 5.2): bites, throws, bursts, drops, grabs and stomps.
		assert_eq(real.hurts_towers(id), [&"gnawler", &"rumblefoot", &"lobber", &"cragback", &"popthorn", &"boomtum", &"dropper", &"squallwing", &"goldnose", &"grabblepaws", &"old_midnight"].has(id), "real creature %s" % id)


# The switch (15.5).

func test_tower_damage_is_read_written_only_when_true_and_checked() -> void:
	var data: Dictionary = Fx.level_data(Dx.PICK_GRID, Dx.wave_of("test_biter"), {"tower_damage": true})
	var level: LevelData = LevelData.from_data(data, cat)
	assert_not_null(level)
	assert_true(level.tower_damage)
	assert_eq(level.to_data()["tower_damage"], true)
	assert_true(LevelData.from_data(level.to_data(), cat).tower_damage, "round trip")
	var plain: LevelData = LevelData.from_data(Fx.level_data(Dx.PICK_GRID, Dx.wave_of("test_biter")), cat)
	assert_false(plain.tower_damage, "off by default")
	assert_false(plain.to_data().has("tower_damage"), "written only when true")
	var off: Dictionary = data.duplicate(true)
	off["tower_damage"] = false
	assert_false(LevelData.from_data(off, cat).to_data().has("tower_damage"), "false is not written")
	for bad: Variant in [1, "true", null, []]:
		var wrong: Dictionary = data.duplicate(true)
		wrong["tower_damage"] = bad
		assert_null(LevelData.from_data(wrong, cat), "tower_damage %s refused" % str(bad))
	var offers: Dictionary = data.duplicate(true)
	offers["towers"] = ["sling_post", Dx.NO_HEALTH]
	assert_true(_has(LevelData.check(offers, cat), "has no health"), "a tower without health is refused")
	offers["tower_damage"] = false
	assert_true(LevelData.check(offers, cat).is_empty(), "allowed without tower damage")


func test_without_the_switch_nothing_happens() -> void:
	var b: Battle = Fx.battle(Dx.PICK_GRID, Dx.wave_of("test_stomper"), {"start_gold": 10000}, cat)
	_place(b, [NEAR_W, NEAR_E], &"sling_post")
	var tower: TowerState = b.tower_at(NEAR_W)
	assert_eq(tower.health, 0, "health is 0 and unused")
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 400)
	for kind: StringName in [&"tower_hit", &"knocked_out"]:
		assert_eq(Fx.of_kind(log, kind).size(), 0, "no %s" % kind)
	assert_eq(b.enemies[0].attack_left, 0, "no timer")
	var numbers: Dictionary = b.tower_numbers(NEAR_W)
	assert_eq([numbers["health"], numbers["repair"], numbers["knocked_out"], numbers["max_health"]], [0, 0, false, 100])
	assert_eq(b.repair_cost(NEAR_W), 0)
	assert_eq(b.repair_all_cost(), 0)
	assert_eq(b.repair_tower(NEAR_W), &"not_damaged")
	assert_eq(b.repair_all(), &"not_damaged")
	var saved: Dictionary = b.to_data()
	assert_false((saved["towers"][0] as Dictionary).has("health"))
	assert_false((saved["enemies"][0] as Dictionary).has("attack_left"))
	assert_false((saved["level"] as Dictionary).has("tower_damage"))


# Health (15.5).

func test_a_tower_is_built_at_full_health_and_upgrades_keep_the_damage() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(b, [NEAR_W], &"bakery")
	var bakery: TowerState = b.tower_at(NEAR_W)
	assert_eq(bakery.health, 300)
	assert_false(bakery.knocked_out)
	bakery.health = 200                                  # 100 damage taken
	assert_eq(b.upgrade_tower(NEAR_W), Battle.DONE)
	assert_eq(bakery.health, 350, "450 less the 100 taken (EXPANSION2 5.3)")
	assert_eq(b.upgrade_tower(NEAR_W, 1), Battle.DONE)
	assert_eq(bakery.health, 350, "450 to 450")
	assert_eq(b.upgrade_tower(NEAR_W), Battle.DONE)
	assert_eq(bakery.health, 800, "900 less 100")
	# A card that lowers max health: at least 1, never below.
	assert_eq(b.add_effects([{"type": "tower_add", "tower": "bakery", "stat": "health", "amount": -1000}] as Array[Dictionary], false), Battle.DONE)
	assert_eq(bakery.stats.health, 1, "max health never below 1")
	assert_eq(bakery.health, 1, "at least 1")
	assert_eq(b.add_effects([{"type": "tower_add", "tower": "bakery", "stat": "health", "amount": 500}] as Array[Dictionary], false), Battle.DONE)
	assert_eq([bakery.stats.health, bakery.health], [400, 400], "900 - 1000 + 500; it had no damage left at a max of 1")
	_place(b, [NEAR_E], &"sling_post")
	var sling: TowerState = b.tower_at(NEAR_E)
	sling.health = 70
	assert_eq(b.add_effects([{"type": "tower_add", "tower": "sling_post", "stat": "health", "amount": 50}] as Array[Dictionary], false), Battle.DONE)
	assert_eq([sling.stats.health, sling.health], [150, 120], "a card that raises max health keeps the damage")


func test_add_tower_needs_health_in_a_damage_battle() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	var no_health: Array[Dictionary] = [{"type": "add_tower", "tower": Dx.NO_HEALTH}]
	assert_eq(b.add_effects(no_health, false), &"bad_effect")
	assert_true(b.card_effects.is_empty())
	var plain: Battle = Fx.battle(Dx.PICK_GRID, Dx.wave_of("scamp"), {}, cat)
	assert_eq(plain.add_effects(no_health, false), Battle.DONE, "fine without tower damage")
	var saved: Dictionary = b.to_data()
	saved["effects"] = no_health
	assert_null(Battle.from_data(JSON.parse_string(JSON.stringify(saved)), cat), "refused in a save too")


# The attack timer (15.5).

func test_the_first_attack_comes_a_full_every_after_the_creature_appears() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(b, [NEAR_W], &"bakery")
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 125)
	var hits: Array = Fx.of_kind(log, &"tower_hit")
	assert_eq(Fx.ticks(hits), [39, 79, 119] as Array[int], "every_ms 2000 is 40 ticks, the spawn tick included")
	var event: Dictionary = hits[0][1]
	assert_eq(event, {"kind": &"tower_hit", "cell": NEAR_W, "tower": &"bakery", "id": b.enemies[0].id, "enemy": &"test_biter", "damage": 5, "health": 295})
	assert_eq(b.tower_at(NEAR_W).health, 285)
	var biter: EnemyState = b.enemies[0]
	assert_true(biter.attack_left >= 1 and biter.attack_left <= 200000, "between ticks: 1 to every_ms * 100")


func test_at_50_ms_it_attacks_every_tick_and_never_twice() -> void:
	var quick: Catalog = Dx.catalog_with("test_biter", {"health": 100000}, {"every_ms": 50})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, quick)
	_place(b, [NEAR_W], &"bakery")
	b.start_next_wave()
	assert_eq(_ticks(b, &"tower_hit", 4), [0, 1, 2, 3] as Array[int], "from its first tick on")
	assert_eq(b.enemies[0].attack_left, 5000, "back to every_ms * 100 after each attack")
	var slowed: EnemyState = b.enemies[0]
	slowed.slow_pct = 90
	slowed.slow_ticks = 1000
	assert_eq(_ticks(b, &"tower_hit", 20), [13, 23] as Array[int], "at 500 a tick: every tenth tick")


func test_a_slow_slows_the_timer_and_a_nap_stops_it() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(b, [NEAR_W], &"bakery")
	b.start_next_wave()
	b.step()                                             # tick 0: 5,000 off
	var biter: EnemyState = b.enemies[0]
	assert_eq(biter.attack_left, 195000)
	biter.slow_pct = 50
	biter.slow_ticks = 10000
	b.take_events()
	# 195,000 at 2,500 a tick: 78 more ticks, so tick 78.
	assert_eq(_ticks(b, &"tower_hit", 100), [78] as Array[int])
	var napper: Catalog = Dx.catalog_with("test_biter", {"nap_ms": 2000})
	var n: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, napper)
	_place(n, [NEAR_W], &"bakery")
	n.start_next_wave()
	n.step()
	var sleeper: EnemyState = n.enemies[0]
	sleeper.napped = true
	sleeper.nap_ticks = 20                               # it wakes in tick 20, so ticks 1 to 19 do not count
	n.take_events()
	assert_eq(_ticks(n, &"tower_hit", 100), [58, 98] as Array[int], "19 ticks later than 39, then every 40")


func test_an_attack_out_of_reach_is_lost_and_the_timer_goes_on() -> void:
	# A walker in a tunnel tile at its attack: lost, then the next one lands.
	var fast: Catalog = Dx.catalog_with("test_biter", {"speed": 100})
	var b: Battle = Dx.battle(Dx.TUNNEL_GRID, Dx.wave_of("test_biter"), {}, fast)
	_place(b, [Vector2i(2, 2)], &"bakery")
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 45)
	assert_eq(Fx.of_kind(log, &"tower_hit").size(), 0, "in the tunnel at tick 39: lost")
	assert_eq(b.enemies[0].attack_left, 200000 - 5 * 5000, "the timer started again at tick 39")
	var open: Array = Dx.PICK_GRID.duplicate()
	open[2] = "..o#o.."
	var c: Battle = Dx.battle(open, Dx.wave_of("test_biter"), {}, fast)
	_place(c, [Vector2i(2, 2)], &"bakery")
	c.start_next_wave()
	assert_eq(_ticks(c, &"tower_hit", 45), [39] as Array[int], "the same walk with no tunnel bites")
	# Dug under: lost too.
	var digger: Catalog = Dx.catalog_with("test_biter", {"dig_first_ms": 1000, "dig_every_ms": 600000, "dig_ms": 60000})
	var d: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, digger)
	_place(d, [NEAR_W], &"bakery")
	d.start_next_wave()
	assert_eq(_ticks(d, &"tower_hit", 200), [] as Array[int], "a dug creature bites nothing")
	assert_eq(d.tower_at(NEAR_W).health, 300)


func test_an_attack_with_no_tower_in_reach_does_nothing() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(b, [FAR_W, Vector2i(2, 6)], &"sling_post")
	b.start_next_wave()
	assert_eq(_ticks(b, &"tower_hit", 100), [] as Array[int])
	assert_eq(b.tower_at(FAR_W).health, 100)


# Picks (15.5).

func test_nearest_picks_the_nearest_working_tower_a_tie_to_spot_order() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, Dx.catalog_with("test_biter", {}, {"reach": 250}))
	_place(b, [FAR_W, NEAR_W, NEAR_E, FAR_E], &"bakery")
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 45), &"tower_hit")
	assert_eq(hits.size(), 1)
	assert_eq(hits[0][1]["cell"], NEAR_W, "[2, 1] and [4, 1] tie; [2, 1] comes first")
	b.tower_at(NEAR_W).health = 0
	b.tower_at(NEAR_W).knocked_out = true
	hits = Fx.of_kind(Fx.log_ticks(b, 40), &"tower_hit")
	assert_eq(hits[0][1]["cell"], NEAR_E, "a knocked out tower is never picked")


func test_costly_picks_the_most_paid_then_the_nearer_then_spot_order() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_grabber"))
	_place(b, [FAR_W, NEAR_W, NEAR_E, FAR_E], &"sling_post")
	assert_eq(b.upgrade_tower(FAR_E), Battle.DONE)
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 60)                  # every_ms 3000: tick 59
	assert_eq(Fx.of_kind(log, &"tower_hit")[0][1]["cell"], FAR_E, "the most paid, though further")
	b = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_grabber"))
	_place(b, [FAR_W, NEAR_W, NEAR_E, FAR_E], &"sling_post")
	b.upgrade_tower(FAR_E)
	b.upgrade_tower(FAR_W)
	b.start_next_wave()
	assert_eq(Fx.of_kind(Fx.log_ticks(b, 60), &"tower_hit")[0][1]["cell"], FAR_W, "paid and distance tie: spot order")
	b = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_grabber"))
	_place(b, [FAR_W, NEAR_W, NEAR_E, FAR_E], &"sling_post")
	b.upgrade_tower(FAR_E)
	b.upgrade_tower(FAR_W)
	b.upgrade_tower(NEAR_E)
	b.start_next_wave()
	assert_eq(Fx.of_kind(Fx.log_ticks(b, 60), &"tower_hit")[0][1]["cell"], NEAR_E, "paid ties: the nearer")


func test_all_hits_every_working_tower_in_reach_in_spot_order() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_stomper"))
	_place(b, [FAR_E, NEAR_E, NEAR_W, FAR_W, Vector2i(2, 6)], &"sling_post")
	b.tower_at(NEAR_E).health = 0
	b.tower_at(NEAR_E).knocked_out = true
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 100), &"tower_hit")   # every_ms 5000: tick 99
	var cells: Array = []
	for entry: Array in hits:
		cells.append(entry[1]["cell"])
		assert_eq(entry[0], 99)
		assert_eq([entry[1]["damage"], entry[1]["health"]], [20, 80])
	assert_eq(cells, [FAR_W, NEAR_W, FAR_E], "every working tower in reach, in spot order; [2, 6] is out of reach")


func test_a_flyer_attacks_from_where_it_flies() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_dropper"))
	_place(b, [NEAR_E, FAR_W], &"pumpkin_catapult")       # walkers only: it cannot hit back
	b.start_next_wave()
	var hits: Array = Fx.of_kind(Fx.log_ticks(b, 45), &"tower_hit")
	assert_eq(hits.size(), 1)
	assert_eq([hits[0][0], hits[0][1]["cell"], hits[0][1]["damage"]], [39, NEAR_E, 8])


# Knock-outs (15.5).

## Wave 1: one Biter that bites for 100. It knocks out the Catapult at [2, 1] at tick 39,
## and the Catapult at [4, 1] pops it. Returns the battle in the build phase after it.
func _knockout_build() -> Battle:
	var hard: Catalog = Dx.catalog_with("test_biter", {}, {"damage": 100})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter") + Dx.wave_of("test_biter"), {}, hard)
	_place(b, [NEAR_W, NEAR_E], &"pumpkin_catapult")
	assert_eq(b.start_next_wave(), Battle.DONE)
	Fx.run_wave(b, 1000)
	assert_eq(b.phase, Battle.Phase.BUILD)
	return b


func test_a_knock_out_stops_the_tower_and_keeps_it_on_its_spot() -> void:
	var hard: Catalog = Dx.catalog_with("test_biter", {}, {"damage": 150})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter") + Dx.wave_of("test_biter"),
		{"star3": {"kind": "towers_at_most", "value": 2}}, hard)
	_place(b, [NEAR_W, NEAR_E], &"pumpkin_catapult")
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 39)
	var west: TowerState = b.tower_at(NEAR_W)
	var reload_before: int = west.reload
	var biter_id: int = b.enemies[0].id
	log = Fx.log_ticks(b, 1)                             # tick 39
	assert_eq(log[0][1], {"kind": &"tower_hit", "cell": NEAR_W, "tower": &"pumpkin_catapult", "id": biter_id, "enemy": &"test_biter", "damage": 100, "health": 0},
		"the health lost, never below 0")
	assert_eq(log[1][1], {"kind": &"knocked_out", "cell": NEAR_W, "tower": &"pumpkin_catapult"})
	assert_true(west.knocked_out)
	assert_eq(west.health, 0)
	for entry: Array in log:
		if entry[1]["kind"] == &"fired":
			assert_ne(entry[1]["cell"], NEAR_W, "a knocked out tower fires no more in its own tick")
	Fx.run_wave(b)
	assert_eq(b.phase, Battle.Phase.BUILD, "[4, 1] popped the Biter")
	assert_true(west.knocked_out, "a build phase mends nothing")
	b.start_next_wave()
	log = Fx.log_ticks(b, 200)
	for entry: Array in log:
		if entry[1]["kind"] == &"fired":
			assert_ne(entry[1]["cell"], NEAR_W, "nor later")
	assert_eq(west.reload, reload_before, "its reload waits")
	assert_not_null(b.tower_at(NEAR_W), "it stays on its spot")
	assert_eq(b.upgrade_tower(NEAR_W), &"knocked_out")
	assert_eq(b.upgrade_options(NEAR_W)[0]["refusal"], &"knocked_out")
	assert_eq(b.set_aim(NEAR_W, TowerState.Aim.STRONG), Battle.DONE, "it can be aimed")
	assert_eq(b.tower_numbers(NEAR_W)["knocked_out"], true)
	assert_true(b.loses_star3(&"build", &"sling_post"), "it still counts for the star rules")


func test_knocked_out_comes_before_the_full_top() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(b, [NEAR_W], &"sling_post")
	for i: int in 5:
		b.upgrade_tower(NEAR_W, 0 if i == 1 else -1)
	assert_eq(b.tower_at(NEAR_W).tier, 6)
	assert_eq(b.upgrade_tower(NEAR_W), &"top_tier")
	b.tower_at(NEAR_W).health = 0
	b.tower_at(NEAR_W).knocked_out = true
	assert_eq(b.upgrade_tower(NEAR_W), &"knocked_out")


func test_a_knocked_out_bakery_or_bell_gives_nothing_and_a_knocked_out_tower_gets_nothing() -> void:
	var hard: Catalog = Dx.catalog_with("test_biter", {"health": 100000}, {"damage": 300})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, hard)
	_place(b, [NEAR_W], &"bakery")
	_place(b, [FAR_W], &"sling_post")
	_place(b, [NEAR_E], &"lullaby_bell")
	var sling: TowerState = b.tower_at(FAR_W)
	assert_true(sling.got_pct > 0, "boosted")
	b.start_next_wave()
	var events: Array[Dictionary] = Dx.step_until(b, &"knocked_out", 200)
	assert_eq(Fx.events_of(events, &"knocked_out")[0]["cell"], NEAR_W, "the bakery is nearest by spot order")
	assert_eq(sling.got_pct, 0, "the boost goes at once")
	assert_eq(b.tower_at(NEAR_W).boosting, 0)
	var biter: EnemyState = b.enemies[0]
	b.tower_at(NEAR_E).health = 0
	b.tower_at(NEAR_E).knocked_out = true
	b._refresh_boosts()
	biter.slow_pct = 0
	biter.slow_ticks = 0
	Fx.steps(b, 5)
	assert_eq(biter.slow_pct, 0, "a knocked out Bell slows nothing")


func test_a_knocked_out_tower_dozes_no_more() -> void:
	var yawner: Catalog = Dx.catalog_with("test_biter", {"yawn_ms": 1000, "yawn_reach": 300, "doze_ms": 2000}, {"damage": 100})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {}, yawner)
	_place(b, [NEAR_W, FAR_W], &"sling_post")
	b.tower_at(NEAR_W).health = 0
	b.tower_at(NEAR_W).knocked_out = true
	b.start_next_wave()
	var yawns: Array = Fx.of_kind(Fx.log_ticks(b, 25), &"yawned")
	assert_eq(yawns[0][1]["cells"], [FAR_W], "only the working tower dozes")


# Repairs and selling (15.5).

func test_repair_prices_follow_the_gold_paid_in() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter") + Dx.wave_of("test_biter"))
	_place(b, [NEAR_W, NEAR_E, FAR_W], &"sling_post")
	b.start_next_wave()                                  # this build phase's 100 becomes "before"
	Fx.steps(b, 1)
	var a: TowerState = b.tower_at(NEAR_W)
	a.health = 50
	assert_eq(b.repair_cost(NEAR_W), 20, "a Sling Post (100 paid) at 50 of 100: 20 (EXPANSION2 5.5)")
	a.health = 99
	assert_eq(b.repair_cost(NEAR_W), 1, "0.4 rounds up to 1")
	a.health = 0
	a.knocked_out = true
	assert_eq(b.repair_cost(NEAR_W), 40, "knocked out: 40% of the gold in it")
	assert_eq(b.repair_cost(NEAR_E), 0, "full health")
	assert_eq(b.repair_cost(Vector2i(0, 0)), 0, "no tower")
	assert_eq(b.repair_all_cost(), 40)
	b.tower_at(FAR_W).health = 60
	assert_eq(b.repair_all_cost(), 56, "40 + 16")
	assert_eq(b.sell_value(NEAR_W), 30, "70 less 40")
	assert_eq(b.sell_value(FAR_W), 54, "70 less 16")
	var numbers: Dictionary = b.tower_numbers(FAR_W)
	assert_eq([numbers["health"], numbers["max_health"], numbers["repair"], numbers["knocked_out"], numbers["sell"]], [60, 100, 16, false, 54])
	# A tall tower costs more: the same rule on everything paid for tiers 1 to 6.
	var c: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"))
	_place(c, [NEAR_W], &"sling_post")
	for i: int in 5:
		c.upgrade_tower(NEAR_W, 0 if i == 1 else -1)
	var tall: TowerState = c.tower_at(NEAR_W)
	tall.health = 40
	var paid: int = tall.spent_now + tall.spent_before
	assert_eq(c.repair_cost(NEAR_W), (paid * 40 * 60 + 9999) / 10000)


func test_repair_refusals_come_in_order() -> void:
	var b: Battle = _knockout_build()
	var gold: int = b.gold
	assert_eq(b.repair_tower(Vector2i(0, 0)), &"no_tower")
	assert_eq(b.repair_tower(NEAR_E), &"not_damaged")
	b.gold = b.repair_cost(NEAR_W) - 1
	assert_eq(b.repair_tower(NEAR_W), &"too_poor")
	assert_eq(b.repair_all(), &"too_poor")
	b.gold = gold
	b.start_next_wave()
	assert_eq(b.repair_tower(NEAR_W), &"repairs_locked", "not during a wave")
	assert_eq(b.repair_all(), &"repairs_locked")
	assert_eq(b.repair_tower(NEAR_E), &"not_damaged", "not_damaged comes before repairs_locked")
	b.phase = Battle.Phase.WON
	assert_eq(b.repair_tower(NEAR_W), &"over")
	assert_eq(b.repair_all(), &"over")


func test_a_repair_mends_fully_and_wakes_the_tower() -> void:
	var b: Battle = _knockout_build()
	var west: TowerState = b.tower_at(NEAR_W)
	assert_true(west.knocked_out, "nothing repairs by itself in a build phase")
	var price: int = b.repair_cost(NEAR_W)
	var sell_before: int = b.sell_value(NEAR_W)
	var spent: int = west.spent_now + west.spent_before
	assert_eq(price, Sim.pct_up(spent, 40))
	var gold: int = b.gold
	b.take_events()
	assert_eq(b.repair_tower(NEAR_W), Battle.DONE)
	assert_eq(b.take_events(), [{"kind": &"repaired", "cell": NEAR_W, "tower": &"pumpkin_catapult", "gold": price}] as Array[Dictionary])
	assert_eq(b.gold, gold - price)
	assert_eq([west.health, west.knocked_out], [100, false])
	assert_eq(west.spent_now + west.spent_before, spent, "the price is not added to the tower")
	assert_eq(b.sell_value(NEAR_W), sell_before + price, "selling after a repair pays the full refund")
	assert_eq(b.repair_tower(NEAR_W), &"not_damaged")
	assert_eq(b.upgrade_tower(NEAR_W), Battle.DONE, "it can be upgraded again")
	b.start_next_wave()
	var fired: bool = false
	for entry: Array in Fx.log_ticks(b, 200):
		fired = fired or (entry[1]["kind"] == &"fired" and entry[1]["cell"] == NEAR_W)
	assert_true(fired, "it fires again")


func test_repair_all_is_all_or_nothing_in_spot_order() -> void:
	var b: Battle = _knockout_build()
	b.tower_at(NEAR_E).health = 75
	_place(b, [FAR_E], &"bakery")
	var bakery: TowerState = b.tower_at(FAR_E)
	bakery.health = 100
	var cost: int = b.repair_all_cost()
	assert_eq(cost, b.repair_cost(NEAR_W) + b.repair_cost(NEAR_E) + b.repair_cost(FAR_E))
	assert_eq(b.repair_cost(FAR_E), (bakery.spent_now * 40 * 200 + 29999) / 30000, "this build phase's purchase counts too")
	b.gold = cost - 1
	assert_eq(b.repair_all(), &"too_poor")
	assert_eq(b.tower_at(NEAR_E).health, 75, "nothing repaired")
	b.gold = cost
	b.take_events()
	assert_eq(b.repair_all(), Battle.DONE)
	assert_eq(b.gold, 0)
	var cells: Array = []
	for event: Dictionary in b.take_events():
		assert_eq(event["kind"], &"repaired")
		cells.append(event["cell"])
	assert_eq(cells, [NEAR_W, NEAR_E, FAR_E], "one event a tower, in spot order")
	for cell: Vector2i in cells:
		assert_eq(b.tower_at(cell).health, b.tower_at(cell).stats.health)
	assert_eq(b.repair_all(), &"not_damaged")


func test_a_damaged_tower_sells_for_less_never_below_0() -> void:
	var b: Battle = _knockout_build()
	var west: TowerState = b.tower_at(NEAR_W)
	var spent: int = west.spent_before
	assert_eq(b.sell_value(NEAR_W), spent * 70 / 100 - Sim.pct_up(spent, 40), "30% of what was paid, as EXPANSION2 5.6 says")
	assert_eq(b.add_effects([{"type": "refund_pct", "pct": 10}] as Array[Dictionary], false), Battle.DONE)
	assert_eq(b.sell_value(NEAR_W), 0, "10% less 40% is 0, never below")
	var gold: int = b.gold
	assert_eq(b.sell_tower(NEAR_W), Battle.DONE, "a knocked out tower can be sold")
	assert_eq(b.gold, gold)


# Saves (15.5, 15.23).

func test_health_and_the_attack_timer_are_saved_and_play_on_the_same() -> void:
	var stomp: Array = Dx.wave_of("test_stomper") + Dx.wave_of("test_biter", 3, 500)
	var b: Battle = Dx.battle(Dx.PICK_GRID, [{"groups": [Fx.group("test_stomper", 1), Fx.group("test_biter", 4, 0, 1500),
		Fx.group("test_dropper", 2, 500, 2000)]}] + stomp)
	_place(b, [FAR_W, NEAR_W, NEAR_E], &"pumpkin_catapult")
	_place(b, [FAR_E], &"bakery")
	b.start_next_wave()
	Fx.steps(b, 130)
	var saved: Dictionary = b.to_data()
	for item: Dictionary in saved["towers"]:
		assert_true(item.has("health"), "every tower saves health")
	for item: Dictionary in saved["enemies"]:
		assert_true(item.has("attack_left"), "every attacker saves its timer")
	assert_true(saved["level"]["tower_damage"])
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy, "it loads")
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the same state")
	b.take_events()
	var knocked: int = 0
	for i: int in 600:
		b.step()
		copy.step()
		assert_eq(b.take_events(), copy.take_events(), "the same events at tick %d" % b.tick)
	for tower: TowerState in b.towers:
		knocked += 1 if tower.knocked_out else 0
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the same state after 600 ticks")
	assert_true(knocked > 0, "towers were knocked out on the way")
	for i: int in b.towers.size():
		assert_eq(copy.towers[i].knocked_out, b.towers[i].knocked_out)


func test_a_build_phase_with_a_knocked_out_tower_round_trips() -> void:
	var b: Battle = _knockout_build()
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	assert_true(copy.tower_at(NEAR_W).knocked_out, "health 0 loads as knocked out")
	assert_eq(copy.repair_all_cost(), b.repair_all_cost())
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))


func test_hostile_damage_keys_are_refused() -> void:
	var b: Battle = Dx.battle(Dx.PICK_GRID, [{"groups": [Fx.group("test_biter", 1), Fx.group("scamp", 1)]}])
	_place(b, [NEAR_W], &"sling_post")
	b.start_next_wave()
	Fx.steps(b, 3)
	var good: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(good, cat), "the base save loads")
	var biter: int = 0 if good["enemies"][0]["type"] == "test_biter" else 1
	var cases: Array = [
		["health", -1], ["health", 101], ["health", 1.5], ["health", "100"], ["health", null], ["health", true],
	]
	for case: Array in cases:
		var data: Dictionary = good.duplicate(true)
		data["towers"][0][case[0]] = case[1]
		assert_null(Battle.from_data(data, cat), "tower %s %s" % case)
	var missing: Dictionary = good.duplicate(true)
	(missing["towers"][0] as Dictionary).erase("health")
	assert_null(Battle.from_data(missing, cat), "health is required with tower damage")
	for value: Variant in [0, -5, 200001, 1.5, "1", null]:
		var data: Dictionary = good.duplicate(true)
		data["enemies"][biter]["attack_left"] = value
		assert_null(Battle.from_data(data, cat), "attack_left %s" % str(value))
	for edge: int in [1, 200000]:
		var data: Dictionary = good.duplicate(true)
		data["enemies"][biter]["attack_left"] = edge
		assert_not_null(Battle.from_data(data, cat), "attack_left %d at its edge" % edge)
	var no_timer: Dictionary = good.duplicate(true)
	(no_timer["enemies"][biter] as Dictionary).erase("attack_left")
	assert_null(Battle.from_data(no_timer, cat), "attack_left is required on an attacker")
	var on_scamp: Dictionary = good.duplicate(true)
	on_scamp["enemies"][1 - biter]["attack_left"] = 100
	assert_null(Battle.from_data(on_scamp, cat), "attack_left is refused on a creature with no attack")
	# Without tower damage, both keys are refused.
	var off: Dictionary = good.duplicate(true)
	(off["level"] as Dictionary).erase("tower_damage")
	assert_null(Battle.from_data(off, cat), "health and attack_left refused without tower damage")
	(off["towers"][0] as Dictionary).erase("health")
	assert_null(Battle.from_data(off, cat), "attack_left still refused")
	(off["enemies"][biter] as Dictionary).erase("attack_left")
	assert_not_null(Battle.from_data(off, cat), "with both gone it loads")
	var bad_level: Dictionary = good.duplicate(true)
	bad_level["level"]["tower_damage"] = 1
	assert_null(Battle.from_data(bad_level, cat))


func test_the_same_commands_give_the_same_battle() -> void:
	var made: Array[String] = []
	for i: int in 2:
		var b: Battle = Dx.battle(Dx.PICK_GRID, [{"groups": [Fx.group("test_grabber", 2, 0, 700), Fx.group("test_biter", 5, 0, 400)]}])
		_place(b, [FAR_W, NEAR_W, NEAR_E, FAR_E], &"sling_post")
		b.upgrade_tower(FAR_E)
		b.start_next_wave()
		var log: Array = Fx.log_ticks(b, 500)
		made.append(var_to_str(log) + Fx.snapshot(b))
	assert_eq(made[0], made[1])
