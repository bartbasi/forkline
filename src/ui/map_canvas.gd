# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapCanvas
extends Control
## The map being edited, drawn in the game's own map art (MapArt) with no battle behind it, and the
## finger on it (docs/design/CUSTOM_MAPS.md 2.2, 2.3). A finger that lifts within TapButton.DEADZONE of
## where it went down is a tap. A finger that moves further is a drag: the path is the tile where it
## began and every tile it passes, four way joined (a corner cut or a fast move is filled along the row,
## then along the column). The canvas only reports; the editor paints. The bottom row of a 13 row map
## is shaded with a pattern, and the tiles the play check names are marked with a shape.

## A touch went down on a tile of the map.
signal pressed(cell: Vector2i)
## A tap on a tile.
signal tapped(cell: Vector2i)
## A drag began or reached a new tile. The path is every tile so far.
signal drag_moved(path: Array[Vector2i])
## A drag ended. The path is every tile it passed.
signal drag_ended(path: Array[Vector2i])

const NO_CELL: Vector2i = Vector2i(-1, -1)
## Spacing of the stripes on the empty bottom row of a 13 row map, as a share of a cell.
const HATCH_STEP: float = 0.22

var grid: PackedStringArray = PackedStringArray()
var ground: StringName = &"lantern_hill"
## The side of one tile, in px.
var cell: float = 100.0
## The tiles the play check marks, and the tile under a dragging finger.
var marks: Array[Vector2i] = []
var cursor: Vector2i = NO_CELL

var _down: bool = false
var _down_at: Vector2 = Vector2.ZERO
var _travel: float = 0.0
var _dragging: bool = false
var _path: Array[Vector2i] = []
var _last: Vector2i = NO_CELL


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


## Shows `new_grid` with the ground of its first feature, as a run map has it.
func show_grid(new_grid: PackedStringArray) -> void:
	grid = new_grid.duplicate()
	ground = MapArt.ground_of(&"", grid)
	queue_redraw()


## Sets the tile size and the control's size to fit the whole map.
func fit(new_cell: float) -> void:
	cell = new_cell
	custom_minimum_size = Vector2(float(Sim.MAP_COLUMNS) * cell, float(grid.size()) * cell)
	size = custom_minimum_size
	queue_redraw()


func set_marks(cells: Array[Vector2i]) -> void:
	marks = cells.duplicate()
	queue_redraw()


func set_cursor(at: Vector2i) -> void:
	if at != cursor:
		cursor = at
		queue_redraw()


## The tile under a point of this control, or NO_CELL when it is outside the map.
func cell_at(point: Vector2) -> Vector2i:
	if cell <= 0.0:
		return NO_CELL
	var at: Vector2i = Vector2i(floori(point.x / cell), floori(point.y / cell))
	if at.x < 0 or at.x >= Sim.MAP_COLUMNS or at.y < 0 or at.y >= grid.size():
		return NO_CELL
	return at


## The middle of a tile, in this control's own space.
func center_of(at: Vector2i) -> Vector2:
	return (Vector2(at) + Vector2(0.5, 0.5)) * cell


func _gui_input(event: InputEvent) -> void:
	# The touch's mouse twin does the work, as on a button.
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		accept_event()
		return
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null:
		if button.button_index != MOUSE_BUTTON_LEFT:
			return
		if button.pressed:
			_begin(button.position)
		else:
			_finish(button.position)
		accept_event()
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and _down:
		_move(motion.position)
		accept_event()


func _begin(point: Vector2) -> void:
	var at: Vector2i = cell_at(point)
	_down = at != NO_CELL
	if not _down:
		return
	_down_at = point
	_travel = 0.0
	_dragging = false
	_last = at
	_path = [at] as Array[Vector2i]
	pressed.emit(at)


func _move(point: Vector2) -> void:
	_travel = maxf(_travel, point.distance_to(_down_at))
	if not _dragging:
		if _travel < TapButton.DEADZONE:
			return
		_dragging = true
		drag_moved.emit(_path)
	if _extend(point):
		drag_moved.emit(_path)


func _finish(point: Vector2) -> void:
	if not _down:
		return
	_down = false
	if not _dragging:
		tapped.emit(_path[0])
		return
	_dragging = false
	_extend(point)
	drag_ended.emit(_path)


## Adds the tiles from the last one to the one under `point`. True when the path grew.
func _extend(point: Vector2) -> bool:
	var at: Vector2i = cell_at(point)
	if at == NO_CELL or at == _last:
		return false
	_path.append_array(MapPaint.cells_between(_last, at))
	_last = at
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_EXIT_TREE:
		_down = false
		_dragging = false


func _draw() -> void:
	if cell <= 0.0 or grid.is_empty():
		return
	MapArt.draw_ground(self, grid, cell, UiTheme.font(UiTheme.WEIGHT_BOLD), ground)
	MapArt.draw_features(self, grid, cell)
	if grid.size() == CustomMap.ROWS_MAX:
		_draw_empty_row(grid.size() - 1)
	for at: Vector2i in marks:
		_draw_mark(at)
	if cursor != NO_CELL:
		var rect: Rect2 = Rect2(Vector2(cursor) * cell, Vector2(cell, cell)).grow(-3.0)
		draw_rect(rect, Palette.INK_LINE, false, 9.0)
		draw_rect(rect, Palette.TEXT_LIGHT, false, 5.0)


## The bottom row of a 13 row map stays empty (RULES 3.1). It is darkened and striped, so it reads by
## its pattern and not by its color.
func _draw_empty_row(row: int) -> void:
	var rect: Rect2 = Rect2(0.0, float(row) * cell, float(Sim.MAP_COLUMNS) * cell, cell)
	draw_rect(rect, Color(Palette.INK_LINE, 0.55))
	var step: float = maxf(8.0, cell * HATCH_STEP)
	var stripe: float = -cell
	while stripe < rect.size.x:
		var from: Vector2 = Vector2(rect.position.x + stripe, rect.end.y)
		var to: Vector2 = Vector2(rect.position.x + stripe + cell, rect.position.y)
		var clipped: PackedVector2Array = _clip_x(from, to, rect.position.x, rect.end.x)
		if clipped.size() == 2:
			draw_line(clipped[0], clipped[1], Color(Palette.TEXT_SOFT, 0.5), 3.0)
		stripe += step
	draw_rect(rect, Color(Palette.TEXT_SOFT, 0.6), false, 3.0)


static func _clip_x(from: Vector2, to: Vector2, left: float, right: float) -> PackedVector2Array:
	if from.x > to.x:
		return _clip_x(to, from, left, right)
	if to.x < left or from.x > right:
		return PackedVector2Array()
	var slope: float = (to.y - from.y) / (to.x - from.x)
	var a: Vector2 = from
	var b: Vector2 = to
	if a.x < left:
		a = Vector2(left, from.y + slope * (left - from.x))
	if b.x > right:
		b = Vector2(right, from.y + slope * (right - from.x))
	return PackedVector2Array([a, b])


## A tile the play check names: a dashed frame and a diamond with an exclamation mark. Shape, not color.
func _draw_mark(at: Vector2i) -> void:
	var origin: Vector2 = Vector2(at) * cell
	var rect: Rect2 = Rect2(origin, Vector2(cell, cell)).grow(-4.0)
	var dash: float = cell / 7.0
	for side: int in 4:
		var from: Vector2 = rect.position
		var along: Vector2 = Vector2.RIGHT
		if side == 1:
			from = Vector2(rect.end.x, rect.position.y)
			along = Vector2.DOWN
		elif side == 2:
			from = rect.end
			along = Vector2.LEFT
		elif side == 3:
			from = Vector2(rect.position.x, rect.end.y)
			along = Vector2.UP
		var length: float = rect.size.x
		var at_px: float = 0.0
		while at_px < length:
			var stop: float = minf(at_px + dash, length)
			draw_line(from + along * at_px, from + along * stop, Palette.INK_LINE, 10.0)
			draw_line(from + along * at_px, from + along * stop, Palette.HONEY, 5.0)
			at_px += dash * 2.0
	var middle: Vector2 = origin + Vector2(cell, cell) * 0.5
	var radius: float = cell * 0.24
	var diamond: PackedVector2Array = PackedVector2Array([middle + Vector2(0, -radius), middle + Vector2(radius, 0),
		middle + Vector2(0, radius), middle + Vector2(-radius, 0)])
	draw_colored_polygon(diamond, Palette.HONEY)
	var closed: PackedVector2Array = diamond.duplicate()
	closed.append(diamond[0])
	draw_polyline(closed, Palette.INK_LINE, 5.0, true)
	var font: Font = UiTheme.font(UiTheme.WEIGHT_HEAVY)
	var size_px: int = roundi(radius * 1.5)
	var width: float = font.get_string_size("!", HORIZONTAL_ALIGNMENT_LEFT, -1.0, size_px).x
	draw_string(font, middle + Vector2(-width * 0.5, radius * 0.5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1.0, size_px, Palette.INK_LINE)
