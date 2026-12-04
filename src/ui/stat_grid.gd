# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name StatGrid
extends Container
## The name and value rows of a tower, in two columns when every row fits half the width and
## one row a line when it does not. A value wraps only at spaces and never breaks inside a word:
## a row whose name and longest value word do not fit side by side in half the width takes a whole
## line, and one that does not fit even there puts its name above its value (QA6 H1).
##
## Rows come in order, and rows added with `full` go under the others. The grid lays itself out
## from its own width and cannot be pushed wider by its rows, so a narrow side column never gets
## a row wider than itself.

const H_GAP: int = 48
const V_GAP: int = 6

var _rows: Array[StatRow] = []
var _full: Array[StatRow] = []
## The width the rows were last arranged for, or -1 when not at all.
var _arranged: float = -1.0
var _pending: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Adds a row. A `full` row always takes a line of its own, after the other rows.
func add_row(row: StatRow, full: bool = false) -> void:
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if full:
		_full.append(row)
	else:
		_rows.append(row)
	_arranged = -1.0
	_place(0.0)
	_ask()


## The rows, in the order they show.
func rows() -> Array[StatRow]:
	var all: Array[StatRow] = _rows.duplicate()
	all.append_array(_full)
	return all


func _get_minimum_size() -> Vector2:
	var width: float = 0.0
	var height: float = 0.0
	var count: int = 0
	for child: Node in get_children():
		var control: Control = child as Control
		if control == null or not control.visible:
			continue
		height += control.get_combined_minimum_size().y
		count += 1
		var row: StatRow = control as StatRow
		if row != null:
			width = maxf(width, row.stack_need())
	return Vector2(width, height + float(maxi(0, count - 1) * V_GAP))


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var y: float = 0.0
		for child: Node in get_children():
			var control: Control = child as Control
			if control == null or not control.visible:
				continue
			var tall: float = control.get_combined_minimum_size().y
			fit_child_in_rect(control, Rect2(0.0, y, size.x, tall))
			y += tall + float(V_GAP)
		if absf(size.x - _arranged) > 0.5:
			_ask()
	elif what == NOTIFICATION_ENTER_TREE:
		_arranged = -1.0
		_ask()


func _ask() -> void:
	if not _pending and is_inside_tree():
		_pending = true
		_arrange.call_deferred()


func _arrange() -> void:
	_pending = false
	if not is_inside_tree() or size.x <= 0.0:
		return
	_place(size.x)


## Puts the rows in lines for a grid `width` wide. 0 means the width is not known yet: one column.
func _place(width: float) -> void:
	for row: StatRow in rows():
		row.measure()
	for child: Node in get_children():
		for grand: Node in child.get_children():
			if grand is StatRow:
				child.remove_child(grand)
		remove_child(child)
		if not (child is StatRow):
			child.free()
	_arranged = width
	var half: float = (width - float(H_GAP)) / 2.0
	var run: Array[StatRow] = []
	for row: StatRow in _rows:
		if width > 0.0 and row.side_need() <= half:
			row.set_stacked(false)
			run.append(row)
			continue
		_flush(run)
		run = []
		_alone(row, width)
	_flush(run)
	for row: StatRow in _full:
		_alone(row, width)
	update_minimum_size()
	queue_sort()


func _alone(row: StatRow, width: float) -> void:
	if width > 0.0:
		row.set_stacked(row.side_need() > width)
	add_child(row)


func _flush(run: Array[StatRow]) -> void:
	if run.is_empty():
		return
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.add_theme_constant_override(&"h_separation", H_GAP)
	grid.add_theme_constant_override(&"v_separation", V_GAP)
	for row: StatRow in run:
		grid.add_child(row)
	add_child(grid)
