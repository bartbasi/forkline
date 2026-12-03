# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 15 (Blossomvale) as test data (docs/ARCHITECTURE.md 15.18, S22): the region 14
## fixture's stat files with the Library and the Fox Den, the Goldnose, the Slippet and
## Grabblepaws, at the numbers of EXPANSION2 5.2, 6.13, 6.14, 7.1 and 7.3. Tiers 4 to 6 follow
## EXPANSION2 6.18. The real data lands in data/stats/ with E15.1 (game designer); a tower or
## creature the real files already hold gives way to this file's copy, so these tests keep
## their own numbers. Also still test creatures: a slippery one, a costly biter and a slippery
## grabber.

const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Kx: GDScript = preload("res://tests/sim/fixtures/region14_fixtures.gd")


static func _library(cost: int, reach: int, hush_ms: int = 1000, hits: String = "ground") -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": hits, "hush_ms": hush_ms, "health": 100}


static func _fox(cost: int, damage: int, reach: int, hits: String = "ground") -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": hits, "damage": damage, "reload_ms": 1000, "pounce_pct": 300, "health": 100}


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.13, 6.14 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "library", "name": "Library", "plural": "Libraries", "info": "Creatures in its ring can't hurt towers.",
			"kind": "hush",
			"tiers": [_library(110, 200), _library(110, 250)],
			"specs": [
				_spec("archive", "Archive", _library(200, 350),
					[_library(250, 350, 1250), _library(300, 400, 1500), _library(400, 400, 1750)]),
				_spec("rooftop_library", "Rooftop Library", _library(200, 300, 1000, "both"),
					[_library(250, 300, 1250, "both"), _library(300, 350, 1500, "both"), _library(400, 350, 1750, "both")]),
			]},
		{"id": "fox_den", "name": "Fox Den", "plural": "Fox Dens", "info": "Hits three times as hard on slowed walkers.",
			"kind": "attack",
			"tiers": [_fox(130, 8, 250), _fox(130, 11, 300)],
			"specs": [
				_spec("silver_fox", "Silver Fox", _fox(240, 20, 300),
					[_fox(300, 29, 300), _fox(360, 38, 300), _fox(480, 50, 300)]),
				_spec("leaping_fox", "Leaping Fox", _fox(240, 12, 300, "both"),
					[_fox(300, 17, 300, "both"), _fox(360, 23, 300, "both"), _fox(480, 30, 300, "both")]),
			]},
	]


## EXPANSION2 5.2, 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "goldnose", "name": "Goldnose", "info": "Bites the most costly tower.", "health": 120, "armor": 2, "speed": 90,
			"lives": 1, "bounty": 15, "tower_attack": {"damage": 10, "reach": 200, "every_ms": 2000, "pick": "costly"}},
		{"id": "slippet", "name": "Slippet", "info": "Only aimed hits touch it.", "health": 100, "armor": 0, "speed": 100,
			"lives": 1, "bounty": 12, "slippery": true},
		{"id": "grabblepaws", "name": "Grabblepaws", "info": "Grabs the most costly tower.", "health": 4000, "armor": 4,
			"speed": 35, "lives": 20, "bounty": 550, "boss": true, "slippery": true,
			"tower_attack": {"damage": 30, "reach": 250, "every_ms": 3000, "pick": "costly"}},
		{"id": "test_slip", "name": "Test Slip", "info": "Stands still, slippery.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "slippery": true},
		{"id": "test_nose", "name": "Test Nose", "info": "Stands still, biting the costly tower.", "health": 100000, "armor": 0,
			"speed": 1, "lives": 1, "bounty": 5, "tower_attack": {"damage": 10, "reach": 200, "every_ms": 2000, "pick": "costly"}},
		{"id": "test_grab", "name": "Test Grab", "info": "Stands still, slippery, grabbing.", "health": 100000, "armor": 0,
			"speed": 1, "lives": 1, "bounty": 5, "slippery": true,
			"tower_attack": {"damage": 10, "reach": 200, "every_ms": 1000, "pick": "costly"}},
	]


## [towers, enemies, rules] parsed: the region 14 fixture with region 15's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Kx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 15 tower changed: tiers 0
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
