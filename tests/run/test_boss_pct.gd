# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## run.json's optional `advanced.boss_pct` (docs/ARCHITECTURE.md 15.24): a boss id to a percent
## from 100 to 1000 that scales an Advanced run's boss wave after strength_pct. Read only by an
## Advanced run. These tests read the real files and put the map into a copy of run.json in
## memory, so they hold whatever numbers the real block has.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const BOSS: StringName = &"rumblefoot"
const TIER: int = 7
## The numbers the tests fix in their copy of the files, so a retune of the real ones changes nothing
## here: strength_pct, and the strength of every Rumblefoot boss wave. 105 times 150 percent is 157.5,
## which rounds up, so the rounding shows.
const FIXED_PCT: int = 150
const FIXED_BOSS_STRENGTH: int = 105

var catalog: Catalog = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()


## A copy of the real files whose advanced block holds this boss_pct (null: no key at all).
func _with(map: Variant) -> Dictionary:
	var out: Dictionary = files.duplicate(true)
	var block: Dictionary = out["runs/run.json"]["advanced"]
	block["strength_pct"] = FIXED_PCT
	block.erase("strength_pct_by_tier") # these tests fix one percent for every tier
	for pack: Dictionary in out["segments/packs.json"]["packs"]:
		if pack["band"] == 6 and pack["boss"] == String(BOSS):
			pack["waves"][2]["strength"] = FIXED_BOSS_STRENGTH
	if map == null:
		block.erase("boss_pct")
	else:
		block["boss_pct"] = map
	return out


func _data(map: Variant) -> RunData:
	var data: RunData = RunData.from_data(_with(map), catalog)
	assert_not_null(data, "the data loads")
	return data


func _pool(data: RunData, tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


## The first seed whose Advanced run of TIER meets BOSS.
func _seed_with(data: RunData, boss: StringName, same: bool) -> int:
	for run_seed: int in range(1, 400):
		if (MapAssembler.plan(run_seed, data, TIER, true)["boss"] == boss) == same:
			return run_seed
	fail("no seed found")
	return 1


func _strength(level: LevelData) -> int:
	return level.waves[17].strength


func _problems(map: Variant) -> String:
	return "\n".join(RunData.check(_with(map), catalog))


# the check

func test_the_real_boss_is_in_a_tier() -> void:
	var data: RunData = _data(null)
	var listed: bool = false
	for item: Dictionary in data.tiers:
		listed = listed or (item["bosses"] as Array).has(BOSS)
	assert_true(listed, "the tests use a boss of a tier")
	assert_true(catalog.enemy(BOSS).boss)


func test_no_key_an_empty_map_and_good_maps_pass() -> void:
	assert_eq(RunData.check(_with(null), catalog), PackedStringArray())
	assert_eq(RunData.check(_with({}), catalog), PackedStringArray())
	assert_eq(_data(null).boss_pct, {})
	assert_eq(_data({}).boss_pct, {})
	assert_eq(_data({"rumblefoot": 100}).boss_pct, {BOSS: 100})
	assert_eq(_data({"rumblefoot": 1000}).boss_pct, {BOSS: 1000})
	assert_eq(_data({"rumblefoot": 250.0}).boss_pct, {BOSS: 250}, "a whole JSON number is fine")
	var every: Dictionary = {}
	var data: RunData = _data(null)
	for id: StringName in data.boss_ids(RunData.MAX_TIERS):
		every[String(id)] = 150
	assert_true(every.size() > data.tiers.size(), "the bosses of tier 0 are in it too")
	assert_eq(RunData.check(_with(every), catalog), PackedStringArray(), "one entry for each boss that leads a band 6 pack")
	assert_eq(_data(every).boss_pct.size(), every.size())


func test_the_advanced_dictionary_keeps_its_shape() -> void:
	var plain: RunData = _data(null)
	var with_map: RunData = _data({"rumblefoot": 300})
	assert_eq(with_map.advanced, plain.advanced, "boss_pct is not part of the plain block")
	assert_false(with_map.advanced.has("boss_pct"))


func test_bad_maps_are_refused() -> void:
	var data: RunData = _data(null)
	var creature_of_a_tier: String = String((data.tiers[6]["creatures"] as Array)[0])
	var cases: Array = [
		["an unknown id", {"no_such_boss": 150}],
		["a creature, not a boss", {"scamp": 150}],
		["a creature of a tier, not a boss", {creature_of_a_tier: 150}],
		["a bad id", {"Rumblefoot": 150}],
		["an empty key", {"": 150}],
		["99", {"rumblefoot": 99}],
		["0", {"rumblefoot": 0}],
		["-150", {"rumblefoot": -150}],
		["1001", {"rumblefoot": 1001}],
		["a float", {"rumblefoot": 150.5}],
		["a string", {"rumblefoot": "150"}],
		["null", {"rumblefoot": null}],
		["true", {"rumblefoot": true}],
		["a nested object", {"rumblefoot": {"pct": 150}}],
		["a nested array", {"rumblefoot": [150]}],
		["a huge number", {"rumblefoot": 1e30}],
		["one good and one bad", {"rumblefoot": 150, "no_such_boss": 150}],
		["one good and one 1001", {"rumblefoot": 150, "kettlehump": 1001}],
		["an array", [150]],
		["a number", 150],
		["a string map", "rumblefoot"],
		["true as the map", true],
	]
	for item: Array in cases:
		var map: Variant = item[1]
		var found: PackedStringArray = RunData.check(_with(map), catalog)
		assert_true(found.size() > 0, "%s: no problem found" % item[0])
		if found.size() > 0:
			assert_true("\n".join(found).contains("advanced.boss_pct"), "%s: expected advanced.boss_pct in:\n%s" % [item[0], "\n".join(found)])
		assert_null(RunData.from_data(_with(map), catalog), "%s: from_data must refuse" % item[0])


func test_a_boss_of_tier_0_is_taken_when_a_band_6_pack_names_it() -> void:
	var data: RunData = _data(null)
	var tier_zero: Array[StringName] = []
	for id: StringName in data.boss_ids(0):
		tier_zero.append(id)
	assert_true(tier_zero.size() >= 4, "regions 1 to 4 have bosses at tier 0")
	for id: StringName in tier_zero:
		assert_true(catalog.enemy(id).boss)
		assert_eq(RunData.check(_with({String(id): 130}), catalog), PackedStringArray(), String(id))
		assert_eq(_data({String(id): 130}).boss_pct, {id: 130}, String(id))


## A copy of the files where no band 6 pack names this boss: those packs are removed.
func _without_band_6_pack_of(boss: StringName) -> Dictionary:
	var out: Dictionary = _with({String(boss): 150})
	var kept: Array = []
	for pack: Dictionary in out["segments/packs.json"]["packs"]:
		if not (pack["band"] == 6 and pack["boss"] == String(boss)):
			kept.append(pack)
	assert_true(kept.size() < (out["segments/packs.json"]["packs"] as Array).size(), "a band 6 pack was removed")
	out["segments/packs.json"]["packs"] = kept
	return out


func test_a_boss_with_no_band_6_pack_is_refused() -> void:
	var other: Dictionary = _without_band_6_pack_of(&"kettlehump")
	other["runs/run.json"]["advanced"]["boss_pct"] = {"kettlehump": 150}
	var found: String = "
".join(RunData.check(other, catalog))
	assert_true(found.contains("advanced.boss_pct.kettlehump: names no boss of a band 6 pack"), found)
	assert_null(RunData.from_data(other, catalog))
	# The same copy without the key does not name it.
	other["runs/run.json"]["advanced"]["boss_pct"] = {}
	assert_false("
".join(RunData.check(other, catalog)).contains("advanced.boss_pct"))


func test_a_creature_that_is_no_boss_is_refused_whatever_the_packs() -> void:
	for id: String in ["scamp", "pip", "gleamer"]:
		var found: String = _problems({id: 150})
		assert_true(found.contains("advanced.boss_pct.%s: names no boss of a band 6 pack" % id), found)


func test_a_null_map_is_refused() -> void:
	var out: Dictionary = files.duplicate(true)
	out["runs/run.json"]["advanced"]["boss_pct"] = null
	var found: String = "\n".join(RunData.check(out, catalog))
	assert_true(found.contains("advanced.boss_pct: must be an object"), found)
	assert_null(RunData.from_data(out, catalog))


func test_the_message_names_the_problem() -> void:
	assert_true(_problems({"no_such_boss": 150}).contains("advanced.boss_pct.no_such_boss: names no boss of a band 6 pack"))
	assert_true(_problems({"rumblefoot": 99}).contains("advanced.boss_pct.rumblefoot: must be 100 to 1000"))
	assert_true(_problems({"rumblefoot": 150.5}).contains("advanced.boss_pct.rumblefoot: must be a whole number"))
	assert_true(_problems([1]).contains("advanced.boss_pct: must be an object"))


func test_the_block_still_refuses_unknown_keys() -> void:
	var out: Dictionary = _with({})
	out["runs/run.json"]["advanced"]["bonus"] = 1
	assert_true("\n".join(RunData.check(out, catalog)).contains("unknown key bonus"))
	var missing: Dictionary = _with({"rumblefoot": 150})
	missing["runs/run.json"]["advanced"].erase("strength_pct")
	assert_true("\n".join(RunData.check(missing, catalog)).contains("advanced.strength_pct: is missing"))


func test_the_percent_applies_in_the_arithmetic_with_rounding_and_the_ceiling() -> void:
	var data: RunData = _data({"rumblefoot": 125})
	var pct: int = int(data.advanced["strength_pct"])
	assert_eq(data.advanced_boss_strength(300, BOSS), RunData.scaled_strength(RunData.scaled_strength(300, pct), 125))
	assert_eq(data.advanced_boss_strength(300, &"kettlehump"), RunData.scaled_strength(300, pct), "a boss with no entry")
	var big: RunData = _data({"rumblefoot": 1000})
	assert_eq(big.advanced_boss_strength(1000, BOSS), RunData.STRENGTH_CEILING, "capped")
	assert_eq(big.advanced_boss_strength(10, BOSS), RunData.scaled_strength(RunData.scaled_strength(10, pct), 1000))
	var same: RunData = _data({"rumblefoot": 100})
	assert_eq(same.advanced_boss_strength(333, BOSS), RunData.scaled_strength(333, pct), "100 changes nothing")


# the level

func test_only_the_boss_wave_of_that_boss_changes_in_an_advanced_run() -> void:
	var plain: RunData = _data(null)
	var scaled: RunData = _data({"rumblefoot": 200})
	var checked: int = 0
	for run_seed: int in range(1, 60):
		var a: LevelData = MapAssembler.assemble(run_seed, plain, catalog, TIER, true)
		var b: LevelData = MapAssembler.assemble(run_seed, scaled, catalog, TIER, true)
		assert_not_null(a)
		assert_not_null(b)
		var boss: StringName = MapAssembler.plan(run_seed, plain, TIER, true)["boss"]
		var want: Dictionary = a.to_data()
		if boss == BOSS:
			checked += 1
			assert_eq(_strength(b), mini(RunData.scaled_strength(_strength(a), 200), RunData.STRENGTH_CEILING), "seed %d" % run_seed)
			assert_ne(_strength(b), _strength(a), "seed %d: the boss wave moved" % run_seed)
			(want["waves"] as Array)[17]["strength"] = _strength(b)
		assert_eq(JSON.stringify(b.to_data()), JSON.stringify(want), "seed %d: nothing else changes" % run_seed)
	assert_true(checked > 0, "some seeds meet the boss")


func test_the_boss_wave_strength_is_the_pack_strength_times_both_percents() -> void:
	var data: RunData = _data({"rumblefoot": 175})
	var run_seed: int = _seed_with(data, BOSS, true)
	var raw: LevelData = MapAssembler.assemble(run_seed, data, catalog, TIER, false)
	var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, TIER, true)
	assert_eq(_strength(raw), FIXED_BOSS_STRENGTH)
	assert_eq(RunData.scaled_strength(FIXED_BOSS_STRENGTH, FIXED_PCT), 158, "157.5 rounds up")
	assert_eq(_strength(level), 277, "158 times 175 percent is 276.5, rounded up")


func test_a_boss_pct_at_100_changes_nothing() -> void:
	var plain: RunData = _data(null)
	var same: RunData = _data({"rumblefoot": 100})
	for run_seed: int in range(1, 40):
		var a: LevelData = MapAssembler.assemble(run_seed, plain, catalog, TIER, true)
		var b: LevelData = MapAssembler.assemble(run_seed, same, catalog, TIER, true)
		assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()), "seed %d" % run_seed)


func test_the_result_is_capped_at_the_ceiling() -> void:
	var plain: RunData = _data(null)
	var huge: RunData = _data({"rumblefoot": 1000})
	var run_seed: int = _seed_with(plain, BOSS, true)
	var a: LevelData = MapAssembler.assemble(run_seed, plain, catalog, TIER, true)
	var b: LevelData = MapAssembler.assemble(run_seed, huge, catalog, TIER, true)
	assert_eq(_strength(a), 158, "the boss wave without an entry")
	assert_eq(_strength(b), RunData.STRENGTH_CEILING, "158 times 10 stops at the ceiling")
	assert_not_null(b, "the level is valid at the ceiling")
	for w: int in 17:
		assert_eq(b.waves[w].strength, a.waves[w].strength)


func test_another_boss_has_no_effect() -> void:
	var plain: RunData = _data(null)
	var other: RunData = _data({"kettlehump": 500})
	var run_seed: int = _seed_with(plain, BOSS, true)
	var a: LevelData = MapAssembler.assemble(run_seed, plain, catalog, TIER, true)
	var b: LevelData = MapAssembler.assemble(run_seed, other, catalog, TIER, true)
	assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))


func test_a_normal_run_and_the_daily_never_read_it() -> void:
	var plain: RunData = _data(null)
	var scaled: RunData = _data({"rumblefoot": 1000, "kettlehump": 1000})
	for tier: int in range(0, RunData.NORMAL_TIERS + 1):
		for run_seed: int in range(1, 41):
			var a: LevelData = MapAssembler.assemble(run_seed, plain, catalog, tier)
			var b: LevelData = MapAssembler.assemble(run_seed, scaled, catalog, tier)
			assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()), "normal, seed %d tier %d" % [run_seed, tier])
	var day: String = "2026-10-23"
	for tier: int in [0, 4]:
		var d1: RunSession = RunSession.start(RunSeeds.daily_seed(day), day, false, plain.card_ids(tier), plain, catalog, tier)
		var d2: RunSession = RunSession.start(RunSeeds.daily_seed(day), day, false, scaled.card_ids(tier), scaled, catalog, tier)
		assert_not_null(d1)
		assert_eq(JSON.stringify(d1.battle.level.to_data()), JSON.stringify(d2.battle.level.to_data()), "daily, tier %d" % tier)
	# An assemble() call without advanced, even at a high tier, is a normal level.
	var high_a: LevelData = MapAssembler.assemble(7, plain, catalog, TIER, false)
	var high_b: LevelData = MapAssembler.assemble(7, scaled, catalog, TIER, false)
	assert_eq(JSON.stringify(high_a.to_data()), JSON.stringify(high_b.to_data()))


func test_tiers_1_to_4_and_their_dailies_match_the_golden_file_with_a_map() -> void:
	var got: Dictionary = JsonFile.read(Golden.TIER_GOLDEN_PATH, 1048576)
	assert_eq(got["status"], JsonFile.OK_STATUS)
	var golden: Dictionary = got["data"]
	var data: RunData = _data({"rumblefoot": 1000, "kettlehump": 1000})
	var now: Dictionary = Golden.compute_tiers(data, catalog)
	for tier: int in range(1, RunData.NORMAL_TIERS + 1):
		var want: Dictionary = golden[str(tier)]
		var have: Dictionary = now[str(tier)]
		assert_eq(have["card_ids"], want["card_ids"], "tier %d: the daily's cards" % tier)
		for key: String in (want["runs"] as Dictionary).keys():
			assert_eq(have["runs"][key], want["runs"][key], "tier %d, seed %s" % [tier, key])
		for day: String in (want["dailies"] as Dictionary).keys():
			assert_eq(have["dailies"][day]["hash"], want["dailies"][day]["hash"], "tier %d, level of %s" % [tier, day])


func test_the_same_seed_gives_the_same_advanced_level_with_a_map() -> void:
	for run_seed: int in [1, 9, 123456]:
		var a: LevelData = MapAssembler.assemble(run_seed, _data({"rumblefoot": 300}), catalog, TIER, true)
		var b: LevelData = MapAssembler.assemble(run_seed, _data({"rumblefoot": 300}), catalog, TIER, true)
		assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))


func test_the_session_carries_the_scaled_boss_wave() -> void:
	var data: RunData = _data({"rumblefoot": 300})
	var run_seed: int = _seed_with(data, BOSS, true)
	var s: RunSession = RunSession.start(run_seed, "", false, _pool(data, TIER), data, catalog, TIER, true)
	assert_not_null(s)
	var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, TIER, true)
	assert_eq(_strength(s.battle.level), _strength(level))
	var plain: RunData = _data(null)
	var p: RunSession = RunSession.start(run_seed, "", false, _pool(plain, TIER), plain, catalog, TIER, true)
	assert_true(_strength(s.battle.level) > _strength(p.battle.level))


# saves

func _midway(data: RunData, run_seed: int, waves: int) -> RunSession:
	var s: RunSession = RunSession.start(run_seed, "", false, _pool(data, TIER), data, catalog, TIER, true)
	assert_not_null(s)
	var p: RefCounted = Player.new(5, 0, true)
	p.rich = true
	var guard: int = 0
	while not (s.draft_open() and s.battle.waves_started == waves) and guard < 100000 and p.advance(s):
		guard += 1
	assert_true(s.draft_open() and s.battle.waves_started == waves, "seed %d reaches draft %d" % [run_seed, waves])
	return s


func _load(s: RunSession, data: RunData) -> RunSession:
	var run_part: Variant = JSON.parse_string(JSON.stringify(s.to_data()))
	var battle_part: Variant = JSON.parse_string(JSON.stringify(s.battle.to_data()))
	var loaded: Battle = Battle.from_data(battle_part, catalog)
	assert_not_null(loaded)
	return RunSession.from_data(run_part, loaded, data)


func test_a_saved_run_with_a_boss_percent_plays_on_equal() -> void:
	var data: RunData = _data({"rumblefoot": 300})
	var run_seed: int = _seed_with(data, BOSS, true)
	var s: RunSession = _midway(data, run_seed, 3)
	var back: RunSession = _load(s, data)
	assert_not_null(back)
	assert_eq(back.to_data(), s.to_data())
	assert_eq(_strength(back.battle.level), _strength(s.battle.level), "the boss wave is the same after the load")
	assert_eq(_strength(back.battle.level), _strength(MapAssembler.assemble(run_seed, data, catalog, TIER, true)))
	var p: RefCounted = Player.new(17, 0, true)
	p.rich = true
	var q: RefCounted = p.fork()
	assert_true(p.play(s))
	assert_true(q.play(back))
	assert_eq(Player.fingerprint(back), Player.fingerprint(s))


func test_a_saved_run_keeps_its_own_boss_wave_whatever_the_data_says_later() -> void:
	# The saved battle holds the level, so a later change to boss_pct never changes a run in progress.
	var before: RunData = _data({"rumblefoot": 300})
	var run_seed: int = _seed_with(before, BOSS, true)
	var s: RunSession = _midway(before, run_seed, 3)
	var after: RunData = _data({"rumblefoot": 500})
	var back: RunSession = _load(s, after)
	assert_not_null(back)
	assert_eq(_strength(back.battle.level), _strength(s.battle.level))
