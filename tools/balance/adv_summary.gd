# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Turns the files of `runs.gd advanced=1 ...` into the table of PROGRESSION 6.3 (the Advanced run's bars), so no number in a report is typed by hand.
##
##   godot --headless --path . --script res://tools/balance/adv_summary.gd -- dir=C:/path/to/folder
##
## It reads every `*.json` in the folder that runs.gd wrote with `"mode": "rates"` and `"advanced": true`, and groups them by tier, difficulty and pool.
## One row a tier and difficulty: runs, wins, the best strategy and the 16 together (bars: Normal 45% to 65% and 25% to 45%, Relaxed at least 85%
## and 70%), the gold the strategies put into tiers 4 to 6 and how tall and wide strategies compare (flag when tall wins less than wide by more
## than 10 points), the average length of won runs (bar 12 to 18 minutes) and the repair share of all gold. A second table gives the boss packs
## (bar 45% to 70% of the runs that reached wave 18). It prints markdown to the console and writes nothing.

const BUILD_SECONDS: int = 15

var _dir: String = ""


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("dir="):
			_dir = argument.trim_prefix("dir=")
	var groups: Dictionary = {}                             # "tier|relaxed|pool" to its rows
	var dir: DirAccess = DirAccess.open(_dir)
	if dir == null:
		printerr("cannot open %s" % _dir)
		quit(2)
		return
	var files: PackedStringArray = dir.get_files()
	files.sort()
	for file: String in files:
		if not file.ends_with(".json"):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_dir.path_join(file)))
		if typeof(parsed) != TYPE_DICTIONARY:
			continue
		var data: Dictionary = parsed
		if String(data.get("mode", "")) != "rates" or not bool(data.get("advanced", false)):
			continue
		var key: String = "%d|%d|%s" % [int(data.get("tier", 0)), 1 if bool(data.get("relaxed", false)) else 0, String(data.get("pool", "base"))]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append_array(data.get("rows", []))
	var keys: Array = groups.keys()
	keys.sort_custom(func(a: String, b: String) -> bool:
		var pa: PackedStringArray = a.split("|")
		var pb: PackedStringArray = b.split("|")
		if int(pa[0]) != int(pb[0]):
			return int(pa[0]) < int(pb[0])
		if int(pa[1]) != int(pb[1]):
			return int(pa[1]) < int(pb[1])
		return pa[2] < pb[2])
	print("### The Advanced run (PROGRESSION 6.3)\n")
	_head(["Tier", "Difficulty", "Pool", "Runs (seeds)", "Best strategy", "The 16 together", "Bar met", "Tall / wide win rate", "Gold into tiers 4 to 6 (tall, wide)", "Tower tier at the end (tall, wide)", "Won runs, minutes", "Repairs, share of all gold"])
	for key: String in keys:
		var parts: PackedStringArray = key.split("|")
		_group_row(int(parts[0]), parts[1] == "1", parts[2], groups[key])
	print("\n### Boss packs (bar: 45% to 70% of the runs that start wave 18 win)\n")
	_head(["Tier", "Difficulty", "Pool", "Boss", "Runs that reached wave 18", "Won", "Win rate", "Bar met"])
	for key: String in keys:
		var parts: PackedStringArray = key.split("|")
		_boss_rows(int(parts[0]), parts[1] == "1", parts[2], groups[key])
	quit(0)


func _head(columns: Array) -> void:
	print("| " + " | ".join(PackedStringArray(columns.map(func(c: Variant) -> String: return str(c)))) + " |")
	print("|" + "---|".repeat(columns.size()))


func _row(cells: Array) -> void:
	print("| " + " | ".join(PackedStringArray(cells.map(func(c: Variant) -> String: return str(c)))) + " |")


func _pct(part: int, whole: int) -> String:
	if whole <= 0:
		return "-"
	return "%.1f%%" % (100.0 * part / whole)


func _won(rows: Array) -> int:
	var n: int = 0
	for r: Dictionary in rows:
		if bool(r["won"]):
			n += 1
	return n


func _mean(values: Array) -> float:
	if values.is_empty():
		return 0.0
	var total: float = 0.0
	for v: Variant in values:
		total += float(v)
	return total / values.size()


func _minutes(row: Dictionary) -> float:
	return (float(row["ticks"]) / 20.0 + BUILD_SECONDS * int(row["builds"])) / 60.0


## The deepest tier standing in a row's `tier_use` (0 when no tower is above tier 3).
func _deepest(row: Dictionary) -> int:
	var deepest: int = 0
	for key: String in (row.get("tier_use", {}) as Dictionary):
		deepest = maxi(deepest, int(key.get_slice("@", 1)))
	return deepest


func _group_row(tier: int, relaxed: bool, pool: String, rows: Array) -> void:
	var by_strategy: Dictionary = {}
	for r: Dictionary in rows:
		var id: String = String(r["strategy"])
		if not by_strategy.has(id):
			by_strategy[id] = [0, 0]
		by_strategy[id][1] = int(by_strategy[id][1]) + 1
		if bool(r["won"]):
			by_strategy[id][0] = int(by_strategy[id][0]) + 1
	var best_id: String = ""
	var best_rate: float = -1.0
	for id: String in by_strategy.keys():
		var rate: float = float(by_strategy[id][0]) / float(by_strategy[id][1])
		if rate > best_rate:
			best_rate = rate
			best_id = id
	var seeds: Dictionary = {}
	for r: Dictionary in rows:
		seeds[int(r.get("i", 0))] = true
	var all_rate: float = float(_won(rows)) / maxf(rows.size(), 1)
	var bar_best: String = "at least 85%" if relaxed else "45% to 65%"
	var bar_all: String = "at least 70%" if relaxed else "25% to 45%"
	var met_best: bool = best_rate >= 0.85 if relaxed else (best_rate >= 0.45 and best_rate <= 0.65)
	var met_all: bool = all_rate >= 0.70 if relaxed else (all_rate >= 0.25 and all_rate <= 0.45)
	var tall: Array = rows.filter(func(r: Dictionary) -> bool: return String(r["strategy"]).contains("_tall"))
	var wide: Array = rows.filter(func(r: Dictionary) -> bool: return String(r["strategy"]).contains("_wide"))
	var tall_rate: float = float(_won(tall)) / maxf(tall.size(), 1)
	var wide_rate: float = float(_won(wide)) / maxf(wide.size(), 1)
	var flag: String = " **flag: tiers 4 to 6**" if wide_rate - tall_rate > 0.10 else ""
	var gold_tall: Array = tall.map(func(r: Dictionary) -> int: return int(r.get("high_gold", 0)))
	var gold_wide: Array = wide.map(func(r: Dictionary) -> int: return int(r.get("high_gold", 0)))
	var deep_tall: Array = tall.map(func(r: Dictionary) -> int: return _deepest(r))
	var deep_wide: Array = wide.map(func(r: Dictionary) -> int: return _deepest(r))
	var won_rows: Array = rows.filter(func(r: Dictionary) -> bool: return bool(r["won"]))
	var minutes: Array = won_rows.map(func(r: Dictionary) -> float: return _minutes(r))
	var repair: int = 0
	var gold_in: int = 0
	for r: Dictionary in rows:
		repair += int(r.get("repair_gold", 0))
		gold_in += int(r.get("spent", 0)) + int(r.get("end_gold", 0)) + int(r.get("repair_gold", 0))
	_row([tier, "Relaxed" if relaxed else "Normal", pool, "%d (%d)" % [rows.size(), seeds.size()],
		"%s %s (bar %s)" % [best_id, _pct(int(by_strategy[best_id][0]), int(by_strategy[best_id][1])), bar_best],
		"%s (bar %s)" % [_pct(_won(rows), rows.size()), bar_all], "yes" if met_best and met_all else "**NO**",
		"%s / %s%s" % [_pct(_won(tall), tall.size()), _pct(_won(wide), wide.size()), flag],
		"%.0f, %.0f" % [_mean(gold_tall), _mean(gold_wide)], "%.1f, %.1f" % [_mean(deep_tall), _mean(deep_wide)],
		"%.1f (bar 12 to 18)" % _mean(minutes) if not minutes.is_empty() else "-", _pct(repair, gold_in)])


func _boss_rows(tier: int, relaxed: bool, pool: String, rows: Array) -> void:
	var by_boss: Dictionary = {}
	for r: Dictionary in rows:
		if int(r["reached"]) < 18:
			continue
		var boss: String = String(r.get("boss", "?"))
		if not by_boss.has(boss):
			by_boss[boss] = [0, 0]
		by_boss[boss][1] = int(by_boss[boss][1]) + 1
		if bool(r["won"]):
			by_boss[boss][0] = int(by_boss[boss][0]) + 1
	var bosses: Array = by_boss.keys()
	bosses.sort()
	for boss: String in bosses:
		var won: int = int(by_boss[boss][0])
		var n: int = int(by_boss[boss][1])
		var rate: float = float(won) / float(n)
		_row([tier, "Relaxed" if relaxed else "Normal", pool, boss, n, won, _pct(won, n), "yes" if rate >= 0.45 and rate <= 0.70 else "no"])
