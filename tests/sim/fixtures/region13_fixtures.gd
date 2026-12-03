# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 13 (Tenfords) as test data (docs/ARCHITECTURE.md 15.18, S20): the region 12
## fixture's stat files with the Gatehouse and the Dovecote, the Stiltwalker and Highstep, at
## the numbers of EXPANSION2 6.9, 6.10, 7.1 and 7.3. Tiers 4 to 6 follow EXPANSION2 6.18. The
## real data lands in data/stats/ with E13.1 (game designer); a tower or creature the real
## files already hold gives way to this file's copy, so these tests keep their own numbers.
## Also test creatures that walk a tile a second: a wader and two climbers.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")

## Two branches of equal length from [3, 2] to [3, 6]. The tie break sends walkers, breakers
## and climbers west, through the socket [1, 4]; with a gate there walkers go east. The spot
## [2, 3] is 1.41 tiles from the socket, [4, 5] 3.16 tiles, and [3, 4] 2 tiles.
const GATE_GRID: Array = [
	"...1...",
	"...#...",
	".#####.",
	".#o..#.",
	".G.o.#.",
	".#..o#.",
	".#####.",
	"o..B..o",
]

## A straight road down column 3 with two stepping stones at [3, 3] and [3, 4].
const STONE_GRID: Array = [
	"...1...",
	"...#...",
	"..o#o..",
	"...S...",
	"...S...",
	"...#...",
	"..o#o..",
	"...B...",
]


static func _gatehouse(cost: int, pct: int, reach: int) -> Dictionary:
	return {"cost": cost, "reach": reach, "sturdy_pct": pct, "health": 100}


static func _dovecote(cost: int, damage: int, reload_ms: int, targets: int = 1) -> Dictionary:
	var out: Dictionary = {"cost": cost, "hits": "both", "damage": damage, "reload_ms": reload_ms, "whole_map": true, "health": 100}
	if targets > 1:
		out["targets"] = targets
	return out


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.9, 6.10 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "gatehouse", "name": "Gatehouse", "plural": "Gatehouses", "info": "Makes gates near it sturdy.",
			"kind": "guard",
			"tiers": [_gatehouse(100, 200, 150), _gatehouse(100, 250, 200)],
			"specs": [
				_spec("stone_gatehouse", "Stone Gatehouse", _gatehouse(190, 400, 200),
					[_gatehouse(240, 500, 200), _gatehouse(290, 600, 200), _gatehouse(380, 700, 200)]),
				_spec("barbican", "Barbican", _gatehouse(190, 300, 350),
					[_gatehouse(240, 375, 350), _gatehouse(290, 450, 400), _gatehouse(380, 525, 400)]),
			]},
		{"id": "dovecote", "name": "Dovecote", "plural": "Dovecotes", "info": "Reaches the whole map.", "kind": "attack",
			"tiers": [_dovecote(140, 22, 2000), _dovecote(150, 36, 2000)],
			"specs": [
				_spec("royal_dovecote", "Royal Dovecote", _dovecote(260, 90, 2500),
					[_dovecote(330, 130, 2500), _dovecote(390, 170, 2500), _dovecote(520, 225, 2500)]),
				_spec("dove_flock", "Dove Flock", _dovecote(260, 32, 2000, 3),
					[_dovecote(330, 46, 2000, 3), _dovecote(390, 61, 2000, 3), _dovecote(520, 80, 2000, 3)]),
			]},
	]


## EXPANSION2 7.1 and 7.3, and test creatures that walk a tile a second.
static func creatures() -> Array:
	return [
		{"id": "stiltwalker", "name": "Stiltwalker", "info": "Climbs over closed gates.", "health": 130, "armor": 1, "speed": 80,
			"lives": 1, "bounty": 14, "climb": "over", "break_ms": 4000},
		{"id": "highstep", "name": "Highstep", "info": "Climbs gates and breaks them.", "health": 4000, "armor": 3, "speed": 30,
			"lives": 20, "bounty": 500, "boss": true, "climb": "break", "break_ms": 2000},
		{"id": "test_wader", "name": "Test Wader", "info": "Walks a tile a second.", "health": 100000, "armor": 0, "speed": 100,
			"lives": 1, "bounty": 5},
		{"id": "test_stilt", "name": "Test Stilt", "info": "Climbs, a tile a second.", "health": 100000, "armor": 0, "speed": 100,
			"lives": 1, "bounty": 5, "climb": "over", "break_ms": 4000},
		{"id": "test_step", "name": "Test Step", "info": "Climbs and breaks, a tile a second.", "health": 100000, "armor": 0,
			"speed": 100, "lives": 1, "bounty": 5, "climb": "break", "break_ms": 2000},
		{"id": "test_glider", "name": "Test Glider", "info": "Flies a tile a second.", "health": 100000, "armor": 0, "speed": 100,
			"lives": 1, "bounty": 5, "flying": true},
	]


## [towers, enemies, rules] parsed: the region 12 fixture with region 13's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Wx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 13 tower changed: tiers 0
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
