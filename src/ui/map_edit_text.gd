# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapEditText
extends RefCounted
## The words and the value lists of the map editor (docs/design/CUSTOM_MAPS.md 3 to 5, 8). Everything
## is static, so the screens and the tests share one copy. Names of towers, creatures and features
## come from the data or from the Info screen's names, never from fixed plurals (CUSTOM_MAPS 5.2). A
## map's name is player text: it only ever goes into a Label.

const LETTERS: String = "ABCD"
const READY: String = "Ready to play."
const NAME_RULE: String = "Letters, numbers, spaces and ' - . , ! ? only. Up to 24."
const NAME_EMPTY: String = "Give the map a name."
const NAME_TAKEN: String = "You already have a map with that name."
const UNSAVED_TITLE: String = "Leave without saving?"
const UNSAVED_LINE: String = "This map could not be saved. If you leave, your latest changes are lost."
const NOT_SAVED: String = "This map could not be saved. Your changes stay while this editor is open."
const NO_ROOM_TO_SAVE: String = "There is no room to keep this map."
const FEATURE_NAMES: Dictionary[StringName, String] = {
	&"tunnel": "Tunnel", &"bridge": "Bridge", &"slide": "Ice slide", &"stump": "Hollow stumps",
}
## Creatures the picker never offers: the Puff only comes out of Puffballs.
const NEVER_OFFERED: Array[StringName] = [&"puff"]

# Value lists (CUSTOM_MAPS 3.5, 4.1). Times are in milliseconds, strength in percent.
const STRENGTHS: Array[int] = [50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200,
	225, 250, 275, 300, 350, 400, 450, 500, 600, 700, 800, 900, 1000]
const GOLDS: Array[int] = [100, 150, 200, 250, 300, 350, 400, 450, 500, 550, 600, 650, 700, 750, 800, 850, 900,
	950, 1000, 1500, 2000, 2500, 3000, 3500, 4000, 4500, 5000, 5500, 6000, 6500, 7000, 7500, 8000, 8500, 9000,
	9500, 10000, 15000, 20000, 25000, 30000, 35000, 40000, 45000, 50000]


## The wave starts at 0 to 10 s by 0.5, then 11 to 20 by 1, 22 to 30 by 2, 35 to 60 by 5.
static func starts() -> Array[int]:
	var out: Array[int] = []
	_run(out, 0, 10000, 500)
	_run(out, 11000, 20000, 1000)
	_run(out, 22000, 30000, 2000)
	_run(out, 35000, 60000, 5000)
	return out


## The gaps: 0.05 to 0.5 s by 0.05, then 0.6 to 2 by 0.1, 2.5 to 6 by 0.5, then 8, 10, 12, 15, 20.
static func gaps() -> Array[int]:
	var out: Array[int] = []
	_run(out, 50, 500, 50)
	_run(out, 600, 2000, 100)
	_run(out, 2500, 6000, 500)
	out.append_array([8000, 10000, 12000, 15000, 20000] as Array[int])
	return out


static func _run(out: Array[int], from: int, to: int, by: int) -> void:
	var value: int = from
	while value <= to:
		out.append(value)
		value += by


## One step along `list` from `value`: the next listed value above (dir 1) or below (dir -1). A value
## that is not on the list goes to the nearest listed one in that direction. At the end of the list the
## value stays as it is.
static func step(list: Array[int], value: int, dir: int) -> int:
	if dir > 0:
		for item: int in list:
			if item > value:
				return item
	else:
		for i: int in range(list.size() - 1, -1, -1):
			if list[i] < value:
				return list[i]
	return value


## True when `step` could move from `value` in `dir`.
static func can_step(list: Array[int], value: int, dir: int) -> bool:
	return step(list, value, dir) != value


## Seconds with no trailing zeros: "0.05 s", "1.5 s", "12 s".
static func seconds(ms: int) -> String:
	var text: String = "%.3f" % (float(ms) / 1000.0)
	text = text.rstrip("0").rstrip(".")
	return "%s s" % text


static func letter(entrance: int) -> String:
	return LETTERS[clampi(entrance, 1, LETTERS.length()) - 1]


## "A", "A and C", "A, B and C".
static func letter_list(numbers: Array[int]) -> String:
	var letters: Array[String] = []
	for n: int in numbers:
		letters.append(letter(n))
	if letters.size() <= 1:
		return "".join(letters)
	return "%s and %s" % [", ".join(letters.slice(0, letters.size() - 1)), letters[letters.size() - 1]]


static func percent(strength: int) -> String:
	return "%d%%" % strength


static func strength_line(strength: int) -> String:
	if strength == 100:
		return "Creatures have their usual health and gold."
	return "Creatures have %d%% of their usual health and gold." % strength


## "12 from entrance A. Starts at 6 s, 1.5 s apart."
static func group_line(group: Dictionary) -> String:
	return "%d from entrance %s. Starts at %s, %s apart." % [int(group["count"]), letter(int(group["entrance"])),
		seconds(int(group["at_ms"])), seconds(int(group["every_ms"]))]


## "The last one comes at 13.5 s."
static func last_line(group: Dictionary) -> String:
	var at: int = int(group["at_ms"]) + int(group["every_ms"]) * (maxi(1, int(group["count"])) - 1)
	return "The last one comes at %s." % seconds(at)


## How many creatures a wave spawns, each splitter counted with what it splits into.
static func spawned(wave: Dictionary, catalog: Catalog) -> int:
	var total: int = 0
	for group: Dictionary in wave["groups"]:
		var type: EnemyType = catalog.enemy(StringName(group["enemy"]))
		total += int(group["count"]) * (1 + (type.split_count if type != null else 0))
	return total


## "Creatures: 46 of at most 120." and a sentence for each splitter in the wave: "Each Puffball counts as 4."
static func creature_line(wave: Dictionary, catalog: Catalog) -> String:
	var text: String = "Creatures: %d of at most %d." % [spawned(wave, catalog), LevelData.SPAWN_BOUND]
	return text + splitters(wave, catalog)


## The "Each Puffball counts as 4." sentences for the splitters of a wave, each once, with a space first.
static func splitters(wave: Dictionary, catalog: Catalog) -> String:
	var seen: Array[StringName] = []
	var text: String = ""
	for group: Dictionary in wave["groups"]:
		var id: StringName = StringName(group["enemy"])
		var type: EnemyType = catalog.enemy(id)
		if type == null or type.split_count <= 0 or seen.has(id):
			continue
		seen.append(id)
		text += " Each %s counts as %d." % [type.name, 1 + type.split_count]
	return text


## A creature's name, or the id when the data does not know it.
static func creature_name(catalog: Catalog, id: StringName) -> String:
	var type: EnemyType = catalog.enemy(id)
	return type.name if type != null else String(id)


static func tower_name(catalog: Catalog, id: StringName) -> String:
	var type: TowerType = catalog.tower(id)
	return type.name if type != null else String(id)


## Setup's line under the Towers heading while the top tier is above 3.
static func tower_cap_line() -> String:
	return "Above tier 3, a map allows at most %d towers." % CustomMap.MAX_HIGH_TIER_TOWERS


## The short reason on a tower row that cannot be ticked.
static func tower_cap_row() -> String:
	return "Limit of %d towers reached" % CustomMap.MAX_HIGH_TIER_TOWERS


## The refusal when a tick would make a 13th tower above tier 3.
static func tower_cap_refused() -> String:
	return "That would be tower %d. Untick one first." % (CustomMap.MAX_HIGH_TIER_TOWERS + 1)


## The refusal when raising the tier above 3 with `count` towers ticked.
static func tier_refused(count: int) -> String:
	return "%d towers are ticked. Above tier 3, a map allows at most %d. Untick some first." % [count, CustomMap.MAX_HIGH_TIER_TOWERS]


## The status line for a list of problems: the first message, and "+2 more" when there are more.
static func status(problems: Array[Dictionary], map: CustomMap, catalog: Catalog) -> String:
	if problems.is_empty():
		return READY
	var text: String = problem_text(problems[0], map, catalog)
	if problems.size() > 1:
		text += " +%d more" % (problems.size() - 1)
	return text


## The one sentence for a problem of CustomMap.problems() (CUSTOM_MAPS 5.2).
static func problem_text(problem: Dictionary, map: CustomMap, catalog: Catalog) -> String:
	var code: StringName = problem["code"]
	var kind: StringName = problem["case"]
	var wave: int = int(problem["wave"])
	var numbers: Array[int] = problem["entrances"]
	var id: StringName = problem["id"]
	var count: int = int(problem["count"])
	var limit: int = int(problem["limit"])
	match code:
		&"base":
			if kind == &"many":
				return "A map has one village. Erase the others."
			return "Add the village. It is where the creatures are headed."
		&"entrances":
			match kind:
				&"edge":
					return "Entrance %s is not on the edge of the map. Erase it and add it again on the edge." % letter_list(numbers)
				&"gap":
					return "Entrance letters skip %s. Add an entrance to fill the gap." % letter_list(numbers)
				&"twice":
					return "Each entrance letter can be used once, A to D. Erase the extra entrances."
			return "Add an entrance on the edge of the map."
		&"wide_road":
			return "Roads are one tile wide. Break up the marked block."
		&"bottom_row":
			return "On a 13 row map the bottom row stays empty. Clear the marked tiles."
		&"no_route":
			if numbers.size() > 1:
				return "No road leads from entrances %s to the village." % letter_list(numbers)
			return "No road leads from entrance %s to the village." % letter_list(numbers)
		&"spots":
			if kind == &"many":
				return "A map has at most %d build spots. Erase some." % limit
			return "Add at least one build spot."
		&"sockets":
			if kind == &"many":
				return "A map has at most %d sockets. Erase some." % limit
			return "This map gives %s but has %s. Add sockets or give fewer gates." % [
				_counted(limit, "gate", ""), "no socket" if count == 0 else _counted(count, "socket", "")]
		&"stumps":
			if kind == &"touch":
				return "Twin stumps can't be next to each other."
			var cells: Array[Vector2i] = problem["cells"]
			var star: bool = not cells.is_empty() and MapPaint.char_at(map.grid, cells[0]) == "Q"
			return "Each stump needs its twin. Add another %s stump." % ("star" if star else "crescent")
		&"tunnels":
			match kind:
				&"socket":
					return "A socket can't be next to a tunnel."
				&"many":
					return "A map has at most %d tunnel tiles." % MapShape.MAX_TUNNEL_TILES
			return "A tunnel is a straight run of 1 to %d tiles. Road goes in at one end and out at the other." % MapShape.MAX_TUNNEL_RUN
		&"bridges":
			match kind:
				&"touch":
					return "Two bridges need a road tile between them."
				&"many":
					return "A map has at most %d bridges." % MapShape.MAX_BRIDGES
			return "A bridge needs road on all four sides."
		&"slides":
			if kind == &"run":
				return "Ice slides come in straight runs of 2 or more, all pointing along the run."
			return "An ice slide must point at road."
		&"towers":
			if kind == &"locked":
				return "This map allows a tower you have not unlocked%s" % _named(catalog.tower(id) != null, tower_name(catalog, id))
			if kind == &"many":
				return "Above tier 3, a map allows at most %d towers. This one allows %d. Turn some off in Setup." % [CustomMap.MAX_HIGH_TIER_TOWERS, count]
			return "Allow at least one tower in Setup."
		&"tiers":
			return "This map lets towers reach tier %d, which you have not unlocked." % count
		&"waves":
			match kind:
				&"empty":
					return "Wave %d has no creatures. Add a group or delete the wave." % wave
				&"entrance":
					return "Wave %d sends creatures from entrance %s, which the map does not have." % [wave, letter_list(numbers)]
			return "Add a wave."
		&"creatures":
			return "Wave %d brings a creature you have not unlocked%s" % [wave, _named(catalog.enemy(id) != null, creature_name(catalog, id))]
		&"features":
			var feature: StringName = problem["feature"]
			return "This map has a feature you have not unlocked%s" % _named(FEATURE_NAMES.has(feature), String(FEATURE_NAMES.get(feature, "")))
		&"limits":
			if kind == &"bosses":
				return "Wave %d brings %d bosses. A wave brings at most %d." % [wave, count, limit]
			return "%s: wave %d brings %d. A wave brings at most %d." % [creature_name(catalog, id), wave, count, limit]
		&"crowded":
			if kind == &"save":
				return "These waves are too crowded to play. Bring fewer creatures."
			var text: String = "Wave %d brings %d creatures. A wave brings at most %d." % [wave, count, limit]
			if wave >= 1 and wave <= map.waves.size():
				text += splitters(map.waves[wave - 1], catalog)
			return text
	return "This map cannot be played because of a fault in Forkline. Please report it with Send feedback in About."


## ": Name." when the name is known, else just "." (the sentence without the name).
static func _named(known: bool, text: String) -> String:
	return ": %s." % text if known and not text.is_empty() else "."


## "2 gates", or "gives 2 gates" with a lead: the plain plural.
static func _counted(count: int, word: String, lead: String) -> String:
	var text: String = "%d %s" % [count, word if count == 1 else word + "s"]
	return "%s %s" % [lead, text] if not lead.is_empty() else text
