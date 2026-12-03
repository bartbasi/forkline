# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u12b.gd in a second Godot process, because layout and touches need a
## running scene tree and the test runner has none. Step U12b: the scrolling build panel, and the
## score, the Advanced offer and the rank line on the cards and panels (docs/ARCHITECTURE.md 15.11).


func test_the_scrolling_build_panel_and_the_new_cards_in_a_real_tree() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u12b.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(800))
	assert_eq(code, 0, "exit code of the U12b checks")
