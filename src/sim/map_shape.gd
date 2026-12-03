# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapShape
extends RefCounted
## The hard map rules of tunnels, bridges and slides (RULES 3.6 to 3.8), and of hilltops
## and stepping stones (RULES 3.10, 3.11), that LevelData.check leaves out
## (docs/ARCHITECTURE.md 14.2, 15.9, 15.20). Pure: it reads the grid and never routes. It
## is not a load check. The map maker's play check and tests/levels/ share it; the play
## check reads neither the hilltop code nor the stones code, since a custom map holds no
## `H` and no `S` (15.20).

const MAX_TUNNEL_TILES: int = 6
const MAX_TUNNEL_RUN: int = 4
const MAX_BRIDGES: int = 3
const MIN_SLIDE_RUN: int = 2
const MAX_HILLTOPS: int = 4
const MAX_STONE_RUN: int = 3
const MAX_STONES: int = 8
const TUNNELS: StringName = &"tunnels"
const BRIDGES: StringName = &"bridges"
const SLIDES: StringName = &"slides"
const HILLTOPS: StringName = &"hilltops"
const STONES: StringName = &"stones"
## Each code's cases, in the order of the table in 15.9.
const CASES: Dictionary[StringName, Array] = {
	&"tunnels": [&"shape", &"socket", &"many"],
	&"bridges": [&"sides", &"touch", &"many"],
	&"slides": [&"target", &"run"],
	&"hilltops": [&"many", &"share"],
	&"stones": [&"run", &"touch", &"many"],
}
const CODES: Array[StringName] = [&"tunnels", &"bridges", &"slides", &"hilltops", &"stones"]
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## Every break, each {"code": StringName, "case": StringName, "cells": Array[Vector2i]}, ordered
## by code, then by case, then by the reading order of the first cell. Each tunnel, bridge,
## pair of bridges, slide or run appears once for each case it breaks. Empty for a null level.
static func problems(level: LevelData) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if level == null or level.grid.size() != level.rows:
		return found
	_tunnels(level, found)
	_bridges(level, found)
	_slides(level, found)
	_hilltops(level, found)
	_stones(level, found)
	# One whole number per entry: code, case, first cell, then the order found, which keeps
	# entries with the same first cell in the order they were found.
	var keys: Array[int] = []
	for i: int in found.size():
		var entry: Dictionary = found[i]
		var cells: Array[Vector2i] = entry["cells"]
		var first: int = cells[0].y * Sim.MAP_COLUMNS + cells[0].x + 1 if not cells.is_empty() else 0
		var code_rank: int = CODES.find(entry["code"])
		var case_rank: int = (CASES[entry["code"]] as Array).find(entry["case"])
		keys.append(((code_rank * 10 + case_rank) * 1000 + first) * 100000 + i)
	keys.sort()
	var out: Array[Dictionary] = []
	for key: int in keys:
		out.append(found[key % 100000])
	return out


static func _entry(code: StringName, case: StringName, cells: Array[Vector2i]) -> Dictionary:
	return {"code": code, "case": case, "cells": cells}


## The cells of one feature, in reading order.
static func _tiles(level: LevelData, feature: LevelData.Feature) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			if level.feature_at(Vector2i(c, r)) == feature:
				out.append(Vector2i(c, r))
	return out


## The groups of tiles joined north, south, east or west, each in reading order, listed by
## their first tile in reading order.
static func _groups(tiles: Array[Vector2i]) -> Array[Array]:
	var member: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in tiles:
		member[cell] = true
	var done: Dictionary[Vector2i, bool] = {}
	var out: Array[Array] = []
	for start: Vector2i in tiles:
		if done.has(start):
			continue
		var group: Array[Vector2i] = []
		var todo: Array[Vector2i] = [start]
		done[start] = true
		while not todo.is_empty():
			var cell: Vector2i = todo.pop_back()
			group.append(cell)
			for side: Vector2i in SIDES:
				var next: Vector2i = cell + side
				if member.has(next) and not done.has(next):
					done[next] = true
					todo.append(next)
		group.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Sim.cell_before(a, b))
		out.append(group)
	return out


## RULES 3.6.
static func _tunnels(level: LevelData, found: Array[Dictionary]) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.TUNNEL)
	for tunnel: Array in _groups(tiles):
		var cells: Array[Vector2i] = []
		cells.assign(tunnel)
		if not _straight_tunnel(level, cells):
			found.append(_entry(TUNNELS, &"shape", cells))
	for cell: Vector2i in tiles:
		var next_to: Array[Vector2i] = []
		for side: Vector2i in SIDES:
			if level.kind_at(cell + side) == LevelData.Kind.SOCKET:
				next_to.append(cell + side)
		next_to.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Sim.cell_before(a, b))
		for socket: Vector2i in next_to:
			found.append(_entry(TUNNELS, &"socket", [cell, socket] as Array[Vector2i]))
	if tiles.size() > MAX_TUNNEL_TILES:
		found.append(_entry(TUNNELS, &"many", [] as Array[Vector2i]))


## A straight run of 1 to MAX_TUNNEL_RUN tiles in one row or one column, each tile with
## exactly two road neighbors, on opposite sides, in the line of the tunnel.
static func _straight_tunnel(level: LevelData, cells: Array[Vector2i]) -> bool:
	if cells.size() > MAX_TUNNEL_RUN:
		return false
	var in_row: bool = true
	var in_column: bool = true
	for cell: Vector2i in cells:
		in_row = in_row and cell.y == cells[0].y
		in_column = in_column and cell.x == cells[0].x
	if not in_row and not in_column:
		return false
	var long: bool = cells.size() > 1
	for cell: Vector2i in cells:
		var up: bool = level.is_road(cell + Vector2i.UP)
		var down: bool = level.is_road(cell + Vector2i.DOWN)
		var left: bool = level.is_road(cell + Vector2i.LEFT)
		var right: bool = level.is_road(cell + Vector2i.RIGHT)
		var vertical: bool = up and down and not left and not right
		var horizontal: bool = left and right and not up and not down
		if not vertical and not horizontal:
			return false
		if long and ((in_column and not vertical) or (in_row and not horizontal)):
			return false
	return true


## RULES 3.7.
static func _bridges(level: LevelData, found: Array[Dictionary]) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.BRIDGE)
	for cell: Vector2i in tiles:
		for side: Vector2i in SIDES:
			if not level.is_road(cell + side):
				found.append(_entry(BRIDGES, &"sides", [cell] as Array[Vector2i]))
				break
	for cell: Vector2i in tiles:
		# Each pair once: from its first bridge in reading order, to the east or the south.
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			if level.feature_at(cell + side) == LevelData.Feature.BRIDGE:
				found.append(_entry(BRIDGES, &"touch", [cell, cell + side] as Array[Vector2i]))
	if tiles.size() > MAX_BRIDGES:
		found.append(_entry(BRIDGES, &"many", [] as Array[Vector2i]))


## RULES 3.8.
static func _slides(level: LevelData, found: Array[Dictionary]) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.SLIDE)
	for cell: Vector2i in tiles:
		if not level.is_road(cell + level.slide_dir(cell)):
			found.append(_entry(SLIDES, &"target", [cell] as Array[Vector2i]))
	for run: Array in _groups(tiles):
		var cells: Array[Vector2i] = []
		cells.assign(run)
		if not _good_run(level, cells):
			found.append(_entry(SLIDES, &"run", cells))


## Straight, MIN_SLIDE_RUN or more tiles long, every arrow the same and pointing along it.
static func _good_run(level: LevelData, cells: Array[Vector2i]) -> bool:
	if cells.size() < MIN_SLIDE_RUN:
		return false
	var way: Vector2i = level.slide_dir(cells[0])
	for cell: Vector2i in cells:
		if level.slide_dir(cell) != way:
			return false
		# Every tile lies on the line through the first tile in the arrow's direction.
		var along: Vector2i = cell - cells[0]
		if along.x * way.y - along.y * way.x != 0:
			return false
	return true


## RULES 3.10: at most MAX_HILLTOPS hilltops, and at most a quarter of the map's spots,
## hilltops included, are hilltops.
static func _hilltops(level: LevelData, found: Array[Dictionary]) -> void:
	var count: int = level.hilltops.size()
	if count > MAX_HILLTOPS:
		found.append(_entry(HILLTOPS, &"many", [] as Array[Vector2i]))
	if count * 4 > level.spots.size():
		found.append(_entry(HILLTOPS, &"share", [] as Array[Vector2i]))


## RULES 3.11 (docs/ARCHITECTURE.md 15.20): stone tiles joined north, south, east or west are
## one run, straight and 1 to MAX_STONE_RUN tiles long; no stone tile is next to a tunnel,
## bridge, slide or stump tile; and a map has at most MAX_STONES stone tiles.
static func _stones(level: LevelData, found: Array[Dictionary]) -> void:
	var tiles: Array[Vector2i] = _tiles(level, LevelData.Feature.STONES)
	for run: Array in _groups(tiles):
		var cells: Array[Vector2i] = []
		cells.assign(run)
		if not _straight_run(cells):
			found.append(_entry(STONES, &"run", cells))
	for cell: Vector2i in tiles:
		var next_to: Array[Vector2i] = []
		for side: Vector2i in SIDES:
			var feature: LevelData.Feature = level.feature_at(cell + side)
			if feature != LevelData.Feature.NONE and feature != LevelData.Feature.STONES:
				next_to.append(cell + side)
		next_to.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Sim.cell_before(a, b))
		for other: Vector2i in next_to:
			found.append(_entry(STONES, &"touch", [cell, other] as Array[Vector2i]))
	if tiles.size() > MAX_STONES:
		found.append(_entry(STONES, &"many", [] as Array[Vector2i]))


## 1 to MAX_STONE_RUN tiles, all in one row or all in one column.
static func _straight_run(cells: Array[Vector2i]) -> bool:
	if cells.is_empty() or cells.size() > MAX_STONE_RUN:
		return false
	var in_row: bool = true
	var in_column: bool = true
	for cell: Vector2i in cells:
		in_row = in_row and cell.y == cells[0].y
		in_column = in_column and cell.x == cells[0].x
	return in_row or in_column
