# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Tall test maps for the scrolling battle screen (docs/ARCHITECTURE.md 15.4). Maps of 12 to
## 20 rows, 7 columns wide: an entrance at the top left, a road down column 0 and across, and
## two ways down to the base at the bottom right, one through a gate socket. Spots fill the
## upper rows so every row has something to tap. Load with preload; it has no class name.

const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")


## A grid of `rows` rows (12 to 20). The socket "G" is on the middle road, 3 rows under the
## crossing road.
static func grid(rows: int) -> Array:
	var made: Array = ["1o.o.o."]
	for i: int in rows - 12:
		made.append("#o.o.o.")
	made.append_array([
		"#######",
		"o.o#..#",
		"o.o#..#",
		"...#..#",
		"...G..#",
		"...#..#",
		"...#..#",
		"...#..#",
		"...#..#",
		"...#.o#",
		"...###B",
	])
	return made


static func waves() -> Array:
	return [
		{"groups": [Sx.group("scamp", 3), Sx.group("flitter", 2, 2000)]},
		{"groups": [Sx.group("scamp", 3)]},
	]


## A battle on a map of `rows` rows with one gate in hand and plenty of gold.
static func battle(rows: int = 20, extra: Dictionary = {}) -> Battle:
	var changes: Dictionary = {"start_gold": 2000, "gates": 1}
	changes.merge(extra, true)
	return Tx.battle(grid(rows), waves(), changes)


## A Progress that has seen every tower and creature, so no first sight card opens.
static func seen(catalog: Catalog) -> Progress:
	var progress: Progress = Progress.new()
	for id: StringName in catalog.tower_ids():
		progress.mark_seen(id)
	for id: StringName in catalog.enemy_ids():
		progress.mark_seen(id)
	return progress
