# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## CustomMap (docs/ARCHITECTURE.md 15.9 as A13b settled it; RULES 20; CUSTOM_MAPS.md): the
## load check, names, the play check with every code, case and detail, unlocks, new maps,
## Copy a level, matches() and the size of a full map.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")
const SimFx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const DamageFx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Region11Fx: GDScript = preload("res://tests/sim/fixtures/region11_fixtures.gd")
const Region12Fx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")

## The contract's example map: one entrance, a loop with two sockets, four build spots.
## The wide catalog offers at least this many tower types: past the cap of 12, and past the
## 20 an older map may hold.
const WIDE: int = 22
const GRID: Array = ["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]

static var _game: GameData = null


static func _real() -> GameData:
	if _game == null:
		_game = GameData.load_from(Fx.DATA)
	return _game


static func _catalog() -> Catalog:
	return _real().catalog


## Everything the catalog holds, every character and tier 6.
static func _all() -> Dictionary:
	return {"towers": _catalog().tower_ids(), "creatures": _catalog().enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}


static func _group(enemy: String, count: int, entrance: int = 1, at_ms: int = 0, every_ms: int = 1500) -> Dictionary:
	return {"enemy": enemy, "count": count, "entrance": entrance, "at_ms": at_ms, "every_ms": every_ms}


static func _data(changes: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"format": 1, "id": "map_3", "name": "Two Hills", "grid": GRID.duplicate(),
		"start_gold": 300, "gates": 1, "top_tier": 3, "towers": ["sling_post", "pumpkin_catapult"],
		"waves": [{"strength": 100, "groups": [_group("scamp", 6)]}], "best": 2750,
	}
	data.merge(changes, true)
	return data


## Through the JSON text, as a file would load.
static func _load(data: Dictionary) -> CustomMap:
	return CustomMap.from_data(JSON.parse_string(JSON.stringify(data)))


static func _map(changes: Dictionary = {}) -> CustomMap:
	return _load(_data(changes))


## "code case" for each entry.
static func _codes(map: CustomMap, unlocked_now: Dictionary = {}) -> Array:
	var out: Array = []
	for entry: Dictionary in map.problems(_catalog(), unlocked_now if not unlocked_now.is_empty() else _all()):
		out.append("%s %s" % [entry["code"], entry["case"]])
	return out


static func _first(map: CustomMap, unlocked_now: Dictionary = {}) -> Dictionary:
	var found: Array[Dictionary] = map.problems(_catalog(), unlocked_now if not unlocked_now.is_empty() else _all())
	return found[0] if not found.is_empty() else {}


static func _grid(rows: Array) -> Dictionary:
	return {"grid": rows}


## The real catalog plus copies of the Sling Post, test_post_1 and up, so it offers at least
## WIDE tower types whatever the real count is. A copy id never matches a real one.
static func _wide_catalog() -> Catalog:
	var files: Array = SimFx.stats_files()
	var real: Array = files[0]["towers"]
	var real_ids: Array[String] = []
	var source: Dictionary = {}
	for item: Dictionary in real:
		real_ids.append(String(item["id"]))
		if item["id"] == "sling_post":
			source = item
	var copies: int = maxi(0, WIDE - real.size())
	var made: int = 0
	var n: int = 0
	while made < copies:
		n += 1
		var copy_id: String = "test_post_%d" % n
		if real_ids.has(copy_id):
			continue
		var copy: Dictionary = source.duplicate(true)
		copy["id"] = copy_id
		copy["name"] = "Test Post %s" % _letters(n)
		copy["plural"] = "Test Posts %s" % _letters(n)
		for s: int in (copy["specs"] as Array).size():
			copy["specs"][s]["id"] = "test_post_%d_path_%d" % [n, s + 1]
		real.append(copy)
		made += 1
	var problems: PackedStringArray = Catalog.check(files[0], files[1], files[2])
	if not problems.is_empty():
		push_error("the wide catalog: %s" % ", ".join(problems))
	return Catalog.from_data(files[0], files[1], files[2])


## A name part made only of letters: 1 is A, 26 is Z, 27 is AA.
static func _letters(n: int) -> String:
	var out: String = ""
	var left: int = n
	while left > 0:
		left -= 1
		out = String.chr(65 + left % 26) + out
		left = floori(float(left) / 26.0)
	return out


## The tower types the wide catalog should hold: WIDE, or every real tower when there are more.
static func _wide_size() -> int:
	return maxi(WIDE, (SimFx.stats_files()[0]["towers"] as Array).size())


static func _wide_ids(wide: Catalog) -> Array:
	var out: Array = []
	if wide == null:
		return out
	for tower_id: StringName in wide.tower_ids():
		out.append(String(tower_id))
	return out


static func _wide_unlocked(wide: Catalog) -> Dictionary:
	return {"towers": wide.tower_ids(), "creatures": wide.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}


static func _wide_codes(map: CustomMap, wide: Catalog, unlocked_now: Dictionary = {}) -> Array:
	var out: Array = []
	if map == null:
		return ["no map"]
	for entry: Dictionary in map.problems(wide, unlocked_now if not unlocked_now.is_empty() else _wide_unlocked(wide)):
		out.append("%s %s" % [entry["code"], entry["case"]])
	return out


# The load check

func test_the_example_map_round_trips() -> void:
	var map: CustomMap = _map()
	assert_not_null(map)
	assert_eq([map.id, map.name, map.grid.size(), map.start_gold, map.gates, map.top_tier, map.best], [&"map_3", "Two Hills", 8, 300, 1, 3, 2750])
	assert_eq(map.towers, [&"sling_post", &"pumpkin_catapult"] as Array[StringName])
	assert_eq(JSON.stringify(map.to_data(), "", true), JSON.stringify(_data(), "", true))
	assert_eq(typeof(map.waves[0]["groups"][0]["count"]), TYPE_INT)
	assert_eq(map.problems(_catalog(), _all()), [] as Array[Dictionary], "playable")
	var no_best: Dictionary = _data()
	no_best.erase("best")
	var plain: CustomMap = _load(no_best)
	assert_eq(plain.best, -1, "missing means none")
	assert_false(plain.to_data().has("best"), "and none is not written")


func test_maps_in_progress_load() -> void:
	var blank: Array = []
	for r: int in 11:
		blank.append(".......")
	var map: CustomMap = _map({"grid": blank, "towers": [], "waves": [], "gates": 3})
	assert_not_null(map, "no village, entrance, road, tower or wave")
	var empty_wave: CustomMap = _map({"waves": [{"strength": 100, "groups": []}]})
	assert_not_null(empty_wave, "a wave with no group")
	var odd: CustomMap = _map({"grid": ["B.....B", "1..1...", ".......", ".......", "...4...", ".......", ".......", "......."]})
	assert_not_null(odd, "two villages, an entrance twice, one off the edge")
	var unknown: CustomMap = _map({"towers": ["future_tower"], "waves": [{"strength": 100, "groups": [_group("future_creature", 3)]}]})
	assert_not_null(unknown, "unknown but well formed ids load")


func test_rows_8_to_13_and_no_more() -> void:
	for rows: int in [7, 14, 20, 0]:
		var lines: Array = []
		for r: int in rows:
			lines.append(".......")
		assert_null(_map({"grid": lines}), "%d rows" % rows)
	for rows: int in [8, 13]:
		var lines: Array = GRID.duplicate()
		while lines.size() < rows:
			lines.append(".......")
		assert_not_null(_map({"grid": lines}), "%d rows" % rows)


func test_grid_characters_are_format_1_s_own() -> void:
	for bad: String in ["...H...", "...S...", "...Z...", "......", "........", "...%s..." % char(233)]:
		var lines: Array = GRID.duplicate()
		lines[4] = bad
		assert_null(_map({"grid": lines}), bad)
	var every: Array = GRID.duplicate()
	every[4] = "TX^v<>P"
	every[1] = "Q1234o."
	assert_not_null(_map({"grid": every}), "every character of CHARS")
	assert_eq(CustomMap.CHARS, CustomMap.PLAIN + "".join(PackedStringArray(CustomMap.FEATURES)))
	assert_false(CustomMap.CHARS.contains("H"), "no hilltops in format 1 (docs/ARCHITECTURE.md 15.20)")
	assert_true(LevelData.GRID_CHARS.contains("H"), "though a level may hold them")
	assert_false(CustomMap.CHARS.contains("S"), "no stepping stones in format 1 either")
	assert_true(LevelData.GRID_CHARS.contains("S") and LevelData.ROAD_CHARS.contains("S"), "though a level may hold them")


## 15.20: the play check reads MapShape's codes of tunnels, bridges and slides, in its order,
## and neither the hilltop code nor the stones code, since a custom map holds no `H` and no `S`.
func test_the_play_check_reads_no_hilltop_code() -> void:
	assert_eq(CustomMap.SHAPE_CODES, [&"tunnels", &"bridges", &"slides"] as Array[StringName])
	assert_eq(MapShape.CODES.slice(0, 3), CustomMap.SHAPE_CODES, "in MapShape's order")
	assert_false(CustomMap.SHAPE_CODES.has(MapShape.HILLTOPS))
	assert_false(CustomMap.SHAPE_CODES.has(MapShape.STONES))


func test_top_tier_3_to_6() -> void:
	for tier: int in [3, 4, 5, 6]:
		assert_eq(_map({"top_tier": tier}).top_tier, tier)
	for bad: Variant in [2, 7, 3.5, "4", null]:
		assert_null(_map({"top_tier": bad}), str(bad))
	var missing: Dictionary = _data()
	missing.erase("top_tier")
	assert_null(_load(missing))


func test_a_group_entrance_loads_as_1_to_4() -> void:
	assert_not_null(_map({"waves": [{"strength": 100, "groups": [_group("scamp", 6, 4)]}]}), "a map in progress may send from D")
	for bad: int in [0, 5]:
		assert_null(_map({"waves": [{"strength": 100, "groups": [_group("scamp", 6, bad)]}]}), str(bad))


func test_every_strength_is_written_out() -> void:
	var map: CustomMap = _map({"waves": [{"groups": [_group("scamp", 6)]}, {"strength": 250, "groups": []}]})
	assert_eq(map.waves[0]["strength"], 100, "missing reads as 100")
	var waves: Array = map.to_data()["waves"]
	assert_eq([waves[0]["strength"], waves[1]["strength"]], [100, 250], "and is always written")
	for bad: int in [49, 1001]:
		assert_null(_map({"waves": [{"strength": bad, "groups": []}]}), str(bad))


func test_the_other_limits() -> void:
	var ok: Array = [
		{"start_gold": 0}, {"start_gold": 100000}, {"gates": 0}, {"gates": 3}, {"towers": []},
		{"waves": []}, {"best": 0}, {"best": Battle.SCORE_MAX}, {"id": "map_1"}, {"id": "map_50"},
	]
	for change: Dictionary in ok:
		assert_not_null(_map(change), str(change))
	var waves_40: Array = []
	var groups_8: Array = []
	for g: int in CustomMap.MAX_GROUPS:
		groups_8.append(_group("scamp", 1))
	for w: int in CustomMap.MAX_WAVES:
		waves_40.append({"strength": 100, "groups": groups_8})
	assert_not_null(_map({"waves": waves_40}), "40 waves of 8 groups")
	var waves_41: Array = waves_40.duplicate()
	waves_41.append({"strength": 100, "groups": []})
	var groups_9: Array = groups_8.duplicate()
	groups_9.append(_group("scamp", 1))
	var towers_33: Array = []
	for t: int in LevelData.MAX_TOWER_KINDS + 1:
		towers_33.append("tower_%d" % t)
	var bad: Array = [
		{"start_gold": -1}, {"start_gold": 100001}, {"gates": 4}, {"gates": -1}, {"best": -1},
		{"best": Battle.SCORE_MAX + 1}, {"best": "5"}, {"format": 2}, {"format": 0}, {"format": "1"},
		{"id": "map_0"}, {"id": "map_51"}, {"id": "map_01"}, {"id": "map_+5"}, {"id": "map_"}, {"id": "Map_1"},
		{"id": "r1_l1"}, {"id": 3}, {"towers": ["sling_post", "sling_post"]}, {"towers": ["Sling Post"]},
		{"towers": towers_33}, {"towers": "sling_post"}, {"waves": waves_41},
		{"waves": [{"strength": 100, "groups": groups_9}]}, {"waves": [{"strength": 100}]}, {"waves": [[]]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 0)]}]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 201)]}]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 1, 1, 25)]}]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 1, 1, 600050)]}]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 1, 1, 0, 0)]}]},
		{"waves": [{"strength": 100, "groups": [_group("scamp", 1, 1, 0, 60050)]}]},
		{"waves": [{"strength": 100, "groups": [{"enemy": "scamp", "count": 1, "entrance": 1, "at_ms": 0}]}]},
		{"waves": [{"strength": 100, "groups": [_group("Scamp!", 1)]}]},
		{"grid": "......."}, {"start_gold": 1e999}, {"gates": 1.5},
	]
	for change: Dictionary in bad:
		assert_null(_map(change), str(change).left(120))


func test_unknown_keys_are_ignored_and_dropped() -> void:
	var data: Dictionary = _data({"hint": {"text": "x"}, "future": [1, 2]})
	(data["waves"][0] as Dictionary)["future"] = 1
	(data["waves"][0]["groups"][0] as Dictionary)["future"] = 1
	var map: CustomMap = _load(data)
	assert_not_null(map)
	assert_eq(JSON.stringify(map.to_data(), "", true), JSON.stringify(_data(), "", true))


func test_every_key_but_best_is_required() -> void:
	for key: String in CustomMap.KEYS:
		var data: Dictionary = _data()
		data.erase(key)
		assert_null(_load(data), key)


func test_hostile_values_never_crash() -> void:
	var values: Array = [null, true, 1e999, -1e999, "x", [], {}, [[[[1]]]], {"a": {"b": 1}}, 1.5, -1, 2147483648]
	# Values a key may really hold: a one letter name, and no towers or waves.
	var fine: Array = [["name", "x"], ["towers", []], ["waves", []]]
	for key: String in CustomMap.KEYS:
		for value: Variant in values:
			if fine.has([key, value]):
				continue
			var data: Dictionary = _data()
			data[key] = value
			assert_null(CustomMap.from_data(data), "%s: %s" % [key, str(value)])
	for value: Variant in values:
		assert_null(CustomMap.from_data(value))
		var data: Dictionary = _data()
		data["waves"] = [{"strength": 100, "groups": [value]}]
		assert_null(CustomMap.from_data(data))


# Names

func test_clean_name_keeps_only_the_allowed_set() -> void:
	assert_eq(CustomMap.clean_name("Two Hills"), "Two Hills")
	assert_eq(CustomMap.clean_name("  Help!   Me?  "), "Help! Me?")
	assert_eq(CustomMap.clean_name("It's a-map, no. 3"), "It's a-map, no. 3")
	assert_eq(CustomMap.clean_name("[b]Bold[/b] %s {x} <y> \\n \"q\" `t`"), "bBoldb s x y n q t")
	assert_eq(CustomMap.clean_name("tab\there\nline"), "tabhereline")
	assert_eq(CustomMap.clean_name("caf%s and %s" % [char(233), char(0x1F600)]), "caf and")
	assert_eq(CustomMap.clean_name("x".repeat(30)), "x".repeat(24))
	assert_eq(CustomMap.clean_name("a".repeat(23) + "  b"), "a".repeat(23), "a cut that ends on a space drops it")
	assert_eq(CustomMap.clean_name("   "), "")
	assert_eq(CustomMap.clean_name("@#$"), "")
	for text: String in ["Two Hills", "  Help!   Me?  ", "a".repeat(23) + "  b", "x".repeat(40)]:
		var once: String = CustomMap.clean_name(text)
		assert_eq(CustomMap.clean_name(once), once, "running it twice changes nothing more")


func test_from_data_refuses_a_name_clean_name_would_change() -> void:
	assert_not_null(_map({"name": "x".repeat(24)}))
	assert_not_null(_map({"name": "Help!"}))
	for bad: String in ["", " ", "x".repeat(25), " Two", "Two ", "Two  Hills", "Two_Hills", "Two\tHills", "[b]x[/b]", "%s"]:
		assert_null(_map({"name": bad}), bad.c_escape())


# The play check

func test_a_blank_map_lists_the_codes_in_order() -> void:
	var map: CustomMap = CustomMap.new_map("My map 1", _all())
	map.towers = []
	map.waves = []
	map.gates = 2
	assert_eq(_codes(map), ["base none", "entrances none", "spots none", "sockets short", "towers none", "waves none"])
	var first: Dictionary = _first(map)
	assert_eq(first.keys().size(), 9, "every key")
	assert_eq([first["cells"], first["wave"], first["entrances"], first["id"], first["feature"], first["count"], first["limit"]],
			[[] as Array[Vector2i], 0, [] as Array[int], &"", &"", 0, 0], "unused keys at their defaults")


func test_base_cases() -> void:
	var many: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#B", ".#.o.G.", ".#####.", "..oBo.."]))
	var entry: Dictionary = _first(many)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"base", &"many", [Vector2i(6, 4), Vector2i(3, 7)]])


func test_entrance_cases() -> void:
	var edge: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#.2.#.", ".#.o.G.", ".#####.", "..oBo.."]))
	var entry: Dictionary = _first(edge)
	assert_eq([entry["code"], entry["case"], entry["entrances"], entry["cells"]], [&"entrances", &"edge", [2], [Vector2i(3, 4)]])
	var gap: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#3", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(gap)
	assert_eq([entry["code"], entry["case"], entry["entrances"], entry["cells"]], [&"entrances", &"gap", [2], []])
	var no_one: CustomMap = _map(_grid(["...2...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	assert_eq(_first(no_one)["entrances"], [1] as Array[int], "the lowest number missing")
	var twice: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#1", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(twice)
	assert_eq([entry["code"], entry["case"], entry["entrances"], entry["cells"]], [&"entrances", &"twice", [1], [Vector2i(3, 0), Vector2i(6, 4)]])
	var edge_first: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#.1.#3", ".#.o.G.", ".#####.", "..oBo.."]))
	assert_eq(_first(edge_first)["case"], &"edge", "edge is tried before gap and twice")


func test_wide_road_and_the_bottom_row() -> void:
	var wide: CustomMap = _map(_grid(["...1...", "o..##.o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	var entry: Dictionary = _first(wide)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"wide_road", &"block", [Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 2), Vector2i(4, 2)]])
	var tall: Array = GRID.duplicate()
	while tall.size() < 12:
		tall.append(".......")
	tall.append("o.....o")
	var bottom: CustomMap = _map(_grid(tall))
	entry = _first(bottom)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"bottom_row", &"row", [Vector2i(0, 12), Vector2i(6, 12)]])
	tall[12] = "......."
	assert_eq(_codes(_map(_grid(tall))), [], "a 13 row map with an empty bottom row")
	var twelve: Array = GRID.duplicate()
	while twelve.size() < 12:
		twelve.append("o......")
	assert_eq(_codes(_map(_grid(twelve))), [], "only a 13 row map keeps its bottom row empty")


func test_no_route_only_after_codes_1_and_2() -> void:
	var cut: CustomMap = _map(_grid(["...1..2", "o..#..#", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "3.oBo.."]))
	var entry: Dictionary = _first(cut)
	assert_eq([entry["code"], entry["case"], entry["entrances"], entry["cells"]], [&"no_route", &"cut", [2, 3], [Vector2i(6, 0), Vector2i(0, 7)]])
	var also_base: CustomMap = _map(_grid(["...1..2", "o..#..#", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "3.o.o.."]))
	assert_eq(_codes(also_base).has("no_route cut"), false, "not checked when code 1 found something")
	var also_entrance: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "3.oBo.."]))
	assert_eq(_codes(also_entrance), ["entrances gap"], "nor when code 2 found something")
	var wide_cut: CustomMap = _map(_grid(["...1..2", "o..##.#", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	assert_eq(_codes(wide_cut), ["wide_road block", "no_route cut"], "but still after code 3")


func test_spot_and_socket_counts() -> void:
	var spots: Array = ["...1..."]
	for r: int in 10:
		spots.append(".o.#.o." if r < 4 else "oo.#.oo")
	spots.append("...B...")
	assert_eq(_codes(_map({"grid": spots, "gates": 0})), [], "32 spots")
	spots[1] = "oo.#.oo"
	var entry: Dictionary = _first(_map({"grid": spots, "gates": 0}))
	assert_eq([entry["code"], entry["case"], entry["count"], entry["limit"]], [&"spots", &"many", 34, 32])
	var sockets: Array = ["...1...", "o..G..o", "...G...", "...G...", "...G...", "...G...", "...G...", "...G...", "...G...", "...#...", "...B..."]
	assert_eq(_codes(_map({"grid": sockets, "gates": 3})), [], "8 sockets")
	sockets[9] = "...G..."
	entry = _first(_map({"grid": sockets, "gates": 3}))
	assert_eq([entry["code"], entry["case"], entry["count"], entry["limit"]], [&"sockets", &"many", 9, 8])
	var short: CustomMap = _map({"gates": 3})
	entry = _first(short)
	assert_eq([entry["code"], entry["case"], entry["count"], entry["limit"]], [&"sockets", &"short", 2, 3])


func test_stump_cases() -> void:
	var lone: CustomMap = _map(_grid(["...1...", "o..#..o", ".##P##.", ".G.o.#.", ".#...#.", ".#.o.G.", ".##Q##.", "..oBo.."]))
	var entry: Dictionary = _first(lone)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"stumps", &"lone", [Vector2i(3, 2)]], "the first lone letter")
	var three: CustomMap = _map(_grid(["...1...", "o..#..o", ".#P#P#.", ".G.o.#.", ".#...#.", ".#.o.P.", ".#####.", "..oBo.."]))
	assert_eq(_first(three)["cells"], [Vector2i(2, 2), Vector2i(4, 2), Vector2i(5, 5)] as Array[Vector2i])
	var touch: CustomMap = _map(_grid(["...1...", "o..#..o", ".#PP##.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(touch)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"stumps", &"touch", [Vector2i(2, 2), Vector2i(3, 2)]])
	var pair: CustomMap = _map(_grid(["...1...", "o..#..o", ".#P###.", ".G.o.#.", ".#...#.", ".#.o.G.", ".###P#.", "..oBo.."]))
	assert_eq(_codes(pair), [], "a good pair")


func test_tunnel_bridge_and_slide_codes_take_mapshape_s_first_entry() -> void:
	var tunnel: CustomMap = _map(_grid(["...1...", "o..#..o", ".##T##.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	var entry: Dictionary = _first(tunnel)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"tunnels", &"shape", [Vector2i(3, 2)]], "a fork")
	var straight: CustomMap = _map(_grid(["...1...", "o..T..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	assert_eq(_codes(straight), [], "a good tunnel")
	var socket: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".T...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(socket)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"tunnels", &"socket", [Vector2i(1, 4), Vector2i(1, 3)]])
	var bridge: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#.X.#.", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(bridge)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"bridges", &"sides", [Vector2i(3, 4)]])
	var slide: CustomMap = _map(_grid(["...1...", "o..v..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]))
	entry = _first(slide)
	assert_eq([entry["code"], entry["case"], entry["cells"]], [&"slides", &"run", [Vector2i(3, 1)]])
	var all: CustomMap = _map(_grid(["...1...", "o..#.Xo", ".#####.", ".G.o.#.", ".#.T.#.", ".#.o.G.", ".#>###.", "..oBo.."]))
	assert_eq(_codes(all), ["tunnels shape", "bridges sides", "slides run"], "one entry for each code")


func test_tower_and_tier_cases() -> void:
	var unlocked_now: Dictionary = _all()
	unlocked_now["towers"] = [&"sling_post"]
	unlocked_now["top_tier"] = 4
	var entry: Dictionary = _first(_map(), unlocked_now)
	assert_eq([entry["code"], entry["case"], entry["id"]], [&"towers", &"locked", &"pumpkin_catapult"])
	var unknown: Dictionary = _first(_map({"towers": ["sling_post", "future_tower"]}))
	assert_eq([unknown["code"], unknown["case"], unknown["id"]], [&"towers", &"locked", &"future_tower"], "an unknown id is locked")
	var tier: Array[Dictionary] = _map({"top_tier": 6, "towers": ["sling_post"]}).problems(_catalog(), unlocked_now)
	assert_eq([tier[0]["code"], tier[0]["case"], tier[0]["count"], tier[0]["limit"]], [&"tiers", &"locked", 6, 4])
	assert_eq(_codes(_map({"top_tier": 4, "towers": ["sling_post"]}), unlocked_now), [])


## Bart, 2026-12-03: above tier 3 a map offers at most 12 tower types, as a campaign level
## does (15.11, 15.13). The real catalog has fewer, so these tests add copies of the Sling Post.
func test_at_most_12_towers_above_tier_3() -> void:
	assert_eq(CustomMap.MAX_HIGH_TIER_TOWERS, 12)
	var wide: Catalog = _wide_catalog()
	var ids: Array = _wide_ids(wide)
	assert_eq(ids.size(), _wide_size(), "the real towers plus copies, no id repeated")
	assert_true(ids.size() >= WIDE, "%d types" % ids.size())
	var twelve: Array = ids.slice(0, 12)
	var thirteen: Array = ids.slice(0, 13)
	for tier: int in [4, 5, 6]:
		assert_eq(_wide_codes(_map({"top_tier": tier, "towers": twelve}), wide), [], "12 at tier %d" % tier)
		var found: Array[Dictionary] = _map({"top_tier": tier, "towers": thirteen}).problems(wide, _wide_unlocked(wide))
		assert_eq(found.size(), 1, "13 at tier %d: %s" % [tier, found])
		if found.is_empty():
			continue
		var entry: Dictionary = found[0]
		assert_eq(entry.keys().size(), 9, "every key")
		assert_eq([entry["code"], entry["case"], entry["count"], entry["limit"]], [&"towers", &"many", 13, 12], "13 at tier %d" % tier)
		assert_eq([entry["cells"], entry["wave"], entry["entrances"], entry["id"], entry["feature"]],
				[[] as Array[Vector2i], 0, [] as Array[int], &"", &""], "unused keys at their defaults")
	var all_of_them: Array[Dictionary] = _map({"top_tier": 6, "towers": ids}).problems(wide, _wide_unlocked(wide))
	assert_eq(all_of_them[0]["count"] if not all_of_them.is_empty() else 0, ids.size(), "the count is every type offered")
	for list: Array in [thirteen, ids]:
		assert_eq(_wide_codes(_map({"top_tier": 3, "towers": list}), wide), [], "%d at tier 3" % list.size())


func test_too_many_towers_comes_after_locked_and_before_tiers() -> void:
	var wide: Catalog = _wide_catalog()
	var ids: Array = _wide_ids(wide)
	var unlocked_now: Dictionary = _wide_unlocked(wide)
	unlocked_now["towers"] = (unlocked_now["towers"] as Array).slice(1)
	assert_eq(_wide_codes(_map({"top_tier": 4, "towers": ids}), wide, unlocked_now), ["towers locked"], "one entry for the code, locked first")
	unlocked_now = _wide_unlocked(wide)
	unlocked_now["top_tier"] = 3
	assert_eq(_wide_codes(_map({"top_tier": 4, "towers": ids}), wide, unlocked_now), ["towers many", "tiers locked"])
	var blank: CustomMap = _map({"top_tier": 6, "towers": ids})
	blank.grid = PackedStringArray([".......", ".......", ".......", ".......", ".......", ".......", ".......", "......."])
	assert_eq(_wide_codes(blank, wide), ["base none", "entrances none", "spots none", "sockets short", "towers many", "waves entrance"])


func test_an_older_map_with_20_towers_loads_and_reports_the_cap() -> void:
	var wide: Catalog = _wide_catalog()
	var twenty: Array = _wide_ids(wide).slice(0, 20)
	assert_eq(twenty.size(), 20, "the wide catalog has 20 to offer")
	var map: CustomMap = _map({"top_tier": 6, "towers": twenty})
	assert_not_null(map, "the load check keeps its own ceiling")
	if map == null:
		return
	assert_eq(map.towers.size(), 20)
	var found: Array[Dictionary] = map.problems(wide, _wide_unlocked(wide))
	assert_eq(found.size(), 1, str(found))
	if found.is_empty():
		return
	assert_eq([found[0]["code"], found[0]["case"], found[0]["count"], found[0]["limit"]], [&"towers", &"many", 20, 12])
	map.towers = map.towers.slice(0, 12)
	assert_eq(map.problems(wide, _wide_unlocked(wide)), [] as Array[Dictionary], "fixed by allowing 12")
	assert_eq(_codes(_map({"top_tier": 6})), [], "the example map's 2 towers at tier 6")


func test_wave_and_creature_cases() -> void:
	var empty: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]}, {"strength": 100, "groups": []}]})
	var entry: Dictionary = _first(empty)
	assert_eq([entry["code"], entry["case"], entry["wave"]], [&"waves", &"empty", 2])
	var from_c: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]}, {"strength": 100, "groups": [_group("scamp", 1), _group("pip", 1, 3)]}]})
	entry = _first(from_c)
	assert_eq([entry["code"], entry["case"], entry["wave"], entry["entrances"]], [&"waves", &"entrance", 2, [3]])
	var unlocked_now: Dictionary = _all()
	unlocked_now["creatures"] = [&"scamp"]
	var locked: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]}, {"strength": 100, "groups": [_group("scamp", 1), _group("gleamer", 1)]}]})
	entry = _first(locked, unlocked_now)
	assert_eq([entry["code"], entry["case"], entry["wave"], entry["id"]], [&"creatures", &"locked", 2, &"gleamer"])
	var unknown: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("future_creature", 1)]}]})
	entry = _first(unknown)
	assert_eq([entry["code"], entry["case"], entry["wave"], entry["id"]], [&"creatures", &"locked", 1, &"future_creature"])


func test_feature_case_marks_every_tile_of_its_kind() -> void:
	var unlocked_now: Dictionary = _all()
	unlocked_now["chars"] = CustomMap.PLAIN + "T"
	var map: CustomMap = _map(_grid(["...1...", "o..#..o", ".#####.", ".G.o.v.", ".#...v.", ".#.o.G.", ".#####.", "..oBo.."]))
	var found: Array[Dictionary] = map.problems(_catalog(), unlocked_now)
	assert_eq(found.size(), 1, str(found))
	assert_eq([found[0]["code"], found[0]["case"], found[0]["feature"], found[0]["cells"]],
			[&"features", &"locked", &"slide", [Vector2i(5, 3), Vector2i(5, 4)]])


func test_the_editor_limits_at_and_past_each() -> void:
	var cases: Array = [
		["grumblesack", 2, 3, &"bosses", &""],
		["mender", 20, 21, &"creature", &"mender"],
		["hootling", 6, 7, &"creature", &"hootling"],
		["mistwisp", 6, 7, &"creature", &"mistwisp"],
	]
	for item: Array in cases:
		var at: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group(item[0], item[1])]}]})
		assert_eq(_codes(at), [], "%s at %d" % [item[0], item[1]])
		var past: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]}, {"strength": 100, "groups": [_group(item[0], item[1]), _group(item[0], 1)]}]})
		var entry: Dictionary = _first(past)
		assert_eq([entry["code"], entry["case"], entry["wave"], entry["id"], entry["count"], entry["limit"]],
				[&"limits", item[3], 2, item[4], item[2], item[1]], item[0])
	var two_bosses: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("grumblesack", 1), _group("moon_moth", 2)]}]})
	assert_eq(_first(two_bosses)["count"], 3, "bosses of every kind add up")
	var order: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("hootling", 7)]}, {"strength": 100, "groups": [_group("mender", 21)]}]})
	assert_eq(_first(order)["id"], &"mender", "menders are tried first, through every wave")
	var bosses_first: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("mender", 21)]}, {"strength": 100, "groups": [_group("old_tusk", 3)]}]})
	assert_eq(_first(bosses_first)["case"], &"bosses")
	assert_eq(CustomMap.WAVE_LIMITS.keys(), [&"mender", &"hootling", &"mistwisp", &"potlid", &"drumkin"])


## docs/ARCHITECTURE.md 15.24 (S18): at most 6 Potlids a wave, tried after the Mistwisp, on
## a catalog that holds the Potlid (region11_fixtures.gd, until E11.1 brings it to data/).
func test_potlids_have_a_wave_limit_and_stay_inside_max_auras() -> void:
	var cat: Catalog = Region11Fx.catalog()
	assert_not_null(cat)
	if cat == null:
		return
	assert_eq(CustomMap.WAVE_LIMITS[&"potlid"], 6)
	var open: Dictionary = {"towers": cat.tower_ids(), "creatures": cat.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}
	var at: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("potlid", 6), _group("kettlehump", 2)]},
		{"strength": 100, "groups": [_group("potlid", 6), _group("kettlehump", 2)]}]})
	assert_eq(at.problems(cat, open), [] as Array[Dictionary], "two waves of 6 Potlids and 2 Kettlehumps can be played")
	var made: LevelData = LevelData.from_data(at.level_data(cat), cat)
	assert_not_null(made)
	if made != null:
		assert_not_null(Battle.create(made, cat, false, []), "16 lenders at once, inside MAX_AURAS")
	var past: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]},
		{"strength": 100, "groups": [_group("potlid", 6), _group("potlid", 1)]}]})
	var found: Array[Dictionary] = past.problems(cat, open)
	assert_false(found.is_empty())
	if not found.is_empty():
		assert_eq([found[0]["code"], found[0]["case"], found[0]["wave"], found[0]["id"], found[0]["count"], found[0]["limit"]],
				[&"limits", &"creature", 2, &"potlid", 7, 6])
	var order: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("potlid", 7)]},
		{"strength": 100, "groups": [_group("mistwisp", 7)]}]})
	found = order.problems(cat, open)
	assert_eq(found[0]["id"] if not found.is_empty() else &"", &"mistwisp", "the Mistwisp is tried first")


## docs/ARCHITECTURE.md 15.24 (S19): at most 6 Drumkins a wave, tried after the Potlid, on a
## catalog that holds both (region12_fixtures.gd, until E12.1 brings them to data/). Two
## waves of 6 Potlids, 6 Drumkins and 2 drumming bosses stay inside MAX_AURAS.
func test_drumkins_have_a_wave_limit_and_stay_inside_max_auras() -> void:
	var cat: Catalog = Region12Fx.catalog()
	assert_not_null(cat)
	if cat == null:
		return
	assert_eq(CustomMap.WAVE_LIMITS[&"drumkin"], 6)
	var open: Dictionary = {"towers": cat.tower_ids(), "creatures": cat.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}
	var full: Array = [_group("potlid", 6), _group("drumkin", 6), _group("boomtum", 2)]
	var at: CustomMap = _map({"waves": [{"strength": 100, "groups": full}, {"strength": 100, "groups": full.duplicate(true)}]})
	assert_eq(at.problems(cat, open), [] as Array[Dictionary], "two waves of 6 Potlids, 6 Drumkins and 2 Boomtums can be played")
	var made: LevelData = LevelData.from_data(at.level_data(cat), cat)
	assert_not_null(made)
	if made != null:
		assert_true(made.tower_damage, "Boomtum bursts, so the map has tower damage")
		assert_not_null(Battle.create(made, cat, false, []), "28 lenders and drummers at once, inside MAX_AURAS")
	var past: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]},
		{"strength": 100, "groups": [_group("drumkin", 6), _group("drumkin", 1)]}]})
	var found: Array[Dictionary] = past.problems(cat, open)
	assert_false(found.is_empty())
	if not found.is_empty():
		assert_eq([found[0]["code"], found[0]["case"], found[0]["wave"], found[0]["id"], found[0]["count"], found[0]["limit"]],
				[&"limits", &"creature", 2, &"drumkin", 7, 6])
	var order: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("drumkin", 7)]},
		{"strength": 100, "groups": [_group("potlid", 7)]}]})
	found = order.problems(cat, open)
	assert_eq(found[0]["id"] if not found.is_empty() else &"", &"potlid", "the Potlid is tried first")


func test_crowded_counts_splits() -> void:
	var at: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("puffball", 30)]}]})
	assert_eq(_codes(at), [], "30 Puffballs are 120")
	var past: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", 1)]}, {"strength": 100, "groups": [_group("puffball", 30), _group("scamp", 1)]}]})
	var entry: Dictionary = _first(past)
	assert_eq([entry["code"], entry["case"], entry["wave"], entry["count"], entry["limit"]], [&"crowded", &"spawn", 2, 121, 120])
	var big: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("scamp", CustomMap.GROUP_MAX + 1)]}]})
	assert_eq(_codes(big), ["crowded spawn"], "past the stepper's 120")


func test_the_last_step_runs_only_on_an_empty_list() -> void:
	var nameless: CustomMap = _map()
	nameless.name = ""
	assert_eq(_codes(nameless), ["invalid level"], "a map the level check refuses")
	nameless.towers = []
	assert_eq(_codes(nameless), ["towers none"], "with another problem the last step does not run")
	var bad_grid: CustomMap = _map()
	bad_grid.grid = PackedStringArray(["..."])
	assert_eq(_codes(bad_grid), ["invalid level"], "a grid of_grid refuses")
	var healers: Catalog = SimFx.catalog_with_enemy("pip", {"heal": 8, "heal_reach": 150, "heal_ms": 2000})
	var crowded: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("pip", 25)]}, {"strength": 100, "groups": [_group("pip", 25)]}]})
	var unlocked_now: Dictionary = {"towers": healers.tower_ids(), "creatures": healers.enemy_ids(), "chars": CustomMap.CHARS, "top_tier": 6}
	var found: Array[Dictionary] = crowded.problems(healers, unlocked_now)
	assert_eq(found.size(), 1)
	assert_eq([found[0]["code"], found[0]["case"]], [&"crowded", &"save"], "50 healers at once cannot be saved")
	var fine: CustomMap = _map({"waves": [{"strength": 100, "groups": [_group("pip", 20)]}, {"strength": 100, "groups": [_group("pip", 20)]}]})
	assert_eq(fine.problems(healers, unlocked_now), [] as Array[Dictionary], "40 healers can")


# level_data, matches and tower damage

func test_level_data_makes_a_level() -> void:
	var map: CustomMap = _map()
	var data: Dictionary = map.level_data(_catalog())
	assert_eq([data["format"], data["id"], data["name"], data["strength"], data["star3"]], [1, "map_3", "Two Hills", 100, {"kind": "no_lives_lost"}])
	assert_false(data.has("top_tier"), "top tier 3 is not written")
	assert_false(data.has("tower_damage"))
	assert_false(data.has("best"))
	assert_false(data.has("hint"))
	var level: LevelData = LevelData.from_data(data, _catalog())
	assert_not_null(level)
	assert_eq(level.top_tier, 3)
	assert_eq(_map({"top_tier": 5}).level_data(_catalog())["top_tier"], 5)
	var fresh: CustomMap = _map()
	fresh.id = &""
	assert_eq(fresh.level_data(_catalog())["id"], "map_0", "a map never saved")


func test_level_data_sets_tower_damage_from_the_creatures() -> void:
	var damage: Catalog = DamageFx.catalog()
	var towers: Array = DamageFx.towers_with_health(damage).slice(0, 2)
	for enemy: String in ["test_biter", "test_puffbiter", "test_biter_boss", "test_moth_mother"]:
		var map: CustomMap = _map({"towers": towers, "waves": [{"strength": 100, "groups": [_group("scamp", 2), _group(enemy, 1)]}]})
		var data: Dictionary = map.level_data(damage)
		assert_eq(data.get("tower_damage", false), true, enemy)
		assert_not_null(LevelData.from_data(data, damage), enemy)
	var calm: CustomMap = _map({"towers": towers})
	assert_false(calm.level_data(damage).has("tower_damage"))


func test_matches_the_same_play_content_only() -> void:
	var map: CustomMap = _map()
	var level: LevelData = LevelData.from_data(map.level_data(_catalog()), _catalog())
	assert_true(map.matches(level, _catalog()), "equal")
	map.name = "Renamed"
	assert_true(map.matches(level, _catalog()), "after a rename")
	map.best = 9
	assert_true(map.matches(level, _catalog()), "the best is not play content")
	var changes: Array[Callable] = [
		func(m: CustomMap) -> void: m.start_gold = 350,
		func(m: CustomMap) -> void: m.gates = 2,
		func(m: CustomMap) -> void: m.top_tier = 4,
		func(m: CustomMap) -> void: m.towers = [&"sling_post"],
		func(m: CustomMap) -> void: m.grid[1] = "...#..o",
		func(m: CustomMap) -> void: m.waves[0]["strength"] = 110,
		func(m: CustomMap) -> void: m.waves[0]["groups"][0]["count"] = 7,
		func(m: CustomMap) -> void: m.id = &"map_4",
		func(m: CustomMap) -> void: m.id = &"",
	]
	for i: int in changes.size():
		var changed: CustomMap = _map()
		changes[i].call(changed)
		assert_false(changed.matches(level, _catalog()), "change %d" % i)
	assert_false(map.matches(null, _catalog()))
	var broken: CustomMap = _map()
	broken.towers = []
	assert_false(broken.matches(level, _catalog()), "a map that makes no level")


# Unlocks, new maps and Copy a level

func test_unlocked_follows_cleared_levels_in_campaign_order() -> void:
	var game: GameData = _real()
	var progress: Progress = Progress.new()
	var none: Dictionary = CustomMap.unlocked(game, progress)
	assert_eq(none, {"towers": [] as Array[StringName], "creatures": [] as Array[StringName], "chars": CustomMap.PLAIN, "top_tier": 3})
	progress.record_level(&"r2_l2", 1)
	progress.record_level(&"r1_l1", 1)
	progress.record_level(&"r1_l2", 6)                  # stars 2 and 3 but not cleared
	progress.record_twist(&"r5_l1")
	var some: Dictionary = CustomMap.unlocked(game, progress)
	var expected_towers: Array[StringName] = []
	var expected_creatures: Array[StringName] = []
	for id: StringName in [&"r1_l1", &"r2_l2"]:
		for tower: StringName in game.levels[id].towers:
			if not expected_towers.has(tower):
				expected_towers.append(tower)
		for wave: WaveData in game.levels[id].waves:
			for group: WaveGroup in wave.groups:
				if not expected_creatures.has(group.enemy):
					expected_creatures.append(group.enemy)
	assert_eq(some["towers"], expected_towers)
	assert_eq(some["towers"].slice(0, 2), [&"sling_post", &"pumpkin_catapult"] as Array[StringName])
	assert_true((some["towers"] as Array).has(&"lullaby_bell"))
	assert_eq(some["creatures"], expected_creatures)
	assert_eq(some["chars"], CustomMap.PLAIN, "a Twist adds nothing")
	progress.record_level(&"r7_l1", 1)
	progress.record_level(&"r5_l1", 1)
	assert_eq(CustomMap.unlocked(game, progress)["chars"], CustomMap.PLAIN + "T^v<>", "features whole, in FEATURES order")
	for id: StringName in game.levels:
		progress.record_level(id, 1)
	var every: Dictionary = CustomMap.unlocked(game, progress)
	assert_eq(every["chars"], CustomMap.CHARS)
	assert_false((every["creatures"] as Array).has(&"puff"), "the Puff only comes out of Puffballs")
	var highest: int = 3
	for id: StringName in game.levels:
		highest = maxi(highest, game.levels[id].top_tier)
	assert_eq(every["top_tier"], highest, "the highest top tier of the campaign")
	assert_eq(highest, 6, "region 9 levels upgrade through 6 tiers")


func test_unlocked_takes_the_highest_top_tier() -> void:
	var game: GameData = GameData.new()
	game.catalog = _catalog()
	var ids: Array[StringName] = []
	for tier: int in [4, 6, 5]:
		var data: Dictionary = _data({"top_tier": tier}).duplicate(true)
		var map: CustomMap = _load(data)
		map.id = StringName("map_%d" % tier)
		var level: LevelData = LevelData.from_data(map.level_data(game.catalog), game.catalog)
		game.levels[level.id] = level
		ids.append(level.id)
	game.campaign = [{"id": &"test", "name": "Test", "levels": ids}]
	var progress: Progress = Progress.new()
	progress.record_level(&"map_4", 1)
	assert_eq(CustomMap.unlocked(game, progress)["top_tier"], 4)
	progress.record_level(&"map_5", 1)
	assert_eq(CustomMap.unlocked(game, progress)["top_tier"], 5)
	progress.record_level(&"map_6", 1)
	assert_eq(CustomMap.unlocked(game, progress)["top_tier"], 6)
	assert_eq(CustomMap.unlocked(null, progress)["top_tier"], 3)


func test_new_map_defaults() -> void:
	var unlocked_now: Dictionary = {"towers": [&"sling_post", &"pumpkin_catapult"], "creatures": [&"scamp"], "chars": CustomMap.PLAIN, "top_tier": 5}
	var map: CustomMap = CustomMap.new_map("My map 1", unlocked_now)
	assert_eq([map.id, map.name, map.grid.size(), map.start_gold, map.gates, map.top_tier, map.best], [&"", "My map 1", 11, 300, 0, 5, -1])
	for line: String in map.grid:
		assert_eq(line, ".......")
	assert_eq(map.towers, [&"sling_post", &"pumpkin_catapult"] as Array[StringName])
	assert_eq(map.waves.size(), 1)
	assert_eq(JSON.stringify(map.to_data()["waves"], "", true), JSON.stringify([{"strength": 100, "groups": [{"enemy": "scamp", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1500}]}], "", true))
	(unlocked_now["towers"] as Array).clear()
	assert_eq(map.towers.size(), 2, "the towers are the map's own copy")
	map.id = &"map_1"
	assert_not_null(CustomMap.from_data(JSON.parse_string(JSON.stringify(map.to_data()))), "a new map loads")


## DM, 2026-12-03: with more than 12 towers unlocked a new map starts at tier 3, every
## tower allowed, so it starts inside the cap. With 12 or fewer it takes the unlocked tier.
func test_a_new_map_starts_inside_the_tower_cap() -> void:
	var wide: Catalog = _wide_catalog()
	var ids: Array[StringName] = wide.tower_ids()
	assert_true(ids.size() >= WIDE, "%d types" % ids.size())
	for size: int in [12, 13, WIDE, ids.size()]:
		var unlocked_now: Dictionary = {"towers": ids.slice(0, size), "creatures": [&"scamp"], "chars": CustomMap.PLAIN, "top_tier": 6}
		var map: CustomMap = CustomMap.new_map("Wide", unlocked_now)
		assert_eq(map.towers.size(), size, "every unlocked tower is allowed")
		assert_eq(map.top_tier, 6 if size <= CustomMap.MAX_HIGH_TIER_TOWERS else 3, "%d towers unlocked" % size)
		var codes: Array = _wide_codes(map, wide, _wide_unlocked(wide))
		assert_false(codes.has("towers many"), "%d towers: %s" % [size, codes])


func test_copy_a_level_on_every_campaign_level() -> void:
	var game: GameData = _real()
	var progress: Progress = Progress.new()
	var count: int = 0
	var tall: int = 0
	for region: Dictionary in game.campaign:
		for id: StringName in region["levels"]:
			progress.record_level(id, 1)
			var level: LevelData = game.levels[id]
			var map: CustomMap = CustomMap.from_level(level, level.name)
			if level.rows > CustomMap.ROWS_MAX:
				assert_null(map, "%s has %d rows, so it does not copy" % [id, level.rows])
				tall += 1
				continue
			assert_not_null(map, String(id))
			if map == null:
				continue
			count += 1
			assert_eq([map.name, map.start_gold, map.gates, map.top_tier, map.best, map.id], [level.name, level.start_gold, level.gates, level.top_tier, -1, &""], String(id))
			assert_true(map.top_tier <= LevelData.TOP_TIER_MIN or map.towers.size() <= CustomMap.MAX_HIGH_TIER_TOWERS, "%s within the tower cap" % id)
			for w: int in map.waves.size():
				assert_eq(map.waves[w]["strength"], level.waves[w].strength, "%s wave %d strength written out" % [id, w + 1])
			assert_eq(map.problems(game.catalog, CustomMap.unlocked(game, progress)), [] as Array[Dictionary], String(id))
			map.id = &"map_7"
			var loaded: CustomMap = CustomMap.from_data(JSON.parse_string(JSON.stringify(map.to_data())))
			assert_not_null(loaded, "%s copies to a map that loads" % id)
	assert_eq(count + tall, game.levels.size(), "every campaign level was tried")
	assert_true(count >= 48, "every level of regions 1 to 8 fits and copies: %d" % count)
	assert_true(tall > 0, "some region 9 levels are taller than a custom map")


func test_copy_a_level_refuses_what_the_map_maker_cannot_hold() -> void:
	var lines: PackedStringArray = PackedStringArray(GRID)
	while lines.size() < 14:
		lines.append(".......")
	assert_null(CustomMap.from_level(LevelData.of_grid(lines), "Tall"), "14 rows")
	assert_null(CustomMap.from_level(null, "None"))
	var level: LevelData = LevelData.of_grid(PackedStringArray(GRID))
	assert_not_null(CustomMap.from_level(level, "Short"))
	level.grid[2] = ".##H##."
	assert_null(CustomMap.from_level(level, "Hill"), "a character outside PLAIN and FEATURES")


# Size (15.16)

func test_a_map_at_every_cap_stays_under_64_kb() -> void:
	var id: String = "a" + "_".repeat(31)
	var groups: Array = []
	for g: int in CustomMap.MAX_GROUPS:
		groups.append(_group(id, 200, 4, 600000, 60000))
	var waves: Array = []
	for w: int in CustomMap.MAX_WAVES:
		waves.append({"strength": 1000, "groups": groups})
	var towers: Array = []
	for t: int in LevelData.MAX_TOWER_KINDS:
		towers.append("t%02d" % t + "_".repeat(29))
	var lines: Array = []
	for r: int in CustomMap.ROWS_MAX:
		lines.append("TX^v<>P")
	var map: CustomMap = _map({"id": "map_50", "name": "x".repeat(24), "grid": lines, "start_gold": 100000, "gates": 3,
			"top_tier": 6, "towers": towers, "waves": waves, "best": Battle.SCORE_MAX})
	assert_not_null(map)
	var text: String = JsonFile.to_text(map.to_data())
	assert_true(text.length() < SaveStore.MAP_CAP, str(text.length()))
	print("  a custom map at every cap: %d bytes" % text.length())
