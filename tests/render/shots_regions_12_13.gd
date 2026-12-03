# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for steps V12 and V13: the Wishing Well's coins, a Popthorn's burst with a spine to each tower, the
## marks `held` and `drummed`, a steal, the Dovecote's dove streaks, and sturdy gates with the climb icon beside a
## crack. Needs a display, so no --headless:
##
##     godot --path . --script res://tests/render/shots_regions_12_13.gd -- --out=<folder>
##
## Files: v12_<cover|inner>_<name>.png.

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
		printerr("shots_regions_12_13.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[Fx.COVER, "cover"], [Fx.INNER, "inner"]]:
		await _shoot(pair[0], pair[1])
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


func _spot(at: Vector2i) -> Vector2i:
	return Sim.center(at)


func _shoot(size: Vector2i, label: String) -> void:
	var waves: Array = [[Fx.group("ironshell", 4, 700)]]
	var b: Battle = Fx.arena(waves, 50, 2)
	b.place_gate(Fx.ARENA_SOCKETS[0])
	b.place_gate(Fx.ARENA_SOCKETS[3])
	St.gate_with_sturdy(b, Fx.ARENA_SOCKETS[0], 200)
	Fx.build(b, Vector2i(4, 4), &"sling_post", 2)
	Fx.build(b, Vector2i(2, 4), &"lullaby_bell", 2)
	Fx.build(b, Vector2i(4, 6), &"firework_tower", 3, 0)
	Fx.build(b, Vector2i(4, 9), &"pumpkin_catapult", 3, 1)
	Fx.build(b, Vector2i(1, 2), &"longbow_loft", 3, 0)
	Fx.build(b, Vector2i(2, 6), &"bakery", 2)
	var host: SubViewport = _host(size)
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var landscape: bool = size.x * 3 > size.y * 2
	var h: float = float(size.y) - 160.0
	var k: float = minf((float(size.x) - 60.0) / 7.0, h / 11.0)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 80.0), Vector2(7.0 * k, 11.0 * k)))
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	# The build phase: sturdy gate beside a plain one, the climb icon beside a crack.
	var down: Array = [Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2), Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 4), Vector2i(1, 5), Vector2i(1, 6), Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7)]
	var routes: Array[Dictionary] = [{"entrance": 1, "walk": down, "break": down, "cracks": [Fx.ARENA_SOCKETS[0]], "steps": [Fx.ARENA_SOCKETS[3]], "fly": false}]
	view.show_routes(routes)
	await _after(view, 0.4)
	await _save(host, "v12_%s_gates" % label)
	view.show_routes([])
	# A wave on a map with no towers, so the creatures spread out along the road: marks on creatures.
	view.show_routes([])
	host.queue_free()
	await process_frame
	var walk: Battle = Fx.arena([[Fx.group("scamp", 6, 900)]], 50, 0)
	host = _host(size)
	view = MapView.new()
	host.add_child(view)
	view.setup(walk)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 80.0), Vector2(7.0 * k, 11.0 * k)))
	walk.start_next_wave()
	for i: int in 150:
		walk.step()
	var picked: Array[EnemyState] = []
	for e: EnemyState in walk.enemies:
		if picked.size() < 4:
			picked.append(St.creature_with_aura(walk, e.id))
	if picked.size() >= 3:
		picked[0].set("hold_ticks", 100)
		picked[1].set("drum_pct", 50)
		picked[2].set("hold_ticks", 100)
		picked[2].set("drum_pct", 50)
	for i: int in 5:
		await process_frame
		view.sync(1.0)
	await _save(host, "v12_%s_marks" % label)
	host.queue_free()
	await process_frame
	b = Fx.arena([[Fx.group("ironshell", 4, 700)]], 50, 2)
	b.place_gate(Fx.ARENA_SOCKETS[0])
	Fx.build(b, Vector2i(4, 4), &"sling_post", 2)
	Fx.build(b, Vector2i(2, 4), &"lullaby_bell", 2)
	Fx.build(b, Vector2i(4, 6), &"firework_tower", 3, 0)
	Fx.build(b, Vector2i(2, 6), &"bakery", 2)
	host = _host(size)
	view = MapView.new()
	host.add_child(view)
	view.setup(b)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 80.0), Vector2(7.0 * k, 11.0 * k)))
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	# Coins, a burst, a steal and a dove.
	var at: Vector2i = _spot(Vector2i(3, 5))
	view.play_events([
		{"kind": &"defeated", "id": 900, "enemy": &"scamp", "pos": _spot(Vector2i(2, 3)), "gold": 6, "extra": 3},
	])
	await _after(view, 0.28)
	await _save(host, "v12_%s_coins" % label)
	await _after(view, 0.8)
	view.play_events([
		{"kind": &"defeated", "id": 901, "enemy": &"popthorn", "pos": at, "gold": 4, "extra": 0},
		{"kind": &"burst", "id": 901, "enemy": &"popthorn", "pos": at},
		{"kind": &"tower_hit", "cell": Vector2i(4, 4), "tower": &"sling_post", "id": 901, "enemy": &"popthorn", "damage": 5, "health": 95},
		{"kind": &"tower_hit", "cell": Vector2i(2, 4), "tower": &"lullaby_bell", "id": 901, "enemy": &"popthorn", "damage": 5, "health": 95},
		{"kind": &"tower_hit", "cell": Vector2i(4, 6), "tower": &"firework_tower", "id": 901, "enemy": &"popthorn", "damage": 5, "health": 95},
		{"kind": &"tower_hit", "cell": Vector2i(2, 6), "tower": &"bakery", "id": 901, "enemy": &"popthorn", "damage": 5, "health": 95},
	])
	await _after(view, 0.1)
	await _save(host, "v12_%s_burst_air" % label)
	await _after(view, 0.15)
	await _save(host, "v12_%s_burst_landed" % label)
	await _after(view, 0.8)
	view.play_events([{"kind": &"leaked", "id": 902, "enemy": &"pickpocket", "lives": 0, "gold": 9}])
	await _after(view, 0.25)
	await _save(host, "v12_%s_steal" % label)
	await _after(view, 0.9)
	view.play_events([{"kind": &"fired", "cell": Vector2i(4, 6), "tower": &"dovecote", "spec": -1, "targets": [901, 902], "at": [_spot(Vector2i(2, 3)), _spot(Vector2i(4, 3))]}])
	await _after(view, 0.1)
	await _save(host, "v12_%s_doves" % label)
	await _after(view, 0.2)
	await _save(host, "v12_%s_doves_landed" % label)
	if landscape:
		print("%s landscape" % label)
	host.queue_free()
	await process_frame
