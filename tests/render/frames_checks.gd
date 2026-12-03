# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Runs MapView through real frames, which the synchronous test runner cannot, so every
## _draw() body of src/render/ runs and any script error shows. tests/render/test_frames.gd
## starts this script in a second Godot process and reads what it prints:
##
##     godot --headless --path . --script res://tests/render/frames_checks.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/render/tall_map_fixtures.gd")
const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")
## The watchdog only catches a hang, so its limits are far above a busy machine's pace (the whole run
## took about 100 s on a quiet PC, and a scenario takes a few seconds). One scenario that runs past
## SCENARIO_SECONDS, or the run past TOTAL_SECONDS, is a hang. Both are wall clock.
const SCENARIO_SECONDS: float = 90.0
const TOTAL_SECONDS: float = 900.0
const POLL_SECONDS: float = 2.0
const FRAMES_PER_LEVEL: int = 240

var failures: int = 0
var checks: int = 0
var _started_ms: int = 0
var _scenario_ms: int = 0


func _initialize() -> void:
	_started_ms = Time.get_ticks_msec()
	_scenario_ms = _started_ms
	create_timer(POLL_SECONDS).timeout.connect(_watch)
	_run.call_deferred()


## Starts the clock of one scenario.
func _begin() -> void:
	_scenario_ms = Time.get_ticks_msec()


func _watch() -> void:
	var now: int = Time.get_ticks_msec()
	if float(now - _scenario_ms) / 1000.0 > SCENARIO_SECONDS or float(now - _started_ms) / 1000.0 > TOTAL_SECONDS:
		print("FAIL watchdog: the checks did not finish (a scenario ran %.0f s, the run %.0f s)" % [float(now - _scenario_ms) / 1000.0, float(now - _started_ms) / 1000.0])
		quit(2)
		return
	create_timer(POLL_SECONDS).timeout.connect(_watch)


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL %s" % message)


func _run() -> void:
	for id: String in Fx.REGION_1:
		for size: Vector2i in [Fx.COVER, Fx.INNER]:
			await _play(id, size)
	for size: Vector2i in [Fx.COVER, Fx.INNER]:
		await _play_arena(size)
	for size: Vector2i in [Fx.COVER, Fx.INNER]:
		for grid: Array in [Sx.TUNNEL_GRID, Sx.BRIDGE_GATE_GRID, Sx.STUMP_GRID, Sx.SLIDE_DOWN_GRID, Sx.FEATURE_GRID]:
			await _play_feature_map(grid, size)
	for size: Vector2i in [Fx.COVER, Fx.INNER]:
		await _play_tall(size)
	for size: Vector2i in [Fx.COVER, Fx.INNER]:
		await _play_damage(size)
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _play(id: String, size: Vector2i) -> void:
	_begin()
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var b: Battle = Fx.battle(id)
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var landscape: bool = size.x * 3 > size.y * 2
	var rect: Rect2 = Rect2(24, 60, float(size.y) * 0.5, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.x) / 7.0 * float(b.level.rows))
	view.fit(rect)
	Fx.defend(b)
	view.show_routes(b.routes(b.closed_cells()))
	view.show_range(b.level.spots[0], 300, true)
	view.show_selection(b.level.spots[1])
	view.show_hint(b.level.spots[0])
	for i: int in 3:
		await process_frame
		view.sync(0.0)
	var bakes: int = view.ground_bakes()
	check(bakes <= 2, "%s %s: the map is drawn once, or twice when fit() asked for a sharper one" % [id, size])
	view.show_routes([])
	view.show_range(Vector2i(-1, -1), 0, false)
	Fx.fast_forward(b, b.level.waves.size() / 2)
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	var seen_shots: int = 0
	var seen_sparks: int = 0
	var worst_sync: int = 0
	for i: int in FRAMES_PER_LEVEL:
		if b.phase == Battle.Phase.WAVE:
			for t: int in clock.advance(1.0 / 60.0):
				b.step()
		else:
			clock.reset()
			if b.waves_started < b.level.waves.size():
				b.start_next_wave()
		var events: Array[Dictionary] = b.take_events()
		view.sync(clock.alpha())
		view.play_events(events)
		await process_frame
		seen_shots = maxi(seen_shots, view.projectile_count())
		seen_sparks = maxi(seen_sparks, view.sparkles().bursts)
		worst_sync = maxi(worst_sync, view.last_sync_usec)
		check(view.creature_count() == b.enemies.size(), "%s %s frame %d: a node for each creature" % [id, size, i])
	check(seen_shots > 0, "%s %s: projectiles flew" % [id, size])
	check(seen_sparks > 0, "%s %s: creatures puffed into sparkles" % [id, size])
	check(view.ground_bakes() == bakes, "%s %s: the map was not drawn again while playing" % [id, size])
	check(view.ground_draws() >= 1 and view.ground_draws() <= bakes, "%s %s: ground draw count %d" % [id, size, view.ground_draws()])
	# The home effect: a heart with no number, a heart with a count and a boss heart, drawn for real.
	view.play_events([
		{"kind": &"leaked", "id": 9001, "enemy": &"scamp", "lives": 1},
	])
	view.advance_effects(0.3)
	view.play_events([
		{"kind": &"leaked", "id": 9002, "enemy": &"grumblesack", "lives": 20},
	])
	view.advance_effects(0.3)
	view.play_events([
		{"kind": &"leaked", "id": 9003, "enemy": &"scamp", "lives": 3},
	])
	for i: int in 3:
		await process_frame
	check(view.leaks().active_count() == 3, "%s %s: three hearts float" % [id, size])
	view.advance_effects(1.0)
	await process_frame
	check(view.leaks().active_count() == 0, "%s %s: the hearts end" % [id, size])
	view.fit(Rect2(0, 0, 500, 900))
	await process_frame
	host.queue_free()
	await process_frame


## The arena with every new tower and path, a mixed wave and a boss wave, drawn through real
## frames, then the one-shot marks made by hand and the six gate looks drawn together.
func _play_arena(size: Vector2i) -> void:
	_begin()
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var mixed: Array = [
		Fx.group("scamp", 6, 300), Fx.group("mender", 2, 600, 1000), Fx.group("bubbler", 4, 400, 2000),
		Fx.group("puffball", 3, 500, 3000), Fx.group("gatecrasher", 2, 800, 4000), Fx.group("flitter", 6, 300, 5000),
		Fx.group("dusk_moth", 2, 500, 6000),
	]
	var b: Battle = Fx.arena([mixed, [Fx.group("ironshell", 1, 500), Fx.group("scamp", 8, 400, 2000)]], 50)
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b)
	var landscape: bool = size.x * 3 > size.y * 2
	view.fit(Rect2(24, 60, float(size.y) * 0.5, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.x) / 7.0 * 11.0))
	var label: String = "arena %s" % size
	b.place_gate(Fx.ARENA_SOCKETS[0])
	Fx.build(b, Vector2i(2, 4), &"longbow_loft", 3, 1)
	Fx.build(b, Vector2i(4, 4), &"firework_tower", 3, 0)
	Fx.build(b, Vector2i(2, 6), &"sling_post", 3, 0)
	Fx.build(b, Vector2i(4, 6), &"lullaby_bell", 2)
	Fx.build(b, Vector2i(4, 2), &"bakery", 2)
	Fx.build(b, Vector2i(4, 1), &"firework_tower", 3, 1)
	Fx.build(b, Vector2i(1, 2), &"longbow_loft", 3, 0)
	Fx.build(b, Vector2i(1, 9), &"firework_tower", 2)
	Fx.build(b, Vector2i(4, 9), &"pumpkin_catapult", 3, 1)
	for i: int in 3:
		await process_frame
		view.sync(0.0)
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	var kinds: Dictionary = {}
	for i: int in 1400:
		if b.phase == Battle.Phase.WAVE:
			for t: int in clock.advance(1.0 / 60.0):
				b.step()
		else:
			clock.reset()
			if b.waves_started < b.level.waves.size():
				b.start_next_wave()
		var events: Array[Dictionary] = b.take_events()
		for e: Dictionary in events:
			kinds[e["kind"]] = true
		view.sync(clock.alpha())
		view.play_events(events)
		await process_frame
		check(view.creature_count() == b.enemies.size(), "%s frame %d: a node for each creature" % [label, i])
		if b.phase == Battle.Phase.WON or b.phase == Battle.Phase.LOST:
			break
	for kind: StringName in [&"fired", &"healed", &"released", &"sped_up", &"popped", &"wave_cleared"]:
		check(kinds.has(kind), "%s: the wave made a %s event, so it was drawn" % [label, kind])
	# The marks that need a moment of their own, made by hand, then drawn.
	view.advance_effects(2.0)
	view.sync(0.0)
	var shots: MapShots = view.get("_shots") as MapShots
	# The bite and the hammer belong to tower damage, which this arena has none of (_play_damage).
	for k: int in MapShots.Fx.BITE:
		check(shots.marked[k] > 0, "%s: mark %d was made" % [label, k])
	view.play_events([
		{"kind": &"healed", "id": 1, "ids": [2]},
		{"kind": &"released", "id": 1, "source": &"old_tusk", "enemy": &"dusk_moth", "count": 4, "pos": Vector2i(50000, 90000)},
		{"kind": &"break_started", "id": 1, "cell": Fx.ARENA_SOCKETS[0]},
		{"kind": &"gate_broken", "cell": Fx.ARENA_SOCKETS[0]},
		{"kind": &"wave_cleared", "wave": 0, "gold": 40},
		{"kind": &"defeated", "id": 7, "enemy": &"scamp", "pos": Vector2i(50000, 90000), "gold": 5},
	])
	var gates: MapGates = view.get("_gates") as MapGates
	var cells: Array[Vector2i] = [Vector2i(1, 5), Vector2i(5, 5), Vector2i(1, 6), Vector2i(4, 7), Vector2i(2, 2), Vector2i(3, 9)]
	var looks: Array[int] = []
	for look: int in MapArt.Gate.size():
		looks.append(look)
	gates.set_gates(cells, looks)
	for i: int in 4:
		await process_frame
	view.advance_effects(2.0)
	await process_frame
	var atlas: MapAtlas = view.get("_atlas") as MapAtlas
	check(atlas.draw_count() >= 1, "%s: the sheet, gate looks included, was drawn" % label)
	check(MapArt.Gate.size() == 6, "%s: six gate looks" % label)
	host.queue_free()
	await process_frame


## A map with features through real frames: the ground by its first feature, the kept feature
## layer, walkers under decks, in tunnels and on twin steps, route lines split and over decks.
func _play_feature_map(grid: Array, size: Vector2i) -> void:
	_begin()
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var stats: Catalog = Sx.catalog()
	var groups: Array = [Sx.group("scamp", 6, 0, 500), Sx.group("flitter", 2, 0, 900)]
	if "".join(PackedStringArray(grid)).contains("2"):
		groups.append(Sx.group("scamp", 4, 300, 500, 2))
	var waves: Array = [{"groups": groups}]
	var data: Dictionary = Sx.level_data(grid, waves, {"gates": 1 if "".join(PackedStringArray(grid)).contains("G") else 0, "start_gold": 5000})
	var b: Battle = Battle.create(LevelData.from_data(data, stats), stats, false, [])
	if grid == Sx.BRIDGE_GATE_GRID:
		b.place_gate(Vector2i(4, 1))                       # entrance 1 then goes down and under the deck
	var label: String = "features %s %s" % [grid[0] + grid[grid.size() - 1], size]
	var view: MapView = MapView.new()
	host.add_child(view)
	view.setup(b, &"")
	var landscape: bool = size.x * 3 > size.y * 2
	view.fit(Rect2(24, 60, float(size.y) * 0.5, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.x) / 7.0 * float(grid.size())))
	view.show_routes(b.routes(b.closed_cells()))
	for i: int in 3:
		await process_frame
		view.sync(0.0)
	var features: bool = MapGround.feature_area(b.level.grid).has_area()
	check(view.ground_bakes() <= 2, "%s: the ground is drawn once, or twice when fit() asked for a sharper one" % label)
	check(view.feature_draws() >= (1 if features else 0), "%s: the feature layer was drawn" % label)
	var bakes: int = view.feature_bakes()
	var draws: int = view.feature_draws()
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	var hidden: int = 0
	var under: int = 0
	for i: int in 900:
		if b.phase == Battle.Phase.WAVE:
			for t: int in clock.advance(1.0 / 60.0):
				b.step()
		var events: Array[Dictionary] = b.take_events()
		view.sync(clock.alpha())
		view.play_events(events)
		if i % 90 == 0:
			view.show_routes(b.routes(b.closed_cells()))
		await process_frame
		check(view.creature_count() == b.enemies.size(), "%s frame %d: a node for each creature" % [label, i])
		for e: EnemyState in b.enemies:
			match view.layer_of(e.id):
				&"hidden":
					hidden += 1
				&"under":
					under += 1
		if b.phase == Battle.Phase.WON or b.phase == Battle.Phase.LOST:
			break
	check(view.feature_bakes() == bakes and view.feature_draws() == draws, "%s: the feature layer was not drawn again while playing" % label)
	if grid == Sx.TUNNEL_GRID or grid == Sx.STUMP_GRID or grid == Sx.FEATURE_GRID:
		check(hidden > 0, "%s: a walker was out of sight in a tunnel or on a twin step" % label)
	if grid == Sx.BRIDGE_GATE_GRID or grid == Sx.FEATURE_GRID:
		check(under > 0, "%s: a walker went under a deck" % label)
	view.fit(Rect2(0, 0, 500, 900))
	await process_frame
	host.queue_free()
	await process_frame


## The 20 row map of tiers 4 to 6 inside a clipping slot, scrolled up and down while two waves of 120
## play at 3x. The ground and the sheet are drawn once: a scroll moves one transform and nothing else
## draws again (docs/ARCHITECTURE.md 15.4, 15.15). Prints the script time of the busiest frames.
func _play_tall(size: Vector2i) -> void:
	_begin()
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var slot: Control = Control.new()
	slot.clip_contents = true
	var landscape: bool = size.x * 3 > size.y * 2
	var slot_rect: Rect2 = Rect2(24, 60, float(size.x) - 400.0, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.y) - 600.0)
	slot.position = slot_rect.position
	slot.size = slot_rect.size
	host.add_child(slot)
	var b: Battle = Tall.battle()
	var label: String = "tall %s" % size
	check(b != null, "%s: the 20 row battle is valid" % label)
	if b == null:
		host.queue_free()
		return
	var view: MapView = MapView.new()
	slot.add_child(view)
	view.setup(b)
	var cell: float = maxf(slot_rect.size.x / 7.0, 154.0)
	if landscape:
		cell = 167.0
	var fitted: Vector2 = Vector2(7.0, 20.0) * cell
	var base_x: float = (slot_rect.size.x - fitted.x) * 0.5
	view.fit(Rect2(Vector2(base_x, 0.0), fitted))
	var max_scroll: float = maxf(fitted.y - slot_rect.size.y, 0.0)
	check(max_scroll > 0.0, "%s: the map scrolls" % label)
	view.show_routes(b.routes(b.closed_cells()))
	view.show_range(Vector2i(3, 10), 300, true)
	view.show_selection(Vector2i(1, 9))
	for i: int in 3:
		await process_frame
		view.sync(0.0)
	var atlas: MapAtlas = view.get("_atlas") as MapAtlas
	check(atlas.size.y <= MapAtlas.MAX_HEIGHT, "%s: the sheet is within 4096 texels" % label)
	var ground_size: Vector2i = (view.get("_ground") as MapGround).texture_size()
	check(ground_size.x <= 4096 and ground_size.y <= 4096, "%s: the ground is within 4096 texels (%s)" % [label, ground_size])
	check(view.tower_count() == b.towers.size() and view.tower_count() == 32, "%s: a node for each of 32 towers" % label)
	var ground_bakes: int = view.ground_bakes()
	var sheet_bakes: int = view.atlas_bakes()
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	var peak: int = 0
	var syncs: Array[int] = []
	for i: int in 1500:
		if b.phase == Battle.Phase.WAVE:
			for t: int in clock.advance(1.0 / 60.0):
				b.step()
			if b.next_wave_info()["refusal"] == &"":
				b.start_next_wave()
		else:
			clock.reset()
			if b.waves_started < b.level.waves.size():
				b.start_next_wave()
		var events: Array[Dictionary] = b.take_events()
		# A scroll from the top to the bottom and back, only a transform.
		var at: float = 0.5 - 0.5 * cos(float(i) / 90.0 * PI)
		view.position = Vector2(base_x, -max_scroll * at)
		view.sync(clock.alpha())
		view.play_events(events)
		await process_frame
		peak = maxi(peak, b.enemies.size())
		if b.enemies.size() >= 100:
			syncs.append(view.last_sync_usec)
		check(view.creature_count() == b.enemies.size(), "%s frame %d: a node for each creature" % [label, i])
		if b.phase == Battle.Phase.WON or b.phase == Battle.Phase.LOST:
			break
	check(peak >= 100, "%s: the waves crowded the map (peak %d live)" % [label, peak])
	check(view.ground_bakes() == ground_bakes, "%s: the ground was not drawn again while scrolling and playing" % label)
	check(view.atlas_bakes() == sheet_bakes, "%s: the sheet was not drawn again, no tower or creature needed a new look" % label)
	syncs.sort()
	if not syncs.is_empty():
		var total: int = 0
		for u: int in syncs:
			total += u
		print("tall %s: peak %d live, sync mean %.2f ms, p99 %.2f ms over %d frames (dev PC, headless)" % [
			size, peak, float(total) / float(syncs.size()) / 1000.0, float(syncs[syncs.size() * 99 / 100]) / 1000.0, syncs.size()])
	host.queue_free()
	await process_frame


## Tower damage through real frames (docs/ARCHITECTURE.md 15.5, 15.13): the 20 row map with a tower on
## every spot, three quarters of them hurt (eight at 70, eight cracked, eight knocked out), stompers at the entrance, two waves of 120
## at 3x, scrolling. Every bar, crack, ring of stars, bite, stomp ring, knock out, repair, hammer and
## spark is drawn for real, and the script time of a frame is printed.
func _play_damage(size: Vector2i) -> void:
	_begin()
	var host: SubViewport = SubViewport.new()
	host.size = size
	host.transparent_bg = false
	host.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(host)
	var slot: Control = Control.new()
	slot.clip_contents = true
	var landscape: bool = size.x * 3 > size.y * 2
	var slot_rect: Rect2 = Rect2(24, 60, float(size.x) - 400.0, float(size.y) - 120.0) if landscape else Rect2(0, 236, float(size.x), float(size.y) - 600.0)
	slot.position = slot_rect.position
	slot.size = slot_rect.size
	host.add_child(slot)
	var b: Battle = Td.tall(3)
	var label: String = "damage %s" % size
	check(b != null, "%s: the battle is valid" % label)
	if b == null:
		host.queue_free()
		return
	var view: MapView = MapView.new()
	slot.add_child(view)
	view.setup(b)
	var cell: float = 167.0 if landscape else 154.0
	var fitted: Vector2 = Vector2(7.0, 20.0) * cell
	var base_x: float = (slot_rect.size.x - fitted.x) * 0.5
	view.fit(Rect2(Vector2(base_x, 0.0), fitted))
	var max_scroll: float = maxf(fitted.y - slot_rect.size.y, 0.0)
	for i: int in 3:
		await process_frame
		view.sync(0.0)
	var marks: Dictionary = {}
	var bars: int = 0
	for t: TowerState in b.towers:
		var look: Dictionary = view.tower_damage_look(t.cell)
		marks[look["mark"]] = int(marks.get(look["mark"], 0)) + 1
		if float(look["bar"]) >= 0.0:
			bars += 1
	check(int(marks.get(&"knocked_out", 0)) == 8 and int(marks.get(&"damaged", 0)) == 8, "%s: eight knocked out, eight cracked (%s)" % [label, str(marks)])
	check(bars == 24, "%s: a bar on every tower that is hurt (%d)" % [label, bars])
	var sheet_bakes: int = view.atlas_bakes()
	var ground_bakes: int = view.ground_bakes()
	b.start_next_wave()
	var clock: BattleClock = BattleClock.new()
	clock.speed = 3
	var syncs: Array[int] = []
	var hit_events: int = 0
	var out_events: int = 0
	var stomp_rings: int = 0
	var shots: MapShots = view.get("_shots") as MapShots
	for i: int in 1500:
		if b.phase == Battle.Phase.WAVE:
			for t: int in clock.advance(1.0 / 60.0):
				b.step()
			if b.next_wave_info()["refusal"] == &"":
				b.start_next_wave()
		else:
			clock.reset()
			if b.waves_started < b.level.waves.size():
				b.start_next_wave()
		var events: Array[Dictionary] = b.take_events()
		for e: Dictionary in events:
			if e["kind"] == &"tower_hit":
				hit_events += 1
			elif e["kind"] == &"knocked_out":
				out_events += 1
		view.position = Vector2(base_x, -max_scroll * (0.5 - 0.5 * cos(float(i) / 90.0 * PI)))
		view.sync(clock.alpha())
		view.play_events(events)
		# The other effects, by hand, now and then.
		if i == 380:
			view.play_events([{"kind": &"tower_hit", "cell": b.level.spots[1], "id": 4242, "enemy": &"test_biter", "damage": 5, "health": 60}])
		if i == 400:
			view.play_events([{"kind": &"mended", "cell": b.level.spots[0], "cells": [b.level.spots[1], b.level.spots[2], b.level.spots[3]]}])
		if i == 420:
			view.play_events([{"kind": &"fired", "cell": b.level.spots[4], "tower": &"firefly_jar", "spec": 0, "targets": [1, 2, 3], "at": [Vector2i(50000, 30000), Vector2i(70000, 50000), Vector2i(60000, 80000)]}])
		if i == 440:
			view.play_events([{"kind": &"repaired", "cell": b.level.spots[5], "tower": &"sling_post", "gold": 10}])
		await process_frame
		if b.enemies.size() >= 100:
			syncs.append(view.last_sync_usec)
		check(view.creature_count() == b.enemies.size(), "%s frame %d: a node for each creature" % [label, i])
		if b.phase == Battle.Phase.WON or b.phase == Battle.Phase.LOST:
			break
	stomp_rings = shots.marked[MapShots.Fx.PULSE]
	check(hit_events > 0 and out_events > 0, "%s: the stompers hit (%d) and knocked out (%d) towers" % [label, hit_events, out_events])
	check(stomp_rings > 0, "%s: stomp rings were drawn (%d)" % [label, stomp_rings])
	check(shots.marked[MapShots.Fx.BITE] == 1, "%s: the one bite (a stomper does not bite)" % label)
	check(shots.marked[MapShots.Fx.HAMMER] == 3 and shots.launched[MapShots.Look.SPARK] == 1, "%s: the hammer and the spark were drawn" % label)
	check(view.atlas_bakes() == sheet_bakes, "%s: the sheet was not drawn again" % label)
	check(view.ground_bakes() == ground_bakes, "%s: the ground was not drawn again" % label)
	syncs.sort()
	if not syncs.is_empty():
		var total: int = 0
		for u: int in syncs:
			total += u
		print("damage %s: sync mean %.2f ms, p99 %.2f ms over %d frames (dev PC, headless)" % [
			size, float(total) / float(syncs.size()) / 1000.0, float(syncs[syncs.size() * 99 / 100]) / 1000.0, syncs.size()])
	host.queue_free()
	await process_frame
