# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The custom saved game in game_custom.json (docs/ARCHITECTURE.md 15.9, 15.10): a round trip
## at top tiers 3 to 6 that plays on equal, and every refusal.

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")
const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const GRID: Array = ["...1...", "o..#..o", ".#####.", ".G.o.#.", ".#...#.", ".#.o.G.", ".#####.", "..oBo.."]

static var _game: GameData = null

var store: SaveStore = null


## The tier fixture's catalog, whose towers have 6 tiers. A custom game needs no campaign.
static func _data() -> GameData:
	if _game == null:
		_game = GameData.new()
		_game.catalog = Tf.catalog()
		_game.run = GameData.load_from(Fx.DATA).run
	return _game


func before_each() -> void:
	Fx.fresh()
	store = SaveStore.new(Fx.WORK)


func after_each() -> void:
	store = null
	Fx.clean()


static func _map(top: int) -> CustomMap:
	return CustomMap.from_data(JSON.parse_string(JSON.stringify({
		"format": 1, "id": "map_3", "name": "Help!", "grid": GRID, "start_gold": 100000, "gates": 1,
		"top_tier": top, "towers": ["sling_post", "pumpkin_catapult"],
		"waves": [{"strength": 100, "groups": [{"enemy": "scamp", "count": 8, "entrance": 1, "at_ms": 0, "every_ms": 1500}]},
			{"strength": 150, "groups": [{"enemy": "pip", "count": 6, "entrance": 1, "at_ms": 0, "every_ms": 1000}]}],
	})))


## A battle on the map, a tower raised to its top tier, played into its first wave.
static func _battle(top: int, relaxed: bool = false, twist: Array[Dictionary] = []) -> Battle:
	var cat: Catalog = _data().catalog
	var level: LevelData = LevelData.from_data(_map(top).level_data(cat), cat)
	var battle: Battle = Battle.create(level, cat, relaxed, twist)
	var spot: Vector2i = level.spots[0]
	battle.place_tower(spot, &"pumpkin_catapult")
	for tier: int in range(2, top + 1):
		battle.upgrade_tower(spot, 0 if tier == 3 else -1)
	battle.start_next_wave()
	for i: int in 60:
		battle.step()
	return battle


static func _saved(battle: Battle, level_id: StringName = &"map_3") -> SavedGame:
	var saved: SavedGame = SavedGame.new()
	saved.mode = SavedGame.CUSTOM
	saved.level_id = level_id
	saved.battle = battle
	return saved


func test_a_custom_game_round_trips_at_top_tiers_3_to_6() -> void:
	for top: int in [3, 4, 5, 6]:
		Fx.fresh()
		var mine: SaveStore = SaveStore.new(Fx.WORK)
		var battle: Battle = _battle(top)
		assert_eq(battle.level.top_tier, top)
		assert_eq(battle.towers[0].tier, top, "the tower reached tier %d" % top)
		var saved: SavedGame = _saved(battle)
		assert_true(saved.can_save())
		assert_true(mine.save_game(saved))
		assert_true(Fx.exists("game_custom.json"))
		var found: Array[SavedGame] = SaveStore.new(Fx.WORK).load_games(_data())
		assert_eq(found.size(), 1, "top tier %d" % top)
		if found.is_empty():
			continue
		var loaded: SavedGame = found[0]
		assert_eq([loaded.mode, loaded.level_id, loaded.twist, loaded.run], [SavedGame.CUSTOM, &"map_3", false, null])
		assert_eq(JSON.stringify(loaded.battle.to_data()), JSON.stringify(battle.to_data()))
		for i: int in 400:
			battle.step()
			loaded.battle.step()
		assert_eq(JSON.stringify(loaded.battle.to_data()), JSON.stringify(battle.to_data()), "plays on equal at top tier %d" % top)


func test_custom_is_its_own_mode_and_file() -> void:
	assert_true(SavedGame.MODES.has(SavedGame.CUSTOM))
	assert_eq(SaveStore.GAME_FILES[SavedGame.CUSTOM], "game_custom.json")
	var saved: SavedGame = _saved(_battle(3))
	assert_true(store.save_game(saved))
	var data: Dictionary = JSON.parse_string(Fx.read_text("game_custom.json"))
	Fx.write_text("game_level.json", JSON.stringify(data))
	data["mode"] = "level"
	Fx.write_text("game_run.json", JSON.stringify(data))
	var found: Array[SavedGame] = SaveStore.new(Fx.WORK).load_games(_data())
	assert_eq(found.size(), 1, "a custom game in another mode's file is refused there")
	assert_eq(found[0].mode, SavedGame.CUSTOM)
	assert_false(Fx.exists("game_level.json"))


func test_can_save_needs_a_map_id_that_matches_and_no_run() -> void:
	var battle: Battle = _battle(3)
	assert_true(_saved(battle).can_save())
	assert_false(_saved(battle, &"map_4").can_save(), "another map's id")
	assert_false(_saved(battle, &"").can_save())
	assert_false(_saved(battle, &"map_0").can_save())
	var with_run: SavedGame = _saved(battle)
	with_run.run = RunSession.new()
	assert_false(with_run.can_save())


func test_refusals() -> void:
	var good: Dictionary = JSON.parse_string(JSON.stringify(_saved(_battle(4)).to_data()))
	assert_not_null(SavedGame.from_data(good, _data()))
	var changes: Dictionary = {
		"level_id another map": func(d: Dictionary) -> void: d["level_id"] = "map_4",
		"level_id empty": func(d: Dictionary) -> void: d["level_id"] = "",
		"level_id map_0": func(d: Dictionary) -> void: d["level_id"] = "map_0",
		"level_id map_51": func(d: Dictionary) -> void: d["level_id"] = "map_51",
		"level_id campaign": func(d: Dictionary) -> void: d["level_id"] = "r1_l1",
		"level_id number": func(d: Dictionary) -> void: d["level_id"] = 3,
		"twist": func(d: Dictionary) -> void: d["twist"] = true,
		"run": func(d: Dictionary) -> void: d["run"] = {},
		"run text": func(d: Dictionary) -> void: d["run"] = "x",
		"as a campaign level": func(d: Dictionary) -> void: d["mode"] = "level",
		"as a run": func(d: Dictionary) -> void: d["mode"] = "run",
		"gates_added": func(d: Dictionary) -> void: d["battle"]["gates_added"] = 1,
		"gates_open": func(d: Dictionary) -> void: d["battle"]["gates_open"] = true,
	}
	for case_name: String in changes:
		var data: Dictionary = good.duplicate(true)
		(changes[case_name] as Callable).call(data)
		assert_null(SavedGame.from_data(data, _data()), case_name)
	var relaxed: Dictionary = JSON.parse_string(JSON.stringify(_saved(_battle(3, true)).to_data()))
	assert_null(SavedGame.from_data(relaxed, _data()), "Relaxed")
	var twist: Array[Dictionary] = [{"type": "start_gold_pct", "pct": 50}]
	var twisted: Dictionary = JSON.parse_string(JSON.stringify(_saved(_battle(3, false, twist)).to_data()))
	assert_null(SavedGame.from_data(twisted, _data()), "a Twist")
	var carded: Battle = _battle(3)
	var effects: Array[Dictionary] = [{"type": "bounty_pct", "pct": 150}]
	assert_eq(carded.add_effects(effects, false), Battle.DONE)
	assert_null(SavedGame.from_data(JSON.parse_string(JSON.stringify(_saved(carded).to_data())), _data()), "cards")
