# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U13: every board of the Scores screen at the Fold5 cover, the Fold5
## inner screen and an ordinary 1080 x 2400 phone, plus the Campaign board scrolled and the
## screen with no scores at all. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u13.gd -- --out=<folder>
##
## Files: ui_scores_<board>_<size>.png.

const Fixture: GDScript = preload("res://tests/ui/real_tree_u13.gd")
const BattleFixtures: GDScript = preload("res://tests/ui/battle_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
]

var _out: String = ""
var _theme: Theme


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u13.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	_theme = UiTheme.build()
	var game: GameData = BattleFixtures.game()
	for entry: Array in SIZES:
		var size: Vector2 = entry[0] as Vector2
		var safe: Rect2 = entry[1] as Rect2
		var label: String = entry[2] as String
		var made: Array = _host(size)
		var data: Array = Fixture.fixture(game)
		var screen: ScoreScreen = ScoreScreen.new()
		screen.populate(game, data[0] as Progress, data[1] as Scores, true, true, data[2] as Array[CustomMap], 5)
		(made[1] as Control).add_child(screen)
		screen.apply_layout(size, safe)
		await _settle(20)
		for id: StringName in ScoreScreen.ORDER:
			screen.show_tab(id)
			await _settle(8)
			await _save(made[0], "ui_scores_%s_%s" % [id, label])
		screen.show_tab(ScoreScreen.CAMPAIGN)
		await _settle(6)
		screen.scroll.scroll_vertical = 1400
		await _settle(6)
		await _save(made[0], "ui_scores_campaign_scrolled_%s" % label)
		# Empty boards, and a player with only the Campaign board.
		screen.populate(game, Progress.new(), Scores.new(), true, true, [] as Array[CustomMap], 0)
		for id: StringName in ScoreScreen.ORDER:
			screen.show_tab(id)
			await _settle(8)
			await _save(made[0], "ui_scores_empty_%s_%s" % [id, label])
		screen.populate(game, Progress.new(), Scores.new(), false, false, [] as Array[CustomMap], 0)
		await _settle(8)
		await _save(made[0], "ui_scores_new_player_%s" % label)
		made[0].queue_free()
		await process_frame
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


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
