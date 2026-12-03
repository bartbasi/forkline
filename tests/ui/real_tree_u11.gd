# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U11: taller maps on screen (docs/ARCHITECTURE.md 15.4). The battle screen on a map of 20
## rows at both Fold5 sizes and on a 20:9 and a 16:9 phone: the cell size, a finger drag that
## scrolls and follows the finger, a tap that still builds, a gate drag that stays a gate drag,
## the dock (the preview folded, the hint at the top of the dock), a fold mid wave that pauses
## and keeps the rows, and a map of 13 rows or fewer that never scrolls and looks as before.
## The test runner has no scene tree, so tests/ui/test_u11_real_tree.gd starts this script in
## a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u11.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const COVER: Vector2 = Vector2(1080.0, 2767.0)
const COVER_SAFE: Rect2 = Rect2(0.0, 96.0, 1080.0, 2500.0)
const INNER: Vector2 = Vector2(1998.0, 2400.0)
const INNER_SAFE: Rect2 = Rect2(0.0, 0.0, 1998.0, 2250.0)
const P20_9: Vector2 = Vector2(1080.0, 2400.0)
const P20_9_SAFE: Rect2 = Rect2(0.0, 85.0, 1080.0, 2251.0)
const P16_9: Vector2 = Vector2(1080.0, 1920.0)
const P16_9_SAFE: Rect2 = Rect2(0.0, 60.0, 1080.0, 1796.0)
## Logical px per dp on each screen (docs/ARCHITECTURE.md 7.4).
const PX_PER_DP: Dictionary = {"cover": 3.14, "inner": 2.89, "20:9": 2.63, "16:9": 3.28}
const WATCHDOG_SECONDS: float = 600.0
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")

var failures: int = 0
var checks: int = 0


func _initialize() -> void:
	create_timer(WATCHDOG_SECONDS).timeout.connect(func() -> void:
		print("FAIL watchdog: the checks did not finish")
		quit(2))
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL %s" % message)


func _frames(count: int = 3) -> void:
	for i: int in count:
		await process_frame


func _run() -> void:
	await _cell_sizes()
	await _scrolling()
	await _taps_and_gates()
	await _dock()
	await _every_row()
	await _fold()
	await _short_maps()
	await _hint()
	await _sheet()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## A screen in its own viewport. Returns [viewport, screen].
func _screen(size: Vector2, safe: Rect2, b: Battle, keep_hint: bool = false) -> Array:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog))
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _frames(6)
	if not keep_hint:
		screen.hint_banner.dismiss()
	await _frames(6)
	return [vp, screen]


func _free(made: Array) -> void:
	(made[0] as SubViewport).queue_free()
	await _frames(2)


func _press(vp: SubViewport, at: Vector2, down: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = at
	event.global_position = at
	vp.push_input(event)


func _move(vp: SubViewport, at: Vector2) -> void:
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	vp.push_input(motion)


## A finger down at `from`, moved to `to` in steps, and lifted there.
func _drag(vp: SubViewport, from: Vector2, to: Vector2, lift: bool = true) -> void:
	_press(vp, from, true)
	for i: int in 6:
		_move(vp, from.lerp(to, float(i + 1) / 6.0))
	if lift:
		_press(vp, to, false)


func _tap(vp: SubViewport, at: Vector2) -> void:
	_press(vp, at, true)
	_press(vp, at, false)


func _cell_center(screen: BattleScreen, cell: Vector2i) -> Vector2:
	return screen.map_view.get_global_transform() * ((Vector2(cell) + Vector2(0.5, 0.5)) * MapView.CELL)


func _cell_px(screen: BattleScreen) -> float:
	return screen.map_view.get_global_transform().get_scale().x * MapView.CELL


## The map's rect on screen, as drawn now.
func _map_rect(screen: BattleScreen) -> Rect2:
	return Rect2(screen.map_view.get_global_transform().origin, Vector2(float(Sim.MAP_COLUMNS), float(screen.battle.level.rows)) * _cell_px(screen))


# Cell sizes (15.4's table).

const SCREENS: Array = [
	["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE],
	["20:9", P20_9, P20_9_SAFE], ["16:9", P16_9, P16_9_SAFE],
]


func _cell_sizes() -> void:
	for entry: Array in SCREENS:
		var label: String = entry[0]
		var made: Array = await _screen(entry[1], entry[2], Tall.battle(20))
		var screen: BattleScreen = made[1]
		var cell: float = _cell_px(screen)
		var dp: float = cell / float(PX_PER_DP[label])
		print("%s: 20 rows, cell %.1f px, %.1f dp, slot %s, scrolls up to %.0f px" % [label, cell, dp, screen.map_area.size, screen.scroll_max_px()])
		# The width allows 154 px on a 1080 wide window and 160 where the slot is wider.
		check(cell >= 154.0, "%s: the cell is %.1f px, at least 154" % [label, cell])
		if label == "16:9":
			# 7 columns of 160 px do not fit 1080: 154 px is 47 dp, and 15.4's 160 px cannot be met.
			check(absf(cell - 1080.0 / 7.0) < 0.5, "16:9: the width gives %.1f px" % cell)
		else:
			check(dp >= 48.0, "%s: the cell is %.1f dp, at least 48" % [label, dp])
		if label == "inner":
			check(cell >= Layout.MIN_TOUCH, "inner: the cell is %.1f px, at least 160" % cell)
		check(screen.map_is_tall(), "%s: a 20 row map is tall" % label)
		check(screen.scroll_max_px() > 0.0, "%s: it scrolls" % label)
		check(screen.map_area.clip_contents, "%s: the map area clips" % label)
		check(screen.top_row() == 0 and screen.scroll_px() == 0.0, "%s: it opens with row 0 at the top" % label)
		var area: Rect2 = screen.map_area.get_global_rect()
		check(absf(_map_rect(screen).position.y - area.position.y) < 0.5, "%s: row 0 is at the top of the slot" % label)
		check(absf(_map_rect(screen).size.x - 7.0 * cell) < 0.5 and _map_rect(screen).position.x >= area.position.x - 0.5 and _map_rect(screen).end.x <= area.end.x + 0.5, "%s: all 7 columns are in the slot" % label)
		await _free(made)


# A drag scrolls and follows the finger.

func _scrolling() -> void:
	for entry: Array in [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE]]:
		var label: String = entry[0]
		var made: Array = await _screen(entry[1], entry[2], Tall.battle(20))
		var vp: SubViewport = made[0]
		var screen: BattleScreen = made[1]
		var area: Rect2 = screen.map_area.get_global_rect()
		var x: float = area.position.x + 40.0
		var y: float = area.position.y + 900.0
		_drag(vp, Vector2(x, y), Vector2(x, y - 300.0))
		await _frames(2)
		check(absf(screen.scroll_px() - 300.0) < 1.0, "%s: a finger going up 300 px scrolls 300 px (%.1f)" % [label, screen.scroll_px()])
		check(absf(_map_rect(screen).position.y - (area.position.y - 300.0)) < 1.0, "%s: the map moved with the finger" % label)
		# Follows the finger while it is still down, there and back.
		_drag(vp, Vector2(x, y), Vector2(x, y - 100.0), false)
		check(absf(screen.scroll_px() - 400.0) < 1.0, "%s: it follows a finger that is still down (%.1f)" % [label, screen.scroll_px()])
		_move(vp, Vector2(x, y + 50.0))
		check(absf(screen.scroll_px() - 250.0) < 1.0, "%s: and back down (%.1f)" % [label, screen.scroll_px()])
		_press(vp, Vector2(x, y + 50.0), false)
		var at_lift: float = screen.scroll_px()
		await _frames(10)
		check(screen.scroll_px() == at_lift, "%s: no fling, the map stays where the finger lifted" % label)
		check(screen.context_panel() == null, "%s: a drag opens nothing" % label)
		# Clamps.
		_drag(vp, Vector2(x, y), Vector2(x, y - 2000.0))
		_drag(vp, Vector2(x, y), Vector2(x, y - 2000.0))
		check(absf(screen.scroll_px() - screen.scroll_max_px()) < 0.5, "%s: it stops at the end (%.1f of %.1f)" % [label, screen.scroll_px(), screen.scroll_max_px()])
		var bottom_room: float = BattleScreen.STRIP_ROOM if label == "cover" else 0.0
		check(absf(_map_rect(screen).end.y - (area.end.y - bottom_room)) < 1.0, "%s: the last row ends %.0f px above the slot's bottom (%.1f)" % [label, bottom_room, area.end.y - _map_rect(screen).end.y])
		_drag(vp, Vector2(x, y), Vector2(x, y + 5000.0))
		check(screen.scroll_px() == 0.0, "%s: it stops at the top" % label)
		# Sideways does not scroll.
		_drag(vp, Vector2(x, y), Vector2(x + 300.0, y))
		check(screen.scroll_px() == 0.0, "%s: no sideways scroll" % label)
		# A drag works with the pause strip up and while a wave runs.
		screen.freeze()
		await _frames(2)
		_drag(vp, Vector2(x, y), Vector2(x, y - 200.0))
		check(absf(screen.scroll_px() - 200.0) < 1.0, "%s: it scrolls while paused" % label)
		screen.resume()
		await _free(made)


# A tap builds, a drag from a socket stays a gate drag.

func _taps_and_gates() -> void:
	for entry: Array in [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE]]:
		var label: String = entry[0]
		var b: Battle = Tall.battle(20)
		var made: Array = await _screen(entry[1], entry[2], b)
		var vp: SubViewport = made[0]
		var screen: BattleScreen = made[1]
		var spot: Vector2i = Vector2i(1, 4)
		_tap(vp, _cell_center(screen, spot))
		check(screen.context_panel() == screen.build_panel and screen.selected_cell() == spot, "%s: a tap on a spot builds there (%s)" % [label, screen.selected_cell()])
		screen.close_context()
		# A tap after a scroll lands on the cell under the finger.
		screen.scroll_to_px(_cell_px(screen) * 3.0)
		await _frames(2)
		var later: Vector2i = Vector2i(2, 6)
		_tap(vp, _cell_center(screen, later))
		check(screen.context_panel() == null, "%s: row 6 col 2 is scenery, a tap shows nothing" % label)
		_tap(vp, _cell_center(screen, Vector2i(2, 11)))
		check(screen.context_panel() == screen.build_panel and screen.selected_cell() == Vector2i(2, 11), "%s: after a scroll a tap hits the cell it shows (%s)" % [label, screen.selected_cell()])
		screen.close_context()
		# The socket in view: scroll first, then tap or drag.
		var socket: Vector2i = b.level.sockets[0]
		screen.scroll_to_px(screen.scroll_max_px())
		await _frames(2)
		var before: float = screen.scroll_px()
		var at: Vector2 = _cell_center(screen, socket)
		check(screen.map_area.get_global_rect().has_point(at), "%s: the socket %s is in view at %s" % [label, socket, at])
		_drag(vp, at, at + Vector2(0.0, -400.0), false)
		check(screen.is_dragging(), "%s: a drag from a socket is a gate drag" % label)
		check(screen.scroll_px() == before, "%s: it did not scroll the map (%.1f)" % [label, screen.scroll_px()])
		# The gate floats 0.8 cells above the finger: the finger under the socket carries it onto it.
		var under: Vector2 = at + Vector2(0.0, 0.8 * _cell_px(screen))
		_move(vp, under)
		check(screen.drag_target() == socket, "%s: dropping back over the socket targets it" % label)
		_press(vp, under, false)
		check(not screen.is_dragging() and b.gates.size() == 1 and b.gates[0].cell == socket, "%s: the gate went onto the socket" % label)
		await _frames(2)
		check(screen.scroll_px() == before, "%s: and the map stayed" % label)
		# Lifting that gate again is a gate drag too.
		_drag(vp, at, at + Vector2(0.0, 300.0), false)
		check(screen.is_dragging(), "%s: a drag from a placed gate lifts it" % label)
		_press(vp, at + Vector2(0.0, 300.0), false)
		check(screen.scroll_px() == before, "%s: without scrolling" % label)
		# A tap on the socket places or takes back a gate as before.
		await _frames(2)
		var had: int = b.gates.size()
		_tap(vp, at)
		check(b.gates.size() != had, "%s: a tap on a socket still places or lifts a gate" % label)
		# A gate goes only onto a socket in view.
		screen.cancel_drag()
		var b2: Battle = Tall.battle(20)
		var made2: Array = await _screen(entry[1], entry[2], b2)
		var screen2: BattleScreen = made2[1]
		var far: Vector2i = b2.level.sockets[0]
		var center: Vector2 = _cell_center(screen2, far)
		screen2.begin_drag(Vector2i(-1, -1), center)
		screen2.move_drag(center + Vector2(0.0, 0.8 * _cell_px(screen2)))
		var inside: bool = screen2.map_area.get_global_rect().has_point(center)
		check(inside == (screen2.drag_target() == far), "%s: the socket at %s (in view: %s) is targeted only when in view (target %s)" % [label, center, inside, screen2.drag_target()])
		screen2.cancel_drag()
		screen2.scroll_to_px(screen2.scroll_max_px())
		await _frames(2)
		var center2: Vector2 = _cell_center(screen2, far)
		screen2.begin_drag(Vector2i(-1, -1), center2)
		screen2.move_drag(center2 + Vector2(0.0, 0.8 * _cell_px(screen2)))
		check(screen2.drag_target() == far, "%s: scrolled into view, the socket is targeted" % label)
		screen2.cancel_drag()
		await _free(made2)
		await _free(made)


# The dock on a map that scrolls.

func _dock() -> void:
	var made: Array = await _screen(COVER, COVER_SAFE, Tall.battle(20, {"hint": {"text": "Build near the road.", "cell": [1, 2]}}), true)
	var screen: BattleScreen = made[1]
	var b: Battle = screen.battle
	check(not screen.preview.expanded, "tall: a build phase starts with the preview folded")
	check(screen.preview.strip != null, "tall: the folded preview shows its strip")
	check(screen.hint_banner.visible, "tall: the hint shows at the level's first start")
	check(screen.hint_banner.get_parent() == screen._dock, "tall: the hint is in the dock")
	var strip: Rect2 = screen.preview.get_global_rect()
	var hint: Rect2 = screen.hint_banner.get_global_rect()
	check(hint.end.y <= strip.position.y + 0.5, "tall: the hint sits at the top of the dock, above the strip (%s, %s)" % [hint, strip])
	check(strip.size.y + BattleScreen.GAP <= BattleScreen.STRIP_ROOM + 0.5, "the folded strip (%.0f px) and its gap fit the room the scroll keeps (%.0f)" % [strip.size.y, BattleScreen.STRIP_ROOM])
	# At both ends of the scroll.
	for end: int in 2:
		screen.scroll_to_px(0.0 if end == 0 else screen.scroll_max_px())
		await _frames(4)
		var where: String = "tall, scroll %s" % ("top" if end == 0 else "bottom")
		check(screen.hint_banner.get_parent() == screen._dock, "%s: the hint stays in the dock" % where)
		for part: Control in [screen.hint_banner, screen.preview, screen.hud.feedback_box, screen.pause_strip]:
			if part.is_visible_in_tree():
				var r: Rect2 = part.get_global_rect()
				check(r.position.y >= screen.hud.get_global_rect().end.y - 1.0 and r.end.y <= COVER_SAFE.end.y + 1.0, "%s: the dock stays between the HUD and the safe area" % where)
		var map_rect: Rect2 = _map_rect(screen)
		check(map_rect.position.y <= screen.map_area.get_global_rect().position.y + 0.5, "%s: the map never starts below its slot" % where)
		if end == 1:
			check(map_rect.end.y <= screen.preview.get_global_rect().position.y + 1.0, "%s: the last row is above the strip (%.1f, %.1f)" % [where, map_rect.end.y, screen.preview.get_global_rect().position.y])
	# The hint closes on a tap and the map does not move.
	var before: float = screen.scroll_px()
	screen.hint_banner.tap()
	await _frames(3)
	check(not screen.hint_banner.visible and screen.scroll_px() == before, "tall: closing the hint moves nothing")
	# A tap opens the preview over the map, and it stays open.
	screen.preview.toggle()
	await _frames(8)
	check(screen.preview.expanded, "tall: a tap opens the preview over the map and it stays open")
	check(screen.scroll_px() == before and absf(_map_rect(screen).position.y - (screen.map_area.get_global_rect().position.y - before)) < 1.0, "tall: opening it does not move the map")
	# A wave starts: the strip, and the next build phase starts folded again.
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	check(b.phase == Battle.Phase.WAVE and not screen.preview.expanded, "tall: during a wave the preview is folded")
	check(screen.scroll_px() == before, "tall: a wave starting does not move the map")
	var guard: int = 0
	while b.phase == Battle.Phase.WAVE and guard < 40000:
		b.lives = 99
		b.step()
		guard += 1
	await _frames(6)
	check(b.phase == Battle.Phase.BUILD, "tall: the wave ended")
	check(not screen.preview.expanded, "tall: the next build phase starts folded again")
	check(screen.scroll_px() == before, "tall: and the view stayed where the player left it")
	await _free(made)
	# On the inner screen the preview is the side column's and stays open in a build phase.
	var inner: Array = await _screen(INNER, INNER_SAFE, Tall.battle(20))
	check(inner[1].preview.expanded, "tall, landscape: the preview is open in a build phase")
	await _free(inner)


# Every row can be scrolled fully into view between the HUD and the strip.

func _every_row() -> void:
	for entry: Array in SCREENS:
		var label: String = entry[0]
		var made: Array = await _screen(entry[1], entry[2], Tall.battle(20))
		var screen: BattleScreen = made[1]
		var landscape: bool = screen.landscape
		var bad: int = 0
		for row: int in 20:
			screen.scroll_to_px(0.0)
			screen._scroll.reveal_row(row)
			screen.scroll_to_px(screen.scroll_px())
			await process_frame
			var rect: Rect2 = Rect2(screen.map_view.get_global_transform() * (Vector2(0.0, float(row)) * MapView.CELL), Vector2(7.0 * _cell_px(screen), _cell_px(screen)))
			var top: float = screen.hud.get_global_rect().end.y if not landscape else screen.map_area.get_global_rect().position.y
			var bottom: float = screen.preview.get_global_rect().position.y if not landscape else screen.map_area.get_global_rect().end.y
			if rect.position.y < top - 1.0 or rect.end.y > bottom + 1.0:
				bad += 1
				print("row %d on %s: %s is outside %s to %s" % [row, label, rect, top, bottom])
		check(bad == 0, "%s: every row scrolls fully into view between the HUD and the strip (%d did not)" % [label, bad])
		await _free(made)


# Folding mid wave.

func _fold() -> void:
	var b: Battle = Tall.battle(20)
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.scroll_to_px(_cell_px(screen) * 6.5)
	await _frames(2)
	var rows_before: float = screen._scroll.offset_rows
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	check(b.phase == Battle.Phase.WAVE and not screen.is_paused(), "fold: a wave is running")
	var lives: int = b.lives
	var tick: int = b.tick
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.landscape, "fold: the inner screen is landscape")
	check(screen.pause_menu_open() and screen.is_paused(), "fold: the fold paused the game on the Pause menu")
	check(absf(screen._scroll.offset_rows - rows_before) < 0.001, "fold: the same rows are in view (%.3f rows, was %.3f)" % [screen._scroll.offset_rows, rows_before])
	check(screen.top_row() == 6, "fold: row 6 is still the top row (%d)" % screen.top_row())
	check(absf(_map_rect(screen).position.y - (screen.map_area.get_global_rect().position.y - screen._scroll.offset_rows * _cell_px(screen))) < 1.0, "fold: the map is drawn at those rows")
	check(b.tick == tick and b.lives == lives and b.phase == Battle.Phase.WAVE, "fold: the battle kept its state")
	check(screen.map_area.clip_contents, "fold: still clipped")
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(8)
	check(not screen.landscape and absf(screen._scroll.offset_rows - rows_before) < 0.001, "unfold: and back, the same rows (%.3f)" % screen._scroll.offset_rows)
	check(screen.scroll_px() <= screen.scroll_max_px() + 0.5, "unfold: inside the range")
	# A fold at the very bottom clamps into the new range and keeps the end in view.
	screen.scroll_to_px(screen.scroll_max_px())
	await _frames(2)
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.scroll_px() <= screen.scroll_max_px() + 0.5, "fold at the bottom: clamped into the new range (%.1f of %.1f)" % [screen.scroll_px(), screen.scroll_max_px()])
	check(_map_rect(screen).end.y >= screen.map_area.get_global_rect().end.y - 1.0, "fold at the bottom: the map still fills the slot")
	await _free(made)


# A map of 13 rows or fewer never scrolls and looks as today.

func _short_maps() -> void:
	for rows: int in [12, 13]:
		for entry: Array in [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE]]:
			var label: String = "%d rows, %s" % [rows, entry[0]]
			var made: Array = await _screen(entry[1], entry[2], Tall.battle(rows))
			var vp: SubViewport = made[0]
			var screen: BattleScreen = made[1]
			var area: Vector2 = screen.map_area.size
			var k: float = minf(area.x / (7.0 * MapView.CELL), area.y / (float(rows) * MapView.CELL))
			check(absf(screen.map_view.scale.x - k) < 0.0001, "%s: the map is fitted whole as before (scale %.4f, was %.4f)" % [label, screen.map_view.scale.x, k])
			var fitted: Vector2 = Vector2(7.0, float(rows)) * MapView.CELL * k
			var top: float = (area.y - fitted.y) * 0.5 if screen.landscape else 0.0
			check(screen.map_view.position.distance_to(Vector2((area.x - fitted.x) * 0.5, top)) < 0.01, "%s: the map is where it was (%s)" % [label, screen.map_view.position])
			check(not screen.map_is_tall() and screen.scroll_max_px() == 0.0, "%s: it has no scroll range" % label)
			check(not screen.map_area.clip_contents, "%s: the map area does not clip" % label)
			var place: Vector2 = screen.map_view.position
			var rect: Rect2 = screen.map_area.get_global_rect()
			_drag(vp, rect.position + Vector2(40.0, 900.0), rect.position + Vector2(40.0, 400.0))
			await _frames(2)
			check(screen.scroll_px() == 0.0 and screen.map_view.position.is_equal_approx(place), "%s: a drag does not move it" % label)
			check(screen.context_panel() == null, "%s: and a drag is not a tap" % label)
			_tap(vp, _cell_center(screen, Vector2i(1, 0)))
			check(screen.context_panel() == screen.build_panel, "%s: a tap still builds" % label)
			screen.close_context()
			if not screen.landscape:
				var strip_ok: bool = screen.preview.expanded or screen.preview.strip != null
				check(strip_ok, "%s: the preview is open or folded to its strip, by the room, as before" % label)
			await _free(made)
	# 14 rows is the first that scrolls.
	var made14: Array = await _screen(COVER, COVER_SAFE, Tall.battle(14))
	check(made14[1].map_is_tall() and made14[1].scroll_max_px() > 0.0, "14 rows: scrolls")
	check(not made14[1].preview.expanded, "14 rows: the preview starts folded")
	await _free(made14)


# The hint's cell is scrolled into view at the first start only.

func _hint() -> void:
	var data: Dictionary = {"hint": {"text": "Build at the far corner.", "cell": [5, 18]}}
	var made: Array = await _screen(COVER, COVER_SAFE, Tall.battle(20, data), true)
	var screen: BattleScreen = made[1]
	await _frames(20)
	var cell: Vector2i = Vector2i(5, 18)
	var rect: Rect2 = Rect2(screen.map_view.get_global_transform() * (Vector2(cell) * MapView.CELL), Vector2(_cell_px(screen), _cell_px(screen)))
	check(screen.hint_banner.visible, "hint: it shows")
	check(screen.scroll_px() > 0.0, "hint: the map scrolled to the hint's cell (%.1f)" % screen.scroll_px())
	check(rect.end.y <= screen.preview.get_global_rect().position.y + 1.0 and rect.position.y >= screen.map_area.get_global_rect().position.y - 1.0, "hint: the cell %s is in view (%s)" % [cell, rect])
	# The player scrolls away: it stays away.
	screen.scroll_to_px(0.0)
	await _frames(20)
	check(screen.scroll_px() == 0.0, "hint: the view is the player's after that")
	await _free(made)
	# No hint, no scroll; a level that was played before shows no hint.
	var plain: Array = await _screen(COVER, COVER_SAFE, Tall.battle(20))
	check(plain[1].scroll_px() == 0.0 and plain[1].top_row() == 0, "no hint: row 0 at the top")
	await _free(plain)


# The sheet pan adds to the scroll and goes back.

func _sheet() -> void:
	var made: Array = await _screen(COVER, COVER_SAFE, Tall.battle(20))
	var screen: BattleScreen = made[1]
	screen.scroll_to_px(_cell_px(screen) * 4.0)
	await _frames(2)
	var scroll: float = screen.scroll_px()
	var base: float = screen._map_base.y
	var spot: Vector2i = Vector2i(0, 10)
	check(screen.battle.level.kind_at(spot) == LevelData.Kind.SPOT, "the fixture has a spot at %s" % spot)
	screen.show_build(spot)
	for i: int in 30:
		screen.frame(0.5)
		await process_frame
	var cell_bottom: float = _cell_center(screen, spot).y + _cell_px(screen) * 0.5
	var sheet_top: float = screen._sheet_scroll.global_position.y
	check(cell_bottom <= sheet_top + 1.0, "sheet: the selected cell is above the sheet (%.1f, %.1f)" % [cell_bottom, sheet_top])
	check(screen.scroll_px() == scroll, "sheet: the scroll itself did not change")
	screen.close_context()
	for i: int in 30:
		screen.frame(0.5)
		await process_frame
	check(absf(screen.map_view.position.y - (base - scroll)) < 0.5, "sheet: closed, the map goes back to where it was (%.1f, %.1f)" % [screen.map_view.position.y, base - scroll])
	await _free(made)
