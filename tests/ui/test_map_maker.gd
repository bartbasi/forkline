# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The map maker's first half (U14a, docs/ARCHITECTURE.md 15.9, CUSTOM_MAPS.md 1, 6 and 8): the Map maker
## button, the My maps list and its sort order, the map card, Delete and its question, Copy a level and
## Copy, playing a custom map, resuming it, the Continue card, a crafted custom saved game, the end panel,
## and the best that is recorded only while the stored map still has the content that was played. Every
## App test uses its own folder under user://tests/ui/work_<pid>/ (flow_fixtures.gd), never the project's
## own files. No running scene tree: tests/ui/real_tree_u14a.gd checks layout and touch.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const TAG: String = "mapmaker"
const DAY: Dictionary = {"year": 2026, "month": 12, "day": 3}

var apps: Array[App] = []
var spare: Array[Node] = []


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


## An App with 12 stars (levels 1-1 to 1-4 cleared) and every tower and creature seen.
func _app(fresh: bool = true) -> App:
	var made: App = Fx.run_app(TAG, fresh, DAY)
	apps.append(made)
	return made


func _drop(made: App) -> void:
	apps.erase(made)
	made.free()


func _store() -> SaveStore:
	return SaveStore.new(Fx.dir(TAG))


## A map copied from a cleared level, saved in the App's store. `wave_count` keeps that many waves.
func _make(made: App, level_id: StringName, map_name: String, wave_count: int = 0) -> CustomMap:
	var map: CustomMap = CustomMap.from_level(_game().levels[level_id], map_name)
	assert_not_null(map, "%s can be copied" % level_id)
	if wave_count > 0:
		map.waves = map.waves.slice(0, wave_count)
	assert_true(made.store.save_map(map), "the map is written")
	return map


## One wave of one Scamp: a battle that is won as soon as the creature is out of the way.
func _tiny(made: App, level_id: StringName, map_name: String) -> CustomMap:
	var map: CustomMap = CustomMap.from_level(_game().levels[level_id], map_name)
	map.waves = [{"strength": 100, "groups": [{"enemy": &"scamp", "count": 1, "entrance": 1, "at_ms": 0, "every_ms": 1000}] as Array[Dictionary]}]
	assert_true(made.store.save_map(map))
	return map


func _text_of(root: Node) -> String:
	var words: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		words.append((node as Label).text)
	return " ".join(words)


func _press(root: Node, text: String) -> void:
	for node: Node in root.find_children("*", "TapButton", true, false):
		if (node as TapButton).text == text:
			(node as TapButton).tapped.emit()
			return
	fail("no button '%s'" % text)


func _maps_screen(made: App) -> MapsScreen:
	made.open_mode()
	(made.current_screen() as ModeScreen).maps_pressed.emit()
	return made.current_screen() as MapsScreen


## The battle's win: the last wave is on and nothing is running.
func _win(screen: BattleScreen) -> void:
	var b: Battle = screen.battle
	b.waves_started = b.wave_count()
	b.running.clear()
	b.phase = Battle.Phase.WAVE
	screen.frame(0.05)
	assert_eq(b.phase, Battle.Phase.WON, "the map is won")


func _lose(screen: BattleScreen) -> void:
	screen.battle.lives = 1
	screen.hud.call_button.tapped.emit()
	var guard: int = 0
	while screen.battle.phase != Battle.Phase.LOST and guard < 20000:
		screen.frame(0.05)
		guard += 1
	assert_eq(screen.battle.phase, Battle.Phase.LOST, "the map is lost")


func _end_panel(made: App) -> MapEndPanel:
	var panel: MapEndPanel = made.top_modal() as MapEndPanel
	assert_not_null(panel, "the end panel is up")
	return panel


# The button on the Play screen.

func test_the_map_maker_button_sits_above_scores_and_opens_with_the_roguelite() -> void:
	var mode: ModeScreen = ModeScreen.new()
	spare.append(mode)
	mode.set_runs(false, 3, 12)
	assert_eq(mode.maps_button.disabled, true, "locked before 12 stars")
	assert_true(_text_of(mode.maps_button).contains("Locked. Needs 12 stars, you have 3."), _text_of(mode.maps_button))
	mode.set_runs(true, 12, 12)
	assert_false(mode.maps_button.disabled, "open with the roguelite")
	var text: String = _text_of(mode.maps_button)
	assert_true(text.contains("Map maker") and text.contains("Make your own maps, then play them."), text)
	var kids: Array[Node] = mode.column.get_children()
	assert_eq(kids[kids.size() - 1], mode.scores_button, "Scores stays last")
	assert_eq(kids[kids.size() - 2], mode.maps_button, "Map maker is just above it")
	assert_true(mode.maps_button.custom_minimum_size.y >= Layout.MIN_TOUCH)
	var tapped: Array[bool] = [false]
	mode.maps_pressed.connect(func() -> void: tapped[0] = true)
	mode.maps_button.tapped.emit()
	assert_true(tapped[0])


func test_the_app_opens_my_maps_only_once_the_roguelite_is_open() -> void:
	var closed: App = Fx.app(TAG)
	apps.append(closed)
	closed.open_maps()
	assert_false(closed.current_screen() is MapsScreen, "closed below 12 stars")
	var made: App = _app()
	var screen: MapsScreen = _maps_screen(made)
	assert_not_null(screen)
	assert_eq(screen.title_label.text, "My maps")


# The list.

func test_the_list_sorts_by_name_ignoring_case_then_by_id() -> void:
	var made: App = _app()
	_make(made, &"r1_l1", "zebra")
	_make(made, &"r1_l2", "Apple")
	_make(made, &"r1_l3", "apple")
	_make(made, &"r1_l4", "Mango")
	var screen: MapsScreen = _maps_screen(made)
	var names: Array[String] = []
	for map: CustomMap in screen.listed:
		names.append(map.name)
	assert_eq(names, ["Apple", "apple", "Mango", "zebra"] as Array[String], "A to Z, ignoring case, ties by id")
	var ids: Array[StringName] = []
	var rows: Array = screen.rows.values()
	for map: CustomMap in screen.listed:
		ids.append(map.id)
	assert_eq(screen.rows.keys(), ids, "the rows follow the same order")
	# The board uses the very same order.
	var board: Array[CustomMap] = ScoreScreen.maps_in_order(screen.listed.duplicate())
	for i: int in board.size():
		assert_eq(board[i].id, screen.listed[i].id)
	assert_eq(rows.size(), 4)


func test_the_sort_puts_map_10_after_map_9_when_names_tie() -> void:
	var low: CustomMap = CustomMap.new()
	low.id = &"map_9"
	low.name = "Same"
	var high: CustomMap = CustomMap.new()
	high.id = &"map_10"
	high.name = "SAME"
	var out: Array[CustomMap] = ScoreScreen.maps_in_order([high, low] as Array[CustomMap])
	assert_eq(out[0].id, &"map_9")
	assert_eq(out[1].id, &"map_10")


func test_a_row_says_its_size_its_best_and_whether_it_can_be_played() -> void:
	var made: App = _app()
	var good: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	good.best = 4500
	made.store.save_map(good)
	var blank: CustomMap = CustomMap.new_map("Blank", CustomMap.unlocked(_game(), made.progress))
	assert_true(made.store.save_map(blank))
	var fresh: CustomMap = _make(made, &"r1_l2", "Fresh")
	var screen: MapsScreen = _maps_screen(made)
	assert_eq(screen.count_label.text, "Maps: 3 of 50.")
	var level: LevelData = _game().levels[&"r1_l1"]
	assert_eq(_text_of(screen.rows[good.id]), "Twin Forks %d rows. %d waves. Best: 4,500" % [level.rows, level.waves.size()])
	assert_true(_text_of(screen.rows[fresh.id]).ends_with("No score yet"), _text_of(screen.rows[fresh.id]))
	assert_eq(_text_of(screen.rows[blank.id]), "Blank 11 rows. 1 wave. Not ready to play", "a plain plural: 1 wave")
	assert_false(screen.empty_label.visible)
	for row: TapButton in screen.rows.values():
		assert_true(row.custom_minimum_size.y >= Layout.MIN_TOUCH)
		assert_false(row.accessibility_name.is_empty(), "the screen reader gets the row's words")


func test_an_empty_list_says_how_to_begin_and_the_count_is_zero() -> void:
	var made: App = _app()
	var screen: MapsScreen = _maps_screen(made)
	assert_eq(screen.count_label.text, "Maps: 0 of 50.")
	assert_true(screen.empty_label.visible)
	assert_eq(screen.empty_label.text, "No maps yet. Tap New map to make one, or copy a level you have cleared.")


func test_the_row_of_the_saved_game_shows_where_it_is() -> void:
	var made: App = _app()
	var a: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	_make(made, &"r1_l2", "Other")
	made.start_map(a.id)
	made.battle_screen().left.emit()
	var screen: MapsScreen = _maps_screen(made)
	assert_true(_text_of(screen.rows[a.id]).contains("Saved game: ready to start."), _text_of(screen.rows[a.id]))
	assert_false(_text_of(screen.rows[&"map_2"]).contains("Saved game"), "only the map with the saved game")
	made.close_all_modals()


func test_a_full_list_refuses_new_map_and_copy_a_level_and_says_why() -> void:
	var made: App = _app()
	var screen: MapsScreen = _maps_screen(made)
	var maps: Array[CustomMap] = []
	for n: int in CustomMap.MAX_MAPS:
		var map: CustomMap = CustomMap.from_level(_game().levels[&"r1_l1"], "Map %d" % (n + 1))
		map.id = StringName("map_%d" % (n + 1))
		maps.append(map)
	screen.populate(_game(), made.progress, maps, null)
	assert_true(screen.is_full())
	var asked: Array[int] = [0]
	screen.new_requested.connect(func() -> void: asked[0] += 1)
	screen.copy_level_requested.connect(func() -> void: asked[0] += 1)
	screen.new_button.tapped.emit()
	assert_eq(screen.note_label.text, MapText.FULL)
	assert_eq(screen.note_label.text, "There is no room for another map. Delete one to make another.")
	screen.say("")
	screen.copy_button.tapped.emit()
	assert_true(screen.note_label.visible)
	assert_eq(asked[0], 0, "nothing was asked for")
	assert_eq(screen.count_label.text, "Maps: 50 of 50.")


# The map card.

func test_the_map_card_says_what_the_design_says() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	map.best = 12345
	made.store.save_map(map)
	_maps_screen(made)
	made.open_map_card(map.id)
	var card: MapCard = made.current_screen() as MapCard
	assert_not_null(card)
	var level: LevelData = _game().levels[&"r1_l2"]
	assert_eq(card.title_label.text, "Twin Forks")
	assert_eq(card.facts_label.text, "%d rows. %s. %d waves." % [level.rows, MapText.counted(level.entrances.size(), "entrance"), level.waves.size()])
	assert_eq(MapText.card_facts(map).substr(0, 3), "10 ", "r1_l2 has 10 rows")
	var gold: String = ScoreScreen.commas(level.start_gold)
	assert_eq(card.setup_label.text, "%s gold. %s. Towers up to tier 3." % [gold, "1 gate" if level.gates == 1 else "%d gates" % level.gates])
	assert_eq(card.best_label.text, "Best score: 12,345")
	assert_eq(card.tower_icons.size(), level.towers.size(), "one silhouette for each allowed tower")
	assert_null(card.damage_label, "no tower damage on this map")
	assert_null(card.not_ready_label)
	assert_true(card.play_button.text == "Play" and not card.play_button.disabled)
	assert_null(card.resume_button)
	for b: TapButton in [card.play_button, card.edit_button, card.copy_button, card.delete_button]:
		assert_true(b.custom_minimum_size.x >= Layout.MIN_TOUCH and b.custom_minimum_size.y >= Layout.MIN_TOUCH)
	assert_false(_text_of(card).contains("Relaxed"), "there is no difficulty choice")
	assert_false(_text_of(card).contains("Normal"))


func test_a_map_with_no_score_says_so() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l1", "Fresh")
	made.open_map_card(map.id)
	assert_eq((made.current_screen() as MapCard).best_label.text, "No score yet")


func test_a_map_that_is_not_ready_turns_play_off_and_leads_with_edit() -> void:
	var made: App = _app()
	var blank: CustomMap = CustomMap.new_map("Blank", CustomMap.unlocked(_game(), made.progress))
	made.store.save_map(blank)
	made.open_map_card(blank.id)
	var card: MapCard = made.current_screen() as MapCard
	assert_eq(card.not_ready_label.text, "Not ready to play. Edit it to see what to fix.")
	assert_true(card.play_button.disabled)
	assert_eq(card.edit_button.theme_type_variation, &"PrimaryButton")
	assert_true(card.edit_button.get_index() == 0 and card.edit_button.get_parent().get_index() < card.play_button.get_index(), "Edit comes before Play")
	made.request_start_map(blank.id)
	assert_null(made.battle_screen(), "a map that is not ready cannot start")


func test_the_card_of_the_map_with_the_saved_game_offers_resume_and_start_over() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	made.start_map(map.id)
	made.battle_screen().left.emit()
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	var card: MapCard = made.current_screen() as MapCard
	assert_eq(card.saved_label.text, "Your saved game is ready to start.")
	assert_eq(card.resume_button.text, "Resume")
	assert_eq(card.resume_button.theme_type_variation, &"PrimaryButton")
	assert_eq(card.play_button.text, "Start over")
	card.resume_requested.emit()
	assert_not_null(made.battle_screen(), "Resume goes back into the game")
	assert_true(made.battle_screen().pause_menu_open(), "paused, as every resume")


func test_a_map_that_brings_a_creature_that_hurts_towers_says_so_on_its_card() -> void:
	# No real creature attacks towers yet, so the card is tried on the sim's test catalog.
	var catalog: Catalog = Dx.catalog()
	assert_not_null(catalog)
	var map: CustomMap = CustomMap.from_level(_game().levels[&"r1_l1"], "Gnaw")
	map.waves = [{"strength": 100, "groups": [{"enemy": &"test_biter", "count": 1, "entrance": 1, "at_ms": 0, "every_ms": 1000}] as Array[Dictionary]}]
	var card: MapCard = MapCard.new(map, catalog, true, null)
	spare.append(card)
	assert_not_null(card.damage_label)
	assert_eq(card.damage_label.text, "Towers can be damaged on this map.")
	map.waves = [{"strength": 100, "groups": [{"enemy": &"scamp", "count": 1, "entrance": 1, "at_ms": 0, "every_ms": 1000}] as Array[Dictionary]}]
	var plain: MapCard = MapCard.new(map, catalog, true, null)
	spare.append(plain)
	assert_null(plain.damage_label, "no line when no creature hurts towers")


# Delete.

func test_delete_always_asks_and_keeping_the_map_keeps_it() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).delete_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog, "Delete asks first")
	assert_eq(dialog.title_label.text, "Delete this map?")
	assert_eq(_text_of(dialog), "Delete this map? The map and its best score are gone for good.")
	_press(dialog, "Keep map")
	assert_eq(made.store.load_maps().size(), 1, "kept")
	assert_true(made.current_screen() is MapCard, "still on the card")


func test_deleting_removes_the_map_the_best_and_the_saved_game_on_it() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	var other: CustomMap = _make(made, &"r1_l2", "Other")
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).delete_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	_press(dialog, "Delete map")
	assert_eq(made.store.load_maps().size(), 1)
	assert_eq(made.store.load_maps()[0].id, other.id)
	assert_true(made.current_screen() is MapsScreen, "back on the list")
	assert_eq((made.current_screen() as MapsScreen).count_label.text, "Maps: 1 of 50.", "the list is refilled")
	assert_false((made.current_screen() as MapsScreen).rows.has(map.id))


func test_deleting_the_map_of_the_saved_game_says_so_and_ends_that_game() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	made.start_map(map.id)
	made.battle_screen().left.emit()
	assert_not_null(made.saved_game(SavedGame.CUSTOM))
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).delete_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_eq(_text_of(dialog), "Delete this map? The map and its best score are gone for good. Your saved game on it ends too.")
	_press(dialog, "Delete map")
	assert_null(made.saved_game(SavedGame.CUSTOM), "the saved game ended")
	assert_eq(_store().load_games(_game()).size(), 0, "and its file is gone")
	assert_eq(made.store.load_maps().size(), 0)


func test_deleting_another_map_leaves_the_saved_game_alone() -> void:
	var made: App = _app()
	var a: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	var b: CustomMap = _make(made, &"r1_l2", "Other")
	made.start_map(a.id)
	made.battle_screen().left.emit()
	made.open_mode()
	made.open_maps()
	made.open_map_card(b.id)
	(made.current_screen() as MapCard).delete_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_eq(_text_of(dialog), "Delete this map? The map and its best score are gone for good.")
	_press(dialog, "Delete map")
	assert_not_null(made.saved_game(SavedGame.CUSTOM), "the game on the other map stays")


# Copy a level and Copy.

func test_copy_a_level_lists_cleared_levels_by_region_and_makes_a_map() -> void:
	var made: App = _app()
	made.editor_ready = false
	made.open_mode()
	made.open_maps()
	(made.current_screen() as MapsScreen).copy_level_requested.emit()
	var screen: CopyLevelScreen = made.current_screen() as CopyLevelScreen
	assert_not_null(screen)
	assert_eq(screen.title_label.text, "Copy a level")
	assert_eq(screen.note_label.text, "Pick a level you have cleared. Its map, waves and setup become a new map of yours.")
	var cleared: Array[StringName] = [&"r1_l1", &"r1_l2", &"r1_l3", &"r1_l4"]
	assert_eq(CopyLevelScreen.copyable(_game(), made.progress), cleared, "the cleared levels that the map maker can hold")
	var keys: Array = screen.rows.keys()
	assert_eq(keys, cleared)
	assert_true(_text_of(screen).contains("Region 1: %s" % _game().campaign[0]["name"]))
	assert_eq(screen.rows[&"r1_l2"].text, CampaignText.title(_game(), &"r1_l2"))
	var before: Dictionary = made.progress.to_data()
	screen.level_chosen.emit(&"r1_l2")
	var maps: Array[CustomMap] = made.store.load_maps()
	assert_eq(maps.size(), 1)
	assert_eq(maps[0].name, _game().levels[&"r1_l2"].name, "the level's own name")
	assert_eq(maps[0].best, -1)
	assert_true(maps[0].problems(_game().catalog, CustomMap.unlocked(_game(), made.progress)).is_empty(), "ready to play at once")
	assert_eq(made.progress.to_data(), before, "copying changes no progress")
	assert_true(made.current_screen() is MapCard, "with no editor yet, the new map's card opens")
	assert_eq((made.current_screen() as MapCard).title_label.text, maps[0].name)


func test_copying_the_same_level_again_numbers_the_name() -> void:
	var made: App = _app()
	made.open_mode()
	made.open_maps()
	for i: int in 3:
		made.open_copy_level()
		(made.current_screen() as CopyLevelScreen).level_chosen.emit(&"r1_l1")
	var name: String = _game().levels[&"r1_l1"].name
	var names: Array[String] = MapText.names_of(made.store.load_maps())
	assert_eq(names, [name, name + " 2", name + " 3"] as Array[String])


func test_a_level_that_is_not_cleared_cannot_be_copied() -> void:
	var made: App = _app()
	made.copy_level(&"r1_l5")
	assert_eq(made.store.load_maps().size(), 0)
	assert_false(CopyLevelScreen.copyable(_game(), made.progress).has(&"r1_l5"))


func test_copy_on_the_card_makes_a_numbered_copy_with_no_best() -> void:
	var made: App = _app()
	made.editor_ready = false
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	map.best = 900
	made.store.save_map(map)
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).copy_requested.emit()
	var maps: Array[CustomMap] = made.store.load_maps()
	assert_eq(maps.size(), 2)
	assert_eq(maps[1].name, "Twin Forks 2")
	assert_eq(maps[1].best, -1, "the copy has no best")
	assert_eq(maps[0].best, 900, "the original keeps its own")
	assert_eq(maps[1].grid, maps[0].grid)
	(made.current_screen() as MapCard).copy_requested.emit()
	assert_eq(made.store.load_maps()[2].name, "Twin Forks 3", "and that copies on")


func test_names_follow_the_numbering_rules() -> void:
	var none: Array[String] = []
	assert_eq(MapText.new_name(none), "My map 1")
	assert_eq(MapText.new_name(["My map 1", "my MAP 2"] as Array[String]), "My map 3", "ignoring case")
	assert_eq(MapText.new_name(["My map 2"] as Array[String]), "My map 1", "the lowest free number")
	assert_eq(MapText.unique_name("Twin Forks", ["Twin Forks"] as Array[String]), "Twin Forks 2")
	assert_eq(MapText.unique_name("Twin Forks 2", ["Twin Forks", "Twin Forks 2"] as Array[String]), "Twin Forks 3")
	assert_eq(MapText.unique_name("Twin Forks", ["twin forks", "Twin Forks 2"] as Array[String]), "Twin Forks 3")
	assert_eq(MapText.unique_name("Twin Forks", none), "Twin Forks", "a free name stays")
	var long_name: String = "A".repeat(24)
	var cut: String = MapText.unique_name(long_name, [long_name] as Array[String])
	assert_eq(cut, "A".repeat(22) + " 2", "the part before the number is cut to fit 24")
	assert_true(cut.length() <= CustomMap.NAME_MAX)
	var spaced: String = "Wide road " + "x".repeat(13)
	var out: String = MapText.unique_name(spaced, [spaced] as Array[String])
	assert_eq(out, "Wide road " + "x".repeat(12) + " 2", "cut to 24 in all")
	var space_end: String = "Twelve chars " + "b".repeat(10)
	assert_eq(space_end.length(), 23)
	var tight: String = MapText.unique_name("a".repeat(21) + " b", ["a".repeat(21) + " b"] as Array[String])
	assert_true(tight.length() <= 24 and not tight.ends_with(" "), tight)


func test_the_sentence_leaves_out_a_second_period() -> void:
	assert_eq(MapText.name_sentence("Map: Twin Forks"), "Map: Twin Forks.")
	assert_eq(MapText.name_sentence("Map: Help!"), "Map: Help!")
	assert_eq(MapText.name_sentence("Map: Is it?"), "Map: Is it?")
	assert_eq(MapText.name_sentence("Map: Dr."), "Map: Dr.")


# The editor's doors, until U14b.

func test_new_map_and_edit_only_say_the_editor_is_coming() -> void:
	var made: App = _app()
	made.editor_ready = false
	var map: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	var screen: MapsScreen = _maps_screen(made)
	screen.new_button.tapped.emit()
	assert_eq(screen.note_label.text, "The map editor comes in the next build.")
	assert_eq(made.store.load_maps().size(), 1, "New map makes nothing without an editor")
	made.open_map_card(map.id)
	var card: MapCard = made.current_screen() as MapCard
	card.edit_requested.emit()
	assert_eq(card.note_label.text, "The map editor comes in the next build.")
	assert_true(card.note_label.visible)


func test_with_the_editor_open_new_map_makes_a_map_and_asks_for_the_editor() -> void:
	var made: App = _app()
	made.editor_ready = true
	var opened: Array[CustomMap] = []
	made.editor_requested.connect(func(map: CustomMap) -> void: opened.append(map))
	var screen: MapsScreen = _maps_screen(made)
	screen.new_button.tapped.emit()
	assert_eq(opened.size(), 1)
	assert_eq(opened[0].name, "My map 1")
	assert_eq(opened[0].id, &"map_1")
	assert_eq(made.store.load_maps().size(), 1, "written when made")
	screen.new_button.tapped.emit()
	assert_eq(opened[1].name, "My map 2")
	# Copy a level goes to the editor too.
	made.copy_level(&"r1_l1")
	assert_eq(opened.size(), 3)
	assert_eq(opened[2].name, _game().levels[&"r1_l1"].name)


func test_edit_asks_first_only_when_the_map_has_the_saved_game() -> void:
	var made: App = _app()
	made.editor_ready = true
	var opened: Array[StringName] = []
	made.editor_requested.connect(func(map: CustomMap) -> void: opened.append(map.id))
	var a: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	var b: CustomMap = _make(made, &"r1_l2", "Other")
	made.start_map(a.id)
	made.battle_screen().left.emit()
	made.open_mode()
	made.open_maps()
	# The other map: no question.
	made.open_map_card(b.id)
	(made.current_screen() as MapCard).edit_requested.emit()
	assert_null(made.top_modal(), "no question for a map with no saved game")
	assert_eq(opened, [b.id] as Array[StringName])
	assert_not_null(made.saved_game(SavedGame.CUSTOM), "and the saved game stays")
	made.pop_screen()
	# The map with the saved game: a question.
	made.open_map_card(a.id)
	(made.current_screen() as MapCard).edit_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog, "Edit asks first")
	assert_eq(_text_of(dialog), "Edit this map? Your saved game on it ends. Nothing from it is recorded.")
	_press(dialog, "Keep saved game")
	assert_eq(opened.size(), 1)
	assert_not_null(made.saved_game(SavedGame.CUSTOM), "kept")
	(made.current_screen() as MapCard).edit_requested.emit()
	_press(made.top_modal(), "Edit map")
	assert_null(made.saved_game(SavedGame.CUSTOM), "the game ended")
	assert_eq(_store().load_games(_game()).size(), 0)
	assert_eq(opened, [b.id, a.id] as Array[StringName])


# Playing.

func test_a_map_starts_normal_with_no_stars_and_is_saved_at_once() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.open_mode()
	made.open_maps()
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).play_requested.emit()
	var screen: BattleScreen = made.battle_screen()
	assert_not_null(screen)
	assert_eq(made.active_game().mode, SavedGame.CUSTOM)
	assert_eq(screen.battle.level.id, map.id)
	assert_eq(screen.battle.level.name, "Twin Forks")
	assert_false(screen.battle.relaxed, "always Normal")
	assert_eq(screen.battle.lives, _game().catalog.rules.start_lives, "20 lives")
	assert_eq(screen.battle.gold, map.start_gold)
	assert_true(screen.battle.twist_effects.is_empty())
	assert_false(screen.stars_in_play)
	assert_false(screen.has_stars())
	assert_true(screen.custom_map)
	assert_null(screen.run)
	assert_eq(screen.clock.speed, 1)
	assert_eq(made.region_of(made.active_game()), &"", "the ground follows the map's features")
	var loaded: Array[SavedGame] = _store().load_games(_game())
	assert_eq(loaded.size(), 1, "the game is saved on its first build phase")
	assert_eq(loaded[0].mode, SavedGame.CUSTOM)
	assert_eq(loaded[0].level_id, map.id)


func test_pause_in_a_map_has_no_stars_and_restart_says_what_it_does() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	screen.pause()
	var pause: PausePanel = made.top_modal() as PausePanel
	assert_not_null(pause)
	assert_eq(pause.star_lines.size(), 0, "no star lines")
	assert_not_null(pause.restart_button)
	assert_not_null(pause.abandon_button)
	assert_eq(screen.restart_text(), "This map starts over from the beginning. Nothing from this game is recorded.")
	_press(pause, "Restart")
	assert_true(pause.confirm_open())
	assert_true(_text_of(pause).contains("This map starts over from the beginning. Nothing from this game is recorded."))


func test_restart_starts_the_same_map_again_and_records_nothing() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	screen.battle.step()
	var depth: int = made.screen_count()
	screen.pause()
	var progress_before: String = JSON.stringify(made.progress.to_data())
	var scores_before: String = JSON.stringify(made.scores.to_data())
	var pause: PausePanel = made.top_modal() as PausePanel
	_press(pause, "Restart")
	var confirm: ConfirmDialog = pause.find_children("*", "ConfirmDialog", true, false)[0] as ConfirmDialog
	_press(confirm, "Restart")
	var fresh: BattleScreen = made.battle_screen()
	assert_not_null(fresh)
	assert_true(fresh != screen, "a new battle screen")
	assert_eq(made.screen_count(), depth, "replaced, not stacked")
	assert_eq(fresh.battle.level.id, map.id, "the same map")
	assert_eq(fresh.battle.tick, 0, "from the beginning")
	assert_eq(fresh.clock.speed, 1)
	assert_true(fresh.custom_map)
	assert_eq(made.active_game().mode, SavedGame.CUSTOM)
	assert_eq(made.saved_games.size(), 1)
	assert_eq(JSON.stringify(made.progress.to_data()), progress_before, "nothing in the progress")
	assert_eq(JSON.stringify(made.scores.to_data()), scores_before)
	assert_eq(made.store.load_maps()[0].best, -1, "no best")


func test_abandoning_a_map_records_nothing_and_ends_the_game() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	screen.pause()
	var pause: PausePanel = made.top_modal() as PausePanel
	_press(pause, "Abandon")
	var confirm: ConfirmDialog = pause.find_children("*", "ConfirmDialog", true, false)[0] as ConfirmDialog
	_press(confirm, "Abandon")
	assert_null(made.saved_game(SavedGame.CUSTOM))
	assert_eq(made.screen_count(), 1, "the front door")
	assert_null(made.top_modal(), "no end panel")
	assert_eq(made.store.load_maps()[0].best, -1)


func test_a_map_game_resumes_at_the_exact_moment_after_the_app_is_killed() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	assert_true(Fx.build(screen, screen.battle.level.spots[0], screen.battle.level.towers[0]), "a tower is built")
	screen.hud.call_button.tapped.emit()
	for i: int in 400:
		screen.frame(0.05)
	var tick: int = screen.battle.tick
	var state: String = JSON.stringify(screen.battle.to_data(), "", true)
	assert_true(screen.battle.waves_started >= 1)
	made.leave_app()
	_drop(made)
	var again: App = _app(false)
	assert_eq(again.saved_games.size(), 1)
	assert_eq(again.saved_games[0].mode, SavedGame.CUSTOM)
	again.open_mode()
	var mode: ModeScreen = again.current_screen() as ModeScreen
	mode.continue_pressed.emit()
	var resumed: BattleScreen = again.battle_screen()
	assert_not_null(resumed)
	assert_eq(resumed.battle.tick, tick, "the same moment")
	assert_eq(JSON.stringify(resumed.battle.to_data(), "", true), state, "byte for byte")
	assert_true(resumed.pause_menu_open(), "paused")
	assert_eq(resumed.clock.speed, 1, "at 1x")
	assert_true(resumed.custom_map)
	assert_false(resumed.has_stars())


func test_starting_a_map_while_a_custom_game_is_saved_asks_first() -> void:
	var made: App = _app()
	var a: CustomMap = _make(made, &"r1_l1", "Twin Forks")
	var b: CustomMap = _make(made, &"r1_l2", "Other")
	made.start_map(a.id)
	made.battle_screen().left.emit()
	made.open_mode()
	made.open_maps()
	made.open_map_card(b.id)
	(made.current_screen() as MapCard).play_requested.emit()
	var dialog: ConfirmDialog = made.top_modal() as ConfirmDialog
	assert_not_null(dialog)
	assert_eq(dialog.title_label.text, "Start a new game?")
	assert_eq(_text_of(dialog), "Start a new game? Your saved game on the map Twin Forks ends. Nothing from it is recorded.")
	_press(dialog, "Keep saved game")
	assert_null(made.battle_screen())
	assert_eq(made.saved_game(SavedGame.CUSTOM).level_id, a.id, "the old game is kept")
	(made.current_screen() as MapCard).play_requested.emit()
	_press(made.top_modal(), "Start new game")
	assert_eq(made.battle_screen().battle.level.id, b.id)
	assert_eq(made.saved_games.size(), 1, "one custom game")
	assert_eq(made.saved_game(SavedGame.CUSTOM).level_id, b.id)


func test_a_map_game_does_not_end_the_other_modes_saved_games() -> void:
	var made: App = _app()
	made.start_level(&"r1_l1", false)
	made.battle_screen().left.emit()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	made.battle_screen().left.emit()
	assert_eq(made.saved_games.size(), 2)
	assert_not_null(made.saved_game(SavedGame.LEVEL))
	assert_not_null(made.saved_game(SavedGame.CUSTOM))
	assert_eq(made.saved_games[0].mode, SavedGame.CUSTOM, "the map was the most recent")


# The Continue card.

func test_the_continue_card_names_the_map_and_where_it_is() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	made.battle_screen().left.emit()
	made.open_mode()
	var mode: ModeScreen = made.current_screen() as ModeScreen
	assert_eq(_text_of(mode.continue_button), "Continue Map: Twin Forks. Ready to start.")
	mode.continue_pressed.emit()
	var screen: BattleScreen = made.battle_screen()
	made.close_all_modals()
	screen.resume()
	screen.hud.call_button.tapped.emit()
	for i: int in 40:
		screen.frame(0.05)
	screen.pause()
	made.close_all_modals()
	screen.left.emit()
	made.open_mode()
	mode = made.current_screen() as ModeScreen
	assert_eq(_text_of(mode.continue_button), "Continue Map: Twin Forks. Wave 1 of %d." % map.waves.size())


func test_the_continue_card_leaves_out_a_second_period() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Help!")
	made.start_map(map.id)
	made.battle_screen().left.emit()
	made.open_mode()
	assert_eq(_text_of((made.current_screen() as ModeScreen).continue_button), "Continue Map: Help! Ready to start.")
	var battle: Battle = made.saved_games[0].battle
	assert_eq(MapText.continue_text("Twin Forks", battle), "Map: Twin Forks. Ready to start.")
	assert_eq(MapText.continue_text("Dr.", battle), "Map: Dr. Ready to start.")
	assert_eq(MapText.continue_text("Why?", battle), "Map: Why? Ready to start.")
	battle.waves_started = 3
	battle.phase = Battle.Phase.WAVE
	assert_eq(MapText.continue_text("Twin Forks", battle), "Map: Twin Forks. Wave 3 of %d." % battle.wave_count())
	assert_eq(MapText.continue_text("Help!", battle), "Map: Help! Wave 3 of %d." % battle.wave_count())


func test_a_crafted_custom_saved_game_does_not_crash_the_app() -> void:
	# A custom game on a map id with no map file, as left by a deleted map or a copied save folder.
	var made: App = _app()
	var data: Dictionary = _game().levels[&"r1_l2"].to_data()
	data["id"] = "map_7"
	data["name"] = "Ghost Map"
	var level: LevelData = LevelData.from_data(data, _game().catalog)
	assert_not_null(level)
	var saved: SavedGame = SavedGame.new()
	saved.mode = SavedGame.CUSTOM
	saved.level_id = &"map_7"
	saved.battle = Battle.create(level, _game().catalog, false, [] as Array[Dictionary])
	assert_true(made.store.save_game(saved), "the game saves")
	_drop(made)
	var again: App = _app(false)
	assert_eq(again.saved_games.size(), 1, "it loads")
	again.open_mode()
	var mode: ModeScreen = again.current_screen() as ModeScreen
	assert_eq(_text_of(mode.continue_button), "Continue Map: Ghost Map. Ready to start.")
	again.daily_detail()
	again.open_run_card(true)
	again.pop_screen()
	mode.continue_pressed.emit()
	var screen: BattleScreen = again.battle_screen()
	assert_not_null(screen)
	assert_eq(screen.battle.level.name, "Ghost Map")
	assert_true(screen.custom_map)
	# The list and the card do not mind a game whose map is not there.
	screen.left.emit()
	again.open_mode()
	var list: MapsScreen = _maps_screen_from_mode(again)
	assert_eq(list.count_label.text, "Maps: 0 of 50.")
	# Winning it records nothing, with no map to hold a best, and changes no progress.
	again.open_mode()
	var progress_before: String = JSON.stringify(again.progress.to_data())
	(again.current_screen() as ModeScreen).continue_pressed.emit()
	var play: BattleScreen = again.battle_screen()
	again.close_all_modals()
	play.resume()
	_win(play)
	var panel: MapEndPanel = _end_panel(again)
	assert_null(panel.best_label, "no line about the best")
	assert_not_null(panel.score_label, "the score still shows")
	assert_eq(JSON.stringify(again.progress.to_data()), progress_before)


func _maps_screen_from_mode(made: App) -> MapsScreen:
	made.open_maps()
	return made.current_screen() as MapsScreen


# The end panel and the best.

func test_the_end_panel_of_a_win_shows_the_score_and_a_new_best() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	_win(screen)
	assert_null(made.saved_game(SavedGame.CUSTOM), "the saved game is over")
	var panel: MapEndPanel = _end_panel(made)
	assert_eq(panel.title_label.text, "Map won")
	assert_eq(panel.name_label.text, "Twin Forks")
	var result: Dictionary = screen.battle.result()
	assert_eq(panel.lives_label.text, "Lives left: %d" % int(result["lives_left"]))
	assert_eq(panel.score_label.text, "Score: %s" % ScoreScreen.commas(int(result["score"])))
	assert_true(int(result["score"]) > 0)
	assert_eq(panel.score_detail_label.text, MapEndPanel.detail_text(int(result["lives_left"]), int(result["score_life"]), int(result["score_worth"])))
	assert_eq(int(result["score_life"]), map.start_gold / 5, "a life is worth a fifth of the starting gold")
	assert_eq(panel.best_label.text, "New best.")
	assert_eq(panel.retry_button.text, "Play again")
	assert_eq(panel.retry_button.theme_type_variation, &"PrimaryButton")
	assert_eq(panel.edit_button.text, "Edit map")
	assert_eq(panel.maps_button.text, "My maps")
	assert_eq(made.store.load_maps()[0].best, int(result["score"]), "the best is in the map's own file")
	assert_false(_text_of(panel).contains("star"), "no stars")


func test_the_best_only_goes_up_and_says_how_it_compares() -> void:
	assert_eq(MapEndPanel.best_text(4500, -1), "New best.")
	assert_eq(MapEndPanel.best_text(4500, 4180), "New best: 320 more than before.")
	assert_eq(MapEndPanel.best_text(4500, 4500), "Same as your best.")
	assert_eq(MapEndPanel.best_text(4180, 4500), "320 below your best of 4,500.")
	assert_eq(MapEndPanel.best_text(0, -1), "New best.", "a score of 0 is still a first score")
	assert_eq(MapEndPanel.detail_text(14, 130, 2680), "14 lives at 130 each, plus 2,680 in gold and towers.")
	assert_eq(MapEndPanel.detail_text(1, 130, 2680), "1 life at 130 each, plus 2,680 in gold and towers.")
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	map.best = 99999
	made.store.save_map(map)
	made.start_map(map.id)
	_win(made.battle_screen())
	assert_eq(made.store.load_maps()[0].best, 99999, "a lower score keeps the old best")
	assert_true(_end_panel(made).best_label.text.contains("below your best of 99,999"), _end_panel(made).best_label.text)


func test_a_loss_records_nothing_and_shows_the_lives_and_buttons() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	_lose(made.battle_screen())
	var panel: MapEndPanel = _end_panel(made)
	assert_eq(panel.title_label.text, "Map lost")
	assert_eq(panel.lives_label.text, "Lives left: 0")
	assert_null(panel.score_label, "no score for a loss")
	assert_null(panel.best_label)
	assert_eq(panel.retry_button.text, "Try again")
	assert_false(_text_of(panel).contains("Relaxed"), "no Relaxed hint after a loss")
	assert_eq(made.store.load_maps()[0].best, -1)
	assert_null(made.saved_game(SavedGame.CUSTOM))


func test_play_again_starts_a_fresh_battle_on_the_same_map() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var first: BattleScreen = made.battle_screen()
	_win(first)
	var depth: int = made.screen_count()
	_end_panel(made).retry_requested.emit()
	made.close_all_modals()
	var fresh: BattleScreen = made.battle_screen()
	assert_true(fresh != first)
	assert_eq(fresh.battle.level.id, map.id)
	assert_eq(fresh.battle.tick, 0)
	assert_eq(made.screen_count(), depth, "replaced, not stacked")
	assert_eq(made.active_game().mode, SavedGame.CUSTOM)


func test_try_again_after_a_loss_starts_a_fresh_battle() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	_lose(made.battle_screen())
	_press(_end_panel(made), "Try again")
	assert_eq(made.battle_screen().battle.level.id, map.id)
	assert_eq(made.battle_screen().battle.tick, 0)
	assert_eq(made.battle_screen().battle.lives, _game().catalog.rules.start_lives)


func test_my_maps_on_the_end_panel_goes_to_the_list_and_edit_map_asks_for_the_editor() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	_win(made.battle_screen())
	_press(_end_panel(made), "My maps")
	assert_true(made.current_screen() is MapsScreen, "the map list")
	assert_eq((made.current_screen() as MapsScreen).count_label.text, "Maps: 1 of 50.")
	assert_true(_text_of((made.current_screen() as MapsScreen).rows[map.id]).contains("Best: "), "the list shows the new best")
	# Edit map.
	made.editor_ready = true
	var opened: Array[StringName] = []
	made.editor_requested.connect(func(m: CustomMap) -> void: opened.append(m.id))
	made.start_map(map.id)
	_win(made.battle_screen())
	_press(_end_panel(made), "Edit map")
	assert_eq(opened, [map.id] as Array[StringName])


func test_the_back_button_on_the_end_panel_goes_to_my_maps() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	_win(made.battle_screen())
	made.handle_back()
	assert_true(made.current_screen() is MapsScreen)


# The best safety rule.

func test_a_win_on_a_map_that_changed_during_the_game_records_no_best() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	var edited: CustomMap = made.store.load_maps()[0]
	edited.start_gold += 100
	assert_true(made.store.save_map(edited))
	_win(screen)
	var panel: MapEndPanel = _end_panel(made)
	assert_not_null(panel.score_label, "the score shows")
	assert_null(panel.best_label, "and no line about the best")
	assert_eq(made.store.load_maps()[0].best, -1, "nothing recorded")


func test_a_rename_alone_does_not_stop_the_best() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	var renamed: CustomMap = made.store.load_maps()[0]
	renamed.name = "Twin Forks Two"
	made.store.save_map(renamed)
	_win(screen)
	assert_eq(_end_panel(made).best_label.text, "New best.")
	assert_true(made.store.load_maps()[0].best >= 0)


func test_a_win_on_a_map_that_was_deleted_or_replaced_records_no_best() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	# The map is freed and its id is taken by another map with other content.
	made.store.delete_map(map.id)
	var other: CustomMap = _make(made, &"r1_l3", "Newcomer")
	assert_eq(other.id, map.id, "the id was reused")
	_win(screen)
	var panel: MapEndPanel = _end_panel(made)
	assert_null(panel.best_label)
	assert_eq(made.store.load_maps()[0].best, -1, "the newcomer gets nothing it did not win")
	assert_eq(made.store.load_maps()[0].name, "Newcomer")


func test_a_win_after_the_map_is_deleted_records_nothing_and_does_not_crash() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	made.store.delete_map(map.id)
	_win(screen)
	assert_null(_end_panel(made).best_label)
	assert_eq(made.store.load_maps().size(), 0)


func test_the_same_score_again_says_so_and_keeps_the_best() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	made.start_map(map.id)
	_win(made.battle_screen())
	var best: int = made.store.load_maps()[0].best
	_end_panel(made).retry_requested.emit()
	made.close_all_modals()
	_win(made.battle_screen())
	assert_eq(_end_panel(made).best_label.text, "Same as your best.")
	assert_eq(made.store.load_maps()[0].best, best)


# Nothing else is touched.

func test_playing_and_winning_a_map_writes_nothing_to_progress_scores_the_daily_or_runs() -> void:
	var made: App = _app()
	var map: CustomMap = _tiny(made, &"r1_l2", "Twin Forks")
	var progress_text: String = JSON.stringify(made.progress.to_data())
	var scores_text: String = JSON.stringify(made.scores.to_data())
	var daily_text: String = JSON.stringify(made.daily_record.to_data())
	var files_before: Dictionary = _files()
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	screen.pause()
	made.close_all_modals()
	screen.resume()
	_win(screen)
	made.close_all_modals()
	assert_eq(JSON.stringify(made.progress.to_data()), progress_text, "the progress is as it was")
	assert_eq(JSON.stringify(made.scores.to_data()), scores_text, "so are the scores")
	assert_eq(JSON.stringify(made.daily_record.to_data()), daily_text, "and the daily record")
	var files_after: Dictionary = _files()
	for name: String in [SaveStore.PROGRESS_FILE, SaveStore.SCORES_FILE, SaveStore.DAILY_FILE]:
		assert_eq(files_after.get(name, ""), files_before.get(name, ""), "%s on disk is unchanged" % name)
	assert_null(made.saved_game(SavedGame.RUN))
	assert_null(made.saved_game(SavedGame.DAILY))
	assert_eq(made.progress.stars(), 12, "no star changed")
	assert_eq(made.progress.counters.get(&"dailies_finished", 0), 0)


func test_a_first_sight_card_in_a_map_marks_nothing_in_the_progress() -> void:
	var made: App = _app()
	var map: CustomMap = _make(made, &"r1_l2", "Twin Forks")
	made.progress.seen.clear()
	made.save_progress()
	var before: String = JSON.stringify(made.progress.to_data())
	made.start_map(map.id)
	var screen: BattleScreen = made.battle_screen()
	assert_true(screen.card_open(), "an unmet tower opens its card, as always")
	var card: InfoCard = screen._card
	card.finished.emit()
	made.close_all_modals()
	assert_eq(JSON.stringify(made.progress.to_data()), before, "the player's progress did not change")


func _files() -> Dictionary:
	var out: Dictionary = {}
	for name: String in [SaveStore.PROGRESS_FILE, SaveStore.SCORES_FILE, SaveStore.DAILY_FILE]:
		var path: String = Fx.dir(TAG) + name
		out[name] = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	return out
