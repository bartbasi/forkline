# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U20: what the screens say for region 14, Breezy Downs (docs/ARCHITECTURE.md 15.18, 15.20 to 15.26;
## EXPANSION2 5.2, 6.11, 6.12, 7.1, 7.3). Region 14 is not in data/ yet, so every test runs on the sim's
## fixtures (tests/sim/fixtures/region14_fixtures.gd): the Weather Vane and the Kite Post, the Dropper, the
## Dartling and Squallwing, and a map with one straight flight line. The real scene tree checks are in
## tests/ui/real_tree_u20.gd.

const Hx: GDScript = preload("res://tests/sim/fixtures/region14_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

## Every label the new rows use. A tower or creature of regions 1 to 13 never shows one.
const NEW_LABELS: PackedStringArray = ["Flyers", "Flyers hover", "Bosses hover"]

## A spot beside the straight flight line down column 3 of the sky map, 1 tile to its left, and a spot beside the kite post.
const NEAR: Vector2i = Vector2i(2, 3)
const KITE: Vector2i = Vector2i(4, 5)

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


func _labels(rows: Array[PackedStringArray]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for row: PackedStringArray in rows:
		out.append(row[0])
	return out


## A fixture battle on the sky map with one wave of `enemy` from the entrance.
func _battle(enemy: String = "dartling", count: int = 1, damage: bool = false) -> Battle:
	var b: Battle = Hx.battle(Hx.SKY_GRID, [{"groups": [Sx.group(enemy, count, 0, 1000)]}], damage)
	assert_not_null(b)
	b.gold = 100000
	return b


## Builds `type` on `cell` and takes it to `tier` (spec `spec` on the step to tier 3).
func _built(b: Battle, type: StringName, cell: Vector2i, tier: int = 1, spec: int = 0) -> Vector2i:
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s is built" % type)
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "tier %d" % t)
	return cell


func _numbers(b: Battle, id: StringName, tier: int, spec: int = -1) -> Dictionary:
	return b.catalog.tower(id).stats(tier, spec).numbers()


# The words, as pure functions.

func test_the_vane_is_a_support_kind_with_its_own_rows() -> void:
	var b: Battle = _battle()
	var kind: StringName = b.catalog.tower(&"weather_vane").kind
	assert_eq(kind, &"vane")
	assert_true(BattleText.SUPPORT_KINDS.has(kind))
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"weather_vane", 1), kind, true)
	assert_eq(_value(rows, "Reach"), "2 tiles")
	assert_eq(_value(rows, "Flyers"), "Turn to fly over it")
	assert_eq(rows.size(), 2, "no damage, rate, targeting or hover on the plain vane")
	var tall: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"weather_vane", 3, 0), kind, true)
	assert_eq(_value(tall, "Reach"), "3.5 tiles")
	assert_eq(tall.size(), 2, "the Tall Vane catches lines from afar and does not hover")


func test_the_hover_path_says_how_long_flyers_and_bosses_hover() -> void:
	var b: Battle = _battle()
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"weather_vane", 3, 1), &"vane", true)
	assert_eq(_value(rows, "Reach"), "2.5 tiles")
	assert_eq(_value(rows, "Flyers hover"), "1.5 s")
	assert_eq(_value(rows, "Bosses hover"), "0.75 s")
	var high: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"weather_vane", 4, 1), &"vane", true)
	assert_eq(_value(high, "Flyers hover"), "1.9 s")
	assert_eq(_value(high, "Bosses hover"), "0.95 s")
	assert_eq(_value(BattleText.tower_rows(_numbers(b, &"weather_vane", 5, 1), &"vane", true), "Flyers hover"), "2.25 s")
	assert_eq(_value(BattleText.tower_rows(_numbers(b, &"weather_vane", 6, 1), &"vane", true), "Bosses hover"), "1.3 s")


func test_a_bosss_hover_is_half_in_whole_ticks_as_the_sim_counts_it() -> void:
	assert_eq(BattleText.boss_hover_ms(1500), 750)
	assert_eq(BattleText.boss_hover_ms(1900), 950)
	assert_eq(BattleText.boss_hover_ms(2250), 1100, "1.125 s rounds down to whole ticks")
	assert_eq(BattleText.boss_hover_ms(50), 0)
	# The sim's own number for a boss that a Whirling Vane bends.
	var b: Battle = Hx.battle(Hx.SKY_GRID, [{"groups": [Sx.group("squallwing", 1)]}, {"groups": [Sx.group("dartling", 1)]}], false)
	b.gold = 100000
	_built(b, &"weather_vane", NEAR, 4, 1)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var boss: EnemyState = b.enemies[0]
	assert_eq(boss.hover_ticks * Sim.MS_PER_TICK, BattleText.boss_hover_ms(_numbers(b, &"weather_vane", 4, 1)["hover_ms"]))


func test_the_vane_upgrades_change_before_and_after() -> void:
	var b: Battle = _battle()
	var first: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"weather_vane", 1), _numbers(b, &"weather_vane", 2), &"vane")
	assert_eq(first, [{"label": "Reach", "before": "2 tiles", "after": "2.5 tiles"}] as Array[Dictionary])
	var tall: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"weather_vane", 2), _numbers(b, &"weather_vane", 3, 0), &"vane")
	assert_eq(tall, [{"label": "Reach", "before": "2.5 tiles", "after": "3.5 tiles"}] as Array[Dictionary])
	var whirl: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"weather_vane", 2), _numbers(b, &"weather_vane", 3, 1), &"vane")
	assert_eq(whirl.size(), 2, "the reach does not change: %s" % str(whirl))
	assert_eq(whirl[0], {"label": "Flyers hover", "before": "none", "after": "1.5 s"})
	assert_eq(whirl[1], {"label": "Bosses hover", "before": "none", "after": "0.75 s"})
	var next: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"weather_vane", 3, 1), _numbers(b, &"weather_vane", 4, 1), &"vane")
	assert_eq(next[0], {"label": "Flyers hover", "before": "1.5 s", "after": "1.9 s"})
	assert_true(BattleText.stacks(next[1]), "the long boss row stacks in a narrow card")
	assert_false(BattleText.stacks(whirl[0]), "a short row stays on one line")


func test_the_kite_post_is_an_attacker_of_flyers_with_a_line() -> void:
	var b: Battle = _battle()
	var type: TowerType = b.catalog.tower(&"kite_post")
	assert_eq(type.kind, &"attack")
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"kite_post", 1), type.kind, true)
	assert_eq(_value(rows, "Damage"), "10")
	assert_eq(_value(rows, "Rate"), "0.5/s")
	assert_eq(_value(rows, "Range"), "3 tiles")
	assert_eq(_value(rows, "Hits"), "Flyers", "it cannot hit walkers")
	assert_eq(_value(rows, "Line width"), "0.8 tiles")
	var changes: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"kite_post", 2), _numbers(b, &"kite_post", 3, 0), &"attack")
	var by_label: Dictionary = {}
	for change: Dictionary in changes:
		by_label[change["label"]] = change
	assert_eq(by_label["Damage"], {"label": "Damage", "before": "18", "after": "45"})
	assert_eq(by_label["Line width"], {"label": "Line width", "before": "0.8 tiles", "after": "1 tile"}, "a Box Kite sweeps wider")
	assert_eq(by_label["Range"], {"label": "Range", "before": "3.5 tiles", "after": "4 tiles"})
	var train: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"kite_post", 2), _numbers(b, &"kite_post", 3, 1), &"attack")
	assert_eq(train[1], {"label": "Rate", "before": "0.5", "after": "1.0"}, "a Kite Train sweeps twice as often")


func test_a_hovering_flyer_says_so_and_a_held_one_says_held() -> void:
	assert_eq(BattleText.status_lines({"hover_ms": 1250}), PackedStringArray(["Hovering: 1.25 s left"]))
	assert_eq(BattleText.status_lines({"hover_ms": 750}), PackedStringArray(["Hovering: 0.75 s left"]))
	assert_eq(BattleText.status_lines({"hover_ms": 0}).size(), 0)
	assert_eq(BattleText.status_lines({}).size(), 0, "a creature of regions 1 to 13 says nothing")
	assert_eq(BattleText.status_lines({"held_ms": 1000}), PackedStringArray(["Held: 1.0 s left"]))


func test_towers_and_creatures_of_regions_1_to_13_show_no_new_row() -> void:
	var b: Battle = Bx.all_towers_battle(&"r1_l1")
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		if type.kind == &"vane":
			continue # The real Weather Vane shows its own rows, tested above.
		for row: PackedStringArray in BattleText.tower_rows(type.stats(1, -1).numbers(), type.kind, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
	for id: StringName in b.catalog.enemy_ids():
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, enemy.steal, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
	assert_eq(BattleText.status_lines({"slow_pct": 0}).size(), 0)


# The panels.

func test_the_build_card_shows_the_vane_and_the_kite_post() -> void:
	var b: Battle = _battle()
	var panel: BuildPanel = _build_panel(b)
	var rings: Array = []
	panel.range_changed.connect(func(cell: Vector2i, reach: int, boost: bool) -> void: rings.append([cell, reach, boost]))
	panel.show_spot(NEAR)
	panel.select_tower(&"weather_vane")
	assert_eq(_stat_value(panel, "Reach"), "2 tiles")
	assert_eq(_stat_value(panel, "Flyers"), "Turn to fly over it")
	var names: PackedStringArray = _texts(panel)
	assert_false(names.has("Damage") or names.has("Rate") or names.has("Hits"), "a vane deals no damage")
	assert_eq(rings.back()[1], 200, "the range ring is the reach a flight line is caught within")
	assert_false(bool(rings.back()[2]), "and it is not a boost ring")
	panel.select_tower(&"kite_post")
	assert_eq(_stat_value(panel, "Hits"), "Flyers")
	assert_eq(_stat_value(panel, "Line width"), "0.8 tiles")
	assert_eq(rings.back()[1], 300)


func test_the_vane_panel_has_no_targeting() -> void:
	var b: Battle = _battle()
	var vane: Vector2i = _built(b, &"weather_vane", NEAR)
	var kite: Vector2i = _built(b, &"kite_post", KITE)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(vane)
	assert_true(panel.aim_buttons.is_empty(), "a vane does not aim")
	assert_eq(_stat_value(panel, "Reach"), "2 tiles")
	panel.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	panel.show_tower(kite)
	assert_eq(panel.aim_buttons.size(), 3, "a Kite Post aims at the first, last or strongest flyer")


func test_a_vane_on_a_hilltop_says_so() -> void:
	var grid: Array = Hx.SKY_GRID.duplicate()
	grid[3] = "o.H#o.o"
	var b: Battle = Hx.battle(grid, [{"groups": [Sx.group("dartling", 1)]}], false)
	assert_not_null(b)
	b.gold = 100000
	var cell: Vector2i = _built(b, &"weather_vane", Vector2i(2, 3))
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Reach"), "2.5 tiles", "the hilltop adds half a tile")
	assert_not_null(panel.hilltop_label)


func test_the_vane_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"weather_vane", NEAR, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Reach"), "2.5 tiles")
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Reach"), "2.5 tiles -> 3.5 tiles", "the Tall Vane reaches furthest")
	assert_eq(_change(panel.path_cards[0], "Flyers hover"), "<missing Flyers hover>")
	assert_eq(_change(panel.path_cards[1], "Flyers hover"), "none -> 1.5 s", "the Whirling Vane holds flyers")
	assert_eq(_change(panel.path_cards[1], "Bosses hover"), "none -> 0.75 s")
	assert_eq(_change(panel.path_cards[1], "Reach"), "<missing Reach>", "an unchanged number is not listed")
	panel.pick_path(1)
	panel.confirm_button.tapped.emit()
	assert_eq(_stat_value(panel, "Flyers hover"), "1.5 s")
	assert_eq(_stat_value(panel, "Bosses hover"), "0.75 s")
	assert_eq(panel.tier_label.text, "Tier 3 of 6: Whirling Vane")
	assert_eq(_change(panel, "Flyers hover"), "1.5 s -> 1.9 s", "tier 4 on the same path")


func test_the_kite_post_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"kite_post", KITE, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_change(panel.path_cards[0], "Damage"), "18 -> 45")
	assert_eq(_change(panel.path_cards[0], "Line width"), "0.8 tiles -> 1 tile")
	assert_eq(_change(panel.path_cards[1], "Rate"), "0.5 -> 1.0")


func test_a_hovering_flyer_shows_its_time_and_a_flying_one_does_not() -> void:
	var b: Battle = _battle("dartling")
	_built(b, &"weather_vane", NEAR, 3, 1)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var flyer: EnemyState = b.enemies[0]
	assert_true(flyer.fly_via == NEAR, "the line is bent at the vane")
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(flyer.id)
	assert_false(_visible_status(panel).has("Hovering: 1.5 s left"), "still flying: %s" % str(_visible_status(panel)))
	var ticks: int = 0
	while not flyer.hovering and ticks < 400:
		b.step()
		ticks += 1
	assert_true(flyer.hovering, "the flyer reached the vane")
	panel.refresh()
	assert_eq(_visible_status(panel), PackedStringArray(["Hovering: 1.5 s left"]))
	assert_eq(panel.move_label.text, "Flies")
	Sx.steps(b, 10)
	panel.refresh()
	assert_eq(_visible_status(panel), PackedStringArray(["Hovering: 1.0 s left"]), "the time counts down")
	var left: int = 0
	while flyer.hovering and left < 100:
		b.step()
		left += 1
	panel.refresh()
	assert_eq(_visible_status(panel).size(), 0, "it flies on")


func _visible_status(panel: EnemyPanel) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in panel.status_box.get_children():
		if (node as Label).visible:
			out.append((node as Label).text)
	return out


func test_the_creature_panels_of_region_14() -> void:
	var b: Battle = _battle("dropper", 1, true)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "8 every 2.0 s")
	assert_eq(_stat_value(panel, "Tower reach"), "1.5 tiles")
	assert_eq(panel.move_label.text, "Flies")
	var fast: Battle = _battle("dartling")
	fast.start_next_wave()
	Sx.steps(fast, 3)
	var fast_panel: EnemyPanel = _enemy_panel(fast)
	fast_panel.show_enemy(fast.enemies[0].id)
	assert_eq(fast_panel.speed_row.value_label.text, "2.00 tiles/s", "the fastest creature in the game")
	var boss: Battle = _battle("squallwing", 1, true)
	boss.start_next_wave()
	Sx.steps(boss, 3)
	var boss_panel: EnemyPanel = _enemy_panel(boss)
	boss_panel.show_enemy(boss.enemies[0].id)
	assert_eq(_stat_value(boss_panel, "Tower damage"), "20 every 5.0 s")
	assert_eq(boss_panel.lives_row.value_label.text, "20")


func test_the_first_sight_cards_carry_the_new_numbers() -> void:
	var b: Battle = _battle("dropper", 1, true)
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"weather_vane"},
		{"kind": &"tower", "id": &"kite_post"},
		{"kind": &"enemy", "id": &"dropper", "wave": 0},
		{"kind": &"enemy", "id": &"dartling", "wave": 0},
		{"kind": &"enemy", "id": &"squallwing", "wave": 0},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Reach"), "2 tiles")
	assert_eq(_stat_value(card, "Flyers"), "Turn to fly over it")
	assert_eq(card.info_label.text, b.catalog.tower(&"weather_vane").info)
	card.advance()
	assert_eq(_stat_value(card, "Hits"), "Flyers")
	assert_eq(_stat_value(card, "Line width"), "0.8 tiles")
	card.advance()
	assert_eq(card.title_label.text, "New creature")
	assert_eq(_stat_value(card, "Tower damage"), "8 every 2.0 s")
	card.advance()
	assert_eq(_stat_value(card, "Speed"), "2.00 tiles/s")
	assert_eq(card.info_label.text, b.catalog.enemy(&"dartling").info)
	card.advance()
	assert_eq(_stat_value(card, "Lives lost"), "20")
	assert_eq(_stat_value(card, "Tower damage"), "20 every 5.0 s")


# Info.

## A game on the fixture catalog whose levels hold the `grids`.
func _fixture_game(with_vane: bool = true) -> GameData:
	var game: GameData = GameData.new()
	game.catalog = Hx.catalog() if with_vane else Sx.catalog()
	return game


func test_the_guide_says_how_flight_lines_bend_once_the_catalog_has_a_vane() -> void:
	var content: InfoContent = InfoContent.from_game(_fixture_game())
	assert_true(content.vanes, "the Weather Vane bends flight lines")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, content)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	for paragraph: String in InfoScreen.VANES_TEXT:
		assert_true(texts.has(paragraph), paragraph)
	var real: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.from_game(Bx.game()))) as InfoScreen
	for paragraph: String in InfoScreen.VANES_TEXT:
		assert_true(_texts(real).has(paragraph), "the real data has the Weather Vane from region 14")
	assert_true(InfoContent.from_game(Bx.game()).vanes)
	assert_false(InfoContent.new().vanes, "no content, no paragraph")
	# The fixed text names no tower or creature (contract 2.1).
	for word: String in ["Weather", "Vane", "Whirling", "Kite", "Dropper", "Dartling", "Squallwing"]:
		for paragraph: String in InfoScreen.VANES_TEXT:
			assert_false(paragraph.contains(word), word)


func test_the_flyers_section_keeps_its_own_words_first() -> void:
	var content: InfoContent = InfoContent.from_game(_fixture_game())
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, content)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	var flyers: int = texts.find("Flyers ignore roads and gates, so a gate is never the whole answer. A dotted line shows where they fly.")
	assert_true(flyers >= 0)
	assert_eq(texts.find(InfoScreen.VANES_TEXT[0]), texts.find("Gate breakers go through a closed gate after a delay. Their route is a dashed line with a crack on each gate they will break.") + 1 + (1 if texts.has(InfoScreen.CLIMBERS_TEXT) else 0))


func test_every_new_string_is_plain_text() -> void:
	var b: Battle = _battle()
	var all: PackedStringArray = PackedStringArray()
	for id: StringName in [&"weather_vane", &"kite_post"]:
		var type: TowerType = b.catalog.tower(id)
		for tier: int in [1, 2]:
			for row: PackedStringArray in BattleText.tower_rows(type.stats(tier, -1).numbers(), type.kind, true):
				all.append(row[0])
				all.append(row[1])
		for spec: int in [0, 1]:
			for row: PackedStringArray in BattleText.tower_rows(type.stats(3, spec).numbers(), type.kind, true):
				all.append(row[0])
				all.append(row[1])
			var changes: Array[Dictionary] = BattleText.change_rows(type.stats(2, -1).numbers(), type.stats(3, spec).numbers(), type.kind)
			for change: Dictionary in changes:
				all.append(change["label"])
				all.append(change["before"])
				all.append(change["after"])
	all.append_array(BattleText.status_lines({"hover_ms": 1250}))
	all.append_array(InfoScreen.VANES_TEXT)
	for line: String in all:
		assert_false(line.contains("\u2014") or line.contains("--"), "plain text: %s" % line)
