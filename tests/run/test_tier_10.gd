# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 14 in the roguelite and the Advanced run (task E14.1c, docs/ARCHITECTURE.md 15.7, 15.21,
## 15.24, EXPANSION2 11), on the real files: tier 10 in run.json, the two tower cards and perks, the
## Dropper, Dartling and Squallwing packs, and Advanced runs of tier 10 started, played and saved.
## Tests marked "level designer" read the packs and segments of region 14, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_10_CARDS: Array = ["tower_weather_vane", "tower_kite_post", "high_pole", "long_string"]
const TIER_10_ENEMIES: Array = ["dropper", "dartling", "squallwing"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_10_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(10), data, catalog, 10, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_10() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_10_in_run_json() -> void:
	assert_true(data.tiers.size() >= 10)
	assert_eq(data.tiers[9]["level"], &"r14_l6")
	assert_eq(data.tiers[9]["towers"], [&"weather_vane", &"kite_post"])
	assert_eq(data.tiers[9]["creatures"], [&"dropper", &"dartling"])
	assert_eq(data.tiers[9]["bosses"], [&"squallwing"])
	assert_eq(data.tiers[9]["grid"], "", "region 14 brings no map feature")
	assert_eq(data.bands[1].find(&"dartling"), data.bands[1].find(&"pickpocket") + 1, "Dartling sits after Pickpocket in band 2 (EXPANSION2 11.3)")
	assert_eq(data.bands[2].find(&"dropper"), data.bands[2].find(&"stiltwalker") + 1, "Dropper sits after Stiltwalker in band 3")
	for b: int in [0, 2, 3, 4, 5]:
		assert_false(data.bands[b].has(&"dartling"), "band %d adds no Dartling" % (b + 1))
	for b: int in [0, 1, 3, 4, 5]:
		assert_false(data.bands[b].has(&"dropper"), "band %d adds no Dropper" % (b + 1))
	assert_eq(data.run_tier(10, true), 10)
	assert_eq(data.run_tier(10, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_the_dropper_and_squallwing_hurt_towers_the_dartling_does_not() -> void:
	for id: StringName in [&"dropper", &"squallwing"]:
		assert_true(catalog.hurts_towers(id), "%s hurts towers" % id)
	assert_false(catalog.hurts_towers(&"dartling"), "the Dartling does not hurt towers")
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 10))


func test_squallwing_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[9] as Dictionary)["creatures"].append("squallwing")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("squallwing cannot be listed as a creature"), found)


func test_a_dartling_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[8] as Dictionary)["creatures"].append("dartling")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("dartling"), found)


func test_a_dropper_in_tier_4_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[3] as Dictionary)["creatures"].append("dropper")
	(tier_list[9] as Dictionary)["creatures"].erase("dropper")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("dropper hurts towers, so it must be of a tier above 4"), found)


func test_squallwing_as_a_tier_4_boss_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[3] as Dictionary)["bosses"].append("squallwing")
	(tier_list[9] as Dictionary)["bosses"].erase("squallwing")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("squallwing hurts towers, so it must be of a tier above 4"), found)


# Cards

func test_the_tier_10_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(10)
	assert_eq(ids.size(), data.card_ids(9).size() + 4)
	assert_eq(ids.find(&"tower_weather_vane"), ids.find(&"tower_dovecote") + 1, "after the Dovecote card")
	assert_eq(ids.find(&"tower_kite_post"), ids.find(&"tower_weather_vane") + 1)
	assert_eq(ids.find(&"high_pole"), ids.find(&"swift_doves") + 1, "after Swift Doves")
	assert_eq(ids.find(&"long_string"), ids.find(&"high_pole") + 1)
	for id: String in TIER_10_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 10, "%s is tier 10" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 10:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 10).has(StringName(id)), "%s is in the tier 10 base pool" % id)
	assert_eq(data.pool({}, 10).size(), data.pool({}, 9).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_14() -> void:
	var vane: Dictionary = data.card(&"tower_weather_vane")
	assert_eq([vane["kind"], vane["tower"], vane["name"]], [&"tower", &"weather_vane", "Weather Vane"])
	assert_eq(vane["text"], "You can build Weather Vanes for the rest of the run.")
	assert_eq([vane["effects"][0]["type"], vane["effects"][0]["tower"]], ["add_tower", "weather_vane"])
	var kite: Dictionary = data.card(&"tower_kite_post")
	assert_eq([kite["kind"], kite["tower"], kite["name"]], [&"tower", &"kite_post", "Kite Post"])
	assert_eq(kite["text"], "You can build Kite Posts for the rest of the run.")
	assert_eq([kite["effects"][0]["type"], kite["effects"][0]["tower"]], ["add_tower", "kite_post"])


func test_the_perks_of_region_14() -> void:
	var pole: Dictionary = data.card(&"high_pole")
	assert_eq([pole["kind"], pole["tower"], pole["name"]], [&"perk", &"weather_vane", "High Pole"])
	assert_eq(pole["text"], "Weather Vanes reach 1 tile further.")
	assert_eq([pole["effects"][0]["type"], pole["effects"][0]["stat"], pole["effects"][0]["amount"]], ["tower_add", "reach", 100])
	var string: Dictionary = data.card(&"long_string")
	assert_eq([string["kind"], string["tower"], string["name"]], [&"perk", &"kite_post", "Long String"])
	assert_eq(string["text"], "Kite Posts deal 6 more damage per hit.")
	assert_eq([string["effects"][0]["type"], string["effects"][0]["stat"], string["effects"][0]["amount"]], ["tower_add", "damage", 6])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func test_high_pole_adds_reach_to_the_weather_vane_only_and_keeps_the_hover() -> void:
	var tower: TowerType = catalog.tower(&"weather_vane")
	assert_eq(tower.kind, &"vane")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"high_pole")["effects"])
	var hovers: int = 0
	for base: TowerStats in _blocks(tower):
		var made: TowerStats = Modifiers.tower_stats(base, &"weather_vane", effects, true)
		assert_eq(made.reach, base.reach + 100)
		assert_eq(made.hover_ms, base.hover_ms, "the hover is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.damage, 0, "a Weather Vane still has no damage")
		hovers += 1 if base.hover_ms > 0 else 0
	assert_true(hovers >= 4, "the Whirling Vane's blocks keep their hover")
	var other: TowerStats = catalog.tower(&"kite_post").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"kite_post", effects, true).reach, other.reach, "it names its own tower only")


func test_long_string_adds_damage_to_the_kite_post_only_and_keeps_the_line() -> void:
	var tower: TowerType = catalog.tower(&"kite_post")
	assert_eq(tower.kind, &"attack")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"long_string")["effects"])
	for base: TowerStats in _blocks(tower):
		assert_true(base.line > 0)
		var made: TowerStats = Modifiers.tower_stats(base, &"kite_post", effects, true)
		assert_eq(made.damage, base.damage + 6)
		assert_eq(made.line, base.line, "the line is unchanged")
		assert_eq(made.reach, base.reach, "the reach is unchanged")
		assert_eq(made.reload_ms, base.reload_ms, "the beat is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_true(made.hits_air and not made.hits_ground, "it still hits flyers only")
	var other: TowerStats = catalog.tower(&"dovecote").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"dovecote", effects, true).damage, other.damage, "it names its own tower only")


func test_has_stat_for_the_weather_vane() -> void:
	var tower: TowerType = catalog.tower(&"weather_vane")
	for stat: String in ["reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "weather_vane has %s" % stat)
	for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage", "hover_ms"]:
		assert_false(RunCards.has_stat(tower, stat), "weather_vane has no %s" % stat)


func test_has_stat_for_the_kite_post_it_has_a_line_so_no_splash_or_targets() -> void:
	var tower: TowerType = catalog.tower(&"kite_post")
	for stat: String in ["damage", "reload_ms", "reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "kite_post has %s" % stat)
	for stat: String in ["splash", "targets", "slow_pct", "boost_pct", "boost_damage"]:
		assert_false(RunCards.has_stat(tower, stat), "kite_post has no %s" % stat)


func _refused(card_id: String, tower: String, stat: String) -> String:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == card_id:
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": tower, "stat": stat, "amount": 1}]
	return "\n".join(RunData.check(bad, catalog))


func test_a_damage_splash_or_targets_perk_on_the_weather_vane_is_refused() -> void:
	for stat: String in ["damage", "splash", "targets", "reload_ms", "slow_pct"]:
		assert_true(_refused("high_pole", "weather_vane", stat).contains("weather_vane has no %s" % stat), "weather_vane, %s" % stat)


func test_a_splash_or_targets_perk_on_the_kite_post_is_refused() -> void:
	for stat: String in ["splash", "targets", "slow_pct"]:
		assert_true(_refused("long_string", "kite_post", stat).contains("kite_post has no %s" % stat), "kite_post, %s" % stat)


func test_a_tower_card_missing_is_refused() -> void:
	for id: String in ["weather_vane", "kite_post"]:
		var bad: Dictionary = files.duplicate(true)
		var list: Array = bad["cards/cards.json"]["cards"]
		for i: int in list.size():
			if (list[i] as Dictionary)["id"] == "tower_" + id:
				list.remove_at(i)
				break
		assert_true("\n".join(RunData.check(bad, catalog)).contains("%s needs 1 tower card" % id), id)


# Packs and maps (level designer's half)

func _packs_with(enemy: String, tier: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) != tier:
			continue
		var found: bool = false
		for wave: Variant in pack["waves"]:
			for group: Variant in (wave as Dictionary)["groups"]:
				if String((group as Dictionary)["enemy"]) == enemy:
					found = true
		if found:
			out.append(pack)
	return out


func test_tier_10_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 10:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(3, 0)) >= 1, "a band 3 pack with the Dropper or the Dartling")
	assert_true(int(by_band.get(6, 0)) >= 1, "band 6 packs for Squallwing")
	for band: int in [1, 2]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	for enemy: String in ["dropper", "dartling"]:
		var packs: Array[Dictionary] = _packs_with(enemy, 10)
		assert_true(packs.size() >= 1, "a tier 10 pack has the %s" % enemy)
		for pack: Dictionary in packs:
			assert_true(int(pack["band"]) >= 3, "the %s first shows in band 3 or later (%s)" % [enemy, pack["id"]])
	var bosses: Array[Dictionary] = data.packs_of(6, &"squallwing", 10)
	assert_true(bosses.size() >= 1)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "squallwing", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"squallwing", 9).size(), 0, "tier 9 has no Squallwing pack")
	assert_true(data.boss_ids(10).has(&"squallwing"))
	assert_false(data.boss_ids(9).has(&"squallwing"))


func test_no_pack_below_tier_10_has_tier_10_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 10:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_10_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_10_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 10, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_10_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 10, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_region_14_reaches_tier_10_runs_only() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 10, true)
		assert_not_null(level)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(seen.has("dropper") or seen.has("dartling"), "tier 10 maps bring a new creature")
	assert_true(seen.has("squallwing"), "some tier 10 run reaches Squallwing")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6, 7, 8, 9]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_10_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_10_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_10_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 10)
	for id: String in TIER_10_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_10_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(10, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_10_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(10), data, catalog, 10), "a normal run is refused at tier 10")


func test_a_run_below_tier_10_cannot_hold_a_tier_10_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(10), data, catalog, 9, true), "a tier 10 pool at tier 9")


func _midway(run_seed: int, tier: int, waves: int) -> RunSession:
	var s: RunSession = RunSession.start(run_seed, "", false, _pool(tier), data, catalog, tier, true)
	assert_not_null(s)
	var p: RefCounted = Player.new(5, 0, true)
	p.rich = true
	var guard: int = 0
	while not (s.draft_open() and s.battle.waves_started == waves) and guard < 100000 and p.advance(s):
		guard += 1
	assert_true(s.draft_open() and s.battle.waves_started == waves, "seed %d reaches draft %d" % [run_seed, waves])
	return s


func test_the_same_seed_plays_the_same_advanced_run_of_tier_10() -> void:
	var a: RunSession = _midway(11, 10, 4)
	var b: RunSession = _midway(11, 10, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 10, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_10() -> void:
	var tier: int = data.run_tier(10, false)
	var prints: Array[String] = []
	for k: int in 2:
		var s: RunSession = RunSession.start(11, "", false, _pool(tier), data, catalog, tier)
		var p: RefCounted = Player.new(5, 0, true)
		p.rich = true
		var guard: int = 0
		while not (s.draft_open() and s.battle.waves_started == 4) and guard < 100000 and p.advance(s):
			guard += 1
		assert_true(s.draft_open() and s.battle.waves_started == 4)
		prints.append(Player.fingerprint(s))
	assert_eq(prints[0], prints[1])


func test_tier_10_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_10_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_10_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 10 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_10_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 10, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 10)
	assert_eq(saved["advanced"], true)
	var run_part: Variant = JSON.parse_string(JSON.stringify(s.to_data()))
	var battle_part: Variant = JSON.parse_string(JSON.stringify(s.battle.to_data()))
	var loaded: Battle = Battle.from_data(battle_part, catalog)
	assert_not_null(loaded)
	var back: RunSession = RunSession.from_data(run_part, loaded, data)
	assert_not_null(back)
	assert_eq(back.to_data(), saved)
	var p: RefCounted = Player.new(17, 0, true)
	p.rich = true
	var q: RefCounted = p.fork()
	assert_true(p.play(s))
	assert_true(q.play(back))
	assert_eq(Player.fingerprint(back), Player.fingerprint(s))


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_14() -> void:
	var got: Dictionary = JsonFile.read(Golden.TIER_GOLDEN_PATH, 1048576)
	assert_eq(got["status"], JsonFile.OK_STATUS)
	var golden: Dictionary = got["data"]
	var now: Dictionary = Golden.compute_tiers(data, catalog)
	for tier: int in range(1, RunData.NORMAL_TIERS + 1):
		var want: Dictionary = golden[str(tier)]
		var have: Dictionary = now[str(tier)]
		assert_eq(have["pool_none"], want["pool_none"], "tier %d: pool with no unlocks" % tier)
		assert_eq(have["pool_every"], want["pool_every"], "tier %d: pool with every unlock" % tier)
		assert_eq(have["card_ids"], want["card_ids"], "tier %d: the daily's cards" % tier)
		for key: String in (want["runs"] as Dictionary).keys():
			assert_eq(have["runs"][key], want["runs"][key], "tier %d, seed %s" % [tier, key])
		for day: String in (want["dailies"] as Dictionary).keys():
			assert_eq(have["dailies"][day]["hash"], want["dailies"][day]["hash"], "tier %d, level of %s" % [tier, day])
