# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name RunOffer
extends RefCounted
## The Advanced run's offer (docs/ARCHITECTURE.md 15.7, PROGRESSION 3.1 and 3.2). Pure
## functions: nothing here reads the clock. The App passes the time in, in whole seconds since
## 1970, and the stored time of the last counted run's end (Scores.last_run_end, 0 for none).
## `advanced` is RunData.advanced, the checked run.json block; {} means no Advanced run exists.

## The start of 2200, the far edge of every stored time (15.8).
const TIME_MAX: int = 7258118400


## True when the offer is open: run.json has an `advanced` block, the player has cleared its
## level (`level_cleared`, from Progress), and the clock is inside the window. The run card
## calls this once, when it opens, and keeps the answer until the player leaves the card.
static func is_open(advanced: Dictionary, level_cleared: bool, now: int, last_run_end: int) -> bool:
	if advanced.is_empty() or not level_cleared:
		return false
	return in_window(now, last_run_end, int(advanced["window_s"]), int(advanced["slack_s"]))


## True when last_run_end is a real time and `now - last_run_end` runs from -slack_s to
## window_s. No record (0 or less), a time past the far edge, or a clock outside the range
## means closed. A clock moved back further than slack_s, or ahead past the window, closes it.
static func in_window(now: int, last_run_end: int, window_s: int, slack_s: int) -> bool:
	if last_run_end < 1 or last_run_end > TIME_MAX or now < 1 or now > TIME_MAX:
		return false
	var since: int = now - last_run_end
	return since >= -slack_s and since <= window_s


## The minutes the offer stays open, for "Open for 42 more minutes": counted from `now`,
## rounded up, from 1 to the window's length in minutes. 0 when the offer is closed (no
## `advanced` block, not cleared, or outside the window).
static func minutes_left(advanced: Dictionary, level_cleared: bool, now: int, last_run_end: int) -> int:
	if not is_open(advanced, level_cleared, now, last_run_end):
		return 0
	var window_s: int = int(advanced["window_s"])
	# A clock a little behind the stored time leaves more than the window: cap it at the window.
	var remaining: int = mini(last_run_end + window_s - now, window_s)
	return maxi((remaining + 59) / 60, 1)


## True when a run that ends now counts for the offer: it is not the daily, it cleared at least
## min_waves waves, and run.json has an `advanced` block. A run that does not count leaves the
## stored time as it was.
static func counts(advanced: Dictionary, is_daily: bool, waves_cleared: int) -> bool:
	if advanced.is_empty() or is_daily:
		return false
	return waves_cleared >= int(advanced["min_waves"])
