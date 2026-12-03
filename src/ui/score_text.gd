# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name ScoreText
extends RefCounted
## The words of the level score and the run boards that more than one screen uses
## (docs/design/PROGRESSION.md 2.6, 3.5, 3.6, 5.3). Everything is static, so the end panels, the
## cards and the tests share one copy. Numbers of 1,000 and more are written with commas.


## "Score: 4,500"
static func score_line(score: int) -> String:
	return "Score: %s" % ScoreScreen.commas(score)


## "14 lives at 130 each, plus 2,680 in gold and towers." On Relaxed the sentence ends
## "..., halved on Relaxed." `worth` is the gold plus the towers' sell value, before any halving.
static func detail_line(lives: int, life_value: int, worth: int, relaxed: bool = false) -> String:
	var word: String = "life" if lives == 1 else "lives"
	var text: String = "%d %s at %s each, plus %s in gold and towers" % [lives, word, ScoreScreen.commas(life_value), ScoreScreen.commas(worth)]
	return text + (", halved on Relaxed." if relaxed else ".")


## The line about the best. `previous` is the best before this win, -1 for none.
static func best_line(score: int, previous: int) -> String:
	if previous < 0:
		return "New best."
	if score > previous:
		return "New best: %s more than before." % ScoreScreen.commas(score - previous)
	if score == previous:
		return "Same as your best."
	return "%s below your best of %s." % [ScoreScreen.commas(previous - score), ScoreScreen.commas(previous)]


## "Best score: 4,500" on a level card.
static func level_best(score: int) -> String:
	return "Best score: %s" % ScoreScreen.commas(score)


## "Twist best: 3,960" on a level card.
static func twist_best(score: int) -> String:
	return "Twist best: %s" % ScoreScreen.commas(score)


## 2nd, 3rd, 4th to 10th. Any other rank is just the number and "th".
static func ordinal(rank: int) -> String:
	match rank:
		1:
			return "1st"
		2:
			return "2nd"
		3:
			return "3rd"
	return "%dth" % rank


## The run end panel's line from the rank a result took: "New best run." for 1, "Your 3rd best run."
## for 2 to 10, and "" for 0 (it did not make the list). An Advanced run says "Advanced run".
static func rank_line(rank: int, advanced: bool) -> String:
	if rank < 1 or rank > Scores.MAX_RUNS:
		return ""
	var kind: String = "Advanced run" if advanced else "run"
	if rank == 1:
		return "New best %s." % kind
	return "Your %s best %s." % [ordinal(rank), kind]


## The run card's line above the two start buttons while the Advanced offer is open.
static func offer_line(minutes: int) -> String:
	var more: String = "1 more minute" if minutes == 1 else "%d more minutes" % minutes
	return "Advanced run: towers up to tier 6, the new towers and creatures, and bigger waves. Open for %s." % more


## The run card's one quiet line while the offer is closed. `min_waves` is run.json's.
static func offer_closed_line(min_waves: int) -> String:
	return "Clear %d waves in a run, then start the next within an hour to play an Advanced run." % min_waves
