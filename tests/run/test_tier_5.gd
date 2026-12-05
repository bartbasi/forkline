# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 9 in the roguelite and the Advanced run (task E9.1d, docs/ARCHITECTURE.md 15.7, 15.24,
## EXPANSION2 11, RULES 14.10), on the real files: tier 5 in run.json, the two tower cards and
## perks, the Gnawler and Rumblefoot packs, the `advanced` block, and Advanced runs started and
## saved. The last tests pin tiers 0 to 4 and the daily against what they were before region 9.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_5_CARDS: Array = ["tower_firefly_jar", "tower_tinkers_shed", "more_fireflies", "long_arms"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_5_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(5), data, catalog, 5, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_5_and_the_block() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_5_in_run_json() -> void:
	assert_true(data.tiers.size() >= 5, "tier 5 is in run.json")
	assert_eq(data.tiers[4]["level"], &"r9_l6")
	assert_eq(data.tiers[4]["towers"], [&"firefly_jar", &"tinkers_shed"])
	assert_eq(data.tiers[4]["creatures"], [&"gnawler"])
	assert_eq(data.tiers[4]["bosses"], [&"rumblefoot"])
	assert_eq(data.tiers[4]["grid"], "", "region 9 brings no map feature")
	assert_true(data.bands[1].has(&"gnawler"), "band 2 lists the Gnawler (RULES 14.3)")
	for b: int in [0, 2, 3, 4, 5]:
		assert_false(data.bands[b].has(&"gnawler"), "band %d adds no Gnawler" % (b + 1))
	assert_eq(data.run_tier(12, true), data.tiers.size(), "a player of tier 12 gets the tiers the run has")
	assert_eq(data.run_tier(12, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_real_advanced_block_is_the_contracts() -> void:
	assert_eq(data.advanced, {
		"level": &"r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": data.advanced["strength_pct"], "start_gold": data.advanced["start_gold"],
	})
	var raw: Dictionary = (files["runs/run.json"] as Dictionary)["advanced"]
	assert_eq(raw["level"], "r9_l6")
	assert_true(RunData.scaled_strength(data.strength_start + data.strength_step * 16, data.advanced_strength_pct(5)) <= RunData.STRENGTH_CEILING, "wave 17 stays at or below the ceiling")


func test_the_creatures_that_hurt_towers_sit_above_tier_4() -> void:
	for id: StringName in [&"gnawler", &"rumblefoot"]:
		assert_true(catalog.hurts_towers(id), "%s hurts towers" % id)
	var hurting: Array[StringName] = [&"gnawler", &"rumblefoot", &"lobber", &"cragback", &"popthorn", &"boomtum", &"dropper", &"squallwing", &"goldnose", &"grabblepaws", &"old_midnight"]
	for id: StringName in catalog.enemy_ids():
		if catalog.hurts_towers(id):
			assert_true(hurting.has(id), "only regions 9, 10, 12, 14, 15 and 16 hurt towers so far, not %s" % id)
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 5), "tier 5 brings the Gnawler")


func test_a_gnawler_in_tier_4_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var run: Dictionary = bad["runs/run.json"]
	var tier_list: Array = run["tiers"]
	(tier_list[4] as Dictionary)["creatures"] = []
	(tier_list[3] as Dictionary)["creatures"].append("gnawler")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("gnawler hurts towers"), found)
	assert_null(RunData.from_data(bad, catalog))


# Cards

func test_the_tier_5_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(5)
	assert_eq(ids.size(), data.card_ids(4).size() + 4)
	assert_eq(ids.find(&"tower_firefly_jar"), ids.find(&"tower_moth_lantern") + 1, "after the Moth Lantern card")
	assert_eq(ids.find(&"tower_tinkers_shed"), ids.find(&"tower_firefly_jar") + 1)
	assert_eq(ids.find(&"more_fireflies"), ids.find(&"bright_wick") + 1, "after Bright Wick")
	assert_eq(ids.find(&"long_arms"), ids.find(&"more_fireflies") + 1)
	for id: String in TIER_5_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 5, "%s is tier 5" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 5:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 5).has(StringName(id)), "%s is in the tier 5 base pool" % id)
	assert_eq(data.pool({}, 5).size(), data.pool({}, 4).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_9() -> void:
	var jar: Dictionary = data.card(&"tower_firefly_jar")
	assert_eq([jar["kind"], jar["tower"], jar["name"]], [&"tower", &"firefly_jar", "Firefly Jar"])
	assert_eq(jar["text"], "You can build Firefly Jars for the rest of the run.")
	assert_eq(jar["effects"].size(), 1)
	assert_eq([jar["effects"][0]["type"], jar["effects"][0]["tower"]], ["add_tower", "firefly_jar"])
	var shed: Dictionary = data.card(&"tower_tinkers_shed")
	assert_eq([shed["kind"], shed["tower"], shed["name"]], [&"tower", &"tinkers_shed", "Tinker's Shed"])
	assert_eq(shed["text"], "You can build Tinker's Sheds for the rest of the run.")
	assert_eq([shed["effects"][0]["type"], shed["effects"][0]["tower"]], ["add_tower", "tinkers_shed"])


func test_the_perks_of_region_9() -> void:
	var fireflies: Dictionary = data.card(&"more_fireflies")
	assert_eq([fireflies["kind"], fireflies["tower"], fireflies["name"]], [&"perk", &"firefly_jar", "More Fireflies"])
	assert_eq(fireflies["text"], "Firefly Jars deal 3 more damage per hit.")
	assert_eq([fireflies["effects"][0]["type"], fireflies["effects"][0]["stat"], fireflies["effects"][0]["amount"]], ["tower_add", "damage", 3])
	var arms: Dictionary = data.card(&"long_arms")
	assert_eq([arms["kind"], arms["tower"], arms["name"]], [&"perk", &"tinkers_shed", "Long Arms"])
	assert_eq(arms["text"], "Tinker's Sheds reach 1 tile further.")
	assert_eq([arms["effects"][0]["type"], arms["effects"][0]["stat"], arms["effects"][0]["amount"]], ["tower_add", "reach", 100])


func test_more_fireflies_adds_damage_at_every_tier_and_nothing_else() -> void:
	var jar: TowerType = catalog.tower(&"firefly_jar")
	assert_eq(jar.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"more_fireflies")["effects"])
	var blocks: Array[TowerStats] = [jar.stats(1, -1), jar.stats(3, 0), jar.stats(3, 1), jar.stats(6, 0), jar.stats(6, 1)]
	for base: TowerStats in blocks:
		var made: TowerStats = Modifiers.tower_stats(base, &"firefly_jar", effects, true)
		assert_eq(made.damage, base.damage + 3)
		assert_eq(made.jumps, base.jumps, "the jumps are unchanged")
		assert_eq(made.reach, base.reach, "the reach is unchanged")
	var other: TowerStats = catalog.tower(&"sling_post").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"sling_post", effects, true).damage, other.damage, "it names the Firefly Jar only")


func test_long_arms_adds_reach_to_the_tinkers_shed_only() -> void:
	var shed: TowerType = catalog.tower(&"tinkers_shed")
	assert_eq(shed.kind, &"mend")
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"long_arms")["effects"])
	for base: TowerStats in [shed.stats(1, -1), shed.stats(3, 0), shed.stats(3, 1), shed.stats(6, 0), shed.stats(6, 1)]:
		var made: TowerStats = Modifiers.tower_stats(base, &"tinkers_shed", effects, true)
		assert_eq(made.reach, base.reach + 100)
		assert_eq(made.mend, base.mend, "the mend is unchanged")
	var other: TowerStats = catalog.tower(&"bakery").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"bakery", effects, true).reach, other.reach, "it names the Shed only")


func test_has_stat_treats_jumps_like_pulse_and_line() -> void:
	var jar: TowerType = catalog.tower(&"firefly_jar")
	assert_true(RunCards.has_stat(jar, "damage"))
	assert_true(RunCards.has_stat(jar, "reach"))
	assert_true(RunCards.has_stat(jar, "reload_ms"))
	assert_false(RunCards.has_stat(jar, "splash"), "a jumping hit has no splash")
	assert_false(RunCards.has_stat(jar, "targets"), "a jumping hit has no extra targets")
	assert_false(RunCards.has_stat(jar, "slow_pct"))
	var shed: TowerType = catalog.tower(&"tinkers_shed")
	assert_true(RunCards.has_stat(shed, "reach"))
	for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct"]:
		assert_false(RunCards.has_stat(shed, stat), "a Shed has no %s" % stat)
	var catapult: TowerType = catalog.tower(&"pumpkin_catapult")
	assert_true(RunCards.has_stat(catapult, "splash"), "regions 1 to 8 keep their stats")
	assert_true(RunCards.has_stat(catapult, "slow_pct"))
	assert_false(RunCards.has_stat(catalog.tower(&"sling_post"), "slow_pct"))


func test_a_splash_perk_on_the_firefly_jar_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var list: Array = bad["cards/cards.json"]["cards"]
	for item: Variant in list:
		if (item as Dictionary)["id"] == "more_fireflies":
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": "firefly_jar", "stat": "splash", "amount": 25}]
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("firefly_jar has no splash"), found)


func test_a_tower_card_missing_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var list: Array = bad["cards/cards.json"]["cards"]
	for i: int in list.size():
		if (list[i] as Dictionary)["id"] == "tower_tinkers_shed":
			list.remove_at(i)
			break
	assert_true("\n".join(RunData.check(bad, catalog)).contains("tinkers_shed needs 1 tower card"))


# Packs

func test_tier_5_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 5:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
			assert_true(data.pack_hurts(pack["id"]), "%s hurts towers" % pack["id"])
	assert_true(int(by_band.get(3, 0)) >= 2, "two band 3 packs with the Gnawler")
	assert_true(int(by_band.get(4, 0)) >= 1)
	assert_true(int(by_band.get(5, 0)) >= 1)
	assert_eq(int(by_band.get(6, 0)), 2, "two band 6 packs for Rumblefoot")
	assert_false(by_band.has(1) or by_band.has(2), "bands 1 and 2 have no room to show the Gnawler")
	var bosses: Array[Dictionary] = data.packs_of(6, &"rumblefoot", 5)
	assert_eq(bosses.size(), 2)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "rumblefoot", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, data.advanced_strength_pct(5)) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"rumblefoot", 4).size(), 0, "tier 4 has no Rumblefoot pack")
	assert_true(data.boss_ids(5).has(&"rumblefoot"))
	assert_false(data.boss_ids(4).has(&"rumblefoot"))


func test_no_pack_below_tier_5_hurts_towers() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 5:
			assert_false(data.pack_hurts(pack["id"]), "%s has no tower damage" % pack["id"])


# Advanced runs on the real data

func test_an_advanced_level_of_tier_5_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 5, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, data.advanced_strength_pct(5)))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, data.advanced_strength_pct(5)))
		assert_true(level.waves[17].strength >= 75 and level.waves[17].strength <= 1000)
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_always_has_a_band_3_pack_that_hurts_towers() -> void:
	var gnawler_packs: Dictionary = {}
	for run_seed: int in range(1, 81):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 5, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])
		gnawler_packs[band_3] = true
	assert_true(gnawler_packs.size() >= 2, "both band 3 packs get drawn over 80 seeds")


func test_a_normal_run_of_tier_4_never_meets_region_9() -> void:
	var banned: Array[String] = ["gnawler", "rumblefoot", "firefly_jar", "tinkers_shed"]
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 4)
		assert_not_null(level)
		assert_eq(level.top_tier, 3)
		assert_false(level.tower_damage)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				assert_false(banned.has(String(group.enemy)), "seed %d: %s" % [run_seed, group.enemy])
	assert_null(RunSession.start(1, "", false, _pool(4), data, catalog, 5), "a normal run is refused above tier 4")


func test_an_advanced_run_of_tier_5_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_5_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 5)
	assert_true(s.pool.has(&"tower_firefly_jar") and s.pool.has(&"long_arms"))
	assert_eq(s.battle.level.top_tier, 6)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))
	var relaxed: RunSession = _tier_5_session(7, true)
	assert_eq(relaxed.battle.gold, 980, "Relaxed is 1.5 times that, rounded up to 10")
	assert_eq(relaxed.battle.lives, 40)


func test_a_run_below_tier_5_cannot_hold_a_tier_5_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(5), data, catalog, 4, true), "a tier 5 pool at tier 4")
	assert_null(RunSession.start(7, "", false, _pool(5), data, catalog, data.tiers.size() + 1, true), "a tier past the last one does not exist")


func _midway(run_seed: int, run_data: RunData, tier: int) -> RunSession:
	var s: RunSession = RunSession.start(run_seed, "", false, run_data.pool({"stars": 1000, "best_run_wave": 1000}, tier), run_data, catalog, tier, true)
	assert_not_null(s)
	var p: RefCounted = Player.new(5, 0, true)
	p.rich = true
	var guard: int = 0
	while not (s.draft_open() and s.battle.waves_started == 3) and guard < 100000 and p.advance(s):
		guard += 1
	assert_true(s.draft_open() and s.battle.waves_started == 3, "seed %d reaches the third draft" % run_seed)
	return s


func _round_trip(s: RunSession, run_data: RunData) -> RunSession:
	var run_part: Variant = JSON.parse_string(JSON.stringify(s.to_data()))
	var battle_part: Variant = JSON.parse_string(JSON.stringify(s.battle.to_data()))
	var loaded: Battle = Battle.from_data(battle_part, catalog)
	assert_not_null(loaded, "the battle loads")
	return RunSession.from_data(run_part, loaded, run_data)


func test_an_advanced_run_of_tier_5_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(11, data, 5)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 5)
	assert_eq(saved["advanced"], true)
	var back: RunSession = _round_trip(s, data)
	assert_not_null(back)
	assert_true(back.advanced)
	assert_eq(back.tier, 5)
	assert_eq(back.to_data(), saved)
	assert_true(back.battle.level.tower_damage, "tower damage survives the save")
	var p: RefCounted = Player.new(17, 0, true)
	p.rich = true
	var q: RefCounted = p.fork()
	assert_true(p.play(s))
	assert_true(q.play(back))
	assert_eq(Player.fingerprint(back), Player.fingerprint(s))


## The tier cap is 12 (RunData.MAX_TIERS) and the real files list all 12 (region 16 is the last). An
## Advanced run at tier 12 starts, saves and loads, and data that lists one tier fewer refuses its save.
func test_an_advanced_run_at_tier_12_starts_saves_and_loads() -> void:
	assert_eq(data.tiers.size(), RunData.MAX_TIERS)
	assert_eq(data.run_tier(12, true), 12)
	assert_eq(data.run_tier(12, false), 4)
	var s: RunSession = _midway(13, data, 12)
	assert_eq(s.tier, 12)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 12)
	var back: RunSession = _round_trip(s, data)
	assert_not_null(back)
	assert_eq(back.tier, 12)
	assert_true(back.advanced)
	assert_eq(back.to_data(), saved)
	assert_null(RunSession.start(13, "", false, data.pool({}, 12), data, catalog, 13, true), "tier 13 does not exist")
	assert_null(RunSession.start(13, "", false, data.pool({}, 12), data, catalog, 12, false), "a normal run stops at tier 4")
	# Data with one tier fewer: tier 12 and its four cards and Fluffle gone.
	var fewer: Dictionary = files.duplicate(true)
	var run_part: Dictionary = fewer["runs/run.json"]
	(run_part["tiers"] as Array).pop_back()
	((run_part["advanced"] as Dictionary).get("strength_pct_by_tier", {}) as Dictionary).erase("12")
	for band: Variant in run_part["bands"]:
		(band as Array).erase("fluffle")
	var gone: Array = ["tower_rooster_coop", "tower_treehouse", "early_bird", "deep_roots"]
	var cards_part: Dictionary = fewer["cards/cards.json"]
	cards_part["cards"] = (cards_part["cards"] as Array).filter(func(item: Dictionary) -> bool: return not gone.has(item["id"]))
	var packs_part: Dictionary = fewer["segments/packs.json"]
	packs_part["packs"] = (packs_part["packs"] as Array).filter(func(item: Dictionary) -> bool: return item["boss"] != "old_midnight" and not JSON.stringify(item).contains("fluffle"))
	var stats: Dictionary = {}
	for name: String in ["towers", "enemies", "rules"]:
		var read: Dictionary = JsonFile.read("res://data/stats/%s.json" % name, 262144)
		assert_eq(read["status"], JsonFile.OK_STATUS)
		stats[name] = read["data"]
	var lost: Array = ["rooster_coop", "treehouse", "fluffle", "old_midnight"]
	for key: String in ["towers", "enemies"]:
		stats[key][key] = (stats[key][key] as Array).filter(func(item: Dictionary) -> bool: return not lost.has(item["id"]))
	var small: Catalog = Catalog.from_data(stats["towers"], stats["enemies"], stats["rules"])
	assert_not_null(small)
	var eleven: RunData = RunData.from_data(fewer, small)
	assert_not_null(eleven, "
".join(RunData.check(fewer, small)))
	if eleven != null:
		assert_eq(eleven.tiers.size(), 11)
		assert_null(_round_trip(s, eleven), "a save of tier 12 is refused by data with fewer tiers")


func test_an_advanced_run_is_refused_without_the_block() -> void:
	var plain: Dictionary = files.duplicate(true)
	(plain["runs/run.json"] as Dictionary).erase("advanced")
	var no_block: RunData = RunData.from_data(plain, catalog)
	assert_not_null(no_block)
	assert_eq(no_block.advanced, {})
	assert_null(RunSession.start(1, "", false, no_block.pool({}, 5), no_block, catalog, 5, true))


func test_the_same_seed_gives_the_same_advanced_run() -> void:
	var a: LevelData = MapAssembler.assemble(21, data, catalog, 5, true)
	var b: LevelData = MapAssembler.assemble(21, data, catalog, 5, true)
	assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))
	var other: LevelData = MapAssembler.assemble(22, data, catalog, 5, true)
	assert_ne(JSON.stringify(a.to_data()), JSON.stringify(other.to_data()))


# Regions 1 to 8 and the daily, before and after region 9

func test_tiers_1_to_4_and_their_dailies_are_unchanged() -> void:
	var got: Dictionary = JsonFile.read(Golden.TIER_GOLDEN_PATH, 1048576)
	assert_eq(got["status"], JsonFile.OK_STATUS, "the golden file reads")
	var golden: Dictionary = got["data"]
	var now: Dictionary = Golden.compute_tiers(data, catalog)
	for tier: int in range(1, RunData.NORMAL_TIERS + 1):
		var want: Dictionary = golden[str(tier)]
		var have: Dictionary = now[str(tier)]
		assert_eq(have["pool_none"], want["pool_none"], "tier %d: pool with no unlocks" % tier)
		assert_eq(have["pool_every"], want["pool_every"], "tier %d: pool with every unlock" % tier)
		assert_eq(have["card_ids"], want["card_ids"], "tier %d: the daily's cards" % tier)
		assert_eq((want["runs"] as Dictionary).size(), Golden.TIER_SEEDS)
		for key: String in (want["runs"] as Dictionary).keys():
			assert_eq(have["runs"][key], want["runs"][key], "tier %d, seed %s" % [tier, key])
		assert_eq((want["dailies"] as Dictionary).size(), Golden.TIER_DAYS)
		for day: String in (want["dailies"] as Dictionary).keys():
			var got_day: Dictionary = have["dailies"][day]
			var want_day: Dictionary = want["dailies"][day]
			assert_eq(got_day["seed"], int(want_day["seed"]), "tier %d, seed of %s" % [tier, day])
			assert_eq(got_day["plan"], want_day["plan"], "tier %d, plan of %s" % [tier, day])
			assert_eq(got_day["hash"], want_day["hash"], "tier %d, level of %s" % [tier, day])


func test_the_daily_at_every_normal_tier_is_normal_and_free_of_region_9() -> void:
	for tier: int in range(0, RunData.NORMAL_TIERS + 1):
		var day: String = "2026-12-03"
		var s: RunSession = RunSession.start(RunSeeds.daily_seed(day), day, false, data.card_ids(tier), data, catalog, tier)
		assert_not_null(s, "tier %d daily" % tier)
		assert_false(s.advanced)
		assert_eq(s.battle.level.top_tier, 3)
		assert_false(s.battle.level.tower_damage)
		for id: StringName in s.pool:
			assert_true(int(data.card(id)["tier"]) <= tier)
	var too_high: String = "2026-12-03"
	assert_null(RunSession.start(RunSeeds.daily_seed(too_high), too_high, false, data.card_ids(5), data, catalog, 5), "no daily at tier 5")
	assert_null(RunSession.start(RunSeeds.daily_seed(too_high), too_high, false, data.card_ids(5), data, catalog, 5, true), "no Advanced daily")
