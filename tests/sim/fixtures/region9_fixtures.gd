# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Region 9 (Copper Gorge) as test data (docs/ARCHITECTURE.md 15.18, S16): the damage
## fixture's stat files (tiers 4 to 6 and health) with the Firefly Jar and the Tinker's
## Shed, the Gnawler and Rumblefoot, at the numbers of EXPANSION2 6.1, 6.2, 5.2 and 7.3.
## Tiers 4 to 6 are placeholders in the shape of EXPANSION2 6.18. The real data lands in
## data/stats/ with E9.1 (game designer); a tower or creature the real files already hold
## gives way to this file's copy, so these tests keep their own numbers. Also test
## creatures that stand still, for the jump tests.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")

## A road that comes down column 0 and runs along row 2 to the base at its east end, past
## eight spots in row 1 and row 3. A tower at [3, 1] reaches row 2 from column 1 to 5.
const ROW_GRID: Array = [
	"1o.o.o.",
	"#oooooo",
	"######B",
	".ooooo.",
	".......",
	".......",
	".......",
	".......",
]


static func _jar(cost: int, damage: int, reach: int, jumps: int, jump_reach: int) -> Dictionary:
	return {"cost": cost, "reach": reach, "hits": "both", "damage": damage, "reload_ms": 1000,
		"jumps": jumps, "jump_reach": jump_reach, "health": 100}


static func _shed(cost: int, mend: int, reach: int, all: bool = false) -> Dictionary:
	var out: Dictionary = {"cost": cost, "reach": reach, "reload_ms": 1000, "mend": mend, "health": 100}
	if all:
		out["mend_all"] = true
	return out


static func _spec(id: String, name: String, block: Dictionary, high: Array) -> Dictionary:
	var out: Dictionary = {"id": id, "name": name, "info": "A test path.", "high_tiers": high}
	out.merge(block)
	return out


## EXPANSION2 6.1 and 6.2, in the file's units.
static func towers() -> Array:
	return [
		{"id": "firefly_jar", "name": "Firefly Jar", "plural": "Firefly Jars", "info": "Its hit jumps on.", "kind": "attack",
			"tiers": [_jar(120, 6, 250, 2, 150), _jar(130, 9, 300, 2, 150)],
			"specs": [
				_spec("firefly_swarm", "Firefly Swarm", _jar(230, 12, 300, 4, 150),
					[_jar(290, 17, 300, 4, 150), _jar(350, 23, 350, 5, 150), _jar(460, 30, 350, 5, 150)]),
				_spec("far_flicker", "Far Flicker", _jar(230, 18, 300, 2, 250),
					[_jar(290, 26, 300, 2, 250), _jar(350, 34, 350, 2, 300), _jar(460, 45, 350, 2, 300)]),
			]},
		{"id": "tinkers_shed", "name": "Tinker's Shed", "plural": "Tinker's Sheds", "info": "Mends towers.", "kind": "mend",
			"tiers": [_shed(100, 3, 150), _shed(100, 5, 200)],
			"specs": [
				_spec("master_tinker", "Master Tinker", _shed(190, 10, 250),
					[_shed(240, 12, 250), _shed(290, 15, 250), _shed(380, 18, 250)]),
				_spec("patch_crew", "Patch Crew", _shed(190, 3, 200, true),
					[_shed(240, 4, 200, true), _shed(290, 5, 250, true), _shed(380, 5, 250, true)]),
			]},
	]


## EXPANSION2 5.2, 7.1 and 7.3, and the still test creatures: speed 1, a tile in 100 s.
static func creatures() -> Array:
	return [
		{"id": "gnawler", "name": "Gnawler", "info": "Bites the nearest tower.", "health": 70, "armor": 0, "speed": 90,
			"lives": 1, "bounty": 10, "tower_attack": {"damage": 5, "reach": 150, "every_ms": 2000, "pick": "nearest"}},
		{"id": "rumblefoot", "name": "Rumblefoot", "info": "Stomps every tower near it.", "health": 3600, "armor": 2, "speed": 35,
			"lives": 20, "bounty": 400, "boss": true,
			"tower_attack": {"damage": 20, "reach": 150, "every_ms": 5000, "pick": "all"},
			"release": {"at_pct": 50, "enemy": "gnawler", "count": 4, "gap_ms": 300}},
		{"id": "test_post", "name": "Test Post", "info": "Stands still.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5},
		{"id": "test_shell", "name": "Test Shell", "info": "Stands still in armor.", "health": 100000, "armor": 4, "speed": 1,
			"lives": 1, "bounty": 5},
		{"id": "test_soap", "name": "Test Soap", "info": "Stands still in a bubble.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "bubble": true},
		{"id": "test_flier", "name": "Test Flier", "info": "Hangs in the air.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "flying": true},
	]


## [towers, enemies, rules] parsed: the damage fixture with region 9's towers and creatures.
static func stats_files() -> Array:
	var files: Array = Dx.stats_files()
	files[0]["towers"] = Tx.replaced(files[0]["towers"], towers())
	files[1]["enemies"] = Tx.replaced(files[1]["enemies"], creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The catalog with one block of a region 9 tower changed: tiers 0 and 1, then specs 0 and
## 1, as index 0 to 3; 4 to 9 are the high tiers of spec 0, then spec 1. A null value
## removes the key.
static func catalog_with(id: String, index: int, changes: Dictionary) -> Catalog:
	var files: Array = stats_files()
	_change(files, id, index, changes)
	return Catalog.from_data(files[0], files[1], files[2])


static func _change(files: Array, id: String, index: int, changes: Dictionary) -> void:
	for item: Dictionary in files[0]["towers"]:
		if item["id"] != id:
			continue
		var block: Dictionary = {}
		if index < 2:
			block = item["tiers"][index]
		elif index < 4:
			block = item["specs"][index - 2]
		else:
			block = item["specs"][(index - 4) / 3]["high_tiers"][(index - 4) % 3]
		for key: String in changes.keys():
			if changes[key] == null:
				block.erase(key)
			else:
				block[key] = changes[key]


## The problems Catalog.check finds with one block changed.
static func problems_with(id: String, index: int, changes: Dictionary) -> PackedStringArray:
	var files: Array = stats_files()
	_change(files, id, index, changes)
	return Catalog.check(files[0], files[1], files[2])


## A battle offering every tower with health, top tier 6, with or without tower damage.
static func battle(grid: Array, waves: Array, damage: bool = true, changes: Dictionary = {}, stats: Catalog = null) -> Battle:
	var cat: Catalog = stats if stats != null else catalog()
	var data: Dictionary = Fx.level_data(grid, waves, {"start_gold": 100000, "top_tier": 6})
	if damage:
		data["tower_damage"] = true
	data["towers"] = Dx.towers_with_health(cat)
	data.merge(changes, true)
	var level: LevelData = LevelData.from_data(data, cat)
	if level == null:
		return null
	return Battle.create(level, cat, false, [])


## Puts a walker at a cell's center, as if it had just reached it, plus `offset` sub-units.
static func put(b: Battle, enemy: EnemyState, cell: Vector2i, offset: Vector2i = Vector2i.ZERO) -> void:
	enemy.from_cell = cell
	enemy.to_cell = cell
	enemy.to_node = b.map.node_of(cell)
	enemy.progress = Sim.UNIT
	enemy.step_dir = Vector2i.ZERO
	enemy.pos = Sim.center(cell) + offset
	enemy.prev_pos = enemy.pos


## A battle in its first wave with `count` still creatures of `enemy` on the map, none
## of them shot at yet (the towers come after).
static func still_crowd(enemy: String, count: int, damage: bool = false, stats: Catalog = null) -> Battle:
	var b: Battle = battle(ROW_GRID, [{"groups": [Fx.group(enemy, count, 0, 50)]}], damage, {}, stats)
	if b == null or b.start_next_wave() != Battle.DONE:
		return null
	Fx.steps(b, count)
	b.take_events()
	return b
