# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 15 in the roguelite and the Advanced run (task E15.1c, docs/ARCHITECTURE.md 15.7, 15.21,
## 15.24, EXPANSION2 11), on the real files: tier 11 in run.json, the two tower cards and perks, the
## Slippet, Goldnose and Grabblepaws packs, and Advanced runs of tier 11 started, played and saved.
## Tests marked "level designer" read the packs and segments of region 15, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_11_CARDS: Array = ["tower_library", "tower_fox_den", "quiet_please", "sharp_teeth"]
const TIER_11_ENEMIES: Array = ["goldnose", "slippet", "grabblepaws"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_11_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(11), data, catalog, 11, true)


# run.json

func test_the_real_files_pass_the_check_with_tier_11() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_11_in_run_json() -> void:
	assert_true(data.tiers.size() >= 11)
	assert_eq(data.tiers[10]["level"], &"r15_l6")
	assert_eq(data.tiers[10]["towers"], [&"library", &"fox_den"])
	assert_eq(data.tiers[10]["creatures"], [&"goldnose", &"slippet"])
	assert_eq(data.tiers[10]["bosses"], [&"grabblepaws"])
	assert_eq(data.tiers[10]["grid"], "", "region 15 brings no map character (EXPANSION2 4.6)")
	assert_eq(data.bands[2].find(&"slippet"), data.bands[2].find(&"dropper") + 1, "Slippet ends band 3 (EXPANSION2 11.3)")
	assert_eq(data.bands[2].back(), &"slippet")
	assert_eq(data.bands[3].find(&"goldnose"), data.bands[3].find(&"drumkin") + 1, "Goldnose ends band 4")
	assert_eq(data.bands[3].back(), &"fluffle", "Fluffle (tier 12) now ends band 4, right after Goldnose")
	for b: int in [0, 1, 3, 4, 5]:
		assert_false(data.bands[b].has(&"slippet"), "band %d adds no Slippet" % (b + 1))
	for b: int in [0, 1, 2, 4, 5]:
		assert_false(data.bands[b].has(&"goldnose"), "band %d adds no Goldnose" % (b + 1))
	assert_eq(data.run_tier(11, true), 11)
	assert_eq(data.run_tier(11, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_still_tier_5s() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)


func test_goldnose_and_grabblepaws_hurt_towers_the_slippet_does_not() -> void:
	for id: StringName in [&"goldnose", &"grabblepaws"]:
		assert_true(catalog.hurts_towers(id), "%s hurts towers" % id)
	assert_false(catalog.hurts_towers(&"slippet"), "the Slippet does not hurt towers")
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 11))


func test_grabblepaws_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[10] as Dictionary)["creatures"].append("grabblepaws")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("grabblepaws cannot be listed as a creature"), found)


func test_a_slippet_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[9] as Dictionary)["creatures"].append("slippet")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("slippet"), found)


func test_a_goldnose_in_tier_4_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[3] as Dictionary)["creatures"].append("goldnose")
	(tier_list[10] as Dictionary)["creatures"].erase("goldnose")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("goldnose hurts towers, so it must be of a tier above 4"), found)


func test_grabblepaws_as_a_tier_4_boss_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	var tier_list: Array = (bad["runs/run.json"] as Dictionary)["tiers"]
	(tier_list[3] as Dictionary)["bosses"].append("grabblepaws")
	(tier_list[10] as Dictionary)["bosses"].erase("grabblepaws")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("grabblepaws hurts towers, so it must be of a tier above 4"), found)


# Cards

func test_the_tier_11_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(11)
	assert_eq(ids.size(), data.card_ids(10).size() + 4)
	assert_eq(ids.find(&"tower_library"), ids.find(&"tower_kite_post") + 1, "after the Kite Post card")
	assert_eq(ids.find(&"tower_fox_den"), ids.find(&"tower_library") + 1)
	assert_eq(ids.find(&"quiet_please"), ids.find(&"long_string") + 1, "after Long String")
	assert_eq(ids.find(&"sharp_teeth"), ids.find(&"quiet_please") + 1)
	for id: String in TIER_11_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 11, "%s is tier 11" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 11:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 11).has(StringName(id)), "%s is in the tier 11 base pool" % id)
	assert_eq(data.pool({}, 11).size(), data.pool({}, 10).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_15() -> void:
	var lib: Dictionary = data.card(&"tower_library")
	assert_eq([lib["kind"], lib["tower"], lib["name"]], [&"tower", &"library", "Library"])
	assert_eq(lib["text"], "You can build Libraries for the rest of the run.")
	assert_eq([lib["effects"][0]["type"], lib["effects"][0]["tower"]], ["add_tower", "library"])
	var den: Dictionary = data.card(&"tower_fox_den")
	assert_eq([den["kind"], den["tower"], den["name"]], [&"tower", &"fox_den", "Fox Den"])
	assert_eq(den["text"], "You can build Fox Dens for the rest of the run.")
	assert_eq([den["effects"][0]["type"], den["effects"][0]["tower"]], ["add_tower", "fox_den"])


func test_the_perks_of_region_15() -> void:
	var quiet: Dictionary = data.card(&"quiet_please")
	assert_eq([quiet["kind"], quiet["tower"], quiet["name"]], [&"perk", &"library", "Quiet Please"])
	assert_eq(quiet["text"], "Libraries reach 0.5 tiles further.")
	assert_eq([quiet["effects"][0]["type"], quiet["effects"][0]["stat"], quiet["effects"][0]["amount"]], ["tower_add", "reach", 50])
	var teeth: Dictionary = data.card(&"sharp_teeth")
	assert_eq([teeth["kind"], teeth["tower"], teeth["name"]], [&"perk", &"fox_den", "Sharp Teeth"])
	assert_eq(teeth["text"], "Fox Dens deal 3 more damage per hit.")
	assert_eq([teeth["effects"][0]["type"], teeth["effects"][0]["stat"], teeth["effects"][0]["amount"]], ["tower_add", "damage", 3])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func test_quiet_please_adds_reach_to_the_library_only_and_keeps_the_hush() -> void:
	var tower: TowerType = catalog.tower(&"library")
	assert_eq(tower.kind, &"hush")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"quiet_please")["effects"])
	for base: TowerStats in _blocks(tower):
		assert_true(base.hush_ms > 0)
		var made: TowerStats = Modifiers.tower_stats(base, &"library", effects, true)
		assert_eq(made.reach, base.reach + 50)
		assert_eq(made.hush_ms, base.hush_ms, "the hush time is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.damage, 0, "a Library still has no damage")
		assert_eq(made.hits_air, base.hits_air, "the kinds it hushes are unchanged")
	var other: TowerStats = catalog.tower(&"fox_den").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"fox_den", effects, true).reach, other.reach, "it names its own tower only")


## The Fox Den's pounce (sim Battle._hit, EXPANSION2 6.14): (damage + Bakery bonus + card bonus)
## times pounce_pct over 100, then armor. A perk adds to the stat block's damage, so it is tripled
## against a slowed, held, hovering or frightened walker, as the doc says: Sharp Teeth is worth 9
## against one and 3 against any other.
func test_sharp_teeth_adds_damage_to_the_fox_den_only_before_the_pounce_triple() -> void:
	var tower: TowerType = catalog.tower(&"fox_den")
	assert_eq(tower.kind, &"attack")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"sharp_teeth")["effects"])
	for base: TowerStats in _blocks(tower):
		assert_eq(base.pounce_pct, 300)
		var made: TowerStats = Modifiers.tower_stats(base, &"fox_den", effects, true)
		assert_eq(made.damage, base.damage + 3)
		assert_eq(made.pounce_pct, 300, "the pounce is unchanged")
		assert_eq(made.reach, base.reach, "the reach is unchanged")
		assert_eq(made.reload_ms, base.reload_ms, "the beat is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.hits_air, base.hits_air, "the kinds it hits are unchanged")
		assert_eq(Sim.pct_half_up(made.damage, made.pounce_pct), Sim.pct_half_up(base.damage, 300) + 9, "the perk is tripled against a pounced creature")
	var other: TowerStats = catalog.tower(&"dovecote").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"dovecote", effects, true).damage, other.damage, "it names its own tower only")


func test_has_stat_for_the_library_it_does_no_damage() -> void:
	var tower: TowerType = catalog.tower(&"library")
	for stat: String in ["reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "library has %s" % stat)
	for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage", "hush_ms"]:
		assert_false(RunCards.has_stat(tower, stat), "library has no %s" % stat)


func test_has_stat_for_the_fox_den() -> void:
	var tower: TowerType = catalog.tower(&"fox_den")
	for stat: String in ["damage", "reload_ms", "reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "fox_den has %s" % stat)
	for stat: String in ["slow_pct", "boost_pct", "boost_damage", "pounce_pct"]:
		assert_false(RunCards.has_stat(tower, stat), "fox_den has no %s" % stat)


func _refused(card_id: String, tower: String, stat: String) -> String:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == card_id:
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": tower, "stat": stat, "amount": 1}]
	return "\n".join(RunData.check(bad, catalog))


func test_a_damage_splash_or_targets_perk_on_the_library_is_refused() -> void:
	for stat: String in ["damage", "splash", "targets", "reload_ms", "slow_pct"]:
		assert_true(_refused("quiet_please", "library", stat).contains("library has no %s" % stat), "library, %s" % stat)


func test_a_slow_perk_on_the_fox_den_is_refused() -> void:
	for stat: String in ["slow_pct", "boost_pct"]:
		assert_true(_refused("sharp_teeth", "fox_den", stat).contains("fox_den has no %s" % stat), "fox_den, %s" % stat)


func test_a_tower_card_missing_is_refused() -> void:
	for id: String in ["library", "fox_den"]:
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


func test_tier_11_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 11:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(3, 0)) >= 1, "a band 3 pack with the Slippet")
	assert_true(int(by_band.get(4, 0)) >= 1, "a band 4 pack with Goldnose")
	assert_true(int(by_band.get(6, 0)) >= 1, "band 6 packs for Grabblepaws")
	for band: int in [1, 2]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	for pair: Array in [["slippet", 3], ["goldnose", 4]]:
		var enemy: String = pair[0]
		var packs: Array[Dictionary] = _packs_with(enemy, 11)
		assert_true(packs.size() >= 1, "a tier 11 pack has the %s" % enemy)
		for pack: Dictionary in packs:
			assert_true(int(pack["band"]) >= int(pair[1]), "the %s first shows in band %d or later (%s)" % [enemy, pair[1], pack["id"]])
	var bosses: Array[Dictionary] = data.packs_of(6, &"grabblepaws", 11)
	assert_true(bosses.size() >= 1)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "grabblepaws", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"grabblepaws", 10).size(), 0, "tier 10 has no Grabblepaws pack")
	assert_true(data.boss_ids(11).has(&"grabblepaws"))
	assert_false(data.boss_ids(10).has(&"grabblepaws"))


func test_no_pack_below_tier_11_has_tier_11_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 11:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_11_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_11_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 11, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_11_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 11, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_region_15_reaches_tier_11_runs_only() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 11, true)
		assert_not_null(level)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(seen.has("slippet") or seen.has("goldnose"), "tier 11 maps bring a new creature")
	assert_true(seen.has("grabblepaws"), "some tier 11 run reaches Grabblepaws")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6, 7, 8, 9, 10]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_11_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_11_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_11_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 11)
	for id: String in TIER_11_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_11_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(11, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_11_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(11), data, catalog, 11), "a normal run is refused at tier 11")


func test_a_run_below_tier_11_cannot_hold_a_tier_11_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(11), data, catalog, 10, true), "a tier 11 pool at tier 9")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_11() -> void:
	var a: RunSession = _midway(11, 11, 4)
	var b: RunSession = _midway(11, 11, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 11, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_11() -> void:
	var tier: int = data.run_tier(11, false)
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


func test_tier_11_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_11_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_11_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 11 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_11_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 11, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 11)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_15() -> void:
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
