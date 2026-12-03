# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## MapView on the expansion's cast (docs/ARCHITECTURE.md 14.10, build step V4): the four new towers
## and their paths, the eight new creatures and four bosses, the three new shots (one drawn shot per
## pulse or line, one beam per lured flyer), a mark for every status, the nap pose, the dig mound,
## low flyers, growth, blinks and hops that snap, dozing towers, and the atlas budget. Played on
## the sim's expansion catalog (tests/sim/fixtures/creature_fixtures.gd) because data/stats/ has
## none of the new content until E5.1. Every view is freed at the end with the node count back
## where it started.

const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")
const GUARD_TICKS: int = 30000
## The Fold5's inner screen asks for this sharpness (a cell about 160 px): everything must fit.
const INNER_SCALE: float = 1.25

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


func _nodes() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))


func _creature(v: MapView, id: int) -> MapView.CreatureView:
	return (v.get("_creatures") as Dictionary)[id] as MapView.CreatureView


func _status(v: MapView) -> MapStatus:
	return v.get("_status") as MapStatus


func _shots(v: MapView) -> MapShots:
	return v.get("_shots") as MapShots


func _bit(mark: StringName) -> int:
	return 1 << Silhouettes.MARKS.find(mark)


## Steps until `count` creatures stand on the map (or the guard), drawing every tick.
func _until(b: Battle, v: MapView, count: int) -> void:
	var guard: int = 0
	while b.enemies.size() < count and guard < 4000:
		v.play_events(Fx.tick(b))
		v.sync(1.0)
		guard += 1


## Plays the running wave to its end, drawing every tick. Returns the events seen, by kind, and
## checks one node per live creature on every frame.
func _play(b: Battle, v: MapView, label: String) -> Dictionary:
	var seen: Dictionary = {}
	var ticks: int = 0
	while b.phase == Battle.Phase.WAVE and ticks < GUARD_TICKS:
		var events: Array[Dictionary] = Fx.tick(b)
		for e: Dictionary in events:
			seen[e["kind"]] = int(seen.get(e["kind"], 0)) + 1
		v.sync(1.0)
		v.play_events(events)
		if v.creature_count() != b.enemies.size():
			fail("%s tick %d: %d nodes for %d creatures" % [label, b.tick, v.creature_count(), b.enemies.size()])
			break
		ticks += 1
	assert_true(ticks < GUARD_TICKS, "%s: the wave ended" % label)
	v.advance_effects(3.0)
	v.sync(0.0)
	return seen


func _defend(b: Battle) -> void:
	Fx.build(b, Vector2i(2, 4), &"sling_post", 3, 1)
	Fx.build(b, Vector2i(4, 4), &"sling_post", 3, 0)
	Fx.build(b, Vector2i(2, 6), &"bramble_cottage", 3, 0)
	Fx.build(b, Vector2i(1, 9), &"longbow_loft", 3, 0)
	Fx.build(b, Vector2i(4, 9), &"snow_fort", 2)
	Fx.build(b, Vector2i(4, 6), &"scarecrow", 2)
	Fx.build(b, Vector2i(4, 2), &"moth_lantern", 2)


func _assert_clean(v: MapView, label: String) -> void:
	assert_eq(v.creature_count(), 0, "%s: no creature node left" % label)
	assert_eq(v.ghost_count(), 0, "%s: no ghost left" % label)
	assert_false(v.is_effect_busy(), "%s: no effect left" % label)
	var pool: Array = v.get("_pool")
	assert_eq(pool.size(), v.sprite_count() - v.tower_count(), "%s: every creature sprite is back in the pool" % label)
	for sp: Variant in pool:
		assert_false((sp as Sprite2D).visible, "%s: a pooled sprite is hidden" % label)


# The fixtures themselves.

func test_the_fixture_catalog_holds_the_whole_new_cast() -> void:
	var cat: Catalog = Fx.Cx.catalog()
	for id: String in Fx.EXPANSION_TOWER_IDS:
		assert_true(cat.has_tower(StringName(id)), "tower %s" % id)
		assert_true(Silhouettes.has_tower(StringName(id)), "drawn tower %s" % id)
	for id: String in Fx.EXPANSION_ENEMY_IDS + Fx.EXPANSION_BOSS_IDS:
		assert_true(cat.has_enemy(StringName(id)), "creature %s" % id)
		assert_true(Silhouettes.has_enemy(StringName(id)), "drawn creature %s" % id)
	for id: String in Fx.EXPANSION_BOSS_IDS:
		assert_true(cat.enemy(StringName(id)).boss, "%s is a boss in the data" % id)


# Every new creature and boss, and every look of every new tower.

func test_every_new_creature_and_boss_plays_a_full_wave_with_no_leak() -> void:
	var ids: Array = Fx.EXPANSION_ENEMY_IDS + Fx.EXPANSION_BOSS_IDS
	for id: String in ids:
		var before: int = _nodes()
		var boss: bool = Fx.EXPANSION_BOSS_IDS.has(id)
		var groups: Array = [Fx.group(id, 1 if boss else 6, 600)]
		var b: Battle = Fx.expansion([groups], 50 if boss else 100)
		_defend(b)
		var v: MapView = _view(b)
		b.start_next_wave()
		var seen: Dictionary = _play(b, v, id)
		_assert_clean(v, id)
		assert_true(int(seen.get("spawned", 0)) >= 1, "%s: it came" % id)
		var needs: Dictionary = {
			&"burrowbelly": &"burrowed", &"yawner": &"yawned", &"blinker": &"blinked",
			&"snowsnore": &"yawned", &"glimmertoad": &"blinked",
		}
		if needs.has(StringName(id)):
			var kind: StringName = needs[StringName(id)]
			assert_true(int(seen.get(kind, 0)) > 0, "%s: the sim sent %s" % [id, kind])
			assert_true(int(v.handled.get(kind, 0)) > 0, "%s: the view handled %s" % [id, kind])
		assert_true(int(v.handled.get(&"defeated", 0)) > 0, "%s: something puffed" % id)
		v.get_parent().remove_child(v)
		v.free()
		_views.clear()
		assert_eq(_nodes(), before, "%s: no node leaked" % id)


func test_every_look_of_the_new_towers_stands_and_fires_with_no_leak() -> void:
	var looks: Array = [[1, -1], [2, -1], [3, 0], [3, 1]]
	for id: String in Fx.EXPANSION_TOWER_IDS:
		for look: Array in looks:
			var label: String = "%s tier %d spec %d" % [id, look[0], look[1]]
			var before: int = _nodes()
			var enemy: String = "flitter" if id == "moth_lantern" else "scamp"
			var b: Battle = Fx.expansion([[Fx.group(enemy, 8, 300)]], 100)
			assert_true(Fx.build(b, Vector2i(2, 4), StringName(id), look[0], look[1]), label)
			var v: MapView = _view(b)
			assert_eq(v.tower_count(), 0)
			v.sync(0.0)
			assert_eq(v.tower_count(), 1, "%s: drawn" % label)
			var atlas: MapAtlas = v.get("_atlas") as MapAtlas
			assert_not_null(atlas.entry_for(MapAtlas.tower_key(StringName(id), look[0], look[1])), "%s: on the sheet" % label)
			b.start_next_wave()
			var fired: int = 0
			var guard: int = 0
			while b.phase == Battle.Phase.WAVE and guard < GUARD_TICKS:
				var events: Array[Dictionary] = Fx.tick(b)
				for e: Dictionary in events:
					if e["kind"] == &"fired":
						fired += 1
				v.sync(1.0)
				v.play_events(events)
				guard += 1
			v.advance_effects(3.0)
			v.sync(0.0)
			if id == "scarecrow":
				assert_eq(fired, 0, "%s never fires" % label)
			else:
				assert_true(fired > 0, "%s fired" % label)
			_assert_clean(v, label)
			v.get_parent().remove_child(v)
			v.free()
			_views.clear()
			assert_eq(_nodes(), before, "%s: no node leaked" % label)


# The three new shots.

func test_a_pulse_is_one_drawn_shot_with_a_mark_on_each_creature() -> void:
	var b: Battle = Fx.expansion([[Fx.group("scamp", 12, 200)]], 100)
	Fx.build(b, Vector2i(2, 4), &"bramble_cottage", 3, 0)
	var v: MapView = _view(b)
	var shots: MapShots = _shots(v)
	b.start_next_wave()
	var fired: int = 0
	var targets: int = 0
	var guard: int = 0
	while b.phase == Battle.Phase.WAVE and guard < GUARD_TICKS:
		var events: Array[Dictionary] = Fx.tick(b)
		for e: Dictionary in events:
			if e["kind"] == &"fired":
				fired += 1
				targets += (e["targets"] as Array).size()
		v.sync(1.0)
		v.play_events(events)
		assert_true(shots.shots.size() <= MapShots.MAX_SHOTS)
		guard += 1
	assert_true(fired >= 3, "the cottage pulsed")
	assert_eq(shots.launched[MapShots.Look.THORNS], fired, "one drawn shot a pulse")
	var total: int = 0
	for n: int in shots.launched:
		total += n
	assert_eq(total, fired, "and no other shot")
	assert_true(targets > fired, "some pulses hit several creatures")
	assert_eq(shots.marked[MapShots.Fx.HIT], targets, "a hit mark on each creature it hit")


func test_a_pulse_ring_opens_to_the_towers_real_reach() -> void:
	var b: Battle = Fx.expansion([[Fx.group("scamp", 6, 300)]], 100)
	Fx.build(b, Vector2i(2, 4), &"bramble_cottage", 3, 0)
	var v: MapView = _view(b)
	var shots: MapShots = _shots(v)
	b.start_next_wave()
	var guard: int = 0
	while shots.shots.is_empty() and guard < GUARD_TICKS:
		v.play_events(Fx.tick(b))
		v.sync(1.0)
		guard += 1
	var shot: MapShots.Shot = shots.shots[0]
	assert_eq(shot.look, MapShots.Look.THORNS)
	assert_near(shot.radius, 2.0 * MapView.CELL, 0.01, "a Wild Bramble's ring is 2.0 tiles")
	assert_eq(shot.from, (Vector2(2.5, 4.5)) * MapView.CELL, "centered on the cottage")
	assert_eq(shot.target, -1, "it follows no creature")


func test_a_line_is_one_snowball_from_the_tower_along_to() -> void:
	var b: Battle = Fx.expansion([[Fx.group("scamp", 12, 200)]], 100)
	Fx.build(b, Vector2i(2, 4), &"snow_fort", 3, 0)
	var v: MapView = _view(b)
	var shots: MapShots = _shots(v)
	b.start_next_wave()
	var fired: int = 0
	var targets: int = 0
	var checked: bool = false
	var guard: int = 0
	while b.phase == Battle.Phase.WAVE and guard < GUARD_TICKS:
		var events: Array[Dictionary] = Fx.tick(b)
		v.sync(1.0)
		v.play_events(events)
		for e: Dictionary in events:
			if e["kind"] != &"fired":
				continue
			fired += 1
			targets += (e["targets"] as Array).size()
			if not checked:
				var shot: MapShots.Shot = shots.shots[shots.shots.size() - 1]
				assert_eq(shot.look, MapShots.Look.BIG_SNOWBALL, "the Big Snowball path rolls the big one")
				assert_eq(shot.from, (Vector2(2.5, 4.5)) * MapView.CELL, "from the tower's center")
				assert_eq(shot.to, Vector2(e["to"] as Vector2i) * MapView.PX_PER_SUB, "to the end of the sim's line")
				assert_near(shot.radius, 0.5 * MapView.CELL, 0.01, "as wide as the line, 1.0 tile")
				checked = true
		guard += 1
	assert_true(checked and fired >= 2, "the fort fired")
	assert_eq(shots.launched[MapShots.Look.BIG_SNOWBALL], fired, "one drawn shot a line")
	assert_eq(shots.marked[MapShots.Fx.HIT], targets, "a hit mark on each creature on the line")


func test_a_lure_is_one_beam_for_each_flyer_it_hits() -> void:
	var b: Battle = Fx.expansion([[Fx.group("flitter", 8, 150)]], 100)
	Fx.build(b, Vector2i(2, 4), &"moth_lantern", 3, 1)
	var v: MapView = _view(b)
	var shots: MapShots = _shots(v)
	b.start_next_wave()
	var targets: int = 0
	var most: int = 0
	var guard: int = 0
	while b.phase == Battle.Phase.WAVE and guard < GUARD_TICKS:
		var events: Array[Dictionary] = Fx.tick(b)
		for e: Dictionary in events:
			if e["kind"] == &"fired":
				targets += (e["targets"] as Array).size()
				most = maxi(most, (e["targets"] as Array).size())
		v.sync(1.0)
		v.play_events(events)
		guard += 1
	assert_true(targets > 0)
	assert_true(most >= 2, "the Garland lured several at once")
	assert_eq(shots.launched[MapShots.Look.BEAM], targets, "one beam a lured flyer")
	var muzzles: Array[Vector2] = []
	for i: int in 3:
		muzzles.append(MapShots.muzzle(&"moth_lantern", Vector2i(2, 4), 3, 1, i))
	assert_true(muzzles[0] != muzzles[1] and muzzles[1] != muzzles[2], "each beam leaves from its own lantern")


# Statuses.

## A battle with `type` on the map, stepped until it is there and drawn.
func _with(type: String, tower: Array = [], offered: Array = []) -> Array:
	var b: Battle = Fx.expansion([[Fx.group(type, 2, 700)]], 100, Fx.ARENA_GRID, 2, offered)
	if not tower.is_empty():
		Fx.build(b, tower[0], tower[1], tower[2])
	var v: MapView = _view(b)
	b.start_next_wave()
	_until(b, v, 1)
	for i: int in 10:
		v.play_events(Fx.tick(b))
		v.sync(1.0)
	return [b, v]


func test_a_napping_creature_lies_on_its_side_with_the_crescent() -> void:
	var made: Array = _with("sleepyhead")
	var b: Battle = made[0]
	var v: MapView = made[1]
	var e: EnemyState = b.enemies[0]
	var view: MapView.CreatureView = _creature(v, e.id)
	assert_eq(view.sprite.rotation, 0.0, "standing")
	var stood: Vector2 = view.sprite.position
	e.nap_ticks = 40
	e.napped = true
	v.sync(1.0)
	assert_near(absf(view.sprite.rotation), PI * 0.5, 0.0001, "on its side")
	assert_true((_status(v).items.has(view.item)) and view.item.marks & _bit(&"napping") != 0, "with the napping mark")
	assert_true(view.sprite.position != stood)
	assert_eq(view.frame, 0, "it does not walk in its sleep")
	e.nap_ticks = 0
	v.sync(1.0)
	assert_eq(view.sprite.rotation, 0.0, "up again when it wakes")
	assert_eq(view.item.marks & _bit(&"napping"), 0)


func test_a_creature_that_dug_under_is_its_dirt_mound() -> void:
	var made: Array = _with("burrowbelly")
	var b: Battle = made[0]
	var v: MapView = made[1]
	var e: EnemyState = b.enemies[0]
	var view: MapView.CreatureView = _creature(v, e.id)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	var normal: Rect2 = view.sprite.region_rect
	e.dig_ticks = 30
	v.sync(1.0)
	assert_eq(view.look, MapView.LOOK_DUG)
	var mounds: Array = atlas.mark_rects[&"dug"]
	assert_eq(mounds.size(), 4, "the only mark that moves has four frames")
	assert_true(mounds.has(view.sprite.region_rect), "the sprite is a frame of the mound")
	assert_false(view.sprite.region_rect == normal)
	assert_true(v.enemy_at(v.get_global_transform() * view.center) == e.id, "it is drawn, so it can be tapped")
	var seen: Dictionary = {}
	for i: int in 30:
		v.advance_effects(0.07)
		v.sync(1.0)
		seen[view.sprite.region_rect] = true
	assert_true(seen.size() >= 3, "the mound animates")
	e.dig_ticks = 0
	v.sync(1.0)
	assert_eq(view.look, MapView.LOOK_HIGH)
	assert_eq(view.sprite.region_rect.size, normal.size, "the creature comes back")


func test_a_lured_flyer_is_drawn_lower_with_its_ring() -> void:
	var made: Array = _with("flitter", [], ["sling_post"])
	var b: Battle = made[0]
	var v: MapView = made[1]
	assert_eq(v.get("_lures"), false, "no lantern here")
	# The lowered picture is made when a flyer first goes low even where no tower lures.
	var e: EnemyState = b.enemies[0]
	var view: MapView.CreatureView = _creature(v, e.id)
	var high: float = view.center.y
	var flight: float = view.item.ground_center.y
	e.low_ticks = 40
	v.sync(1.0)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	assert_true(atlas.low_rects.has(&"flitter"))
	assert_eq(view.look, MapView.LOOK_LOW)
	assert_near(view.center.y - high, MapAtlas.LOW_DROP * view.size_px, 0.01, "lower, just above its shadow")
	assert_near(view.item.ground_center.y, flight, 0.01, "the ring stays on the shadow line")
	assert_true(view.item.marks & _bit(&"low") != 0, "with the low ring")
	assert_true(_status(v).items.has(view.item))
	e.low_ticks = 0
	v.sync(1.0)
	assert_eq(view.look, MapView.LOOK_HIGH)
	assert_eq(view.item.marks & _bit(&"low"), 0)


func test_a_lantern_bakes_the_lowered_flyers_in_advance() -> void:
	var plain: Battle = Fx.expansion([[Fx.group("flitter", 2, 700), Fx.group("scamp", 1, 700)]], 100, Fx.ARENA_GRID, 2, ["sling_post", "bakery"])
	var v: MapView = _view(plain)
	assert_false((v.get("_atlas") as MapAtlas).low_rects.has(&"flitter"), "not without a lantern")
	assert_false(v.get("_lures"))
	var card: Array[Dictionary] = [{"type": "add_tower", "tower": "moth_lantern"}]
	assert_eq(plain.add_effects(card, false), Battle.DONE)
	v.sync(0.0)
	assert_true(v.get("_lures"), "a card that adds a lantern turns it on")
	var lit: Battle = Fx.expansion([[Fx.group("flitter", 2, 700)]], 100)
	assert_true(((_view(lit)).get("_atlas") as MapAtlas).low_rects.has(&"flitter"), "a level with a lantern bakes them")


func test_hidden_frightened_and_awake_creatures_wear_their_marks() -> void:
	var b: Battle = Fx.expansion([[Fx.group("scamp", 6, 300), Fx.group("mistwisp", 1, 1000, 100), Fx.group("hootling", 1, 1000, 200)]], 100)
	Fx.build(b, Vector2i(2, 4), &"scarecrow", 2)
	var v: MapView = _view(b)
	b.start_next_wave()
	var hidden: bool = false
	var afraid: bool = false
	var awake: bool = false
	var guard: int = 0
	while b.phase == Battle.Phase.WAVE and guard < 900:
		v.play_events(Fx.tick(b))
		v.sync(1.0)
		for e: EnemyState in b.enemies:
			var view: MapView.CreatureView = _creature(v, e.id)
			var marks: int = view.item.marks
			if e.hidden:
				assert_true(marks & _bit(&"hidden") != 0, "hidden creature %d wears the curl" % e.id)
				hidden = true
			else:
				assert_eq(marks & _bit(&"hidden"), 0)
			if e.fright_ticks > 0:
				assert_true(marks & _bit(&"fright") != 0)
				afraid = true
			if e.awake:
				assert_true(marks & _bit(&"awake") != 0)
				awake = true
		guard += 1
	assert_true(hidden and afraid and awake, "all three showed: %s %s %s" % [hidden, afraid, awake])


func test_a_dozing_tower_wears_the_doze_mark() -> void:
	var b: Battle = Fx.expansion([[Fx.group("scamp", 1, 700)]], 100)
	Fx.build(b, Vector2i(2, 4), &"sling_post", 1)
	Fx.build(b, Vector2i(4, 4), &"sling_post", 1)
	var v: MapView = _view(b)
	v.sync(0.0)
	assert_eq(_status(v).dozing.size(), 0)
	b.tower_at(Vector2i(2, 4)).doze_ticks = 20
	v.sync(0.0)
	assert_eq(_status(v).dozing.size(), 1, "one tower dozes")
	var center: Vector2 = (Vector2(2.5, 4.5)) * MapView.CELL
	assert_true(_status(v).dozing[0].distance_to(center) < 0.1 * MapView.CELL, "over that tower")
	b.tower_at(Vector2i(2, 4)).doze_ticks = 0
	v.sync(0.0)
	assert_eq(_status(v).dozing.size(), 0, "and it wakes")


# Growth.

func test_growth_scales_between_the_start_and_the_cap() -> void:
	assert_near(MapView.growth(40, 40, 300), 1.0, 0.0001, "no growth yet")
	assert_near(MapView.growth(40, 80, 300), 1.25, 0.0001, "halfway to the cap")
	assert_near(MapView.growth(40, 120, 300), 1.5, 0.0001, "1.5 times at the cap")
	assert_near(MapView.growth(40, 500, 300), 1.5, 0.0001, "never above it")
	assert_near(MapView.growth(3400, 4250, 150), 1.25, 0.0001, "Snowsnore halfway")
	assert_near(MapView.growth(3400, 5100, 150), 1.5, 0.0001, "Snowsnore at its cap")


func test_growth_guards_a_cap_that_equals_the_start() -> void:
	# 40 * 101 / 100 truncates to 40: nothing to grow to, and nothing to divide by.
	assert_near(MapView.growth(40, 40, 101), 1.0, 0.0001)
	assert_near(MapView.growth(1, 1, 150), 1.0, 0.0001)
	assert_near(MapView.growth(0, 0, 300), 1.0, 0.0001)


func test_a_grower_is_drawn_larger_as_it_grows_from_its_feet() -> void:
	var made: Array = _with("snowroller")
	var b: Battle = made[0]
	var v: MapView = made[1]
	var e: EnemyState = b.enemies[0]
	var view: MapView.CreatureView = _creature(v, e.id)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	e.max_health = e.start_health
	e.health = e.max_health
	v.sync(1.0)
	var small: float = view.sprite.scale.x
	var feet: Vector2 = view.sprite.position
	e.max_health = e.start_health * 3
	v.sync(1.0)
	assert_near(view.sprite.scale.x / small, 1.5, 0.0001, "1.5 times at its cap")
	assert_eq(view.sprite.position, feet, "it grows from its feet")
	assert_near(view.item.size, view.size_px * 1.5, 0.01, "and so do its bar and marks")
	assert_near(view.sprite.scale.x * atlas.texel_scale, 1.5, 0.0001)


# Blinks and hops.

func test_a_blink_snaps_to_the_landing_with_no_streak() -> void:
	var b: Battle = Fx.expansion([[Fx.group("blinker", 1, 700)]], 100, Fx.GALLERY_GRID, 0)
	var v: MapView = _view(b)
	b.start_next_wave()
	var blinked: bool = false
	var guard: int = 0
	while not blinked and guard < 600:
		var events: Array[Dictionary] = Fx.tick(b)
		var bursts: int = v.sparkles().bursts
		v.sync(1.0)
		v.play_events(events)
		for e: Dictionary in events:
			if e["kind"] != &"blinked":
				continue
			blinked = true
			assert_eq(v.sparkles().bursts, bursts + 2, "sparkles where it was and where it landed")
			var en: EnemyState = b.enemies[0]
			var landed: Vector2 = Vector2(en.prev_pos) * MapView.PX_PER_SUB
			var at_start: Vector2 = v.creature_center(en.id)
			assert_true(at_start.distance_to(landed) < MapView.CELL * 0.6, "drawn at the landing, not between")
			v.sync(0.5)
			var mid: Vector2 = v.creature_center(en.id)
			assert_true(mid.distance_to(landed) < MapView.CELL * 0.6, "and half a tick later still beside it")
			var before: Vector2 = Vector2(e["from"] as Vector2i) * MapView.PX_PER_SUB
			assert_true(before.distance_to(landed) > MapView.CELL * 1.2, "the hop was long")
		guard += 1
	assert_true(blinked, "it blinked")


# The atlas budget.

## What a sheet can hold, from the most to the least bounded (docs/ARCHITECTURE.md 14.10, 15.11, 15.13):
## a campaign level of regions 1 to 8 has a top tier of 3 and the creatures its waves bring (the real
## levels are measured below); a campaign level of regions 9 to 16 offers at most MAX_LEVEL_TOWERS
## towers at up to six tiers; a custom map or an Advanced run may offer any tower and send any creature
## (LevelData.MAX_TOWER_KINDS and Catalog.MAX_ENEMIES, far above what Silhouettes draws). In every case
## bake() lowers the sharpness until the sheet fits in MapAtlas.MAX_HEIGHT rows, so no sheet is ever
## taller. The tests check that, and how sharp the biggest sheets stay. Every tower look has the same
## tile, so which towers are taken does not matter. A level's waves bring few kinds of creature, counting
## what they split into or release (19 at most in the real levels): the ones with the biggest boxes are taken.
const MAX_LEVEL_TOWERS: int = 12
const MAX_LEVEL_CREATURES: int = 24
## Regions 1 to 8 are the campaign's first 48 levels.
const FIRST_REGIONS: int = 8
## The sharpness the biggest sheet of any kind of battle (all towers at six tiers, every creature) must
## keep: texels a pixel on the map. Under this the sheet is lowered so far that pictures look soft.
const SHARPEST_FLOOR: float = 0.5


## Adds what a battle on `level` puts on its sheet. A MapView does this itself, so this builds the
## view, reads its sheet and frees it.
func _level_sheet(game: GameData, id: StringName) -> MapAtlas:
	var b: Battle = Battle.create(game.levels[id], game.catalog, false, [])
	var view: MapView = MapView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(view)
	view.setup(b)
	var atlas: MapAtlas = view.get("_atlas") as MapAtlas
	_views.append(view)
	return atlas


func _everything(atlas: MapAtlas, top: int = 6) -> void:
	for i: int in mini(MAX_LEVEL_TOWERS, Silhouettes.TOWERS.size()):
		atlas.add_tower_looks(Silhouettes.TOWERS[i], top)
	var ids: Array[StringName] = []
	ids.append_array(Silhouettes.CREATURES)
	ids.append_array(Silhouettes.BOSSES)
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return Silhouettes.enemy_size(a, 100.0) > Silhouettes.enemy_size(b, 100.0))
	for id: StringName in ids.slice(0, MAX_LEVEL_CREATURES):
		atlas.add_enemy(id, Silhouettes.is_flyer(id))
	_add_the_rest(atlas)


func _add_the_rest(atlas: MapAtlas) -> void:
	atlas.add_marks()
	atlas.add_status_marks(true)
	atlas.add_shot_pieces()
	atlas.add_gates()
	atlas.add_route_pieces()


func _all_on_the_sheet(atlas: MapAtlas) -> void:
	assert_eq(atlas.size.x, MapAtlas.WIDTH)
	assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT, "within %d rows: %d" % [MapAtlas.MAX_HEIGHT, atlas.size.y])
	for e: MapAtlas.Entry in atlas.entries:
		assert_true(e.rect.end.x <= float(MapAtlas.WIDTH) and e.rect.end.y <= float(atlas.size.y), "%s is on the sheet" % e.key)


func test_every_real_level_of_regions_1_to_8_fits_the_sheet_at_the_inner_screens_sharpness() -> void:
	# A level of regions 1 to 8 has a top tier of 3: four looks a tower. Every real level, as the game builds it.
	var game: GameData = GameData.load_from("res://data")
	assert_eq(game.problems.size(), 0, "the data loads")
	var towers: Array[StringName] = []
	var creatures: Array[StringName] = []
	var worst: int = 0
	for r: int in mini(FIRST_REGIONS, game.campaign.size()):
		for id: StringName in game.campaign[r]["levels"]:
			var atlas: MapAtlas = _level_sheet(game, id)
			var rows: int = atlas.height_at(INNER_SCALE)
			worst = maxi(worst, rows)
			assert_true(rows <= MapAtlas.MAX_HEIGHT, "%s: %d rows at the inner screen's sharpness" % [id, rows])
			assert_eq(game.levels[id].top_tier, 3, "%s tops at tier 3" % id)
			for t: StringName in game.levels[id].towers:
				if not towers.has(t):
					towers.append(t)
			for c: StringName in atlas.enemy_rects:
				if not creatures.has(c):
					creatures.append(c)
	assert_true(worst > 0, "the levels were measured")
	# And the biggest sheet that cast could ask for: every tower of those regions, the 24 biggest creatures of them.
	var synthetic: MapAtlas = MapAtlas.new()
	for t: StringName in towers:
		synthetic.add_tower_looks(t, 3)
	var ids: Array[StringName] = creatures.duplicate()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return Silhouettes.enemy_size(a, 100.0) > Silhouettes.enemy_size(b, 100.0))
	for id: StringName in ids.slice(0, MAX_LEVEL_CREATURES):
		synthetic.add_enemy(id, Silhouettes.is_flyer(id))
	_add_the_rest(synthetic)
	var rows: int = synthetic.height_at(INNER_SCALE)
	assert_true(rows <= MapAtlas.MAX_HEIGHT, "%d towers of 3 tiers, %d creatures and every mark: %d rows" % [towers.size(), mini(ids.size(), MAX_LEVEL_CREATURES), rows])
	synthetic.bake(INNER_SCALE)
	assert_eq(synthetic.texel_scale, INNER_SCALE, "no lowering needed")
	_all_on_the_sheet(synthetic)
	synthetic.free()


func test_a_campaign_level_of_the_later_regions_stays_sharp_enough() -> void:
	# The most a campaign level offers: MAX_LEVEL_TOWERS towers at six tiers (ten looks each), the
	# MAX_LEVEL_CREATURES biggest creatures and every mark, with the damage marks' stars. It cannot be
	# as sharp as 1.25, but it stays above three quarters of a texel a pixel.
	var atlas: MapAtlas = MapAtlas.new()
	_everything(atlas)
	atlas.bake(INNER_SCALE)
	assert_true(atlas.texel_scale >= 0.75, "at least 0.75 texels a pixel: %.2f" % atlas.texel_scale)
	_all_on_the_sheet(atlas)
	atlas.free()


func test_the_biggest_sheet_any_battle_can_ask_for_fits_and_stays_readable() -> void:
	# A custom map or an Advanced run is not held to the campaign's 12 towers: it can offer every tower
	# Silhouettes draws (up to LevelData.MAX_TOWER_KINDS) at six tiers, and send every creature and boss
	# (up to Catalog.MAX_ENEMIES). Regions 15 and 16 add to Silhouettes' lists and this test follows them.
	var atlas: MapAtlas = MapAtlas.new()
	var count: int = mini(LevelData.MAX_TOWER_KINDS, Silhouettes.TOWERS.size())
	for i: int in count:
		atlas.add_tower_looks(Silhouettes.TOWERS[i], 6)
	var ids: Array[StringName] = []
	ids.append_array(Silhouettes.CREATURES)
	ids.append_array(Silhouettes.BOSSES)
	assert_true(ids.size() <= Catalog.MAX_ENEMIES, "no more creature kinds than a catalog holds")
	for id: StringName in ids:
		atlas.add_enemy(id, Silhouettes.is_flyer(id))
	_add_the_rest(atlas)
	# Too tall to be sharp at the inner screen's 1.25, so it is lowered, and only ever lowered to fit.
	atlas.bake(INNER_SCALE)
	assert_true(atlas.texel_scale >= SHARPEST_FLOOR, "%d towers and %d creatures at %.2f texels a pixel, at least %.2f" % [count, ids.size(), atlas.texel_scale, SHARPEST_FLOOR])
	assert_true(atlas.texel_scale <= INNER_SCALE, "never sharper than asked")
	_all_on_the_sheet(atlas)
	if atlas.texel_scale > MapAtlas.MIN_SCALE + 0.001:
		assert_true(atlas.height_at(atlas.texel_scale + MapAtlas.SCALE_STEP) > MapAtlas.MAX_HEIGHT, "the highest scale that fits")
	for asked: float in [0.25, 1.0, 2.0, 8.0]:
		atlas.bake(asked)
		assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT, "asked %.2f ends on a sheet that fits: %d rows" % [asked, atlas.size.y])
	atlas.free()


func test_the_sheet_lowers_its_sharpness_in_steps_until_it_fits() -> void:
	var atlas: MapAtlas = MapAtlas.new()
	_everything(atlas)
	assert_true(atlas.height_at(2.0) > MapAtlas.MAX_HEIGHT, "everything at 2.0 would be too tall: %d" % atlas.height_at(2.0))
	atlas.bake(2.0)
	assert_true(atlas.texel_scale < 2.0, "so it is lowered: %.2f" % atlas.texel_scale)
	assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT, "to a sheet of at most %d rows: %d" % [MapAtlas.MAX_HEIGHT, atlas.size.y])
	var steps: float = (2.0 - atlas.texel_scale) / MapAtlas.SCALE_STEP
	assert_near(steps, roundf(steps), 0.0001, "in whole steps of 0.25")
	assert_true(atlas.height_at(atlas.texel_scale + MapAtlas.SCALE_STEP) > MapAtlas.MAX_HEIGHT, "the highest scale that fits")
	atlas.bake(8.0)
	assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT, "any asked scale ends on a sheet that fits")
	atlas.free()
	var small: MapAtlas = MapAtlas.new()
	small.add_tower_looks(&"snow_fort")
	small.bake(2.0)
	assert_eq(small.texel_scale, 2.0, "a small sheet is baked as asked")
	small.free()


func test_every_status_mark_is_on_the_sheet_and_dug_and_night_have_four_frames() -> void:
	var atlas: MapAtlas = MapAtlas.new()
	atlas.add_status_marks()
	atlas.bake(1.0)
	var count: int = 0
	for mark: StringName in Silhouettes.MARKS:
		var frames: int = 4 if (mark == &"dug" or mark == &"night") else 1
		count += frames
		var rects: Array = atlas.mark_rects[mark]
		assert_eq(rects.size(), frames, "%s frames" % mark)
		for f: int in frames:
			assert_not_null(atlas.entry_for(MapAtlas.mark_key(mark, f)))
			assert_true((rects[f] as Rect2).size.x > 0.0)
	assert_eq(atlas.entries.size(), count, "one entry a frame, from the list of marks")
	atlas.free()


func test_the_new_cast_keeps_the_draw_call_budget_in_a_crowd() -> void:
	# No renderer here: this only checks that a crowd with every status draws from few nodes.
	var groups: Array = []
	for id: String in Fx.EXPANSION_ENEMY_IDS:
		groups.append(Fx.group(id, 8, 150))
	var b: Battle = Fx.expansion([groups], 100)
	_defend(b)
	var v: MapView = _view(b)
	b.start_next_wave()
	var peak: int = 0
	for i: int in 300:
		v.play_events(Fx.tick(b))
		v.sync(1.0)
		peak = maxi(peak, b.enemies.size())
	assert_true(peak >= 40, "a crowd: %d" % peak)
	assert_true(v.sprite_count() <= v.tower_count() + peak + 4, "one sprite a creature")
	assert_eq(_status(v).get_child_count(), 0, "marks are quads, not nodes")
