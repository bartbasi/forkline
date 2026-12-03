# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 10 (Saltwind Heights) as test data (docs/ARCHITECTURE.md 15.18, S17): the region 9
## fixture's stat files with the Lighthouse and the Gingerbread House, the Lobber, the
## Leafcloak and Cragback, at the numbers of EXPANSION2 6.3, 6.4, 5.2, 7.1 and 7.3. Tiers 4
## to 6 are placeholders in the shape of EXPANSION2 6.18. The real data lands in data/stats/
## with E10.1 (game designer); a tower or creature the real files already hold gives way to
## this file's copy, so these tests keep their own numbers. Also still test creatures: a
## chewer in armor that bites the nearest tower every second, and a cloaked post.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")

## Region 9's road (Rx.ROW_GRID) with two hilltops: [3, 0] and [3, 3]. 14 spots, so two
## hilltops are within a quarter of them.
const HILL_GRID: Array = [
	"1o.H.o.",
	"#oooooo",
	"######B",
	".ooHoo.",
	".......",
	".......",
	".......",
	".......",
]


static func _lamp(cost: int, damage: int, reach: int, step: int, most: int, keep: bool = false) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "hits": "both", "damage": damage, "reload_ms": 500,
		"build_step": step, "build_max": most, "health": 100}
	if keep:
		out["build_keep_ms"] = 2000
	return out


static func _house(cost: int, health: int, thorns: int = 0) -> Dictionary:
	var out: Dictionary = {"cost": cost, "health": health}
	if thorns > 0:
		out["thorns"] = thorns
	return out


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.3 and 6.4, in the file's units.
static func towers() -> Array:
	return [
		{"id": "lighthouse", "name": "Lighthouse", "plural": "Lighthouses", "info": "Hits harder each time.", "kind": "attack",
			"tiers": [_lamp(150, 3, 300, 1, 7), _lamp(160, 4, 350, 1, 10)],
			"specs": [
				_spec("storm_lamp", "Storm Lamp", _lamp(280, 5, 350, 2, 25),
					[_lamp(350, 6, 350, 3, 37), _lamp(420, 7, 400, 3, 50), _lamp(560, 8, 400, 4, 67)]),
				_spec("sweeping_lamp", "Sweeping Lamp", _lamp(280, 5, 350, 1, 15, true),
					[_lamp(350, 6, 350, 1, 23, true), _lamp(420, 7, 400, 1, 31, true), _lamp(560, 8, 400, 1, 42, true)]),
			]},
		{"id": "gingerbread_house", "name": "Gingerbread House", "plural": "Gingerbread Houses", "info": "Draws attacks.",
			"kind": "decoy",
			"tiers": [_house(90, 300), _house(90, 450)],
			"specs": [
				_spec("gingerbread_manor", "Gingerbread Manor", _house(170, 800),
					[_house(210, 1000), _house(260, 1200), _house(340, 1400)]),
				_spec("candy_cane_fence", "Candy Cane Fence", _house(170, 450, 20),
					[_house(210, 560, 29), _house(260, 680, 38), _house(340, 790, 50)]),
			]},
	]


## EXPANSION2 5.2, 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "lobber", "name": "Lobber", "info": "Throws at the nearest tower.", "health": 90, "armor": 0, "speed": 80,
			"lives": 1, "bounty": 12, "tower_attack": {"damage": 8, "reach": 250, "every_ms": 3000, "pick": "nearest"}},
		{"id": "leafcloak", "name": "Leafcloak", "info": "Only close towers can aim at it.", "health": 110, "armor": 1,
			"speed": 85, "lives": 1, "bounty": 12, "cloak": 200},
		{"id": "cragback", "name": "Cragback", "info": "Throws boulders, cloaked.", "health": 3600, "armor": 3, "speed": 35,
			"lives": 20, "bounty": 400, "boss": true, "cloak": 250,
			"tower_attack": {"damage": 25, "reach": 300, "every_ms": 4000, "pick": "nearest"}},
		{"id": "test_chewer", "name": "Test Chewer", "info": "Chews the nearest tower.", "health": 100000, "armor": 2,
			"speed": 1, "lives": 1, "bounty": 5,
			"tower_attack": {"damage": 10, "reach": 250, "every_ms": 1000, "pick": "nearest"}},
		{"id": "test_veil", "name": "Test Veil", "info": "Stands still, cloaked.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "cloak": 200},
	]


## [towers, enemies, rules] parsed: the region 9 fixture with region 10's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Rx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 10 tower changed: tiers 0
## and 1, then specs 0 and 1, as index 0 to 3; 4 to 9 are the high tiers of spec 0, then
## spec 1. A null value removes the key.
static func problems_with(id: String, index: int, changes: Dictionary) -> PackedStringArray:
	var files: Array = stats_files()
	Rx._change(files, id, index, changes)
	return Catalog.check(files[0], files[1], files[2])


## The problems Catalog.check finds with one creature's fields changed (null removes).
static func creature_problems_with(id: String, changes: Dictionary) -> PackedStringArray:
	var files: Array = stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] != id:
			continue
		for key: String in changes.keys():
			if changes[key] == null:
				item.erase(key)
			else:
				item[key] = changes[key]
	return Catalog.check(files[0], files[1], files[2])


## A battle offering every tower with health, top tier 6, with or without tower damage.
static func battle(grid: Array, waves: Array, damage: bool = true, changes: Dictionary = {}, stats: Catalog = null) -> Battle:
	return Rx.battle(grid, waves, damage, changes, stats if stats != null else catalog())
