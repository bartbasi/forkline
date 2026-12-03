# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U14b: the map editor on maps of 8, 10 and 13 rows at the Fold5 cover, the Fold5
## inner screen and an ordinary 1080 x 2400 phone, with the Map, Waves and Setup tabs, a map with every
## feature, the play check marks, and the wave, group, creature, rename and What to fix sheets. Needs a
## display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u14b.gd -- --out=<folder>
##
## Files: ui_editor_<what>_<size>.png.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
]
## Every feature on one map: a tunnel, a bridge, an ice slide, a pair of stumps, a socket.
const FEATURE_GRID: Array[String] = [
	"..1....", ".o.....", ".##X##.", ".#.#.o.", ".#.#...", ".#.T...", "o#.T.o.", ".#.#...", ".###v..",
	"...Pv..", ".Q.#B..", ".o.P.Q.", ".......",
]

var _out: String = ""
var _theme: Theme
var _game: GameData
var _progress: Progress


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u14b.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	_theme = UiTheme.build()
	_game = Fx.BattleFixtures.game()
	_progress = Progress.new()
	for id: StringName in _game.levels:
		_progress.record_level(id, 7)
	for entry: Array in SIZES:
		var size: Vector2 = entry[0] as Vector2
		var safe: Rect2 = entry[1] as Rect2
		var label: String = entry[2] as String
		for rows: int in [8, 10, 13]:
			if label == "phone" and rows == 8:
				continue
			await _editor_shot(size, safe, label, "map_%d_rows" % rows, rows, MapEditor.Tab.MAP, false)
		await _editor_shot(size, safe, label, "features", 13, MapEditor.Tab.MAP, true)
		await _editor_shot(size, safe, label, "waves", 10, MapEditor.Tab.WAVES, false)
		await _editor_shot(size, safe, label, "setup", 10, MapEditor.Tab.SETUP, false)
		await _marks_shot(size, safe, label)
		await _sheet_shots(size, safe, label)
	Fx.remove_all()
	print("done")
	quit(0)


func _host(size: Vector2) -> Array:
	var host: SubViewport = SubViewport.new()
	host.size = Vector2i(size)
	host.transparent_bg = false
	host.disable_3d = true
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = _theme
	host.add_child(holder)
	var backdrop: Backdrop = Backdrop.new()
	backdrop.z_index = -10
	holder.add_child(backdrop)
	return [host, holder]


func _settle(count: int = 20) -> void:
	for i: int in count:
		await process_frame


func _shot(host: Array, name: String) -> void:
	await _settle(8)
	await RenderingServer.frame_post_draw
	var img: Image = (host[0] as SubViewport).get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])


func _make(rows: int, features: bool) -> MapEditor:
	var store: SaveStore = SaveStore.new(Fx.dir("u14b_shots"))
	var map: CustomMap = CustomMap.from_level(_game.levels[&"r1_l2"], "Hill Path")
	if rows != map.grid.size():
		map.grid = MapPaint.with_rows(map.grid, rows)
	if features:
		map.grid = PackedStringArray(FEATURE_GRID)
	map.id = &""
	store.save_map(map)
	return MapEditor.new(map, _game, _progress, store)


func _editor_shot(size: Vector2, safe: Rect2, label: String, what: String, rows: int, tab: int, features: bool) -> void:
	var host: Array = _host(size)
	var editor: MapEditor = _make(rows, features)
	(host[1] as Control).add_child(editor)
	editor.apply_layout(size, safe)
	editor.show_tab(tab)
	if tab == MapEditor.Tab.WAVES:
		while editor.map.waves.size() < 12:
			editor.add_wave()
	await _shot(host, "ui_editor_%s_%s" % [what, label])
	(host[0] as Node).queue_free()
	await process_frame


## A map the play check refuses: a wide block of road and a wave with no creatures. The block is marked.
func _marks_shot(size: Vector2, safe: Rect2, label: String) -> void:
	var host: Array = _host(size)
	var editor: MapEditor = _make(10, false)
	(host[1] as Control).add_child(editor)
	editor.apply_layout(size, safe)
	editor.change(func() -> void:
		for cell: Vector2i in [Vector2i(5, 1), Vector2i(6, 1), Vector2i(5, 2), Vector2i(6, 2)]:
			MapPaint.set_char(editor.map.grid, cell, "#")
		editor.map.waves[1]["groups"] = [] as Array[Dictionary])
	editor.show_problem(0)
	await _shot(host, "ui_editor_marks_%s" % label)
	(host[0] as Node).queue_free()
	await process_frame


func _sheet_shots(size: Vector2, safe: Rect2, label: String) -> void:
	var editor: MapEditor = _make(10, false)
	editor.apply_layout(size, safe)
	editor.change(func() -> void:
		editor.map.waves[1]["groups"] = [] as Array[Dictionary]
		for n: int in 3:
			(editor.map.waves[0]["groups"] as Array).append(MapEditor.default_group()))
	var sheets: Dictionary[String, EditSheet] = {
		"wave": WaveSheet.new(editor, 0),
		"group": GroupSheet.new(editor, 0, 0),
		"creatures": CreaturePicker.new(editor.catalog, editor.unlocked["creatures"], &"scamp"),
		"rename": RenameSheet.new("Hill Path", ["Other"] as Array[String]),
		"fix": FixSheet.new([MapEditText.problem_text(editor.problems[0], editor.map, editor.catalog)] as Array[String]),
	}
	for key: String in sheets:
		var host: Array = _host(size)
		var sheet: EditSheet = sheets[key]
		(host[1] as Control).add_child(sheet)
		sheet.apply_layout(size, safe)
		await _shot(host, "ui_editor_sheet_%s_%s" % [key, label])
		(host[0] as Node).queue_free()
		await process_frame
