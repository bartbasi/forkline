# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U19: what the screens say for region 13, Tenfords (docs/ARCHITECTURE.md 15.18, 15.20 to 15.26;
## EXPANSION2 4.5, 6.9, 6.10, 7.2). Region 13 is not in data/ yet, so every test runs on the sim's
## fixtures (tests/sim/fixtures/region13_fixtures.gd): the Gatehouse and the Dovecote, the Stiltwalker
## and Highstep, and a map with stepping stones. The real scene tree checks are in
## tests/ui/real_tree_u19.gd.

const Gx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

## Every label the new rows use. A tower or creature of regions 1 to 12 never shows one.
const NEW_LABELS: PackedStringArray = ["Break time", "Climbers", "Climbs", "Sturdy gates"]

var spare: Array[Node] = []
var refusals_seen: Array[StringName] = []


func after_each() -> void:
	for node: Node in spare:
		if is_instance_valid(node):
			node.free()
	spare.clear()
	refusals_seen.clear()


func _keep(node: Node) -> Node:
	spare.append(node)
	return node


func _build_panel(b: Battle) -> BuildPanel:
	var panel: BuildPanel = _keep(BuildPanel.new()) as BuildPanel
	panel.refused.connect(func(reason: StringName, _text: String) -> void: refusals_seen.append(reason))
	panel.setup(b)
	return panel


func _tower_panel(b: Battle) -> TowerPanel:
	var panel: TowerPanel = _keep(TowerPanel.new()) as TowerPanel
	panel.refused.connect(func(reason: StringName, _text: String) -> void: refusals_seen.append(reason))
	panel.setup(b)
	return panel


func _enemy_panel(b: Battle) -> EnemyPanel:
	var panel: EnemyPanel = _keep(EnemyPanel.new()) as EnemyPanel
	panel.setup(b)
	return panel


func _texts(root: Node) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


func _stat_value(panel: Node, label: String) -> String:
	for node: Node in panel.find_children("*", "StatRow", true, false):
		var row: StatRow = node as StatRow
		if row.name_label.text == label and row.value_label != null:
			return row.value_label.text
	return "<missing %s>" % label


## "before -> after" of one change row under `root`, or "<missing>".
func _change(root: Node, label: String) -> String:
	for node: Node in root.find_children("*", "StatRow", true, false):
		var row: StatRow = node as StatRow
		if row.before_label != null and row.name_label.text == label:
			return "%s -> %s" % [row.before_label.text, row.after_label.text]
	return "<missing %s>" % label


func _value(rows: Array[PackedStringArray], label: String) -> String:
	for row: PackedStringArray in rows:
		if row[0] == label:
			return row[1]
	return "<missing %s>" % label


## A fixture battle on the gate map with one wave of `enemy`.
func _battle(enemy: String = "scamp", grid: Array = Gx.GATE_GRID, damage: bool = false) -> Battle:
	var b: Battle = Gx.battle(grid, [{"groups": [Sx.group(enemy, 1)]}], damage, {"gates": 1})
	assert_not_null(b)
	b.gold = 100000
	return b


## Builds `type` on spot `index` and takes it to `tier` (spec 0 on the step to tier 3).
func _built(b: Battle, type: StringName, tier: int = 1, index: int = 0, spec: int = 0) -> Vector2i:
	var cell: Vector2i = b.level.spots[index]
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s is built" % type)
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "tier %d" % t)
	return cell


# The words, as pure functions.

func test_a_gatehouse_number_reads_as_times() -> void:
	assert_eq(BattleText.times_text(200), "2 times")
	assert_eq(BattleText.times_text(250), "2.5 times")
	assert_eq(BattleText.times_text(400), "4 times")
	assert_eq(BattleText.times_text(375), "3.75 times")


func test_the_range_row_says_whole_map_for_a_dovecote_only() -> void:
	assert_eq(BattleText.reach_text({"whole_map": true, "reach": 0}), "Whole map")
	assert_eq(BattleText.reach_text({"reach": 250}), "2.5 tiles")
	assert_eq(BattleText.reach_text({}), "0 tiles", "a missing number is not a map")
	var b: Battle = _battle()
	var dove: Dictionary = b.catalog.tower(&"dovecote").stats(1, -1).numbers()
	assert_true(bool(dove["whole_map"]) and int(dove["reach"]) == 0)
	var rows: Array[PackedStringArray] = BattleText.tower_rows(dove, &"attack")
	assert_eq(_value(rows, "Range"), "Whole map")
	assert_eq(_value(rows, "Damage"), "22")
	assert_eq(_value(rows, "Hits"), "Walkers and flyers")
	var flock: Dictionary = b.catalog.tower(&"dovecote").stats(3, 1).numbers()
	assert_eq(_value(BattleText.tower_rows(flock, &"attack"), "Targets"), "3", "a Dove Flock shows its three doves")


func test_the_gatehouse_rows_say_how_much_sturdier_and_how_far() -> void:
	var b: Battle = _battle()
	var kind: StringName = b.catalog.tower(&"gatehouse").kind
	assert_eq(kind, &"guard")
	assert_true(BattleText.SUPPORT_KINDS.has(kind))
	var rows: Array[PackedStringArray] = BattleText.tower_rows(b.catalog.tower(&"gatehouse").stats(1, -1).numbers(), kind, true)
	assert_eq(_value(rows, "Break time"), "2 times")
	assert_eq(_value(rows, "Reach"), "1.5 tiles")
	assert_eq(_value(rows, "Climbers"), "Cannot climb")
	assert_eq(rows.size(), 3, "no damage, rate or targeting")
	var barbican: Array[PackedStringArray] = BattleText.tower_rows(b.catalog.tower(&"gatehouse").stats(3, 1).numbers(), kind, true)
	assert_eq(_value(barbican, "Break time"), "3 times")
	assert_eq(_value(barbican, "Reach"), "3.5 tiles")


func test_the_gatehouse_upgrade_changes_before_and_after() -> void:
	var b: Battle = _battle()
	var type: TowerType = b.catalog.tower(&"gatehouse")
	var changes: Array[Dictionary] = BattleText.change_rows(type.stats(1, -1).numbers(), type.stats(2, -1).numbers(), &"guard")
	assert_eq(changes.size(), 2)
	assert_eq(changes[0], {"label": "Break time", "before": "2 times", "after": "2.5 times"})
	assert_eq(changes[1], {"label": "Reach", "before": "1.5 tiles", "after": "2 tiles"})
	var dove: TowerType = b.catalog.tower(&"dovecote")
	var dove_changes: Array[Dictionary] = BattleText.change_rows(dove.stats(1, -1).numbers(), dove.stats(2, -1).numbers(), &"attack")
	for change: Dictionary in dove_changes:
		assert_ne(change["label"], "Range", "the whole map does not change")
	assert_eq(dove_changes[0], {"label": "Damage", "before": "22", "after": "36"})


func test_a_climbers_rows() -> void:
	var b: Battle = _battle()
	var stilt: EnemyType = b.catalog.enemy(&"stiltwalker")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(stilt, stilt.health, 0, false, b.catalog)
	assert_eq(_value(rows, "Climbs"), "Over closed gates")
	assert_eq(_value(rows, "Sturdy gates"), "Breaks them in 4.0 s times the Gatehouse's number")
	var high: EnemyType = b.catalog.enemy(&"highstep")
	var big: Array[PackedStringArray] = BattleText.creature_rows(high, high.health, 0, true, b.catalog)
	assert_eq(_value(big, "Climbs"), "Over closed gates, then breaks each one")
	assert_eq(_value(big, "Sturdy gates"), "Breaks them in 2.0 s times the Gatehouse's number")
	assert_eq(BattleText.creature_rows(b.catalog.enemy(&"scamp"), 10, 0, true).size(), 0, "a walker that does not climb says nothing")
	assert_eq(BattleText.creature_rows(b.catalog.enemy(&"test_wader"), 10, 0, true).size(), 0)


func test_stepping_stones_are_a_status_not_a_slow() -> void:
	var numbers: Dictionary = {"slow_pct": 0, "slow_ms": 0}
	assert_eq(BattleText.status_lines(numbers, {"on_stones": true}), PackedStringArray(["On stepping stones: moves at half speed"]))
	assert_eq(BattleText.status_lines(numbers, {"on_stones": false}).size(), 0)
	assert_eq(BattleText.status_lines(numbers, {}).size(), 0, "a creature of regions 1 to 12 says nothing")
	assert_eq(Battle.STONE_PCT, 50, "the words say half")


func test_towers_and_creatures_of_regions_1_to_12_show_no_new_row() -> void:
	var b: Battle = Bx.all_towers_battle(&"r1_l1")
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		if type.kind == &"guard" or bool(type.stats(1, -1).numbers().get("whole_map", false)):
			continue
		for row: PackedStringArray in BattleText.tower_rows(type.stats(1, -1).numbers(), type.kind, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
		assert_ne(_value(BattleText.tower_rows(type.stats(1, -1).numbers(), type.kind, true), "Range"), "Whole map")
	for id: StringName in b.catalog.enemy_ids():
		var enemy: EnemyType = b.catalog.enemy(id)
		if enemy.climb != &"":
			continue
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, enemy.steal, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])


# The panels.

func test_the_build_card_shows_the_gatehouse_and_the_dovecote() -> void:
	var b: Battle = _battle()
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(b.level.spots[0])
	panel.select_tower(&"gatehouse")
	assert_eq(_stat_value(panel, "Break time"), "2 times")
	assert_eq(_stat_value(panel, "Reach"), "1.5 tiles")
	var names: PackedStringArray = _texts(panel)
	assert_false(names.has("Damage") or names.has("Rate") or names.has("Hits"), "a gatehouse deals no damage")
	panel.select_tower(&"dovecote")
	assert_eq(_stat_value(panel, "Range"), "Whole map")
	assert_eq(_stat_value(panel, "Damage"), "22")
	assert_null(panel.hilltop_label, "a whole map has no hilltop to add to")


func test_the_dovecote_sends_no_range_ring_and_the_gatehouse_does() -> void:
	var b: Battle = _battle()
	var panel: BuildPanel = _build_panel(b)
	var rings: Array = []
	panel.range_changed.connect(func(cell: Vector2i, reach: int, boost: bool) -> void: rings.append([cell, reach, boost]))
	panel.show_spot(b.level.spots[0])
	panel.select_tower(&"dovecote")
	assert_eq(rings.back()[1], 0, "no ring radius for the whole map")
	panel.select_tower(&"gatehouse")
	assert_eq(rings.back()[1], 150, "a gatehouse shows the reach its gates need")


func test_the_dovecote_panel_aims_and_the_gatehouse_panel_does_not() -> void:
	var b: Battle = _battle()
	var dove: Vector2i = _built(b, &"dovecote", 1, 0)
	var house: Vector2i = _built(b, &"gatehouse", 1, 1)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(dove)
	assert_eq(_stat_value(panel, "Range"), "Whole map")
	assert_eq(panel.aim_buttons.size(), 3, "the Dovecote picks First, Last or Strong")
	panel.show_tower(house)
	assert_true(panel.aim_buttons.is_empty(), "the Gatehouse has no targeting")
	assert_eq(_stat_value(panel, "Break time"), "2 times")
	panel.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	assert_eq(BattleText.refusal(&"no_aim"), "This tower has no targeting.")


func test_the_gatehouse_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"gatehouse", 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Break time"), "2.5 times")
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Break time"), "2.5 times -> 4 times", "the Stone Gatehouse is the toughest")
	assert_eq(_change(panel.path_cards[0], "Reach"), "<missing Reach>", "an unchanged number is not listed")
	assert_eq(_change(panel.path_cards[1], "Break time"), "2.5 times -> 3 times", "the Barbican guards gates far apart")
	assert_eq(_change(panel.path_cards[1], "Reach"), "2 tiles -> 3.5 tiles")
	panel.pick_path(1)
	panel.confirm_button.tapped.emit()
	assert_eq(_stat_value(panel, "Break time"), "3 times")
	assert_eq(_stat_value(panel, "Reach"), "3.5 tiles")
	assert_eq(panel.tier_label.text, "Tier 3 of 6: Barbican")
	assert_eq(_change(panel, "Break time"), "3 times -> 3.75 times", "tier 4 on the same path")


func test_the_dovecote_paths_keep_the_whole_map() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"dovecote", 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_change(panel.path_cards[0], "Damage"), "36 -> 90")
	assert_eq(_change(panel.path_cards[1], "Targets"), "1 -> 3", "a Dove Flock flies three doves")
	assert_eq(_change(panel.path_cards[0], "Range"), "<missing Range>")
	panel.pick_path(0)
	panel.confirm_button.tapped.emit()
	assert_eq(_stat_value(panel, "Range"), "Whole map")


func test_a_gatehouse_stays_out_of_the_way_of_gates() -> void:
	# A gate beside a Gatehouse turns sturdy in the sim; the panel numbers do not change by it.
	var b: Battle = _battle("test_step")
	var cell: Vector2i = _built(b, &"gatehouse", 1, 0)
	var socket: Vector2i = Vector2i(1, 4)
	assert_eq(b.place_gate(socket), Battle.DONE)
	var sturdy: int = 0
	for gate: GateState in b.gates:
		sturdy = gate.sturdy_pct
	assert_true(sturdy >= 100, "the sim works the gate's number out")
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Break time"), "2 times")


func test_the_creature_panel_shows_a_climber() -> void:
	var b: Battle = _battle("stiltwalker")
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 5)
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Climbs"), "Over closed gates")
	assert_eq(_stat_value(panel, "Sturdy gates"), "Breaks them in 4.0 s times the Gatehouse's number")
	assert_eq(panel.move_label.text, "Walks")
	var boss: Battle = _battle("highstep")
	boss.start_next_wave()
	Sx.steps(boss, 5)
	var boss_panel: EnemyPanel = _enemy_panel(boss)
	boss_panel.show_enemy(boss.enemies[0].id)
	assert_eq(_stat_value(boss_panel, "Climbs"), "Over closed gates, then breaks each one")
	assert_eq(boss_panel.lives_row.value_label.text, "20")
	assert_eq(_texts(panel).has("On stepping stones: moves at half speed"), false, "a gate map has no stones")


func test_a_walker_on_the_stones_says_so_and_moves_at_half_speed() -> void:
	var b: Battle = Gx.battle(Gx.STONE_GRID, [{"groups": [Sx.group("test_wader", 1)]}], false)
	assert_not_null(b)
	assert_eq(b.start_next_wave(), Battle.DONE)
	var wader: EnemyState = null
	var on_stones: bool = false
	var ticks: int = 0
	while ticks < 400 and not on_stones:
		b.step()
		ticks += 1
		if b.enemies.is_empty():
			break
		wader = b.enemies[0]
		on_stones = b.level.feature_at(Sim.cell_of(wader.pos)) == LevelData.Feature.STONES
	assert_true(on_stones, "the wader reached the stones")
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(wader.id)
	var shown: PackedStringArray = PackedStringArray()
	for node: Node in panel.status_box.get_children():
		if (node as Label).visible:
			shown.append((node as Label).text)
	assert_true(shown.has("On stepping stones: moves at half speed"), str(shown))
	assert_eq(panel.speed_row.value_label.text, "0.50 tiles/s (base 1.00)", "the speed row counts the stones")
	# Off the stones the line goes.
	while ticks < 800 and b.level.feature_at(Sim.cell_of(wader.pos)) == LevelData.Feature.STONES:
		b.step()
		ticks += 1
	panel.refresh()
	var after: PackedStringArray = PackedStringArray()
	for node: Node in panel.status_box.get_children():
		if (node as Label).visible:
			after.append((node as Label).text)
	assert_false(after.has("On stepping stones: moves at half speed"), str(after))
	assert_eq(panel.speed_row.value_label.text, "1.00 tiles/s")


func test_a_flyer_over_the_stones_is_not_slowed_and_says_nothing() -> void:
	var b: Battle = Gx.battle(Gx.STONE_GRID, [{"groups": [Sx.group("test_glider", 1)]}], false)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 5)
	var glider: EnemyState = b.enemies[0]
	glider.pos = Sim.center(Vector2i(3, 3))
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(glider.id)
	for node: Node in panel.status_box.get_children():
		assert_false((node as Label).visible and (node as Label).text.begins_with("On stepping"), "flyers fly over")


func test_the_first_sight_cards_carry_the_new_numbers() -> void:
	var b: Battle = _battle("stiltwalker")
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"gatehouse"},
		{"kind": &"tower", "id": &"dovecote"},
		{"kind": &"enemy", "id": &"stiltwalker", "wave": 0},
		{"kind": &"enemy", "id": &"highstep", "wave": 0},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Break time"), "2 times")
	assert_eq(card.info_label.text, b.catalog.tower(&"gatehouse").info)
	card.advance()
	assert_eq(_stat_value(card, "Range"), "Whole map")
	card.advance()
	assert_eq(_stat_value(card, "Climbs"), "Over closed gates")
	assert_eq(card.title_label.text, "New creature")
	card.advance()
	assert_eq(_stat_value(card, "Climbs"), "Over closed gates, then breaks each one")
	assert_eq(_stat_value(card, "Sturdy gates"), "Breaks them in 2.0 s times the Gatehouse's number")


# Info.

## A game on the fixture catalog whose levels hold the `grids`.
func _fixture_game(grids: Array[Array]) -> GameData:
	var game: GameData = GameData.new()
	game.catalog = Gx.catalog()
	for i: int in grids.size():
		var id: String = "fx_%d" % i
		var level: LevelData = Sx.level(grids[i], [{"groups": [Sx.group("scamp", 1)]}], {"id": id}, game.catalog)
		assert_not_null(level, "fixture level %d is valid" % i)
		game.levels[StringName(id)] = level
	return game


func test_the_guide_has_no_stones_page_until_a_level_has_stones() -> void:
	assert_true(InfoContent.from_game(Bx.game()).features.has(&"stones"), "the real levels of region 13 have stones, so the guide shows them")
	var with_stones: InfoContent = InfoContent.new()
	with_stones.features.append(&"stones")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, with_stones)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	assert_true(texts.has(InfoScreen.FEATURE_TEXT[&"stones"]))
	assert_true(InfoScreen.FEATURE_TEXT[&"stones"].contains("half speed"))
	assert_true(texts.has("Later regions add map features to the roads. Each one shows on the map by its shape."), "stones are road, not spots")
	var without: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.new())) as InfoScreen
	assert_false(_texts(without).has(InfoScreen.FEATURE_TEXT[&"stones"]))


func test_the_guide_finds_stones_in_levels_and_run_tiers() -> void:
	var game: GameData = _fixture_game([Gx.STONE_GRID] as Array[Array])
	var content: InfoContent = InfoContent.from_game(game)
	assert_eq(content.features, [&"stones"] as Array[StringName])
	var plain: GameData = _fixture_game([Gx.GATE_GRID] as Array[Array])
	assert_eq(InfoContent.from_game(plain).features.size(), 0, "a gate map has no feature")
	var run_game: GameData = _fixture_game([] as Array[Array])
	run_game.run = RunData.new()
	run_game.run.tiers = [{"level": &"r5_l6", "towers": [], "creatures": [], "bosses": [], "grid": "S"}] as Array[Dictionary]
	assert_eq(InfoContent.from_game(run_game).features, [&"stones"] as Array[StringName])


func test_the_stones_picture_has_a_name_and_a_map() -> void:
	assert_eq(InfoArt.FEATURE_NAMES[&"stones"], "Stepping stones")
	assert_eq(InfoArt.FEATURE_IDS.back(), &"stones", "the order of the regions")
	assert_eq(InfoArt.FEATURE_GROUNDS[&"stones"], &"tenfords")
	var grid: PackedStringArray = InfoArt.FEATURE_GRIDS[&"stones"]
	assert_eq(grid.size(), 3)
	assert_true("".join(grid).contains("S"))
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.from_game(_fixture_game([Gx.STONE_GRID] as Array[Array])))) as InfoScreen
	var arts: Array[Node] = info.find_children("*", "InfoArt", true, false)
	var features: InfoArt = null
	for art: Node in arts:
		if (art as InfoArt).kind == &"features":
			features = art as InfoArt
	assert_not_null(features)
	assert_eq(features.captions, PackedStringArray(["Stepping stones"]))


func test_the_guide_says_how_climbers_go_once_the_catalog_has_one() -> void:
	var game: GameData = _fixture_game([] as Array[Array])
	var content: InfoContent = InfoContent.from_game(game)
	assert_true(content.climbers, "the Stiltwalker climbs")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, content)) as InfoScreen
	assert_true(_texts(info).has(InfoScreen.CLIMBERS_TEXT))
	var real: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.from_game(Bx.game()))) as InfoScreen
	assert_true(_texts(real).has(InfoScreen.CLIMBERS_TEXT), "the real data has climbers from region 13")
	assert_true(InfoContent.from_game(Bx.game()).climbers)
	# The fixed text names no tower or creature (contract 2.1).
	for word: String in ["Gatehouse", "Stiltwalker", "Highstep", "Dovecote"]:
		assert_false(InfoScreen.CLIMBERS_TEXT.contains(word) or InfoScreen.FEATURE_TEXT[&"stones"].contains(word), word)


func test_every_new_string_is_plain_text() -> void:
	var b: Battle = _battle()
	var all: PackedStringArray = PackedStringArray()
	for id: StringName in [&"gatehouse", &"dovecote"]:
		var type: TowerType = b.catalog.tower(id)
		for tier: int in [1, 2]:
			for row: PackedStringArray in BattleText.tower_rows(type.stats(tier, -1).numbers(), type.kind, true):
				all.append(row[0])
				all.append(row[1])
		var changes: Array[Dictionary] = BattleText.change_rows(type.stats(1, -1).numbers(), type.stats(2, -1).numbers(), type.kind)
		for change: Dictionary in changes:
			all.append(change["label"])
			all.append(change["before"])
			all.append(change["after"])
	for id: StringName in [&"stiltwalker", &"highstep"]:
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, 0, true):
			all.append(row[0])
			all.append(row[1])
	all.append_array(BattleText.status_lines({}, {"on_stones": true}))
	all.append(InfoScreen.FEATURE_TEXT[&"stones"])
	all.append(InfoScreen.CLIMBERS_TEXT)
	for line: String in all:
		assert_false(line.contains("—") or line.contains("--"), "plain text: %s" % line)
