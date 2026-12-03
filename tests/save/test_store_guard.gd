# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## A save folder outside user:// is refused, and the store then reads, writes and deletes
## nothing: not in the project and not in the player's own user:// (on 2026-12-03 an
## empty test folder let tests write into the repo). JsonFile deletes only inside user://.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")
const BAD_FOLDERS: Array[String] = ["", "data", "res://", "res://data", "C:/", "user://tests/../..", "user://.."]
## The files a store at "" or res:// would touch, and the player's own save files.
const WATCHED: Array[String] = [
	"settings.json", "progress.json", "scores.json", "game_level.json", "maps/map_1.json",
	"res://settings.json", "res://progress.json", "res://data/stats/rules.json",
	"user://settings.json", "user://progress.json", "user://daily.json", "user://scores.json",
	"user://game_level.json", "user://game_custom.json", "user://maps/map_1.json",
]


func before_each() -> void:
	Fx.fresh()


func after_each() -> void:
	Fx.clean()


## Each watched file's bytes, or null when it is not there.
static func _snapshot() -> Dictionary:
	var out: Dictionary = {}
	for file_path: String in WATCHED:
		out[file_path] = FileAccess.get_file_as_bytes(file_path) if FileAccess.file_exists(file_path) else null
	return out


func test_a_folder_outside_user_is_refused_and_touches_nothing() -> void:
	var before: Dictionary = _snapshot()
	var game: GameData = Fx.game()
	var good: Battle = Fx.battle_mid_wave(game, &"r1_l1", false, 60)
	for folder: String in BAD_FOLDERS:
		var store: SaveStore = SaveStore.new(folder)
		var settings: Settings = Settings.new()
		settings.sound_on = false
		assert_false(store.save_settings(settings), "settings at \"%s\"" % folder)
		var progress: Progress = Progress.new()
		progress.record_level(&"r1_l1", 7)
		assert_false(store.save_progress(progress), "progress at \"%s\"" % folder)
		assert_false(store.save_scores(Scores.new()), "scores at \"%s\"" % folder)
		assert_false(store.save_game(Fx.saved(SavedGame.LEVEL, good)), "a game at \"%s\"" % folder)
		var map: CustomMap = CustomMap.new_map("Guard", {"towers": [&"sling_post"], "creatures": [&"scamp"], "chars": CustomMap.PLAIN, "top_tier": 3})
		map.grid = PackedStringArray(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."])
		assert_false(store.save_map(map), "a map at \"%s\"" % folder)
		assert_eq(map.id, &"")
		assert_true(store.load_settings().sound_on, "defaults at \"%s\"" % folder)
		assert_eq(store.load_progress().stars(), 0)
		assert_eq(store.load_games(game).size(), 0)
		assert_eq(store.load_maps().size(), 0)
		for mode: StringName in SavedGame.MODES:
			store.delete_game(mode)
		store.delete_map(&"map_1")
	var after: Dictionary = _snapshot()
	for file_path: String in WATCHED:
		assert_eq(after[file_path], before[file_path], "%s is untouched" % file_path)
	assert_false(DirAccess.dir_exists_absolute("maps"), "no maps folder in the project")


func test_a_store_in_its_own_test_folder_still_works() -> void:
	var store: SaveStore = SaveStore.new(Fx.WORK)
	var progress: Progress = Progress.new()
	progress.record_level(&"r1_l1", 7)
	assert_true(store.save_progress(progress))
	assert_true(Fx.exists("progress.json"))
	assert_eq(SaveStore.new(Fx.WORK).load_progress().levels[&"r1_l1"], 7)


func test_json_file_deletes_only_inside_user() -> void:
	# Paths that do not exist: before the guard each gave true ("gone"), now false.
	for file_path: String in ["no_such_file.json", "res://no_such_file.json", "C:/no_such_file.json", "user://tests/../no_such_file.json"]:
		assert_false(JsonFile.remove(file_path), file_path)
	Fx.write_text("gone.json", "{}")
	assert_true(JsonFile.remove(Fx.path("gone.json")))
	assert_false(Fx.exists("gone.json"))
	assert_true(JsonFile.remove(Fx.path("never_there.json")), "a missing file inside user:// is gone")
	assert_false(JsonFile.write_text("res://no_such_file.json", "{}"))
	assert_false(FileAccess.file_exists("res://no_such_file.json"))
