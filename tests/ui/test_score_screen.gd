# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The scoreboards (U13): each tab's rows match a fixture Scores, the sort orders, the empty
## states, the Advanced list hidden until it is open, totals that leave Twists out, the tab bar,
## the Scores button and Back. The fixtures are built here in code, never read from a save file,
## and the App tests use a throwaway folder under user://. No running scene tree: real_tree_u13.gd
## checks layout, touch and scrolling on the real nodes.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "scores"

var spare: Array[Node] = []
var apps: Array[App] = []


func before_each() -> void:
	apps.clear()
	Fx.wipe(TAG)


func after_each() -> void:
	for node: Node in spare:
		node.free()
	spare.clear()
	for made: App in apps:
		made.free()
	Fx.wipe(TAG)


func _game() -> GameData:
	return Fx.BattleFixtures.game()


func _screen(progress: Progress, scores: Scores, runs_open: bool = true, advanced: bool = false, maps: Array[CustomMap] = [], streak: int = 0) -> ScoreScreen:
	var screen: ScoreScreen = ScoreScreen.new()
	spare.append(screen)
	screen.populate(_game(), progress, scores, runs_open, advanced, maps, streak)
	return screen


func _texts(screen: ScoreScreen) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in screen.column.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


func _won(lives: int) -> Dictionary:
	return {"won": true, "waves": RunCard.WAVES, "lives": lives}


func _lost(waves: int) -> Dictionary:
	return {"won": false, "waves": waves, "lives": 0}


## Region 1 cleared with 14 stars and every other region untouched. Bests: 1-1 1,633, 1-2 900,
## 1-4 12,450, 1-5 0 (a real score), and 1-3 and 1-6 none.
func _progress() -> Progress:
	var progress: Progress = Progress.new()
	var bits: Array[int] = [7, 3, 1, 5, 7, 7]
	var list: Array[StringName] = _game().campaign[0]["levels"]
	for i: int in list.size():
		progress.record_level(list[i], bits[i])
	return progress


func _campaign_scores() -> Scores:
	var scores: Scores = Scores.new()
	var list: Array[StringName] = _game().campaign[0]["levels"]
	scores.record_level(list[0], false, 1633)
	scores.record_level(list[1], false, 900)
	scores.record_level(list[3], false, 12450)
	scores.record_level(list[4], false, 0)
	return scores


func _twist_level() -> StringName:
	var list: Array[StringName] = _game().campaign[0]["levels"]
	for id: StringName in list:
		if not _game().levels[id].twist_name.is_empty():
			return id
	return &""


func _stars_of_game() -> int:
	var count: int = 0
	for region: Dictionary in _game().campaign:
		count += 3 * (region["levels"] as Array).size()
	return count


# Strings.

func test_numbers_of_a_thousand_and_more_use_commas() -> void:
	assert_eq(ScoreScreen.commas(0), "0")
	assert_eq(ScoreScreen.commas(999), "999")
	assert_eq(ScoreScreen.commas(1000), "1,000")
	assert_eq(ScoreScreen.commas(45210), "45,210")
	assert_eq(ScoreScreen.commas(1234567), "1,234,567")
	assert_eq(ScoreScreen.commas(99999999), "99,999,999")


func test_the_strings_are_the_design_files_strings() -> void:
	assert_eq(ScoreScreen.NOTE, "Your best results on this phone.")
	assert_eq(ScoreScreen.EMPTY, "No scores yet.")
	assert_eq(ScoreScreen.total_text(45210, 96, 288), "Total: 45,210. Stars: 96 of 288.")
	assert_eq(ScoreScreen.region_heading(3, "Willow Fen"), "Region 3: Willow Fen")
	assert_eq(ScoreScreen.region_text(14520, 16, 18), "Score: 14,520. Stars: 16 of 18.")
	assert_eq(ScoreScreen.stars_text(2), "2 of 3 stars")
	assert_eq(ScoreScreen.best_text(4500), "Best: 4,500")
	assert_eq(ScoreScreen.best_text(-1), "No score yet")
	assert_eq(ScoreScreen.best_text(0), "Best: 0")
	assert_eq(ScoreScreen.run_text(1, _won(14)), "1. Won with 14 lives left.")
	assert_eq(ScoreScreen.run_text(4, _lost(9)), "4. Lost with 9 of %d waves cleared." % RunCard.WAVES)
	assert_eq(ScoreScreen.run_detail({"relaxed": false, "day": "2026-12-02"}), "Normal, 2026-12-02")
	assert_eq(ScoreScreen.run_detail({"relaxed": true, "day": "2026-12-02"}), "Relaxed, 2026-12-02")
	assert_eq(ScoreScreen.run_detail({"relaxed": false, "day": ""}), "Normal")
	assert_eq(ScoreScreen.day_text({"day": "2026-12-02", "won": true, "waves": 18, "lives": 14}), "2026-12-02: Won with 14 lives left.")
	assert_eq(ScoreScreen.day_text({"day": "2026-12-01", "won": false, "waves": 9, "lives": 0}), "2026-12-01: Lost with 9 of %d waves cleared." % RunCard.WAVES)


# Campaign.

func test_the_campaign_board_lists_the_opened_levels_in_campaign_order() -> void:
	var game: GameData = _game()
	var screen: ScoreScreen = _screen(_progress(), _campaign_scores())
	var list: Array[StringName] = game.campaign[0]["levels"]
	var want: PackedStringArray = PackedStringArray([
		"Total: 14,983. Stars: 14 of %d." % _stars_of_game(),
		"Region 1: %s" % game.campaign[0]["name"],
		"Score: 14,983. Stars: 14 of 18.",
	])
	var bests: Array[String] = ["Best: 1,633", "Best: 900", "No score yet", "Best: 12,450", "Best: 0", "No score yet"]
	var stars: Array[int] = [3, 2, 1, 2, 3, 3]
	var full: Array[int] = [0, 4, 5]    # the levels with all three stars, so their Twists are open
	for i: int in list.size():
		want.append(CampaignText.title(game, list[i]))
		want.append("%d of 3 stars" % stars[i])
		want.append(bests[i])
		if full.has(i) and not game.levels[list[i]].twist_name.is_empty():
			want.append("Twist: %s" % game.levels[list[i]].twist_name)
			want.append("No score yet")
	# Later regions that the progress opened follow, then nothing else. Region 1 is all that
	# the fixture opens at 14 stars unless rules.json lets 2 in; list what the progress opens.
	var progress: Progress = _progress()
	for index: int in range(1, game.campaign.size()):
		assert_eq(progress.region_open(game, index), screen_has_region(screen, index), "region %d" % (index + 1))
	var got: PackedStringArray = _texts(screen)
	for i: int in want.size():
		assert_eq(got[i] if i < got.size() else "<missing>", want[i], "row %d" % i)


func screen_has_region(screen: ScoreScreen, index: int) -> bool:
	var heading: String = ScoreScreen.region_heading(index + 1, str(_game().campaign[index]["name"]))
	return _texts(screen).has(heading)


func test_a_level_that_is_not_open_has_no_row_and_a_region_that_is_not_open_has_no_block() -> void:
	var game: GameData = _game()
	var progress: Progress = Progress.new()
	progress.record_level(game.campaign[0]["levels"][0], 1)
	var screen: ScoreScreen = _screen(progress, Scores.new())
	var got: PackedStringArray = _texts(screen)
	assert_true(got.has(CampaignText.title(game, game.campaign[0]["levels"][0])))
	assert_true(got.has(CampaignText.title(game, game.campaign[0]["levels"][1])), "the next level is open")
	assert_false(got.has(CampaignText.title(game, game.campaign[0]["levels"][2])), "the one after is not")
	assert_false(got.has(ScoreScreen.region_heading(2, str(game.campaign[1]["name"]))))


func test_the_campaign_total_leaves_twists_out() -> void:
	var game: GameData = _game()
	var scores: Scores = _campaign_scores()
	var plain: PackedStringArray = _texts(_screen(_progress(), scores))
	var twist_id: StringName = _twist_level()
	assert_false(twist_id.is_empty(), "region 1 has a Twist level")
	scores.record_level(twist_id, true, 3960)
	scores.record_level(game.campaign[7]["levels"][0], true, 5000)
	var screen: ScoreScreen = _screen(_progress(), scores)
	var got: PackedStringArray = _texts(screen)
	assert_eq(got[0], plain[0], "the total did not move")
	assert_eq(got[0], "Total: 14,983. Stars: 14 of %d." % _stars_of_game())
	assert_eq(got[2], "Score: 14,983. Stars: 14 of 18.", "nor did the region's score")
	assert_true(got.has("Twist: %s" % game.levels[twist_id].twist_name))
	assert_true(got.has("Best: 3,960"), "the Twist's own best is listed")
	assert_false(got.has("Best: 5,000"), "a Twist of a level that is not open has no row")


func test_a_twist_row_needs_the_level_s_three_stars() -> void:
	var progress: Progress = _progress()
	for id: StringName in _game().campaign[0]["levels"]:
		progress.levels[id] = 3
	var got: PackedStringArray = _texts(_screen(progress, _campaign_scores()))
	for text: String in got:
		assert_false(text.begins_with("Twist:"), "no Twist row without three stars")


func test_the_total_counts_a_level_of_a_region_that_is_not_open() -> void:
	var game: GameData = _game()
	var scores: Scores = _campaign_scores()
	scores.record_level(game.campaign[2]["levels"][0], false, 500)
	var got: PackedStringArray = _texts(_screen(_progress(), scores))
	assert_eq(got[0], "Total: 15,483. Stars: 14 of %d." % _stars_of_game())


func test_an_empty_campaign_board_says_no_scores_yet() -> void:
	var game: GameData = _game()
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new())
	var got: PackedStringArray = _texts(screen)
	assert_eq(got[0], "Total: 0. Stars: 0 of %d." % _stars_of_game())
	assert_eq(got[1], ScoreScreen.EMPTY)
	assert_true(got.has("Region 1: %s" % game.campaign[0]["name"]))
	assert_true(got.has("Score: 0. Stars: 0 of 18."))
	assert_true(got.has("No score yet"), "the open level says so")


# Roguelite.

func _runs_scores() -> Scores:
	var scores: Scores = Scores.new()
	# Added out of order: the screen shows what Scores ranks.
	scores.record_run(_lost(9), false, false, "2026-11-30")
	scores.record_run(_won(12), false, false, "2026-12-01")
	scores.record_run(_won(20), true, false, "2026-12-01")
	scores.record_run(_won(14), false, false, "2026-12-02")
	scores.record_run(_lost(12), false, false, "2026-12-02")
	return scores


func test_the_roguelite_board_lists_the_runs_best_first() -> void:
	var screen: ScoreScreen = _screen(Progress.new(), _runs_scores())
	screen.show_tab(ScoreScreen.ROGUELITE)
	var waves: int = RunCard.WAVES
	var want: PackedStringArray = PackedStringArray([
		"Runs",
		"1. Won with 14 lives left.", "Normal, 2026-12-02",
		"2. Won with 12 lives left.", "Normal, 2026-12-01",
		"3. Won with 20 lives left.", "Relaxed, 2026-12-01",
		"4. Lost with 12 of %d waves cleared." % waves, "Normal, 2026-12-02",
		"5. Lost with 9 of %d waves cleared." % waves, "Normal, 2026-11-30",
	])
	assert_eq(_texts(screen), want)


func test_relaxed_lives_count_half_in_the_order() -> void:
	var scores: Scores = Scores.new()
	scores.record_run(_won(20), true, false, "2026-12-01")
	scores.record_run(_won(11), false, false, "2026-12-01")
	var screen: ScoreScreen = _screen(Progress.new(), scores)
	screen.show_tab(ScoreScreen.ROGUELITE)
	var got: PackedStringArray = _texts(screen)
	assert_eq(got[1], "1. Won with 11 lives left.", "11 beats Relaxed 20, which counts 10")
	assert_eq(got[3], "2. Won with 20 lives left.")


func test_a_tie_keeps_the_earlier_run_above() -> void:
	var scores: Scores = Scores.new()
	scores.record_run(_won(10), false, false, "2026-12-01")
	scores.record_run(_won(10), false, false, "2026-12-02")
	var screen: ScoreScreen = _screen(Progress.new(), scores)
	screen.show_tab(ScoreScreen.ROGUELITE)
	var got: PackedStringArray = _texts(screen)
	assert_eq(got[2], "Normal, 2026-12-01")
	assert_eq(got[4], "Normal, 2026-12-02")


func test_only_ten_runs_show() -> void:
	var scores: Scores = Scores.new()
	for n: int in 14:
		scores.record_run(_won(n + 1), false, false, "2026-12-01")
	var screen: ScoreScreen = _screen(Progress.new(), scores)
	screen.show_tab(ScoreScreen.ROGUELITE)
	var got: PackedStringArray = _texts(screen)
	assert_eq(got.size(), 1 + 2 * 10)
	assert_eq(got[1], "1. Won with 14 lives left.")
	assert_eq(got[19], "10. Won with 5 lives left.")


func test_the_advanced_list_is_hidden_until_it_is_open() -> void:
	var scores: Scores = _runs_scores()
	scores.record_run(_won(8), false, true, "2026-12-03")
	scores.record_run(_lost(15), true, true, "2026-12-03")
	var closed: ScoreScreen = _screen(Progress.new(), scores, true, false)
	closed.show_tab(ScoreScreen.ROGUELITE)
	assert_false(_texts(closed).has("Advanced runs"))
	assert_false(_texts(closed).has("1. Won with 8 lives left."), "its rows stay out too")
	var open: ScoreScreen = _screen(Progress.new(), scores, true, true)
	open.show_tab(ScoreScreen.ROGUELITE)
	var got: PackedStringArray = _texts(open)
	var at: int = got.find("Advanced runs")
	assert_true(at > 0, "the Advanced list shows")
	assert_eq(got[at + 1], "1. Won with 8 lives left.")
	assert_eq(got[at + 2], "Normal, 2026-12-03")
	assert_eq(got[at + 3], "2. Lost with 15 of %d waves cleared." % RunCard.WAVES)
	assert_eq(got[at + 4], "Relaxed, 2026-12-03")


func test_an_empty_run_list_says_no_scores_yet() -> void:
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new(), true, true)
	screen.show_tab(ScoreScreen.ROGUELITE)
	assert_eq(_texts(screen), PackedStringArray(["Runs", "No scores yet.", "Advanced runs", "No scores yet."]))


func test_advanced_runs_exist_once_the_level_that_opens_them_is_cleared() -> void:
	var game: GameData = _game()
	var kept: Dictionary = game.run.advanced
	var progress: Progress = Progress.new()
	game.run.advanced = {}
	progress.record_level(&"r1_l1", 1)
	assert_false(ScoreScreen.advanced_cleared(game, progress), "no Advanced block: never")
	game.run.advanced = {"level": &"r1_l1"}
	assert_true(ScoreScreen.advanced_cleared(game, progress))
	assert_false(ScoreScreen.advanced_cleared(game, Progress.new()), "not cleared")
	assert_false(ScoreScreen.advanced_cleared(null, progress))
	game.run.advanced = kept


# Daily.

func test_the_daily_board_has_the_streak_then_the_days_newest_first() -> void:
	var scores: Scores = Scores.new()
	scores.record_day("2026-12-01", _lost(9))
	scores.record_day("2026-12-02", _won(14))
	scores.record_day("2026-11-29", _won(3))
	var screen: ScoreScreen = _screen(Progress.new(), scores, true, false, [] as Array[CustomMap], 3)
	screen.show_tab(ScoreScreen.DAILY)
	assert_eq(_texts(screen), PackedStringArray([
		"Streak: 3 days",
		"2026-12-02: Won with 14 lives left.",
		"2026-12-01: Lost with 9 of %d waves cleared." % RunCard.WAVES,
		"2026-11-29: Won with 3 lives left.",
	]))


func test_the_daily_board_keeps_the_last_30_days() -> void:
	var scores: Scores = Scores.new()
	for n: int in 35:
		var month: int = 10 if n < 31 else 11
		var day: int = n + 1 if n < 31 else n - 30
		scores.record_day("2026-%02d-%02d" % [month, day], _won(5))
	var screen: ScoreScreen = _screen(Progress.new(), scores)
	screen.show_tab(ScoreScreen.DAILY)
	var got: PackedStringArray = _texts(screen)
	assert_eq(got.size(), 31, "the streak line and 30 days")
	assert_eq(got[0], "No streak yet.")
	assert_eq(got[1], "2026-11-04: Won with 5 lives left.")
	assert_eq(got[30], "2026-10-06: Won with 5 lives left.")


func test_the_daily_board_with_no_days_says_so() -> void:
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new(), true, false, [] as Array[CustomMap], 1)
	screen.show_tab(ScoreScreen.DAILY)
	assert_eq(_texts(screen), PackedStringArray(["Streak: 1 day", "No scores yet."]))


# My maps.

func _map(map_name: String, best: int) -> CustomMap:
	var map: CustomMap = CustomMap.new()
	map.name = map_name
	map.best = best
	return map


func test_the_my_maps_board_follows_the_map_list_order() -> void:
	var maps: Array[CustomMap] = [_map("zig", 4500), _map("Apple", -1), _map("bridge", 12000)]
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new(), true, false, maps)
	screen.show_tab(ScoreScreen.MAPS)
	assert_eq(_texts(screen), PackedStringArray(["Apple", "No score yet", "bridge", "Best: 12,000", "zig", "Best: 4,500"]))
	for text: String in _texts(screen):
		assert_false(text.begins_with("Total"), "no total")


func test_the_my_maps_board_with_no_maps_says_no_scores_yet() -> void:
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new())
	screen.show_tab(ScoreScreen.MAPS)
	assert_eq(_texts(screen), PackedStringArray(["No scores yet."]))


# Tabs.

func test_before_the_roguelite_opens_only_the_campaign_board_shows() -> void:
	var screen: ScoreScreen = _screen(_progress(), _campaign_scores(), false)
	assert_eq(screen.available_tabs(), [ScoreScreen.CAMPAIGN] as Array[StringName])
	assert_false(screen.tab_bar.visible, "one board needs no tabs")
	screen.show_tab(ScoreScreen.DAILY)
	assert_eq(screen.tab, ScoreScreen.CAMPAIGN, "a tab that is not open shows the campaign")
	assert_eq(screen.note_label.text, "Your best results on this phone.")


func test_with_the_roguelite_open_there_are_four_tabs_and_a_tap_switches() -> void:
	var screen: ScoreScreen = _screen(_progress(), _runs_scores())
	assert_true(screen.tab_bar.visible)
	var expected: Array[StringName] = [ScoreScreen.CAMPAIGN, ScoreScreen.ROGUELITE, ScoreScreen.DAILY, ScoreScreen.MAPS]
	assert_eq(screen.available_tabs(), expected)
	assert_eq(screen.tab_buttons.size(), 4)
	assert_eq(screen.tab_buttons[ScoreScreen.CAMPAIGN].text, "Campaign")
	assert_eq(screen.tab_buttons[ScoreScreen.ROGUELITE].text, "Roguelite")
	assert_eq(screen.tab_buttons[ScoreScreen.DAILY].text, "Daily")
	assert_eq(screen.tab_buttons[ScoreScreen.MAPS].text, "My maps")
	assert_eq(screen.tab, ScoreScreen.CAMPAIGN, "it opens on the campaign")
	var seen: Array[StringName] = []
	screen.tab_changed.connect(func(id: StringName) -> void: seen.append(id))
	screen.tab_buttons[ScoreScreen.ROGUELITE].tapped.emit()
	assert_eq(screen.tab, ScoreScreen.ROGUELITE)
	assert_eq(_texts(screen)[0], "Runs")
	screen.tab_buttons[ScoreScreen.ROGUELITE].tapped.emit()
	assert_eq(seen, [ScoreScreen.ROGUELITE] as Array[StringName], "a tap on the open tab changes nothing")


func test_the_open_tab_has_a_check_mark_as_well_as_the_honey_look() -> void:
	var screen: ScoreScreen = _screen(_progress(), _runs_scores())
	screen.show_tab(ScoreScreen.DAILY)
	for id: StringName in screen.tab_buttons:
		var button: TapButton = screen.tab_buttons[id]
		assert_eq(button.icon != null, id == ScoreScreen.DAILY, "%s: the check mark is on the open tab only" % id)
		assert_eq(button.theme_type_variation == &"PrimaryButton", id == ScoreScreen.DAILY)
		assert_true(button.custom_minimum_size.y >= Layout.MIN_TOUCH, "%s is at least 48 dp" % id)


func test_the_screen_is_titled_scores_and_has_a_back_arrow() -> void:
	var screen: ScoreScreen = _screen(Progress.new(), Scores.new())
	assert_eq(screen.title_label.text, "Scores")
	assert_true(screen.back_button.custom_minimum_size.x >= Layout.MIN_TOUCH)
	var went: Array[int] = [0]
	screen.back_requested.connect(func() -> void: went[0] += 1)
	screen.back_button.tapped.emit()
	assert_eq(went[0], 1)


func test_text_and_numbers_read_on_their_panel() -> void:
	assert_true(Palette.contrast(Palette.TEXT_LIGHT, Palette.PANEL) >= 4.5)
	assert_true(Palette.contrast(Palette.TEXT_SOFT, Palette.PANEL) >= 4.5)
	assert_true(Palette.contrast(Palette.HONEY, Palette.PANEL) >= 4.5, "the best score's honey on the panel")


# The Play screen and Back.

func test_the_scores_button_is_the_last_button_on_the_play_screen() -> void:
	var mode: ModeScreen = ModeScreen.new()
	spare.append(mode)
	assert_eq(mode.scores_button.text, "Scores")
	assert_eq(mode.column.get_child(mode.column.get_child_count() - 1), mode.scores_button)
	mode.set_runs(true, 12, 12)
	assert_eq(mode.column.get_child(mode.column.get_child_count() - 1), mode.scores_button, "still last after the modes change")
	assert_true(mode.scores_button.custom_minimum_size.y >= Layout.MIN_TOUCH)
	var taps: Array[int] = [0]
	mode.scores_pressed.connect(func() -> void: taps[0] += 1)
	mode.scores_button.tapped.emit()
	assert_eq(taps[0], 1)


func _app(run: bool = false) -> App:
	var made: App = Fx.run_app(TAG) if run else Fx.app(TAG)
	apps.append(made)
	return made


func test_scores_opens_from_the_play_screen_and_back_returns_to_it() -> void:
	var made: App = _app()
	made.open_mode()
	var mode: ModeScreen = made.current_screen() as ModeScreen
	assert_not_null(mode)
	mode.scores_button.tapped.emit()
	assert_true(made.current_screen() is ScoreScreen)
	assert_eq(made.screen_count(), 3)
	(made.current_screen() as ScoreScreen).back_button.tapped.emit()
	assert_true(made.current_screen() is ModeScreen, "the arrow goes back to the Play screen")
	assert_true(made.current_screen().visible)
	(made.current_screen() as ModeScreen).scores_button.tapped.emit()
	assert_eq(made.handle_back(), &"page", "the phone's back does the same")
	assert_true(made.current_screen() is ModeScreen)


func test_the_app_fills_the_boards_from_its_scores_and_writes_nothing() -> void:
	var made: App = _app(true)
	assert_true(made.runs_open, "the run app has its 12 stars")
	made.scores.record_level(&"r1_l1", false, 1633)
	made.scores.record_run(_won(14), false, false, "2026-12-02")
	made.scores.record_day("2026-12-02", _won(14))
	made.open_mode()
	(made.current_screen() as ModeScreen).scores_button.tapped.emit()
	var screen: ScoreScreen = made.current_screen() as ScoreScreen
	assert_eq(screen.available_tabs().size(), 4)
	assert_true(_texts(screen).has("Best: 1,633"))
	screen.show_tab(ScoreScreen.ROGUELITE)
	assert_true(_texts(screen).has("1. Won with 14 lives left."))
	assert_false(_texts(screen).has("Advanced runs"), "the real data has no Advanced block yet, or 9-6 is not cleared")
	screen.show_tab(ScoreScreen.DAILY)
	assert_true(_texts(screen).has("2026-12-02: Won with 14 lives left."))
	assert_false(FileAccess.file_exists(Fx.dir(TAG) + "scores.json"), "opening the board writes nothing")
	var wrote: PackedStringArray = DirAccess.get_files_at(Fx.dir(TAG)) if DirAccess.dir_exists_absolute(Fx.dir(TAG)) else PackedStringArray()
	assert_false(wrote.has("scores.json"))


func test_a_new_player_sees_only_the_campaign_board() -> void:
	var made: App = _app()
	made.open_scores()
	var screen: ScoreScreen = made.current_screen() as ScoreScreen
	assert_eq(screen.available_tabs().size(), 1)
	assert_eq(_texts(screen)[1], "No scores yet.")
