# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapEditor
extends ScreenFrame
## The map maker's editor (docs/design/CUSTOM_MAPS.md 2 to 5, docs/ARCHITECTURE.md 15.9). One map, three
## tabs: Map (paint the grid with the tools), Waves and Setup. The status line always shows whether the
## map can be played, a tap on it opens "What to fix", and Play starts the map.
##
## There is no Save button (CUSTOM_MAPS 2.7, contract 15.9): the map is written after every change and
## every Undo, once the touch that made it ends, on leaving, at Play and when the app is left. A write that
## fails is said so, the last good copy stays on disk, and leaving then asks first. The map's best stays
## while its play content is what it was when the editor opened, and is cleared in the file as soon as it
## is not (so undoing every change brings it back).
##
## Layout, portrait: a top bar (Done, the name, Undo), the map, and a dock at the bottom (the tabs, the
## tools on the Map tab, the status line and Play). Cells are the largest that leave every paintable tile
## clear of the dock, so on a 13 row map only its empty bottom row goes under the dock. Landscape: the map
## on the left and the same parts in a side column. The screen reads its sizes from the window, so a fold
## keeps the work and only rearranges it.

## Done was pressed or the back button went all the way back. The App asks about unsaved changes.
signal done_requested()
## Play was pressed: the map is written and the play check passes.
signal play_requested()
## A sheet wants to open. The App lays it out, so a fold keeps it and the back button closes it.
signal sheet_requested(sheet: EditSheet)
## A painting refusal, so the App can play the refusal sound.
signal refused()
## The map changed (a change, an Undo or a restore). Sheets and tabs refresh from it.
signal map_changed()
## The map was written to its file. The App keeps its list of maps in step with it.
signal written(saved: CustomMap)

enum Tab { MAP, WAVES, SETUP }

const TAB_NAMES: Array[String] = ["Map", "Waves", "Setup"]
const ROW: float = Layout.MIN_TOUCH
const GAP: float = 6.0
const GAP_PX: int = 6
const PANEL_MARGIN: float = 8.0
const SIDE_WIDTH: float = 760.0
const EDGE: float = 16.0
## The gap between the top bar (Done, the name, Undo) and the edges of the safe area.
const TOP_INSET: float = 12.0
## The smallest tile the editor draws. A map that would need less keeps this and goes under the dock.
## The smallest tile ever drawn. A window short enough to need it still shows every paintable tile above the
## dock, only smaller (a 13 row map on a short phone), never under it.
const CELL_FLOOR: float = 64.0
const UNDO_MAX: int = 50
const STATUS_FONT: int = UiTheme.FONT_SMALL
## The status line's height in portrait: three lines of STATUS_FONT and the row's own padding. The dock
## counts it, so a long refusal never makes the dock taller than the room it was given.
const STATUS_ROW: float = 188.0
const PLAY_WIDTH: float = 230.0
const TOOL_FONT: int = UiTheme.FONT_SMALL
const TOOLS_PER_ROW: int = 6

var map: CustomMap
var game: GameData
var catalog: Catalog
var progress: Progress
var store: SaveStore
## Where the other maps' names come from: a Callable returning Array[CustomMap]. The App sets it to its
## list in memory. Left invalid, the editor reads the files.
var known_maps: Callable = Callable()
## CustomMap.unlocked(), read once when the editor opens.
var unlocked: Dictionary = {}
var tab: Tab = Tab.MAP
var tool: MapPaint.Tool = MapPaint.Tool.ROAD
var tools: Array[MapPaint.Tool] = []
var problems: Array[Dictionary] = []
## True when the last write failed. The last good copy is still on disk.
var unsaved: bool = false
## A hint or a refusal that the status line shows until the next touch on the map.
var note: String = ""

var canvas: MapCanvas
var done_button: TapButton
var name_button: TapButton
var undo_button: TapButton
var tab_buttons: Array[TapButton] = []
var tool_buttons: Dictionary[int, TapButton] = {}
var status_row: TapRow
var status_label: Label
var play_button: TapButton
var scroll: ScrollContainer
var waves_tab: WavesTab
var setup_tab: SetupTab

var _original_key: String = ""
var _original_best: int = -1
var _undo: Array[Dictionary] = []
var _merge_key: String = ""
var _write_pending: bool = false
var _stroke_base: PackedStringArray = PackedStringArray()
var _stroke_before: Dictionary = {}
var _stage: Control
var _top: HBoxContainer
var _dock_panel: PanelContainer
var _dock: VBoxContainer
var _tab_row: HBoxContainer
var _tool_grid: GridContainer
var _status_box: BoxContainer
var _side: ScrollContainer
var _side_box: VBoxContainer
var _content_row: HBoxContainer
var _column: VBoxContainer
var _arranged: int = -1


## `edit_map` is the map to edit (it has an id: New map, Copy and Copy a level write it first).
func _init(edit_map: CustomMap, game_data: GameData, progress_data: Progress, save_store: SaveStore) -> void:
	super()
	pad = 0.0
	map = edit_map
	game = game_data
	catalog = game_data.catalog
	progress = progress_data
	store = save_store
	unlocked = CustomMap.unlocked(game, progress)
	tools = MapPaint.offered(String(unlocked["chars"]))
	_original_key = content_key(map)
	_original_best = map.best
	_build()
	_check()
	_refresh()


# Building.

func _build() -> void:
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	canvas = MapCanvas.new()
	canvas.pressed.connect(_on_pressed)
	canvas.tapped.connect(_on_tapped)
	canvas.drag_moved.connect(_on_drag_moved)
	canvas.drag_ended.connect(_on_drag_ended)
	_stage.add_child(canvas)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = int(TapButton.DEADZONE)
	_stage.add_child(scroll)
	_content_row = HBoxContainer.new()
	_content_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_row.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll.add_child(_content_row)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override(&"separation", 16)
	_column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_content_row.add_child(_column)
	waves_tab = WavesTab.new(self)
	waves_tab.wave_chosen.connect(open_wave)
	waves_tab.add_requested.connect(add_wave)
	_column.add_child(waves_tab)
	setup_tab = SetupTab.new(self)
	_column.add_child(setup_tab)
	_build_top()
	_build_dock()
	_side_box = VBoxContainer.new()
	_side_box.add_theme_constant_override(&"separation", GAP_PX * 2)
	_side = ScrollContainer.new()
	_side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_side.scroll_deadzone = int(TapButton.DEADZONE)
	_side_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side.add_child(_side_box)
	show_tab(Tab.MAP)


func _build_top() -> void:
	_top = HBoxContainer.new()
	_top.add_theme_constant_override(&"separation", GAP_PX * 2)
	_top.mouse_filter = Control.MOUSE_FILTER_PASS
	done_button = UiKit.button("Done")
	done_button.custom_minimum_size = Vector2(210.0, ROW)
	done_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	done_button.tapped.connect(back_pressed)
	_top.add_child(done_button)
	name_button = UiKit.button("", &"Button")
	name_button.clip_text = true
	name_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_button.add_theme_font_size_override(&"font_size", UiTheme.FONT_BODY)
	name_button.tapped.connect(request_rename)
	_top.add_child(name_button)
	undo_button = UiKit.button("Undo")
	undo_button.custom_minimum_size = Vector2(210.0, ROW)
	undo_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	undo_button.tapped.connect(undo)
	_top.add_child(undo_button)
	_stage.add_child(_top)


func _build_dock() -> void:
	_dock_panel = PanelContainer.new()
	_dock_panel.add_theme_stylebox_override(&"panel", UiKit.box(Palette.PANEL, Palette.PANEL_EDGE, 3, 20, int(PANEL_MARGIN)))
	_dock = VBoxContainer.new()
	_dock.add_theme_constant_override(&"separation", GAP_PX)
	_dock_panel.add_child(_dock)
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override(&"separation", GAP_PX * 2)
	for t: int in TAB_NAMES.size():
		var button: TapButton = UiKit.button(TAB_NAMES[t])
		button.tapped.connect(show_tab.bind(t))
		tab_buttons.append(button)
		_tab_row.add_child(button)
	_dock.add_child(_tab_row)
	_tool_grid = GridContainer.new()
	_tool_grid.add_theme_constant_override(&"h_separation", GAP_PX)
	_tool_grid.add_theme_constant_override(&"v_separation", GAP_PX)
	for t: MapPaint.Tool in tools:
		var button: TapButton = _tool_button(t)
		tool_buttons[t] = button
		_tool_grid.add_child(button)
	_dock.add_child(_tool_grid)
	_status_box = BoxContainer.new()
	_status_box.add_theme_constant_override(&"separation", GAP_PX * 2)
	status_row = TapRow.new()
	status_row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 12)
	status_row.custom_minimum_size = Vector2(ROW, STATUS_ROW)
	status_label = UiKit.label("", &"Label")
	status_label.add_theme_font_size_override(&"font_size", STATUS_FONT)
	status_label.max_lines_visible = 3
	status_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_row.body.add_child(status_label)
	status_row.tapped.connect(open_fix)
	_status_box.add_child(status_row)
	play_button = UiKit.button("Play", &"PrimaryButton")
	play_button.custom_minimum_size = Vector2(PLAY_WIDTH, ROW)
	play_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	play_button.tapped.connect(request_play)
	_status_box.add_child(play_button)
	_dock.add_child(_status_box)
	_stage.add_child(_dock_panel)


## One tool: its picture over its name. The picked tool has a thick outline, so it reads by shape.
func _tool_button(which: MapPaint.Tool) -> TapButton:
	var button: TapButton = UiKit.button("", &"Button")
	button.custom_minimum_size = Vector2(ROW, ROW)
	button.accessibility_name = MapPaint.tool_name(which)
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override(&"separation", 0)
	box.add_child(ToolIcon.new(64.0).show_tool(which))
	var label: Label = UiKit.label(MapPaint.tool_name(which), &"Label")
	label.add_theme_font_size_override(&"font_size", TOOL_FONT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(label)
	button.add_child(box)
	button.tapped.connect(pick_tool.bind(which))
	return button


# Shared looks.

## A picked button (a tool, a tab, an entrance letter): the honey fill with a thick light outline and dark
## text. The outline is the shape that tells it from the others.
static func choose_look(button: Button, chosen: bool) -> void:
	var look: StyleBoxFlat = UiKit.box(Palette.HONEY, Palette.TEXT_LIGHT, 10, UiTheme.RADIUS, 0)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		if chosen:
			button.add_theme_stylebox_override(state, look)
		else:
			button.remove_theme_stylebox_override(state)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		if chosen:
			button.add_theme_color_override(state, Palette.TEXT_DARK)
		else:
			button.remove_theme_color_override(state)
	for label: Node in button.find_children("*", "Label", true, false):
		if chosen:
			(label as Label).add_theme_color_override(&"font_color", Palette.TEXT_DARK)
			(label as Label).add_theme_color_override(&"font_outline_color", Palette.HONEY)
		else:
			(label as Label).remove_theme_color_override(&"font_color")
			(label as Label).remove_theme_color_override(&"font_outline_color")


## A ticked row (a tower the map allows): a thick honey edge.
static func choose_row(row: TapRow, chosen: bool) -> void:
	row.set_look(Palette.PANEL_RAISED, Palette.HONEY if chosen else Palette.PANEL_EDGE, 8 if chosen else 3, 20)


# Layout.

func _relayout() -> void:
	_arrange()
	_place()


func _arrange() -> void:
	var mode: int = 1 if landscape else 0
	if mode == _arranged:
		return
	_arranged = mode
	for node: Control in [_top, _dock_panel, _side]:
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
	if landscape:
		_side_box.add_child(_top)
		_side_box.add_child(_dock_panel)
		_stage.add_child(_side)
		_dock_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_status_box.vertical = true
		play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tool_grid.columns = 3
	else:
		_stage.add_child(_top)
		_stage.add_child(_dock_panel)
		_status_box.vertical = false
		play_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	status_label.max_lines_visible = 6 if landscape else 3


## The room the editor has, inside the safe area.
func area() -> Vector2:
	return Vector2(maxf(ROW, safe.size.x - 2.0 * pad), maxf(ROW, safe.size.y - 2.0 * pad))


## How many rows the tool grid has on the Map tab.
func tool_rows() -> int:
	var columns: int = _tool_columns()
	return ceili(float(tools.size()) / float(columns)) if columns > 0 else 0


func _tool_columns() -> int:
	if landscape:
		return 3
	return tools.size() if tools.size() <= TOOLS_PER_ROW else ceili(float(tools.size()) / 2.0)


## The height of the dock in portrait: the tabs, the tools (on the Map tab) and the status line.
func dock_height() -> float:
	var rows: int = tool_rows() if tab == Tab.MAP else 0
	var height: float = 2.0 * PANEL_MARGIN + ROW + GAP + STATUS_ROW
	if rows > 0:
		height += float(rows) * ROW + float(rows - 1) * GAP + GAP
	return height


## The side of one tile, and where the map goes, for the window. Pure: it reads only the window size.
## Portrait: the largest tile that leaves every paintable row above the dock (the bottom row of a 13
## row map is empty and may go under it), at most a seventh of the width, never under CELL_FLOOR.
## Landscape: the largest tile that fits the room beside the side column.
func map_rect() -> Rect2:
	var rows: int = map.grid.size()
	var room: Vector2 = area()
	if rows <= 0 or room.x <= 0.0:
		return Rect2()
	if landscape:
		var main_width: float = room.x - SIDE_WIDTH - GAP * 2.0
		var cell: float = floorf(minf(main_width / float(Sim.MAP_COLUMNS), room.y / float(rows)))
		var size_px: Vector2 = Vector2(float(Sim.MAP_COLUMNS), float(rows)) * cell
		return Rect2(Vector2((main_width - size_px.x) * 0.5, (room.y - size_px.y) * 0.5), size_px)
	var top: float = TOP_INSET + ROW + GAP
	var free: float = room.y - dock_height() - top - GAP
	var painted: int = rows - 1 if rows == CustomMap.ROWS_MAX else rows
	var side: float = floorf(minf(room.x / float(Sim.MAP_COLUMNS), free / float(painted)))
	side = maxf(side, CELL_FLOOR)
	var size_px: Vector2 = Vector2(float(Sim.MAP_COLUMNS), float(rows)) * side
	var y: float = top + maxf(0.0, (free - float(painted) * side) * 0.5)
	return Rect2(Vector2((room.x - size_px.x) * 0.5, y), size_px)


func _place() -> void:
	if window_size == Vector2.ZERO:
		return
	var room: Vector2 = area()
	# The stage is a child of this MarginContainer, which sets its place and size: left alone.
	var on_map: bool = tab == Tab.MAP
	_tool_grid.visible = on_map
	_tool_grid.columns = maxi(1, _tool_columns())
	var content: Rect2
	if landscape:
		# The minimums first: a scroller cannot be made narrower than what it still holds.
		# The column stops EDGE short of the screen edge, so Undo and the dock never touch it.
		_top.custom_minimum_size = Vector2(SIDE_WIDTH - 24.0 - EDGE, ROW)
		_dock_panel.custom_minimum_size = Vector2(SIDE_WIDTH - 24.0 - EDGE, 0.0)
		_side.position = Vector2(room.x - SIDE_WIDTH, TOP_INSET)
		_side.size = Vector2(SIDE_WIDTH - EDGE, maxf(ROW, room.y - TOP_INSET))
		content = Rect2(0.0, 0.0, room.x - SIDE_WIDTH - GAP * 2.0, room.y)
	else:
		_top.custom_minimum_size = Vector2(0.0, ROW)
		_top.position = Vector2(EDGE, TOP_INSET)
		_top.size = Vector2(maxf(ROW, room.x - 2.0 * EDGE), ROW)
		var dock_h: float = dock_height()
		_dock_panel.position = Vector2(0.0, room.y - dock_h)
		_dock_panel.size = Vector2(room.x, dock_h)
		_dock_panel.custom_minimum_size = Vector2(room.x, dock_h)
		# The panel's own minimum height can be out of date for a moment after a tab hides the tools,
		# which would keep the old, taller size. Set it once more when the tree has caught up.
		_fit_dock.call_deferred()
		var top: float = TOP_INSET + ROW + GAP
		content = Rect2(0.0, top, room.x, room.y - dock_h - top - GAP)
	canvas.visible = on_map
	scroll.visible = not on_map
	if on_map:
		var rect: Rect2 = map_rect()
		canvas.position = rect.position
		canvas.fit(rect.size.x / float(Sim.MAP_COLUMNS) if rect.size.x > 0.0 else CELL_FLOOR)
	else:
		scroll.position = content.position
		scroll.size = content.size
		_column.custom_minimum_size.x = minf(Layout.CONTENT_MAX, maxf(ROW, content.size.x - 2.0 * EDGE - 32.0))


## The dock at its size for the tab (portrait): the tabs, the tools on the Map tab and the status line.
func _fit_dock() -> void:
	if landscape or _dock_panel == null or not is_instance_valid(_dock_panel) or window_size == Vector2.ZERO:
		return
	var room: Vector2 = area()
	var dock_h: float = dock_height()
	_dock_panel.position = Vector2(0.0, room.y - dock_h)
	_dock_panel.size = Vector2(room.x, dock_h)


# Tabs and tools.

func show_tab(wanted: int) -> void:
	tab = wanted as Tab
	for t: int in tab_buttons.size():
		choose_look(tab_buttons[t], t == tab)
	waves_tab.visible = tab == Tab.WAVES
	setup_tab.visible = tab == Tab.SETUP
	if tab != Tab.MAP:
		scroll.scroll_vertical = 0
	_place()
	if tab == Tab.MAP:
		canvas.queue_redraw()


func pick_tool(which: MapPaint.Tool) -> void:
	tool = which
	for t: int in tool_buttons:
		choose_look(tool_buttons[t], t == which)
	note = MapPaint.hint(which)
	_show_status()


# Changes, Undo and writing.

## A copy of what the editor changes: the name, the grid and the setup and waves.
func capture() -> Dictionary:
	return {
		"name": map.name, "grid": map.grid.duplicate(), "start_gold": map.start_gold, "gates": map.gates,
		"top_tier": map.top_tier, "towers": map.towers.duplicate(), "waves": copy_waves(map.waves),
	}


func _restore(state: Dictionary) -> void:
	map.name = String(state["name"])
	map.grid = (state["grid"] as PackedStringArray).duplicate()
	map.start_gold = int(state["start_gold"])
	map.gates = int(state["gates"])
	map.top_tier = int(state["top_tier"])
	map.towers = (state["towers"] as Array[StringName]).duplicate()
	map.waves = copy_waves(state["waves"])


## What the map is, as one string, for telling whether a change changed anything. The name is in it.
static func state_key(of: CustomMap) -> String:
	var data: Dictionary = of.to_data()
	data.erase("best")
	data.erase("id")
	return JSON.stringify(data, "", true)


## The play content of a map as one string: everything but the name, the id and the best. A best stays
## only while this is what it was (docs/ARCHITECTURE.md 15.9).
static func content_key(of: CustomMap) -> String:
	var data: Dictionary = of.to_data()
	for key: String in ["best", "id", "name", "format"]:
		data.erase(key)
	return JSON.stringify(data, "", true)


static func copy_waves(waves: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for wave: Dictionary in waves:
		out.append(copy_wave_data(wave))
	return out


static func copy_wave_data(wave: Dictionary) -> Dictionary:
	var groups: Array[Dictionary] = []
	for group: Dictionary in wave["groups"]:
		groups.append(group.duplicate())
	return {"strength": int(wave["strength"]), "groups": groups}


## 5 Scamps from entrance A, at 0 s, 1 s apart (CUSTOM_MAPS 3.7).
static func default_group() -> Dictionary:
	return {"enemy": &"scamp", "count": 5, "entrance": 1, "at_ms": 0, "every_ms": 1000}


## One wave of 6 Scamps from entrance A, at 0 s, 1.5 s apart (CUSTOM_MAPS 3.7).
static func default_wave() -> Dictionary:
	return {"strength": 100, "groups": [{"enemy": &"scamp", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1500}] as Array[Dictionary]}


## Runs `mutator`. When it changed the map: one step of Undo, the check, the write and a refresh.
## `repeat` is true for the steps of a held button: they count as one change (the same `key`) and the
## check and write wait for finish_hold().
func change(mutator: Callable, repeat: bool = false, key: String = "") -> void:
	var before: Dictionary = capture()
	var before_key: String = state_key(map)
	mutator.call()
	if state_key(map) == before_key:
		return
	_record(before, repeat, key)
	_after_change(repeat)


func _record(before: Dictionary, repeat: bool, key: String) -> void:
	if repeat and key == _merge_key and not _undo.is_empty():
		return
	_undo.append({"state": before, "tab": tab})
	while _undo.size() > UNDO_MAX:
		_undo.remove_at(0)
	_merge_key = key if repeat else ""


func _after_change(repeat: bool) -> void:
	if repeat:
		_write_pending = true
		map_changed.emit()
		return
	_check()
	_write()
	_refresh()


## A held button was let go: the check and the write of the whole hold.
func finish_hold() -> void:
	_merge_key = ""
	if _write_pending:
		_check()
		_write()
		_refresh()


## Takes back the last change, and opens the tab it was made on.
func undo() -> void:
	if _undo.is_empty():
		return
	var entry: Dictionary = _undo.pop_back()
	_merge_key = ""
	_restore(entry["state"])
	_check()
	_write()
	note = ""
	canvas.set_marks([] as Array[Vector2i])
	show_tab(int(entry["tab"]))
	_refresh()


func undo_count() -> int:
	return _undo.size()


## Writes the map now (CUSTOM_MAPS 2.7). The best stays only while the play content is what it was when
## the editor opened. True when the write worked. A failure keeps the last good copy on disk.
func flush() -> bool:
	_write()
	_refresh()
	return not unsaved


func _write() -> bool:
	map.best = _original_best if content_key(map) == _original_key else -1
	unsaved = not store.save_map(map)
	_write_pending = false
	if not unsaved:
		written.emit(map)
	return not unsaved


## The play check, run on the current map.
func _check() -> void:
	problems = map.problems(catalog, unlocked)


func _refresh() -> void:
	name_button.text = map.name
	name_button.accessibility_name = "Map name: %s. Tap to rename." % map.name
	undo_button.disabled = _undo.is_empty()
	play_button.disabled = not problems.is_empty()
	canvas.show_grid(map.grid)
	_place()
	waves_tab.refresh()
	setup_tab.refresh()
	_show_status()
	map_changed.emit()


## What the status line says: a hint or refusal first, then the first problem with "+N more" or "Ready
## to play." (and, with a best to lose, the line about it).
func status_text() -> String:
	if not note.is_empty():
		return note
	if unsaved:
		return MapEditText.NOT_SAVED
	var text: String = MapEditText.status(problems, map, catalog)
	if problems.is_empty() and _original_best >= 0:
		text += " " + best_line()
	return text


func best_line() -> String:
	return "Changing this map clears its best score of %s." % ScoreScreen.commas(_original_best)


func _show_status() -> void:
	status_label.text = status_text()
	status_row.overlay.accessibility_name = "Status: %s" % status_label.text


## Says `text` in the status line until the next touch on the map.
func say(text: String) -> void:
	note = text
	_show_status()


# Painting.

func _on_pressed(_cell: Vector2i) -> void:
	note = ""
	canvas.set_marks([] as Array[Vector2i])
	canvas.set_cursor(MapCanvas.NO_CELL)
	_stroke_base = map.grid.duplicate()
	_stroke_before = capture()
	_show_status()


func _on_tapped(cell: Vector2i) -> void:
	_finish_stroke([cell] as Array[Vector2i])


func _on_drag_moved(path: Array[Vector2i]) -> void:
	if MapPaint.paints_path(tool) and path.size() >= 2:
		var result: Dictionary = MapPaint.stroke(_stroke_base, tool, path)
		map.grid = result["grid"]
		canvas.show_grid(map.grid)
	elif not MapPaint.paints_path(tool):
		canvas.set_cursor(path[path.size() - 1])


func _on_drag_ended(path: Array[Vector2i]) -> void:
	_finish_stroke(path)


## Ends a touch on the map: the tool is applied along `path` to the grid as it was at the touch, one
## change for Undo. A refusal says why in the status line and plays the refusal sound.
func _finish_stroke(path: Array[Vector2i]) -> void:
	canvas.set_cursor(MapCanvas.NO_CELL)
	var result: Dictionary = MapPaint.stroke(_stroke_base, tool, path)
	var message: String = String(result["message"])
	map.grid = _stroke_base.duplicate()
	if bool(result["changed"]):
		map.grid = result["grid"]
		_record(_stroke_before, false, "")
		_after_change(false)
	else:
		canvas.show_grid(map.grid)
	if not message.is_empty():
		say(message)
		refused.emit()


## Paints a path as a finger would: a tap for one cell, a drag for more. For tests and for the App.
func paint(path: Array[Vector2i]) -> void:
	_on_pressed(path[0])
	_finish_stroke(path)


# The status line, Play and leaving.

## The first problem's place: the tab it belongs to, with its tiles marked or its wave opened.
func show_problem(index: int) -> void:
	if index < 0 or index >= problems.size():
		return
	var item: Dictionary = problems[index]
	var cells: Array[Vector2i] = item["cells"]
	var wave: int = int(item["wave"])
	var code: StringName = item["code"]
	if wave > 0:
		show_tab(Tab.WAVES)
		open_wave(wave - 1)
	elif not cells.is_empty():
		show_tab(Tab.MAP)
		canvas.set_marks(cells)
	elif code == &"towers" or code == &"tiers":
		show_tab(Tab.SETUP)
	elif code == &"waves" or code == &"crowded":
		show_tab(Tab.WAVES)
	else:
		show_tab(Tab.MAP)


func open_fix() -> void:
	if problems.is_empty():
		return
	var lines: Array[String] = []
	for item: Dictionary in problems:
		lines.append(MapEditText.problem_text(item, map, catalog))
	var sheet: FixSheet = FixSheet.new(lines)
	sheet.chosen.connect(show_problem)
	open_sheet(sheet)


func open_sheet(sheet: EditSheet) -> void:
	sheet_requested.emit(sheet)


func open_wave(index: int) -> void:
	if index >= 0 and index < map.waves.size():
		open_sheet(WaveSheet.new(self, index))


func request_rename() -> void:
	var others: Array[String] = []
	var listed: Array[CustomMap] = known_maps.call() if known_maps.is_valid() else store.load_maps()
	for other: CustomMap in listed:
		if other.id != map.id:
			others.append(other.name)
	var sheet: RenameSheet = RenameSheet.new(map.name, others)
	sheet.name_chosen.connect(rename)
	open_sheet(sheet)


func rename(new_name: String) -> void:
	change(func() -> void: map.name = new_name)


## Play: the map is written, then the App starts it. Off until the play check passes.
func request_play() -> void:
	if not problems.is_empty():
		return
	if not flush():
		say(MapEditText.NOT_SAVED)
		return
	play_requested.emit()


## The back button or Done.
func back_pressed() -> void:
	done_requested.emit()


# Waves and setup.

## Adds a wave: a copy of the last one a strength step higher, or the default wave when there is none.
## False when the map already has the most waves.
func add_wave() -> bool:
	if map.waves.size() >= CustomMap.MAX_WAVES:
		waves_tab.say("A map has at most %d waves." % CustomMap.MAX_WAVES)
		return false
	waves_tab.say("")
	change(func() -> void:
		if map.waves.is_empty():
			map.waves.append(default_wave())
			return
		var wave: Dictionary = copy_wave_data(map.waves[map.waves.size() - 1])
		wave["strength"] = MapEditText.step(MapEditText.STRENGTHS, int(wave["strength"]), 1)
		map.waves.append(wave))
	return true


func step_setup(field: StringName, dir: int, repeat: bool = false) -> void:
	if field == &"tier" and dir > 0 and map.top_tier <= LevelData.TOP_TIER_MIN and map.towers.size() > CustomMap.MAX_HIGH_TIER_TOWERS:
		_refuse_setup(MapEditText.tier_refused(map.towers.size()), repeat)
		return
	change(_apply_setup.bind(field, dir), repeat, "setup.%s" % field)


func _apply_setup(field: StringName, dir: int) -> void:
	match field:
		&"rows":
			map.grid = MapPaint.with_rows(map.grid, clampi(map.grid.size() + dir, CustomMap.ROWS_MIN, CustomMap.ROWS_MAX))
		&"gold":
			map.start_gold = MapEditText.step(MapEditText.GOLDS, map.start_gold, dir)
		&"gates":
			map.gates = clampi(map.gates + dir, 0, CustomMap.GATES_MAX)
		&"tier":
			var open_tier: int = maxi(int(unlocked["top_tier"]), map.top_tier)
			map.top_tier = clampi(map.top_tier + dir, LevelData.TOP_TIER_MIN, open_tier)


## Ticks or unticks a tower the map allows. The list keeps the campaign's order.
func toggle_tower(id: StringName) -> void:
	if tower_tick_refused(id):
		_refuse_setup(MapEditText.tower_cap_refused(), false)
		return
	change(func() -> void:
		if map.towers.has(id):
			map.towers.erase(id)
			return
		map.towers.append(id)
		var order: Array[StringName] = setup_tab.listed()
		map.towers.sort_custom(func(a: StringName, b: StringName) -> bool: return order.find(a) < order.find(b)))


## True when ticking `id` would make more than CustomMap.MAX_HIGH_TIER_TOWERS towers above tier 3.
func tower_tick_refused(id: StringName) -> bool:
	return not map.towers.has(id) and map.top_tier > LevelData.TOP_TIER_MIN and map.towers.size() >= CustomMap.MAX_HIGH_TIER_TOWERS


## A refusal in Setup: the reason under the Towers list, and the refusal sound (not on a held step).
func _refuse_setup(text: String, repeat: bool) -> void:
	setup_tab.say(text)
	if not repeat:
		refused.emit()


## The entrance numbers, 1 to 4, that the grid has.
func entrance_numbers() -> Array[int]:
	var out: Array[int] = []
	for n: int in range(1, Sim.MAX_ENTRANCES + 1):
		if MapPaint.count_of(map.grid, str(n)) > 0:
			out.append(n)
	return out
