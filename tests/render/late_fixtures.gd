# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Battles for the render checks of regions 14 to 16 (docs/ARCHITECTURE.md 15.18). They play on the damage fixture
## (tower_damage_fixtures.gd): data/stats/ does not hold the new creatures yet, so each is a copy of one of the test
## creatures under the real id, and the view draws its own look. Nothing here is the game's own code.

const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")

## [new id, test creature copied, boss]. The flyers drop, the others bite or grab. The Fluffle and Old Midnight have no attack.
const COPIES: Array = [
	["dropper", "test_dropper", false], ["squallwing", "test_dropper", true],
	["goldnose", "test_biter", false], ["grabblepaws", "test_grabber", true],
	["fluffle", "test_biter", false], ["old_midnight", "test_biter", true],
]
const QUIET: Array[String] = ["fluffle", "old_midnight"]


## The damage fixture's catalog with the towers of Td.COPIED_TOWERS and every creature of COPIES.
static func catalog() -> Catalog:
	var files: Array = Dx.stats_files()
	var towers: Array = files[0]["towers"]
	for id: String in Td.COPIED_TOWERS:
		for t: Dictionary in towers:
			if t["id"] == "sling_post":
				var copy: Dictionary = t.duplicate(true)
				copy["id"] = id
				copy["name"] = id.capitalize()
				copy["plural"] = id.capitalize() + "s"
				for spec: Dictionary in copy["specs"]:
					spec["id"] = "%s_%s" % [id, spec["id"]]
					spec["name"] = "Path %s" % (spec["id"] as String).right(1)
				towers.append(copy)
				break
	var enemies: Array = files[1]["enemies"]
	var made: Array = []
	for row: Array in COPIES:
		for item: Dictionary in enemies:
			if item["id"] == row[1]:
				var copy: Dictionary = item.duplicate(true)
				copy["id"] = row[0]
				copy["name"] = (row[0] as String).capitalize()
				copy["health"] = 100000
				if row[2]:
					copy["boss"] = true
					copy["lives"] = 20
				else:
					copy.erase("boss")
				if (row[0] as String) in QUIET:
					copy.erase("tower_attack")
				made.append(copy)
				break
	enemies.append_array(made)
	return Catalog.from_data(files[0], files[1], files[2])


## The small map of the damage fixture with a Lullaby Bell on each of its four spots, and one wave of `count`
## creatures of `enemy`.
static func small(enemy: String, count: int = 1) -> Battle:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of(enemy, count), {}, catalog())
	assert(b != null)
	for cell: Vector2i in Td.NEAR + Td.FAR:
		assert(b.place_tower(cell, &"lullaby_bell") == Battle.DONE)
	return b
