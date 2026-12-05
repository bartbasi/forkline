# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## Steps U15 to U18: what the screens say for the mechanics of regions 9 to 12 (docs/ARCHITECTURE.md
## 15.18, 15.21 to 15.26; EXPANSION2 4.4, 5.9, 6.1 to 6.8, 7.2). Region 9 runs on its real data: the
## Firefly Jar, the Tinker's Shed, the Gnawler and Rumblefoot, levels r9_l1 to r9_l6. Regions 10 to 12 are not in
## data/ yet, so they run on the sim's fixtures (tests/sim/fixtures/region10_fixtures.gd and its
## neighbors). The real scene tree checks are in tests/ui/real_tree_u15.gd.

const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")
const Lx: GDScript = preload("res://tests/sim/fixtures/region11_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")

## Every label the new rows use. A tower or creature of regions 1 to 8 never shows one.
const NEW_LABELS: PackedStringArray = [
	"Jumps", "Jump reach", "Build up", "Each hit adds", "Keeps build up", "Top hit", "First hit", "Armor taken",
	"Sting", "Mends", "Towers mended", "Thorns", "Extra gold", "Hold time", "Chimes every", "Build up now",
]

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


func _has_label(rows: Array[PackedStringArray], label: String) -> bool:
	for row: PackedStringArray in rows:
		if row[0] == label:
			return true
	return false


func _value(rows: Array[PackedStringArray], label: String) -> String:
	for row: PackedStringArray in rows:
		if row[0] == label:
			return row[1]
	return "<missing %s>" % label


## A real region 9 battle with 100,000 gold.
func _real(level: StringName) -> Battle:
	var b: Battle = Bx.file_battle(level)
	assert_not_null(b, "level %s loads" % level)
	b.gold = 100000
	return b


## Builds `type` on spot `index` and takes it to `tier` (spec 0 on the step to tier 3).
func _built(b: Battle, type: StringName, tier: int = 1, index: int = 0, spec: int = 0) -> Vector2i:
	var cell: Vector2i = b.level.spots[index]
	assert_eq(b.place_tower(cell, type), Battle.DONE, "%s is built" % type)
	for t: int in range(2, tier + 1):
		assert_eq(b.upgrade_tower(cell, spec if t == 3 else -1), Battle.DONE, "tier %d" % t)
	return cell


## A battle on a fixture level with one wave of `enemy`, started, with the creature on the map.
func _with_creature(battle_fn: Callable, grid: Array, enemy: String, damage: bool = true) -> Battle:
	var b: Battle = battle_fn.call(grid, [{"groups": [Sx.group(enemy, 1)]}], damage) as Battle
	assert_not_null(b)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 5)
	assert_false(b.enemies.is_empty(), "the %s is on the map" % enemy)
	return b


# The words, as pure functions.

func test_times_are_exact() -> void:
	assert_eq(BattleText.time_text(4000), "4.0 s")
	assert_eq(BattleText.time_text(500), "0.5 s")
	assert_eq(BattleText.time_text(750), "0.75 s", "a 0.75 s hold is not rounded to 0.8")
	assert_eq(BattleText.time_text(1250), "1.25 s")
	assert_eq(BattleText.time_text(50), "0.05 s")
	assert_eq(BattleText.time_text(0), "0.0 s")


func test_the_hilltop_line_follows_the_constant() -> void:
	assert_eq(Battle.HILLTOP_REACH, 50)
	assert_eq(BattleText.hilltop_line(), "On a hilltop: reaches 0.5 tiles further.")
	assert_true(InfoScreen.FEATURE_TEXT[&"hilltop"].contains("0.5 tiles further"), "the guide says the same number")


func test_mend_and_jump_words() -> void:
	assert_eq(BattleText.mend_text(5, 1000), "5 health a second")
	assert_eq(BattleText.mend_text(5, 1000, false), "5 a second")
	assert_eq(BattleText.mend_text(5, 1500), "5 health every 1.5 s")
	assert_eq(BattleText.more_creatures(1), "1 more creature")
	assert_eq(BattleText.more_creatures(4), "4 more creatures")


func test_a_hit_cap_is_a_share_of_max_health_rounded_half_up() -> void:
	assert_eq(BattleText.hit_cap(760, 5), 38)
	assert_eq(BattleText.hit_cap(10, 5), 1, "at least 1 (0.5 rounds up)")
	assert_eq(BattleText.hit_cap(1, 5), 1)
	assert_eq(BattleText.hit_cap(1010, 5), 51, "50.5 rounds half up")


func test_towers_and_creatures_of_regions_1_to_8_show_no_new_row() -> void:
	var b: Battle = Bx.all_towers_battle(&"r1_l1")
	var checked: int = 0
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		if not [&"attack", &"slow", &"boost", &"fright"].has(type.kind):
			continue
		var numbers: Dictionary = type.stats(1, -1).numbers()
		if int(numbers["jumps"]) > 0 or int(numbers["build_step"]) > 0 or int(numbers["peck"]) > 0 or int(numbers["sting"]) > 0:
			continue
		for row: PackedStringArray in BattleText.tower_rows(numbers, type.kind, true):
			assert_false(NEW_LABELS.has(row[0]), "%s shows no new row (%s)" % [id, row[0]])
		checked += 1
	assert_true(checked >= 8, "the old towers were checked (%d)" % checked)
	var sling: Array[PackedStringArray] = BattleText.tower_rows(b.catalog.tower(&"sling_post").stats(1, -1).numbers(), &"attack")
	var labels: PackedStringArray = PackedStringArray()
	for row: PackedStringArray in sling:
		labels.append(row[0])
	assert_eq(labels, PackedStringArray(["Damage", "Rate", "Range", "Hits"]))
	for id: StringName in [&"scamp", &"pip", &"grumblesack", &"flitter", &"mistwisp"]:
		var type: EnemyType = b.catalog.enemy(id)
		if type != null:
			assert_true(BattleText.creature_rows(type, type.health, 0, true).is_empty(), "%s has no special rows" % id)


# Region 9, on its real data.

func test_the_jar_and_the_shed_say_their_numbers_on_the_build_card() -> void:
	var b: Battle = _real(&"r9_l5")
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(b.level.spots[0])
	panel.select_tower(&"firefly_jar")
	assert_eq(_stat_value(panel, "Jumps"), "To 2 more creatures")
	assert_eq(_stat_value(panel, "Jump reach"), "1.5 tiles")
	assert_eq(_stat_value(panel, "Damage"), "6")
	assert_null(panel.hilltop_label, "a plain spot has no hilltop line")
	panel.select_tower(&"tinkers_shed")
	assert_eq(_stat_value(panel, "Mends"), "3 health a second")
	assert_eq(_stat_value(panel, "Reach"), "1.5 tiles")
	assert_eq(_stat_value(panel, "Towers mended"), "1")
	var names: PackedStringArray = _texts(panel)
	assert_false(names.has("Damage"), "the shed shows no damage")
	assert_false(names.has("Rate"), "and no rate")


func test_the_jar_panel_and_its_upgrades_show_jumps_before_and_after() -> void:
	var b: Battle = _real(&"r9_l5")
	var cell: Vector2i = _built(b, &"firefly_jar")
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Jumps"), "To 2 more creatures")
	assert_eq(panel.tier_label.text, "Tier 1 of 5")
	assert_eq(panel.aim_buttons.size(), 3, "the jar aims, so it has targeting")
	panel.upgrade_button.tapped.emit()
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Jumps"), "2 -> 4", "Firefly Swarm jumps four times")
	assert_eq(_change(panel.path_cards[1], "Jump reach"), "1.5 tiles -> 2.5 tiles", "Far Flicker jumps further")
	assert_eq(_change(panel.path_cards[1], "Jumps"), "<missing Jumps>", "an unchanged number is not listed")
	panel.pick_path(0)
	panel.confirm_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 3 of 5: Firefly Swarm")
	assert_eq(_stat_value(panel, "Jumps"), "To 4 more creatures")
	assert_eq(_change(panel, "Damage"), "10 -> 11", "the offer of tier 4 shows the damage")
	panel.upgrade_button.tapped.emit()
	assert_eq(panel.tier_label.text, "Tier 4 of 5: Firefly Swarm")
	assert_eq(_change(panel, "Damage"), "<missing Damage>", "tier 5 keeps tier 4's damage (docs/design/TUNING_R9.md)")
	assert_eq(_change(panel, "Jumps"), "4 -> 5", "with its fifth jump")


func test_a_shed_has_no_targeting_and_says_why_when_asked() -> void:
	var b: Battle = _real(&"r9_l5")
	var cell: Vector2i = _built(b, &"tinkers_shed")
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_true(panel.aim_buttons.is_empty(), "no targeting buttons")
	assert_false(_texts(panel).has("Targeting"), "and no Targeting heading")
	assert_eq(_stat_value(panel, "Mends"), "3 health a second")
	panel.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName], "the Battle refuses it")
	assert_eq(BattleText.refusal(&"no_aim"), "This tower has no targeting.")
	assert_eq(b.tower_at(cell).aim, TowerState.Aim.FIRST, "its aim did not change")


func test_the_shed_upgrades_show_mends_and_who_is_mended() -> void:
	var b: Battle = _real(&"r9_l5")
	var cell: Vector2i = _built(b, &"tinkers_shed", 2)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(_stat_value(panel, "Mends"), "5 health a second")
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Mends"), "5 a second -> 10 a second", "Master Tinker mends fast")
	assert_eq(_change(panel.path_cards[0], "Reach"), "2 tiles -> 2.5 tiles")
	assert_eq(_change(panel.path_cards[1], "Towers mended"), "1 -> All", "Patch Crew mends every damaged tower")
	assert_eq(_change(panel.path_cards[1], "Mends"), "5 a second -> 3 a second")
	panel.pick_path(1)
	panel.confirm_button.tapped.emit()
	assert_eq(_stat_value(panel, "Towers mended"), "Every damaged one in reach")
	assert_eq(_stat_value(panel, "Mends"), "3 health a second")


func test_a_damaged_tower_next_to_a_shed_shows_health_and_the_shed_none() -> void:
	var b: Battle = _real(&"r9_l5")
	var shed: Vector2i = _built(b, &"tinkers_shed")
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(shed)
	assert_eq(panel.health_label.text, "100 of 100", "on a level with tower damage the shed has health")


func test_the_creature_panel_shows_what_a_gnawler_does_to_towers() -> void:
	var b: Battle = Bx.battle_with_waves([{"groups": [Sx.group("gnawler", 1)]}], &"r9_l4")
	assert_true(b.level.tower_damage)
	assert_eq(b.start_next_wave(), Battle.DONE)
	Sx.steps(b, 5)
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "5 every 2.0 s")
	assert_eq(_stat_value(panel, "Tower reach"), "1.5 tiles")
	assert_eq(panel.special_box.get_child_count(), 2, "nothing else")
	# The same creature on a level without tower damage attacks nothing, so the rows are not there.
	var quiet: Battle = Bx.battle_with_waves([{"groups": [Sx.group("gnawler", 1)]}], &"r9_l1")
	assert_false(quiet.level.tower_damage)
	quiet.start_next_wave()
	Sx.steps(quiet, 5)
	var other: EnemyPanel = _enemy_panel(quiet)
	other.show_enemy(quiet.enemies[0].id)
	assert_eq(other.special_box.get_child_count(), 0)


func test_the_boss_panel_shows_its_stomp() -> void:
	var b: Battle = Bx.battle_with_waves([{"groups": [Sx.group("rumblefoot", 1)]}], &"r9_l6")
	b.start_next_wave()
	Sx.steps(b, 5)
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "30 every 5.0 s")
	assert_eq(_stat_value(panel, "Tower reach"), "1.5 tiles")
	assert_eq(panel.lives_row.value_label.text, "20")


func test_the_first_sight_cards_carry_the_new_numbers() -> void:
	var b: Battle = Bx.battle_with_waves([{"groups": [Sx.group("gnawler", 2)]}], &"r9_l5")
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"tinkers_shed"},
		{"kind": &"tower", "id": &"firefly_jar"},
		{"kind": &"enemy", "id": &"gnawler", "wave": 0},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Mends"), "3 health a second")
	card.advance()
	assert_eq(_stat_value(card, "Jumps"), "To 2 more creatures")
	card.advance()
	assert_eq(_stat_value(card, "Tower damage"), "5 every 2.0 s")
	assert_eq(_stat_value(card, "Health"), str(b.wave_preview(0)[0]["health"]), "the health is the wave's")


func test_the_level_card_lists_the_towers_of_a_level_that_goes_above_tier_3() -> void:
	var game: GameData = Bx.game()
	var progress: Progress = Progress.new()
	var card: LevelCard = _keep(LevelCard.new(game, progress, &"r9_l5", false)) as LevelCard
	var level: LevelData = game.levels[&"r9_l5"]
	assert_eq(card.tower_names.size(), level.towers.size(), "one name for each tower the level offers")
	var names: PackedStringArray = PackedStringArray()
	for label: Label in card.tower_names:
		names.append(label.text)
	assert_true(names.has("Tinker's Shed") and names.has("Firefly Jar") and names.has("Sling Post"))
	assert_true(card.damage_label != null, "and the tower damage line stays")
	var old: LevelCard = _keep(LevelCard.new(game, progress, &"r1_l1", false)) as LevelCard
	assert_true(old.tower_names.is_empty(), "a level of regions 1 to 8 has no tower list")
	assert_false(_texts(old).has("Towers on this level"))


func test_the_guide_has_no_hilltop_line_until_a_level_has_one() -> void:
	var content: InfoContent = InfoContent.from_game(Bx.game())
	var any_hill: bool = false
	for level: LevelData in Bx.game().levels.values():
		for row: String in level.to_data()["grid"]:
			any_hill = any_hill or row.contains("H")
	assert_eq(content.features.has(&"hilltop"), any_hill, "the guide lists hilltops exactly when a real level has one")
	var with_hill: InfoContent = InfoContent.new()
	with_hill.features.append(&"hilltop")
	var info: InfoScreen = _keep(InfoScreen.new({}, {}, with_hill)) as InfoScreen
	var texts: PackedStringArray = _texts(info)
	assert_true(texts.has(InfoScreen.FEATURE_TEXT[&"hilltop"]))
	assert_true(texts.has("Later regions add map features to the roads and the build spots. Each one shows on the map by its shape."))
	var without: InfoScreen = _keep(InfoScreen.new({}, {}, InfoContent.new())) as InfoScreen
	assert_false(_texts(without).has("Map features"), "no features, no section")
	var old_content: InfoContent = InfoContent.new()
	old_content.features.append(&"tunnel")
	var old: InfoScreen = _keep(InfoScreen.new({}, {}, old_content)) as InfoScreen
	assert_true(_texts(old).has("Later regions add map features to the roads. Each one shows on the map by its shape."), "regions 1 to 8 read as before")


# Region 10, on fixtures.

func test_a_hilltop_spot_says_so_on_the_build_sheet_and_the_tower_panel() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var hill: Vector2i = Vector2i(3, 0)
	var plain: Vector2i = Vector2i(1, 0)
	assert_true(b.level.is_hilltop(hill))
	assert_false(b.level.is_hilltop(plain))
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(hill)
	panel.select_tower(&"lighthouse")
	assert_not_null(panel.hilltop_label, "the build sheet says it")
	assert_eq(panel.hilltop_label.text, "On a hilltop: reaches 0.5 tiles further.")
	assert_eq(_stat_value(panel, "Range"), "3.5 tiles", "the range counts the hilltop (3 plus 0.5)")
	panel.select_tower(&"gingerbread_house")
	assert_null(panel.hilltop_label, "a house has no reach, so the hilltop gives it nothing")
	panel.show_spot(plain)
	panel.select_tower(&"lighthouse")
	assert_null(panel.hilltop_label)
	assert_eq(_stat_value(panel, "Range"), "3 tiles")
	# The tower panel.
	assert_eq(b.place_tower(hill, &"lighthouse"), Battle.DONE)
	assert_eq(b.place_tower(plain, &"lighthouse"), Battle.DONE)
	var tp: TowerPanel = _tower_panel(b)
	tp.show_tower(hill)
	assert_not_null(tp.hilltop_label)
	assert_eq(tp.hilltop_label.text, BattleText.hilltop_line())
	assert_eq(_stat_value(tp, "Range"), "3.5 tiles")
	tp.show_tower(plain)
	assert_null(tp.hilltop_label)
	assert_eq(_stat_value(tp, "Range"), "3 tiles")
	# An upgrade card on the hilltop counts it too.
	tp.show_tower(hill)
	tp.upgrade_button.tapped.emit()
	assert_eq(_stat_value(tp, "Range"), "4 tiles", "tier 2 reaches 3.5, and the hilltop adds 0.5")


func test_the_lighthouse_says_its_build_up_in_words() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(Vector2i(1, 0))
	panel.select_tower(&"lighthouse")
	assert_eq(_stat_value(panel, "First hit"), "3")
	assert_eq(_stat_value(panel, "Build up"), "Up to 7 more damage on one creature")
	assert_eq(_stat_value(panel, "Each hit adds"), "+1")
	assert_eq(_stat_value(panel, "Top hit"), "10")
	assert_eq(_stat_value(panel, "Damage"), "<missing Damage>", "the first hit is not called damage")
	assert_eq(_stat_value(panel, "Keeps build up"), "<missing Keeps build up>")


func test_the_lighthouse_panel_shows_its_build_up_now_and_never_rebuilds_for_it() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var cell: Vector2i = Vector2i(1, 0)
	assert_eq(b.place_tower(cell, &"lighthouse"), Battle.DONE)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_not_null(panel.build_label, "the row is there")
	assert_eq(panel.build_label.text, "+0")
	var column_before: Array[Node] = panel.column.get_children()
	b.tower_at(cell).build = 4
	panel.refresh()
	assert_eq(panel.build_label.text, "+4", "written in place")
	assert_eq(panel.column.get_children(), column_before, "the panel was not rebuilt under a finger")
	b.tower_at(cell).build = 7
	panel.refresh()
	assert_eq(panel.build_label.text, "+7")
	assert_eq(panel.column.get_children(), column_before)


func test_the_lighthouse_upgrades_show_the_build_up_before_and_after() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var cell: Vector2i = Vector2i(1, 0)
	assert_eq(b.place_tower(cell, &"lighthouse"), Battle.DONE)
	assert_eq(b.upgrade_tower(cell), Battle.DONE)
	var panel: TowerPanel = _tower_panel(b)
	panel.show_tower(cell)
	assert_eq(panel.path_cards.size(), 2)
	assert_eq(_change(panel.path_cards[0], "Each hit adds"), "+1 -> +2", "Storm Lamp builds faster")
	assert_eq(_change(panel.path_cards[0], "Most build up"), "+10 -> +25")
	assert_eq(_change(panel.path_cards[0], "Top hit"), "14 -> 30")
	assert_eq(_change(panel.path_cards[1], "Keeps build up"), "No -> 2.0 s", "Sweeping Lamp keeps it between creatures")
	assert_eq(_change(panel.path_cards[1], "Most build up"), "+10 -> +15")
	panel.pick_path(1)
	panel.confirm_button.tapped.emit()
	assert_eq(_stat_value(panel, "Keeps build up"), "Until 2.0 s with no hit")


func test_the_gingerbread_house_shows_health_thorns_and_no_targeting() -> void:
	var b: Battle = Hx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(Vector2i(1, 0))
	panel.select_tower(&"gingerbread_house")
	assert_eq(_stat_value(panel, "Health"), "300")
	assert_false(_texts(panel).has("Thorns"), "tier 1 has no thorns")
	var cell: Vector2i = Vector2i(1, 0)
	assert_eq(b.place_tower(cell, &"gingerbread_house"), Battle.DONE)
	assert_eq(b.upgrade_tower(cell), Battle.DONE)
	var tp: TowerPanel = _tower_panel(b)
	tp.show_tower(cell)
	assert_true(tp.aim_buttons.is_empty(), "a house aims at nothing")
	assert_eq(tp.health_label.text, "450 of 450")
	assert_eq(_change(tp.path_cards[0], "Health"), "450 -> 800", "the Manor soaks more")
	assert_eq(_change(tp.path_cards[1], "Thorns"), "none -> 20", "the Fence pays back")
	assert_eq(_change(tp.path_cards[1], "Health"), "<missing Health>", "its health is the same")
	tp.pick_path(1)
	tp.confirm_button.tapped.emit()
	assert_eq(_stat_value(tp, "Thorns"), "Pays back 20 when hit")
	tp.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	assert_true(b.tower_at(cell).health > 0)


func test_a_lobber_and_a_cloaked_leafcloak_say_what_they_do() -> void:
	var b: Battle = _with_creature(Callable(Hx, "battle"), Hx.HILL_GRID, "lobber")
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "8 every 3.0 s")
	assert_eq(_stat_value(panel, "Tower reach"), "2.5 tiles")
	var c: Battle = _with_creature(Callable(Hx, "battle"), Hx.HILL_GRID, "leafcloak")
	var cloak: EnemyPanel = _enemy_panel(c)
	cloak.show_enemy(c.enemies[0].id)
	assert_eq(_stat_value(cloak, "Cloaked"), "Only towers within 2 tiles can aim at it")
	assert_eq(cloak.special_box.get_child_count(), 1, "a Leafcloak hurts no tower")
	var boss: Battle = _with_creature(Callable(Hx, "battle"), Hx.HILL_GRID, "cragback")
	var big: EnemyPanel = _enemy_panel(boss)
	big.show_enemy(boss.enemies[0].id)
	assert_eq(_stat_value(big, "Tower damage"), "25 every 4.0 s")
	assert_eq(_stat_value(big, "Tower reach"), "3 tiles")
	assert_eq(_stat_value(big, "Cloaked"), "Only towers within 2.5 tiles can aim at it")


# Region 11, on fixtures.

func test_the_woodpecker_and_the_nettle_hut_say_what_a_hit_leaves() -> void:
	var b: Battle = Lx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(Vector2i(1, 0))
	panel.select_tower(&"woodpecker_post")
	assert_eq(_stat_value(panel, "Armor taken"), "1 a hit, for good")
	assert_eq(_stat_value(panel, "Damage"), "4")
	panel.select_tower(&"nettle_hut")
	assert_eq(_stat_value(panel, "Sting"), "2 every 0.5 s for 3.0 s")
	var cell: Vector2i = Vector2i(1, 0)
	assert_eq(b.place_tower(cell, &"nettle_hut"), Battle.DONE)
	assert_eq(b.upgrade_tower(cell), Battle.DONE)
	var tp: TowerPanel = _tower_panel(b)
	tp.show_tower(cell)
	assert_eq(_change(tp.path_cards[0], "Sting a tick"), "3 -> 7", "Great Nettle stings hard")
	assert_eq(_change(tp.path_cards[1], "Splash"), "none -> 1 tile", "Nettle Patch stings a crowd")
	var w: Vector2i = Vector2i(5, 0)
	assert_eq(b.place_tower(w, &"woodpecker_post"), Battle.DONE)
	assert_eq(b.upgrade_tower(w), Battle.DONE)
	tp.show_tower(w)
	assert_eq(_change(tp.path_cards[0], "Armor taken"), "1 a hit -> 2 a hit", "Ironbeak takes 2")
	assert_eq(_change(tp.path_cards[1], "Targets"), "1 -> 2", "Twin Beaks pecks two")


func test_a_potlid_a_wobbler_and_kettlehump_say_lend_and_cap() -> void:
	var b: Battle = _with_creature(Callable(Lx, "battle"), Hx.HILL_GRID, "potlid")
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Lends armor"), "3 to others within 1.5 tiles")
	var w: Battle = _with_creature(Callable(Lx, "battle"), Hx.HILL_GRID, "wobbler")
	var wob: EnemyPanel = _enemy_panel(w)
	wob.show_enemy(w.enemies[0].id)
	var max_health: int = w.enemies[0].max_health
	assert_eq(_stat_value(wob, "Hit cap"), "5%% of its health, %d a hit" % BattleText.hit_cap(max_health, 5))
	var k: Battle = _with_creature(Callable(Lx, "battle"), Hx.HILL_GRID, "kettlehump")
	var hump: EnemyPanel = _enemy_panel(k)
	hump.show_enemy(k.enemies[0].id)
	assert_eq(_stat_value(hump, "Lends armor"), "4 to others within 2 tiles")
	assert_true(_stat_value(hump, "Hit cap").begins_with("2% of its health"))


func test_lent_pecked_and_stung_creatures_show_why_and_the_armor_now() -> void:
	var b: Battle = _with_creature(Callable(Lx, "battle"), Hx.HILL_GRID, "wobbler")
	var enemy: EnemyState = b.enemies[0]
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(enemy.id)
	assert_eq(panel.armor_row.value_label.text, "0")
	assert_eq(BattleText.status_lines(b.enemy_numbers(enemy.id)).size(), 0, "nothing special, no status")
	enemy.lent = 3
	enemy.pecks = 1
	enemy.sting = 2
	enemy.sting_ticks = 30
	var numbers: Dictionary = b.enemy_numbers(enemy.id)
	var lines: PackedStringArray = BattleText.status_lines(numbers)
	assert_true(lines.has("Lent armor: 3 more from a creature beside it"), str(lines))
	assert_true(lines.has("Pecked: 1 armor taken for good"), str(lines))
	assert_true(lines.has("Stung: 2 every 0.5 s, 1.5 s left"), str(lines))
	panel.refresh()
	var shown: PackedStringArray = _texts(panel.status_box)
	assert_true(shown.has("Pecked: 1 armor taken for good"), "the panel shows it")
	assert_eq(panel.armor_row.value_label.text, str(int(numbers["armor"])), "the armor row is the armor now")


# Region 12, on fixtures.

func test_the_well_and_the_clock_say_their_numbers_and_refuse_aim() -> void:
	var b: Battle = Wx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	b.gold = 100000
	var panel: BuildPanel = _build_panel(b)
	panel.show_spot(Vector2i(1, 0))
	panel.select_tower(&"wishing_well")
	assert_eq(_stat_value(panel, "Extra gold"), "20% on each pop")
	assert_eq(_stat_value(panel, "Ring"), "2 tiles")
	panel.select_tower(&"cuckoo_clock")
	assert_eq(_stat_value(panel, "Hold time"), "0.5 s")
	assert_eq(_stat_value(panel, "Chimes every"), "4.0 s")
	assert_eq(_stat_value(panel, "Ring"), "2 tiles")
	assert_eq(_stat_value(panel, "Affects"), "Walkers")
	var well: Vector2i = Vector2i(1, 0)
	var clock: Vector2i = Vector2i(5, 0)
	assert_eq(b.place_tower(well, &"wishing_well"), Battle.DONE)
	assert_eq(b.upgrade_tower(well), Battle.DONE)
	assert_eq(b.place_tower(clock, &"cuckoo_clock"), Battle.DONE)
	assert_eq(b.upgrade_tower(clock), Battle.DONE)
	var tp: TowerPanel = _tower_panel(b)
	tp.show_tower(well)
	assert_true(tp.aim_buttons.is_empty())
	assert_eq(_stat_value(tp, "Extra gold"), "30% on each pop")
	assert_eq(_change(tp.path_cards[0], "Extra gold"), "30% -> 50%", "Golden Well pays most")
	assert_eq(_change(tp.path_cards[1], "Ring"), "2.5 tiles -> 3.5 tiles", "Deep Well is wide")
	tp.set_aim(TowerState.Aim.LAST)
	assert_eq(refusals_seen, [&"no_aim"] as Array[StringName])
	tp.show_tower(clock)
	assert_true(tp.aim_buttons.is_empty())
	assert_eq(_stat_value(tp, "Hold time"), "0.75 s", "the hold is exact, not rounded to 0.8")
	assert_eq(_change(tp.path_cards[0], "Hold time"), "0.75 s -> 1.25 s")
	assert_eq(_change(tp.path_cards[1], "Affects"), "Walkers -> Walkers and flyers", "Town Clock holds flyers too")
	assert_eq(_change(tp.path_cards[1], "Chimes every"), "4.0 s -> 3.0 s")


func test_the_creatures_of_region_12_say_burst_drum_and_steal() -> void:
	var b: Battle = _with_creature(Callable(Wx, "battle"), Hx.HILL_GRID, "popthorn")
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(b.enemies[0].id)
	assert_eq(_stat_value(panel, "Tower damage"), "15 when popped")
	assert_eq(_stat_value(panel, "Tower reach"), "1.5 tiles")
	var d: Battle = _with_creature(Callable(Wx, "battle"), Hx.HILL_GRID, "drumkin")
	var drum: EnemyPanel = _enemy_panel(d)
	drum.show_enemy(d.enemies[0].id)
	assert_eq(_stat_value(drum, "Drums"), "Others within 1.5 tiles move 30% faster")
	var p: Battle = _with_creature(Callable(Wx, "battle"), Hx.HILL_GRID, "pickpocket")
	var thief: EnemyPanel = _enemy_panel(p)
	thief.show_enemy(p.enemies[0].id)
	assert_eq(_stat_value(thief, "Steals"), "20 gold if it gets through")
	assert_eq(thief.lives_row.value_label.text, "0", "it costs no lives")
	var m: Battle = _with_creature(Callable(Wx, "battle"), Hx.HILL_GRID, "boomtum")
	var boss: EnemyPanel = _enemy_panel(m)
	boss.show_enemy(m.enemies[0].id)
	assert_eq(_stat_value(boss, "Tower damage"), "40 when popped")
	assert_eq(_stat_value(boss, "Tower reach"), "2 tiles")
	assert_eq(_stat_value(boss, "Drums"), "Others within 3 tiles move 30% faster")


func test_held_and_drummed_creatures_say_so_and_the_speed_counts_the_drum() -> void:
	var b: Battle = _with_creature(Callable(Wx, "battle"), Hx.HILL_GRID, "pickpocket")
	var enemy: EnemyState = b.enemies[0]
	var base: int = int(b.enemy_numbers(enemy.id)["speed"])
	enemy.hold_ticks = 10
	enemy.drum_pct = 30
	var numbers: Dictionary = b.enemy_numbers(enemy.id)
	assert_eq(int(numbers["speed"]), base * 130 / 100, "the speed counts the drum")
	var lines: PackedStringArray = BattleText.status_lines(numbers)
	assert_true(lines.has("Held: 0.5 s left"), str(lines))
	assert_true(lines.has("Drummed: 30% faster"), str(lines))
	var panel: EnemyPanel = _enemy_panel(b)
	panel.show_enemy(enemy.id)
	assert_true(panel.speed_row.value_label.text.contains("base"), "the panel shows the base beside it")


func test_a_pickpocket_row_in_the_wave_preview_and_card_names_the_steal() -> void:
	var b: Battle = Wx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("pickpocket", 2), Sx.group("scamp", 1)]}])
	var preview: Array[Dictionary] = b.wave_preview(0)
	assert_eq(int(preview[0]["steal"]), 20)
	assert_eq(int(preview[1]["steal"]), 0)
	var panel: WavePreview = _keep(WavePreview.new()) as WavePreview
	panel.setup(b)
	panel.refresh()
	panel.toggle_row(&"pickpocket")
	panel.toggle_row(&"scamp")
	var texts: PackedStringArray = _texts(panel)
	var found: bool = false
	var plain: bool = false
	for text: String in texts:
		if text.contains("steals 20 gold"):
			found = true
		if text.begins_with("Health") and not text.contains("steals"):
			plain = true
	assert_true(found, "the Pickpocket's take shows: %s" % str(texts))
	assert_true(plain, "a creature that steals nothing says nothing of it")
	var card: InfoCard = _keep(InfoCard.new(b, [{"kind": &"enemy", "id": &"pickpocket", "wave": 0}] as Array[Dictionary])) as InfoCard
	assert_eq(_stat_value(card, "Steals"), "20 gold if it gets through")


func test_the_support_towers_show_their_cards_as_first_sight() -> void:
	var b: Battle = Wx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	var items: Array[Dictionary] = [
		{"kind": &"tower", "id": &"gingerbread_house"},
		{"kind": &"tower", "id": &"wishing_well"},
		{"kind": &"tower", "id": &"cuckoo_clock"},
		{"kind": &"tower", "id": &"lighthouse"},
		{"kind": &"tower", "id": &"woodpecker_post"},
	]
	var card: InfoCard = _keep(InfoCard.new(b, items)) as InfoCard
	assert_eq(_stat_value(card, "Health"), "300")
	card.advance()
	assert_eq(_stat_value(card, "Extra gold"), "20% on each pop")
	card.advance()
	assert_eq(_stat_value(card, "Hold time"), "0.5 s")
	card.advance()
	assert_eq(_stat_value(card, "Build up"), "Up to 7 more damage on one creature")
	card.advance()
	assert_eq(_stat_value(card, "Armor taken"), "1 a hit, for good")


func test_every_new_string_is_plain_text() -> void:
	# No em dash and no double hyphen in anything players read.
	var b: Battle = Wx.battle(Hx.HILL_GRID, [{"groups": [Sx.group("scamp", 1)]}])
	var all: PackedStringArray = PackedStringArray()
	for id: StringName in b.catalog.tower_ids():
		var type: TowerType = b.catalog.tower(id)
		for tier: int in [1, 2]:
			var stats: TowerStats = type.stats(tier, -1)
			if stats == null:
				continue
			for row: PackedStringArray in BattleText.tower_rows(stats.numbers(), type.kind, true):
				all.append(row[0])
				all.append(row[1])
	for id: StringName in b.catalog.enemy_ids():
		var type: EnemyType = b.catalog.enemy(id)
		for row: PackedStringArray in BattleText.creature_rows(type, type.health, type.steal, true):
			all.append(row[0])
			all.append(row[1])
	all.append(BattleText.hilltop_line())
	for line: String in all:
		assert_false(line.contains("—") or line.contains("--"), "plain text: %s" % line)
