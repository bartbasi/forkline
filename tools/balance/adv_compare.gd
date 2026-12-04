# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## E9.2: compares Advanced run rates files side by side (what-ifs against the as built numbers). Prints markdown, writes nothing.
##
##   godot --headless --path . --script res://tools/balance/adv_compare.gd -- dir=res://docs/balance/raw/2026-12-03-e92 cmp="label|rel/file.json,rel/file2.json" cmp="label2|rel/file3.json" [only=boss]
##
## One row per cmp: the rows of its files are pooled. Columns: runs, the 16 together, the best named strategy, tall and wide strategies, where lost runs ended
## (waves 1 to 6, 7 to 9, 10 to 12, 13 to 17, the boss wave 18), and the boss win rate per boss as won of the runs that started wave 18.
## `only=boss` prints the boss table (one row per label, one column per boss) alone.

const BOSSES: Array[String] = ["burrowbelly", "glimmertoad", "grumblesack", "ironshell", "moon_moth", "old_hayrick", "old_tusk", "rumblefoot", "snowsnore"]


func _initialize() -> void:
	var dir: String = ""
	var cmps: Array[String] = []
	var only: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("dir="):
			dir = argument.trim_prefix("dir=")
		if argument.begins_with("cmp="):
			cmps.append(argument.trim_prefix("cmp="))
		if argument.begins_with("only="):
			only = argument.trim_prefix("only=")
	var main: Array[String] = []
	var bosses: Array[String] = []
	main.append("| Numbers | Runs | The 16 together | Best strategy | Tall | Wide | Lost in waves 1 to 6 | 7 to 9 | 10 to 12 | 13 to 17 | 18 (the boss) |")
	main.append("|---|---|---|---|---|---|---|---|---|---|---|")
	var head: String = "| Numbers |"
	var rule: String = "|---|"
	for boss: String in BOSSES:
		head += " %s |" % boss
		rule += "---|"
	bosses.append(head)
	bosses.append(rule)
	for spec: String in cmps:
		var parts: PackedStringArray = spec.split("|", false, 1)
		if parts.size() != 2:
			continue
		var rows: Array = []
		for file: String in parts[1].split(",", false):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(file)))
			if typeof(parsed) == TYPE_DICTIONARY:
				rows.append_array((parsed as Dictionary).get("rows", []))
		if rows.is_empty():
			continue
		var by: Dictionary = {}
		var tall: Array = [0, 0]
		var wide: Array = [0, 0]
		var all_won: int = 0
		var lost: Array[int] = [0, 0, 0, 0, 0]
		var boss_n: Dictionary = {}
		var boss_w: Dictionary = {}
		for r: Dictionary in rows:
			var id: String = String(r["strategy"])
			if not by.has(id):
				by[id] = [0, 0]
			by[id][0] = int(by[id][0]) + 1
			var won: bool = bool(r["won"])
			if won:
				by[id][1] = int(by[id][1]) + 1
				all_won += 1
			var bucket: Array = tall if id.contains("tall") else (wide if id.contains("wide") else [0, 0])
			bucket[0] = int(bucket[0]) + 1
			bucket[1] = int(bucket[1]) + (1 if won else 0)
			if not won:
				var wave: int = int(r["cleared"]) + 1
				var slot: int = 0 if wave <= 6 else (1 if wave <= 9 else (2 if wave <= 12 else (3 if wave <= 17 else 4)))
				lost[slot] += 1
			if int(r["reached"]) >= 18:
				var boss: String = String(r.get("boss", ""))
				boss_n[boss] = int(boss_n.get(boss, 0)) + 1
				boss_w[boss] = int(boss_w.get(boss, 0)) + (1 if won else 0)
		var best_id: String = ""
		var best_rate: float = -1.0
		var ids: Array = by.keys()
		ids.sort()
		for id: String in ids:
			var rate: float = float(by[id][1]) / float(by[id][0])
			if rate > best_rate:
				best_rate = rate
				best_id = id
		main.append("| %s | %d | %.1f%% | %s %.0f%% | %.1f%% | %.1f%% | %d | %d | %d | %d | %d |" % [parts[0], rows.size(), 100.0 * all_won / rows.size(), best_id, 100.0 * best_rate,
			100.0 * float(tall[1]) / maxf(float(tall[0]), 1.0), 100.0 * float(wide[1]) / maxf(float(wide[0]), 1.0), lost[0], lost[1], lost[2], lost[3], lost[4]])
		var line: String = "| %s |" % parts[0]
		for boss: String in BOSSES:
			var n: int = int(boss_n.get(boss, 0))
			line += " %s |" % ("-" if n == 0 else "%.0f%% (%d)" % [100.0 * float(boss_w.get(boss, 0)) / n, n])
		bosses.append(line)
	if only != "boss":
		for line: String in main:
			print(line)
		print("")
	print("Boss win rate, the share of the runs that started wave 18 that won (runs in brackets). Bar 45% to 70%.\n")
	for line: String in bosses:
		print(line)
	quit(0)
