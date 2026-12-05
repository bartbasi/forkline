# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## run.json's optional `advanced.strength_pct_by_tier` (docs/ARCHITECTURE.md 15.29): a tier number as
## a string to a percent from 100 to 1000, read by an Advanced run of that content tier. A tier with
## no entry uses `strength_pct`. These tests read the real files and put their own numbers into a
## copy of run.json in memory, so they hold whatever numbers the real block has.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")

const BOSS: StringName = &"rumblefoot"
## The numbers the tests fix in their copy of the files: strength_pct, and the strength of every
## Rumblefoot boss wave.
const BASE_PCT: int = 110
const FIXED_BOSS_STRENGTH: int = 105
const TIER: int = 7
const OTHER_TIER: int = 8

var catalog: Catalog = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()


## A copy of the real files whose advanced block holds BASE_PCT, no boss_pct and this
## strength_pct_by_tier (null: no key at all).
func _with(map: Variant) -> Dictionary:
	var out: Dictionary = files.duplicate(true)
	var block: Dictionary = out["runs/run.json"]["advanced"]
	block["strength_pct"] = BASE_PCT
	block.erase("boss_pct")
	for pack: Dictionary in out["segments/packs.json"]["packs"]:
		if pack["band"] == 6 and pack["boss"] == String(BOSS):
			pack["waves"][2]["strength"] = FIXED_BOSS_STRENGTH
	if map == null:
		block.erase("strength_pct_by_tier")
	else:
		block["strength_pct_by_tier"] = map
	return out


func _data(map: Variant) -> RunData:
	var data: RunData = RunData.from_data(_with(map), catalog)
	assert_not_null(data, "the data loads")
	return data


func _problems(map: Variant) -> String:
	return "\n".join(RunData.check(_with(map), catalog))


func _pool(data: RunData, tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _seed_with(data: RunData, tier: int, boss: StringName) -> int:
	for run_seed: int in range(1, 400):
		if MapAssembler.plan(run_seed, data, tier, true)["boss"] == boss:
			return run_seed
	fail("no seed found")
	return 1


# the check

func test_no_key_an_empty_map_and_good_maps_pass() -> void:
	assert_eq(RunData.check(_with(null), catalog), PackedStringArray())
	assert_eq(RunData.check(_with({}), catalog), PackedStringArray())
	assert_eq(_data(null).strength_pct_by_tier, {})
	assert_eq(_data({}).strength_pct_by_tier, {})
	assert_eq(_data({"5": 100}).strength_pct_by_tier, {5: 100})
	assert_eq(_data({"12": 130}).strength_pct_by_tier, {12: 130})
	assert_eq(RunData.check(_with({"12": 1000}), catalog).size() > 0, true, "1000 is in range, but the boss waves would pass the ceiling")
	assert_false(_problems({"12": 1000}).contains("must be"), "1000 is not a range problem")
	assert_eq(_data({"8": 120.0}).strength_pct_by_tier, {8: 120}, "a whole JSON number is fine")
	var every: Dictionary = {}
	var listed: int = _data(null).tiers.size()
	assert_true(listed > RunData.NORMAL_TIERS)
	for tier: int in range(RunData.NORMAL_TIERS + 1, listed + 1):
		every[str(tier)] = 120
	assert_eq(RunData.check(_with(every), catalog), PackedStringArray(), "an entry for every tier above 4")
	assert_eq(_data(every).strength_pct_by_tier.size(), every.size())


func test_the_advanced_dictionary_keeps_its_shape() -> void:
	var plain: RunData = _data(null)
	var with_map: RunData = _data({"7": 300})
	assert_eq(with_map.advanced, plain.advanced, "the map is not part of the plain block")
	assert_false(with_map.advanced.has("strength_pct_by_tier"))


func test_bad_maps_are_refused() -> void:
	var cases: Array = [
		["tier 4", {"4": 120}],
		["tier 1", {"1": 120}],
		["tier 0", {"0": 120}],
		["a tier past the list", {"13": 120}],
		["a far tier", {"999": 120}],
		["a negative tier", {"-5": 120}],
		["a leading zero", {"05": 120}],
		["a plus sign", {"+5": 120}],
		["a float key", {"5.0": 120}],
		["a spaced key", {" 5": 120}],
		["a word key", {"five": 120}],
		["an empty key", {"": 120}],
		["a tower id", {"firefly_jar": 120}],
		["a long key", {"00000000005": 120}],
		["99", {"5": 99}],
		["0", {"5": 0}],
		["-150", {"5": -150}],
		["1001", {"5": 1001}],
		["a float", {"5": 150.5}],
		["a string", {"5": "150"}],
		["null", {"5": null}],
		["true", {"5": true}],
		["a nested object", {"5": {"pct": 150}}],
		["a nested array", {"5": [150]}],
		["a huge number", {"5": 1e30}],
		["one good and one bad", {"5": 120, "13": 120}],
		["one good and one 1001", {"5": 120, "6": 1001}],
		["an array", [150]],
		["a number", 150],
		["a string map", "5"],
		["true as the map", true],
	]
	for item: Array in cases:
		var map: Variant = item[1]
		var found: PackedStringArray = RunData.check(_with(map), catalog)
		assert_true(found.size() > 0, "%s: no problem found" % item[0])
		if found.size() > 0:
			assert_true("\n".join(found).contains("run.json: advanced.strength_pct_by_tier"), "%s: expected the path in:\n%s" % [item[0], "\n".join(found)])
		assert_null(RunData.from_data(_with(map), catalog), "%s: from_data must refuse" % item[0])


func test_the_problem_lines() -> void:
	assert_true(_problems([1]).contains("run.json: advanced.strength_pct_by_tier: must be an object"))
	assert_true(_problems({"five": 120}).contains("run.json: advanced.strength_pct_by_tier: has a key that is not a tier number"))
	assert_true(_problems({"4": 120}).contains("run.json: advanced.strength_pct_by_tier.4: names no tier above 4 that run.json lists"))
	assert_true(_problems({"13": 120}).contains("run.json: advanced.strength_pct_by_tier.13: names no tier above 4 that run.json lists"))
	assert_true(_problems({"5": 99}).contains("run.json: advanced.strength_pct_by_tier.5: must be 100 to 1000"))
	assert_true(_problems({"5": 1001}).contains("run.json: advanced.strength_pct_by_tier.5: must be 100 to 1000"))
	assert_true(_problems({"5": 120.5}).contains("run.json: advanced.strength_pct_by_tier.5: must be a whole number"))
	var out: Dictionary = files.duplicate(true)
	out["runs/run.json"]["advanced"]["strength_pct_by_tier"] = null
	var found: String = "\n".join(RunData.check(out, catalog))
	assert_true(found.contains("run.json: advanced.strength_pct_by_tier: must be an object"), found)
	assert_null(RunData.from_data(out, catalog))


func test_the_block_still_refuses_unknown_keys() -> void:
	var out: Dictionary = _with({})
	out["runs/run.json"]["advanced"]["bonus"] = 1
	assert_true("\n".join(RunData.check(out, catalog)).contains("unknown key bonus"))


# the ceiling, per tier

## A copy of the files where every band 6 pack of a tier up to TIER_LIMIT has a boss wave of 100,
## the pack `heavy` has 500, and every band 6 pack above the limit has 900. Returns the files.
func _ceiling_files(limit: int, heavy: StringName, map: Dictionary) -> Dictionary:
	var out: Dictionary = _with(map)
	var data: RunData = _data(null)
	var tiers_of: Dictionary = {}
	for pack: Dictionary in data.packs:
		tiers_of[pack["id"]] = int(pack["tier"])
	for pack: Dictionary in out["segments/packs.json"]["packs"]:
		if pack["band"] != 6:
			continue
		var id: StringName = StringName(String(pack["id"]))
		if id == heavy:
			pack["waves"][2]["strength"] = 500
		elif int(tiers_of[id]) <= limit:
			pack["waves"][2]["strength"] = 100
		else:
			pack["waves"][2]["strength"] = 900
	return out


func _heavy_pack(limit: int) -> StringName:
	for pack: Dictionary in _data(null).packs:
		if pack["band"] == 6 and int(pack["tier"]) <= limit and (pack["waves"] as Array).size() == 3:
			return pack["id"]
	fail("no band 6 pack at tier %d" % limit)
	return &""


func test_a_boss_wave_may_not_pass_1000_at_its_tier() -> void:
	var heavy: StringName = _heavy_pack(OTHER_TIER)
	var ok: Dictionary = _ceiling_files(OTHER_TIER, heavy, {"8": 200})
	assert_eq(RunData.check(ok, catalog), PackedStringArray(), "500 times 200 percent is 1000: passes, and packs of tiers above 8 are not read at tier 8")
	var over: Dictionary = _ceiling_files(OTHER_TIER, heavy, {"8": 201})
	var found: String = "\n".join(RunData.check(over, catalog))
	assert_true(found.contains("run.json: advanced.strength_pct_by_tier.8: the boss wave of %s would be above 1000" % heavy), found)
	assert_null(RunData.from_data(over, catalog))
	# A pack of a higher tier is read at its own tier.
	var high: Dictionary = _ceiling_files(OTHER_TIER, heavy, {"12": 200})
	var high_found: String = "\n".join(RunData.check(high, catalog))
	assert_true(high_found.contains("advanced.strength_pct_by_tier.12: the boss wave of"), high_found)
	assert_false(high_found.contains("advanced.strength_pct_by_tier.8"), high_found)


func test_wave_17_may_not_pass_1000_at_its_tier() -> void:
	var data: RunData = _data(null)
	var last: int = data.strength_start + data.strength_step * 16
	var over: int = (1000 * 100) / last + 1
	assert_true(RunData.scaled_strength(last, over) > RunData.STRENGTH_CEILING)
	assert_true(over <= 1000, "the real wave 17 allows a percent in range to go over")
	var found: String = _problems({"6": over})
	assert_true(found.contains("run.json: advanced.strength_pct_by_tier.6: wave 17 would be above 1000"), found)
	assert_false(_problems({"6": over - 1}).contains("wave 17"), "one percent less: wave 17 passes")


func test_strength_pct_itself_is_still_checked_over_every_pack() -> void:
	var out: Dictionary = _with({})
	out["runs/run.json"]["advanced"]["strength_pct"] = 1000
	var found: String = "\n".join(RunData.check(out, catalog))
	assert_true(found.contains("advanced.strength_pct: "), found)


# the helper

func test_a_tier_without_an_entry_uses_strength_pct() -> void:
	var data: RunData = _data({"7": 200, "9": 130})
	assert_eq(data.advanced_strength_pct(7), 200)
	assert_eq(data.advanced_strength_pct(9), 130)
	for tier: int in [0, 1, 4, 5, 6, 8, 10, 12, 13, -1]:
		assert_eq(data.advanced_strength_pct(tier), BASE_PCT, "tier %d" % tier)
	var plain: RunData = _data(null)
	for tier: int in range(0, 13):
		assert_eq(plain.advanced_strength_pct(tier), int(plain.advanced["strength_pct"]))
	var none: Dictionary = files.duplicate(true)
	none["runs/run.json"].erase("advanced")
	var without: RunData = RunData.from_data(none, catalog)
	assert_not_null(without)
	assert_eq(without.advanced_strength_pct(7), 100, "no block, no scaling")


func test_the_boss_arithmetic_takes_the_tier() -> void:
	var data: RunData = _data({"7": 200})
	assert_eq(data.advanced_boss_strength(300, BOSS, 7), RunData.scaled_strength(300, 200))
	assert_eq(data.advanced_boss_strength(300, BOSS, 8), RunData.scaled_strength(300, BASE_PCT))
	assert_eq(data.advanced_boss_strength(300, BOSS), RunData.scaled_strength(300, BASE_PCT), "no tier: tier 0, no entry")
	var capped: RunData = RunData.from_data(_with({"7": 120}), catalog)
	capped.boss_pct[BOSS] = 1000
	assert_eq(capped.advanced_boss_strength(900, BOSS, 7), RunData.STRENGTH_CEILING, "boss_pct on top is capped")


# the level

func _wave_strengths(level: LevelData) -> Array[int]:
	var out: Array[int] = []
	for wave: WaveData in level.waves:
		out.append(wave.strength)
	return out


func test_a_tier_entry_changes_the_waves_of_an_advanced_level_of_that_tier() -> void:
	var data: RunData = _data({"7": 200, "9": 130})
	for tier: int in [5, 7, 8, 9]:
		var pct: int = data.advanced_strength_pct(tier)
		for run_seed: int in range(1, 21):
			var raw: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, false)
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, true)
			assert_not_null(level, "tier %d seed %d" % [tier, run_seed])
			if level == null or raw == null:
				return
			for w: int in 18:
				assert_eq(level.waves[w].strength, RunData.scaled_strength(raw.waves[w].strength, pct), "tier %d seed %d wave %d" % [tier, run_seed, w + 1])
			assert_eq(level.strength, RunData.scaled_strength(data.strength_start, pct), "the level's own strength")


func test_the_runs_tier_is_the_content_tier_the_run_was_built_with() -> void:
	# An Advanced run plays at the player's content tier (15.7), which is the `tier` MapAssembler and
	# RunSession.start take. Its entry is the one read: not a lower tier's, not a higher one's.
	var data: RunData = _data({"5": 130, "7": 200, "8": 160})
	var run_seed: int = 3
	var at: Dictionary = {}
	for tier: int in [5, 6, 7, 8]:
		at[tier] = MapAssembler.assemble(run_seed, data, catalog, tier, true)
		assert_not_null(at[tier])
		var raw: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, false)
		assert_eq(at[tier].waves[0].strength, RunData.scaled_strength(raw.waves[0].strength, data.advanced_strength_pct(tier)), "tier %d" % tier)
	assert_eq(data.advanced_strength_pct(6), BASE_PCT, "tier 6 has no entry, so a lower tier's entry is not carried up")
	for tier: int in [5, 7, 8]:
		var session: RunSession = RunSession.start(run_seed, "", false, _pool(data, tier), data, catalog, tier, true)
		assert_not_null(session)
		assert_eq(session.tier, tier)
		assert_eq(session.battle.level.waves[16].strength, at[tier].waves[16].strength, "the session's level is the tier's")
		assert_eq(session.battle.level.strength, RunData.scaled_strength(data.strength_start, data.advanced_strength_pct(tier)))


## The largest percent at which wave 17 and every band 6 boss wave of a tier up to `tier` stay at 1000 or below.
func _largest_pct(data: RunData, tier: int) -> int:
	var worst: int = data.strength_start + data.strength_step * 16
	for pack: Dictionary in data.packs:
		if pack["band"] == 6 and int(pack["tier"]) <= tier and (pack["waves"] as Array).size() == 3:
			worst = maxi(worst, int(((pack["waves"] as Array)[2] as Dictionary)["strength"]))
	var pct: int = 1000
	while pct > 100 and RunData.scaled_strength(worst, pct) > RunData.STRENGTH_CEILING:
		pct -= 1
	return pct


## An entry for every tier above 4, each the largest percent its tier allows.
func _largest_map() -> Dictionary:
	var plain: RunData = _data(null)
	var map: Dictionary = {}
	for tier: int in range(RunData.NORMAL_TIERS + 1, plain.tiers.size() + 1):
		map[str(tier)] = _largest_pct(plain, tier)
	return map


func test_the_boss_wave_stays_inside_the_ceiling_in_every_tier() -> void:
	var plain: RunData = _data(null)
	var map: Dictionary = _largest_map()
	assert_eq(RunData.check(_with(map), catalog), PackedStringArray(), "the largest percent of each tier passes")
	var data: RunData = _data(map)
	for tier: int in range(RunData.NORMAL_TIERS + 1, plain.tiers.size() + 1):
		var pct: int = map[str(tier)]
		if pct < 1000:
			var over: Dictionary = map.duplicate()
			over[str(tier)] = pct + 1
			assert_true(_problems(over).contains("advanced.strength_pct_by_tier.%d: " % tier), "tier %d: one percent more is refused" % tier)
		for run_seed: int in range(1, 31):
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, true)
			assert_not_null(level, "tier %d seed %d builds" % [tier, run_seed])
			if level == null:
				return
			for wave: WaveData in level.waves:
				assert_true(wave.strength <= RunData.STRENGTH_CEILING, "tier %d seed %d" % [tier, run_seed])


func test_boss_pct_comes_on_top_of_the_tier_percent() -> void:
	var out: Dictionary = _with({"7": 150})
	out["runs/run.json"]["advanced"]["boss_pct"] = {"rumblefoot": 200}
	var data: RunData = RunData.from_data(out, catalog)
	assert_not_null(data)
	var run_seed: int = _seed_with(data, TIER, BOSS)
	var raw: LevelData = MapAssembler.assemble(run_seed, data, catalog, TIER, false)
	var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, TIER, true)
	assert_eq(raw.waves[17].strength, FIXED_BOSS_STRENGTH)
	# 105 times 150 is 157.5, rounds to 158. Then 158 times 200 is 316.
	assert_eq(level.waves[17].strength, 316)
	assert_eq(level.waves[17].strength, RunData.scaled_strength(RunData.scaled_strength(FIXED_BOSS_STRENGTH, 150), 200))
	assert_eq(level.waves[16].strength, RunData.scaled_strength(raw.waves[16].strength, 150), "other waves take the tier percent only")
	# At another tier the same boss takes the plain percent and its boss_pct.
	var other: LevelData = MapAssembler.assemble(run_seed, data, catalog, OTHER_TIER, true)
	if MapAssembler.plan(run_seed, data, OTHER_TIER, true)["boss"] == BOSS:
		assert_eq(other.waves[17].strength, RunData.scaled_strength(RunData.scaled_strength(FIXED_BOSS_STRENGTH, BASE_PCT), 200))
	# And a boss_pct of 1000 is capped at the ceiling, never refused.
	out["runs/run.json"]["advanced"]["boss_pct"] = {"rumblefoot": 1000}
	var capped: RunData = RunData.from_data(out, catalog)
	assert_not_null(capped)
	assert_eq(MapAssembler.assemble(run_seed, capped, catalog, TIER, true).waves[17].strength, RunData.STRENGTH_CEILING)


# what must not change

func test_a_normal_run_and_the_daily_never_read_it() -> void:
	var plain: RunData = _data(null)
	var scaled: RunData = _data(_largest_map())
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
	assert_eq(JSON.stringify(MapAssembler.assemble(7, plain, catalog, TIER, false).to_data()), JSON.stringify(MapAssembler.assemble(7, scaled, catalog, TIER, false).to_data()))


func test_tiers_1_to_4_and_their_dailies_match_the_golden_file_with_a_map() -> void:
	var got: Dictionary = JsonFile.read(Golden.TIER_GOLDEN_PATH, 1048576)
	assert_eq(got["status"], JsonFile.OK_STATUS)
	var golden: Dictionary = got["data"]
	var data: RunData = _data(_largest_map())
	var now: Dictionary = Golden.compute_tiers(data, catalog)
	for tier: int in range(1, RunData.NORMAL_TIERS + 1):
		var want: Dictionary = golden[str(tier)]
		var have: Dictionary = now[str(tier)]
		assert_eq(have["card_ids"], want["card_ids"], "tier %d: the daily's cards" % tier)
		for key: String in (want["runs"] as Dictionary).keys():
			assert_eq(have["runs"][key], want["runs"][key], "tier %d, seed %s" % [tier, key])
		for day: String in (want["dailies"] as Dictionary).keys():
			assert_eq(have["dailies"][day]["hash"], want["dailies"][day]["hash"], "tier %d, level of %s" % [tier, day])


func test_the_same_seed_gives_the_same_advanced_level() -> void:
	for run_seed: int in [1, 9, 123456]:
		var a: LevelData = MapAssembler.assemble(run_seed, _data({"7": 150}), catalog, TIER, true)
		var b: LevelData = MapAssembler.assemble(run_seed, _data({"7": 150}), catalog, TIER, true)
		assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))


# saves

func test_a_saved_run_keeps_its_levels_whatever_the_data_says_later() -> void:
	# The saved battle holds the level (5.6), so a later change to strength_pct_by_tier never changes a
	# run in progress and the run save needs no key for it.
	var before: RunData = _data({"7": 150})
	var run_seed: int = 5
	var s: RunSession = RunSession.start(run_seed, "", false, _pool(before, TIER), before, catalog, TIER, true)
	assert_not_null(s)
	var after: RunData = _data({"7": 300})
	var run_part: Variant = JSON.parse_string(JSON.stringify(s.to_data()))
	var battle_part: Variant = JSON.parse_string(JSON.stringify(s.battle.to_data()))
	var loaded: Battle = Battle.from_data(battle_part, catalog)
	assert_not_null(loaded)
	var back: RunSession = RunSession.from_data(run_part, loaded, after)
	assert_not_null(back)
	assert_eq(back.to_data(), s.to_data(), "the run part holds nothing about the percent")
	assert_eq(_wave_strengths(back.battle.level), _wave_strengths(s.battle.level))
	assert_ne(_wave_strengths(back.battle.level), _wave_strengths(MapAssembler.assemble(run_seed, after, catalog, TIER, true)), "the new data would build a different level")
