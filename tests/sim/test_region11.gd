# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 11, Heatherfold (docs/ARCHITECTURE.md 15.18 S18, 15.21 to 15.23; RULES 5.17, 6.7,
## 8.3; EXPANSION2 6.5, 6.6, 7.2, 7.3): the Woodpecker Post's pecks and MAX_PECKS, the Nettle
## Hut's stings, lends with MAX_AURAS, and the hit cap; the Potlid, the Wobbler and
## Kettlehump. Their data checks, queries and saves. Proven on fixtures
## (region11_fixtures.gd): the real data lands with E11.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Lx: GDScript = preload("res://tests/sim/fixtures/region11_fixtures.gd")

const BEAK: StringName = &"woodpecker_post"
const NETTLE: StringName = &"nettle_hut"
const POST_CELL: Vector2i = Vector2i(3, 1)             # on Rx.ROW_GRID, beside the road in row 2
const TILE: int = Sim.UNIT

var cat: Catalog = null


func before_each() -> void:
	cat = Lx.catalog()


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## A battle in its first wave with still creatures of these types (one each, in order),
## none shot at yet. No tower damage unless asked.
func _crowd(types: Array, damage: bool = false, grid: Array = Rx.ROW_GRID, strength: int = 100) -> Battle:
	var groups: Array = []
	for k: int in types.size():
		groups.append(Fx.group(types[k], 1, k * 50))
	var b: Battle = Lx.battle(grid, [{"strength": strength, "groups": groups}], damage, {}, cat)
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


## A plain stat block for one test hit on the ground.
static func _shot(damage: int, pierce: bool = false) -> TowerStats:
	var out: TowerStats = TowerStats.new()
	out.damage = damage
	out.hits_ground = true
	out.pierce = pierce
	return out


# Data (15.21).

func test_the_fixture_reads_pecks_stings_lends_and_caps() -> void:
	assert_not_null(cat, "the region 11 fixture loads")
	if cat == null:
		return
	var beak: TowerStats = cat.tower(BEAK).stats(1, -1)
	assert_eq([beak.peck, beak.sting, beak.sting_ms, beak.damage, beak.reload_ms, beak.reach, beak.hits_air], [1, 0, 0, 4, 500, 250, false])
	assert_eq([cat.tower(BEAK).stats(3, 0).peck, cat.tower(BEAK).stats(5, 0).peck], [2, 3], "Ironbeak takes 2, then 3")
	assert_eq([cat.tower(BEAK).stats(3, 1).targets, cat.tower(BEAK).stats(5, 1).targets], [2, 3], "Twin Beaks")
	var nettle: TowerStats = cat.tower(NETTLE).stats(1, -1)
	assert_eq([nettle.sting, nettle.sting_ms, nettle.peck, nettle.damage, nettle.reload_ms], [2, 3000, 0, 2, 1000])
	assert_eq([cat.tower(NETTLE).stats(3, 0).sting, cat.tower(NETTLE).stats(3, 1).splash], [7, 100])
	assert_eq(cat.tower(NETTLE).stats(6, 1).sting, 8)
	var numbers: Dictionary = beak.numbers()
	assert_eq([numbers["peck"], numbers["sting"], numbers["sting_ms"]], [1, 0, 0])
	numbers = nettle.numbers()
	assert_eq([numbers["peck"], numbers["sting"], numbers["sting_ms"]], [0, 2, 3000])
	assert_eq(Fx.catalog().tower(&"sling_post").stats(1, -1).numbers()["sting"], 0, "absent is 0")
	var copy: TowerStats = cat.tower(NETTLE).stats(3, 0).copy()
	assert_eq([copy.sting, copy.sting_ms], [7, 3000], "copy() keeps them")
	assert_eq(cat.tower(BEAK).stats(3, 0).copy().peck, 2)
	assert_eq([cat.enemy(&"potlid").lend, cat.enemy(&"potlid").cap_pct], [{"armor": 3, "reach": 150}, 0])
	assert_eq([cat.enemy(&"wobbler").lend, cat.enemy(&"wobbler").cap_pct], [{}, 5])
	var kettle: EnemyType = cat.enemy(&"kettlehump")
	assert_eq([kettle.boss, kettle.armor, kettle.lend, kettle.cap_pct], [true, 6, {"armor": 4, "reach": 200}, 2])
	assert_eq([cat.enemy(&"gnawler").lend, cat.enemy(&"gnawler").cap_pct], [{}, 0], "absent is {} and 0")


func test_hostile_pecks_are_refused() -> void:
	for change: Dictionary in [{"peck": 0}, {"peck": 1001}, {"peck": "1"}, {"peck": 1.5}, {"peck": null},
			{"sting": 2, "sting_ms": 3000}, {"lure_ms": 1000, "hits": "air"}]:
		assert_false(Lx.problems_with("woodpecker_post", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Lx.problems_with("woodpecker_post", 0, {"peck": null}), "peck is on every stat block or on none"))
	assert_true(_has(Lx.problems_with("woodpecker_post", 8, {"peck": null}), "peck is on every stat block or on none"),
		"tiers 4 to 6 too")
	assert_true(_has(Lx.problems_with("woodpecker_post", 0, {"sting": 2, "sting_ms": 3000}), "at most one of lure_ms, peck and sting"))
	assert_true(_has(Lx.problems_with("woodpecker_post", 0, {"lure_ms": 1000, "hits": "air"}), "at most one of lure_ms, peck and sting"))
	for edge: Dictionary in [{"peck": 1}, {"peck": 1000}, {"splash": 100}, {"targets": 3}]:
		assert_true(Lx.problems_with("woodpecker_post", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# Only attack blocks peck or sting.
	assert_true(_has(Lx.problems_with("tinkers_shed", 0, {"peck": 1}), "unknown key peck"))
	assert_true(_has(Lx.problems_with("gingerbread_house", 0, {"sting": 2, "sting_ms": 3000}), "unknown key sting"))


func test_hostile_stings_are_refused() -> void:
	var cases: Array = [
		{"sting": 0}, {"sting": 100001}, {"sting": "2"}, {"sting": 2.5}, {"sting_ms": 0}, {"sting_ms": 499},
		{"sting_ms": 750}, {"sting_ms": 60500}, {"sting_ms": "3000"}, {"sting": null}, {"sting_ms": null},
		{"sting": null, "sting_ms": null},
	]
	for change: Dictionary in cases:
		assert_false(Lx.problems_with("nettle_hut", 0, change).is_empty(), "refused: %s" % str(change))
	assert_true(_has(Lx.problems_with("nettle_hut", 0, {"sting_ms": null}), "sting and sting_ms come together"))
	assert_true(_has(Lx.problems_with("nettle_hut", 0, {"sting": null}), "sting and sting_ms come together"))
	assert_true(_has(Lx.problems_with("nettle_hut", 3, {"sting": null, "sting_ms": null}), "sting is on every stat block or on none"))
	assert_true(_has(Lx.problems_with("nettle_hut", 9, {"sting": null, "sting_ms": null}), "sting is on every stat block or on none"))
	assert_true(_has(Lx.problems_with("nettle_hut", 0, {"peck": 1}), "at most one of lure_ms, peck and sting"))
	for edge: Dictionary in [{"sting": 1}, {"sting": 100000}, {"sting_ms": 500}, {"sting_ms": 60000}, {"targets": 2}]:
		assert_true(Lx.problems_with("nettle_hut", 0, edge).is_empty(), "allowed: %s" % str(edge))


func test_hostile_lends_and_caps_are_refused() -> void:
	var cases: Array = [
		{"lend": 3}, {"lend": []}, {"lend": {"armor": 3}}, {"lend": {"reach": 150}}, {"lend": {"armor": 0, "reach": 150}},
		{"lend": {"armor": 1001, "reach": 150}}, {"lend": {"armor": 3, "reach": 0}}, {"lend": {"armor": 3, "reach": 1001}},
		{"lend": {"armor": "3", "reach": 150}}, {"lend": {"armor": 3, "reach": 1.5}}, {"lend": {"armor": 3, "reach": 150, "pct": 1}},
		{"cap_pct": 0}, {"cap_pct": 101}, {"cap_pct": "5"}, {"cap_pct": 2.5}, {"cap_pct": -1},
	]
	for change: Dictionary in cases:
		assert_false(Lx.creature_problems_with("potlid", change).is_empty(), "refused: %s" % str(change))
	for edge: Dictionary in [{"lend": {"armor": 1, "reach": 1}}, {"lend": {"armor": 1000, "reach": 1000}}, {"cap_pct": 1},
			{"cap_pct": 100}, {"lend": null}]:
		assert_true(Lx.creature_problems_with("potlid", edge).is_empty(), "allowed: %s" % str(edge))
	# 15.21: a summoned creature never lends, so the save tallies bound every lender.
	var summon: Dictionary = {"summon": {"enemy": "test_lid", "count": 1, "every_ms": 5000, "gap_ms": 300}}
	assert_true(_has(Lx.creature_problems_with("kettlehump", summon), "a summoned creature cannot lend armor"))
	summon["summon"]["enemy"] = "test_jelly"
	assert_true(Lx.creature_problems_with("kettlehump", summon).is_empty(), "a capped one may be summoned")
	var split: Dictionary = {"split_into": "test_lid", "split_count": 2, "split_gap_ms": 300}
	assert_true(Lx.creature_problems_with("wobbler", split).is_empty(), "a split may lend: the tallies count splits")


# Pecks (15.22, EXPANSION2 6.5).

func test_each_peck_takes_armor_away_for_good_after_its_damage() -> void:
	var b: Battle = _crowd(["test_shell"])
	if b == null:
		return
	var shell: EnemyState = b.enemies[0]
	Rx.put(b, shell, Vector2i(4, 2))
	var beak: TowerState = _place(b, POST_CELL, BEAK)
	var lost: Array = []
	var armor: Array = []
	for i: int in 6:
		lost.append(_hit_for(b, beak, shell))
		armor.append(shell.armor)
	assert_eq(lost, [1, 1, 2, 3, 4, 4], "4 damage against armor 4, 3, 2, 1, 0, 0")
	assert_eq(armor, [3, 2, 1, 0, 0, 0])
	assert_eq(shell.pecks, 6, "pecks go on adding up at armor 0")
	var numbers: Dictionary = b.enemy_numbers(shell.id)
	assert_eq([numbers["armor"], numbers["pecks"]], [0, 6], "the panel's armor is the armor now")


func test_ironbeak_takes_two_and_pecks_stop_at_max_pecks() -> void:
	var b: Battle = _crowd(["test_shell"])
	if b == null:
		return
	var shell: EnemyState = b.enemies[0]
	Rx.put(b, shell, Vector2i(4, 2))
	var beak: TowerState = _place(b, POST_CELL, BEAK, 3, 0)
	assert_eq(_hit_for(b, beak, shell), 4, "8 less armor 4")
	assert_eq([shell.pecks, shell.armor], [2, 2])
	assert_eq(Battle.MAX_PECKS, 3000)
	shell.pecks = Battle.MAX_PECKS - 1
	_fire(b, beak)
	assert_eq(shell.pecks, Battle.MAX_PECKS, "never past MAX_PECKS")
	_fire(b, beak)
	assert_eq(shell.pecks, Battle.MAX_PECKS)


func test_a_bubble_blocked_hit_neither_pecks_nor_stings() -> void:
	var b: Battle = _crowd(["test_soap", "test_soap"])
	if b == null:
		return
	var first: EnemyState = b.enemies[0]
	var second: EnemyState = b.enemies[1]
	Rx.put(b, first, Vector2i(4, 2))
	Rx.put(b, second, Vector2i(4, 2))
	var beak: TowerState = _place(b, POST_CELL, BEAK)
	var events: Array[Dictionary] = _fire(b, beak)
	assert_eq(Fx.events_of(events, &"popped").size(), 1)
	assert_eq([first.pecks, first.health], [0, 100000], "no peck through a bubble")
	_fire(b, beak)
	assert_eq(first.pecks, 1, "the next hit pecks")
	b.sell_tower(POST_CELL)
	var nettle: TowerState = _place(b, POST_CELL, NETTLE)
	b._bucket(true)
	assert_eq(b._pick_targets(nettle, nettle.stats), [0] as Array[int])
	first.bubble = true
	_fire(b, nettle)
	assert_eq([first.sting, first.sting_ticks], [0, 0], "no sting through a bubble")


func test_a_woodpecker_aims_at_armor_first() -> void:
	var b: Battle = _crowd(["test_post", "test_shell", "test_shell"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	var near: EnemyState = b.enemies[1]
	var far: EnemyState = b.enemies[2]
	Rx.put(b, post, Vector2i(5, 2))                    # ahead on the road
	Rx.put(b, near, Vector2i(3, 2))
	Rx.put(b, far, Vector2i(2, 2))
	var beak: TowerState = _place(b, POST_CELL, BEAK)
	var sling: TowerState = _place(b, Vector2i(3, 3), &"sling_post")
	b._bucket(true)
	assert_eq(b._pick_targets(sling, sling.stats), [0] as Array[int], "a Sling Post aims First")
	assert_eq(b._pick_targets(beak, beak.stats), [1] as Array[int], "the Woodpecker takes the armored one ahead")
	assert_eq(b.set_aim(POST_CELL, TowerState.Aim.LAST), Battle.DONE)
	assert_eq(b._pick_targets(beak, beak.stats), [2] as Array[int], "then the mode's order among them")
	near.pecks = 4
	far.pecks = 4
	Battle._set_armor(near)
	Battle._set_armor(far)
	assert_eq(b._pick_targets(beak, beak.stats), [2] as Array[int], "with no armor left, by its mode alone")
	assert_eq(b.set_aim(POST_CELL, TowerState.Aim.FIRST), Battle.DONE)
	assert_eq(b._pick_targets(beak, beak.stats), [0] as Array[int])
	far.pecks = 0
	Battle._set_armor(far)
	assert_eq(b.sell_tower(POST_CELL), Battle.DONE)
	var twin: TowerState = _place(b, POST_CELL, BEAK, 3, 1)
	b._bucket(true)
	assert_eq(b._pick_targets(twin, twin.stats), [2, 0] as Array[int], "Twin Beaks: the armored one, then First")
	var fired: Array[Dictionary] = Fx.events_of(_fire(b, twin), &"fired")
	assert_eq(fired[0]["targets"], [far.id, post.id])
	assert_eq([far.pecks, post.pecks], [1, 1], "both pecked")


# Stings (15.22, EXPANSION2 6.6).

func test_a_sting_ticks_six_times_every_half_second() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(4, 2))
	var nettle: TowerState = _place(b, POST_CELL, NETTLE)
	assert_eq(_hit_for(b, nettle, post), 2, "the hit")
	assert_eq([post.sting, post.sting_ticks], [2, 60], "a 3.0 s sting of 2")
	var drops: Array = []
	for t: int in range(1, 61):
		var before: int = post.health
		b._sting_ticks()
		if post.health != before:
			drops.append([t, before - post.health])
	assert_eq(drops, [[10, 2], [20, 2], [30, 2], [40, 2], [50, 2], [60, 2]], "6 ticks, the first 0.5 s after the hit")
	assert_eq([post.sting, post.sting_ticks, b._stings_on], [0, 0, false], "then it ends")
	var numbers: Dictionary = b.enemy_numbers(post.id)
	assert_eq([numbers["sting"], numbers["sting_ms"]], [0, 0])


func test_sting_ticks_come_first_in_the_towers_step() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(4, 2))
	_place(b, POST_CELL, NETTLE)
	var nettle: TowerState = b.tower_at(POST_CELL)
	var drops: Array = []
	for t: int in 21:
		var before: int = post.health
		b.step()
		if post.health != before:
			drops.append([t, before - post.health])
	assert_eq(drops, [[0, 2], [10, 2], [19, 2]], "the hit, a tick 0.5 s later, then the next hit")
	assert_eq([post.sting, post.sting_ticks], [2, 59], "an equal sting kept the longer time, 60 ticks, and one ran")
	assert_eq(b.enemy_numbers(post.id)["sting_ms"], 2950)
	# A tick that is due lands before the hut's next hit sets the sting again.
	post.sting_ticks = 1
	var before: int = post.health
	_fire(b, nettle)
	assert_eq([before - post.health, post.sting, post.sting_ticks], [4, 2, 60], "the last tick of 2, then the hit of 2")


func test_a_sting_tick_meets_armor_fright_and_cap_but_no_bubble() -> void:
	var b: Battle = _crowd(["test_shell", "test_soap", "test_jelly"])
	if b == null:
		return
	var shell: EnemyState = b.enemies[0]
	var soap: EnemyState = b.enemies[1]
	var jelly: EnemyState = b.enemies[2]
	for e: EnemyState in b.enemies:
		e.sting = 7
		e.sting_ticks = 1
	b._stings_on = true
	b._sting_ticks()
	assert_eq(shell.health, 100000 - 3, "7 less armor 4")
	assert_eq([soap.health, soap.bubble], [100000 - 7, true], "no bubble blocks it, and it pops none")
	assert_eq(Fx.events_of(b.take_events(), &"popped").size(), 0)
	shell.sting = 7
	shell.sting_ticks = 1
	shell.fright_pct = 50
	shell.fright_ticks = 100
	b._stings_on = true
	b._sting_ticks()
	assert_eq(shell.health, 100000 - 3 - 5, "3, half again for the fright, rounded half up")
	shell.sting = 2
	shell.sting_ticks = 1
	shell.fright_pct = 0
	shell.fright_ticks = 0
	b._stings_on = true
	b._sting_ticks()
	assert_eq(shell.health, 100000 - 9, "at least 1")
	jelly.sting = 200
	jelly.sting_ticks = 1
	b._stings_on = true
	b._sting_ticks()
	assert_eq(jelly.health, 1010 - 7 - 51, "the cap: 5% of 1010, rounded half up")


func test_one_sting_per_creature() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	b._sting(post, 3, 60)
	assert_eq([post.sting, post.sting_ticks], [3, 60])
	b._sting(post, 2, 100)
	assert_eq([post.sting, post.sting_ticks], [3, 60], "a weaker one changes nothing")
	post.sting_ticks = 50
	b._sting(post, 3, 40)
	assert_eq([post.sting, post.sting_ticks], [3, 50], "an equal one keeps the longer time")
	b._sting(post, 3, 60)
	assert_eq([post.sting, post.sting_ticks], [3, 60])
	b._sting(post, 7, 20)
	assert_eq([post.sting, post.sting_ticks], [7, 20], "a stronger one replaces it")


func test_no_sting_tick_lands_while_it_cannot_be_hit() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	post.sting = 5
	post.sting_ticks = 11
	post.nap_ticks = 20
	b._stings_on = true
	b._sting_ticks()
	assert_eq([post.health, post.sting_ticks], [100000, 10], "napping: it runs down with nothing landing")
	post.nap_ticks = 0
	for i: int in 10:
		b._sting_ticks()
	assert_eq([post.health, post.sting, post.sting_ticks], [100000 - 5, 0, 0])
	var tunnel: Battle = Lx.battle(Dx.TUNNEL_GRID, Dx.wave_of("test_post"), false, {}, cat)
	if tunnel == null:
		return
	tunnel.start_next_wave()
	tunnel.step()
	var walker: EnemyState = tunnel.enemies[0]
	Rx.put(tunnel, walker, Vector2i(3, 2))
	walker.sting = 5
	walker.sting_ticks = 1
	tunnel._stings_on = true
	tunnel._sting_ticks()
	assert_eq([walker.health, walker.sting_ticks], [100000, 0], "in a tunnel: out of reach")


func test_the_bakery_bonus_adds_to_the_hit_not_the_ticks() -> void:
	var b: Battle = _crowd(["test_post"])
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	Rx.put(b, post, Vector2i(4, 2))
	var nettle: TowerState = _place(b, POST_CELL, NETTLE)
	var spec: int = 0 if Fx.stats(cat, &"bakery", 3, 0).boost_damage > 0 else 1
	_place(b, Vector2i(2, 1), &"bakery", 3, spec)
	assert_true(nettle.got_damage > 0, "the Bakery boosts the hut's damage")
	assert_eq(_hit_for(b, nettle, post), 2 + nettle.got_damage)
	assert_eq(post.sting, 2, "the sting does not take the bonus")


func test_a_nettle_hut_aims_at_creatures_with_no_sting_first() -> void:
	var b: Battle = _crowd(["test_post", "test_post"])
	if b == null:
		return
	var ahead: EnemyState = b.enemies[0]
	var behind: EnemyState = b.enemies[1]
	Rx.put(b, ahead, Vector2i(4, 2))
	Rx.put(b, behind, Vector2i(2, 2))
	var nettle: TowerState = _place(b, POST_CELL, NETTLE)
	var order: Array = []
	for i: int in 3:
		order.append((Fx.events_of(_fire(b, nettle), &"fired")[0]["targets"] as Array)[0])
	assert_eq(order, [ahead.id, behind.id, ahead.id], "First, then the one with no sting, then First again")


func test_a_nettle_patch_stings_every_walker_in_its_splash() -> void:
	var b: Battle = _crowd(["test_post", "test_post", "test_post"])
	if b == null:
		return
	Rx.put(b, b.enemies[0], Vector2i(5, 2))
	Rx.put(b, b.enemies[1], Vector2i(4, 2))           # 1.0 tile from the target
	Rx.put(b, b.enemies[2], Vector2i(2, 2))
	var patch: TowerState = _place(b, POST_CELL, NETTLE, 3, 1)
	_fire(b, patch)
	var stings: Array = []
	for e: EnemyState in b.enemies:
		stings.append(e.sting)
	assert_eq(stings, [3, 3, 0])


# Lends (15.22, EXPANSION2 7.2).

func test_a_lender_lends_to_others_within_its_reach_but_not_itself() -> void:
	var b: Battle = _crowd(["test_lid", "test_post"])
	if b == null:
		return
	var lid: EnemyState = b.enemies[0]
	var post: EnemyState = b.enemies[1]
	Rx.put(b, lid, Vector2i(3, 2))
	Rx.put(b, post, Vector2i(4, 2))
	b._work_out_auras()
	assert_eq([post.lent, post.armor, lid.lent, lid.armor], [3, 3, 0, 0], "a lender never lends to itself")
	var numbers: Dictionary = b.enemy_numbers(post.id)
	assert_eq([numbers["lent"], numbers["armor"]], [3, 3])
	Rx.put(b, post, Vector2i(3, 2), Vector2i(TILE * 3 / 2, 0))
	b._work_out_auras()
	assert_eq(post.lent, 3, "exactly 1.5 tiles counts")
	Rx.put(b, post, Vector2i(3, 2), Vector2i(TILE * 3 / 2 + 1, 0))
	b._work_out_auras()
	assert_eq([post.lent, post.armor], [0, 0], "one sub-unit further does not, and the old lend is cleared")
	lid.nap_ticks = 5
	Rx.put(b, post, Vector2i(4, 2))
	b._work_out_auras()
	assert_eq(post.lent, 0, "a napping lender lends nothing")


func test_two_lenders_lend_to_each_other_and_the_best_lend_counts() -> void:
	var b: Battle = _crowd(["test_lid", "test_lid", "kettlehump", "test_post"])
	if b == null:
		return
	var first: EnemyState = b.enemies[0]
	var second: EnemyState = b.enemies[1]
	var kettle: EnemyState = b.enemies[2]
	var post: EnemyState = b.enemies[3]
	Rx.put(b, first, Vector2i(1, 2))
	Rx.put(b, second, Vector2i(2, 2))
	Rx.put(b, kettle, Vector2i(5, 2))
	Rx.put(b, post, Vector2i(6, 2))
	b._work_out_auras()
	assert_eq([first.lent, second.lent, first.armor], [3, 3, 3], "two lids lend to each other")
	assert_eq([kettle.lent, kettle.armor, post.lent, post.armor], [0, 6, 4, 4])
	Rx.put(b, post, Vector2i(3, 2), Vector2i(TILE / 2, 0))   # 1.5 from the second lid, 1.5 from Kettlehump
	b._work_out_auras()
	assert_eq([post.lent, post.armor], [4, 4], "the best lend counts, never the sum")
	Rx.put(b, kettle, Vector2i(3, 2))                  # within 2.0 of both lids
	b._work_out_auras()
	assert_eq([first.lent, second.lent, kettle.lent, kettle.armor], [4, 4, 3, 9], "Kettlehump lends 4 within 2.0")


func test_a_lender_out_of_reach_still_lends_and_flyers_take_lends() -> void:
	var b: Battle = Lx.battle(Dx.TUNNEL_GRID, [{"groups": [Fx.group("test_lid", 1), Fx.group("test_post", 1, 50),
		Fx.group("test_flier", 1, 100)]}], false, {}, cat)
	if b == null:
		return
	b.start_next_wave()
	Fx.steps(b, 3)
	var lid: EnemyState = b.enemies[0]
	var post: EnemyState = b.enemies[1]
	var flier: EnemyState = b.enemies[2]
	Rx.put(b, lid, Vector2i(3, 2))                     # in the tunnel
	Rx.put(b, post, Vector2i(3, 3))
	flier.pos = Sim.center(Vector2i(4, 2))
	b._work_out_auras()
	assert_eq([post.lent, flier.lent, flier.armor], [3, 3, 3])


func test_lends_follow_the_lender_tick_by_tick() -> void:
	var b: Battle = _crowd(["test_lid", "test_post"])
	if b == null:
		return
	var lid: EnemyState = b.enemies[0]
	var post: EnemyState = b.enemies[1]
	Rx.put(b, lid, Vector2i(2, 2))
	Rx.put(b, post, Vector2i(3, 2))
	b.step()
	assert_eq(post.lent, 3, "step 2(f) works it out")
	lid.health = 0
	b._removed = true
	b._compact()
	assert_true(b._lenders.is_empty())
	b.step()
	assert_eq([post.lent, post.armor], [0, 0], "with no lender left, the lend is cleared once")
	assert_false(b._lent_on)


func test_pecks_cancel_lent_armor_and_a_twist_adds_to_its_own() -> void:
	var b: Battle = _crowd(["test_lid", "test_post"])
	if b == null:
		return
	var lid: EnemyState = b.enemies[0]
	var post: EnemyState = b.enemies[1]
	Rx.put(b, lid, Vector2i(3, 2))
	Rx.put(b, post, Vector2i(4, 2))
	var beak: TowerState = _place(b, POST_CELL, BEAK)
	b._work_out_auras()
	b._bucket(true)
	assert_eq(b._pick_targets(beak, beak.stats), [1] as Array[int], "a lend is armor to aim at")
	assert_eq(_hit_for(b, beak, post), 1, "4 less the lent 3")
	assert_eq([post.pecks, post.armor], [1, 2])
	b._work_out_auras()
	assert_eq([post.lent, post.armor], [3, 2], "the lend comes again, the pecks stay")
	for amount: int in [2, -2]:
		var twist: Array[Dictionary] = [{"type": "armor_add", "amount": amount}]
		var tb: Battle = Dx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_lid", 1), Fx.group("test_post", 1, 50)]}], {}, cat,
			false, twist)
		assert_not_null(tb)
		if tb == null:
			return
		tb.start_next_wave()
		Fx.steps(tb, 2)
		Rx.put(tb, tb.enemies[0], Vector2i(3, 2))
		Rx.put(tb, tb.enemies[1], Vector2i(4, 2))
		tb._work_out_auras()
		tb.enemies[1].pecks = 1
		Battle._set_armor(tb.enemies[1])
		assert_eq(tb.enemies[1].armor, maxi(0, amount + 3 - 1), "own %d, lent 3, a peck" % amount)
		assert_eq(tb.enemies[0].armor, maxi(0, amount), "the lender itself")


# The cap (15.22, EXPANSION2 7.2).

func test_a_cap_holds_each_hit_to_a_share_of_max_health() -> void:
	var b: Battle = _crowd(["test_jelly"])
	if b == null:
		return
	var jelly: EnemyState = b.enemies[0]
	assert_eq(Battle._cap_of(jelly), 51, "5% of 1010 is 50.5, rounded half up")
	b._hit(0, _shot(500), 0)
	assert_eq(jelly.health, 1010 - 51)
	b._hit(0, _shot(40), 0)
	assert_eq(jelly.health, 1010 - 51 - 40, "below the cap a hit lands whole")
	b._hit(0, _shot(30), 30)
	assert_eq(jelly.health, 1010 - 51 - 40 - 51, "the Bakery bonus counts before the cap")
	jelly.health = 1000
	jelly.fright_pct = 50
	b._hit(0, _shot(40), 0)
	assert_eq(jelly.health, 1000 - 51, "the cap comes after the fright: 60 becomes 51")
	jelly.fright_pct = 0
	b._hit(0, _shot(500, true), 0)
	assert_eq(jelly.health, 1000 - 102, "and after pierce")
	b._strike(jelly, 500)
	assert_eq(jelly.health, 1000 - 153, "thorns too")
	for pair: Array in [[10, 1], [29, 1], [30, 2], [1, 1]]:
		jelly.max_health = pair[0]
		assert_eq(Battle._cap_of(jelly), pair[1], "max health %d" % pair[0])


func test_the_wobbler_at_strength_380_and_kettlehump() -> void:
	var b: Battle = _crowd(["wobbler"], false, Rx.ROW_GRID, 380)
	if b == null:
		return
	var wobbler: EnemyState = b.enemies[0]
	assert_eq([wobbler.max_health, Battle._cap_of(wobbler)], [760, 38], "EXPANSION2 7.2's example")
	b._hit(0, _shot(180), 0)
	assert_eq(wobbler.health, 760 - 38, "a Giant Bow's 180 does 38")
	b._hit(0, _shot(8), 0)
	assert_eq(wobbler.health, 760 - 46, "a Quickshot's 8 does 8")
	var kb: Battle = _crowd(["kettlehump"])
	if kb == null:
		return
	var kettle: EnemyState = kb.enemies[0]
	assert_eq([kettle.max_health, kettle.armor, Battle._cap_of(kettle), kettle.lives], [4000, 6, 80, 20])
	kb._hit(0, _shot(1000), 0)
	assert_eq(kettle.health, 4000 - 80, "2% a hit")
	var numbers: Dictionary = kb.enemy_numbers(kettle.id)
	assert_eq([numbers["armor"], numbers["lent"], numbers["pecks"]], [6, 0, 0])


# At once (15.23).

func test_lenders_at_once_up_to_the_ceiling() -> void:
	assert_eq(Battle.MAX_AURAS, 40)
	var two: Callable = func(first: int, second: int) -> Array:
		return [{"groups": [Fx.group("test_lid", first)]}, {"groups": [Fx.group("test_lid", second)]}]
	assert_not_null(Fx.battle(Fx.LINE_GRID, two.call(20, 20), {}, cat), "40 that lend")
	assert_null(Fx.battle(Fx.LINE_GRID, two.call(20, 21), {}, cat), "41 that lend")
	var mixed: Array = [{"groups": [Fx.group("potlid", 19), Fx.group("kettlehump", 1)]},
		{"groups": [Fx.group("potlid", 19), Fx.group("kettlehump", 1)]}]
	assert_not_null(Fx.battle(Fx.LINE_GRID, mixed, {}, cat), "bosses that lend count too: 40")
	mixed[1]["groups"][0]["count"] = 20
	assert_null(Fx.battle(Fx.LINE_GRID, mixed, {}, cat), "41")
	var files: Array = _split_files()
	var split: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_not_null(split)
	if split == null:
		return
	assert_not_null(Fx.battle(Fx.LINE_GRID, [{"groups": [Fx.group("wobbler", 10)]}, {"groups": [Fx.group("wobbler", 10)]}], {}, split),
		"10 Wobblers that split into 2 lenders: 20 a wave")
	assert_null(Fx.battle(Fx.LINE_GRID, [{"groups": [Fx.group("wobbler", 10)]}, {"groups": [Fx.group("wobbler", 11)]}], {}, split),
		"42: splits count")


## The fixture's files with Wobblers that split into 2 test lids.
func _split_files() -> Array:
	var files: Array = Lx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "wobbler":
			item.merge({"split_into": "test_lid", "split_count": 2, "split_gap_ms": 300})
	return files


func test_a_save_past_the_lender_ceiling_is_refused() -> void:
	var b: Battle = Fx.battle(Fx.LINE_GRID, [{"groups": [Fx.group("test_lid", 20, 0, 50)]}, {"groups": [Fx.group("test_lid", 20)]}],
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


# Saves (15.23).

func _marked_battle() -> Battle:
	var b: Battle = _crowd(["test_lid", "test_post", "test_shell"], true)
	if b == null:
		return null
	Rx.put(b, b.enemies[0], Vector2i(1, 2))
	Rx.put(b, b.enemies[1], Vector2i(2, 2))
	Rx.put(b, b.enemies[2], Vector2i(5, 2))
	var beak: TowerState = _place(b, Vector2i(1, 1), BEAK)
	var nettle: TowerState = _place(b, Vector2i(2, 1), NETTLE)
	assert_eq([beak.reload, nettle.reload], [0, 0])
	b._work_out_auras()
	b._tower_step()                                    # both fire, in spot order
	b.take_events()
	return b


func test_pecks_and_stings_save_only_when_set() -> void:
	var b: Battle = _marked_battle()
	if b == null:
		return
	var post: EnemyState = b.enemies[1]
	assert_eq([post.lent, post.pecks, post.sting], [3, 1, 2], "pecked, stung and lent")
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var items: Array = data["enemies"]
	var plain: Array = (items[2] as Dictionary).keys()
	for key: String in Battle.ENEMY_IF_SET:
		assert_false(plain.has(key), "%s is not written when 0" % key)
	assert_false(plain.has("lent"), "the lend is never saved")
	assert_eq([int(items[1]["pecks"]), int(items[1]["sting"]), int(items[1]["sting_ticks"])], [1, 2, 60])
	assert_false((items[1] as Dictionary).has("lent"))
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	var again: EnemyState = copy.enemies[1]
	assert_eq([again.pecks, again.sting, again.sting_ticks, again.lent, again.armor], [1, 2, 60, 3, 2],
		"load works the lend out, and the armor with it")
	assert_true(copy._stings_on)
	assert_eq(copy.enemy_numbers(again.id), b.enemy_numbers(post.id), "the panels read the same")


func test_hostile_peck_and_sting_saves_are_refused() -> void:
	var b: Battle = _marked_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(data, cat), "the save itself loads")
	var bad: Array = [
		{"pecks": -1}, {"pecks": 3001}, {"pecks": "1"}, {"pecks": 1.5}, {"pecks": null}, {"pecks": true},
		{"sting": -1}, {"sting": 100001}, {"sting": "2"}, {"sting": 2.5}, {"sting": "DROP"}, {"sting": 0},
		{"sting_ticks": -1}, {"sting_ticks": 1201}, {"sting_ticks": "DROP"}, {"sting_ticks": 0}, {"sting_ticks": 3.5},
		{"lent": 3}, {"own_armor": 0}, {"cap_pct": 5},
	]
	for change: Dictionary in bad:
		var item: Dictionary = data.duplicate(true)
		var post: Dictionary = item["enemies"][1]
		for key: String in change.keys():
			if change[key] is String and change[key] == "DROP":
				post.erase(key)
			else:
				post[key] = change[key]
		assert_null(Battle.from_data(item, cat), "refused: %s" % str(change))
	var good: Array = [
		{"pecks": 3000}, {"pecks": 0}, {"sting": 100000, "sting_ticks": 1200}, {"sting": 0, "sting_ticks": 0},
		{"sting": 1, "sting_ticks": 1},
	]
	for change: Dictionary in good:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][1] as Dictionary).merge(change, true)
		assert_not_null(Battle.from_data(item, cat), "allowed: %s" % str(change))
	var shell: Dictionary = data.duplicate(true)
	(shell["enemies"][2] as Dictionary).merge({"pecks": 2, "sting": 3, "sting_ticks": 4}, true)
	var loaded: Battle = Battle.from_data(shell, cat)
	assert_not_null(loaded, "any creature may hold them")
	if loaded != null:
		assert_eq(loaded.enemies[2].armor, 2, "4 less 2 pecks")


## Region 11's towers and creatures on the row map: Woodpecker Posts of both paths, Nettle
## Huts of both paths, a Sling Post, a Bakery and a catapult; Potlids, Wobblers and
## Kettlehump.
func _region11_battle() -> Battle:
	# Kettlehump at a tenth of its health, so the towers pop it: 200 at strength 50. Its cap
	# still means at least 50 hits.
	var files: Array = Lx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "kettlehump":
			item["health"] = 400
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 50, "groups": [Fx.group("kettlehump", 1), Fx.group("potlid", 6, 300, 500), Fx.group("wobbler", 6, 500, 700)]},
		{"strength": 60, "groups": [Fx.group("potlid", 6, 0, 400), Fx.group("wobbler", 6, 200, 500)]},
	]
	var b: Battle = Lx.battle(Rx.ROW_GRID, waves, false, {}, stats)
	assert_not_null(b)
	if b == null:
		return null
	_place(b, Vector2i(3, 1), BEAK, 3, 0)
	_place(b, Vector2i(3, 3), BEAK, 4, 1)
	_place(b, Vector2i(1, 1), NETTLE, 3, 0)
	_place(b, Vector2i(1, 3), NETTLE, 3, 1)
	_place(b, Vector2i(2, 1), &"sling_post", 3, 0)
	_place(b, Vector2i(4, 1), &"bakery")
	_place(b, Vector2i(5, 1), NETTLE, 2)
	_place(b, Vector2i(5, 3), &"sling_post", 2)
	_place(b, Vector2i(2, 3), &"pumpkin_catapult", 2)
	_place(b, Vector2i(4, 3), BEAK)
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region11_battle()
	if b == null:
		return
	b.start_next_wave()
	var marked: bool = false
	for i: int in 600:
		b.step()
		b.take_events()
		var lent: bool = false
		var stung: bool = false
		var pecked: bool = false
		for e: EnemyState in b.enemies:
			lent = lent or e.lent > 0
			stung = stung or e.sting_ticks > 0
			pecked = pecked or e.pecks > 0
		if lent and stung and pecked:
			marked = true
			break
	assert_true(marked, "saved with creatures lent, stung and pecked")
	var copy: Battle = Fx.restored(b)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b), "the copy is the same game")
	var plain: Array = []
	var resumed: Array = []
	var kinds: Dictionary = {}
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
	for kind: StringName in [&"fired", &"defeated", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])
	var kettle_down: bool = false
	for event: Dictionary in plain:
		kettle_down = kettle_down or (event["kind"] == &"defeated" and event["enemy"] == &"kettlehump")
	assert_true(kettle_down, "Kettlehump was popped")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region11_battle()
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
	_place(b, POST_CELL, &"sling_post")
	Fx.steps(b, 30)
	for item: Dictionary in (b.to_data()["enemies"] as Array):
		for key: String in ["pecks", "sting", "sting_ticks", "lent"]:
			assert_false(item.has(key), "no %s" % key)
