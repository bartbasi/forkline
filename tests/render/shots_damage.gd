# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Screenshots for step V7 (tower damage): the 20 row map with towers at full health, hurt and
## knocked out, then a stomp in the middle of its ring, at both Fold5 sizes. A close up of the small map
## shows a bite, a stomp, a hammer spark, a repair and the Firefly Jar's spark. Needs a display, so no
## --headless:
##
##     godot --path . --script res://tests/render/shots_damage.gd -- --out=<folder>
##
## Files: damage_<cover|inner>_state.png, damage_<cover|inner>_stomp.png and close_<cover|inner>_<bite|stomp|spark|hammer|repair>.png.

const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")

var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless" or _out.is_empty():
		printerr("shots_damage.gd needs a display and --out=<folder>.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out)
	for pair: Array in [[Fx.COVER, "cover"], [Fx.INNER, "inner"]]:
		await _tall(pair[0], pair[1])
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


func _tall(size: Vector2i, label: String) -> void:
	var b: Battle = Td.tall(1)
	var host: SubViewport = _host(size)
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
	view.position = Vector2(base_x, 0.0)
	for i: int in 20:
		await process_frame
		view.sync(0.0)
	await _save(host, "damage_%s_state" % label)
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	var shown: bool = false
	for i: int in 900:
		for t: int in clock.advance(1.0 / 60.0):
			b.step()
		var events: Array[Dictionary] = b.take_events()
		view.sync(clock.alpha())
		view.play_events(events)
		await process_frame
		for e: Dictionary in events:
			if e["kind"] == &"tower_hit":
				shown = true
		if shown:
			# A couple of frames on, the ring is wide open.
			for k: int in 6:
				clock.advance(1.0 / 60.0)
				view.sync(clock.alpha())
				view.advance_effects(1.0 / 60.0)
				await process_frame
			break
	print("%s: stomp seen %s" % [label, shown])
	await _save(host, "damage_%s_stomp" % label)
	host.queue_free()
	await process_frame


## The small map, big: one effect at a time, each saved a few frames after it starts.
func _close(size: Vector2i, label: String) -> void:
	var b: Battle = Td.small("test_biter")
	b.place_tower(Vector2i(2, 6), &"firefly_jar")
	b.place_tower(Vector2i(4, 6), &"tinkers_shed")
	var host: SubViewport = _host(size)
	var landscape: bool = size.x * 3 > size.y * 2
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var h: float = float(size.y) - 200.0
	var w: float = float(size.x) - 100.0
	var k: float = minf(w / 7.0, h / 9.0)
	view.fit(Rect2(Vector2((float(size.x) - 7.0 * k) * 0.5, 100.0), Vector2(7.0 * k, 9.0 * k)))
	# Hurt: 70, 40, 0.
	b.towers[1].health = 40
	b.towers[2].health = 0
	b.towers[2].knocked_out = true
	b.towers[3].health = 70
	for i: int in 10:
		await process_frame
		view.sync(0.0)
	var cells: Array[Vector2i] = [Vector2i(2, 1), Vector2i(4, 1), Vector2i(1, 1), Vector2i(5, 1)]
	view.play_events([{"kind": &"tower_hit", "cell": cells[0], "id": 1, "enemy": &"test_biter", "damage": 5, "health": 95}])
	await _after(view, 0.1)
	await _save(host, "close_%s_bite" % label)
	view.play_events([
		{"kind": &"tower_hit", "cell": cells[0], "id": 2, "enemy": &"test_stomper", "damage": 20, "health": 75},
		{"kind": &"tower_hit", "cell": cells[1], "id": 2, "enemy": &"test_stomper", "damage": 20, "health": 75},
		{"kind": &"tower_hit", "cell": cells[2], "id": 2, "enemy": &"test_stomper", "damage": 20, "health": 75},
		{"kind": &"tower_hit", "cell": cells[3], "id": 2, "enemy": &"test_stomper", "damage": 20, "health": 75},
	])
	await _after(view, 0.16)
	await _save(host, "close_%s_stomp" % label)
	view.play_events([{"kind": &"fired", "cell": Vector2i(2, 6), "tower": &"firefly_jar", "spec": 0, "targets": [5, 6, 7],
		"at": [Vector2i(70000, 70000), Vector2i(72000, 100000), Vector2i(68000, 126000)]}])
	await _after(view, 0.12)
	await _save(host, "close_%s_spark" % label)
	view.play_events([{"kind": &"mended", "cell": Vector2i(4, 6), "cells": [cells[0], cells[1], cells[3]]}])
	await _after(view, 0.14)
	await _save(host, "close_%s_hammer" % label)
	b.towers[2].health = 100
	b.towers[2].knocked_out = false
	view.play_events([{"kind": &"repaired", "cell": b.towers[2].cell, "tower": &"sling_post", "gold": 30}])
	await _after(view, 0.1)
	await _save(host, "close_%s_repair" % label)
	print("%s close ups saved (landscape %s)" % [label, landscape])
	host.queue_free()
	await process_frame


## Lets `seconds` of effect time pass in frames, with the view synced each frame.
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
