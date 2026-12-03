# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Tiers 4 to 6 as test data (docs/ARCHITECTURE.md 15.2): the real stat files with
## `high_tiers` on every path of every tower but the Longbow Loft, so tests have towers of
## 6 tiers and one of 3. The numbers follow PROGRESSION 1.3 and 1.4 roughly. They are
## placeholders: the real ones land in data/stats/ with E9.1 (game designer), and these
## tests never read them. Also a 20 row map (15.3).

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")

## The tower left with 3 tiers.
const THREE_TIERS: String = "longbow_loft"
const PRICE_PCT: Array[int] = [125, 150, 200]
const MAIN_PCT: Array[int] = [145, 190, 250]

## A 20 row map (15.3): entrance 1 at the top left [0, 0], the base at the bottom right
## corner [6, 19]. The road goes down column 0 and along row 9. From [3, 9] one way goes
## down column 3 through the socket [3, 13], the other on along row 9 and down column 6.
## Both are 25 steps, so with no gate walkers take column 3 (south before east); a gate
## on [3, 13] sends them down column 6, past the spot [5, 18] by the far corner. 32 spots.
const TALL_GRID: Array = [
	"1o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
	"#o.o.o.",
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
]


## A high tier block made from a tier 3 path's block: the price and the path's numbers
## grown by tier (h is 0 for tier 4).
static func high_block(spec: Dictionary, h: int) -> Dictionary:
	var block: Dictionary = spec.duplicate(true)
	for key: String in ["id", "name", "info", "high_tiers"]:
		block.erase(key)
	block["cost"] = (int(spec["cost"]) * PRICE_PCT[h] / 100 + 5) / 10 * 10
	if block.has("damage"):
		block["damage"] = (int(spec["damage"]) * MAIN_PCT[h] + 50) / 100
	if block.has("slow_pct"):
		block["slow_pct"] = mini(int(spec["slow_pct"]) + 5 * (h + 1), 75)
	if block.has("boost_pct"):
		block["boost_pct"] = int(spec["boost_pct"]) + 5 * (h + 1)
	if block.has("fright_pct"):
		block["fright_pct"] = mini(int(spec["fright_pct"]) + 5 * (h + 1), 70)
	if h >= 1 and spec.has("reach"):
		block["reach"] = int(spec["reach"]) + 50
	return block


## The real stat files with high_tiers on every path of every tower but THREE_TIERS.
static func stats_files() -> Array:
	var files: Array = Fx.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		for spec: Dictionary in tower["specs"]:
			spec.erase("high_tiers")
			if tower["id"] == THREE_TIERS:
				continue
			spec["high_tiers"] = [high_block(spec, 0), high_block(spec, 1), high_block(spec, 2)]
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## A catalog with one high tier block of a tower changed: spec, then 0 to 2 for tiers 4 to 6.
static func catalog_with(id: String, spec: int, h: int, changes: Dictionary) -> Catalog:
	var files: Array = stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == id:
			(tower["specs"][spec]["high_tiers"][h] as Dictionary).merge(changes, true)
	return Catalog.from_data(files[0], files[1], files[2])


## A battle offering every tower on a level with this top tier (3 leaves the key out).
static func battle(grid: Array, waves: Array, top: int, changes: Dictionary = {}, stats: Catalog = null,
		twist: Array[Dictionary] = []) -> Battle:
	var cat: Catalog = stats if stats != null else catalog()
	var data: Dictionary = Fx.level_data(grid, waves, changes)
	var ids: Array = []
	for id: StringName in cat.tower_ids():
		ids.append(String(id))
	data["towers"] = ids
	if top != 3:
		data["top_tier"] = top
	data.merge(changes, true)
	var level: LevelData = LevelData.from_data(data, cat)
	if level == null:
		return null
	return Battle.create(level, cat, false, twist)


## Places a tower and takes it to `tier`, picking `spec` on the step to tier 3.
static func build(b: Battle, cell: Vector2i, type: StringName, tier: int = 1, spec: int = 0) -> TowerState:
	b.place_tower(cell, type)
	for t: int in range(2, tier + 1):
		b.upgrade_tower(cell, spec if t == 3 else -1)
	return b.tower_at(cell)
