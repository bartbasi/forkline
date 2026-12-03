# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 16, Dawnreach (docs/ARCHITECTURE.md 15.18 S23, 15.21 to 15.23 and A13d; RULES 5.17,
## 6.7, 8.1; EXPANSION2 6.15, 6.16, 7.1 to 7.3): the Rooster Coop (kind crow), which sends
## walkers home with `sent_home` carrying its tower and spec; the Treehouse's growth; fluff;
## the Fluffle and Old Midnight. Their data checks, queries, events and saves. Proven on
## fixtures (region16_fixtures.gd): the real data lands with E16.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Ax: GDScript = preload("res://tests/sim/fixtures/region16_fixtures.gd")

const COOP: StringName = &"rooster_coop"
const TREE: StringName = &"treehouse"
const COOP_CELL: Vector2i = Vector2i(3, 1)             # on Rx.ROW_GRID, beside the road in row 2
const IN_RING: Vector2i = Vector2i(3, 2)               # 1 tile from COOP_CELL
const NEAR_RING: Vector2i = Vector2i(2, 2)             # 1.41 tiles from COOP_CELL
const OUT_OF_RING: Vector2i = Vector2i(0, 2)           # 3.16 tiles from COOP_CELL

var cat: Catalog = null


func before_each() -> void:
	cat = Ax.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## A battle in its first wave with still creatures of these types (one each, in order),
## none shot at yet. No tower damage unless asked.
func _crowd(types: Array, damage: bool = false, stats: Catalog = null) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Ax.battle(Rx.ROW_GRID, [{"groups": groups}], damage, {}, stats if stats != null else cat)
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
func _put(b: Battle, enemy: EnemyState, cell: Vector2i) -> void:
	if enemy.flying:
		b._launch(enemy, Sim.center(cell))
		b._place(enemy)
		enemy.prev_pos = enemy.pos
	else:
		Rx.put(b, enemy, cell)
	b._bucket_ok = false


func _kinds(events: Array[Dictionary]) -> Array:
	var out: Array = []
	for event: Dictionary in events:
		out.append(event["kind"])
	return out


func _of_kind(events: Array[Dictionary], kind: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for event: Dictionary in events:
		if event["kind"] == kind:
			out.append(event)
	return out


## The ids sent home in these events, in order.
func _sent(events: Array[Dictionary]) -> Array:
	var out: Array = []
	for event: Dictionary in _of_kind(events, &"sent_home"):
		out.append(event["id"])
	return out


# Data (15.21).

func test_the_fixture_reads_coops_treehouses_and_the_new_creatures() -> void:
	assert_not_null(cat, "the region 16 fixture loads")
	if cat == null:
		return
	assert_true(Catalog.TOWER_KINDS.has("crow"))
	var coop: TowerStats = cat.tower(COOP).stats(1, -1)
	assert_eq([cat.tower(COOP).kind, coop.reach, coop.reload_ms, coop.targets, coop.hits_ground, coop.hits_air, coop.damage,
		coop.health], [&"crow", 200, 20000, 1, false, false, 0, 100])
	assert_eq([cat.tower(COOP).stats(3, 1).targets, cat.tower(COOP).stats(6, 1).targets, cat.tower(COOP).stats(6, 0).reload_ms],
		[2, 3, 5700])
	var tree: TowerStats = cat.tower(TREE).stats(1, -1)
	assert_eq([cat.tower(TREE).kind, tree.damage, tree.reload_ms, tree.reach, tree.growth_step, tree.growth_max, tree.hits_air],
		[&"attack", 16, 1500, 300, 10, 50, true])
	assert_eq([cat.tower(TREE).stats(3, 0).growth_max, cat.tower(TREE).stats(6, 0).growth_max, cat.tower(TREE).stats(3, 1).growth_max],
		[100, 100, 50])
	assert_eq([tree.numbers()["growth_step"], tree.numbers()["growth_max"]], [10, 50])
	assert_eq([tree.copy().growth_step, tree.copy().growth_max], [10, 50], "copy() keeps them")
	var sling: Dictionary = cat.tower(&"sling_post").stats(1, -1).numbers()
	assert_eq([sling["growth_step"], sling["growth_max"]], [0, 0], "absent is 0")
	assert_eq([cat.enemy(&"fluffle").fluff_ms, cat.enemy(&"scamp").fluff_ms], [3000, 0])
	var midnight: EnemyType = cat.enemy(&"old_midnight")
	assert_eq([midnight.boss, midnight.summon["enemy"], midnight.summon["count"], midnight.dig_ms, midnight.tower_attack["pick"],
		midnight.tower_attack["damage"]], [true, &"fluffle", 2, 2000, &"all", 25])
	assert_eq([cat.hurts_towers(&"old_midnight"), cat.hurts_towers(&"fluffle")], [true, false])


func test_hostile_rooster_coops_are_refused() -> void:
	for change: Dictionary in [{"reload_ms": null}, {"reload_ms": 0}, {"reload_ms": 75}, {"reload_ms": 60050}, {"reach": null},
			{"reach": 0}, {"targets": 0}, {"targets": 4}, {"targets": "2"}, {"targets": 1.5}, {"hits": "ground"}, {"damage": 5},
			{"growth_step": 10, "growth_max": 50}, {"health": null}]:
		assert_false(Ax.problems_with("rooster_coop", 0, change).is_empty(), "a Rooster Coop refuses %s" % str(change))
	assert_true(_has(Ax.problems_with("rooster_coop", 0, {"hits": "ground"}), "unknown key hits"))
	assert_true(_has(Ax.problems_with("rooster_coop", 0, {"reload_ms": null}), "reload_ms"))
	for edge: Dictionary in [{"targets": 1}, {"targets": 3}, {"targets": null}, {"reload_ms": 50}, {"reload_ms": 60000},
			{"reach": 1}, {"reach": 1000}]:
		assert_true(Ax.problems_with("rooster_coop", 0, edge).is_empty(), "allowed: %s" % str(edge))
	var files: Array = Ax.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "rooster_coop":
			tower["kind"] = "rooster"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_hostile_treehouses_are_refused() -> void:
	for change: Dictionary in [{"growth_step": 0}, {"growth_step": 101}, {"growth_step": "10"}, {"growth_step": 10.5},
			{"growth_step": true}, {"growth_max": 0}, {"growth_max": 1001}, {"growth_max": "50"}, {"growth_max": null},
			{"growth_step": null}]:
		assert_false(Ax.problems_with("treehouse", 0, change).is_empty(), "a Treehouse refuses %s" % str(change))
	assert_true(_has(Ax.problems_with("treehouse", 0, {"growth_max": null}), "growth_step and growth_max come together"))
	for edge: Dictionary in [{"growth_step": 1}, {"growth_step": 100}, {"growth_max": 1}, {"growth_max": 1000}]:
		assert_true(Ax.problems_with("treehouse", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# On every block or on none, as peck and sting are.
	for index: int in [1, 3, 9]:
		assert_true(_has(Ax.problems_with("treehouse", index, {"growth_step": null, "growth_max": null}),
			"growth_step is on every stat block or on none"), "block %d" % index)
	for id: String in ["rooster_coop", "library", "lullaby_bell", "bakery"]:
		assert_true(_has(Ax.problems_with(id, 0, {"growth_step": 10, "growth_max": 50}), "unknown key growth_step"),
			"%s holds no growth" % id)


func test_hostile_fluff_is_refused() -> void:
	for change: Dictionary in [{"fluff_ms": 0}, {"fluff_ms": 49}, {"fluff_ms": 60050}, {"fluff_ms": 75}, {"fluff_ms": "3000"},
			{"fluff_ms": 3000.5}, {"fluff_ms": true}, {"nap_ms": 1000}]:
		assert_false(Ax.creature_problems_with("fluffle", change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Ax.creature_problems_with("fluffle", {"nap_ms": 1000}), "a creature that naps cannot fluff"))
	for edge: Dictionary in [{"fluff_ms": 50}, {"fluff_ms": 60000}, {"fluff_ms": null}]:
		assert_true(Ax.creature_problems_with("fluffle", edge).is_empty(), "allowed: %s" % str(edge))


# Crows (15.22).

func test_a_coop_sends_home_the_walker_with_the_most_health_in_its_ring() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post"])
	if b == null:
		return
	var low: EnemyState = b.enemies[0]
	var high: EnemyState = b.enemies[1]
	var far: EnemyState = b.enemies[2]
	_put(b, low, NEAR_RING)
	_put(b, high, IN_RING)
	_put(b, far, OUT_OF_RING)
	low.health = 500
	high.health = 900
	far.health = 99999                                   # the most, but out of the ring
	var coop: TowerState = _place(b, COOP_CELL, COOP)
	b.take_events()
	var gold: int = b.gold
	var lives: int = b.lives
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	var sent: Array[Dictionary] = _of_kind(events, &"sent_home")
	assert_eq(sent.size(), 1)
	if sent.size() == 1:
		assert_eq(sent[0], {"kind": &"sent_home", "cell": COOP_CELL, "tower": COOP, "spec": -1, "id": high.id,
			"enemy": &"test_post", "pos": Sim.center(IN_RING)})
	assert_null(b.enemy_with_id(high.id), "it leaves the map at once")
	assert_eq(b.enemies.size(), 2)
	assert_eq([b.gold, b.lives], [gold, lives], "no bounty and no lives")
	for kind: StringName in [&"defeated", &"leaked", &"burst", &"released"]:
		assert_eq(_of_kind(events, kind).size(), 0, "no %s" % kind)
	assert_eq(coop.reload, 20000 * 100 - Sim.MS_PER_TICK * 100, "the beat starts again")
	# The next beat comes when the timer runs out again, and takes the one left in the ring.
	Fx.steps(b, 398)
	assert_eq(_sent(b.take_events()), [])
	Fx.steps(b, 1)
	assert_eq(_sent(b.take_events()), [low.id])


func test_a_tie_goes_to_the_lower_id_and_a_dawn_chorus_sends_two() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post"])
	if b == null:
		return
	for e: EnemyState in b.enemies:
		_put(b, e, IN_RING)
	_place(b, COOP_CELL, COOP)
	Fx.steps(b, 1)
	assert_eq(_sent(b.take_events()), [0], "a tie: the lowest id")
	var c: Battle = _crowd(["test_post", "test_post", "test_post"])
	if c == null:
		return
	var healths: Array[int] = [300, 700, 700]
	for k: int in 3:
		_put(c, c.enemies[k], IN_RING)
		c.enemies[k].health = healths[k]
	_place(c, COOP_CELL, COOP, 3, 1)
	c.take_events()
	Fx.steps(c, 1)
	var events: Array[Dictionary] = c.take_events()
	assert_eq(_sent(events), [1, 2], "the two with the most, a tie to the lower id first")
	for event: Dictionary in _of_kind(events, &"sent_home"):
		assert_eq([event["tower"], event["spec"]], [COOP, 1], "the Dawn Chorus's path rides on the event")
	assert_eq(c.enemies.size(), 1)
	# A Loud Rooster at tier 4 keeps its path.
	var d: Battle = _crowd(["test_post"])
	if d == null:
		return
	_put(d, d.enemies[0], IN_RING)
	_place(d, COOP_CELL, COOP, 4, 0)
	d.take_events()
	Fx.steps(d, 1)
	var loud: Array[Dictionary] = _of_kind(d.take_events(), &"sent_home")
	assert_eq(loud.size(), 1)
	if loud.size() == 1:
		assert_eq(loud[0]["spec"], 0)


func test_never_a_boss_a_flyer_or_a_creature_that_cannot_be_hit() -> void:
	for type: String in ["grabblepaws", "test_flier", "sleepyhead", "test_digger"]:
		var b: Battle = _crowd([type])
		if b == null:
			return
		var e: EnemyState = b.enemies[0]
		_put(b, e, IN_RING)
		if type == "test_flier":
			e.low_ticks = 40                                 # a low flyer is still a flyer
			b._lows_on = true
		if type == "sleepyhead":
			e.napped = true
			e.nap_ticks = 40
		if type == "test_digger":
			Fx.steps(b, 1)                                   # it digs under 50 ms after it appears
			assert_true(e.dig_ticks > 0, "dug under")
			b.take_events()
		var coop: TowerState = _place(b, COOP_CELL, COOP)
		Fx.steps(b, 3)
		assert_eq(_sent(b.take_events()), [], "%s does not go home" % type)
		assert_eq(coop.reload, 0, "with nothing to send, the beat waits at 0")


func test_hidden_cloaked_slippery_and_held_walkers_go_home() -> void:
	for type: String in ["test_slip", "leafcloak", "test_post", "mistwisp"]:
		var b: Battle = _crowd([type])
		if b == null:
			return
		var e: EnemyState = b.enemies[0]
		_put(b, e, IN_RING)
		if type == "test_post":
			e.hold_ticks = 30
			b._holds_on = true
		e.hidden = true                                      # hiding stops aiming only
		_place(b, COOP_CELL, COOP)
		Fx.steps(b, 1)
		assert_eq(_sent(b.take_events()), [e.id], "%s goes home: crowing is not a hit" % type)


func test_no_burst_split_or_release_and_owed_thorns_are_lost() -> void:
	var b: Battle = _crowd(["test_pop", "test_puffer", "test_nose"], true)
	if b == null:
		return
	var pop: EnemyState = b.enemies[0]
	var puffer: EnemyState = b.enemies[1]
	var nose: EnemyState = b.enemies[2]
	for e: EnemyState in b.enemies:
		_put(b, e, IN_RING)
	puffer.health = 98000                                 # the pop has 40
	var fence: TowerState = _place(b, Vector2i(2, 1), &"gingerbread_house", 3, 1)
	assert_true(fence.stats.thorns > 0)
	var coop: TowerState = _place(b, COOP_CELL, COOP, 6, 1)  # three at once
	assert_eq(coop.stats.targets, 3)
	b.take_events()
	nose.attack_left = 5000                               # it bites the fence in step 2(i), then goes home
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	assert_eq(_sent(events), [nose.id, puffer.id, pop.id], "most health first")
	assert_eq(_of_kind(events, &"tower_hit").size(), 1, "the bite landed first")
	for kind: StringName in [&"thorns", &"burst", &"released", &"defeated"]:
		assert_eq(_of_kind(events, kind).size(), 0, "no %s" % kind)
	assert_eq([b._owing.size(), nose.thorns], [0, 0], "nothing is owed after the tick")
	assert_eq(b.enemies.size(), 0)
	Fx.steps(b, 20)
	assert_eq(b.enemies.size(), 0, "no split comes out later")
	assert_true(b.phase != Battle.Phase.WAVE, "the wave is cleared: they are gone for it")


func test_a_knocked_out_coop_does_nothing_and_a_coop_takes_no_aim() -> void:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	_put(b, post, IN_RING)
	var coop: TowerState = _place(b, COOP_CELL, COOP)
	assert_eq(b.set_aim(COOP_CELL, TowerState.Aim.LAST), &"no_aim")
	assert_true(b._has_beats)
	b._hurt(coop, post, 1000)
	assert_true(coop.knocked_out)
	assert_false(b._has_beats, "no working beat tower stands")
	Fx.steps(b, 3)
	assert_eq(_sent(b.take_events()), [])
	assert_eq(b.enemies.size(), 1)


func test_coops_crow_after_the_other_beats_in_spot_order_and_the_gone_never_move() -> void:
	var b: Battle = _crowd(["test_post", "test_post"], true)
	if b == null:
		return
	_put(b, b.enemies[0], IN_RING)
	_put(b, b.enemies[1], Vector2i(5, 2))
	b.enemies[0].health = 900
	var shed: TowerState = _place(b, Vector2i(4, 3), &"tinkers_shed")
	var sling: TowerState = _place(b, Vector2i(5, 3), &"sling_post")
	sling.health = 50                                      # damaged, 1 tile from the shed
	_place(b, Vector2i(5, 1), COOP)                       # reaches [5, 2] only
	_place(b, COOP_CELL, COOP)                            # reaches [3, 2]
	b.take_events()
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	var order: Array = []
	for event: Dictionary in events:
		if event["kind"] == &"mended" or event["kind"] == &"sent_home":
			order.append([event["kind"], event["cell"]])
	assert_eq(order, [[&"mended", shed.cell], [&"sent_home", COOP_CELL], [&"sent_home", Vector2i(5, 1)]],
		"sheds first, then coops in spot order")
	assert_eq(b.enemies.size(), 0)
	assert_eq(_of_kind(events, &"leaked").size(), 0)


# Growth (15.22).

func _waves(count: int) -> Array:
	var out: Array = []
	for w: int in count:
		out.append({"groups": [Fx.group("scamp", 1)]})
	return out


func test_a_treehouse_grows_with_each_cleared_wave_up_to_its_most() -> void:
	var b: Battle = Ax.battle(Rx.ROW_GRID, _waves(7), false, {}, cat)
	if b == null:
		return
	var tree: TowerState = _place(b, Vector2i(1, 1), TREE)
	assert_eq([tree.growth, b.tower_numbers(tree.cell)["growth"]], [0, 0])
	var seen: Array = []
	for w: int in 7:
		assert_eq(b.start_next_wave(), Battle.DONE)
		Fx.run_wave(b)
		seen.append(tree.growth)
	assert_eq(seen, [10, 20, 30, 40, 50, 50, 50], "10 a wave, up to 50")
	assert_eq(b.tower_numbers(tree.cell)["growth"], 50)
	assert_eq(b.tower_numbers(tree.cell)["damage"], 16, "the panel's damage is the tier's")


func test_with_tower_damage_a_treehouse_grows_only_at_full_health() -> void:
	var b: Battle = Ax.battle(Rx.ROW_GRID, _waves(4), true, {}, cat)
	if b == null:
		return
	var tree: TowerState = _place(b, Vector2i(1, 1), TREE)
	tree.health = 99
	b.start_next_wave()
	Fx.run_wave(b)
	assert_eq(tree.growth, 0, "damaged: it does not grow")
	assert_eq(b.repair_tower(tree.cell), Battle.DONE)
	b.start_next_wave()
	Fx.run_wave(b)
	assert_eq(tree.growth, 10, "repaired, it grows")
	b._hurt(tree, EnemyState.new(), 1000)
	assert_true(tree.knocked_out)
	assert_eq(tree.growth, 0, "a knock-out loses the growth")
	b.start_next_wave()
	Fx.run_wave(b)
	assert_eq(tree.growth, 0, "a knocked out tower never grows")
	assert_eq(b.repair_tower(tree.cell), Battle.DONE)
	assert_eq(tree.growth, 0, "a repair gives none back")
	b.start_next_wave()
	Fx.run_wave(b)
	assert_eq(tree.growth, 10)


func test_growth_multiplies_the_damage_before_the_bakery_bonus() -> void:
	# [tier, spec, growth, Bakery bonus, damage dealt to a creature with no armor]
	var cases: Array = [
		[1, 0, 0, 0, 16], [1, 0, 30, 0, 21], [1, 0, 50, 0, 24], [1, 0, 3, 0, 16], [1, 0, 22, 0, 20],
		[1, 0, 30, 3, 24], [2, 0, 50, 0, 39], [3, 1, 50, 0, 20], [3, 0, 100, 2, 78],
	]
	for case: Array in cases:
		var b: Battle = _crowd(["test_post"])
		if b == null:
			return
		var post: EnemyState = b.enemies[0]
		_put(b, post, IN_RING)
		var tree: TowerState = _place(b, COOP_CELL, TREE, case[0], case[1])
		tree.growth = case[2]
		tree.got_damage = case[3]
		var before: int = post.health
		Fx.steps(b, 1)
		assert_eq(before - post.health, case[4], "case %s" % str(case))


func test_an_upgrade_keeps_the_growth_up_to_the_new_most() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var tree: TowerState = _place(b, COOP_CELL, TREE, 2)
	tree.growth = 50
	assert_eq(b.upgrade_tower(COOP_CELL, 0), Battle.DONE)
	assert_eq(tree.growth, 50, "a Mighty Oak keeps it, and may grow to 100")
	assert_eq(b.upgrade_tower(COOP_CELL), Battle.DONE)
	assert_eq(tree.growth, 50)
	# A path whose most is lower cuts the growth to it.
	var files: Array = Ax.stats_files()
	Rx._change(files, "treehouse", 2, {"growth_max": 30})
	var low: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_not_null(low)
	var c: Battle = _crowd(["test_post"], false, low)
	if c == null:
		return
	var oak: TowerState = _place(c, COOP_CELL, TREE, 2)
	oak.growth = 50
	assert_eq(c.upgrade_tower(COOP_CELL, 0), Battle.DONE)
	assert_eq(oak.growth, 30)
	assert_eq(c.sell_tower(COOP_CELL), Battle.DONE, "selling loses it with the tower")


# Fluff (15.22).

func test_a_fluffle_left_alone_for_three_seconds_is_back_to_full_health() -> void:
	var b: Battle = _crowd(["test_fluff"])
	if b == null:
		return
	var f: EnemyState = b.enemies[0]
	assert_eq(f.fluff_ticks, 60)
	f.calm_ticks = 0
	f.health = 50000
	Fx.steps(b, 59)
	assert_eq([f.calm_ticks, f.health], [59, 50000])
	assert_eq(_of_kind(b.take_events(), &"fluffed").size(), 0)
	Fx.steps(b, 1)
	assert_eq([f.calm_ticks, f.health], [60, f.max_health])
	var fluffed: Array[Dictionary] = _of_kind(b.take_events(), &"fluffed")
	assert_eq(fluffed.size(), 1)
	if fluffed.size() == 1:
		assert_eq(fluffed[0], {"kind": &"fluffed", "id": f.id, "enemy": &"test_fluff", "pos": f.prev_pos},
			"where it stood before it moved")
	Fx.steps(b, 5)
	assert_eq(f.calm_ticks, 60, "the count stays at its most")
	assert_eq(_of_kind(b.take_events(), &"fluffed").size(), 0, "at full health, nothing to fluff")


func test_any_damage_starts_the_count_again_and_a_bubble_pop_does_not() -> void:
	var b: Battle = _crowd(["test_fluff"])
	if b == null:
		return
	var f: EnemyState = b.enemies[0]
	var sling: TowerStats = cat.tower(&"sling_post").stats(1, -1)
	f.calm_ticks = 40
	b._hit(0, sling, 0)
	assert_eq(f.calm_ticks, 0, "a hit")
	f.calm_ticks = 40
	b._strike(f, 10)
	assert_eq(f.calm_ticks, 0, "thorns")
	f.calm_ticks = 30
	f.sting = 5
	f.sting_ticks = 11
	b._stings_on = true
	Fx.steps(b, 1)
	assert_eq([f.sting_ticks, f.calm_ticks], [10, 0], "a sting tick")
	f.calm_ticks = 30
	f.bubble = true
	var health: int = f.health
	b._hit(0, sling, 0)
	assert_eq([f.calm_ticks, f.health, f.bubble], [30, health, false], "a pop is not damage")
	f.bubble = true
	b._strike(f, 10)
	assert_eq(f.calm_ticks, 30)


func test_a_fluff_lands_in_the_timers_step_before_the_towers_shoot() -> void:
	var b: Battle = _crowd(["test_fluff"])
	if b == null:
		return
	var f: EnemyState = b.enemies[0]
	_put(b, f, IN_RING)
	f.calm_ticks = 59
	f.health = 50000
	_place(b, COOP_CELL, &"sling_post")
	b.take_events()
	Fx.steps(b, 1)
	var kinds: Array = _kinds(b.take_events())
	assert_true(kinds.has(&"fluffed") and kinds.has(&"fired"))
	assert_true(kinds.find(&"fluffed") < kinds.find(&"fired"), "fluffed, then the shot")
	assert_eq([f.health, f.calm_ticks], [f.max_health - 6, 0])


# Old Midnight (EXPANSION2 7.3): today's stomp, dig and summon.

func test_old_midnight_stomps_cloaks_and_calls_fluffles() -> void:
	var files: Array = Ax.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "old_midnight":
			item["speed"] = 1                               # still, so the towers stay in reach
	var still: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var b: Battle = _crowd(["old_midnight"], true, still)
	if b == null:
		return
	var boss: EnemyState = b.enemies[0]
	_put(b, boss, IN_RING)
	var tree: TowerState = _place(b, COOP_CELL, TREE)
	var coop: TowerState = _place(b, Vector2i(4, 3), COOP)
	var far: TowerState = _place(b, Vector2i(6, 1), &"sling_post")   # 3.16 tiles: out of the stomp's reach
	b.take_events()
	var log: Array = Fx.log_ticks(b, 400)
	var stomps: Array = []
	for entry: Array in Fx.of_kind(log, &"tower_hit"):
		var event: Dictionary = entry[1]
		assert_eq([event["enemy"], event["damage"]], [&"old_midnight", 25])
		assert_ne(event["cell"], far.cell)
		if not stomps.has(entry[0]):
			stomps.append(entry[0])
	assert_eq(stomps.size(), 3, "a stomp every 6.0 s: %s" % str(stomps))
	for k: int in range(1, stomps.size()):
		assert_eq(stomps[k] - stomps[k - 1], 120)
	assert_eq(Fx.of_kind(log, &"tower_hit").size(), 6, "each stomp hits both towers in reach")
	assert_eq([tree.health, coop.health, far.health], [25, 25, 100])
	assert_eq(_sent_ids(log, boss.id), [], "a boss never goes home")
	var digs: Array = Fx.ticks(Fx.of_kind(log, &"burrowed"))
	var ups: Array = Fx.ticks(Fx.of_kind(log, &"surfaced"))
	assert_true(digs.size() >= 2 and ups.size() >= 2, "it wraps itself in night: %s %s" % [str(digs), str(ups)])
	if digs.size() >= 2 and ups.size() >= 2:
		assert_eq([ups[0] - digs[0], digs[1] - digs[0]], [40, 200], "2.0 s of night every 10.0 s")
	var calls: Array = Fx.of_kind(log, &"released")
	assert_true(calls.size() >= 2)
	for entry: Array in calls:
		assert_eq([entry[1]["source"], entry[1]["enemy"], entry[1]["count"]], [&"old_midnight", &"fluffle", 2])
	if calls.size() >= 2:
		assert_eq(calls[1][0] - calls[0][0], 160, "every 8.0 s")
	# A stomp due while it is wrapped in night is lost.
	b.take_events()
	boss.dig_ticks = 10
	boss.out_of_reach = true
	boss.attack_left = 5000
	var health: Array[int] = [tree.health, coop.health]
	Fx.steps(b, 1)
	assert_eq(_of_kind(b.take_events(), &"tower_hit").size(), 0)
	assert_eq([tree.health, coop.health], health)


func _sent_ids(log: Array, id: int) -> Array:
	var out: Array = []
	for entry: Array in Fx.of_kind(log, &"sent_home"):
		if entry[1]["id"] == id:
			out.append(entry[0])
	return out


# Saves (15.23).

func _saved_battle() -> Battle:
	var b: Battle = _crowd(["test_fluff", "test_post", "test_fluff"], true)
	if b == null:
		return null
	_put(b, b.enemies[0], IN_RING)
	_put(b, b.enemies[1], NEAR_RING)
	_put(b, b.enemies[2], OUT_OF_RING)
	var tree: TowerState = _place(b, COOP_CELL, TREE)
	tree.growth = 30
	_place(b, Vector2i(5, 1), COOP)                       # nothing in its ring: it waits
	_place(b, Vector2i(5, 3), &"sling_post")
	Fx.steps(b, 3)
	b.take_events()
	return b


func test_growth_and_the_fluff_count_save_and_load_back() -> void:
	var b: Battle = _saved_battle()
	if b == null:
		return
	assert_true(b.enemies[0].health < b.enemies[0].max_health, "the near Fluffle was hit")
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var towers: Array = data["towers"]
	assert_eq(int(towers[0]["growth"]), 30)
	assert_false((towers[1] as Dictionary).has("growth"), "a coop holds no growth")
	assert_false((towers[2] as Dictionary).has("growth"))
	var items: Array = data["enemies"]
	assert_true((items[0] as Dictionary).has("calm_ticks"), "always on a creature that fluffs")
	assert_true((items[2] as Dictionary).has("calm_ticks"))
	assert_eq(int(items[2]["calm_ticks"]), b.enemies[2].calm_ticks)
	assert_false((items[1] as Dictionary).has("calm_ticks"), "never on one that does not")
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	assert_eq([copy.towers[0].growth, copy.enemies[2].calm_ticks, copy.enemies[2].fluff_ticks, copy._fluffers.size()],
		[30, b.enemies[2].calm_ticks, 60, 2])
	assert_eq(copy.tower_numbers(COOP_CELL), b.tower_numbers(COOP_CELL), "the panels read the same")
	for battle: Battle in [b, copy]:
		Fx.steps(battle, 80)
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))


func test_hostile_growth_and_fluff_saves_are_refused() -> void:
	var b: Battle = _saved_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(data, cat), "the save itself loads")
	for change: Dictionary in [{"growth": -1}, {"growth": 51}, {"growth": "30"}, {"growth": 30.5}, {"growth": null},
			{"growth": true}]:
		var item: Dictionary = data.duplicate(true)
		(item["towers"][0] as Dictionary).merge(change, true)
		assert_null(Battle.from_data(item, cat), "refused: %s" % str(change))
	for change: Dictionary in [{"growth": 0}, {"growth": 1}, {"growth": 50}]:
		var item: Dictionary = data.duplicate(true)
		(item["towers"][0] as Dictionary).merge(change, true)
		assert_not_null(Battle.from_data(item, cat), "allowed: %s" % str(change))
	for k: int in [1, 2]:
		var item: Dictionary = data.duplicate(true)
		(item["towers"][k] as Dictionary)["growth"] = 0
		assert_null(Battle.from_data(item, cat), "towers[%d] holds no growth key" % k)
	# A knocked out Treehouse has none.
	var out: Dictionary = data.duplicate(true)
	(out["towers"][0] as Dictionary).merge({"health": 0}, true)
	assert_null(Battle.from_data(out, cat), "knocked out with growth")
	(out["towers"][0] as Dictionary).erase("growth")
	assert_not_null(Battle.from_data(out, cat), "knocked out with none")
	# The fluff count.
	for change: Dictionary in [{"calm_ticks": -1}, {"calm_ticks": 61}, {"calm_ticks": "5"}, {"calm_ticks": 1.5},
			{"calm_ticks": true}, {"calm_ticks": null}, {"calm_ticks": 60}]:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][0] as Dictionary).merge(change, true)
		assert_null(Battle.from_data(item, cat), "refused on a hurt Fluffle: %s" % str(change))
	var missing: Dictionary = data.duplicate(true)
	(missing["enemies"][0] as Dictionary).erase("calm_ticks")
	assert_null(Battle.from_data(missing, cat), "required on a creature that fluffs")
	var other: Dictionary = data.duplicate(true)
	(other["enemies"][1] as Dictionary)["calm_ticks"] = 0
	assert_null(Battle.from_data(other, cat), "refused on one that does not")
	for change: Dictionary in [{"calm_ticks": 0}, {"calm_ticks": 59}]:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][0] as Dictionary).merge(change, true)
		assert_not_null(Battle.from_data(item, cat), "allowed on a hurt Fluffle: %s" % str(change))
	var full: Dictionary = data.duplicate(true)
	(full["enemies"][2] as Dictionary).merge({"calm_ticks": 60}, true)
	assert_not_null(Battle.from_data(full, cat), "at the full count at full health")


## Region 16's towers and creatures on the row map with tower damage: a Treehouse and a Sling
## Post over the first half of the road, then a gap of more than 3.0 s where Fluffles fluff back;
## a Dawn Chorus and a Loud Rooster sending walkers home from the same half; a Tinker's Shed.
## Fluffles, Old Midnight at a tenth of its health with its stomp and its calls, and Scamps.
func _region16_battle() -> Battle:
	var files: Array = Ax.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "old_midnight":
			item["health"] = 500
			item["lives"] = 1
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 100, "groups": [Fx.group("old_midnight", 1), Fx.group("fluffle", 10, 300, 700), Fx.group("scamp", 8, 200, 500)]},
		{"strength": 120, "groups": [Fx.group("fluffle", 12, 0, 600), Fx.group("scamp", 10, 100, 400)]},
	]
	var b: Battle = Ax.battle(Rx.ROW_GRID, waves, true, {}, stats)
	assert_not_null(b)
	if b == null:
		return null
	b.start_lives = 1000
	b.lives = 1000
	_place(b, Vector2i(1, 0), TREE)
	_place(b, Vector2i(1, 1), &"sling_post")
	_place(b, Vector2i(1, 3), COOP, 4, 1)
	_place(b, Vector2i(2, 3), COOP, 3, 0)
	_place(b, Vector2i(3, 0), &"tinkers_shed")
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region16_battle()
	if b == null:
		return
	b.start_next_wave()
	var marked: bool = false
	for i: int in 800:
		b.step()
		b.take_events()
		var fluffers: int = 0
		var calm: bool = false
		for e: EnemyState in b.enemies:
			fluffers += 1 if e.fluff_ticks > 0 else 0
			calm = calm or (e.calm_ticks > 0 and e.health < e.max_health)
		if fluffers >= 2 and calm:
			marked = true
			break
	assert_true(marked, "saved with Fluffles on the map, one counting towards its fluff")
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
	for kind: StringName in [&"fired", &"defeated", &"sent_home", &"fluffed", &"tower_hit", &"released", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])
	assert_true(b.tower_at(Vector2i(1, 0)).growth > 0 or b.tower_at(Vector2i(1, 0)).health < 100,
		"the Treehouse grew, unless it was hurt")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region16_battle()
		if b == null:
			return
		b.start_next_wave()
		Fx.run_wave(b, 4000)
		runs.append(Fx.snapshot(b))
	assert_eq(runs[0], runs[1])


func test_a_battle_with_none_of_it_saves_as_before() -> void:
	var b: Battle = _crowd(["test_post", "test_shell"])
	if b == null:
		return
	_place(b, COOP_CELL, &"sling_post")
	_place(b, Vector2i(5, 1), TREE)                       # a Treehouse that has not grown
	Fx.steps(b, 30)
	for item: Dictionary in (b.to_data()["towers"] as Array):
		assert_false(item.has("growth"), "no growth key")
	for item: Dictionary in (b.to_data()["enemies"] as Array):
		assert_false(item.has("calm_ticks"), "no calm_ticks")
