# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The map list in memory (security review N17). A counting store proves that the map screens read the map
## files once when My maps opens, and that a map card, Play, Copy, Rename, Delete, Edit and a won map's end
## panel read them no more. After every write the list in memory equals what is on disk, and a failed write
## changes nothing. Every App test uses its own folder under user://tests/ui/work_<pid>/.

const Fx: GDScript = preload("res://tests/ui/flow_fixtures.gd")
const TAG: String = "mapcache"
const DAY: Dictionary = {"year": 2026, "month": 12, "day": 3}


## A store that counts each read of the map list and of each map slot, and can refuse every map write.
class CountingStore extends SaveStore:
	var list_reads: int = 0
	var slot_reads: int = 0
	var map_writes: int = 0
	var fail_saves: bool = false


	func _init(path: String) -> void:
		super(path)


	func load_maps() -> Array[CustomMap]:
		list_reads += 1
		return super()


	func _load_map(n: int) -> CustomMap:
		slot_reads += 1
		return super(n)


	func save_map(map: CustomMap) -> bool:
		map_writes += 1
		if fail_saves:
			return false
		return super(map)


	func reset() -> void:
		list_reads = 0
		slot_reads = 0
		map_writes = 0


var apps: Array[App] = []


func before_each() -> void:
	apps.clear()
	Fx.wipe(TAG)


func after_each() -> void:
	for made: App in apps:
		made.free()
	Fx.wipe(TAG)


func _game() -> GameData:
	return Fx.BattleFixtures.game()


## An App with `count` maps on disk (copies of levels 1-1 and 1-2), a counting store, and no editor
## unless `editor` is true. The counters start at zero.
func _app(count: int, editor: bool = false) -> App:
	var made: App = Fx.run_app(TAG, true, DAY)
	apps.append(made)
	var store: CountingStore = CountingStore.new(Fx.dir(TAG))
	made.store = store
	made.editor_ready = editor
	for n: int in count:
		var level_id: StringName = &"r1_l1" if n % 2 == 0 else &"r1_l2"
		var map: CustomMap = CustomMap.from_level(_game().levels[level_id], "Map %d" % (n + 1))
		assert_true(store.save_map(map), "map %d is written" % (n + 1))
	store.reset()
	return made


func _counts(made: App) -> CountingStore:
	return made.store as CountingStore


## My maps, through the mode screen as a player gets there.
func _open_list(made: App) -> MapsScreen:
	made.open_mode()
	(made.current_screen() as ModeScreen).maps_pressed.emit()
	return made.current_screen() as MapsScreen


func _disk() -> Array[CustomMap]:
	return SaveStore.new(Fx.dir(TAG)).load_maps()


## "map_1:Map 1:-1" for each map, in order.
func _lines(maps: Array[CustomMap]) -> Array[String]:
	var out: Array[String] = []
	for map: CustomMap in maps:
		out.append("%s:%s:%d:%d" % [map.id, map.name, map.best, map.start_gold])
	return out


## The list in memory equals the files, map by map.
func _assert_cache_is_disk(made: App, where: String) -> void:
	assert_true(made._maps_cached, "%s: the list is in memory" % where)
	assert_eq(_lines(made._maps_cache), _lines(_disk()), where)


func _press(root: Node, text: String) -> void:
	for node: Node in root.find_children("*", "TapButton", true, false):
		if (node as TapButton).text == text:
			(node as TapButton).tapped.emit()
			return
	fail("no button '%s'" % text)


func _win(screen: BattleScreen) -> void:
	var b: Battle = screen.battle
	b.waves_started = b.wave_count()
	b.running.clear()
	b.phase = Battle.Phase.WAVE
	screen.frame(0.05)
	assert_eq(b.phase, Battle.Phase.WON, "the map is won")


## A map of one Scamp that is won as soon as the creature is out of the way, written through the store.
func _tiny(made: App, map_name: String) -> CustomMap:
	var map: CustomMap = CustomMap.from_level(_game().levels[&"r1_l2"], map_name)
	map.waves = [{"strength": 100, "groups": [{"enemy": &"scamp", "count": 1, "entrance": 1, "at_ms": 0, "every_ms": 1000}] as Array[Dictionary]}]
	assert_true(made.store.save_map(map))
	return map


# Reads.

func test_opening_my_maps_reads_the_files_once_and_nothing_after() -> void:
	var made: App = _app(6)
	var store: CountingStore = _counts(made)
	var screen: MapsScreen = _open_list(made)
	assert_eq(screen.rows.size(), 6)
	assert_eq(store.list_reads, 1, "one read of the list")
	assert_eq(store.slot_reads, CustomMap.MAX_MAPS, "which probes each slot once")
	made.open_map_card(&"map_3")
	assert_true(made.current_screen() is MapCard)
	assert_eq(store.list_reads, 1, "a map card reads nothing")
	made.pop_screen()
	assert_eq(store.list_reads, 1, "going back to the list reads nothing")
	made.open_map_card(&"map_1")
	made.pop_screen()
	made.open_copy_level()
	made.pop_screen()
	assert_eq(store.list_reads, 1, "nor do more cards or Copy a level")


func test_every_open_of_my_maps_reads_once() -> void:
	var made: App = _app(3)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.pop_screen()
	assert_false(made._maps_cached, "the list is dropped when the map screens close")
	made.pop_screen()
	assert_eq(store.list_reads, 1)
	_open_list(made)
	assert_eq(store.list_reads, 2, "a new open reads again")
	made.open_map_card(&"map_2")
	assert_eq(store.list_reads, 2)


func test_a_map_written_outside_the_app_shows_at_the_next_open() -> void:
	var made: App = _app(2)
	_open_list(made)
	made.pop_screen()
	made.pop_screen()
	var other: CustomMap = CustomMap.from_level(_game().levels[&"r1_l3"], "Late")
	assert_true(SaveStore.new(Fx.dir(TAG)).save_map(other))
	var screen: MapsScreen = _open_list(made)
	assert_eq(screen.rows.size(), 3, "the fresh read shows it")


func test_the_scores_screen_reads_once_and_keeps_no_list() -> void:
	var made: App = _app(4)
	var store: CountingStore = _counts(made)
	made.open_mode()
	made.open_scores()
	assert_true(made.current_screen() is ScoreScreen)
	assert_eq(store.list_reads, 1, "one read")
	assert_false(made._maps_cached, "and nothing is kept outside the map screens")
	made.pop_screen()
	made.open_scores()
	assert_eq(store.list_reads, 2, "one more for each open")


func test_play_reads_nothing_more_and_starts_the_map() -> void:
	var made: App = _app(3)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.open_map_card(&"map_2")
	(made.current_screen() as MapCard).play_requested.emit()
	assert_not_null(made.battle_screen(), "the map is playing")
	assert_eq(store.list_reads, 1, "Play reads nothing")
	assert_eq(store.map_writes, 1, "and rewrites the map once, as always")
	_assert_cache_is_disk(made, "after Play")


func test_copy_and_delete_read_nothing_more() -> void:
	var made: App = _app(3)
	var store: CountingStore = _counts(made)
	var screen: MapsScreen = _open_list(made)
	made.open_map_card(&"map_2")
	(made.current_screen() as MapCard).copy_requested.emit()
	assert_eq(store.list_reads, 1, "Copy reads nothing")
	var card: MapCard = made.current_screen() as MapCard
	assert_not_null(card, "with no editor the new map's card opens")
	assert_eq(card.title_label.text, "Map 4")
	_assert_cache_is_disk(made, "after Copy")
	card.delete_requested.emit()
	_press(made.top_modal(), "Delete map")
	assert_eq(store.list_reads, 1, "Delete reads nothing")
	assert_true(made.current_screen() is MapsScreen, "back on the list")
	assert_eq((made.current_screen() as MapsScreen).rows.size(), 3, "the list is without it")
	_assert_cache_is_disk(made, "after Delete")
	assert_eq(screen.count_label.text, "Maps: 3 of 50.")


func test_edit_rename_and_done_read_nothing_more() -> void:
	var made: App = _app(3, true)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.open_map_card(&"map_2")
	(made.current_screen() as MapCard).edit_requested.emit()
	var editor: MapEditor = made.current_editor()
	assert_not_null(editor, "the editor is open")
	editor.request_rename()
	assert_eq(store.list_reads, 1, "Rename reads nothing")
	assert_not_null(made.top_modal(), "the rename sheet is up")
	made.close_all_modals()
	editor.rename("Zed")
	editor.done_requested.emit()
	assert_null(made.current_editor(), "the editor closed")
	assert_eq(store.list_reads, 1, "Done reads nothing")
	var screen: MapsScreen = made.current_screen() as MapsScreen
	assert_not_null(screen, "back on the list")
	assert_true(screen.rows.has(&"map_2"))
	assert_eq(screen.listed[screen.listed.size() - 1].name, "Zed", "the new name is listed, last by name")
	_assert_cache_is_disk(made, "after the editor")


func test_a_new_map_and_copy_a_level_read_nothing_more() -> void:
	var made: App = _app(2, true)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.request_new_map()
	assert_not_null(made.current_editor(), "the editor is open on the new map")
	assert_eq(store.list_reads, 1, "New map reads nothing")
	_assert_cache_is_disk(made, "after New map")
	made.current_editor().done_requested.emit()
	assert_eq((made.current_screen() as MapsScreen).rows.size(), 3)
	made.open_copy_level()
	(made.current_screen() as CopyLevelScreen).level_chosen.emit(&"r1_l3")
	assert_eq(store.list_reads, 1, "Copy a level reads nothing")
	assert_eq(made._maps_cache.size(), 4)
	_assert_cache_is_disk(made, "after Copy a level")
	made.current_editor().done_requested.emit()
	assert_eq((made.current_screen() as MapsScreen).rows.size(), 4)
	_assert_cache_is_disk(made, "after the editor")


func test_a_won_map_records_its_best_and_the_end_panel_buttons_read_once_each() -> void:
	var made: App = _app(0, true)
	var map: CustomMap = _tiny(made, "Tiny")
	_counts(made).reset()
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).play_requested.emit()
	_win(made.battle_screen())
	var panel: MapEndPanel = made.top_modal() as MapEndPanel
	assert_not_null(panel, "the end panel is up")
	assert_eq(store.list_reads, 1, "a win reads nothing more")
	var best: int = _disk()[0].best
	assert_true(best > 0, "the best is on disk")
	assert_eq(made._maps_cache[0].best, best, "and in the list in memory")
	_assert_cache_is_disk(made, "after the win")
	assert_eq(made._stored_map(map.id).best, best)
	panel.edit_button.tapped.emit()
	assert_eq(store.list_reads, 2, "the panel's Edit opens My maps once, then the editor reads nothing")
	assert_not_null(made.current_editor(), "the editor opens on the map")
	assert_eq(made.current_editor().map.best, best)


func test_the_end_panel_my_maps_button_reads_once() -> void:
	var made: App = _app(0, true)
	var map: CustomMap = _tiny(made, "Tiny")
	var store: CountingStore = _counts(made)
	made.start_map(map.id)
	store.reset()
	_win(made.battle_screen())
	assert_eq(store.list_reads, 1, "a win outside the map screens reads once and keeps nothing")
	assert_false(made._maps_cached)
	var panel: MapEndPanel = made.top_modal() as MapEndPanel
	panel.maps_button.tapped.emit()
	assert_true(made.current_screen() is MapsScreen)
	assert_eq(store.list_reads, 2, "My maps opens, so it reads once")
	made.open_map_card(map.id)
	assert_eq(store.list_reads, 2, "and its card reads nothing")
	assert_eq((made.current_screen() as MapCard).title_label.text, "Tiny")


# The list matches the files after each kind of write.

func test_ids_stay_in_order_when_a_copy_takes_a_freed_slot() -> void:
	var made: App = _app(3)
	_open_list(made)
	made.open_map_card(&"map_2")
	made.request_delete(&"map_2")
	_press(made.top_modal(), "Delete map")
	assert_eq(_lines(made._maps_cache).size(), 2)
	_assert_cache_is_disk(made, "after the delete")
	made.open_map_card(&"map_3")
	(made.current_screen() as MapCard).copy_requested.emit()
	assert_eq(_lines(_disk()).size(), 3)
	assert_eq(String(made._maps_cache[1].id), "map_2", "the copy took the freed slot, in id order")
	_assert_cache_is_disk(made, "after the copy")


func test_a_best_raised_while_the_map_screens_are_open_shows_on_the_list_and_card() -> void:
	var made: App = _app(0, true)
	var map: CustomMap = _tiny(made, "Tiny")
	_open_list(made)
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).play_requested.emit()
	_win(made.battle_screen())
	var best: int = _disk()[0].best
	made.close_all_modals()
	made.pop_screen()
	assert_true(made.current_screen() is MapCard, "the card is under the battle")
	made.pop_screen()
	var screen: MapsScreen = made.current_screen() as MapsScreen
	assert_eq(screen.listed[0].best, best, "the list shows the new best")
	assert_eq(_counts(made).list_reads, 1)


# A failed write changes nothing.

func test_a_failed_copy_changes_nothing_and_says_so() -> void:
	var made: App = _app(3)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.open_map_card(&"map_1")
	var before: Array[String] = _lines(made._maps_cache)
	store.fail_saves = true
	(made.current_screen() as MapCard).copy_requested.emit()
	assert_eq(store.map_writes, 1, "a write was tried")
	assert_eq(_lines(made._maps_cache), before, "the list is the same")
	assert_eq(_lines(_disk()), before, "and so are the files")
	assert_true(made.current_screen() is MapCard, "still on the card")
	assert_eq(store.list_reads, 1)


func test_a_failed_new_map_and_copy_a_level_change_nothing() -> void:
	var made: App = _app(2, true)
	var store: CountingStore = _counts(made)
	_open_list(made)
	var before: Array[String] = _lines(made._maps_cache)
	store.fail_saves = true
	made.request_new_map()
	assert_null(made.current_editor(), "no editor for a map that could not be written")
	made.copy_level(&"r1_l1")
	assert_null(made.current_editor())
	assert_eq(_lines(made._maps_cache), before)
	assert_eq(_lines(_disk()), before)


func test_a_failed_best_write_leaves_the_list_as_it_was() -> void:
	var made: App = _app(0, true)
	var map: CustomMap = _tiny(made, "Tiny")
	_open_list(made)
	made.open_map_card(map.id)
	(made.current_screen() as MapCard).play_requested.emit()
	var store: CountingStore = _counts(made)
	store.fail_saves = true
	_win(made.battle_screen())
	var panel: MapEndPanel = made.top_modal() as MapEndPanel
	assert_not_null(panel, "the end panel still shows")
	assert_eq(made._maps_cache[0].best, -1, "the list has no new best")
	assert_eq(_disk()[0].best, -1, "and neither do the files")
	assert_eq(made._stored_map(map.id).best, -1)


func test_a_failed_editor_write_leaves_the_list_as_it_was() -> void:
	var made: App = _app(2, true)
	var store: CountingStore = _counts(made)
	_open_list(made)
	made.open_map_card(&"map_1")
	(made.current_screen() as MapCard).edit_requested.emit()
	var editor: MapEditor = made.current_editor()
	var before: Array[String] = _lines(made._maps_cache)
	store.fail_saves = true
	editor.rename("Broken")
	assert_false(editor.flush(), "the write fails")
	assert_eq(_lines(made._maps_cache), before, "the list is the same")
	store.fail_saves = false
	assert_true(editor.flush(), "the next write works")
	assert_eq(made._maps_cache[0].name, "Broken", "and the list follows it")
	_assert_cache_is_disk(made, "after the good write")


func test_a_map_taken_from_the_list_is_a_copy() -> void:
	var made: App = _app(2)
	_open_list(made)
	var one: CustomMap = made._stored_map(&"map_1")
	one.name = "Changed in place"
	one.best = 777
	assert_eq(made._maps_cache[0].name, "Map 1", "the list in memory is not touched")
	assert_eq(made._stored_map(&"map_1").best, -1)
