# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The Advanced run in src/run/ (docs/ARCHITECTURE.md 15.7): run.json's `advanced` block, the
## level MapAssembler builds, the session and its save. The stand-ins come from
## tests/run/fixtures/advanced_fixtures.gd: tower tiers 4 to 6 and a fifth content tier, which the
## real data gets at E9.1. The offer rule is in test_run_offer.gd.

const Fx: GDScript = preload("res://tests/run/fixtures/run_fixtures.gd")
const Ax: GDScript = preload("res://tests/run/fixtures/advanced_fixtures.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const DAY: String = "2026-10-23"
const DAY_SEED: int = 20261023

var catalog: Catalog = null
var data: RunData = null


func before_each() -> void:
	catalog = Ax.catalog()
	data = Ax.run_data()


## Breaks one thing in a copy of the fixtures and expects a problem naming it.
func _expect(label: String, mutate: Callable, needle: String, stats: Catalog = null) -> void:
	var files: Dictionary = Ax.files()
	mutate.call(files)
	var cat: Catalog = stats if stats != null else catalog
	var found: PackedStringArray = RunData.check(files, cat)
	assert_true(found.size() > 0, "%s: no problem found" % label)
	assert_true("\n".join(found).contains(needle), "%s: expected '%s' in:\n%s" % [label, needle, "\n".join(found)])
	assert_null(RunData.from_data(files, cat), "%s: from_data must refuse" % label)


func _block(f: Dictionary) -> Dictionary:
	return f["runs/run.json"]["advanced"]


func _session(run_seed: int, relaxed: bool = false, tier: int = 5) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, Ax.pool(data, tier), data, catalog, tier, true)


# run.json

func test_the_limits_are_the_contracts() -> void:
	assert_eq(RunData.MAX_TIERS, 12)
	assert_eq(RunData.NORMAL_TIERS, 4)
	assert_eq(MapAssembler.ADVANCED_TOP_TIER, 6)


func test_the_fixtures_are_valid_and_the_block_is_read() -> void:
	assert_eq(RunData.check(Ax.files(), catalog), PackedStringArray())
	assert_not_null(data)
	assert_eq(data.tiers.size(), 5)
	assert_eq(data.advanced, {
		"level": &"r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450,
	})


func test_without_the_block_there_is_no_advanced_run() -> void:
	var plain: RunData = Ax.run_data(false)
	assert_not_null(plain)
	assert_eq(plain.advanced, {})
	assert_null(MapAssembler.assemble(1, plain, catalog, 5, true))
	assert_null(RunSession.start(1, "", false, Ax.pool(plain, 5), plain, catalog, 5, true))


func test_real_run_json_has_the_block_of_the_contract() -> void:
	var real: Dictionary = Fx.read("res://data/runs/run.json")
	var want: Dictionary = Ax.advanced_block()
	var have: Dictionary = real["advanced"]
	var optional: int = (1 if have.has("boss_pct") else 0) + (1 if have.has("strength_pct_by_tier") else 0)
	assert_eq(have.size() - optional, want.size(), "E9.1 added it, with the keys 15.7 writes (boss_pct and strength_pct_by_tier are optional, 15.24, 15.29)")
	# The two numbers a balance pass retunes are only range checked. RunData.check holds their limits.
	for key: String in ["level", "window_s", "slack_s", "min_waves"]:
		assert_eq(have.get(key), want[key], "advanced.%s" % key)
	for key: String in ["strength_pct", "start_gold"]:
		assert_true(have.has(key), "advanced.%s" % key)


func test_the_block_must_be_an_object_with_exactly_its_keys() -> void:
	for junk: Variant in [null, 5, "advanced", [], true, 1.5]:
		_expect("junk %s" % str(junk), func(f: Dictionary) -> void: f["runs/run.json"]["advanced"] = junk, "advanced")
	for key: String in ["level", "window_s", "slack_s", "min_waves", "strength_pct", "start_gold"]:
		_expect("missing " + key, func(f: Dictionary) -> void: _block(f).erase(key), "advanced.%s" % key)
	_expect("an extra key", func(f: Dictionary) -> void: _block(f)["bonus"] = 1, "advanced")


func test_every_number_has_far_limits() -> void:
	var cases: Array = [
		["window_s", 59], ["window_s", 86401], ["window_s", -1], ["window_s", 3600.5], ["window_s", "3600"],
		["slack_s", -1], ["slack_s", 3601], ["slack_s", null],
		["min_waves", -1], ["min_waves", 19], ["min_waves", 2.5],
		["strength_pct", 99], ["strength_pct", 1001], ["strength_pct", 0],
		["start_gold", -10], ["start_gold", 100010], ["start_gold", 455], ["start_gold", 1e30],
		["level", 5], ["level", ""], ["level", "r9 l6"], ["level", null], ["level", "R9"],
	]
	for item: Array in cases:
		var key: String = item[0]
		var value: Variant = item[1]
		_expect("%s %s" % [key, str(value)], func(f: Dictionary) -> void: _block(f)[key] = value, "advanced.%s" % key)


func test_the_limits_themselves_pass() -> void:
	for pair: Array in [["window_s", 60], ["window_s", 86400], ["slack_s", 0], ["slack_s", 3600], ["min_waves", 0], ["min_waves", 18],
			["strength_pct", 100], ["start_gold", 0], ["start_gold", 100000]]:
		var files: Dictionary = Ax.files()
		_block(files)[pair[0]] = pair[1]
		assert_eq(RunData.check(files, catalog), PackedStringArray(), "%s %d" % [pair[0], pair[1]])


func test_a_wave_may_not_pass_1000_after_the_scaling() -> void:
	# Wave 17 is 100 + 10 * 16 = 260 in the fixtures. 260 * 3.84 is 998, and 3.85 is 1001.
	var files: Dictionary = Ax.files()
	_block(files)["strength_pct"] = 384
	assert_eq(RunData.check(files, catalog), PackedStringArray(), "998 passes")
	_expect("wave 17 over", func(f: Dictionary) -> void: _block(f)["strength_pct"] = 385, "wave 17")
	_expect("a boss wave over", func(f: Dictionary) -> void:
		for item: Dictionary in f["segments/packs.json"]["packs"]:
			if item["id"] == "band6_pack5":
				item["waves"][2]["strength"] = 700
		, "band6_pack5")


func test_a_run_with_the_block_holds_only_towers_of_6_tiers() -> void:
	var short: Catalog = Ax.catalog(func(all: Dictionary) -> void:
		for tower: Dictionary in all["towers"]["towers"]:
			if tower["id"] == "sling_post":
				for spec: Dictionary in tower["specs"]:
					spec.erase("high_tiers")
	)
	_expect("the start tower has 3 tiers", func(f: Dictionary) -> void: pass, "sling_post must have 6 tiers", short)
	var plain: Dictionary = Ax.files(false)
	assert_eq(RunData.check(plain, short), PackedStringArray(), "without the block, 3 tiers are fine")
	var card_tower: Catalog = Ax.catalog(func(all: Dictionary) -> void:
		for tower: Dictionary in all["towers"]["towers"]:
			if tower["id"] == "firefly_jar":
				for spec: Dictionary in tower["specs"]:
					spec.erase("high_tiers")
	)
	_expect("a tower card's tower has 3 tiers", func(f: Dictionary) -> void: pass, "firefly_jar must have 6 tiers", card_tower)


func test_a_tower_without_health_is_refused_when_towers_have_health() -> void:
	if not Ax.has_health():
		return
	var bare: Catalog = Ax.catalog(func(all: Dictionary) -> void:
		for tower: Dictionary in all["towers"]["towers"]:
			if tower["id"] == "sling_post":
				for block: Dictionary in tower["tiers"]:
					block.erase("health")
				for spec: Dictionary in tower["specs"]:
					spec.erase("health")
					for high: Dictionary in spec["high_tiers"]:
						high.erase("health")
	)
	_expect("no health", func(f: Dictionary) -> void: pass, "sling_post has no health", bare)


func test_content_and_packs_that_hurt_towers_are_worked_out() -> void:
	if not Ax.has_attack():
		return
	assert_true(data.content_hurts_towers(catalog, 5), "the Gnawler is tier 5")
	assert_false(data.content_hurts_towers(catalog, 4))
	assert_false(data.content_hurts_towers(catalog, 0))
	assert_true(data.pack_hurts(&"band3_gnawler"))
	assert_true(data.pack_hurts(&"band2_gnawler"))
	assert_false(data.pack_hurts(&"band3_pack0"))
	assert_false(data.pack_hurts(&"nothing"))
	assert_true(data.pack_hurts(&"band6_pack0") == false)


func test_a_creature_of_tiers_0_to_4_that_hurts_towers_is_refused() -> void:
	if not Ax.has_attack():
		return
	for id: String in ["scamp", "mossbud", "burrowbelly", "blinker", "glimmertoad"]:
		var cat: Catalog = Ax.catalog(func(all: Dictionary) -> void:
			for item: Dictionary in all["enemies"]["enemies"]:
				if item["id"] == id:
					item["tower_attack"] = {"damage": 5, "reach": 100, "every_ms": 1000, "pick": "nearest"}
		)
		_expect("%s hurts towers" % id, func(f: Dictionary) -> void: pass, "%s hurts towers" % id, cat)


func test_a_creature_that_summons_a_hurting_one_is_of_a_tier_that_may_not() -> void:
	if not Ax.has_attack():
		return
	# Burrowbelly (tier 1) summons the Mistwisp. Making the Mistwisp hurt makes both refused.
	var cat: Catalog = Ax.catalog(func(all: Dictionary) -> void:
		for item: Dictionary in all["enemies"]["enemies"]:
			if item["id"] == "mistwisp":
				item["tower_attack"] = {"damage": 5, "reach": 100, "every_ms": 1000, "pick": "nearest"}
	)
	_expect("a tier 1 summoner", func(f: Dictionary) -> void: pass, "burrowbelly hurts towers", cat)


func test_tier_5_needs_a_band_3_pack_that_hurts_towers() -> void:
	if not Ax.has_attack():
		return
	_expect("no such pack", func(f: Dictionary) -> void:
		var packs: Array = f["segments/packs.json"]["packs"]
		for item: Dictionary in packs.duplicate():
			if item["id"] == "band3_gnawler":
				packs.erase(item)
		, "needs a band 3 pack that hurts towers")


func test_scaled_strength_rounds_half_up() -> void:
	assert_eq(RunData.scaled_strength(100, 150), 150)
	assert_eq(RunData.scaled_strength(110, 150), 165)
	assert_eq(RunData.scaled_strength(105, 150), 158, "157.5 rounds up")
	assert_eq(RunData.scaled_strength(50, 100), 50)
	assert_eq(RunData.scaled_strength(333, 101), 336, "336.33 rounds down")
	assert_eq(RunData.scaled_strength(1000, 1000), 10000)


func test_run_tier_takes_the_players_tier_within_what_the_run_may_use() -> void:
	assert_eq(data.run_tier(0, false), 0)
	assert_eq(data.run_tier(3, false), 3)
	assert_eq(data.run_tier(5, false), 4, "a normal run stops at NORMAL_TIERS")
	assert_eq(data.run_tier(12, false), 4)
	assert_eq(data.run_tier(5, true), 5, "an Advanced run takes the whole tier")
	assert_eq(data.run_tier(12, true), 5, "up to the tiers run.json lists")
	assert_eq(data.run_tier(-3, true), 0)
	assert_eq(data.run_tier(-3, false), 0)


func test_the_pool_adds_the_tier_5_cards_only_from_tier_5() -> void:
	assert_false(Ax.pool(data, 4).has(&"tower_firefly_jar"))
	assert_false(Ax.pool(data, 4).has(&"more_fireflies"))
	assert_true(Ax.pool(data, 5).has(&"tower_firefly_jar"))
	assert_true(Ax.pool(data, 5).has(&"more_fireflies"))
	var normal: Array[StringName] = Ax.pool(data, data.run_tier(12, false))
	assert_false(normal.has(&"tower_firefly_jar"), "what a normal run of a finished player gets")
	assert_eq(data.card(&"tower_firefly_jar")["tier"], 5)


# the level

func test_the_advanced_level_has_top_tier_6_gold_and_scaled_waves() -> void:
	for run_seed: int in [1, 2, 3, 77, 20261023]:
		var plain: LevelData = MapAssembler.assemble(run_seed, data, catalog, 5)
		var big: LevelData = MapAssembler.assemble(run_seed, data, catalog, 5, true)
		assert_not_null(plain)
		assert_not_null(big)
		assert_eq(big.top_tier, 6)
		assert_eq(plain.top_tier, 3)
		assert_eq(big.start_gold, 450)
		assert_eq(plain.start_gold, 300)
		assert_eq(big.strength, 150)
		assert_eq(big.grid, plain.grid, "the same map")
		assert_eq(big.waves.size(), 18)
		for w: int in 18:
			assert_eq(big.waves[w].strength, RunData.scaled_strength(plain.waves[w].strength, 150), "wave %d" % (w + 1))
		assert_eq(big.waves[0].strength, 150, "wave 1")
		assert_eq(big.waves[16].strength, 390, "wave 17")
		var as_data: Dictionary = big.to_data()
		assert_eq(as_data["top_tier"], 6)
		assert_eq(as_data.has("tower_damage"), Ax.has_attack(), "the Gnawler of tier 5 hurts towers")
		assert_eq(plain.to_data().has("tower_damage"), false, "a normal run never has it")
		var lower: LevelData = MapAssembler.assemble(run_seed, data, catalog, 4, true)
		assert_false(lower.to_data().has("tower_damage"), "no creature of tiers 0 to 4 hurts towers")


func test_the_boss_wave_is_scaled_too() -> void:
	var plain: LevelData = MapAssembler.assemble(4, data, catalog, 5)
	var big: LevelData = MapAssembler.assemble(4, data, catalog, 5, true)
	var boss_strength: int = plain.waves[17].strength
	assert_true(boss_strength >= 150)
	assert_eq(big.waves[17].strength, (boss_strength * 3 + 1) / 2)


func test_the_same_seed_gives_the_same_advanced_level() -> void:
	for run_seed: int in [1, 9, 123456]:
		var a: LevelData = MapAssembler.assemble(run_seed, data, catalog, 5, true)
		var b: LevelData = MapAssembler.assemble(run_seed, Ax.run_data(), Ax.catalog(), 5, true)
		assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))


func test_a_normal_level_is_the_same_with_or_without_the_block() -> void:
	var plain: RunData = Ax.run_data(false)
	for tier: int in 5:
		for run_seed: int in range(1, 31):
			var a: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier)
			var b: LevelData = MapAssembler.assemble(run_seed, plain, catalog, tier)
			assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()), "seed %d tier %d" % [run_seed, tier])
			assert_eq(a.top_tier, 3)
			assert_eq(a.start_gold, 300)


func test_the_plan_of_an_advanced_run_below_tier_5_is_the_normal_plan() -> void:
	for tier: int in range(0, 5):
		for run_seed: int in range(1, 41):
			assert_eq(MapAssembler.plan(run_seed, data, tier, true), MapAssembler.plan(run_seed, data, tier), "seed %d tier %d" % [run_seed, tier])


func test_content_of_tier_5_reaches_the_advanced_run() -> void:
	var boss_seen: bool = false
	var creature_seen: bool = false
	for run_seed: int in range(1, 80):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 5, true)
		boss_seen = boss_seen or plan["boss"] == &"rumblefoot"
		creature_seen = creature_seen or (plan["packs"] as Array).has(&"band2_gnawler")
		var four: Dictionary = MapAssembler.plan(run_seed, data, 4, true)
		assert_ne(four["boss"], &"rumblefoot", "tier 4 has no tier 5 boss")
		assert_false((four["packs"] as Array).has(&"band2_gnawler"))
	assert_true(boss_seen)
	assert_true(creature_seen)


func test_an_advanced_run_of_tier_5_draws_its_band_3_pack_among_those_that_hurt_towers() -> void:
	if not Ax.has_attack():
		return
	var changed: int = 0
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 5, true)
		var packs: Array = plan["packs"]
		assert_true(data.pack_hurts(packs[2]), "seed %d: band 3 pack %s hurts" % [run_seed, packs[2]])
		var normal: Dictionary = MapAssembler.plan(run_seed, data, 5)
		for band: int in 6:
			if band != 2:
				assert_eq(packs[band], (normal["packs"] as Array)[band], "seed %d band %d is the normal pick" % [run_seed, band + 1])
		if packs[2] != (normal["packs"] as Array)[2]:
			changed += 1
		for key: String in ["boss", "top", "middle", "bottom"]:
			assert_eq(plan[key], normal[key])
		assert_eq(MapAssembler.plan(run_seed, data, 5, true), plan, "the same seed, the same plan")
	assert_true(changed > 0, "some seeds would have drawn a harmless pack")
	var plain_picks: bool = false
	for run_seed: int in range(1, 61):
		if not data.pack_hurts((MapAssembler.plan(run_seed, data, 5)["packs"] as Array)[2]):
			plain_picks = true
	assert_true(plain_picks, "a normal run is not held to it")


func test_with_no_band_3_pack_that_hurts_the_draw_is_left_alone() -> void:
	# Packs that hurt are made to look harmless, as a data set without any would.
	for id: StringName in [&"band3_gnawler"]:
		data._hurting_packs[id] = false
	for run_seed: int in range(1, 31):
		assert_eq(MapAssembler.plan(run_seed, data, 5, true), MapAssembler.plan(run_seed, data, 5))


# the session

func test_an_advanced_session_starts_with_tier_6_towers_and_more_gold() -> void:
	var s: RunSession = _session(3)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 5)
	assert_false(s.daily)
	assert_eq(s.battle.level.top_tier, 6)
	assert_eq(s.battle.gold, 450)
	var relaxed: RunSession = _session(3, true)
	assert_eq(relaxed.battle.gold, 680, "450 times 1.5, rounded up to 10")
	assert_true(relaxed.battle.relaxed)
	assert_eq(_session(3, false, 0).tier, 0, "an Advanced run may take the player's low tier too")
	assert_eq(_session(3, false, 0).battle.level.top_tier, 6)


func test_a_normal_session_is_unchanged_by_the_block() -> void:
	var s: RunSession = RunSession.start(3, "", false, Ax.pool(data, 4), data, catalog, 4)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_eq(s.battle.gold, 300)
	assert_false(s.to_data().has("advanced"), "a normal run writes no key")


func test_what_an_advanced_run_may_not_be() -> void:
	var pool5: Array[StringName] = Ax.pool(data, 5)
	assert_null(RunSession.start(DAY_SEED, DAY, false, pool5, data, catalog, 5, true), "never a daily")
	assert_null(RunSession.start(DAY_SEED, DAY, false, Ax.pool(data, 4), data, catalog, 4, true), "never a daily at tier 4 either")
	assert_null(RunSession.start(3, "", false, pool5, data, catalog, 6, true), "a tier beyond run.json")
	assert_null(RunSession.start(3, "", false, pool5, data, catalog, -1, true), "a negative tier")
	assert_null(RunSession.start(3, "", false, pool5, null, catalog, 5, true), "no data")
	assert_null(RunSession.start(-1, "", false, pool5, data, catalog, 5, true), "a seed out of range")
	var low: Array[StringName] = Ax.pool(data, 4)
	assert_not_null(RunSession.start(3, "", false, low, data, catalog, 5, true), "a pool below the tier is fine")


func test_a_normal_run_or_daily_never_goes_above_the_normal_tiers() -> void:
	var pool5: Array[StringName] = Ax.pool(data, 5)
	assert_null(RunSession.start(3, "", false, pool5, data, catalog, 5), "a normal run at tier 5")
	assert_null(RunSession.start(DAY_SEED, DAY, false, data.card_ids(5), data, catalog, 5), "a daily at tier 5")
	assert_not_null(RunSession.start(DAY_SEED, DAY, false, data.card_ids(4), data, catalog, 4), "a daily at tier 4")
	assert_not_null(RunSession.start(3, "", false, Ax.pool(data, 4), data, catalog, 4), "a normal run at tier 4")


func test_an_advanced_run_can_take_a_tier_5_tower_card() -> void:
	var found: bool = false
	for run_seed: int in range(1, 40):
		var s: RunSession = _session(run_seed)
		s.picks = []
		s.battle.waves_started = 1
		if s.offers().has(&"tower_firefly_jar"):
			found = true
			assert_eq(s.pick(&"tower_firefly_jar"), Battle.DONE)
			assert_true(s.battle.level.top_tier == 6 and s.battle.catalog.has_tower(&"firefly_jar"))
			break
	assert_true(found, "the Firefly Jar is offered to an Advanced run at tier 5")


func test_an_advanced_run_plays_to_its_end_and_reaches_tier_6() -> void:
	var s: RunSession = _session(5)
	var p: RefCounted = Player.new(11, 0, true)
	p.rich = true
	assert_true(p.play(s), "the run ends")
	assert_true(s.battle.phase == Battle.Phase.WON or s.battle.phase == Battle.Phase.LOST)
	var top: int = 0
	for cell: Vector2i in s.battle.level.spots:
		var tower: TowerState = s.battle.tower_at(cell)
		if tower != null:
			top = maxi(top, tower.tier)
	assert_true(top >= 4, "towers go above tier 3 (the highest was %d)" % top)


func test_the_same_advanced_run_played_twice_ends_the_same() -> void:
	var prints: Array[String] = []
	for attempt: int in 2:
		var s: RunSession = _session(8)
		var p: RefCounted = Player.new(21, 0, true)
		p.rich = true
		assert_true(p.play(s))
		prints.append(Player.fingerprint(s))
	assert_eq(prints[0], prints[1])


func test_a_run_counts_for_the_offer_by_its_cleared_waves() -> void:
	var s: RunSession = _session(5)
	assert_false(s.counts_for_offer(), "wave 0")
	var p: RefCounted = Player.new(3, 0, true)
	p.rich = true
	var guard: int = 0
	while s.result()["waves"] < 3 and guard < 100000 and p.advance(s):
		guard += 1
	assert_true(s.result()["waves"] >= 3)
	assert_true(s.counts_for_offer(), "3 waves cleared")
	var normal: RunSession = RunSession.start(5, "", false, Ax.pool(data, 4), data, catalog, 4)
	var q: RefCounted = Player.new(3, 0, true)
	q.rich = true
	guard = 0
	while normal.result()["waves"] < 3 and guard < 100000 and q.advance(normal):
		guard += 1
	assert_true(normal.counts_for_offer(), "a normal run counts too")
	var daily: RunSession = RunSession.start(DAY_SEED, DAY, false, data.card_ids(4), data, catalog, 4)
	var r: RefCounted = Player.new(3, 0, true)
	r.rich = true
	guard = 0
	while daily.result()["waves"] < 3 and guard < 100000 and r.advance(daily):
		guard += 1
	assert_false(daily.counts_for_offer(), "the daily never does")
	var plain: RunData = Ax.run_data(false)
	var none: RunSession = RunSession.start(5, "", false, Ax.pool(plain, 4), plain, catalog, 4)
	none.battle.waves_started = 5
	assert_false(none.counts_for_offer(), "no block, no offer")


# saves

func _saved(s: RunSession) -> Array:
	return [JSON.parse_string(JSON.stringify(s.to_data())), JSON.parse_string(JSON.stringify(s.battle.to_data()))]


func _load(pair: Array, run_data: RunData = null) -> RunSession:
	var loaded: Battle = Battle.from_data(pair[1], catalog)
	assert_not_null(loaded, "the battle loads")
	if loaded == null:
		return null
	return RunSession.from_data(pair[0], loaded, run_data if run_data != null else data)


## An Advanced run played to the draft after wave 3.
func _midway(run_seed: int = 6) -> RunSession:
	var s: RunSession = _session(run_seed)
	var p: RefCounted = Player.new(5, 0, true)
	p.rich = true
	var guard: int = 0
	while not (s.draft_open() and s.battle.waves_started == 3) and guard < 100000 and p.advance(s):
		guard += 1
	assert_true(s.draft_open() and s.battle.waves_started == 3)
	return s


func test_an_advanced_save_writes_the_key_and_loads_back() -> void:
	var s: RunSession = _midway()
	var pair: Array = _saved(s)
	assert_eq((pair[0] as Dictionary)["advanced"], true)
	assert_eq((pair[0] as Dictionary)["tier"], 5)
	var back: RunSession = _load(pair)
	assert_not_null(back)
	assert_true(back.advanced)
	assert_eq(back.tier, 5)
	assert_eq(back.to_data(), s.to_data())
	assert_eq(back.picks, s.picks)
	assert_eq(back.battle.level.top_tier, 6)


func test_a_resumed_advanced_run_plays_on_equal_to_an_uninterrupted_one() -> void:
	var s: RunSession = _midway()
	var back: RunSession = _load(_saved(s))
	var p: RefCounted = Player.new(17, 0, true)
	p.rich = true
	var q: RefCounted = p.fork()
	assert_true(p.play(s))
	assert_true(q.play(back))
	assert_eq(Player.fingerprint(back), Player.fingerprint(s))


func test_an_old_run_save_loads_as_a_normal_run() -> void:
	var s: RunSession = RunSession.start(6, "", false, Ax.pool(data, 0), data, catalog, 0)
	var pair: Array = _saved(s)
	(pair[0] as Dictionary).erase("tier")
	var back: RunSession = _load(pair)
	assert_not_null(back)
	assert_false(back.advanced)
	assert_eq(back.tier, 0)
	var with_false: Array = _saved(s)
	(with_false[0] as Dictionary)["advanced"] = false
	assert_not_null(_load(with_false), "an explicit false is a normal run")
	assert_false(_load(with_false).advanced)


func test_the_advanced_key_must_be_a_bool() -> void:
	for junk: Variant in [1, 0, "true", null, [], {}, 1.0]:
		var pair: Array = _saved(_midway())
		(pair[0] as Dictionary)["advanced"] = junk
		assert_null(_load(pair), "advanced %s" % str(junk))


func test_the_save_is_tied_to_its_top_tier() -> void:
	var advanced: Array = _saved(_midway())
	(advanced[0] as Dictionary).erase("advanced")
	assert_null(_load(advanced), "a top tier 6 level is no normal run")
	var normal_session: RunSession = RunSession.start(6, "", false, Ax.pool(data, 4), data, catalog, 4)
	var normal: Array = _saved(normal_session)
	(normal[0] as Dictionary)["advanced"] = true
	assert_null(_load(normal), "a top tier 3 level is no Advanced run")
	var changed: Array = _saved(_midway())
	(changed[1] as Dictionary)["level"]["top_tier"] = 5
	assert_null(_load(changed), "an Advanced run's top tier is 6")


func test_an_advanced_save_is_refused_without_the_block_or_with_a_day() -> void:
	var plain: RunData = Ax.run_data(false)
	assert_null(_load(_saved(_midway()), plain), "this build has no Advanced run")
	var pair: Array = _saved(_midway())
	(pair[0] as Dictionary)["day"] = DAY
	(pair[0] as Dictionary)["seed"] = DAY_SEED
	assert_null(_load(pair), "never a daily")


func test_a_normal_save_cannot_claim_a_tier_above_the_normal_tiers() -> void:
	var s: RunSession = RunSession.start(6, "", false, Ax.pool(data, 4), data, catalog, 4)
	var pair: Array = _saved(s)
	(pair[0] as Dictionary)["tier"] = 5
	assert_null(_load(pair), "tier 5 is the Advanced run's")
	var daily: RunSession = RunSession.start(DAY_SEED, DAY, false, data.card_ids(4), data, catalog, 4)
	var daily_pair: Array = _saved(daily)
	(daily_pair[0] as Dictionary)["tier"] = 5
	assert_null(_load(daily_pair), "nor a daily's")
	var ok: Array = _saved(s)
	assert_not_null(_load(ok), "tier 4 is fine")


func test_a_normal_save_with_tower_damage_is_refused() -> void:
	var s: RunSession = RunSession.start(6, "", false, Ax.pool(data, 4), data, catalog, 4)
	var pair: Array = _saved(s)
	(pair[1] as Dictionary)["level"]["tower_damage"] = true
	var loaded: Battle = Battle.from_data(pair[1], catalog)
	if loaded == null:
		# This build's battle does not read the key yet, so no normal run can hold it either.
		return
	assert_null(RunSession.from_data(pair[0], loaded, data), "a normal run has no tower damage")
