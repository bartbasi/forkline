# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapScroll
extends RefCounted
## The vertical scroll of a battle map taller than Layout.FIT_ROWS rows (docs/ARCHITECTURE.md
## 15.4). A pure class: no nodes, no clock. BattleScreen feeds it the finger and reads the
## offset.
##
## The offset is kept in rows, so after a resize or a new cell size the same rows stay in
## view, clamped to the new range. The range runs from 0, with row 0 at the top of the slot,
## to the map's height plus the bottom room less the slot's height. The bottom room is what the
## dock keeps at the bottom (the folded strip and its gap) in portrait and 0 in landscape, so
## the last row can rise above the strip. A map of Layout.FIT_ROWS rows or fewer has no range
## and never scrolls.
##
## A finger that moves DEADZONE px or more scrolls the map, following the finger 1:1, with no
## fling. One that lifts before that is a tap. A finger that went down where a gate drag can
## begin (`gate_drag` in press) never scrolls: it stays a gate drag, and the screen runs it.

## The same dead zone as every other touch target (TapButton.DEADZONE).
const DEADZONE: float = TapButton.DEADZONE

enum Touch { NONE, PRESSED, SCROLLING, GATE, MOVED }
## What a finger did when it lifted.
enum End { NOTHING, TAP, SCROLLED, GATE, MOVED }

var rows: int = 0
## One cell, in logical px.
var cell: float = 0.0
## The slot's height.
var slot: float = 0.0
## The dock's steady height at the bottom of the slot (0 in landscape).
var room: float = 0.0
## How far row 0 is above the top of the slot, in rows.
var offset_rows: float = 0.0

var _touch: Touch = Touch.NONE
var _down_at: Vector2 = Vector2.ZERO
var _last_y: float = 0.0
var _travel: float = 0.0


## Sets the map and the slot. The offset keeps its rows and is clamped to the new range.
func configure(new_rows: int, new_cell: float, new_slot: float, new_room: float) -> void:
	rows = maxi(0, new_rows)
	cell = maxf(0.0, new_cell)
	slot = maxf(0.0, new_slot)
	room = maxf(0.0, new_room)
	_clamp()


## True for a map taller than Layout.FIT_ROWS rows, which gets the dock rules of 15.4 whether
## or not the slot leaves it any range.
func is_tall() -> bool:
	return rows > Layout.FIT_ROWS


## The offset's range, in px. 0 for a map that fits.
func max_px() -> float:
	if not is_tall() or cell <= 0.0:
		return 0.0
	return maxf(0.0, float(rows) * cell + room - slot)


## True when there is a range to scroll.
func scrolls() -> bool:
	return max_px() > 0.0


func offset_px() -> float:
	return clampf(offset_rows * cell, 0.0, max_px()) if cell > 0.0 else 0.0


## Moves to an offset in px, clamped.
func set_offset_px(px: float) -> void:
	if cell <= 0.0:
		return
	offset_rows = clampf(px, 0.0, max_px()) / cell


## Moves the map by `px` (positive shows rows further down), clamped.
func scroll_by(px: float) -> void:
	set_offset_px(offset_px() + px)


## The first row that is at least partly in view.
func top_row() -> int:
	return floori(offset_rows) if cell > 0.0 else 0


## The least scroll that brings row `row` wholly between the top of the slot and the bottom
## room. A row already in view does not move it.
func reveal_row(row: int) -> void:
	if cell <= 0.0 or not scrolls():
		return
	var top: float = float(row) * cell
	var bottom: float = top + cell
	var view: float = maxf(cell, slot - room)
	var now: float = offset_px()
	if top < now:
		set_offset_px(top)
	elif bottom > now + view:
		set_offset_px(bottom - view)


func _clamp() -> void:
	if cell <= 0.0:
		offset_rows = 0.0
		return
	offset_rows = clampf(offset_rows, 0.0, max_px() / cell)


# The finger.

## A finger went down at `at`. `gate_drag` is true when it went down where a gate drag can
## begin in a build phase, which then stays a gate drag.
func press(at: Vector2, gate_drag: bool = false) -> void:
	_touch = Touch.PRESSED
	_down_at = at
	_last_y = at.y
	_travel = 0.0
	if gate_drag:
		_touch = Touch.GATE


## The finger moved to `at`. Returns true when the map scrolled with it (or is following it).
func move(at: Vector2) -> bool:
	if _touch == Touch.NONE:
		return false
	_travel = maxf(_travel, at.distance_to(_down_at))
	if _touch == Touch.PRESSED and _travel >= DEADZONE:
		if not scrolls():
			_touch = Touch.MOVED
			return false
		_touch = Touch.SCROLLING
		# The map has not moved yet: take everything the finger has gone since it went down.
		_last_y = _down_at.y
	if _touch != Touch.SCROLLING:
		return false
	scroll_by(_last_y - at.y)
	_last_y = at.y
	return true


## The finger lifted at `at`.
func release(at: Vector2 = Vector2.ZERO) -> End:
	if _touch == Touch.NONE:
		return End.NOTHING
	_travel = maxf(_travel, at.distance_to(_down_at))
	var was: Touch = _touch
	_touch = Touch.NONE
	match was:
		Touch.PRESSED:
			return End.TAP if _travel < DEADZONE else End.MOVED
		Touch.SCROLLING:
			return End.SCROLLED
		Touch.GATE:
			# A tap on a socket still taps. Past the dead zone it was a gate drag.
			return End.TAP if _travel < DEADZONE else End.GATE
		Touch.MOVED:
			return End.MOVED
	return End.NOTHING


## A touch in progress is dropped (a resize, the pause).
func cancel() -> void:
	_touch = Touch.NONE
	_travel = 0.0


func touch() -> Touch:
	return _touch


func is_scrolling() -> bool:
	return _touch == Touch.SCROLLING


## The most the finger has gone from where it went down.
func travel() -> float:
	return _travel
