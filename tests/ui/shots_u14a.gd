# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U14a: the Play screen with the Map maker button, My maps (full, scrolled and
## empty), the map card (a ready map, the map with the saved game, a map that cannot be played), Copy a
## level and the map end panel (won and lost), at the Fold5 cover, the Fold5 inner screen and an
## ordinary 1080 x 2400 phone. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u14a.gd -- --out=<folder>
##
## Files: ui_maps_<what>_<size>.png.

const Fixture: GDScript = preload("res://tests/ui/real_tree_u14a.gd")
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
		printerr("shots_u14a.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	_theme = UiTheme.build()
	var game: GameData = BattleFixtures.game()
	for entry: Array in SIZES:
		var size: Vector2 = entry[0] as Vector2
		var safe: Rect2 = entry[1] as Rect2
		var label: String = entry[2] as String
		var made: Array = Fixture.fixture(game)
		var progress: Progress = made[0] as Progress
		var maps: Array[CustomMap] = made[1] as Array[CustomMap]
		var saved: SavedGame = made[2] as SavedGame
		# The Play screen.
		var host: Array = _host(size)
		var mode: ModeScreen = ModeScreen.new()
		mode.set_continue("Continue", "Map: A very long map name xyz. Wave 3 of 10.")
		mode.set_runs(true, 14, 12)
		(host[1] as Control).add_child(mode)
		mode.apply_layout(size, safe)
		await _shot(host, "ui_maps_play_%s" % label)
		(host[0] as Node).queue_free()
		await process_frame
		# My maps, full, scrolled, then empty and full of fifty.
		host = _host(size)
		var list: MapsScreen = MapsScreen.new()
		list.populate(game, progress, maps, saved)
		(host[1] as Control).add_child(list)
		list.apply_layout(size, safe)
		await _shot(host, "ui_maps_list_%s" % label)
		list.scroll.scroll_vertical = 900
		await _settle(4)
		await _shot(host, "ui_maps_list_scrolled_%s" % label)
		list.say("The map editor comes in the next build.")
		list.scroll.scroll_vertical = 0
		await _settle(4)
		await _shot(host, "ui_maps_list_note_%s" % label)
		list.populate(game, progress, [] as Array[CustomMap], null)
		await _settle(4)
		await _shot(host, "ui_maps_list_empty_%s" % label)
		(host[0] as Node).queue_free()
		await process_frame
		# The map card: a ready map, the map with the saved game, a map that cannot be played.
		for which: Array in [[0, "ready", false], [1, "saved", true], [5, "not_ready", false]]:
			host = _host(size)
			var index: int = which[0] as int
			var with_saved: bool = which[2] as bool
			var card: MapCard = MapCard.new(maps[index], game.catalog, index != 5, saved if with_saved else null)
			(host[1] as Control).add_child(card)
			card.apply_layout(size, safe)
			await _shot(host, "ui_maps_card_%s_%s" % [which[1], label])
			(host[0] as Node).queue_free()
			await process_frame
		# Copy a level.
		host = _host(size)
		var copy: CopyLevelScreen = CopyLevelScreen.new()
		copy.populate(game, progress)
		(host[1] as Control).add_child(copy)
		copy.apply_layout(size, safe)
		await _shot(host, "ui_maps_copy_%s" % label)
		(host[0] as Node).queue_free()
		await process_frame
		# The end panel.
		var results: Array = [
			["won", {"won": true, "lives_left": 14, "score": 4500, "score_life": 60, "score_worth": 3660}, 4180, true],
			["won_first", {"won": true, "lives_left": 20, "score": 5200, "score_life": 60, "score_worth": 4000}, -1, true],
			["won_not_recorded", {"won": true, "lives_left": 9, "score": 3100, "score_life": 60, "score_worth": 2560}, -1, false],
			["lost", {"won": false, "lives_left": 0, "score": 0, "score_life": 0, "score_worth": 0}, -1, false],
		]
		for entry_result: Array in results:
			host = _host(size)
			var panel: MapEndPanel = MapEndPanel.new(entry_result[1] as Dictionary, "A very long map name xyz", entry_result[2] as int, entry_result[3] as bool)
			(host[1] as Control).add_child(panel)
			panel.apply_layout(size, safe)
			await _shot(host, "ui_maps_end_%s_%s" % [entry_result[0], label])
			(host[0] as Node).queue_free()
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


func _shot(host: Array, name: String) -> void:
	await _settle(8)
	await RenderingServer.frame_post_draw
	var img: Image = (host[0] as SubViewport).get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
