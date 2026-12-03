# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 14 (Breezy Downs) as test data (docs/ARCHITECTURE.md 15.18, S21): the region 13
## fixture's stat files with the Weather Vane and the Kite Post, the Dropper, the Dartling and
## Squallwing, at the numbers of EXPANSION2 5.2, 6.11, 6.12, 7.1 and 7.3. Tiers 4 to 6 follow
## EXPANSION2 6.18. The real data lands in data/stats/ with E14.1 (game designer); a tower or
## creature the real files already hold gives way to this file's copy, so these tests keep
## their own numbers. Also test flyers that fly a tile a second: a boss and a dropper.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Mx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")

## A straight road down column 3 from the entrance [3, 0] to the base [3, 9], so a flyer's
## straight line runs down x = 3.5 tiles, 9 tiles long. Spots 1 tile from the line in columns
## 2 and 4, 2 tiles in columns 1 and 5, and 3 tiles in columns 0 and 6; [0, 0] and [6, 0] lie
## beside the line's start, [2, 9] and [4, 9] beside its end.
const SKY_GRID: Array = [
	"o..1..o",
	".oo#oo.",
	"...#...",
	"o.o#o.o",
	"...#...",
	".oo#oo.",
	"...#...",
	"o.o#o.o",
	"...#...",
	"..oBo..",
]


static func _vane(cost: int, reach: int, hover_ms: int = 0) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "health": 100}
	if hover_ms > 0:
		out["hover_ms"] = hover_ms
	return out


static func _kite(cost: int, damage: int, reload_ms: int, reach: int, line: int) -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": "air", "damage": damage, "reload_ms": reload_ms, "line": line, "health": 100}


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.11, 6.12 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "weather_vane", "name": "Weather Vane", "plural": "Weather Vanes", "info": "Bends the flight of flyers.",
			"kind": "vane",
			"tiers": [_vane(100, 200), _vane(100, 250)],
			"specs": [
				_spec("tall_vane", "Tall Vane", _vane(190, 350), [_vane(240, 400), _vane(290, 450), _vane(380, 500)]),
				_spec("whirling_vane", "Whirling Vane", _vane(190, 250, 1500),
					[_vane(240, 250, 1900), _vane(290, 250, 2250), _vane(380, 250, 2600)]),
			]},
		{"id": "kite_post", "name": "Kite Post", "plural": "Kite Posts", "info": "Sweeps a line of flyers.", "kind": "attack",
			"tiers": [_kite(120, 10, 2000, 300, 80), _kite(130, 18, 2000, 350, 80)],
			"specs": [
				_spec("box_kite", "Box Kite", _kite(240, 45, 2500, 400, 100),
					[_kite(300, 65, 2500, 400, 100), _kite(360, 86, 2500, 400, 100), _kite(480, 113, 2500, 400, 100)]),
				_spec("kite_train", "Kite Train", _kite(240, 16, 1000, 350, 80),
					[_kite(300, 23, 1000, 350, 80), _kite(360, 30, 1000, 350, 80), _kite(480, 40, 1000, 350, 80)]),
			]},
	]


## EXPANSION2 5.2, 7.1 and 7.3, and test flyers that fly a tile a second.
static func creatures() -> Array:
	return [
		{"id": "dropper", "name": "Dropper", "info": "Drops stones on towers.", "health": 80, "armor": 1, "speed": 90,
			"lives": 1, "bounty": 12, "flying": true,
			"tower_attack": {"damage": 8, "reach": 150, "every_ms": 2000, "pick": "nearest"}},
		{"id": "dartling", "name": "Dartling", "info": "The fastest flyer.", "health": 50, "armor": 0, "speed": 200,
			"lives": 1, "bounty": 8, "flying": true},
		{"id": "squallwing", "name": "Squallwing", "info": "Drops on towers below it.", "health": 3000, "armor": 3, "speed": 30,
			"lives": 20, "bounty": 500, "boss": true, "flying": true,
			"tower_attack": {"damage": 20, "reach": 150, "every_ms": 5000, "pick": "all"},
			"release": {"at_pct": 50, "enemy": "dropper", "count": 4, "gap_ms": 300}},
		{"id": "test_glide_boss", "name": "Test Glide Boss", "info": "A boss flying a tile a second.", "health": 100000,
			"armor": 0, "speed": 100, "lives": 20, "bounty": 100, "boss": true, "flying": true},
		{"id": "test_glide_drop", "name": "Test Glide Drop", "info": "Drops on towers, a tile a second.", "health": 100000,
			"armor": 0, "speed": 100, "lives": 1, "bounty": 5, "flying": true,
			"tower_attack": {"damage": 5, "reach": 150, "every_ms": 1000, "pick": "nearest"}},
	]


## [towers, enemies, rules] parsed: the region 13 fixture with region 14's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Mx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 14 tower changed: tiers 0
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


## Moves a flyer to fly a fresh straight line from `start`, as if it had just appeared there
## with no vane about.
static func fly_from(b: Battle, enemy: EnemyState, start: Vector2i) -> void:
	b._launch(enemy, start)
	b._place(enemy)
	enemy.prev_pos = enemy.pos
	b._bucket_ok = false
