# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 12 in the roguelite and the Advanced run (task E12.1c, docs/ARCHITECTURE.md 15.7, 15.21,
## 15.24, EXPANSION2 11), on the real files: tier 8 in run.json, the two tower cards and perks, the
## Pickpocket, Popthorn, Drumkin and Boomtum packs, and Advanced runs of tier 8 started, played and
## saved. Tests marked "level designer" read the packs and segments of region 12, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_8_CARDS: Array = ["tower_wishing_well", "tower_cuckoo_clock", "lucky_coins", "loud_cuckoo"]
const TIER_8_ENEMIES: Array = ["popthorn", "drumkin", "pickpocket", "boomtum"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_8_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(8), data, catalog, 8, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_8() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_8_in_run_json() -> void:
	assert_true(data.tiers.size() >= 8)
	assert_eq(data.tiers[7]["level"], &"r12_l6")
	assert_eq(data.tiers[7]["towers"], [&"wishing_well", &"cuckoo_clock"])
	assert_eq(data.tiers[7]["creatures"], [&"popthorn", &"drumkin", &"pickpocket"])
	assert_eq(data.tiers[7]["bosses"], [&"boomtum"])
	assert_eq(data.tiers[7]["grid"], "", "region 12 brings no map feature")
	assert_eq(data.bands[1].find(&"pickpocket"), data.bands[1].find(&"gnawler") + 1, "Pickpocket sits after Gnawler in band 2 (EXPANSION2 11.3)")
	assert_eq(data.bands[2].find(&"popthorn"), data.bands[2].find(&"leafcloak") + 1, "Popthorn sits after Leafcloak in band 3")
	assert_eq(data.bands[3].find(&"drumkin"), data.bands[3].find(&"wobbler") + 1, "Drumkin sits after Wobbler in band 4")
	for b: int in [0, 4, 5]:
		for id: StringName in [&"popthorn", &"drumkin", &"pickpocket"]:
			assert_false(data.bands[b].has(id), "band %d adds no tier 8 creature" % (b + 1))
	assert_false(data.bands[1].has(&"popthorn") or data.bands[1].has(&"drumkin"), "band 2 has only the Pickpocket")
	assert_false(data.bands[2].has(&"drumkin") or data.bands[2].has(&"pickpocket"), "band 3 has only the Popthorn")
	assert_false(data.bands[3].has(&"popthorn") or data.bands[3].has(&"pickpocket"), "band 4 has only the Drumkin")
	assert_eq(data.run_tier(8, true), 8)
	assert_eq(data.run_tier(8, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_popthorn_and_boomtum_hurt_towers_the_rest_of_region_12_does_not() -> void:
	for id: StringName in [&"popthorn", &"boomtum"]:
		assert_true(catalog.hurts_towers(id), "%s hurts towers" % id)
	for id: StringName in [&"drumkin", &"pickpocket"]:
		assert_false(catalog.hurts_towers(id), "%s does not hurt towers" % id)
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 8))


func test_boomtum_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[7] as Dictionary)["creatures"].append("boomtum")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("boomtum cannot be listed as a creature"), found)


func test_a_drumkin_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[6] as Dictionary)["creatures"].append("drumkin")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("drumkin"), found)


func test_a_popthorn_in_tier_4_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[3] as Dictionary)["creatures"].append("popthorn")
	(tier_list[7] as Dictionary)["creatures"].erase("popthorn")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("popthorn hurts towers, so it must be of a tier above 4"), found)


# Cards

func test_the_tier_8_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(8)
	assert_eq(ids.size(), data.card_ids(7).size() + 4)
	assert_eq(ids.find(&"tower_wishing_well"), ids.find(&"tower_nettle_hut") + 1, "after the Nettle Hut card")
	assert_eq(ids.find(&"tower_cuckoo_clock"), ids.find(&"tower_wishing_well") + 1)
	assert_eq(ids.find(&"lucky_coins"), ids.find(&"tall_nettles") + 1, "after Tall Nettles")
	assert_eq(ids.find(&"loud_cuckoo"), ids.find(&"lucky_coins") + 1)
	for id: String in TIER_8_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 8, "%s is tier 8" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 8:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 8).has(StringName(id)), "%s is in the tier 8 base pool" % id)
	assert_eq(data.pool({}, 8).size(), data.pool({}, 7).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_12() -> void:
	var well: Dictionary = data.card(&"tower_wishing_well")
	assert_eq([well["kind"], well["tower"], well["name"]], [&"tower", &"wishing_well", "Wishing Well"])
	assert_eq(well["text"], "You can build Wishing Wells for the rest of the run.")
	assert_eq([well["effects"][0]["type"], well["effects"][0]["tower"]], ["add_tower", "wishing_well"])
	var clock: Dictionary = data.card(&"tower_cuckoo_clock")
	assert_eq([clock["kind"], clock["tower"], clock["name"]], [&"tower", &"cuckoo_clock", "Cuckoo Clock"])
	assert_eq(clock["text"], "You can build Cuckoo Clocks for the rest of the run.")
	assert_eq([clock["effects"][0]["type"], clock["effects"][0]["tower"]], ["add_tower", "cuckoo_clock"])


func test_the_perks_of_region_12() -> void:
	var coins: Dictionary = data.card(&"lucky_coins")
	assert_eq([coins["kind"], coins["tower"], coins["name"]], [&"perk", &"wishing_well", "Lucky Coins"])
	assert_eq(coins["text"], "Wishing Wells reach 0.5 tiles further.")
	assert_eq([coins["effects"][0]["type"], coins["effects"][0]["stat"], coins["effects"][0]["amount"]], ["tower_add", "reach", 50])
	var cuckoo: Dictionary = data.card(&"loud_cuckoo")
	assert_eq([cuckoo["kind"], cuckoo["tower"], cuckoo["name"]], [&"perk", &"cuckoo_clock", "Loud Cuckoo"])
	assert_eq(cuckoo["text"], "Cuckoo Clocks reach 0.5 tiles further.")
	assert_eq([cuckoo["effects"][0]["type"], cuckoo["effects"][0]["stat"], cuckoo["effects"][0]["amount"]], ["tower_add", "reach", 50])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func _reach_perk_changes_only_reach(tower_id: StringName, card_id: StringName, other_id: StringName) -> void:
	var tower: TowerType = catalog.tower(tower_id)
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(card_id)["effects"])
	for base: TowerStats in _blocks(tower):
		var made: TowerStats = Modifiers.tower_stats(base, tower_id, effects, true)
		assert_eq(made.reach, base.reach + 50)
		assert_eq(made.damage, base.damage, "the damage is unchanged")
		# Modifiers.tower_stats keeps any reload at one tick or more (50 ms), so a Well's 0 reads 50.
		assert_eq(made.reload_ms, maxi(base.reload_ms, Sim.MS_PER_TICK), "the beat is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.well_pct, base.well_pct, "the Well's percent is unchanged")
		assert_eq(made.hold_ms, base.hold_ms, "the hold is unchanged")
	var other: TowerStats = catalog.tower(other_id).stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, other_id, effects, true).reach, other.reach, "it names its own tower only")


func test_lucky_coins_adds_reach_to_the_wishing_well_only() -> void:
	assert_eq(catalog.tower(&"wishing_well").kind, &"well")
	_reach_perk_changes_only_reach(&"wishing_well", &"lucky_coins", &"cuckoo_clock")


func test_loud_cuckoo_adds_reach_to_the_cuckoo_clock_only() -> void:
	assert_eq(catalog.tower(&"cuckoo_clock").kind, &"hold")
	_reach_perk_changes_only_reach(&"cuckoo_clock", &"loud_cuckoo", &"wishing_well")


func test_has_stat_for_the_two_new_towers() -> void:
	for id: StringName in [&"wishing_well", &"cuckoo_clock"]:
		var tower: TowerType = catalog.tower(id)
		for stat: String in ["reach", "health"]:
			assert_true(RunCards.has_stat(tower, stat), "%s has %s" % [id, stat])
		for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage"]:
			assert_false(RunCards.has_stat(tower, stat), "%s has no %s" % [id, stat])


func _refused(card_id: String, tower: String, stat: String) -> String:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == card_id:
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": tower, "stat": stat, "amount": 1}]
	return "\n".join(RunData.check(bad, catalog))


func test_a_damage_splash_or_targets_perk_on_the_two_towers_is_refused() -> void:
	for stat: String in ["damage", "splash", "targets", "reload_ms", "slow_pct"]:
		assert_true(_refused("lucky_coins", "wishing_well", stat).contains("wishing_well has no %s" % stat), "well, %s" % stat)
		assert_true(_refused("loud_cuckoo", "cuckoo_clock", stat).contains("cuckoo_clock has no %s" % stat), "clock, %s" % stat)


func test_a_tower_card_missing_is_refused() -> void:
	for id: String in ["wishing_well", "cuckoo_clock"]:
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


func test_tier_8_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 8:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(3, 0)) >= 1, "a band 3 pack with the Pickpocket or the Popthorn")
	assert_true(int(by_band.get(4, 0)) >= 1, "a band 4 pack with the Drumkin")
	assert_true(int(by_band.get(6, 0)) >= 1, "band 6 packs for Boomtum")
	for band: int in [1, 2]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	for enemy: String in ["pickpocket", "popthorn"]:
		var packs: Array[Dictionary] = _packs_with(enemy, 8)
		assert_true(packs.size() >= 1, "a tier 8 pack has the %s" % enemy)
		for pack: Dictionary in packs:
			assert_true(int(pack["band"]) >= 3, "the %s first shows in band 3 or later (%s)" % [enemy, pack["id"]])
	var drums: Array[Dictionary] = _packs_with("drumkin", 8)
	assert_true(drums.size() >= 1, "a tier 8 pack has the Drumkin")
	for pack: Dictionary in drums:
		assert_true(int(pack["band"]) >= 4, "the Drumkin first shows in band 4 or later (%s)" % pack["id"])
	var bosses: Array[Dictionary] = data.packs_of(6, &"boomtum", 8)
	assert_true(bosses.size() >= 1)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "boomtum", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"boomtum", 7).size(), 0, "tier 7 has no Boomtum pack")
	assert_true(data.boss_ids(8).has(&"boomtum"))
	assert_false(data.boss_ids(7).has(&"boomtum"))


func test_no_pack_below_tier_8_has_tier_8_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 8:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_8_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_8_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 8, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_8_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 8, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_region_12_reaches_tier_8_runs_only() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 8, true)
		assert_not_null(level)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(seen.has("pickpocket") or seen.has("popthorn") or seen.has("drumkin"), "tier 8 maps bring a new creature")
	assert_true(seen.has("boomtum"), "some tier 8 run reaches Boomtum")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6, 7]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_8_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_8_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_8_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 8)
	for id: String in TIER_8_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_8_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(8, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_8_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(8), data, catalog, 8), "a normal run is refused at tier 8")


func test_a_run_below_tier_8_cannot_hold_a_tier_8_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(8), data, catalog, 7, true), "a tier 8 pool at tier 7")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_8() -> void:
	var a: RunSession = _midway(11, 8, 4)
	var b: RunSession = _midway(11, 8, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 8, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_8() -> void:
	var tier: int = data.run_tier(8, false)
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


func test_tier_8_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_8_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_8_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 8 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_8_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 8, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 8)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_12() -> void:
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
