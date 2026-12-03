# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Runs tests/ui/real_tree_u12a.gd in a second Godot process, because layout and touches need a
## running scene tree and the test runner has none. Step U12a: tiers 4 to 6 and tower damage on
## the battle screen (docs/ARCHITECTURE.md 15.2, 15.5).


func test_tiers_and_tower_damage_on_the_battle_screen() -> void:
	var output: Array = []
	var args: PackedStringArray = [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/ui/real_tree_u12a.gd",
	]
	var code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = "\n".join(PackedStringArray(output))
	for line: String in text.split("\n"):
		if line.begins_with("FAIL"):
			fail(line)
	assert_true(text.contains("checks, 0 failed"), "the checks did not finish cleanly: %s" % text.right(800))
	assert_eq(code, 0, "exit code of the tier and damage checks")
