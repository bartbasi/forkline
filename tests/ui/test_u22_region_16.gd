# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U22: what the screens say for region 16, Dawnreach (docs/ARCHITECTURE.md 15.18, 15.20 to 15.26;
## EXPANSION2 6.15, 6.16, 7.2, 7.3). Most tests run on the sim's fixtures
## (tests/sim/fixtures/region16_fixtures.gd): the Rooster Coop and the Treehouse, the Fluffle and
## Old Midnight, on a map with one road along row 2. The real scene tree checks are in
## tests/ui/real_tree_u22.gd.

const Gx: GDScript = preload("res://tests/sim/fixtures/region16_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

## Every label the new rows use. A tower or creature of regions 1 to 15 never shows one of them.
const NEW_LABELS: PackedStringArray = [
	"Sends home", "Crows every", "Sent at once", "Never", "Gold for it", "Grows by", "Most growth", "Growth now", "Grows when",
	"Fluffs", "Vanishes", "Calls",
]

## Spots beside the road along row 2 (Rx.ROW_GRID): a Rooster Coop, a Treehouse and a spot to spare.
const COOP: Vector2i = Vector2i(3, 1)
const TREE: Vector2i = Vector2i(4, 3)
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


func _stat_label(panel: Node, label: String) -> Label:
	for node: Node in panel.find_children("*", "StatRow", true, false):
		var row: StatRow = node as StatRow
		if row.name_label.text == label and row.value_label != null:
			return row.value_label
	return null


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
func _battle(enemy: String = "fluffle", count: int = 1, damage: bool = true) -> Battle:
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

func test_the_rooster_coop_is_a_support_kind_with_its_own_rows() -> void:
	var b: Battle = _battle()
	var kind: StringName = b.catalog.tower(&"rooster_coop").kind
	assert_eq(kind, &"crow")
	assert_true(BattleText.SUPPORT_KINDS.has(kind))
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"rooster_coop", 1), kind, true)
	assert_eq(_value(rows, "Sends home"), "The walker with the most health in its ring")
	assert_eq(_value(rows, "Crows every"), "20.0 s")
	assert_eq(_value(rows, "Ring"), "2 tiles")
	assert_eq(_value(rows, "Sent at once"), "1")
	assert_eq(_value(rows, "Never"), "A boss or a flyer")
	assert_eq(_value(rows, "Gold for it"), "None")
	for label: String in ["Damage", "Rate", "Hits", "Range"]:
		assert_eq(_value(rows, label), "<missing %s>" % label, "a coop deals no damage: %s" % label)
	var loud: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"rooster_coop", 3, 0), kind, true)
	assert_eq(_value(loud, "Crows every"), "10.0 s")
	assert_eq(_value(loud, "Ring"), "2.5 tiles")
	var chorus: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"rooster_coop", 3, 1), kind, true)
	assert_eq(_value(chorus, "Sent at once"), "2")
	assert_eq(_value(chorus, "Ring"), "3 tiles")
	var top: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"rooster_coop", 6, 1), kind, true)
	assert_eq(_value(top, "Sent at once"), "3")
	assert_eq(_value(top, "Crows every"), "8.55 s")
	for label: String in ["Sends home", "Never"]:
		assert_true(BattleText.FULL_WIDTH_ROWS.has(label), "%s runs under the grid" % label)


func test_the_rooster_coop_upgrades_change_before_and_after() -> void:
	var b: Battle = _battle()
	var first: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"rooster_coop", 1), _numbers(b, &"rooster_coop", 2), &"crow")
	assert_eq(first.size(), 2, str(first))
	assert_eq(first[0], {"label": "Crows every", "before": "20.0 s", "after": "15.0 s"})
	assert_eq(first[1], {"label": "Ring", "before": "2 tiles", "after": "2.5 tiles"})
	var loud: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"rooster_coop", 2), _numbers(b, &"rooster_coop", 3, 0), &"crow")
	assert_eq(loud, [{"label": "Crows every", "before": "15.0 s", "after": "10.0 s"}] as Array[Dictionary])
	assert_true(BattleText.stacks(loud[0]), "the long numbers stack in a narrow card")
	var chorus: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"rooster_coop", 2), _numbers(b, &"rooster_coop", 3, 1), &"crow")
	assert_eq(chorus.size(), 2, str(chorus))
	assert_eq(chorus[0], {"label": "Ring", "before": "2.5 tiles", "after": "3 tiles"})
	assert_eq(chorus[1], {"label": "Sent at once", "before": "1", "after": "2"})
	var top: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"rooster_coop", 5, 1), _numbers(b, &"rooster_coop", 6, 1), &"crow")
	assert_true(top.has({"label": "Sent at once", "before": "2", "after": "3"}), str(top))


func test_the_treehouse_shows_its_growth_rows() -> void:
	var b: Battle = _battle()
	var type: TowerType = b.catalog.tower(&"treehouse")
	assert_eq(type.kind, &"attack")
	var rows: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"treehouse", 1), type.kind, true)
	assert_eq(_value(rows, "Damage"), "16")
	assert_eq(_value(rows, "Rate"), "0.7/s")
	assert_eq(_value(rows, "Hits"), "Walkers and flyers")
	assert_eq(_value(rows, "Grows by"), "10% a wave")
	assert_eq(_value(rows, "Most growth"), "50%")
	assert_eq(_value(rows, "Grows when"), "<missing Grows when>", "no word about health on a level with no tower damage")
	var hurt: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"treehouse", 1), type.kind, true, true)
	assert_eq(_value(hurt, "Grows when"), "It is at full health as a wave ends")
	assert_true(BattleText.FULL_WIDTH_ROWS.has("Grows when"))
	var oak: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"treehouse", 3, 0), type.kind, true)
	assert_eq(_value(oak, "Most growth"), "100%")
	assert_eq(_value(oak, "Damage"), "38", "the damage row stays the tier's own number")
	var storm: Array[PackedStringArray] = BattleText.tower_rows(_numbers(b, &"treehouse", 3, 1), type.kind, true)
	assert_eq(_value(storm, "Rate"), "2.0/s")
	assert_eq(_value(storm, "Most growth"), "50%")


func test_the_treehouse_upgrades_change_before_and_after() -> void:
	var b: Battle = _battle()
	var first: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"treehouse", 1), _numbers(b, &"treehouse", 2), &"attack")
	var by_label: Dictionary = {}
	for change: Dictionary in first:
		by_label[change["label"]] = change
	assert_eq(by_label["Damage"], {"label": "Damage", "before": "16", "after": "26"})
	assert_false(by_label.has("Grows by") or by_label.has("Most growth"), "an unchanged number is not listed: %s" % str(first))
	var oak: Array[Dictionary] = BattleText.change_rows(_numbers(b, &"treehouse", 2), _numbers(b, &"treehouse", 3, 0), &"attack")
	var oaks: Dictionary = {}
	for change: Dictionary in oak:
		oaks[change["label"]] = change
	assert_eq(oaks["Most growth"], {"label": "Most growth", "before": "50%", "after": "100%"})
	assert_eq(oaks["Damage"], {"label": "Damage", "before": "26", "after": "38"})


func test_a_creature_that_fluffs_says_how() -> void:
	var b: Battle = _battle()
	var fluffle: EnemyType = b.catalog.enemy(&"fluffle")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(fluffle, fluffle.health, 0, true)
	assert_eq(_value(rows, "Fluffs"), "Back to full health after 3.0 s with no damage")
	assert_eq(rows.size(), 1, "the Fluffle bites nothing: %s" % str(_labels(rows)))
	assert_eq(BattleText.creature_rows(fluffle, fluffle.health, 0, false).size(), 1, "also on a level with no tower damage")


func test_old_midnight_says_what_it_does() -> void:
	var b: Battle = _battle("old_midnight")
	var boss: EnemyType = b.catalog.enemy(&"old_midnight")
	var rows: Array[PackedStringArray] = BattleText.creature_rows(boss, boss.health, 0, true, b.catalog)
	assert_eq(_labels(rows), PackedStringArray(["Tower damage", "Tower reach", "Vanishes", "Calls"]), "in that order")
	assert_eq(_value(rows, "Tower damage"), "25 every 6.0 s")
	assert_eq(_value(rows, "Tower reach"), "2 tiles")
	assert_eq(_value(rows, "Vanishes"), "In night for 2.0 s every 10.0 s, out of reach")
	assert_eq(_value(rows, "Calls"), "Fluffle, 2 every 8.0 s")
	var plain: Array[PackedStringArray] = BattleText.creature_rows(boss, boss.health, 0, false, b.catalog)
	assert_eq(_labels(plain), PackedStringArray(["Vanishes", "Calls"]), "a level with no tower damage hides the stomp only")
	var no_names: Array[PackedStringArray] = BattleText.creature_rows(boss, boss.health, 0, false)
	assert_eq(_labels(no_names), PackedStringArray(["Vanishes"]), "without a catalog it cannot name what it calls")


func test_a_digger_that_is_not_old_midnight_reads_as_ever() -> void:
	var b: Battle = _battle()
	var digger: EnemyType = b.catalog.enemy(&"test_digger")
	assert_eq(BattleText.creature_rows(digger, digger.health, 0, true, b.catalog).size(), 0)


func test_status_lines_for_fluffing_and_night() -> void:
	assert_eq(BattleText.status_lines({}, {"fluff_ms": 1500}), PackedStringArray(["Fluffing back to full health in 1.5 s if left alone"]))
	assert_eq(BattleText.status_lines({}, {"fluff_ms": 50}), PackedStringArray(["Fluffing back to full health in 0.05 s if left alone"]))
	assert_eq(BattleText.status_lines({}, {"fluff_ms": 0}).size(), 0)
	assert_eq(BattleText.status_lines({}, {}).size(), 0, "a creature of regions 1 to 15 says nothing")
	var night: PackedStringArray = BattleText.status_lines({"out_of_reach": true}, {"dig_ms": 1500, "night": true})
	assert_eq(night, PackedStringArray(["Wrapped in night: out of reach for 1.5 s"]))
	var dug: PackedStringArray = BattleText.status_lines({"out_of_reach": true}, {"dig_ms": 1500, "night": false})
	assert_eq(dug, PackedStringArray(["Dug under: out of reach for 1.5 s"]), "a digger still says it dug under")


func test_towers_and_creatures_of_regions_1_to_15_show_no_new_row() -> void:
	var b: Battle = Bx.all_towers_battle(&"r1_l1")
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		if id in [&"rooster_coop", &"treehouse"]:
			continue # The real Rooster Coop and Treehouse show their own rows, tested above.
		for damage: bool in [false, true]:
			for row: PackedStringArray in BattleText.tower_rows(type.stats(1, -1).numbers(), type.kind, true, damage):
				assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
	for id: StringName in b.catalog.enemy_ids():
		if id in [&"fluffle", &"old_midnight"]:
			continue # The real Fluffle and Old Midnight show their own rows, tested above.
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, enemy.steal, true, b.catalog):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])


# The panels.

func test_the_build_card_shows_the_coop_and_the_treehouse() -> void:
	var b: Battle = _battle()
	var panel: BuildPanel = _build_panel(b)
	var rings: Array = []
	panel.range_changed.connect(func(cell: Vector2i, reach: int, boost: bool) -> void: rings.append([cell, reach, boost]))
	panel.show_spot(COOP)
	panel.select_tower(&"rooster_coop")
	assert_eq(_stat_value(panel, "Crows every"), "20.0 s")
	assert_eq(_stat_value(panel, "Sends home"), "The walker with the most health in its ring")
	assert_eq(_stat_value(panel, "Never"), "A boss or a flyer")
	var names: PackedStringArray = _texts(panel)
	assert_false(names.has("Damage") or names.has("Rate") or names.has("Hits"), "a coop deals no damage")
	assert_eq(rings.back()[1], 200, "the range ring is the coop's ring")
	assert_false(bool(rings.back()[2]), "and it is not a boost ring")
	panel.select_tower(&"treehouse")
	assert_eq(_stat_value(panel, "Grows by"), "10% a wave")
	assert_eq(_stat_value(panel, "Most growth"), "50%")
	assert_eq(_stat_value(panel, "Grows when"), "It is at full health as a wave ends")
	assert_eq(_stat_value(panel, "Growth now"), "<missing Growth now>", "nothing is built yet")
	assert_eq(rings.back()[1], 300)
	var plain: Battle = _battle("fluffle", 1, false)
	var plain_panel: BuildPanel = _build_panel(plain)
	plain_panel.show_spot(TREE)
	plain_panel.select_tower(&"treehouse")
	assert_eq(_stat_value(plain_panel, "Grows by"), "10% a wave")
	assert_eq(_stat_value(plain_panel, "Grows when"), "<missing Grows when>", "it grows after every wave on a level with no tower damage")


func test_the_coop_panel_has_no_targeting_and_the_treehouse_has() -> void:
	var b: Battle = _battle()
	var coop: Vector2i = _built(b, &"rooster_coop", COOP)
	var tree: Vector2i = _built(b, &"treehouse", TREE)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(coop)
	assert_true(panel.aim_buttons.is_empty(), "a coop does not aim")
	assert_eq(_stat_value(panel, "Crows every"), "20.0 s")
	panel.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	panel.show_tower(tree)
	assert_eq(panel.aim_buttons.size(), 3, "a Treehouse aims at the first, last or strongest")
	assert_eq(_stat_value(panel, "Growth now"), "0%")


func test_the_coop_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"rooster_coop", COOP, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Crows every"), "15.0 s")
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Crows every"), "15.0 s -> 10.0 s", "the Loud Rooster crows twice as often")
	assert_eq(_change(panel.path_cards[0], "Sent at once"), "<missing Sent at once>")
	assert_eq(_change(panel.path_cards[1], "Sent at once"), "1 -> 2", "the Dawn Chorus sends two")
	assert_eq(_change(panel.path_cards[1], "Ring"), "2.5 tiles -> 3 tiles")
	panel.pick_path(1)
	panel.confirm_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 3 of 6: Dawn Chorus")
	assert_eq(_change(panel, "Crows every"), "15.0 s -> 12.0 s", "tier 4 on the same path")


func test_the_treehouse_paths_show_before_and_after() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"treehouse", TREE, 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_change(panel.path_cards[0], "Most growth"), "50% -> 100%", "the Mighty Oak grows twice as far")
	assert_eq(_change(panel.path_cards[1], "Most growth"), "<missing Most growth>")
	assert_eq(_change(panel.path_cards[1], "Rate"), "0.7 -> 2.0", "the Acorn Storm throws three times as often")


func test_the_growth_now_row_is_written_in_place() -> void:
	var b: Battle = _battle()
	var cell: Vector2i = _built(b, &"treehouse", TREE)
	var tower: TowerState = b.tower_at(cell)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	var label: Label = panel.growth_label
	assert_not_null(label)
	assert_eq(label.text, "0%")
	var column_child: Node = panel.column.get_child(1)
	tower.growth = 30
	panel.refresh()
	assert_eq(panel.growth_label, label, "the same label: the panel was not rebuilt under a finger")
	assert_eq(panel.column.get_child(1), column_child)
	assert_eq(label.text, "30%")
	assert_eq(_stat_value(panel, "Most growth"), "50%")
	tower.growth = 50
	panel.refresh()
	assert_eq(label.text, "50%")
	assert_eq(_stat_value(panel, "Damage"), "16", "the damage row stays the tier's own number")
	# An upgrade keeps the growth and rebuilds the panel once.
	panel.upgrade()
	assert_eq(_stat_value(panel, "Growth now"), "50%", "an upgrade keeps the growth")
	assert_eq(_stat_value(panel, "Damage"), "26")
	# A knock out sends it back to 0.
	tower.growth = 0
	panel.refresh()
	assert_eq(_stat_value(panel, "Growth now"), "0%")


func test_a_grown_treehouse_shows_its_growth_from_the_sim() -> void:
	var b: Battle = Gx.battle(Rx.ROW_GRID, [{"groups": [Sx.group("scamp", 1, 0, 1000)]}, {"groups": [Sx.group("scamp", 1, 0, 1000)]}], true)
	b.gold = 100000
	var cell: Vector2i = _built(b, &"treehouse", COOP)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Growth now"), "0%")
	assert_eq(b.start_next_wave(), Battle.DONE)
	var steps: int = 0
	while b.phase != Battle.Phase.BUILD and steps < 6000:
		b.step()
		steps += 1
	assert_eq(b.phase, Battle.Phase.BUILD, "the wave ended")
	panel.refresh()
	assert_eq(b.tower_numbers(cell)["growth"], 10, "a wave cleared at full health grows it")
	assert_eq(_stat_value(panel, "Growth now"), "10%")


func test_a_fluffing_creature_shows_the_count() -> void:
	var b: Battle = _battle("fluffle")
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var walker: EnemyState = b.enemies[0]
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(walker.id)
	assert_eq(_stat_value(panel, "Fluffs"), "Back to full health after 3.0 s with no damage")
	assert_eq(_visible_status(panel).size(), 0, "at full health it has nothing to undo")
	walker.health = 40
	walker.calm_ticks = 20
	panel.refresh()
	assert_eq(_visible_status(panel), PackedStringArray(["Fluffing back to full health in 2.0 s if left alone"]), "40 ticks of 60 are left")
	walker.calm_ticks = 0
	panel.refresh()
	assert_eq(_visible_status(panel), PackedStringArray(["Fluffing back to full health in 3.0 s if left alone"]), "a hit starts the count again")
	walker.health = walker.max_health
	panel.refresh()
	assert_eq(_visible_status(panel).size(), 0, "whole again: no line")


func test_the_old_midnight_panel_and_its_night() -> void:
	var b: Battle = _battle("old_midnight")
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 3)
	var boss: EnemyState = b.enemies[0]
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(boss.id)
	assert_eq(_stat_value(panel, "Tower damage"), "25 every 6.0 s")
	assert_eq(_stat_value(panel, "Vanishes"), "In night for 2.0 s every 10.0 s, out of reach")
	assert_eq(_stat_value(panel, "Calls"), "Fluffle, 2 every 8.0 s")
	assert_eq(panel.lives_row.value_label.text, "20")
	assert_eq(_visible_status(panel).size(), 0)
	var wrapped: bool = false
	for i: int in 400:
		b.step()
		if boss.out_of_reach:
			wrapped = true
			break
	assert_true(wrapped, "it wraps itself in night")
	panel.refresh()
	var lines: PackedStringArray = _visible_status(panel)
	assert_eq(lines.size(), 1, str(lines))
	assert_true(lines[0].begins_with("Wrapped in night: out of reach for "), lines[0])


func test_the_first_sight_cards_carry_the_new_rows() -> void:
	var b: Battle = _battle("fluffle")
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"rooster_coop"},
		{"kind": &"tower", "id": &"treehouse"},
		{"kind": &"enemy", "id": &"fluffle", "wave": 0},
		{"kind": &"enemy", "id": &"old_midnight", "wave": 0},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Sends home"), "The walker with the most health in its ring")
	assert_eq(_stat_value(card, "Crows every"), "20.0 s")
	assert_eq(card.info_label.text, b.catalog.tower(&"rooster_coop").info)
	card.advance()
	assert_eq(_stat_value(card, "Grows by"), "10% a wave")
	assert_eq(_stat_value(card, "Grows when"), "It is at full health as a wave ends")
	assert_eq(card.info_label.text, b.catalog.tower(&"treehouse").info)
	card.advance()
	assert_eq(card.title_label.text, "New creature")
	assert_eq(_stat_value(card, "Fluffs"), "Back to full health after 3.0 s with no damage")
	assert_eq(card.info_label.text, b.catalog.enemy(&"fluffle").info)
	card.advance()
	assert_eq(_stat_value(card, "Lives lost"), "20")
	assert_eq(_stat_value(card, "Tower damage"), "25 every 6.0 s")
	assert_eq(_stat_value(card, "Vanishes"), "In night for 2.0 s every 10.0 s, out of reach")
	assert_eq(_stat_value(card, "Calls"), "Fluffle, 2 every 8.0 s")
	assert_eq(card.info_label.text, b.catalog.enemy(&"old_midnight").info)


# Info.

func _fixture_game(with_region_16: bool = true) -> GameData:
	var game: GameData = GameData.new()
	game.catalog = Gx.catalog() if with_region_16 else Sx.catalog()
	return game


func test_the_guide_says_what_sending_home_and_fluffing_are_once_the_catalog_has_them() -> void:
	var content: InfoContent = InfoContent.from_game(_fixture_game())
	assert_true(content.crows, "the Rooster Coop sends home")
	assert_true(content.fluffs, "the Fluffle fluffs")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, content)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	assert_true(texts.has(InfoScreen.SENT_HOME_TEXT), "the sent home paragraph")
	assert_true(texts.has(InfoScreen.FLUFF_TEXT), "the fluff paragraph")
	var last: int = texts.find("The first time a new one is in the next wave, a card tells you about it. Tap any creature to see its real numbers.")
	assert_true(last >= 0 and texts.find(InfoScreen.SENT_HOME_TEXT) > last and texts.find(InfoScreen.FLUFF_TEXT) == texts.find(InfoScreen.SENT_HOME_TEXT) + 1, "after the Creatures page's own words, sending home first")
	var real: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.from_game(Bx.game()))) as InfoScreen
	assert_true(_texts(real).has(InfoScreen.SENT_HOME_TEXT), "the real data has the Rooster Coop from region 16")
	assert_true(_texts(real).has(InfoScreen.FLUFF_TEXT), "the real data has the Fluffle from region 16")
	var plain: InfoContent = InfoContent.from_game(Bx.game())
	assert_true(plain.crows and plain.fluffs)
	assert_false(InfoContent.new().crows or InfoContent.new().fluffs, "no content, no paragraph")
	# The fixed text names no tower or creature (contract 2.1).
	for word: String in ["Rooster", "Coop", "Treehouse", "Fluffle", "Midnight", "Loud", "Chorus"]:
		assert_false(InfoScreen.SENT_HOME_TEXT.contains(word), word)
		assert_false(InfoScreen.FLUFF_TEXT.contains(word), word)


func test_every_new_string_is_plain_text() -> void:
	var b: Battle = _battle()
	var all: PackedStringArray = PackedStringArray()
	for id: StringName in [&"rooster_coop", &"treehouse"]:
		var type: TowerType = b.catalog.tower(id)
		for tier: int in [1, 2]:
			for damage: bool in [false, true]:
				for row: PackedStringArray in BattleText.tower_rows(type.stats(tier, -1).numbers(), type.kind, true, damage):
					all.append(row[0])
					all.append(row[1])
		for spec: int in [0, 1]:
			for row: PackedStringArray in BattleText.tower_rows(type.stats(3, spec).numbers(), type.kind, true, true):
				all.append(row[0])
				all.append(row[1])
			var changes: Array[Dictionary] = BattleText.change_rows(type.stats(2, -1).numbers(), type.stats(3, spec).numbers(), type.kind)
			for change: Dictionary in changes:
				all.append(change["label"])
				all.append(change["before"])
				all.append(change["after"])
	for id: StringName in [&"fluffle", &"old_midnight"]:
		var enemy: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(enemy, enemy.health, 0, true, b.catalog):
			all.append(row[0])
			all.append(row[1])
	all.append_array(BattleText.status_lines({"out_of_reach": true}, {"fluff_ms": 1250, "dig_ms": 1000, "night": true}))
	all.append(InfoScreen.SENT_HOME_TEXT)
	all.append(InfoScreen.FLUFF_TEXT)
	for line: String in all:
		assert_false(line.contains("—") or line.contains("--"), "plain text: %s" % line)


# The route lines and a waiting risk card (RULES 7.5, contract 4.8).

func test_a_risk_card_picked_in_a_build_phase_redraws_the_route_lines() -> void:
	var b: Battle = Bx.battle(&"r1_l1")
	var screen: BattleScreen = _keep(BattleScreen.new()) as BattleScreen
	var progress: Progress = Progress.new()
	for id: StringName in b.catalog.tower_ids():
		progress.mark_seen(id)
	for id: StringName in b.catalog.enemy_ids():
		progress.mark_seen(id)
	screen.setup(b, null, progress)
	screen._sync_routes()
	var before: Array = screen._routes_sig.duplicate()
	assert_false(before.is_empty(), "the lines were drawn once")
	screen._sync_routes()
	assert_eq(screen._routes_sig, before, "nothing changed, nothing is redrawn")
	var effects: Array[Dictionary] = [{"type": "gates_open"}]
	assert_eq(b.add_effects(effects, true), Battle.DONE, "a Gateless Night waits for the next wave")
	assert_false(b.risk_waiting.is_empty())
	screen._sync_routes()
	assert_ne(screen._routes_sig, before, "a waiting risk card changes the signature, so the lines are drawn again")
