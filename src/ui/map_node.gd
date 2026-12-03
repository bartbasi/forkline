# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapNode
extends TapButton
## One level on the campaign map: a round disc with its number, its three stars under it, and
## a state that never rests on color alone. Cleared: a check badge and a honey ring. Next to
## play: a honey disc, a soft glow and a "Next" tag. Open: a plain cream disc. Locked: a dark
## disc with a lock badge and no stars. A "Saved" tag marks a level with a saved game. A
## diamond marks a Twist the player has earned: hollow until it is cleared, filled after.
## It is a TapButton, so a finger that starts on it still scrolls the map.
##
## It draws itself once and again only when its state changes, never every frame.

enum State { DONE, NEXT, OPEN, LOCKED }
## No Twist, a Twist ready to play, a Twist cleared.
enum Twist { NONE, READY, CLEARED }

var level_id: StringName = &""
var number: String = ""
var state: State = State.LOCKED
var stars: int = 0
var star_bits: int = 0
var twist: Twist = Twist.NONE
var saved: bool = false
## What a screen reader or a test can read: "Level 1-2, The Fork. Cleared, 2 of 3 stars."
var summary: String = ""


func _init(id: StringName = &"", level_number: String = "", level_state: State = State.LOCKED, bits: int = 0, twist_state: Twist = Twist.NONE, has_saved: bool = false) -> void:
	super()
	level_id = id
	number = level_number
	state = level_state
	star_bits = bits
	stars = StarText.count(bits)
	twist = twist_state
	saved = has_saved
	flat = true
	custom_minimum_size = Vector2(MapLayout.NODE_W, MapLayout.NODE_H)
	size = custom_minimum_size
	var none: StyleBoxEmpty = StyleBoxEmpty.new()
	for kind: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(kind, none)


## True when a tap opens the level's card. A locked level answers with a note instead.
func is_open() -> bool:
	return state != State.LOCKED


func _draw() -> void:
	var font: Font = UiTheme.font(UiTheme.WEIGHT_BOLD)
	var middle: Vector2 = Vector2(size.x * 0.5, MapLayout.DISC_TOP + MapLayout.DISC_R)
	var held: bool = get_draw_mode() == BaseButton.DRAW_PRESSED or get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED
	var radius: float = MapLayout.DISC_R * (0.94 if held else 1.0)
	if state == State.NEXT:
		for ring: Array in [[38.0, 0.10], [24.0, 0.17], [11.0, 0.28]]:
			draw_circle(middle, radius + float(ring[0]), Color(Palette.LANTERN, float(ring[1])))
	draw_circle(middle + Vector2(0.0, 8.0), radius, Palette.SHADOW)
	var fill: Color = Palette.CARD
	var edge: Color = Palette.INK_LINE
	var ink: Color = Palette.TEXT_DARK
	match state:
		State.NEXT:
			fill = Palette.HONEY
		State.LOCKED:
			fill = Palette.PANEL
			edge = Palette.PANEL_EDGE
			ink = Palette.TEXT_SOFT
	if held:
		fill = fill.darkened(0.12)
	draw_circle(middle, radius, fill)
	draw_arc(middle, radius, 0.0, TAU, 48, edge, 6.0 if state != State.LOCKED else 4.0, true)
	if state == State.DONE:
		draw_arc(middle, radius - 9.0, 0.0, TAU, 48, Palette.HONEY, 7.0, true)
	var label_size: int = 52
	var label_width: float = font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label_size).x
	while label_width > radius * 1.5 and label_size > 30:
		label_size -= 4
		label_width = font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label_size).x
	var baseline: float = middle.y + (font.get_ascent(label_size) - font.get_descent(label_size)) * 0.5
	draw_string(font, Vector2(middle.x - label_width * 0.5, baseline), number, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label_size, ink)
	_badges(middle)
	if state != State.LOCKED:
		_stars(middle)
	_tag(font, middle)


func _badges(middle: Vector2) -> void:
	var corner: Vector2 = middle + Vector2(1.0, -1.0) * MapLayout.DISC_R * 0.74
	if state == State.DONE:
		draw_circle(corner, 28.0, Palette.HONEY)
		draw_arc(corner, 28.0, 0.0, TAU, 24, Palette.INK_LINE, 4.0, true)
		draw_texture_rect(IconTex.make(&"check", 64), Rect2(corner - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false, Palette.INK_LINE)
	elif state == State.LOCKED:
		draw_circle(corner, 28.0, Palette.PANEL_RAISED)
		draw_arc(corner, 28.0, 0.0, TAU, 24, Palette.PANEL_EDGE, 4.0, true)
		draw_texture_rect(IconTex.make(&"lock", 64), Rect2(corner - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false, Palette.TEXT_LIGHT)
	if twist != Twist.NONE:
		var at: Vector2 = middle + Vector2(-1.0, -1.0) * MapLayout.DISC_R * 0.74
		var diamond: PackedVector2Array = PackedVector2Array([at + Vector2(0.0, -30.0), at + Vector2(30.0, 0.0), at + Vector2(0.0, 30.0), at + Vector2(-30.0, 0.0)])
		draw_colored_polygon(diamond, Palette.LANTERN if twist == Twist.CLEARED else Palette.PANEL)
		var closed: PackedVector2Array = diamond.duplicate()
		closed.append(diamond[0])
		draw_polyline(closed, Palette.INK_LINE if twist == Twist.CLEARED else Palette.LANTERN, 5.0, true)


func _stars(middle: Vector2) -> void:
	var top: float = middle.y + MapLayout.DISC_R + 12.0
	var plaque: Rect2 = Rect2(size.x * 0.5 - 76.0, top, 152.0, 58.0)
	draw_style_box(UiKit.box(Palette.PANEL, Palette.PANEL_EDGE, 3, 22, 0), plaque)
	for i: int in 3:
		StarIcon.paint(self, Vector2(plaque.position.x + 28.0 + float(i) * 48.0, plaque.position.y + 29.0), 40.0, (star_bits >> i) & 1 == 1)


func _tag(font: Font, middle: Vector2) -> void:
	var text: String = "Saved" if saved else ("Next" if state == State.NEXT else "")
	if text.is_empty():
		return
	var tag_size: int = UiTheme.FONT_SMALL
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, tag_size).x
	var box: Rect2 = Rect2(size.x * 0.5 - width * 0.5 - 18.0, 2.0, width + 36.0, 46.0)
	var honey: bool = not saved
	draw_style_box(UiKit.box(Palette.HONEY if honey else Palette.PANEL_RAISED, Palette.INK_LINE if honey else Palette.PANEL_EDGE, 3, 23, 0), box)
	var base: float = box.position.y + box.size.y * 0.5 + (font.get_ascent(tag_size) - font.get_descent(tag_size)) * 0.5
	draw_string(font, Vector2(box.position.x + 18.0, base), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, tag_size, Palette.TEXT_DARK if honey else Palette.TEXT_LIGHT)
	var point: PackedVector2Array = PackedVector2Array([Vector2(middle.x - 12.0, 47.0), Vector2(middle.x + 12.0, 47.0), Vector2(middle.x, 60.0)])
	draw_colored_polygon(point, Palette.HONEY if honey else Palette.PANEL_RAISED)
