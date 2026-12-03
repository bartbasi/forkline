# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The level score (docs/ARCHITECTURE.md 15.6, PROGRESSION 2.2): lives times a life's
## value, plus the gold held, plus every tower's sell value, halved on Relaxed, 0 unless
## won, at most Battle.SCORE_MAX, and the same after a save and load mid-wave.

const Fx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")

const WEST: Vector2i = Vector2i(2, 1)
const EAST: Vector2i = Vector2i(4, 1)
## Two waves of Scamps: one of 3 that the Sling Posts stop, then one of 8 that lets some through.
const WAVES: Array = [
	{"groups": [{"enemy": "scamp", "count": 3, "entrance": 1, "at_ms": 0, "every_ms": 1000}]},
	{"groups": [{"enemy": "scamp", "count": 8, "entrance": 1, "at_ms": 0, "every_ms": 150}]},
]

var cat: Catalog = null


func before_each() -> void:
	cat = Fx.catalog()


func _battle(relaxed: bool = false, twist: Array[Dictionary] = []) -> Battle:
	var level: LevelData = Fx.level(Fx.LINE_GRID, WAVES, {"start_gold": 650}, cat)
	return Battle.create(level, cat, relaxed, twist)


func _play(b: Battle) -> void:
	b.place_tower(WEST, &"sling_post")
	b.place_tower(EAST, &"sling_post")
	b.upgrade_tower(EAST)
	while b.phase == Battle.Phase.BUILD:
		b.start_next_wave()
		Fx.run_wave(b)


## The rule written out: lives * (650 * 20 / 100 = 130) + gold + sell values.
func _expected(b: Battle) -> int:
	var worth: int = b.gold
	for tower: TowerState in b.towers:
		worth += b.sell_value(tower.cell)
	return b.lives * 130 + worth


func test_the_score_is_0_unless_won() -> void:
	var b: Battle = _battle()
	assert_eq(b.score(), 0, "a build phase")
	b.place_tower(WEST, &"sling_post")
	b.start_next_wave()
	Fx.steps(b, 5)
	assert_eq(b.score(), 0, "a wave")
	assert_eq([b.result()["score"], b.result()["score_life"], b.result()["score_worth"]], [0, 0, 0])
	var lost: Battle = Fx.battle(Fx.LINE_GRID, [{"groups": [Fx.group("scamp", 25, 0, 50)]}], {}, cat)
	lost.start_next_wave()
	Fx.run_wave(lost)
	assert_eq(lost.phase, Battle.Phase.LOST)
	assert_eq(lost.score(), 0, "a loss has no score")


func test_a_win_scores_lives_gold_and_towers() -> void:
	var b: Battle = _battle()
	_play(b)
	assert_eq(b.phase, Battle.Phase.WON)
	assert_true(b.lives < 20 and b.lives > 0, "some got through: %d lives" % b.lives)
	for tower: TowerState in b.towers:
		assert_eq(tower.spent_now, 0, "no build phase is open at the win")
		assert_eq(b.sell_value(tower.cell), tower.spent_before * 70 / 100)
	var result: Dictionary = b.result()
	assert_eq(b.score(), _expected(b))
	assert_eq(result["score"], b.score())
	assert_eq(result["score_life"], 130, "a fifth of 650")
	assert_eq(result["score_worth"], b.score() - b.lives * 130)
	assert_true(b.score() > 0)


func test_relaxed_halves_the_score_and_keeps_the_normal_life_value() -> void:
	var b: Battle = _battle(true)
	_play(b)
	assert_eq(b.phase, Battle.Phase.WON)
	assert_eq(b.result()["score_life"], 130, "the Normal starting gold, not Relaxed's")
	assert_eq(b.score(), _expected(b) * 50 / 100, "halved, rounded down")
	assert_eq(b.result()["score_worth"], _expected(b) - b.lives * 130, "the worth before halving")


func test_a_twist_does_not_change_a_life_value() -> void:
	var twist: Array[Dictionary] = [{"type": "start_gold_pct", "pct": 50}]
	var b: Battle = _battle(false, twist)
	assert_eq(b.gold, 320, "the Twist halves the battle's gold")
	_play(b)
	assert_eq(b.phase, Battle.Phase.WON)
	assert_eq(b.result()["score_life"], 130)
	assert_eq(b.score(), _expected(b))


func test_selling_in_a_wave_changes_nothing() -> void:
	var b: Battle = _battle()
	b.place_tower(WEST, &"sling_post")
	b.place_tower(EAST, &"sling_post")
	b.start_next_wave()
	Fx.steps(b, 10)
	var before: int = b.gold + b.sell_value(WEST) + b.sell_value(EAST)
	assert_eq(b.sell_tower(WEST), Battle.DONE)
	assert_eq(b.gold + b.sell_value(EAST), before, "a sale turns sell value into the same gold")


func test_a_damaged_tower_counts_at_its_damaged_value() -> void:
	var hard: Catalog = Dx.catalog_with("test_biter", {}, {"damage": 100})
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of("test_biter"), {"start_gold": 1000}, hard)
	b.place_tower(WEST, &"pumpkin_catapult")
	b.place_tower(EAST, &"pumpkin_catapult")
	b.start_next_wave()
	Fx.run_wave(b)
	assert_eq(b.phase, Battle.Phase.WON)
	assert_true(b.tower_at(WEST).knocked_out)
	var damaged: int = 120 * 70 / 100 - Sim.pct_up(120, 40)
	assert_eq(b.sell_value(WEST), damaged, "70% less 40%")
	assert_eq(b.result()["score_worth"], b.gold + damaged + 84)
	assert_eq(b.score(), 20 * 200 + b.gold + damaged + 84)


func test_the_score_never_passes_its_ceiling() -> void:
	var level: LevelData = Fx.level(Fx.LINE_GRID, WAVES, {"start_gold": 100000}, cat)
	for relaxed: bool in [false, true]:
		var b: Battle = Battle.create(level, cat, relaxed, [])
		b.place_tower(WEST, &"sling_post")
		b.start_next_wave()
		Fx.steps(b, 2)
		b.lives = Battle.MAX_LIVES                       # a tampered save may hold this many
		while b.phase != Battle.Phase.WON:
			if b.phase == Battle.Phase.BUILD:
				b.start_next_wave()
			b.step()
		assert_eq(b.score(), Battle.SCORE_MAX, "99,999,999 at most, relaxed %s" % relaxed)
		assert_eq(b.result()["score_life"], 20000)
	assert_eq(Battle.SCORE_MAX, 99999999)


func test_the_score_is_the_same_after_a_save_and_load_mid_wave() -> void:
	var a: Battle = _battle()
	var b: Battle = _battle()
	for battle: Battle in [a, b]:
		battle.place_tower(WEST, &"sling_post")
		battle.place_tower(EAST, &"sling_post")
		battle.start_next_wave()
		Fx.run_wave(battle)
		battle.start_next_wave()
		Fx.steps(battle, 30)
	var restored: Battle = Fx.restored(b)
	assert_not_null(restored)
	Fx.run_wave(a)
	Fx.run_wave(restored)
	assert_eq(a.phase, Battle.Phase.WON)
	assert_eq(restored.result(), a.result())
	assert_eq(restored.score(), a.score())
