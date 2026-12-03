# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u14a.gd in a second Godot process, because layout and touch need a
## running scene tree and the test runner has none. It covers My maps, the map card, Copy a level
## and the map end panel at the Fold5 cover, the inner screen and an ordinary phone: touch size,
## the safe area, text that fits, a drag that scrolls the list, the end of the list and a fold.


func test_the_map_screens_lay_out_scroll_and_fold_in_a_real_scene_tree() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u14a.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(600))
	assert_eq(code, 0, "exit code of the U14a real tree checks")
