# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U19: the panels for region 13 (Tenfords) at both Fold5 sizes and an ordinary
## 1080 x 2400 phone, on the fixture maps. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u19.gd -- --out=<folder>
##
## Files: <size>_build_house and <size>_build_dove (the build sheet), <size>_house (a Gatehouse at tier 2 with
## its two paths), <size>_dove, <size>_stiltwalker, <size>_highstep, <size>_stones (a walker on the stones),
## <size>_card (a first sight card of a climber), <size>_info (the Info guide's Map features page).

const Gx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 85.0, 1080.0, 2251.0), "phone"],
]
const DOVE: Vector2i = Vector2i(4, 5)
const HOUSE: Vector2i = Vector2i(2, 3)
const SOCKET: Vector2i = Vector2i(1, 4)

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u19.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for entry: Array in SIZES:
		await _shots(entry[0], entry[1], entry[2])
		await _stones(entry[0], entry[1], entry[2])
		await _card(entry[0], entry[1], entry[2])
		await _info(entry[0], entry[1], entry[2])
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


func _battle(grid: Array, groups: Array, gates: int = 1) -> Battle:
	var b: Battle = Gx.battle(grid, [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}], true, {"start_gold": 100000, "gates": gates})
	b.gold = 100000
	return b


func _screen(host: SubViewport, holder: Control, b: Battle, size: Vector2, safe: Rect2, progress: Progress = null) -> BattleScreen:
	var screen: BattleScreen = BattleScreen.new()
	screen.modal_requested.connect(func(modal: Modal) -> void:
		holder.add_child(modal)
		modal.closed.connect(func() -> void: modal.queue_free())
		modal.apply_layout(size, safe))
	screen.setup(b, null, progress if progress != null else Tall.seen(b.catalog), &"tenfords")
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _settle()
	screen.hint_banner.dismiss()
	await _settle(6)
	return screen


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle(Gx.GATE_GRID, [Sx.group("stiltwalker", 2, 0, 2000), Sx.group("highstep", 1, 3000)])
	for pair: Array in [[HOUSE, &"gatehouse"], [DOVE, &"dovecote"]]:
		b.place_tower(pair[0], pair[1])
		b.upgrade_tower(pair[0])
	b.place_gate(SOCKET)
	b.gold = 1200
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe)
	screen.show_tower(HOUSE)
	await _settle(30)
	await _save(host, "%s_house" % label)
	screen.show_tower(DOVE)
	await _settle(30)
	await _save(host, "%s_dove" % label)
	screen.close_context()
	await _settle(8)
	b.start_next_wave()
	for i: int in 110:
		b.step()
	screen.freeze()
	await _settle(8)
	var seen: Dictionary = {}
	for enemy: EnemyState in b.enemies:
		if not seen.has(enemy.type):
			seen[enemy.type] = true
			screen.show_enemy(enemy.id)
			await _settle(30)
			await _save(host, "%s_%s" % [label, enemy.type])
	host.queue_free()
	await process_frame
	# The build sheets, on a spot with nothing on it.
	var fresh: Battle = _battle(Gx.GATE_GRID, [Sx.group("stiltwalker", 1)])
	var host2: SubViewport = _host(size)
	var holder2: Control = _holder(host2)
	var screen2: BattleScreen = await _screen(host2, holder2, fresh, size, safe)
	screen2.show_build(DOVE)
	await _settle(20)
	screen2.build_panel.select_tower(&"gatehouse")
	await _settle(30)
	await _save(host2, "%s_build_house" % label)
	screen2.build_panel.select_tower(&"dovecote")
	await _settle(30)
	await _save(host2, "%s_build_dove" % label)
	host2.queue_free()
	await process_frame


func _stones(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle(Gx.STONE_GRID, [Sx.group("test_wader", 1)], 0)
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe)
	b.start_next_wave()
	for i: int in 400:
		b.step()
		if not b.enemies.is_empty() and b.level.feature_at(Sim.cell_of(b.enemies[0].pos)) == LevelData.Feature.STONES:
			break
	screen.freeze()
	await _settle(8)
	if not b.enemies.is_empty():
		screen.show_enemy(b.enemies[0].id)
		await _settle(30)
	await _save(host, "%s_stones" % label)
	host.queue_free()
	await process_frame


func _card(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle(Gx.GATE_GRID, [Sx.group("stiltwalker", 2)])
	var progress: Progress = Tall.seen(b.catalog)
	progress.seen.erase(&"gatehouse")
	progress.seen.erase(&"stiltwalker")
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe, progress)
	await _settle(20)
	await _save(host, "%s_card_house" % label)
	screen._card.advance()
	await _settle(20)
	await _save(host, "%s_card" % label)
	host.queue_free()
	await process_frame


func _info(size: Vector2, safe: Rect2, label: String) -> void:
	var game: GameData = GameData.new()
	game.catalog = Gx.catalog()
	var level: LevelData = Sx.level(Gx.STONE_GRID, [{"groups": [Sx.group("scamp", 1)]}], {"id": "fx_0"}, game.catalog)
	game.levels[&"fx_0"] = level
	var names: Dictionary = {}
	for id: StringName in game.catalog.tower_ids():
		names[id] = game.catalog.tower(id).name
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var info: InfoScreen = InfoScreen.new({}, names, InfoContent.from_game(game))
	holder.add_child(info)
	info.apply_layout(size, safe)
	await _settle(20)
	# Scroll to the Map features section.
	var target: Node = null
	for node: Node in info.find_children("*", "InfoArt", true, false):
		if (node as InfoArt).kind == &"features":
			target = node
	if target != null:
		var scroll: ScrollContainer = null
		var parent: Node = target.get_parent()
		while parent != null and scroll == null:
			scroll = parent as ScrollContainer
			parent = parent.get_parent()
		if scroll != null:
			scroll.scroll_vertical = int((target as Control).get_global_rect().position.y - scroll.get_global_rect().position.y + float(scroll.scroll_vertical)) - 200
	await _settle(20)
	await _save(host, "%s_info" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
