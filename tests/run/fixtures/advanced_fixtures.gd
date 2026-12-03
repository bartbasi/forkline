# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Fixtures for the Advanced run (docs/ARCHITECTURE.md 15.7). They build on the tier fixtures
## (tier_fixtures.gd, tiers 1 to 4) and add what the real data will bring at E9.1: tiers 4 to 6 on
## every tower (`high_tiers`, and `health` once TowerStats has it), a fifth content tier with a
## tower, a creature and a boss, and run.json's `advanced` block. The real data holds none of this
## yet, so these tests never read it. Every fixture here is valid.
##
## Tier 5: tower firefly_jar, creature gnawler (it hurts towers), boss rumblefoot (stand-ins, no feature).

const Fx: GDScript = preload("res://tests/run/fixtures/run_fixtures.gd")
const Tx: GDScript = preload("res://tests/run/fixtures/tier_fixtures.gd")

const TIER_5_TOWER: String = "firefly_jar"
const PRICE_PCT: Array[int] = [125, 150, 200]
const DAMAGE_PCT: Array[int] = [145, 190, 250]


static func advanced_block() -> Dictionary:
	return {"level": "r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}


## One high tier block grown from a path's tier 3 block (h is 0 for tier 4).
static func high_block(spec: Dictionary, h: int) -> Dictionary:
	var block: Dictionary = spec.duplicate(true)
	for key: String in ["id", "name", "info", "high_tiers"]:
		block.erase(key)
	block["cost"] = (int(spec["cost"]) * PRICE_PCT[h] / 100 + 5) / 10 * 10
	if block.has("damage"):
		block["damage"] = (int(spec["damage"]) * DAMAGE_PCT[h] + 50) / 100
	if h >= 1:
		block["reach"] = int(spec["reach"]) + 50
	return block


## True when this build's TowerStats has a `health` field (tower damage, S14).
static func has_health() -> bool:
	return "health" in TowerStats.new()


## True when this build's EnemyType has `tower_attack` (tower damage, S14).
static func has_attack() -> bool:
	return "tower_attack" in EnemyType.new()


## Stat files with tier 5's stand-ins, 6 tiers for every tower and, where TowerStats has health,
## health on every block. mutate (optional) may change them after.
static func catalog(mutate: Callable = Callable()) -> Catalog:
	return Tx.catalog(func(all: Dictionary) -> void:
		var by_id: Dictionary = {}
		for item: Dictionary in all["towers"]["towers"]:
			by_id[item["id"]] = item
		var jar: Dictionary = (by_id["sling_post"] as Dictionary).duplicate(true)
		jar["id"] = TIER_5_TOWER
		jar["name"] = "Firefly Jar"
		jar["plural"] = "Firefly Jars"
		for i: int in 2:
			jar["specs"][i]["id"] = "fj_path_%d" % i
		all["towers"]["towers"].append(jar)
		var enemies: Dictionary = {}
		for item: Dictionary in all["enemies"]["enemies"]:
			enemies[item["id"]] = item
		for pair: Array in [["scamp", "gnawler", "Gnawler"], ["ironshell", "rumblefoot", "Rumblefoot"]]:
			var copy: Dictionary = (enemies[pair[0]] as Dictionary).duplicate(true)
			copy["id"] = pair[1]
			copy["name"] = pair[2]
			if pair[1] == "gnawler" and has_attack():
				copy["tower_attack"] = {"damage": 10, "reach": 150, "every_ms": 2000, "pick": "nearest"}
			all["enemies"]["enemies"].append(copy)
		for tower: Dictionary in all["towers"]["towers"]:
			for spec: Dictionary in tower["specs"]:
				spec.erase("high_tiers")
				spec["high_tiers"] = [high_block(spec, 0), high_block(spec, 1), high_block(spec, 2)]
			if has_health():
				_add_health(tower)
		if mutate.is_valid():
			mutate.call(all)
	)


## The same health on every block of a tower, so it does not grow with tier (PROGRESSION 4.2).
static func _add_health(tower: Dictionary) -> void:
	for block: Dictionary in tower["tiers"]:
		block["health"] = 100
	for spec: Dictionary in tower["specs"]:
		spec["health"] = 100
		for block: Dictionary in spec["high_tiers"]:
			block["health"] = 100


static func _find(list: Array, id: String) -> Dictionary:
	for item: Variant in list:
		if (item as Dictionary)["id"] == id:
			return item
	return {}


## The tier fixtures plus tier 5, its card, its perk, its packs and the `advanced` block. The
## stand-in tower and creatures are in catalog().
static func files(with_advanced: bool = true) -> Dictionary:
	var out: Dictionary = Tx.files()
	out["runs/run.json"]["tiers"].append({
		"level": "r9_l6", "towers": [TIER_5_TOWER], "creatures": ["gnawler"],
		"bosses": ["rumblefoot"], "grid": "",
	})
	if with_advanced:
		out["runs/run.json"]["advanced"] = advanced_block()
	var cards: Array = out["cards/cards.json"]["cards"]
	cards.insert(2, Fx.tower_card(TIER_5_TOWER, "Firefly Jar"))
	cards.insert(9, {"id": "more_fireflies", "kind": "perk", "tower": TIER_5_TOWER, "name": "More Fireflies",
		"text": "Firefly Jars deal 3 more damage.", "once": true, "unlock": {},
		"effects": [{"type": "tower_add", "tower": TIER_5_TOWER, "stat": "damage", "amount": 3}]})
	var packs: Array = out["segments/packs.json"]["packs"]
	var chew: Dictionary = (_find(packs, "band2_pack0")).duplicate(true)
	chew["id"] = "band2_gnawler"
	chew["waves"][1]["groups"][0]["enemy"] = "gnawler"
	packs.insert(0, chew)
	var chew3: Dictionary = (_find(packs, "band3_pack0")).duplicate(true)
	chew3["id"] = "band3_gnawler"
	chew3["waves"][1]["groups"][0]["enemy"] = "gnawler"
	packs.insert(0, chew3)
	var rumble: Dictionary = (_find(packs, "band6_pack0")).duplicate(true)
	rumble["id"] = "band6_rumblefoot"
	rumble["boss"] = "rumblefoot"
	rumble["waves"][2]["groups"][0]["enemy"] = "rumblefoot"
	packs.insert(1, rumble)
	return JSON.parse_string(JSON.stringify(out))


static func run_data(with_advanced: bool = true) -> RunData:
	return RunData.from_data(files(with_advanced), catalog())


## Every card of the run's tier or below, with every unlock reached.
static func pool(data: RunData, tier: int) -> Array[StringName]:
	return data.pool({"stars": 1000, "best_run_wave": 1000}, tier)
