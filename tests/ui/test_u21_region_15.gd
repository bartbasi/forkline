# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U21: what the screens say for region 15, Blossomvale (docs/ARCHITECTURE.md 15.18, 15.20 to 15.26;
## EXPANSION2 5.2, 6.13, 6.14, 7.2, 7.4). Region 15 is not in data/ yet, so every test runs on the sim's
## fixtures (tests/sim/fixtures/region15_fixtures.gd): the Library and the Fox Den, the Goldnose, the
## Slippet and Grabblepaws, on a map with one road along row 2. The real scene tree checks are in
## tests/ui/real_tree_u21.gd.

const Gx: GDScript = preload("res://tests/sim/fixtures/region15_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

## Every label the new rows use. A tower or creature of regions 1 to 14 never shows one of the first five.
const NEW_LABELS: PackedStringArray = ["Hushed", "Pounce", "Pounces on", "Aims first at", "Slippery", "Goes for"]

## Spots beside the road along row 2 (Rx.ROW_GRID): a Library, a Fox Den and a spot to spare.
const LIB: Vector2i = Vector2i(3, 1)
const FOX: Vector2i = Vector2i(4, 3)
const SPARE: Vector2i = Vector2i(2, 3)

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


## "before -> after" of one change row under `root`, or "<missing label>".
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


func _visible_status(panel: EnemyPanel) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in panel.status_box.get_children():
		if (node as Label).visible:
			out.append((node as Label).text)
	return out


## A fixture battle on the row map with one wave of `enemy`, plenty of gold.
func _battle(enemy: String = "slippet", count: int = 1, damage: bool = true) -> Battle:
	var b: Battle = Gx.battle(Rx.ROW_GRID, [{"groups": [Sx.group(enemy, count, 0, 1000)]}], damage)
	assert_not_null(b)
	b.gold = 100000
	return b


func _built(b: Battle, type: StringName, cell: Vector2i, tier: int = 1, spec: int = 0) -> Vector2i:
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s is built" % type)
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "tier %d" % t)
	return cell


func _numbers(b: Battle, id: StringName, tier: int, spec: int = -1) -> Dictionary:
	return b.catalog.tower(id).stats(tier, spec).numbers()


# The words, as pure functions.

func test_the_library_is_a_support_kind_with_its_own_rows() -> void:
	var b: Battle = _battle()
	var kind: StringName = b.catalog.tower(&"library").kind
	assert_eq(kind, &"hush")
	assert_true(BattleText.SUPPORT_KINDS.has(kind))
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"library", 1), kind, true)
	assert_eq(_value(rows, "Ring"), "2 tiles")
	assert_eq(_value(rows, "Affects"), "Walkers")
	assert_eq(_value(rows, "Hushed"), "Cannot hurt towers")
	assert_eq(_value(rows, "Linger"), "1.0 s")
	assert_eq(rows.size(), 4, "no damage, rate or targeting on a Library: %s" % str(_labels(rows)))
	var roof: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"library", 3, 1), kind, true)
	assert_eq(_value(roof, "Affects"), "Walkers and flyers")
	assert_eq(_value(roof, "Ring"), "3 tiles")
	var archive: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"library", 3, 0), kind, true)
	assert_eq(_value(archive, "Ring"), "3.5 tiles")
	assert_eq(_value(BattleText.tower_rows(_numbers(b, &"library", 4, 0), kind, true), "Linger"), "1.25 s")
	assert_eq(_value(BattleText.tower_rows(_numbers(b, &"library", 6, 0), kind, true), "Linger"), "1.75 s")


func test_the_library_upgrades_change_before_and_after() -> void:
	var b: Battle = _battle()
	var first: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"library", 1), _numbers(b, &"library", 2), &"hush")
	assert_eq(first, [{"label": "Ring", "before": "2 tiles", "after": "2.5 tiles"}] as Array[Dictionary])
	var archive: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"library", 2), _numbers(b, &"library", 3, 0), &"hush")
	assert_eq(archive, [{"label": "Ring", "before": "2.5 tiles", "after": "3.5 tiles"}] as Array[Dictionary])
	var roof: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"library", 2), _numbers(b, &"library", 3, 1), &"hush")
	assert_eq(roof.size(), 2, str(roof))
	assert_eq(roof[0], {"label": "Ring", "before": "2.5 tiles", "after": "3 tiles"})
	assert_eq(roof[1], {"label": "Affects", "before": "Walkers", "after": "Walkers and flyers"})
	assert_true(BattleText.stacks(roof[1]), "the long words stack in a narrow card")
	var high: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"library", 3, 0), _numbers(b, &"library", 4, 0), &"hush")
	assert_eq(high, [{"label": "Linger", "before": "1.0 s", "after": "1.25 s"}] as Array[Dictionary])
	assert_false(BattleText.stacks(high[0]))


func test_the_fox_den_is_an_attacker_with_a_pounce_row() -> void:
	var b: Battle = _battle()
	var type: TowerType = b.catalog.tower(&"fox_den")
	assert_eq(type.kind, &"attack")
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"fox_den", 1), type.kind, true)
	assert_eq(_value(rows, "Damage"), "8")
	assert_eq(_value(rows, "Rate"), "1.0/s")
	assert_eq(_value(rows, "Range"), "2.5 tiles")
	assert_eq(_value(rows, "Hits"), "Walkers")
	assert_eq(_value(rows, "Pounce"), "3 times damage")
	assert_eq(_value(rows, "Pounces on"), "Slowed, held, hovering or frightened")
	assert_eq(_value(rows, "Aims first at"), "The same creatures")
	var leaping: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"fox_den", 3, 1), type.kind, true)
	assert_eq(_value(leaping, "Hits"), "Walkers and flyers")
	assert_eq(_value(leaping, "Damage"), "12")


func test_the_fox_den_upgrades_change_before_and_after() -> void:
	var b: Battle = _battle()
	var silver: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"fox_den", 2), _numbers(b, &"fox_den", 3, 0), &"attack")
	var by_label: Dictionary = {}
	for change: Dictionary in silver:
		by_label[change["label"]] = change
	assert_eq(by_label["Damage"], {"label": "Damage", "before": "11", "after": "20"})
	assert_false(by_label.has("Pounce"), "the multiplier never changes with a tier: %s" % str(silver))
	var leaping: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"fox_den", 2), _numbers(b, &"fox_den", 3, 1), &"attack")
	var leaps: Dictionary = {}
	for change: Dictionary in leaping:
		leaps[change["label"]] = change
	assert_eq(leaps["Hits"], {"label": "Hits", "before": "Walkers", "after": "Both"})
	# A tower that did pounce harder would say so.
	var harder: Array[Dictionary] = BattleText.change_rows({"pounce_pct": 300}, {"pounce_pct": 400}, &"attack")
	assert_true(harder.has({"label": "Pounce", "before": "3 times", "after": "4 times"}), str(harder))


func test_a_slippery_creature_says_what_slips_off_it() -> void:
	var b: Battle = _battle()
	var slippet: EnemyType = b.catalog.enemy(&"slippet")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(slippet, slippet.health, 0, true)
	assert_eq(_value(rows, "Slippery"), "Splash, pulses, lines, jumps, stings and thorns slide off it")
	assert_eq(rows.size(), 1, "the Slippet bites nothing: %s" % str(_labels(rows)))
	var plain: Array[PackedStringArray] = BattleText.creature_rows(slippet, slippet.health, 0, false)
	assert_eq(_value(plain, "Slippery"), "Splash, pulses, lines, jumps, stings and thorns slide off it", "also on a level with no tower damage")


func test_a_costly_biter_says_which_tower_it_goes_for() -> void:
	var b: Battle = _battle()
	var nose: EnemyType = b.catalog.enemy(&"goldnose")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(nose, nose.health, 0, true)
	assert_eq(_value(rows, "Tower damage"), "10 every 2.0 s")
	assert_eq(_value(rows, "Tower reach"), "2 tiles")
	assert_eq(_value(rows, "Goes for"), "The most costly tower in reach")
	assert_eq(_labels(rows), PackedStringArray(["Tower damage", "Tower reach", "Goes for"]), "in that order")
	assert_eq(BattleText.creature_rows(nose, nose.health, 0, false).size(), 0, "a level without tower damage hides what it does to towers")
	var boss: EnemyType = b.catalog.enemy(&"grabblepaws")
	var both: Array[PackedStringArray] = BattleText.creature_rows(boss, boss.health, 0, true)
	assert_eq(_value(both, "Tower damage"), "30 every 3.0 s")
	assert_eq(_value(both, "Tower reach"), "2.5 tiles")
	assert_eq(_value(both, "Goes for"), "The most costly tower in reach")
	assert_true(both.size() == 4 and _labels(both).has("Slippery"), "slippery and costly together: %s" % str(_labels(both)))


func test_a_nearest_picker_says_nothing_about_its_pick() -> void:
	var b: Battle = Rx.battle(Rx.ROW_GRID, [{"groups": [Sx.group("gnawler", 1)]}], true)
	assert_not_null(b)
	var gnawler: EnemyType = b.catalog.enemy(&"gnawler")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(gnawler, gnawler.health, 0, true)
	assert_false(_labels(rows).has("Goes for"), "the Gnawler bites the nearest, as ever: %s" % str(_labels(rows)))


func test_a_hushed_creature_says_so_with_the_time_left() -> void:
	assert_eq(BattleText.status_lines({"hushed_ms": 1000}), PackedStringArray(["Hushed: 1.0 s left. It cannot hurt towers."]))
	assert_eq(BattleText.status_lines({"hushed_ms": 450}), PackedStringArray(["Hushed: 0.45 s left. It cannot hurt towers."]))
	assert_eq(BattleText.status_lines({"hushed_ms": 50}), PackedStringArray(["Hushed: 0.05 s left. It cannot hurt towers."]))
	assert_eq(BattleText.status_lines({"hushed_ms": 0}).size(), 0)
	assert_eq(BattleText.status_lines({}).size(), 0, "a creature of regions 1 to 14 says nothing")
	var both: PackedStringArray = BattleText.status_lines({"held_ms": 1000, "hushed_ms": 1000})
	assert_eq(both, PackedStringArray(["Held: 1.0 s left", "Hushed: 1.0 s left. It cannot hurt towers."]), "a hush is not a hold: both show")


func test_towers_and_creatures_of_regions_1_to_14_show_no_new_row() -> void:
	var b: Battle = Bx.all_towers_battle(&"r1_l1")
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		if id in [&"library", &"fox_den"]:
			continue # The real Library and Fox Den show their own rows, tested above.
		for row: PackedStringArray in BattleText.tower_rows(type.stats(1, -1).numbers(), type.kind, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
	for id: StringName in b.catalog.enemy_ids():
		if id in [&"goldnose", &"slippet", &"grabblepaws"]:
			continue # The real Goldnose, Slippet and Grabblepaws show their own rows, tested above.
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, enemy.steal, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
	assert_eq(BattleText.status_lines({"slow_pct": 0}).size(), 0)


# The panels.

func test_the_build_card_shows_the_library_and_the_fox_den() -> void:
	var b: Battle = _battle()
	var panel: BuildPanel = _build_panel(b)
	var rings: Array = []
	panel.range_changed.connect(func(cell: Vector2i, reach: int, boost: bool) -> void: rings.append([cell, reach, boost]))
	panel.show_spot(LIB)
	panel.select_tower(&"library")
	assert_eq(_stat_value(panel, "Ring"), "2 tiles")
	assert_eq(_stat_value(panel, "Hushed"), "Cannot hurt towers")
	assert_eq(_stat_value(panel, "Linger"), "1.0 s")
	var names: PackedStringArray = _texts(panel)
	assert_false(names.has("Damage") or names.has("Rate") or names.has("Hits"), "a Library deals no damage")
	assert_eq(rings.back()[1], 200, "the range ring is the hush's ring")
	assert_false(bool(rings.back()[2]), "and it is not a boost ring")
	panel.select_tower(&"fox_den")
	assert_eq(_stat_value(panel, "Pounce"), "3 times damage")
	assert_eq(_stat_value(panel, "Damage"), "8")
	assert_eq(rings.back()[1], 250)


func test_the_library_panel_has_no_targeting_and_the_fox_den_has() -> void:
	var b: Battle = _battle()
	var library: Vector2i = _built(b, &"library", LIB)
	var fox: Vector2i = _built(b, &"fox_den", FOX)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(library)
	assert_true(panel.aim_buttons.is_empty(), "a Library does not aim")
	assert_eq(_stat_value(panel, "Ring"), "2 tiles")
	panel.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	panel.show_tower(fox)
	assert_eq(panel.aim_buttons.size(), 3, "a Fox Den aims at the first, last or strongest")
	assert_eq(_stat_value(panel, "Pounce"), "3 times damage")


func test_the_library_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"library", LIB, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Ring"), "2.5 tiles")
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Ring"), "2.5 tiles -> 3.5 tiles", "the Archive reaches furthest")
	assert_eq(_change(panel.path_cards[0], "Affects"), "<missing Affects>")
	assert_eq(_change(panel.path_cards[1], "Ring"), "2.5 tiles -> 3 tiles")
	assert_eq(_change(panel.path_cards[1], "Affects"), "Walkers -> Walkers and flyers", "the Rooftop Library hushes flyers too")
	panel.pick_path(0)
	panel.confirm_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 3 of 6: Archive")
	assert_eq(_change(panel, "Linger"), "1.0 s -> 1.25 s", "tier 4 on the same path")


func test_the_fox_den_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"fox_den", FOX, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_change(panel.path_cards[0], "Damage"), "11 -> 20")
	assert_eq(_change(panel.path_cards[1], "Hits"), "Walkers -> Both")
	assert_eq(_change(panel.path_cards[0], "Pounce"), "<missing Pounce>", "an unchanged number is not listed")


## Steps the battle until `enemy` is hushed, or gives up.
func _until_hushed(b: Battle, enemy: EnemyState) -> bool:
	for i: int in 800:
		b.step()
		if enemy.hush_ticks > 0:
			return true
	return false


func test_a_hushed_creature_shows_its_time_and_a_free_one_does_not() -> void:
	var b: Battle = _battle("slippet")
	_built(b, &"library", LIB)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var walker: EnemyState = b.enemies[0]
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(walker.id)
	assert_eq(_visible_status(panel).size(), 0, "not hushed yet: %s" % str(_visible_status(panel)))
	assert_true(_until_hushed(b, walker), "the walker reached the ring")
	panel.refresh()
	assert_eq(_visible_status(panel), PackedStringArray(["Hushed: 1.0 s left. It cannot hurt towers."]))
	var out: int = 0
	while walker.hush_ticks > 0 and out < 2000:
		b.step()
		out += 1
		if walker.hush_ticks == 10:
			panel.refresh()
			assert_eq(_visible_status(panel), PackedStringArray(["Hushed: 0.5 s left. It cannot hurt towers."]), "the time counts down once it is out of the ring")
	panel.refresh()
	assert_eq(_visible_status(panel).size(), 0, "the hush has run out")


func test_the_creature_panels_of_region_15() -> void:
	var b: Battle = _battle("goldnose", 1, true)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "10 every 2.0 s")
	assert_eq(_stat_value(panel, "Tower reach"), "2 tiles")
	assert_eq(_stat_value(panel, "Goes for"), "The most costly tower in reach")
	assert_eq(panel.move_label.text, "Walks")
	var slip: Battle = _battle("slippet")
	slip.start_next_wave()
	Sx.steps(slip, 3)
	var slip_panel: EnemyPanel = _enemy_panel(slip)
	slip_panel.show_enemy(slip.enemies[0].id)
	assert_eq(_stat_value(slip_panel, "Slippery"), "Splash, pulses, lines, jumps, stings and thorns slide off it")
	var boss: Battle = _battle("grabblepaws", 1, true)
	boss.start_next_wave()
	Sx.steps(boss, 3)
	var boss_panel: EnemyPanel = _enemy_panel(boss)
	boss_panel.show_enemy(boss.enemies[0].id)
	assert_eq(_stat_value(boss_panel, "Tower damage"), "30 every 3.0 s")
	assert_eq(_stat_value(boss_panel, "Goes for"), "The most costly tower in reach")
	assert_eq(_stat_value(boss_panel, "Slippery").left(6), "Splash")
	assert_eq(boss_panel.lives_row.value_label.text, "20")


func test_the_first_sight_cards_carry_the_new_rows() -> void:
	var b: Battle = _battle("goldnose", 1, true)
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"library"},
		{"kind": &"tower", "id": &"fox_den"},
		{"kind": &"enemy", "id": &"goldnose", "wave": 0},
		{"kind": &"enemy", "id": &"slippet", "wave": 0},
		{"kind": &"enemy", "id": &"grabblepaws", "wave": 0},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Hushed"), "Cannot hurt towers")
	assert_eq(card.info_label.text, b.catalog.tower(&"library").info)
	card.advance()
	assert_eq(_stat_value(card, "Pounce"), "3 times damage")
	assert_eq(card.info_label.text, b.catalog.tower(&"fox_den").info)
	card.advance()
	assert_eq(card.title_label.text, "New creature")
	assert_eq(_stat_value(card, "Goes for"), "The most costly tower in reach")
	assert_eq(card.info_label.text, b.catalog.enemy(&"goldnose").info)
	card.advance()
	assert_true(_stat_value(card, "Slippery").begins_with("Splash, pulses"))
	assert_eq(card.info_label.text, b.catalog.enemy(&"slippet").info)
	card.advance()
	assert_eq(_stat_value(card, "Lives lost"), "20")
	assert_eq(_stat_value(card, "Goes for"), "The most costly tower in reach")
	assert_true(_stat_value(card, "Slippery").begins_with("Splash, pulses"))


# Info.

func _fixture_game(with_region_15: bool = true) -> GameData:
	var game: GameData = GameData.new()
	game.catalog = Gx.catalog() if with_region_15 else Sx.catalog()
	return game


func test_the_guide_says_what_a_hush_and_a_slip_are_once_the_catalog_has_them() -> void:
	var content: InfoContent = InfoContent.from_game(_fixture_game())
	assert_true(content.hushes, "the Library hushes")
	assert_true(content.slippery, "the Slippet is slippery")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, content)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	assert_true(texts.has(InfoScreen.HUSH_TEXT), "the hush paragraph")
	assert_true(texts.has(InfoScreen.SLIPPERY_TEXT), "the slippery paragraph")
	var last: int = texts.find("The first time a new one is in the next wave, a card tells you about it. Tap any creature to see its real numbers.")
	assert_true(last >= 0 and texts.find(InfoScreen.HUSH_TEXT) == last + 1 and texts.find(InfoScreen.SLIPPERY_TEXT) == last + 2, "after the Creatures page's own words, hush first")
	var real: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.from_game(Bx.game()))) as InfoScreen
	assert_true(_texts(real).has(InfoScreen.HUSH_TEXT), "the real data has the Library from region 15")
	assert_true(_texts(real).has(InfoScreen.SLIPPERY_TEXT), "the real data has the Slippet from region 15")
	var plain: InfoContent = InfoContent.from_game(Bx.game())
	assert_true(plain.hushes and plain.slippery)
	assert_false(InfoContent.new().hushes or InfoContent.new().slippery, "no content, no paragraph")
	# The fixed text names no tower or creature (contract 2.1).
	for word: String in ["Library", "Libraries", "Fox", "Slippet", "Grabblepaws", "Goldnose", "Rooftop", "Archive"]:
		assert_false(InfoScreen.HUSH_TEXT.contains(word), word)
		assert_false(InfoScreen.SLIPPERY_TEXT.contains(word), word)


func test_every_new_string_is_plain_text() -> void:
	var b: Battle = _battle()
	var all: PackedStringArray = PackedStringArray()
	for id: StringName in [&"library", &"fox_den"]:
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
	for id: StringName in [&"goldnose", &"slippet", &"grabblepaws"]:
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, 0, true):
			all.append(row[0])
			all.append(row[1])
	all.append_array(BattleText.status_lines({"hushed_ms": 1250}))
	all.append(InfoScreen.HUSH_TEXT)
	all.append(InfoScreen.SLIPPERY_TEXT)
	for line: String in all:
		assert_false(line.contains("—") or line.contains("--"), "plain text: %s" % line)
