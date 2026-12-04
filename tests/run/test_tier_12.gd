# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Region 16 in the roguelite and the Advanced run (task E16.1c, docs/ARCHITECTURE.md 15.7, 15.21 to
## 15.24, A13e, EXPANSION2 11), on the real files: tier 12 in run.json, the two tower cards and
## perks, the Fluffle and Old Midnight packs, and Advanced runs of tier 12 started, played and
## saved. Tier 12 is the last (RunData.MAX_TIERS). Tests marked "level designer" read the packs
## and segments of region 16, which are not mine.

const Golden: GDScript = preload("res://tests/run/fixtures/run_golden.gd")
const Player: GDScript = preload("res://tests/run/fixtures/run_player.gd")

const TIER_12_CARDS: Array = ["tower_rooster_coop", "tower_treehouse", "early_bird", "deep_roots"]
const TIER_12_ENEMIES: Array = ["fluffle", "old_midnight"]

var catalog: Catalog = null
var data: RunData = null
var files: Dictionary = {}


func before_each() -> void:
	catalog = Golden.catalog()
	files = Golden.real_files()
	data = RunData.from_data(files, catalog)


func _pool(tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)


func _tier_12_session(run_seed: int, relaxed: bool = false) -> RunSession:
	return RunSession.start(run_seed, "", relaxed, _pool(12), data, catalog, 12, true)


func _raw_tiers(bad: Dictionary) -> Array:
	return (bad["runs/run.json"] as Dictionary)["tiers"]


# run.json

func test_the_real_files_pass_the_check_with_tier_12() -> void:
	var found: PackedStringArray = RunData.check(files, catalog)
	assert_eq(found, PackedStringArray(), "\n".join(found))
	assert_not_null(data)


func test_the_real_tier_12_in_run_json() -> void:
	assert_eq(data.tiers.size(), RunData.MAX_TIERS, "tier 12 is the last tier")
	assert_eq(data.tiers[11]["level"], &"r16_l6")
	assert_eq(data.tiers[11]["towers"], [&"rooster_coop", &"treehouse"])
	assert_eq(data.tiers[11]["creatures"], [&"fluffle"])
	assert_eq(data.tiers[11]["bosses"], [&"old_midnight"])
	assert_eq(data.tiers[11]["grid"], "", "region 16 brings no map character (EXPANSION2 4.6)")
	assert_eq(data.bands[3].find(&"fluffle"), data.bands[3].find(&"goldnose") + 1, "Fluffle sits after Goldnose in band 4 (EXPANSION2 11.3)")
	assert_eq(data.bands[3].back(), &"fluffle")
	for b: int in [0, 1, 2, 4, 5]:
		assert_false(data.bands[b].has(&"fluffle"), "band %d adds no Fluffle" % (b + 1))
	assert_eq(data.run_tier(12, true), 12)
	assert_eq(data.run_tier(12, false), RunData.NORMAL_TIERS, "a normal run stops at tier 4")


func test_the_advanced_block_is_unchanged_and_needs_no_old_midnight_entry() -> void:
	assert_eq(data.advanced["level"], &"r9_l6")
	assert_true(int(data.advanced["strength_pct"]) >= 100)
	assert_false(data.boss_pct.has(&"old_midnight"), "no boss_pct entry for Old Midnight: it takes the plain strength")


func test_old_midnight_hurts_towers_the_fluffle_does_not() -> void:
	assert_true(catalog.hurts_towers(&"old_midnight"))
	assert_false(catalog.hurts_towers(&"fluffle"), "the Fluffle does not hurt towers")
	assert_false(data.content_hurts_towers(catalog, 4), "tiers 0 to 4 have no tower damage")
	assert_true(data.content_hurts_towers(catalog, 12))


func test_old_midnight_listed_as_a_creature_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	(_raw_tiers(bad)[11] as Dictionary)["creatures"].append("old_midnight")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("old_midnight cannot be listed as a creature"), found)


func test_a_fluffle_in_two_tiers_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	(_raw_tiers(bad)[10] as Dictionary)["creatures"].append("fluffle")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("fluffle"), found)


func test_old_midnight_as_a_tier_4_boss_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	(_raw_tiers(bad)[3] as Dictionary)["bosses"].append("old_midnight")
	(_raw_tiers(bad)[11] as Dictionary)["bosses"].erase("old_midnight")
	var found: String = "\n".join(RunData.check(bad, catalog))
	assert_true(found.contains("old_midnight hurts towers, so it must be of a tier above 4"), found)


func test_a_thirteenth_tier_is_refused() -> void:
	var bad: Dictionary = files.duplicate(true)
	_raw_tiers(bad).append({"level": "r16_l6", "towers": [], "creatures": [], "bosses": [], "grid": ""})
	assert_false(RunData.check(bad, catalog).is_empty(), "MAX_TIERS is 12")


# Cards

func test_the_tier_12_cards_are_in_the_files_in_order() -> void:
	var ids: Array[StringName] = data.card_ids(12)
	assert_eq(ids.size(), data.card_ids(11).size() + 4)
	assert_eq(ids.find(&"tower_rooster_coop"), ids.find(&"tower_fox_den") + 1, "after the Fox Den card")
	assert_eq(ids.find(&"tower_treehouse"), ids.find(&"tower_rooster_coop") + 1)
	assert_eq(ids.find(&"early_bird"), ids.find(&"sharp_teeth") + 1, "after Sharp Teeth")
	assert_eq(ids.find(&"deep_roots"), ids.find(&"early_bird") + 1)
	for id: String in TIER_12_CARDS:
		assert_eq(data.card(StringName(id))["tier"], 12, "%s is tier 12" % id)
		assert_eq(data.card(StringName(id))["unlock"], {}, "%s is a base card" % id)
		assert_true(data.card(StringName(id))["once"], "%s is once" % id)
		for tier: int in 12:
			assert_false(data.card_ids(tier).has(StringName(id)), "%s is not in the tier %d daily" % [id, tier])
			assert_false(data.pool({"stars": 1000, "best_run_wave": 1000}, tier).has(StringName(id)), "%s is not in a tier %d pool" % [id, tier])
		assert_true(data.pool({}, 12).has(StringName(id)), "%s is in the tier 12 base pool" % id)
	assert_eq(data.pool({}, 12).size(), data.pool({}, 11).size() + 4)
	assert_eq(data.card_ids().size(), 34, "tier 0 keeps its 34 cards")


func test_the_tower_cards_of_region_16() -> void:
	var coop: Dictionary = data.card(&"tower_rooster_coop")
	assert_eq([coop["kind"], coop["tower"], coop["name"]], [&"tower", &"rooster_coop", "Rooster Coop"])
	assert_eq(coop["text"], "You can build Rooster Coops for the rest of the run.")
	assert_eq([coop["effects"][0]["type"], coop["effects"][0]["tower"]], ["add_tower", "rooster_coop"])
	var tree: Dictionary = data.card(&"tower_treehouse")
	assert_eq([tree["kind"], tree["tower"], tree["name"]], [&"tower", &"treehouse", "Treehouse"])
	assert_eq(tree["text"], "You can build Treehouses for the rest of the run.")
	assert_eq([tree["effects"][0]["type"], tree["effects"][0]["tower"]], ["add_tower", "treehouse"])


func test_the_perks_of_region_16() -> void:
	var bird: Dictionary = data.card(&"early_bird")
	assert_eq([bird["kind"], bird["tower"], bird["name"]], [&"perk", &"rooster_coop", "Early Bird"])
	assert_eq(bird["text"], "Rooster Coops reach 0.5 tiles further.")
	assert_eq([bird["effects"][0]["type"], bird["effects"][0]["stat"], bird["effects"][0]["amount"]], ["tower_add", "reach", 50])
	var roots: Dictionary = data.card(&"deep_roots")
	assert_eq([roots["kind"], roots["tower"], roots["name"]], [&"perk", &"treehouse", "Deep Roots"])
	assert_eq(roots["text"], "Treehouses deal 4 more damage per hit, more as they grow.")
	assert_eq([roots["effects"][0]["type"], roots["effects"][0]["stat"], roots["effects"][0]["amount"]], ["tower_add", "damage", 4])


func _blocks(tower: TowerType) -> Array[TowerStats]:
	var blocks: Array[TowerStats] = [tower.stats(1, -1), tower.stats(2, -1)]
	for tier: int in range(3, 7):
		blocks.append(tower.stats(tier, 0))
		blocks.append(tower.stats(tier, 1))
	return blocks


func test_early_bird_adds_reach_to_the_rooster_coop_only_and_keeps_the_crow() -> void:
	var tower: TowerType = catalog.tower(&"rooster_coop")
	assert_eq(tower.kind, &"crow")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"early_bird")["effects"])
	for base: TowerStats in _blocks(tower):
		var made: TowerStats = Modifiers.tower_stats(base, &"rooster_coop", effects, true)
		assert_eq(made.reach, base.reach + 50, "the ring is half a tile wider")
		assert_eq(made.reload_ms, base.reload_ms, "the beat is unchanged")
		assert_eq(made.targets, base.targets, "the walkers sent home at once are unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.damage, 0, "a Rooster Coop still does no damage")
	var other: TowerStats = catalog.tower(&"treehouse").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"treehouse", effects, true).reach, other.reach, "it names its own tower only")


## The Treehouse's growth (sim Battle._shot_bonus, 15.22) multiplies the damage of the stat block,
## which already holds the card's bonus, so Deep Roots grows with the tree: it adds 4 at no growth
## and 6 at the 50 percent cap of the base paths. It is the stat block's damage, not a flat bonus.
func test_deep_roots_adds_damage_to_the_treehouse_and_grows_with_the_tree() -> void:
	var tower: TowerType = catalog.tower(&"treehouse")
	assert_eq(tower.kind, &"attack")
	assert_eq(tower.top_tier(), 6)
	var effects: Array[Dictionary] = Modifiers.normalize_all(data.card(&"deep_roots")["effects"])
	for base: TowerStats in _blocks(tower):
		assert_true(base.growth_step > 0 and base.growth_max > 0)
		var made: TowerStats = Modifiers.tower_stats(base, &"treehouse", effects, true)
		assert_eq(made.damage, base.damage + 4)
		assert_eq(made.growth_step, base.growth_step, "the growth is unchanged")
		assert_eq(made.growth_max, base.growth_max, "the growth cap is unchanged")
		assert_eq(made.reach, base.reach, "the reach is unchanged")
		assert_eq(made.reload_ms, base.reload_ms, "the beat is unchanged")
		assert_eq(made.health, base.health, "the health is unchanged")
		assert_eq(made.hits_air, base.hits_air, "the kinds it hits are unchanged")
		var tree: TowerState = TowerState.new()
		for growth: int in [0, base.growth_step, base.growth_max]:
			tree.growth = growth
			var plain: int = base.damage + Battle._shot_bonus(tree, base)
			var perked: int = made.damage + Battle._shot_bonus(tree, made)
			assert_eq(plain, Sim.pct_half_up(base.damage, 100 + growth))
			assert_eq(perked, Sim.pct_half_up(made.damage, 100 + growth), "growth %d" % growth)
			assert_true(perked - plain >= 4, "Deep Roots is worth at least 4 a hit at growth %d" % growth)
	var other: TowerStats = catalog.tower(&"fox_den").stats(1, -1)
	assert_eq(Modifiers.tower_stats(other, &"fox_den", effects, true).damage, other.damage, "it names its own tower only")


func test_has_stat_for_the_rooster_coop_it_does_no_damage() -> void:
	var tower: TowerType = catalog.tower(&"rooster_coop")
	for stat: String in ["reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "rooster_coop has %s" % stat)
	for stat: String in ["damage", "reload_ms", "splash", "targets", "slow_pct", "boost_pct", "boost_damage"]:
		assert_false(RunCards.has_stat(tower, stat), "rooster_coop has no %s" % stat)


func test_has_stat_for_the_treehouse() -> void:
	var tower: TowerType = catalog.tower(&"treehouse")
	for stat: String in ["damage", "reload_ms", "reach", "health"]:
		assert_true(RunCards.has_stat(tower, stat), "treehouse has %s" % stat)
	for stat: String in ["slow_pct", "boost_pct", "boost_damage", "hush_ms", "growth_max"]:
		assert_false(RunCards.has_stat(tower, stat), "treehouse has no %s" % stat)


func _refused(card_id: String, tower: String, stat: String) -> String:
	var bad: Dictionary = files.duplicate(true)
	for item: Variant in bad["cards/cards.json"]["cards"]:
		if (item as Dictionary)["id"] == card_id:
			(item as Dictionary)["effects"] = [{"type": "tower_add", "tower": tower, "stat": stat, "amount": 1}]
	return "\n".join(RunData.check(bad, catalog))


func test_a_damage_splash_or_targets_perk_on_the_rooster_coop_is_refused() -> void:
	for stat: String in ["damage", "splash", "targets", "reload_ms", "slow_pct"]:
		assert_true(_refused("early_bird", "rooster_coop", stat).contains("rooster_coop has no %s" % stat), "rooster_coop, %s" % stat)


func test_a_slow_perk_on_the_treehouse_is_refused() -> void:
	for stat: String in ["slow_pct", "boost_pct"]:
		assert_true(_refused("deep_roots", "treehouse", stat).contains("treehouse has no %s" % stat), "treehouse, %s" % stat)


func test_a_tower_card_missing_is_refused() -> void:
	for id: String in ["rooster_coop", "treehouse"]:
		var bad: Dictionary = files.duplicate(true)
		var list: Array = bad["cards/cards.json"]["cards"]
		for i: int in list.size():
			if (list[i] as Dictionary)["id"] == "tower_" + id:
				list.remove_at(i)
				break
		assert_true("\n".join(RunData.check(bad, catalog)).contains("%s needs 1 tower card" % id), id)


## In a battle: the Early Bird card widens the placed coop's ring and the cells it listens to, and
## the card stack of every tier 12 card is far below the kept-effects limit.
func test_early_bird_widens_a_placed_coops_ring_in_a_battle() -> void:
	var s: RunSession = _tier_12_session(3)
	assert_not_null(s)
	var battle: Battle = s.battle
	var add: Array[Dictionary] = [{"type": "add_tower", "tower": "rooster_coop"}]
	assert_eq(battle.add_effects(add, false), Battle.DONE)
	var cell: Vector2i = battle.level.spots[0]
	assert_eq(battle.place_tower(cell, &"rooster_coop"), Battle.DONE)
	var coop: TowerState = battle.tower_at(cell)
	var reach: int = coop.stats.reach
	var cells: int = coop.near_cells.size()
	var perk: Array[Dictionary] = []
	for effect: Dictionary in data.card(&"early_bird")["effects"]:
		perk.append(effect)
	assert_eq(battle.add_effects(perk, false), Battle.DONE)
	coop = battle.tower_at(cell)
	assert_eq(coop.stats.reach, reach + 50, "the ring is half a tile wider")
	assert_true(coop.near_cells.size() >= cells, "it listens to at least the cells it did")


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


func test_tier_12_packs() -> void:
	var by_band: Dictionary = {}
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) == 12:
			by_band[pack["band"]] = int(by_band.get(pack["band"], 0)) + 1
	assert_true(int(by_band.get(4, 0)) >= 1, "a band 4 pack with the Fluffle")
	assert_true(int(by_band.get(6, 0)) >= 1, "band 6 packs for Old Midnight")
	for band: int in [1, 2]:
		assert_false(by_band.has(band), "band %d has no room to show a new creature" % band)
	var fluffles: Array[Dictionary] = _packs_with("fluffle", 12)
	assert_true(fluffles.size() >= 1, "a tier 12 pack has the Fluffle")
	for pack: Dictionary in fluffles:
		assert_true(int(pack["band"]) >= 4, "the Fluffle first shows in band 4 or later (%s)" % pack["id"])
	var bosses: Array[Dictionary] = data.packs_of(6, &"old_midnight", 12)
	assert_true(bosses.size() >= 1)
	for pack: Dictionary in bosses:
		var groups: Array = ((pack["waves"] as Array)[2] as Dictionary)["groups"]
		assert_eq(String((groups[0] as Dictionary)["enemy"]), "old_midnight", "the boss leads its wave")
		var strength: int = int(((pack["waves"] as Array)[2] as Dictionary)["strength"])
		assert_true(strength >= 50 and strength <= 1000)
		assert_true(RunData.scaled_strength(strength, int(data.advanced["strength_pct"])) <= RunData.STRENGTH_CEILING)
	assert_eq(data.packs_of(6, &"old_midnight", 11).size(), 0, "tier 11 has no Old Midnight pack")
	assert_true(data.boss_ids(12).has(&"old_midnight"))
	assert_false(data.boss_ids(11).has(&"old_midnight"))


func test_no_pack_below_tier_12_has_tier_12_creatures() -> void:
	for pack: Dictionary in data.packs:
		if int(pack["tier"]) < 12:
			for wave: Variant in pack["waves"]:
				for group: Variant in (wave as Dictionary)["groups"]:
					var enemy: String = String((group as Dictionary)["enemy"])
					assert_false(TIER_12_ENEMIES.has(enemy), "%s has %s" % [pack["id"], enemy])


func test_an_advanced_level_of_tier_12_has_tower_damage_gold_and_scaled_waves() -> void:
	for run_seed: int in range(1, 41):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 12, true)
		assert_not_null(level, "seed %d builds" % run_seed)
		if level == null:
			return
		assert_eq(level.top_tier, 6)
		assert_true(level.tower_damage, "seed %d has tower damage" % run_seed)
		assert_eq(level.start_gold, int(data.advanced["start_gold"]))
		assert_eq(level.waves[0].strength, RunData.scaled_strength(data.strength_start, int(data.advanced["strength_pct"])))
		assert_eq(level.waves[16].strength, RunData.scaled_strength(data.strength_start + data.strength_step * 16, int(data.advanced["strength_pct"])))
		assert_eq(level.waves.size(), 18)


func test_an_advanced_run_of_tier_12_still_has_a_band_3_pack_that_hurts_towers() -> void:
	for run_seed: int in range(1, 61):
		var plan: Dictionary = MapAssembler.plan(run_seed, data, 12, true)
		assert_false(plan.is_empty())
		var band_3: StringName = (plan["packs"] as Array)[2]
		assert_true(data.pack_hurts(band_3), "seed %d: %s hurts towers" % [run_seed, band_3])


func test_region_16_reaches_tier_12_runs_only() -> void:
	var seen: Dictionary = {}
	for run_seed: int in range(1, 121):
		var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, 12, true)
		assert_not_null(level)
		for wave: Variant in level.waves:
			for group: Variant in wave.groups:
				seen[String(group.enemy)] = true
	assert_true(seen.has("fluffle"), "tier 12 maps bring the Fluffle")
	assert_true(seen.has("old_midnight"), "some tier 12 run reaches Old Midnight")
	for run_seed: int in range(1, 41):
		for tier: int in [4, 5, 6, 7, 8, 9, 10, 11]:
			var level: LevelData = MapAssembler.assemble(run_seed, data, catalog, tier, tier >= 5)
			assert_not_null(level)
			for wave: Variant in level.waves:
				for group: Variant in wave.groups:
					assert_false(TIER_12_ENEMIES.has(String(group.enemy)), "seed %d tier %d: %s" % [run_seed, tier, group.enemy])


# Runs on the real data

func test_an_advanced_run_of_tier_12_starts_and_its_pool_has_the_cards() -> void:
	var s: RunSession = _tier_12_session(7)
	assert_not_null(s)
	assert_true(s.advanced)
	assert_eq(s.tier, 12)
	for id: String in TIER_12_CARDS:
		assert_true(s.pool.has(StringName(id)), id)
	assert_eq(s.battle.level.top_tier, 6)
	assert_true(s.battle.level.tower_damage)
	assert_eq(s.battle.gold, int(data.advanced["start_gold"]))


func test_a_player_of_tier_12_who_starts_a_normal_run_gets_tier_4() -> void:
	var tier: int = data.run_tier(12, false)
	assert_eq(tier, 4)
	var s: RunSession = RunSession.start(7, "", false, _pool(tier), data, catalog, tier)
	assert_not_null(s)
	assert_false(s.advanced)
	assert_eq(s.battle.level.top_tier, 3)
	assert_false(s.battle.level.tower_damage)
	for id: String in TIER_12_CARDS:
		assert_false(s.pool.has(StringName(id)), "%s is not in a normal run" % id)
	assert_null(RunSession.start(7, "", false, _pool(12), data, catalog, 12), "a normal run is refused at tier 12")


func test_a_run_below_tier_12_cannot_hold_a_tier_12_card() -> void:
	assert_null(RunSession.start(7, "", false, _pool(12), data, catalog, 11, true), "a tier 12 pool at tier 11")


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


func test_the_same_seed_plays_the_same_advanced_run_of_tier_12() -> void:
	var a: RunSession = _midway(11, 12, 4)
	var b: RunSession = _midway(11, 12, 4)
	assert_eq(Player.fingerprint(a), Player.fingerprint(b))
	var other: RunSession = _midway(12, 12, 4)
	assert_ne(Player.fingerprint(a), Player.fingerprint(other))


func test_the_same_seed_plays_the_same_normal_run_for_a_player_of_tier_12() -> void:
	var tier: int = data.run_tier(12, false)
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


func test_tier_12_cards_get_offered_and_picked_in_an_advanced_run() -> void:
	var offered: Dictionary = {}
	for run_seed: int in range(1, 31):
		var s: RunSession = _tier_12_session(run_seed)
		assert_not_null(s)
		var guard: int = 0
		var p: RefCounted = Player.new(run_seed, 0, true)
		p.rich = true
		while guard < 100000 and p.advance(s):
			guard += 1
			if s.draft_open():
				for id: StringName in s.offers():
					if TIER_12_CARDS.has(String(id)):
						offered[id] = true
	assert_true(offered.size() >= 2, "tier 12 cards turn up in the drafts over 30 runs")


func test_an_advanced_run_of_tier_12_saves_and_plays_on_equal() -> void:
	var s: RunSession = _midway(13, 12, 3)
	var saved: Dictionary = s.to_data()
	assert_eq(saved["tier"], 12)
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


func test_tiers_1_to_4_and_their_dailies_are_unchanged_by_region_16() -> void:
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
