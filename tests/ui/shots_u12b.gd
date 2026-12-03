# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step U12b at both Fold5 sizes. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/ui/shots_u12b.gd -- --out=<folder>
##
## Files: <cover|inner>_build_top / _build_end (the scrolling build panel of a 12 tower level at
## the top and scrolled to the last card), _end_best / _end_below / _end_relaxed (the end panel of
## a win), _card_best (the level card with both bests), _run_open / _run_saved / _run_closed (the
## run card in each state of the Advanced offer), _run_end (the run end panel with its rank).

const Many: GDScript = preload("res://tests/ui/many_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const BattleFixtures: GDScript = preload("res://tests/ui/battle_fixtures.gd")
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
		printerr("shots_u12b.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[COVER, COVER_SAFE, "cover"], [INNER, INNER_SAFE, "inner"]]:
		await _build(pair[0], pair[1], pair[2])
		await _cards(pair[0], pair[1], pair[2])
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


func _build(size: Vector2, safe: Rect2, label: String) -> void:
	var b: Battle = Many.battle(12)
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog), &"hollow_lanes")
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _settle()
	screen.hint_banner.dismiss()
	await _settle(6)
	screen.tap_at(Vector2i(0, 2))
	await _settle(30)
	await _save(host, "%s_build_top" % label)
	var panel: BuildPanel = screen.build_panel
	panel.grid_scroll.scroll_vertical = 100000
	await _settle(4)
	var types: Array = panel.card_buttons.keys()
	panel.select_tower(types[11])
	await _settle(30)
	await _save(host, "%s_build_end" % label)
	host.queue_free()
	await process_frame


func _cards(size: Vector2, safe: Rect2, label: String) -> void:
	var game: GameData = BattleFixtures.game()
	var saved: Dictionary = game.run.advanced.duplicate(true)
	game.run.advanced = {"level": &"r1_l1", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l1", 7)
	var scores: Scores = Scores.new()
	scores.record_level(&"r1_l1", false, 4820)
	scores.record_level(&"r1_l1", true, 3960)
	await _shot(size, safe, "%s_card_best" % label, LevelCard.new(game, progress, &"r1_l1", false, false, false, scores))
	var won: Dictionary = _won(game, false, 1500)
	await _shot(size, safe, "%s_end_best" % label, EndPanel.new(game, &"r1_l1", won, 0, &"r1_l2", 4000))
	await _shot(size, safe, "%s_end_below" % label, EndPanel.new(game, &"r1_l1", won, 7, &"r1_l2", 9000))
	await _shot(size, safe, "%s_end_relaxed" % label, EndPanel.new(game, &"r1_l1", _won(game, true, 100), 1, &"r1_l2", -1))
	await _shot(size, safe, "%s_run_open" % label, RunCard.new(game, game.run, false, "", {}, 0, "", false, "", 42))
	await _shot(size, safe, "%s_run_saved" % label, RunCard.new(game, game.run, false, "", {}, 0, "Your saved Advanced run is on wave 4 of 18.", false, "", 1))
	await _shot(size, safe, "%s_run_closed" % label, RunCard.new(game, game.run, false, "", {}, 0, "", false, "", 0))
	await _shot(size, safe, "%s_run_end" % label, RunEndPanel.new(game, {"won": true, "waves": 18, "lives": 14}, false, "", {}, 0, "", true, 3))
	game.run.advanced = saved


func _won(game: GameData, relaxed: bool, gold: int) -> Dictionary:
	var b: Battle = Battle.create(game.levels[&"r1_l1"], game.catalog, relaxed, [] as Array[Dictionary])
	b.gold = gold
	b.waves_started = b.wave_count()
	b.running.clear()
	b.phase = Battle.Phase.WAVE
	b.step()
	var result: Dictionary = b.result()
	result["relaxed"] = relaxed
	result["twist"] = false
	return result


func _shot(size: Vector2, safe: Rect2, name: String, screen: Control) -> void:
	var host: SubViewport = _host(size)
	var holder: Control = _holder(host)
	holder.add_child(screen)
	screen.call("apply_layout", size, safe)
	await _settle(12)
	await _save(host, name)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
