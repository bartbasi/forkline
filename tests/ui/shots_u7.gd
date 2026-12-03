# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U7: the campaign map at the Fold5 cover, the Fold5 inner screen and an
## ordinary 1080 x 2400 phone, opened on the next level, then scrolled to the start and to the
## end, and a 16 region campaign. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u7.gd -- --out=<folder>
##
## Files: ui_map_<part>_<size>.png.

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
		printerr("shots_u7.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	_theme = UiTheme.build()
	var game: GameData = BattleFixtures.game()
	var progress: Progress = _progress(game, 20)
	progress.twists.append(&"r1_l1")
	for entry: Array in SIZES:
		var size: Vector2 = entry[0] as Vector2
		var safe: Rect2 = entry[1] as Rect2
		var label: String = entry[2] as String
		var made: Array = _host(size)
		var map: CampaignMap = CampaignMap.new()
		map.populate(game, progress, &"r2_l5")
		(made[1] as Control).add_child(map)
		map.apply_layout(size, safe)
		await _settle(30)
		await _save(made[0], "ui_map_next_%s" % label)
		map.scroll.scroll_vertical = 0
		await _settle(6)
		await _save(made[0], "ui_map_top_%s" % label)
		map.scroll.scroll_vertical = 100000
		await _settle(6)
		await _save(made[0], "ui_map_start_%s" % label)
		# A locked level says why.
		map.scroll.scroll_vertical = map.target_scroll(map.nodes[&"r4_l1"].position.y + 150.0, map.scroll.size.y)
		await _settle(6)
		map.nodes[&"r4_l1"].tapped.emit()
		await _settle(6)
		await _save(made[0], "ui_map_locked_%s" % label)
		made[0].queue_free()
		await process_frame
	# Sixteen regions, from copies of the real levels (a picture only, no data file).
	var long: GameData = _long_game(game)
	var made2: Array = _host(SIZES[0][0] as Vector2)
	var map2: CampaignMap = CampaignMap.new()
	map2.populate(long, Progress.new(), &"")
	(made2[1] as Control).add_child(map2)
	map2.apply_layout(SIZES[0][0] as Vector2, SIZES[0][1] as Rect2)
	await _settle(20)
	map2.scroll.scroll_vertical = 0
	await _settle(6)
	await _save(made2[0], "ui_map_16regions_top_cover")
	made2[0].queue_free()
	await process_frame
	quit(0)


## Progress with the first `cleared` levels won, three stars on every third.
func _progress(game: GameData, cleared: int) -> Progress:
	var progress: Progress = Progress.new()
	var done: int = 0
	for region: Dictionary in game.campaign:
		for id: StringName in (region["levels"] as Array):
			if done < cleared:
				progress.record_level(id, 7 if done % 3 == 0 else (3 if done % 3 == 1 else 1))
				done += 1
	return progress


func _long_game(game: GameData) -> GameData:
	var made: GameData = GameData.new()
	made.catalog = game.catalog
	var base: Dictionary = game.levels[&"r1_l1"].to_data()
	for r: int in 16:
		var ids: Array[StringName] = []
		for n: int in 6:
			var id: StringName = StringName("y%d_l%d" % [r + 1, n + 1])
			var data: Dictionary = base.duplicate(true)
			data["id"] = String(id)
			data["name"] = "Long %d-%d" % [r + 1, n + 1]
			made.levels[id] = LevelData.from_data(data, made.catalog)
			ids.append(id)
		made.campaign.append({"id": StringName("y%d" % (r + 1)), "name": "Region name %d" % (r + 1), "levels": ids})
	return made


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
