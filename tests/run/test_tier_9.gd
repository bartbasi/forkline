# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 13 in the roguelite and the Advanced run (task E13.1c, docs/ARCHITECTURE.md 15.7, 15.20,
## 15.21, 15.24, EXPANSION2 11), on the real files: tier 9 in run.json, the two tower cards and
## perks, the stepping stone grid character, the Stiltwalker and Highstep packs, and Advanced runs
## of tier 9 started, played and saved. Tests marked "level designer" read the packs and segments
## of region 13, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_9_CARDS: Array = ["tower_gatehouse", "tower_dovecote", "stout_hinges", "swift_doves"]
const TIER_9_ENEMIES: Array = ["stiltwalker", "highstep"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_9_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(9), data, catalog, 9, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_9() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_9_in_run_json() -> void:
	assert_true(data.tiers.size() >= 9)
	assert_eq(data.tiers[8]["level"], &"r13_l6")
	assert_eq(data.tiers[8]["towers"], [&"gatehouse", &"dovecote"])
	assert_eq(data.tiers[8]["creatures"], [&"stiltwalker"])
	assert_eq(data.tiers[8]["bosses"], [&"highstep"])
	assert_eq(data.tiers[8]["grid"], "S", "region 13 brings the stepping stones")
	assert_eq(data.bands[2].find(&"stiltwalker"), data.bands[2].find(&"popthorn") + 1, "Stiltwalker sits after Popthorn in band 3 (EXPANSION2 11.3)")
	for b: int in [0, 1, 3, 4, 5]:
		assert_false(data.bands[b].has(&"stiltwalker"), "band %d adds no Stiltwalker" % (b + 1))
	assert_eq(data.run_tier(9, true), 9)
	assert_eq(data.run_tier(9, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_the_stiltwalker_and_highstep_do_not_hurt_towers_so_tier_9_adds_none() -> void:
	for id: StringName in [&"stiltwalker", &"highstep"]:
		assert_false(catalog.hurts_towers(id), "%s does not hurt towers" % id)
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 9), "the run keeps tier 5's Gnawler")


func test_the_stone_character_is_a_tier_9_feature_in_one_tier_only() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[4] as Dictionary)["grid"] = "S"
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("S is in more than one tier"), found)
	assert_true(RunData.TIER_FEATURES.contains("S"))
	assert_eq(RunSegments.ROAD_CHARS, LevelData.ROAD_CHARS, "S is a road character of both")


func test_highstep_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[8] as Dictionary)["creatures"].append("highstep")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("highstep cannot be listed as a creature"), found)


func test_a_stiltwalker_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[7] as Dictionary)["creatures"].append("stiltwalker")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("stiltwalker"), found)


# Cards

func test_the_tier_9_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(9)
	assert_eq(ids.size(), data.card_ids(8).size() + 4)
	assert_eq(ids.find(&"tower_gatehouse"), ids.find(&"tower_cuckoo_clock") + 1, "after the Cuckoo Clock card")
	assert_eq(ids.find(&"tower_dovecote"), ids.find(&"tower_gatehouse") + 1)
	assert_eq(ids.find(&"stout_hinges"), ids.find(&"loud_cuckoo") + 1, "after Loud Cuckoo")
	assert_eq(ids.find(&"swift_doves"), ids.find(&"stout_hinges") + 1)
	for id: String in TIER_9_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 9, "%s is tier 9" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 9:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 9).has(StringName(id)), "%s is in the tier 9 base pool" % id)
	assert_eq(data.pool({}, 9).size(), data.pool({}, 8).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_13() -> void:
	var gate: Dictionary = data.card(&"tower_gatehouse")
	assert_eq([gate["kind"], gate["tower"], gate["name"]], [&"tower", &"gatehouse", "Gatehouse"])
	assert_eq(gate["text"], "You can build Gatehouses for the rest of the run.")
	assert_eq([gate["effects"][0]["type"], gate["effects"][0]["tower"]], ["add_tower", "gatehouse"])
	var dove: Dictionary = data.card(&"tower_dovecote")
	assert_eq([dove["kind"], dove["tower"], dove["name"]], [&"tower", &"dovecote", "Dovecote"])
	assert_eq(dove["text"], "You can build Dovecotes for the rest of the run.")
	assert_eq([dove["effects"][0]["type"], dove["effects"][0]["tower"]], ["add_tower", "dovecote"])


func test_the_perks_of_region_13() -> void:
	var hinges: Dictionary = data.card(&"stout_hinges")
	assert_eq([hinges["kind"], hinges["tower"], hinges["name"]], [&"perk", &"gatehouse", "Stout Hinges"])
	assert_eq(hinges["text"], "Gatehouses reach 1 tile further.")
	assert_eq([hinges["effects"][0]["type"], hinges["effects"][0]["stat"], hinges["effects"][0]["amount"]], ["tower_add", "reach", 100])
	var doves: Dictionary = data.card(&"swift_doves")
	assert_eq([doves["kind"], doves["tower"], doves["name"]], [&"perk", &"dovecote", "Swift Doves"])
	assert_eq(doves["text"], "Dovecotes deal 8 more damage per hit.")
	assert_eq([doves["effects"][0]["type"], doves["effects"][0]["stat"], doves["effects"][0]["amount"]], ["tower_add", "damage", 8])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func test_stout_hinges_adds_reach_to_the_gatehouse_only() -> void:
	var tower: TowerType = catalog.tower(&"gatehouse")
	assert_eq(tower.kind, &"guard")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"stout_hinges")["effects"])
	for base: TowerStats in _blocks(tower):
		var made: TowerStats = Modifiers.tower_stats(base, &"gatehouse", effects, true)
		assert_eq(made.reach, base.reach + 100)
		assert_eq(made.sturdy_pct, base.sturdy_pct, "the sturdy percent is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.damage, 0, "a Gatehouse still has no damage")
	var other: TowerStats = catalog.tower(&"dovecote").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"dovecote", effects, true).reach, other.reach, "it names its own tower only")


func test_swift_doves_adds_damage_to_the_dovecote_only_and_keeps_the_whole_map() -> void:
	var tower: TowerType = catalog.tower(&"dovecote")
	assert_eq(tower.kind, &"attack")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"swift_doves")["effects"])
	for base: TowerStats in _blocks(tower):
		assert_true(base.whole_map)
		var made: TowerStats = Modifiers.tower_stats(base, &"dovecote", effects, true)
		assert_eq(made.damage, base.damage + 8)
		assert_true(made.whole_map, "the whole map stays")
		assert_eq(made.reach, 0, "a whole map block holds no reach")
		assert_eq(made.reload_ms, base.reload_ms, "the beat is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.targets, base.targets, "the targets are unchanged")
	var other: TowerStats = catalog.tower(&"gatehouse").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"gatehouse", effects, true).damage, other.damage, "it names its own tower only")


func test_has_stat_for_the_gatehouse() -> void:
	var tower: TowerType = catalog.tower(&"gatehouse")
	for stat: String in ["reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "gatehouse has %s" % stat)
	for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage"]:
		assert_false(RunCards.has_stat(tower, stat), "gatehouse has no %s" % stat)


func test_has_stat_for_the_dovecote_it_has_no_reach_and_no_splash() -> void:
	var tower: TowerType = catalog.tower(&"dovecote")
	for stat: String in ["damage", "reload_ms", "health", "targets"]:
		assert_true(RunCards.has_stat(tower, stat), "dovecote has %s" % stat)
	for stat: String in ["reach", "splash", "slow_pct", "boost_pct", "boost_damage"]:
		assert_false(RunCards.has_stat(tower, stat), "dovecote has no %s" % stat)


func _refused(card_id: String, tower: String, stat: String) -> String:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == card_id:
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": tower, "stat": stat, "amount": 1}]
	return "\n".join(RunData.check(bad, catalog))


func test_a_damage_splash_or_targets_perk_on_the_gatehouse_is_refused() -> void:
	for stat: String in ["damage", "splash", "targets", "reload_ms", "slow_pct"]:
		assert_true(_refused("stout_hinges", "gatehouse", stat).contains("gatehouse has no %s" % stat), "gatehouse, %s" % stat)


func test_a_reach_or_splash_perk_on_the_dovecote_is_refused() -> void:
	for stat: String in ["reach", "splash", "slow_pct"]:
		assert_true(_refused("swift_doves", "dovecote", stat).contains("dovecote has no %s" % stat), "dovecote, %s" % stat)


func test_a_tower_card_missing_is_refused() -> void:
	for id: String in ["gatehouse", "dovecote"]:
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


func test_tier_9_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 9:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(3, 0)) >= 1, "a band 3 pack with the Stiltwalker")
	assert_true(int(by_band.get(6, 0)) >= 1, "band 6 packs for Highstep")
	for band: int in [1, 2]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	var stilts: Array[Dictionary] = _packs_with("stiltwalker", 9)
	assert_true(stilts.size() >= 1, "a tier 9 pack has the Stiltwalker")
	for pack: Dictionary in stilts:
		assert_true(int(pack["band"]) >= 3, "the Stiltwalker first shows in band 3 or later (%s)" % pack["id"])
	var bosses: Array[Dictionary] = data.packs_of(6, &"highstep", 9)
	assert_true(bosses.size() >= 1)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "highstep", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"highstep", 8).size(), 0, "tier 8 has no Highstep pack")
	assert_true(data.boss_ids(9).has(&"highstep"))
	assert_false(data.boss_ids(8).has(&"highstep"))


func test_no_pack_below_tier_9_has_tier_9_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 9:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_9_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_9_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 9, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_9_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 9, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_stepping_stones_and_region_13_reach_tier_9_runs_only() -> void:
	var stones_seen: bool = false
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 9, true)
		assert_not_null(level)
		for row: int in level.rows:
			for column: int in Sim.MAP_COLUMNS:
				stones_seen = stones_seen or level.grid[row][column] == "S"
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(stones_seen, "some tier 9 map has stepping stones")
	assert_true(seen.has("stiltwalker"), "tier 9 maps bring the Stiltwalker")
	assert_true(seen.has("highstep"), "some tier 9 run reaches Highstep")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6, 7, 8]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for row: int in level.rows:
				for column: int in Sim.MAP_COLUMNS:
					assert_ne(level.grid[row][column], "S", "seed %d tier %d has no stepping stones" % [run_seed, tier])
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_9_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_9_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_9_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 9)
	for id: String in TIER_9_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_9_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(9, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_9_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(9), data, catalog, 9), "a normal run is refused at tier 9")


func test_a_run_below_tier_9_cannot_hold_a_tier_9_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(9), data, catalog, 8, true), "a tier 9 pool at tier 8")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_9() -> void:
	var a: RunSession = _midway(11, 9, 4)
	var b: RunSession = _midway(11, 9, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 9, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_9() -> void:
	var tier: int = data.run_tier(9, false)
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


func test_tier_9_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_9_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_9_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 9 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_9_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 9, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 9)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_13() -> void:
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
