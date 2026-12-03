# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## A battle that offers many towers, for the scrolling build panel (docs/ARCHITECTURE.md 15.11).
## The real catalog has 10 towers, so the extra ones are copies of the first tower under other ids
## and names. Load with preload; it has no class name.

const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")


## The tower ids a level of `count` towers offers: the catalog's ten, then the copies.
static func ids(count: int) -> Array:
	var out: Array = Tx.ALL.duplicate()
	for i: int in range(maxi(count - out.size(), 0)):
		out.append("copy_post_%d" % i)
	return out.slice(0, count)


static func catalog(count: int) -> Catalog:
	var files: Array = Tx.stats_files()
	var towers: Array = files[0]["towers"]
	for i: int in range(maxi(count - Tx.ALL.size(), 0)):
		var copy: Dictionary = (towers[0] as Dictionary).duplicate(true)
		copy["id"] = "copy_post_%d" % i
		copy["name"] = "Copy Post %d" % i
		copy["plural"] = "Copy Posts %d" % i
		for spec: Dictionary in copy["specs"]:
			spec["id"] = "%s_%d" % [spec["id"], i]
			spec["name"] = "%s %d" % [spec["name"], i]
		towers.append(copy)
	return Catalog.from_data(files[0], files[1], files[2])


## A battle on a 12 row map with `count` towers on offer and plenty of gold.
static func battle(count: int) -> Battle:
	var cat: Catalog = catalog(count)
	return Sx.battle(Tall.grid(12), Tall.waves(), {"towers": ids(count), "start_gold": 100000, "gates": 1}, cat)
