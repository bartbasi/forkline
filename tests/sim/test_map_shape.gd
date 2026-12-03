# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## MapShape, the hard map rules of tunnels, bridges and slides (RULES 3.6 to 3.8), and
## LevelData.of_grid (docs/ARCHITECTURE.md 15.9, 15.17).

static var _game: GameData = null


static func _real() -> GameData:
	if _game == null:
		_game = GameData.load_from("res://data")
	return _game


static func _level(lines: Array) -> LevelData:
	return LevelData.of_grid(PackedStringArray(lines))


static func _cases(lines: Array) -> Array:
	var out: Array = []
	for entry: Dictionary in MapShape.problems(_level(lines)):
		out.append([String(entry["code"]), String(entry["case"]), entry["cells"]])
	return out


## A straight road down column 3, with row 3 to 5 swapped for the test's tiles.
static func _column(middle: Array) -> Array:
	var lines: Array = ["...1...", "...#...", "...#..."]
	lines.append_array(middle)
	while lines.size() < 7:
		lines.append("...#...")
	lines.append("...B...")
	return lines


# Tunnels (RULES 3.6)

func test_straight_tunnels_of_1_and_4_tiles_keep_the_rules() -> void:
	assert_eq(_cases(_column(["...T..."])), [])
	assert_eq(_cases(["...1...", "...#...", "...T...", "...T...", "...T...", "...T...", "...#...", "...B..."]), [])
	assert_eq(_cases(["1#T#T#.", "......#", "......#", "......#", "......#", "......#", "......#", "......B"]), [], "two tunnels in one row")
	var row: Array = ["1##TTTT", "......#", "......#", "......#", "......#", "......#", "......#", "......B"]
	assert_eq(_cases(row), [["tunnels", "shape", [Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0)]]],
			"4 tiles in a row, the last a bend")


func test_a_tunnel_of_5_tiles_breaks_its_shape() -> void:
	var lines: Array = ["...1...", "...T...", "...T...", "...T...", "...T...", "...T...", "...#...", "...B..."]
	var cells: Array[Vector2i] = [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 4), Vector2i(3, 5)]
	assert_eq(_cases(lines), [["tunnels", "shape", cells]])


func test_a_bend_a_fork_and_a_dead_end_break_the_shape() -> void:
	var bend: Array = ["...1...", "...#...", "...TT..", "....#..", "....#..", "....#..", "....#..", "....B.."]
	assert_eq(_cases(bend), [["tunnels", "shape", [Vector2i(3, 2), Vector2i(4, 2)]]], "a tunnel that bends")
	var turn: Array = ["...1...", "...#...", "...T#..", "....#..", "....#..", "....#..", "....#..", "....B.."]
	assert_eq(_cases(turn), [["tunnels", "shape", [Vector2i(3, 2)]]], "a 1 tile tunnel on a bend")
	var fork: Array = ["...1...", "...#...", "..#T#..", "..#.#..", "..###..", "...#...", "...#...", "...B..."]
	assert_eq(_cases(fork), [["tunnels", "shape", [Vector2i(3, 2)]]], "a fork")
	var dead: Array = ["...1...", "...#...", "...T...", ".......", "...#...", "...#...", "...#...", "...B..."]
	assert_eq(_cases(dead), [["tunnels", "shape", [Vector2i(3, 2)]]], "a dead end")
	var across: Array = ["...1...", "...#...", "..#TT#.", "...##..", "...#...", "...#...", "...#...", "...B..."]
	assert_eq(_cases(across)[0][0], "tunnels")
	assert_eq(_cases(across)[0][1], "shape", "a run whose tiles leave across its line")


func test_a_socket_beside_a_tunnel_tile() -> void:
	var lines: Array = _column(["...T...", "...G..."])
	assert_eq(_cases(lines), [["tunnels", "socket", [Vector2i(3, 3), Vector2i(3, 4)]]])
	var two: Array = _column(["...G...", "...T...", "...G..."])
	assert_eq(_cases(two), [
		["tunnels", "socket", [Vector2i(3, 4), Vector2i(3, 3)]],
		["tunnels", "socket", [Vector2i(3, 4), Vector2i(3, 5)]],
	], "one entry for each socket, the tunnel tile first")
	var corner: Array = _column(["..GT..."])
	assert_eq(_cases(corner)[0][1], "shape", "a socket beside is road, so the tile is a fork")
	assert_eq(_cases(corner)[1], ["tunnels", "socket", [Vector2i(3, 3), Vector2i(2, 3)]])


func test_6_tunnel_tiles_pass_and_7_are_too_many() -> void:
	var six: Array = [".1.2.3.", ".#.#.#.", ".T.T.#.", ".T.T.#.", ".T.T.#.", ".#.#.#.", ".#.#.#.", ".#####B"]
	assert_eq(_cases(six), [])
	var seven: Array = [".1.2.3.", ".#.#.#.", ".T.T.T.", ".T.T.#.", ".T.T.#.", ".#.#.#.", ".#.#.#.", ".#####B"]
	assert_eq(_cases(seven), [["tunnels", "many", []]])
	assert_eq(MapShape.MAX_TUNNEL_TILES, 6)
	assert_eq(MapShape.MAX_TUNNEL_RUN, 4)


# Bridges (RULES 3.7)

const FOUR_BRIDGES: Array = [".#...#.", ".#...#.", "#X###X#", ".#...#.", ".#...#.", "#X###X#", ".#...#.", ".#...#."]


func test_a_bridge_with_road_on_four_sides_keeps_the_rules() -> void:
	assert_eq(_cases(_column([".##X##."])), [])


func test_a_bridge_on_the_edge_or_one_short_of_road() -> void:
	assert_eq(_cases(_column(["X######"])), [["bridges", "sides", [Vector2i(0, 3)]]], "on the edge")
	assert_eq(_cases(_column(["...X##."])), [["bridges", "sides", [Vector2i(3, 3)]]], "one side short")
	var top: Array = ["#X#1...", ".#.#...", ".#.#...", ".###...", ".......", ".......", ".......", "...B..."]
	assert_eq(_cases(top), [["bridges", "sides", [Vector2i(1, 0)]]], "on the top edge")


func test_two_bridges_side_by_side() -> void:
	var lines: Array = ["...1#..", "...##..", "...##..", ".##XX#.", "...#...", "...#...", "...#...", "...B..."]
	var cases: Array = _cases(lines)
	assert_eq(cases.back(), ["bridges", "touch", [Vector2i(3, 3), Vector2i(4, 3)]])
	var column: Array = ["...1...", "...#...", "..#X#..", "..#X#..", "...#...", "...#...", "...#...", "...B..."]
	assert_eq(_cases(column), [["bridges", "touch", [Vector2i(3, 2), Vector2i(3, 3)]]], "one entry for the pair")


func test_3_bridges_pass_and_4_are_too_many() -> void:
	assert_eq(_cases(FOUR_BRIDGES), [["bridges", "many", []]])
	var three: Array = FOUR_BRIDGES.duplicate()
	three[5] = "#####X#"
	assert_eq(_cases(three), [])
	assert_eq(MapShape.MAX_BRIDGES, 3)


# Slides (RULES 3.8)

func test_a_run_of_2_slides_keeps_the_rules() -> void:
	assert_eq(_cases(_column(["...v...", "...v..."])), [])
	assert_eq(_cases(["1>>####", "......#", "......#", "......#", "......#", "......#", "......#", "......B"]), [])


func test_a_slide_pointing_off_the_map_or_at_scenery() -> void:
	var off: Array = ["...^...", "...^...", "...#...", "...#...", "...#...", "...#...", "...#...", "1##B..."]
	assert_eq(_cases(off), [["slides", "target", [Vector2i(3, 0)]]], "off the map")
	var scenery: Array = _column(["...#>>.", "......."])
	var cases: Array = _cases(scenery)
	assert_eq(cases[0], ["slides", "target", [Vector2i(5, 3)]], "at scenery")
	assert_eq(cases.size(), 1)


func test_runs_of_1_bends_and_mixed_arrows() -> void:
	assert_eq(_cases(_column(["...v..."])), [["slides", "run", [Vector2i(3, 3)]]], "a run of 1")
	var bend: Array = ["...1...", "...#...", "...v...", "...>v..", "....#..", "....#..", "....#..", "....B.."]
	assert_eq(_cases(bend), [["slides", "run", [Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3)]]], "a bend")
	var mixed: Array = _column(["...v...", "...^..."])
	assert_eq(_cases(mixed), [["slides", "run", [Vector2i(3, 3), Vector2i(3, 4)]]], "mixed arrows")
	var across: Array = _column(["..#vv#.", "...#..."])
	assert_eq(_cases(across).back(), ["slides", "run", [Vector2i(3, 3), Vector2i(4, 3)]], "arrows across the run")
	assert_eq(MapShape.MIN_SLIDE_RUN, 2)


# Order and real maps

func test_entries_come_by_code_then_case_then_reading_order() -> void:
	var lines: Array = [
		"..v1.X.",
		"...#...",
		"...T...",
		"...G...",
		"...T...",
		"T..#...",
		"...#...",
		"...B...",
	]
	var got: Array = _cases(lines)
	var codes: Array = []
	for item: Array in got:
		codes.append("%s %s %s" % [item[0], item[1], item[2][0] if not (item[2] as Array).is_empty() else ""])
	assert_eq(codes, [
		"tunnels shape (0, 5)", "tunnels socket (3, 2)", "tunnels socket (3, 4)",
		"bridges sides (5, 0)", "slides target (2, 0)", "slides run (2, 0)",
	])


func test_no_real_level_or_run_map_breaks_a_rule() -> void:
	var game: GameData = _real()
	assert_true(game.problems.is_empty(), str(game.problems))
	for id: StringName in game.levels:
		assert_eq(MapShape.problems(game.levels[id]), [] as Array[Dictionary], String(id))
	for tier: int in [0, game.run.tiers.size()]:
		for run_seed: int in 12:
			var level: LevelData = MapAssembler.assemble(run_seed * 7919 + 3, game.run, game.catalog, mini(tier, RunData.NORMAL_TIERS))
			assert_not_null(level)
			if level != null:
				assert_eq(MapShape.problems(level), [] as Array[Dictionary], "run map %d at tier %d" % [run_seed, tier])


func test_a_null_level_has_no_entries() -> void:
	assert_eq(MapShape.problems(null), [] as Array[Dictionary])


# LevelData.of_grid

func test_of_grid_gives_what_the_grid_holds() -> void:
	var level: LevelData = _level(["1.o.G.2", "#.o.#.#", "#######", "...#...", "...#...", "..oB...", "...#...", "B..#..1"])
	assert_not_null(level)
	assert_eq(level.rows, 8)
	assert_eq(level.base, Vector2i(3, 5), "with two homes, the first")
	assert_eq(level.entrances, [Vector2i(0, 0), Vector2i(6, 0)] as Array[Vector2i], "each number's first cell")
	assert_eq(level.sockets, [Vector2i(4, 0)] as Array[Vector2i])
	assert_eq(level.spots, [Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 5)] as Array[Vector2i])
	assert_eq(level.towers, [] as Array[StringName], "nothing else is set")
	var gap: LevelData = _level(["1.....3", "#######", "...#...", "...#...", "...#...", "...#...", "...#...", "...B..."])
	assert_eq(gap.entrances, [Vector2i(0, 0)] as Array[Vector2i], "up to the first number missing")
	var none: LevelData = _level([".......", ".......", ".......", ".......", ".......", ".......", ".......", "......."])
	assert_eq([none.base, none.entrances.size()], [Vector2i(-1, -1), 0])


func test_of_grid_refuses_bad_grids() -> void:
	var row: String = "...#..."
	var lines: Array = []
	for i: int in 7:
		lines.append(row)
	assert_null(_level(lines), "7 rows")
	lines.append(row)
	assert_not_null(_level(lines), "8 rows")
	while lines.size() < Sim.MAP_ROWS_MAX:
		lines.append(row)
	assert_not_null(_level(lines), "20 rows")
	lines.append(row)
	assert_null(_level(lines), "21 rows")
	for bad: String in ["...#..", "...#....", "...Z...", "...%s..." % char(233), "...#..%s" % char(10), ""]:
		var some: Array = [bad, row, row, row, row, row, row, row]
		assert_null(_level(some), bad.c_escape())
	assert_null(LevelData.of_grid(PackedStringArray()))


func test_of_grid_never_crashes_on_random_grids() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1515
	var chars: String = LevelData.GRID_CHARS
	for attempt: int in 300:
		var rows: int = rng.randi_range(Sim.MAP_ROWS_MIN, Sim.MAP_ROWS_MAX)
		var lines: PackedStringArray = PackedStringArray()
		for r: int in rows:
			var line: String = ""
			for c: int in Sim.MAP_COLUMNS:
				line += chars[rng.randi_range(0, chars.length() - 1)]
			lines.append(line)
		var level: LevelData = LevelData.of_grid(lines)
		assert_not_null(level)
		MapShape.problems(level)
		var road: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		road.distances(none)
		road.seals(none)
