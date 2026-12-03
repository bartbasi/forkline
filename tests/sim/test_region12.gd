# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 12, Fairmeadow (docs/ARCHITECTURE.md 15.18 S19, 15.5, 15.21 to 15.23; RULES 5.17,
## 6.7, 8.1, 8.9; EXPANSION2 5.2, 6.7, 6.8, 7.2, 7.3): the Wishing Well's extra gold, the
## Cuckoo Clock's holds and rests, bursts, drums with MAX_AURAS, steals and lives 0; the
## Popthorn, the Drumkin, the Pickpocket and Boomtum. Their data checks, queries, events
## and saves. Proven on fixtures (region12_fixtures.gd): the real data lands with E12.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")

const WELL: StringName = &"wishing_well"
const CLOCK: StringName = &"cuckoo_clock"
const HOUSE: StringName = &"gingerbread_house"
const CLOCK_CELL: Vector2i = Vector2i(3, 1)            # on Rx.ROW_GRID, beside the road in row 2
const TILE: int = Sim.UNIT

var cat: Catalog = null


func before_each() -> void:
	cat = Wx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## A battle in its first wave with still creatures of these types (one each, in order),
## none shot at yet. No tower damage unless asked.
func _crowd(types: Array, damage: bool = false, strength: int = 100, stats: Catalog = null) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Wx.battle(Rx.ROW_GRID, [{"strength": strength, "groups": groups}], damage, {}, stats if stats != null else cat)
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


## Puts a creature at a cell's center (a flyer hangs there), and the bucket is made again.
func _put(b: Battle, enemy: EnemyState, cell: Vector2i, offset: Vector2i = Vector2i.ZERO) -> void:
	if enemy.flying:
		b._launch(enemy, Sim.center(cell) + offset)
		b._place(enemy)
		enemy.prev_pos = enemy.pos
	else:
		Rx.put(b, enemy, cell, offset)
	b._bucket_ok = false


## Takes the creature down and runs the defeats step, as a tower's last hit would.
func _pop(b: Battle, enemy: EnemyState) -> Array[Dictionary]:
	b.take_events()
	enemy.health = 0
	b._downed = true
	b._defeat_step()
	return b.take_events()


func _kinds(events: Array[Dictionary]) -> Array:
	var out: Array = []
	for event: Dictionary in events:
		out.append(event["kind"])
	return out


# Data (15.5, 15.21).

func test_the_fixture_reads_wells_clocks_bursts_drums_and_steals() -> void:
	assert_not_null(cat, "the region 12 fixture loads")
	if cat == null:
		return
	assert_eq(Catalog.TOWER_KINDS.has("well") and Catalog.TOWER_KINDS.has("hold"), true)
	var well: TowerStats = cat.tower(WELL).stats(1, -1)
	assert_eq([cat.tower(WELL).kind, well.well_pct, well.reach, well.hold_ms, well.reload_ms, well.health], [&"well", 20, 200, 0, 0, 100])
	assert_eq([cat.tower(WELL).stats(3, 0).well_pct, cat.tower(WELL).stats(6, 0).well_pct, cat.tower(WELL).stats(5, 1).reach], [50, 70, 400])
	var clock: TowerStats = cat.tower(CLOCK).stats(1, -1)
	assert_eq([cat.tower(CLOCK).kind, clock.hold_ms, clock.reload_ms, clock.reach, clock.hits_ground, clock.hits_air, clock.well_pct],
		[&"hold", 500, 4000, 200, true, false, 0])
	var town: TowerStats = cat.tower(CLOCK).stats(3, 1)
	assert_eq([town.hold_ms, town.reload_ms, town.reach, town.hits_air], [750, 3000, 300, true])
	assert_eq(cat.tower(CLOCK).stats(6, 0).hold_ms, 2200)
	var numbers: Dictionary = well.numbers()
	assert_eq([numbers["well_pct"], numbers["hold_ms"]], [20, 0])
	numbers = clock.numbers()
	assert_eq([numbers["well_pct"], numbers["hold_ms"]], [0, 500])
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["hold_ms"], 0, "absent is 0")
	assert_eq([cat.tower(WELL).stats(3, 0).copy().well_pct, town.copy().hold_ms], [50, 750], "copy() keeps them")
	var pop: EnemyType = cat.enemy(&"popthorn")
	assert_eq([pop.burst, pop.drum, pop.steal, pop.lives], [{"damage": 15, "reach": 150}, {}, 0, 1])
	assert_eq([cat.enemy(&"drumkin").drum, cat.enemy(&"drumkin").burst], [{"pct": 30, "reach": 150}, {}])
	var thief: EnemyType = cat.enemy(&"pickpocket")
	assert_eq([thief.lives, thief.steal, thief.burst, thief.drum], [0, 20, {}, {}])
	var boom: EnemyType = cat.enemy(&"boomtum")
	assert_eq([boom.boss, boom.drum, boom.burst], [true, {"pct": 30, "reach": 300}, {"damage": 40, "reach": 200}])
	assert_eq([cat.enemy(&"gnawler").burst, cat.enemy(&"gnawler").drum, cat.enemy(&"gnawler").steal], [{}, {}, 0], "absent")


func test_hostile_wells_and_clocks_are_refused() -> void:
	for change: Dictionary in [{"well_pct": 0}, {"well_pct": 1001}, {"well_pct": "20"}, {"well_pct": 2.5}, {"well_pct": null},
			{"reach": null}, {"hits": "ground"}, {"reload_ms": 1000}, {"hold_ms": 500}, {"damage": 5}, {"health": null}]:
		assert_false(Wx.problems_with("wishing_well", 0, change).is_empty(), "a Well refuses %s" % str(change))
	assert_true(_has(Wx.problems_with("wishing_well", 0, {"hold_ms": 500}), "unknown key hold_ms"))
	for edge: Dictionary in [{"well_pct": 1}, {"well_pct": 1000}]:
		assert_true(Wx.problems_with("wishing_well", 0, edge).is_empty(), "allowed: %s" % str(edge))
	for change: Dictionary in [{"hold_ms": 0}, {"hold_ms": 49}, {"hold_ms": 75}, {"hold_ms": 60050}, {"hold_ms": "500"},
			{"hold_ms": null}, {"hits": null}, {"hits": "sky"}, {"reload_ms": null}, {"reach": null}, {"well_pct": 20},
			{"damage": 5}, {"targets": 2}]:
		assert_false(Wx.problems_with("cuckoo_clock", 0, change).is_empty(), "a clock refuses %s" % str(change))
	assert_true(_has(Wx.problems_with("cuckoo_clock", 0, {"well_pct": 20}), "unknown key well_pct"))
	for edge: Dictionary in [{"hold_ms": 50}, {"hold_ms": 60000}, {"hits": "both"}, {"hits": "air"}]:
		assert_true(Wx.problems_with("cuckoo_clock", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# Only a Well holds well_pct and only a clock hold_ms.
	assert_true(_has(Wx.problems_with("firefly_jar", 0, {"well_pct": 20}), "unknown key well_pct"))
	assert_true(_has(Wx.problems_with("tinkers_shed", 0, {"hold_ms": 500}), "unknown key hold_ms"))


func test_hostile_bursts_drums_and_steals_are_refused() -> void:
	var cases: Array = [
		{"burst": 15}, {"burst": []}, {"burst": {"damage": 15}}, {"burst": {"reach": 150}},
		{"burst": {"damage": 0, "reach": 150}}, {"burst": {"damage": 100001, "reach": 150}},
		{"burst": {"damage": 15, "reach": 0}}, {"burst": {"damage": 15, "reach": 1001}},
		{"burst": {"damage": "15", "reach": 150}}, {"burst": {"damage": 15, "reach": 1.5}},
		{"burst": {"damage": 15, "reach": 150, "pick": "all"}},
		{"drum": 30}, {"drum": {"pct": 30}}, {"drum": {"pct": 0, "reach": 150}}, {"drum": {"pct": 1001, "reach": 150}},
		{"drum": {"pct": 30, "reach": 0}}, {"drum": {"pct": 30, "reach": 1001}}, {"drum": {"armor": 3, "reach": 150}},
		{"steal": 20}, {"lives": 0}, {"lives": -1}, {"lives": 1001},
	]
	for change: Dictionary in cases:
		assert_false(Wx.creature_problems_with("popthorn", change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Wx.creature_problems_with("popthorn", {"steal": 20}), "lives 0 comes only with steal"))
	assert_true(_has(Wx.creature_problems_with("popthorn", {"lives": 0}), "lives 0 comes only with steal"))
	for change: Dictionary in [{"steal": 0}, {"steal": 100001}, {"steal": "20"}, {"steal": 2.5}, {"steal": null}, {"lives": 1}]:
		assert_false(Wx.creature_problems_with("pickpocket", change).is_empty(), "a thief refuses %s" % str(change))
	for edge: Dictionary in [{"steal": 1}, {"steal": 100000}, {"burst": {"damage": 1, "reach": 1}},
			{"drum": {"pct": 1000, "reach": 1000}}]:
		assert_true(Wx.creature_problems_with("pickpocket", edge).is_empty(), "allowed: %s" % str(edge))
	for edge: Dictionary in [{"burst": {"damage": 100000, "reach": 1000}}, {"drum": {"pct": 1, "reach": 1}}, {"burst": null}]:
		assert_true(Wx.creature_problems_with("popthorn", edge).is_empty(), "allowed: %s" % str(edge))
	# 15.21: a summoned creature never drums, so the save tallies bound every drummer. A
	# summoned burster or thief is fine.
	var summon: Dictionary = {"summon": {"enemy": "test_drum", "count": 1, "every_ms": 5000, "gap_ms": 300}}
	assert_true(_has(Wx.creature_problems_with("boomtum", summon), "a summoned creature cannot drum"))
	for other: String in ["popthorn", "pickpocket"]:
		summon["summon"]["enemy"] = other
		assert_true(Wx.creature_problems_with("boomtum", summon).is_empty(), "%s may be summoned" % other)


func test_bursts_count_in_hurts_towers_through_splits_summons_and_releases() -> void:
	for id: StringName in [&"popthorn", &"boomtum", &"test_pop"]:
		assert_true(cat.hurts_towers(id), "%s bursts" % id)
	for id: StringName in [&"drumkin", &"pickpocket", &"test_drum", &"potlid"]:
		assert_false(cat.hurts_towers(id), "%s does not" % id)
	var files: Array = Wx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		match item["id"]:
			"drumkin":
				item.merge({"split_into": "popthorn", "split_count": 2, "split_gap_ms": 300})
			"potlid":
				item["release"] = {"at_pct": 50, "enemy": "test_pop", "count": 2, "gap_ms": 300}
			"kettlehump":
				item["summon"] = {"enemy": "popthorn", "count": 2, "every_ms": 5000, "gap_ms": 300}
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_not_null(stats)
	if stats == null:
		return
	for id: StringName in [&"drumkin", &"potlid", &"kettlehump"]:
		assert_true(stats.hurts_towers(id), "%s brings a burster" % id)


func test_support_kinds_take_no_aim_boost_or_doze() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var well: TowerState = _place(b, Vector2i(2, 1), WELL)
	var clock: TowerState = _place(b, CLOCK_CELL, CLOCK)
	_place(b, Vector2i(4, 1), &"bakery")
	assert_eq(b.set_aim(well.cell, TowerState.Aim.LAST), &"no_aim")
	assert_eq(b.set_aim(clock.cell, TowerState.Aim.LAST), &"no_aim")
	assert_eq([well.got_pct, well.got_damage, clock.got_pct, clock.got_damage], [0, 0, 0, 0], "a Bakery boosts neither")
	assert_eq(b.tower_numbers(well.cell)["well_pct"], 20)
	assert_eq(b.tower_numbers(clock.cell)["hold_ms"], 500)
	var options: Array[Dictionary] = b.upgrade_options(clock.cell)
	assert_eq([options[0]["before"]["hold_ms"], options[0]["after"]["hold_ms"]], [500, 750])
	var built: Array[Dictionary] = b.build_options(Vector2i(5, 1))
	for option: Dictionary in built:
		if option["tower"] == WELL:
			assert_eq(option["numbers"]["well_pct"], 20)


# Wells (15.22, EXPANSION2 6.7).

func test_a_well_adds_its_percent_of_the_bounty_rounded_down() -> void:
	var b: Battle = _crowd(["test_pop", "test_pop"], false, 130)
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_put(b, b.enemies[1], Vector2i(5, 2))               # 3.2 tiles from the Well: outside its ring
	_place(b, Vector2i(2, 1), WELL)
	var gold: int = b.gold
	var pop: EnemyState = b.enemies[0]
	assert_eq(pop.bounty, 13, "10 at strength 130")
	var events: Array[Dictionary] = _pop(b, pop)
	assert_eq(events, [{"kind": &"defeated", "id": pop.id, "enemy": &"test_pop", "pos": pop.pos, "gold": 15, "extra": 2}] as Array[Dictionary],
		"20% of 13 is 2.6: 2, rounded down")
	assert_eq(b.gold, gold + 15)
	var far: EnemyState = b.enemies[0]
	events = _pop(b, far)
	assert_eq([events[0]["gold"], events[0]["extra"]], [13, 0], "outside every ring, the bounty alone")


func test_the_best_working_well_counts_and_a_knocked_out_one_pays_nothing() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post"], true)
	if b == null:
		return
	for k: int in 3:
		_put(b, b.enemies[k], Vector2i(3, 2), Vector2i(k * 10, 0))
	_place(b, Vector2i(2, 1), WELL)
	var golden: TowerState = _place(b, Vector2i(4, 3), WELL, 3, 0)
	assert_eq(_pop(b, b.enemies[0])[0]["extra"], 2, "Wells never add up: the Golden Well's 50% of 5")
	b._hurt(golden, b.enemies[0], 1000)
	assert_true(golden.knocked_out)
	assert_eq(_pop(b, b.enemies[0])[0]["extra"], 1, "then the tier 1 Well's 20% of 5")
	b.sell_tower(Vector2i(2, 1))
	assert_eq(_pop(b, b.enemies[0])[0]["extra"], 0, "a knocked out Well pays nothing")


func test_a_well_counts_the_bounty_after_card_effects_and_only_pops_pay() -> void:
	var b: Battle = _crowd(["test_post", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_place(b, Vector2i(3, 3), WELL, 3, 0)
	assert_eq(b.add_effects([{"type": "bounty_pct", "pct": 160}] as Array[Dictionary], false), Battle.DONE)
	var post: EnemyState = b.enemies[0]
	assert_eq(post.bounty, 8, "5 with Fat Bounties at 160%")
	assert_eq(_pop(b, post)[0]["extra"], 4, "50% of 8")
	# A creature that reaches the base is never popped, so no Well pays for it.
	var other: EnemyState = b.enemies[0]
	_put(b, other, Vector2i(6, 2))
	other.to_cell = b.level.base
	var gold: int = b.gold
	var log: Array = Fx.log_ticks(b, 1)
	var leaked: Array = Fx.of_kind(log, &"leaked")
	assert_eq(leaked.size(), 1)
	assert_eq(Fx.of_kind(log, &"defeated").size(), 0)
	var cleared: int = 0
	for entry: Array in Fx.of_kind(log, &"wave_cleared"):
		cleared += int(entry[1]["gold"])
	assert_eq([leaked[0][1]["gold"] if leaked.size() == 1 else -1, b.gold], [0, gold + cleared],
		"a leak pays nothing; only the wave's clear bonus comes in")


# Holds (15.22, EXPANSION2 6.8).

func test_a_clock_holds_walkers_in_its_ring_on_its_beat() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_flier", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_put(b, b.enemies[1], Vector2i(4, 2))
	_put(b, b.enemies[2], Vector2i(3, 2))
	_put(b, b.enemies[3], Vector2i(5, 2))               # 2.2 tiles away: outside the ring
	var clock: TowerState = _place(b, CLOCK_CELL, CLOCK)
	var before: Array[Vector2i] = []
	for e: EnemyState in b.enemies:
		before.append(e.pos)
	var log: Array = Fx.log_ticks(b, 1)
	var held: Array = Fx.of_kind(log, &"held")
	assert_eq(held.size(), 1)
	if held.size() == 1:
		assert_eq(held[0][1], {"kind": &"held", "cell": CLOCK_CELL, "ids": [b.enemies[0].id, b.enemies[1].id] as Array[int]})
	assert_eq([b.enemies[0].hold_ticks, b.enemies[1].hold_ticks, b.enemies[2].hold_ticks, b.enemies[3].hold_ticks], [10, 10, 0, 0],
		"0.5 s on the walkers in its ring; flyers and walkers outside it are not held")
	assert_eq([b.enemies[0].pos, b.enemies[1].pos], [before[0], before[1]], "held in this tick's movement step")
	assert_ne(b.enemies[3].pos, before[3], "the others walk")
	assert_eq(clock.reload, 4000 * 100 - 5000 + 0, "the beat starts again: 4.0 s")
	assert_eq(b.enemy_numbers(b.enemies[0].id)["held_ms"], 500)
	Fx.steps(b, 9)
	assert_eq([b.enemies[0].hold_ticks, b.enemies[0].rest_ticks, b.enemies[0].pos], [1, 0, before[0]], "still held")
	Fx.steps(b, 1)
	assert_eq([b.enemies[0].hold_ticks, b.enemies[0].rest_ticks], [0, Battle.REST_TICKS], "the hold ends and its rest begins")
	assert_ne(b.enemies[0].pos, before[0], "it walks again in the tick its hold ends")


func test_held_lists_the_first_six_ids_in_id_order() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post", "test_post", "test_post", "test_post", "test_post", "test_post"])
	if b == null:
		return
	# Put in reverse, so the bucket holds them out of id order.
	for k: int in 8:
		_put(b, b.enemies[7 - k], Vector2i(2 + k % 3, 2), Vector2i(k * 10, 0))
	_place(b, CLOCK_CELL, CLOCK)
	var held: Array = Fx.of_kind(Fx.log_ticks(b, 1), &"held")
	assert_eq(held.size(), 1)
	var ids: Array[int] = []
	for k: int in Battle.HEAL_EVENT_IDS:
		ids.append(b.enemies[k].id)
	if held.size() == 1:
		assert_eq(held[0][1]["ids"], ids, "6 of the 8 held, the lowest ids first")
	for e: EnemyState in b.enemies:
		assert_eq(e.hold_ticks, 10, "every one is held")


func test_a_clock_with_nothing_to_hold_waits_at_zero() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(5, 2))
	var clock: TowerState = _place(b, CLOCK_CELL, CLOCK)
	var log: Array = Fx.log_ticks(b, 3)
	assert_eq(Fx.of_kind(log, &"held"), [])
	assert_eq(clock.reload, 0, "it waits at 0, as a pulse does")
	_put(b, b.enemies[0], Vector2i(3, 2))
	log = Fx.log_ticks(b, 1)
	assert_eq(Fx.of_kind(log, &"held").size(), 1, "it chimes the tick a walker comes in")


func test_a_town_clock_holds_flyers_and_a_ground_clock_holds_low_ones() -> void:
	var b: Battle = _crowd(["test_flier", "test_flier"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_put(b, b.enemies[1], Vector2i(3, 2), Vector2i(100, 0))
	b.enemies[1].low_ticks = 100                        # lured low: it counts as a walker (5.15)
	b._lows_on = true
	_place(b, CLOCK_CELL, CLOCK)
	Fx.steps(b, 1)
	assert_eq([b.enemies[0].hold_ticks, b.enemies[1].hold_ticks], [0, 10], "a ground clock holds the low flyer only")
	var c: Battle = _crowd(["test_flier", "boomtum"])
	if c == null:
		return
	_put(c, c.enemies[0], Vector2i(3, 2))
	_put(c, c.enemies[1], Vector2i(4, 2))
	_place(c, CLOCK_CELL, CLOCK, 3, 1)
	Fx.steps(c, 1)
	assert_eq([c.enemies[0].hold_ticks, c.enemies[1].hold_ticks], [15, 7],
		"the Town Clock holds flyers 0.75 s, and a boss half as long, rounded down to whole ticks")


func test_a_boss_is_held_half_as_long_and_not_at_all_when_that_rounds_to_0() -> void:
	var b: Battle = _crowd(["boomtum", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_put(b, b.enemies[1], Vector2i(4, 2))
	_place(b, CLOCK_CELL, CLOCK)
	Fx.steps(b, 1)
	assert_eq([b.enemies[0].hold_ticks, b.enemies[1].hold_ticks], [5, 10], "0.25 s for the boss")
	var files: Array = Wx.stats_files()
	for item: Dictionary in files[0]["towers"]:
		if item["id"] == "cuckoo_clock":
			item["tiers"][0]["hold_ms"] = 50
	var short: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var c: Battle = _crowd(["boomtum"], false, 100, short)
	if c == null:
		return
	_put(c, c.enemies[0], Vector2i(3, 2))
	var clock: TowerState = _place(c, CLOCK_CELL, CLOCK)
	var log: Array = Fx.log_ticks(c, 1)
	assert_eq([c.enemies[0].hold_ticks, Fx.of_kind(log, &"held").size(), clock.reload], [0, 0, 0],
		"a hold of 50 ms is 0 for a boss: nothing to hold, so it waits")


func test_a_rest_follows_each_hold_so_two_clocks_never_hold_for_good() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	_place(b, CLOCK_CELL, CLOCK)
	_place(b, Vector2i(3, 3), CLOCK)
	var start: int = b.tick
	var log: Array = Fx.log_ticks(b, 101)
	var held: Array = Fx.of_kind(log, &"held")
	var seen: Array = []
	for entry: Array in held:
		seen.append([entry[0] - start, entry[1]["cell"]])
	assert_eq(seen, [[0, CLOCK_CELL], [50, Vector2i(3, 3)], [100, CLOCK_CELL]],
		"held 0.5 s, then 2.0 s of rest before the second clock holds it, and the first waits out that rest")


func test_a_held_creatures_attack_timer_stops_and_a_hold_is_not_a_slow() -> void:
	var b: Battle = _crowd(["test_biter", "hootling"], true)
	if b == null:
		return
	var biter: EnemyState = b.enemies[0]
	var owl: EnemyState = b.enemies[1]
	_put(b, biter, Vector2i(3, 2))
	_put(b, owl, Vector2i(4, 2))
	_place(b, CLOCK_CELL, CLOCK)
	Fx.steps(b, 1)
	assert_eq([biter.hold_ticks, owl.hold_ticks], [10, 10])
	assert_true(owl.awake, "awake and held: a wake does not end a hold")
	var left: int = biter.attack_left
	Fx.steps(b, 9)
	assert_eq([biter.attack_left, biter.hold_ticks], [left, 1], "stopped while held")
	Fx.steps(b, 1)
	assert_eq(biter.hold_ticks, 0)
	assert_eq(biter.attack_left, left - 5000, "it runs again in the tick the hold ends")
	assert_eq([biter.slow_pct, owl.slow_pct], [0, 0], "no slow slot taken")


func test_a_held_breakers_timer_stops() -> void:
	var b: Battle = Wx.battle(Fx.FORK_GRID, [{"groups": [Fx.group("gatecrasher", 1)]}], false, {"gates": 1}, cat)
	assert_not_null(b)
	if b == null:
		return
	assert_eq(b.place_gate(Vector2i(1, 3)), Battle.DONE)
	b.start_next_wave()
	var e: EnemyState = null
	for i: int in 600:
		b.step()
		e = b.enemy_with_id(0)
		if e != null and e.breaking > 0:
			break
	assert_true(e != null and e.breaking > 0, "it reached the gate")
	if e == null:
		return
	Fx.steps(b, 2)
	var left: int = e.breaking
	e.hold_ticks = 20
	b._holds_on = true
	Fx.steps(b, 10)
	assert_eq(e.breaking, left, "a held breaker's timer stops")
	Fx.steps(b, 10)
	assert_eq(e.breaking, left, "until the hold ends")
	Fx.steps(b, 1)
	assert_eq(e.breaking, left - 5000, "then it runs on")


func test_a_due_blink_is_lost_while_held() -> void:
	var b: Battle = _crowd(["blinker"])
	if b == null:
		return
	var blinker: EnemyState = b.enemies[0]
	_put(b, blinker, Vector2i(3, 2))
	_place(b, CLOCK_CELL, CLOCK)
	Fx.steps(b, 1)
	assert_eq(blinker.hold_ticks, 10)
	var at: Vector2i = blinker.pos
	blinker.blink_at = b.tick
	var log: Array = Fx.log_ticks(b, 1)
	assert_eq(Fx.of_kind(log, &"blinked"), [], "lost, as a napping one's")
	assert_eq(blinker.pos, at)
	assert_eq(blinker.blink_at, b.tick - 1 + 60, "its next blink is 3.0 s on")


func test_holds_come_before_mends_in_the_rings_step() -> void:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	var sling: TowerState = _place(b, Vector2i(2, 1), &"sling_post")
	_place(b, Vector2i(1, 1), &"tinkers_shed")         # first in spot order
	_place(b, CLOCK_CELL, CLOCK)
	sling.health = 50
	var log: Array = Fx.log_ticks(b, 1)
	var kinds: Array = []
	for entry: Array in log:
		if entry[1]["kind"] == &"held" or entry[1]["kind"] == &"mended":
			kinds.append(entry[1]["kind"])
	assert_eq(kinds, [&"held", &"mended"], "Cuckoo Clocks, then Tinker's Sheds")


func test_a_knocked_out_clock_does_nothing_and_its_timer_waits() -> void:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(3, 2))
	var clock: TowerState = _place(b, CLOCK_CELL, CLOCK)
	clock.reload = 20000
	b._hurt(clock, b.enemies[0], 1000)
	assert_true(clock.knocked_out)
	var log: Array = Fx.log_ticks(b, 10)
	assert_eq(Fx.of_kind(log, &"held"), [])
	assert_eq([clock.reload, b.enemies[0].hold_ticks], [20000, 0])


# Bursts (15.5, EXPANSION2 5.2).

func test_a_popped_burster_hits_every_working_tower_in_reach_after_its_bounty() -> void:
	var b: Battle = _crowd(["test_pop"], true)
	if b == null:
		return
	var pop: EnemyState = b.enemies[0]
	_put(b, pop, Vector2i(3, 2))
	var house: TowerState = _place(b, Vector2i(2, 1), HOUSE, 3, 1)   # a Candy Cane Fence: thorns, but not from bursts
	var out: TowerState = _place(b, CLOCK_CELL, &"sling_post")
	var near: TowerState = _place(b, Vector2i(4, 3), &"sling_post")
	var far: TowerState = _place(b, Vector2i(5, 1), &"sling_post")  # 2.2 tiles away
	b._hurt(out, pop, 1000)
	assert_true(out.knocked_out)
	near.health = 10
	var events: Array[Dictionary] = _pop(b, pop)
	assert_eq(_kinds(events), [&"defeated", &"burst", &"tower_hit", &"tower_hit", &"knocked_out"])
	assert_eq(events[1], {"kind": &"burst", "id": pop.id, "enemy": &"test_pop", "pos": pop.pos})
	assert_eq([events[2]["cell"], events[2]["damage"], events[2]["health"], events[2]["tower"]], [house.cell, 15, 435, HOUSE],
		"decoys are hit too")
	assert_eq([events[3]["cell"], events[3]["damage"], events[3]["health"]], [near.cell, 10, 0], "never below 0")
	assert_eq([far.health, out.health], [100, 0], "out of reach, and knocked out, towers take nothing")
	assert_eq([pop.thorns, b._owing.size()], [0, 0], "bursts give no thorns")


func test_no_burst_without_tower_damage_or_without_a_pop() -> void:
	var b: Battle = _crowd(["test_pop"])
	if b == null:
		return
	_place(b, CLOCK_CELL, &"sling_post")
	_put(b, b.enemies[0], Vector2i(3, 2))
	assert_eq(_kinds(_pop(b, b.enemies[0])), [&"defeated"], "the switch is off")
	var c: Battle = _crowd(["test_pop"], true)
	if c == null:
		return
	_place(c, Vector2i(5, 1), &"sling_post")
	var pop: EnemyState = c.enemies[0]
	_put(c, pop, Vector2i(6, 2))
	pop.to_cell = c.level.base
	var log: Array = Fx.log_ticks(c, 2)
	assert_eq(Fx.of_kind(log, &"leaked").size(), 1)
	assert_eq(Fx.of_kind(log, &"burst"), [], "a leak does not burst")


func test_a_burst_in_play_lands_in_the_defeats_step_of_its_pop() -> void:
	var b: Battle = _crowd(["popthorn"], true)
	if b == null:
		return
	var pop: EnemyState = b.enemies[0]
	_put(b, pop, Vector2i(3, 2))
	pop.health = 1
	var sling: TowerState = _place(b, Vector2i(2, 1), &"sling_post")
	var log: Array = Fx.log_ticks(b, 1)
	var kinds: Array = []
	for entry: Array in log:
		kinds.append(entry[1]["kind"])
	var first: int = kinds.find(&"fired")
	assert_eq(kinds.slice(first, first + 4), [&"fired", &"defeated", &"burst", &"tower_hit"])
	assert_eq(sling.health, 85, "the Popthorn's 15")


# Drums (15.22, EXPANSION2 7.2).

func test_a_drummer_speeds_the_others_in_its_reach_not_itself() -> void:
	var b: Battle = _crowd(["test_drum", "test_post", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(1, 2))
	_put(b, b.enemies[1], Vector2i(2, 2))
	_put(b, b.enemies[2], Vector2i(5, 2))
	var x: Array[int] = []
	for e: EnemyState in b.enemies:
		x.append(e.pos.x)
	Fx.steps(b, 1)
	assert_eq([b.enemies[0].drum_pct, b.enemies[1].drum_pct, b.enemies[2].drum_pct], [0, 30, 0])
	assert_eq([b.enemies[0].pos.x - x[0], b.enemies[1].pos.x - x[1], b.enemies[2].pos.x - x[2]], [10, 13, 10],
		"speed times 1.3: 13 sub-units a tick where 10 is the plain move")
	assert_eq(b.enemy_numbers(b.enemies[1].id)["drum_pct"], 30)


func test_two_drummers_drum_each_other_and_the_best_drum_counts() -> void:
	var b: Battle = _crowd(["test_drum", "drumkin", "boomtum", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(1, 2))
	_put(b, b.enemies[1], Vector2i(2, 2))
	_put(b, b.enemies[2], Vector2i(5, 2))
	_put(b, b.enemies[3], Vector2i(4, 2))
	b._work_out_auras()
	assert_eq([b.enemies[0].drum_pct, b.enemies[1].drum_pct, b.enemies[2].drum_pct, b.enemies[3].drum_pct], [30, 30, 0, 30],
		"drums never add up; Boomtum drums within 3.0 but not itself")
	var numbers: Dictionary = b.enemy_numbers(b.enemies[1].id)
	assert_eq([numbers["base_speed"], numbers["speed"]], [80, 104], "speed counts the drum")
	b.enemies[0].nap_ticks = 5
	b.enemies[2].nap_ticks = 5
	b._work_out_auras()
	assert_eq([b.enemies[1].drum_pct, b.enemies[3].drum_pct], [0, 0], "a napping drummer drums nothing")


func test_drums_never_speed_attack_or_break_timers_and_a_slow_multiplies() -> void:
	var b: Battle = _crowd(["test_drum", "test_biter"], true)
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(1, 2))
	_put(b, b.enemies[1], Vector2i(2, 2))
	var biter: EnemyState = b.enemies[1]
	var left: int = biter.attack_left
	biter.slow_pct = 50
	biter.slow_ticks = 100
	var x: int = biter.pos.x
	Fx.steps(b, 1)
	assert_eq(biter.drum_pct, 30)
	assert_eq(biter.attack_left, left - 50 * 50, "the slow counts, the drum does not")
	assert_eq(biter.pos.x - x, 1000 * 50 * 130 / 1000000, "rate 1000, half speed, times 1.3: 6")


func test_lenders_and_drummers_share_max_auras() -> void:
	var two: Callable = func(kind: String, first: int, second: int) -> Array:
		return [{"groups": [Fx.group(kind, first)]}, {"groups": [Fx.group(kind, second)]}]
	assert_not_null(Fx.battle(Fx.LINE_GRID, two.call("test_drum", 20, 20), {}, cat), "40 that drum")
	assert_null(Fx.battle(Fx.LINE_GRID, two.call("test_drum", 20, 21), {}, cat), "41 that drum")
	var mixed: Array = [{"groups": [Fx.group("potlid", 10), Fx.group("drumkin", 9), Fx.group("boomtum", 1)]},
		{"groups": [Fx.group("potlid", 10), Fx.group("drumkin", 9), Fx.group("boomtum", 1)]}]
	assert_not_null(Fx.battle(Fx.LINE_GRID, mixed, {}, cat), "lenders, drummers and a drumming boss: 40")
	mixed[1]["groups"][1]["count"] = 10
	assert_null(Fx.battle(Fx.LINE_GRID, mixed, {}, cat), "41")
	var files: Array = Wx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "test_drum":
			item["lend"] = {"armor": 3, "reach": 150}
	var both: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_not_null(Fx.battle(Fx.LINE_GRID, two.call("test_drum", 20, 20), {}, both), "one that lends and drums counts once")
	var b: Battle = Fx.battle(Fx.LINE_GRID, [{"groups": [Fx.group("test_drum", 20, 0, 50)]}, {"groups": [Fx.group("test_drum", 20)]}],
		{}, cat)
	assert_not_null(b)
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 30)
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(data, cat), "at the ceiling it loads")
	data["level"]["waves"][1]["groups"][0]["count"] = 21
	assert_null(Battle.from_data(data, cat), "past it, refused")


# Steals and lives 0 (15.21, 15.22).

func test_a_pickpocket_takes_gold_not_lives_at_most_the_gold_held() -> void:
	var b: Battle = Wx.battle(Rx.ROW_GRID, [{"strength": 130, "groups": [Fx.group("pickpocket", 2, 0, 3000)]}], false, {}, cat)
	assert_not_null(b)
	if b == null:
		return
	assert_eq(b.wave_preview(0)[0]["steal"], 26, "20 at strength 130")
	b.start_next_wave()
	Fx.steps(b, 2)
	assert_eq(b.enemy_numbers(b.enemies[0].id)["steal"], 26)
	b.gold = 40
	var log: Array = Fx.log_ticks(b, 3000)
	var leaked: Array = Fx.of_kind(log, &"leaked")
	assert_eq(leaked.size(), 2)
	if leaked.size() == 2:
		assert_eq(leaked[0][1], {"kind": &"leaked", "id": 0, "enemy": &"pickpocket", "lives": 0, "gold": 26})
		assert_eq([leaked[1][1]["gold"], leaked[1][1]["lives"]], [14, 0], "at most the gold held")
	assert_eq(b.phase, Battle.Phase.WON)
	assert_eq(b.lives, b.start_lives, "no lives lost")
	assert_eq(b.result()["stars"], 7, "a steal never touches the second star or Lose no lives")
	assert_eq(b.gold, b._clear_bonus(0), "only the wave clear bonus is left")


func test_every_other_leak_carries_gold_0() -> void:
	var b: Battle = Wx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("popthorn", 1)]}], false, {}, cat)
	assert_not_null(b)
	if b == null:
		return
	assert_eq(b.wave_preview(0)[0]["steal"], 0)
	b.start_next_wave()
	var log: Array = Fx.log_ticks(b, 3000)
	var leaked: Array = Fx.of_kind(log, &"leaked")
	assert_eq(leaked.size(), 1)
	if leaked.size() == 1:
		assert_eq([leaked[0][1]["lives"], leaked[0][1]["gold"]], [1, 0])


# Saves (15.23).

func _held_battle() -> Battle:
	var b: Battle = _crowd(["test_post", "test_drum", "test_post"], true)
	if b == null:
		return null
	_put(b, b.enemies[0], Vector2i(3, 2))
	_put(b, b.enemies[1], Vector2i(0, 2))
	_put(b, b.enemies[2], Vector2i(1, 2))               # drummed, outside the clock's ring
	_place(b, CLOCK_CELL, CLOCK)
	_place(b, Vector2i(4, 1), WELL)
	Fx.steps(b, 1)
	b.take_events()
	return b


func test_holds_and_rests_save_only_when_set_and_drums_are_worked_out_on_load() -> void:
	var b: Battle = _held_battle()
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	assert_eq([post.hold_ticks, b.enemies[2].drum_pct], [10, 30])
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var items: Array = data["enemies"]
	assert_eq(int(items[0]["hold_ticks"]), 10)
	assert_false((items[0] as Dictionary).has("rest_ticks"), "no rest while held")
	for key: String in ["hold_ticks", "rest_ticks", "drum_pct"]:
		assert_false((items[2] as Dictionary).has(key), "%s is not written when 0 or never" % key)
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	assert_eq([copy.enemies[0].hold_ticks, copy.enemies[2].drum_pct], [10, 30], "load works the drum out")
	assert_true(copy._holds_on)
	assert_eq(copy.enemy_numbers(copy.enemies[2].id), b.enemy_numbers(b.enemies[2].id), "the panels read the same")
	Fx.steps(b, 10)
	assert_eq([post.hold_ticks, post.rest_ticks], [0, Battle.REST_TICKS])
	items = JSON.parse_string(JSON.stringify(b.to_data()))["enemies"]
	assert_eq(int(items[0]["rest_ticks"]), Battle.REST_TICKS)
	assert_false((items[0] as Dictionary).has("hold_ticks"))
	var resting: Battle = Fx.restored(b)
	assert_not_null(resting)
	if resting != null:
		assert_eq(Fx.snapshot(resting), Fx.snapshot(b))


func test_hostile_hold_and_rest_saves_are_refused() -> void:
	var b: Battle = _held_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(data, cat), "the save itself loads")
	var bad: Array = [
		{"hold_ticks": -1}, {"hold_ticks": 1201}, {"hold_ticks": "10"}, {"hold_ticks": 1.5}, {"hold_ticks": null},
		{"hold_ticks": true}, {"rest_ticks": 1}, {"rest_ticks": 40}, {"drum_pct": 30}, {"held_ms": 500},
	]
	for change: Dictionary in bad:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][0] as Dictionary).merge(change, true)
		assert_null(Battle.from_data(item, cat), "refused: %s" % str(change))
	for change: Dictionary in [{"rest_ticks": -1}, {"rest_ticks": 41}, {"rest_ticks": "40"}, {"rest_ticks": 2.5}]:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][2] as Dictionary).merge(change, true)
		assert_null(Battle.from_data(item, cat), "refused: %s" % str(change))
	var good: Array = [[0, {"hold_ticks": 1200}], [0, {"hold_ticks": 1}], [2, {"rest_ticks": 40}], [2, {"rest_ticks": 1}],
		[2, {"hold_ticks": 0, "rest_ticks": 0}]]
	for pair: Array in good:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][pair[0]] as Dictionary).merge(pair[1], true)
		assert_not_null(Battle.from_data(item, cat), "allowed: %s" % str(pair[1]))
	var resting: Dictionary = data.duplicate(true)
	(resting["enemies"][0] as Dictionary).erase("hold_ticks")
	(resting["enemies"][0] as Dictionary)["rest_ticks"] = 5
	var loaded: Battle = Battle.from_data(resting, cat)
	assert_not_null(loaded, "any creature may rest")
	if loaded != null:
		assert_eq([loaded.enemies[0].hold_ticks, loaded.enemies[0].rest_ticks], [0, 5])


## Region 12's towers and creatures on the row map: Wishing Wells and Cuckoo Clocks of both
## paths, Sling Posts, a catapult and a Bakery; Popthorns, Drumkins, Pickpockets and Boomtum,
## with tower damage.
func _region12_battle() -> Battle:
	# Boomtum at a tenth of its health, so the towers pop it.
	var files: Array = Wx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "boomtum":
			item["health"] = 360
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 60, "groups": [Fx.group("boomtum", 1), Fx.group("drumkin", 6, 300, 500), Fx.group("popthorn", 8, 200, 400),
			Fx.group("pickpocket", 4, 500, 900)]},
		{"strength": 70, "groups": [Fx.group("drumkin", 6, 0, 400), Fx.group("popthorn", 8, 200, 300), Fx.group("pickpocket", 4, 100, 700)]},
	]
	var b: Battle = Wx.battle(Rx.ROW_GRID, waves, true, {}, stats)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, Vector2i(3, 1), CLOCK, 3, 0)
	_place(b, Vector2i(3, 3), CLOCK, 4, 1)
	_place(b, Vector2i(1, 1), WELL, 3, 0)
	_place(b, Vector2i(5, 3), WELL, 3, 1)
	_place(b, Vector2i(2, 1), &"sling_post", 3, 0)
	_place(b, Vector2i(4, 1), &"bakery")
	_place(b, Vector2i(5, 1), &"sling_post", 2)
	_place(b, Vector2i(1, 3), &"sling_post", 2)
	_place(b, Vector2i(2, 3), &"pumpkin_catapult", 2)
	_place(b, Vector2i(4, 3), &"tinkers_shed")
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region12_battle()
	if b == null:
		return
	b.start_next_wave()
	var marked: bool = false
	for i: int in 600:
		b.step()
		b.take_events()
		var held: bool = false
		var drummed: bool = false
		for e: EnemyState in b.enemies:
			held = held or e.hold_ticks > 0
			drummed = drummed or e.drum_pct > 0
		if held and drummed:
			marked = true
			break
	assert_true(marked, "saved with creatures held and drummed")
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the copy is the same game")
	var plain: Array = []
	var resumed: Array = []
	var kinds: Dictionary = {}
	var extra: bool = false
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
			extra = extra or (event["kind"] == &"defeated" and int(event["extra"]) > 0)
	assert_eq(resumed, plain, "the same events")
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the same state at the end")
	for kind: StringName in [&"fired", &"defeated", &"held", &"burst", &"tower_hit", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])
	assert_true(extra, "a Well paid extra gold")
	var boom_down: bool = false
	for event: Dictionary in plain:
		boom_down = boom_down or (event["kind"] == &"defeated" and event["enemy"] == &"boomtum")
	assert_true(boom_down, "Boomtum was popped")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region12_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 3000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])


func test_a_battle_with_none_of_it_saves_as_before() -> void:
	var b: Battle = _crowd(["test_post", "test_shell"])
	if b == null:
		return
	_place(b, CLOCK_CELL, &"sling_post")
	Fx.steps(b, 30)
	for item: Dictionary in (b.to_data()["enemies"] as Array):
		for key: String in ["hold_ticks", "rest_ticks", "drum_pct"]:
			assert_false(item.has(key), "no %s" % key)
