# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name Scores
extends RefCounted
## The player's own best results on this phone, saved in scores.json (docs/ARCHITECTURE.md
## 15.8; RULES 9.8; PROGRESSION 5): level and Twist bests, the 10 best normal and Advanced
## runs, the daily's best of each of the last 30 days played, and the end of the last run
## that counts for the Advanced run offer (15.7).

const FORMAT: int = 1
const MAX_ENTRIES: int = 256                           # each of levels and twists
const MAX_RUNS: int = 10                               # each of runs and runs_advanced
const MAX_DAYS: int = 30
const TIME_MAX: int = 7258118400                       # the start of 2200, in seconds since 1970
## Ceiling of waves and lives in a run or daily entry, as DailyRecord's (5.5).
const NUMBER_MAX: int = 1000
const RUN_KEYS: PackedStringArray = ["won", "waves", "lives", "relaxed", "day"]
const DAY_KEYS: PackedStringArray = ["day", "won", "waves", "lives"]

var levels: Dictionary[StringName, int] = {}
var twists: Dictionary[StringName, int] = {}
var runs: Array[Dictionary] = []                       # {"won": bool, "waves": int, "lives": int, "relaxed": bool, "day": String}, best first
var runs_advanced: Array[Dictionary] = []
var days: Array[Dictionary] = []                       # {"day": String, "won": bool, "waves": int, "lives": int}, newest first
var last_run_end: int = 0                              # 0 for none


## The best score of a level, or of its Twist. -1 for none.
func best(id: StringName, twist: bool) -> int:
	var list: Dictionary[StringName, int] = twists if twist else levels
	return list.get(id, -1)


## Keeps the larger of the best and score. An id not in id form, a score outside 0 to
## Battle.SCORE_MAX, or a new id past MAX_ENTRIES changes nothing.
func record_level(id: StringName, twist: bool, score: int) -> void:
	if not DataCheck.is_id(id) or score < 0 or score > Battle.SCORE_MAX:
		return
	var list: Dictionary[StringName, int] = twists if twist else levels
	if not list.has(id) and list.size() >= MAX_ENTRIES:
		return
	list[id] = maxi(list.get(id, -1), score)


## A normal or Advanced run has ended with result (RunSession.result(); only won, waves
## and lives are read). day is the phone's date, "" or a day key; anything else is kept as
## "". The rank it took, 1 to MAX_RUNS, or 0 when it did not make the list.
func record_run(result: Dictionary, relaxed: bool, advanced: bool, day: String) -> int:
	var entry: Dictionary = _clean(result)
	entry["relaxed"] = relaxed
	entry["day"] = day if RunSeeds.is_day_key(day) else ""
	return _place_run(runs_advanced if advanced else runs, entry)


## A daily of day has ended with result. The same day keeps the better by Daily.is_better.
## Days stay newest first, and past MAX_DAYS the oldest drops. A day that is not a day key
## changes nothing. Safe to repeat, so the App calls it at launch with daily.json's best.
func record_day(day: String, result: Dictionary) -> void:
	if not RunSeeds.is_day_key(day) or day.length() != 10:
		return
	var entry: Dictionary = _clean(result)
	entry["day"] = day
	_place_day(entry)


## last_run_end becomes now. A value outside 1 to TIME_MAX is not kept.
func end_run(now: int) -> void:
	if now >= 1 and now <= TIME_MAX:
		last_run_end = now


## 15.7: a counted run ended, and now is from slack_s before it to window_s after it.
func advanced_open(now: int, window_s: int, slack_s: int) -> bool:
	if last_run_end <= 0:
		return false
	var since: int = now - last_run_end
	return since >= -slack_s and since <= window_s


## The sum of the level bests over the campaign's levels. Twists are not added.
func total(game: GameData) -> int:
	var sum: int = 0
	if game == null:
		return sum
	for region: Dictionary in game.campaign:
		for id: StringName in region["levels"]:
			sum += maxi(levels.get(id, 0), 0)
	return sum


func to_data() -> Dictionary:
	var level_out: Dictionary = {}
	for id: StringName in levels:
		level_out[String(id)] = levels[id]
	var twist_out: Dictionary = {}
	for id: StringName in twists:
		twist_out[String(id)] = twists[id]
	return {
		"format": FORMAT, "levels": level_out, "twists": twist_out,
		"runs": _copy(runs), "runs_advanced": _copy(runs_advanced), "days": _copy(days),
		"last_run_end": last_run_end,
	}


## Any bad field or entry falls back to its default or is dropped. Unknown keys are
## dropped. Unknown but well formed level ids are kept, as Progress keeps them. The lists
## are put in order again, so a file in the wrong order still loads as the rules rank it.
static func from_data(data: Variant) -> Scores:
	var scores: Scores = new()
	if typeof(data) != TYPE_DICTIONARY:
		return scores
	var top: Dictionary = data
	scores.levels = _read_bests(top.get("levels", null))
	scores.twists = _read_bests(top.get("twists", null))
	for item: Variant in _list(top.get("runs", null)):
		var entry: Dictionary = _read_run(item)
		if not entry.is_empty():
			scores._place_run(scores.runs, entry)
	for item: Variant in _list(top.get("runs_advanced", null)):
		var entry: Dictionary = _read_run(item)
		if not entry.is_empty():
			scores._place_run(scores.runs_advanced, entry)
	for item: Variant in _list(top.get("days", null)):
		var entry: Dictionary = _read_day(item)
		if not entry.is_empty():
			scores._place_day(entry)
	var end_value: Variant = top.get("last_run_end", null)
	if DataCheck.is_whole(end_value) and int(end_value) >= 0 and int(end_value) <= TIME_MAX:
		scores.last_run_end = int(end_value)
	return scores


## PROGRESSION 5.3: a win beats a loss; between wins, more lives, where Relaxed lives
## count half, rounded down; between losses, more waves. True when a is strictly better.
static func run_better(a: Dictionary, b: Dictionary) -> bool:
	if a["won"] != b["won"]:
		return a["won"]
	if a["won"]:
		return _run_lives(a) > _run_lives(b)
	return int(a["waves"]) > int(b["waves"])


static func _run_lives(entry: Dictionary) -> int:
	return int(entry["lives"]) / 2 if entry["relaxed"] else int(entry["lives"])


## Puts entry under every entry it does not beat, so a tie keeps the earlier above. The
## rank it took, or 0 when it falls past MAX_RUNS.
func _place_run(list: Array[Dictionary], entry: Dictionary) -> int:
	var at: int = list.size()
	for i: int in list.size():
		if run_better(entry, list[i]):
			at = i
			break
	if at >= MAX_RUNS:
		return 0
	list.insert(at, entry)
	if list.size() > MAX_RUNS:
		list.resize(MAX_RUNS)
	return at + 1


func _place_day(entry: Dictionary) -> void:
	var day: String = entry["day"]
	for i: int in days.size():
		if days[i]["day"] == day:
			if Daily.is_better(entry, days[i]):
				days[i] = entry
			return
	var at: int = days.size()
	for i: int in days.size():
		if day > String(days[i]["day"]):
			at = i
			break
	if at >= MAX_DAYS:
		return
	days.insert(at, entry)
	if days.size() > MAX_DAYS:
		days.resize(MAX_DAYS)


## won as a bool and waves and lives as ints from 0 to NUMBER_MAX. A field that is missing
## or of the wrong type counts as false or 0, as Daily.is_better reads it.
static func _clean(result: Dictionary) -> Dictionary:
	var won: Variant = result.get("won", false)
	var out: Dictionary = {"won": typeof(won) == TYPE_BOOL and won}
	for key: String in ["waves", "lives"]:
		var number: Variant = result.get(key, 0)
		out[key] = clampi(int(number), 0, NUMBER_MAX) if DataCheck.is_whole(number) else 0
	return out


## A Dictionary of at most MAX_ENTRIES ids to scores of 0 to Battle.SCORE_MAX. Bad entries
## are dropped; a bad or oversized Dictionary gives none.
static func _read_bests(value: Variant) -> Dictionary[StringName, int]:
	var out: Dictionary[StringName, int] = {}
	if typeof(value) != TYPE_DICTIONARY or (value as Dictionary).size() > MAX_ENTRIES:
		return out
	var items: Dictionary = value
	for key: Variant in items:
		var score: Variant = items[key]
		if typeof(key) == TYPE_STRING and DataCheck.is_id(key) and DataCheck.is_whole(score) \
				and int(score) >= 0 and int(score) <= Battle.SCORE_MAX:
			out[StringName(String(key))] = int(score)
	return out


static func _list(value: Variant) -> Array:
	return value if typeof(value) == TYPE_ARRAY else []


## Exactly the keys, with won a bool and waves and lives 0 to NUMBER_MAX; else {}.
static func _read_result(value: Variant, keys: PackedStringArray) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	var item: Dictionary = value
	if item.size() != keys.size():
		return {}
	for key: String in keys:
		if not item.has(key):
			return {}
	if typeof(item["won"]) != TYPE_BOOL:
		return {}
	for key: String in ["waves", "lives"]:
		var number: Variant = item[key]
		if not DataCheck.is_whole(number) or int(number) < 0 or int(number) > NUMBER_MAX:
			return {}
	return {"won": item["won"], "waves": int(item["waves"]), "lives": int(item["lives"])}


static func _read_run(value: Variant) -> Dictionary:
	var entry: Dictionary = _read_result(value, RUN_KEYS)
	if entry.is_empty():
		return entry
	var item: Dictionary = value
	var day: Variant = item["day"]
	if typeof(item["relaxed"]) != TYPE_BOOL or typeof(day) != TYPE_STRING:
		return {}
	if not String(day).is_empty() and not _is_day(String(day)):
		return {}
	entry["relaxed"] = item["relaxed"]
	entry["day"] = String(day)
	return entry


static func _read_day(value: Variant) -> Dictionary:
	var entry: Dictionary = _read_result(value, DAY_KEYS)
	if entry.is_empty():
		return entry
	var day: Variant = (value as Dictionary)["day"]
	if typeof(day) != TYPE_STRING or not _is_day(String(day)):
		return {}
	entry["day"] = String(day)
	return entry


static func _is_day(text: String) -> bool:
	return text.length() == 10 and RunSeeds.is_day_key(text)


static func _copy(list: Array[Dictionary]) -> Array:
	var out: Array = []
	for entry: Dictionary in list:
		out.append(entry.duplicate())
	return out
