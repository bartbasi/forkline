# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## L9 (docs/ARCHITECTURE.md 15.9, 15.18): the hard rules of tunnels, bridges and slides moved from
## tests/levels/fixtures/map_rules.gd into MapShape. This test proves nothing was lost in the move. It keeps
## the fixture's hard checks as they were before L9, as a reference only, and compares them with MapShape on
## every campaign level, every run stack, and many broken copies of the campaign maps, cell by cell.
## It only reads files.

const Files: GDScript = preload("res://tests/levels/fixtures/level_files.gd")
const Rules: GDScript = preload("res://tests/levels/fixtures/map_rules.gd")
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## The feature characters laid on plain road to break the campaign maps.
const SINGLE_CHARS: String = "TXv>"
## The longest straight run of one character laid on plain road.
const LONGEST_RUN: int = 5
## Breaks start at one plain road tile in this many, a different one on each map, to keep the test quick.
const STRIDE: int = 3
## The codes the reference before L9 never had: a broken copy of a region 13 map may lay a feature beside its stones.
const STONE_CODES: Array[StringName] = [MapShape.STONES]

var catalog: Catalog = null


func before_each() -> void:
	catalog = Files.catalog()


# The reference: the fixture's hard checks before L9, each break as one key "code/case/cells".

## The cells of one feature, in reading order.
static func _tiles(level: LevelData, feature: LevelData.Feature) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			if level.feature_at(Vector2i(c, r)) == feature:
				out.append(Vector2i(c, r))
	return out


## The groups of tiles joined north, south, east or west, each in reading order.
static func _groups(tiles: Array[Vector2i]) -> Array[Array]:
	var done: Dictionary = {}
	var out: Array[Array] = []
	for start: Vector2i in tiles:
		if done.has(start):
			continue
		var run: Array[Vector2i] = []
		var todo: Array[Vector2i] = [start]
		done[start] = true
		while not todo.is_empty():
			var cell: Vector2i = todo.pop_back()
			run.append(cell)
			for side: Vector2i in SIDES:
				var next: Vector2i = cell + side
				if tiles.has(next) and not done.has(next):
					done[next] = true
					todo.append(next)
		run.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
		out.append(run)
	return out


static func _key(code: String, case: String, cells: Array) -> String:
	return "%s/%s/%s" % [code, case, cells]


## RULES 3.6, the hard part of the old tunnel_problems (the quarter share is a guide and stays in the fixture).
static func _old_tunnels(level: LevelData, out: Dictionary) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.TUNNEL)
	if tiles.size() > 6:
		out[_key("tunnels", "many", [])] = true
	for run: Array in _groups(tiles):
		var rows: Dictionary = {}
		var columns: Dictionary = {}
		for cell: Vector2i in run:
			rows[cell.y] = true
			columns[cell.x] = true
		if run.size() > 4:
			out[_key("tunnels", "shape", run)] = true
		if rows.size() > 1 and columns.size() > 1:
			out[_key("tunnels", "shape", run)] = true
		var along_column: bool = columns.size() == 1 and rows.size() > 1
		var along_row: bool = rows.size() == 1 and columns.size() > 1
		for cell: Vector2i in run:
			var up: bool = level.is_road(cell + Vector2i.UP)
			var down: bool = level.is_road(cell + Vector2i.DOWN)
			var left: bool = level.is_road(cell + Vector2i.LEFT)
			var right: bool = level.is_road(cell + Vector2i.RIGHT)
			var vertical: bool = up and down and not left and not right
			var horizontal: bool = left and right and not up and not down
			if not vertical and not horizontal:
				out[_key("tunnels", "shape", run)] = true
			elif (along_column and not vertical) or (along_row and not horizontal):
				out[_key("tunnels", "shape", run)] = true
	for cell: Vector2i in tiles:
		for side: Vector2i in SIDES:
			if level.sockets.has(cell + side):
				out[_key("tunnels", "socket", [cell, cell + side])] = true


## RULES 3.7, the old bridge_problems.
static func _old_bridges(level: LevelData, out: Dictionary) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.BRIDGE)
	if tiles.size() > 3:
		out[_key("bridges", "many", [])] = true
	for cell: Vector2i in tiles:
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if not level.is_road(next):
				out[_key("bridges", "sides", [cell])] = true
			elif tiles.has(next):
				var pair: Array = [cell, next] if tiles.find(cell) < tiles.find(next) else [next, cell]
				out[_key("bridges", "touch", pair)] = true


## RULES 3.8, the hard part of the old slide_problems (a dead end with no gates is a guide and stays in the fixture).
static func _old_slides(level: LevelData, out: Dictionary) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.SLIDE)
	for run: Array in _groups(tiles):
		var first: Vector2i = run[0]
		var way: Vector2i = level.slide_dir(first)
		if run.size() < 2:
			out[_key("slides", "run", run)] = true
		for cell: Vector2i in run:
			if level.slide_dir(cell) != way:
				out[_key("slides", "run", run)] = true
			var along: Vector2i = cell - first
			if along.x * way.y - along.y * way.x != 0:
				out[_key("slides", "run", run)] = true
	for cell: Vector2i in tiles:
		if not level.is_road(cell + level.slide_dir(cell)):
			out[_key("slides", "target", [cell])] = true


static func _old_keys(level: LevelData) -> PackedStringArray:
	var found: Dictionary = {}
	_old_tunnels(level, found)
	_old_bridges(level, found)
	_old_slides(level, found)
	var out: PackedStringArray = PackedStringArray(found.keys())
	out.sort()
	return out


static func _shape_keys(level: LevelData, skip: Array[StringName] = []) -> PackedStringArray:
	var found: Dictionary = {}
	for entry: Dictionary in MapShape.problems(level):
		if skip.has(StringName(entry["code"])):
			continue
		found[_key(String(entry["code"]), String(entry["case"]), entry["cells"])] = true
	var out: PackedStringArray = PackedStringArray(found.keys())
	out.sort()
	return out


# Maps

func _run_maps() -> Dictionary:
	var out: Dictionary = {}
	var game: GameData = GameData.load_from("res://data")
	if game == null or game.run == null:
		fail("the run files load")
		return out
	var data: RunData = game.run
	var packs: Array[StringName] = []
	for band: int in range(1, RunData.BANDS + 1):
		packs.append(data.packs_of(band)[0]["id"])
	var top_tier: int = data.tiers.size()
	for top: Dictionary in data.segments_of(&"top", top_tier):
		for middle: Dictionary in data.segments_under(top["id"], top_tier):
			for bottom: Dictionary in data.segments_under(middle["id"], top_tier):
				var label: String = "%s / %s / %s" % [top["id"], middle["id"], bottom["id"]]
				out[label] = MapAssembler.build(data, game.catalog, top["id"], middle["id"], bottom["id"], packs)
	return out


static func _with(grid: PackedStringArray, cells: Array[Vector2i], chars: String) -> PackedStringArray:
	var out: PackedStringArray = grid.duplicate()
	for i: int in cells.size():
		var cell: Vector2i = cells[i]
		var line: String = out[cell.y]
		out[cell.y] = line.substr(0, cell.x) + chars[i] + line.substr(cell.x + 1)
	return out


static func _plain(grid: PackedStringArray, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < Sim.MAP_COLUMNS and cell.y >= 0 and cell.y < grid.size() and grid[cell.y][cell.x] == "#"


static func _arrow(way: Vector2i) -> String:
	if way == Vector2i.UP:
		return "^"
	if way == Vector2i.DOWN:
		return "v"
	if way == Vector2i.LEFT:
		return "<"
	return ">"


## Broken copies of one grid, starting at every STRIDE-th plain road tile from `offset`, so the campaign
## between its maps starts at every kind of tile: each such tile as each of SINGLE_CHARS; each straight run of 2 to
## LONGEST_RUN plain road tiles, east or south, as tunnels, as bridges and as slides along the run; and each
## run of 2 as slides across it and as two arrows pointing apart.
static func _broken(grid: PackedStringArray, offset: int) -> Array[PackedStringArray]:
	var out: Array[PackedStringArray] = []
	var plain: int = 0
	for r: int in grid.size():
		for c: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(c, r)
			if not _plain(grid, cell):
				continue
			plain += 1
			if (plain + offset) % STRIDE != 0:
				continue
			for i: int in SINGLE_CHARS.length():
				out.append(_with(grid, [cell] as Array[Vector2i], SINGLE_CHARS[i]))
			for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var cells: Array[Vector2i] = [cell]
				while cells.size() < LONGEST_RUN and _plain(grid, cells[-1] + way):
					cells.append(cells[-1] + way)
					var across: Vector2i = Vector2i(way.y, way.x)
					var n: int = cells.size()
					out.append(_with(grid, cells, "T".repeat(n)))
					out.append(_with(grid, cells, "X".repeat(n)))
					out.append(_with(grid, cells, _arrow(way).repeat(n)))
					if n == 2:
						out.append(_with(grid, cells, _arrow(across).repeat(n)))
						out.append(_with(grid, cells, _arrow(way) + _arrow(-way)))
	return out


# Tests

func test_the_fixture_and_map_shape_agree_on_every_campaign_level() -> void:
	var order: PackedStringArray = Files.campaign_order()
	assert_true(order.size() >= 48, "the campaign loads")
	for id: String in order:
		var level: LevelData = Files.level(id, catalog)
		if level == null:
			fail("%s does not load" % id)
			continue
		assert_eq(_shape_keys(level), _old_keys(level), id)
		assert_eq(_shape_keys(level), PackedStringArray(), "%s keeps every hard rule" % id)
		for code: StringName in MapShape.CODES:
			var lines: PackedStringArray = Rules.shape_lines(level, code)
			assert_eq(lines, PackedStringArray(), "%s: %s" % [id, "; ".join(lines)])


func test_the_fixture_and_map_shape_agree_on_every_run_stack() -> void:
	var maps: Dictionary = _run_maps()
	assert_true(maps.size() >= 10, "the run stacks build")
	for label: String in maps:
		var level: LevelData = maps[label]
		if level == null:
			fail("%s does not build" % label)
			continue
		assert_eq(_shape_keys(level), _old_keys(level), label)
		assert_eq(_shape_keys(level), PackedStringArray(), "%s keeps every hard rule" % label)


## The real maps break nothing, so they alone cannot show a rule was lost. Broken copies of every campaign map
## must give the same breaks at the same cells from both, and between them they break every case MapShape has.
func test_the_fixture_and_map_shape_agree_on_broken_campaign_maps() -> void:
	var seen: Dictionary = {}
	var compared: int = 0
	var differ: int = 0
	var order: PackedStringArray = Files.campaign_order()
	for n: int in order.size():
		var id: String = order[n]
		var real: LevelData = Files.level(id, catalog)
		if real == null:
			fail("%s does not load" % id)
			continue
		for grid: PackedStringArray in _broken(real.grid, n):
			var level: LevelData = LevelData.of_grid(grid)
			if level == null:
				fail("%s: a broken copy makes no level" % id)
				continue
			# The reference before L9 has no stone rules, so a feature laid beside a real map's stones is left to MapShape.
			var shape: PackedStringArray = _shape_keys(level, STONE_CODES)
			var old: PackedStringArray = _old_keys(level)
			compared += 1
			if shape != old:
				differ += 1
				if differ <= 5:
					fail("%s broken as %s: MapShape %s, before L9 %s" % [id, grid, shape, old])
			for entry: Dictionary in MapShape.problems(level):
				seen["%s/%s" % [entry["code"], entry["case"]]] = true
	assert_eq(differ, 0, "broken copies where the two differ, of %d" % compared)
	assert_true(compared >= 3000, "%d broken copies compared" % compared)
	for code: StringName in MapShape.CODES:
		if code == MapShape.HILLTOPS or code == MapShape.STONES:
			continue # No broken copy adds a hilltop or stones. tests/sim/test_region10.gd and test_region13.gd cover their cases.
		for case: StringName in MapShape.CASES[code]:
			assert_true(seen.has("%s/%s" % [code, case]), "some broken copy breaks %s %s" % [code, case])
