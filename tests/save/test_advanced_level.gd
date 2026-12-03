# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## docs/ARCHITECTURE.md 15.7: GameData checks that run.json's advanced.level is a campaign
## level (S16). Read only: the real data is loaded from res://data and the run data's
## `advanced` block is set in memory, so no file is written.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")


func _advanced(level: StringName) -> Dictionary:
	return {"level": level, "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}


func test_advanced_level_must_be_a_campaign_level() -> void:
	var game: GameData = Fx.game()
	assert_true(game.problems.is_empty(), str(game.problems))
	if game.run == null:
		return
	var kept: Dictionary = game.run.advanced
	game.run.advanced = {}
	assert_eq(game._check_advanced(game.run), PackedStringArray(), "no advanced block, nothing to check")
	var last: Array[StringName] = game.campaign.back()["levels"]
	game.run.advanced = _advanced(last.back())
	assert_eq(game._check_advanced(game.run), PackedStringArray(), "the last level of the campaign")
	game.run.advanced = _advanced(&"r1_l1")
	assert_eq(game._check_advanced(game.run), PackedStringArray())
	for bad: StringName in [&"r99_l1", &"test_map", &""]:
		game.run.advanced = _advanced(bad)
		var problems: PackedStringArray = game._check_advanced(game.run)
		assert_eq(problems.size(), 1, "refused: %s" % bad)
		if problems.size() == 1:
			assert_true(problems[0].begins_with("run.json: advanced.level: "), problems[0])
	game.run.advanced = kept
	assert_eq(game._check_advanced(game.run), PackedStringArray(), "the real data passes")
