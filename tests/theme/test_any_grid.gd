# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The map draws any grid of 8 to 20 rows without an error, valid map or not,
## because the map maker draws maps in progress (contract 15.12). A script
## error in any draw fails the test. Recorded with InkPen and no canvas.

const CELL: float = 100.0
const COLS: int = 7
## The grid characters of LevelData.GRID_CHARS, with the hilltop `H` and the
## stepping stones `S` of contract 15.20 (steps E10.0 and E13.0) ahead of the
## sim's list.
const CHARS: String = ".#Go1234BTX^v<>PQHS"


func test_a_20_row_map_draws_every_row_on_every_ground() -> void:
	var grid: PackedStringArray = PackedStringArray()
	for r: int in 20:
		grid.append(["...1...", ".o.#.o.", ".##G##.", ".#.T.#.", ".#.T.#.", "oX###Xo", ".#.v.#.", ".#.v.#.", ".P.#.Q.", ".#####."][r % 10])
	grid[19] = "...B..."
	for g: StringName in MapArt.GROUNDS:
		var pen: InkPen = InkPen.new(null)
		MapArt.ground_into(pen, grid, CELL, g)
		assert_eq(pen.shapes[0].color, Palette.ground_color(g, "GROUND"), "%s fills its ground first" % g)
		var fill: Rect2 = _box(pen.shapes[0])
		assert_eq(fill, Rect2(0.0, 0.0, COLS * CELL, 20.0 * CELL), "%s covers all 20 rows" % g)
		_assert_inside(pen, grid, "%s ground" % g)
	var layer: InkPen = InkPen.new(null)
	MapArt.features_into(layer, grid, CELL)
	assert_true(layer.shapes.size() > 0, "the feature layer draws")
	_assert_inside(layer, grid, "features")


## Random grids of any height from 8 to 20, built from every grid character,
## including rows of the wrong length. Every public map draw survives them.
func test_random_grids_never_break_a_draw() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1515
	for n: int in 60:
		var rows: int = rng.randi_range(8, 20)
		var grid: PackedStringArray = PackedStringArray()
		for r: int in rows:
			var width: int = COLS if rng.randf() < 0.85 else rng.randi_range(0, 9)
			var line: String = ""
			for c: int in width:
				line += CHARS[rng.randi_range(0, CHARS.length() - 1)]
			grid.append(line)
		_draw_everything(grid, MapArt.GROUNDS[n % MapArt.GROUNDS.size()])


## Hand-made broken grids: empty, all one character, entrances and bases in
## the middle, slides pointing off the map and into each other, lone bridges,
## tunnels that turn, unknown characters and ragged rows.
func test_broken_grids_never_break_a_draw() -> void:
	var grids: Array[PackedStringArray] = [
		PackedStringArray(),
		PackedStringArray(["", "", "", "", "", "", "", ""]),
		_fill("#", 8), _fill("G", 13), _fill("1", 20), _fill("B", 8), _fill("T", 20), _fill("X", 9),
		_fill("^", 10), _fill("<", 8), _fill("P", 8), _fill("Q", 20), _fill("o", 8), _fill("?", 8), _fill("S", 13), _fill("H", 8),
		PackedStringArray(["S.S.S.S", ".S.S.S.", "SSS#SSS", "S#S#S#S", "1S..S.S", "S..SB.S", "#S#S#S#", "SS.SS.S"]),
		PackedStringArray(["^v<>^v<", ">v<^>v<", "TXTXTXT", "XTXTXTX", "1234B12", "PQPQPQP", "G#G#G#G", "QPGTX1B"]),
		PackedStringArray(["...1...", "...#...", "..#4#..", "...B...", "..TTT..", ".T.T.T.", "..TTT..", "...<..."]),
		PackedStringArray(["1", "##", "###", "####", "#####", "######", "#######", "########B"]),
		PackedStringArray(["...1...", "...#...", "...#", "", "...#...", "...#.......", "...#...", "...B..."]),
		PackedStringArray(["ééééééé", "...1...", "...#...", "...#...", "...#...", "...#...", "...#...", "...B..."]),
	]
	for i: int in grids.size():
		_draw_everything(grids[i], MapArt.GROUNDS[i % MapArt.GROUNDS.size()])


func test_ground_of_takes_any_grid() -> void:
	assert_eq(MapArt.ground_of(&"", PackedStringArray()), &"lantern_hill")
	assert_eq(MapArt.ground_of(&"", _fill("?", 20)), &"lantern_hill")
	assert_eq(MapArt.ground_of(&"tenfords", _fill("T", 20)), &"tenfords", "a region wins")


# Helpers.

func _draw_everything(grid: PackedStringArray, ground: StringName) -> void:
	MapArt.draw_ground(null, grid, CELL, null, ground)
	MapArt.draw_features(null, grid, CELL)
	MapArt.ground_of(&"", grid)
	var rows: int = grid.size()
	for r: int in rows:
		for c: int in COLS:
			var at: Vector2i = Vector2i(c, r)
			MapArt.road_runs_vertically(grid, at)
			if r < grid.size() and c < grid[r].length() and grid[r][c] == "G":
				for look: int in MapArt.Gate.size():
					MapArt.draw_gate(null, grid, at, CELL, look as MapArt.Gate)
				MapArt.draw_sturdy(null, Vector2(at) * CELL, CELL, MapArt.road_runs_vertically(grid, at))
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i.ZERO]:
					MapArt.draw_climb(null, Vector2(at) * CELL, CELL, d)
	var cells: Array[Vector2i] = []
	for r: int in mini(rows, 20):
		cells.append(Vector2i(3, r))
	assert_true(MapArt.route_points(cells, CELL).size() >= 2 or rows < 2, "a straight route has its points")
	var pen: InkPen = InkPen.new(null)
	MapArt.ground_into(pen, grid, CELL, ground)
	_assert_inside(pen, grid, "%s on a %d row grid" % [ground, rows])


## Nothing of the ground layer reaches more than a cell outside the map. The
## map is as wide as its first row, as MapArt reads it.
func _assert_inside(pen: InkPen, grid: PackedStringArray, label: String) -> void:
	var cols: int = grid[0].length() if grid.size() > 0 else 0
	var limit: Rect2 = Rect2(0.0, 0.0, cols * CELL, float(grid.size()) * CELL).grow(CELL)
	for s: InkPen.Shape in pen.shapes:
		for p: Vector2 in s.points:
			if not limit.has_point(p):
				fail("%s: a shape reaches %s, outside %s" % [label, p, limit])
				return


func _fill(ch: String, rows: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for r: int in rows:
		out.append(ch.repeat(COLS))
	return out


func _box(s: InkPen.Shape) -> Rect2:
	var box: Rect2 = Rect2(s.points[0], Vector2.ZERO)
	for p: Vector2 in s.points:
		box = box.expand(p)
	return box
