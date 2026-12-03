# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The Advanced run's offer rule (docs/ARCHITECTURE.md 15.7, PROGRESSION 3.1 and 3.2): the clock
## window, the minutes shown, and which run ends count. Pure functions with the time passed in.

const LAST: int = 1796256000
const BLOCK: Dictionary = {
	"level": &"r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450,
}


func test_the_window_is_minus_slack_to_window() -> void:
	assert_true(RunOffer.in_window(LAST, LAST, 3600, 600), "the same second")
	assert_true(RunOffer.in_window(LAST + 3600, LAST, 3600, 600), "the last second of the window")
	assert_false(RunOffer.in_window(LAST + 3601, LAST, 3600, 600), "one second past it")
	assert_true(RunOffer.in_window(LAST - 600, LAST, 3600, 600), "the clock stepped back by the slack")
	assert_false(RunOffer.in_window(LAST - 601, LAST, 3600, 600), "a clock moved back further")
	assert_false(RunOffer.in_window(LAST + 86400 * 30, LAST, 3600, 600), "a clock jumped ahead")
	assert_true(RunOffer.in_window(LAST, LAST, 60, 0), "the shortest window")
	assert_false(RunOffer.in_window(LAST - 1, LAST, 60, 0), "no slack: a step back closes it")
	assert_true(RunOffer.in_window(LAST + 60, LAST, 60, 0))
	assert_false(RunOffer.in_window(LAST + 61, LAST, 60, 0))


func test_no_record_or_a_bad_time_means_closed() -> void:
	for last: int in [0, -1, -LAST, RunOffer.TIME_MAX + 1, 9223372036854775807, -9223372036854775807 - 1]:
		assert_false(RunOffer.in_window(LAST, last, 86400, 3600), "last %d" % last)
	for now: int in [0, -1, RunOffer.TIME_MAX + 1, 9223372036854775807, -9223372036854775807 - 1]:
		assert_false(RunOffer.in_window(now, LAST, 86400, 3600), "now %d" % now)
	assert_true(RunOffer.in_window(RunOffer.TIME_MAX, RunOffer.TIME_MAX, 60, 0), "the far edge is a real time")
	assert_true(RunOffer.in_window(1, 1, 60, 0), "the near edge")


func test_the_offer_needs_the_block_and_the_cleared_level() -> void:
	assert_true(RunOffer.is_open(BLOCK, true, LAST + 10, LAST))
	assert_false(RunOffer.is_open(BLOCK, false, LAST + 10, LAST), "9-6 not cleared")
	assert_false(RunOffer.is_open({}, true, LAST + 10, LAST), "no advanced block in run.json")
	assert_false(RunOffer.is_open(BLOCK, true, LAST + 10, 0), "no counted run yet")
	assert_false(RunOffer.is_open(BLOCK, true, LAST + 7200, LAST), "past the hour")


func test_the_block_decides_the_window() -> void:
	var long: Dictionary = BLOCK.duplicate()
	long["window_s"] = 86400
	long["slack_s"] = 0
	assert_true(RunOffer.is_open(long, true, LAST + 86400, LAST))
	assert_false(RunOffer.is_open(long, true, LAST - 1, LAST))
	assert_false(RunOffer.is_open(long, true, LAST + 86401, LAST))


func test_minutes_left_round_up_from_1_to_the_window() -> void:
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST, LAST), 60)
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 1, LAST), 60, "3599 s is 60 minutes")
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 60, LAST), 59)
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 1080, LAST), 42, "exactly 42 minutes")
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 1079, LAST), 43, "2521 s rounds up")
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 3541, LAST), 1)
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 3600, LAST), 1, "the last second still says 1")
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST - 300, LAST), 60, "a clock a little behind never says more than the window")
	assert_eq(RunOffer.minutes_left(BLOCK, true, LAST + 3601, LAST), 0, "closed")
	assert_eq(RunOffer.minutes_left(BLOCK, false, LAST, LAST), 0, "not cleared")
	assert_eq(RunOffer.minutes_left({}, true, LAST, LAST), 0, "no block")
	for step: int in range(0, 3601, 7):
		var minutes: int = RunOffer.minutes_left(BLOCK, true, LAST + step, LAST)
		assert_true(minutes >= 1 and minutes <= 60, "at +%d s: %d" % [step, minutes])


func test_a_run_counts_from_min_waves_on_and_never_a_daily() -> void:
	assert_false(RunOffer.counts(BLOCK, false, 0))
	assert_false(RunOffer.counts(BLOCK, false, 2), "abandoned on wave 2")
	assert_true(RunOffer.counts(BLOCK, false, 3))
	assert_true(RunOffer.counts(BLOCK, false, 18), "a win")
	assert_false(RunOffer.counts(BLOCK, true, 18), "a daily never counts")
	assert_false(RunOffer.counts({}, false, 18), "no block: no run counts")
	var every: Dictionary = BLOCK.duplicate()
	every["min_waves"] = 0
	assert_true(RunOffer.counts(every, false, 0), "min_waves 0 counts every run")
	var all: Dictionary = BLOCK.duplicate()
	all["min_waves"] = 18
	assert_false(RunOffer.counts(all, false, 17))
	assert_true(RunOffer.counts(all, false, 18))
