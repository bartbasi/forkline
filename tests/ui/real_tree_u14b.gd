# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U14b checks that need a running scene tree: the map editor and its sheets at the Fold5 cover,
## the inner screen and an ordinary 1080 x 2400 phone, on maps of 8, 10 and 13 rows. Every button is a
## touch target of at least 48 dp and inside the safe area, every paintable tile is on screen, clear of
## the dock and reachable by a real finger, the tabs scroll to their end, the sheets fit, and a fold in
## the middle of an edit keeps the work. The test runner has no tree, so tests/ui/test_u14b_real_tree.gd
## starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u14b.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
]
const ROW_COUNTS: Array[int] = [8, 10, 13]
const WATCHDOG_SECONDS: float = 400.0
const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "u14b_real"

var failures: int = 0
var checks: int = 0
var game: GameData
var progress: Progress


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
	game = Fx.BattleFixtures.game()
	progress = Progress.new()
	for id: StringName in game.levels:
		progress.record_level(id, 7)
	for entry: Array in SIZES:
		for rows: int in ROW_COUNTS:
			await _at(entry[0] as Vector2, entry[1] as Rect2, "%s %d rows" % [entry[2], rows], rows)
		await _tabs(entry[0] as Vector2, entry[1] as Rect2, entry[2] as String)
		await _sheets(entry[0] as Vector2, entry[1] as Rect2, entry[2] as String)
	await _fold()
	Fx.remove_all()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _viewport(size: Vector2) -> SubViewport:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	return vp


## An editor on a map of `rows` rows. The map is written to a folder of this process.
func make_editor(rows: int, name: String = "Real tree") -> MapEditor:
	var store: SaveStore = SaveStore.new(Fx.dir(TAG))
	var map: CustomMap = CustomMap.from_level(game.levels[&"r1_l2"], name)
	if rows != map.grid.size():
		map.grid = MapPaint.with_rows(map.grid, rows)
	map.id = &""
	store.save_map(map)
	return MapEditor.new(map, game, progress, store)


func _hosted(vp: SubViewport, screen: Control, size: Vector2, safe: Rect2) -> void:
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	holder.add_child(screen)
	screen.call("apply_layout", size, safe)
	await _frames(5)


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.end.x <= safe.end.x + 0.5 \
		and rect.position.y >= safe.position.y - 0.5 and rect.end.y <= safe.end.y + 0.5


func _cell_rect(editor: MapEditor, at: Vector2i) -> Rect2:
	var canvas: MapCanvas = editor.canvas
	var centre: Vector2 = canvas.get_global_transform() * canvas.center_of(at)
	return Rect2(centre - Vector2(canvas.cell, canvas.cell) * 0.5, Vector2(canvas.cell, canvas.cell))


## Every visible button: at least 48 dp each way, and inside the safe area (or the scroller it is in).
func _buttons(screen: Control, size: Vector2, safe: Rect2, label: String) -> void:
	for node: Node in screen.find_children("*", "BaseButton", true, false):
		var button: BaseButton = node as BaseButton
		if not button.is_visible_in_tree():
			continue
		var rect: Rect2 = button.get_global_rect()
		check(rect.size.x >= Layout.MIN_TOUCH - 0.5 and rect.size.y >= Layout.MIN_TOUCH - 0.5, "%s: '%s' is at least 48 dp (%s)" % [label, button.accessibility_name, rect.size])
		var scroller: Node = button.get_parent()
		var scrolled: bool = false
		while scroller != null and scroller != screen:
			if scroller is ScrollContainer:
				scrolled = true
				break
			scroller = scroller.get_parent()
		if scrolled:
			var view: Rect2 = (scroller as ScrollContainer).get_global_rect()
			check(rect.position.x >= view.position.x - 0.5 and rect.end.x <= view.end.x + 0.5, "%s: '%s' stays inside its column (%s in %s)" % [label, button.accessibility_name, rect, view])
		else:
			check(_inside(rect, safe), "%s: '%s' is inside the safe area (%s)" % [label, button.accessibility_name, rect])
	for node: Node in screen.find_children("*", "Label", true, false):
		var text: Label = node as Label
		if text.is_visible_in_tree() and text.get_parent() != null:
			var rect: Rect2 = text.get_global_rect()
			check(rect.position.x >= -0.5 and rect.end.x <= size.x + 0.5, "%s: text '%s' is on screen" % [label, text.text.left(24)])


func _at(size: Vector2, safe: Rect2, label: String, rows: int) -> void:
	var vp: SubViewport = _viewport(size)
	var editor: MapEditor = make_editor(rows)
	await _hosted(vp, editor, size, safe)
	await _frames(2)
	_buttons(editor, size, safe, label)
	var dock: Rect2 = (editor.get("_dock_panel") as Control).get_global_rect()
	var top: Rect2 = (editor.get("_top") as Control).get_global_rect()
	var side: Rect2 = (editor.get("_side") as Control).get_global_rect()
	check(_inside(dock, safe) or editor.landscape, "%s: the dock is inside the safe area (%s)" % [label, dock])
	check(_inside(top, safe) or editor.landscape, "%s: the top bar is inside the safe area (%s)" % [label, top])
	for bar_button: TapButton in [editor.done_button, editor.undo_button]:
		var rect: Rect2 = bar_button.get_global_rect()
		var gap: float = 8.0 if editor.landscape else MapEditor.EDGE
		check(rect.position.x - safe.position.x >= gap - 0.5 and safe.end.x - rect.end.x >= gap - 0.5, "%s: '%s' keeps %d px from the side edges (%s)" % [label, bar_button.text, int(gap), rect])
		check(rect.position.y - safe.position.y >= MapEditor.TOP_INSET - 0.5, "%s: '%s' keeps clear of the top edge (%s)" % [label, bar_button.text, rect])
	var painted: int = rows - 1 if rows == CustomMap.ROWS_MAX else rows
	# A 13 row map on a 1080 x 2400 phone, with the ten tools, gets 117 px tiles.
	var wanted: float = 112.0 if rows == CustomMap.ROWS_MAX and size.y < 2500.0 else 128.0
	check(editor.canvas.cell >= wanted - 0.5, "%s: tiles are at least %d px (%s)" % [label, int(wanted), editor.canvas.cell])
	for y: int in painted:
		for x: int in Sim.MAP_COLUMNS:
			var rect: Rect2 = _cell_rect(editor, Vector2i(x, y))
			if not _inside(rect, safe):
				check(false, "%s: tile %d,%d is inside the safe area (%s)" % [label, x, y, rect])
			if editor.landscape:
				check(not rect.intersects(side), "%s: tile %d,%d is clear of the side column" % [label, x, y])
			else:
				check(not rect.intersects(dock) and not rect.intersects(top), "%s: tile %d,%d is clear of the dock and the top bar (%s)" % [label, x, y, rect])
	# A finger on the four corners of the paintable map, and a swipe across it.
	editor.pick_tool(MapPaint.Tool.SPOT)
	var corners: Array[Vector2i] = [Vector2i(0, 0), Vector2i(6, 0), Vector2i(0, painted - 1), Vector2i(6, painted - 1)]
	for cell: Vector2i in corners:
		var at: Vector2 = _cell_rect(editor, cell).get_center()
		_down(vp, at)
		_up(vp, at)
		await _frames(1)
		var ch: String = MapPaint.char_at(editor.map.grid, cell)
		check(ch == "o" or ch != ".", "%s: a tap on tile %s paints it (%s)" % [label, cell, ch])
	editor.pick_tool(MapPaint.Tool.ERASE)
	var from: Vector2 = _cell_rect(editor, Vector2i(0, painted / 2)).get_center()
	var to: Vector2 = _cell_rect(editor, Vector2i(6, painted / 2)).get_center()
	_swipe(vp, from, to - from)
	await _frames(2)
	for x: int in Sim.MAP_COLUMNS:
		check(MapPaint.char_at(editor.map.grid, Vector2i(x, painted / 2)) == ".", "%s: a swipe erased tile %d of the middle row" % [label, x])
	var count: int = editor.undo_count()
	editor.pick_tool(MapPaint.Tool.ROAD)
	_swipe(vp, from, to - from)
	await _frames(2)
	check(editor.undo_count() == count + 1, "%s: a swipe is one change (%d to %d)" % [label, count, editor.undo_count()])
	var laid: int = 0
	for x: int in Sim.MAP_COLUMNS:
		if MapPaint.char_at(editor.map.grid, Vector2i(x, painted / 2)) == "#":
			laid += 1
	check(laid == Sim.MAP_COLUMNS, "%s: a swipe lays the whole road (%d of 7)" % [label, laid])
	# The bottom row of a 13 row map takes no road.
	if rows == CustomMap.ROWS_MAX:
		var before: String = editor.map.grid[12]
		var at: Vector2 = _cell_rect(editor, Vector2i(3, 12)).get_center()
		_down(vp, at)
		_up(vp, at)
		await _frames(1)
		check(editor.map.grid[12] == before, "%s: the empty bottom row stays empty" % label)
	vp.queue_free()
	await _frames(1)


func _tabs(size: Vector2, safe: Rect2, label: String) -> void:
	var vp: SubViewport = _viewport(size)
	var editor: MapEditor = make_editor(10)
	await _hosted(vp, editor, size, safe)
	while editor.map.waves.size() < 25:
		editor.add_wave()
	await _frames(2)
	for tab: int in [MapEditor.Tab.WAVES, MapEditor.Tab.SETUP]:
		editor.show_tab(tab)
		await _frames(3)
		var name: String = "%s %s tab" % [label, MapEditor.TAB_NAMES[tab]]
		_buttons(editor, size, safe, name)
		var view: Rect2 = editor.scroll.get_global_rect()
		for row: TapRow in editor.waves_tab.rows:
			check(row.size.y < 360.0 or tab != MapEditor.Tab.WAVES, "%s: a wave row is a few lines, not a column of letters (%s)" % [name, row.size])
		check(view.size.x > 0.0 and view.size.y > 0.0, "%s: the page has room" % name)
		check(view.position.y >= safe.position.y - 0.5 and view.end.y <= safe.end.y + 0.5, "%s: the page is inside the safe area (%s)" % [name, view])
		for node: Node in editor.scroll.find_children("*", "Control", true, false):
			var control: Control = node as Control
			if control is ScrollBar or control is BaseButton:
				continue
			check(control.mouse_filter != Control.MOUSE_FILTER_STOP, "%s: %s stops a drag" % [name, control.get_class()])
		var bar: VScrollBar = editor.scroll.get_v_scroll_bar()
		var most: float = bar.max_value - bar.page
		if most > 50.0:
			var buttons: Array[BaseButton] = []
			for node: Node in editor.scroll.find_children("*", "BaseButton", true, false):
				if (node as BaseButton).is_visible_in_tree() and view.encloses((node as BaseButton).get_global_rect()):
					buttons.append(node as BaseButton)
			if not buttons.is_empty():
				var start: Vector2 = buttons[0].get_global_rect().get_center()
				var was: int = editor.scroll.scroll_vertical
				_swipe(vp, start, Vector2(0.0, -300.0))
				await _frames(3)
				check(editor.scroll.scroll_vertical > was, "%s: a finger on a button scrolls the page (%d)" % [name, editor.scroll.scroll_vertical])
			editor.scroll.scroll_vertical = int(most)
			await _frames(2)
			var end: float = editor.scroll.get_child(0).get_global_rect().end.y
			check(end <= view.end.y + 40.0, "%s: the end of the page can be reached (%s in %s)" % [name, end, view])
			editor.scroll.scroll_vertical = 0
			await _frames(1)
	vp.queue_free()
	await _frames(1)


func _sheet(sheet: EditSheet, size: Vector2, safe: Rect2, label: String) -> void:
	var vp: SubViewport = _viewport(size)
	await _hosted(vp, sheet, size, safe)
	await _frames(2)
	var rect: Rect2 = sheet.card.get_global_rect()
	check(Rect2(Vector2.ZERO, size).encloses(rect), "%s: the card is on screen (%s)" % [label, rect])
	check(_inside(rect, safe), "%s: the card is inside the safe area (%s)" % [label, rect])
	for node: Node in sheet.find_children("*", "BaseButton", true, false):
		var button: BaseButton = node as BaseButton
		if not button.is_visible_in_tree():
			continue
		var r: Rect2 = button.get_global_rect()
		check(r.size.x >= Layout.MIN_TOUCH - 0.5 and r.size.y >= Layout.MIN_TOUCH - 0.5, "%s: '%s' is at least 48 dp (%s)" % [label, button.accessibility_name, r.size])
	for node: Node in sheet.find_children("*", "LineEdit", true, false):
		check((node as LineEdit).get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the text field is at least 48 dp" % label)
	for node: Node in sheet.find_children("*", "Label", true, false):
		var text: Label = node as Label
		if text.is_visible_in_tree():
			check(text.get_global_rect().end.x <= rect.end.x + 0.5, "%s: text '%s' stays in the card" % [label, text.text.left(24)])
	var bar: VScrollBar = sheet.scroll.get_v_scroll_bar()
	var most: float = bar.max_value - bar.page
	if most > 1.0:
		sheet.scroll.scroll_vertical = int(most)
		await _frames(2)
		var end: float = sheet.body.get_global_rect().end.y
		check(end <= sheet.scroll.get_global_rect().end.y + 40.0, "%s: the end of the sheet can be reached" % label)
	vp.queue_free()
	await _frames(1)


func _sheets(size: Vector2, safe: Rect2, label: String) -> void:
	var editor: MapEditor = make_editor(10)
	editor.apply_layout(size, safe)
	while (editor.map.waves[0]["groups"] as Array).size() < 8:
		editor.change(func() -> void: (editor.map.waves[0]["groups"] as Array).append(MapEditor.default_group()))
	await _sheet(WaveSheet.new(editor, 0), size, safe, "%s wave sheet" % label)
	await _sheet(GroupSheet.new(editor, 0, 0), size, safe, "%s group sheet" % label)
	await _sheet(CreaturePicker.new(game.catalog, CustomMap.unlocked(game, progress)["creatures"], &"scamp"), size, safe, "%s creature picker" % label)
	await _sheet(RenameSheet.new("A very long map name xyz", ["Other"] as Array[String]), size, safe, "%s rename" % label)
	var lines: Array[String] = []
	for n: int in 14:
		lines.append("Wave %d has no creatures. Add a group or delete the wave." % (n + 1))
	await _sheet(FixSheet.new(lines), size, safe, "%s what to fix" % label)


## A fold in the middle of an edit keeps the work: the map, Undo, the tab, the tool and the marks.
func _fold() -> void:
	var cover: Array = SIZES[0]
	var inner: Array = SIZES[1]
	var vp: SubViewport = _viewport(Vector2(1998.0, 2767.0))
	var editor: MapEditor = make_editor(10)
	await _hosted(vp, editor, cover[0] as Vector2, cover[1] as Rect2)
	editor.pick_tool(MapPaint.Tool.SOCKET)
	var at: Vector2 = _cell_rect(editor, Vector2i(5, 1)).get_center()
	_down(vp, at)
	_up(vp, at)
	await _frames(2)
	var grid: PackedStringArray = editor.map.grid.duplicate()
	var undo: int = editor.undo_count()
	var text: String = editor.status_label.text
	var cell_before: float = editor.canvas.cell
	editor.apply_layout(inner[0] as Vector2, inner[1] as Rect2)
	await _frames(5)
	check(editor.landscape, "fold: the wide window uses the landscape layout")
	check(editor.map.grid == grid and editor.undo_count() == undo, "fold: the map and Undo stay")
	check(editor.tool == MapPaint.Tool.SOCKET, "fold: the tool stays")
	check(editor.status_label.text.length() > 0, "fold: the status line still says something")
	var side: Rect2 = (editor.get("_side") as Control).get_global_rect()
	check(side.size.x > 0.0 and side.size.y > 0.0, "fold: the side column is there")
	check(_inside(_cell_rect(editor, Vector2i(6, 9)), inner[1] as Rect2), "fold: the last tile is on screen in landscape")
	_buttons(editor, inner[0] as Vector2, inner[1] as Rect2, "fold inner")
	editor.apply_layout(cover[0] as Vector2, cover[1] as Rect2)
	await _frames(5)
	check(not editor.landscape and editor.map.grid == grid, "fold: and back to portrait")
	check(absf(editor.canvas.cell - cell_before) < 0.5, "fold: the same tile size after folding back")
	check(editor.status_label.text == text, "fold: and the same status line")
	vp.queue_free()
	await _frames(1)


# Fingers, as Godot delivers a touch: an emulated mouse event, then the touch event.

func _down(vp: SubViewport, at: Vector2) -> void:
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = at
	mouse.global_position = at
	mouse.button_mask = MOUSE_BUTTON_MASK_LEFT
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = at
	event.pressed = true
	vp.push_input(event)


func _move(vp: SubViewport, from: Vector2, to: Vector2) -> void:
	var mouse: InputEventMouseMotion = InputEventMouseMotion.new()
	mouse.position = to
	mouse.global_position = to
	mouse.relative = to - from
	mouse.button_mask = MOUSE_BUTTON_MASK_LEFT
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.position = to
	event.relative = to - from
	vp.push_input(event)


func _up(vp: SubViewport, at: Vector2) -> void:
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = false
	mouse.position = at
	mouse.global_position = at
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = at
	event.pressed = false
	vp.push_input(event)


func _swipe(vp: SubViewport, from: Vector2, travel: Vector2, steps: int = 8) -> void:
	_down(vp, from)
	var last: Vector2 = from
	for i: int in steps:
		var to: Vector2 = from + travel * float(i + 1) / float(steps)
		_move(vp, last, to)
		last = to
	_up(vp, last)
