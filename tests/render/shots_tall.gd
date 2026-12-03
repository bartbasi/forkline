# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step V6: the 20 row map scrolled to the middle inside a clipping slot at both Fold5
## sizes, with towers at tiers 1 to 6. One shot in the build phase (route lines, range ring, selection),
## one with a wave running. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/render/shots_tall.gd -- --out=<folder>
##
## Files: tall_<cover|inner>_<build|wave>.png, and tall_tiers.png, every tier on a row of its own.

const Tall: GDScript = preload("res://tests/render/tall_map_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_tall.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[Fx.COVER, "cover"], [Fx.INNER, "inner"]]:
		await _shots(pair[0], pair[1])
	quit(0)


func _shots(size: Vector2i, label: String) -> void:
	var b: Battle = Tall.battle([], false)
	# Tiers 1 to 6 in turn on the spots, so every look shows.
	for i: int in b.level.spots.size():
		var o: Array = Tall.ORDER[i % Tall.ORDER.size()]
		var tier: int = 1 + i % 6
		Tall.Tier.build(b, b.level.spots[i], StringName(o[0]), mini(tier, b.catalog.tower(StringName(o[0])).top_tier()), int(o[1]))
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.disable_3d = true
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var back: Backdrop = Backdrop.new()
	back.size = Vector2(size)
	host.add_child(back)
	var landscape: bool = size.x * 3 > size.y * 2
	var rect: Rect2 = Rect2(24, 60, float(size.x) - 400.0, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.y) - 600.0)
	var slot: Control = Control.new()
	slot.clip_contents = true
	slot.position = rect.position
	slot.size = rect.size
	host.add_child(slot)
	var view: MapView = MapView.new()
	slot.add_child(view)
	view.setup(b)
	var cell: float = 167.0 if landscape else 154.0
	var fitted: Vector2 = Vector2(7.0, 20.0) * cell
	var base_x: float = (rect.size.x - fitted.x) * 0.5
	view.fit(Rect2(Vector2(base_x, 0.0), fitted))
	var scroll: float = maxf(fitted.y - rect.size.y, 0.0) * 0.5
	view.position = Vector2(base_x, -scroll)
	b.place_gate(Vector2i(3, 13))
	view.show_routes(b.routes(b.closed_cells()))
	view.show_range(Vector2i(3, 10), 300, true)
	view.show_selection(Vector2i(1, 9))
	for i: int in 20:
		await process_frame
		view.sync(0.0)
	await _save(host, "tall_%s_build" % label)
	view.show_routes([])
	view.show_range(Vector2i(-1, -1), 0, false)
	view.show_selection(Vector2i(-1, -1))
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	for i: int in 540:
		for t: int in clock.advance(1.0 / 60.0):
			b.step()
		view.sync(clock.alpha())
		view.play_events(b.take_events())
		await process_frame
	print("%s: %d live, %d towers" % [label, b.enemies.size(), b.towers.size()])
	await _save(host, "tall_%s_wave" % label)
	host.queue_free()
	await process_frame


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])
