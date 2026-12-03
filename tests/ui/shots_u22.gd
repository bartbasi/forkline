# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U22: the panels for region 16 (Dawnreach) at both Fold5 sizes and an ordinary
## 1080 x 2400 phone, on the fixture map. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u22.gd -- --out=<folder>
##
## Files: <size>_build_coop and <size>_build_tree (the build sheet), <size>_coop (a Rooster Coop at tier 2 with its
## two paths), <size>_tree (a grown Treehouse with its two paths), <size>_fluffle (a hurt Fluffle's panel),
## <size>_midnight and <size>_night (Old Midnight's panel, and wrapped in night), <size>_card_coop, <size>_card_tree,
## <size>_card_fluffle and <size>_card_midnight (first sight cards), <size>_info (the Info guide's creatures page).

const Hx: GDScript = preload("res://tests/sim/fixtures/region16_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 85.0, 1080.0, 2251.0), "phone"],
]
const COOP: Vector2i = Vector2i(3, 1)
const TREE: Vector2i = Vector2i(4, 3)
const SPARE: Vector2i = Vector2i(2, 3)

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_u22.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for entry: Array in SIZES:
		await _shots(entry[0], entry[1], entry[2])
		await _creatures(entry[0], entry[1], entry[2])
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


func _battle(groups: Array) -> Battle:
	var b: Battle = Hx.battle(Rx.ROW_GRID, [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}], true, {"start_gold": 100000})
	b.gold = 100000
	return b


func _screen(host: SubViewport, holder: Control, b: Battle, size: Vector2, safe: Rect2, progress: Progress = null) -> BattleScreen:
	var screen: BattleScreen = BattleScreen.new()
	screen.modal_requested.connect(func(modal: Modal) -> void:
		holder.add_child(modal)
		modal.closed.connect(func() -> void: modal.queue_free())
		modal.apply_layout(size, safe))
	screen.setup(b, null, progress if progress != null else Tall.seen(b.catalog), &"dawnreach")
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _settle()
	screen.hint_banner.dismiss()
	await _settle(6)
	return screen


func _shots(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle([Sx.group("fluffle", 3, 0, 1000)])
	for pair: Array in [[COOP, &"rooster_coop"], [TREE, &"treehouse"]]:
		b.place_tower(pair[0], pair[1])
		b.upgrade_tower(pair[0])
	b.tower_at(TREE).growth = 30
	b.gold = 1200
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe)
	screen.show_tower(COOP)
	await _settle(30)
	await _save(host, "%s_coop" % label)
	screen.show_tower(TREE)
	await _settle(30)
	await _save(host, "%s_tree" % label)
	host.queue_free()
	await process_frame
	var fresh: Battle = _battle([Sx.group("fluffle", 1)])
	var host2: SubViewport = _host(size)
	var holder2: Control = _holder(host2)
	var screen2: BattleScreen = await _screen(host2, holder2, fresh, size, safe)
	screen2.show_build(SPARE)
	await _settle(20)
	screen2.build_panel.select_tower(&"rooster_coop")
	await _settle(30)
	await _save(host2, "%s_build_coop" % label)
	screen2.build_panel.select_tower(&"treehouse")
	await _settle(30)
	await _save(host2, "%s_build_tree" % label)
	host2.queue_free()
	await process_frame


func _creatures(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle([Sx.group("fluffle", 1), Sx.group("old_midnight", 1, 500)])
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe)
	b.start_next_wave()
	for i: int in 60:
		b.step()
	screen.freeze()
	await _settle(8)
	for enemy: EnemyState in b.enemies:
		if enemy.type == &"fluffle":
			enemy.health = 30
			enemy.calm_ticks = 20
			screen.show_enemy(enemy.id)
			await _settle(30)
			await _save(host, "%s_fluffle" % label)
		elif enemy.type == &"old_midnight":
			screen.show_enemy(enemy.id)
			await _settle(30)
			await _save(host, "%s_midnight" % label)
			enemy.out_of_reach = true
			enemy.dig_ticks = 30
			await _settle(10)
			await _save(host, "%s_night" % label)
	host.queue_free()
	await process_frame


func _card(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = _battle([Sx.group("fluffle", 2), Sx.group("old_midnight", 1, 1000)])
	var progress: Progress = Tall.seen(b.catalog)
	for id: StringName in [&"rooster_coop", &"treehouse", &"fluffle", &"old_midnight"]:
		progress.seen.erase(id)
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = await _screen(host, holder, b, size, safe, progress)
	await _settle(20)
	await _save(host, "%s_card_coop" % label)
	screen._card.advance()
	await _settle(20)
	await _save(host, "%s_card_tree" % label)
	screen._card.advance()
	await _settle(20)
	await _save(host, "%s_card_fluffle" % label)
	screen._card.advance()
	await _settle(20)
	await _save(host, "%s_card_midnight" % label)
	host.queue_free()
	await process_frame


func _info(size: Vector2, safe: Rect2, label: String) -> void:
	var game: GameData = GameData.new()
	game.catalog = Hx.catalog()
	var names: Dictionary = {}
	for id: StringName in game.catalog.tower_ids():
		names[id] = game.catalog.tower(id).name
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var info: InfoScreen = InfoScreen.new({}, names, InfoContent.from_game(game))
	holder.add_child(info)
	info.apply_layout(size, safe)
	await _settle(20)
	var target: Label = null
	for node: Node in info.find_children("*", "Label", true, false):
		if (node as Label).text == InfoScreen.SENT_HOME_TEXT:
			target = node as Label
	if target != null:
		var scroll: ScrollContainer = null
		var parent: Node = target.get_parent()
		while parent != null and scroll == null:
			scroll = parent as ScrollContainer
			parent = parent.get_parent()
		if scroll != null:
			scroll.scroll_vertical = int(target.get_global_rect().position.y - scroll.get_global_rect().position.y + float(scroll.scroll_vertical)) - 500
	await _settle(20)
	await _save(host, "%s_info" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
