# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Scores and scores.json (docs/ARCHITECTURE.md 15.7, 15.8, 15.16; RULES 9.8; PROGRESSION 5):
## shape, defaults, hostile files, every ceiling, the run order, days, the daily merged at
## launch, and the Advanced run window.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")
const DAY: String = "2026-12-02"

var store: SaveStore = null


func before_each() -> void:
	Fx.fresh()
	store = SaveStore.new(Fx.WORK)


func after_each() -> void:
	store = null
	Fx.clean()


static func _won(lives: int) -> Dictionary:
	return {"won": true, "waves": 18, "lives": lives, "reached": 18, "risks": 0}


static func _lost(waves: int) -> Dictionary:
	return {"won": false, "waves": waves, "lives": 0, "reached": waves + 1, "risks": 0}


static func _summary(list: Array[Dictionary]) -> Array:
	var out: Array = []
	for entry: Dictionary in list:
		out.append("%s %d %d %s %s" % ["won" if entry["won"] else "lost", entry["waves"], entry["lives"], "relaxed" if entry["relaxed"] else "normal", entry["day"]])
	return out


func test_new_scores_are_empty() -> void:
	var scores: Scores = store.load_scores()
	assert_eq(scores.to_data(), {"format": 1, "levels": {}, "twists": {}, "runs": [], "runs_advanced": [], "days": [], "last_run_end": 0})
	assert_eq(scores.best(&"r1_l1", false), -1)
	assert_eq(scores.best(&"r1_l1", true), -1)


func test_level_bests_only_go_up() -> void:
	var scores: Scores = Scores.new()
	scores.record_level(&"r1_l1", false, 1633)
	scores.record_level(&"r1_l1", false, 1200)
	assert_eq(scores.best(&"r1_l1", false), 1633, "a lower score keeps the best")
	scores.record_level(&"r1_l1", false, 1700)
	assert_eq(scores.best(&"r1_l1", false), 1700)
	assert_eq(scores.best(&"r1_l1", true), -1, "the Twist keeps its own best")
	scores.record_level(&"r1_l1", true, 0)
	assert_eq(scores.best(&"r1_l1", true), 0, "a score of 0 is a best")
	for bad: Array in [[&"R1", 5], [&"", 5], [&"r1_l2", -1], [&"r1_l2", Battle.SCORE_MAX + 1]]:
		scores.record_level(bad[0], false, bad[1])
	assert_eq(scores.levels.size(), 1, "bad ids and scores out of range change nothing")
	scores.record_level(&"r1_l2", false, Battle.SCORE_MAX)
	assert_eq(scores.best(&"r1_l2", false), Battle.SCORE_MAX)


func test_at_most_256_level_and_twist_entries() -> void:
	var scores: Scores = Scores.new()
	for i: int in Scores.MAX_ENTRIES + 5:
		scores.record_level(StringName("l_%d" % i), false, i)
		scores.record_level(StringName("l_%d" % i), true, i)
	assert_eq([scores.levels.size(), scores.twists.size()], [Scores.MAX_ENTRIES, Scores.MAX_ENTRIES])
	scores.record_level(&"l_3", false, 500)
	assert_eq(scores.best(&"l_3", false), 500, "a known id still rises")


func test_the_run_order_of_progression_5_3() -> void:
	var scores: Scores = Scores.new()
	assert_eq(scores.record_run(_lost(9), false, false, DAY), 1, "the first run is the best")
	assert_eq(scores.record_run(_lost(12), false, false, DAY), 1, "more waves beat fewer between losses")
	assert_eq(scores.record_run(_lost(9), false, false, "2026-12-03"), 3, "a tie keeps the earlier above")
	assert_eq(scores.record_run(_won(3), false, false, DAY), 1, "a win beats a loss")
	assert_eq(scores.record_run(_won(14), true, false, DAY), 1, "Relaxed lives count half: 7 beats 3")
	assert_eq(scores.record_run(_won(7), false, false, DAY), 2, "7 ties with 14 on Relaxed, so it comes after it")
	assert_eq(scores.record_run(_won(15), true, false, ""), 3, "15 on Relaxed counts 7, rounded down")
	assert_eq(_summary(scores.runs), [
		"won 18 14 relaxed 2026-12-02", "won 18 7 normal 2026-12-02", "won 18 15 relaxed ",
		"won 18 3 normal 2026-12-02", "lost 12 0 normal 2026-12-02", "lost 9 0 normal 2026-12-02",
		"lost 9 0 normal 2026-12-03",
	])
	assert_eq(scores.runs_advanced.size(), 0, "Advanced runs keep their own list")


func test_ten_runs_are_kept_and_the_11th_drops() -> void:
	var scores: Scores = Scores.new()
	for waves: int in range(1, 11):
		assert_eq(scores.record_run(_lost(waves), false, true, DAY), 1)
	assert_eq(scores.runs_advanced.size(), Scores.MAX_RUNS)
	assert_eq(scores.record_run(_lost(0), false, true, DAY), 0, "below the 10th: not on the list")
	assert_eq(scores.record_run(_lost(1), false, true, DAY), 0, "a tie with the 10th stays below it")
	assert_eq(scores.record_run(_lost(5), false, true, DAY), 7, "under the 5 already there")
	assert_eq(scores.runs_advanced.size(), Scores.MAX_RUNS)
	assert_eq(scores.runs_advanced.back()["waves"], 2, "the 11th dropped off")
	assert_eq(scores.runs.size(), 0)


func test_a_run_entry_is_clean() -> void:
	var scores: Scores = Scores.new()
	scores.record_run({"won": "yes", "waves": 1e999, "lives": -4}, false, false, "not a day")
	scores.record_run({"won": true, "waves": 99999, "lives": 5000.0}, true, false, "2026-02-30")
	assert_eq(_summary(scores.runs), ["won 1000 1000 relaxed ", "lost 0 0 normal "])
	for entry: Dictionary in scores.runs:
		assert_eq(entry.keys().size(), 5)
		assert_eq(typeof(entry["lives"]), TYPE_INT)


func test_days_keep_the_best_of_each_day_newest_first() -> void:
	var scores: Scores = Scores.new()
	scores.record_day("2026-12-01", _lost(9))
	scores.record_day("2026-12-03", _lost(4))
	scores.record_day("2026-12-02", _won(3))
	scores.record_day("2026-12-03", _won(1))
	scores.record_day("2026-12-03", _lost(17))
	scores.record_day("2026-12-02", _won(3))
	scores.record_day("bad", _won(3))
	scores.record_day("", _won(3))
	assert_eq(scores.to_data()["days"], [
		{"day": "2026-12-03", "won": true, "waves": 18, "lives": 1},
		{"day": "2026-12-02", "won": true, "waves": 18, "lives": 3},
		{"day": "2026-12-01", "won": false, "waves": 9, "lives": 0},
	])


func test_past_30_days_the_oldest_drops() -> void:
	var scores: Scores = Scores.new()
	for d: int in range(1, 32):
		scores.record_day("2026-10-%02d" % d, _lost(d))
	assert_eq(scores.days.size(), Scores.MAX_DAYS)
	assert_eq(scores.days[0]["day"], "2026-10-31")
	assert_eq(scores.days.back()["day"], "2026-10-02")
	scores.record_day("2026-09-30", _won(20))
	assert_eq(scores.days.back()["day"], "2026-10-02", "a day older than all 30 is not kept")
	scores.record_day("2026-11-01", _lost(1))
	assert_eq([scores.days[0]["day"], scores.days.back()["day"], scores.days.size()], ["2026-11-01", "2026-10-03", 30])


func test_the_daily_record_merges_at_launch_and_repeats_safely() -> void:
	var record: DailyRecord = DailyRecord.new()
	record.record_finish(DAY, _lost(9))
	record.record_finish(DAY, _won(2))
	assert_true(store.save_daily(record))
	var scores: Scores = store.load_scores()
	for launch: int in 3:
		var loaded: DailyRecord = SaveStore.new(Fx.WORK).load_daily()
		scores.record_day(loaded.day, loaded.best)
	assert_eq(scores.to_data()["days"], [{"day": DAY, "won": true, "waves": 18, "lives": 2}])
	var none: Scores = Scores.new()
	none.record_day(DailyRecord.new().day, DailyRecord.new().best)
	assert_eq(none.days.size(), 0, "an empty record adds nothing")


func test_the_advanced_window_at_both_edges() -> void:
	var scores: Scores = Scores.new()
	assert_false(scores.advanced_open(1000, 3600, 600), "no record")
	scores.end_run(1796256000)
	var t: int = 1796256000
	assert_true(scores.advanced_open(t, 3600, 600))
	assert_true(scores.advanced_open(t + 3600, 3600, 600), "the last second of the window")
	assert_false(scores.advanced_open(t + 3601, 3600, 600), "past the window")
	assert_true(scores.advanced_open(t - 600, 3600, 600), "the clock moved back within the slack")
	assert_false(scores.advanced_open(t - 601, 3600, 600), "beyond the slack")
	assert_false(scores.advanced_open(t - 1, 3600, 0), "no slack")


func test_end_run_keeps_only_times_in_range() -> void:
	var scores: Scores = Scores.new()
	for bad: int in [0, -5, Scores.TIME_MAX + 1, -9223372036854775807]:
		scores.end_run(bad)
		assert_eq(scores.last_run_end, 0, str(bad))
	scores.end_run(Scores.TIME_MAX)
	assert_eq(scores.last_run_end, Scores.TIME_MAX)
	scores.end_run(1)
	assert_eq(scores.last_run_end, 1, "a later run writes the time again, so a wrong clock heals")


func test_total_adds_the_campaign_level_bests_only() -> void:
	var game: GameData = Fx.game()
	var scores: Scores = Scores.new()
	scores.record_level(&"r1_l1", false, 1000)
	scores.record_level(&"r1_l2", false, 2500)
	scores.record_level(&"r1_l1", true, 9000)
	scores.record_level(&"not_a_level", false, 7000)
	assert_eq(scores.total(game), 3500)
	assert_eq(scores.total(null), 0)


func test_round_trip_through_scores_json() -> void:
	var scores: Scores = Scores.new()
	scores.record_level(&"r1_l1", false, 1633)
	scores.record_level(&"r3_l6", false, 4500)
	scores.record_level(&"r1_l1", true, 1210)
	scores.record_run(_won(14), false, false, DAY)
	scores.record_run(_lost(3), true, true, "")
	scores.record_day(DAY, _lost(9))
	scores.end_run(1796256000)
	assert_true(store.save_scores(scores))
	var text: String = Fx.read_text("scores.json")
	assert_eq(text, JsonFile.to_text(scores.to_data()))
	var loaded: Scores = SaveStore.new(Fx.WORK).load_scores()
	assert_eq(JSON.stringify(loaded.to_data(), "", true), JSON.stringify(scores.to_data(), "", true))
	assert_eq(typeof(loaded.levels[&"r1_l1"]), TYPE_INT)
	assert_eq(typeof(loaded.last_run_end), TYPE_INT)
	assert_false(Fx.exists("scores.json.tmp"))


func test_bad_entries_drop_and_the_rest_loads() -> void:
	var data: Dictionary = {
		"format": 1,
		"levels": {"r1_l1": 1633, "R1": 5, "r1_l2": -1, "r1_l3": 1.5, "r1_l4": "9", "r1_l5": Battle.SCORE_MAX + 1, "future_level": 40},
		"twists": [1, 2],
		"runs": [
			{"won": true, "waves": 18, "lives": 14, "relaxed": false, "day": DAY},
			{"won": true, "waves": 18, "lives": 14, "relaxed": false},
			{"won": true, "waves": 18, "lives": 14, "relaxed": false, "day": DAY, "extra": 1},
			{"won": 1, "waves": 18, "lives": 14, "relaxed": false, "day": DAY},
			{"won": true, "waves": 18, "lives": 1001, "relaxed": false, "day": DAY},
			{"won": true, "waves": 18, "lives": 3, "relaxed": "no", "day": DAY},
			{"won": true, "waves": 18, "lives": 3, "relaxed": false, "day": "2026-13-01"},
			{"won": false, "waves": 4, "lives": 0, "relaxed": true, "day": ""},
			"run", null, [],
		],
		"runs_advanced": "none",
		"days": [
			{"day": DAY, "won": false, "waves": 9, "lives": 0},
			{"day": "", "won": false, "waves": 9, "lives": 0},
			{"day": DAY, "won": false, "waves": 4, "lives": 0},
			{"day": "2026-12-05", "won": true, "waves": 18, "lives": 2},
		],
		"last_run_end": Scores.TIME_MAX + 1,
		"unknown": {"a": 1},
	}
	var loaded: Scores = Scores.from_data(JSON.parse_string(JSON.stringify(data)))
	assert_eq(loaded.to_data()["levels"], {"r1_l1": 1633, "future_level": 40}, "unknown well formed ids are kept")
	assert_eq(loaded.twists.size(), 0)
	assert_eq(_summary(loaded.runs), ["won 18 14 normal 2026-12-02", "lost 4 0 relaxed "])
	assert_eq(loaded.runs_advanced.size(), 0)
	assert_eq(loaded.to_data()["days"], [
		{"day": "2026-12-05", "won": true, "waves": 18, "lives": 2},
		{"day": DAY, "won": false, "waves": 9, "lives": 0},
	], "newest first, one per day, the better kept")
	assert_eq(loaded.last_run_end, 0, "out of range means 0")
	assert_false(loaded.to_data().has("unknown"))


func test_a_list_in_the_wrong_order_loads_ranked() -> void:
	var runs: Array = []
	for lives: int in range(1, 13):
		runs.append({"won": true, "waves": 18, "lives": lives, "relaxed": false, "day": DAY})
	var loaded: Scores = Scores.from_data({"format": 1, "runs": runs})
	assert_eq(loaded.runs.size(), Scores.MAX_RUNS)
	assert_eq([loaded.runs[0]["lives"], loaded.runs.back()["lives"]], [12, 3])


func test_oversized_best_lists_are_dropped_whole() -> void:
	var levels: Dictionary = {}
	for i: int in Scores.MAX_ENTRIES + 1:
		levels["l_%d" % i] = 5
	assert_eq(Scores.from_data({"format": 1, "levels": levels}).levels.size(), 0)
	levels.erase("l_0")
	assert_eq(Scores.from_data({"format": 1, "levels": levels}).levels.size(), Scores.MAX_ENTRIES)


func test_hostile_scores_files_never_crash() -> void:
	var cases: Dictionary = {
		"not json": "{\"format\": 1, \"levels\": ",
		"array": "[1, 2, 3]",
		"deep": "{\"format\": 1, \"runs\": " + "[".repeat(2000) + "]".repeat(2000) + "}",
		"huge numbers": "{\"format\": 1, \"levels\": {\"r1_l1\": 1e999}, \"last_run_end\": -1e999}",
		"strings": "{\"format\": 1, \"levels\": \"x\", \"runs\": \"y\", \"days\": 5, \"last_run_end\": \"7\"}",
		"newer": "{\"format\": 2, \"levels\": {\"r1_l1\": 50}}",
		"format text": "{\"format\": \"1\", \"levels\": {\"r1_l1\": 50}}",
		"over the cap": "{\"format\": 1, \"pad\": \"" + "x".repeat(SaveStore.SCORES_CAP) + "\"}",
		"non ascii": "{\"format\": 1, \"levels\": {\"r1_l1\": 50}, \"x\": \"%s\"}" % char(233),
	}
	for case_name: String in cases:
		Fx.fresh()
		Fx.write_text("scores.json", cases[case_name])
		var loaded: Scores = SaveStore.new(Fx.WORK).load_scores()
		assert_not_null(loaded, case_name)
		assert_eq(loaded.levels.size(), 0, case_name)
		assert_eq(loaded.last_run_end, 0, case_name)
	Fx.fresh()
	Fx.write_text("scores.json", cases["newer"])
	var newer_store: SaveStore = SaveStore.new(Fx.WORK)
	newer_store.load_scores()
	assert_false(newer_store.save_scores(Scores.new()), "a newer file is left alone")
	assert_eq(Fx.read_text("scores.json"), cases["newer"])


func test_a_full_file_stays_under_its_cap() -> void:
	var scores: Scores = Scores.new()
	for i: int in Scores.MAX_ENTRIES:
		var id: StringName = StringName(("l%03d" % i) + "_".repeat(28))
		scores.record_level(id, false, Battle.SCORE_MAX)
		scores.record_level(id, true, Battle.SCORE_MAX)
	for i: int in Scores.MAX_RUNS:
		scores.record_run(_won(1000 - i), true, false, DAY)
		scores.record_run(_won(1000 - i), true, true, DAY)
	for d: int in Scores.MAX_DAYS:
		scores.record_day("2026-%02d-%02d" % [1 + d / 28, 1 + d % 28], {"won": false, "waves": 1000, "lives": 1000})
	scores.end_run(Scores.TIME_MAX)
	assert_eq([scores.levels.size(), scores.twists.size(), scores.runs.size(), scores.runs_advanced.size(), scores.days.size()], [256, 256, 10, 10, 30])
	var text: String = JsonFile.to_text(scores.to_data())
	assert_true(text.length() < SaveStore.SCORES_CAP, str(text.length()))
	print("  scores.json at every cap: %d bytes" % text.length())
	assert_true(store.save_scores(scores))
	assert_eq(SaveStore.new(Fx.WORK).load_scores().to_data(), Scores.from_data(scores.to_data()).to_data())
