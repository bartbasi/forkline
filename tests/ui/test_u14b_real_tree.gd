# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u14b.gd in a second Godot process, because layout and touch need a
## running scene tree and the test runner has none. It covers the map editor and its sheets at the
## Fold5 cover, the inner screen and an ordinary phone, on maps of 8, 10 and 13 rows: touch size, the
## safe area, every paintable tile on screen and reachable, scrolling, and a fold in the middle of an edit.


func test_the_map_editor_lays_out_paints_scrolls_and_folds_in_a_real_scene_tree() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u14b.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(600))
	assert_eq(code, 0, "exit code of the U14b real tree checks")
