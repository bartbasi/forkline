# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 10 in the roguelite and the Advanced run (task E10.1c, docs/ARCHITECTURE.md 15.7, 15.21,
## 15.24, EXPANSION2 11), on the real files: tier 6 in run.json, the two tower cards and perks, the
## Lobber, Leafcloak and Cragback packs, and Advanced runs of tier 6 started, played and saved.
## Tests marked "level designer" read the packs and segments of region 10, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_6_CARDS: Array = ["tower_lighthouse", "tower_gingerbread_house", "polished_lens", "extra_icing"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_6_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(6), data, catalog, 6, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_6() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_6_in_run_json() -> void:
	assert_true(data.tiers.size() >= 6)
	assert_eq(data.tiers[5]["level"], &"r10_l6")
	assert_eq(data.tiers[5]["towers"], [&"lighthouse", &"gingerbread_house"])
	assert_eq(data.tiers[5]["creatures"], [&"lobber", &"leafcloak"])
	assert_eq(data.tiers[5]["bosses"], [&"cragback"])
	assert_eq(data.tiers[5]["grid"], "H", "region 10 brings the hilltop")
	assert_eq(data.bands[2].find(&"lobber"), data.bands[2].find(&"blinker") + 1, "Lobber sits after Blinker in band 3 (RULES 14.3)")
	assert_eq(data.bands[2].find(&"leafcloak"), data.bands[2].find(&"lobber") + 1)
	for b: int in [0, 1, 3, 4, 5]:
		assert_false(data.bands[b].has(&"lobber") or data.bands[b].has(&"leafcloak"), "band %d adds no tier 6 creature" % (b + 1))
	assert_eq(data.run_tier(6, true), 6)
	assert_eq(data.run_tier(6, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_the_lobber_and_cragback_hurt_towers_and_sit_above_tier_4() -> void:
	for id: StringName in [&"lobber", &"cragback"]:
		assert_true(catalog.hurts_towers(id), "%s hurts towers" % id)
	assert_false(catalog.hurts_towers(&"leafcloak"), "the Leafcloak only hides")
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 6))


func test_a_lobber_in_tier_4_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[5] as Dictionary)["creatures"] = ["leafcloak"]
	(tier_list[3] as Dictionary)["creatures"].append("lobber")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("lobber hurts towers"), found)
	assert_null(RunData.from_data(bad, catalog))


func test_cragback_in_a_tier_it_is_not_listed_in_is_tier_0_and_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[5] as Dictionary)["bosses"] = []
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("cragback hurts towers"), found)


func test_the_hilltop_is_a_tier_6_feature() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[4] as Dictionary)["grid"] = "H"
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("H is in more than one tier"), found)


# Cards

func test_the_tier_6_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(6)
	assert_eq(ids.size(), data.card_ids(5).size() + 4)
	assert_eq(ids.find(&"tower_lighthouse"), ids.find(&"tower_tinkers_shed") + 1, "after the Tinker's Shed card")
	assert_eq(ids.find(&"tower_gingerbread_house"), ids.find(&"tower_lighthouse") + 1)
	assert_eq(ids.find(&"polished_lens"), ids.find(&"long_arms") + 1, "after Long Arms")
	assert_eq(ids.find(&"extra_icing"), ids.find(&"polished_lens") + 1)
	for id: String in TIER_6_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 6, "%s is tier 6" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 6:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 6).has(StringName(id)), "%s is in the tier 6 base pool" % id)
	assert_eq(data.pool({}, 6).size(), data.pool({}, 5).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_10() -> void:
	var lamp: Dictionary = data.card(&"tower_lighthouse")
	assert_eq([lamp["kind"], lamp["tower"], lamp["name"]], [&"tower", &"lighthouse", "Lighthouse"])
	assert_eq(lamp["text"], "You can build Lighthouses for the rest of the run.")
	assert_eq([lamp["effects"][0]["type"], lamp["effects"][0]["tower"]], ["add_tower", "lighthouse"])
	var house: Dictionary = data.card(&"tower_gingerbread_house")
	assert_eq([house["kind"], house["tower"], house["name"]], [&"tower", &"gingerbread_house", "Gingerbread House"])
	assert_eq(house["text"], "You can build Gingerbread Houses for the rest of the run.")
	assert_eq([house["effects"][0]["type"], house["effects"][0]["tower"]], ["add_tower", "gingerbread_house"])


func test_the_perks_of_region_10() -> void:
	var lens: Dictionary = data.card(&"polished_lens")
	assert_eq([lens["kind"], lens["tower"], lens["name"]], [&"perk", &"lighthouse", "Polished Lens"])
	assert_eq(lens["text"], "Lighthouses reach 1 tile further.")
	assert_eq([lens["effects"][0]["type"], lens["effects"][0]["stat"], lens["effects"][0]["amount"]], ["tower_add", "reach", 100])
	var icing: Dictionary = data.card(&"extra_icing")
	assert_eq([icing["kind"], icing["tower"], icing["name"]], [&"perk", &"gingerbread_house", "Extra Icing"])
	assert_eq(icing["text"], "Gingerbread Houses have 150 more health.")
	assert_eq([icing["effects"][0]["type"], icing["effects"][0]["stat"], icing["effects"][0]["amount"]], ["tower_add", "health", 150])


func test_polished_lens_adds_reach_to_the_lighthouse_only() -> void:
	var lamp: TowerType = catalog.tower(&"lighthouse")
	assert_eq(lamp.kind, &"attack")
	assert_eq(lamp.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"polished_lens")["effects"])
	for base: TowerStats in [lamp.stats(1, -1), lamp.stats(3, 0), lamp.stats(3, 1), lamp.stats(6, 0), lamp.stats(6, 1)]:
		var made: TowerStats = Modifiers.tower_stats(base, &"lighthouse", effects, true)
		assert_eq(made.reach, base.reach + 100)
		assert_eq(made.damage, base.damage, "the damage is unchanged")
		assert_eq(made.build_step, base.build_step, "the build up is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
	var other: TowerStats = catalog.tower(&"bakery").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"bakery", effects, true).reach, other.reach, "it names the Lighthouse only")


func test_extra_icing_adds_health_to_the_gingerbread_house_at_every_tier() -> void:
	var house: TowerType = catalog.tower(&"gingerbread_house")
	assert_eq(house.kind, &"decoy")
	assert_eq(house.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"extra_icing")["effects"])
	var blocks: Array[TowerStats] = [house.stats(1, -1), house.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(house.stats(tier, 0))
		blocks.append(house.stats(tier, 1))
	for base: TowerStats in blocks:
		assert_true(base.health > 0)
		var made: TowerStats = Modifiers.tower_stats(base, &"gingerbread_house", effects, true)
		assert_eq(made.health, base.health + 150)
		assert_eq(made.reach, 0, "a house holds no reach and still holds none")
		assert_eq(made.thorns, base.thorns, "the thorns are unchanged")
	var other: TowerStats = catalog.tower(&"sling_post").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"sling_post", effects, true).health, other.health, "it names the House only")


func test_has_stat_reach_and_health_follow_the_blocks() -> void:
	var lamp: TowerType = catalog.tower(&"lighthouse")
	assert_true(RunCards.has_stat(lamp, "reach"))
	assert_true(RunCards.has_stat(lamp, "damage"))
	assert_true(RunCards.has_stat(lamp, "reload_ms"))
	assert_true(RunCards.has_stat(lamp, "health"))
	assert_false(RunCards.has_stat(lamp, "splash"), "a build up is one hit on one creature")
	assert_false(RunCards.has_stat(lamp, "targets"))
	assert_false(RunCards.has_stat(lamp, "slow_pct"))
	var house: TowerType = catalog.tower(&"gingerbread_house")
	assert_true(RunCards.has_stat(house, "health"))
	for stat: String in ["reach", "damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage"]:
		assert_false(RunCards.has_stat(house, stat), "a House has no %s" % stat)
	assert_true(RunCards.has_stat(catalog.tower(&"tinkers_shed"), "reach"), "regions 1 to 9 keep their reach")
	assert_true(RunCards.has_stat(catalog.tower(&"sling_post"), "reach"))
	assert_false(RunCards.has_stat(catalog.tower(&"sling_post"), "mend"), "an unknown stat is refused")


func test_a_reach_perk_on_the_gingerbread_house_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == "extra_icing":
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": "gingerbread_house", "stat": "reach", "amount": 100}]
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("gingerbread_house has no reach"), found)


func test_a_splash_perk_on_the_lighthouse_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == "polished_lens":
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": "lighthouse", "stat": "splash", "amount": 25}]
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("lighthouse has no splash"), found)


func test_a_tower_card_missing_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var list: Array = bad["cards/cards.json"]["cards"]
	for i: int in list.size():
		if (list[i] as Dictionary)["id"] == "tower_gingerbread_house":
			list.remove_at(i)
			break
	assert_true("\n".join(RunData.check(bad, catalog)).contains("gingerbread_house needs 1 tower card"))


# Packs and maps (level designer's half)

func test_tier_6_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 6:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
			if int(pack["band"]) == 3:
				# EXPANSION2 11.1: an Advanced run draws its band 3 pack from those that hurt towers.
				assert_true(data.pack_hurts(pack["id"]), "%s hurts towers" % pack["id"])
	assert_true(int(by_band.get(3, 0)) >= 1, "a band 3 pack with the Lobber or the Leafcloak")
	assert_eq(int(by_band.get(6, 0)), 2, "two band 6 packs for Cragback")
	assert_false(by_band.has(1) or by_band.has(2), "bands 1 and 2 have no room to show a new creature")
	var bosses: Array[Dictionary] = data.packs_of(6, &"cragback", 6)
	assert_eq(bosses.size(), 2)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "cragback", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"cragback", 5).size(), 0, "tier 5 has no Cragback pack")
	assert_true(data.boss_ids(6).has(&"cragback"))
	assert_false(data.boss_ids(5).has(&"cragback"))


func test_no_pack_below_tier_6_has_tier_6_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 6:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(["lobber", "leafcloak", "cragback"].has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_6_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 6, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_6_always_has_a_band_3_pack_that_hurts_towers() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 6, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])
		seen[band_3] = true
	assert_true(seen.size() >= 2, "more than one band 3 pack gets drawn over 120 seeds")


func test_hilltops_and_region_10_reach_tier_6_runs_only() -> void:
	var banned: Array[String] = ["lobber", "leafcloak", "cragback"]
	var hilltop_seen: bool = false
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 6, true)
		assert_not_null(level)
		for row: int in level.rows:
			for column: int in Sim.MAP_COLUMNS:
				hilltop_seen = hilltop_seen or level.grid[row][column] == "H"
	assert_true(hilltop_seen, "some tier 6 map has a hilltop")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier == 5)
			assert_not_null(level)
			for row: int in level.rows:
				for column: int in Sim.MAP_COLUMNS:
					assert_ne(level.grid[row][column], "H", "seed %d tier %d has no hilltop" % [run_seed, tier])
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(banned.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_6_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_6_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 6)
	for id: String in TIER_6_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_6_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(6, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_6_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(6), data, catalog, 6), "a normal run is refused at tier 6")


func test_a_run_below_tier_6_cannot_hold_a_tier_6_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(6), data, catalog, 5, true), "a tier 6 pool at tier 5")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_6() -> void:
	var a: RunSession = _midway(11, 6, 4)
	var b: RunSession = _midway(11, 6, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 6, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_6() -> void:
	var tier: int = data.run_tier(6, false)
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


func test_tier_6_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_6_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		# Every draft of the run, always picking the first card offered.
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_6_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 6 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_6_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 6, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 6)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_10() -> void:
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
