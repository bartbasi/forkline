# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u11.gd in a second Godot process, because layout and touches need a
## running scene tree and the test runner has none. Step U11: a map taller than 13 rows scrolls
## on the battle screen (docs/ARCHITECTURE.md 15.4).


func test_tall_maps_scroll_on_the_battle_screen() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u11.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(800))
	assert_eq(code, 0, "exit code of the tall map checks")
