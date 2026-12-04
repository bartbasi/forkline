# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## The map feature rules of RULES 3.5 to 3.9 and 14.2 on campaign levels and on assembled run maps, so a run
## map is checked across the seams between its segments (docs/ARCHITECTURE.md 14.2, 14.13). From L9 the hard
## rules of tunnels, bridges and slides come from MapShape, so each is written once (15.9); this fixture keeps
## the level design guides, which route, and the stump rules.

## RULES 3.6 level guide: tunnels hold at most a quarter of the steps of any entrance's shortest route with no gates.
const TUNNEL_SHARE_DIVISOR: int = 4
## RULES 3.5: the feature each grid character belongs to.
const FEATURE_KINDS: Dictionary = {"T": "tunnel", "X": "bridge", "^": "slide", "v": "slide", "<": "slide", ">": "slide", "P": "stump", "Q": "stump", "S": "stones"}
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## MapShape's entries for one code, one line each, as "<code> <case> at <cells>". Empty when the map keeps
## every hard rule of that code.
static func shape_lines(level: LevelData, code: StringName) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for entry: Dictionary in MapShape.problems(level):
		if entry["code"] == code:
			out.append("%s %s at %s" % [entry["code"], entry["case"], entry["cells"]])
	return out


static func tunnel_tiles(level: LevelData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(c, r)
			if level.feature_at(cell) == LevelData.Feature.TUNNEL:
				out.append(cell)
	return out


## Every way the tunnels of `level` break RULES 3.6, one line each: MapShape's hard rules (a straight run of 1 to 4
## tiles with no fork or bend, never next to a socket, at most 6 tiles a map), then the level guide that tunnels
## hold at most a quarter of any entrance's shortest route with no gates. Empty when they keep every rule.
static func tunnel_problems(level: LevelData) -> PackedStringArray:
	var out: PackedStringArray = shape_lines(level, MapShape.TUNNELS)
	var tiles: Array[Vector2i] = tunnel_tiles(level)
	if not tiles.is_empty():
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var dist: PackedInt32Array = map.distances(none)
		for i: int in level.entrances.size():
			var route: Array[Vector2i] = map.route(level.entrances[i], dist)
			var steps: int = route.size() - 1
			var under: int = 0
			for cell: Vector2i in route:
				if tiles.has(cell):
					under += 1
			if under * TUNNEL_SHARE_DIVISOR > steps:
				out.append("entrance %d: %d of %d steps in tunnels, at most a quarter" % [i + 1, under, steps])
	return out


static func bridge_tiles(level: LevelData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(c, r)
			if level.feature_at(cell) == LevelData.Feature.BRIDGE:
				out.append(cell)
	return out


## Every way the bridges of `level` break RULES 3.7, one line each, from MapShape: each bridge has four road
## neighbors, so it is never on the map edge; a map has at most 3; and no two bridges are neighbors, so a plain
## road tile lies between two. Empty when they keep every rule.
static func bridge_problems(level: LevelData) -> PackedStringArray:
	return shape_lines(level, MapShape.BRIDGES)


## RULES 3.7 level guide: the bridges that lie on no entrance's shortest route for any placement of up to
## `gates` gates that seals nothing. Empty when every bridge always matters.
static func bridges_off_every_route(level: LevelData, gates: int) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = bridge_tiles(level)
	if tiles.is_empty():
		return tiles
	var map: RoadMap = RoadMap.new(level)
	var sets: Array[Array] = []
	gate_sets(level.sockets, gates, 0, [], sets)
	var crossed: Dictionary = {}
	for placed: Array in sets:
		var closed: Array[Vector2i] = []
		closed.assign(placed)
		if map.seals(closed):
			continue
		var dist: PackedInt32Array = map.distances(closed)
		for entrance: Vector2i in level.entrances:
			for cell: Vector2i in map.route(entrance, dist):
				if tiles.has(cell):
					crossed[cell] = true
	var out: Array[Vector2i] = []
	for cell: Vector2i in tiles:
		if not crossed.has(cell):
			out.append(cell)
	return out


## How a route crosses each bridge, in order: "over" for the east-west road on the deck, "under" for the
## north-south road. A route lists a bridge cell once for each crossing (docs/ARCHITECTURE.md 14.3).
static func crossings(level: LevelData, route: Array[Vector2i]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for i: int in range(1, route.size() - 1):
		if level.feature_at(route[i]) != LevelData.Feature.BRIDGE:
			continue
		out.append("over" if route[i - 1].y == route[i].y else "under")
	return out


static func slide_tiles(level: LevelData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(c, r)
			if level.feature_at(cell) == LevelData.Feature.SLIDE:
				out.append(cell)
	return out


## The slide runs of a map: each one the list of its tiles, joined north, south, east or west.
static func slide_runs(level: LevelData) -> Array[Array]:
	var tiles: Array[Vector2i] = slide_tiles(level)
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
		run.sort()
		out.append(run)
	return out


## Every way the slides of `level` break RULES 3.8, one line each: MapShape's hard rules (each run of slide tiles
## is straight, 2 or more tiles long, with every arrow the same and pointing along the run, and the tile each arrow
## points to is road), then the level guide that with no gates every slide tile still reaches the base, so no
## slide is a dead end. Empty when they keep every rule.
static func slide_problems(level: LevelData) -> PackedStringArray:
	var out: PackedStringArray = shape_lines(level, MapShape.SLIDES)
	var tiles: Array[Vector2i] = slide_tiles(level)
	if tiles.is_empty():
		return out
	var map: RoadMap = RoadMap.new(level)
	var none: Array[Vector2i] = []
	var dist: PackedInt32Array = map.distances(none)
	for cell: Vector2i in tiles:
		if dist[map.node_of(cell)] < 0:
			out.append("slide %s is a dead end with no gates" % cell)
	return out


## RULES 3.8 and the bridge rule of 3.7 for slides: the slide tiles that lie on no entrance's shortest route for
## any placement of up to `gates` gates that seals nothing. Empty when every slide is walked by some placement.
static func slides_off_every_route(level: LevelData, gates: int) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = slide_tiles(level)
	if tiles.is_empty():
		return tiles
	var map: RoadMap = RoadMap.new(level)
	var sets: Array[Array] = []
	gate_sets(level.sockets, gates, 0, [], sets)
	var walked: Dictionary = {}
	for placed: Array in sets:
		var closed: Array[Vector2i] = []
		closed.assign(placed)
		if map.seals(closed):
			continue
		var dist: PackedInt32Array = map.distances(closed)
		for entrance: Vector2i in level.entrances:
			for cell: Vector2i in map.route(entrance, dist):
				if tiles.has(cell):
					walked[cell] = true
	var out: Array[Vector2i] = []
	for cell: Vector2i in tiles:
		if not walked.has(cell):
			out.append(cell)
	return out


## The slide tiles a route walks.
static func slides_walked(level: LevelData, route: Array[Vector2i]) -> int:
	var count: int = 0
	for cell: Vector2i in route:
		if level.feature_at(cell) == LevelData.Feature.SLIDE:
			count += 1
	return count


## RULES 3.9: a map has at most 2 pairs of hollow stumps.
const MAX_STUMP_PAIRS: int = 2
const STUMP_CHARS: String = "PQ"


static func stump_tiles(level: LevelData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(c, r)
			if level.feature_at(cell) == LevelData.Feature.STUMP:
				out.append(cell)
	return out


## The stump pairs of a map, each [stump, twin] in cell order, one per letter.
static func stump_pairs(level: LevelData) -> Array[Array]:
	var by_letter: Dictionary = {}
	for cell: Vector2i in stump_tiles(level):
		var ch: String = level.grid[cell.y][cell.x]
		if not by_letter.has(ch):
			by_letter[ch] = []
		(by_letter[ch] as Array).append(cell)
	var out: Array[Array] = []
	for i: int in STUMP_CHARS.length():
		if by_letter.has(STUMP_CHARS[i]):
			out.append(by_letter[STUMP_CHARS[i]])
	return out


## Every way the stumps of `level` break RULES 3.9, one line each. Empty when they keep every rule: each letter
## twice or not at all, at most 2 pairs, twins never next to each other, and each stump's twin is the other stump
## of its letter.
static func stump_problems(level: LevelData) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var pairs: Array[Array] = stump_pairs(level)
	if pairs.size() > MAX_STUMP_PAIRS:
		out.append("%d pairs of stumps, at most %d" % [pairs.size(), MAX_STUMP_PAIRS])
	var map: RoadMap = RoadMap.new(level)
	for pair: Array in pairs:
		if pair.size() != 2:
			out.append("the stumps at %s are not one pair" % [pair])
			continue
		var a: Vector2i = pair[0]
		var b: Vector2i = pair[1]
		if absi(a.x - b.x) + absi(a.y - b.y) == 1:
			out.append("the twins %s and %s are next to each other" % [a, b])
		if map.twin_of(a) != b or map.twin_of(b) != a:
			out.append("the stumps %s and %s are not twins" % [a, b])
	return out


## The twin steps a route takes: each pair of cells in a row that are not neighbors (docs/ARCHITECTURE.md 14.3).
static func twin_steps(route: Array[Vector2i]) -> int:
	var count: int = 0
	for i: int in range(1, route.size()):
		if absi(route[i].x - route[i - 1].x) + absi(route[i].y - route[i - 1].y) > 1:
			count += 1
	return count


## RULES 3.9 level guide: the stump pairs whose twin step no entrance's shortest route takes, for any placement of up
## to `gates` gates that seals nothing. Each pair is given by its first stump. Empty when every pair matters.
static func stump_pairs_off_every_route(level: LevelData, gates: int) -> Array[Vector2i]:
	var pairs: Array[Array] = stump_pairs(level)
	var out: Array[Vector2i] = []
	if pairs.is_empty():
		return out
	var map: RoadMap = RoadMap.new(level)
	var sets: Array[Array] = []
	gate_sets(level.sockets, gates, 0, [], sets)
	var stepped: Dictionary = {}
	for placed: Array in sets:
		var closed: Array[Vector2i] = []
		closed.assign(placed)
		if map.seals(closed):
			continue
		var dist: PackedInt32Array = map.distances(closed)
		for entrance: Vector2i in level.entrances:
			var route: Array[Vector2i] = map.route(entrance, dist)
			for i: int in range(1, route.size()):
				if absi(route[i].x - route[i - 1].x) + absi(route[i].y - route[i - 1].y) > 1:
					stepped[mini(route[i].y * Sim.MAP_COLUMNS + route[i].x, route[i - 1].y * Sim.MAP_COLUMNS + route[i - 1].x)] = true
	for pair: Array in pairs:
		var a: Vector2i = pair[0]
		if not stepped.has(a.y * Sim.MAP_COLUMNS + a.x):
			out.append(a)
	return out


## The kinds of feature a map holds ("tunnel", "bridge", "slide", "stump", "stones"), each once, in reading order.
static func feature_kinds(grid: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var chars: String = feature_chars(grid)
	for i: int in chars.length():
		var kind: String = FEATURE_KINDS[chars[i]]
		if not out.has(kind):
			out.append(kind)
	return out


## The feature grid characters a map holds, each once, in reading order.
static func feature_chars(grid: PackedStringArray) -> String:
	var out: String = ""
	for line: String in grid:
		for i: int in line.length():
			var ch: String = line[i]
			if "TX^v<>PQS".contains(ch) and not out.contains(ch):
				out += ch
	return out


## Every placement of up to `left` gates on `sockets`, the empty one included.
static func gate_sets(sockets: Array[Vector2i], left: int, start: int, current: Array, out: Array[Array]) -> void:
	out.append(current.duplicate())
	if left == 0:
		return
	for i: int in range(start, sockets.size()):
		var next: Array = current.duplicate()
		next.append(sockets[i])
		gate_sets(sockets, left - 1, i + 1, next, out)


## EXPANSION2 4.4 level guide: a hilltop watches a fork, a join or a bend. A road cell with three or four road neighbors,
## or with two that are not across from each other, lies within `reach` hundredths of a tile of it. The hilltops that
## watch none, in cell order. Empty when every hilltop watches one.
static func hilltops_watching_nothing(level: LevelData, reach: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var tiles: int = reach / 100
	for hill: Vector2i in level.hilltops:
		var watches: bool = false
		for r: int in range(hill.y - tiles, hill.y + tiles + 1):
			for c: int in range(hill.x - tiles, hill.x + tiles + 1):
				var cell: Vector2i = Vector2i(c, r)
				var dx: int = (c - hill.x) * 100
				var dy: int = (r - hill.y) * 100
				if dx * dx + dy * dy <= reach * reach and level.is_road(cell) and is_turn(level, cell):
					watches = true
		if not watches:
			out.append(hill)
	return out


## A road cell with three or four road neighbors, or two that are not across from each other.
static func is_turn(level: LevelData, cell: Vector2i) -> bool:
	var near: Array[Vector2i] = []
	for side: Vector2i in SIDES:
		if level.is_road(cell + side):
			near.append(side)
	return near.size() >= 3 or (near.size() == 2 and near[0] + near[1] != Vector2i.ZERO)


## EXPANSION2 4.5: the stepping stone tiles, in cell order.
static func stone_tiles(level: LevelData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			if level.feature_at(Vector2i(c, r)) == LevelData.Feature.STONES:
				out.append(Vector2i(c, r))
	return out


## The runs of stepping stones: tiles joined north, south, east or west, each run in cell order, runs by their first tile.
static func stone_runs(level: LevelData) -> Array[Array]:
	var tiles: Array[Vector2i] = stone_tiles(level)
	var out: Array[Array] = []
	var done: Dictionary = {}
	for tile: Vector2i in tiles:
		if done.has(tile):
			continue
		var run: Array[Vector2i] = [tile]
		done[tile] = true
		var i: int = 0
		while i < run.size():
			for side: Vector2i in SIDES:
				var next: Vector2i = run[i] + side
				if tiles.has(next) and not done.has(next):
					done[next] = true
					run.append(next)
			i += 1
		run.sort()
		out.append(run)
	return out


## The stones on the shortest route of some entrance, for the placement `closed`.
static func stones_walked(level: LevelData, map: RoadMap, closed: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var dist: PackedInt32Array = map.distances(closed)
	for entrance: Vector2i in level.entrances:
		for cell: Vector2i in map.route(entrance, dist):
			if level.feature_at(cell) == LevelData.Feature.STONES and not out.has(cell):
				out.append(cell)
	return out


## EXPANSION2 4.5 level guide: the stone runs that no entrance's shortest route crosses, for any placement of up to `gates`
## gates that seals nothing. Each run is given by its first tile. Empty when every run lies on some route.
static func stone_runs_off_every_route(level: LevelData, gates: int) -> Array[Vector2i]:
	var runs: Array[Array] = stone_runs(level)
	var out: Array[Vector2i] = []
	if runs.is_empty():
		return out
	var map: RoadMap = RoadMap.new(level)
	var sets: Array[Array] = []
	gate_sets(level.sockets, gates, 0, [], sets)
	var walked: Dictionary = {}
	for placed: Array in sets:
		var closed: Array[Vector2i] = []
		closed.assign(placed)
		if map.seals(closed):
			continue
		for cell: Vector2i in stones_walked(level, map, closed):
			walked[cell] = true
	for run: Array in runs:
		var on: bool = false
		for cell: Vector2i in run:
			if walked.has(cell):
				on = true
		if not on:
			out.append(run[0])
	return out
