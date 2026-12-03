# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapGates
extends Node2D
## Gates on their sockets: closed, fixed, broken, open, the open socket ring, and the crossed
## out refused gate. Each look is a region of the MapAtlas sheet, so a gate is one batched
## draw, not the hundred lines it takes to draw one. Redrawn only when the list changes, and
## every frame while a breaker works on a gate: that gate shakes and a crack grows across it. A sturdy
## closed or fixed gate has its stone pillars (MapAtlas.sturdy_key), and a gate a climber would climb
## wears the climb icon over it (MapArt.draw_climb).
## Internal to src/render/.

const CELL: float = 128.0
## A crack across the gate, as points along the gate's width (-1 to 1) and across it.
const CRACK: Array[Vector2] = [
	Vector2(-0.34, -0.06), Vector2(-0.22, 0.07), Vector2(-0.11, -0.05), Vector2(0.0, 0.08),
	Vector2(0.1, -0.07), Vector2(0.22, 0.06), Vector2(0.34, -0.04),
]

var grid: PackedStringArray = PackedStringArray()
var atlas: MapAtlas
var cells: Array[Vector2i] = []
var looks: Array[int] = []
## For each gate in `cells`, whether it is sturdy (15.25). Only a closed or fixed one shows it.
var sturdy: Array[bool] = []
## The gates a climber's route crosses and the way the route runs there, one climb icon each.
var climb_cells: Array[Vector2i] = []
var climb_dirs: Array[Vector2i] = []
var redraws: int = 0
## Gates being broken right now, and how far along each is (0 to 1). Set by set_cracking().
var cracking: Array[Vector2i] = []
var crack_progress: PackedFloat32Array = PackedFloat32Array()
var now: float = 0.0
var _crack_drawn: bool = false


## Sets the list. Returns true when it changed and a redraw was queued.
func set_gates(new_cells: Array[Vector2i], new_looks: Array[int], new_sturdy: Array[bool] = []) -> bool:
	var flags: Array[bool] = new_sturdy.duplicate()
	flags.resize(new_cells.size())
	if new_cells == cells and new_looks == looks and flags == sturdy:
		return false
	cells = new_cells.duplicate()
	looks = new_looks.duplicate()
	sturdy = flags
	redraws += 1
	queue_redraw()
	return true


## Sets the climb icons, one for each gate a climber's route crosses. Returns true when they changed.
func set_climbs(new_cells: Array[Vector2i], new_dirs: Array[Vector2i]) -> bool:
	if new_cells == climb_cells and new_dirs == climb_dirs:
		return false
	climb_cells = new_cells.duplicate()
	climb_dirs = new_dirs.duplicate()
	redraws += 1
	queue_redraw()
	return true


## Sets the gates that are being broken, each with its progress. Redraws every frame while the
## list is not empty, and once more when it empties.
func set_cracking(new_cells: Array[Vector2i], progress: PackedFloat32Array, time_now: float) -> void:
	now = time_now
	cracking = new_cells
	crack_progress = progress
	if not cracking.is_empty() or _crack_drawn:
		redraws += 1
		queue_redraw()
	_crack_drawn = not cracking.is_empty()


func _draw() -> void:
	if atlas == null:
		return
	var tex: Texture2D = atlas.get_texture()
	for i: int in cells.size():
		var across: bool = MapArt.road_runs_vertically(grid, cells[i])
		var e: MapAtlas.Entry = null
		if sturdy[i] and (looks[i] == MapArt.Gate.CLOSED or looks[i] == MapArt.Gate.FIXED):
			e = atlas.entry_for(MapAtlas.sturdy_key(looks[i], across))
		if e == null:
			e = atlas.entry_for(MapAtlas.gate_key(looks[i], across))
		if e == null:
			continue
		var c: Vector2 = (Vector2(cells[i]) + Vector2(0.5, 0.5)) * CELL
		var at: int = cracking.find(cells[i])
		var shake: Vector2 = Vector2.ZERO
		if at >= 0:
			var wobble: float = sin(now * 52.0) * CELL * 0.018
			shake = Vector2(0.0, wobble) if across else Vector2(wobble, 0.0)
		draw_texture_rect_region(tex, Rect2(c - e.anchor + shake, e.tile), e.rect)
		if at >= 0:
			_draw_crack(c + shake, across, crack_progress[at])
	for i: int in climb_cells.size():
		MapArt.draw_climb(self, (Vector2(climb_cells[i]) + Vector2(0.5, 0.5)) * CELL, CELL, climb_dirs[i])


## The crack grows along the gate, left to right, as the breaking goes on.
func _draw_crack(c: Vector2, across: bool, progress: float) -> void:
	var shown: int = clampi(int(ceilf(progress * float(CRACK.size()))), 1, CRACK.size())
	var pts: PackedVector2Array = PackedVector2Array()
	for j: int in shown:
		var q: Vector2 = CRACK[j] * CELL
		pts.append(c + (Vector2(q.y, q.x) if across else q))
	if pts.size() < 2:
		pts.append(pts[0] + Vector2(2.0, 2.0))
	draw_polyline(pts, Palette.INK_LINE, CELL * 0.045, true)
	draw_polyline(pts, Palette.PLASTER, CELL * 0.016, true)


## The sheet was laid out again: the regions moved, so draw again.
func refresh() -> void:
	queue_redraw()
