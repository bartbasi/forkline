# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## GameData with 16 regions (docs/ARCHITECTURE.md 15.11, 15.15): the campaign takes as many
## regions as rules.json `region_stars` has values, up to 16. Each test works on a copy of the
## real data, with the 48 levels spread over 16 regions of 3.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")

var root: String = Fx.path("data")


func before_each() -> void:
	Fx.fresh()
	for sub: String in ["stats", "levels", "runs", "cards", "segments"]:
		DirAccess.make_dir_recursive_absolute(root.path_join(sub))
		for file_name: String in DirAccess.get_files_at(Fx.DATA.path_join(sub)):
			if file_name.get_extension() == "json":
				_put(sub + "/" + file_name, FileAccess.get_file_as_string(Fx.DATA.path_join(sub).path_join(file_name)))


func after_each() -> void:
	Fx.clean()


func _put(relative: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(root.path_join(relative), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _edit_json(relative: String, change: Callable) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(root.path_join(relative)))
	change.call(data)
	_put(relative, JSON.stringify(data))


## Every level of the real campaign, in order, in regions of 3.
static func _regions(count: int) -> Array:
	var ids: Array = []
	for region: Variant in (JSON.parse_string(FileAccess.get_file_as_string(Fx.DATA.path_join("levels/campaign.json"))) as Dictionary)["regions"]:
		ids.append_array((region as Dictionary)["levels"])
	var out: Array = []
	for r: int in count:
		out.append({"id": "region_%d" % (r + 1), "name": "Region %d" % (r + 1), "levels": ids.slice(r * 3, r * 3 + 3)})
	return out


static func _stars(count: int) -> Array:
	var out: Array = []
	for r: int in count:
		out.append(r * 6)
	return out


func test_sixteen_regions_load() -> void:
	_edit_json("stats/rules.json", func(d: Dictionary) -> void: d["region_stars"] = _stars(16))
	_edit_json("levels/campaign.json", func(d: Dictionary) -> void: d["regions"] = _regions(16))
	var start: int = Time.get_ticks_usec()
	var game: GameData = GameData.load_from(root)
	print("  GameData.load_from with 16 regions: %d ms" % ((Time.get_ticks_usec() - start) / 1000))
	assert_eq(game.problems, PackedStringArray())
	assert_eq(game.campaign.size(), 16)
	assert_eq(game.levels.size(), 48)
	assert_eq(game.catalog.rules.region_stars.size(), Catalog.MAX_REGIONS)
	assert_not_null(game.run, "each run tier's level is still the last of a region")
	var progress: Progress = Progress.new()
	for id: StringName in game.levels:
		progress.record_level(id, Progress.ALL_STARS)
	assert_true(progress.region_open(game, 15), "the 16th region opens")
	assert_false(progress.region_open(game, 16))


func test_more_regions_than_region_stars_is_a_problem() -> void:
	_edit_json("stats/rules.json", func(d: Dictionary) -> void: d["region_stars"] = _stars(15))
	_edit_json("levels/campaign.json", func(d: Dictionary) -> void: d["regions"] = _regions(16))
	var game: GameData = GameData.load_from(root)
	assert_false(game.problems.is_empty())
	_edit_json("stats/rules.json", func(d: Dictionary) -> void: d["region_stars"] = _stars(17))
	game = GameData.load_from(root)
	assert_null(game.catalog, "region_stars holds at most 16 values")


func test_the_real_launch_time() -> void:
	var start: int = Time.get_ticks_usec()
	var game: GameData = GameData.load_from()
	print("  GameData.load_from on the real data: %d ms" % ((Time.get_ticks_usec() - start) / 1000))
	assert_eq(game.problems, PackedStringArray())


## 15.16: progress.json with all 96 levels, their Twists and about 200 seen ids of 32
## characters stays far under its 64 KB cap.
func test_progress_with_96_levels_stays_far_under_its_cap() -> void:
	var progress: Progress = Progress.new()
	for r: int in range(1, 17):
		for l: int in range(1, 7):
			var id: StringName = StringName("r%d_l%d" % [r, l])
			progress.record_level(id, Progress.ALL_STARS)
			progress.record_twist(id)
			progress.mark_seen(id)
	for i: int in 200:
		progress.mark_seen(StringName(("s%03d" % i) + "_".repeat(28)))
	for counter: StringName in Progress.COUNTERS:
		progress.bump(counter, Progress.COUNTER_MAX)
	var text: String = JsonFile.to_text(progress.to_data())
	print("  progress.json with 96 levels: %d bytes" % text.length())
	assert_true(text.length() * 4 < SaveStore.PROGRESS_CAP, str(text.length()))
