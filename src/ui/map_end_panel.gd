# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapEndPanel
extends Modal
## The end of a custom map, won or lost (CUSTOM_MAPS 6.3). "Map won" or "Map lost", the map's name,
## "Lives left: 14", and after a win the score lines of PROGRESSION 2.6 with the line about the best
## when this win was recorded. A loss shows no score. The buttons: Play again or Try again (the main
## one), Edit map and My maps. The back button goes to My maps. A custom map has no stars and no
## Relaxed, so a loss points to nothing.

signal retry_requested()
signal edit_requested()
signal maps_requested()

var won: bool = false
var name_label: Label
var lives_label: Label
var score_label: Label
var score_detail_label: Label
var best_label: Label
var retry_button: TapButton
var edit_button: TapButton
var maps_button: TapButton


## `result` is Battle.result(). `map_name` is the map's name. `previous` is the best before this win
## (-1 for none), and `recorded` is true when this win was written to the map: the stored map still
## has the content that was played. Without it the score shows and no line about the best does.
func _init(result: Dictionary, map_name: String, previous: int = -1, recorded: bool = false) -> void:
	won = bool(result.get("won", false))
	super("Map won" if won else "Map lost")
	name_label = UiKit.label(map_name, &"Label")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(name_label)
	lives_label = UiKit.label(lives_text(int(result.get("lives_left", 0))))
	body.add_child(lives_label)
	if won and result.has("score"):
		var score: int = int(result["score"])
		score_label = UiKit.label(score_text(score), &"Label")
		score_label.add_theme_font_override(&"font", UiTheme.font(UiTheme.WEIGHT_BOLD))
		body.add_child(score_label)
		if result.has("score_life") and result.has("score_worth"):
			score_detail_label = UiKit.label(detail_text(int(result.get("lives_left", 0)), int(result["score_life"]), int(result["score_worth"])), &"SoftLabel")
			body.add_child(score_detail_label)
		if recorded:
			best_label = UiKit.label(best_text(score, previous), &"Label")
			body.add_child(best_label)
	retry_button = UiKit.button("Play again" if won else "Try again", &"PrimaryButton")
	retry_button.tapped.connect(func() -> void: _answer(retry_requested))
	body.add_child(retry_button)
	edit_button = UiKit.button("Edit map")
	edit_button.tapped.connect(func() -> void: _answer(edit_requested))
	body.add_child(edit_button)
	maps_button = UiKit.button("My maps")
	maps_button.tapped.connect(request_close)
	body.add_child(maps_button)


## "Lives left: 14"
static func lives_text(lives: int) -> String:
	return "Lives left: %d" % lives


## "Score: 4,500"
static func score_text(score: int) -> String:
	return "Score: %s" % ScoreScreen.commas(score)


## "14 lives at 130 each, plus 2,680 in gold and towers." (PROGRESSION 2.6, without Relaxed)
static func detail_text(lives: int, life_value: int, worth: int) -> String:
	var word: String = "life" if lives == 1 else "lives"
	return "%d %s at %s each, plus %s in gold and towers." % [lives, word, ScoreScreen.commas(life_value), ScoreScreen.commas(worth)]


## The line about the best (PROGRESSION 2.6). `previous` is the best before this win, -1 for none.
static func best_text(score: int, previous: int) -> String:
	if previous < 0:
		return "New best."
	if score > previous:
		return "New best: %s more than before." % ScoreScreen.commas(score - previous)
	if score == previous:
		return "Same as your best."
	return "%s below your best of %s." % [ScoreScreen.commas(previous - score), ScoreScreen.commas(previous)]


func request_close() -> void:
	_answer(maps_requested)


## The panel closes first, so the screens the answer opens are not hidden by it.
func _answer(answer: Signal) -> void:
	closed.emit()
	answer.emit()
