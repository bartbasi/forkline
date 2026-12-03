# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Tower damage in MapView (docs/ARCHITECTURE.md 15.5, 15.13; EXPANSION2_LOOK 2 and 12): the bar, the
## `damaged` crack from half health, the dim knocked out tower with its turning stars, one mark and
## never both, the effects of `tower_hit`, `knocked_out`, `repaired` and `mended`, and the Firefly Jar's
## spark as one drawn shot. Maps without tower damage show and cost nothing. Drawing itself runs in
## tests/render/frames_checks.gd.

const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")
const Td: GDScript = preload("res://tests/render/tower_damage_fixtures.gd")

var _views: Array[MapView] = []


func after_each() -> void:
	for v: MapView in _views:
		if is_instance_valid(v):
			if v.get_parent() != null:
				v.get_parent().remove_child(v)
			v.free()
	_views.clear()


func _view(b: Battle) -> MapView:
	var v: MapView = MapView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(v)
	v.setup(b)
	_views.append(v)
	return v


func _shots(v: MapView) -> MapShots:
	return v.get("_shots") as MapShots


## One tick of the sim, then the view, as the battle screen does. Returns the tick's events.
func _tick(b: Battle, v: MapView) -> Array[Dictionary]:
	b.step()
	var events: Array[Dictionary] = b.take_events()
	v.sync(1.0)
	v.play_events(events)
	return events


## Ticks until an event of `kind` comes (at most `limit`), and returns that tick's events.
func _until(b: Battle, v: MapView, kind: StringName, limit: int = 600) -> Array[Dictionary]:
	for i: int in limit:
		var events: Array[Dictionary] = _tick(b, v)
		for e: Dictionary in events:
			if e["kind"] == kind:
				return events
	return []


func _flashes(v: MapView, kind: int, hue: int = -1) -> int:
	var n: int = 0
	for f: MapShots.Flash in _shots(v).flashes:
		if f.kind == kind and (hue < 0 or f.hue == hue):
			n += 1
	return n


# What a tower shows.

func test_a_map_without_tower_damage_shows_nothing() -> void:
	var b: Battle = Fx.battle("r1_l1")
	assert_false(b.level.tower_damage)
	Fx.defend(b)
	var v: MapView = _view(b)
	v.sync(0.0)
	for t: TowerState in b.towers:
		var look: Dictionary = v.tower_damage_look(t.cell)
		assert_eq(look["bar"], -1.0, "no bar")
		assert_eq(look["mark"], &"", "no mark")
		assert_false(look["dim"])
	assert_eq((v.get("_tower_items") as Array).size(), 0)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	assert_eq((atlas.mark_rects[&"knocked_out"] as Array).size(), 1, "the sheet is as it was: no extra frames")


func test_a_battle_with_tower_damage_has_the_four_frames_of_the_stars() -> void:
	var v: MapView = _view(Td.small("test_biter"))
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	assert_eq((atlas.mark_rects[&"knocked_out"] as Array).size(), 4)
	for f: int in 4:
		assert_not_null(atlas.entry_for(MapAtlas.mark_key(&"knocked_out", f)), "frame %d" % f)
	assert_not_null(atlas.entry_for(MapAtlas.mark_key(&"damaged", 0)))
	assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT)


func test_a_tower_at_full_health_wears_nothing() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	for t: TowerState in b.towers:
		var look: Dictionary = v.tower_damage_look(t.cell)
		assert_eq(look["bar"], -1.0)
		assert_eq(look["mark"], &"")
		assert_false(look["dim"])


func test_the_bar_follows_the_health_left() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[0]
	for health: int in [99, 80, 51, 10, 1]:
		t.health = health
		v.sync(0.0)
		var look: Dictionary = v.tower_damage_look(t.cell)
		assert_near(float(look["bar"]), float(health) / 100.0, 0.0001, "bar at %d" % health)
		assert_false(look["dim"], "not dim while it works")


func test_the_crack_shows_from_half_health_and_only_then() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[0]
	for health: int in [100, 99, 60, 51]:
		t.health = health
		v.sync(0.0)
		assert_eq(v.tower_damage_look(t.cell)["mark"], &"", "no crack at %d" % health)
	for health: int in [50, 49, 20, 1]:
		t.health = health
		v.sync(0.0)
		assert_eq(v.tower_damage_look(t.cell)["mark"], &"damaged", "a crack at %d" % health)


func test_a_gingerbread_style_max_health_is_the_scale() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.place_tower(Vector2i(2, 6), &"bakery")
	var t: TowerState = b.tower_at(Vector2i(2, 6))
	assert_eq(t.stats.health, 300)
	t.health = 150
	v.sync(0.0)
	var look: Dictionary = v.tower_damage_look(t.cell)
	assert_near(float(look["bar"]), 0.5, 0.0001, "half of 300")
	assert_eq(look["mark"], &"damaged")


func test_a_knocked_out_tower_is_dim_with_the_stars_and_never_both_marks() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[1]
	t.health = 0
	t.knocked_out = true
	v.sync(0.0)
	var look: Dictionary = v.tower_damage_look(t.cell)
	assert_true(look["dim"], "dim")
	assert_eq(look["mark"], &"knocked_out")
	assert_eq(look["bar"], 0.0, "an empty bar")
	var items: Array = v.get("_tower_items")
	assert_eq(items.size(), 1, "one item for the tower")
	assert_eq((items[0] as MapStatus.TowerItem).mark, MapStatus.MARK_KNOCKED_OUT, "one damage mark, not the crack as well")
	var sprite: Sprite2D = (v.get("_towers") as Dictionary)[t.cell].sprite
	assert_eq(sprite.modulate, MapView.KNOCKED_DIM, "drawn dim")
	assert_true(sprite.modulate.r < 0.7 and sprite.modulate.a == 1.0, "dim, not see through")
	var other: Dictionary = v.tower_damage_look(b.towers[0].cell)
	assert_false(other["dim"], "its neighbors are not")


func test_the_ring_of_stars_turns_over_four_frames() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[0]
	t.health = 0
	t.knocked_out = true
	var seen: Dictionary = {}
	for i: int in 40:
		v.advance_effects(0.05)
		v.sync(0.0)
		seen[int(v.tower_damage_look(t.cell)["frame"])] = true
	assert_eq(seen.keys().size(), 4, "all four frames show: %s" % str(seen.keys()))
	for f: int in seen:
		assert_true(f >= 0 and f <= 3)


func test_a_repaired_tower_is_whole_again() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[0]
	t.health = 0
	t.knocked_out = true
	v.sync(0.0)
	assert_true(v.tower_damage_look(t.cell)["dim"])
	assert_eq(b.repair_tower(t.cell), Battle.DONE)
	var events: Array[Dictionary] = b.take_events()
	v.sync(0.0)
	v.play_events(events)
	var look: Dictionary = v.tower_damage_look(t.cell)
	assert_false(look["dim"], "no longer dim")
	assert_eq(look["bar"], -1.0, "no bar at full health")
	assert_eq(look["mark"], &"")
	var sprite: Sprite2D = (v.get("_towers") as Dictionary)[t.cell].sprite
	assert_eq(sprite.modulate, Color.WHITE)
	assert_eq(v.handled.get(&"repaired", 0), 1, "the repair was drawn")
	assert_eq(_shots(v).marked[MapShots.Fx.PLUS], 1, "a plus rises from it")
	assert_true(v.sparkles().bursts >= 1, "and a sparkle at its foot")


func test_a_knocked_out_tower_does_not_wear_the_doze_mark() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.towers[0].doze_ticks = 40
	b.towers[1].doze_ticks = 40
	b.towers[1].health = 0
	b.towers[1].knocked_out = true
	v.sync(0.0)
	assert_eq((v.get("_dozing") as Array).size(), 1, "only the working tower dozes")


func test_a_sold_tower_leaves_nothing_behind() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	var t: TowerState = b.towers[0]
	t.health = 20
	v.sync(0.0)
	var cell: Vector2i = t.cell
	assert_eq(b.sell_tower(cell), Battle.DONE)
	v.sync(0.0)
	assert_eq(v.tower_damage_look(cell), {}, "no tower, no look")
	assert_eq((v.get("_tower_items") as Array).size(), 0)


# Effects of the events.

func test_a_bite_shows_teeth_over_the_tower() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	b.start_next_wave()
	var events: Array[Dictionary] = _until(b, v, &"tower_hit")
	assert_false(events.is_empty(), "the biter bit")
	assert_eq(v.handled.get(&"tower_hit", 0), 1)
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 1, "teeth")
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 0, "no stomp ring")
	var hit: Vector2i = Vector2i(-1, -1)
	for e: Dictionary in events:
		if e["kind"] == &"tower_hit":
			hit = e["cell"]
	assert_true(Td.NEAR.has(hit), "a near tower, %s" % hit)
	var look: Dictionary = v.tower_damage_look(hit)
	assert_near(float(look["bar"]), 0.95, 0.0001, "the bar shows 5 of 100 lost")
	assert_eq(look["mark"], &"")
	var tv: MapView.TowerView = (v.get("_towers") as Dictionary)[hit]
	assert_true(tv.kick_t >= 0.0 and v.get("_fx_time") - tv.kick_t < 0.01, "the tower jolted")


func test_a_stomp_is_one_ring_however_many_towers_it_hits() -> void:
	var b: Battle = Td.small("test_stomper")
	var v: MapView = _view(b)
	b.start_next_wave()
	var events: Array[Dictionary] = _until(b, v, &"tower_hit", 200)
	var hits: int = 0
	for e: Dictionary in events:
		if e["kind"] == &"tower_hit":
			hits += 1
	assert_eq(hits, 4, "the four towers in reach were hit")
	assert_eq(v.handled.get(&"tower_hit", 0), 4)
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 1, "one ring")
	assert_eq(_flashes(v, MapShots.Fx.PULSE, MapShots.Hue.STOMP), 1, "a stomp ring")
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 0, "no teeth")
	assert_true(v.sparkles().bursts >= 5, "dust at its feet and on each tower: %d" % v.sparkles().bursts)
	for cell: Vector2i in Td.NEAR + Td.FAR:
		assert_near(float(v.tower_damage_look(cell)["bar"]), 0.8, 0.0001, "each lost 20 of 100")


func test_two_stompers_in_one_tick_make_two_rings() -> void:
	var b: Battle = Td.small("test_stomper", 2)
	var v: MapView = _view(b)
	b.start_next_wave()
	_until(b, v, &"tower_hit", 400)
	var rings: int = _shots(v).marked[MapShots.Fx.PULSE]
	assert_true(rings >= 1 and rings <= 2, "a ring each: %d" % rings)
	assert_eq(rings, _flashes(v, MapShots.Fx.PULSE, MapShots.Hue.STOMP))


func test_a_stomp_ring_is_as_wide_as_the_reach() -> void:
	var b: Battle = Td.small("test_stomper")
	var v: MapView = _view(b)
	b.start_next_wave()
	_until(b, v, &"tower_hit", 200)
	for f: MapShots.Flash in _shots(v).flashes:
		if f.kind == MapShots.Fx.PULSE:
			assert_near(f.size, 2.5 * MapView.CELL, 0.01, "reach 250 is 2.5 cells")


func test_a_drop_from_a_flyer_is_a_small_knock_not_a_bite() -> void:
	var b: Battle = Td.small("test_dropper")
	var v: MapView = _view(b)
	b.start_next_wave()
	_until(b, v, &"tower_hit", 400)
	assert_true(v.handled.get(&"tower_hit", 0) >= 1)
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 0, "teeth are for creatures on foot")
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 0)
	assert_true(_shots(v).marked[MapShots.Fx.HIT] >= 1, "a small flash on the tower")


func test_a_hit_with_no_attack_on_its_creature_is_a_small_knock() -> void:
	# A burst comes from a creature with no tower_attack (S19). The tower is still hit.
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"tower_hit", "cell": Td.NEAR[0], "id": 99, "enemy": &"scamp", "damage": 30, "health": 70}])
	assert_eq(v.handled.get(&"tower_hit", 0), 1)
	assert_eq(_shots(v).marked[MapShots.Fx.BITE], 0)
	assert_eq(_shots(v).marked[MapShots.Fx.HIT], 1)


func test_a_hit_from_a_creature_the_view_never_saw_still_draws() -> void:
	var b: Battle = Td.small("test_stomper")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([{"kind": &"tower_hit", "cell": Td.NEAR[0], "id": 12345, "enemy": &"test_stomper", "damage": 20, "health": 80}])
	assert_eq(_shots(v).marked[MapShots.Fx.PULSE], 1, "the ring comes up at the tower")


func test_a_knock_out_draws_dust_and_the_stars_follow() -> void:
	var b: Battle = Td.small("test_grabber")
	var v: MapView = _view(b)
	b.start_next_wave()
	var before: int = 0
	var events: Array[Dictionary] = []
	for i: int in 1200:
		before = v.sparkles().bursts
		events = _tick(b, v)
		var out: bool = false
		for e: Dictionary in events:
			out = out or e["kind"] == &"knocked_out"
		if out:
			break
	assert_false(events.is_empty())
	assert_eq(v.handled.get(&"knocked_out", 0), 1)
	assert_true(v.sparkles().bursts >= before + 2, "dust and a twinkle")
	var out_cell: Vector2i = Vector2i(-1, -1)
	for e: Dictionary in events:
		if e["kind"] == &"knocked_out":
			out_cell = e["cell"]
	assert_eq(v.tower_damage_look(out_cell)["mark"], &"knocked_out")
	assert_true(v.tower_damage_look(out_cell)["dim"])


func test_mended_puts_a_hammer_on_each_tower() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	var cells: Array[Vector2i] = [Vector2i(2, 1), Vector2i(4, 1), Vector2i(1, 1)]
	v.play_events([{"kind": &"mended", "cell": Vector2i(5, 1), "cells": cells}])
	assert_eq(v.handled.get(&"mended", 0), 1)
	assert_eq(_shots(v).marked[MapShots.Fx.HAMMER], 3, "one hammer a tower")
	assert_eq(_flashes(v, MapShots.Fx.HAMMER), 3)


func test_mended_shows_at_most_eight_hammers() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	var cells: Array[Vector2i] = []
	for i: int in 20:
		cells.append(Vector2i(i % 7, i / 7))
	v.play_events([{"kind": &"mended", "cell": Vector2i(5, 1), "cells": cells}])
	assert_eq(_shots(v).marked[MapShots.Fx.HAMMER], MapView.MEND_MARKS)


# The Firefly Jar's spark.

func test_the_jar_fires_a_spark() -> void:
	assert_eq(MapShots.look_for(&"firefly_jar", 0), MapShots.Look.SPARK)
	assert_eq(MapShots.look_for(&"firefly_jar", 1), MapShots.Look.SPARK)
	assert_eq(MapShots.look_for(&"firefly_jar", -1), MapShots.Look.SPARK)
	assert_true(MapShots.look_is_placed(MapShots.Look.SPARK), "its hit marks come as the bolt passes")
	assert_eq(MapShots.SPEED.size(), MapShots.Look.size(), "a row for every look")
	assert_eq(MapShots.SHORTEST.size(), MapShots.Look.size())
	assert_eq(MapShots.LONGEST.size(), MapShots.Look.size())
	assert_eq(MapShots.ARC.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_TIME.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_SQUASH.size(), MapShots.Look.size())
	assert_eq(MapView.KICK_LEAN.size(), MapShots.Look.size())
	assert_eq(MapShots.LIFE.size(), MapShots.Fx.size())
	assert_eq(MapShots.HUES.size(), MapShots.Hue.size())


func _spark_event(cell: Vector2i, count: int) -> Dictionary:
	var ids: Array[int] = []
	var ats: Array[Vector2i] = []
	for i: int in count:
		ids.append(10 + i)
		ats.append(Vector2i(60000 + i * 17000, 40000 + (i % 2) * 15000))
	return {"kind": &"fired", "cell": cell, "tower": &"firefly_jar", "spec": 0, "targets": ids, "at": ats}


func test_a_spark_is_one_drawn_shot_through_every_target_in_order() -> void:
	var b: Battle = Td.small("test_biter")
	assert_eq(b.place_tower(Vector2i(2, 6), &"firefly_jar"), Battle.DONE)
	var v: MapView = _view(b)
	v.sync(0.0)
	var e: Dictionary = _spark_event(Vector2i(2, 6), 4)
	v.play_events([e])
	var shots: MapShots = _shots(v)
	assert_eq(shots.launched[MapShots.Look.SPARK], 1, "one shot for the fired event")
	assert_eq(shots.shots.size(), 1)
	var s: MapShots.Shot = shots.shots[0]
	assert_eq(s.path.size(), 5, "the jar, then four creatures")
	for i: int in 4:
		assert_eq(s.path[i + 1], Vector2((e["at"] as Array)[i] as Vector2i) * MapView.PX_PER_SUB, "hit %d in order" % i)
	assert_eq(s.path[0], MapShots.muzzle(&"firefly_jar", Vector2i(2, 6), 1, 0), "from the jar")
	assert_eq(shots.marked[MapShots.Fx.HIT], 4, "a crackle on each")
	assert_eq(shots.marked[MapShots.Fx.MUZZLE], 1)
	assert_true(s.hold > 0.0, "the bolt stays a moment after it arrives")


func test_a_spark_stays_a_moment_then_ends() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_spark_event(Vector2i(2, 6), 3)])
	var shots: MapShots = _shots(v)
	var s: MapShots.Shot = shots.shots[0]
	var fx: float = v.get("_fx_time")
	shots.advance(s.t1 + s.hold * 0.5)
	assert_eq(shots.shots.size(), 1, "still drawn while it fades")
	shots.advance(s.t1 + s.hold + 0.01)
	assert_eq(shots.shots.size(), 0, "gone after the hold")
	assert_true(s.t1 > fx and s.t1 - fx <= MapShots.LONGEST[MapShots.Look.SPARK] + 0.0001, "it reaches the end quickly")


func test_a_spark_with_no_target_draws_nothing() -> void:
	var b: Battle = Td.small("test_biter")
	var v: MapView = _view(b)
	v.sync(0.0)
	v.play_events([_spark_event(Vector2i(2, 6), 0)])
	assert_eq(_shots(v).launched[MapShots.Look.SPARK], 0)


func test_spark_hit_marks_are_timed_along_the_bolt() -> void:
	var shots: MapShots = MapShots.new()
	var hits: PackedVector2Array = PackedVector2Array([Vector2(300, 0), Vector2(300, 300), Vector2(0, 300)])
	var times: PackedFloat32Array = shots.launch_spark(Vector2.ZERO, hits, 1.0)
	assert_eq(times.size(), 3)
	assert_true(times[0] > 1.0 and times[1] > times[0] and times[2] > times[1], "later jumps come later")
	assert_near(times[2], shots.shots[0].t1, 0.0001, "the last is the end")
	shots.free()


func test_a_crowd_of_sparks_stays_within_the_cap() -> void:
	var shots: MapShots = MapShots.new()
	for i: int in MapShots.MAX_SHOTS * 2:
		shots.launch_spark(Vector2.ZERO, PackedVector2Array([Vector2(200, 100), Vector2(400, 200)]), 0.0)
	assert_eq(shots.shots.size(), MapShots.MAX_SHOTS)
	assert_true(shots.flashes.size() <= MapShots.MAX_FLASHES)
	shots.free()


# Cost.

func test_events_leave_no_nodes_behind() -> void:
	var b: Battle = Td.small("test_stomper")
	var v: MapView = _view(b)
	v.sync(0.0)
	var nodes: int = _count(v)
	var sprites: int = v.sprite_count()
	for i: int in 30:
		v.play_events([
			{"kind": &"tower_hit", "cell": Td.NEAR[0], "id": 1, "enemy": &"test_stomper", "damage": 20, "health": 80},
			{"kind": &"tower_hit", "cell": Td.NEAR[1], "id": 1, "enemy": &"test_stomper", "damage": 20, "health": 80},
			{"kind": &"knocked_out", "cell": Td.NEAR[0], "tower": &"sling_post"},
			{"kind": &"repaired", "cell": Td.NEAR[0], "tower": &"sling_post", "gold": 10},
			{"kind": &"mended", "cell": Td.FAR[0], "cells": [Td.NEAR[0], Td.NEAR[1]]},
			_spark_event(Vector2i(2, 6), 3),
		])
		v.advance_effects(2.0)
	v.sync(0.0)
	assert_eq(_count(v), nodes, "the same nodes after thirty rounds")
	assert_eq(v.sprite_count(), sprites)
	assert_false(_shots(v).is_busy(), "every effect ended")


func _count(n: Node) -> int:
	var total: int = 1
	for c: Node in n.get_children():
		total += _count(c)
	return total


func test_the_status_overlay_redraws_only_when_the_towers_change() -> void:
	var status: MapStatus = MapStatus.new()
	var item: MapStatus.TowerItem = MapStatus.TowerItem.new()
	item.center = Vector2(100, 100)
	item.hp = 0.5
	item.mark = MapStatus.MARK_DAMAGED
	var items: Array[MapStatus.TowerItem] = [item]
	status.set_towers(items)
	var sig: int = status.get("_tower_sig")
	status.set_towers(items)
	assert_eq(status.get("_tower_sig"), sig, "the same towers, the same signature")
	item.hp = 0.4
	status.set_towers(items)
	assert_ne(status.get("_tower_sig"), sig, "a hit changes it")
	var after: int = status.get("_tower_sig")
	item.frame = 1
	status.set_towers(items)
	assert_ne(status.get("_tower_sig"), after, "a turn of the stars changes it")
	status.free()
