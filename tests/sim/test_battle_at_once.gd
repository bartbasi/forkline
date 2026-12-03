# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Battle.create's at once rule (docs/ARCHITECTURE.md 15.9): no battle starts whose waves,
## each with all its groups still to come, pass the tallies a save is checked against
## (5.6, 14.7), so every battle that starts can be saved and loaded.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")

static var _healers: Catalog = null


## Pips that heal as Menders do. A Pip is never summoned, so it may heal.
static func _healer_catalog() -> Catalog:
	if _healers == null:
		_healers = Fx.catalog_with_enemy("pip", {"heal": 8, "heal_reach": 150, "heal_ms": 2000})
	return _healers


static func _two_waves(enemy: String, first: int, second: int) -> Array:
	return [{"groups": [Fx.group(enemy, first)]}, {"groups": [Fx.group(enemy, second)]}]


func test_healers_at_once_up_to_the_ceiling() -> void:
	var cat: Catalog = _healer_catalog()
	assert_eq(Battle.MAX_HEALERS, 40)
	assert_not_null(Fx.battle(Fx.LINE_GRID, _two_waves("pip", 20, 20), {}, cat), "40 healers")
	assert_null(Fx.battle(Fx.LINE_GRID, _two_waves("pip", 20, 21), {}, cat), "41 healers")
	var apart: Array = _two_waves("pip", 20, 1)
	apart.append({"groups": [Fx.group("pip", 20)]})
	assert_not_null(Fx.battle(Fx.LINE_GRID, apart, {}, cat), "the two largest waves count: 20 and 20")
	var both: Array = [{"groups": [Fx.group("pip", 30), Fx.group("pip", 11)]}]
	assert_null(Fx.battle(Fx.LINE_GRID, both, {}, cat), "41 in one wave")


func test_summoners_and_wakers_at_once() -> void:
	assert_eq([Battle.MAX_SUMMONERS, Battle.MAX_WAKERS], [8, 40])
	assert_not_null(Fx.battle(Fx.LINE_GRID, _two_waves("grumblesack", 4, 4)), "8 that summon")
	assert_null(Fx.battle(Fx.LINE_GRID, _two_waves("grumblesack", 4, 5)), "9 that summon")
	assert_not_null(Fx.battle(Fx.LINE_GRID, _two_waves("hootling", 20, 20)), "40 that wake")
	assert_null(Fx.battle(Fx.LINE_GRID, _two_waves("hootling", 20, 21)), "41 that wake")


func test_a_twist_counts_in_the_tally() -> void:
	var cat: Catalog = _healer_catalog()
	var level: LevelData = Fx.level(Fx.LINE_GRID, _two_waves("pip", 10, 11), {}, cat)
	assert_not_null(Battle.create(level, cat, false, []), "21 healers")
	var double: Array[Dictionary] = [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": false}]
	assert_null(Battle.create(level, cat, false, double), "42 with every group doubled")


func test_a_battle_at_the_ceiling_saves_and_loads() -> void:
	var cat: Catalog = _healer_catalog()
	var battle: Battle = Fx.battle(Fx.LINE_GRID, _two_waves("pip", 20, 20), {}, cat)
	assert_not_null(battle)
	var again: Battle = Fx.restored(battle)
	assert_not_null(again, "a fresh battle at the ceiling loads")
	battle.start_next_wave()
	Fx.steps(battle, 40)
	assert_not_null(Fx.restored(battle), "and so does one mid-wave")


func test_every_real_level_and_twist_starts() -> void:
	var game: GameData = GameData.load_from("res://data")
	for id: StringName in game.levels:
		var level: LevelData = game.levels[id]
		for relaxed: bool in [false, true]:
			assert_not_null(Battle.create(level, game.catalog, relaxed, []), String(id))
		if not level.twist_effects.is_empty():
			assert_not_null(Battle.create(level, game.catalog, false, level.twist_effects), "%s Twist" % id)
