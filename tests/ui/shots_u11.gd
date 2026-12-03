# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U11: a 20 row map on the battle screen at the top, the middle and the
## bottom of its scroll, at both Fold5 sizes. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u11.gd -- --out=<folder>
##
## Files: tall_<cover|inner>_<top|middle|bottom>.png, and tall_cover_wave.png (a wave running).

const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const COVER: Vector2 = Vector2(1080.0, 2767.0)
const COVER_SAFE: Rect2 = Rect2(0.0, 96.0, 1080.0, 2500.0)
const INNER: Vector2 = Vector2(1998.0, 2400.0)
const INNER_SAFE: Rect2 = Rect2(0.0, 0.0, 1998.0, 2250.0)

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u11.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[COVER, COVER_SAFE, "cover"], [INNER, INNER_SAFE, "inner"]]:
		await _shots(pair[0], pair[1], pair[2])
	quit(0)


func _settle(count: int = 20) -> void:
	for i: int in count:
		await process_frame


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var hint: Dictionary = {"hint": {"text": "Build where the road bends.", "cell": [1, 2]}}
	var b: Battle = Tall.battle(20, hint)
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(3, 3), Vector2i(5, 5), Vector2i(1, 7), Vector2i(0, 10), Vector2i(2, 11), Vector2i(5, 18)]:
		Tx.build(b, cell, &"sling_post")
	var host: SubViewport = SubViewport.new()
	host.size = Vector2i(size)
	host.transparent_bg = false
	host.disable_3d = true
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	host.add_child(holder)
	var backdrop: Backdrop = Backdrop.new()
	backdrop.z_index = -10
	holder.add_child(backdrop)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog), &"hollow_lanes")
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _settle()
	# The hint shows at the first start, and its cell is scrolled into view.
	screen.scroll_to_px(0.0)
	await _settle(6)
	await _save(host, screen, "tall_%s_top" % label)
	screen.scroll_to_px(screen.scroll_max_px() * 0.5)
	await _settle(6)
	await _save(host, screen, "tall_%s_middle" % label)
	screen.scroll_to_px(screen.scroll_max_px())
	await _settle(6)
	await _save(host, screen, "tall_%s_bottom" % label)
	if label == "cover":
		screen.hint_banner.dismiss()
		screen.scroll_to_px(screen.scroll_max_px() * 0.5)
		screen.hud.call_button.tapped.emit()
		await _settle(30)
		await _save(host, screen, "tall_%s_wave" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, screen: BattleScreen, name: String) -> void:
	await RenderingServer.frame_post_draw
	print("%s: scroll %.0f of %.0f px, top row %d, cell %.1f px" % [name, screen.scroll_px(), screen.scroll_max_px(), screen.top_row(), screen.map_view.get_global_transform().get_scale().x * MapView.CELL])
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
