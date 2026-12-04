# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## E9.2: the fair packs and boss packs bars of RULES 14.8 for the files of `runs.gd mode=rates advanced=1` (no plays, no files written).
##
##   godot --headless --path . --script res://tools/balance/adv_packs.gd -- dir=PATH [tier=5] [data=res://data] [only=FILE,FILE]
##
## Every row has the run seed, so `MapAssembler.plan` (public) gives the packs that run used: one a band, 3 waves each (the boss pack in band 6).
## For each pack it prints the runs that reached the pack's first wave, how many lost during its waves, and the share (bar for bands 1 to 5:
## at most 10%), and for each band 6 pack the runs that started wave 18 and the share that won (bar 45% to 70%). Rows from forced `pack=` files
## are read as they are (the plan is the natural one, so give forced files with only= and read the boss table by `boss`).

var _dir: String = ""


func _initialize() -> void:
	var tier: int = 5
	var data_path: String = "res://data"
	var only: PackedStringArray = PackedStringArray()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("dir="):
			_dir = argument.trim_prefix("dir=")
		if argument.begins_with("tier="):
			tier = int(argument.trim_prefix("tier="))
		if argument.begins_with("data="):
			data_path = argument.trim_prefix("data=")
		if argument.begins_with("only="):
			only = argument.trim_prefix("only=").split(",", false)
	var game: GameData = GameData.load_from(data_path)
	if game == null or game.run == null:
		quit(2)
		return
	var dir: DirAccess = DirAccess.open(_dir)
	if dir == null:
		printerr("cannot open %s" % _dir)
		quit(2)
		return
	var files: PackedStringArray = dir.get_files()
	files.sort()
	var runs: Array = []
	for file: String in files:
		if not file.ends_with(".json"):
			continue
		if not only.is_empty() and not only.has(file):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_dir.path_join(file)))
		if typeof(parsed) != TYPE_DICTIONARY:
			continue
		var data: Dictionary = parsed
		if String(data.get("mode", "")) != "rates" or not bool(data.get("advanced", false)) or int(data.get("tier", 0)) != tier:
			continue
		if bool(data.get("relaxed", false)) or String(data.get("pool", "base")) != "base":
			continue
		runs.append_array(data.get("rows", []))
	var reached: Dictionary = {}
	var lost: Dictionary = {}
	var boss_reached: Dictionary = {}
	var boss_won: Dictionary = {}
	var band_of: Dictionary = {}
	var seg_runs: Dictionary = {}                              # segment id to [runs, wins]
	var stack_runs: Dictionary = {}                            # "top|middle|bottom" to [plays, lost by wave 6, seeds]
	var stack_seeds: Dictionary = {}
	var all_won: int = 0
	for row: Dictionary in runs:
		var plan: Dictionary = MapAssembler.plan(int(row["seed"]), game.run, tier, true)
		if plan.is_empty():
			continue
		var pack_ids: Array = plan["packs"]
		all_won += 1 if bool(row["won"]) else 0
		for seg: String in [String(plan["top"]), String(plan["middle"]), String(plan["bottom"])]:
			if not seg_runs.has(seg):
				seg_runs[seg] = [0, 0]
			seg_runs[seg][0] = int(seg_runs[seg][0]) + 1
			seg_runs[seg][1] = int(seg_runs[seg][1]) + (1 if bool(row["won"]) else 0)
		var stack_key: String = "%s|%s|%s" % [plan["top"], plan["middle"], plan["bottom"]]
		if not stack_runs.has(stack_key):
			stack_runs[stack_key] = [0, 0]
			stack_seeds[stack_key] = {}
		stack_runs[stack_key][0] = int(stack_runs[stack_key][0]) + 1
		if not bool(row["won"]) and int(row["cleared"]) + 1 <= 6:
			stack_runs[stack_key][1] = int(stack_runs[stack_key][1]) + 1
		stack_seeds[stack_key][int(row["seed"])] = true
		for band: int in range(1, pack_ids.size() + 1):
			var id: String = String(pack_ids[band - 1])
			band_of[id] = band
			var first: int = (band - 1) * 3 + 1
			if int(row["reached"]) < first:
				continue
			reached[id] = int(reached.get(id, 0)) + 1
			var final_wave: int = int(row["cleared"]) + 1
			if not bool(row["won"]) and final_wave >= first and final_wave <= first + 2:
				lost[id] = int(lost.get(id, 0)) + 1
			if band == pack_ids.size() and int(row["reached"]) >= 18:
				boss_reached[id] = int(boss_reached.get(id, 0)) + 1
				if bool(row["won"]):
					boss_won[id] = int(boss_won.get(id, 0)) + 1
	print("### Fair packs (bands 1 to 5: at most 10% of the runs that reach the pack's first wave lose in its three waves) and boss packs (band 6: 45% to 70% of the runs that start wave 18 win)\n")
	print("Rows read: %d runs, tier %d, Advanced, Normal, base cards.\n" % [runs.size(), tier])
	print("| Band | Pack | Runs that reached its first wave | Lost in its waves | Share lost | Bar | Boss: runs that started wave 18 | Won | Share won | Bar |")
	print("|---|---|---|---|---|---|---|---|---|---|")
	var ids: Array = band_of.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		if band_of[a] != band_of[b]:
			return band_of[a] < band_of[b]
		return a < b)
	for id: String in ids:
		var band: int = int(band_of[id])
		var n: int = int(reached.get(id, 0))
		var l: int = int(lost.get(id, 0))
		var share: String = "-" if n == 0 else "%.1f%%" % (100.0 * l / n)
		var bar: String = "-"
		if band < 6 and n > 0:
			bar = "yes" if float(l) / n <= 0.10 else "**NO**"
		var br: int = int(boss_reached.get(id, 0))
		var bw: int = int(boss_won.get(id, 0))
		var bshare: String = "-"
		var bbar: String = "-"
		if band == 6 and br > 0:
			bshare = "%.1f%%" % (100.0 * bw / br)
			bbar = "yes" if float(bw) / br >= 0.45 and float(bw) / br <= 0.70 else "**NO**"
		print("| %d | %s | %d | %d | %s | %s | %d | %d | %s | %s |" % [band, id, n, l, share, bar, br, bw, bshare, bbar])
	print("\n### Fair maps (RULES 14.8: runs on maps that use a segment win at least 75% as often as all runs; no stack that 4 or more seeds use loses more than 10% of its plays by wave 6)\n")
	print("| Segment | Runs | Won | Share won | Against all runs (%.1f%%) | Bar (at least 75%%) |" % (100.0 * all_won / maxf(runs.size(), 1.0)))
	print("|---|---|---|---|---|---|")
	var segs: Array = seg_runs.keys()
	segs.sort()
	var all_rate: float = float(all_won) / maxf(runs.size(), 1.0)
	for seg: String in segs:
		var rate: float = float(seg_runs[seg][1]) / float(seg_runs[seg][0])
		print("| %s | %d | %d | %.1f%% | %.2f | %s |" % [seg, seg_runs[seg][0], seg_runs[seg][1], 100.0 * rate, rate / maxf(all_rate, 0.0001), "yes" if rate / maxf(all_rate, 0.0001) >= 0.75 else "**NO**"])
	print("\n| Stack | Seeds | Plays | Lost by wave 6 | Share | Bar (at most 10%) |")
	print("|---|---|---|---|---|---|")
	var stacks: Array = stack_runs.keys()
	stacks.sort()
	var flagged: int = 0
	var counted: int = 0
	for key: String in stacks:
		var seeds: int = (stack_seeds[key] as Dictionary).size()
		if seeds < 4:
			continue
		counted += 1
		var plays: int = int(stack_runs[key][0])
		var early: int = int(stack_runs[key][1])
		var ok: bool = float(early) / plays <= 0.10
		flagged += 0 if ok else 1
		print("| %s | %d | %d | %d | %.1f%% | %s |" % [key, seeds, plays, early, 100.0 * early / plays, "yes" if ok else "**NO**"])
	print("\nStacks with 4 or more seeds: %d, over the bar: %d." % [counted, flagged])
	quit(0)
