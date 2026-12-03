# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name CustomMap
extends RefCounted
## One map the player made, saved in user://maps/map_<n>.json (docs/ARCHITECTURE.md 15.9;
## RULES 20; CUSTOM_MAPS.md). Made of the level shape's own keys (2.4), so it becomes a level
## by adding fixed keys. from_data is the load check and accepts a map still being made;
## problems() is the play check.

const FORMAT: int = 1
const MAX_MAPS: int = 50
const NAME_MAX: int = 24
const ROWS_MIN: int = 8
const ROWS_MAX: int = 13
const MAX_WAVES: int = 40
const MAX_GROUPS: int = 8
const GROUP_MAX: int = 120
const BOSS_GROUP_MAX: int = 2
const MAX_BOSSES: int = 2
## The most tower types a map may offer when its top tier is above 3, as on a campaign
## level, so the atlas stays sharp (15.11, 15.13; Bart, 2026-12-03). problems() checks it,
## not from_data, so an older map with more still loads and can be fixed.
const MAX_HIGH_TIER_TOWERS: int = 12
## The most of each creature one wave may bring, tried in this order (docs/ARCHITECTURE.md
## 15.9, 15.24). Two waves of them, with 4 bosses, stay inside Battle's at once ceilings:
## MAX_HEALERS, MAX_WAKERS and MAX_AURAS (12 Potlids, 12 Drumkins and 4 bosses at most lend
## armor or drum: 28 of 40).
const WAVE_LIMITS: Dictionary[StringName, int] = {&"mender": 20, &"hootling": 6, &"mistwisp": 6, &"potlid": 6, &"drumkin": 6}
const CHARS: String = ".#Go1234BTX^v<>PQ"              # the grid characters a format 1 map may hold; never follows GRID_CHARS
const PLAIN: String = ".#Go1234B"                      # always unlocked
const FEATURES: Array[String] = ["T", "X", "^v<>", "PQ"]   # the features the map maker offers, each unlocked whole
## MapShape's codes the play check reads, in its order. A custom map holds no `H` and no `S`,
## so the hilltop and stones codes never apply to one, and the play check reads neither (15.20).
const SHAPE_CODES: Array[StringName] = [&"tunnels", &"bridges", &"slides"]
## The kind of each group in FEATURES, as problems() names it.
const FEATURE_KINDS: Array[StringName] = [&"tunnel", &"bridge", &"slide", &"stump"]
## The characters a name may hold besides letters and digits (CUSTOM_MAPS 1.5): the space
## and ' - . , ! ?, as character codes.
const NAME_MARK_CODES: Array[int] = [32, 39, 45, 46, 44, 33, 63]
const GOLD_MAX: int = 100000
const GATES_MAX: int = 3
## The group shape of 2.4, except entrance (15.9).
const GROUP_COUNT_MAX: int = 200
const AT_MS_MAX: int = 600000
const EVERY_MS_MAX: int = 60000
const STRENGTH_MIN: int = 50
const STRENGTH_MAX: int = 1000
const KEYS: PackedStringArray = ["format", "id", "name", "grid", "start_gold", "gates", "top_tier", "towers", "waves"]
const GROUP_KEYS: PackedStringArray = ["enemy", "count", "entrance", "at_ms", "every_ms"]

var id: StringName = &""                               # &"map_1" to &"map_50"; &"" until first saved
var name: String = ""
var grid: PackedStringArray = PackedStringArray()
var start_gold: int = 0
var gates: int = 0
var top_tier: int = LevelData.TOP_TIER_MIN             # 3 to 6
var towers: Array[StringName] = []
## The wave shape of 2.4 as plain checked data, every strength written out:
## {"strength": int, "groups": Array[Dictionary]}, each group {"enemy": StringName,
## "count": int, "entrance": int (1 to 4), "at_ms": int, "every_ms": int}.
var waves: Array[Dictionary] = []
var best: int = -1                                     # the best score; -1 for none


## CUSTOM_MAPS 1.4's defaults: 11 rows of scenery; one wave at strength 100 of 6 Scamps from
## entrance 1, at 0 ms, 1,500 ms apart; every unlocked tower; the unlocked top tier, or 3
## when more than MAX_HIGH_TIER_TOWERS towers are unlocked (DM, 2026-12-03); 300 gold; no
## gates; no best; id &"". The name goes through clean_name.
static func new_map(map_name: String, unlocked_now: Dictionary) -> CustomMap:
	var map: CustomMap = new()
	map.name = clean_name(map_name)
	for r: int in 11:
		map.grid.append(".......")
	map.start_gold = 300
	map.towers = _ids(unlocked_now.get("towers", null))
	map.top_tier = clampi(_whole(unlocked_now.get("top_tier", null)), LevelData.TOP_TIER_MIN, LevelData.TOP_TIER_MAX)
	if map.towers.size() > MAX_HIGH_TIER_TOWERS:
		map.top_tier = LevelData.TOP_TIER_MIN           # every tower stays allowed, and the map starts inside the cap
	map.waves = [{"strength": 100, "groups": [_group(&"scamp", 6, 1, 0, 1500)] as Array[Dictionary]}]
	return map


## Copy a level: its grid, starting gold, gates, top tier, towers and waves, each wave's
## strength written out; no hint, star rule or Twist. Null for a level of more than
## ROWS_MAX rows, or with a grid character outside PLAIN and FEATURES.
static func from_level(level: LevelData, map_name: String) -> CustomMap:
	if level == null or level.rows < ROWS_MIN or level.rows > ROWS_MAX or level.grid.size() != level.rows:
		return null
	for line: String in level.grid:
		for c: int in line.length():
			if CHARS.find(line[c]) < 0:
				return null
	var map: CustomMap = new()
	map.name = clean_name(map_name)
	map.grid = level.grid.duplicate()
	map.start_gold = level.start_gold
	map.gates = level.gates
	map.top_tier = level.top_tier
	map.towers = level.towers.duplicate()
	for wave: WaveData in level.waves:
		var groups: Array[Dictionary] = []
		for group: WaveGroup in wave.groups:
			groups.append(_group(group.enemy, group.count, group.entrance + 1,
					group.at_tick * Sim.MS_PER_TICK, group.every_ticks * Sim.MS_PER_TICK))
		map.waves.append({"strength": wave.strength, "groups": groups})
	return map


## Drops every character outside A to Z, a to z, 0 to 9 and NAME_MARKS, joins runs of
## spaces, trims both ends and cuts to NAME_MAX. Running it twice changes nothing more.
static func clean_name(text: String) -> String:
	var kept: String = ""
	for i: int in text.length():
		var c: int = text.unicode_at(i)
		var letter: bool = (c >= 65 and c <= 90) or (c >= 97 and c <= 122)
		var digit: bool = c >= 48 and c <= 57
		if not letter and not digit and not NAME_MARK_CODES.has(c):
			continue
		if c == 32 and kept.ends_with(" "):
			continue
		kept += char(c)
	return kept.strip_edges().left(NAME_MAX).strip_edges()


## &"map_1" to &"map_50", written with no leading zero.
static func is_map_id(value: Variant) -> bool:
	if not DataCheck.is_string(value):
		return false
	var text: String = String(value)
	if not text.begins_with("map_") or text.length() < 5 or text.length() > 6:
		return false
	var digits: String = text.substr(4)
	if not digits.is_valid_int():
		return false
	var n: int = digits.to_int()
	return n >= 1 and n <= MAX_MAPS and text == "map_%d" % n


## What the player has unlocked, from the campaign levels progress.cleared(), won on Normal
## or Relaxed (CUSTOM_MAPS 4.7). Twists add nothing. {"towers": Array[StringName],
## "creatures": Array[StringName], "chars": String, "top_tier": int}: towers and creatures
## in campaign order of first appearance; chars PLAIN plus each FEATURES group, whole, that a
## cleared grid uses; top_tier the highest among those levels, 3 when none is higher.
static func unlocked(game: GameData, progress: Progress) -> Dictionary:
	var tower_list: Array[StringName] = []
	var creature_list: Array[StringName] = []
	var used: Array[bool] = []
	used.resize(FEATURES.size())
	var tier: int = LevelData.TOP_TIER_MIN
	if game != null and progress != null:
		for region: Dictionary in game.campaign:
			for level_id: StringName in region["levels"]:
				var level: LevelData = game.levels.get(level_id, null)
				if level == null or not progress.cleared(level_id):
					continue
				for tower_id: StringName in level.towers:
					if not tower_list.has(tower_id):
						tower_list.append(tower_id)
				for wave: WaveData in level.waves:
					for group: WaveGroup in wave.groups:
						if not creature_list.has(group.enemy):
							creature_list.append(group.enemy)
				for f: int in FEATURES.size():
					for line: String in level.grid:
						for ch: int in FEATURES[f].length():
							if line.contains(FEATURES[f][ch]):
								used[f] = true
				tier = maxi(tier, level.top_tier)
	var chars: String = PLAIN
	for f: int in FEATURES.size():
		if used[f]:
			chars += FEATURES[f]
	return {"towers": tower_list, "creatures": creature_list, "chars": chars, "top_tier": tier}


## The play check (15.9): one entry for each code that applies, in the order of the table,
## each with every key: code, case, cells, wave, entrances, id, feature, count and limit.
## Empty means playable. unlocked_now is unlocked()'s Dictionary.
func problems(catalog: Catalog, unlocked_now: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var level: LevelData = LevelData.of_grid(grid)
	if level == null or catalog == null or catalog.rules == null:
		out.append(_problem(&"invalid", &"level"))
		return out
	_base_problem(out)
	_entrance_problem(level, out)
	var shape_ok: bool = out.is_empty()
	_wide_road_problem(level, out)
	_bottom_row_problem(out)
	if shape_ok:
		_route_problem(level, out)
	_count_problems(level, out)
	_stump_problem(out)
	var shapes: Array[Dictionary] = MapShape.problems(level)
	for code: StringName in SHAPE_CODES:
		for entry: Dictionary in shapes:
			if entry["code"] == code:
				var item: Dictionary = _problem(code, entry["case"])
				item["cells"] = (entry["cells"] as Array[Vector2i]).duplicate()
				out.append(item)
				break
	_tower_problems(catalog, unlocked_now, out)
	_wave_problems(catalog, unlocked_now, out)
	_feature_problem(unlocked_now, out)
	_limit_problem(catalog, out)
	_crowded_problem(catalog, out)
	if out.is_empty():
		var made: LevelData = LevelData.from_data(level_data(catalog), catalog)
		if made == null:
			out.append(_problem(&"invalid", &"level"))
		elif Battle.create(made, catalog, false, []) == null:
			out.append(_problem(&"crowded", &"save"))
	return out


## The level shape of 2.4: the play content plus "format", "id" ("map_0" for a map never
## saved), "name", "strength": 100, "star3" no_lives_lost, "top_tier" when above 3, and
## "tower_damage" when a creature its waves bring hurts towers. No hint and no Twist.
func level_data(catalog: Catalog) -> Dictionary:
	var out: Dictionary = _content()
	out["format"] = LevelData.FORMAT
	out["id"] = String(id) if id != &"" else "map_0"
	out["name"] = name
	out["strength"] = 100
	out["star3"] = {"kind": "no_lives_lost"}
	if top_tier <= LevelData.TOP_TIER_MIN:
		out.erase("top_tier")
	var hurts: bool = false
	if catalog != null:
		for wave: Dictionary in waves:
			for group: Variant in _groups_of(wave):
				if typeof(group) == TYPE_DICTIONARY and catalog.hurts_towers(_enemy_of(group)):
					hurts = true
	if hurts:
		out["tower_damage"] = true
	return out


## True when the level this map makes equals level in every key of to_data() but name.
func matches(level: LevelData, catalog: Catalog) -> bool:
	if level == null or catalog == null:
		return false
	var mine: LevelData = LevelData.from_data(level_data(catalog), catalog)
	if mine == null:
		return false
	var a: Dictionary = mine.to_data()
	var b: Dictionary = level.to_data()
	a.erase("name")
	b.erase("name")
	return JSON.stringify(a, "", true) == JSON.stringify(b, "", true)


## The file shape. best only when it is 0 or more.
func to_data() -> Dictionary:
	var out: Dictionary = _content()
	out["format"] = FORMAT
	out["id"] = String(id)
	out["name"] = name
	if best >= 0:
		out["best"] = best
	return out


## The load check (15.9). Null when anything is invalid: all or nothing. Unknown keys are
## ignored, so they drop at the next write.
static func from_data(data: Variant) -> CustomMap:
	if typeof(data) != TYPE_DICTIONARY:
		return null
	var top: Dictionary = data
	for key: String in KEYS:
		if not top.has(key):
			return null
	var chk: DataCheck = DataCheck.new("map")
	var map: CustomMap = new()
	chk.integer(top, "format", "", FORMAT, FORMAT)
	if not is_map_id(top["id"]):
		return null
	map.id = StringName(String(top["id"]))
	var name_value: Variant = top["name"]
	if typeof(name_value) != TYPE_STRING or String(name_value).is_empty() or clean_name(String(name_value)) != String(name_value):
		return null
	map.name = String(name_value)
	var lines: Array = chk.array(top, "grid", "", ROWS_MIN, ROWS_MAX)
	if lines.is_empty():
		return null
	for line: Variant in lines:
		if typeof(line) != TYPE_STRING or (line as String).length() != Sim.MAP_COLUMNS:
			return null
		for c: int in Sim.MAP_COLUMNS:
			if CHARS.find((line as String)[c]) < 0:
				return null
		map.grid.append(line)
	map.start_gold = chk.integer(top, "start_gold", "", 0, GOLD_MAX)
	map.gates = chk.integer(top, "gates", "", 0, GATES_MAX)
	map.top_tier = chk.integer(top, "top_tier", "", LevelData.TOP_TIER_MIN, LevelData.TOP_TIER_MAX, 1, LevelData.TOP_TIER_MIN)
	var tower_list: Array = chk.array(top, "towers", "", 0, LevelData.MAX_TOWER_KINDS)
	for i: int in tower_list.size():
		var tower_id: StringName = chk.ident_value(tower_list[i], "towers[%d]" % i)
		if map.towers.has(tower_id):
			chk.fail("towers[%d]" % i, "repeats")
		map.towers.append(tower_id)
	var wave_list: Array = chk.array(top, "waves", "", 0, MAX_WAVES)
	for w: int in wave_list.size():
		map.waves.append(_read_wave(wave_list[w], "waves[%d]" % w, chk))
	if top.has("best"):
		map.best = chk.integer(top, "best", "", 0, Battle.SCORE_MAX, 1, -1)
	if not chk.ok():
		return null
	return map


# The play check's codes, in the order of 15.9.

func _base_problem(out: Array[Dictionary]) -> void:
	var bases: Array[Vector2i] = _cells_of("B")
	if bases.is_empty():
		out.append(_problem(&"base", &"none"))
	elif bases.size() > 1:
		var item: Dictionary = _problem(&"base", &"many")
		item["cells"] = bases
		out.append(item)


func _entrance_problem(level: LevelData, out: Array[Dictionary]) -> void:
	var cells: Array[Vector2i] = _cells_of("1234")
	if cells.is_empty():
		out.append(_problem(&"entrances", &"none"))
		return
	for cell: Vector2i in cells:
		if cell.x != 0 and cell.x != Sim.MAP_COLUMNS - 1 and cell.y != 0 and cell.y != level.rows - 1:
			var item: Dictionary = _problem(&"entrances", &"edge")
			item["entrances"] = [_number_at(cell)] as Array[int]
			item["cells"] = [cell] as Array[Vector2i]
			out.append(item)
			return
	var highest: int = 0
	for cell: Vector2i in cells:
		highest = maxi(highest, _number_at(cell))
	for number: int in range(1, highest):
		if _cells_of(str(number)).is_empty():
			var item: Dictionary = _problem(&"entrances", &"gap")
			item["entrances"] = [number] as Array[int]
			out.append(item)
			return
	for cell: Vector2i in cells:
		var same: Array[Vector2i] = _cells_of(str(_number_at(cell)))
		if same.size() > 1:
			var item: Dictionary = _problem(&"entrances", &"twice")
			item["entrances"] = [_number_at(cell)] as Array[int]
			item["cells"] = same
			out.append(item)
			return


func _wide_road_problem(level: LevelData, out: Array[Dictionary]) -> void:
	for r: int in level.rows - 1:
		for c: int in Sim.MAP_COLUMNS - 1:
			var block: Array[Vector2i] = [Vector2i(c, r), Vector2i(c + 1, r), Vector2i(c, r + 1), Vector2i(c + 1, r + 1)]
			var all_road: bool = true
			for cell: Vector2i in block:
				all_road = all_road and level.is_road(cell)
			if all_road:
				var item: Dictionary = _problem(&"wide_road", &"block")
				item["cells"] = block
				out.append(item)
				return


## 2.4: a 13 row map's bottom row is scenery only.
func _bottom_row_problem(out: Array[Dictionary]) -> void:
	if grid.size() != ROWS_MAX:
		return
	var cells: Array[Vector2i] = []
	var bottom: String = grid[grid.size() - 1]
	for c: int in bottom.length():
		if bottom[c] != ".":
			cells.append(Vector2i(c, grid.size() - 1))
	if not cells.is_empty():
		var item: Dictionary = _problem(&"bottom_row", &"row")
		item["cells"] = cells
		out.append(item)


## With no gates, the entrances with no way home, by number. Only after codes 1 and 2
## found nothing, so the map has one home and entrances 1 to n, once each, on the edge.
func _route_problem(level: LevelData, out: Array[Dictionary]) -> void:
	var road: RoadMap = RoadMap.new(level)
	var dist: PackedInt32Array = road.distances([])
	var numbers: Array[int] = []
	var cells: Array[Vector2i] = []
	for i: int in level.entrances.size():
		var node: int = road.node_of(level.entrances[i])
		if node < 0 or node >= dist.size() or dist[node] < 0:
			numbers.append(i + 1)
			cells.append(level.entrances[i])
	if not numbers.is_empty():
		var item: Dictionary = _problem(&"no_route", &"cut")
		item["entrances"] = numbers
		item["cells"] = cells
		out.append(item)


## Codes 6 and 7: build spots and sockets.
func _count_problems(level: LevelData, out: Array[Dictionary]) -> void:
	if level.spots.is_empty():
		out.append(_problem(&"spots", &"none"))
	elif level.spots.size() > LevelData.MAX_SPOTS:
		out.append(_counted(&"spots", &"many", level.spots.size(), LevelData.MAX_SPOTS))
	if level.sockets.size() > LevelData.MAX_SOCKETS:
		out.append(_counted(&"sockets", &"many", level.sockets.size(), LevelData.MAX_SOCKETS))
	elif level.sockets.size() < gates:
		out.append(_counted(&"sockets", &"short", level.sockets.size(), gates))


func _stump_problem(out: Array[Dictionary]) -> void:
	var lone: Array[Vector2i] = []
	var touching: Array[Vector2i] = []
	for letter: String in ["P", "Q"]:
		var cells: Array[Vector2i] = _cells_of(letter)
		if cells.size() != 0 and cells.size() != 2:
			if lone.is_empty() or Sim.cell_before(cells[0], lone[0]):
				lone = cells
		elif cells.size() == 2 and absi(cells[0].x - cells[1].x) + absi(cells[0].y - cells[1].y) == 1:
			if touching.is_empty() or Sim.cell_before(cells[0], touching[0]):
				touching = cells
	if not lone.is_empty():
		var item: Dictionary = _problem(&"stumps", &"lone")
		item["cells"] = lone
		out.append(item)
	elif not touching.is_empty():
		var item: Dictionary = _problem(&"stumps", &"touch")
		item["cells"] = touching
		out.append(item)


## Codes 12 and 13. An id the catalog does not know is locked too. Code 12's cases in
## order: none, locked, then many (more than MAX_HIGH_TIER_TOWERS above tier 3).
func _tower_problems(catalog: Catalog, unlocked_now: Dictionary, out: Array[Dictionary]) -> void:
	var open_towers: Array[StringName] = _ids(unlocked_now.get("towers", null))
	if towers.is_empty():
		out.append(_problem(&"towers", &"none"))
	else:
		var locked: Dictionary = {}
		for tower_id: StringName in towers:
			if not catalog.has_tower(tower_id) or not open_towers.has(tower_id):
				locked = _problem(&"towers", &"locked")
				locked["id"] = tower_id
				break
		if not locked.is_empty():
			out.append(locked)
		elif top_tier > LevelData.TOP_TIER_MIN and towers.size() > MAX_HIGH_TIER_TOWERS:
			out.append(_counted(&"towers", &"many", towers.size(), MAX_HIGH_TIER_TOWERS))
	var open_tier: int = maxi(_whole(unlocked_now.get("top_tier", null)), LevelData.TOP_TIER_MIN)
	if top_tier > open_tier:
		out.append(_counted(&"tiers", &"locked", top_tier, open_tier))


## Codes 14 and 15.
func _wave_problems(catalog: Catalog, unlocked_now: Dictionary, out: Array[Dictionary]) -> void:
	if waves.is_empty():
		out.append(_problem(&"waves", &"none"))
	else:
		var found: Dictionary = {}
		for w: int in waves.size():
			if _groups_of(waves[w]).is_empty():
				found = _problem(&"waves", &"empty")
				found["wave"] = w + 1
				break
		if found.is_empty():
			for w: int in waves.size():
				for group: Variant in _groups_of(waves[w]):
					var number: int = _whole((group as Dictionary).get("entrance", null)) if typeof(group) == TYPE_DICTIONARY else 0
					if number < 1 or number > Sim.MAX_ENTRANCES or _cells_of(str(number)).is_empty():
						found = _problem(&"waves", &"entrance")
						found["wave"] = w + 1
						found["entrances"] = [number] as Array[int]
						break
				if not found.is_empty():
					break
		if not found.is_empty():
			out.append(found)
	var open_creatures: Array[StringName] = _ids(unlocked_now.get("creatures", null))
	for w: int in waves.size():
		for group: Variant in _groups_of(waves[w]):
			var enemy: StringName = _enemy_of(group)
			if not catalog.has_enemy(enemy) or not open_creatures.has(enemy):
				var item: Dictionary = _problem(&"creatures", &"locked")
				item["wave"] = w + 1
				item["id"] = enemy
				out.append(item)
				return


## Code 16: the first feature character in reading order that is not unlocked, with every
## tile of its kind.
func _feature_problem(unlocked_now: Dictionary, out: Array[Dictionary]) -> void:
	var chars_value: Variant = unlocked_now.get("chars", null)
	var open_chars: String = String(chars_value) if typeof(chars_value) == TYPE_STRING else PLAIN
	for line: String in grid:
		for c: int in line.length():
			var ch: String = line[c]
			if PLAIN.contains(ch) or open_chars.contains(ch):
				continue
			for f: int in FEATURES.size():
				if FEATURES[f].contains(ch):
					var item: Dictionary = _problem(&"features", &"locked")
					item["feature"] = FEATURE_KINDS[f]
					item["cells"] = _cells_of(FEATURES[f])
					out.append(item)
					return


## Code 17: bosses first, then each creature of WAVE_LIMITS in its order through the waves.
## They count a wave's own groups only.
func _limit_problem(catalog: Catalog, out: Array[Dictionary]) -> void:
	for w: int in waves.size():
		var bosses: int = 0
		for group: Variant in _groups_of(waves[w]):
			var type: EnemyType = catalog.enemy(_enemy_of(group))
			if type != null and type.boss:
				bosses += _count_of(group)
		if bosses > MAX_BOSSES:
			var item: Dictionary = _counted(&"limits", &"bosses", bosses, MAX_BOSSES)
			item["wave"] = w + 1
			out.append(item)
			return
	for enemy: StringName in WAVE_LIMITS:
		for w: int in waves.size():
			var count: int = 0
			for group: Variant in _groups_of(waves[w]):
				if _enemy_of(group) == enemy:
					count += _count_of(group)
			if count > WAVE_LIMITS[enemy]:
				var item: Dictionary = _counted(&"limits", &"creature", count, WAVE_LIMITS[enemy])
				item["wave"] = w + 1
				item["id"] = enemy
				out.append(item)
				return


## Code 18's first case: a wave that spawns more than LevelData.SPAWN_BOUND, counted as
## 2.4 counts, each splitter with what it splits into.
func _crowded_problem(catalog: Catalog, out: Array[Dictionary]) -> void:
	for w: int in waves.size():
		var total: int = 0
		for group: Variant in _groups_of(waves[w]):
			var type: EnemyType = catalog.enemy(_enemy_of(group))
			if type != null:
				total += _count_of(group) * (1 + type.split_count)
		if total > LevelData.SPAWN_BOUND:
			var item: Dictionary = _counted(&"crowded", &"spawn", total, LevelData.SPAWN_BOUND)
			item["wave"] = w + 1
			out.append(item)
			return


# Helpers.

## An entry with every key at its default.
static func _problem(code: StringName, case: StringName) -> Dictionary:
	return {
		"code": code, "case": case, "cells": [] as Array[Vector2i], "wave": 0,
		"entrances": [] as Array[int], "id": &"", "feature": &"", "count": 0, "limit": 0,
	}


static func _counted(code: StringName, case: StringName, count: int, limit: int) -> Dictionary:
	var item: Dictionary = _problem(code, case)
	item["count"] = count
	item["limit"] = limit
	return item


static func _group(enemy: StringName, count: int, entrance: int, at_ms: int, every_ms: int) -> Dictionary:
	return {"enemy": enemy, "count": count, "entrance": entrance, "at_ms": at_ms, "every_ms": every_ms}


## Every cell holding any of the characters, in reading order.
func _cells_of(chars: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: int in grid.size():
		var line: String = grid[r]
		for c: int in line.length():
			if chars.contains(line[c]):
				out.append(Vector2i(c, r))
	return out


func _number_at(cell: Vector2i) -> int:
	return grid[cell.y].unicode_at(cell.x) - 48


## The play content as file data: everything in to_data() but format, id, name and best.
func _content() -> Dictionary:
	var grid_out: Array = []
	for line: String in grid:
		grid_out.append(line)
	var tower_out: Array = []
	for tower_id: StringName in towers:
		tower_out.append(String(tower_id))
	var wave_out: Array = []
	for wave: Dictionary in waves:
		var group_out: Array = []
		for group: Variant in _groups_of(wave):
			if typeof(group) != TYPE_DICTIONARY:
				continue
			var item: Dictionary = group
			group_out.append({
				"enemy": String(_enemy_of(item)), "count": _whole(item.get("count", null)),
				"entrance": _whole(item.get("entrance", null)), "at_ms": _whole(item.get("at_ms", null)),
				"every_ms": _whole(item.get("every_ms", null)),
			})
		wave_out.append({"strength": _whole(wave.get("strength", null)), "groups": group_out})
	return {
		"grid": grid_out, "start_gold": start_gold, "gates": gates, "top_tier": top_tier,
		"towers": tower_out, "waves": wave_out,
	}


static func _read_wave(value: Variant, path: String, chk: DataCheck) -> Dictionary:
	var wave: Dictionary = {"strength": 100, "groups": [] as Array[Dictionary]}
	if typeof(value) != TYPE_DICTIONARY or not (value as Dictionary).has("groups"):
		chk.fail(path, "must be a wave")
		return wave
	var item: Dictionary = value
	wave["strength"] = chk.integer(item, "strength", path, STRENGTH_MIN, STRENGTH_MAX, 1, 100)
	var groups: Array[Dictionary] = []
	var group_list: Array = chk.array(item, "groups", path, 0, MAX_GROUPS)
	for g: int in group_list.size():
		var group_path: String = "%s.groups[%d]" % [path, g]
		var raw: Variant = group_list[g]
		if typeof(raw) != TYPE_DICTIONARY:
			chk.fail(group_path, "must be a group")
			continue
		var data: Dictionary = raw
		for key: String in GROUP_KEYS:
			if not data.has(key):
				chk.fail(group_path, "is missing %s" % key)
		groups.append(_group(
			chk.ident(data, "enemy", group_path),
			chk.integer(data, "count", group_path, 1, GROUP_COUNT_MAX, 1, 1),
			chk.integer(data, "entrance", group_path, 1, Sim.MAX_ENTRANCES, 1, 1),
			chk.integer(data, "at_ms", group_path, 0, AT_MS_MAX, Sim.MS_PER_TICK),
			chk.integer(data, "every_ms", group_path, Sim.MS_PER_TICK, EVERY_MS_MAX, Sim.MS_PER_TICK, Sim.MS_PER_TICK)))
	wave["groups"] = groups
	return wave


## A wave's groups, or [] when it holds none or is malformed.
static func _groups_of(wave: Dictionary) -> Array:
	var value: Variant = wave.get("groups", null)
	return value if typeof(value) == TYPE_ARRAY else []


static func _enemy_of(group: Variant) -> StringName:
	if typeof(group) != TYPE_DICTIONARY:
		return &""
	var value: Variant = (group as Dictionary).get("enemy", null)
	return StringName(String(value)) if DataCheck.is_id(value) else &""


static func _count_of(group: Variant) -> int:
	if typeof(group) != TYPE_DICTIONARY:
		return 0
	return clampi(_whole((group as Dictionary).get("count", null)), 0, GROUP_COUNT_MAX)


## A whole number as an int; 0 for anything else.
static func _whole(value: Variant) -> int:
	return int(value) if DataCheck.is_whole(value) else 0


## The ids of a list, in its order, each once; [] for anything but a list.
static func _ids(value: Variant) -> Array[StringName]:
	var out: Array[StringName] = []
	if typeof(value) != TYPE_ARRAY:
		return out
	for item: Variant in value:
		if DataCheck.is_id(item) and not out.has(StringName(String(item))):
			out.append(StringName(String(item)))
	return out
