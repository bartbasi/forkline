# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 11 (Heatherfold) as test data (docs/ARCHITECTURE.md 15.18, S18): the region 10
## fixture's stat files with the Woodpecker Post and the Nettle Hut, the Potlid, the Wobbler
## and Kettlehump, at the numbers of EXPANSION2 6.5, 6.6, 7.1 and 7.3. Tiers 4 to 6 follow
## EXPANSION2 6.18. The real data lands in data/stats/ with E11.1 (game designer); a tower or
## creature the real files already hold gives way to this file's copy, so these tests keep
## their own numbers. Also still test creatures: a lender and a capped one.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")


static func _beak(cost: int, damage: int, reload_ms: int, reach: int, peck: int, targets: int = 1) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "hits": "ground", "damage": damage, "reload_ms": reload_ms,
		"peck": peck, "health": 100}
	if targets > 1:
		out["targets"] = targets
	return out


static func _nettle(cost: int, damage: int, reach: int, sting: int, splash: int = 0) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "hits": "ground", "damage": damage, "reload_ms": 1000,
		"sting": sting, "sting_ms": 3000, "health": 100}
	if splash > 0:
		out["splash"] = splash
	return out


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.5, 6.6 and 6.18, in the file's units.
static func towers() -> Array:
	return [
		{"id": "woodpecker_post", "name": "Woodpecker Post", "plural": "Woodpecker Posts", "info": "Pecks armor away.",
			"kind": "attack",
			"tiers": [_beak(110, 4, 500, 250, 1), _beak(120, 5, 400, 300, 1)],
			"specs": [
				_spec("ironbeak", "Ironbeak", _beak(220, 8, 400, 300, 2),
					[_beak(280, 12, 400, 300, 2), _beak(330, 15, 400, 350, 3), _beak(440, 20, 400, 350, 3)]),
				_spec("twin_beaks", "Twin Beaks", _beak(220, 5, 400, 300, 1, 2),
					[_beak(280, 7, 400, 300, 1, 2), _beak(330, 10, 400, 350, 1, 3), _beak(440, 13, 400, 350, 1, 3)]),
			]},
		{"id": "nettle_hut", "name": "Nettle Hut", "plural": "Nettle Huts", "info": "Stings over 3 s.", "kind": "attack",
			"tiers": [_nettle(120, 2, 250, 2), _nettle(130, 3, 300, 3)],
			"specs": [
				_spec("great_nettle", "Great Nettle", _nettle(230, 4, 300, 7),
					[_nettle(290, 5, 300, 10), _nettle(350, 6, 350, 13), _nettle(460, 7, 350, 18)]),
				_spec("nettle_patch", "Nettle Patch", _nettle(230, 4, 300, 3, 100),
					[_nettle(290, 5, 300, 4, 100), _nettle(350, 6, 350, 6, 150), _nettle(460, 7, 350, 8, 150)]),
			]},
	]


## EXPANSION2 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "potlid", "name": "Potlid", "info": "Lends armor to its neighbors.", "health": 120, "armor": 3, "speed": 70,
			"lives": 2, "bounty": 14, "lend": {"armor": 3, "reach": 150}},
		{"id": "wobbler", "name": "Wobbler", "info": "No hit takes much off it.", "health": 200, "armor": 0, "speed": 80,
			"lives": 2, "bounty": 18, "cap_pct": 5},
		{"id": "kettlehump", "name": "Kettlehump", "info": "Lends armor, capped.", "health": 4000, "armor": 6, "speed": 30,
			"lives": 20, "bounty": 450, "boss": true, "lend": {"armor": 4, "reach": 200}, "cap_pct": 2},
		{"id": "test_lid", "name": "Test Lid", "info": "Stands still, lending.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "lend": {"armor": 3, "reach": 150}},
		{"id": "test_jelly", "name": "Test Jelly", "info": "Stands still, capped.", "health": 1010, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "cap_pct": 5},
	]


## [towers, enemies, rules] parsed: the region 10 fixture with region 11's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Hx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The problems Catalog.check finds with one block of a region 11 tower changed: tiers 0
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
