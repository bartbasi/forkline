# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapPaint
extends RefCounted
## What each tool of the map editor does to a grid (docs/design/CUSTOM_MAPS.md 2.3 to 2.5). Pure: it
## reads and returns grids and never touches a node. A grid is a PackedStringArray of 7 character
## rows: `.` ground, `#` road, `o` build spot, `G` socket, `1` to `4` entrances, `B` the village,
## `T` tunnel, `X` bridge, `^ v < >` ice slide, `P Q` the two stump pairs.

enum Tool { ROAD, SPOT, SOCKET, ENTRANCE, VILLAGE, ERASE, TUNNEL, BRIDGE, SLIDE, STUMPS }

## The tools that are always there, then the tools of the map features, each offered once its
## feature is unlocked.
const ALWAYS: Array[Tool] = [Tool.ROAD, Tool.SPOT, Tool.SOCKET, Tool.ENTRANCE, Tool.VILLAGE, Tool.ERASE]
const FEATURE_TOOLS: Array[Tool] = [Tool.TUNNEL, Tool.BRIDGE, Tool.SLIDE, Tool.STUMPS]
## Tiles a plain tool may paint over.
const PLAIN_TILES: String = ".#o"
const SLIDES: String = "^v<>"
## A quarter turn clockwise: south, west, north, east.
const TURN: String = "v<^>"
const MAX_STUMPS: int = 4
const LETTERS: String = "ABCD"

const MSG_MARKED: String = "Erase this tile first."
const MSG_ENTRANCE_EDGE: String = "Entrances go on the edge of the map."
const MSG_ENTRANCES: String = "A map has at most 4 entrances."
const MSG_SOCKET_TUNNEL: String = "A socket can't go next to a tunnel."
const MSG_TUNNEL_SOCKET: String = "A tunnel can't go next to a socket."
const MSG_BRIDGE_EDGE: String = "A bridge can't go on the edge of the map."
const MSG_BRIDGE_TOUCH: String = "Two bridges need a road tile between them."
const MSG_STUMPS: String = "A map has at most 2 pairs of stumps."
const MSG_TWINS: String = "Twin stumps can't be next to each other."
const MSG_BOTTOM: String = "On a 13 row map the bottom row stays empty."


static func tool_name(tool: Tool) -> String:
	match tool:
		Tool.ROAD: return "Road"
		Tool.SPOT: return "Build spot"
		Tool.SOCKET: return "Socket"
		Tool.ENTRANCE: return "Entrance"
		Tool.VILLAGE: return "Village"
		Tool.ERASE: return "Erase"
		Tool.TUNNEL: return "Tunnel"
		Tool.BRIDGE: return "Bridge"
		Tool.SLIDE: return "Ice slide"
		_: return "Stumps"


## The line the status shows when a tool is picked.
static func hint(tool: Tool) -> String:
	match tool:
		Tool.ROAD: return "Tap or drag to lay road. Roads are one tile wide."
		Tool.SPOT: return "Tap or drag to add build spots for towers."
		Tool.SOCKET: return "Tap or drag to add gate sockets, where gates can go."
		Tool.ENTRANCE: return "Tap an edge tile to add an entrance. Creatures come in there."
		Tool.VILLAGE: return "Tap a tile to put the village there. Creatures head for it."
		Tool.ERASE: return "Tap or drag to clear tiles."
		Tool.TUNNEL: return "Tap or drag to lay a straight tunnel of 1 to 4 tiles."
		Tool.BRIDGE: return "Tap a tile with road on all four sides to cross two roads."
		Tool.SLIDE: return "Drag the way walkers should slide. Tap a slide to turn it."
		_: return "Tap two tiles, not side by side, for a pair of twin stumps."


## The grid character that tells whether a feature tool is unlocked (its group in
## CustomMap.FEATURES is unlocked whole). "" for a tool that is always there.
static func feature_char(tool: Tool) -> String:
	match tool:
		Tool.TUNNEL: return "T"
		Tool.BRIDGE: return "X"
		Tool.SLIDE: return "^"
		Tool.STUMPS: return "P"
		_: return ""


## The tools to offer, in the order of the toolbar, for the characters `chars` that are unlocked.
static func offered(chars: String) -> Array[Tool]:
	var out: Array[Tool] = ALWAYS.duplicate()
	for tool: Tool in FEATURE_TOOLS:
		if chars.contains(feature_char(tool)):
			out.append(tool)
	return out


## True when a drag lays the tool along the whole path. The others act once, where the finger lifts.
static func paints_path(tool: Tool) -> bool:
	return tool == Tool.ROAD or tool == Tool.SPOT or tool == Tool.SOCKET or tool == Tool.ERASE \
		or tool == Tool.TUNNEL or tool == Tool.SLIDE


## An empty grid of `rows` rows of ground.
static func blank(rows: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for r: int in rows:
		out.append(".".repeat(Sim.MAP_COLUMNS))
	return out


## The grid with `rows` rows: rows are added and taken away at the bottom.
static func with_rows(grid: PackedStringArray, rows: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for r: int in rows:
		out.append(grid[r] if r < grid.size() else ".".repeat(Sim.MAP_COLUMNS))
	return out


static func char_at(grid: PackedStringArray, cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= grid.size() or cell.x < 0 or cell.x >= grid[cell.y].length():
		return ""
	return grid[cell.y][cell.x]


static func set_char(grid: PackedStringArray, cell: Vector2i, ch: String) -> void:
	var row: String = grid[cell.y]
	grid[cell.y] = row.substr(0, cell.x) + ch + row.substr(cell.x + 1)


## How many tiles of the grid hold any of `chars`.
static func count_of(grid: PackedStringArray, chars: String) -> int:
	var total: int = 0
	for line: String in grid:
		for i: int in line.length():
			if chars.contains(line[i]):
				total += 1
	return total


static func in_grid(grid: PackedStringArray, cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < grid.size() and cell.x >= 0 and cell.x < Sim.MAP_COLUMNS


static func on_edge(grid: PackedStringArray, cell: Vector2i) -> bool:
	return cell.x == 0 or cell.x == Sim.MAP_COLUMNS - 1 or cell.y == 0 or cell.y == grid.size() - 1


## True when a tile next to `cell` (north, south, east or west) holds any of `chars`.
static func next_to(grid: PackedStringArray, cell: Vector2i, chars: String) -> bool:
	for step: Vector2i in MapShape.SIDES:
		var ch: String = char_at(grid, cell + step)
		if not ch.is_empty() and chars.contains(ch):
			return true
	return false


## The tiles from `from` (left out) to `to` (kept), four way joined: along the row first, then along
## the column. Both must be in the grid.
static func cells_between(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var at: Vector2i = from
	while at.x != to.x:
		at.x += 1 if to.x > at.x else -1
		out.append(at)
	while at.y != to.y:
		at.y += 1 if to.y > at.y else -1
		out.append(at)
	return out


## The arrow for a step: `^ v < >`.
static func arrow_of(step: Vector2i) -> String:
	if step.y < 0:
		return "^"
	if step.y > 0:
		return "v"
	if step.x < 0:
		return "<"
	return ">"


## Paints one tile. `grid` is changed in place. `arrow` is the slide's arrow for a drag, or "" for a
## tap. Returns {"changed": bool, "message": String, "silent": bool}: a refusal changes nothing and
## carries its message; `silent` marks the refusal that a drag skips without a word (a marked tile).
static func paint_tile(grid: PackedStringArray, tool: Tool, cell: Vector2i, arrow: String = "") -> Dictionary:
	if not in_grid(grid, cell):
		return _result(false)
	var here: String = char_at(grid, cell)
	if tool == Tool.ERASE:
		if here == ".":
			return _result(false)
		set_char(grid, cell, ".")
		return _result(true)
	var slide_tile: bool = tool == Tool.SLIDE and SLIDES.contains(here)
	if not PLAIN_TILES.contains(here) and not slide_tile:
		if tool == Tool.VILLAGE and here == "B":
			return _result(false)
		return _refused(MSG_MARKED, true)
	var ch: String = ""
	match tool:
		Tool.ROAD:
			if here == "#":
				return _result(false)
			ch = "#"
		Tool.SPOT:
			if here == "o":
				return _result(false)
			if count_of(grid, "o") >= LevelData.MAX_SPOTS:
				return _refused("A map has at most %d build spots." % LevelData.MAX_SPOTS)
			ch = "o"
		Tool.SOCKET:
			if count_of(grid, "G") >= LevelData.MAX_SOCKETS:
				return _refused("A map has at most %d sockets." % LevelData.MAX_SOCKETS)
			if next_to(grid, cell, "T"):
				return _refused(MSG_SOCKET_TUNNEL)
			ch = "G"
		Tool.ENTRANCE:
			if not on_edge(grid, cell):
				return _refused(MSG_ENTRANCE_EDGE)
			ch = _free_entrance(grid)
			if ch.is_empty():
				return _refused(MSG_ENTRANCES)
		Tool.VILLAGE:
			ch = "B"
		Tool.TUNNEL:
			if next_to(grid, cell, "G"):
				return _refused(MSG_TUNNEL_SOCKET)
			if count_of(grid, "T") >= MapShape.MAX_TUNNEL_TILES:
				return _refused("A map has at most %d tunnel tiles." % MapShape.MAX_TUNNEL_TILES)
			ch = "T"
		Tool.BRIDGE:
			if on_edge(grid, cell):
				return _refused(MSG_BRIDGE_EDGE)
			if count_of(grid, "X") >= MapShape.MAX_BRIDGES:
				return _refused("A map has at most %d bridges." % MapShape.MAX_BRIDGES)
			if next_to(grid, cell, "X"):
				return _refused(MSG_BRIDGE_TOUCH)
			ch = "X"
		Tool.SLIDE:
			if not arrow.is_empty():
				ch = arrow
			elif slide_tile:
				ch = TURN[(TURN.find(here) + 1) % TURN.length()]
			else:
				ch = "v"
		Tool.STUMPS:
			if count_of(grid, "PQ") >= MAX_STUMPS:
				return _refused(MSG_STUMPS)
			ch = _next_stump(grid)
			if next_to(grid, cell, ch):
				return _refused(MSG_TWINS)
	if grid.size() == CustomMap.ROWS_MAX and cell.y == CustomMap.ROWS_MAX - 1:
		return _refused(MSG_BOTTOM)
	if tool == Tool.VILLAGE:
		for r: int in grid.size():
			for c: int in grid[r].length():
				if grid[r][c] == "B":
					set_char(grid, Vector2i(c, r), "#")
	set_char(grid, cell, ch)
	return _result(true)


## Applies a tool along a path of cells to a copy of `grid`. A single cell is a tap: every refusal
## says why. A longer path is a drag: a tool that paints along the path skips, with no word, a tile
## that holds a marked tile, and the message of the first limit it met comes back when the finger
## lifts. The other tools act once, on the last cell, as a tap. An ice slide lays arrows that point
## the way the path goes, and the last one points as the one before it. Returns {"grid", "changed",
## "message"}.
static func stroke(grid: PackedStringArray, tool: Tool, path: Array[Vector2i]) -> Dictionary:
	var out: PackedStringArray = grid.duplicate()
	var changed: bool = false
	var message: String = ""
	if path.is_empty():
		return {"grid": out, "changed": false, "message": ""}
	var cells: Array[Vector2i] = path
	if not paints_path(tool) and path.size() > 1:
		cells = [path[path.size() - 1]] as Array[Vector2i]
	var drag: bool = cells.size() > 1
	for i: int in cells.size():
		var arrow: String = ""
		if tool == Tool.SLIDE and drag:
			var j: int = i if i + 1 < cells.size() else i - 1
			var step: Vector2i = cells[j + 1] - cells[j]
			arrow = arrow_of(step)
		var result: Dictionary = paint_tile(out, tool, cells[i], arrow)
		changed = changed or bool(result["changed"])
		var said: String = String(result["message"])
		if said.is_empty() or not message.is_empty():
			continue
		if drag and bool(result["silent"]):
			continue
		message = said
	return {"grid": out, "changed": changed, "message": message}


## The first entrance character, `1` to `4`, that the grid does not hold yet. "" when all four are there.
static func _free_entrance(grid: PackedStringArray) -> String:
	for n: int in range(1, Sim.MAX_ENTRANCES + 1):
		if count_of(grid, str(n)) == 0:
			return str(n)
	return ""


## The stump letter the next tap lays: the twin of a pair that has one stump, else the first pair
## with none. `P` is the crescent pair and `Q` the star pair.
static func _next_stump(grid: PackedStringArray) -> String:
	var crescent: int = count_of(grid, "P")
	var star: int = count_of(grid, "Q")
	if crescent == 1:
		return "P"
	if star == 1:
		return "Q"
	if crescent == 0:
		return "P"
	return "Q"


static func _result(changed: bool) -> Dictionary:
	return {"changed": changed, "message": "", "silent": false}


static func _refused(message: String, silent: bool = false) -> Dictionary:
	return {"changed": false, "message": message, "silent": silent}
