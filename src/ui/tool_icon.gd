# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name ToolIcon
extends Control
## A small picture for each tool of the map editor, drawn in code: a road, a build spot, a socket, an
## entrance, the village, an eraser, a tunnel, a bridge, an ice slide and stumps. Every picture has an
## ink outline, so it reads by shape. It never takes touches.

var tool: MapPaint.Tool = MapPaint.Tool.ROAD


func _init(side: float = 72.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func show_tool(new_tool: MapPaint.Tool) -> ToolIcon:
	tool = new_tool
	queue_redraw()
	return self


func _draw() -> void:
	var side: float = minf(size.x, size.y)
	if side <= 0.0:
		return
	var u: float = side / 100.0
	var c: Vector2 = size * 0.5
	match tool:
		MapPaint.Tool.ROAD:
			_band(PackedVector2Array([c + Vector2(-34, 30) * u, c + Vector2(-8, 0) * u, c + Vector2(8, -6) * u, c + Vector2(34, -30) * u]), 24.0 * u, Palette.ROAD)
		MapPaint.Tool.SPOT:
			_pad(c + Vector2(0, 6) * u, u)
		MapPaint.Tool.SOCKET:
			_band(PackedVector2Array([c + Vector2(-38, 0) * u, c + Vector2(38, 0) * u]), 20.0 * u, Palette.ROAD)
			_ring(c, 22.0 * u, u)
		MapPaint.Tool.ENTRANCE:
			_poly(PackedVector2Array([c + Vector2(-34, -30) * u, c + Vector2(-34, 30) * u, c + Vector2(-8, 30) * u, c + Vector2(-8, -30) * u]), Palette.THICKET)
			_arrow(c + Vector2(-20, 0) * u, c + Vector2(38, 0) * u, u)
		MapPaint.Tool.VILLAGE:
			_poly(PackedVector2Array([c + Vector2(-30, 34) * u, c + Vector2(-30, -4) * u, c + Vector2(30, -4) * u, c + Vector2(30, 34) * u]), Palette.WOOD)
			_poly(PackedVector2Array([c + Vector2(-38, -2) * u, c + Vector2(0, -38) * u, c + Vector2(38, -2) * u]), Palette.ROOF_CLAY)
			_poly(PackedVector2Array([c + Vector2(-8, 34) * u, c + Vector2(-8, 14) * u, c + Vector2(8, 14) * u, c + Vector2(8, 34) * u]), Palette.HONEY)
		MapPaint.Tool.ERASE:
			_poly(PackedVector2Array([c + Vector2(-38, 8) * u, c + Vector2(-8, -30) * u, c + Vector2(36, 4) * u, c + Vector2(6, 38) * u]), Palette.HEART)
			_poly(PackedVector2Array([c + Vector2(-38, 8) * u, c + Vector2(-26, -7) * u, c + Vector2(18, 27) * u, c + Vector2(6, 38) * u]), Palette.CARD)
		MapPaint.Tool.TUNNEL:
			_band(PackedVector2Array([c + Vector2(-38, 30) * u, c + Vector2(38, 30) * u]), 18.0 * u, Palette.ROAD)
			var arch: PackedVector2Array = PackedVector2Array()
			for i: int in 13:
				var a: float = PI + PI * float(i) / 12.0
				arch.append(c + Vector2(0, 30) * u + Vector2(cos(a), sin(a)) * 36.0 * u)
			_poly(arch, Palette.WOOD)
			_poly(PackedVector2Array([c + Vector2(-16, 30) * u, c + Vector2(-16, 14) * u, c + Vector2(16, 14) * u, c + Vector2(16, 30) * u]), Palette.INK_LINE)
		MapPaint.Tool.BRIDGE:
			_band(PackedVector2Array([c + Vector2(0, -38) * u, c + Vector2(0, 38) * u]), 18.0 * u, Palette.ROAD)
			_poly(PackedVector2Array([c + Vector2(-38, -14) * u, c + Vector2(38, -14) * u, c + Vector2(38, 14) * u, c + Vector2(-38, 14) * u]), Palette.WOOD)
			for x: float in [-24.0, -8.0, 8.0, 24.0]:
				draw_line(c + Vector2(x, -14) * u, c + Vector2(x, 14) * u, Palette.TIMBER, 4.0 * u)
		MapPaint.Tool.SLIDE:
			for i: int in 3:
				var y: float = -26.0 + 26.0 * float(i)
				_chevron(c + Vector2(0, y) * u, u)
		MapPaint.Tool.STUMPS:
			for at: Vector2 in [Vector2(-18, 12), Vector2(20, -10)]:
				var p: Vector2 = c + at * u
				_poly(PackedVector2Array([p + Vector2(-20, 18) * u, p + Vector2(-20, -6) * u, p + Vector2(20, -6) * u, p + Vector2(20, 18) * u]), Palette.WOOD)
				var top: PackedVector2Array = PackedVector2Array()
				for i: int in 20:
					var a: float = TAU * float(i) / 20.0
					top.append(p + Vector2(0, -6) * u + Vector2(cos(a) * 20.0, sin(a) * 9.0) * u)
				_poly(top, Palette.CARD)


## A thick line with an ink casing.
func _band(points: PackedVector2Array, width: float, color: Color) -> void:
	draw_polyline(points, Palette.INK_LINE, width + 6.0, true)
	draw_polyline(points, color, width, true)


func _poly(points: PackedVector2Array, color: Color) -> void:
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	draw_colored_polygon(points, color)
	draw_polyline(closed, Palette.INK_LINE, 4.0, true)


func _pad(at: Vector2, u: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var a: float = TAU * float(i) / 24.0
		pts.append(at + Vector2(cos(a) * 36.0, sin(a) * 20.0) * u)
	_poly(pts, Palette.PAD)


func _ring(at: Vector2, radius: float, u: float) -> void:
	for i: int in 8:
		var a0: float = TAU * float(i) / 8.0
		draw_arc(at, radius, a0, a0 + TAU / 12.0, 6, Palette.INK_LINE, 11.0 * u, true)
		draw_arc(at, radius, a0, a0 + TAU / 12.0, 6, Palette.HONEY, 6.0 * u, true)


func _arrow(from: Vector2, to: Vector2, u: float) -> void:
	draw_line(from, to - Vector2(10, 0) * u, Palette.INK_LINE, 14.0 * u)
	draw_line(from, to - Vector2(10, 0) * u, Palette.TEXT_LIGHT, 8.0 * u)
	_poly(PackedVector2Array([to, to + Vector2(-20, -16) * u, to + Vector2(-20, 16) * u]), Palette.TEXT_LIGHT)


func _chevron(at: Vector2, u: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array([at + Vector2(-26, -10) * u, at + Vector2(0, 12) * u, at + Vector2(26, -10) * u])
	draw_polyline(pts, Palette.INK_LINE, 15.0 * u, true)
	draw_polyline(pts, Palette.TEXT_LIGHT, 8.0 * u, true)
