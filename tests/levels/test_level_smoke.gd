# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Every real level played on the real sim by the plain mixed recipe of RULES 12.6: the stand-in
## for a thoughtful first try. It is played once for every gate placement the level allows, and
## its best placement must win on Normal, last 5 to 10 minutes at 1x (8 to 12 from region 9 on,
## RULES 12.5) and be repeatable. On a level whose top tier is above 3 the attackers climb on to it,
## and on a level with tower damage the recipe repairs at the start of each build phase, as the
## balance bots do (EXPANSION2 12.2). It proves each level plays through with no script errors. It does not judge
## balance beyond that: the balance bots in tools/balance/ do that.
## Each level prints one line: the best placement, lives left and the length.

const Files: GDScript = preload("res://tests/levels/fixtures/level_files.gd")

## Far more than any level needs: 20 minutes of wave time at 1x.
const TICK_CAP: int = 20 * 60 * Sim.TICKS_PER_SECOND
## RULES 12.5 counts 15 s for each build phase when it measures a level's length.
const BUILD_SECONDS: int = 15
## RULES 12.5: a level lasts 5 to 10 minutes at 1x, and 8 to 12 from region 9 on.
const LENGTH_MINUTES: Array[float] = [5.0, 10.0]
const LONG_LENGTH_MINUTES: Array[float] = [8.0, 12.0]
## The first region, counted from 1, whose levels follow EXPANSION2.md.
const SECOND_EXPANSION_REGION: int = 9
## RULES 12.6 step 4: the attacking towers in turn. The Firework Tower, the Moth Lantern and the Dovecote join the
## turn only on a level whose waves bring flyers. The Dovecote takes the Firework Tower's place from 13-4 (EXPANSION2
## 8.2), and from region 13 the plain recipe has no bar while the hinted recipe, whose turn holds the region's new
## towers, must win (EXPANSION2 12.2). So the Dovecote joins the turn as the tower that answers flyers there. No
## earlier level offers it, so nothing before region 13 changes.
const TURN: Array[StringName] = [&"sling_post", &"pumpkin_catapult", &"longbow_loft", &"bramble_cottage", &"snow_fort", &"firework_tower", &"moth_lantern", &"dovecote"]
const FLYER_TOWERS: Array[StringName] = [&"firework_tower", &"moth_lantern", &"dovecote"]
## RULES 12.6 step 1: road seen within 2.5 tiles.
const SEEN_REACH: int = 250

var catalog: Catalog = null


func before_each() -> void:
	catalog = Files.catalog()


## RULES 12.6 steps 1 to 5: [{"cell", "type", "top"}] in build order, where top is the highest
## tier the recipe buys. In region 1 it stops at tier 2. Bells and Scarecrows stay at tier 2. On a level whose top
## tier is above 3, attackers climb to it, or to their own top tier when that is lower (PROGRESSION 6.1).
func _recipe(level: LevelData, first_region: bool) -> Array[Dictionary]:
	var ranked: Array[Vector2i] = _spot_order(level)
	var bakery_cell: Vector2i = Vector2i(-1, -1)
	if level.towers.has(&"bakery"):
		var best: int = 1
		for spot: Vector2i in ranked:
			var near: int = 0
			for other: Vector2i in level.spots:
				if other != spot and absi(other.x - spot.x) <= 1 and absi(other.y - spot.y) <= 1:
					near += 1
			if near > best:
				best = near
				bakery_cell = spot
	var attackers: Array[StringName] = []
	for type: StringName in TURN:
		if level.towers.has(type) and (not FLYER_TOWERS.has(type) or _brings_flyers(level)):
			attackers.append(type)
	var out: Array[Dictionary] = []
	var bell_done: bool = not level.towers.has(&"lullaby_bell")
	var scarecrow_done: bool = not level.towers.has(&"scarecrow")
	var turn: int = 0
	for i: int in ranked.size():
		var cell: Vector2i = ranked[i]
		if cell == bakery_cell:
			continue
		var bell_index: int = 3 if bakery_cell == ranked[mini(2, ranked.size() - 1)] else 2
		if not bell_done and i == bell_index:
			out.append({"cell": cell, "type": &"lullaby_bell", "top": 2})
			bell_done = true
			continue
		# RULES 12.6 step 3: one Scarecrow on the fifth spot, or the sixth when the Bakery has the fifth.
		var scarecrow_index: int = 5 if bakery_cell == ranked[mini(4, ranked.size() - 1)] else 4
		if not scarecrow_done and i == scarecrow_index:
			out.append({"cell": cell, "type": &"scarecrow", "top": 2})
			scarecrow_done = true
			continue
		var type: StringName = attackers[turn % attackers.size()]
		var top: int = 2 if first_region else 3
		if level.top_tier > LevelData.TOP_TIER_MIN:
			top = mini(level.top_tier, catalog.tower(type).top_tier())
		out.append({"cell": cell, "type": type, "top": top})
		turn += 1
	if bakery_cell != Vector2i(-1, -1):
		out.append({"cell": bakery_cell, "type": &"bakery", "top": 2})
	return out


## Spots by road seen, most first; ties keep cell order (RULES 3.4, 12.6 step 1). Tunnel tiles are not
## counted: a walker inside one is out of reach (RULES 3.6).
func _spot_order(level: LevelData) -> Array[Vector2i]:
	var keyed: Array = []
	for i: int in level.spots.size():
		var spot: Vector2i = level.spots[i]
		var seen: int = 0
		for r: int in level.rows:
			for c: int in Sim.MAP_COLUMNS:
				var dx: int = (c - spot.x) * 100
				var dy: int = (r - spot.y) * 100
				var cell: Vector2i = Vector2i(c, r)
				if level.is_road(cell) and level.feature_at(cell) != LevelData.Feature.TUNNEL and dx * dx + dy * dy <= SEEN_REACH * SEEN_REACH:
					seen += 1
		keyed.append([-seen, i])
	keyed.sort()
	var out: Array[Vector2i] = []
	for item: Array in keyed:
		out.append(level.spots[int(item[1])])
	return out


func _brings_flyers(level: LevelData) -> bool:
	for wave: WaveData in level.waves:
		for group: WaveGroup in wave.groups:
			var enemy: EnemyType = catalog.enemy(group.enemy)
			if enemy == null:
				continue
			if enemy.flying:
				return true
			var released: Array = [enemy.summon.get("enemy", ""), enemy.release.get("enemy", "")]
			for other: Variant in released:
				var type: EnemyType = catalog.enemy(StringName(str(other)))
				if type != null and type.flying:
					return true
	return false


## Every placement of up to the level's gates that seals nothing, the empty one first.
func _placements(level: LevelData) -> Array[Array]:
	var out: Array[Array] = []
	_collect(level, RoadMap.new(level), 0, [], out)
	return out


func _collect(level: LevelData, map: RoadMap, start: int, current: Array, out: Array[Array]) -> void:
	var closed: Array[Vector2i] = []
	closed.assign(current)
	if map.seals(closed):
		return
	out.append(current.duplicate())
	if current.size() >= level.gates:
		return
	for i: int in range(start, level.sockets.size()):
		var next: Array = current.duplicate()
		next.append(level.sockets[i])
		_collect(level, map, i + 1, next, out)


## RULES 12.6 step 6: buy strictly in order, only in build phases, waiting when too poor. Every build, then every
## tier 2, then every tier 3, and so on up to tier 6.
func _buy(battle: Battle, plan: Array[Dictionary], cursor: Array[int]) -> void:
	while cursor[0] < plan.size() * LevelData.TOP_TIER_MAX:
		var step: int = cursor[0] / plan.size()
		var item: Dictionary = plan[cursor[0] % plan.size()]
		if step + 1 > int(item["top"]):
			cursor[0] += 1
			continue
		var cell: Vector2i = item["cell"]
		var done: StringName
		if step == 0:
			done = battle.place_tower(cell, item["type"])
		elif step == 1:
			done = battle.upgrade_tower(cell)
		elif step == 2:
			done = battle.upgrade_tower(cell, int(item.get("path", 0)))
		else:
			done = battle.upgrade_tower(cell, -1)
		if done == &"too_poor":
			return
		cursor[0] += 1


## One play: {"won", "lives", "cleared", "ticks", "waves", "wave1_lives", "digest"}.
func _play(level: LevelData, plan: Array[Dictionary], gates: Array) -> Dictionary:
	var battle: Battle = Battle.create(level, catalog, false, [])
	if battle == null:
		return {}
	battle.record_events = false
	for cell: Vector2i in gates:
		battle.place_gate(cell)
	var cursor: Array[int] = [0]
	var wave1_lives: int = -1
	while battle.phase == Battle.Phase.BUILD and battle.tick < TICK_CAP:
		if level.tower_damage:
			_repair(battle)
		_buy(battle, plan, cursor)
		if battle.start_next_wave() != Battle.DONE:
			break
		while battle.phase == Battle.Phase.WAVE and battle.tick < TICK_CAP:
			battle.step()
		if wave1_lives < 0:
			wave1_lives = battle.lives
	var result: Dictionary = battle.result()
	return {"won": battle.phase == Battle.Phase.WON, "lost": battle.phase == Battle.Phase.LOST,
		"lives": int(result["lives_left"]), "cleared": int(result["waves_cleared"]), "ticks": battle.tick,
		"waves": battle.wave_count(), "wave1_lives": wave1_lives, "digest": JSON.stringify(battle.to_data()).hash()}


## EXPANSION2 12.2, the bots' repair rule: Repair all when it can pay; else tower by tower in spot order while gold
## lasts, stopping at the first one it cannot pay.
func _repair(battle: Battle) -> void:
	if battle.repair_all_cost() <= 0 or battle.repair_all() == Battle.DONE:
		return
	for spot: Vector2i in battle.level.spots:
		if battle.repair_cost(spot) > 0 and battle.repair_tower(spot) == &"too_poor":
			return


func _better(a: Dictionary, b: Dictionary) -> bool:
	if b.is_empty():
		return true
	if bool(a["won"]) != bool(b["won"]):
		return bool(a["won"])
	if bool(a["won"]):
		return int(a["lives"]) > int(b["lives"])
	return int(a["cleared"]) > int(b["cleared"])


func test_the_plain_mixed_recipe_wins_every_level_in_5_to_10_minutes() -> void:
	var regions: Dictionary = Files.region_of()
	var first_region: String = str(regions.get("r1_l1", ""))
	var region_names: Array[String] = []
	for id: String in Files.campaign_order():
		if not region_names.has(str(regions.get(id, ""))):
			region_names.append(str(regions.get(id, "")))
	for id: String in Files.campaign_order():
		var level: LevelData = Files.level(id, catalog)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var plan: Array[Dictionary] = _recipe(level, str(regions.get(id, "")) == first_region)
		var best: Dictionary = {}
		var best_gates: Array = []
		for gates: Array in _placements(level):
			var out: Dictionary = _play(level, plan, gates)
			assert_false(out.is_empty(), "%s: Battle.create gives a battle" % id)
			if out.is_empty():
				continue
			assert_true(bool(out["won"]) or bool(out["lost"]), "%s with gates %s: the battle ends within %d ticks" % [id, gates, TICK_CAP])
			if _better(out, best):
				best = out
				best_gates = gates
		if best.is_empty():
			continue
		var minutes: float = (float(best["ticks"]) / Sim.TICKS_PER_SECOND + BUILD_SECONDS * int(best["waves"])) / 60.0
		var length: Array[float] = LENGTH_MINUTES
		if region_names.find(str(regions.get(id, ""))) + 1 >= SECOND_EXPANSION_REGION:
			length = LONG_LENGTH_MINUTES
		assert_true(bool(best["won"]), "%s: the plain mixed recipe wins on Normal at its best gates (RULES 12.6)" % id)
		assert_true(int(best["wave1_lives"]) > 0, "%s: the recipe survives wave 1" % id)
		if bool(best["won"]):
			assert_eq(int(best["cleared"]), int(best["waves"]), "%s: a win clears every wave" % id)
			assert_true(minutes >= length[0] and minutes <= length[1], "%s: the recipe's win lasts %.1f min at 1x, RULES 12.5 asks %d to %d" % [id, minutes, int(length[0]), int(length[1])])
		var again: Dictionary = _play(level, plan, best_gates)
		assert_eq(again.get("digest", 0), best["digest"], "%s: the same play gives the same battle" % id)
		print("    %s: %s with gates %s, %d lives left, %d of %d waves cleared, %.1f min at 1x with %d s per build phase" % [
			id, "won" if bool(best["won"]) else "lost", best_gates, int(best["lives"]), int(best["cleared"]),
			int(best["waves"]), minutes, BUILD_SECONDS])


## RULES 12.4 and EXPANSION2 8.4: star 3 can be earned. From region 10 on, the plain mixed recipe bent to the level's star 3
## wins on Normal with star 3 at its best gate placement: a tier cap stops its upgrades at the cap, a tower count keeps its
## first towers, a ban leaves the tower out, and a kinds limit keeps the Sling Post, the Pumpkin Catapult, the Longbow Loft and
## the Lullaby Bell, in that order, up to the limit (a level may name its own kinds, STAR3_LEVEL_KINDS). A gates limit
## tries only the placements with at most that many gates. A goal of keeping every gate whole places every gate and builds a Gatehouse first, on the highlighted spot,
## as 13-2's hint says. An early calls goal calls the next wave once a wave has at most
## CALL_LEFT creatures left on the map, once per wave, until the goal is met. A no lives lost goal plays the written build
## in FLAWLESS, since a recipe that leaks nothing must know the map. This shows the star is in reach; the balance bots
## judge how hard it is.
const STAR3_FROM_REGION: int = 10
const STAR3_KINDS: Array[StringName] = [&"sling_post", &"pumpkin_catapult", &"longbow_loft", &"lullaby_bell"]
## A level whose waves the four kinds above cannot meet keeps its own kinds, in order. 14-4 brings Dartlings in numbers, and
## of those four only the Sling Post hits flyers, so its recipe keeps the Firework Tower in place of the Longbow Loft. 16-3
## does the same: its flyers come in every few waves.
const STAR3_LEVEL_KINDS: Dictionary = {"r14_l4": [&"sling_post", &"pumpkin_catapult", &"firework_tower", &"lullaby_bell"],
	"r16_l3": [&"sling_post", &"pumpkin_catapult", &"firework_tower", &"lullaby_bell"]}
## A level whose star 3 the bent recipe reaches only by a thread keeps a written build instead, in the FLAWLESS format, played
## at its own gates. 15-4 bans the Sling Post: the recipe without it wins star 3 at one gate placement with 2 lives left, so
## this build from a seeded hill climb (2026-12-04, Catapults, Longbow Lofts, Fireworks, a Bell, a Lighthouse) shows it
## with 19 lives. 16-3 keeps four kinds: the bent recipe with any four of its kinds loses by wave 5 to the Fluffles and the
## flyers, so this build from the same hill climb (2026-12-04, Catapults, Sling Posts, Bells and Fireworks) shows it with
## 10 lives.
const STAR3_WRITTEN: Dictionary = {
	"r15_l4": {"gates": [[5, 5], [1, 11], [5, 16]], "build": [
		[6, 12, "longbow_loft", 1, 3], [0, 10, "firework_tower", 0, 6], [0, 2, "pumpkin_catapult", 1, 2], [6, 14, "gingerbread_house", 0, 6],
		[2, 6, "pumpkin_catapult", 1, 2], [3, 12, "pumpkin_catapult", 0, 1], [4, 16, "longbow_loft", 0, 6], [6, 17, "longbow_loft", 0, 4],
		[1, 15, "longbow_loft", 0, 3], [6, 6, "firework_tower", 1, 1], [3, 1, "lullaby_bell", 1, 3], [4, 5, "firework_tower", 0, 5],
		[6, 2, "lighthouse", 1, 6], [0, 14, "firework_tower", 0, 5], [0, 17, "cuckoo_clock", 0, 6], [0, 6, "firework_tower", 1, 3],
		[3, 10, "firework_tower", 0, 2], [6, 10, "longbow_loft", 1, 6]]},
	"r16_l3": {"gates": [[5, 6], [3, 12], [2, 13]], "build": [
		[6, 10, "pumpkin_catapult", 0, 6], [4, 6, "pumpkin_catapult", 0, 6], [5, 16, "sling_post", 1, 6], [4, 12, "pumpkin_catapult", 0, 6],
		[2, 9, "pumpkin_catapult", 0, 6], [3, 2, "sling_post", 0, 6], [6, 8, "lullaby_bell", 1, 4], [1, 16, "pumpkin_catapult", 0, 6],
		[1, 18, "sling_post", 0, 5], [6, 2, "lullaby_bell", 1, 6], [0, 14, "sling_post", 1, 6], [0, 17, "firework_tower", 0, 6],
		[0, 2, "sling_post", 1, 4], [6, 5, "firework_tower", 0, 6], [6, 14, "pumpkin_catapult", 1, 6], [5, 18, "sling_post", 0, 6],
		[0, 10, "sling_post", 0, 6], [2, 12, "lullaby_bell", 0, 3], [6, 17, "sling_post", 0, 6], [0, 5, "sling_post", 1, 6]]},
}
const STAR3_BIT: int = 4
const CALL_LEFT: int = 3
## A build that loses no lives, per level: its gates, then [x, y, tower, tier 3 path, top tier] in build order, bought
## as the recipe buys. Found by a search over the level's spots (11-6, 2026-12-03; again on 2026-12-04, after region 9's
## tuning slowed the Sling Post past tier 3), or the plain recipe's own build where it already keeps every life (13-6). 15-6's
## came from a seeded hill climb that starts at the plain recipe's build and changes one tower at a time (2026-12-04), and
## 16-6's from the same climb (2026-12-04, 592 steps from the plain recipe's 12 lives). After the Firefly Jar and the
## Dovecote got weaker (E10-13.3, 2026-12-04), 11-6's and 13-6's builds kept 18 lives, and the same climb mended each in one step.
const FLAWLESS: Dictionary = {
	"r11_l6": {"gates": [[3, 10], [3, 13]], "build": [
		[6, 6, "sling_post", 1, 5], [0, 8, "pumpkin_catapult", 1, 2], [2, 13, "pumpkin_catapult", 0, 6], [3, 4, "sling_post", 1, 6],
		[0, 5, "firefly_jar", 0, 4], [3, 1, "sling_post", 1, 5], [1, 13, "longbow_loft", 1, 4], [3, 6, "lighthouse", 1, 6],
		[6, 15, "scarecrow", 1, 2], [6, 13, "longbow_loft", 1, 3], [0, 15, "bakery", 0, 3], [5, 9, "sling_post", 1, 2],
		[6, 4, "sling_post", 1, 6], [5, 11, "longbow_loft", 1, 4], [6, 8, "sling_post", 0, 5]]},
	# 13-6: the plain recipe's own build at its best gates (2026-12-03), one tower lighter and one path changed (2026-12-04).
	"r13_l6": {"gates": [[6, 10], [3, 16]], "build": [
		[2, 7, "sling_post", 1, 6], [4, 7, "lullaby_bell", 0, 2], [2, 3, "pumpkin_catapult", 0, 6], [4, 3, "longbow_loft", 0, 6],
		[4, 5, "dovecote", 0, 6], [4, 9, "sling_post", 0, 6], [2, 11, "pumpkin_catapult", 0, 6], [2, 13, "longbow_loft", 0, 6],
		[4, 13, "snow_fort", 0, 6], [2, 1, "dovecote", 0, 6], [4, 1, "sling_post", 0, 6], [0, 7, "pumpkin_catapult", 0, 6],
		[0, 13, "longbow_loft", 0, 6], [6, 13, "snow_fort", 0, 6], [5, 16, "dovecote", 0, 6], [6, 17, "sling_post", 0, 6],
		[4, 4, "bakery", 0, 2]]},
	"r15_l6": {"gates": [[1, 5], [5, 5], [1, 13]], "build": [
		[3, 13, "sling_post", 0, 5], [2, 4, "sling_post", 0, 6], [4, 4, "lullaby_bell", 0, 6], [0, 14, "gingerbread_house", 1, 6],
		[6, 8, "firework_tower", 1, 5], [6, 14, "sling_post", 1, 5], [4, 10, "longbow_loft", 0, 1], [3, 1, "pumpkin_catapult", 0, 4],
		[0, 11, "sling_post", 0, 5], [6, 5, "sling_post", 0, 6], [0, 8, "firework_tower", 1, 4], [0, 2, "sling_post", 1, 1],
		[0, 5, "longbow_loft", 0, 6], [6, 16, "longbow_loft", 0, 5], [6, 11, "lullaby_bell", 1, 5], [0, 16, "firework_tower", 1, 6],
		[6, 2, "pumpkin_catapult", 1, 3], [0, 18, "firework_tower", 0, 2], [6, 18, "gingerbread_house", 1, 3]]},
	"r16_l6": {"gates": [[2, 9], [2, 15]], "build": [
		[2, 7, "pumpkin_catapult", 1, 3], [5, 17, "firework_tower", 0, 2], [6, 7, "sling_post", 0, 4], [0, 13, "lullaby_bell", 1, 5],
		[4, 8, "pumpkin_catapult", 1, 3], [6, 16, "sling_post", 0, 6], [3, 2, "treehouse", 0, 2], [1, 17, "firework_tower", 1, 1],
		[0, 2, "longbow_loft", 0, 5], [0, 16, "gingerbread_house", 1, 5], [0, 11, "longbow_loft", 1, 4], [0, 7, "lullaby_bell", 0, 1],
		[3, 13, "sling_post", 1, 4], [6, 18, "longbow_loft", 1, 5], [3, 11, "longbow_loft", 0, 6], [6, 10, "sling_post", 0, 5],
		[6, 2, "pumpkin_catapult", 1, 5], [3, 1, "tinkers_shed", 1, 5], [6, 13, "longbow_loft", 1, 5], [6, 5, "longbow_loft", 0, 5],
		[0, 18, "tinkers_shed", 0, 5], [0, 5, "nettle_hut", 1, 5]]},
}


func test_a_star3_recipe_earns_star_3_from_region_10() -> void:
	var regions: Dictionary = Files.region_of()
	var region_names: Array[String] = []
	var checked: int = 0
	for id: String in Files.campaign_order():
		if not region_names.has(str(regions.get(id, ""))):
			region_names.append(str(regions.get(id, "")))
		if region_names.find(str(regions.get(id, ""))) + 1 < STAR3_FROM_REGION:
			continue
		var level: LevelData = Files.level(id, catalog)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		checked += 1
		var star: Dictionary = level.star3
		var kind: StringName = star["kind"]
		if kind == &"tower_ban":
			level.towers.erase(star["tower"])
		elif kind == &"kinds_at_most":
			var kept: Array[StringName] = []
			for tower: StringName in _star3_kinds(id).slice(0, int(star["value"])):
				if level.towers.has(tower):
					kept.append(tower)
			level.towers = kept
		var plan: Array[Dictionary] = _recipe(level, false)
		if kind == &"tier_at_most":
			for item: Dictionary in plan:
				item["top"] = mini(int(item["top"]), int(star["value"]))
		elif kind == &"towers_at_most":
			plan.resize(mini(plan.size(), int(star["value"])))
		var placements: Array[Array] = _placements(level)
		if kind == &"gates_at_most" or kind == &"gates_whole":
			var few: Array[Array] = []
			for gates: Array in placements:
				if (kind == &"gates_at_most" and gates.size() <= int(star["value"])) or (kind == &"gates_whole" and gates.size() == level.gates):
					few.append(gates)
			placements = few
		if kind == &"gates_whole":
			assert_true(level.towers.has(&"gatehouse") and level.kind_at(level.hint_cell) == LevelData.Kind.SPOT, "%s: a Gatehouse for the highlighted spot" % id)
			var guarded: Array[Dictionary] = [{"cell": level.hint_cell, "type": &"gatehouse", "top": mini(level.top_tier, catalog.tower(&"gatehouse").top_tier())}]
			for item: Dictionary in plan:
				if item["cell"] != level.hint_cell:
					guarded.append(item)
			plan = guarded
		var calls: int = int(star["value"]) if kind == &"early_calls_at_least" else 0
		if kind == &"no_lives_lost":
			assert_true(FLAWLESS.has(id), "%s: a written build for no lives lost" % id)
			if not FLAWLESS.has(id):
				continue
			plan = _written(FLAWLESS[id]["build"])
			placements = [_cells(FLAWLESS[id]["gates"])]
		if STAR3_WRITTEN.has(id):
			plan = _written(STAR3_WRITTEN[id]["build"])
			placements = [_cells(STAR3_WRITTEN[id]["gates"])]
			for item: Dictionary in plan:
				assert_true(level.towers.has(item["type"]), "%s: the written build uses only towers the star leaves" % id)
		assert_true([&"tier_at_most", &"towers_at_most", &"tower_ban", &"kinds_at_most", &"gates_at_most", &"gates_whole", &"early_calls_at_least", &"no_lives_lost"].has(kind), "%s: the recipe knows star 3 kind %s" % [id, kind])
		var earned: bool = false
		for gates: Array in placements:
			var battle: Battle = Battle.create(level, catalog, false, [])
			if battle == null:
				continue
			battle.record_events = false
			for cell: Vector2i in gates:
				battle.place_gate(cell)
			var cursor: Array[int] = [0]
			var left: int = calls
			while battle.phase == Battle.Phase.BUILD and battle.tick < TICK_CAP:
				_repair(battle)
				_buy(battle, plan, cursor)
				if battle.start_next_wave() != Battle.DONE:
					break
				var called: bool = false
				while battle.phase == Battle.Phase.WAVE and battle.tick < TICK_CAP:
					battle.step()
					if not called and left > 0 and battle.phase == Battle.Phase.WAVE and battle.enemies.size() <= CALL_LEFT and battle.start_next_wave() == Battle.DONE:
						left -= 1
						called = true
			if int(battle.result()["stars"]) & STAR3_BIT != 0:
				earned = true
				break
		assert_true(earned, "%s: the star 3 recipe earns star 3 on Normal" % id)
	assert_true(checked >= 6, "region 10's levels were played, so the rule is exercised")


## The kinds a kinds limit keeps on level `id`, in order (STAR3_KINDS, or the level's own in STAR3_LEVEL_KINDS).
func _star3_kinds(id: String) -> Array[StringName]:
	var out: Array[StringName] = STAR3_KINDS.duplicate()
	if STAR3_LEVEL_KINDS.has(id):
		out.assign(STAR3_LEVEL_KINDS[id])
	return out


## A written build as recipe items.
func _written(build: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Array in build:
		out.append({"cell": Vector2i(int(item[0]), int(item[1])), "type": StringName(item[2]), "path": int(item[3]), "top": int(item[4])})
	return out


func _cells(pairs: Array) -> Array:
	var out: Array = []
	for pair: Array in pairs:
		out.append(Vector2i(int(pair[0]), int(pair[1])))
	return out
