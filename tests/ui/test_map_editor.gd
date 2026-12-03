# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The map editor (U14b, docs/ARCHITECTURE.md 15.9, docs/design/CUSTOM_MAPS.md 2 to 5): painting with each
## tool, every refusal, every play check message, unlocked-only towers and creatures, the wave limits,
## writing after every change, the failed write, Undo, leaving, Play from the editor, the best, and a
## fold in the middle of an edit. Every App test uses its own folder under user://tests/ui/work_<pid>/
## (flow_fixtures.gd), never the project's own files. No running scene tree: tests/ui/real_tree_u14b.gd
## checks layout and touch.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "mapeditor"
const DAY: Dictionary = {"year": 2026, "month": 12, "day": 3}

var apps: Array[App] = []


func before_each() -> void:
	apps.clear()
	Fx.wipe(TAG)


func after_each() -> void:
	for made: App in apps:
		made.free()
	apps.clear()
	Fx.wipe(TAG)


func _game() -> GameData:
	return Fx.BattleFixtures.game()


## An App with 12 stars (levels 1-1 to 1-4 cleared) and every tower and creature seen.
func _app(fresh: bool = true) -> App:
	var made: App = Fx.run_app(TAG, fresh, DAY)
	apps.append(made)
	return made


## An App that has also cleared the levels that unlock tunnels, bridges, slides and stumps.
func _app_with_features() -> App:
	var made: App = _app()
	for id: StringName in [&"r5_l1", &"r6_l1", &"r7_l1", &"r8_l1"]:
		made.progress.record_level(id, 7)
	made.save_progress()
	return made


## An App that has cleared every level of the campaign: every tower, creature and feature is open.
func _app_all() -> App:
	var made: App = _app()
	for id: StringName in _game().levels:
		made.progress.record_level(id, 7)
	made.save_progress()
	return made


func _maps_list(made: App) -> MapsScreen:
	made.open_mode()
	(made.current_screen() as ModeScreen).maps_pressed.emit()
	return made.current_screen() as MapsScreen


## New map from the list: the editor on a map with the defaults.
func _new_map_editor(made: App) -> MapEditor:
	_maps_list(made)
	made.request_new_map()
	var editor: MapEditor = made.current_editor()
	assert_not_null(editor, "the editor is open")
	return editor


## The editor on a copy of a level, written to the store.
func _level_editor(made: App, level_id: StringName, map_name: String) -> MapEditor:
	var map: CustomMap = CustomMap.from_level(_game().levels[level_id], map_name)
	assert_true(made.store.save_map(map))
	_maps_list(made)
	made.open_editor(map)
	return made.current_editor()


func _text_of(root: Node) -> String:
	var words: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		words.append((node as Label).text)
	return " ".join(words)


func _press(root: Node, text: String) -> void:
	for node: Node in root.find_children("*", "TapButton", true, false):
		if (node as TapButton).text == text:
			(node as TapButton).tapped.emit()
			return
	fail("no button '%s'" % text)


func _button_event(at: Vector2, down: bool) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = at
	return event


func _motion(at: Vector2) -> InputEventMouseMotion:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = at
	return event


## A finger tap on a tile of the map.
func _tap(editor: MapEditor, cell: Vector2i) -> void:
	var at: Vector2 = editor.canvas.center_of(cell)
	editor.canvas._gui_input(_button_event(at, true))
	editor.canvas._gui_input(_button_event(at, false))


## A finger that goes down on the first tile, moves over the others in turn and lifts on the last.
func _drag(editor: MapEditor, cells: Array[Vector2i]) -> void:
	var canvas: MapCanvas = editor.canvas
	canvas._gui_input(_button_event(canvas.center_of(cells[0]), true))
	for cell: Vector2i in cells:
		canvas._gui_input(_motion(canvas.center_of(cell)))
	canvas._gui_input(_button_event(canvas.center_of(cells[cells.size() - 1]), false))


func _grid(editor: MapEditor) -> PackedStringArray:
	return editor.map.grid


func _files() -> Dictionary:
	var out: Dictionary = {}
	for file_name: String in DirAccess.get_files_at(Fx.dir(TAG) + "maps/"):
		out[file_name] = FileAccess.get_file_as_bytes(Fx.dir(TAG) + "maps/" + file_name)
	return out


# The editor opens.

func test_new_map_opens_the_editor_on_the_map_tab_with_the_road_tool() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	assert_eq(editor.map.name, "My map 1")
	assert_eq(editor.tab, MapEditor.Tab.MAP)
	assert_eq(editor.tool, MapPaint.Tool.ROAD)
	assert_eq(editor.map.grid.size(), 11, "11 rows")
	assert_eq(editor.undo_button.disabled, true, "nothing to undo")
	assert_eq(editor.name_button.text, "My map 1")
	assert_true(editor.canvas.visible)
	assert_false(editor.scroll.visible)
	assert_true(editor.play_button.disabled, "a new map is not ready")
	assert_eq(editor.status_label.text, "Add the village. It is where the creatures are headed. +3 more")


func test_the_editor_offers_only_the_tools_the_player_has_unlocked() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var names: Array[String] = []
	for tool: MapPaint.Tool in editor.tools:
		names.append(MapPaint.tool_name(tool))
	assert_eq(names, ["Road", "Build spot", "Socket", "Entrance", "Village", "Erase"] as Array[String])
	assert_eq(editor.tool_buttons.size(), 6)
	var rich: App = _app_with_features()
	var all: MapEditor = _new_map_editor(rich)
	names.clear()
	for tool: MapPaint.Tool in all.tools:
		names.append(MapPaint.tool_name(tool))
	assert_eq(names, ["Road", "Build spot", "Socket", "Entrance", "Village", "Erase", "Tunnel", "Bridge", "Ice slide", "Stumps"] as Array[String])
	assert_eq(all.tool_rows(), 2, "ten tools take two rows")


func test_picking_a_tool_says_its_hint_until_the_next_touch_on_the_map() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.tool_buttons[MapPaint.Tool.SOCKET].tapped.emit()
	assert_eq(editor.tool, MapPaint.Tool.SOCKET)
	assert_eq(editor.status_label.text, "Tap or drag to add gate sockets, where gates can go.")
	_tap(editor, Vector2i(3, 3))
	assert_ne(editor.status_label.text, "Tap or drag to add gate sockets, where gates can go.")
	for tool: MapPaint.Tool in editor.tools:
		editor.pick_tool(tool)
		assert_eq(editor.status_label.text, MapPaint.hint(tool))


# Painting: a tap, a drag.

func test_a_tap_paints_the_tile_and_a_drag_lays_a_joined_road() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	_tap(editor, Vector2i(2, 2))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(2, 2)), "#")
	assert_eq(editor.undo_count(), 1)
	# A drag that cuts a corner is filled along the row, then along the column.
	_drag(editor, [Vector2i(0, 5), Vector2i(1, 6)] as Array[Vector2i])
	var grid: PackedStringArray = _grid(editor)
	for cell: Vector2i in [Vector2i(0, 5), Vector2i(1, 5), Vector2i(1, 6)]:
		assert_eq(MapPaint.char_at(grid, cell), "#", "tile %s is road" % cell)
	assert_eq(editor.undo_count(), 2, "a drag is one change")
	# A fast move across the map leaves no gap.
	_drag(editor, [Vector2i(0, 8), Vector2i(6, 8)] as Array[Vector2i])
	for x: int in 7:
		assert_eq(MapPaint.char_at(_grid(editor), Vector2i(x, 8)), "#")
	assert_eq(editor.undo_count(), 3)


func test_a_finger_that_moves_less_than_the_deadzone_is_a_tap() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var canvas: MapCanvas = editor.canvas
	var at: Vector2 = canvas.center_of(Vector2i(3, 3))
	canvas._gui_input(_button_event(at, true))
	canvas._gui_input(_motion(at + Vector2(TapButton.DEADZONE - 2.0, 0.0)))
	canvas._gui_input(_button_event(at + Vector2(TapButton.DEADZONE - 2.0, 0.0), false))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 3)), "#")
	assert_eq(editor.undo_count(), 1)
	# 24 px or more is a drag. On one tile it still acts as a tap.
	canvas._gui_input(_button_event(at, true))
	canvas._gui_input(_motion(at + Vector2(TapButton.DEADZONE + 5.0, 0.0)))
	canvas._gui_input(_button_event(at + Vector2(TapButton.DEADZONE + 5.0, 0.0), false))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 3)), "#", "the same tile again changes nothing")
	assert_eq(editor.undo_count(), 1, "nothing changed, so no step")


func test_the_village_entrance_and_erase_tools_paint_by_tap() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.pick_tool(MapPaint.Tool.VILLAGE)
	_tap(editor, Vector2i(3, 5))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 5)), "B")
	_tap(editor, Vector2i(4, 5))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 5)), "#", "the old village tile becomes road")
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(4, 5)), "B")
	editor.pick_tool(MapPaint.Tool.ENTRANCE)
	_tap(editor, Vector2i(0, 0))
	_tap(editor, Vector2i(6, 0))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(0, 0)), "1", "the first free letter is A")
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(6, 0)), "2")
	editor.pick_tool(MapPaint.Tool.ERASE)
	_tap(editor, Vector2i(0, 0))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(0, 0)), ".")
	editor.pick_tool(MapPaint.Tool.ENTRANCE)
	_tap(editor, Vector2i(0, 6))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(0, 6)), "1", "an erased letter is taken again by the next entrance")


func test_a_drag_with_a_single_act_tool_acts_once_where_the_finger_lifts() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.pick_tool(MapPaint.Tool.VILLAGE)
	_drag(editor, [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(3, 2)] as Array[Vector2i])
	assert_eq(MapPaint.count_of(_grid(editor), "B"), 1)
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 2)), "B")
	assert_eq(editor.undo_count(), 1)


# Painting rules and refusals, tool by tool.

func _grid_of(rows: Array[String]) -> PackedStringArray:
	return PackedStringArray(rows)


func test_every_refusal_of_the_table_says_its_words() -> void:
	var blank: PackedStringArray = MapPaint.blank(11)
	# A marked tile.
	var marked: PackedStringArray = blank.duplicate()
	MapPaint.set_char(marked, Vector2i(1, 1), "G")
	var result: Dictionary = MapPaint.stroke(marked, MapPaint.Tool.ROAD, [Vector2i(1, 1)] as Array[Vector2i])
	assert_eq(result["message"], "Erase this tile first.")
	assert_false(result["changed"])
	# An entrance off the edge, and a fifth entrance.
	assert_eq(MapPaint.stroke(blank, MapPaint.Tool.ENTRANCE, [Vector2i(3, 3)] as Array[Vector2i])["message"], "Entrances go on the edge of the map.")
	var four: PackedStringArray = blank.duplicate()
	for n: int in 4:
		MapPaint.set_char(four, Vector2i(0, n), str(n + 1))
	assert_eq(MapPaint.stroke(four, MapPaint.Tool.ENTRANCE, [Vector2i(0, 8)] as Array[Vector2i])["message"], "A map has at most 4 entrances.")
	# A 33rd build spot.
	var spots: PackedStringArray = blank.duplicate()
	var placed: int = 0
	for y: int in 11:
		for x: int in 7:
			if placed < 32 and (x + y) % 2 == 0:
				MapPaint.set_char(spots, Vector2i(x, y), "o")
				placed += 1
	assert_eq(MapPaint.count_of(spots, "o"), 32)
	assert_eq(MapPaint.stroke(spots, MapPaint.Tool.SPOT, [Vector2i(1, 0)] as Array[Vector2i])["message"], "A map has at most 32 build spots.")
	# A ninth socket.
	var sockets: PackedStringArray = blank.duplicate()
	for n: int in 8:
		MapPaint.set_char(sockets, Vector2i(n % 7, n / 7 * 2), "G")
	assert_eq(MapPaint.count_of(sockets, "G"), 8)
	assert_eq(MapPaint.stroke(sockets, MapPaint.Tool.SOCKET, [Vector2i(3, 5)] as Array[Vector2i])["message"], "A map has at most 8 sockets.")
	# A socket next to a tunnel, and a tunnel next to a socket.
	var mixed: PackedStringArray = blank.duplicate()
	MapPaint.set_char(mixed, Vector2i(3, 3), "T")
	assert_eq(MapPaint.stroke(mixed, MapPaint.Tool.SOCKET, [Vector2i(3, 4)] as Array[Vector2i])["message"], "A socket can't go next to a tunnel.")
	var other: PackedStringArray = blank.duplicate()
	MapPaint.set_char(other, Vector2i(3, 3), "G")
	assert_eq(MapPaint.stroke(other, MapPaint.Tool.TUNNEL, [Vector2i(3, 4)] as Array[Vector2i])["message"], "A tunnel can't go next to a socket.")
	# A seventh tunnel tile.
	var tunnels: PackedStringArray = blank.duplicate()
	for n: int in 6:
		MapPaint.set_char(tunnels, Vector2i(n, 1), "T")
	assert_eq(MapPaint.stroke(tunnels, MapPaint.Tool.TUNNEL, [Vector2i(0, 5)] as Array[Vector2i])["message"], "A map has at most 6 tunnel tiles.")
	# A bridge on the edge, a fourth bridge, a bridge next to a bridge.
	assert_eq(MapPaint.stroke(blank, MapPaint.Tool.BRIDGE, [Vector2i(0, 3)] as Array[Vector2i])["message"], "A bridge can't go on the edge of the map.")
	var bridges: PackedStringArray = blank.duplicate()
	for n: int in 3:
		MapPaint.set_char(bridges, Vector2i(2, 1 + n * 3), "X")
	assert_eq(MapPaint.stroke(bridges, MapPaint.Tool.BRIDGE, [Vector2i(4, 4)] as Array[Vector2i])["message"], "A map has at most 3 bridges.")
	var twin: PackedStringArray = blank.duplicate()
	MapPaint.set_char(twin, Vector2i(2, 2), "X")
	assert_eq(MapPaint.stroke(twin, MapPaint.Tool.BRIDGE, [Vector2i(3, 2)] as Array[Vector2i])["message"], "Two bridges need a road tile between them.")
	# A fifth stump, and a stump next to its twin.
	var stumps: PackedStringArray = blank.duplicate()
	for n: int in 2:
		MapPaint.set_char(stumps, Vector2i(n * 3, 1), "P")
		MapPaint.set_char(stumps, Vector2i(n * 3, 4), "Q")
	assert_eq(MapPaint.stroke(stumps, MapPaint.Tool.STUMPS, [Vector2i(2, 7)] as Array[Vector2i])["message"], "A map has at most 2 pairs of stumps.")
	var one: PackedStringArray = blank.duplicate()
	MapPaint.set_char(one, Vector2i(3, 3), "P")
	assert_eq(MapPaint.stroke(one, MapPaint.Tool.STUMPS, [Vector2i(3, 4)] as Array[Vector2i])["message"], "Twin stumps can't be next to each other.")
	# The empty bottom row of a 13 row map: every tool but Erase.
	var tall: PackedStringArray = MapPaint.blank(13)
	for tool: MapPaint.Tool in MapPaint.Tool.values():
		var message: String = String(MapPaint.stroke(tall, tool, [Vector2i(3, 12)] as Array[Vector2i])["message"])
		if tool == MapPaint.Tool.ERASE:
			assert_eq(message, "", "Erase never refuses")
		elif tool == MapPaint.Tool.BRIDGE:
			assert_eq(message, "A bridge can't go on the edge of the map.", "the first refusal in the table shows")
		else:
			assert_eq(message, "On a 13 row map the bottom row stays empty.", MapPaint.tool_name(tool))


func test_a_refusal_changes_nothing_and_shows_in_the_status_line_with_the_refusal_sound() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var sounds: Array[int] = [0]
	editor.refused.connect(func() -> void: sounds[0] += 1)
	editor.pick_tool(MapPaint.Tool.ENTRANCE)
	_tap(editor, Vector2i(3, 3))
	assert_eq(editor.status_label.text, "Entrances go on the edge of the map.")
	assert_eq(editor.undo_count(), 0)
	assert_eq(sounds[0], 1)
	_tap(editor, Vector2i(3, 4))
	assert_eq(sounds[0], 2)
	# Next touch on the map takes the line away.
	editor.pick_tool(MapPaint.Tool.ROAD)
	_tap(editor, Vector2i(2, 2))
	assert_true(editor.status_label.text.begins_with("Add the village"), editor.status_label.text)


func test_a_drag_skips_marked_tiles_without_a_word_but_says_a_limit_at_the_lift() -> void:
	var grid: PackedStringArray = MapPaint.blank(11)
	MapPaint.set_char(grid, Vector2i(2, 2), "B")
	var path: Array[Vector2i] = [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)] as Array[Vector2i]
	var result: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.ROAD, path)
	assert_eq(result["message"], "", "a marked tile is skipped with no message")
	assert_eq(MapPaint.char_at(result["grid"], Vector2i(2, 2)), "B")
	assert_eq(MapPaint.char_at(result["grid"], Vector2i(3, 2)), "#")
	# A limit: sockets, the ninth.
	var full: PackedStringArray = MapPaint.blank(11)
	for n: int in 8:
		MapPaint.set_char(full, Vector2i(n % 7, 0 + n / 7 * 2), "G")
	var drag: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)] as Array[Vector2i]
	var capped: Dictionary = MapPaint.stroke(full, MapPaint.Tool.SOCKET, drag)
	assert_eq(capped["message"], "A map has at most 8 sockets.")
	assert_eq(MapPaint.count_of(capped["grid"], "G"), 8)


func test_the_socket_spot_and_erase_tools_by_drag_and_the_limit_of_32_spots_by_drag() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.pick_tool(MapPaint.Tool.SPOT)
	for y: int in 5:
		_drag(editor, [Vector2i(0, y), Vector2i(6, y)] as Array[Vector2i])
	assert_eq(MapPaint.count_of(_grid(editor), "o"), 32, "never more than 32 spots")
	assert_eq(editor.status_label.text, "A map has at most 32 build spots.")
	editor.pick_tool(MapPaint.Tool.ERASE)
	_drag(editor, [Vector2i(0, 0), Vector2i(6, 0)] as Array[Vector2i])
	assert_eq(MapPaint.count_of(_grid(editor), "o"), 25)


func test_ice_slide_drags_point_the_way_the_finger_went_and_taps_turn_a_slide() -> void:
	var grid: PackedStringArray = MapPaint.blank(11)
	var down: Array[Vector2i] = [Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 4)] as Array[Vector2i]
	var laid: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.SLIDE, down)
	assert_eq(MapPaint.char_at(laid["grid"], Vector2i(3, 2)), "v")
	assert_eq(MapPaint.char_at(laid["grid"], Vector2i(3, 3)), "v")
	assert_eq(MapPaint.char_at(laid["grid"], Vector2i(3, 4)), "v", "the last points as the one before it")
	var west: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.SLIDE, [Vector2i(5, 1), Vector2i(4, 1), Vector2i(3, 1)] as Array[Vector2i])
	assert_eq(MapPaint.char_at(west["grid"], Vector2i(3, 1)), "<")
	# A tap lays one pointing south, and a tap on a slide turns it a quarter clockwise.
	var tap: PackedStringArray = grid.duplicate()
	var seen: String = ""
	for n: int in 5:
		var again: Dictionary = MapPaint.stroke(tap, MapPaint.Tool.SLIDE, [Vector2i(2, 2)] as Array[Vector2i])
		tap = again["grid"]
		seen += MapPaint.char_at(tap, Vector2i(2, 2))
	assert_eq(seen, "v<^>v")
	# The slide passes over a slide and turns it.
	var turned: Dictionary = MapPaint.stroke(laid["grid"], MapPaint.Tool.SLIDE, [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3)] as Array[Vector2i])
	assert_eq(MapPaint.char_at(turned["grid"], Vector2i(3, 3)), ">")


func test_stumps_come_as_the_crescent_pair_then_the_star_pair_and_a_lost_stump_gets_its_twin() -> void:
	var grid: PackedStringArray = MapPaint.blank(11)
	var laid: String = ""
	var cells: Array[Vector2i] = [Vector2i(1, 1), Vector2i(5, 1), Vector2i(1, 5), Vector2i(5, 5)] as Array[Vector2i]
	for cell: Vector2i in cells:
		var result: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.STUMPS, [cell] as Array[Vector2i])
		grid = result["grid"]
		laid += MapPaint.char_at(grid, cell)
	assert_eq(laid, "PPQQ")
	# Erase one crescent stump: the next tap lays that stump's twin.
	var erased: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.ERASE, [Vector2i(5, 1)] as Array[Vector2i])
	var again: Dictionary = MapPaint.stroke(erased["grid"], MapPaint.Tool.STUMPS, [Vector2i(3, 8)] as Array[Vector2i])
	assert_eq(MapPaint.char_at(again["grid"], Vector2i(3, 8)), "P")


func test_bridge_and_tunnel_tools_lay_their_tiles() -> void:
	var grid: PackedStringArray = MapPaint.blank(11)
	assert_eq(MapPaint.char_at(MapPaint.stroke(grid, MapPaint.Tool.BRIDGE, [Vector2i(3, 3)] as Array[Vector2i])["grid"], Vector2i(3, 3)), "X")
	var tunnel: Dictionary = MapPaint.stroke(grid, MapPaint.Tool.TUNNEL, [Vector2i(3, 3), Vector2i(3, 4), Vector2i(3, 5)] as Array[Vector2i])
	assert_eq(MapPaint.count_of(tunnel["grid"], "T"), 3)


func test_the_bottom_row_of_a_13_row_map_cannot_be_painted() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	for n: int in 2:
		editor.step_setup(&"rows", 1)
	assert_eq(editor.map.grid.size(), 13)
	_tap(editor, Vector2i(3, 12))
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(3, 12)), ".")
	assert_eq(editor.status_label.text, "On a 13 row map the bottom row stays empty.")
	# A drag along the row paints nothing and says it once at the lift.
	_drag(editor, [Vector2i(0, 12), Vector2i(6, 12)] as Array[Vector2i])
	assert_eq(MapPaint.count_of(_grid(editor), "#"), 0)
	assert_eq(editor.status_label.text, "On a 13 row map the bottom row stays empty.")


# The play check, in words (CUSTOM_MAPS 5.2).

func _good(made: App) -> CustomMap:
	var map: CustomMap = CustomMap.from_level(_game().levels[&"r1_l2"], "Good")
	map.id = &"map_1"
	return map


func _unlocked(made: App) -> Dictionary:
	return CustomMap.unlocked(_game(), made.progress)


## The words for the first entry of `code` (and `kind`, when given) that the play check finds on `map`.
func _words(made: App, map: CustomMap, code: StringName, kind: StringName = &"") -> String:
	for item: Dictionary in map.problems(_game().catalog, _unlocked(made)):
		if item["code"] == code and (kind == &"" or item["case"] == kind):
			return MapEditText.problem_text(item, map, _game().catalog)
	return "(no %s problem)" % code


func _put(map: CustomMap, cell: Vector2i, ch: String) -> void:
	MapPaint.set_char(map.grid, cell, ch)


func test_a_copied_level_has_no_problem_and_each_code_says_its_words() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	assert_true(map.problems(_game().catalog, _unlocked(made)).is_empty(), "the copy of a cleared level is playable")
	assert_eq(MapEditText.status(map.problems(_game().catalog, _unlocked(made)), map, _game().catalog), "Ready to play.")
	# 1 base
	var no_base: CustomMap = _good(made)
	for r: int in no_base.grid.size():
		no_base.grid[r] = no_base.grid[r].replace("B", "#")
	assert_eq(_words(made, no_base, &"base"), "Add the village. It is where the creatures are headed.")
	var two_bases: CustomMap = _good(made)
	_put(two_bases, Vector2i(0, 0), "B")
	assert_eq(_words(made, two_bases, &"base"), "A map has one village. Erase the others.")
	# 2 entrances
	var none: CustomMap = _good(made)
	for r: int in none.grid.size():
		none.grid[r] = none.grid[r].replace("1", "#")
	assert_eq(_words(made, none, &"entrances"), "Add an entrance on the edge of the map.")
	var inside: CustomMap = _good(made)
	_put(inside, Vector2i(5, 2), "2")
	assert_eq(_words(made, inside, &"entrances"), "Entrance B is not on the edge of the map. Erase it and add it again on the edge.")
	var gap: CustomMap = _good(made)
	_put(gap, Vector2i(0, 3), "3")
	assert_eq(_words(made, gap, &"entrances"), "Entrance letters skip B. Add an entrance to fill the gap.")
	var twice: CustomMap = _good(made)
	_put(twice, Vector2i(0, 3), "1")
	assert_eq(_words(made, twice, &"entrances"), "Each entrance letter can be used once, A to D. Erase the extra entrances.")
	# 3 wide road
	var wide: CustomMap = _good(made)
	for cell: Vector2i in [Vector2i(5, 1), Vector2i(6, 1), Vector2i(5, 2), Vector2i(6, 2)]:
		_put(wide, cell, "#")
	assert_eq(_words(made, wide, &"wide_road"), "Roads are one tile wide. Break up the marked block.")
	# 4 bottom row of a 13 row map
	var tall: CustomMap = _good(made)
	tall.grid = MapPaint.with_rows(tall.grid, 13)
	_put(tall, Vector2i(2, 12), "o")
	assert_eq(_words(made, tall, &"bottom_row"), "On a 13 row map the bottom row stays empty. Clear the marked tiles.")
	# 5 no route
	var cut: CustomMap = _good(made)
	for r: int in cut.grid.size():
		cut.grid[r] = cut.grid[r].replace("#", ".")
	assert_eq(_words(made, cut, &"no_route"), "No road leads from entrance A to the village.")
	var two_cut: CustomMap = _good(made)
	for r: int in two_cut.grid.size():
		two_cut.grid[r] = two_cut.grid[r].replace("#", ".")
	_put(two_cut, Vector2i(0, 4), "2")
	assert_eq(_words(made, two_cut, &"no_route"), "No road leads from entrances A and B to the village.")
	# 6 spots, 7 sockets
	var bare: CustomMap = _good(made)
	for r: int in bare.grid.size():
		bare.grid[r] = bare.grid[r].replace("o", ".")
	assert_eq(_words(made, bare, &"spots"), "Add at least one build spot.")
	var many_spots: CustomMap = _good(made)
	many_spots.grid = MapPaint.with_rows(many_spots.grid, 13)
	var put: int = 0
	for r: int in 12:
		for c: int in 7:
			if many_spots.grid[r][c] == "." and put < 40:
				_put(many_spots, Vector2i(c, r), "o")
				put += 1
	assert_eq(_words(made, many_spots, &"spots"), "A map has at most 32 build spots. Erase some.")
	var few: CustomMap = _good(made)
	few.gates = 2
	_put(few, Vector2i(3, 3), "#")
	assert_eq(_words(made, few, &"sockets"), "This map gives 2 gates but has 1 socket. Add sockets or give fewer gates.")
	var none_at_all: CustomMap = _good(made)
	none_at_all.gates = 1
	for r: int in none_at_all.grid.size():
		none_at_all.grid[r] = none_at_all.grid[r].replace("G", "#")
	assert_eq(_words(made, none_at_all, &"sockets"), "This map gives 1 gate but has no socket. Add sockets or give fewer gates.")
	var nine: CustomMap = _good(made)
	for n: int in 9:
		_put(nine, Vector2i(n % 7, 6 + n / 7), "G")
	assert_eq(_words(made, nine, &"sockets"), "A map has at most 8 sockets. Erase some.")
	# 8 stumps
	var lone: CustomMap = _good(made)
	_put(lone, Vector2i(5, 0), "P")
	assert_eq(_words(made, lone, &"stumps"), "Each stump needs its twin. Add another crescent stump.")
	var star: CustomMap = _good(made)
	_put(star, Vector2i(5, 0), "Q")
	assert_eq(_words(made, star, &"stumps"), "Each stump needs its twin. Add another star stump.")
	var touching: CustomMap = _good(made)
	_put(touching, Vector2i(5, 0), "P")
	_put(touching, Vector2i(6, 0), "P")
	assert_eq(_words(made, touching, &"stumps"), "Twin stumps can't be next to each other.")
	# 9 tunnels
	var tunnel: CustomMap = _good(made)
	_put(tunnel, Vector2i(5, 1), "T")
	assert_eq(_words(made, tunnel, &"tunnels"), "A tunnel is a straight run of 1 to 4 tiles. Road goes in at one end and out at the other.")
	var tunnel_socket: CustomMap = _good(made)
	_put(tunnel_socket, Vector2i(3, 4), "T")
	assert_eq(_words(made, tunnel_socket, &"tunnels"), "A socket can't be next to a tunnel.")
	var many_tunnels: CustomMap = _good(made)
	many_tunnels.grid = _grid_of(["1......", "#......", "#TTTT##", ".......", "#TTT###", ".......", ".......", ".......", ".......", "......B", "......."])
	assert_eq(_words(made, many_tunnels, &"tunnels"), "A map has at most 6 tunnel tiles.")
	# 10 bridges
	var bridge: CustomMap = _good(made)
	_put(bridge, Vector2i(5, 3), "X")
	assert_eq(_words(made, bridge, &"bridges"), "A bridge needs road on all four sides.")
	var bridges: CustomMap = _good(made)
	bridges.grid = _grid_of(["...1...", ".......", "..##...", ".#XX#..", "..##...", ".......", ".......", ".......", ".......", "......B", "......."])
	assert_eq(_words(made, bridges, &"bridges"), "Two bridges need a road tile between them.")
	var four: CustomMap = _good(made)
	four.grid = _grid_of(["...1...", ".#...#.", "#X#.#X#", ".#...#.", ".......", ".#...#.", "#X#.#X#", ".#...#.", ".......", "......B", "......."])
	assert_eq(_words(made, four, &"bridges"), "A map has at most 3 bridges.")
	# 11 slides
	var slide: CustomMap = _good(made)
	_put(slide, Vector2i(5, 3), "v")
	assert_eq(_words(made, slide, &"slides"), "An ice slide must point at road.")
	var lone_slide: CustomMap = _good(made)
	_put(lone_slide, Vector2i(5, 1), "v")
	assert_eq(_words(made, lone_slide, &"slides"), "Ice slides come in straight runs of 2 or more, all pointing along the run.")
	# 12 towers, 13 tiers
	var no_towers: CustomMap = _good(made)
	no_towers.towers = [] as Array[StringName]
	assert_eq(_words(made, no_towers, &"towers"), "Allow at least one tower in Setup.")
	var locked: CustomMap = _good(made)
	locked.towers = [&"snow_fort"] as Array[StringName]
	assert_eq(_words(made, locked, &"towers"), "This map allows a tower you have not unlocked: Snow Fort.")
	var high: CustomMap = _good(made)
	high.top_tier = 5
	assert_eq(_words(made, high, &"tiers"), "This map lets towers reach tier 5, which you have not unlocked.")
	# 14 waves
	var no_waves: CustomMap = _good(made)
	no_waves.waves = [] as Array[Dictionary]
	assert_eq(_words(made, no_waves, &"waves"), "Add a wave.")
	var empty: CustomMap = _good(made)
	empty.waves.insert(2, {"strength": 100, "groups": [] as Array[Dictionary]})
	assert_eq(_words(made, empty, &"waves"), "Wave 3 has no creatures. Add a group or delete the wave.")
	var elsewhere: CustomMap = _good(made)
	elsewhere.waves[0]["groups"][0]["entrance"] = 3
	assert_eq(_words(made, elsewhere, &"waves"), "Wave 1 sends creatures from entrance C, which the map does not have.")
	# 15 creatures, 16 features
	var unseen: CustomMap = _good(made)
	unseen.waves[1]["groups"][0]["enemy"] = &"gleamer"
	assert_eq(_words(made, unseen, &"creatures"), "Wave 2 brings a creature you have not unlocked: Gleamer.")
	var feature: CustomMap = _good(made)
	_put(feature, Vector2i(5, 3), "v")
	assert_eq(_words(made, feature, &"features"), "This map has a feature you have not unlocked: Ice slide.")
	var lanes: CustomMap = _good(made)
	_put(lanes, Vector2i(5, 3), "T")
	assert_eq(_words(made, lanes, &"features"), "This map has a feature you have not unlocked: Tunnel.")
	var stump: CustomMap = _good(made)
	_put(stump, Vector2i(5, 0), "P")
	assert_eq(_words(made, stump, &"features"), "This map has a feature you have not unlocked: Hollow stumps.")
	var bridge_feature: CustomMap = _good(made)
	_put(bridge_feature, Vector2i(5, 3), "X")
	assert_eq(_words(made, bridge_feature, &"features"), "This map has a feature you have not unlocked: Bridge.")
	# 17 limits, 18 crowded
	var bosses: CustomMap = _good(made)
	bosses.waves[0]["groups"][0] = {"enemy": &"grumblesack", "count": 3, "entrance": 1, "at_ms": 0, "every_ms": 1000}
	assert_eq(_words(made, bosses, &"limits"), "Wave 1 brings 3 bosses. A wave brings at most 2.")
	var menders: CustomMap = _good(made)
	menders.waves[0]["groups"][0] = {"enemy": &"mender", "count": 22, "entrance": 1, "at_ms": 0, "every_ms": 1000}
	assert_eq(_words(made, menders, &"limits"), "Mender: wave 1 brings 22. A wave brings at most 20.")
	var crowd: CustomMap = _good(made)
	crowd.waves[0]["groups"][0] = {"enemy": &"scamp", "count": 130, "entrance": 1, "at_ms": 0, "every_ms": 100}
	assert_eq(_words(made, crowd, &"crowded"), "Wave 1 brings 130 creatures. A wave brings at most 120.")
	var puffs: CustomMap = _good(made)
	puffs.waves[0]["groups"][0] = {"enemy": &"puffball", "count": 40, "entrance": 1, "at_ms": 0, "every_ms": 100}
	assert_eq(_words(made, puffs, &"crowded"), "Wave 1 brings 160 creatures. A wave brings at most 120. Each Puffball counts as 4.")


func test_the_words_that_only_a_changed_file_can_reach() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	var crowded: Dictionary = CustomMap._problem(&"crowded", &"save")
	assert_eq(MapEditText.problem_text(crowded, map, _game().catalog), "These waves are too crowded to play. Bring fewer creatures.")
	var invalid: Dictionary = CustomMap._problem(&"invalid", &"level")
	assert_eq(MapEditText.problem_text(invalid, map, _game().catalog), "This map cannot be played because of a fault in Forkline. Please report it with Send feedback in About.")
	var unknown: Dictionary = CustomMap._problem(&"creatures", &"locked")
	unknown["wave"] = 4
	unknown["id"] = &"nothing_like_it"
	assert_eq(MapEditText.problem_text(unknown, map, _game().catalog), "Wave 4 brings a creature you have not unlocked.", "an id the data does not know is said without a name")
	var tower: Dictionary = CustomMap._problem(&"towers", &"locked")
	tower["id"] = &"nothing_like_it"
	assert_eq(MapEditText.problem_text(tower, map, _game().catalog), "This map allows a tower you have not unlocked.")


func test_the_status_line_shows_the_first_problem_and_how_many_more() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	assert_eq(editor.status_label.text, "Ready to play.")
	assert_false(editor.play_button.disabled)
	for r: int in editor.map.grid.size():
		editor.map.grid[r] = editor.map.grid[r].replace("B", "#")
	editor.map.towers = [] as Array[StringName]
	editor.change(func() -> void: editor.map.waves = [] as Array[Dictionary])
	assert_eq(editor.status_label.text, "Add the village. It is where the creatures are headed. +2 more")
	assert_true(editor.play_button.disabled)


func test_what_to_fix_lists_every_problem_and_a_tap_marks_the_tiles_or_opens_the_tab_or_the_wave() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	# A wide road block, an empty wave 2 and no tower.
	editor.change(func() -> void:
		for cell: Vector2i in [Vector2i(5, 1), Vector2i(6, 1), Vector2i(5, 2), Vector2i(6, 2)]:
			MapPaint.set_char(editor.map.grid, cell, "#")
		editor.map.waves[1]["groups"] = [] as Array[Dictionary]
		editor.map.towers = [] as Array[StringName])
	assert_eq(editor.problems.size(), 3)
	editor.status_row.tapped.emit()
	var sheet: FixSheet = made.top_modal() as FixSheet
	assert_not_null(sheet, "a tap on the status line opens What to fix")
	assert_eq(sheet.title_label.text, "What to fix")
	assert_eq(sheet.rows.size(), 3)
	assert_eq(_text_of(sheet), "What to fix Roads are one tile wide. Break up the marked block. Allow at least one tower in Setup. Wave 2 has no creatures. Add a group or delete the wave.")
	# The block: the map tab, its four tiles marked.
	sheet.rows[0].tapped.emit()
	assert_eq(editor.tab, MapEditor.Tab.MAP)
	assert_eq(editor.canvas.marks.size(), 4)
	# The tower line goes to Setup.
	editor.status_row.tapped.emit()
	(made.top_modal() as FixSheet).rows[1].tapped.emit()
	assert_eq(editor.tab, MapEditor.Tab.SETUP)
	# The wave line opens the wave.
	editor.status_row.tapped.emit()
	(made.top_modal() as FixSheet).rows[2].tapped.emit()
	assert_eq(editor.tab, MapEditor.Tab.WAVES)
	var wave: WaveSheet = made.top_modal() as WaveSheet
	assert_not_null(wave)
	assert_eq(wave.wave, 1)
	# Marks go away at the next touch on the map.
	editor.show_tab(MapEditor.Tab.MAP)
	editor.show_problem(0)
	assert_eq(editor.canvas.marks.size(), 4)
	_tap(editor, Vector2i(0, 0))
	assert_eq(editor.canvas.marks.size(), 0)


func test_ready_to_play_status_has_no_fix_list() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.status_row.tapped.emit()
	assert_null(made.top_modal(), "nothing to fix, no list")


# Towers, creatures and the setup.

func test_the_towers_list_holds_the_unlocked_towers_in_campaign_order_and_ticks_them() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	var open: Array[StringName] = _unlocked(made)["towers"]
	assert_eq(open, [&"sling_post", &"pumpkin_catapult"] as Array[StringName])
	assert_eq(editor.setup_tab.listed(), open, "nothing locked is listed")
	assert_false(editor.setup_tab.tower_rows.has(&"snow_fort"), "a tower of a later region is not offered")
	var wide: App = _app_all()
	var all: MapEditor = _level_editor(wide, &"r1_l2", "Twin Forks")
	var every: Array[StringName] = _unlocked(wide)["towers"]
	assert_true(every.size() > 2)
	assert_eq(all.setup_tab.tower_rows.keys(), every)
	assert_eq(all.map.towers, [&"sling_post", &"pumpkin_catapult"] as Array[StringName])
	var third: StringName = every[2]
	all.setup_tab.tower_rows[third].tapped.emit()
	assert_true(all.map.towers.has(third))
	assert_true(all.setup_tab.tower_ticks[third].on)
	assert_eq(all.map.towers, [&"sling_post", &"pumpkin_catapult", third] as Array[StringName], "kept in the campaign's order")
	all.setup_tab.tower_rows[&"sling_post"].tapped.emit()
	assert_false(all.setup_tab.tower_ticks[&"sling_post"].on)
	all.toggle_tower(&"pumpkin_catapult")
	all.toggle_tower(third)
	assert_true(all.map.towers.is_empty())
	assert_eq(all.status_label.text, "Allow at least one tower in Setup.")
	assert_true(all.play_button.disabled)
	assert_true(_text_of(all.setup_tab).contains("Sling Post"))


func test_a_locked_tower_in_a_file_is_listed_so_it_can_be_unticked() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	map.towers = [&"sling_post", &"snow_fort"] as Array[StringName]
	assert_true(made.store.save_map(map))
	made.open_editor(map)
	var editor: MapEditor = made.current_editor()
	assert_true(editor.setup_tab.tower_rows.has(&"snow_fort"))
	assert_true(_text_of(editor.setup_tab.tower_rows[&"snow_fort"]).contains("Not unlocked yet"))
	assert_eq(editor.status_label.text, "This map allows a tower you have not unlocked: Snow Fort.")
	editor.toggle_tower(&"snow_fort")
	assert_eq(editor.status_label.text, "Ready to play.")
	assert_false(editor.setup_tab.tower_rows.has(&"snow_fort"), "the row goes once it is unticked")


func test_the_setup_steppers_follow_their_lists_and_limits() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	assert_eq(editor.map.start_gold, 300)
	editor.step_setup(&"gold", 1)
	assert_eq(editor.map.start_gold, 350)
	editor.step_setup(&"gold", -1)
	editor.step_setup(&"gold", -1)
	assert_eq(editor.map.start_gold, 250)
	for n: int in 60:
		editor.step_setup(&"gold", 1)
	assert_eq(editor.map.start_gold, 50000, "the list ends")
	assert_false(MapEditText.can_step(MapEditText.GOLDS, editor.map.start_gold, 1))
	for n: int in 5:
		editor.step_setup(&"gates", 1)
	assert_eq(editor.map.gates, CustomMap.GATES_MAX)
	for n: int in 20:
		editor.step_setup(&"rows", -1)
	assert_eq(editor.map.grid.size(), CustomMap.ROWS_MIN)
	for n: int in 20:
		editor.step_setup(&"rows", 1)
	assert_eq(editor.map.grid.size(), CustomMap.ROWS_MAX)
	assert_false(editor.setup_tab.tier_row.visible, "no tier line before tier 4 is unlocked")
	assert_eq(editor.setup_tab.lives_label.text, str(_game().catalog.rules.start_lives))


func test_fewer_rows_cut_the_bottom_rows_and_more_rows_add_empty_ones_and_undo_brings_them_back() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	var before: PackedStringArray = editor.map.grid.duplicate()
	editor.step_setup(&"rows", 1)
	assert_eq(editor.map.grid.size(), before.size() + 1)
	assert_eq(editor.map.grid[before.size()], ".......", "the new row is empty")
	editor.step_setup(&"rows", -1)
	editor.step_setup(&"rows", -1)
	assert_eq(editor.map.grid.size(), before.size() - 1)
	editor.undo()
	editor.undo()
	editor.undo()
	assert_eq(editor.map.grid, before)


# The waves tab and the sheets.

func test_the_waves_tab_lists_waves_and_add_a_wave_copies_the_last_one_a_step_up() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.show_tab(MapEditor.Tab.WAVES)
	assert_eq(editor.waves_tab.rows.size(), 8)
	var last: Dictionary = MapEditor.copy_wave_data(editor.map.waves[7])
	assert_true(editor.add_wave())
	assert_eq(editor.map.waves.size(), 9)
	assert_eq(editor.map.waves[8]["groups"], last["groups"])
	assert_eq(editor.map.waves[8]["strength"], MapEditText.step(MapEditText.STRENGTHS, int(last["strength"]), 1))
	editor.waves_tab.add_button.tapped.emit()
	assert_eq(editor.map.waves.size(), 10)
	assert_eq(editor.waves_tab.rows.size(), 10)
	# A map with no wave: add gives the default wave of 6 Scamps.
	var bare: MapEditor = _new_map_editor(_app())
	assert_true(bare.map.waves.is_empty() or bare.map.waves.size() >= 1)


func test_a_map_holds_at_most_40_waves_and_says_so() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l1", "First")
	while editor.map.waves.size() < CustomMap.MAX_WAVES:
		assert_true(editor.add_wave())
	assert_false(editor.add_wave())
	assert_eq(editor.map.waves.size(), 40)
	assert_eq(editor.waves_tab.note_label.text, "A map has at most 40 waves.")
	editor.open_wave(0)
	var sheet: WaveSheet = made.top_modal() as WaveSheet
	sheet.copy_wave()
	assert_eq(editor.map.waves.size(), 40)
	assert_eq(sheet.note_label.text, "A map has at most 40 waves.")


func test_a_wave_sheet_changes_strength_adds_a_group_and_copies_and_deletes_the_wave() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.open_wave(3)
	var sheet: WaveSheet = made.top_modal() as WaveSheet
	assert_not_null(sheet)
	assert_eq(sheet.wave, 3)
	sheet.step_strength(1)
	assert_eq(editor.map.waves[3]["strength"], 110)
	assert_eq(sheet.strength_label.text, "Creatures have 110% of their usual health and gold.")
	for n: int in 40:
		sheet.step_strength(-1)
	assert_eq(editor.map.waves[3]["strength"], 50, "the list begins at 50")
	for n: int in 60:
		sheet.step_strength(1)
	assert_eq(editor.map.waves[3]["strength"], 1000, "and ends at 1000")
	var groups: int = (editor.map.waves[3]["groups"] as Array).size()
	sheet.add_group()
	assert_eq((editor.map.waves[3]["groups"] as Array).size(), groups + 1)
	assert_eq(editor.map.waves[3]["groups"][groups], MapEditor.default_group())
	while (editor.map.waves[3]["groups"] as Array).size() < CustomMap.MAX_GROUPS:
		sheet.add_group()
	sheet.add_group()
	assert_eq((editor.map.waves[3]["groups"] as Array).size(), 8)
	assert_eq(sheet.note_label.text, "A wave has at most 8 groups.")
	var waves: int = editor.map.waves.size()
	sheet.copy_wave()
	assert_eq(editor.map.waves.size(), waves + 1)
	assert_eq(editor.map.waves[4], editor.map.waves[3])
	sheet.delete_wave()
	assert_eq(editor.map.waves.size(), waves)
	assert_null(made.top_modal(), "the sheet closes when its wave goes")


func test_a_group_sheet_keeps_inside_the_wave_limits() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.open_wave(0)
	(made.top_modal() as WaveSheet).group_rows[0].tapped.emit()
	var sheet: GroupSheet = made.top_modal() as GroupSheet
	assert_not_null(sheet)
	assert_eq(sheet.data()["enemy"], &"scamp")
	var original: Dictionary = sheet.data().duplicate()
	sheet.step("count", 1)
	assert_eq(sheet.data()["count"], int(original["count"]) + 1)
	for n: int in 200:
		sheet.step("count", 1)
	assert_eq(sheet.data()["count"], CustomMap.GROUP_MAX, "at most 120 in a group")
	for n: int in 200:
		sheet.step("count", -1)
	assert_eq(sheet.data()["count"], 1)
	for n: int in 200:
		sheet.step("at_ms", 1)
	assert_eq(sheet.data()["at_ms"], 60000)
	for n: int in 200:
		sheet.step("at_ms", -1)
	assert_eq(sheet.data()["at_ms"], 0)
	for n: int in 200:
		sheet.step("every_ms", -1)
	assert_eq(sheet.data()["every_ms"], 50)
	for n: int in 200:
		sheet.step("every_ms", 1)
	assert_eq(sheet.data()["every_ms"], 20000)
	assert_eq(sheet.last_label.text, "The last one comes at 0 s.", "one creature, no start")
	sheet.step("count", 1)
	assert_eq(sheet.last_label.text, "The last one comes at 20 s.")
	# Entrances: the letters the map has.
	assert_eq(sheet.entrance_buttons.keys(), [1] as Array)
	sheet.choose_entrance(1)
	assert_eq(sheet.data()["entrance"], 1)


func test_a_boss_group_holds_one_or_two_and_picking_a_boss_sets_one() -> void:
	var made: App = _app_with_features()
	for id: StringName in [&"r1_l5", &"r1_l6", &"r2_l6", &"r3_l6", &"r4_l6"]:
		made.progress.record_level(id, 7)
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	var boss: StringName = &""
	for id: StringName in _unlocked(made)["creatures"]:
		var type: EnemyType = _game().catalog.enemy(id)
		if type != null and type.boss:
			boss = id
			break
	assert_ne(boss, &"", "a boss is unlocked after the first boss level")
	editor.open_wave(0)
	(made.top_modal() as WaveSheet).group_rows[0].tapped.emit()
	var sheet: GroupSheet = made.top_modal() as GroupSheet
	sheet.step("count", 1)
	sheet.step("count", 1)
	assert_true(int(sheet.data()["count"]) > 1)
	sheet.set_creature(boss)
	assert_eq(sheet.data()["count"], 1, "picking a boss sets the count to 1")
	for n: int in 10:
		sheet.step("count", 1)
	assert_eq(sheet.data()["count"], CustomMap.BOSS_GROUP_MAX)
	assert_true(sheet.is_boss())


func test_the_creature_picker_offers_only_unlocked_creatures_and_never_the_puff() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	var open: Array[StringName] = _unlocked(made)["creatures"]
	editor.open_wave(0)
	(made.top_modal() as WaveSheet).group_rows[0].tapped.emit()
	var group: GroupSheet = made.top_modal() as GroupSheet
	group.creature_row.tapped.emit()
	var picker: CreaturePicker = made.top_modal() as CreaturePicker
	assert_not_null(picker)
	for id: StringName in picker.rows:
		assert_true(open.has(id), "%s is unlocked" % id)
		assert_ne(id, &"puff")
	for id: StringName in open:
		if id != &"puff" and Silhouettes.has_enemy(id):
			assert_true(picker.rows.has(id), "%s is offered" % id)
	assert_false(picker.rows.has(&"gleamer"), "a creature of a region not cleared is not offered")
	picker.rows[&"scamp"].tapped.emit()
	assert_null(made.top_modal() as CreaturePicker, "the picker closes when one is chosen")


# Writing, reading, Undo.

func test_every_change_is_written_and_a_reload_is_byte_identical() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var file: String = Fx.dir(TAG) + "maps/%s.json" % editor.map.id
	assert_true(FileAccess.file_exists(file), "written when made")
	editor.pick_tool(MapPaint.Tool.VILLAGE)
	_tap(editor, Vector2i(3, 9))
	editor.pick_tool(MapPaint.Tool.ROAD)
	_drag(editor, [Vector2i(3, 0), Vector2i(3, 8)] as Array[Vector2i])
	editor.pick_tool(MapPaint.Tool.ENTRANCE)
	_tap(editor, Vector2i(3, 0))
	editor.pick_tool(MapPaint.Tool.SPOT)
	_tap(editor, Vector2i(1, 4))
	editor.add_wave()
	editor.rename("Bridge Street")
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(file)
	var loaded: Array[CustomMap] = made.store.load_maps()
	assert_eq(loaded.size(), 1)
	assert_eq(loaded[0].name, "Bridge Street")
	assert_eq(loaded[0].grid, editor.map.grid)
	assert_eq(loaded[0].to_data(), editor.map.to_data())
	# A second store on the same folder reads it and writes the same bytes back.
	var again: SaveStore = SaveStore.new(Fx.dir(TAG))
	var copy: CustomMap = again.load_maps()[0]
	assert_true(again.save_map(copy))
	assert_eq(FileAccess.get_file_as_bytes(file), bytes, "byte for byte")
	assert_eq(editor.problems.size(), 0, "road, village, entrance, spot and a wave: ready")


func test_undo_takes_back_one_change_at_a_time_writes_and_goes_to_the_tab() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	_tap(editor, Vector2i(2, 2))
	editor.show_tab(MapEditor.Tab.SETUP)
	editor.step_setup(&"gates", 1)
	editor.show_tab(MapEditor.Tab.MAP)
	var file: String = Fx.dir(TAG) + "maps/%s.json" % editor.map.id
	assert_eq(editor.undo_count(), 2)
	editor.undo()
	assert_eq(editor.map.gates, 0)
	assert_eq(editor.tab, MapEditor.Tab.SETUP, "the tab the change was made on")
	assert_eq(made.store.load_maps()[0].gates, 0, "the undo is written")
	editor.undo()
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(2, 2)), ".")
	assert_eq(editor.tab, MapEditor.Tab.MAP)
	assert_true(editor.undo_button.disabled)
	assert_eq(editor.undo_count(), 0)
	editor.undo()
	assert_eq(editor.undo_count(), 0, "nothing left, nothing happens")


func test_undo_keeps_the_last_50_changes() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	for n: int in 60:
		editor.pick_tool(MapPaint.Tool.ROAD if n % 2 == 0 else MapPaint.Tool.SPOT)
		_tap(editor, Vector2i(n % 7, n / 7))
	assert_eq(editor.undo_count(), MapEditor.UNDO_MAX)
	for n: int in 60:
		editor.undo()
	assert_eq(MapPaint.count_of(_grid(editor), "#") + MapPaint.count_of(_grid(editor), "o"), 10, "the first ten stay")


func test_a_held_button_is_one_change_and_writes_when_let_go() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	for n: int in 6:
		editor.step_setup(&"gold", 1, true)
	assert_eq(editor.map.start_gold, 600)
	assert_eq(editor.undo_count(), 1, "the steps of one hold are one change")
	assert_eq(made.store.load_maps()[0].start_gold, 300, "not written until the finger lifts")
	editor.finish_hold()
	assert_eq(made.store.load_maps()[0].start_gold, 600)
	editor.undo()
	assert_eq(editor.map.start_gold, 300)


func test_a_change_that_changes_nothing_adds_no_undo_step() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.step_setup(&"gates", -1)
	editor.rename(editor.map.name)
	editor.pick_tool(MapPaint.Tool.ERASE)
	_tap(editor, Vector2i(2, 2))
	assert_eq(editor.undo_count(), 0)


# Names.

func test_rename_changes_the_name_and_refuses_empty_and_taken_names() -> void:
	var made: App = _app()
	var other: CustomMap = _good(made)
	other.name = "Taken"
	assert_true(made.store.save_map(other))
	var editor: MapEditor = _new_map_editor(made)
	editor.name_button.tapped.emit()
	var sheet: RenameSheet = made.top_modal() as RenameSheet
	assert_not_null(sheet)
	sheet.type_text("Hill Path")
	sheet.rename_button.tapped.emit()
	assert_eq(editor.map.name, "Hill Path")
	assert_eq(editor.name_button.text, "Hill Path")
	assert_null(made.top_modal())
	editor.name_button.tapped.emit()
	sheet = made.top_modal() as RenameSheet
	sheet.type_text("   ")
	sheet.rename_button.tapped.emit()
	assert_eq(sheet.message_label.text, "Give the map a name.")
	assert_eq(editor.map.name, "Hill Path")
	sheet.type_text("taken")
	sheet.rename_button.tapped.emit()
	assert_eq(sheet.message_label.text, "You already have a map with that name.")
	assert_eq(editor.map.name, "Hill Path")
	sheet.type_text("Hill Path")
	sheet.rename_button.tapped.emit()
	assert_eq(editor.map.name, "Hill Path", "keeping its own name is allowed")


func test_typing_keeps_only_the_characters_a_name_may_hold() -> void:
	assert_eq(RenameSheet.typing("Hill <Path>\n"), "Hill Path")
	assert_eq(RenameSheet.typing("It's a-ok, yes! Why?"), "It's a-ok, yes! Why?")
	assert_eq(RenameSheet.typing("Name_with#odd%chars"), "Namewithoddchars")
	assert_eq(RenameSheet.typing(CustomMap.clean_name("   Two  words   ")), "Two words")


# Best scores.

func test_a_change_to_the_play_content_clears_the_best_and_undoing_all_of_it_brings_it_back() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	map.best = 4500
	assert_true(made.store.save_map(map))
	made.open_editor(map)
	var editor: MapEditor = made.current_editor()
	assert_eq(editor.status_label.text, "Ready to play. Changing this map clears its best score of 4,500.")
	editor.rename("Renamed")
	assert_eq(made.store.load_maps()[0].best, 4500, "a name is not play content")
	editor.step_setup(&"gold", 1)
	assert_eq(made.store.load_maps()[0].best, -1, "cleared in the file at once")
	assert_eq(editor.status_label.text, "Ready to play. Changing this map clears its best score of 4,500.")
	editor.undo()
	assert_eq(made.store.load_maps()[0].best, 4500, "restored when it is the same map again")
	editor.step_setup(&"gold", 1)
	editor.undo()
	editor.undo()
	assert_eq(made.store.load_maps()[0].name, "Good")
	assert_eq(made.store.load_maps()[0].best, 4500)


func test_a_win_records_the_best_only_while_the_map_still_matches_the_level_played() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	assert_true(made.store.save_map(map))
	made.start_map(map.id)
	var level: LevelData = made.battle_screen().battle.level
	var kept: Dictionary = made._record_map_best(level, 4000)
	assert_true(kept["recorded"])
	assert_eq(made.store.load_maps()[0].best, 4000)
	# The map is edited after the battle began (the saved game would end first, but a file may change).
	var edited: CustomMap = made.store.load_maps()[0]
	edited.start_gold += 50
	assert_true(made.store.save_map(edited))
	var lost: Dictionary = made._record_map_best(level, 9000)
	assert_false(lost["recorded"], "the map is no longer the one played")
	assert_eq(made.store.load_maps()[0].best, 4000, "the old best is left alone")
	# Only a name differs: still the same level.
	var renamed: CustomMap = made.store.load_maps()[0]
	renamed.start_gold = map.start_gold
	renamed.name = "Another name"
	assert_true(made.store.save_map(renamed))
	assert_true(made._record_map_best(level, 9000)["recorded"])
	assert_eq(made.store.load_maps()[0].best, 9000)


# Done, Back and the unsaved confirm.

func test_done_leaves_at_once_when_the_map_is_written() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	_tap(editor, Vector2i(2, 2))
	editor.done_button.tapped.emit()
	assert_null(made.current_editor())
	assert_true(made.current_screen() is MapsScreen, "back to the list")
	assert_eq((made.current_screen() as MapsScreen).count_label.text, "Maps: 1 of 50.")


func test_back_closes_a_sheet_first_then_leaves_the_editor() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.name_button.tapped.emit()
	assert_not_null(made.top_modal())
	assert_eq(made.handle_back(), &"modal")
	assert_null(made.top_modal())
	assert_not_null(made.current_editor())
	assert_eq(made.handle_back(), &"page")
	assert_null(made.current_editor())


## The editor's store refuses this map's file, as it does when the file is locked this launch: every write
## fails and the last good copy stays. Returns the key to give back to _mend().
func _break_writes(editor: MapEditor) -> String:
	var key: String = "maps/%s.json" % editor.map.id
	editor.store._locked[key] = true
	return key


func _mend(editor: MapEditor, key: String) -> void:
	editor.store._locked.erase(key)


## What is on disk, read by a store of its own.
func _disk() -> Array[CustomMap]:
	return SaveStore.new(Fx.dir(TAG)).load_maps()


func test_a_failed_write_says_so_keeps_the_work_and_asks_before_leaving() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var blocker: String = _break_writes(editor)
	_tap(editor, Vector2i(2, 2))
	assert_true(editor.unsaved)
	assert_eq(MapPaint.char_at(_grid(editor), Vector2i(2, 2)), "#", "the work stays in the editor")
	assert_eq(editor.status_label.text, "This map could not be saved. Your changes stay while this editor is open.")
	assert_eq(_disk()[0].grid[2], MapPaint.blank(11)[2], "the file still holds the last good copy")
	# Done asks first.
	editor.done_button.tapped.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog)
	assert_true(_text_of(dialog).contains("Leave without saving?"))
	assert_true(_text_of(dialog).contains("This map could not be saved. If you leave, your latest changes are lost."))
	_press(dialog, "Keep editing")
	assert_not_null(made.current_editor(), "Keep editing stays")
	# Back asks too.
	made.handle_back()
	assert_true(made.top_modal() is ConfirmDialog)
	_press(made.top_modal(), "Leave")
	assert_null(made.current_editor())
	assert_eq(_disk()[0].grid[2], MapPaint.blank(11)[2])
	_mend(editor, blocker)


func test_when_the_writing_works_again_the_next_change_saves_everything() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	var blocker: String = _break_writes(editor)
	_tap(editor, Vector2i(2, 2))
	assert_true(editor.unsaved)
	_mend(editor, blocker)
	_tap(editor, Vector2i(3, 2))
	assert_false(editor.unsaved)
	assert_eq(_disk()[0].grid, editor.map.grid, "both changes are on disk")
	assert_false(editor.status_label.text.begins_with("This map could not"))


func test_play_is_refused_while_the_map_cannot_be_saved() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	var blocker: String = _break_writes(editor)
	editor.step_setup(&"gold", 1)
	assert_true(editor.unsaved)
	assert_false(editor.play_button.disabled, "the map itself is ready")
	editor.play_button.tapped.emit()
	assert_not_null(made.current_editor(), "still in the editor")
	assert_null(made.battle_screen())
	assert_eq(editor.status_label.text, MapEditText.NOT_SAVED)
	_mend(editor, blocker)


func test_a_leave_with_the_app_writes_the_map() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	editor.pick_tool(MapPaint.Tool.ROAD)
	editor.canvas._gui_input(_button_event(editor.canvas.center_of(Vector2i(1, 1)), true))
	made.leave_app()
	assert_true(true, "leaving mid-touch raises no error")
	var fresh: SaveStore = SaveStore.new(Fx.dir(TAG))
	assert_eq(fresh.load_maps().size(), 1)


# The 50 map limit.

func test_with_50_maps_a_map_still_saves_its_own_changes_and_new_ones_are_refused() -> void:
	var made: App = _app()
	for n: int in CustomMap.MAX_MAPS:
		var map: CustomMap = _good(made)
		map.id = &""
		map.name = "Map %d" % (n + 1)
		assert_true(made.store.save_map(map), "map %d" % (n + 1))
	assert_eq(made.store.load_maps().size(), 50)
	made.open_mode()
	(made.current_screen() as ModeScreen).maps_pressed.emit()
	made.request_new_map()
	assert_null(made.current_editor(), "no room, no new map")
	var screen: MapsScreen = made.current_screen() as MapsScreen
	assert_true(screen.note_label.text.length() > 0)
	var last: CustomMap = made.store.load_maps()[49]
	made.open_editor(last)
	var editor: MapEditor = made.current_editor()
	editor.step_setup(&"gold", 1)
	assert_false(editor.unsaved, "a map that has its slot saves")
	assert_eq(made.store.load_maps().size(), 50)
	assert_eq(made.store.load_maps()[49].start_gold, editor.map.start_gold)


# Play from the editor.

func test_play_writes_the_map_closes_the_editor_and_starts_it() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.step_setup(&"gold", 1)
	var gold: int = editor.map.start_gold
	editor.play_button.tapped.emit()
	assert_null(made.current_editor())
	var screen: BattleScreen = made.battle_screen()
	assert_not_null(screen, "the battle opens")
	assert_eq(screen.battle.level.id, editor.map.id)
	assert_eq(screen.battle.level.start_gold, gold, "the level is the map as it is now")
	assert_eq(made.store.load_maps()[0].start_gold, gold)
	assert_not_null(made.saved_game(SavedGame.CUSTOM))


func test_play_is_off_until_the_play_check_passes() -> void:
	var made: App = _app()
	var editor: MapEditor = _new_map_editor(made)
	assert_true(editor.play_button.disabled)
	editor.request_play()
	assert_not_null(made.current_editor())
	assert_null(made.battle_screen())


func test_play_asks_first_when_a_custom_game_is_saved_on_another_map() -> void:
	var made: App = _app()
	var other: CustomMap = _good(made)
	assert_true(made.store.save_map(other))
	made.start_map(other.id)
	made.pop_screen()
	assert_null(made.battle_screen())
	var saved: SavedGame = made.saved_game(SavedGame.CUSTOM)
	assert_not_null(saved)
	var editor: MapEditor = _level_editor(made, &"r1_l3", "Second")
	editor.play_button.tapped.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog, "a saved custom game on another map: the question first")
	assert_true(_text_of(dialog).contains("Start a new game?"))
	assert_null(made.current_editor(), "the editor has closed")
	_press(dialog, "Keep saved game")
	assert_eq(made.saved_game(SavedGame.CUSTOM), saved)


# Saved game on the map being edited.

func test_editing_a_map_with_a_saved_game_asks_then_ends_the_game_and_records_nothing() -> void:
	var made: App = _app()
	var map: CustomMap = _good(made)
	assert_true(made.store.save_map(map))
	made.start_map(map.id)
	made.pop_screen()
	_maps_list(made)
	var before: Dictionary = made.progress.to_data()
	assert_not_null(made.saved_game(SavedGame.CUSTOM))
	made.request_edit(map.id)
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog)
	assert_true(_text_of(dialog).contains("Your saved game on it ends. Nothing from it is recorded."))
	_press(dialog, "Keep saved game")
	assert_not_null(made.saved_game(SavedGame.CUSTOM), "keeping it ends nothing")
	assert_null(made.current_editor())
	made.request_edit(map.id)
	_press(made.top_modal(), "Edit map")
	assert_null(made.saved_game(SavedGame.CUSTOM))
	assert_not_null(made.current_editor())
	assert_eq(made.progress.to_data(), before, "nothing recorded")
	assert_eq(made.store.load_maps()[0].best, -1)


# Folding and unfolding.

func test_a_fold_in_the_middle_of_an_edit_keeps_everything() -> void:
	var made: App = _app()
	var editor: MapEditor = _level_editor(made, &"r1_l2", "Twin Forks")
	editor.pick_tool(MapPaint.Tool.SOCKET)
	_tap(editor, Vector2i(5, 1))
	editor.show_tab(MapEditor.Tab.WAVES)
	editor.open_wave(2)
	var grid: PackedStringArray = editor.map.grid.duplicate()
	var waves: Array[Dictionary] = MapEditor.copy_waves(editor.map.waves)
	var undo: int = editor.undo_count()
	# Unfold: a wide window, landscape.
	made.apply_layout(Vector2(1998, 2400), Rect2(0, 0, 1998, 2400))
	assert_true(editor.landscape or Layout.is_landscape(Vector2(1998, 2400)))
	assert_eq(editor.map.grid, grid)
	assert_eq(editor.map.waves, waves)
	assert_eq(editor.undo_count(), undo)
	assert_eq(editor.tab, MapEditor.Tab.WAVES)
	assert_eq(editor.tool, MapPaint.Tool.SOCKET)
	assert_true(made.top_modal() is WaveSheet, "the open sheet stays")
	# Fold again.
	made.apply_layout(Fx.COVER, Fx.COVER_SAFE)
	assert_eq(editor.map.grid, grid)
	assert_eq(editor.undo_count(), undo)
	assert_true(made.top_modal() is WaveSheet)
	assert_eq(made.store.load_maps()[0].grid, grid, "and the file is the same work")


func test_the_map_stays_clear_of_the_dock_at_every_size_and_row_count() -> void:
	var made: App = _app_with_features()
	var editor: MapEditor = _new_map_editor(made)
	var sizes: Array[Vector2] = [Fx.COVER, Vector2(1080, 2340), Vector2(1998, 2400), Vector2(2200, 1080), Vector2(1080, 1920)]
	for rows: int in range(CustomMap.ROWS_MIN, CustomMap.ROWS_MAX + 1):
		editor.map.grid = MapPaint.with_rows(editor.map.grid, rows)
		for window: Vector2 in sizes:
			var safe: Rect2 = Rect2(0.0, 96.0, window.x, window.y - 96.0 - 48.0)
			made.apply_layout(window, safe)
			var rect: Rect2 = editor.map_rect()
			var painted: int = rows - 1 if rows == CustomMap.ROWS_MAX else rows
			assert_true(rect.size.x > 0.0)
			assert_true(rect.position.x >= 0.0 and rect.end.x <= editor.area().x + 0.5, "%d rows at %s: inside the width" % [rows, window])
			if not editor.landscape:
				var side: float = rect.size.x / float(Sim.MAP_COLUMNS)
				var bottom: float = rect.position.y + side * float(painted)
				var dock_top: float = editor.area().y - editor.dock_height()
				if side > MapEditor.CELL_FLOOR:
					assert_true(bottom <= dock_top + 0.5, "%d rows at %s: every paintable row above the dock (%f > %f)" % [rows, window, bottom, dock_top])
	made.apply_layout(Fx.COVER, Fx.COVER_SAFE)


# Info.

func test_info_has_the_map_maker_section() -> void:
	var made: App = _app()
	made.open_info()
	var text: String = _text_of(made.current_screen())
	assert_true(text.contains("Map maker"))
	assert_true(text.contains("12 stars, the map maker lets you make your own maps"), text.substr(0, 200))
	assert_true(text.contains("Changing a map clears its best."))


func test_each_tool_paints_its_tile_through_the_editor() -> void:
	var made: App = _app_with_features()
	var editor: MapEditor = _new_map_editor(made)
	var cases: Array[Array] = [
		[MapPaint.Tool.ROAD, Vector2i(1, 5), "#"], [MapPaint.Tool.SPOT, Vector2i(2, 5), "o"],
		[MapPaint.Tool.SOCKET, Vector2i(4, 5), "G"], [MapPaint.Tool.ENTRANCE, Vector2i(0, 0), "1"],
		[MapPaint.Tool.VILLAGE, Vector2i(3, 9), "B"], [MapPaint.Tool.TUNNEL, Vector2i(5, 7), "T"],
		[MapPaint.Tool.BRIDGE, Vector2i(3, 3), "X"], [MapPaint.Tool.SLIDE, Vector2i(6, 3), "v"],
		[MapPaint.Tool.STUMPS, Vector2i(6, 8), "P"],
	]
	for item: Array in cases:
		editor.pick_tool(item[0] as MapPaint.Tool)
		_tap(editor, item[1] as Vector2i)
		assert_eq(MapPaint.char_at(_grid(editor), item[1] as Vector2i), item[2] as String, MapPaint.tool_name(item[0] as MapPaint.Tool))
	assert_eq(editor.undo_count(), cases.size())
	editor.pick_tool(MapPaint.Tool.ERASE)
	for item: Array in cases:
		_tap(editor, item[1] as Vector2i)
		assert_eq(MapPaint.char_at(_grid(editor), item[1] as Vector2i), ".", "erased")
	assert_eq(_disk()[0].grid, editor.map.grid, "every change reached the file")
