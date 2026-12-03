# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U12a: tower damage and tier 4 to 6 on the battle screen at both Fold5 sizes.
## Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u12a.gd -- --out=<folder>
##
## Files: <cover|inner>_bar.png (Repair all in a build phase), <cover|inner>_tier.png (a damaged
## tier 4 tower with its next tier), <cover|inner>_out.png (a knocked out tower), <cover|inner>_wave.png
## (a wave: Repair all gone, Repair off with its reason).

const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Df: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const COVER: Vector2 = Vector2(1080.0, 2767.0)
const COVER_SAFE: Rect2 = Rect2(0.0, 96.0, 1080.0, 2500.0)
const INNER: Vector2 = Vector2(1998.0, 2400.0)
const INNER_SAFE: Rect2 = Rect2(0.0, 0.0, 1998.0, 2250.0)
const A: Vector2i = Vector2i(1, 1)
const B: Vector2i = Vector2i(3, 3)
const C: Vector2i = Vector2i(5, 5)

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u12a.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[COVER, COVER_SAFE, "cover"], [INNER, INNER_SAFE, "inner"]]:
		await _shots(pair[0], pair[1], pair[2])
	quit(0)


func _settle(count: int = 20) -> void:
	for i: int in count:
		await process_frame


func _battle() -> Battle:
	var b: Battle = Df.battle(Tall.grid(20), Tall.waves(), {"start_gold": 100000, "gates": 1})
	Tx.build(b, A, &"sling_post")
	Tx.build(b, B, &"pumpkin_catapult")
	for tier: int in [2, 3, 4]:
		b.upgrade_tower(B, 0 if tier == 3 else -1)
	Tx.build(b, C, &"sling_post")
	b.upgrade_tower(C)
	b.gold = 900
	b.tower_at(A).health = 55
	b.tower_at(B).health = 35
	b.tower_at(C).health = 0
	b.tower_at(C).knocked_out = true
	return b


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle()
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
	screen.hint_banner.dismiss()
	await _settle(6)
	await _save(host, "%s_bar" % label)
	screen.show_tower(B)
	await _settle(30)
	await _save(host, "%s_tier" % label)
	screen.show_tower(C)
	await _settle(30)
	await _save(host, "%s_out" % label)
	screen.close_context()
	await _settle(10)
	screen.hud.call_button.tapped.emit()
	await _settle(10)
	screen.show_tower(A)
	await _settle(30)
	await _save(host, "%s_wave" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
