# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 16 (Dawnreach) as test data (docs/ARCHITECTURE.md 15.18, S23): the region 15
## fixture's stat files with the Rooster Coop and the Treehouse, the Fluffle and Old Midnight,
## at the numbers of EXPANSION2 6.15, 6.16, 7.1 and 7.3. Tiers 4 to 6 follow EXPANSION2 6.18.
## The real data lands in data/stats/ with E16.1 (game designer); a tower or creature the real
## files already hold gives way to this file's copy, so these tests keep their own numbers.
## Also still test creatures: one that fluffs, one that splits and one that digs.

const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Bx: GDScript = preload("res://tests/sim/fixtures/region15_fixtures.gd")


static func _coop(cost: int, reload_ms: int, reach: int, targets: int = 1) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "reload_ms": reload_ms, "health": 100}
	if targets != 1:
		out["targets"] = targets
	return out


static func _tree(cost: int, damage: int, reload_ms: int, reach: int, most: int = 50) -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": "both", "damage": damage, "reload_ms": reload_ms,
		"growth_step": 10, "growth_max": most, "health": 100}


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.15, 6.16 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "rooster_coop", "name": "Rooster Coop", "plural": "Rooster Coops", "info": "Sends the biggest walker home.",
			"kind": "crow",
			"tiers": [_coop(150, 20000, 200), _coop(150, 15000, 250)],
			"specs": [
				_spec("loud_rooster", "Loud Rooster", _coop(280, 10000, 250),
					[_coop(350, 8000, 250), _coop(420, 6650, 300), _coop(560, 5700, 300)]),
				_spec("dawn_chorus", "Dawn Chorus", _coop(280, 15000, 300, 2),
					[_coop(350, 12000, 300, 2), _coop(420, 10000, 350, 2), _coop(560, 8550, 350, 3)]),
			]},
		{"id": "treehouse", "name": "Treehouse", "plural": "Treehouses", "info": "Grows after each wave.", "kind": "attack",
			"tiers": [_tree(140, 16, 1500, 300), _tree(150, 26, 1500, 350)],
			"specs": [
				_spec("mighty_oak", "Mighty Oak", _tree(260, 38, 1500, 350, 100),
					[_tree(330, 55, 1500, 350, 100), _tree(390, 72, 1500, 400, 100), _tree(520, 95, 1500, 400, 100)]),
				_spec("acorn_storm", "Acorn Storm", _tree(260, 13, 500, 350),
					[_tree(330, 19, 500, 350), _tree(390, 25, 500, 400), _tree(520, 33, 500, 400)]),
			]},
	]


## EXPANSION2 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "fluffle", "name": "Fluffle", "info": "Fluffs back to full if left alone.", "health": 150, "armor": 1,
			"speed": 80, "lives": 1, "bounty": 15, "fluff_ms": 3000},
		{"id": "old_midnight", "name": "Old Midnight", "info": "Stomps towers, cloaks itself, calls Fluffles.",
			"health": 5000, "armor": 4, "speed": 30, "lives": 20, "bounty": 600, "boss": true,
			"tower_attack": {"damage": 25, "reach": 200, "every_ms": 6000, "pick": "all"},
			"dig_first_ms": 8000, "dig_every_ms": 10000, "dig_ms": 2000,
			"summon": {"enemy": "fluffle", "count": 2, "every_ms": 8000, "gap_ms": 300}},
		{"id": "test_fluff", "name": "Test Fluff", "info": "Stands still, fluffing.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "fluff_ms": 3000},
		{"id": "test_puffer", "name": "Test Puffer", "info": "Stands still, and splits.", "health": 100000, "armor": 0,
			"speed": 1, "lives": 1, "bounty": 5, "split_into": "test_post", "split_count": 2, "split_gap_ms": 300},
		{"id": "test_digger", "name": "Test Digger", "info": "Stands still, and digs under at once.", "health": 100000,
			"armor": 0, "speed": 1, "lives": 1, "bounty": 5, "dig_first_ms": 50, "dig_every_ms": 60000, "dig_ms": 10000},
	]


## [towers, enemies, rules] parsed: the region 15 fixture with region 16's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Bx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a tower changed: tiers 0 and 1, then
## specs 0 and 1, as index 0 to 3; 4 to 9 are the high tiers of spec 0, then spec 1. A null
## value removes the key.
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
