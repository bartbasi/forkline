# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 11 in the roguelite and the Advanced run (task E11.1c, docs/ARCHITECTURE.md 15.7, 15.21,
## 15.24, EXPANSION2 11), on the real files: tier 7 in run.json, the two tower cards and perks, the
## Potlid, Wobbler and Kettlehump packs, and Advanced runs of tier 7 started, played and saved.
## Tests marked "level designer" read the packs and segments of region 11, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_7_CARDS: Array = ["tower_woodpecker_post", "tower_nettle_hut", "sharp_beak", "tall_nettles"]
const TIER_7_ENEMIES: Array = ["potlid", "wobbler", "kettlehump"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_7_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(7), data, catalog, 7, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_7() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_7_in_run_json() -> void:
	assert_true(data.tiers.size() >= 7)
	assert_eq(data.tiers[6]["level"], &"r11_l6")
	assert_eq(data.tiers[6]["towers"], [&"woodpecker_post", &"nettle_hut"])
	assert_eq(data.tiers[6]["creatures"], [&"potlid", &"wobbler"])
	assert_eq(data.tiers[6]["bosses"], [&"kettlehump"])
	assert_eq(data.tiers[6]["grid"], "", "region 11 brings no map feature")
	assert_eq(data.bands[3].find(&"potlid"), data.bands[3].find(&"yawner") + 1, "Potlid sits after Yawner in band 4 (EXPANSION2 11.3)")
	assert_eq(data.bands[3].find(&"wobbler"), data.bands[3].find(&"potlid") + 1)
	for b: int in [0, 1, 2, 4, 5]:
		assert_false(data.bands[b].has(&"potlid") or data.bands[b].has(&"wobbler"), "band %d adds no tier 7 creature" % (b + 1))
	assert_eq(data.run_tier(7, true), 7)
	assert_eq(data.run_tier(7, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_region_11_creatures_do_not_hurt_towers_and_tier_7_keeps_tower_damage_from_tier_5() -> void:
	for id: StringName in [&"potlid", &"wobbler", &"kettlehump"]:
		assert_false(catalog.hurts_towers(id), "%s does not hurt towers" % id)
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 7), "tiers 5 and 6 are inside tier 7's content")


func test_kettlehump_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[6] as Dictionary)["creatures"].append("kettlehump")
	var found: String = "
".join(RunData.check(bad, catalog))
	assert_true(found.contains("kettlehump cannot be listed as a creature"), found)


func test_the_potlid_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[5] as Dictionary)["creatures"].append("potlid")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("potlid"), found)


# Cards

func test_the_tier_7_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(7)
	assert_eq(ids.size(), data.card_ids(6).size() + 4)
	assert_eq(ids.find(&"tower_woodpecker_post"), ids.find(&"tower_gingerbread_house") + 1, "after the Gingerbread House card")
	assert_eq(ids.find(&"tower_nettle_hut"), ids.find(&"tower_woodpecker_post") + 1)
	assert_eq(ids.find(&"sharp_beak"), ids.find(&"extra_icing") + 1, "after Extra Icing")
	assert_eq(ids.find(&"tall_nettles"), ids.find(&"sharp_beak") + 1)
	for id: String in TIER_7_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 7, "%s is tier 7" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 7:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 7).has(StringName(id)), "%s is in the tier 7 base pool" % id)
	assert_eq(data.pool({}, 7).size(), data.pool({}, 6).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_11() -> void:
	var post: Dictionary = data.card(&"tower_woodpecker_post")
	assert_eq([post["kind"], post["tower"], post["name"]], [&"tower", &"woodpecker_post", "Woodpecker Post"])
	assert_eq(post["text"], "You can build Woodpecker Posts for the rest of the run.")
	assert_eq([post["effects"][0]["type"], post["effects"][0]["tower"]], ["add_tower", "woodpecker_post"])
	var hut: Dictionary = data.card(&"tower_nettle_hut")
	assert_eq([hut["kind"], hut["tower"], hut["name"]], [&"tower", &"nettle_hut", "Nettle Hut"])
	assert_eq(hut["text"], "You can build Nettle Huts for the rest of the run.")
	assert_eq([hut["effects"][0]["type"], hut["effects"][0]["tower"]], ["add_tower", "nettle_hut"])


func test_the_perks_of_region_11() -> void:
	var beak: Dictionary = data.card(&"sharp_beak")
	assert_eq([beak["kind"], beak["tower"], beak["name"]], [&"perk", &"woodpecker_post", "Sharp Beak"])
	assert_eq(beak["text"], "Woodpecker Posts deal 2 more damage per hit.")
	assert_eq([beak["effects"][0]["type"], beak["effects"][0]["stat"], beak["effects"][0]["amount"]], ["tower_add", "damage", 2])
	var nettles: Dictionary = data.card(&"tall_nettles")
	assert_eq([nettles["kind"], nettles["tower"], nettles["name"]], [&"perk", &"nettle_hut", "Tall Nettles"])
	assert_eq(nettles["text"], "Nettle Huts reach 0.5 tiles further.")
	assert_eq([nettles["effects"][0]["type"], nettles["effects"][0]["stat"], nettles["effects"][0]["amount"]], ["tower_add", "reach", 50])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func test_sharp_beak_adds_damage_to_the_woodpecker_post_only() -> void:
	var post: TowerType = catalog.tower(&"woodpecker_post")
	assert_eq(post.kind, &"attack")
	assert_eq(post.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"sharp_beak")["effects"])
	for base: TowerStats in _blocks(post):
		var made: TowerStats = Modifiers.tower_stats(base, &"woodpecker_post", effects, true)
		assert_eq(made.damage, base.damage + 2)
		assert_eq(made.peck, base.peck, "the peck is unchanged")
		assert_eq(made.reach, base.reach, "the reach is unchanged")
		assert_eq(made.targets, base.targets, "the targets are unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
	var other: TowerStats = catalog.tower(&"sling_post").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"sling_post", effects, true).damage, other.damage, "it names the Woodpecker Post only")


func test_tall_nettles_adds_reach_to_the_nettle_hut_only() -> void:
	var hut: TowerType = catalog.tower(&"nettle_hut")
	assert_eq(hut.kind, &"attack")
	assert_eq(hut.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"tall_nettles")["effects"])
	for base: TowerStats in _blocks(hut):
		var made: TowerStats = Modifiers.tower_stats(base, &"nettle_hut", effects, true)
		assert_eq(made.reach, base.reach + 50)
		assert_eq(made.damage, base.damage, "the damage is unchanged")
		assert_eq(made.sting, base.sting, "the sting is unchanged")
		assert_eq(made.sting_ms, base.sting_ms, "the sting time is unchanged")
		assert_eq(made.splash, base.splash, "the splash is unchanged")
	var other: TowerStats = catalog.tower(&"bakery").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"bakery", effects, true).reach, other.reach, "it names the Nettle Hut only")


func test_has_stat_for_the_two_new_towers() -> void:
	for id: StringName in [&"woodpecker_post", &"nettle_hut"]:
		var tower: TowerType = catalog.tower(id)
		for stat: String in ["reach", "damage", "reload_ms", "health"]:
			assert_true(RunCards.has_stat(tower, stat), "%s has %s" % [id, stat])
		for stat: String in ["slow_pct", "boost_pct", "boost_damage"]:
			assert_false(RunCards.has_stat(tower, stat), "%s has no %s" % [id, stat])


func test_a_slow_perk_on_the_woodpecker_post_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == "sharp_beak":
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": "woodpecker_post", "stat": "slow_pct", "amount": 10}]
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("woodpecker_post has no slow_pct"), found)


func test_a_tower_card_missing_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var list: Array = bad["cards/cards.json"]["cards"]
	for i: int in list.size():
		if (list[i] as Dictionary)["id"] == "tower_nettle_hut":
			list.remove_at(i)
			break
	assert_true("\n".join(RunData.check(bad, catalog)).contains("nettle_hut needs 1 tower card"))


# Packs and maps (level designer's half)

func test_tier_7_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 7:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(4, 0)) >= 1, "a band 4 pack with the Potlid or the Wobbler")
	assert_eq(int(by_band.get(6, 0)), 2, "two band 6 packs for Kettlehump")
	for band: int in [1, 2, 3]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	var bosses: Array[Dictionary] = data.packs_of(6, &"kettlehump", 7)
	assert_eq(bosses.size(), 2)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "kettlehump", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"kettlehump", 6).size(), 0, "tier 6 has no Kettlehump pack")
	assert_true(data.boss_ids(7).has(&"kettlehump"))
	assert_false(data.boss_ids(6).has(&"kettlehump"))


func test_no_pack_below_tier_7_has_tier_7_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 7:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_7_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_7_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 7, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_7_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 7, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_region_11_reaches_tier_7_runs_only() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 7, true)
		assert_not_null(level)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(seen.has("potlid") or seen.has("wobbler"), "tier 7 maps bring a Potlid or a Wobbler")
	assert_true(seen.has("kettlehump"), "some tier 7 run reaches Kettlehump")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_7_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_7_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_7_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 7)
	for id: String in TIER_7_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_7_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(7, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_7_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(7), data, catalog, 7), "a normal run is refused at tier 7")


func test_a_run_below_tier_7_cannot_hold_a_tier_7_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(7), data, catalog, 6, true), "a tier 7 pool at tier 6")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_7() -> void:
	var a: RunSession = _midway(11, 7, 4)
	var b: RunSession = _midway(11, 7, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 7, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_7() -> void:
	var tier: int = data.run_tier(7, false)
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


func test_tier_7_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_7_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_7_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 7 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_7_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 7, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 7)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_11() -> void:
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
