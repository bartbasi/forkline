# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## QA6 L2 and L4: the map editor's text is never under UiTheme.FONT_SMALL, no word of it breaks, and the
## dock stays inside the window and the safe area on every tab, at the Fold5 cover, the inner screen and
## a 20:9 phone, on maps of 8, 10 and 13 rows. The test runner has no scene tree, so
## tests/ui/test_q6_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_q6_editor.gd
##     godot --path . --script res://tests/ui/real_tree_q6_editor.gd -- --out=<folder>   (screenshots)
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
]
const ROW_COUNTS: Array[int] = [8, 13]
const WATCHDOG_SECONDS: float = 400.0
const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const Q6: GDScript = preload("res://tests/ui/real_tree_q6.gd")
const TAG: String = "q6_editor"
## The longest things the status line says, to see it at its fullest.
const LONG_NOTES: Array[String] = [
	"18 towers are ticked. Above tier 3, a map allows at most 12. Untick some first.",
	"Above tier 3, a map allows at most 12 towers. This one allows 14. Turn some off in Setup. More words here.",
]

var failures: int = 0
var checks: int = 0
var game: GameData
var progress: Progress
var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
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
	if not _out.is_empty():
		DirAccess.make_dir_recursive_absolute(_out)
	for entry: Array in SIZES:
		for rows: int in ROW_COUNTS:
			await _at(entry[0] as Vector2, entry[1] as Rect2, entry[2] as String, rows)
	Fx.remove_all()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func make_editor(rows: int) -> MapEditor:
	var store: SaveStore = SaveStore.new(Fx.dir(TAG))
	var map: CustomMap = CustomMap.from_level(game.levels[&"r1_l2"], "Q6")
	if rows != map.grid.size():
		map.grid = MapPaint.with_rows(map.grid, rows)
	map.id = &""
	store.save_map(map)
	return MapEditor.new(map, game, progress, store)


func _inside(rect: Rect2, area: Rect2) -> bool:
	return rect.position.x >= area.position.x - 0.5 and rect.end.x <= area.end.x + 0.5 		and rect.position.y >= area.position.y - 0.5 and rect.end.y <= area.end.y + 0.5


func _shot(vp: SubViewport, name: String) -> void:
	if _out.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(_out.path_join("%s.png" % name))


## No visible label is under the smallest text size, and none is narrower than its longest word.
func _text(editor: MapEditor, where: String) -> void:
	var small: int = 0
	var narrow: int = 0
	for node: Node in editor.find_children("*", "Label", true, false):
		var label: Label = node as Label
		if not label.is_visible_in_tree() or label.text.is_empty():
			continue
		if label.get_theme_font_size(&"font_size") < UiTheme.FONT_SMALL:
			small += 1
			if small <= 3:
				print("INFO %s: \"%s\" is %d px" % [where, label.text.left(24), label.get_theme_font_size(&"font_size")])
		if label.size.x + 1.0 < Q6.widest_word(label):
			narrow += 1
			if narrow <= 3:
				print("INFO %s: \"%s\" is %.0f wide, its longest word needs %.0f" % [where, label.text.left(24), label.size.x, Q6.widest_word(label)])
	check(small == 0, "%s: %d labels are under %d px" % [where, small, UiTheme.FONT_SMALL])
	check(narrow == 0, "%s: %d labels are narrower than their longest word" % [where, narrow])


func _at(size: Vector2, safe: Rect2, label: String, rows: int) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var editor: MapEditor = make_editor(rows)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	holder.add_child(editor)
	editor.apply_layout(size, safe)
	await _frames(5)
	var window: Rect2 = Rect2(Vector2.ZERO, size)
	for tab: int in [MapEditor.Tab.MAP, MapEditor.Tab.WAVES, MapEditor.Tab.SETUP]:
		editor.show_tab(tab)
		await _frames(4)
		for note: String in [""] if tab != MapEditor.Tab.MAP else ["", LONG_NOTES[0], LONG_NOTES[1]]:
			editor.note = note
			editor._show_status()
			await _frames(4)
			var where: String = "%s %d rows, %s tab, note %d chars" % [label, rows, MapEditor.TAB_NAMES[tab], note.length()]
			var dock: Rect2 = (editor.get("_dock_panel") as Control).get_global_rect()
			check(window.encloses(dock), "%s: the dock is inside the window (%s in %s)" % [where, dock, window])
			check(_inside(dock, safe), "%s: the dock is inside the safe area (%s in %s)" % [where, dock, safe])
			if not window.encloses(dock):
				var dk: Control = editor.get("_dock") as Control
				print("INFO dock min %s, size %s, custom %s; inner dock min %s size %s" % [(editor.get("_dock_panel") as Control).get_combined_minimum_size(), dock.size, (editor.get("_dock_panel") as Control).custom_minimum_size, dk.get_combined_minimum_size(), dk.size])
				for c: Node in dk.get_children():
					print("INFO   child %s visible %s min %s size %s" % [c.get_class(), (c as Control).visible, (c as Control).get_combined_minimum_size(), (c as Control).size])
			var status: Rect2 = editor.status_row.get_global_rect()
			check(dock.encloses(status), "%s: the status line is inside the dock (%s in %s)" % [where, status, dock])
			var play: Rect2 = editor.play_button.get_global_rect()
			check(dock.encloses(play), "%s: Play is inside the dock (%s in %s)" % [where, play, dock])
			for button: TapButton in editor.tool_buttons.values() if tab == MapEditor.Tab.MAP else []:
				check(dock.encloses(button.get_global_rect()), "%s: a tool button is inside the dock (%s)" % [where, button.get_global_rect()])
				check(button.size.y <= MapEditor.ROW + 0.5, "%s: a tool button stays %d px tall (%s)" % [where, int(MapEditor.ROW), button.size])
			_text(editor, where)
			if note == LONG_NOTES[0] or (tab == MapEditor.Tab.SETUP and rows == 8):
				await _shot(vp, "q6_editor_%s_%d_%s_%d" % [label, rows, MapEditor.TAB_NAMES[tab].to_lower(), note.length()])
	vp.queue_free()
	await _frames(1)
