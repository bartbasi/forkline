# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for steps U15 to U18: the panels for the towers and creatures of regions 9 to 12 at both
## Fold5 sizes and an ordinary 1080 x 2400 phone. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u15.gd -- --out=<folder>
##
## Files: <size>_build_hill (the build sheet on a hilltop with the Lighthouse), <size>_shed (a Tinker's Shed at
## tier 2 with its two paths), <size>_lamp (a Lighthouse on a hilltop), <size>_gingerbread, <size>_clock,
## <size>_cragback, <size>_pickpocket, <size>_potlid, <size>_preview (the steal in the wave preview) and
## <size>_card (the level card's tower list of 9-5).

const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const BattleFixtures: GDScript = preload("res://tests/ui/battle_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 85.0, 1080.0, 2251.0), "phone"],
]
const HILL: Vector2i = Vector2i(3, 0)

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u15.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for entry: Array in SIZES:
		await _shots(entry[0], entry[1], entry[2])
		await _card(entry[0], entry[1], entry[2])
	quit(0)


func _settle(count: int = 20) -> void:
	for i: int in count:
		await process_frame


func _host(size: Vector2) -> SubViewport:
	var host: SubViewport = SubViewport.new()
	host.size = Vector2i(size)
	host.transparent_bg = false
	host.disable_3d = true
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	return host


func _holder(host: SubViewport) -> Control:
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	host.add_child(holder)
	var backdrop: Backdrop = Backdrop.new()
	backdrop.z_index = -10
	holder.add_child(backdrop)
	return holder


func _battle() -> Battle:
	var groups: Array = [Sx.group("pickpocket", 1, 0), Sx.group("lobber", 1, 500), Sx.group("cragback", 1, 1000),
		Sx.group("potlid", 1, 1500), Sx.group("drumkin", 1, 2000), Sx.group("wobbler", 1, 2500)]
	var b: Battle = Wx.battle(Hx.HILL_GRID, [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}], true, {"start_gold": 100000, "gates": 0})
	b.gold = 1200
	var cells: Dictionary = {
		&"lighthouse": HILL, &"tinkers_shed": Vector2i(1, 0), &"gingerbread_house": Vector2i(5, 0),
		&"cuckoo_clock": Vector2i(4, 1),
	}
	b.gold = 100000
	for id: StringName in cells.keys():
		b.place_tower(cells[id], id)
		b.upgrade_tower(cells[id])
	b.gold = 1200
	b.tower_at(HILL).health = 60
	return b


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle()
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog), &"hollow_lanes")
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _settle()
	screen.hint_banner.dismiss()
	await _settle(6)
	screen.preview.set_open(true)
	screen.preview.toggle_row(&"pickpocket")
	await _settle(20)
	await _save(host, "%s_preview" % label)
	screen.preview.toggle_row(&"pickpocket")
	screen.show_build(Vector2i(3, 3))
	await _settle(20)
	screen.build_panel.select_tower(&"lighthouse")
	await _settle(30)
	await _save(host, "%s_build_hill" % label)
	screen.build_panel.select_tower(&"wishing_well")
	await _settle(30)
	await _save(host, "%s_build_well" % label)
	screen.close_context()
	await _settle(8)
	for pair: Array in [[Vector2i(1, 0), "shed"], [HILL, "lamp"], [Vector2i(5, 0), "gingerbread"], [Vector2i(4, 1), "clock"]]:
		screen.show_tower(pair[0])
		await _settle(30)
		await _save(host, "%s_%s" % [label, pair[1]])
	screen.close_context()
	await _settle(8)
	b.start_next_wave()
	for i: int in 110:
		b.step()
	screen.freeze()
	await _settle(8)
	var seen: Dictionary = {}
	for enemy: EnemyState in b.enemies:
		if ["cragback", "pickpocket", "potlid", "drumkin"].has(String(enemy.type)) and not seen.has(enemy.type):
			seen[enemy.type] = true
			screen.show_enemy(enemy.id)
			await _settle(30)
			await _save(host, "%s_%s" % [label, enemy.type])
	host.queue_free()
	await process_frame


func _card(size: Vector2, safe: Rect2, label: String) -> void:
	var game: GameData = BattleFixtures.game()
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var card: LevelCard = LevelCard.new(game, Progress.new(), &"r9_l5", false)
	holder.add_child(card)
	card.apply_layout(size, safe)
	await _settle(20)
	await _save(host, "%s_card" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
