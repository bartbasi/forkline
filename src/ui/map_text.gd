# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapText
extends RefCounted
## The words of the map maker's screens that are not in a scene (docs/design/CUSTOM_MAPS.md 1, 6, 8),
## and the naming rules of CUSTOM_MAPS 1.5. Everything is static, so the screens and the tests share
## one copy. A map's name is player text: it only ever goes into a Label, never into BBCode, a
## format string or a path. The `%` operator below takes a name as a value, never as the format.

const MAKER_LINE: String = "Make your own maps, then play them."
const EMPTY: String = "No maps yet. Tap New map to make one, or copy a level you have cleared."
const FULL: String = "There is no room for another map. Delete one to make another."
## The editor is U14b. Until it lands, New map and Edit say this.
const EDITOR_SOON: String = "The map editor comes in the next build."
const COPY_LINE: String = "Pick a level you have cleared. Its map, waves and setup become a new map of yours."
const COPY_NONE: String = "No level to copy yet. Clear a campaign level first."
const NOT_READY: String = "Not ready to play. Edit it to see what to fix."
const DAMAGE: String = "Towers can be damaged on this map."
const RESTART: String = "This map starts over from the beginning. Nothing from this game is recorded."
const SENTENCE_ENDS: String = ".!?"


## "Maps: 7 of 50."
static func count_line(count: int) -> String:
	return "Maps: %d of %d." % [count, CustomMap.MAX_MAPS]


## "1 entrance", "0 gates", "12 waves": the plain plural.
static func counted(count: int, word: String) -> String:
	return "%d %s" % [count, word if count == 1 else word + "s"]


## "11 rows. 10 waves."
static func row_facts(map: CustomMap) -> String:
	return "%d rows. %s." % [map.grid.size(), counted(map.waves.size(), "wave")]


## "Best: 4,500", "No score yet", or "Not ready to play" for a map with a problem.
static func row_status(map: CustomMap, ready: bool) -> String:
	if not ready:
		return "Not ready to play"
	return ScoreScreen.best_text(map.best)


## "11 rows. 3 entrances. 12 waves."
static func card_facts(map: CustomMap) -> String:
	return "%d rows. %s. %s." % [map.grid.size(), counted(entrance_count(map), "entrance"), counted(map.waves.size(), "wave")]


## "650 gold. 2 gates. Towers up to tier 3."
static func card_setup(map: CustomMap) -> String:
	return "%s gold. %s. Towers up to tier %d." % [ScoreScreen.commas(map.start_gold), counted(map.gates, "gate"), map.top_tier]


## "Best score: 4,500" or "No score yet".
static func card_best(map: CustomMap) -> String:
	return "No score yet" if map.best < 0 else "Best score: %s" % ScoreScreen.commas(map.best)


## How many of the entrances 1 to 4 the grid has. A number used twice counts once.
static func entrance_count(map: CustomMap) -> int:
	var seen: Dictionary[String, bool] = {}
	for line: String in map.grid:
		for i: int in line.length():
			if "1234".contains(line[i]):
				seen[line[i]] = true
	return seen.size()


## "Saved game: wave 3 of 10." or "Saved game: ready to start." on a list row.
static func row_saved(battle: Battle) -> String:
	if battle.waves_started == 0:
		return "Saved game: ready to start."
	return "Saved game: wave %d of %d." % [BattleText.wave_number(battle), battle.wave_count()]


## "Your saved game is on wave 3 of 10." or "Your saved game is ready to start." on the map card.
static func card_saved(battle: Battle) -> String:
	if battle.waves_started == 0:
		return "Your saved game is ready to start."
	return "Your saved game is on wave %d of %d." % [BattleText.wave_number(battle), battle.wave_count()]


## The Continue card's line: "Map: Twin Forks. Wave 3 of 10." or "Map: Twin Forks. Ready to start."
## A name that ends in a period, "!" or "?" gets no second period: "Map: Help! Wave 3 of 10."
static func continue_text(map_name: String, battle: Battle) -> String:
	var rest: String = "Ready to start."
	if battle.waves_started > 0:
		rest = "Wave %d of %d." % [BattleText.wave_number(battle), battle.wave_count()]
	return "%s %s" % [name_sentence("Map: " + map_name), rest]


## The text with a period after it, unless it already ends in ".", "!" or "?" (CUSTOM_MAPS 1.5).
static func name_sentence(text: String) -> String:
	if not text.is_empty() and SENTENCE_ENDS.contains(text[text.length() - 1]):
		return text
	return text + "."


## "Your saved game on the map Twin Forks ends. Nothing from it is recorded."
static func start_over_line(map_name: String) -> String:
	return "Your saved game on the map %s ends. Nothing from it is recorded." % map_name


## The delete question's line. With the saved game on this map it goes on (CUSTOM_MAPS 1.4).
static func delete_line(has_saved: bool) -> String:
	var text: String = "The map and its best score are gone for good."
	if has_saved:
		text += " Your saved game on it ends too."
	return text


# Names (CUSTOM_MAPS 1.5). `taken` holds the names the player's maps already use.

## True when `name` is one of `taken`, ignoring case.
static func is_taken(map_name: String, taken: Array[String]) -> bool:
	var low: String = map_name.to_lower()
	for other: String in taken:
		if other.to_lower() == low:
			return true
	return false


## "My map N" with the lowest N from 1 whose name is free.
static func new_name(taken: Array[String]) -> String:
	var n: int = 1
	while is_taken("My map %d" % n, taken):
		n += 1
	return "My map %d" % n


## A free name from `wanted`: itself when free. Otherwise, a name that ends in a space and a number
## has the number raised by one until the name is free; any other name gets " 2", then " 3" and so on.
## When the number makes the name longer than CustomMap.NAME_MAX, the part before the number is cut
## short, and a space left at its end is dropped, until it fits. The result is always cleaned.
static func unique_name(wanted: String, taken: Array[String]) -> String:
	var start: String = CustomMap.clean_name(wanted)
	if start.is_empty():
		start = "My map"
	if not is_taken(start, taken):
		return start
	var stem: String = start
	var n: int = 2
	var space: int = start.rfind(" ")
	if space > 0 and start.substr(space + 1).is_valid_int() and start.substr(space + 1).length() <= 9:
		stem = start.left(space)
		n = start.substr(space + 1).to_int() + 1
	# At most MAX_MAPS names are taken, so a free number is always near.
	for step: int in CustomMap.MAX_MAPS + 2:
		var tail: String = " %d" % (n + step)
		var cut: String = stem.left(CustomMap.NAME_MAX - tail.length()).strip_edges()
		var candidate: String = CustomMap.clean_name(cut + tail)
		if not is_taken(candidate, taken):
			return candidate
	return start


## The names of these maps.
static func names_of(maps: Array[CustomMap]) -> Array[String]:
	var out: Array[String] = []
	for map: CustomMap in maps:
		out.append(map.name)
	return out
