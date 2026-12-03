# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 12 (Fairmeadow) as test data (docs/ARCHITECTURE.md 15.18, S19): the region 11
## fixture's stat files with the Wishing Well and the Cuckoo Clock, the Popthorn, the
## Drumkin, the Pickpocket and Boomtum, at the numbers of EXPANSION2 5.2, 6.7, 6.8, 7.1 and
## 7.3. Tiers 4 to 6 follow EXPANSION2 6.18. The real data lands in data/stats/ with E12.1
## (game designer); a tower or creature the real files already hold gives way to this
## file's copy, so these tests keep their own numbers. Also still test creatures: a
## drummer, a burster and a thief.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Lx: GDScript = preload("res://tests/sim/fixtures/region11_fixtures.gd")


static func _well(cost: int, pct: int, reach: int) -> Dictionary:
	return {"cost": cost, "reach": reach, "well_pct": pct, "health": 100}


static func _clock(cost: int, every_ms: int, hold_ms: int, reach: int, hits: String = "ground") -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": hits, "reload_ms": every_ms, "hold_ms": hold_ms, "health": 100}


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.7, 6.8 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "wishing_well", "name": "Wishing Well", "plural": "Wishing Wells", "info": "Pops in its ring pay more.",
			"kind": "well",
			"tiers": [_well(100, 20, 200), _well(100, 30, 250)],
			"specs": [
				_spec("golden_well", "Golden Well", _well(190, 50, 250),
					[_well(240, 55, 250), _well(290, 60, 250), _well(380, 70, 250)]),
				_spec("deep_well", "Deep Well", _well(190, 30, 350),
					[_well(240, 35, 350), _well(290, 40, 400), _well(380, 45, 400)]),
			]},
		{"id": "cuckoo_clock", "name": "Cuckoo Clock", "plural": "Cuckoo Clocks", "info": "Holds walkers on a beat.",
			"kind": "hold",
			"tiers": [_clock(110, 4000, 500, 200), _clock(110, 4000, 750, 250)],
			"specs": [
				_spec("grandfather_clock", "Grandfather Clock", _clock(200, 5000, 1250, 250),
					[_clock(250, 5000, 1550, 250), _clock(300, 5000, 1900, 250), _clock(400, 5000, 2200, 250)]),
				_spec("town_clock", "Town Clock", _clock(200, 3000, 750, 300, "both"),
					[_clock(250, 3000, 950, 300, "both"), _clock(300, 3000, 1100, 350, "both"),
						_clock(400, 3000, 1300, 350, "both")]),
			]},
	]


## EXPANSION2 5.2, 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "popthorn", "name": "Popthorn", "info": "Scratches towers when popped.", "health": 100, "armor": 0, "speed": 100,
			"lives": 1, "bounty": 12, "burst": {"damage": 15, "reach": 150}},
		{"id": "drumkin", "name": "Drumkin", "info": "Drums its neighbors faster.", "health": 110, "armor": 1, "speed": 80,
			"lives": 1, "bounty": 14, "drum": {"pct": 30, "reach": 150}},
		{"id": "pickpocket", "name": "Pickpocket", "info": "Takes gold, not lives.", "health": 60, "armor": 0, "speed": 130,
			"lives": 0, "bounty": 15, "steal": 20},
		{"id": "boomtum", "name": "Boomtum", "info": "Drums, then bursts.", "health": 3600, "armor": 2, "speed": 35,
			"lives": 20, "bounty": 450, "boss": true, "drum": {"pct": 30, "reach": 300}, "burst": {"damage": 40, "reach": 200}},
		{"id": "test_drum", "name": "Test Drum", "info": "Stands still, drumming.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "drum": {"pct": 30, "reach": 150}},
		{"id": "test_pop", "name": "Test Pop", "info": "Stands still, bursts.", "health": 40, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 10, "burst": {"damage": 15, "reach": 150}},
		{"id": "test_thief", "name": "Test Thief", "info": "Steals, slowly.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 0, "bounty": 5, "steal": 20},
	]


## [towers, enemies, rules] parsed: the region 11 fixture with region 12's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Lx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 12 tower changed: tiers 0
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
