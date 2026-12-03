# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Tiers 4 to 6 (docs/ARCHITECTURE.md 15.2, PROGRESSION 1): towers.json high_tiers and
## their checks, TowerType.top_tier(), the level's top_tier, and upgrades, refusals,
## options, star queries and saves in Battle. Proven on test data (tier_fixtures.gd),
## never on the real high tier numbers.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Old: GDScript = preload("res://tests/sim/fixtures/before_a13.gd")

const RICH: Dictionary = {"start_gold": 100000}
const ONE_WAVE: Array = [{"groups": [{"enemy": "scamp", "count": 1, "entrance": 1, "at_ms": 0, "every_ms": 1000}]}]

var cat: Catalog = null


func before_each() -> void:
	cat = Tf.catalog()


func _wave() -> Array:
	return ONE_WAVE.duplicate(true)


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## The problems of the tier fixture's stat files after `change` edits the towers file.
func _problems(change: Callable) -> PackedStringArray:
	var files: Array = Tf.stats_files()
	change.call(files[0])
	return Catalog.check(files[0], files[1], files[2])


func _tower(towers_file: Dictionary, id: String) -> Dictionary:
	for item: Dictionary in towers_file["towers"]:
		if item["id"] == id:
			return item
	return {}


func _high(towers_file: Dictionary, id: String, spec: int) -> Array:
	return _tower(towers_file, id)["specs"][spec]["high_tiers"]


# Catalog and TowerType (15.2).

func test_the_catalog_reads_tiers_4_to_6_on_both_paths() -> void:
	assert_not_null(cat, "the tier fixture catalog loads")
	if cat == null:
		return
	var files: Array = Tf.stats_files()
	var sling: TowerType = cat.tower(&"sling_post")
	assert_eq(sling.top_tier(), 6)
	for spec: int in 2:
		var blocks: Array = _high(files[0], "sling_post", spec)
		for tier: int in range(4, 7):
			var stats: TowerStats = sling.stats(tier, spec)
			assert_not_null(stats, "tier %d spec %d" % [tier, spec])
			if stats != null:
				assert_eq(stats.cost, int(blocks[tier - 4]["cost"]), "the step's price, tier %d" % tier)
				assert_eq(stats.damage, int(blocks[tier - 4]["damage"]))
				assert_eq(stats.reload_ms, int(blocks[tier - 4]["reload_ms"]))
	assert_eq(sling.stats(4, 0).cost, 250, "1.25 times the tier 3 price of 200")
	assert_eq(sling.stats(6, 1).cost, 400, "2 times")
	for wrong: Array in [[7, 0], [4, -1], [5, 2], [0, -1], [3, -1], [2, 0], [-4, 0]]:
		assert_null(sling.stats(wrong[0], wrong[1]), "no stats for tier %d spec %d" % wrong)
	var bow: TowerType = cat.tower(StringName(Tf.THREE_TIERS))
	assert_eq(bow.top_tier(), 3, "a tower without high_tiers has 3 tiers")
	assert_null(bow.stats(4, 0))
	assert_not_null(bow.stats(3, 1))
	assert_eq(cat.tower(&"lullaby_bell").stats(6, 0).slow_pct, 75, "a slow grows to the 75% limit")
	assert_eq(cat.tower(&"bakery").stats(6, 0).boost_pct, 55)


func test_a_tower_without_high_tiers_keeps_three() -> void:
	var plain: Catalog = Fx.catalog()
	var files: Array = Fx.stats_files()
	for item: Dictionary in files[0]["towers"]:
		var has_high: bool = (item["specs"][0] as Dictionary).has("high_tiers")
		assert_eq(plain.tower(StringName(item["id"])).top_tier(), 6 if has_high else 3, "%s follows its file" % item["id"])


func test_high_tiers_are_checked_like_every_stat_block() -> void:
	assert_true(Catalog.check(Tf.stats_files()[0], Tf.stats_files()[1], Tf.stats_files()[2]).is_empty(), "the fixture is valid")
	var one_path: PackedStringArray = _problems(func(t: Dictionary) -> void:
		(_tower(t, "sling_post")["specs"][1] as Dictionary).erase("high_tiers"))
	assert_true(_has(one_path, "both paths hold high_tiers, or neither"), "one path only")
	var cases: Dictionary = {
		"two blocks": func(t: Dictionary) -> void: _high(t, "sling_post", 0).pop_back(),
		"four blocks": func(t: Dictionary) -> void: _high(t, "sling_post", 0).append(_high(t, "sling_post", 0)[2].duplicate()),
		"not an array": func(t: Dictionary) -> void: _tower(t, "sling_post")["specs"][0]["high_tiers"] = "tier 4",
		"empty": func(t: Dictionary) -> void: _tower(t, "sling_post")["specs"][0]["high_tiers"] = [],
		"a block that is not an object": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[1] = 5,
		"an id in a block": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["id"] = "quickshot_4",
		"a name in a block": func(t: Dictionary) -> void: _high(t, "sling_post", 1)[2]["name"] = "Big",
		"high_tiers in a block": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["high_tiers"] = [],
		"high_tiers on a tier 1 block": func(t: Dictionary) -> void: _tower(t, "sling_post")["tiers"][0]["high_tiers"] = [],
		"cost below 10": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["cost"] = 0,
		"cost above 100,000": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[1]["cost"] = 100010,
		"cost not a multiple of 10": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[2]["cost"] = 255,
		"cost with a fraction": func(t: Dictionary) -> void: _high(t, "sling_post", 1)[0]["cost"] = 250.5,
		"cost as text": func(t: Dictionary) -> void: _high(t, "sling_post", 1)[0]["cost"] = "250",
		"no damage": func(t: Dictionary) -> void: (_high(t, "sling_post", 0)[0] as Dictionary).erase("damage"),
		"damage 0": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["damage"] = 0,
		"damage above 100,000": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["damage"] = 100001,
		"reload not a multiple of 50": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["reload_ms"] = 175,
		"reach 0": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["reach"] = 0,
		"hits unknown": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[0]["hits"] = "sky",
		"targets 4": func(t: Dictionary) -> void: _high(t, "sling_post", 0)[2]["targets"] = 4,
		"a slow above 90": func(t: Dictionary) -> void: _high(t, "lullaby_bell", 0)[2]["slow_pct"] = 91,
		"a slow without slow_ms": func(t: Dictionary) -> void: (_high(t, "lullaby_bell", 1)[0] as Dictionary).erase("slow_ms"),
		"damage on a Bell": func(t: Dictionary) -> void: _high(t, "lullaby_bell", 0)[0]["damage"] = 5,
		"a boost above 500": func(t: Dictionary) -> void: _high(t, "bakery", 0)[0]["boost_pct"] = 501,
		"a pulse on one block only": func(t: Dictionary) -> void: _high(t, "sling_post", 1)[2]["pulse"] = true,
		"no line on one block": func(t: Dictionary) -> void: (_high(t, "snow_fort", 0)[1] as Dictionary).erase("line"),
	}
	for label: String in cases:
		var found: PackedStringArray = _problems(cases[label])
		assert_false(found.is_empty(), "%s is refused" % label)
	var path: PackedStringArray = _problems(func(t: Dictionary) -> void: _high(t, "sling_post", 1)[2]["damage"] = 0)
	assert_true(_has(path, "towers[0].specs[1].high_tiers[2].damage"), "the problem names its block: %s" % str(path))
	assert_true(_has(_problems(func(t: Dictionary) -> void: _high(t, "sling_post", 1)[2]["pulse"] = true),
		"pulse, line and lure_ms are on every stat block or on none"), "the way of attacking covers tiers 4 to 6")


func test_limits_of_the_stat_files_contract_15_11() -> void:
	assert_eq(Catalog.MAX_TOWERS, 32)
	assert_eq(Catalog.MAX_ENEMIES, 128)
	assert_eq(Catalog.MAX_REGIONS, 16)
	var files: Array = Fx.stats_files()
	var enemies: Array = files[1]["enemies"]
	var scamp: Dictionary = {}
	for item: Dictionary in enemies:
		if item["id"] == "scamp":
			scamp = item
	var n: int = 0
	while enemies.size() < 128:
		var extra: Dictionary = scamp.duplicate(true)
		extra["id"] = "extra_creature_%d" % n
		enemies.append(extra)
		n += 1
	assert_true(Catalog.check(files[0], files[1], files[2]).is_empty(), "128 creatures and bosses")
	var more: Dictionary = scamp.duplicate(true)
	more["id"] = "one_too_many"
	enemies.append(more)
	assert_false(Catalog.check(files[0], files[1], files[2]).is_empty(), "129 are refused")
	enemies.pop_back()
	var stars: Array = []
	for i: int in 16:
		stars.append(i * 6)
	files[2]["region_stars"] = stars
	assert_true(Catalog.check(files[0], files[1], files[2]).is_empty(), "16 regions")
	var catalog16: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_eq(catalog16.rules.region_stars.size(), 16)
	stars.append(1000)
	assert_true(_has(Catalog.check(files[0], files[1], files[2]), "region_stars"), "17 are refused")


# LevelData (15.2, 15.3, 15.11).

func test_top_tier_is_read_and_written_only_when_not_3() -> void:
	var data: Dictionary = Fx.level_data(Fx.LINE_GRID, _wave())
	var level: LevelData = LevelData.from_data(data, cat)
	assert_eq(level.top_tier, 3, "missing means 3")
	assert_false(level.to_data().has("top_tier"), "3 is never written, so older levels keep their shape")
	assert_eq(JSON.stringify(level.to_data()), JSON.stringify(LevelData.from_data(level.to_data(), cat).to_data()))
	for top: int in [4, 5, 6]:
		data["top_tier"] = top
		var high: LevelData = LevelData.from_data(data, cat)
		assert_not_null(high, "top tier %d" % top)
		if high == null:
			continue
		assert_eq(high.top_tier, top)
		assert_eq(high.to_data()["top_tier"], top, "written when not 3")
		assert_eq(LevelData.from_data(high.to_data(), cat).top_tier, top, "round trip")
	data["top_tier"] = 3
	assert_true(LevelData.check(data, cat).is_empty(), "3 written out is accepted too")
	assert_false(LevelData.from_data(data, cat).to_data().has("top_tier"))
	for bad: Variant in [2, 7, 0, -6, 4.5, "5", true, null, [6]]:
		data["top_tier"] = bad
		assert_true(_has(LevelData.check(data, cat), "top_tier"), "top_tier %s is refused" % str(bad))


func test_a_third_star_cap_is_below_the_top_tier() -> void:
	for top: int in [3, 4, 5, 6]:
		var data: Dictionary = Fx.level_data(Fx.LINE_GRID, _wave())
		if top != 3:
			data["top_tier"] = top
		for value: int in range(0, 8):
			data["star3"] = {"kind": "tier_at_most", "value": value}
			var good: bool = value >= 1 and value <= top - 1
			assert_eq(LevelData.check(data, cat).is_empty(), good, "tier_at_most %d on a top tier of %d" % [value, top])


func test_twist_tier_caps_take_1_to_5() -> void:
	for tier: int in range(-1, 8):
		var effects: Array = [{"type": "tier_cap", "tier": tier}]
		assert_eq(Modifiers.check(effects, cat, &"twist").is_empty(), tier >= 1 and tier <= 5, "tier_cap %d" % tier)


func test_maps_of_20_rows_and_32_spots_contract_15_3() -> void:
	assert_eq(LevelData.MAX_SPOTS, 32)
	var data: Dictionary = Fx.level_data(Tf.TALL_GRID, _wave(), {"gates": 1})
	var level: LevelData = LevelData.from_data(data, cat)
	assert_not_null(level, "a 20 row map with 32 spots: %s" % str(LevelData.check(data, cat)))
	if level == null:
		return
	assert_eq(level.rows, 20)
	assert_eq(level.spots.size(), 32)
	assert_eq(level.base, Vector2i(6, 19))
	var crowded: Array = Tf.TALL_GRID.duplicate()
	crowded[12] = "o..#..#"
	data["grid"] = crowded
	assert_true(_has(LevelData.check(data, cat), "more than 32 build spots"), "33 spots are refused")
	var taller: Array = Tf.TALL_GRID.duplicate()
	taller.append(".......")
	data["grid"] = taller
	assert_true(_has(LevelData.check(data, cat), "grid"), "21 rows are refused")
	var hint: Dictionary = Fx.level_data(Tf.TALL_GRID, _wave(), {"hint": {"text": "Far down.", "cell": [6, 19]}})
	assert_true(LevelData.check(hint, cat).is_empty(), "a hint on the last row")
	hint["hint"] = {"text": "Too far.", "cell": [6, 20]}
	assert_false(LevelData.check(hint, cat).is_empty(), "a hint below the map is refused")


func test_a_level_offers_up_to_32_towers_contract_15_11() -> void:
	assert_eq(LevelData.MAX_TOWER_KINDS, 32)
	var files: Array = Fx.stats_files()
	var base_tower: Dictionary = files[0]["towers"][0]
	var n: int = 0
	while (files[0]["towers"] as Array).size() < 32:
		var extra: Dictionary = base_tower.duplicate(true)
		extra["id"] = "extra_tower_%d" % n
		extra["specs"][0]["id"] = "extra_path_a_%d" % n
		extra["specs"][1]["id"] = "extra_path_b_%d" % n
		files[0]["towers"].append(extra)
		n += 1
	var big: Catalog = Catalog.from_data(files[0], files[1], files[2])
	assert_not_null(big, "a catalog of 32 towers")
	if big == null:
		return
	var ids: Array = []
	for id: StringName in big.tower_ids():
		ids.append(String(id))
	var data: Dictionary = Fx.level_data(Fx.LINE_GRID, _wave(), {"towers": ids})
	assert_true(LevelData.check(data, big).is_empty(), "32 towers")
	assert_eq(LevelData.from_data(data, big).towers.size(), 32)
	ids.append(ids[0])
	data["towers"] = ids
	assert_true(_has(LevelData.check(data, big), "towers"), "33 are refused")


# Battle (15.2).

func test_upgrades_go_to_tier_6_and_keep_the_spec() -> void:
	for spec: int in 2:
		var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH)
		var cell: Vector2i = Vector2i(2, 1)
		var paid: int = 0
		assert_eq(b.place_tower(cell, &"sling_post"), Battle.DONE)
		paid += cat.tower(&"sling_post").stats(1, -1).cost
		assert_eq(b.upgrade_tower(cell), Battle.DONE)
		paid += cat.tower(&"sling_post").stats(2, -1).cost
		assert_eq(b.upgrade_tower(cell, spec), Battle.DONE)
		paid += cat.tower(&"sling_post").stats(3, spec).cost
		b.take_events()
		var tower: TowerState = b.tower_at(cell)
		for tier: int in range(4, 7):
			var gold: int = b.gold
			var price: int = cat.tower(&"sling_post").stats(tier, spec).cost
			assert_eq(b.upgrade_tower(cell), Battle.DONE, "to tier %d" % tier)
			paid += price
			assert_eq(tower.tier, tier)
			assert_eq(tower.spec, spec, "the path is kept")
			assert_eq(b.gold, gold - price, "the step's price")
			assert_eq(tower.stats.numbers(), cat.tower(&"sling_post").stats(tier, spec).numbers(), "the tier's numbers")
			assert_eq(b.take_events(), [{"kind": &"upgraded", "cell": cell, "tower": &"sling_post", "tier": tier, "spec": spec,
				"gold": price}] as Array[Dictionary])
		assert_eq(tower.spent_now, paid, "every purchase is remembered")
		assert_eq(b.tower_numbers(cell)["spent"], paid)
		assert_eq(b.sell_value(cell), paid, "all bought this build phase: a full refund")
		assert_eq(b.upgrade_tower(cell), &"top_tier", "tier 6 is the top")
		b.start_next_wave()
		assert_eq(b.sell_value(cell), paid * 70 / 100, "after a wave starts, the refund percent of all of it")
		var gold_now: int = b.gold
		assert_eq(b.sell_tower(cell), Battle.DONE)
		assert_eq(b.gold, gold_now + paid * 70 / 100)


func test_a_mid_wave_purchase_is_refunded_as_today() -> void:
	var b: Battle = Tf.battle(Fx.LINE_GRID, [{"groups": [Fx.group("scamp", 5, 0, 2000)]}], 6, RICH)
	var cell: Vector2i = Vector2i(2, 1)
	Tf.build(b, cell, &"sling_post", 4, 1)
	var before: int = b.tower_at(cell).spent_now
	b.start_next_wave()
	b.step()
	assert_eq(b.upgrade_tower(cell), Battle.DONE)
	var tower: TowerState = b.tower_at(cell)
	assert_eq(tower.spent_now, 0)
	assert_eq(tower.spent_before, before + cat.tower(&"sling_post").stats(5, 1).cost)
	assert_eq(b.sell_value(cell), tower.spent_before * 70 / 100)


func test_the_refusal_order_at_top_tiers_3_to_6() -> void:
	for top: int in [3, 4, 5, 6]:
		var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), top, RICH)
		var sling: TowerState = Tf.build(b, Vector2i(2, 1), &"sling_post", top, 1)
		assert_eq(sling.tier, top, "built up to the level's top tier %d" % top)
		var want: StringName = &"top_tier" if top == 3 or top == 6 else &"tier_cap"
		for spec: int in [-1, 0, 1, 2]:
			assert_eq(b.upgrade_tower(sling.cell, spec), want, "top tier %d, spec %d" % [top, spec])
		var bow: TowerState = Tf.build(b, Vector2i(4, 1), StringName(Tf.THREE_TIERS), 3, 0)
		assert_eq(bow.tier, 3)
		assert_eq(b.upgrade_tower(bow.cell), &"top_tier", "a tower of 3 tiers is full at 3, top tier %d" % top)
		assert_eq(b.upgrade_options(bow.cell), [] as Array[Dictionary])
	# Below the top, the path and the price, as today.
	var c: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH)
	var cell: Vector2i = Vector2i(2, 1)
	c.place_tower(cell, &"sling_post")
	assert_eq(c.upgrade_tower(cell, 0), &"bad_spec", "tier 1 to 2 takes -1")
	assert_eq(c.upgrade_tower(cell, 9), &"bad_spec")
	c.upgrade_tower(cell)
	assert_eq(c.upgrade_tower(cell), &"pick_spec")
	assert_eq(c.upgrade_tower(cell, 2), &"bad_spec")
	c.upgrade_tower(cell, 0)
	for spec: int in [0, 1, 2, -2]:
		assert_eq(c.upgrade_tower(cell, spec), &"bad_spec", "tier 3 to 4 takes -1, spec %d" % spec)
	c.gold = cat.tower(&"sling_post").stats(4, 0).cost - 1
	assert_eq(c.upgrade_tower(cell), &"too_poor")
	assert_eq(c.upgrade_tower(cell, 1), &"bad_spec", "the path before the price")
	c.gold += 1
	assert_eq(c.upgrade_tower(cell), Battle.DONE)
	assert_eq(c.gold, 0)


func test_a_twist_cap_lowers_the_top_tier() -> void:
	var cap4: Array[Dictionary] = [{"type": "tier_cap", "tier": 4}]
	var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH, null, cap4)
	assert_not_null(b)
	var sling: TowerState = Tf.build(b, Vector2i(2, 1), &"sling_post", 6, 0)
	assert_eq(sling.tier, 4, "stopped at the cap")
	assert_eq(b.upgrade_tower(sling.cell), &"tier_cap")
	assert_eq(b.upgrade_tower(sling.cell, 1), &"tier_cap", "the cap before the path")
	assert_eq(b.upgrade_options(sling.cell)[0]["refusal"], &"tier_cap")
	var bow: TowerState = Tf.build(b, Vector2i(4, 1), StringName(Tf.THREE_TIERS), 3, 1)
	assert_eq(b.upgrade_tower(bow.cell), &"top_tier", "the full top comes first")
	# The Tier 2 Cap Twist on a six tier level, and a cap of 5 on a level of 3.
	var cap2: Array[Dictionary] = [{"type": "tier_cap", "tier": 2}]
	var c: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH, null, cap2)
	var two: TowerState = Tf.build(c, Vector2i(2, 1), &"sling_post", 2)
	assert_eq(c.upgrade_tower(two.cell, 0), &"tier_cap")
	var cap5: Array[Dictionary] = [{"type": "tier_cap", "tier": 5}]
	var d: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 3, RICH, null, cap5)
	var three: TowerState = Tf.build(d, Vector2i(2, 1), &"sling_post", 6, 1)
	assert_eq(three.tier, 3, "a cap above the level's top changes nothing")
	assert_eq(d.upgrade_tower(three.cell), &"top_tier")


func test_upgrade_options_at_every_tier() -> void:
	var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH)
	var cell: Vector2i = Vector2i(2, 1)
	var sling: TowerType = cat.tower(&"sling_post")
	b.place_tower(cell, &"sling_post")
	var one: Array[Dictionary] = b.upgrade_options(cell)
	assert_eq(one.size(), 1)
	assert_eq(one[0]["spec"], -1)
	assert_eq(one[0]["cost"], sling.stats(2, -1).cost)
	b.upgrade_tower(cell)
	var two: Array[Dictionary] = b.upgrade_options(cell)
	assert_eq(two.size(), 2, "the two paths")
	assert_eq([two[0]["spec"], two[1]["spec"]], [0, 1])
	b.upgrade_tower(cell, 1)
	for tier: int in range(3, 6):
		var options: Array[Dictionary] = b.upgrade_options(cell)
		assert_eq(options.size(), 1, "one entry at tier %d" % tier)
		var entry: Dictionary = options[0]
		assert_eq(entry["spec"], -1, "the next tier on the same path takes -1")
		assert_eq(entry["cost"], sling.stats(tier + 1, 1).cost)
		assert_eq(entry["refusal"], &"")
		assert_eq(entry["before"], sling.stats(tier, 1).numbers())
		assert_eq(entry["after"], sling.stats(tier + 1, 1).numbers(), "the after numbers stay on spec 1")
		b.upgrade_tower(cell)
	assert_eq(b.tower_at(cell).tier, 6)
	assert_eq(b.upgrade_options(cell), [] as Array[Dictionary], "none at the full top")
	# Too poor, and the cap of a level whose top tier is 4.
	var c: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, RICH)
	Tf.build(c, cell, &"sling_post", 3, 0)
	c.gold = 0
	assert_eq(c.upgrade_options(cell)[0]["refusal"], &"too_poor")
	var d: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 4, RICH)
	Tf.build(d, cell, &"sling_post", 4, 0)
	var capped: Array[Dictionary] = d.upgrade_options(cell)
	assert_eq(capped.size(), 1, "an entry above the cap stays, with its refusal")
	assert_eq(capped[0]["refusal"], &"tier_cap")
	assert_eq(capped[0]["cost"], sling.stats(5, 0).cost)
	# On a top tier of 3 nothing changes: no entry at tier 3.
	var e: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 3, RICH)
	Tf.build(e, cell, &"sling_post", 3, 0)
	assert_eq(e.upgrade_options(cell), [] as Array[Dictionary])


func test_star_queries_take_any_tier_up_to_6() -> void:
	var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, {"start_gold": 100000, "star3": {"kind": "tier_at_most", "value": 4}})
	assert_not_null(b)
	var cell: Vector2i = Vector2i(2, 1)
	Tf.build(b, cell, &"sling_post", 4, 0)
	assert_true(b.stars_possible() & 4 != 0, "tier 4 keeps the star")
	assert_false(b.loses_star3(&"upgrade", &"", 4))
	assert_true(b.loses_star3(&"upgrade", &"", 5))
	assert_true(b.loses_star3(&"upgrade", &"", 6))
	b.upgrade_tower(cell)
	assert_eq(b.stars_possible() & 4, 0, "tier 5 breaks it")
	assert_false(b.loses_star3(&"upgrade", &"", 6), "already lost")
	b.sell_tower(cell)
	assert_eq(b.stars_possible() & 4, 0, "selling does not bring it back")
	var c: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 6, {"start_gold": 100000, "star3": {"kind": "tier_at_most", "value": 5}})
	Tf.build(c, cell, &"sling_post", 6, 1)
	assert_eq(c.stars_possible() & 4, 0, "tier 6 breaks a cap of 5")


# Saves (15.2, 5.6).

## A battle on a top tier 6 level with towers at tiers 3 to 6 on both paths, mid-wave.
func _tall_battle(top: int = 6, twist: Array[Dictionary] = []) -> Battle:
	var waves: Array = [
		{"groups": [Fx.group("scamp", 12, 0, 400), Fx.group("shellback", 4, 1000, 900), Fx.group("flitter", 4, 500, 800)]},
		{"strength": 140, "groups": [Fx.group("pip", 20, 0, 250), Fx.group("mender", 2, 2000, 1500), Fx.group("puffball", 3, 1000, 1200)]},
	]
	var b: Battle = Tf.battle(Tf.TALL_GRID, waves, top, {"start_gold": 100000, "gates": 1}, null, twist)
	return b


func _build_tall(b: Battle) -> void:
	Tf.build(b, Vector2i(1, 9 - 1), &"sling_post", 6, 0)
	Tf.build(b, Vector2i(2, 10), &"sling_post", 6, 1)
	Tf.build(b, Vector2i(2, 11), &"pumpkin_catapult", 5, 1)
	Tf.build(b, Vector2i(0, 10), &"lullaby_bell", 4, 0)
	Tf.build(b, Vector2i(0, 11), &"bakery", 6, 0)
	Tf.build(b, Vector2i(5, 18), &"snow_fort", 6, 0)
	Tf.build(b, Vector2i(3, 8), &"firework_tower", 5, 1)
	Tf.build(b, Vector2i(5, 8), StringName(Tf.THREE_TIERS), 3, 1)
	Tf.build(b, Vector2i(1, 4), &"scarecrow", 6, 1)


func test_a_tier_6_battle_saves_and_loads_mid_wave() -> void:
	var b: Battle = _tall_battle()
	assert_not_null(b)
	if b == null:
		return
	_build_tall(b)
	assert_eq(b.place_gate(Vector2i(3, 13)), Battle.DONE)
	b.start_next_wave()
	for i: int in 120:
		b.step()
	var data: Dictionary = b.to_data()
	assert_eq(data["level"]["top_tier"], 6)
	assert_eq(data["record"]["max_tier"], 6)
	var copy: Battle = Battle.from_data(JSON.parse_string(JSON.stringify(data)), cat)
	assert_not_null(copy, "the save loads")
	if copy == null:
		return
	assert_eq(JSON.stringify(copy.to_data()), JSON.stringify(data), "and writes back the same")
	assert_eq(copy.level.top_tier, 6)
	assert_eq(copy.tower_at(Vector2i(2, 10)).spec, 1)
	assert_eq(copy.tower_at(Vector2i(2, 10)).tier, 6)


func test_snapshot_restore_and_continue_equal_an_uninterrupted_run_at_tier_6() -> void:
	var a: Battle = _tall_battle()
	var b: Battle = _tall_battle()
	for battle: Battle in [a, b]:
		_build_tall(battle)
		battle.place_gate(Vector2i(3, 13))
		battle.start_next_wave()
	var restored: bool = false
	var ticks: int = 0
	while (a.phase == Battle.Phase.WAVE or a.phase == Battle.Phase.BUILD) and ticks < 6000:
		if a.phase == Battle.Phase.BUILD:
			a.start_next_wave()
			b.start_next_wave()
		if ticks == 150 or ticks == 700:
			# Snapshot b through a file's text and carry on from the copy.
			var copy: Battle = Battle.from_data(JSON.parse_string(JSON.stringify(b.to_data())), cat)
			assert_not_null(copy, "restore at tick %d" % b.tick)
			if copy == null:
				return
			b = copy
			restored = true
			b.take_events()
			a.take_events()
		a.step()
		b.step()
		ticks += 1
		var da: String = JSON.stringify(Old.digest(a))
		var db: String = JSON.stringify(Old.digest(b))
		if da != db:
			fail("the restored battle differs at tick %d" % a.tick)
			return
		if a.take_events() != b.take_events():
			fail("the events differ at tick %d" % a.tick)
			return
	assert_true(restored)
	assert_true(a.phase == Battle.Phase.WON or a.phase == Battle.Phase.LOST, "it plays to an end")
	assert_eq(JSON.stringify(a.to_data()), JSON.stringify(b.to_data()))
	assert_eq(a.result(), b.result())


## Every new key, tampered: refused all or nothing.
func test_hostile_tier_saves_are_refused() -> void:
	var b: Battle = Tf.battle(Fx.LINE_GRID, [{"groups": [Fx.group("scamp", 3, 0, 1000)]}], 6, RICH)
	Tf.build(b, Vector2i(2, 1), &"sling_post", 6, 1)
	Tf.build(b, Vector2i(4, 1), StringName(Tf.THREE_TIERS), 3, 0)
	Tf.build(b, Vector2i(2, 3), &"pumpkin_catapult", 4, 0)
	b.start_next_wave()
	b.step()
	var good: Dictionary = JSON.parse_string(JSON.stringify(b.to_data()))
	assert_not_null(Battle.from_data(good, cat), "the untouched save loads")
	var cases: Dictionary = {
		"tier 7": func(d: Dictionary) -> void: d["towers"][0]["tier"] = 7,
		"tier 6.5": func(d: Dictionary) -> void: d["towers"][0]["tier"] = 6.5,
		"tier as text": func(d: Dictionary) -> void: d["towers"][0]["tier"] = "6",
		"tier 6 with spec -1": func(d: Dictionary) -> void: d["towers"][0]["spec"] = -1,
		"tier 6 with spec 2": func(d: Dictionary) -> void: d["towers"][0]["spec"] = 2,
		"a 3 tier tower at 4": func(d: Dictionary) -> void: d["towers"][1]["tier"] = 4,
		"max_tier 7": func(d: Dictionary) -> void: d["record"]["max_tier"] = 7,
		"max_tier below a tower": func(d: Dictionary) -> void: d["record"]["max_tier"] = 5,
		"top_tier 7": func(d: Dictionary) -> void: d["level"]["top_tier"] = 7,
		"top_tier 2": func(d: Dictionary) -> void: d["level"]["top_tier"] = 2,
		"top_tier as text": func(d: Dictionary) -> void: d["level"]["top_tier"] = "6",
		"top_tier 5 under a tier 6 tower": func(d: Dictionary) -> void: d["level"]["top_tier"] = 5,
		"no top_tier under a tier 6 tower": func(d: Dictionary) -> void: (d["level"] as Dictionary).erase("top_tier"),
		"a cap of 4 under a tier 6 tower": func(d: Dictionary) -> void: d["twist"] = [{"type": "tier_cap", "tier": 4}],
		"a cap of 6": func(d: Dictionary) -> void: d["twist"] = [{"type": "tier_cap", "tier": 6}],
		"a reload above the tier 6 reload": func(d: Dictionary) -> void: d["towers"][0]["reload"] = 50001,
	}
	for label: String in cases:
		var data: Dictionary = good.duplicate(true)
		(cases[label] as Callable).call(data)
		assert_null(Battle.from_data(data, cat), "%s is refused" % label)
	# The edges that are fine.
	assert_eq(cat.tower(&"sling_post").stats(6, 1).reload_ms, 500, "the Stone Sling's reload, for the case above")
	var at_top: Dictionary = good.duplicate(true)
	at_top["towers"][0]["reload"] = 50000
	assert_not_null(Battle.from_data(at_top, cat), "a reload at the tier 6 reload")
	var capped: Dictionary = good.duplicate(true)
	capped["twist"] = [{"type": "tier_cap", "tier": 5}]
	capped["towers"][0]["tier"] = 5
	capped["towers"][0]["reload"] = 0
	capped["record"]["max_tier"] = 5
	assert_not_null(Battle.from_data(capped, cat), "tier 5 under a cap of 5")
	capped["record"]["max_tier"] = 6
	assert_not_null(Battle.from_data(capped, cat), "a record from before the cap was hit is kept as data")


## The kept effect ceilings of 5.6 cover the blocks of tiers 4 to 6, as every stat block.
func test_card_ceilings_cover_tiers_4_to_6() -> void:
	var effects: Array[Dictionary] = [
		{"type": "tower_add", "tower": "sling_post", "stat": "damage", "amount": 1000},
		{"type": "tower_pct", "tower": "sling_post", "stat": "damage", "pct": 1000},
	]
	var b: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 3, RICH)
	assert_eq(b.add_effects(effects, false), Battle.DONE, "the fixture's numbers stay inside the ceiling")
	var big: Catalog = Tf.catalog_with("sling_post", 0, 2, {"damage": 100000})
	assert_not_null(big)
	var c: Battle = Tf.battle(Fx.LINE_GRID, _wave(), 3, RICH, big)
	assert_eq(c.add_effects(effects, false), &"bad_effect", "a tier 6 block past the ceiling refuses the card, on any level")
	assert_eq(c.card_effects, [] as Array[Dictionary])
	var data: Dictionary = b.to_data()
	assert_not_null(Battle.from_data(data, cat))
	assert_null(Battle.from_data(data, big), "a save with such cards is refused")


# Taller maps (15.3).

func test_a_20_row_map_routes_seals_and_plays_to_the_far_corner() -> void:
	var b: Battle = _tall_battle()
	assert_not_null(b)
	if b == null:
		return
	var free: Array[Vector2i] = b.routes([])[0]["walk"]
	assert_eq(free.size(), 26, "25 steps")
	assert_true(free.has(Vector2i(3, 13)), "with no gate, down column 3")
	assert_eq(free.back(), Vector2i(6, 19))
	var shut: Array[Vector2i] = [Vector2i(3, 13)]
	assert_false(b.seals(shut), "a gate on [3, 13] leaves column 6")
	var gated: Array[Vector2i] = b.routes(shut)[0]["walk"]
	assert_eq(gated.size(), 26)
	assert_true(gated.has(Vector2i(6, 18)) and not gated.has(Vector2i(3, 13)), "down column 6")
	assert_true(b.seals([Vector2i(3, 13), Vector2i(6, 12)] as Array[Vector2i]), "closing both ways seals")
	assert_true(b.seals([Vector2i(0, 5)] as Array[Vector2i]), "the only way out of the entrance")
	assert_eq(b.place_gate(Vector2i(3, 13)), Battle.DONE)
	var fort: TowerState = Tf.build(b, Vector2i(5, 18), &"snow_fort", 6, 0)
	assert_eq(fort.tier, 6)
	b.start_next_wave()
	var shots: int = 0
	var hits: int = 0
	var seen_corner: bool = false
	while b.phase == Battle.Phase.WAVE and b.tick < 4000:
		b.step()
		for e: EnemyState in b.enemies:
			if not e.flying and e.to_cell == Vector2i(6, 19):
				seen_corner = true
				assert_true(e.pos.x <= 7 * Sim.UNIT and e.pos.y <= 20 * Sim.UNIT, "inside the map")
		for shot: Dictionary in Fx.events_of(b.take_events(), &"fired"):
			if shot["tower"] != &"snow_fort":
				continue
			shots += 1
			hits += (shot["targets"] as Array).size()
			var to: Vector2i = shot["to"]
			assert_true(to.x >= 0 and to.y >= 0 and to.x <= 7 * Sim.UNIT and to.y <= 20 * Sim.UNIT, "the line ends inside the map: %s" % str(to))
	assert_true(seen_corner, "walkers reached the far corner")
	assert_true(shots > 0 and hits > 0, "the Snow Fort by the corner fired %d lines and hit %d" % [shots, hits])
	assert_true(b.phase == Battle.Phase.BUILD or b.phase == Battle.Phase.WON or b.phase == Battle.Phase.LOST)
