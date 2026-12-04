# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## E9.2: the tables of the region 9 pass that summary.gd does not print, from the raw folder of run_e92.sh (no number is typed by hand).
##
##   godot --headless --path . --script res://tools/balance/e92_summary.gd -- dir=res://docs/balance/raw/2026-12-03-e92 [part=waves|repairs|use|tiers|gates|tallwide|solo|all]
##
## waves    lives lost in each wave by the plain recipe's best Normal placement (the first sight bar: a new creature's first wave costs at most 2)
## repairs  repair gold as a share of all gold, for the plain recipe's wins and for the three-star builds of the searches (EXPANSION2 12.2: 3 to 8%)
## use      which towers stand in three-star builds, level by level, and the towers no three-star build used (dominant and dead towers)
## tiers    which tier 4 to 6 paths stand in three-star builds, and the gold put into tiers 4 to 6
## gates    the three-star builds of the searches played at every gate placement: the share that still win ("Gates matter")
## tallwide the tall and wide searches against the any-tower search
## solo     the lone attacker searches
## adv      (not in `all`) the Advanced run rates files of one folder, by strategy and by the wave a lost run ended in: `dir=` is the folder, `prefix=` the file name start
## It reads only files this tool chain wrote, prints markdown and writes nothing.

var _dir: String = ""
var _levels: Array[String] = ["r9_l1", "r9_l2", "r9_l3", "r9_l4", "r9_l5", "r9_l6"]
var _game: GameData = null
## Tower id of every built-name (a base tower id or a path id).
var _owner: Dictionary = {}


func _initialize() -> void:
	var part: String = "all"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("dir="):
			_dir = argument.trim_prefix("dir=")
		if argument.begins_with("part="):
			part = argument.trim_prefix("part=")
		if argument.begins_with("levels="):
			_levels.clear()
			for id: String in argument.trim_prefix("levels=").split(",", false):
				_levels.append(id)
	_game = GameData.load_from("res://data")
	if _game == null:
		quit(2)
		return
	for id: StringName in _game.catalog.tower_ids():
		var tower: TowerType = _game.catalog.tower(id)
		_owner[String(id)] = String(id)
		for spec: StringName in tower.specs:
			_owner[String(spec)] = String(id)
	if part in ["all", "waves"]:
		_waves()
	if part in ["all", "repairs"]:
		_repairs()
	if part in ["all", "use"]:
		_use()
	if part in ["all", "tiers"]:
		_tiers()
	if part in ["all", "gates"]:
		_gates()
	if part in ["all", "tallwide"]:
		_tallwide()
	if part in ["all", "solo"]:
		_solo()
	if part == "adv":
		_adv()
	quit(0)


func _read(rel: String) -> Dictionary:
	var path: String = _dir.path_join(rel)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _label(id: String) -> String:
	return "%s-%s" % [id.get_slice("_", 0).substr(1), id.get_slice("_l", 1)]


func _row(cells: Array) -> void:
	print("| " + " | ".join(PackedStringArray(cells.map(func(c: Variant) -> String: return str(c)))) + " |")


func _head(cells: Array) -> void:
	_row(cells)
	print("|" + "---|".repeat(cells.size()))


func _pct(part: float, whole: float) -> String:
	return "-" if whole <= 0.0 else "%.1f%%" % (100.0 * part / whole)


## The plain recipe's best Normal placement: the win with the most lives, else the loss that cleared the most waves.
func _best_plain(data: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_rank: int = -1
	for p: Dictionary in data.get("placements", []):
		if String(p.get("mode", "")) != "normal":
			continue
		var rank: int = (1000000 + int(p["lives"]) * 8 + int(p["stars"])) if bool(p["won"]) else (int(p["cleared"]) * 100 + int(p["lives"]))
		if rank > best_rank:
			best_rank = rank
			best = p
	return best


func _waves() -> void:
	print("\n### Lives lost in each wave: the plain recipe's best Normal placement\n")
	_head(["Level", "Best placement", "Result", "Lives lost by wave (1 to 12)", "New creature's first wave", "Lives lost there", "Bar (at most 2)"])
	var first_sight: Dictionary = _first_sights()
	for id: String in _levels:
		var data: Dictionary = _read("a/%s_plain.json" % id)
		if data.is_empty():
			continue
		var best: Dictionary = _best_plain(data)
		# E10.2 fix: `lives_at` holds the lives when each wave STARTS (the first entry is the lives before wave 1), so wave w cost lives_at[w - 1]
		# less the next entry, and the last wave cost the entry less the lives at the end. E9.2 read it one wave late and left the last wave out.
		var lost: Array = []
		var starts: Array = best.get("lives_at", [])
		for i: int in starts.size():
			var after: int = int(starts[i + 1]) if i + 1 < starts.size() else int(best.get("lives", 0))
			lost.append(int(starts[i]) - after)
		var sight: PackedStringArray = PackedStringArray()
		var cost: PackedStringArray = PackedStringArray()
		var met: String = "-"
		for entry: Array in first_sight.get(id, []):
			var wave: int = int(entry[0])
			if lost.size() >= wave:
				sight.append("wave %d, %s" % [wave, entry[1]])
				cost.append(str(int(lost[wave - 1])))
				if met != "**NO**":
					met = "yes" if int(lost[wave - 1]) <= 2 else "**NO**"
		_row([_label(id), best.get("gate", "?"), "won, %d lives" % int(best["lives"]) if bool(best["won"]) else "lost in wave %d" % (int(best["cleared"]) + 1),
			", ".join(PackedStringArray(lost.map(func(v: Variant) -> String: return str(v)))), "; ".join(sight) if not sight.is_empty() else "-",
			"; ".join(cost) if not cost.is_empty() else "-", met])


## E10.2: for each listed level, the creatures that no earlier level of the campaign has, with the first wave (1 based) each shows up in.
func _first_sights() -> Dictionary:
	var seen: Dictionary = {}
	var out: Dictionary = {}
	for region: Dictionary in _game.campaign:
		for id: StringName in region["levels"]:
			var level: LevelData = _game.levels[id]
			var first_wave: Dictionary = {}
			for w: int in level.waves.size():
				for group: WaveGroup in level.waves[w].groups:
					if not first_wave.has(group.enemy):
						first_wave[group.enemy] = w + 1
			var found: Array = []
			for enemy: StringName in first_wave:
				if not seen.has(enemy):
					found.append([int(first_wave[enemy]), String(enemy)])
					seen[enemy] = true
			found.sort()
			out[String(id)] = found
	return out


func _repairs() -> void:
	print("\n### Repair gold as a share of all gold (EXPANSION2 12.2 gives 3 to 8% in region 9 and 8 to 15% in region 16; a straight line puts the band at 3.7 to 9% in region 10, 4.4 to 10% in 11, 5.1 to 11% in 12 and 5.9 to 12% in 13; over 20% is too strong, below 2% too weak)\n")
	_head(["Level", "Plain best: repairs / gold in", "Plain best share", "Plain, every winning placement: share (min, max)", "Any-tower search: best win share",
		"Three-star builds of the search: mean share (builds)", "Top gold into tiers 4 to 6, plain best"])
	for id: String in _levels:
		var data: Dictionary = _read("a/%s_plain.json" % id)
		if data.is_empty():
			continue
		var best: Dictionary = _best_plain(data)
		var lo: float = 1.0
		var hi: float = 0.0
		var any: bool = false
		for p: Dictionary in data.get("placements", []):
			if String(p.get("mode", "")) == "normal" and bool(p["won"]) and p.has("gold_in") and int(p["gold_in"]) > 0:
				var share: float = float(int(p.get("repair_gold", 0))) / float(int(p["gold_in"]))
				lo = minf(lo, share)
				hi = maxf(hi, share)
				any = true
		var search: Dictionary = _read("s/%s_search_any.json" % id)
		var best_win: String = "-"
		if search.has("best_win") and (search["best_win"]["result"] as Dictionary).has("gold_in"):
			var r: Dictionary = search["best_win"]["result"]
			best_win = _pct(float(int(r.get("repair_gold", 0))), float(int(r["gold_in"])))
		var rep: float = 0.0
		var gin: float = 0.0
		var n: int = 0
		for item: Dictionary in search.get("three_star_all", []):
			if item.has("gold_in") and int(item["gold_in"]) > 0:
				rep += float(int(item.get("repair_gold", 0)))
				gin += float(int(item["gold_in"]))
				n += 1
		_row([_label(id), "%d / %d" % [int(best.get("repair_gold", 0)), int(best.get("gold_in", 0))] if best.has("gold_in") else "no tower damage",
			_pct(float(int(best.get("repair_gold", 0))), float(int(best.get("gold_in", 0)))) if best.has("gold_in") else "-",
			"%s to %s" % [_pct(lo, 1.0), _pct(hi, 1.0)] if any else "-", best_win, "%s (%d)" % [_pct(rep, gin), n] if n > 0 else "-",
			int(best.get("high_gold", 0))])


func _use() -> void:
	print("
### Towers in three-star builds of the any-tower searches: the share of all the three-star builds the search found that hold at least one tower of the kind
")
	var ids: Array = []
	for id: StringName in _game.catalog.tower_ids():
		ids.append(String(id))
	var head: Array = ["Level", "Three-star builds found"]
	head.append_array(ids)
	_head(head)
	var totals: Dictionary = {}
	var kept_all: int = 0
	for level: String in _levels:
		var search: Dictionary = _read("s/%s_search_any.json" % level)
		if search.is_empty():
			continue
		# E10.2: the count of ALL the three-star builds the search found (`three_star_builds_using`, each tower and path counted once a build), not only
		# the first 400 it kept. A tower counts in a build when the build holds the tower or one of its paths.
		var found: int = int(search.get("three_star_found", 0))
		var using: Dictionary = search.get("three_star_builds_using", {})
		var with_tower: Dictionary = {}
		for key: String in using:
			if _owner.has(key) and key == _owner[key]:
				with_tower[key] = int(using[key])
		var cells: Array = [_label(level), "%d" % found]
		kept_all += found
		for id: String in ids:
			cells.append("%.0f%%" % (100.0 * int(with_tower.get(id, 0)) / maxf(found, 1.0)))
			totals[id] = int(totals.get(id, 0)) + int(with_tower.get(id, 0))
		_row(cells)
	var cells_total: Array = ["All levels", kept_all]
	for id: String in ids:
		cells_total.append("%.0f%%" % (100.0 * int(totals.get(id, 0)) / maxf(kept_all, 1.0)))
	_row(cells_total)
	print("
A tower that no kept build holds is dead on that level (a tower the level does not offer shows 0% too). A share near 100% is a tower the three-star builds cannot do without.
")


func _tiers() -> void:
	print("\n### Tier 4 to 6 paths in three-star builds of the any-tower searches (the builds the search kept, at most 400 a level)\n")
	var counts: Dictionary = {}
	var builds: int = 0
	var high_sum: float = 0.0
	var tier_total: Dictionary = {"4": 0, "5": 0, "6": 0}
	var per_level: Array = []
	for level: String in _levels:
		var search: Dictionary = _read("s/%s_search_any.json" % level)
		var kept: Array = search.get("three_star_all", [])
		var level_high: float = 0.0
		var level_n: int = 0
		var deepest: Dictionary = {}
		for item: Dictionary in kept:
			var use: Dictionary = item.get("tier_use", {})
			var has_tier: Dictionary = {}
			builds += 1
			level_n += 1
			level_high += float(int(item.get("high_gold", 0)))
			high_sum += float(int(item.get("high_gold", 0)))
			for key: String in use:
				counts[key] = int(counts.get(key, 0)) + 1
				var t: String = key.get_slice("@", 1)
				if tier_total.has(t):
					tier_total[t] = int(tier_total[t]) + int(use[key])
				has_tier[t] = true
			for t: String in has_tier:
				deepest[t] = int(deepest.get(t, 0)) + 1
		per_level.append([_label(level), level_n, "%.0f" % (level_high / maxf(level_n, 1.0)), deepest.get("4", 0), deepest.get("5", 0), deepest.get("6", 0)])
	_head(["Level", "Three-star builds kept", "Mean gold into tiers 4 to 6", "Builds with a tier 4 path", "with a tier 5", "with a tier 6"])
	for row: Array in per_level:
		_row(row)
	print("\nTower count at each tier, summed over the kept builds: tier 4 %d, tier 5 %d, tier 6 %d.\n" % [int(tier_total["4"]), int(tier_total["5"]), int(tier_total["6"])])
	_head(["Path at tier", "Three-star builds with it"])
	var keys: Array = counts.keys()
	keys.sort_custom(func(a: String, b: String) -> bool:
		var ta: int = int(a.get_slice("@", 1))
		var tb: int = int(b.get_slice("@", 1))
		if ta != tb:
			return ta < tb
		return a < b)
	for key: String in keys:
		_row([key, counts[key]])
	var seen_paths: Dictionary = {}
	for key: String in keys:
		seen_paths[key.get_slice("@", 0)] = true
	var missing: Array = []
	for id: StringName in _game.catalog.tower_ids():
		var tower: TowerType = _game.catalog.tower(id)
		if tower.kind != &"attack":
			continue
		for spec: StringName in tower.specs:
			if not seen_paths.has(String(spec)):
				missing.append(String(spec))
	print("\nAttacking paths with no tier 4 to 6 in any kept three-star build: %s.\n" % (", ".join(PackedStringArray(missing)) if not missing.is_empty() else "none"))


func _gates() -> void:
	print("\n### Gates matter: the three-star builds of the searches played at every gate placement that seals no entrance (Normal)\n")
	_head(["Level", "Search", "Builds replayed", "Placements each", "Plays", "Wins", "Share won", "Three stars", "Share three stars", "Builds that win at no gates", "Bar (60% in region 9 to 25% in region 16: 55% in region 10, 50% in 11, 45% in 12, 40% in 13)"])
	var total_plays: int = 0
	var total_wins: int = 0
	for level: String in _levels:
		for kind: String in ["any", "tall", "wide"]:
			var data: Dictionary = _read("g/%s_search_%s_gates.json" % [level, kind])
			if data.is_empty():
				continue
			var plays: int = 0
			var wins: int = 0
			var threes: int = 0
			var bases: Dictionary = {}
			var none_wins: int = 0
			var per_base: int = 0
			for row: Dictionary in data.get("rows", []):
				plays += 1
				var base: String = String(row["label"]).get_slice("@", 0)
				bases[base] = int(bases.get(base, 0)) + 1
				if bool(row["won"]):
					wins += 1
					if int(row["stars"]) == 7:
						threes += 1
					if String(row["label"]).get_slice("@", 1) == "none":
						none_wins += 1
			total_plays += plays
			total_wins += wins
			for key: String in bases:
				per_base = maxi(per_base, int(bases[key]))
			_row([_label(level), kind, bases.size(), per_base, plays, wins, _pct(wins, plays), threes, _pct(threes, plays), none_wins, ""])
	print("\nAll rows together: %d plays, %d wins (%s).\n" % [total_plays, total_wins, _pct(total_wins, total_plays)])


func _tallwide() -> void:
	print("\n### Tall and wide searches (PROGRESSION 6.1): both must win on every level with a top tier of 5 or 6\n")
	_head(["Level", "Search", "Builds tried", "Wins", "Three-star wins", "Best lives", "Best score of a win", "Best score of a three-star win", "Stopped on the time limit"])
	for level: String in _levels:
		for kind: String in ["any", "tall", "wide"]:
			var d: Dictionary = _read("s/%s_search_%s.json" % [level, kind])
			if d.is_empty():
				continue
			var best_lives: String = "-"
			if d.has("best_win"):
				best_lives = str(int(d["best_win"]["result"]["lives"]))
			_row([_label(level), kind, int(d["evals"]), int(d["wins"]), int(d["three_star_found"]), best_lives, int(d.get("score_best", 0)),
				int(d.get("score_best_three", 0)), "yes" if bool(d.get("stopped_budget", false)) else "no"])


func _solo() -> void:
	print("\n### Lone attacker searches: no three-star win is a pass (Sling Post, Firefly Jar, Lighthouse or Dovecote, one at a time, plus the level's support towers)\n")
	_head(["Level", "Attacker", "Seed", "Builds tried", "Lost / 1 / 2 / 3 stars", "Wins that met the star 3 rule", "Best lives in such a win", "Three-star wins", "Best result"])
	for level: String in _levels:
		for tower: String in ["sling_post", "firefly_jar", "lighthouse", "dovecote"]:
			for suffix: String in ["a", "b"]:
				var d: Dictionary = _read("l/%s_solo_%s_%s.json" % [level, tower, suffix])
				if d.is_empty():
					continue
				var o: Dictionary = d["outcomes"]
				var best: String = "-"
				if d.has("best_win"):
					var r: Dictionary = d["best_win"]["result"]
					best = "%d lives, %d stars" % [int(r["lives"]), _stars(int(r["stars"]))]
				elif d.has("top"):
					best = "no win; best cleared %d waves" % int(d["top"]["result"]["cleared"])
				_row([_label(level), tower, int(d["seed"]), int(d["evals"]), "%d / %d / %d / %d" % [int(o["lost"]), int(o["1"]), int(o["2"]), int(o["3"])],
					int(d.get("rule3_wins", 0)), d.get("rule3_best_lives", "-"), int(d["three_star_found"]), best])


func _stars(bits: int) -> int:
	return (1 if (bits & 1) != 0 else 0) + (1 if (bits & 2) != 0 else 0) + (1 if (bits & 4) != 0 else 0)


## The Advanced run's rates files whose name starts with `prefix` (default adv5_base_r0_) in dir/r: win rate by strategy, and where lost runs ended.
func _adv() -> void:
	var prefix: String = "adv5_base_r0_"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("prefix="):
			prefix = argument.trim_prefix("prefix=")
	var folder: String = "r"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("folder="):
			folder = argument.trim_prefix("folder=")
	var dir: DirAccess = DirAccess.open(_dir.path_join(folder))
	if dir == null:
		return
	var rows: Array = []
	var files: PackedStringArray = dir.get_files()
	files.sort()
	for file: String in files:
		if file.begins_with(prefix) and file.ends_with(".json"):
			var d: Dictionary = _read("%s/%s" % [folder, file])
			rows.append_array(d.get("rows", []))
	print("
### Advanced runs, files %s*: %d runs
" % [prefix, rows.size()])
	var by: Dictionary = {}
	var lost_at: Dictionary = {}
	for r: Dictionary in rows:
		var id: String = String(r["strategy"])
		if not by.has(id):
			by[id] = [0, 0, 0, 0.0, 0.0]
		by[id][0] = int(by[id][0]) + 1
		by[id][1] = int(by[id][1]) + (1 if bool(r["won"]) else 0)
		by[id][2] = int(by[id][2]) + (1 if int(r["reached"]) >= 18 else 0)
		by[id][3] = float(by[id][3]) + float(int(r.get("high_gold", 0)))
		by[id][4] = float(by[id][4]) + float(int(r.get("repair_gold", 0)))
		if not bool(r["won"]):
			var wave: int = int(r["cleared"]) + 1
			lost_at[wave] = int(lost_at.get(wave, 0)) + 1
	_head(["Strategy", "Runs", "Won", "Win rate", "Started wave 18", "Mean gold into tiers 4 to 6", "Mean repairs"])
	var ids: Array = by.keys()
	ids.sort()
	for id: String in ids:
		var v: Array = by[id]
		_row([id, v[0], v[1], _pct(float(v[1]), float(v[0])), v[2], "%.0f" % (float(v[3]) / float(v[0])), "%.0f" % (float(v[4]) / float(v[0]))])
	var waves: Array = lost_at.keys()
	waves.sort()
	var parts: PackedStringArray = PackedStringArray()
	for w: int in waves:
		parts.append("wave %d: %d" % [w, lost_at[w]])
	print("
Where the lost runs ended: " + ", ".join(parts) + ".
")
