# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for the tower cap in the map editor (U14c): the Setup tab at tier 4 with 12 towers ticked
## (the rest show a lock and their reason), at the Fold5 cover and inner sizes, scrolled to the top and
## down the list, and the Map tab for the top bar's inset. The real catalog has fewer than 13 towers, so
## 12 copies of the Sling Post are added. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u14c.gd -- --out=<folder>
##
## Files: ui_cap_<what>_<size>.png.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const SimFx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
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
		printerr("shots_u14c.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	_theme = UiTheme.build()
	for entry: Array in SIZES:
		await _shots(entry[0] as Vector2, entry[1] as Rect2, entry[2] as String)
	Fx.remove_all()
	print("done")
	quit(0)


func _wide_game() -> GameData:
	var files: Array = SimFx.stats_files()
	var source: Dictionary = {}
	for item: Dictionary in files[0]["towers"]:
		if item["id"] == "sling_post":
			source = item
	var letters: String = "ABCDEFGHIJKL"
	# Enough copies to reach 22 tower types, however many real towers there are.
	var count: int = clampi(22 - (files[0]["towers"] as Array).size(), 0, letters.length())
	for n: int in count:
		var copy: Dictionary = source.duplicate(true)
		copy["id"] = "test_post_%d" % (n + 1)
		copy["name"] = "Test Post %s" % letters[n]
		copy["plural"] = "Test Posts %s" % letters[n]
		for s: int in (copy["specs"] as Array).size():
			copy["specs"][s]["id"] = "test_post_%d_path_%d" % [n + 1, s + 1]
		(files[0]["towers"] as Array).append(copy)
	var wide: GameData = GameData.new()
	wide.catalog = Catalog.from_data(files[0], files[1], files[2])
	wide.levels = Fx.BattleFixtures.game().levels
	wide.campaign = Fx.BattleFixtures.game().campaign
	return wide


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


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var game: GameData = _wide_game()
	var ids: Array[StringName] = game.catalog.tower_ids()
	var store: SaveStore = SaveStore.new(Fx.dir("u14c_shots"))
	var map: CustomMap = CustomMap.from_level(Fx.BattleFixtures.game().levels[&"r1_l2"], "Hill Path")
	map.id = &""
	map.top_tier = 4
	map.towers = ids.slice(0, 12)
	store.save_map(map)
	var host: Array = _host(size)
	var editor: MapEditor = MapEditor.new(map, game, Progress.new(), store)
	editor.unlocked = {"towers": ids, "creatures": game.catalog.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}
	(host[1] as Control).add_child(editor)
	editor.apply_layout(size, safe)
	editor._check()
	editor._refresh()
	await _settle()
	await _shot(host, "ui_cap_map_%s" % label)
	editor.show_tab(MapEditor.Tab.SETUP)
	await _settle()
	await _shot(host, "ui_cap_setup_top_%s" % label)
	editor.toggle_tower(ids[12])
	await _settle()
	await _shot(host, "ui_cap_setup_refused_%s" % label)
	var bar: ScrollBar = editor.scroll.get_v_scroll_bar()
	editor.scroll.scroll_vertical = int(bar.max_value)
	await _settle()
	await _shot(host, "ui_cap_setup_towers_%s" % label)
	(host[0] as Node).queue_free()
	await process_frame
