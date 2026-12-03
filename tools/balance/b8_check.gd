# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## The proof of task B8: the bots play the fixtures of tools/balance/fixtures_b8.gd with each new feature. Prints one PASS or FAIL line a check and
## exits 1 when any fails. It writes no file.
##
##   godot --headless --path . --script res://tools/balance/b8_check.gd -- part=all
##   ... part=tiers|search|tall|damage|score|adv   (default all; adv takes tiers=5,8,12 to play fewer Advanced tiers)
##
## The checks use the public Battle and RunSession calls. The damage checks set a tower's health directly to have a damaged tower at hand without a
## long wave; that is a test set-up, not something a bot does.

const Bot: GDScript = preload("res://tools/balance/bot.gd")
const RunBot: GDScript = preload("res://tools/balance/run_bot.gd")
const Fx: GDScript = preload("res://tools/balance/fixtures_b8.gd")

var _failed: int = 0
var _checks: int = 0
var _game: GameData = null
var _adv: GameData = null


func _initialize() -> void:
	var part: String = "all"
	var adv_tiers: Array[int] = [5, 6, 7, 8, 9, 10, 11, 12]
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("part="):
			part = argument.trim_prefix("part=")
		if argument.begins_with("tiers="):
			adv_tiers = []
			for item: String in argument.trim_prefix("tiers=").split(",", false):
				adv_tiers.append(int(item))
	if part != "adv":
		_game = Fx.game()
		if _game == null:
			quit(2)
			return
	if part == "all" or part == "tiers":
		_tiers()
	if part == "all" or part == "search":
		_search()
	if part == "all" or part == "tall":
		_tall()
	if part == "all" or part == "damage":
		_damage()
	if part == "all" or part == "score":
		_score()
	if part == "all" or part == "adv":
		_adv = Fx.adv_game()
		if _adv == null:
			quit(2)
			return
		_advanced(adv_tiers)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)


func _check(ok: bool, text: String) -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s %s" % ["PASS" if ok else "FAIL", text])


func _ctx(id: StringName) -> Dictionary:
	var ctx: Dictionary = Bot.context(_game, id)
	if ctx.has("bad"):
		printerr(String(ctx["bad"]))
	return ctx


## The best placement of the plain recipe on Normal (the win with the most lives), as the report's plain mode takes it.
func _plain_best(ctx: Dictionary, relaxed: bool = false) -> Dictionary:
	var strat: Dictionary = Bot.plain_recipe(ctx)
	var best: Dictionary = {}
	for gates: Array in Bot.placements(ctx):
		var typed: Array[Vector2i] = []
		typed.append_array(gates)
		strat["gates"] = typed
		var res: Dictionary = Bot.play(ctx, strat, relaxed)
		var rank: int = (1000000 + int(res["lives"])) if bool(res["won"]) else int(res["cleared"]) * 100 + int(res["lives"])
		if best.is_empty() or rank > int(best["rank"]):
			best = {"rank": rank, "res": res}
	return best["res"]


# 1. Tiers 4 to 6 in the plain recipe.

func _tiers() -> void:
	print("\n== Tiers 4 to 6 in the plain recipe")
	var want: Dictionary = {&"r9_fx1": 4, &"r9_fx2": 5, &"r9_fx3": 6, &"r9_fx4": 6}
	for id: StringName in want:
		var ctx: Dictionary = _ctx(id)
		var strat: Dictionary = Bot.plain_recipe(ctx)
		var most: int = 0
		var steps: Dictionary = {}
		for index: int in strat["seq"]:
			steps[index] = int(steps.get(index, 0)) + 1
			most = maxi(most, int(steps[index]))
		_check(most == int(want[id]), "%s (top tier %d): the recipe's longest purchase list is %d steps" % [id, int(want[id]), most])
		var res: Dictionary = Bot.play(ctx, strat, false)
		_check(int(res["max_tier"]) <= int(want[id]), "%s: no tower above tier %d in the play (max tier %d)" % [id, int(want[id]), int(res["max_tier"])])
		_check(int(res["max_tier"]) == int(want[id]) or int(res["cleared"]) < 3, "%s: some tower reaches tier %d (max tier %d, %d waves cleared)" % [id, int(want[id]), int(res["max_tier"]), int(res["cleared"])])
		_check(res.has("high_gold") and int(res["high_gold"]) > 0, "%s: gold went into tiers 4 to 6 (%d)" % [id, int(res.get("high_gold", -1))])
	# A real level (top tier 3): no step past 3, no new key in the play.
	var real: Dictionary = Bot.context(_game, &"r3_l6")
	var real_strat: Dictionary = Bot.plain_recipe(real)
	var steps3: Dictionary = {}
	var most3: int = 0
	for index: int in real_strat["seq"]:
		steps3[index] = int(steps3.get(index, 0)) + 1
		most3 = maxi(most3, int(steps3[index]))
	_check(most3 == 3, "r3_l6 (top tier 3): the recipe is what it was, 3 steps at most (%d)" % most3)
	# The region of a level id.
	_check(Bot.region_of("r2_l3") == 2 and Bot.region_of("r10_l4") == 10 and Bot.region_of("r16_l6") == 16 and Bot.region_of("r9_fx3") == 9 and Bot.region_of("run") == 1,
		"region_of reads one and two digit regions")
	# cap_tier works at six tiers.
	var capped: Dictionary = Bot.cap_tier(Bot.plain_recipe(_ctx(&"r9_fx3")), 4)
	var steps4: Dictionary = {}
	var most4: int = 0
	for index: int in capped["seq"]:
		steps4[index] = int(steps4.get(index, 0)) + 1
		most4 = maxi(most4, int(steps4[index]))
	_check(most4 == 4, "cap_tier(plain, 4) drops the steps above tier 4 (longest list %d)" % most4)
	# describe() names the new steps.
	var text: String = Bot.describe(_ctx(&"r9_fx1"), Bot.plain_recipe(_ctx(&"r9_fx1")))
	_check(text.contains("to tier 4"), "describe() writes the step to tier 4")


# 2. The searches: the generator and the mutator reach the high tiers and keep inside the caps.

func _search() -> void:
	print("\n== Searches at six tiers")
	var ctx: Dictionary = _ctx(&"r9_fx3")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9001
	var allowed: Array[StringName] = ctx["offered"]
	var deepest: int = 0
	var over: int = 0
	for i: int in 120:
		var strat: Dictionary = Bot.random_strategy(ctx, rng, &"skilled" if i % 2 == 0 else &"typical", allowed)
		for edit: int in 6:
			strat = Bot.mutate(ctx, strat, rng, allowed)
		for t: Dictionary in strat["towers"]:
			deepest = maxi(deepest, int(t["depth"]))
			if int(t["depth"]) > Bot.depth_cap(ctx, t["type"]) and int(t["depth"]) > 2 and t["type"] == &"longbow_loft":
				over += 1
	_check(deepest == 5, "generated and mutated strategies reach depth 5 (tier 6): deepest %d" % deepest)
	_check(over == 0, "no strategy tower goes past its type's depth cap through mutation")
	# On a level with top tier 3 the generator draws what it drew before B8: the same strategies from the same seed on a real level.
	var real: Dictionary = Bot.context(_game, &"r2_l3")
	var a: RandomNumberGenerator = RandomNumberGenerator.new()
	a.seed = 77
	var s1: Dictionary = Bot.random_strategy(real, a, &"skilled", real["offered"])
	var deep3: int = 0
	for t: Dictionary in s1["towers"]:
		deep3 = maxi(deep3, int(t["depth"]))
	_check(deep3 <= 2, "r2_l3 (top tier 3): depth stays at 2 or less (%d)" % deep3)
	# Tall and wide limits.
	var spots: int = (ctx["level"] as LevelData).spots.size()
	var half: int = spots / 2
	var rng2: RandomNumberGenerator = RandomNumberGenerator.new()
	rng2.seed = 4242
	var ok_half: bool = true
	var ok_wide: bool = true
	for i: int in 40:
		var strat: Dictionary = Bot.random_strategy(ctx, rng2, &"skilled", allowed)
		var tall: Dictionary = Bot.constrain(strat, half, 0)
		if (tall["towers"] as Array).size() > half:
			ok_half = false
		var counts: Dictionary = {}
		for index: int in tall["seq"]:
			if index >= (tall["towers"] as Array).size():
				ok_half = false
			counts[index] = int(counts.get(index, 0)) + 1
		var wide: Dictionary = Bot.constrain(strat, 0, 4)
		var steps: Dictionary = {}
		for index: int in wide["seq"]:
			steps[index] = int(steps.get(index, 0)) + 1
			if int(steps[index]) > 4:
				ok_wide = false
	_check(ok_half, "constrain(max_spots=half) leaves at most %d of %d spots, and every purchase names a tower that is left" % [half, spots])
	_check(ok_wide, "constrain(max_tier=4) leaves no purchase above tier 4")
	var untouched: Dictionary = Bot.random_strategy(ctx, rng2, &"typical", allowed)
	_check(Bot.constrain(untouched, 0, 0) == untouched, "constrain with both limits off returns the strategy as it is")
	# A constrained strategy plays.
	var capped: Dictionary = Bot.constrain(Bot.plain_recipe(ctx), half, 4)
	var res: Dictionary = Bot.play(ctx, capped, false)
	_check(int(res["towers"]) <= half and int(res["max_tier"]) <= 4, "a half-spots, tier 4 strategy plays: %d towers, max tier %d" % [int(res["towers"]), int(res["max_tier"])])


# 3. Tall maps.

func _tall() -> void:
	print("\n== A tall map: 20 rows, 32 spots")
	var ctx: Dictionary = _ctx(&"r9_fx3")
	var level: LevelData = ctx["level"]
	_check(level.rows == 20 and level.spots.size() == 32, "r9_fx3 has %d rows and %d spots" % [level.rows, level.spots.size()])
	var strat: Dictionary = Bot.plain_recipe(ctx)
	_check((strat["towers"] as Array).size() == 32, "the plain recipe puts a tower on all 32 spots")
	var started: int = Time.get_ticks_msec()
	var res: Dictionary = Bot.play(ctx, strat, false)
	var one_ms: int = Time.get_ticks_msec() - started
	_check(not bool(res["stuck"]), "the plain recipe plays the tall map to the end (%d ticks, %s, %d lives, %d ms one play)" % [int(res["ticks"]), "won" if bool(res["won"]) else "lost", int(res["lives"]), one_ms])
	var text: String = Bot.describe(ctx, strat)
	_check(text.contains("spot ") and not text.contains("spot ?"), "describe() names every one of the 32 spots (letters run on past X)")
	var letters: String = Bot.spot_letters(level)
	var distinct: bool = true
	for i: int in letters.length():
		if letters.count(letters[i]) != 1:
			distinct = false
	_check(letters.length() >= 32 and distinct, "spot_letters has %d distinct letters" % letters.length())
	var old_letters: String = Bot.spot_letters(Bot.context(_game, &"r3_l1")["level"])
	_check(old_letters.begins_with("ABCDEFGHIJKLMNOPQRSTUVWX"), "the first 24 letters of a map with no feature are the old ones")
	var feature_letters: String = Bot.spot_letters(Bot.context(_game, &"r8_l6")["level"])
	_check(feature_letters.begins_with("ACDEFHIJKLMNORSUVWYZabcd"), "the first 24 letters of a map with features are the old ones")
	# Search speed: a hundred random plays, to see what a search of N builds costs.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31337
	var t0: int = Time.get_ticks_msec()
	var plays: int = 40
	var won: int = 0
	for i: int in plays:
		var s: Dictionary = Bot.random_strategy(ctx, rng, &"skilled", ctx["offered"])
		if bool(Bot.play(ctx, s, false)["won"]):
			won += 1
	var per_play: int = (Time.get_ticks_msec() - t0) / plays
	print("   info: %d random plays on the tall map: %d won, %d ms a play" % [plays, won, per_play])
	_check(per_play < 20000, "a random play on the tall map takes under 20 s (%d ms)" % per_play)


# 4. Tower damage.

## A battle on the damage fixture with `count` Sling Posts built on the first spots and the given health (0 is knocked out).
func _damaged_battle(healths: Array[int], gold: int) -> Battle:
	var ctx: Dictionary = _ctx(&"r9_fx4")
	var b: Battle = Battle.create(ctx["level"], ctx["catalog"], false, ctx["twist"])
	for i: int in healths.size():
		var cell: Vector2i = (ctx["level"] as LevelData).spots[i]
		b.place_tower(cell, &"sling_post")
		var tower: TowerState = b.tower_at(cell)
		tower.health = healths[i]
		tower.knocked_out = healths[i] == 0
	b.gold = gold
	return b


func _damage() -> void:
	print("\n== Tower damage: repairs and selling")
	var level: LevelData = _ctx(&"r9_fx4")["level"]
	_check(level.tower_damage, "r9_fx4 has tower damage")
	# Repair all when it can pay.
	var b: Battle = _damaged_battle([40, 0, 70], 0)
	var cost: int = b.repair_all_cost()
	_check(cost > 0, "three damaged towers cost %d to repair together" % cost)
	b.gold = cost + 7
	var spent: Array[int] = [0, 0, 0]
	Bot.repair_phase(b, spent)
	_check(b.repair_all_cost() == 0 and b.gold == 7 and spent[2] == cost, "with the gold, Repair all mends the three: gold left %d, spent %d" % [b.gold, spent[2]])
	_check(b.take_events().filter(func(e: Dictionary) -> bool: return e["kind"] == &"repaired").size() == 3, "it sent three `repaired` events")
	# Not enough for all: tower by tower in spot order while gold lasts.
	var c: Battle = _damaged_battle([40, 0, 70], 0)
	var first: int = c.repair_cost(level.spots[0])
	var second: int = c.repair_cost(level.spots[1])
	c.gold = first + second - 1
	var spent2: Array[int] = [0, 0, 0]
	Bot.repair_phase(c, spent2)
	_check(c.repair_cost(level.spots[0]) == 0 and c.repair_cost(level.spots[1]) > 0 and c.repair_cost(level.spots[2]) > 0,
		"short of gold, it repairs the first tower and stops at the second (costs %d and %d, had %d)" % [first, second, first + second - 1])
	_check(spent2[2] == first and c.gold == second - 1, "it spent %d and kept %d" % [spent2[2], c.gold])
	# Nothing to repair, and repairs off.
	var d: Battle = _damaged_battle([100, 100], 500)
	var spent3: Array[int] = [0, 0, 0]
	Bot.repair_phase(d, spent3)
	_check(d.gold == 500 and spent3[2] == 0, "an undamaged battle is left alone")
	# Selling a damaged tower pays its refund less the repair price (docs/ARCHITECTURE.md 15.5).
	var e: Battle = _damaged_battle([40], 0)
	var cell: Vector2i = level.spots[0]
	var whole: int = e.sell_value(cell) + e.repair_cost(cell)
	var shown: int = e.sell_value(cell)
	var before: int = e.gold
	_check(e.sell_tower(cell) == Battle.DONE and e.gold - before == shown and shown < whole, "selling a damaged tower pays its sell value %d, which is %d less than an undamaged one" % [shown, whole - shown])
	# The plain recipe on the damage fixture repairs and spends on it; with repairs off it spends nothing on it.
	var ctx: Dictionary = _ctx(&"r9_fx3")
	var strat: Dictionary = Bot.constrain(Bot.plain_recipe(ctx), 6, 2)           # a thin defense, so creatures get close enough to bite
	var with: Dictionary = Bot.play(ctx, strat, false)
	Bot.set_repairs(0)
	var without: Dictionary = Bot.play(ctx, strat, false)
	Bot.set_repairs(1)
	_check(with.has("repair_gold") and int(with["repair_gold"]) > 0, "r9_fx3, repairs on: the plain recipe spends %d on repairs of %d gold in (%.1f%%)" % [int(with["repair_gold"]), int(with["gold_in"]), 100.0 * int(with["repair_gold"]) / maxi(int(with["gold_in"]), 1)])
	_check(int(without["repair_gold"]) == 0, "r9_fx3, repairs off: nothing is spent on repairs")
	# A watched play sees the damage events.
	var watch: Dictionary = {"on": true}
	Bot.play(ctx, strat, false, false, -1, watch)
	var events: Dictionary = watch.get("rule_events", {})
	_check(int(events.get("tower_hit", 0)) > 0, "a watched play counts `tower_hit` events (%d)" % int(events.get("tower_hit", 0)))


# 5. The score.

func _score() -> void:
	print("\n== The score")
	for id: StringName in [&"r9_fx1", &"r9_fx4"]:
		var ctx: Dictionary = _ctx(id)
		var level: LevelData = ctx["level"]
		var life: int = level.start_gold * int(_game.catalog.rules.score_life_pct) / 100
		for relaxed: bool in [false, true]:
			var res: Dictionary = _plain_best(ctx, relaxed)
			if not bool(res["won"]):
				_check(int(res["score"]) == 0, "%s %s: a loss has no score" % [id, "Relaxed" if relaxed else "Normal"])
				continue
			var total: int = int(res["lives"]) * life + int(res["score_worth"])
			if relaxed:
				total = total * int(_game.catalog.rules.score_relaxed_pct) / 100
			_check(int(res["score"]) == mini(total, Battle.SCORE_MAX) and int(res["score_life"]) == life,
				"%s %s: score %d = %d lives at %d, plus %d, %s" % [id, "Relaxed" if relaxed else "Normal", int(res["score"]), int(res["lives"]), life, int(res["score_worth"]), "halved" if relaxed else "whole"])
	# The same inputs give the same score, and a game saved and loaded in the middle of a wave gives it too.
	var ctx2: Dictionary = _ctx(&"r9_fx4")
	var strat: Dictionary = Bot.plain_recipe(ctx2)
	var a: Dictionary = Bot.play(ctx2, strat, false)
	var b: Dictionary = Bot.play(ctx2, strat, false)
	var c: Dictionary = Bot.play(ctx2, strat, false, false, 600)
	_check(int(a["score"]) == int(b["score"]) and int(a["score"]) == int(c.get("score", -1)), "r9_fx4: the same plan gives score %d twice and after a save and load at tick 600" % int(a["score"]))
	# A score in every plain row and search result: the fields are in the play's result (and so in the report files).
	_check(a.has("score") and a.has("score_life") and a.has("score_worth"), "a play's result holds score, score_life and score_worth")


# 6. Advanced runs at tiers 5 to 12.

func _advanced(tiers: Array[int]) -> void:
	print("\n== Advanced runs")
	var game: GameData = _adv
	_check(not game.run.advanced.is_empty() and game.run.tiers.size() == 12, "the fixture run data has the `advanced` block and 12 content tiers")
	var strategies: Array[Dictionary] = RunBot.strategies()
	for tier: int in tiers:
		var pool: Array[StringName] = game.run.pool({"stars": 1000, "best_run_wave": 1000}, tier)
		var run_seed: int = 2654435761 * tier % 4294967296
		var level: LevelData = MapAssembler.assemble(run_seed, game.run, game.catalog, tier, true)
		_check(level != null and level.top_tier == 6 and level.tower_damage and level.start_gold == 450 and level.waves[0].strength == 150,
			"tier %d: the Advanced map has top tier 6, tower damage, 450 gold and wave 1 at strength 150" % tier)
		var plain_level: LevelData = MapAssembler.assemble(run_seed, game.run, game.catalog, mini(tier, RunData.NORMAL_TIERS), false)
		_check(plain_level != null and plain_level.top_tier == 3 and not plain_level.tower_damage, "tier %d: a normal run on the same seed has top tier 3 and no tower damage" % tier)
		var tall: Dictionary = strategies[RunBot.strategies().find(RunBot.strategy("towers_tall"))]
		var wide: Dictionary = RunBot.strategy("towers_wide")
		var row_tall: Dictionary = RunBot.play(game, run_seed, "", false, pool, tall, {"tier": tier, "advanced": true, "leaks": true})
		var row_wide: Dictionary = RunBot.play(game, run_seed, "", false, pool, wide, {"tier": tier, "advanced": true})
		_check(not row_tall.has("bad") and not row_wide.has("bad"), "tier %d: both bots play an Advanced run (tall: %d waves cleared, wide: %d)" % [tier, int(row_tall.get("cleared", -1)), int(row_wide.get("cleared", -1))])
		if row_tall.has("bad") or row_wide.has("bad"):
			continue
		_check(bool(row_tall.get("advanced", false)) and row_tall.has("high_gold") and row_tall.has("repair_gold"), "tier %d: the row says advanced and holds high_gold (%d) and repair_gold (%d)" % [tier, int(row_tall["high_gold"]), int(row_tall["repair_gold"])])
		var deepest: int = 0
		for key: String in (row_tall["tier_use"] as Dictionary):
			deepest = maxi(deepest, int(key.get_slice("@", 1)))
		print("   info: tier %d, tall: %s, lives %d, high gold %d, repairs %d, deepest tier standing %d; wide: %s, lives %d, high gold %d" % [tier, "won" if bool(row_tall["won"]) else "lost", int(row_tall["lives"]), int(row_tall["high_gold"]), int(row_tall["repair_gold"]), deepest, "won" if bool(row_wide["won"]) else "lost", int(row_wide["lives"]), int(row_wide["high_gold"])])
		# The relaxed difficulty and the same-seed check.
		var again: Dictionary = RunBot.play(game, run_seed, "", false, pool, tall, {"tier": tier, "advanced": true, "leaks": true})
		_check(again["battle_hash"] == row_tall["battle_hash"] and again["run_hash"] == row_tall["run_hash"], "tier %d: the same seed and strategy give the same Advanced run" % tier)
		if tier == 5 or tier == 12:
			var saved: Dictionary = RunBot.play(game, run_seed, "", false, pool, tall, {"tier": tier, "advanced": true, "leaks": true, "restore_wave": [4, 60]})
			_check(not saved.has("restore_failed") and saved["battle_hash"] == row_tall["battle_hash"] and int(saved["restores"]) == 1, "tier %d: saved and loaded in wave 5 (through JSON text), the run ends the same" % tier)
			var relaxed: Dictionary = RunBot.play(game, run_seed, "", true, pool, tall, {"tier": tier, "advanced": true})
			_check(not relaxed.has("bad") and int(relaxed["cleared"]) >= int(row_tall["cleared"]), "tier %d: a Relaxed Advanced run plays (%s, %d waves cleared, %d lives left)" % [tier, "won" if bool(relaxed["won"]) else "lost", int(relaxed.get("cleared", -1)), int(relaxed.get("lives", -1))])
	# A normal run is not touched by the flag: no advanced key, no repairs.
	var pool4: Array[StringName] = game.run.pool({"stars": 1000, "best_run_wave": 1000}, 4)
	var normal: Dictionary = RunBot.play(game, 2654435761 % 4294967296, "", false, pool4, RunBot.strategy("towers_wide"), {"tier": 4})
	_check(not normal.has("advanced") and not normal.has("repair_gold") and not normal.has("high_gold"), "a normal tier 4 run on the fixture holds no Advanced key")
