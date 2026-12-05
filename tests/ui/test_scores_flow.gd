# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U12b: the level score on the end panel and the level card, the scores written at every end
## (docs/ARCHITECTURE.md 15.6, 15.8), the Advanced run offer on the run card and its clock (15.7),
## and the run end lines (PROGRESSION 2.6, 3.5, 3.6, 5.3). No running scene tree: the layout is
## checked in real_tree_u12b.gd. Every App has a folder of its own under user://tests/ui/work_<pid>/.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "scoresflow"
const DAY: String = "2026-10-24"
const NOW: int = 1800000000
## run.json's block as the contract gives it, with a level the test apps have cleared standing in for 9-6.
const ADVANCED: Dictionary = {"level": &"r1_l1", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}


## A store whose scores file can never be written.
class FailingStore extends SaveStore:
	var scores_calls: int = 0


	func _init(path: String) -> void:
		super(path)


	func save_scores(_scores: Scores) -> bool:
		scores_calls += 1
		return false


var apps: Array[App] = []
var now_s: int = NOW
var _saved_advanced: Dictionary = {}
var _saved_damage: bool = false


func before_each() -> void:
	apps.clear()
	Fx.wipe(TAG)
	now_s = NOW
	_saved_advanced = Fx.BattleFixtures.game().run.advanced.duplicate(true)
	_saved_damage = Fx.BattleFixtures.game().levels[&"r1_l1"].tower_damage


func after_each() -> void:
	for made: App in apps:
		made.free()
	Fx.BattleFixtures.game().run.advanced = _saved_advanced
	Fx.BattleFixtures.game().levels[&"r1_l1"].tower_damage = _saved_damage
	Fx.wipe(TAG)


## An App with the roguelite open, the phone's date 2026-10-24 and a clock the test moves.
func _app(fresh: bool = true) -> App:
	var made: App = Fx.run_app(TAG, fresh)
	made.clock_source = func() -> int: return now_s
	apps.append(made)
	return made


func _drop(made: App) -> void:
	apps.erase(made)
	made.free()


func _advanced_on(made: App) -> void:
	made.game.run.advanced = ADVANCED.duplicate(true)


func _store() -> SaveStore:
	return SaveStore.new(Fx.dir(TAG))


func _texts(root: Node) -> String:
	var words: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		words.append((node as Label).text)
	for node: Node in root.find_children("*", "Button", true, false):
		words.append((node as Button).text)
	return " ".join(words)


# Levels.

func _start(made: App, relaxed: bool = false, twist: bool = false, id: StringName = &"r1_l1") -> BattleScreen:
	made.request_start(relaxed, id, twist)
	assert_true(made.current_screen() is BattleScreen, "the level starts")
	return made.battle_screen()


## The level is won on the next tick, with these lives and this much gold and no tower.
func _win(screen: BattleScreen, lives: int = -1, gold: int = -1) -> void:
	var b: Battle = screen.battle
	if lives >= 0:
		b.lives = lives
	if gold >= 0:
		b.gold = gold
	b.waves_started = b.wave_count()
	b.running.clear()
	b.phase = Battle.Phase.WAVE
	screen.frame(0.05)
	assert_eq(b.phase, Battle.Phase.WON, "won")


## One life, the first wave: the first creature that gets through loses the game.
func _lose(screen: BattleScreen, cleared: int = 0) -> void:
	screen.battle.lives = 1
	screen.battle._waves_cleared = cleared
	screen.hud.call_button.tapped.emit()
	var guard: int = 0
	while screen.battle.phase != Battle.Phase.LOST and guard < 20000:
		screen.frame(0.05)
		guard += 1
	assert_eq(screen.battle.phase, Battle.Phase.LOST, "lost")


func _life_value(made: App, id: StringName = &"r1_l1") -> int:
	var rules: GameRules = made.game.catalog.rules
	return made.game.levels[id].start_gold * rules.score_life_pct / 100


func test_a_won_level_shows_its_score_how_it_was_made_and_a_first_best() -> void:
	var made: App = _app()
	var screen: BattleScreen = _start(made)
	_win(screen, 18, 300)
	var life: int = _life_value(made)
	var expected: int = 18 * life + 300
	var panel: EndPanel = made.top_modal() as EndPanel
	assert_not_null(panel)
	assert_eq(panel.score_label.text, "Score: %s" % ScoreScreen.commas(expected))
	assert_eq(panel.score_detail_label.text, "18 lives at %d each, plus 300 in gold and towers." % life)
	assert_eq(panel.best_label.text, "New best.")
	assert_eq(made.scores.best(&"r1_l1", false), expected, "kept")
	assert_eq(_store().load_scores().best(&"r1_l1", false), expected, "and saved")


func test_the_best_line_says_more_same_or_below() -> void:
	var made: App = _app()
	_win(_start(made), 18, 300)
	var best: int = made.scores.best(&"r1_l1", false)
	var panel: EndPanel = made.top_modal() as EndPanel
	panel.retry_button.tapped.emit()
	_win(made.battle_screen(), 18, 100)
	panel = made.top_modal() as EndPanel
	assert_eq(panel.best_label.text, "200 below your best of %s." % ScoreScreen.commas(best))
	assert_eq(made.scores.best(&"r1_l1", false), best, "a worse win changes nothing")
	panel.retry_button.tapped.emit()
	_win(made.battle_screen(), 18, 300)
	panel = made.top_modal() as EndPanel
	assert_eq(panel.best_label.text, "Same as your best.")
	panel.retry_button.tapped.emit()
	_win(made.battle_screen(), 18, 1500)
	panel = made.top_modal() as EndPanel
	assert_eq(panel.best_label.text, "New best: 1,200 more than before.")
	assert_eq(made.scores.best(&"r1_l1", false), best + 1200)
	assert_eq(_store().load_scores().best(&"r1_l1", false), best + 1200, "the file has the new best")


func test_a_lost_level_records_no_score_and_shows_none() -> void:
	var made: App = _app()
	var screen: BattleScreen = _start(made)
	_lose(screen)
	var panel: EndPanel = made.top_modal() as EndPanel
	assert_not_null(panel)
	assert_null(panel.score_label)
	assert_null(panel.best_label)
	assert_true(made.scores.levels.is_empty() and made.scores.twists.is_empty(), "nothing recorded")
	assert_false(FileAccess.file_exists(Fx.dir(TAG) + SaveStore.SCORES_FILE), "no scores file for it")


func test_an_abandoned_level_records_no_score() -> void:
	var made: App = _app()
	var screen: BattleScreen = _start(made)
	screen.battle.gold = 9999
	screen.pause()
	screen._pause_panel.abandon_confirmed.emit()
	assert_true(made.scores.levels.is_empty())
	assert_eq(made.modal_count(), 0, "and no panel")


func test_a_lower_win_never_lowers_the_best_and_a_loss_after_it_changes_nothing() -> void:
	var made: App = _app()
	_win(_start(made), 20, 500)
	var best: int = made.scores.best(&"r1_l1", false)
	(made.top_modal() as EndPanel).retry_button.tapped.emit()
	_lose(made.battle_screen())
	assert_eq(made.scores.best(&"r1_l1", false), best)
	assert_eq(_store().load_scores().best(&"r1_l1", false), best)


func test_a_twist_keeps_its_own_best_apart_from_the_level() -> void:
	var made: App = _app()
	_win(_start(made), 20, 400)
	var level_best: int = made.scores.best(&"r1_l1", false)
	assert_eq(made.scores.best(&"r1_l1", true), -1, "the Twist has none yet")
	(made.top_modal() as EndPanel).levels_button.tapped.emit()
	made.progress.record_level(&"r1_l1", 7)
	var screen: BattleScreen = _start(made, false, true)
	_win(screen, 10, 100)
	var panel: EndPanel = made.top_modal() as EndPanel
	assert_eq(panel.title_label.text, "Twist cleared")
	assert_eq(panel.score_label.text, "Score: %s" % ScoreScreen.commas(10 * _life_value(made) + 100))
	assert_eq(panel.best_label.text, "New best.", "the Twist's own first score, not compared with the level's")
	assert_eq(made.scores.best(&"r1_l1", false), level_best, "the level's best is untouched")
	assert_eq(made.scores.best(&"r1_l1", true), 10 * _life_value(made) + 100)
	panel.retry_button.tapped.emit()
	_win(made.battle_screen(), 10, 90)
	panel = made.top_modal() as EndPanel
	assert_eq(panel.best_label.text, "10 below your best of %s." % ScoreScreen.commas(10 * _life_value(made) + 100))
	assert_eq(_store().load_scores().best(&"r1_l1", true), 10 * _life_value(made) + 100)


func test_a_relaxed_win_shows_the_halved_score_and_says_so() -> void:
	var made: App = _app()
	var screen: BattleScreen = _start(made, true)
	_win(screen, 40, 100)
	var life: int = _life_value(made)
	var rules: GameRules = made.game.catalog.rules
	var expected: int = (40 * life + 100) * rules.score_relaxed_pct / 100
	var panel: EndPanel = made.top_modal() as EndPanel
	assert_eq(panel.score_label.text, "Score: %s" % ScoreScreen.commas(expected))
	assert_eq(panel.score_detail_label.text, "40 lives at %d each, plus 100 in gold and towers, halved on Relaxed." % life)
	assert_eq(made.scores.best(&"r1_l1", false), expected, "a Relaxed win is the level's best like any win")
	assert_true(panel.summary_label.text.contains("Relaxed wins earn the first star only"), "the star note stays")


func test_one_life_is_written_in_the_singular() -> void:
	assert_eq(ScoreText.detail_line(1, 40, 100), "1 life at 40 each, plus 100 in gold and towers.")
	assert_eq(ScoreText.detail_line(0, 40, 1250), "0 lives at 40 each, plus 1,250 in gold and towers.")


func test_the_level_card_shows_the_best_and_the_twist_best() -> void:
	var made: App = _app()
	made.open_level_card(&"r1_l1")
	var card: LevelCard = made.current_screen() as LevelCard
	assert_false(card.score_row.visible, "no score yet, no line")
	assert_eq(card.score_row.get_child_count(), 0)
	made.pop_screen()
	made.scores.record_level(&"r1_l1", false, 4500)
	made.open_level_card(&"r1_l1")
	card = made.current_screen() as LevelCard
	assert_true(card.score_row.visible)
	assert_eq(card.best_label.text, "Best score: 4,500")
	assert_null(card.twist_best_label)
	made.pop_screen()
	made.scores.record_level(&"r1_l1", true, 3960)
	made.open_level_card(&"r1_l1")
	card = made.current_screen() as LevelCard
	assert_eq(card.best_label.text, "Best score: 4,500")
	assert_eq(card.twist_best_label.text, "Twist best: 3,960")


func test_the_level_card_line_about_tower_damage() -> void:
	var made: App = _app()
	made.open_level_card(&"r1_l1")
	assert_null((made.current_screen() as LevelCard).damage_label, "regions 1 to 8 show no line")
	made.pop_screen()
	made.game.levels[&"r1_l1"].tower_damage = true
	made.open_level_card(&"r1_l1")
	var card: LevelCard = made.current_screen() as LevelCard
	assert_not_null(card.damage_label)
	assert_eq(card.damage_label.text, "Creatures here can damage towers.")


func test_the_info_guide_has_a_repairs_page_only_with_tower_damage() -> void:
	# Region 9's real levels have tower damage, so the real game opens the page. Without it
	# (a game of regions 1 to 8) the page is left out.
	assert_true(InfoContent.from_game(Fx.BattleFixtures.game()).tower_damage, "the real game has tower damage from 9-4")
	var no_damage: InfoContent = InfoContent.from_game(Fx.BattleFixtures.game())
	no_damage.tower_damage = false
	var plain: InfoScreen = InfoScreen.new({}, {}, no_damage)
	assert_false(_texts(plain).contains("Repairs"), "the guide is as it was without tower damage")
	plain.free()
	var content: InfoContent = InfoContent.new()
	content.tower_damage = true
	var page: InfoScreen = InfoScreen.new({}, {}, content)
	var text: String = _texts(page)
	assert_true(text.contains("Repairs"))
	assert_true(text.contains("Some creatures hurt towers. A tower at 0 health is knocked out until repaired."))
	assert_true(text.contains("Repair between waves. It costs more for towers with more gold in them."))
	assert_true(text.contains("A damaged tower sells for less: what it would pay after a repair."))
	page.free()
	var made: App = _app()
	made.game.levels[&"r1_l1"].tower_damage = true
	assert_true(InfoContent.from_game(made.game).tower_damage, "a level with tower damage opens the page")


# Runs: the board.

func _start_run(made: App, relaxed: bool = false, advanced: bool = false) -> BattleScreen:
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_not_null(card, "Roguelite opens the run card")
	if relaxed:
		card.relaxed_button.tapped.emit()
	if advanced:
		assert_not_null(card.advanced_button, "the offer is open")
		card.advanced_button.tapped.emit()
	else:
		card.start_button.tapped.emit()
	assert_true(made.current_screen() is BattleScreen, "the run starts")
	return made.battle_screen()


## The run is won on the next tick with `lives` left.
func _win_run(screen: BattleScreen, lives: int = 20) -> void:
	_win(screen, lives)


func _fill_runs(made: App, wins: int, lives: int = 20, advanced: bool = false) -> void:
	for i: int in wins:
		made.scores.record_run({"won": true, "waves": 18, "lives": lives}, false, advanced, DAY)


func _end_panel_after_a_win(made: App, lives: int, advanced: bool = false) -> RunEndPanel:
	var screen: BattleScreen = _start_run(made, false, advanced)
	_win_run(screen, lives)
	return made.top_modal() as RunEndPanel


func test_the_first_run_is_a_new_best_run() -> void:
	var made: App = _app()
	var panel: RunEndPanel = _end_panel_after_a_win(made, 15)
	assert_eq(panel.title_label.text, "Run won")
	assert_eq(panel.rank_label.text, "New best run.")
	assert_eq(made.scores.runs.size(), 1)
	assert_eq(made.scores.runs[0], {"won": true, "waves": 0, "lives": 15, "relaxed": false, "day": DAY})
	assert_eq(_store().load_scores().runs.size(), 1, "saved")


func test_ranks_one_to_ten_and_a_miss() -> void:
	# A win with 19 lives against N wins of 20: it ranks after all of them.
	for entry: Array in [[0, "New best run."], [1, "Your 2nd best run."], [2, "Your 3rd best run."], [3, "Your 4th best run."], [9, "Your 10th best run."]]:
		var made: App = _app()
		_fill_runs(made, int(entry[0]), 20)
		var panel: RunEndPanel = _end_panel_after_a_win(made, 19)
		assert_not_null(panel.rank_label, "%d wins before: it made the list" % int(entry[0]))
		assert_eq(panel.rank_label.text, entry[1])
		_drop(made)
		Fx.wipe(TAG)
	var full: App = _app()
	_fill_runs(full, 10, 20)
	var miss: RunEndPanel = _end_panel_after_a_win(full, 19)
	assert_null(miss.rank_label, "an 11th place says nothing")
	assert_eq(full.scores.runs.size(), 10, "and the list stays at 10")


func test_a_tie_keeps_the_earlier_run_above() -> void:
	var made: App = _app()
	_fill_runs(made, 3, 20)
	var panel: RunEndPanel = _end_panel_after_a_win(made, 20)
	assert_eq(panel.rank_label.text, "Your 4th best run.")


func test_a_win_with_more_lives_takes_first_place() -> void:
	var made: App = _app()
	_fill_runs(made, 4, 20)
	var panel: RunEndPanel = _end_panel_after_a_win(made, 25)
	assert_eq(panel.rank_label.text, "New best run.")
	assert_eq(made.scores.runs[0]["lives"], 25)


func test_a_loss_ranks_below_every_win_and_more_waves_beat_fewer() -> void:
	var made: App = _app()
	_fill_runs(made, 1, 20)
	var screen: BattleScreen = _start_run(made)
	_lose(screen, 4)
	var panel: RunEndPanel = made.top_modal() as RunEndPanel
	assert_eq(panel.title_label.text, "Run lost")
	assert_eq(panel.rank_label.text, "Your 2nd best run.")
	panel.retry_button.tapped.emit()
	_lose(made.battle_screen(), 2)
	panel = made.top_modal() as RunEndPanel
	assert_eq(panel.rank_label.text, "Your 3rd best run.", "a loss on fewer waves ranks under the loss on 4")
	assert_eq(made.scores.runs[1]["waves"], 4)
	assert_eq(made.scores.runs[2]["waves"], 2)


func test_relaxed_lives_count_half_on_the_board() -> void:
	var made: App = _app()
	_fill_runs(made, 1, 20)
	var screen: BattleScreen = _start_run(made, true)
	_win_run(screen, 38)
	var panel: RunEndPanel = made.top_modal() as RunEndPanel
	# 38 Relaxed lives count as 19, below a Normal win with 20.
	assert_eq(panel.rank_label.text, "Your 2nd best run.")
	assert_true(made.scores.runs[1]["relaxed"])


func test_ordinals() -> void:
	var words: Array[String] = ["1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th", "9th", "10th"]
	for i: int in 10:
		assert_eq(ScoreText.ordinal(i + 1), words[i])
	assert_eq(ScoreText.rank_line(0, false), "")
	assert_eq(ScoreText.rank_line(11, false), "")
	assert_eq(ScoreText.rank_line(1, true), "New best Advanced run.")
	assert_eq(ScoreText.rank_line(3, true), "Your 3rd best Advanced run.")


func test_a_daily_goes_on_the_board_of_days_and_has_no_rank() -> void:
	var made: App = _app()
	made.open_mode()
	made.daily_requested.emit()
	(made.current_screen() as RunCard).start_button.tapped.emit()
	_lose(made.battle_screen(), 5)
	var panel: RunEndPanel = made.top_modal() as RunEndPanel
	assert_null(panel.rank_label, "no rank line for a daily")
	assert_eq(made.scores.days, [{"day": DAY, "won": false, "waves": 5, "lives": 0}] as Array[Dictionary])
	assert_true(made.scores.runs.is_empty(), "and not on the board of runs")
	assert_eq(_store().load_scores().days.size(), 1)
	assert_eq(made.scores.last_run_end, 0, "a daily does not open the Advanced offer")


func test_the_daily_record_is_merged_at_launch_and_repeating_it_is_safe() -> void:
	var seeded: DailyRecord = DailyRecord.new()
	seeded.record_finish(DAY, {"won": true, "waves": 18, "lives": 12}, 0)
	assert_true(_store().save_daily(seeded))
	var made: App = Fx.app(TAG, false)
	apps.append(made)
	assert_eq(made.scores.days, [{"day": DAY, "won": true, "waves": 18, "lives": 12}] as Array[Dictionary], "the day already played shows on the board")
	assert_eq(_store().load_scores().days.size(), 1, "and was written")
	_drop(made)
	var again: App = Fx.app(TAG, false)
	apps.append(again)
	assert_eq(again.scores.days.size(), 1, "a second launch adds nothing")
	var untouched: App = Fx.app("scoresflow_fresh")
	apps.append(untouched)
	assert_true(untouched.scores.days.is_empty(), "no daily, nothing merged")
	Fx.wipe("scoresflow_fresh")


# The clock and the offer.

func _counted_run_ended(made: App) -> void:
	var screen: BattleScreen = _start_run(made)
	_lose(screen, 3)
	assert_not_null(made.top_modal(), "the run ended")


func test_a_run_that_cleared_three_waves_writes_the_time_it_ended() -> void:
	var made: App = _app()
	_advanced_on(made)
	_counted_run_ended(made)
	assert_eq(made.scores.last_run_end, NOW)
	assert_eq(_store().load_scores().last_run_end, NOW, "saved")


func test_a_run_of_two_waves_leaves_the_time_as_it_was() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW - 1000)
	now_s = NOW
	var screen: BattleScreen = _start_run(made)
	_lose(screen, 2)
	assert_eq(made.scores.last_run_end, NOW - 1000)


func test_a_daily_never_writes_the_time() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.open_mode()
	made.daily_requested.emit()
	(made.current_screen() as RunCard).start_button.tapped.emit()
	_lose(made.battle_screen(), 9)
	assert_eq(made.scores.last_run_end, 0)


func test_without_the_advanced_block_no_run_counts() -> void:
	var made: App = _app()
	made.game.run.advanced = {}
	_counted_run_ended(made)
	assert_eq(made.scores.last_run_end, 0)
	assert_eq(made.advanced_minutes(), -1)


func test_an_abandoned_run_of_three_waves_counts() -> void:
	var made: App = _app()
	_advanced_on(made)
	var screen: BattleScreen = _start_run(made)
	screen.battle._waves_cleared = 3
	screen.pause()
	screen._pause_panel.abandon_confirmed.emit()
	assert_eq(made.scores.last_run_end, NOW)
	assert_eq(made.scores.runs.size(), 1, "and it is on the board as a loss")
	assert_false(made.scores.runs[0]["won"])


func test_a_restart_counts_the_run_and_a_start_over_does_too() -> void:
	var made: App = _app()
	_advanced_on(made)
	var screen: BattleScreen = _start_run(made)
	screen.battle._waves_cleared = 4
	made._on_battle_restart()
	assert_eq(made.scores.last_run_end, NOW, "a restart ends the run it leaves")
	assert_eq(made.scores.runs.size(), 1)
	now_s = NOW + 500
	made.battle_screen().battle._waves_cleared = 5
	made.save_active()
	made._leave_to_front_door()
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	card.start_button.tapped.emit()
	assert_not_null(made.top_modal() as ConfirmDialog, "starting over asks first")
	(made.top_modal() as ConfirmDialog).confirmed.emit()
	assert_eq(made.scores.last_run_end, NOW + 500, "and the start over ends the saved run, which counts")
	assert_eq(made.scores.runs.size(), 2)


func test_the_offer_at_the_window_edges() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	# Just inside the window, and the exact edge: one minute left.
	now_s = NOW + 3599
	assert_eq(made.advanced_minutes(), 1)
	now_s = NOW + 3600
	assert_eq(made.advanced_minutes(), 1, "the last second is still open")
	now_s = NOW + 3601
	assert_eq(made.advanced_minutes(), 0, "one second late is closed")
	now_s = NOW + 3660
	assert_eq(made.advanced_minutes(), 0)
	# The minutes are counted up.
	now_s = NOW + 60
	assert_eq(made.advanced_minutes(), 59)
	now_s = NOW + 61
	assert_eq(made.advanced_minutes(), 59, "58 minutes and 59 seconds is 59 more")
	now_s = NOW
	assert_eq(made.advanced_minutes(), 60)


func test_the_offer_and_the_slack_for_a_clock_stepped_back() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	now_s = NOW - 600
	assert_eq(made.advanced_minutes(), 60, "10 minutes back is forgiven, and the hour is not stretched")
	now_s = NOW - 601
	assert_eq(made.advanced_minutes(), 0, "a clock further back closes it")
	now_s = NOW - 100000
	assert_eq(made.advanced_minutes(), 0)
	now_s = NOW + 100000
	assert_eq(made.advanced_minutes(), 0, "and one far ahead")
	var other: App = _app(false)
	_advanced_on(other)
	other.scores.last_run_end = 0
	assert_eq(other.advanced_minutes(), 0, "no run yet, no offer")


func test_the_offer_agrees_with_scores_advanced_open() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	for offset: int in [-700, -601, -600, -1, 0, 1, 1800, 3599, 3600, 3601, 7200]:
		now_s = NOW + offset
		var open: bool = made.scores.advanced_open(now_s, 3600, 600)
		assert_eq(made.advanced_minutes() > 0, open, "offset %d" % offset)


func test_nothing_of_the_offer_shows_before_the_level_is_cleared() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.game.run.advanced["level"] = &"r1_l5"
	made.scores.end_run(NOW)
	assert_eq(made.advanced_minutes(), -1)
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_null(card.advanced_button)
	assert_null(card.offer_label)
	assert_null(card.offer_closed_label, "not even the quiet line")
	var text: String = _texts(card)
	assert_false(text.contains("Advanced"), "the word is nowhere on the card")


func test_the_card_with_the_offer_open_and_no_saved_run() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	now_s = NOW + 1000
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_eq(card.offer_label.text, "Advanced run: towers up to tier 6, the new towers and creatures, and harder waves. Open for 44 more minutes.")
	assert_eq(card.start_button.text, "Start the run")
	assert_eq(card.advanced_button.text, "Start an Advanced run")
	assert_null(card.offer_closed_label)
	var order: Array[Node] = card.column.get_children()
	assert_true(order.find(card.offer_label) < order.find(card.start_button), "the line is above the buttons")
	assert_true(order.find(card.start_button) < order.find(card.advanced_button))
	assert_true(card.advanced_button.custom_minimum_size.y >= Layout.MIN_TOUCH, "a touch target")


func test_the_card_says_one_more_minute_in_the_singular() -> void:
	assert_true(ScoreText.offer_line(1).ends_with("Open for 1 more minute."))
	assert_true(ScoreText.offer_line(2).ends_with("Open for 2 more minutes."))
	assert_true(ScoreText.offer_line(60).ends_with("Open for 60 more minutes."))


func test_the_card_with_the_offer_closed_has_one_quiet_line() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_null(card.advanced_button)
	assert_null(card.offer_label)
	assert_eq(card.offer_closed_label.text, "Clear 3 waves in a run, then start the next within an hour to play an Advanced run.")
	assert_eq(card.start_button.text, "Start the run")


func test_the_daily_card_never_shows_the_offer() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	made.open_mode()
	made.daily_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_null(card.advanced_button)
	assert_null(card.offer_label)
	assert_null(card.offer_closed_label)


func test_the_offer_holds_until_the_player_leaves_the_card() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	now_s = NOW + 3000
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	now_s = NOW + 9000
	assert_not_null(card.advanced_button, "the card checked once, when it opened")
	card.advanced_button.tapped.emit()
	assert_true(made.active_game().run.advanced, "and the tap starts the Advanced run")


func test_an_advanced_run_starts_through_the_r7_api() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	var screen: BattleScreen = _start_run(made, false, true)
	var run: RunSession = made.active_game().run
	assert_true(run.advanced)
	assert_false(run.daily)
	assert_eq(screen.battle.level.top_tier, 6, "tiers up to 6")
	assert_eq(screen.battle.gold, 450, "the Advanced starting gold")
	assert_false(screen.battle.relaxed)
	assert_eq(run.tier, clampi(made.progress.tier(made.game), 0, made.game.run.tiers.size()), "the player's tier")
	assert_true(_store().load_games(made.game)[0].run.advanced, "saved as Advanced")


func test_an_advanced_run_on_relaxed_has_the_relaxed_numbers() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	var normal_text: String = card.advanced_numbers_label.text
	assert_eq(normal_text, "Advanced, Normal: 20 lives and 450 gold.")
	card.relaxed_button.tapped.emit()
	assert_true(card.advanced_numbers_label.text.begins_with("Advanced, Relaxed: 40 lives and "))
	card.advanced_button.tapped.emit()
	assert_true(made.active_game().battle.relaxed)
	assert_true(made.active_game().run.advanced)
	assert_eq(made.battle_screen().battle.lives, 40)


func test_a_normal_start_stays_normal_beside_the_offer() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	var screen: BattleScreen = _start_run(made)
	assert_false(made.active_game().run.advanced)
	assert_eq(screen.battle.level.top_tier, 3)


func test_the_card_with_a_saved_run_offers_start_over_as_advanced() -> void:
	var made: App = _app()
	_advanced_on(made)
	var screen: BattleScreen = _start_run(made)
	screen.battle._waves_cleared = 4
	made.save_active()
	made._leave_to_front_door()
	made.scores.end_run(NOW)
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_not_null(card.resume_button, "Resume comes first")
	assert_eq(card.start_button.text, "Start over")
	assert_eq(card.advanced_button.text, "Start over as Advanced")
	card.advanced_button.tapped.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog, "it asks first")
	assert_eq(dialog.title_label.text, "Start a new Advanced run?")
	dialog.confirmed.emit()
	assert_true(made.active_game().run.advanced, "the new run is Advanced")
	assert_eq(made.scores.runs.size(), 1, "the saved run ended and counted")


func test_a_saved_advanced_run_resumes_whether_or_not_the_offer_is_open() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	_start_run(made, false, true)
	made.save_active()
	made._leave_to_front_door()
	now_s = NOW + 100000
	assert_eq(made.advanced_minutes(), 0, "the offer is closed now")
	made.open_mode()
	made.roguelite_requested.emit()
	var card: RunCard = made.current_screen() as RunCard
	assert_not_null(card.resume_button)
	assert_true(card.saved_label.text.begins_with("Your saved Advanced run is"), card.saved_label.text)
	card.resume_requested.emit()
	assert_true(made.current_screen() is BattleScreen)
	assert_true(made.active_game().run.advanced, "the same Advanced run")


func test_the_continue_card_names_an_advanced_run() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	_start_run(made, false, true)
	made.save_active()
	made._leave_to_front_door()
	made.open_mode()
	var mode: ModeScreen = made.current_screen() as ModeScreen
	assert_true(_texts(mode.continue_button).contains("Advanced run. Ready to start."), _texts(mode.continue_button))
	assert_false(_texts(mode.continue_button).contains("Roguelite run"))
	made.resume_game(made.saved_games[0])
	made.battle_screen().battle.waves_started = 3
	made.save_active()
	made._leave_to_front_door()
	made.open_mode()
	mode = made.current_screen() as ModeScreen
	assert_true(_texts(mode.continue_button).contains("Advanced run. Wave 4 of 18."), _texts(mode.continue_button))


func test_a_normal_run_still_says_roguelite_run_on_the_continue_card() -> void:
	var made: App = _app()
	_advanced_on(made)
	_start_run(made)
	made.save_active()
	made._leave_to_front_door()
	made.open_mode()
	assert_true(_texts((made.current_screen() as ModeScreen).continue_button).contains("Roguelite run. Ready to start."))


func test_an_advanced_run_ends_with_its_own_headings_and_board() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	_fill_runs(made, 10, 20, false)
	var win: RunEndPanel = _end_panel_after_a_win(made, 12, true)
	assert_eq(win.title_label.text, "Advanced run won")
	assert_eq(win.rank_label.text, "New best Advanced run.", "its own list, not the full list of normal runs")
	assert_eq(made.scores.runs_advanced.size(), 1)
	assert_eq(made.scores.runs.size(), 10, "the normal list is untouched")
	win.retry_button.tapped.emit()
	assert_true(made.active_game().run.advanced, "Play again repeats an Advanced run")
	_lose(made.battle_screen(), 5)
	var loss: RunEndPanel = made.top_modal() as RunEndPanel
	assert_eq(loss.title_label.text, "Advanced run lost")
	assert_eq(loss.rank_label.text, "Your 2nd best Advanced run.")
	assert_not_null(loss.relaxed_label, "a Normal loss still points to Relaxed")


func test_restart_on_an_advanced_run_starts_another_advanced_run_even_when_the_offer_closed() -> void:
	var made: App = _app()
	_advanced_on(made)
	made.scores.end_run(NOW)
	_start_run(made, true, true)
	now_s = NOW + 100000
	assert_eq(made.advanced_minutes(), 0)
	made._on_battle_restart()
	assert_true(made.active_game().run.advanced, "the new run is Advanced")
	assert_true(made.active_game().battle.relaxed, "on the same difficulty")


func test_an_advanced_run_is_refused_without_the_block_or_before_the_level() -> void:
	var made: App = _app()
	made.game.run.advanced = {}
	made.start_run(false, true)
	assert_null(made.battle_screen(), "no block, no Advanced run")
	_advanced_on(made)
	made.game.run.advanced["level"] = &"r1_l5"
	made.start_run(false, true)
	assert_null(made.battle_screen(), "level not cleared")
	assert_false(made.damaged, "and it is no damaged game")


# A scores file that cannot be written.

func test_a_failed_scores_write_never_blocks_a_won_level() -> void:
	var made: App = _app()
	var failing: FailingStore = FailingStore.new(Fx.dir(TAG))
	made.store = failing
	var screen: BattleScreen = _start(made)
	_win(screen, 18, 300)
	var panel: EndPanel = made.top_modal() as EndPanel
	assert_not_null(panel, "the end panel shows")
	assert_eq(panel.best_label.text, "New best.")
	assert_true(failing.scores_calls >= 1, "a write was tried")
	assert_eq(made.scores.best(&"r1_l1", false), 18 * _life_value(made) + 300, "the score is kept in memory")
	assert_true(made.progress.levels.has(&"r1_l1"), "the stars were written as always")
	panel.retry_button.tapped.emit()
	assert_true(made.current_screen() is BattleScreen, "and play goes on")
	_win(made.battle_screen(), 18, 500)
	assert_eq((made.top_modal() as EndPanel).best_label.text, "New best: 200 more than before.")


func test_a_failed_scores_write_never_blocks_a_run_or_the_daily() -> void:
	var made: App = _app()
	_advanced_on(made)
	var failing: FailingStore = FailingStore.new(Fx.dir(TAG))
	made.store = failing
	var screen: BattleScreen = _start_run(made)
	_lose(screen, 4)
	var panel: RunEndPanel = made.top_modal() as RunEndPanel
	assert_not_null(panel)
	assert_eq(panel.rank_label.text, "New best run.")
	assert_eq(made.scores.last_run_end, NOW, "the clock is kept in memory")
	panel.menu_button.tapped.emit()
	made.daily_requested.emit()
	(made.current_screen() as RunCard).start_button.tapped.emit()
	_lose(made.battle_screen(), 2)
	assert_not_null(made.top_modal() as RunEndPanel, "the daily ends too")
	assert_true(failing.scores_calls >= 2)


func test_the_scores_screen_still_reads_what_the_app_recorded() -> void:
	var made: App = _app()
	_win(_start(made), 18, 300)
	var best: int = made.scores.best(&"r1_l1", false)
	(made.top_modal() as EndPanel).levels_button.tapped.emit()
	made._leave_to_front_door()
	made.open_scores()
	var screen: ScoreScreen = made.current_screen() as ScoreScreen
	assert_not_null(screen)
	assert_true(_texts(screen).contains("Best: %s" % ScoreScreen.commas(best)))
