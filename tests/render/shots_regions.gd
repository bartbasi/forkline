# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for steps V10 and V11: close ups of the small map, one effect at a time (the Lighthouse's beam at
## three build ups, a peck, a sting, a hit Gingerbread House with its thorn star, the Lobber's rock and Cragback's
## boulder in the air and landing, the three marks on creatures) and a hilltop ground. Needs a display, so no
## --headless:
##
##     godot --path . --script res://tests/render/shots_regions.gd -- --out=<folder>
##
## Files: regions_<cover|inner>_<name>.png.

const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const St: GDScript = preload("res://tests/render/state_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_regions.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[Fx.COVER, "cover"], [Fx.INNER, "inner"]]:
		await _close(pair[0], pair[1])
	quit(0)


func _host(size: Vector2i) -> SubViewport:
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.disable_3d = true
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var back: Backdrop = Backdrop.new()
	back.size = Vector2(size)
	host.add_child(back)
	return host


func _after(view: MapView, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		view.advance_effects(1.0 / 60.0)
		view.sync(0.0)
		await process_frame
		left -= 1.0 / 60.0


func _save(host: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = host.get_texture().get_image()
	var path: String = _out.path_join("%s.png" % name)
	print("%s %dx%d: %s" % [path, img.get_width(), img.get_height(), error_string(img.save_png(path))])


func _fired(cell: Vector2i, tower: StringName, spec: int, at: Vector2i) -> Dictionary:
	return {"kind": &"fired", "cell": cell, "tower": tower, "spec": spec, "targets": [5], "at": [at]}


func _close(size: Vector2i, label: String) -> void:
	var b: Battle = Td.small("lobber", 2)
	b.place_tower(Vector2i(2, 6), &"lighthouse")
	b.place_tower(Vector2i(4, 6), &"woodpecker_post")
	var host: SubViewport = _host(size)
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var h: float = float(size.y) - 200.0
	var w: float = float(size.x) - 100.0
	var k: float = minf(w / 7.0, h / 9.0)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 100.0), Vector2(7.0 * k, 9.0 * k)))
	var lamp: TowerState = St.tower_with_build(b, Vector2i(2, 6), 10)
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	var target: Vector2i = Vector2i(60000, 70000)
	for build: int in [0, 5, 10]:
		lamp.set("build", build)
		view.play_events([_fired(Vector2i(2, 6), &"lighthouse", -1, target)])
		await _after(view, 0.07)
		await _save(host, "regions_%s_beam_%d" % [label, build])
		await _after(view, 0.4)
	view.play_events([_fired(Vector2i(4, 6), &"woodpecker_post", -1, Vector2i(80000, 80000))])
	await _after(view, 0.14)
	await _save(host, "regions_%s_peck" % label)
	await _after(view, 0.4)
	b.sell_tower(Vector2i(1, 1))
	b.sell_tower(Vector2i(5, 1))
	b.place_tower(Vector2i(1, 1), &"nettle_hut")
	view.sync(0.0)
	view.play_events([_fired(Vector2i(1, 1), &"nettle_hut", -1, Vector2i(60000, 50000))])
	await _after(view, 0.15)
	await _save(host, "regions_%s_sting" % label)
	await _after(view, 0.4)
	b.place_tower(Vector2i(5, 1), &"gingerbread_house")
	view.sync(0.0)
	view.play_events([
		{"kind": &"tower_hit", "cell": Vector2i(5, 1), "tower": &"gingerbread_house", "id": 1, "enemy": &"test_biter", "damage": 5, "health": 95},
		{"kind": &"thorns", "id": 1, "enemy": &"test_biter", "pos": Vector2i(60000, 70000)},
	])
	await _after(view, 0.2)
	await _save(host, "regions_%s_crumbs_star" % label)
	await _after(view, 0.6)
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	var shown: int = 0
	for i: int in 1500:
		for t: int in clock.advance(1.0 / 60.0):
			b.step()
		var events: Array[Dictionary] = b.take_events()
		view.sync(clock.alpha())
		view.play_events(events)
		await process_frame
		for e: Dictionary in events:
			if e["kind"] == &"tower_hit":
				shown += 1
		if shown > 0:
			for j: int in 5:
				clock.advance(1.0 / 60.0)
				view.advance_effects(1.0 / 60.0)
				view.sync(clock.alpha())
				await process_frame
			await _save(host, "regions_%s_lobber_air" % label)
			await _after(view, 0.1)
			await _save(host, "regions_%s_lobber_landed" % label)
			break
	print("%s: lobber throw seen %d" % [label, shown])
	host.queue_free()
	await process_frame
	await _marks(size, label)


## The three marks on creatures, beside the old ones.
func _marks(size: Vector2i, label: String) -> void:
	var b: Battle = Td.small("test_biter", 3)
	b.start_next_wave()
	for i: int in 400:
		b.step()
	var host: SubViewport = _host(size)
	var picked: Array[EnemyState] = []
	for e: EnemyState in b.enemies:
		picked.append(St.creature_with_state(b, e.id))
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var h: float = float(size.y) - 200.0
	var k: float = minf((float(size.x) - 100.0) / 7.0, h / 9.0)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 100.0), Vector2(7.0 * k, 9.0 * k)))
	if picked.size() >= 3:
		picked[0].set("sting_ticks", 20)
		picked[1].set("pecks", 20)
		picked[2].set("lent", 20)
		picked[2].set("pecks", 20)
		picked[2].set("sting_ticks", 20)
		picked[2].fright_ticks = 40
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	await _save(host, "regions_%s_marks" % label)
	host.queue_free()
	await process_frame
