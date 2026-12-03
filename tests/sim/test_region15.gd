# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 15, Blossomvale (docs/ARCHITECTURE.md 15.18 S22, 15.21 to 15.23; RULES 5.17, 6.7,
## 8.1, 8.3; EXPANSION2 5.2, 6.13, 6.14, 7.1 to 7.3): the Library (kind hush) with hushes that
## stop tower attacks and bursts, the Fox Den's pounce, and slippery creatures; the Goldnose,
## the Slippet and Grabblepaws. Their data checks, queries, events and saves. Proven on
## fixtures (region15_fixtures.gd): the real data lands with E15.1.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Bx: GDScript = preload("res://tests/sim/fixtures/region15_fixtures.gd")

const LIB: StringName = &"library"
const FOX: StringName = &"fox_den"
const LIB_CELL: Vector2i = Vector2i(3, 1)              # on Rx.ROW_GRID, beside the road in row 2
const IN_RING: Vector2i = Vector2i(3, 2)               # 1 tile from LIB_CELL
const OUT_OF_RING: Vector2i = Vector2i(0, 2)           # 3.16 tiles from LIB_CELL

var cat: Catalog = null


func before_each() -> void:
	cat = Bx.catalog()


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
	var b: Battle = Bx.battle(Rx.ROW_GRID, [{"groups": groups}], damage, {}, stats if stats != null else cat)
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


func _of_kind(events: Array[Dictionary], kind: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for event: Dictionary in events:
		if event["kind"] == kind:
			out.append(event)
	return out


## The `fired` events of the tower on `cell`.
func _fired_by(events: Array[Dictionary], cell: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for event: Dictionary in _of_kind(events, &"fired"):
		if event["cell"] == cell:
			out.append(event)
	return out


# Data (15.21).

func test_the_fixture_reads_libraries_fox_dens_and_the_new_creatures() -> void:
	assert_not_null(cat, "the region 15 fixture loads")
	if cat == null:
		return
	assert_true(Catalog.TOWER_KINDS.has("hush"))
	var lib: TowerStats = cat.tower(LIB).stats(1, -1)
	assert_eq([cat.tower(LIB).kind, lib.reach, lib.hush_ms, lib.hits_ground, lib.hits_air, lib.damage, lib.health],
		[&"hush", 200, 1000, true, false, 0, 100])
	assert_eq([cat.tower(LIB).stats(3, 1).hits_air, cat.tower(LIB).stats(6, 0).hush_ms, cat.tower(LIB).stats(5, 0).reach],
		[true, 1750, 400])
	assert_eq(lib.numbers()["hush_ms"], 1000)
	assert_eq(lib.copy().hush_ms, 1000, "copy() keeps it")
	var fox: TowerStats = cat.tower(FOX).stats(1, -1)
	assert_eq([cat.tower(FOX).kind, fox.damage, fox.reach, fox.pounce_pct, fox.hits_air], [&"attack", 8, 250, 300, false])
	assert_eq([cat.tower(FOX).stats(3, 1).hits_air, cat.tower(FOX).stats(6, 0).damage, cat.tower(FOX).stats(6, 1).pounce_pct],
		[true, 50, 300])
	assert_eq([fox.numbers()["pounce_pct"], fox.copy().pounce_pct], [300, 300])
	var sling: Dictionary = cat.tower(&"sling_post").stats(1, -1).numbers()
	assert_eq([sling["hush_ms"], sling["pounce_pct"]], [0, 0], "absent is 0")
	var nose: EnemyType = cat.enemy(&"goldnose")
	assert_eq([nose.tower_attack["pick"], nose.tower_attack["reach"], nose.tower_attack["damage"], nose.slippery],
		[&"costly", 200, 10, false])
	assert_eq([cat.enemy(&"slippet").slippery, cat.enemy(&"grabblepaws").slippery, cat.enemy(&"grabblepaws").boss,
		cat.enemy(&"scamp").slippery], [true, true, true, false])
	assert_eq([cat.hurts_towers(&"goldnose"), cat.hurts_towers(&"grabblepaws"), cat.hurts_towers(&"slippet")], [true, true, false])


func test_hostile_libraries_are_refused() -> void:
	for change: Dictionary in [{"hush_ms": 0}, {"hush_ms": 49}, {"hush_ms": 60050}, {"hush_ms": 75}, {"hush_ms": "1000"},
			{"hush_ms": 1000.5}, {"hush_ms": true}, {"hush_ms": null}, {"hits": null}, {"hits": "water"}, {"reach": null},
			{"reach": 0}, {"damage": 5}, {"reload_ms": 1000}, {"pounce_pct": 300}, {"health": null}]:
		assert_false(Bx.problems_with("library", 0, change).is_empty(), "a Library refuses %s" % str(change))
	assert_true(_has(Bx.problems_with("library", 0, {"hush_ms": 75}), "must be a multiple of 50"))
	assert_true(_has(Bx.problems_with("library", 0, {"pounce_pct": 300}), "unknown key pounce_pct"))
	for edge: Dictionary in [{"hush_ms": 50}, {"hush_ms": 60000}, {"reach": 1}, {"reach": 1000}, {"hits": "both"},
			{"hits": "air"}]:
		assert_true(Bx.problems_with("library", 0, edge).is_empty(), "allowed: %s" % str(edge))
	for id: String in ["fox_den", "cuckoo_clock", "weather_vane", "lullaby_bell"]:
		assert_true(_has(Bx.problems_with(id, 0, {"hush_ms": 1000}), "unknown key hush_ms"), "%s holds no hush_ms" % id)
	var files: Array = Bx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == "library":
			tower["kind"] = "quiet"
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "must be attack, slow, boost, fright, mend, decoy, well, hold, guard, vane, hush or crow"))


func test_hostile_fox_dens_are_refused() -> void:
	for change: Dictionary in [{"pounce_pct": 100}, {"pounce_pct": 1001}, {"pounce_pct": 0}, {"pounce_pct": "300"},
			{"pounce_pct": 300.5}, {"pounce_pct": true}]:
		assert_false(Bx.problems_with("fox_den", 0, change).is_empty(), "a Fox Den refuses %s" % str(change))
	for edge: Dictionary in [{"pounce_pct": 101}, {"pounce_pct": 1000}]:
		assert_true(Bx.problems_with("fox_den", 0, edge).is_empty(), "allowed: %s" % str(edge))
	# On every block or on none, as peck and sting are.
	assert_true(_has(Bx.problems_with("fox_den", 1, {"pounce_pct": null}), "pounce_pct is on every stat block or on none"))
	assert_true(_has(Bx.problems_with("fox_den", 7, {"pounce_pct": null}), "pounce_pct is on every stat block or on none"))
	# At most one of the fields that say whom a tower aims at first.
	for other: Dictionary in [{"peck": 1}, {"sting": 2, "sting_ms": 3000}, {"lure_ms": 1000, "hits": "air"}]:
		assert_true(_has(Bx.problems_with("fox_den", 0, other), "pounce_pct comes without lure_ms, peck or sting"),
			"refused beside %s" % str(other))
	for id: String in ["lullaby_bell", "scarecrow", "library"]:
		assert_true(_has(Bx.problems_with(id, 0, {"pounce_pct": 300}), "unknown key pounce_pct"), "%s holds no pounce_pct" % id)


func test_hostile_slippery_creatures_are_refused() -> void:
	for change: Dictionary in [{"slippery": "yes"}, {"slippery": 1}, {"slippery": 0.0}]:
		assert_false(Bx.creature_problems_with("slippet", change).is_empty(), "refused: %s" % str(change))
	for edge: Dictionary in [{"slippery": false}, {"slippery": null}]:
		assert_true(Bx.creature_problems_with("slippet", edge).is_empty(), "allowed: %s" % str(edge))


# Hushes (15.22).

func test_a_library_hushes_walkers_in_its_ring_every_tick_and_the_hush_lingers() -> void:
	var b: Battle = _crowd(["test_post", "test_post"])
	if b == null:
		return
	var near: EnemyState = b.enemies[0]
	var far: EnemyState = b.enemies[1]
	_put(b, near, IN_RING)
	_put(b, far, OUT_OF_RING)
	_place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	assert_eq([near.hush_ticks, far.hush_ticks], [20, 0], "1.0 s, set in the rings step")
	assert_eq([b.enemy_numbers(near.id)["hushed_ms"], b.enemy_numbers(far.id)["hushed_ms"]], [1000, 0])
	assert_eq(_of_kind(b.take_events(), &"hushed").size(), 0, "a hush sends no event by itself")
	Fx.steps(b, 10)
	assert_eq(near.hush_ticks, 20, "set again every tick while in the ring")
	_put(b, near, OUT_OF_RING)
	Fx.steps(b, 1)
	assert_eq(near.hush_ticks, 19, "it runs down once out of the ring")
	Fx.steps(b, 18)
	assert_eq(near.hush_ticks, 1)
	assert_true(b._hushes_on)
	Fx.steps(b, 1)
	assert_eq(near.hush_ticks, 0, "it lingers 1.0 s")
	assert_false(b._hushes_on)


func test_ring_kinds_bosses_and_a_rooftop_library() -> void:
	var b: Battle = _crowd(["test_flier", "grabblepaws", "test_slip"])
	if b == null:
		return
	var flier: EnemyState = b.enemies[0]
	var boss: EnemyState = b.enemies[1]
	var slip: EnemyState = b.enemies[2]
	_put(b, flier, IN_RING)
	_put(b, boss, IN_RING)
	_put(b, slip, Vector2i(2, 2))
	slip.hold_ticks = 30                                 # held, and hushed all the same
	var lib: TowerState = _place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	assert_eq([flier.hush_ticks, boss.hush_ticks, slip.hush_ticks], [0, 20, 20],
		"walkers only; a boss for the whole time; slippery and held ones too")
	assert_eq(b.upgrade_tower(LIB_CELL), Battle.DONE)
	assert_eq(b.upgrade_tower(LIB_CELL, 1), Battle.DONE)
	assert_eq(lib.stats.hits_air, true, "the Rooftop Library")
	Fx.steps(b, 1)
	assert_eq(flier.hush_ticks, 20, "a Rooftop Library hushes flyers")
	assert_eq(boss.hush_ticks, 20)


func test_a_knocked_out_library_hushes_nothing() -> void:
	var b: Battle = _crowd(["test_post"], true)
	if b == null:
		return
	var post: EnemyState = b.enemies[0]
	_put(b, post, IN_RING)
	var lib: TowerState = _place(b, LIB_CELL, LIB)
	assert_true(b._has_hushes)
	b._hurt(lib, post, 1000)
	assert_true(lib.knocked_out)
	assert_false(b._has_hushes, "no working Library stands")
	Fx.steps(b, 3)
	assert_eq(post.hush_ticks, 0)


func test_a_hushed_creatures_attack_is_lost_and_hushed_is_sent() -> void:
	var b: Battle = _crowd(["test_nose"], true)
	if b == null:
		return
	var nose: EnemyState = b.enemies[0]
	_put(b, nose, IN_RING)
	var sling: TowerState = _place(b, Vector2i(2, 1), &"sling_post")
	var lib: TowerState = _place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	b.take_events()
	assert_eq(nose.hush_ticks, 20)
	nose.attack_left = 5000                              # due in the next tick
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	assert_eq(_of_kind(events, &"tower_hit").size(), 0, "no tower is hit")
	var hushed: Array[Dictionary] = _of_kind(events, &"hushed")
	assert_eq(hushed.size(), 1)
	if hushed.size() == 1:
		assert_eq([hushed[0]["id"], hushed[0]["enemy"], hushed[0]["pos"]], [nose.id, &"test_nose", nose.prev_pos],
			"where it stood when the attack came due, before it moved")
	assert_eq(nose.attack_left, 200000, "the timer runs on, and starts again")
	assert_eq([sling.health, lib.health], [100, 100])
	# The hush lingers: outside every ring, a creature still hushed loses its attack too.
	b._hurt(lib, nose, 1000)
	b.take_events()
	nose.hush_ticks = 3
	nose.attack_left = 5000
	Fx.steps(b, 1)
	events = b.take_events()
	assert_eq([_of_kind(events, &"hushed").size(), _of_kind(events, &"tower_hit").size()], [1, 0])
	nose.hush_ticks = 0
	nose.attack_left = 5000
	Fx.steps(b, 1)
	events = b.take_events()
	assert_eq([_of_kind(events, &"hushed").size(), _of_kind(events, &"tower_hit").size()], [0, 1], "unhushed, it bites")


func test_a_hush_lands_after_the_attacks_of_its_tick() -> void:
	# Step 2(i) comes before step 3: the tick a creature first meets the ring, a due attack lands.
	var b: Battle = _crowd(["test_nose"], true)
	if b == null:
		return
	var nose: EnemyState = b.enemies[0]
	_put(b, nose, IN_RING)
	_place(b, LIB_CELL, LIB)
	nose.attack_left = 5000
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	assert_eq([_of_kind(events, &"tower_hit").size(), _of_kind(events, &"hushed").size()], [1, 0])
	assert_eq(nose.hush_ticks, 20, "and then it is hushed")


func test_a_hushed_attack_with_no_tower_in_reach_sends_nothing() -> void:
	var b: Battle = _crowd(["test_nose"], true)
	if b == null:
		return
	var nose: EnemyState = b.enemies[0]
	_put(b, nose, OUT_OF_RING)
	_place(b, LIB_CELL, LIB)
	nose.hush_ticks = 5
	nose.attack_left = 5000
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	assert_eq([_of_kind(events, &"hushed").size(), _of_kind(events, &"tower_hit").size()], [0, 0])
	assert_eq(nose.attack_left, 200000)


func test_a_hushed_burster_does_not_burst() -> void:
	var b: Battle = _crowd(["test_pop", "test_pop"], true)
	if b == null:
		return
	var hushed_pop: EnemyState = b.enemies[0]
	var loud_pop: EnemyState = b.enemies[1]
	_put(b, hushed_pop, IN_RING)
	_put(b, loud_pop, Vector2i(1, 2))                   # out of the ring, 1.41 tiles from the house
	var house: TowerState = _place(b, Vector2i(2, 1), &"gingerbread_house")
	var lib: TowerState = _place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	assert_eq([hushed_pop.hush_ticks, loud_pop.hush_ticks], [20, 0])
	var house_health: int = house.health
	var events: Array[Dictionary] = _pop(b, hushed_pop)
	assert_eq(_kinds(events), [&"defeated", &"hushed"], "hushed takes the place of burst")
	assert_eq([events[1]["id"], events[1]["enemy"]], [hushed_pop.id, &"test_pop"])
	assert_eq([house.health, lib.health], [house_health, 100], "no tower is hurt")
	events = _pop(b, loud_pop)
	assert_eq(_kinds(events), [&"defeated", &"burst", &"tower_hit"], "an unhushed one bursts")
	assert_eq(house.health, house_health - 15)


func test_a_hush_changes_nothing_else() -> void:
	# A hushed walker moves as an unhushed one, and its attack timer runs.
	var positions: Array = []
	for library: bool in [false, true]:
		var b: Battle = Bx.battle(Rx.ROW_GRID, [{"groups": [Fx.group("test_wader", 1), Fx.group("test_nose", 1)]}], true, {}, cat)
		if b == null:
			return
		if library:
			_place(b, Vector2i(1, 1), LIB, 3, 0)
		b.start_next_wave()
		var hushed: bool = false
		for i: int in 40:
			b.step()
			hushed = hushed or b.enemies[0].hush_ticks > 0
		assert_eq(hushed, library)
		positions.append([b.enemies[0].pos, b.enemies[1].attack_left])
	assert_eq(positions[0], positions[1])


# Pounce (15.22).

func test_a_fox_den_hits_three_times_as_hard_on_slowed_held_hovering_or_frightened_creatures() -> void:
	var b: Battle = _crowd(["test_shell", "test_flier"])
	if b == null:
		return
	var shell: EnemyState = b.enemies[0]
	var flier: EnemyState = b.enemies[1]
	var fox: TowerState = _place(b, LIB_CELL, FOX)
	var stats: TowerStats = fox.stats
	var cases: Array = [
		[{}, 0, 4, "plain: 8 less armor 4"],
		[{"slow_pct": 50, "slow_ticks": 10}, 0, 20, "slowed: 24 less 4"],
		[{"hold_ticks": 5}, 0, 20, "held"],
		[{"fright_pct": 25, "fright_ticks": 10}, 0, 25, "frightened: 20, then the fright"],
		[{"slow_pct": 50, "slow_ticks": 10}, 2, 26, "the Bakery bonus is in the times three"],
		[{"hush_ticks": 20}, 0, 4, "a hush is not a hold"],
	]
	for case: Array in cases:
		var before: int = shell.health
		for key: String in (case[0] as Dictionary).keys():
			shell.set(key, case[0][key])
		b._hit(0, stats, case[1])
		assert_eq(before - shell.health, case[2], case[3])
		for key: String in (case[0] as Dictionary).keys():
			shell.set(key, 0)
	# A hovering flyer is pounced on too (armor 0).
	flier.hovering = true
	var before_flier: int = flier.health
	b._hit(1, stats, 0)
	assert_eq(before_flier - flier.health, 24)
	flier.hovering = false
	# Rounded half up: 5 times 150% is 7.5, so 8, then armor.
	var odd: TowerStats = stats.copy()
	odd.damage = 5
	odd.pounce_pct = 150
	shell.slow_pct = 50
	shell.slow_ticks = 10
	var at: int = shell.health
	b._hit(0, odd, 0)
	assert_eq(at - shell.health, 4)


func test_the_cap_comes_after_the_pounce() -> void:
	var b: Battle = _crowd(["test_jelly"])
	if b == null:
		return
	var jelly: EnemyState = b.enemies[0]
	var fox: TowerState = _place(b, LIB_CELL, FOX, 6, 0)
	assert_eq(fox.stats.damage, 50)
	jelly.fright_pct = 10
	jelly.fright_ticks = 10
	var before: int = jelly.health
	b._hit(0, fox.stats, 0)
	assert_eq(before - jelly.health, 51, "150 pounced and frightened, capped at 5% of 1010")


func test_a_fox_den_aims_at_pounceable_creatures_first() -> void:
	var targets: Array = []
	for slow: bool in [false, true]:
		var b: Battle = _crowd(["test_post", "test_post"])
		if b == null:
			return
		_put(b, b.enemies[0], Vector2i(2, 2))
		_put(b, b.enemies[1], Vector2i(4, 2))           # nearer the base: first
		if slow:
			b.enemies[0].slow_pct = 50
			b.enemies[0].slow_ticks = 100
		_place(b, LIB_CELL, FOX)
		Fx.steps(b, 1)
		var fired: Array[Dictionary] = _fired_by(b.take_events(), LIB_CELL)
		assert_eq(fired.size(), 1)
		if fired.size() == 1:
			targets.append(fired[0]["targets"][0])
	assert_eq(targets, [1, 0], "by its mode with none slowed; the slowed one first otherwise")


func test_a_bell_beside_a_fox_den_makes_every_hit_a_pounce() -> void:
	var b: Battle = _crowd(["test_shell"])
	if b == null:
		return
	var shell: EnemyState = b.enemies[0]
	_put(b, shell, IN_RING)
	_place(b, Vector2i(2, 1), &"lullaby_bell")
	_place(b, Vector2i(4, 1), FOX)
	var before: int = shell.health
	Fx.steps(b, 1)
	assert_true(shell.slow_pct > 0, "the Bell slows it in the rings step")
	assert_eq(before - shell.health, 20, "the Fox Den pounces in the towers step of the same tick")


# Slippery (15.22).

func test_a_splash_touches_a_slippery_creature_only_when_it_is_the_target() -> void:
	var damage: int = cat.tower(&"pumpkin_catapult").stats(1, -1).damage
	for slip_first: bool in [false, true]:
		var b: Battle = _crowd(["test_slip", "test_post"] if slip_first else ["test_post", "test_slip"])
		if b == null:
			return
		var post: EnemyState = b.enemies[1] if slip_first else b.enemies[0]
		var slip: EnemyState = b.enemies[0] if slip_first else b.enemies[1]
		_put(b, b.enemies[0], IN_RING)                  # the lower id is the target (a tie)
		_put(b, b.enemies[1], IN_RING, Vector2i(2000, 0))
		_place(b, LIB_CELL, &"pumpkin_catapult")
		Fx.steps(b, 1)
		assert_eq(post.max_health - post.health, damage, "the plain creature is hit either way")
		assert_eq(slip.max_health - slip.health, damage if slip_first else 0,
			"the slippery one only as the target" if slip_first else "a splash on others skips it")


func test_pulses_skip_slippery_creatures() -> void:
	var b: Battle = _crowd(["test_slip"])
	if b == null:
		return
	var slip: EnemyState = b.enemies[0]
	_put(b, slip, IN_RING)
	var bramble: TowerState = _place(b, LIB_CELL, &"bramble_cottage")
	assert_true(bramble.stats.pulse)
	Fx.steps(b, 3)
	assert_eq(_fired_by(b.take_events(), LIB_CELL).size(), 0, "nothing it can hit: it waits")
	assert_eq([slip.health, bramble.reload], [slip.max_health, 0])
	var c: Battle = _crowd(["test_slip", "test_post"])
	if c == null:
		return
	_put(c, c.enemies[0], IN_RING)
	_put(c, c.enemies[1], Vector2i(2, 2))
	_place(c, LIB_CELL, &"bramble_cottage")
	Fx.steps(c, 1)
	var fired: Array[Dictionary] = _fired_by(c.take_events(), LIB_CELL)
	assert_eq(fired.size(), 1)
	if fired.size() == 1:
		assert_eq(fired[0]["targets"], [c.enemies[1].id])
	assert_eq(c.enemies[0].health, c.enemies[0].max_health)
	assert_true(c.enemies[1].health < c.enemies[1].max_health)


func test_the_rest_of_a_line_skips_slippery_creatures() -> void:
	for slip_first: bool in [false, true]:
		var b: Battle = _crowd(["test_slip", "test_post"] if slip_first else ["test_post", "test_slip"])
		if b == null:
			return
		_put(b, b.enemies[0], IN_RING)
		_put(b, b.enemies[1], IN_RING)                  # the same spot, on the line
		_place(b, LIB_CELL, &"snow_fort")
		Fx.steps(b, 1)
		var fired: Array[Dictionary] = _fired_by(b.take_events(), LIB_CELL)
		assert_eq(fired.size(), 1)
		var slip: EnemyState = b.enemies[0] if slip_first else b.enemies[1]
		var post: EnemyState = b.enemies[1] if slip_first else b.enemies[0]
		if fired.size() == 1:
			assert_eq(fired[0]["targets"], [0, 1] if slip_first else [0], "the target is always on it")
		assert_true(post.health < post.max_health)
		assert_eq(slip.health < slip.max_health, slip_first)


func test_jumps_skip_slippery_creatures_but_leave_an_aimed_one() -> void:
	# The jar aims at the first, at [4, 2]. From there a slippery creature at [3, 2] and a plain
	# one standing over [4, 1] tie at 1 tile, and the slippery one has the lower id.
	var b: Battle = _crowd(["test_post", "test_slip", "test_post"])
	if b == null:
		return
	_put(b, b.enemies[0], Vector2i(4, 2))
	_put(b, b.enemies[1], IN_RING)
	_put(b, b.enemies[2], Vector2i(4, 2), Vector2i(0, -Sim.UNIT))   # the same step, a tile north
	_place(b, LIB_CELL, &"firefly_jar")
	Fx.steps(b, 1)
	var fired: Array[Dictionary] = _fired_by(b.take_events(), LIB_CELL)
	assert_eq(fired.size(), 1)
	if fired.size() == 1:
		assert_eq(fired[0]["targets"], [0, 2], "the spark skips the slippery one")
	assert_eq(b.enemies[1].health, b.enemies[1].max_health)
	var c: Battle = _crowd(["test_slip", "test_post"])
	if c == null:
		return
	_put(c, c.enemies[0], Vector2i(4, 2))               # the first: aimed at
	_put(c, c.enemies[1], IN_RING)
	_place(c, LIB_CELL, &"firefly_jar")
	Fx.steps(c, 1)
	fired = _fired_by(c.take_events(), LIB_CELL)
	assert_eq(fired.size(), 1)
	if fired.size() == 1:
		assert_eq(fired[0]["targets"], [0, 1], "an aimed hit lands, and the spark jumps on")
	assert_true(c.enemies[0].health < c.enemies[0].max_health)


func test_an_aimed_hit_leaves_a_slippery_creature_no_sting() -> void:
	var b: Battle = _crowd(["test_slip"])
	if b == null:
		return
	var slip: EnemyState = b.enemies[0]
	_put(b, slip, IN_RING)
	_place(b, LIB_CELL, &"nettle_hut")
	Fx.steps(b, 1)
	assert_true(slip.health < slip.max_health, "the hit lands")
	assert_eq([slip.sting, slip.sting_ticks], [0, 0], "but leaves no sting")


func test_thorns_owed_by_a_slippery_creature_are_lost() -> void:
	var b: Battle = _crowd(["test_grab"], true)
	if b == null:
		return
	var grab: EnemyState = b.enemies[0]
	_put(b, grab, IN_RING)
	var fence: TowerState = _place(b, LIB_CELL, &"gingerbread_house", 3, 1)
	assert_true(fence.stats.thorns > 0)
	grab.attack_left = 5000
	Fx.steps(b, 1)
	var events: Array[Dictionary] = b.take_events()
	assert_eq(_of_kind(events, &"tower_hit").size(), 1, "it grabs the fence")
	assert_eq(_of_kind(events, &"thorns").size(), 0, "the thorns are lost")
	assert_eq([grab.health, grab.thorns, b._owing.size()], [grab.max_health, 0, 0])


func test_rings_still_reach_a_slippery_creature() -> void:
	var b: Battle = _crowd(["test_slip"])
	if b == null:
		return
	var slip: EnemyState = b.enemies[0]
	_put(b, slip, IN_RING)
	_place(b, Vector2i(2, 1), &"lullaby_bell")
	_place(b, Vector2i(4, 1), &"scarecrow")
	_place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	assert_true(slip.slow_pct > 0 and slip.fright_pct > 0 and slip.hush_ticks > 0, "slowed, frightened and hushed")


func test_a_goldnose_bites_the_most_costly_tower_in_reach() -> void:
	var b: Battle = _crowd(["goldnose"], true)
	if b == null:
		return
	var nose: EnemyState = b.enemies[0]
	_put(b, nose, IN_RING)
	var sling: TowerState = _place(b, LIB_CELL, &"sling_post")            # 1 tile, the nearer
	var fox: TowerState = _place(b, Vector2i(4, 3), FOX, 2)               # 1.41 tiles, the costly one
	_place(b, Vector2i(5, 1), FOX, 3, 0)                                  # the most costly, out of reach
	nose.attack_left = 5000
	Fx.steps(b, 1)
	var hits: Array[Dictionary] = _of_kind(b.take_events(), &"tower_hit")
	assert_eq(hits.size(), 1)
	if hits.size() == 1:
		assert_eq([hits[0]["cell"], hits[0]["damage"], hits[0]["enemy"]], [fox.cell, 10, &"goldnose"])
	assert_eq(sling.health, 100)


# Saves (15.23).

func _hushed_battle() -> Battle:
	var b: Battle = _crowd(["test_post", "test_slip", "test_post"])
	if b == null:
		return null
	_put(b, b.enemies[0], IN_RING)
	_put(b, b.enemies[1], Vector2i(2, 2))
	_put(b, b.enemies[2], OUT_OF_RING)
	_place(b, LIB_CELL, LIB)
	Fx.steps(b, 1)
	b.take_events()
	return b


func test_hushes_save_only_when_set_and_load_back() -> void:
	var b: Battle = _hushed_battle()
	if b == null:
		return
	assert_eq([b.enemies[0].hush_ticks, b.enemies[1].hush_ticks, b.enemies[2].hush_ticks], [20, 20, 0])
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	var items: Array = data["enemies"]
	assert_eq(int(items[0]["hush_ticks"]), 20)
	assert_false((items[2] as Dictionary).has("hush_ticks"), "not written when 0")
	for item: Dictionary in items:
		assert_false(item.has("slippery"), "slippery is the type's, never saved")
	var copy: Battle = Battle.from_data(data, cat)
	assert_not_null(copy)
	if copy == null:
		return
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	assert_eq([copy.enemies[0].hush_ticks, copy.enemies[1].slippery, copy._hushes_on, copy._has_hushes], [20, true, true, true])
	assert_eq(copy.enemy_numbers(copy.enemies[0].id), b.enemy_numbers(b.enemies[0].id), "the panels read the same")
	# Out of the ring, the copy's hush runs down as the original's.
	for battle: Battle in [b, copy]:
		_put(battle, battle.enemies[0], OUT_OF_RING)
		Fx.steps(battle, 5)
	assert_eq(Fx.snapshot(copy), Fx.snapshot(b))
	assert_eq(copy.enemies[0].hush_ticks, 15)


func test_hostile_hush_saves_are_refused() -> void:
	var b: Battle = _hushed_battle()
	if b == null:
		return
	var data: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(data, cat), "the save itself loads")
	for change: Dictionary in [{"hush_ticks": -1}, {"hush_ticks": 1201}, {"hush_ticks": "20"}, {"hush_ticks": 1.5},
			{"hush_ticks": null}, {"hush_ticks": true}, {"hushed_ms": 1000}, {"slippery": true}]:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][0] as Dictionary).merge(change, true)
		assert_null(Battle.from_data(item, cat), "refused: %s" % str(change))
	for change: Dictionary in [{"hush_ticks": 1200}, {"hush_ticks": 1}, {"hush_ticks": 0}]:
		var item: Dictionary = data.duplicate(true)
		(item["enemies"][2] as Dictionary).merge(change, true)
		assert_not_null(Battle.from_data(item, cat), "allowed: %s" % str(change))
	# A slippery creature never holds a sting; a plain one may.
	var sting: Dictionary = {"sting": 3, "sting_ticks": 20}
	var slippery: Dictionary = data.duplicate(true)
	(slippery["enemies"][1] as Dictionary).merge(sting, true)
	assert_null(Battle.from_data(slippery, cat), "a slippery creature with a sting is refused")
	var plain: Dictionary = data.duplicate(true)
	(plain["enemies"][2] as Dictionary).merge(sting, true)
	assert_not_null(Battle.from_data(plain, cat), "a plain one may be stung")


## Region 15's towers and creatures on the row map with tower damage: a Library over the
## first half of the road, Fox Dens of both paths beside a Bell and a Scarecrow, a catapult, a
## Firefly Jar, a Bramble Cottage, a Candy Cane Fence and a Tinker's Shed; Goldnoses, Slippets,
## Popthorns and Grabblepaws.
func _region15_battle() -> Battle:
	# Grabblepaws at a tenth of its health and 1 life, so the towers pop it and a leak ends nothing;
	# Goldnoses at five times theirs.
	var files: Array = Bx.stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == "grabblepaws":
			item["health"] = 400
			item["lives"] = 1
		elif item["id"] == "goldnose":
			item["health"] = 600                       # so they live to bite
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 60, "groups": [Fx.group("grabblepaws", 1), Fx.group("goldnose", 6, 300, 500), Fx.group("slippet", 8, 200, 400),
			Fx.group("popthorn", 6, 500, 600)]},
		{"strength": 70, "groups": [Fx.group("goldnose", 6, 0, 400), Fx.group("slippet", 8, 200, 300), Fx.group("popthorn", 6, 100, 500)]},
	]
	var b: Battle = Bx.battle(Rx.ROW_GRID, waves, true, {}, stats)
	assert_not_null(b)
	if b == null:
		return null
	b.start_lives = 1000
	b.lives = 1000
	_place(b, Vector2i(1, 0), LIB, 2)
	_place(b, Vector2i(3, 1), FOX, 3, 0)
	_place(b, Vector2i(4, 3), FOX, 4, 1)
	_place(b, Vector2i(3, 3), &"lullaby_bell", 2)
	_place(b, Vector2i(1, 3), &"scarecrow")
	_place(b, Vector2i(1, 1), &"sling_post", 3, 0)
	_place(b, Vector2i(2, 3), &"pumpkin_catapult", 2)
	_place(b, Vector2i(4, 1), &"firefly_jar")
	_place(b, Vector2i(5, 1), &"bramble_cottage")
	_place(b, Vector2i(6, 1), &"gingerbread_house", 3, 1)
	_place(b, Vector2i(5, 3), &"tinkers_shed")
	_place(b, Vector2i(2, 1), &"sling_post", 2)
	return b


func test_a_game_saved_mid_wave_plays_on_equal() -> void:
	var b: Battle = _region15_battle()
	if b == null:
		return
	b.start_next_wave()
	var marked: bool = false
	for i: int in 600:
		b.step()
		b.take_events()
		var hushed: bool = false
		var slippery: bool = false
		for e: EnemyState in b.enemies:
			hushed = hushed or e.hush_ticks > 0
			slippery = slippery or e.slippery
		if hushed and slippery:
			marked = true
			break
	assert_true(marked, "saved with creatures hushed and slippery ones about")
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
	for kind: StringName in [&"fired", &"defeated", &"hushed", &"tower_hit", &"burst", &"wave_cleared"]:
		assert_true(kinds.has(kind), "the game had %s: %s" % [kind, str(kinds.keys())])
	var grabbed: bool = false
	for event: Dictionary in plain:
		grabbed = grabbed or (event["kind"] == &"defeated" and event["enemy"] == &"grabblepaws")
	assert_true(grabbed, "Grabblepaws was popped")


func test_the_same_commands_give_the_same_game() -> void:
	var runs: Array = []
	for k: int in 2:
		var b: Battle = _region15_battle()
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
	_place(b, LIB_CELL, &"sling_post")
	Fx.steps(b, 30)
	for item: Dictionary in (b.to_data()["enemies"] as Array):
		assert_false(item.has("hush_ticks"), "no hush_ticks")
