# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## E9.2: the rough model of PROGRESSION 1.11 for tiers 4 to 6, read from data/stats/towers.json and enemies.json (no sim, no plays).
##
##   godot --headless --path . --script res://tools/balance/rough_model.gd -- [out=PATH] [towers=PATH]   (towers=: another towers.json, for a what-if)
##
## For every attacking path: its power (damage times the creatures one shot hits, over the reload) at tiers 3 to 6 as a multiple of tier 3
## (PROGRESSION 1.4: about 1.45, 1.9 and 2.5), and its useful damage per second for each 100 gold spent in all, at tiers 4 to 6 as a share of
## tier 3 (about 0.9, 0.8 and 0.75). Useful damage counts the overkill on a kill and the armor (a tower with "pierce" ignores it). One shot
## counts 1 creature, a chain 1 plus its jumps, and Triple Bow 3 targets; splash, line and pulse are not counted (they cancel in a ratio, but
## Star Bloom's tier 6 splash grows, so its ratio is a little low). Averaged over strengths 300, 350, 400, 450 and 500. Tinker's Shed is
## judged by mends against the damage that creatures deal (the second table).
## It writes only the markdown to stdout, and to `out` when given (a path under docs/balance/ or %TEMP%).

const STRENGTHS: Array[int] = [300, 350, 400, 450, 500]
## Columns: label, health at strength 100, armor, whether the creature is a boss (no overkill is counted for a boss).
const COLUMNS: Array = [
	["Scamp", 40, 0, false], ["Pip", 21, 0, false], ["Shellback", 90, 4, false], ["Gnawler", 70, 0, false],
	["Boss, armor 0", 3000, 0, true], ["Boss, armor 4", 3000, 4, true], ["Boss, armor 10", 3000, 10, true],
]

var _lines: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var args: Dictionary = {}
	for argument: String in OS.get_cmdline_user_args():
		var parts: PackedStringArray = argument.split("=", true, 1)
		if parts.size() == 2:
			args[parts[0]] = parts[1]
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(args.get("towers", "res://data/stats/towers.json"))))
	if not parsed is Dictionary:
		printerr("cannot read towers.json")
		quit(2)
		return
	var towers: Array = (parsed as Dictionary)["towers"]
	var paths: Array = []                         # [label, tower id, [steps by tier 1 to 6: Dictionary]]
	for tower: Dictionary in towers:
		if String(tower["kind"]) != "attack":
			continue
		var tiers: Array = tower["tiers"]
		for spec: Dictionary in tower["specs"]:
			var steps: Array = [tiers[0], tiers[1], spec]
			if spec.has("high_tiers"):
				steps.append_array(spec["high_tiers"])
			paths.append([String(spec["name"]), String(tower["id"]), steps])
	_lines.append("Power at tier N as a multiple of tier 3 (damage times creatures hit over reload), and the cost in all:")
	_lines.append("")
	_lines.append("| Path | Tower | Power t3 | x t4 | x t5 | x t6 | Total gold t3 | t4 | t5 | t6 |")
	_lines.append("|---|---|---|---|---|---|---|---|---|---|")
	for item: Array in paths:
		var steps: Array = item[2]
		if steps.size() < 6:
			continue
		var p3: float = _power(steps[2])
		var row: String = "| %s | %s | %.1f" % [item[0], item[1], p3]
		for t: int in range(3, 6):
			row += " | %.2f" % (_power(steps[t]) / p3)
		row += " | %d" % _cum(steps, 3)
		for t: int in range(4, 7):
			row += " | %d" % _cum(steps, t)
		_lines.append(row + " |")
	_lines.append("")
	_lines.append("Useful damage per second for each 100 gold, tier 3, and tiers 4, 5 and 6 as a share of it (average of strengths 300 to 500):")
	_lines.append("")
	var head: String = "| Path |"
	var rule: String = "|---|"
	for col: Array in COLUMNS:
		head += " %s t3 | t4 | t5 | t6 |" % col[0]
		rule += "---|---|---|---|"
	_lines.append(head)
	_lines.append(rule)
	var mean_share: Array[float] = [0.0, 0.0, 0.0]
	var counted: int = 0
	for item: Array in paths:
		var steps: Array = item[2]
		if steps.size() < 6:
			continue
		var row: String = "| %s |" % item[0]
		for col: Array in COLUMNS:
			var base: float = _value(steps, 3, col)
			row += " %.1f |" % base
			for t: int in range(4, 7):
				var v: float = _value(steps, t, col)
				row += " %s |" % ("-" if base <= 0.0 else "%.2f" % (v / base))
				if base > 0.0 and col[0] == "Scamp":
					mean_share[t - 4] += v / base
			if col[0] == "Scamp" and base > 0.0:
				counted += 1
		_lines.append(row)
	# The winner of each column at tier 3 and at tier 6 (PROGRESSION 6.1: each column keeps its tier 3 winner at tier 6; no tier 6 path is best everywhere).
	_lines.append("")
	_lines.append("Winner of each column (useful damage per 100 gold) at tier 3 and at tier 6, and the lowest and highest tier 6 value as a share of the path's own tier 3:")
	_lines.append("")
	_lines.append("| Column | Winner at tier 3 | Winner at tier 6 | Same | Paths at 0.6 to 0.9 of their own tier 3 at tier 6 | Lowest share (path) | Highest share (path) |")
	_lines.append("|---|---|---|---|---|---|---|")
	var wins6: Dictionary = {}
	for col: Array in COLUMNS:
		var best3: String = ""
		var best3_v: float = -1.0
		var best6: String = ""
		var best6_v: float = -1.0
		var in_band: int = 0
		var total: int = 0
		var low: float = 99.0
		var low_name: String = ""
		var high: float = 0.0
		var high_name: String = ""
		for item: Array in paths:
			var steps: Array = item[2]
			if steps.size() < 6:
				continue
			var v3: float = _value(steps, 3, col)
			var v6: float = _value(steps, 6, col)
			if v3 <= 0.0:
				continue
			if v3 > best3_v:
				best3_v = v3
				best3 = item[0]
			if v6 > best6_v:
				best6_v = v6
				best6 = item[0]
			var share: float = v6 / v3
			total += 1
			if share >= 0.6 and share <= 0.9:
				in_band += 1
			if share < low:
				low = share
				low_name = item[0]
			if share > high:
				high = share
				high_name = item[0]
		wins6[best6] = int(wins6.get(best6, 0)) + 1
		_lines.append("| %s | %s | %s | %s | %d of %d | %.2f (%s) | %.2f (%s) |" % [col[0], best3, best6, "yes" if best3 == best6 else "no", in_band, total, low, low_name, high, high_name])
	var everywhere: PackedStringArray = PackedStringArray()
	for key: String in wins6.keys():
		if int(wins6[key]) == COLUMNS.size():
			everywhere.append(key)
	_lines.append("")
	_lines.append("A tier 6 path that wins every column: %s." % (", ".join(everywhere) if not everywhere.is_empty() else "none"))
	if counted > 0:
		_lines.append("")
		_lines.append("Mean share of tier 3 on the Scamp column over %d paths: tier 4 %.2f, tier 5 %.2f, tier 6 %.2f." % [counted, mean_share[0] / counted, mean_share[1] / counted, mean_share[2] / counted])
	_lines.append("")
	for line: String in _lines:
		print(line)
	var out_path: String = String(args.get("out", ""))
	if out_path != "":
		var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if file != null:
			file.store_string("\n".join(_lines) + "\n")
	quit(0)


func _power(step: Dictionary) -> float:
	var shots: float = 1.0
	if step.has("jumps"):
		shots = 1.0 + float(int(step["jumps"]))
	if step.has("targets"):
		shots = float(int(step["targets"]))
	var reload_s: float = float(int(step["reload_ms"])) / 1000.0
	return (_hit_avg(step, 0) * shots + _sting_dps(step, 0) * reload_s) / reload_s


## E10.2: the average damage of one hit on a creature that stays in reach for HITS hits, before armor. A Lighthouse's build up adds `build_step` a hit
## up to `build_max` (a path that keeps its build up, `build_keep_ms`, goes on across creatures, so it is counted over twice the hits). The other
## towers hit for their `damage`.
const HITS: int = 12


func _build_bonus(step: Dictionary) -> float:
	if not step.has("build_step"):
		return 0.0
	var count: int = HITS * (2 if step.has("build_keep_ms") else 1)
	var sum: float = 0.0
	for k: int in count:
		sum += minf(float(k * int(step["build_step"])), float(int(step["build_max"])))
	return sum / float(count)


## The average useful damage of one hit against `armor`: the Lighthouse's build up included, and a Woodpecker's pecks taking armor away hit by hit.
func _hit_avg(step: Dictionary, armor: int) -> float:
	var bonus: float = _build_bonus(step)
	var base: float = float(int(step["damage"]))
	if step.has("pierce"):
		return base + bonus
	var peck: int = int(step.get("peck", 0))
	var sum: float = 0.0
	for k: int in HITS:
		var left: int = maxi(armor - peck * k, 0)
		sum += maxf(base + bonus - float(left), 1.0)
	return sum / float(HITS)


## A Nettle Hut's sting: it lands every 0.5 s for `sting_ms` and each hit renews it, so a creature that is hit again within `sting_ms` takes
## `sting` less armor (at least 1) twice a second, for as long as the tower keeps hitting it (the rule of src/sim/battle.gd, _sting_ticks).
func _sting_dps(step: Dictionary, armor: int) -> float:
	if not step.has("sting"):
		return 0.0
	return 2.0 * float(maxi(int(step["sting"]) - armor, 1))


func _cum(steps: Array, tier: int) -> int:
	# The cost in all at `tier`: tier 1 and 2 of the base tower, then the path's steps.
	var total: int = 0
	for i: int in tier:
		total += int(steps[i]["cost"])
	return total


## Useful damage per second per 100 gold at `tier`, for a column, averaged over the strengths.
func _value(steps: Array, tier: int, col: Array) -> float:
	var step: Dictionary = steps[tier - 1]
	var hits_ground: bool = String(step["hits"]) != "air"
	if not hits_ground:                                # every column is a walker
		return 0.0
	var ignores: bool = step.has("pierce")
	var shots: float = 1.0
	if step.has("jumps"):
		shots = 1.0 + float(int(step["jumps"]))
	if step.has("targets"):
		shots = float(int(step["targets"]))
	var reload_s: float = float(int(step["reload_ms"])) / 1000.0
	var total: float = 0.0
	for strength: int in STRENGTHS:
		var health: float = float(int(col[1])) * float(strength) / 100.0
		var armor: int = int(col[2])
		var hit: float = _hit_avg(step, armor) if not ignores else float(int(step["damage"]))
		var useful: float = hit
		if not bool(col[3]):
			var needed: int = int(ceil(health / hit))
			useful = health / float(needed)             # useful damage of one hit on average, overkill taken out
		total += useful * shots / reload_s + _sting_dps(step, armor)
	var dps: float = total / float(STRENGTHS.size())
	return dps / float(_cum(steps, tier)) * 100.0
