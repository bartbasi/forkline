# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Step U12a: the tower panel and the Repair all bar for tiers 4 to 6 and for tower damage
## (docs/ARCHITECTURE.md 15.2, 15.5; PROGRESSION 1.9; EXPANSION2 5.9). No real region 9 level
## exists yet, so these run on the sim's fixtures: tests/sim/fixtures/tier_fixtures.gd and
## damage_fixtures.gd. Damage is set on the towers directly, as the sim's own tests do.

const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Df: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")
const TYPE: StringName = &"sling_post"
const OTHER: StringName = &"pumpkin_catapult"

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


func _waves() -> Array:
	return [{"groups": [Sx.group("scamp", 3)]}, {"groups": [Sx.group("scamp", 3)]}]


## A battle on a level whose top tier is `top`, with 100,000 gold, no tower damage.
func _tier_battle(top: int) -> Battle:
	return Tf.battle(Df.PICK_GRID, _waves(), top, {"start_gold": 100000})


## A battle with tower damage on, top tier 6, 100,000 gold.
func _damage_battle() -> Battle:
	return Df.battle(Df.PICK_GRID, _waves())


func _tower(b: Battle) -> TowerPanel:
	var panel: TowerPanel = _keep(TowerPanel.new()) as TowerPanel
	panel.refused.connect(func(reason: StringName, _text: String) -> void: refusals_seen.append(reason))
	panel.setup(b)
	return panel


func _bar(b: Battle) -> RepairBar:
	var bar: RepairBar = _keep(RepairBar.new()) as RepairBar
	bar.refused.connect(func(reason: StringName, _text: String) -> void: refusals_seen.append(reason))
	bar.setup(b)
	return bar


func _texts(root: Node) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in root.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


func _change_rows(root: Node) -> Array[Node]:
	return root.find_children("*", "StatRow", true, false).filter(func(n: Node) -> bool: return (n as StatRow).before_label != null)


func _stat_value(panel: Node, label: String) -> String:
	for node: Node in panel.find_children("*", "StatRow", true, false):
		var row: StatRow = node as StatRow
		if row.name_label.text == label and row.value_label != null:
			return row.value_label.text
	return "<missing %s>" % label


func _spot(b: Battle, index: int = 0) -> Vector2i:
	return b.level.spots[index]


## A tower at `tier` (spec 0 on the step to tier 3) on spot `index`.
func _built(b: Battle, tier: int = 1, index: int = 0, type: StringName = TYPE) -> Vector2i:
	var cell: Vector2i = _spot(b, index)
	Tf.build(b, cell, type, tier, 0)
	assert_eq(b.tower_at(cell).tier, tier, "the tower reached tier %d" % tier)
	return cell


## Takes `amount` of the tower's health, as a hit would, knocking it out at 0.
func _hurt(b: Battle, cell: Vector2i, amount: int) -> void:
	var tower: TowerState = b.tower_at(cell)
	tower.health = maxi(tower.health - amount, 0)
	tower.knocked_out = tower.health == 0


## Moves the battle into a wave without running a tick.
func _into_wave(b: Battle) -> void:
	assert_eq(b.start_next_wave(), Battle.DONE)
	assert_eq(b.phase, Battle.Phase.WAVE)


func _locked(button: TapButton) -> bool:
	return button.icon != null


# Tiers 4 to 6.

func test_a_level_with_top_tier_6_shows_the_tier_as_text_and_upgrades_to_6_then_stops() -> void:
	var b: Battle = _tier_battle(6)
	var cell: Vector2i = _built(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(panel.tier_label.text, "Tier 1 of 6")
	panel.upgrade_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 2 of 6")
	assert_eq(panel.path_cards.size(), 2)
	panel.path_cards[0].tapped.emit()
	panel.confirm_button.tapped.emit()
	var type: TowerType = b.catalog.tower(TYPE)
	assert_eq(panel.tier_label.text, "Tier 3 of 6: %s" % type.spec_name(0))
	for tier: int in [4, 5, 6]:
		var option: Dictionary = b.upgrade_options(cell)[0]
		assert_true(_texts(panel).has("Upgrade to tier %d" % tier), "the next tier is named")
		assert_eq(panel.upgrade_button.text, "Upgrade for %d" % int(option["cost"]))
		assert_eq(panel.path_cards.size(), 0, "one step on the chosen path, not two paths")
		var rows: Array[Node] = _change_rows(panel)
		var expected: Array[Dictionary] = BattleText.change_rows(option["before"], option["after"], &"attack")
		assert_true(expected.size() >= 1, "tier %d changes a number" % tier)
		assert_eq(rows.size(), expected.size())
		for i: int in rows.size():
			assert_eq((rows[i] as StatRow).before_label.text, expected[i]["before"])
			assert_eq((rows[i] as StatRow).after_label.text, expected[i]["after"])
		var gold: int = b.gold
		panel.upgrade_button.tapped.emit()
		assert_eq(b.tower_at(cell).tier, tier)
		assert_eq(b.tower_at(cell).spec, 0, "the path is kept")
		assert_eq(b.gold, gold - int(option["cost"]))
		assert_eq(panel.tier_label.text, "Tier %d of 6: %s" % [tier, type.spec_name(0)])
	assert_true(_texts(panel).has("Fully upgraded."), "the panel stops offering an upgrade at the top")
	assert_null(panel.upgrade_button)
	assert_null(panel.confirm_button)
	assert_eq(panel.path_cards.size(), 0)


func test_the_next_tier_after_tier_3_is_refused_with_the_gold_it_lacks() -> void:
	var b: Battle = _tier_battle(6)
	var cell: Vector2i = _built(b, 3)
	b.gold = 5
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	var price: int = int(b.upgrade_options(cell)[0]["cost"])
	assert_true(_locked(panel.upgrade_button), "a lock, never color alone")
	panel.upgrade_button.tapped.emit()
	assert_eq(b.tower_at(cell).tier, 3)
	assert_eq(refusals_seen, [&"too_poor"] as Array[StringName])
	assert_eq(panel.feedback_text(), "Need %d more gold." % (price - 5))


func test_a_top_tier_of_4_stops_at_the_tier_cap_and_says_so() -> void:
	var b: Battle = _tier_battle(4)
	var cell: Vector2i = _built(b, 3)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(panel.tier_label.text, "Tier 3 of 4: %s" % b.catalog.tower(TYPE).spec_name(0))
	assert_not_null(panel.upgrade_button, "tier 4 is allowed")
	panel.upgrade_button.tapped.emit()
	assert_eq(b.tower_at(cell).tier, 4)
	assert_eq(panel.tier_label.text, "Tier 4 of 4: %s" % b.catalog.tower(TYPE).spec_name(0))
	assert_null(panel.upgrade_button)
	assert_true(_texts(panel).has("At the tier cap. This level stops towers at tier 4."))
	assert_eq(b.upgrade_tower(cell), &"tier_cap", "the sim agrees")


func test_a_tower_with_three_tiers_on_a_tall_tier_level_has_no_of() -> void:
	var b: Battle = _tier_battle(6)
	var cell: Vector2i = _built(b, 3, 0, &"longbow_loft")
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(panel.tier_label.text, "Tier 3: %s" % b.catalog.tower(&"longbow_loft").spec_name(0))
	assert_true(_texts(panel).has("Fully upgraded."))


func test_a_level_with_top_tier_3_reads_as_before() -> void:
	var b: Battle = _tier_battle(3)
	var cell: Vector2i = _built(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(panel.tier_label.text, "Tier 1")
	panel.upgrade_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 2")
	panel.path_cards[1].tapped.emit()
	panel.confirm_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 3: %s" % b.catalog.tower(TYPE).spec_name(1))
	assert_true(_texts(panel).has("Fully upgraded."), "a tower stops at 3 here, though its data has six tiers")
	assert_null(panel.upgrade_button)
	assert_false(_texts(panel).has("Health"), "no health on a level without tower damage")
	assert_null(panel.health_label)
	assert_null(panel.health_bar)
	assert_null(panel.repair_button)


func test_the_third_star_warning_follows_every_tier_to_6() -> void:
	var data: Dictionary = Sx.level_data(Df.PICK_GRID, _waves(), {"start_gold": 100000, "top_tier": 6, "star3": {"kind": "tier_at_most", "value": 4}})
	var ids: Array = []
	for id: StringName in Tf.catalog().tower_ids():
		ids.append(String(id))
	data["towers"] = ids
	var level: LevelData = LevelData.from_data(data, Tf.catalog())
	assert_not_null(level, "a third star of tier 4 is allowed on a top tier of 6")
	var b: Battle = Battle.create(level, Tf.catalog(), false, [])
	var cell: Vector2i = _built(b, 4)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_not_null(panel.star_warning_label, "tier 5 would lose the third star, and the panel says so before the tap")
	assert_eq(panel.star_warning_label.text, StarNote.TEXT)


# Tower damage: the health rows.

func test_health_shows_as_words_and_a_bar_on_a_level_with_tower_damage() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Health"), "100 of 100")
	assert_not_null(panel.health_bar)
	assert_eq([panel.health_bar.value, panel.health_bar.maximum], [100, 100])
	assert_null(panel.repair_button, "nothing to repair at full health")
	assert_null(panel.knocked_label)
	_hurt(b, cell, 40)
	panel.refresh()
	assert_eq(_stat_value(panel, "Health"), "60 of 100")
	assert_eq([panel.health_bar.value, panel.health_bar.maximum], [60, 100])
	assert_not_null(panel.repair_button, "the Repair button shows once damaged")


func test_a_hit_is_written_in_place_and_never_rebuilds_the_panel() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	_hurt(b, cell, 10)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	var button: TapButton = panel.repair_button
	var bar: HealthBar = panel.health_bar
	var sell_button: TapButton = panel.sell_button
	assert_not_null(button)
	var before_price: int = b.repair_cost(cell)
	_hurt(b, cell, 20)
	panel.refresh()
	assert_true(panel.repair_button == button, "the same button, so a finger on it is not lost")
	assert_true(panel.health_bar == bar)
	assert_true(panel.sell_button == sell_button)
	assert_eq(button.text, "Repair for %d" % b.repair_cost(cell))
	assert_true(b.repair_cost(cell) > before_price)
	assert_eq(sell_button.text, "Sell for %d" % b.sell_value(cell))
	assert_eq(panel.health_label.text, "70 of 100")


func test_repair_costs_gold_in_a_build_phase_and_mends_fully() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 2)
	_hurt(b, cell, 45)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	var price: int = b.repair_cost(cell)
	assert_true(price > 0)
	assert_eq(panel.repair_button.text, "Repair for %d" % price)
	assert_eq(panel.repair_button.theme_type_variation, &"PrimaryButton", "on and ready")
	assert_false(_locked(panel.repair_button))
	assert_null(panel.repair_note_label)
	var gold: int = b.gold
	panel.repair_button.tapped.emit()
	assert_eq(b.tower_at(cell).health, 100)
	assert_eq(b.gold, gold - price)
	assert_eq(_stat_value(panel, "Health"), "100 of 100")
	assert_null(panel.repair_button, "gone once mended")
	assert_eq(refusals_seen.size(), 0)


func test_repair_too_poor_wears_a_lock_and_says_how_much_more() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 3)
	_hurt(b, cell, 100)
	var price: int = b.repair_cost(cell)
	b.gold = price - 7
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_true(_locked(panel.repair_button))
	assert_eq(panel.repair_note_label.text, "Need 7 more gold.")
	panel.repair_button.tapped.emit()
	assert_eq(refusals_seen, [&"too_poor"] as Array[StringName])
	assert_true(b.tower_at(cell).knocked_out, "nothing was repaired")
	assert_eq(b.gold, price - 7, "and nothing was paid")
	b.gold = price - 3
	panel.refresh()
	assert_eq(panel.repair_note_label.text, "Need 3 more gold.", "the need follows the gold in place")
	b.gold = price
	panel.refresh()
	assert_null(panel.repair_note_label, "on again when it can be paid")
	assert_eq(panel.repair_button.theme_type_variation, &"PrimaryButton")


func test_repair_waits_for_the_end_of_the_wave() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	_hurt(b, cell, 30)
	_into_wave(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_not_null(panel.repair_button, "the button shows, off, so the player sees what comes later")
	assert_true(_locked(panel.repair_button))
	assert_eq(panel.repair_note_label.text, "Repairs wait until the wave is over.")
	var gold: int = b.gold
	panel.repair_button.tapped.emit()
	assert_eq(refusals_seen, [&"repairs_locked"] as Array[StringName])
	assert_eq(panel.feedback_text(), "Repairs wait until the wave is over.")
	assert_eq(b.tower_at(cell).health, 70)
	assert_eq(b.gold, gold)


func test_a_tower_at_full_health_is_refused_as_not_damaged() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	panel.repair()
	assert_eq(refusals_seen, [&"not_damaged"] as Array[StringName])
	assert_eq(panel.feedback_text(), "That tower is not damaged.")


func test_the_panel_follows_a_wave_ending_in_place_of_a_rebuild_each_hit() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	_hurt(b, cell, 30)
	_into_wave(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_true(_locked(panel.repair_button))
	b.phase = Battle.Phase.BUILD
	panel.refresh()
	assert_false(_locked(panel.repair_button), "a build phase turns it on")
	assert_null(panel.repair_note_label)


# Tower damage: selling and knocked out towers.

func test_a_damaged_tower_sells_for_less_and_says_why() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 3)
	# Everything above was bought in this build phase: the refund is the full price.
	var tower: TowerState = b.tower_at(cell)
	tower.spent_before = tower.spent_now
	tower.spent_now = 0
	var usual: int = tower.spent_before * b.catalog.rules.refund_pct / 100
	_hurt(b, cell, 60)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	var repair: int = b.repair_cost(cell)
	var value: int = b.sell_value(cell)
	assert_eq(value, maxi(usual - repair, 0), "the sim: the usual refund less the repair price")
	assert_eq(panel.sell_button.text, "Sell for %d" % value)
	assert_eq(panel.damage_sell_label.text, "Usual refund %d, less %d for the damage." % [usual, usual - value])
	var gold: int = b.gold
	panel.sell_button.tapped.emit()
	assert_eq(panel.sell_button.text, "Tap again to sell for %d" % value)
	panel.armed_at_msec -= TowerPanel.SELL_DELAY_MS
	panel.sell_button.tapped.emit()
	assert_null(b.tower_at(cell))
	assert_eq(b.gold, gold + value, "the reduced value is what it pays")


func test_the_wide_panel_lists_the_reduced_sell_value() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 2)
	_hurt(b, cell, 50)
	var panel: TowerPanel = _tower(b)
	panel.set_wide(true)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Sell value"), str(b.sell_value(cell)))
	_hurt(b, cell, 20)
	panel.refresh()
	assert_eq(_stat_value(panel, "Sell value"), str(b.sell_value(cell)), "and keeps up with a hit")


func test_an_undamaged_tower_has_no_damage_sentence_on_its_sale() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_null(panel.damage_sell_label)
	assert_eq(panel.sell_button.text, "Sell for %d" % b.sell_value(cell))


func test_a_knocked_out_tower_says_so_and_its_upgrade_waits_for_a_repair() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 3)
	_hurt(b, cell, 100)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Health"), "Knocked out")
	assert_eq([panel.health_bar.value, panel.health_bar.maximum], [0, 100], "the bar is empty, and the words say it too")
	assert_eq(panel.knocked_label.text, "Knocked out. It does nothing until repaired.")
	assert_not_null(panel.upgrade_button)
	assert_true(_locked(panel.upgrade_button))
	assert_true(_texts(panel).has("Repair it first."))
	var tier: int = b.tower_at(cell).tier
	panel.upgrade_button.tapped.emit()
	assert_eq(b.tower_at(cell).tier, tier)
	assert_eq(refusals_seen, [&"knocked_out"] as Array[StringName])
	assert_eq(panel.feedback_text(), "Repair it first.")
	assert_not_null(panel.repair_button, "it can be repaired, sold and aimed")
	assert_eq(panel.repair_button.theme_type_variation, &"PrimaryButton")
	panel.repair_button.tapped.emit()
	assert_false(b.tower_at(cell).knocked_out)
	assert_false(_texts(panel).has("Repair it first."))
	assert_eq(b.upgrade_tower(cell), Battle.DONE, "and then upgrades")


func test_a_knocked_out_tower_in_a_wave_points_to_the_next_build_phase() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	_hurt(b, cell, 100)
	_into_wave(b)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(panel.knocked_label.text, "Knocked out. Repair it in the next build phase.")
	assert_eq(panel.repair_note_label.text, "Repairs wait until the wave is over.")
	assert_not_null(panel.sell_button, "selling works at any time")


func test_a_knocked_out_path_choice_is_refused_in_words() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 2)
	_hurt(b, cell, 100)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_true(_texts(panel).has("Repair it first."))
	panel.path_cards[0].tapped.emit()
	panel.confirm_button.tapped.emit()
	assert_eq(b.tower_at(cell).tier, 2)
	assert_eq(refusals_seen, [&"knocked_out"] as Array[StringName])


func test_a_bakery_keeps_its_damage_through_an_upgrade_and_the_panel_follows() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 1, 0, &"bakery")
	_hurt(b, cell, 100 + 20)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Health"), "180 of 300")
	panel.upgrade_button.tapped.emit()
	assert_eq(b.tower_at(cell).tier, 2)
	assert_eq(_stat_value(panel, "Health"), "330 of 450", "the damage taken stays")


func test_every_button_of_the_new_rows_is_a_touch_target() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b, 3)
	_hurt(b, cell, 50)
	var panel: TowerPanel = _tower(b)
	panel.show_tower(cell)
	for button: TapButton in [panel.repair_button, panel.upgrade_button, panel.sell_button]:
		assert_true(button.get_combined_minimum_size().y >= Layout.MIN_TOUCH, "%s is at least 48 dp" % button.text)
	var bar: RepairBar = _bar(b)
	assert_true(bar.button.get_combined_minimum_size().y >= Layout.MIN_TOUCH)


# Repair all.

func test_repair_all_shows_only_in_a_build_phase_while_a_tower_is_damaged() -> void:
	var b: Battle = _damage_battle()
	var a: Vector2i = _built(b, 1, 0)
	var c: Vector2i = _built(b, 2, 1)
	var bar: RepairBar = _bar(b)
	assert_false(bar.visible, "nothing damaged")
	_hurt(b, a, 30)
	bar.refresh()
	assert_true(bar.visible)
	assert_eq(bar.button.text, "Repair all for %d" % b.repair_all_cost())
	_hurt(b, c, 100)
	bar.refresh()
	assert_eq(bar.button.text, "Repair all for %d" % (b.repair_cost(a) + b.repair_cost(c)), "the total, a knocked out tower included")
	_into_wave(b)
	bar.refresh()
	assert_false(bar.visible, "a wave is on")
	b.phase = Battle.Phase.BUILD
	bar.refresh()
	assert_true(bar.visible)


func test_repair_all_repairs_every_tower_for_the_total() -> void:
	var b: Battle = _damage_battle()
	var a: Vector2i = _built(b, 1, 0)
	var c: Vector2i = _built(b, 3, 1)
	var d: Vector2i = _built(b, 2, 2, OTHER)
	_hurt(b, a, 30)
	_hurt(b, c, 100)
	var bar: RepairBar = _bar(b)
	var total: int = b.repair_all_cost()
	assert_true(total > 0)
	assert_eq(bar.button.theme_type_variation, &"Button", "the plain look: Start wave stays the one honey button")
	assert_false(bar.button.icon != null)
	var gold: int = b.gold
	bar.button.tapped.emit()
	assert_eq(b.gold, gold - total)
	for cell: Vector2i in [a, c, d]:
		assert_eq(b.tower_at(cell).health, 100)
		assert_false(b.tower_at(cell).knocked_out)
	assert_false(bar.visible, "nothing left to repair")
	assert_eq(refusals_seen.size(), 0)


func test_repair_all_is_all_or_nothing_and_says_how_much_more() -> void:
	var b: Battle = _damage_battle()
	var a: Vector2i = _built(b, 2, 0)
	var c: Vector2i = _built(b, 2, 1)
	_hurt(b, a, 50)
	_hurt(b, c, 50)
	var total: int = b.repair_all_cost()
	b.gold = total - 9
	var bar: RepairBar = _bar(b)
	assert_true(bar.button.icon != null, "a lock, never color alone")
	assert_eq(bar.note_label.text, "Need 9 more gold.")
	assert_true(bar.note_label.visible)
	bar.button.tapped.emit()
	assert_eq(refusals_seen, [&"too_poor"] as Array[StringName])
	assert_eq(b.tower_at(a).health, 50, "not even the cheaper one")
	assert_eq(b.tower_at(c).health, 50)
	assert_eq(b.gold, total - 9)
	b.gold = total
	bar.refresh()
	assert_false(bar.note_label.visible)
	assert_true(bar.button.icon == null, "the lock is gone")


func test_repair_all_refusals_in_words() -> void:
	var b: Battle = _damage_battle()
	var cell: Vector2i = _built(b)
	var bar: RepairBar = _bar(b)
	bar.repair_all()
	assert_eq(refusals_seen, [&"not_damaged"] as Array[StringName])
	assert_eq(bar.feedback_text(), "That tower is not damaged.")
	_hurt(b, cell, 20)
	_into_wave(b)
	bar.repair_all()
	assert_eq(refusals_seen[1], &"repairs_locked")
	assert_eq(bar.feedback_text(), "Repairs wait until the wave is over.")
	assert_eq(b.tower_at(cell).health, 80)


func test_repair_all_never_shows_on_a_level_without_tower_damage() -> void:
	var b: Battle = _tier_battle(6)
	var cell: Vector2i = _built(b, 3)
	b.tower_at(cell).health = 0
	var bar: RepairBar = _bar(b)
	assert_false(RepairBar.any_damaged(b))
	assert_false(bar.visible)
	assert_false(RepairBar.any_damaged(null))


func test_repair_all_never_shows_on_a_real_level_of_regions_1_to_8() -> void:
	for id: StringName in [&"r1_l1", &"r4_l6", &"r8_l6"]:
		var b: Battle = Bx.battle(id)
		if b == null:
			continue
		var bar: RepairBar = _bar(b)
		assert_false(bar.visible, "%s has no tower damage" % id)
		assert_false(b.level.tower_damage, id)


func test_the_new_refusal_sentences() -> void:
	assert_eq(BattleText.refusal(&"knocked_out"), "Repair it first.")
	assert_eq(BattleText.refusal(&"repairs_locked"), "Repairs wait until the wave is over.")
	assert_eq(BattleText.refusal(&"not_damaged"), "That tower is not damaged.")
	assert_eq(BattleText.repair_note(&"poor", 12), "Need 12 more gold.")
	assert_eq(BattleText.repair_note(&"ready"), "")
	assert_eq(BattleText.tier_line(5, 6, "Quickshot"), "Tier 5 of 6: Quickshot")
	assert_eq(BattleText.tier_line(2, 3), "Tier 2")
	assert_eq(BattleText.tier_line(3, 3, "Quickshot"), "Tier 3: Quickshot")
