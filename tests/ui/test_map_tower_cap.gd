# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The tower cap in the map editor (Bart, 2026-12-03): above tier 3 a custom map allows at most
## CustomMap.MAX_HIGH_TIER_TOWERS (12) tower types. The play check sentence, the refused tick in Setup, the
## refused tier raise, an older map with 20 towers, and the top bar (Done and Undo) clear of the edges.
## The real catalog has fewer than 13 towers, so these tests add copies of the Sling Post, as
## tests/save/test_custom_map.gd does. Every folder is its own, under user://tests/ui/work_<pid>/.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const SimFx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const TAG: String = "towercap"

var made: Array[MapEditor] = []
var refusals: Array[int] = [0]


func before_each() -> void:
	made.clear()
	refusals[0] = 0
	Fx.wipe(TAG)


func after_each() -> void:
	for editor: MapEditor in made:
		editor.free()
	made.clear()
	Fx.wipe(TAG)


## The real catalog plus copies of the Sling Post up to 22 tower types (the real ones come first).
func _wide_game() -> GameData:
	var files: Array = SimFx.stats_files()
	var source: Dictionary = {}
	for item: Dictionary in files[0]["towers"]:
		if item["id"] == "sling_post":
			source = item
	var letters: String = "ABCDEFGHIJKL"
	# Enough copies to reach 22 tower types, however many real towers there are.
	var count: int = clampi(22 - (files[0]["towers"] as Array).size(), 0, letters.length())
	for n: int in count:
		var copy: Dictionary = source.duplicate(true)
		copy["id"] = "test_post_%d" % (n + 1)
		copy["name"] = "Test Post %s" % letters[n]
		copy["plural"] = "Test Posts %s" % letters[n]
		for s: int in (copy["specs"] as Array).size():
			copy["specs"][s]["id"] = "test_post_%d_path_%d" % [n + 1, s + 1]
		(files[0]["towers"] as Array).append(copy)
	var wide: GameData = GameData.new()
	wide.catalog = Catalog.from_data(files[0], files[1], files[2])
	wide.levels = Fx.BattleFixtures.game().levels
	wide.campaign = Fx.BattleFixtures.game().campaign
	return wide


func _store() -> SaveStore:
	return SaveStore.new(Fx.dir(TAG))


## A saved map from the 1-2 level with `count` towers and the top tier `tier`, edited on the wide catalog
## with every tower and tier open. Saved straight through the store so an old file can hold any count.
func _editor(count: int, tier: int, size: Vector2 = Fx.COVER, safe: Rect2 = Fx.COVER_SAFE) -> MapEditor:
	var game: GameData = _wide_game()
	var ids: Array[StringName] = game.catalog.tower_ids()
	var map: CustomMap = CustomMap.from_level(Fx.BattleFixtures.game().levels[&"r1_l2"], "Cap test")
	map.top_tier = tier
	map.towers = ids.slice(0, count)
	var store: SaveStore = _store()
	assert_true(store.save_map(map), "the map is written")
	var loaded: Array[CustomMap] = store.load_maps()
	assert_eq(loaded.size(), 1, "and loads back")
	var progress: Progress = Progress.new()
	var editor: MapEditor = MapEditor.new(loaded[0], game, progress, store)
	made.append(editor)
	editor.unlocked = {"towers": ids, "creatures": game.catalog.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}
	editor.refused.connect(func() -> void: refusals[0] += 1)
	editor.apply_layout(size, safe)
	editor._check()
	editor._refresh()
	editor.show_tab(MapEditor.Tab.SETUP)
	return editor


func _text_of(root: Node) -> String:
	var words: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		if (node as Label).visible:
			words.append((node as Label).text)
	return " ".join(words)


# The play check sentence.

func test_the_many_towers_problem_has_its_own_sentence() -> void:
	var editor: MapEditor = _editor(13, 4)
	var found: Array[Dictionary] = editor.problems
	var item: Dictionary = {}
	for entry: Dictionary in found:
		if entry["code"] == &"towers":
			item = entry
	assert_false(item.is_empty(), "the check finds the cap: %s" % str(found))
	var text: String = MapEditText.problem_text(item, editor.map, editor.catalog)
	assert_eq(text, "Above tier 3, a map allows at most 12 towers. This one allows 13. Turn some off in Setup.")
	assert_false(text.contains("at least one"), "not the empty list sentence")
	assert_eq(MapEditText.status(found, editor.map, editor.catalog), text, "it is the first thing the status line says")
	assert_true(editor.play_button.disabled)
	var none: Dictionary = {"code": &"towers", "case": &"none", "wave": 0, "entrances": [] as Array[int], "id": &"", "count": 0, "limit": 0, "cells": [] as Array[Vector2i], "feature": &""}
	assert_eq(MapEditText.problem_text(none, editor.map, editor.catalog), "Allow at least one tower in Setup.", "the other cases keep their sentence")


# The tick.

func test_a_13th_tower_cannot_be_ticked_above_tier_3() -> void:
	var editor: MapEditor = _editor(12, 4)
	assert_true(editor.problems.is_empty(), "12 towers at tier 4 is playable: %s" % str(editor.problems))
	var ids: Array[StringName] = editor.catalog.tower_ids()
	var extra: StringName = ids[12]
	var undo: int = editor.undo_count()
	editor.setup_tab.tower_rows[extra].tapped.emit()
	assert_eq(editor.map.towers.size(), 12, "the 13th stays off")
	assert_false(editor.map.towers.has(extra))
	assert_eq(editor.undo_count(), undo, "a refusal is no change")
	assert_eq(refusals[0], 1, "and the refusal sound plays")
	assert_true(editor.setup_tab.note_label.visible)
	assert_eq(editor.setup_tab.note_label.text, "That would be tower 13. Untick one first.")
	assert_true(editor.setup_tab.tower_locks[extra].visible, "the row shows a lock")
	assert_false(editor.setup_tab.tower_ticks[extra].visible, "in place of the check box")
	assert_true(editor.setup_tab.tower_reasons[extra].visible)
	assert_eq(editor.setup_tab.tower_reasons[extra].text, "Limit of 12 towers reached")
	assert_true(editor.setup_tab.cap_label.visible, "the limit is said above the list")
	assert_eq(editor.setup_tab.cap_label.text, "Above tier 3, a map allows at most 12 towers.")
	var on: StringName = ids[0]
	assert_false(editor.setup_tab.tower_locks[on].visible, "a ticked row has no lock")
	assert_true(editor.setup_tab.tower_ticks[on].visible)
	# Unticking one frees the rest.
	editor.setup_tab.tower_rows[on].tapped.emit()
	assert_eq(editor.map.towers.size(), 11)
	assert_false(editor.setup_tab.note_label.visible, "the reason goes with the next change")
	assert_false(editor.setup_tab.tower_locks[extra].visible)
	editor.setup_tab.tower_rows[extra].tapped.emit()
	assert_true(editor.map.towers.has(extra), "now it ticks")
	assert_eq(editor.map.towers.size(), 12)
	assert_eq(refusals[0], 1)


func test_at_tier_3_any_number_of_towers_can_be_ticked() -> void:
	var editor: MapEditor = _editor(12, 3)
	assert_false(editor.setup_tab.cap_label.visible, "no limit line at tier 3")
	for n: int in range(12, 20):
		editor.toggle_tower(editor.catalog.tower_ids()[n])
	assert_eq(editor.map.towers.size(), 20)
	assert_eq(refusals[0], 0)
	assert_true(editor.problems.is_empty(), "tier 3 has no cap: %s" % str(editor.problems))
	for lock: TextureRect in editor.setup_tab.tower_locks.values():
		assert_false(lock.visible)


# The tier.

func test_the_tier_cannot_go_above_3_with_13_towers_ticked() -> void:
	var editor: MapEditor = _editor(13, 3)
	assert_true(editor.setup_tab.tier_row.visible)
	assert_false(editor.setup_tab.tier_row.plus.disabled, "the plus stays tappable, so it can say why")
	var undo: int = editor.undo_count()
	editor.step_setup(&"tier", 1)
	assert_eq(editor.map.top_tier, 3, "the tier stays")
	assert_eq(editor.undo_count(), undo)
	assert_eq(refusals[0], 1)
	assert_eq(editor.setup_tab.note_label.text, "13 towers are ticked. Above tier 3, a map allows at most 12. Untick some first.")
	assert_true(editor.setup_tab.note_label.visible)
	editor.step_setup(&"tier", 1, true)
	assert_eq(refusals[0], 1, "a held plus does not repeat the sound")
	assert_eq(editor.map.top_tier, 3)
	editor.toggle_tower(editor.catalog.tower_ids()[12])
	assert_eq(editor.map.towers.size(), 12)
	editor.step_setup(&"tier", 1)
	assert_eq(editor.map.top_tier, 4, "with 12 ticked the raise goes through")
	assert_eq(refusals[0], 1)
	editor.step_setup(&"tier", -1)
	assert_eq(editor.map.top_tier, 3, "lowering is always allowed")


# An older map.

func test_an_older_map_with_20_towers_loads_and_says_the_sentence() -> void:
	var editor: MapEditor = _editor(20, 6)
	assert_eq(editor.map.towers.size(), 20, "all 20 loaded")
	assert_eq(editor.map.top_tier, 6)
	assert_eq(editor.problems.size(), 1, str(editor.problems))
	assert_eq(editor.status_label.text, "Above tier 3, a map allows at most 12 towers. This one allows 20. Turn some off in Setup.")
	assert_true(editor.play_button.disabled)
	editor.show_tab(MapEditor.Tab.MAP)
	editor.show_problem(0)
	assert_eq(editor.tab, MapEditor.Tab.SETUP, "What to fix opens Setup")
	var ids: Array[StringName] = editor.catalog.tower_ids()
	assert_eq(editor.setup_tab.tower_rows.size(), ids.size())
	editor.toggle_tower(ids[20])
	assert_eq(editor.map.towers.size(), 20, "nothing more can be ticked")
	assert_eq(refusals[0], 1)
	for n: int in 8:
		editor.toggle_tower(ids[n])
	assert_eq(editor.map.towers.size(), 12)
	assert_true(editor.problems.is_empty(), "12 is allowed: %s" % str(editor.problems))
	assert_eq(editor.status_label.text, MapEditText.READY)
	assert_false(editor.play_button.disabled)


func test_the_tower_rows_stay_48_dp_with_the_lock() -> void:
	var editor: MapEditor = _editor(12, 5)
	for id: StringName in editor.setup_tab.tower_rows:
		var row: TapRow = editor.setup_tab.tower_rows[id]
		assert_true(row.get_combined_minimum_size().y >= Layout.MIN_TOUCH, "%s row" % id)
		var lock: TextureRect = editor.setup_tab.tower_locks[id]
		assert_true(lock.custom_minimum_size.x >= 48.0 and lock.custom_minimum_size.y >= 48.0)
		assert_true(editor.setup_tab.tower_reasons[id].text.length() > 0, "a reason in words, not color")


# The top bar.

func test_done_and_undo_stay_inside_the_edges_in_portrait() -> void:
	var sizes: Array[Array] = [
		[Fx.COVER, Fx.COVER_SAFE],
		[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0)],
		[Vector2(1080.0, 1920.0), Rect2(0.0, 0.0, 1080.0, 1920.0)],
		[Vector2(1400.0, 2400.0), Rect2(0.0, 40.0, 1400.0, 2300.0)],
	]
	for entry: Array in sizes:
		Fx.wipe(TAG)
		var editor: MapEditor = _editor(2, 3, entry[0] as Vector2, entry[1] as Rect2)
		assert_false(editor.landscape, "portrait at %s" % entry[0])
		var area: Vector2 = editor.area()
		var top: Rect2 = Rect2(editor._top.position, editor._top.size)
		assert_true(top.position.x >= MapEditor.EDGE - 0.5, "%s: Done has room on the left (%f)" % [entry[0], top.position.x])
		assert_true(area.x - top.end.x >= MapEditor.EDGE - 0.5, "%s: Undo has room on the right (%f)" % [entry[0], area.x - top.end.x])
		assert_true(top.position.y >= MapEditor.TOP_INSET - 0.5, "%s: room above (%f)" % [entry[0], top.position.y])
		assert_true(top.size.y >= Layout.MIN_TOUCH - 0.5, "still 48 dp tall")
		assert_true(editor.done_button.custom_minimum_size.x >= Layout.MIN_TOUCH and editor.undo_button.custom_minimum_size.x >= Layout.MIN_TOUCH)
		editor.show_tab(MapEditor.Tab.MAP)
		var rect: Rect2 = editor.map_rect()
		assert_true(rect.position.y >= top.end.y - 0.5, "%s: the map starts under the bar" % entry[0])
