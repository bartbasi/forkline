# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The campaign map (U7): every level of campaign.json gets a node, the states and stars match
## Progress, a tap opens the right card, the next level is where the map scrolls to, and a
## campaign of 16 regions lays out with no overlap. No running scene tree: real_tree_u7.gd
## checks the scrolling and the touch on the real nodes.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "map"

var spare: Array[Node] = []
var apps: Array[App] = []


func before_each() -> void:
	apps.clear()
	Fx.wipe(TAG)


func after_each() -> void:
	for node: Node in spare:
		node.free()
	spare.clear()
	for made: App in apps:
		made.free()
	Fx.wipe(TAG)


func _map(game: GameData, progress: Progress, saved: StringName = &"") -> CampaignMap:
	var map: CampaignMap = CampaignMap.new()
	spare.append(map)
	map.populate(game, progress, saved)
	return map


## A campaign of `regions` regions. Level counts vary (5, 6, 7), so rows end unevenly. The levels
## are copies of one real level with other ids. A fixture, not a data file.
func _long_game(regions: int) -> GameData:
	var game: GameData = Fx.BattleFixtures.game()
	var made: GameData = GameData.new()
	made.catalog = game.catalog
	var base: Dictionary = game.levels[&"r1_l1"].to_data()
	for r: int in regions:
		var ids: Array[StringName] = []
		for n: int in 5 + r % 3:
			var id: StringName = StringName("y%d_l%d" % [r + 1, n + 1])
			var data: Dictionary = base.duplicate(true)
			data["id"] = String(id)
			data["name"] = "Long %d-%d" % [r + 1, n + 1]
			made.levels[id] = LevelData.from_data(data, made.catalog)
			ids.append(id)
		made.campaign.append({"id": StringName("y%d" % (r + 1)), "name": "Long region %d" % (r + 1), "levels": ids})
	return made


func _first_twist_level(game: GameData) -> StringName:
	for id: StringName in game.levels:
		if not game.levels[id].twist_name.is_empty():
			return id
	return &""


# Every level has a node.

func test_every_level_in_campaign_json_gets_a_node_in_campaign_order() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var map: CampaignMap = _map(game, Progress.new())
	var total: int = 0
	for index: int in game.campaign.size():
		var list: Array[StringName] = game.campaign[index]["levels"]
		total += list.size()
		for i: int in list.size():
			assert_true(map.nodes.has(list[i]), "%s has a node" % list[i])
			assert_eq(map.nodes[list[i]].number, "%d-%d" % [index + 1, i + 1])
	assert_eq(map.nodes.size(), total)
	assert_eq(map.regions.size(), game.campaign.size())
	for index: int in game.campaign.size():
		assert_eq(map.regions[index].region_name, game.campaign[index]["name"])


# States and stars follow Progress.

func test_node_states_match_progress() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l1", 7)
	progress.record_level(&"r1_l2", 3)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.nodes[&"r1_l1"].state, MapNode.State.DONE)
	assert_eq(map.nodes[&"r1_l2"].state, MapNode.State.DONE)
	assert_eq(map.nodes[&"r1_l3"].state, MapNode.State.NEXT, "the first level to play is the next one")
	assert_eq(map.next_id, &"r1_l3")
	assert_eq(map.nodes[&"r1_l4"].state, MapNode.State.LOCKED)
	assert_eq(map.nodes[&"r2_l1"].state, MapNode.State.LOCKED, "a closed region is locked")
	var next_count: int = 0
	for id: StringName in map.nodes:
		if map.nodes[id].state == MapNode.State.NEXT:
			next_count += 1
	assert_eq(next_count, 1, "exactly one level is next")


func test_a_level_that_is_open_but_not_the_next_one_is_open() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l2", 1)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.nodes[&"r1_l1"].state, MapNode.State.NEXT)
	assert_eq(map.nodes[&"r1_l3"].state, MapNode.State.OPEN)
	assert_true(map.nodes[&"r1_l3"].is_open())


func test_a_cleared_campaign_has_no_next_level_and_every_node_is_done() -> void:
	var game: GameData = Fx.BattleFixtures.four_region_game()
	var progress: Progress = Progress.new()
	for region: int in 4:
		for n: int in 6:
			progress.record_level(StringName("x%d_l%d" % [region + 1, n + 1]), 7)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.next_id, &"")
	for id: StringName in map.nodes:
		assert_eq(map.nodes[id].state, MapNode.State.DONE, "%s" % id)
	assert_true(map.focus_y() > 0.0 and map.focus_y() < map.layout.size.y, "it still focuses on the last level")
	for region: MapRegion in map.regions:
		assert_eq(region.stars_earned, region.stars_total)


func test_stars_on_the_nodes_and_the_signs_match_progress() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l1", 1)
	progress.record_level(&"r1_l2", 3)
	progress.record_level(&"r1_l3", 7)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.nodes[&"r1_l1"].stars, 1)
	assert_eq(map.nodes[&"r1_l1"].star_bits, 1)
	assert_eq(map.nodes[&"r1_l2"].stars, 2)
	assert_eq(map.nodes[&"r1_l3"].stars, 3)
	assert_eq(map.nodes[&"r1_l4"].stars, 0)
	assert_eq(map.regions[0].stars_earned, progress.stars(), "the sign adds up what the nodes show")
	assert_eq(map.regions[0].stars_earned, 6)
	assert_eq(map.regions[0].stars_total, 18)
	assert_eq(map.regions[1].stars_earned, 0)
	assert_true(map.nodes[&"r1_l3"].summary.contains("3 of 3 stars"))


func test_a_region_is_open_or_locked_as_progress_says() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var progress: Progress = Progress.new()
	var map: CampaignMap = _map(game, progress)
	assert_true(map.regions[0].is_open)
	for index: int in range(1, game.campaign.size()):
		assert_eq(map.regions[index].is_open, progress.region_open(game, index))
		assert_eq(map.regions[index].lock_text, CampaignText.region_lock_text(game, index))
	assert_eq(map.regions[1].lock_text, "Locked. Clear level 1-6 and earn 6 stars.")
	assert_eq(CampaignText.region_lock_text(game, 0), "")


func test_a_twist_shows_as_a_mark_once_the_level_has_three_stars() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var id: StringName = _first_twist_level(game)
	assert_false(id.is_empty(), "the campaign has a Twist")
	var progress: Progress = Progress.new()
	progress.record_level(id, 3)
	assert_eq(_map(game, progress).nodes[id].twist, MapNode.Twist.NONE, "two stars do not open a Twist")
	progress.record_level(id, 7)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.nodes[id].twist, MapNode.Twist.READY)
	assert_true(map.nodes[id].summary.contains("A Twist is ready."))
	progress.twists.append(id)
	map = _map(game, progress)
	assert_eq(map.nodes[id].twist, MapNode.Twist.CLEARED)


# Taps.

func test_a_tap_on_an_open_node_chooses_that_level_and_a_locked_one_says_why() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l1", 1)
	var map: CampaignMap = _map(game, progress)
	var chosen: Array[StringName] = []
	map.level_chosen.connect(func(id: StringName) -> void: chosen.append(id))
	map.nodes[&"r1_l1"].tapped.emit()
	map.nodes[&"r1_l2"].tapped.emit()
	assert_eq(chosen, [&"r1_l1", &"r1_l2"] as Array[StringName])
	map.nodes[&"r1_l4"].tapped.emit()
	assert_eq(chosen.size(), 2, "a locked level chooses nothing")
	assert_eq(map.note_label.text, "Level 1-4 is locked. Clear level 1-3 first.")
	map.nodes[&"r2_l1"].tapped.emit()
	assert_eq(map.note_label.text, "Level 2-1 is locked. Clear level 1-6 and earn 6 stars.")
	map.nodes[&"r1_l1"].tapped.emit()
	assert_eq(map.note_label.text, CampaignMap.LEGEND, "the note is the key again after an open tap")


func test_tapping_a_node_in_the_app_opens_that_levels_card() -> void:
	var made: App = Fx.app(TAG, true)
	apps.append(made)
	Fx.mark_all_seen(made)
	made.open_mode()
	made.campaign_requested.emit()
	var map: CampaignMap = made.current_screen() as CampaignMap
	assert_not_null(map, "Campaign opens the map")
	for id: StringName in [&"r1_l1"]:
		map.nodes[id].tapped.emit()
		var card: LevelCard = made.current_screen() as LevelCard
		assert_not_null(card, "a node opens a card")
		assert_eq(card.level_id, id)
		made.pop_screen()
	map.nodes[&"r1_l3"].tapped.emit()
	assert_true(made.current_screen() is CampaignMap, "a locked node opens no card")


# The scroll target.

func test_the_map_scrolls_so_the_next_level_is_in_view() -> void:
	var game: GameData = Fx.BattleFixtures.four_region_game()
	var progress: Progress = Progress.new()
	for n: int in 6:
		progress.record_level(StringName("x1_l%d" % (n + 1)), 1)
	progress.record_level(&"x2_l1", 1)
	progress.record_level(&"x2_l2", 1)
	var map: CampaignMap = _map(game, progress)
	assert_eq(map.next_id, &"x2_l3")
	var node: MapNode = map.nodes[&"x2_l3"]
	for view: float in [900.0, 1500.0, 2200.0]:
		var top: int = map.target_scroll(map.focus_y(), view)
		var center: float = node.position.y + MapLayout.DISC_TOP + MapLayout.DISC_R
		assert_true(float(top) <= center and center <= float(top) + view, "the next level is inside a view %d tall" % int(view))
		assert_true(float(top) <= node.position.y and node.position.y + node.size.y <= float(top) + view, "and the whole node is")
	assert_eq(map.target_scroll(0.0, 900.0), 0, "never above the top")
	assert_eq(map.target_scroll(1.0e9, 900.0), int(map.layout.size.y - 900.0), "never below the end")


# Layout.

func _rects_of(map: CampaignMap) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for id: StringName in map.nodes:
		out.append(Rect2(map.nodes[id].position, map.nodes[id].size))
	return out


func test_a_campaign_of_16_regions_lays_out_with_no_overlap() -> void:
	var game: GameData = _long_game(16)
	var counts: Array[int] = []
	for region: Dictionary in game.campaign:
		counts.append((region["levels"] as Array).size())
	for width: float in [600.0, 1008.0, 1400.0, 1926.0, 2000.0]:
		var layout: MapLayout = MapLayout.compute(counts, width)
		var boxes: Array[Rect2] = []
		for r: int in counts.size():
			assert_eq(layout.centers[r].size(), counts[r])
			for i: int in counts[r]:
				boxes.append(layout.node_rect(r, i))
		for r: int in counts.size():
			boxes.append(layout.heads[r])
		var whole: Rect2 = Rect2(Vector2.ZERO, layout.size)
		for a: int in boxes.size():
			assert_true(whole.encloses(boxes[a]), "box %d is on the map at width %d" % [a, int(width)])
			for b: int in range(a + 1, boxes.size()):
				if boxes[a].intersects(boxes[b]):
					fail("boxes %d and %d overlap at width %d" % [a, b, int(width)])
		# The bands stack with no gap and no overlap, region 1 at the bottom.
		for r: int in range(1, counts.size()):
			assert_near(layout.bands[r].end.y, layout.bands[r - 1].position.y, 0.01)
		assert_true(layout.bands[0].end.y <= layout.size.y)
		# Every level sits inside its own band, above its own sign.
		for r: int in counts.size():
			for i: int in counts[r]:
				var rect: Rect2 = layout.node_rect(r, i)
				assert_true(layout.bands[r].encloses(rect), "level %d-%d is inside its region at width %d" % [r + 1, i + 1, int(width)])
				assert_true(rect.end.y <= layout.heads[r].position.y, "and above its sign")


func test_a_map_of_16_regions_builds_every_node_and_none_overlap() -> void:
	var game: GameData = _long_game(16)
	var map: CampaignMap = _map(game, Progress.new())
	var total: int = 0
	for region: Dictionary in game.campaign:
		total += (region["levels"] as Array).size()
	assert_eq(map.nodes.size(), total)
	assert_eq(map.regions.size(), 16)
	var rects: Array[Rect2] = _rects_of(map)
	for a: int in rects.size():
		for b: int in range(a + 1, rects.size()):
			if rects[a].intersects(rects[b]):
				fail("nodes %d and %d overlap" % [a, b])
	var game_next: StringName = map.next_id
	assert_eq(game_next, &"y1_l1")


func test_the_map_keeps_the_climb_in_order() -> void:
	var map: CampaignMap = _map(_long_game(16), Progress.new())
	var last_y: float = INF
	for r: int in 16:
		assert_true(map.layout.centers[r][0].y < map.layout.bands[r].end.y - MapLayout.HEAD_H, "the first level is above its sign")
		assert_true(map.layout.centers[r][map.layout.centers[r].size() - 1].y < last_y, "each region climbs above the one before")
		last_y = map.layout.centers[r][map.layout.centers[r].size() - 1].y


func test_the_columns_follow_the_width() -> void:
	assert_eq(MapLayout.columns_for(6, 1008.0), 3, "3 across on a phone, in 2 rows")
	assert_eq(MapLayout.columns_for(6, 1926.0), 6, "one row on a wide window")
	assert_eq(MapLayout.columns_for(6, 560.0), 2, "never fewer than 2")
	assert_eq(MapLayout.columns_for(7, 1008.0), 3, "7 levels in 3 rows of 3")
	assert_eq(MapLayout.columns_for(8, 1008.0), 3, "8 levels in 3 rows")
	assert_eq(MapLayout.columns_for(7, 1400.0), 4, "7 levels in 2 rows of 4")
	assert_eq(MapLayout.columns_for(1, 1008.0), 1)
	assert_eq(MapLayout.width_for(1080.0, Rect2(0.0, 0.0, 1080.0, 2400.0), 36.0), 1008.0)
	assert_eq(MapLayout.width_for(5000.0, Rect2(0.0, 0.0, 5000.0, 2400.0), 36.0), MapLayout.MAX_WIDTH)


func test_a_wider_window_makes_a_shorter_map() -> void:
	var counts: Array[int] = [6, 6, 6, 6, 6, 6, 6, 6]
	assert_true(MapLayout.compute(counts, 1926.0).size.y < MapLayout.compute(counts, 1008.0).size.y)


func test_a_map_rebuilds_for_a_new_width_and_keeps_every_node() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var map: CampaignMap = _map(game, Progress.new())
	var tall: float = map.layout.size.y
	map.apply_layout(Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0))
	assert_eq(map.layout.size.x, 1926.0)
	assert_true(map.layout.size.y < tall)
	assert_eq(map.nodes.size(), game.levels.size())
	map.apply_layout(Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0))
	assert_eq(map.layout.size.x, 1008.0)
	assert_near(map.layout.size.y, tall, 0.01)


# Touch size and the look.

func test_a_node_is_a_touch_target_and_its_disc_is_big_enough() -> void:
	assert_true(MapLayout.NODE_W >= Layout.MIN_TOUCH and MapLayout.NODE_H >= Layout.MIN_TOUCH)
	assert_true(MapLayout.DISC_R * 2.0 >= Layout.MIN_TOUCH * 0.95, "the disc alone is about 48 dp")
	var map: CampaignMap = _map(Fx.BattleFixtures.game(), Progress.new())
	for id: StringName in map.nodes:
		assert_true(map.nodes[id].custom_minimum_size.x >= Layout.MIN_TOUCH and map.nodes[id].custom_minimum_size.y >= Layout.MIN_TOUCH)
		assert_true(map.nodes[id] is TapButton, "a node is a TapButton, so a drag on it scrolls")


func test_map_text_reaches_4_5_to_1_and_its_shapes_3_to_1() -> void:
	var text: Array[Array] = [
		[Palette.TEXT_DARK, Palette.CARD, "number on a cream disc"],
		[Palette.TEXT_DARK, Palette.CARD_DIM, "number on a pressed cream disc"],
		[Palette.TEXT_DARK, Palette.HONEY, "number and Next tag on honey"],
		[Palette.TEXT_SOFT, Palette.PANEL, "number on a locked disc, lock text on a sign"],
		[Palette.TEXT_LIGHT, Palette.PANEL, "region name, stars count"],
		[Palette.HONEY, Palette.PANEL, "a full region's count"],
		[Palette.TEXT_LIGHT, Palette.PANEL_RAISED, "Saved tag"],
		[Palette.TEXT_SOFT, Palette.INK_LINE, "the note under the map on the sky"],
	]
	for pair: Array in text:
		assert_true(Palette.contrast(pair[0] as Color, pair[1] as Color) >= 4.5, "text: %s" % pair[2])
	var shapes: Array[Array] = [
		[Palette.INK_LINE, Palette.CARD, "disc edge"],
		[Palette.PANEL_EDGE, Palette.PANEL, "locked disc edge"],
		[Palette.HONEY, Palette.PANEL, "star on its plaque"],
		[Palette.TEXT_SOFT, Palette.PANEL, "empty star on its plaque"],
		[Palette.INK_LINE, Palette.HONEY, "check on its badge"],
		[Palette.LANTERN, Palette.PANEL, "hollow Twist diamond"],
		[Palette.TEXT_LIGHT, Palette.PANEL_RAISED, "lock on its badge"],
	]
	for pair: Array in shapes:
		assert_true(Palette.contrast(pair[0] as Color, pair[1] as Color) >= 3.0, "shape: %s" % pair[2])
	# The sign sits on the ground, so each ground's edge against the panel's edge matters little,
	# but the sign's own fill never changes: text stays on PANEL on every ground.
	for ground: StringName in Palette.GROUND_PREFIX:
		assert_true(Palette.contrast(Palette.TEXT_LIGHT, Palette.PANEL) >= 4.5, "%s sign" % ground)


func test_a_region_the_art_does_not_know_yet_takes_a_ground_in_turn() -> void:
	for id: StringName in Palette.GROUND_PREFIX:
		assert_eq(MapLayout.ground_of(id, 0), id)
	var seen: Dictionary[StringName, bool] = {}
	for index: int in 16:
		var ground: StringName = MapLayout.ground_of(StringName("region_%d" % index), index)
		assert_true(Palette.GROUND_PREFIX.has(ground), "a known ground")
		seen[ground] = true
	assert_eq(seen.size(), Palette.GROUND_PREFIX.size(), "all the grounds are used")
	assert_ne(MapLayout.ground_of(&"new_a", 8), MapLayout.ground_of(&"new_b", 9), "neighbors differ")


func test_the_road_pieces_run_from_level_to_level_and_dashes_cover_part_of_a_piece() -> void:
	var counts: Array[int] = [6, 6]
	var layout: MapLayout = MapLayout.compute(counts, 1008.0)
	assert_true(layout.road_between(-1).is_empty() and layout.road_between(11).is_empty())
	var piece: PackedVector2Array = layout.road_between(2)
	assert_true(piece[0].is_equal_approx(layout.flat[2]))
	assert_true(piece[piece.size() - 1].is_equal_approx(layout.flat[3]))
	var length: float = 0.0
	for i: int in range(1, piece.size()):
		length += piece[i - 1].distance_to(piece[i])
	var drawn: float = 0.0
	for dash: PackedVector2Array in MapRegion._dashes(piece, 30.0, 26.0):
		for i: int in range(1, dash.size()):
			drawn += dash[i - 1].distance_to(dash[i])
	assert_true(drawn > length * 0.35 and drawn < length * 0.75, "dashes are about 30 of every 56 px (%.0f of %.0f)" % [drawn, length])


# The card keeps its place for a score line.

func test_the_level_card_has_an_empty_hidden_place_for_the_best_score() -> void:
	var game: GameData = Fx.BattleFixtures.game()
	var card: LevelCard = LevelCard.new(game, Progress.new(), &"r1_l1", false)
	spare.append(card)
	assert_not_null(card.score_row)
	assert_false(card.score_row.visible)
	assert_eq(card.score_row.get_child_count(), 0)
