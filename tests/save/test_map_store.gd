# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The custom map store (docs/ARCHITECTURE.md 15.9, 15.10): user://maps/map_1.json to
## map_50.json, the lowest free id, the id set only on a good write, damaged maps skipped and
## deleted, locked and newer maps left alone, and never a crash.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")
const GRID: Array = ["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]

var store: SaveStore = null


func before_each() -> void:
	Fx.fresh()
	store = SaveStore.new(Fx.WORK)


func after_each() -> void:
	store = null
	Fx.clean()


static func _new(map_name: String) -> CustomMap:
	var map: CustomMap = CustomMap.new_map(map_name, {"towers": [&"sling_post"], "creatures": [&"scamp"], "chars": CustomMap.PLAIN, "top_tier": 3})
	map.grid = PackedStringArray(GRID)
	return map


static func _file(n: int) -> String:
	return "maps/map_%d.json" % n


static func _ids(maps: Array[CustomMap]) -> Array:
	var out: Array = []
	for map: CustomMap in maps:
		out.append(String(map.id))
	return out


func test_no_folder_means_no_maps() -> void:
	assert_eq(store.load_maps().size(), 0)
	assert_false(DirAccess.dir_exists_absolute(Fx.path("maps")), "loading makes no folder")


func test_a_new_map_takes_the_lowest_free_id() -> void:
	var first: CustomMap = _new("First")
	assert_eq(first.id, &"")
	assert_true(store.save_map(first))
	assert_eq(first.id, &"map_1")
	var second: CustomMap = _new("Second")
	assert_true(store.save_map(second))
	assert_eq(second.id, &"map_2")
	store.delete_map(&"map_1")
	assert_false(Fx.exists(_file(1)))
	var third: CustomMap = _new("Third")
	assert_true(store.save_map(third))
	assert_eq(third.id, &"map_1", "a freed slot is taken again")
	var loaded: Array[CustomMap] = SaveStore.new(Fx.WORK).load_maps()
	assert_eq(_ids(loaded), ["map_1", "map_2"], "by id number")
	assert_eq([loaded[0].name, loaded[1].name], ["Third", "Second"])
	assert_eq(JSON.stringify(loaded[1].to_data(), "", true), JSON.stringify(second.to_data(), "", true))


func test_a_saved_map_writes_its_own_file_again() -> void:
	var map: CustomMap = _new("Mine")
	assert_true(store.save_map(map))
	map.start_gold = 450
	map.best = 1200
	assert_true(store.save_map(map))
	assert_eq(map.id, &"map_1")
	var again: CustomMap = SaveStore.new(Fx.WORK).load_maps()[0]
	assert_eq([again.start_gold, again.best], [450, 1200])
	assert_true(Fx.exists(_file(1) + ".bak"), "the last good copy is kept as the backup")
	assert_false(Fx.exists("maps/map_2.json"))


func test_fifty_maps_and_no_more() -> void:
	for n: int in CustomMap.MAX_MAPS:
		assert_true(store.save_map(_new("Map %d" % n)))
	var extra: CustomMap = _new("Extra")
	assert_false(store.save_map(extra), "all 50 are taken")
	assert_eq(extra.id, &"")
	assert_eq(SaveStore.new(Fx.WORK).load_maps().size(), CustomMap.MAX_MAPS)


func test_the_id_is_set_only_on_a_good_write() -> void:
	var nameless: CustomMap = _new("")
	assert_false(store.save_map(nameless), "a map the load check would refuse is never written")
	assert_eq(nameless.id, &"")
	assert_false(Fx.exists(_file(1)))
	DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
	DirAccess.make_dir_recursive_absolute(Fx.path(_file(1) + ".tmp/inner"))
	var map: CustomMap = _new("Blocked")
	assert_true(store.save_map(map), "a slot with a locked copy is taken, so the next one is used")
	assert_eq(map.id, &"map_2")
	var bad_id: CustomMap = _new("Bad")
	bad_id.id = &"map_51"
	assert_false(store.save_map(bad_id))
	bad_id.id = &"../progress"
	assert_false(store.save_map(bad_id))
	assert_false(store.save_map(null))


func test_a_damaged_map_is_skipped_and_deleted() -> void:
	assert_true(store.save_map(_new("Good")))
	assert_true(store.save_map(_new("Spare")))
	Fx.write_text(_file(2), "{\"format\": 1, \"id\": \"map_2\"")
	Fx.write_text(_file(2) + ".bak", "garbage")
	Fx.write_text(_file(3), "{\"format\": 1, \"id\": \"map_3\", \"name\": \"Bad\"}")
	var other: CustomMap = _new("Moved")
	other.id = &"map_9"
	Fx.write_text(_file(4), JSON.stringify(other.to_data()))
	var loaded: Array[CustomMap] = store.load_maps()
	assert_eq(_ids(loaded), ["map_1"])
	for n: int in [2, 3, 4]:
		assert_false(Fx.exists(_file(n)), "map %d deleted" % n)
	assert_false(Fx.exists(_file(2) + ".bak"))
	var next: CustomMap = _new("Next")
	assert_true(store.save_map(next))
	assert_eq(next.id, &"map_2", "its slot is free again")


func test_a_good_backup_or_tmp_is_used() -> void:
	var map: CustomMap = _new("Kept")
	assert_true(store.save_map(map))
	var text: String = Fx.read_text(_file(1))
	Fx.write_text(_file(1), "garbage")
	Fx.write_text(_file(1) + ".bak", text)
	assert_eq(_ids(SaveStore.new(Fx.WORK).load_maps()), ["map_1"], "the backup")
	Fx.fresh()
	DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
	map.start_gold = 700
	Fx.write_text(_file(1), text)
	Fx.write_text(_file(1) + ".tmp", JSON.stringify(map.to_data()))
	var loaded: Array[CustomMap] = SaveStore.new(Fx.WORK).load_maps()
	assert_eq(loaded[0].start_gold, 700, "a complete .tmp is the newest save")
	assert_false(Fx.exists(_file(1) + ".tmp"), "and moves into place")


func test_a_newer_format_and_a_locked_map_are_left_alone() -> void:
	DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
	var newer: String = "{\"format\": 2, \"id\": \"map_1\", \"name\": \"Later\", \"rows\": 30}"
	Fx.write_text(_file(1), newer)
	DirAccess.make_dir_recursive_absolute(Fx.path(_file(2) + "/inner"))
	assert_eq(store.load_maps().size(), 0)
	assert_eq(Fx.read_text(_file(1)), newer, "never rewritten or deleted")
	assert_true(DirAccess.dir_exists_absolute(Fx.path(_file(2) + "/inner")))
	assert_true(store.is_locked(_file(1)))
	var map: CustomMap = _new("Mine")
	assert_true(store.save_map(map))
	assert_eq(map.id, &"map_3", "both slots stay taken")
	var squatter: CustomMap = _new("Squatter")
	squatter.id = &"map_1"
	assert_false(store.save_map(squatter), "a locked file is never written")
	store.delete_map(&"map_1")
	assert_eq(Fx.read_text(_file(1)), newer, "nor deleted")


func test_the_folder_is_never_listed() -> void:
	DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
	var map: CustomMap = _new("Stray")
	map.id = &"map_1"
	var text: String = JSON.stringify(map.to_data())
	for stray: String in ["maps/map_51.json", "maps/map_01.json", "maps/other.json", "maps/map_1.txt"]:
		Fx.write_text(stray, text)
	assert_eq(store.load_maps().size(), 0)
	for stray: String in ["maps/map_51.json", "maps/map_01.json", "maps/other.json", "maps/map_1.txt"]:
		assert_true(Fx.exists(stray), "%s is never read or deleted" % stray)


func test_delete_removes_every_copy() -> void:
	var map: CustomMap = _new("Gone")
	assert_true(store.save_map(map))
	map.start_gold = 500
	assert_true(store.save_map(map))
	Fx.write_text(_file(1) + ".tmp", "x")
	store.delete_map(&"map_1")
	for suffix: String in ["", ".tmp", ".bak"]:
		assert_false(Fx.exists(_file(1) + suffix), suffix)
	store.delete_map(&"map_0")
	store.delete_map(&"../scores")
	assert_eq(store.load_maps().size(), 0)


func test_a_write_with_the_same_text_is_skipped() -> void:
	var map: CustomMap = _new("Same")
	assert_true(store.save_map(map))
	assert_true(store.save_map(map))
	assert_false(Fx.exists(_file(1) + ".bak"), "nothing was written, so no backup moved")


## Bart, 2026-12-03: above tier 3 a map offers at most 12 tower types. The play check
## reports it (test_custom_map.gd), so a map file made before the rule still loads and saves.
func test_an_older_file_with_20_towers_still_loads_and_saves() -> void:
	var towers: Array = []
	for n: int in 20:
		towers.append("tower_%d" % (n + 1))
	var data: Dictionary = {
		"format": 1, "id": "map_4", "name": "Old Wide", "grid": GRID.duplicate(), "start_gold": 300, "gates": 1,
		"top_tier": 6, "towers": towers, "waves": [{"strength": 100, "groups": [{"enemy": "scamp", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1500}]}],
	}
	DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
	Fx.write_text(_file(4), JSON.stringify(data))
	var loaded: Array[CustomMap] = SaveStore.new(Fx.WORK).load_maps()
	assert_eq(_ids(loaded), ["map_4"])
	if loaded.is_empty():
		return
	assert_eq([loaded[0].top_tier, loaded[0].towers.size()], [6, 20])
	loaded[0].towers = loaded[0].towers.slice(0, 12)
	assert_true(store.save_map(loaded[0]), "the fixed map saves")
	assert_eq(SaveStore.new(Fx.WORK).load_maps()[0].towers.size(), 12)


func test_hostile_map_files_never_crash() -> void:
	var cases: Array[String] = [
		"", "null", "[]", "{}", "{\"format\": 1}", "{\"format\": 1e999, \"id\": \"map_1\"}",
		"{\"format\": 1, \"id\": \"map_1\", \"name\": \"x\", \"grid\": " + "[".repeat(3000) + "]".repeat(3000) + "}",
		"{\"format\": 1, \"pad\": \"" + "x".repeat(SaveStore.MAP_CAP) + "\"}",
		"{\"format\": 1, \"id\": \"map_1\", \"name\": \"%s\"}" % char(233),
	]
	for text: String in cases:
		Fx.fresh()
		DirAccess.make_dir_recursive_absolute(Fx.path("maps"))
		Fx.write_text(_file(1), text)
		assert_eq(SaveStore.new(Fx.WORK).load_maps().size(), 0, text.left(60))
		assert_false(Fx.exists(_file(1)), "deleted: %s" % text.left(60))
