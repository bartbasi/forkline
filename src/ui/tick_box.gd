# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name TickBox
extends Control
## A square check box. The tick is a shape, so a ticked box and an empty one differ by more than color.
## It never takes touches: the row it sits in does.

var on: bool = false


func _init(side: float = 72.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func set_on(value: bool) -> void:
	if value != on:
		on = value
		queue_redraw()


func _draw() -> void:
	var side: float = minf(size.x, size.y)
	var rect: Rect2 = Rect2((size - Vector2(side, side)) * 0.5, Vector2(side, side)).grow(-4.0)
	draw_rect(rect, Palette.PANEL if not on else Palette.HONEY)
	draw_rect(rect, Palette.TEXT_LIGHT, false, 5.0)
	if on:
		var u: float = rect.size.x / 100.0
		var o: Vector2 = rect.position
		var tick: PackedVector2Array = PackedVector2Array([o + Vector2(22, 54) * u, o + Vector2(42, 74) * u, o + Vector2(78, 28) * u])
		draw_polyline(tick, Palette.INK_LINE, 16.0 * u, true)
		draw_polyline(tick, Palette.TEXT_DARK, 9.0 * u, true)
