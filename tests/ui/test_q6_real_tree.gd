# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## QA round 6. Layout needs a running scene tree and the test runner has none, so each script runs in a
## second Godot process:
##   real_tree_q6.gd: every tower panel at every tier and path, and every build sheet row, in the side
##     column (inner screen and a narrow window) and on the cover, never break a word (H1).
##   real_tree_q6_editor.gd: no map editor text under the smallest text size, and the dock inside the
##     window and the safe area on every tab at three sizes (L2, L4).
##   real_tree_q6_cards.gd: Play shows without a scroll on every level card of regions 1 to 12 on a
##     1080 x 2400 phone (L3).


func _run_script(path: String) -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", path,
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks of %s did not finish cleanly: %s" % [path, text.right(600)])
	assert_eq(code, 0, "exit code of %s" % path)


func test_no_word_of_a_tower_panel_or_build_sheet_breaks_in_the_side_column() -> void:
	_run_script("res://tests/ui/real_tree_q6.gd")


func test_the_map_editor_text_is_big_enough_and_its_dock_stays_in_the_window() -> void:
	_run_script("res://tests/ui/real_tree_q6_editor.gd")


func test_play_shows_without_a_scroll_on_every_level_card_of_regions_1_to_12() -> void:
	_run_script("res://tests/ui/real_tree_q6_cards.gd")
