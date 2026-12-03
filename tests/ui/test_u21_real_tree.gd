# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u21.gd in a second Godot process, because layout and touches need a
## running scene tree and the test runner has none. Step U21: the panels for the towers and
## creatures of region 15 on the battle screen (docs/ARCHITECTURE.md 15.18, 15.25).


func test_the_panels_of_region_15_on_the_battle_screen() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u21.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(800))
	assert_eq(code, 0, "exit code of the region 15 panel checks")
