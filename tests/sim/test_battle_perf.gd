# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Time per tick in the most crowded cases (docs/ARCHITECTURE.md 9.1, 9.2, 14.12).
##
## A busy machine must not fail these tests, and a clearly slower tick must. So:
## 1. Each case steps COPIES identical battles in lockstep (the sim is deterministic, so
##    every copy does the same work on the same tick) and keeps, for each tick, the
##    fastest copy. Another program taking the CPU slows one copy on a tick, rarely all.
## 2. Right after each copy's step, the same fixed piece of plain GDScript work runs and
##    is timed the same way (`_reference`). A busy machine slows both about alike.
## 3. The assert reads the ratio of the two means, the tick's cost in reference units.
##    On the dev PC it moved by about 5% between an idle machine and one running four
##    more full test suites at once, while the plain means doubled.
## Each case has the ratio measured on the dev PC on 2026-10-28 and fails past SLACK times
## it, so a tick 2 times slower fails. When the tick gets faster for good, lower the base
## so the margin stays. The reference takes about 170 us on the idle dev PC, so every limit
## sits below the 2 ms mean of docs/ARCHITECTURE.md 9.2 (the highest, 9.45, is about
## 1.6 ms). The absolute means are printed for the record, not asserted, since load moves
## them.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Cx: GDScript = preload("res://tests/sim/fixtures/creature_fixtures.gd")
const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")
const Lx: GDScript = preload("res://tests/sim/fixtures/region11_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")
const Mx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")
const Kx: GDScript = preload("res://tests/sim/fixtures/region14_fixtures.gd")
const Bx: GDScript = preload("res://tests/sim/fixtures/region15_fixtures.gd")
const Ax: GDScript = preload("res://tests/sim/fixtures/region16_fixtures.gd")

const COPIES: int = 3
## How far above its base a case's ratio may go before the test fails.
const SLACK: float = 1.5

## A long serpentine road, 41 steps, 11 rows and 7 spots, like the largest region 1 maps.
const SNAKE_GRID: Array = [
	"1######",
	"o..o..#",
	"#######",
	"#..o..o",
	"#######",
	"o..o..#",
	"#######",
	"#..o...",
	"#######",
	"......#",
	"......B",
]

## A serpentine road past 16 spots in pairs, so Bakeries have neighbours to boost.
const PAIRS_GRID: Array = [
	"1######",
	"oo..oo#",
	"#######",
	"#oo..oo",
	"#######",
	"oo..oo#",
	"#######",
	"#oo..oo",
	"#######",
	"......#",
	"......B",
]

## Level 2-2 (Sleepy Mill), the map of the balance analyst's most crowded case.
const MILL_GRID: Array = [
	".1.....",
	".#.o...",
	".#G###.",
	".#o#.#.",
	".G.#o#.",
	".#o#.#o",
	".###.#.",
	"....o#.",
	".#####.",
	".#oG.o.",
	".###...",
	"...B...",
]

## Every map feature with room for 23 towers: entrance 1 through the tunnel and under the
## bridge to the stumps, entrance 2 over the bridge and down the slide (Fx.FEATURE_GRID
## with more build spots).
const FEATURE_CROWD_GRID: Array = [
	"o..1...",
	"o.oT.oo",
	".o.T.o.",
	"2##X##.",
	"o.o#ov.",
	".o.#ov.",
	"o.oP.#o",
	".o.#o#.",
	"o.o#.#o",
	".o.#.P.",
	"o.o#.G.",
	"...###.",
	"....B..",
]


## Steps COPIES battles from `build` in lockstep until the lead copy's wave phase ends or
## `max_ticks`. The second wave is called as soon as it may be. On each tick that starts
## with at least `crowd` live creatures it runs `_reference` after each copy's step and
## keeps the fastest step and the fastest reference. Returns what the cases check: "best"
## and "ref" (those times), "plain" (the lead copy's times on the same ticks), "peak",
## "kinds" (event kinds seen), and over the crowded ticks "low" (most low flyers at once)
## and the sums "awake", "hidden" and "away".
func _measure(build: Callable, crowd: int, max_ticks: int) -> Dictionary:
	var copies: Array[Battle] = []
	for i: int in COPIES:
		var made: Battle = build.call()
		assert_not_null(made)
		if made == null:
			return {}
		assert_eq(made.start_next_wave(), Battle.DONE)
		copies.append(made)
	var lead: Battle = copies[0]
	var best: Array[int] = []
	var ref: Array[int] = []
	var plain: Array[int] = []
	var kinds: Dictionary = {}
	var out: Dictionary = {"peak": 0, "low": 0, "awake": 0, "hidden": 0, "away": 0}
	while lead.phase == Battle.Phase.WAVE and lead.tick < max_ticks:
		var crowded: bool = lead.enemies.size() >= crowd
		var fastest: int = 1 << 40
		var ref_fastest: int = 1 << 40
		var first: int = 0
		for b: Battle in copies:
			if b.waves_started == 1 and b.next_wave_info()["refusal"] == &"":
				b.start_next_wave()
			var start: int = Time.get_ticks_usec()
			b.step()
			var spent: int = Time.get_ticks_usec() - start
			fastest = mini(fastest, spent)
			if crowded:
				start = Time.get_ticks_usec()
				_reference()
				ref_fastest = mini(ref_fastest, Time.get_ticks_usec() - start)
			if b == lead:
				first = spent
				for event: Dictionary in b.take_events():
					kinds[event["kind"]] = true
			else:
				b.take_events()
		out["peak"] = maxi(out["peak"], lead.enemies.size())
		if not crowded:
			continue
		best.append(fastest)
		ref.append(ref_fastest)
		plain.append(first)
		out["low"] = maxi(out["low"], lead._low_list.size())
		for e: EnemyState in lead.enemies:
			out["awake"] += 1 if e.awake else 0
			out["hidden"] += 1 if e.hidden else 0
			out["away"] += 1 if e.out_of_reach else 0
	# The copies did the same work, or the fastest copy means nothing.
	for b: Battle in copies:
		assert_eq([b.tick, b.enemies.size(), b.lives, b.gold], [lead.tick, lead.enemies.size(), lead.lives, lead.gold], "copies stayed in step")
	out["best"] = best
	out["ref"] = ref
	out["plain"] = plain
	out["kinds"] = kinds
	return out


static func _mean(times: Array[int]) -> int:
	var total: int = 0
	for t: int in times:
		total += t
	return total / maxi(times.size(), 1)


static func _p99(times: Array[int]) -> int:
	if times.is_empty():
		return 0
	var sorted: Array[int] = times.duplicate()
	sorted.sort()
	return sorted[mini(sorted.size() - 1, sorted.size() * 99 / 100)]


## A fixed piece of plain GDScript work of the same kind as a tick's: 8 spots each walk
## 120 small objects, test them against a reach circle and keep the hits. Nothing in it
## depends on the sim, so a slower sim does not make it slower, while a busy machine slows
## both about alike.
class Dot extends RefCounted:
	var at: Vector2i = Vector2i.ZERO
	var hp: int = 0


var _dots: Array[Dot] = []
var _spots: Array[Vector2i] = []


func before_each() -> void:
	for i: int in 120:
		var d: Dot = Dot.new()
		d.at = Vector2i((i * 7919) % 7000, (i * 104729) % 13000)
		d.hp = 1000
		_dots.append(d)
	for i: int in 8:
		_spots.append(Vector2i(500 + (i % 4) * 2000, 1000 + (i / 4) * 3000))


func _reference() -> void:
	for spot: Vector2i in _spots:
		var picked: Array[int] = []
		for i: int in _dots.size():
			var gap: Vector2i = _dots[i].at - spot
			if gap.x * gap.x + gap.y * gap.y <= 6250000:
				picked.append(i)
		for i: int in picked:
			_dots[i].hp -= 1


## Prints the numbers and checks the ratio against SLACK times `base`, the case's ratio on
## the dev PC.
func _report(label: String, m: Dictionary, crowd: int, min_ticks: int, base: float) -> void:
	var best: Array[int] = m["best"]
	var ref: Array[int] = m["ref"]
	var plain: Array[int] = m["plain"]
	assert_true(best.size() >= min_ticks, "%s: %d ticks measured" % [label, best.size()])
	var mean: int = _mean(best)
	var ratio: float = float(mean) / float(maxi(_mean(ref), 1))
	print("    sim: %s, %d ticks with %d or more creatures, peak %d: ratio %.2f (base %.2f, limit %.2f); fastest of %d mean %d us, reference %d us; one copy mean %d us, 99th percentile %d us" % [
		label, best.size(), crowd, m["peak"], ratio, base, base * SLACK, COPIES, mean, _mean(ref), _mean(plain), _p99(plain)])
	assert_true(ratio < base * SLACK, "%s: a tick costs %.2f reference runs, more than %.1f times its base %.2f" % [label, ratio, SLACK, base])


func _build_region_1() -> Battle:
	var waves: Array = [
		{"groups": [Fx.group("pip", 60, 0, 50), Fx.group("scamp", 40, 0, 100), Fx.group("flitter", 20, 0, 150)]},
		{"groups": [Fx.group("grumblesack", 1), Fx.group("scamp", 100, 0, 50), Fx.group("pip", 19, 0, 100)]},
	]
	var b: Battle = Fx.battle(SNAKE_GRID, waves, {"start_gold": 10000, "strength": 1000}, Fx.catalog(), true)
	if b == null:
		return null
	var plan: Array = [
		[Vector2i(0, 1), &"sling_post", 0], [Vector2i(3, 1), &"pumpkin_catapult", 0],
		[Vector2i(3, 3), &"pumpkin_catapult", 1], [Vector2i(6, 3), &"sling_post", 1],
		[Vector2i(0, 5), &"sling_post", 0], [Vector2i(3, 5), &"pumpkin_catapult", 0],
		[Vector2i(3, 7), &"sling_post", 0],
	]
	for item: Array in plan:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE)
		b.upgrade_tower(item[0])
		assert_eq(b.upgrade_tower(item[0], item[2]), Battle.DONE)
	return b


## The largest region 1 crowd: two waves of 120 on the map at once (the spawn bound and
## max_waves_running), seven tier 3 towers, a boss with summons.
func test_time_per_tick_in_the_largest_region_1_crowd() -> void:
	var m: Dictionary = _measure(_build_region_1, 150, 3000)
	if m.is_empty():
		return
	assert_true(m["peak"] >= 200, "peak %d live creatures" % m["peak"])
	_report("region 1 crowd", m, 150, 100, 2.20)


func _build_support() -> Battle:
	# Wave 0 is a sturdy crowd with Menders and flyers; wave 1, called early, brings
	# Puffballs that split. Every tower kind and path that adds work per tick stands.
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("pip", 55, 0, 50), Fx.group("scamp", 40, 0, 50), Fx.group("mender", 15, 0, 100), Fx.group("flitter", 10, 0, 100)]},
		{"strength": 100, "groups": [Fx.group("puffball", 30, 0, 100)]},
	]
	var all: Array = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery"]
	var b: Battle = Fx.battle(PAIRS_GRID, waves, {"start_gold": 100000, "towers": all}, Fx.catalog(), true)
	if b == null:
		return null
	var plan: Array = [
		[Vector2i(0, 1), &"sling_post", 0], [Vector2i(1, 1), &"bakery", 0],
		[Vector2i(4, 1), &"lullaby_bell", 0], [Vector2i(5, 1), &"pumpkin_catapult", 0],
		[Vector2i(1, 3), &"bakery", 1], [Vector2i(2, 3), &"pumpkin_catapult", 1],
		[Vector2i(5, 3), &"lullaby_bell", 1], [Vector2i(6, 3), &"firework_tower", 0],
		[Vector2i(0, 5), &"longbow_loft", 1], [Vector2i(1, 5), &"bakery", 0],
		[Vector2i(4, 5), &"longbow_loft", 0], [Vector2i(5, 5), &"lullaby_bell", 0],
		[Vector2i(1, 7), &"pumpkin_catapult", 0], [Vector2i(2, 7), &"bakery", 0],
		[Vector2i(5, 7), &"sling_post", 0], [Vector2i(6, 7), &"lullaby_bell", 1],
	]
	for item: Array in plan:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE)
		# Attacking towers stay at tier 1, so the crowd lives long enough to measure.
		if b.tower_at(item[0]).kind != &"attack":
			b.upgrade_tower(item[0])
			assert_eq(b.upgrade_tower(item[0], item[2]), Battle.DONE)
	return b


func test_time_per_tick_with_bells_bakeries_menders_and_splits() -> void:
	var m: Dictionary = _measure(_build_support, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	assert_true(kinds.has(&"healed") and kinds.has(&"released"), "heals and splits happened: %s" % str(kinds.keys()))
	assert_true(m["peak"] >= 150, "peak %d live creatures" % m["peak"])
	_report("support crowd", m, 150, 100, 2.30)


## The expansion towers on the same road: pulses, lines, frights and a lured flock,
## beside today's towers (docs/ARCHITECTURE.md 14.12). Attacking towers stay at tier 1,
## so the crowd lives long enough to measure.
func _build_expansion() -> Battle:
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("pip", 45, 0, 50), Fx.group("scamp", 30, 0, 50), Fx.group("shellback", 15, 0, 100),
			Fx.group("flitter", 30, 0, 100)]},
		{"strength": 400, "groups": [Fx.group("puffball", 30, 0, 100)]},
	]
	var b: Battle = Fx.battle(PAIRS_GRID, waves, {"start_gold": 100000, "towers": Tx.ALL}, Tx.catalog(), true)
	if b == null:
		return null
	var plan: Array = [
		[Vector2i(0, 1), &"moth_lantern"], [Vector2i(1, 1), &"bakery"],
		[Vector2i(4, 1), &"bramble_cottage"], [Vector2i(5, 1), &"snow_fort"],
		[Vector2i(1, 3), &"scarecrow"], [Vector2i(2, 3), &"bramble_cottage"],
		[Vector2i(5, 3), &"lullaby_bell"], [Vector2i(6, 3), &"snow_fort"],
		[Vector2i(0, 5), &"moth_lantern"], [Vector2i(1, 5), &"pumpkin_catapult"],
		[Vector2i(4, 5), &"scarecrow"], [Vector2i(5, 5), &"snow_fort"],
		[Vector2i(1, 7), &"bramble_cottage"], [Vector2i(2, 7), &"longbow_loft"],
		[Vector2i(5, 7), &"sling_post"], [Vector2i(6, 7), &"moth_lantern"],
	]
	for item: Array in plan:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE)
	return b


func test_time_per_tick_with_the_expansion_towers() -> void:
	var m: Dictionary = _measure(_build_expansion, 120, 4000)
	if m.is_empty():
		return
	assert_true(m["peak"] >= 120, "peak %d live creatures" % m["peak"])
	assert_true(m["low"] > 0, "flyers were lured low in the crowd")
	_report("expansion towers", m, 120, 100, 2.15)


## Level 2-2 (Sleepy Mill) as the balance analyst's most crowded case, waves 9 and 10 with
## the bot's five towers and its gate, wave 10 called as soon as it may be: about 115 live
## creatures, the case the Fold5 measured on 2026-10-27 (docs/render/perf-fold5-2026-10-27.md).
func _build_mill() -> Battle:
	var waves: Array = [
		{"strength": 135, "groups": [Fx.group("skitter", 20, 0, 450), Fx.group("scamp", 40, 8000, 100), Fx.group("flitter", 10, 12000, 400)]},
		{"strength": 115, "groups": [Fx.group("pip", 56, 0, 50), Fx.group("skitter", 16, 5000, 500), Fx.group("flitter", 8, 9000, 400)]},
	]
	var b: Battle = Fx.battle(MILL_GRID, waves, {"start_gold": 10000, "gates": 1, "towers": ["sling_post", "pumpkin_catapult", "lullaby_bell"]})
	if b == null:
		return null
	for item: Array in [[Vector2i(3, 1), &"sling_post", 1], [Vector2i(2, 3), &"lullaby_bell", 2], [Vector2i(2, 5), &"pumpkin_catapult", 1],
			[Vector2i(4, 7), &"sling_post", 2], [Vector2i(5, 9), &"sling_post", 2]]:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE)
		if item[2] == 2:
			assert_eq(b.upgrade_tower(item[0]), Battle.DONE)
	assert_eq(b.place_gate(Vector2i(2, 2)), Battle.DONE)
	return b


func test_time_per_tick_in_the_level_2_2_crowd() -> void:
	var m: Dictionary = _measure(_build_mill, 100, 4000)
	if m.is_empty():
		return
	assert_true(m["peak"] >= 100, "peak %d live creatures" % m["peak"])
	_report("level 2-2 crowd", m, 100, 50, 1.45)


## The creatures of regions 7 and 8 in a crowd on the same road: growers, Yawners dozing
## the towers, Blinkers, the most Hootlings a wave brings (RULES 12.5) under Bells, and
## both bosses, against the expansion towers and today's (docs/ARCHITECTURE.md 14.12).
## Attacking towers stay at tier 1, so the crowd lives long enough to measure.
func _build_late() -> Battle:
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("snowroller", 30, 0, 50), Fx.group("blinker", 30, 0, 50), Fx.group("yawner", 14, 0, 100),
			Fx.group("hootling", 6, 0, 500), Fx.group("pip", 25, 0, 50), Fx.group("flitter", 15, 0, 100)]},
		{"strength": 400, "groups": [Fx.group("snowsnore", 1), Fx.group("glimmertoad", 1, 500), Fx.group("hootling", 6, 0, 300),
			Fx.group("snowroller", 30, 0, 100), Fx.group("blinker", 30, 0, 100)]},
	]
	var b: Battle = Fx.battle(PAIRS_GRID, waves, {"start_gold": 100000, "towers": Tx.ALL}, Cx.catalog(), true)
	if b == null:
		return null
	var plan: Array = [
		[Vector2i(0, 1), &"moth_lantern"], [Vector2i(1, 1), &"lullaby_bell"],
		[Vector2i(4, 1), &"bramble_cottage"], [Vector2i(5, 1), &"snow_fort"],
		[Vector2i(1, 3), &"scarecrow"], [Vector2i(2, 3), &"sling_post"],
		[Vector2i(5, 3), &"lullaby_bell"], [Vector2i(6, 3), &"snow_fort"],
		[Vector2i(0, 5), &"pumpkin_catapult"], [Vector2i(1, 5), &"bakery"],
		[Vector2i(4, 5), &"lullaby_bell"], [Vector2i(5, 5), &"bramble_cottage"],
		[Vector2i(1, 7), &"longbow_loft"], [Vector2i(2, 7), &"lullaby_bell"],
		[Vector2i(5, 7), &"sling_post"], [Vector2i(6, 7), &"firework_tower"],
	]
	for item: Array in plan:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE)
	return b


func test_time_per_tick_with_the_creatures_of_regions_7_and_8() -> void:
	var m: Dictionary = _measure(_build_late, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	assert_true(kinds.has(&"yawned") and kinds.has(&"blinked"), "yawns and blinks happened: %s" % str(kinds.keys()))
	assert_true(m["awake"] > 0, "creatures were kept awake in the crowd")
	assert_true(m["peak"] >= 150, "peak %d live creatures" % m["peak"])
	_report("regions 7 and 8 crowd", m, 150, 100, 4.20)


## The crowded case of docs/ARCHITECTURE.md 14.12: about 200 live over two waves, with
## Mistwisps, Hootlings, Yawners, Mossbuds, Gleamers, a lured flock and a digging
## Burrowbelly, on a map with a tunnel, a bridge, a slide and stumps, against Bramble
## Cottages, Snow Forts, Scarecrows, Moth Lanterns and today's towers. Attacking towers
## stay at tier 1, so the crowd lives long enough to measure.
func _build_crowded_expansion() -> Battle:
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("mossbud", 36, 0, 50), Fx.group("gleamer", 20, 0, 100, 2), Fx.group("yawner", 12, 0, 150),
			Fx.group("mistwisp", 6, 0, 300, 2), Fx.group("hootling", 6, 0, 300), Fx.group("flitter", 26, 0, 100, 2)]},
		{"strength": 600, "groups": [Fx.group("burrowbelly", 1), Fx.group("mossbud", 36, 0, 50, 2), Fx.group("gleamer", 16, 0, 100),
			Fx.group("yawner", 10, 0, 150, 2), Fx.group("mistwisp", 6, 0, 300), Fx.group("hootling", 6, 0, 300, 2), Fx.group("flitter", 26, 0, 100)]},
	]
	var b: Battle = Fx.battle(FEATURE_CROWD_GRID, waves, {"start_gold": 100000, "towers": Tx.ALL}, Cx.catalog(), true)
	if b == null:
		return null
	var plan: Array = [
		[Vector2i(2, 1), &"bramble_cottage"], [Vector2i(5, 1), &"moth_lantern"], [Vector2i(1, 2), &"snow_fort"],
		[Vector2i(5, 2), &"scarecrow"], [Vector2i(0, 1), &"lullaby_bell"], [Vector2i(6, 1), &"bakery"],
		[Vector2i(2, 4), &"bramble_cottage"], [Vector2i(4, 4), &"snow_fort"], [Vector2i(4, 5), &"moth_lantern"],
		[Vector2i(1, 5), &"pumpkin_catapult"], [Vector2i(2, 6), &"scarecrow"], [Vector2i(6, 6), &"sling_post"],
		[Vector2i(4, 7), &"bramble_cottage"], [Vector2i(2, 8), &"snow_fort"], [Vector2i(6, 8), &"moth_lantern"],
		[Vector2i(1, 9), &"longbow_loft"], [Vector2i(2, 10), &"firework_tower"], [Vector2i(0, 8), &"lullaby_bell"],
	]
	for item: Array in plan:
		assert_eq(b.place_tower(item[0], item[1]), Battle.DONE, "%s at %s" % [item[1], item[0]])
	return b


## The case of docs/ARCHITECTURE.md 15.15: a 20 row map (Tf.TALL_GRID) with all 32 spots
## built at tiers 4 to 6, about 240 live over two waves, and tower attacks on: Biters
## that bite the nearest tower, Grabbers that take the costly one, a Stomper that hits
## every tower in reach, and Droppers that fly (damage_fixtures.gd). The towers are of every
## kind but the far ones sit away from the road, so the crowd lives long enough to measure.
## Its base ratio was measured on the dev PC on 2026-12-03 (4.10 to 4.21, peak 236).
func _build_tall_damage() -> Battle:
	var files: Array = Dx.stats_files()
	var paces: Dictionary = {
		"test_biter": {"speed": 90, "health": 150}, "test_grabber": {"speed": 70, "health": 300},
		"test_stomper": {"speed": 40, "health": 4000}, "test_dropper": {"speed": 100, "health": 120},
	}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("test_biter", 60, 0, 50), Fx.group("test_grabber", 40, 0, 50), Fx.group("test_dropper", 20, 0, 100)]},
		{"strength": 1000, "groups": [Fx.group("test_stomper", 1), Fx.group("test_grabber", 30, 0, 100), Fx.group("test_biter", 60, 0, 50),
			Fx.group("test_dropper", 29, 0, 100)]},
	]
	var b: Battle = Dx.battle(Tf.TALL_GRID, waves, {"start_gold": 100000}, stats, true)
	if b == null:
		return null
	var kinds: Array[StringName] = [&"sling_post", &"lullaby_bell", &"bakery", &"pumpkin_catapult", &"scarecrow", &"moth_lantern",
		&"snow_fort", &"bramble_cottage"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_on_a_tall_map_with_tower_attacks() -> void:
	var m: Dictionary = _measure(_build_tall_damage, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	assert_true(kinds.has(&"tower_hit") and kinds.has(&"knocked_out"), "towers were hit and knocked out: %s" % str(kinds.keys()))
	assert_true(m["peak"] >= 220, "about 240 at the peak: %d" % m["peak"])
	_report("tall map with tower attacks", m, 150, 100, 4.20)


## Region 9 (docs/ARCHITECTURE.md 15.25, S16): the tall map of 15.15 with all 32 spots
## built at tiers 4 to 6, Firefly Jars of both paths whose sparks jump through the crowd,
## Tinker's Sheds of both paths mending what Gnawlers bite and two Rumblefoots stomp, and
## the Gnawlers Rumblefoot lets out (region9_fixtures.gd). About 240 live over two waves.
## Its base ratio was measured on the dev PC on 2026-12-03 (4.96 to 5.31, peak 226). The
## same case with Sling Posts for the jars measured 5.07: the cost is the crowd's bites, not
## the jumps.
func _build_region_9() -> Battle:
	var files: Array = Rx.stats_files()
	var paces: Dictionary = {"gnawler": {"health": 150}, "rumblefoot": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("rumblefoot", 1), Fx.group("gnawler", 115, 0, 50)]},
		{"strength": 1000, "groups": [Fx.group("rumblefoot", 1), Fx.group("gnawler", 115, 0, 50)]},
	]
	var b: Battle = Rx.battle(Tf.TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	var kinds: Array[StringName] = [&"firefly_jar", &"tinkers_shed", &"sling_post", &"firefly_jar", &"bakery",
		&"pumpkin_catapult", &"tinkers_shed", &"lullaby_bell"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_9() -> void:
	var m: Dictionary = _measure(_build_region_9, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"tower_hit", &"mended", &"released", &"knocked_out"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 240 at the peak: %d" % m["peak"])
	_report("region 9", m, 150, 100, 5.10)


## Region 10 (docs/ARCHITECTURE.md 15.25, S17): the tall map of 15.15 with four of its 32
## spots on hilltops, all built at tiers 4 to 6: Lighthouses of both paths building up,
## Gingerbread Manors and Candy Cane Fences drawing the throws of Lobbers and two
## Cragbacks, so thorns land every few ticks, and Leafcloaks only near towers can aim at.
## About 240 live over two waves.
const HILL_TALL_GRID: Array = [
	"1o.o.o.",
	"#o.o.o.",
	"#o.H.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.H.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#H.o.o.",
	"#######",
	"o.H#..#",
	"o.o#..#",
	"...#..#",
	"...G..#",
	"...#..#",
	"...#..#",
	"...#..#",
	"...#..#",
	"...#.o#",
	"...###B",
]


func _build_region_10() -> Battle:
	var files: Array = Hx.stats_files()
	var paces: Dictionary = {"lobber": {"health": 150}, "leafcloak": {"health": 150},
		"cragback": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("cragback", 1), Fx.group("lobber", 60, 0, 100), Fx.group("leafcloak", 55, 50, 100)]},
		{"strength": 1000, "groups": [Fx.group("cragback", 1), Fx.group("lobber", 60, 0, 100), Fx.group("leafcloak", 55, 50, 100)]},
	]
	var b: Battle = Hx.battle(HILL_TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	assert_eq(b.level.hilltops.size(), 4)
	var kinds: Array[StringName] = [&"lighthouse", &"gingerbread_house", &"sling_post", &"lighthouse", &"bakery",
		&"pumpkin_catapult", &"gingerbread_house", &"firefly_jar"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_10() -> void:
	var m: Dictionary = _measure(_build_region_10, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"tower_hit", &"thorns", &"fired"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 240 at the peak: %d" % m["peak"])
	_report("region 10", m, 150, 100, 3.50)


## Region 11 (docs/ARCHITECTURE.md 15.25, S18): the tall map of 15.15 with all 32 spots
## built at tiers 4 to 6, Woodpecker Posts of both paths pecking, Nettle Huts of both paths
## stinging the crowd, and in each wave the most lenders a real wave brings, 6 Potlids
## (EXPANSION2 7.8) and Kettlehump, among capped Wobblers. About 240 live over two waves.
## Its base ratio was measured on the dev PC on 2026-12-03 (6.24 to 6.33, peak 237). The
## lends cost about 1.0 of it; the rest is a crowd that lives long under the cap. At the
## MAX_AURAS ceiling, 40 lenders in the same crowd, the lends cost about 0.6 ms more a tick.
func _build_region_11() -> Battle:
	var files: Array = Lx.stats_files()
	var paces: Dictionary = {"potlid": {"health": 150}, "wobbler": {"health": 150},
		"kettlehump": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("kettlehump", 1), Fx.group("potlid", 6, 0, 300), Fx.group("wobbler", 113, 0, 50)]},
		{"strength": 1000, "groups": [Fx.group("kettlehump", 1), Fx.group("potlid", 6, 0, 300), Fx.group("wobbler", 113, 0, 50)]},
	]
	var b: Battle = Lx.battle(Tf.TALL_GRID, waves, false, {}, stats)
	if b == null:
		return null
	var kinds: Array[StringName] = [&"woodpecker_post", &"nettle_hut", &"sling_post", &"woodpecker_post", &"bakery",
		&"pumpkin_catapult", &"nettle_hut", &"lullaby_bell"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_11() -> void:
	var m: Dictionary = _measure(_build_region_11, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 240 at the peak: %d" % m["peak"])
	_report("region 11", m, 150, 100, 6.30)


## Region 12 (docs/ARCHITECTURE.md 15.25, S19): the tall map of 15.15 with all 32 spots
## built at tiers 4 to 6, with tower damage: Cuckoo Clocks of both paths holding the crowd,
## Wishing Wells of both paths paying for pops, Tinker's Sheds mending what bursts scratch;
## and in each wave the most drummers a real wave brings, 6 Drumkins (EXPANSION2 7.8) and
## Boomtum, among Popthorns that burst and Pickpockets. About 240 live over two waves.
## Its base ratio was measured on the dev PC on 2026-12-03 (4.94, peak 233). At the
## MAX_AURAS ceiling, 19 Drumkins and Boomtum a wave, the drums cost about 0.9 of a
## reference run more a tick (5.86).
func _build_region_12() -> Battle:
	var files: Array = Wx.stats_files()
	var paces: Dictionary = {"drumkin": {"health": 150}, "popthorn": {"health": 150}, "pickpocket": {"health": 150},
		"boomtum": {"speed": 40, "health": 300}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("boomtum", 1), Fx.group("drumkin", 6, 0, 300), Fx.group("popthorn", 60, 0, 100),
			Fx.group("pickpocket", 53, 50, 100)]},
		{"strength": 1000, "groups": [Fx.group("boomtum", 1), Fx.group("drumkin", 6, 0, 300), Fx.group("popthorn", 60, 0, 100),
			Fx.group("pickpocket", 53, 50, 100)]},
	]
	var b: Battle = Wx.battle(Tf.TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	var kinds: Array[StringName] = [&"cuckoo_clock", &"sling_post", &"wishing_well", &"pumpkin_catapult", &"cuckoo_clock",
		&"tinkers_shed", &"bakery", &"firefly_jar"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_12() -> void:
	var m: Dictionary = _measure(_build_region_12, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated", &"held", &"burst", &"tower_hit"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 240 at the peak: %d" % m["peak"])
	_report("region 12", m, 150, 100, 4.95)


## Region 13 (docs/ARCHITECTURE.md 15.25, S20): a tall map of 20 rows and 32 spots whose
## two branches meet at the top and the bottom, the west one through a socket and the east
## one over a run of three stepping stones. The gate is closed, with two Gatehouses beside it
## at tiers 4 to 6, so the Stiltwalkers and Highstep stop and break a sturdy gate while the
## Scamps wade the stones; Dovecotes of both paths reach all of it. All 32 spots built at
## tiers 4 to 6. About 220 live over two waves. Its base ratio was measured on the dev PC on
## 2026-12-03 (5.38, peak 216).
const STONE_TALL_GRID: Array = [
	"...1...",
	"...#...",
	".#####.",
	"o#o.o#o",
	".#.o.#.",
	"o#o.o#o",
	".#.o.#.",
	"o#o.o#o",
	".G.o.S.",
	"o#o.oSo",
	".#.o.S.",
	"o#o.o#o",
	".#...#.",
	"o#o.o#o",
	".#...#.",
	"o#o.o#o",
	".#...#.",
	".#####.",
	"...#...",
	"...B...",
]


func _build_region_13() -> Battle:
	var files: Array = Mx.stats_files()
	var paces: Dictionary = {"stiltwalker": {"health": 150}, "highstep": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var waves: Array = [
		{"strength": 1000, "groups": [Fx.group("highstep", 1), Fx.group("stiltwalker", 60, 0, 100), Fx.group("scamp", 59, 50, 100)]},
		{"strength": 1000, "groups": [Fx.group("highstep", 1), Fx.group("stiltwalker", 60, 0, 100), Fx.group("scamp", 59, 50, 100)]},
	]
	var b: Battle = Mx.battle(STONE_TALL_GRID, waves, false, {"gates": 1}, stats)
	if b == null:
		return null
	assert_eq(b.place_gate(Vector2i(1, 8)), Battle.DONE)
	var kinds: Array[StringName] = [&"dovecote", &"sling_post", &"pumpkin_catapult", &"dovecote", &"bakery",
		&"firefly_jar", &"sling_post", &"cuckoo_clock"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = &"gatehouse" if cell == Vector2i(0, 7) or cell == Vector2i(2, 9) else kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	assert_true(b.gates[0].sturdy_pct > 100, "the gate is sturdy")
	return b


func test_time_per_tick_with_region_13() -> void:
	var m: Dictionary = _measure(_build_region_13, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated", &"break_started"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 220 at the peak: %d" % m["peak"])
	_report("region 13", m, 150, 100, 5.40)


## Region 14 (docs/ARCHITECTURE.md 15.25, S21): a tall map of 20 rows and 32 spots with three
## entrances, all 32 spots built at tiers 4 to 6 with tower damage: Weather Vanes of both paths
## bending every flight line, so flyers hover at the Whirling Vanes, Kite Posts of both paths
## sweeping the flock, Sling Posts, Firefly Jars and Tinker's Sheds mending what the drops
## break. Each wave brings Squallwing, whose Droppers come out at half health, among Droppers
## and Dartlings from all three entrances. Lives are raised so leaks never end the case. About
## 230 live over two waves. Its base ratio was measured on the dev PC on 2026-12-03 (5.70,
## peak 231).
const SKY_TALL_GRID: Array = [
	"1..2..3",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#o.#.o#",
	"#.o#o.#",
	"#######",
	"...#...",
	"...B...",
]


func _build_region_14() -> Battle:
	var files: Array = Kx.stats_files()
	var paces: Dictionary = {"dropper": {"health": 150}, "dartling": {"health": 150, "speed": 100},
		"squallwing": {"health": 300}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var groups: Array = [Fx.group("squallwing", 1, 0, 1000, 2)]
	for entrance: int in [1, 2, 3]:
		groups.append(Fx.group("dropper", 24, 50 * entrance, 200, entrance))
		groups.append(Fx.group("dartling", 15, 100 + 50 * entrance, 300, entrance))
	var waves: Array = [{"strength": 1000, "groups": groups}, {"strength": 1000, "groups": groups}]
	var b: Battle = Kx.battle(SKY_TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	b.start_lives = 100000
	b.lives = 100000
	var kinds: Array[StringName] = [&"weather_vane", &"kite_post", &"sling_post", &"weather_vane", &"tinkers_shed",
		&"kite_post", &"firefly_jar", &"kite_post"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_14() -> void:
	var m: Dictionary = _measure(_build_region_14, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated", &"tower_hit", &"released"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 230 at the peak: %d" % m["peak"])
	_report("region 14", m, 150, 100, 5.70)


## Region 15 (docs/ARCHITECTURE.md 15.25, S22): the tall map of 15.15 with all 32 spots built
## at tiers 4 to 6, with tower damage: a Library hushing the crowd near the entrance, Fox Dens
## of both paths pouncing beside Bells and Scarecrows, catapults and Bramble Cottages whose
## splash and pulses skip the Slippets, Sling Posts and Firefly Jars; each wave brings
## Grabblepaws among Goldnoses that bite the costly towers, Slippets and Popthorns. About 230
## live over two waves. Its base ratio was measured on the dev PC on 2026-12-03 (5.01, peak
## 231).
func _build_region_15() -> Battle:
	var files: Array = Bx.stats_files()
	var paces: Dictionary = {"goldnose": {"health": 150}, "slippet": {"health": 150}, "popthorn": {"health": 150},
		"grabblepaws": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var groups: Array = [Fx.group("grabblepaws", 1), Fx.group("goldnose", 40, 0, 150), Fx.group("slippet", 60, 0, 100),
		Fx.group("popthorn", 19, 50, 300)]
	var waves: Array = [{"strength": 1000, "groups": groups}, {"strength": 1000, "groups": groups}]
	var b: Battle = Bx.battle(Tf.TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	b.start_lives = 100000
	b.lives = 100000
	var kinds: Array[StringName] = [&"sling_post", &"fox_den", &"lullaby_bell", &"pumpkin_catapult", &"fox_den",
		&"scarecrow", &"bramble_cottage", &"firefly_jar"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = &"library" if k == 0 else kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
	return b


func test_time_per_tick_with_region_15() -> void:
	var m: Dictionary = _measure(_build_region_15, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated", &"hushed", &"tower_hit"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 240 at the peak: %d" % m["peak"])
	_report("region 15", m, 150, 100, 5.00)


## Region 16 (docs/ARCHITECTURE.md 15.25, S23): the tall map of 15.15 with all 32 spots built
## at tiers 4 to 6, with tower damage: Rooster Coops of both paths sending walkers home,
## Treehouses of both paths grown to their most, Sling Posts, Firefly Jars and Tinker's Sheds;
## each wave brings Old Midnight, who stomps, wraps itself in night and calls Fluffles, among
## Fluffles that fluff back between the towers, and Scamps. About 230 live over two waves. Its
## base ratio was measured on the dev PC on 2026-12-03 (4.44, peak
## 233).
func _build_region_16() -> Battle:
	var files: Array = Ax.stats_files()
	var paces: Dictionary = {"fluffle": {"health": 150}, "scamp": {"health": 150},
		"old_midnight": {"speed": 40, "health": 300, "lives": 1}}
	for item: Dictionary in files[1]["enemies"]:
		if paces.has(item["id"]):
			item.merge(paces[item["id"]], true)
	var stats: Catalog = Catalog.from_data(files[0], files[1], files[2])
	var groups: Array = [Fx.group("old_midnight", 1), Fx.group("fluffle", 80, 0, 100), Fx.group("scamp", 39, 50, 150)]
	var waves: Array = [{"strength": 1000, "groups": groups}, {"strength": 1000, "groups": groups}]
	var b: Battle = Ax.battle(Tf.TALL_GRID, waves, true, {}, stats)
	if b == null:
		return null
	b.start_lives = 100000
	b.lives = 100000
	var kinds: Array[StringName] = [&"sling_post", &"treehouse", &"rooster_coop", &"firefly_jar", &"treehouse",
		&"tinkers_shed", &"sling_post", &"treehouse"]
	var k: int = 0
	for cell: Vector2i in b.level.spots:
		var type: StringName = kinds[k % kinds.size()]
		k += 1
		assert_eq(b.place_tower(cell, type), Battle.DONE, "%s at %s" % [type, cell])
		var top: int = 4 + k % 3
		for tier: int in range(2, top + 1):
			assert_eq(b.upgrade_tower(cell, k % 2 if tier == 3 else -1), Battle.DONE, "%s to tier %d" % [type, tier])
		var tower: TowerState = b.tower_at(cell)
		tower.growth = tower.stats.growth_max
	return b


func test_time_per_tick_with_region_16() -> void:
	var m: Dictionary = _measure(_build_region_16, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"fired", &"defeated", &"sent_home", &"tower_hit", &"released"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["peak"] >= 200, "about 230 at the peak: %d" % m["peak"])
	_report("region 16", m, 150, 100, 4.45)


func test_time_per_tick_in_the_crowded_expansion_case() -> void:
	var m: Dictionary = _measure(_build_crowded_expansion, 150, 4000)
	if m.is_empty():
		return
	var kinds: Dictionary = m["kinds"]
	for kind: StringName in [&"burrowed", &"yawned"]:
		assert_true(kinds.has(kind), "%s happened: %s" % [kind, str(kinds.keys())])
	assert_true(m["low"] > 0, "flyers were lured low in the crowd")
	assert_true(m["hidden"] > 0, "creatures hid in the mist in the crowd")
	assert_true(m["away"] > 0, "creatures were out of reach in the crowd")
	assert_true(m["peak"] >= 180, "peak %d live creatures" % m["peak"])
	_report("crowded expansion case", m, 150, 100, 5.95)
