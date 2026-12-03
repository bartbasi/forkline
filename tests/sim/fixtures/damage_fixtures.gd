# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Tower damage as test data (docs/ARCHITECTURE.md 15.5): the tier fixture's stat files
## (tiers 4 to 6 on every tower but the Longbow Loft) with `health` on every stat block of
## every tower but the Firework Tower, and test creatures with `tower_attack`. No real
## creature attacks towers yet: the game designer adds them with E9.1. The Bakery's health
## grows with its tier, as the Gingerbread House's does (EXPANSION2 5.3), so an upgrade
## that changes max health can be tested; every other tower has 100 at every tier.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")

## The tower left without health.
const NO_HEALTH: String = "firework_tower"
const BAKERY_HEALTH: Array[int] = [300, 450]          # tiers 1 and 2
const BAKERY_SPEC_HEALTH: Array[int] = [800, 450]      # the two tier 3 paths
const BAKERY_HIGH_HEALTH: Array[int] = [900, 1000, 1200]

## A road down column 3 past four spots in row 1: [2, 1] and [4, 1] are 1.41 tiles from
## the entrance's center, [1, 1] and [5, 1] 2.24 tiles. A creature walking down column 3
## stays as far from [2, 1] as from [4, 1], and from [1, 1] as from [5, 1], so ties stay.
## Two more spots, [2, 6] and [4, 6], far from the entrance.
const PICK_GRID: Array = [
	"...1...",
	".oo#oo.",
	"...#...",
	"...#...",
	"...#...",
	"...#...",
	"..o#o..",
	"...#...",
	"...B...",
]

## The same road with a tunnel tile at [3, 2]: a walker there is out of reach (RULES 8.8).
const TUNNEL_GRID: Array = [
	"...1...",
	".oo#oo.",
	"..oTo..",
	"...#...",
	"...#...",
	"...#...",
	"..o#o..",
	"...#...",
	"...B...",
]


## The test creatures. Ids start with test_, so they never meet a real id. The Biter has
## 40 health, so a Pumpkin Catapult pops it in 3 shots; the other attackers have 100,000,
## so they live through any test. All of them crawl at speed 1 (a tile in 100 s), so a
## test knows where they stand.
static func creatures() -> Array:
	return [
		{"id": "test_biter", "name": "Test Biter", "info": "Bites the nearest tower.", "health": 40, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "tower_attack": {"damage": 5, "reach": 150, "every_ms": 2000, "pick": "nearest"}},
		{"id": "test_grabber", "name": "Test Grabber", "info": "Grabs the costly tower.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "tower_attack": {"damage": 30, "reach": 250, "every_ms": 3000, "pick": "costly"}},
		{"id": "test_stomper", "name": "Test Stomper", "info": "Stomps every tower.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 20, "bounty": 100, "boss": true, "tower_attack": {"damage": 20, "reach": 250, "every_ms": 5000, "pick": "all"}},
		{"id": "test_dropper", "name": "Test Dropper", "info": "Drops on the nearest tower.", "health": 100000, "armor": 0, "speed": 1,
			"lives": 1, "bounty": 5, "flying": true, "tower_attack": {"damage": 8, "reach": 150, "every_ms": 2000, "pick": "nearest"}},
		{"id": "test_puffbiter", "name": "Test Puffbiter", "info": "Splits into biters.", "health": 60, "armor": 0, "speed": 80,
			"lives": 2, "bounty": 5, "split_into": "test_biter", "split_count": 2, "split_gap_ms": 300},
		{"id": "test_biter_boss", "name": "Test Biter Boss", "info": "Summons biters.", "health": 2000, "armor": 0, "speed": 40,
			"lives": 20, "bounty": 100, "boss": true, "summon": {"enemy": "test_biter", "count": 2, "every_ms": 6000, "gap_ms": 300}},
		{"id": "test_moth_mother", "name": "Test Moth Mother", "info": "Lets droppers out.", "health": 2000, "armor": 0, "speed": 40,
			"lives": 20, "bounty": 100, "boss": true, "flying": true,
			"release": {"at_pct": 50, "enemy": "test_dropper", "count": 2, "gap_ms": 300}},
	]


## Health on every block of a tower: one number, or the Bakery's growing ones.
static func _add_health(tower: Dictionary) -> void:
	var bakery: bool = tower["id"] == "bakery"
	for t: int in (tower["tiers"] as Array).size():
		tower["tiers"][t]["health"] = BAKERY_HEALTH[t] if bakery else 100
	for s: int in (tower["specs"] as Array).size():
		var spec: Dictionary = tower["specs"][s]
		spec["health"] = BAKERY_SPEC_HEALTH[s] if bakery else 100
		if spec.has("high_tiers"):
			for h: int in (spec["high_tiers"] as Array).size():
				spec["high_tiers"][h]["health"] = BAKERY_HIGH_HEALTH[h] if bakery else 100


## No health on any block of a tower, whether or not the real file gives it some.
static func _drop_health(tower: Dictionary) -> void:
	for block: Dictionary in tower["tiers"]:
		block.erase("health")
	for spec: Dictionary in tower["specs"]:
		spec.erase("health")
		if spec.has("high_tiers"):
			for block: Dictionary in spec["high_tiers"]:
				block.erase("health")


## [towers, enemies, rules] parsed: the tier fixture with health and the test creatures.
static func stats_files() -> Array:
	var files: Array = Tf.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		if tower["id"] == NO_HEALTH:
			_drop_health(tower)
		else:
			_add_health(tower)
	(files[1]["enemies"] as Array).append_array(creatures())
	return files


static func catalog() -> Catalog:
	var files: Array = stats_files()
	return Catalog.from_data(files[0], files[1], files[2])


## The catalog with one creature's fields changed (tower_attack merged key by key).
static func catalog_with(id: String, changes: Dictionary, attack: Dictionary = {}) -> Catalog:
	var files: Array = stats_files()
	for item: Dictionary in files[1]["enemies"]:
		if item["id"] == id:
			item.merge(changes, true)
			if not attack.is_empty():
				(item["tower_attack"] as Dictionary).merge(attack, true)
	return Catalog.from_data(files[0], files[1], files[2])


## Every tower of the catalog that has health.
static func towers_with_health(cat: Catalog) -> Array:
	var out: Array = []
	for id: StringName in cat.tower_ids():
		if cat.tower(id).stats(1, -1).health > 0:
			out.append(String(id))
	return out


## A battle with tower damage on, top tier 6, offering every tower with health.
static func battle(grid: Array, waves: Array, changes: Dictionary = {}, stats: Catalog = null, relaxed: bool = false,
		twist: Array[Dictionary] = []) -> Battle:
	var cat: Catalog = stats if stats != null else catalog()
	var data: Dictionary = Fx.level_data(grid, waves, {"start_gold": 100000, "top_tier": 6, "tower_damage": true})
	data["towers"] = towers_with_health(cat)
	data.merge(changes, true)
	var level: LevelData = LevelData.from_data(data, cat)
	if level == null:
		return null
	return Battle.create(level, cat, relaxed, twist)


## One wave of `count` creatures of `enemy` from entrance 1.
static func wave_of(enemy: String, count: int = 1, every_ms: int = 1000) -> Array:
	return [{"groups": [Fx.group(enemy, count, 0, every_ms)]}]


## Steps until the battle sends an event of this kind or `limit` ticks pass. Returns the
## events of the tick that sent it, or [] when none did.
static func step_until(b: Battle, kind: StringName, limit: int = 4000) -> Array[Dictionary]:
	for i: int in limit:
		if b.phase != Battle.Phase.WAVE:
			break
		b.step()
		var events: Array[Dictionary] = b.take_events()
		if not Fx.events_of(events, kind).is_empty():
			return events
	return []
