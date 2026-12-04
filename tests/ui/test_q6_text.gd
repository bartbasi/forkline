# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## QA round 6: counts in sentences (L1) and the editor's text sizes (L2), the parts that need no scene tree.


func test_one_life_left_is_singular() -> void:
	assert_eq(RunCard.best_text({"won": true, "lives": 1, "waves": 18}), "Won with 1 life left.")
	assert_eq(RunCard.best_text({"won": true, "lives": 2, "waves": 18}), "Won with 2 lives left.")
	assert_eq(RunCard.best_text({"won": true, "lives": 0, "waves": 18}), "Won with 0 lives left.")
	assert_eq(RunCard.best_text({"won": true, "lives": 14, "waves": 18}), "Won with 14 lives left.")


func test_the_boards_and_the_mode_screen_say_one_life_too() -> void:
	var entry: Dictionary = {"won": true, "lives": 1, "waves": 18}
	assert_eq(ScoreScreen.run_text(1, entry), "1. Won with 1 life left.")
	assert_eq(ScoreScreen.day_text({"day": "2026-12-02", "won": true, "lives": 1}), "2026-12-02: Won with 1 life left.")


func test_the_map_editor_text_is_not_under_the_smallest_size() -> void:
	assert_true(MapEditor.TOOL_FONT >= UiTheme.FONT_SMALL, "tool labels")
	assert_true(MapEditor.STATUS_FONT >= UiTheme.FONT_SMALL, "status line")
