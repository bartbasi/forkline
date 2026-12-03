# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapRegion
extends Control
## One region of the campaign map: its ground in the region's own colors, a little scenery,
## the stretch of road that leads into each of its levels, and its sign with the name and
## the stars earned out of the total. The road is solid up to the level the player has reached
## and dashed beyond it, so progress shows in the shape as well as the color. A closed region
## has a dark veil, a lock on its sign and the words that say what opens it.
##
## Everything is drawn once, when the region is built, and again only on a resize. The map
## puts one of these per region, so the screen draws only the regions that are on it.

const SCENERY: int = 22

var index: int = 0
var region_name: String = ""
var ground: StringName = &"lantern_hill"
var is_open: bool = true
var stars_earned: int = 0
var stars_total: int = 0
var lock_text: String = ""
var layout: MapLayout = null
## Per level of this region: has the player reached it? The road into it is solid when true.
var reached: Array[bool] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if layout == null:
		return
	# Everything is drawn in map coordinates.
	draw_set_transform(-position)
	var band: Rect2 = layout.bands[index]
	_ground(band)
	_scenery(band)
	if not is_open:
		draw_rect(band, Color(Palette.PANEL, 0.42))
	_road()
	_sign(layout.heads[index])
	draw_set_transform(Vector2.ZERO)


func _color(role: String) -> Color:
	return Palette.ground_color(ground, role)


func _ground(band: Rect2) -> void:
	var edge: PackedVector2Array = PackedVector2Array()
	var steps: int = maxi(8, int(band.size.x / 24.0))
	for s: int in steps + 1:
		var x: float = band.size.x * float(s) / float(steps)
		edge.append(Vector2(x, band.end.y + 12.0 * sin(x / 70.0 + float(index) * 1.7)))
	var poly: PackedVector2Array = PackedVector2Array([band.position, Vector2(band.end.x, band.position.y)])
	for s: int in range(steps, -1, -1):
		poly.append(edge[s])
	draw_colored_polygon(poly, _color("GROUND"))
	draw_polyline(edge, _color("GROUND_DARK"), 8.0, true)
	draw_line(band.position, Vector2(band.position.x, edge[0].y), Palette.INK_LINE, 4.0)
	draw_line(Vector2(band.end.x, band.position.y), Vector2(band.end.x, edge[steps].y), Palette.INK_LINE, 4.0)


## Soft light patches, then bushes, round trees and a few flowers, kept clear of the road and
## the levels. The same region always gets the same scenery.
func _scenery(band: Rect2) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9173 + index * 7919
	var keep_clear: PackedVector2Array = layout.centers[index]
	var path: PackedVector2Array = PackedVector2Array()
	for i: int in layout.centers[index].size():
		path.append_array(layout.road_between(layout.first[index] + i - 1))
	var low: float = layout.heads[index].position.y - 10.0
	var light: Color = Color(_color("GROUND_LIGHT"), 0.5)
	for _patch: int in 7:
		var at: Vector2 = Vector2(rng.randf_range(0.0, band.size.x), rng.randf_range(band.position.y + 40.0, low))
		draw_colored_polygon(_ellipse(at, rng.randf_range(90.0, 190.0), rng.randf_range(40.0, 70.0), 20), light)
	var placed: int = 0
	var tries: int = 0
	while placed < SCENERY and tries < SCENERY * 12:
		tries += 1
		var at: Vector2 = Vector2(rng.randf_range(30.0, band.size.x - 30.0), rng.randf_range(band.position.y + 50.0, low - 20.0))
		var kind: int = rng.randi_range(0, 5)
		var room: float = 70.0 if kind >= 4 else 105.0
		if _near(at, keep_clear, MapLayout.NODE_W * 0.5 + room) or _near(at, path, 46.0 + room):
			continue
		placed += 1
		if kind <= 1:
			_tree(at, rng.randf_range(0.8, 1.15))
		elif kind <= 3:
			_bush(at, rng.randf_range(0.8, 1.2))
		else:
			_flower(at, kind == 4)


static func _ellipse(c: Vector2, rx: float, ry: float, n: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return out


static func _near(at: Vector2, points: PackedVector2Array, within: float) -> bool:
	var limit: float = within * within
	for p: Vector2 in points:
		if at.distance_squared_to(p) < limit:
			return true
	return false


func _tree(foot: Vector2, k: float) -> void:
	draw_rect(Rect2(foot + Vector2(-6.0, -34.0) * k, Vector2(12.0, 36.0) * k), Palette.TIMBER)
	var dark: Color = _color("GROUND_DARK").darkened(0.15)
	draw_circle(foot + Vector2(0.0, -62.0) * k, 36.0 * k, Palette.INK_LINE)
	draw_circle(foot + Vector2(0.0, -62.0) * k, 31.0 * k, dark)
	draw_circle(foot + Vector2(-9.0, -72.0) * k, 14.0 * k, _color("GROUND_LIGHT"))


func _bush(foot: Vector2, k: float) -> void:
	for pair: Array in [[-16.0, 0.0, 20.0], [14.0, 2.0, 18.0], [0.0, -10.0, 22.0]]:
		draw_circle(foot + Vector2(float(pair[0]), float(pair[1])) * k, (float(pair[2]) + 4.0) * k, Palette.INK_LINE)
	for pair: Array in [[-16.0, 0.0, 20.0], [14.0, 2.0, 18.0], [0.0, -10.0, 22.0]]:
		draw_circle(foot + Vector2(float(pair[0]), float(pair[1])) * k, float(pair[2]) * k, _color("GROUND_DARK"))


func _flower(at: Vector2, warm: bool) -> void:
	draw_line(at, at + Vector2(0.0, 18.0), _color("GROUND_DARK"), 4.0)
	draw_circle(at, 9.0, Palette.HONEY if warm else Palette.PLASTER)
	draw_circle(at, 3.5, Palette.INK_LINE)


## The road into each level of this region, from the level before it. Solid where the player
## has reached, dashed stepping stones beyond.
func _road() -> void:
	var edge: Color = _color("ROAD_EDGE")
	var fill: Color = _color("ROAD")
	var dot: Color = _color("ROAD_DOT")
	var g0: int = layout.first[index]
	if index == 0 and not reached.is_empty():
		var start: Vector2 = layout.centers[0][0]
		var stub: PackedVector2Array = PackedVector2Array([Vector2(start.x, layout.heads[0].end.y), start])
		draw_polyline(stub, edge, 60.0, true)
		draw_polyline(stub, fill, 44.0, true)
	for i: int in layout.centers[index].size():
		var piece: PackedVector2Array = layout.road_between(g0 + i - 1)
		if piece.is_empty():
			continue
		var done: bool = i < reached.size() and reached[i]
		if done:
			draw_polyline(piece, edge, 60.0, true)
			draw_polyline(piece, fill, 44.0, true)
			for d: PackedVector2Array in _dashes(piece, 6.0, 30.0):
				draw_polyline(d, dot, 6.0, true)
		else:
			for d: PackedVector2Array in _dashes(piece, 30.0, 26.0):
				draw_polyline(d, edge, 40.0, true)
			for d: PackedVector2Array in _dashes(piece, 30.0, 26.0):
				draw_polyline(d, dot, 28.0, true)


## Cuts a polyline into dashes of `on` pixels with `off` pixels between.
static func _dashes(points: PackedVector2Array, on: float, off: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var current: PackedVector2Array = PackedVector2Array()
	var drawing: bool = true
	var left: float = on
	for i: int in range(1, points.size()):
		var a: Vector2 = points[i - 1]
		var b: Vector2 = points[i]
		var length: float = a.distance_to(b)
		var walked: float = 0.0
		if drawing and current.is_empty():
			current.append(a)
		while length - walked > left:
			walked += left
			var cut: Vector2 = a.lerp(b, walked / length)
			if drawing:
				current.append(cut)
				out.append(current)
				current = PackedVector2Array()
				left = off
			else:
				current.append(cut)
				left = on
			drawing = not drawing
		left -= length - walked
		if drawing and current.size() > 0:
			current.append(b)
	if drawing and current.size() > 1:
		out.append(current)
	return out


## The sign at the foot of the region: "Region 3: Willow Fen" and either the stars earned out
## of the total or, for a closed region, a lock and what opens it.
func _sign(head: Rect2) -> void:
	var rect: Rect2 = Rect2(head.position + Vector2(14.0, 0.0), head.size - Vector2(28.0, HEAD_MARGIN))
	draw_style_box(UiKit.box(Palette.PANEL, Palette.PANEL_EDGE, 4, UiTheme.RADIUS, 0), rect)
	var bold: Font = UiTheme.font(UiTheme.WEIGHT_BOLD)
	var plain: Font = UiTheme.font(UiTheme.WEIGHT_REGULAR)
	var left: float = rect.position.x + 28.0
	if not is_open:
		draw_texture_rect(IconTex.make(&"lock", 64), Rect2(left, rect.position.y + rect.size.y * 0.5 - 32.0, 64.0, 64.0), false, Palette.TEXT_SOFT)
		left += 84.0
	var width: float = rect.end.x - left - 24.0
	var title: String = "Region %d: %s" % [index + 1, region_name]
	var title_size: int = _fit(bold, title, width, UiTheme.FONT_BUTTON, 34)
	var top: float = rect.position.y + 16.0
	draw_string(bold, Vector2(left, top + bold.get_ascent(title_size)), title, HORIZONTAL_ALIGNMENT_LEFT, width, title_size, Palette.TEXT_LIGHT)
	var line_top: float = top + bold.get_height(title_size) + 2.0
	var line_size: int
	if is_open:
		var count: String = "%d of %d stars" % [stars_earned, stars_total]
		var full: bool = stars_total > 0 and stars_earned >= stars_total
		StarIcon.paint(self, Vector2(left + 20.0, line_top + plain.get_height(UiTheme.FONT_SMALL) * 0.5), 40.0, stars_earned > 0)
		line_size = UiTheme.FONT_SMALL
		draw_string(plain, Vector2(left + 52.0, line_top + plain.get_ascent(line_size)), count, HORIZONTAL_ALIGNMENT_LEFT, width - 52.0, line_size, Palette.HONEY if full else Palette.TEXT_LIGHT)
	else:
		line_size = _fit(plain, lock_text, width, UiTheme.FONT_SMALL, 26)
		draw_string(plain, Vector2(left, line_top + plain.get_ascent(line_size)), lock_text, HORIZONTAL_ALIGNMENT_LEFT, width, line_size, Palette.TEXT_SOFT)


const HEAD_MARGIN: float = 8.0


## The biggest font size from `most` down to `least` at which the text fits `width`.
static func _fit(font: Font, text: String, width: float, most: int, least: int) -> int:
	var size_now: int = most
	while size_now > least and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size_now).x > width:
		size_now -= 2
	return size_now
