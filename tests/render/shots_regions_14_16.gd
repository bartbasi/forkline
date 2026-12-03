# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for steps V14 to V16: a bent flight line with the Whirling Vane's ring and flyers dropping stones, the
## Kite Post's ribbon, the Fox Den's pounce and the Treehouse's acorn with a Treehouse in growth, hushed creatures, Old
## Midnight as the night cloud beside a Fluffle, a creature hopping home and a puff of seeds. Needs a display, so no
## --headless:
##
##     godot --path . --script res://tests/render/shots_regions_14_16.gd -- --out=<folder>
##
## Files: v14_<cover|inner>_<name>.png. Use a scratch folder, not the repo.

const St: GDScript = preload("res://tests/render/state_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")
const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const Lf: GDScript = preload("res://tests/render/late_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_regions_14_16.gd needs a display and --out=<folder>.")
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


## A battle on the small damage map with each new creature once, a Whirling Vane, a Treehouse in growth and a
## Lullaby Bell on every other spot, and the creatures walked out along the road.
func _battle() -> Battle:
	var groups: Array = [
		Sx.group("old_midnight", 1, 0, 1000), Sx.group("fluffle", 5, 0, 1400), Sx.group("dropper", 4, 300, 1200),
		Sx.group("goldnose", 2, 600, 2500), Sx.group("grabblepaws", 1, 800, 1000), Sx.group("squallwing", 2, 1000, 2000),
	]
	var b: Battle = Dx.battle(Dx.PICK_GRID, [{"groups": groups}], {}, Lf.catalog())
	for cell: Vector2i in Td.NEAR + Td.FAR:
		b.place_tower(cell, &"lullaby_bell")
	St.tower_with_growth(b, Td.FAR[0], 25, 10)
	St.tower_with_hover(b, Td.NEAR[1], 1500)
	return b


func _shoot(size: Vector2i, label: String) -> void:
	var b: Battle = _battle()
	var host: SubViewport = _host(size)
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var k: float = minf((float(size.x) - 60.0) / 7.0, (float(size.y) - 160.0) / 9.0)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 80.0), Vector2(7.0 * k, 9.0 * k)))
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	b.start_next_wave()
	for i: int in 400:
		b.step()
		view.play_events(b.take_events())
	view.sync(1.0)
	var picked: Array[EnemyState] = []
	for e: EnemyState in b.enemies:
		if e.type == &"old_midnight":
			e.dig_ticks = 5000
		elif picked.size() < 3 and (e.type == &"goldnose" or e.type == &"fluffle"):
			picked.append(St.creature_with_hush(b, e.id))
	for e: EnemyState in picked:
		e.set("hush_ticks", 500)
	# The flight line bent at the vane with its ring, and the flyers over it.
	var bend: Array[Dictionary] = [{"entrance": 1, "walk": [], "break": [], "cracks": [], "steps": [], "fly": true, "fly_via": Td.NEAR[1]}]
	view.show_routes(bend)
	await _after(view, 0.3)
	await _save(host, "v14_%s_flight_and_night" % label)
	view.show_routes([] as Array[Dictionary])
	# The towers fire: the kite ribbon, the pounce, the acorn.
	var to: Vector2i = Vector2i(Sim.center(Vector2i(3, 5)))
	view.play_events([
		{"kind": &"fired", "cell": Td.NEAR[0], "tower": &"kite_post", "spec": 0, "targets": [1], "at": [to], "to": Vector2i(to.x, to.y + 70000)},
		{"kind": &"fired", "cell": Td.FAR[1], "tower": &"fox_den", "spec": 0, "targets": [1], "at": [to]},
		{"kind": &"fired", "cell": Td.FAR[0], "tower": &"treehouse", "spec": -1, "targets": [1], "at": [to]},
	])
	await _after(view, 0.06)
	await _save(host, "v15_%s_shots" % label)
	view.advance_effects(2.0)
	# The stones, the nip and the grab, a creature sent home and the seeds.
	var ids: Dictionary = {}
	for e: EnemyState in b.enemies:
		if not ids.has(e.type):
			ids[e.type] = e
	var events: Array[Dictionary] = []
	var cells: Array[Vector2i] = [Td.NEAR[0], Td.NEAR[1], Td.FAR[0], Td.FAR[1]]
	var n: int = 0
	for type: StringName in [&"dropper", &"squallwing", &"goldnose", &"grabblepaws"]:
		if ids.has(type):
			events.append({"kind": &"tower_hit", "cell": cells[n], "tower": &"lullaby_bell", "id": (ids[type] as EnemyState).id, "enemy": type, "damage": 5, "health": 95})
			n += 1
	if ids.has(&"fluffle"):
		var f: EnemyState = ids[&"fluffle"]
		events.append({"kind": &"fluffed", "id": f.id, "enemy": &"fluffle", "pos": f.pos})
	view.play_events(events)
	await _after(view, 0.07)
	await _save(host, "v16_%s_throws_and_seeds" % label)
	host.queue_free()
	await process_frame
