# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Tiers 4 to 6 and 20 row maps in MapView (docs/ARCHITECTURE.md 15.2, 15.4, 15.13): the sheet holds
## a look for every tier up to the full top, tiers 1 to 3 keep their keys and size, the baked ground
## stays within 4096 texels at every scale, and the map is mapped to cells the same way when it is
## scrolled. Drawing itself runs in tests/render/frames_checks.gd.

const Fx: GDScript = preload("res://tests/render/render_fixtures.gd")
const Tall: GDScript = preload("res://tests/render/tall_map_fixtures.gd")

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


func test_keys_of_tiers_1_to_3_do_not_change() -> void:
	assert_eq(MapAtlas.tower_key(&"sling_post", 1, -1), "t:sling_post:1:-1")
	assert_eq(MapAtlas.tower_key(&"sling_post", 2, 1), "t:sling_post:2:-1", "no path below tier 3")
	assert_eq(MapAtlas.tower_key(&"sling_post", 3, 1), "t:sling_post:3:1")
	assert_eq(MapAtlas.tower_key(&"sling_post", 0, -1), "t:sling_post:1:-1")


func test_tiers_4_to_6_have_their_own_keys_and_paths() -> void:
	var seen: Dictionary = {}
	for tier: int in range(3, 7):
		for spec: int in 2:
			var key: String = MapAtlas.tower_key(&"bakery", tier, spec)
			assert_false(seen.has(key), "%s is its own look" % key)
			seen[key] = true
	assert_eq(MapAtlas.tower_key(&"bakery", 9, 0), MapAtlas.tower_key(&"bakery", 6, 0), "above 6 is 6")


func test_atlas_looks_follow_the_top() -> void:
	var atlas: MapAtlas = MapAtlas.new()
	atlas.add_tower_looks(&"snow_fort")
	assert_eq(atlas.entries.size(), 4, "a top of 3 is the four looks of today")
	atlas.add_tower_looks(&"scarecrow", 4)
	assert_eq(atlas.entries.size(), 4 + 6, "tier 4 adds both paths")
	atlas.add_tower_looks(&"bakery", 6)
	assert_eq(atlas.entries.size(), 4 + 6 + 10, "a tower of 6 tiers has ten looks")
	for tier: int in range(1, 7):
		assert_true(atlas.has_key(MapAtlas.tower_key(&"bakery", tier, 0)), "tier %d" % tier)
		var e: MapAtlas.Entry = atlas.entry_for(MapAtlas.tower_key(&"bakery", tier, 1))
		assert_eq(e.tile, MapAtlas.TOWER_TILE * MapAtlas.CELL, "every tier has the same tile")
		assert_eq(e.spec, 1 if tier >= 3 else -1)
	atlas.free()


func test_a_level_of_top_tier_6_holds_every_look() -> void:
	var b: Battle = Tall.battle()
	assert_not_null(b)
	var v: MapView = _view(b)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	for id: StringName in b.level.towers:
		var top: int = mini(6, b.catalog.tower(id).top_tier())
		for tier: int in range(1, top + 1):
			for spec: int in 2:
				var key: String = MapAtlas.tower_key(id, tier, spec if tier >= 3 else -1)
				assert_true(atlas.has_key(key), key)
	assert_true(atlas.height_at(atlas.texel_scale) <= MapAtlas.MAX_HEIGHT, "the sheet fits")
	var bakes: int = v.atlas_bakes()
	v.sync(0.0)
	assert_eq(v.tower_count(), b.towers.size(), "a node for every tower")
	assert_eq(v.atlas_bakes(), bakes, "towers of tiers 4 to 6 did not need a new sheet")


func test_a_level_of_top_tier_3_keeps_its_sheet() -> void:
	var b: Battle = Fx.battle("r1_l1")
	var v: MapView = _view(b)
	var atlas: MapAtlas = v.get("_atlas") as MapAtlas
	assert_false(atlas.has_key(MapAtlas.tower_key(&"sling_post", 4, 0)), "no look above the level's top")
	assert_true(atlas.has_key(MapAtlas.tower_key(&"sling_post", 3, 1)))


func test_the_sheet_fits_with_twelve_towers_of_six_tiers() -> void:
	var atlas: MapAtlas = MapAtlas.new()
	for id: StringName in [&"sling_post", &"pumpkin_catapult", &"lullaby_bell", &"longbow_loft", &"firework_tower", &"bakery",
			&"bramble_cottage", &"scarecrow", &"snow_fort", &"moth_lantern", &"sling_post", &"bakery"]:
		atlas.add_tower_looks(id, 6)
	for scale: float in [1.0, 1.25, 1.5, 2.0]:
		atlas.bake(scale)
		assert_true(atlas.height_at(atlas.texel_scale) <= MapAtlas.MAX_HEIGHT, "fits at %s asked" % scale)
		assert_true(atlas.size.y <= MapAtlas.MAX_HEIGHT, "the sheet is within 4096 at %s asked" % scale)
		assert_true(atlas.texel_scale >= 1.0, "and still at least 1 texel a pixel")
	atlas.free()


func test_the_ground_of_a_20_row_map_stays_within_4096_texels() -> void:
	var v: MapView = _view(Tall.battle([], false))
	var ground: MapGround = v.get("_ground") as MapGround
	for scale: float in [0.25, 1.0, 1.25, 1.5, 1.75, 2.0, 3.0]:
		ground.bake(scale)
		var size: Vector2i = ground.texture_size()
		assert_true(size.x <= 4096 and size.y <= 4096, "at %s asked: %s" % [scale, size])
		assert_true(ground.texel_scale <= maxf(scale, 0.25) + 0.0001, "never sharper than asked")
		assert_near(fmod(ground.texel_scale, 0.25), 0.0, 0.0001, "a step of 0.25")
	ground.bake(2.0)
	assert_near(ground.texel_scale, 1.25, 0.0001, "20 rows at 2 is too tall, 1.5 is too, 1.25 fits")
	ground.bake(1.25)
	assert_eq(ground.texture_size(), Vector2i(ceili(8.5 * 128.0 * 1.25), ceili(21.5 * 128.0 * 1.25)), "the bake of the inner screen is as asked")


func test_a_13_row_map_is_baked_as_asked() -> void:
	var v: MapView = _view(Fx.battle("r1_l1"))
	var ground: MapGround = v.get("_ground") as MapGround
	ground.bake(2.0)
	assert_near(ground.texel_scale, 2.0, 0.0001, "13 rows fit at 2")
	assert_true(ground.texture_size().y <= 4096)


func test_cells_map_back_when_the_view_is_scrolled() -> void:
	var b: Battle = Tall.battle([], false)
	var v: MapView = _view(b)
	for size: Vector2 in [Vector2(1080.0, 2767.0), Vector2(1998.0, 2400.0)]:
		var cell: float = 154.0 if size.x < 1500.0 else 167.0
		var area_h: float = size.y - 300.0
		v.fit(Rect2(Vector2((size.x - 7.0 * cell) * 0.5, 120.0), Vector2(7.0 * cell, 20.0 * cell)))
		var max_scroll: float = 20.0 * cell - area_h
		var base: Vector2 = v.position
		for scroll: float in [0.0, max_scroll * 0.5, max_scroll]:
			v.position = Vector2(base.x, base.y - scroll)
			for c: Vector2i in [Vector2i(0, 0), Vector2i(3, 10), Vector2i(6, 19), Vector2i(2, 13)]:
				var center: Vector2 = v.get_global_transform() * ((Vector2(c) + Vector2(0.5, 0.5)) * MapView.CELL)
				assert_eq(v.cell_at(center), c, "%s scroll %.0f cell %s" % [size, scroll, c])
		v.position = base
	assert_eq(v.cell_at(v.get_global_transform() * Vector2(10.0, 20.0 * MapView.CELL + 5.0)), Vector2i(-1, -1), "under the last row is outside")


func test_nothing_in_the_view_escapes_a_clip() -> void:
	var v: MapView = _view(Tall.battle())
	v.sync(0.0)
	var stack: Array[Node] = [v]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		assert_false(n is CanvasLayer, "%s is a canvas layer" % n.name)
		if n is CanvasItem:
			assert_false((n as CanvasItem).top_level, "%s is top level" % n.name)
		stack.append_array(n.get_children())
