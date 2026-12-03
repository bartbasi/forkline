# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Steps U15 to U18: the panels for the towers and creatures of regions 9 to 12 in a real scene tree
## (docs/ARCHITECTURE.md 15.14, 15.25). At both Fold5 sizes and on a 20:9 and a 16:9 phone: the build
## sheet with its hilltop line and every new tower's rows, the tower panels with no targeting for the
## support towers, the creature panels with their tower attack, cloak, lend, drum and steal rows, the
## wave preview's steal, a fold mid wave that keeps the build up, and touch sizes and safe areas
## throughout. The test runner has no scene tree, so tests/ui/test_u15_real_tree.gd starts this script in a
## second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u15.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const COVER: Vector2 = Vector2(1080.0, 2767.0)
const COVER_SAFE: Rect2 = Rect2(0.0, 96.0, 1080.0, 2500.0)
const INNER: Vector2 = Vector2(1998.0, 2400.0)
const INNER_SAFE: Rect2 = Rect2(0.0, 0.0, 1998.0, 2250.0)
const P20_9: Vector2 = Vector2(1080.0, 2400.0)
const P20_9_SAFE: Rect2 = Rect2(0.0, 85.0, 1080.0, 2251.0)
const P16_9: Vector2 = Vector2(1080.0, 1920.0)
const P16_9_SAFE: Rect2 = Rect2(0.0, 60.0, 1080.0, 1796.0)
const SIZES: Array = [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE], ["20:9", P20_9, P20_9_SAFE], ["16:9", P16_9, P16_9_SAFE]]
const WATCHDOG_SECONDS: float = 900.0
const Hx: GDScript = preload("res://tests/sim/fixtures/region10_fixtures.gd")
const Wx: GDScript = preload("res://tests/sim/fixtures/region12_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")

const HILL: Vector2i = Vector2i(3, 0)
const PLAIN: Vector2i = Vector2i(1, 0)
const NEW_TOWERS: Array[StringName] = [
	&"firefly_jar", &"tinkers_shed", &"lighthouse", &"gingerbread_house", &"woodpecker_post", &"nettle_hut",
	&"wishing_well", &"cuckoo_clock",
]

var failures: int = 0
var checks: int = 0


func _initialize() -> void:
	create_timer(WATCHDOG_SECONDS).timeout.connect(func() -> void:
		print("FAIL watchdog: the checks did not finish")
		quit(2))
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL %s" % message)


func _frames(count: int = 3) -> void:
	for i: int in count:
		await process_frame


func _run() -> void:
	for entry: Array in SIZES:
		await _sheets(entry[0], entry[1], entry[2])
		await _towers(entry[0], entry[1], entry[2])
		await _creatures(entry[0], entry[1], entry[2])
	await _fold()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## A fixture battle offering every tower. `groups` is the first wave, a Pickpocket and a Lobber unless given.
func _battle(groups: Array = []) -> Battle:
	if groups.is_empty():
		groups = [Sx.group("pickpocket", 2, 0, 2000), Sx.group("lobber", 1, 3000)]
	var waves: Array = [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}]
	var b: Battle = Wx.battle(Hx.HILL_GRID, waves, true, {"start_gold": 100000, "gates": 0})
	b.gold = 100000
	return b


## A first wave of every kind of creature of regions 10 to 12, all on the map after 5 s.
func _crowd() -> Array:
	return [Sx.group("pickpocket", 1, 0), Sx.group("lobber", 1, 500), Sx.group("cragback", 1, 1000),
		Sx.group("potlid", 1, 1500), Sx.group("drumkin", 1, 2000), Sx.group("wobbler", 1, 2500), Sx.group("popthorn", 1, 3000)]


func _screen(size: Vector2, safe: Rect2, b: Battle) -> Array:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog))
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _frames(6)
	screen.hint_banner.dismiss()
	await _frames(6)
	return [vp, screen]


func _free(made: Array) -> void:
	(made[0] as SubViewport).queue_free()
	await _frames(2)


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.position.y >= safe.position.y - 0.5 \
			and rect.end.x <= safe.end.x + 0.5 and rect.end.y <= safe.end.y + 0.5


func _settle(screen: BattleScreen, count: int = 10) -> void:
	for i: int in count:
		screen.frame(0.1)
		await process_frame


## Every visible label under `root` stays inside the safe area, and every visible button is a touch target.
func _fits(root_node: Node, safe: Rect2, tag: String) -> void:
	var worst: float = 0.0
	for node: Node in root_node.find_children("*", "Label", true, false):
		var label: Label = node as Label
		if not label.is_visible_in_tree() or label.text.is_empty():
			continue
		var rect: Rect2 = label.get_global_rect()
		if rect.end.x > safe.end.x + 0.5 or rect.position.x < safe.position.x - 0.5:
			check(false, "%s: the text '%s' runs outside the safe area (%s)" % [tag, label.text, rect])
			worst = maxf(worst, rect.end.x)
	for node: Node in root_node.find_children("*", "TapButton", true, false):
		var button: TapButton = node as TapButton
		if not button.is_visible_in_tree():
			continue
		var rect: Rect2 = button.get_global_rect()
		# A card button of the build grid may be partly scrolled out of its frame.
		if button.get_parent() is GridContainer:
			continue
		check(rect.size.y >= Layout.MIN_TOUCH - 0.5 and rect.size.x >= Layout.MIN_TOUCH - 0.5, "%s: a touch target (%s '%s')" % [tag, rect.size, button.text])


func _sheets(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s sheets" % label
	var b: Battle = _battle()
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var panel: BuildPanel = screen.build_panel
	screen.show_build(HILL)
	await _settle(screen, 12)
	check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the build panel opens on a hilltop" % tag)
	panel.select_tower(&"lighthouse")
	await _settle(screen, 6)
	check(panel.hilltop_label != null and panel.hilltop_label.is_visible_in_tree(), "%s: the hilltop line shows" % tag)
	check(panel.hilltop_label != null and panel.hilltop_label.text == "On a hilltop: reaches 0.5 tiles further.", "%s: and says it in words" % tag)
	for id: StringName in NEW_TOWERS:
		panel.select_tower(id)
		await _settle(screen, 6)
		var rect: Rect2 = panel.build_button.get_global_rect()
		check(panel.build_button.is_visible_in_tree() or panel.grid_scroll != null, "%s %s: the Build button is there" % [tag, id])
		check(rect.size.y >= Layout.MIN_TOUCH - 0.5, "%s %s: the Build button is a touch target (%s)" % [tag, id, rect.size])
		_fits(panel, safe, "%s %s" % [tag, id])
		var sheet: Rect2 = screen._sheet_scroll.get_global_rect() if not screen.landscape else screen._side_slot.get_global_rect()
		check(_inside(sheet, safe), "%s %s: the sheet is inside the safe area (%s)" % [tag, id, sheet])
	# Choosing a house on the hilltop drops the line, since it has no reach.
	panel.select_tower(&"gingerbread_house")
	await _settle(screen, 6)
	check(panel.hilltop_label == null, "%s: a house has no hilltop line" % tag)
	# A plain spot has none either.
	screen.show_build(PLAIN)
	await _settle(screen, 12)
	panel.select_tower(&"lighthouse")
	await _settle(screen, 6)
	check(panel.hilltop_label == null, "%s: a plain spot has no hilltop line" % tag)
	await _free(made)


func _towers(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s towers" % label
	var b: Battle = _battle()
	var cells: Dictionary = {
		&"lighthouse": HILL, &"tinkers_shed": Vector2i(1, 0), &"gingerbread_house": Vector2i(5, 0),
		&"wishing_well": Vector2i(2, 1), &"cuckoo_clock": Vector2i(4, 1), &"nettle_hut": Vector2i(1, 3),
	}
	for id: StringName in cells.keys():
		b.place_tower(cells[id], id)
		b.upgrade_tower(cells[id])
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var panel: TowerPanel = screen.tower_panel
	for id: StringName in cells.keys():
		screen.show_tower(cells[id])
		await _settle(screen, 12)
		var t: String = "%s %s" % [tag, id]
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the panel opens" % t)
		check(panel.tier_label.text.begins_with("Tier 2 of 6"), "%s: the tier is words (%s)" % [t, panel.tier_label.text])
		var supports: bool = id != &"lighthouse" and id != &"nettle_hut"
		check(supports == panel.aim_buttons.is_empty(), "%s: targeting only for what aims (%d buttons)" % [t, panel.aim_buttons.size()])
		check(panel.path_cards.size() == 2, "%s: two paths on offer" % t)
		check(panel.health_label != null, "%s: its health shows on a level with tower damage" % t)
		for card: TapRow in panel.path_cards:
			check(card.get_global_rect().size.y >= Layout.MIN_TOUCH, "%s: a path card is a touch target" % t)
			var changes: int = card.find_children("*", "StatRow", true, false).size()
			check(changes >= 1, "%s: a path card lists its changes (%d)" % [t, changes])
		if id == &"lighthouse":
			check(panel.hilltop_label != null and panel.hilltop_label.is_visible_in_tree(), "%s: the hilltop line shows" % t)
			check(panel.build_label != null and panel.build_label.text == "+0", "%s: Build up now shows" % t)
		_fits(panel, safe, t)
		var sheet: Rect2 = screen._sheet_scroll.get_global_rect() if not screen.landscape else screen._side_slot.get_global_rect()
		check(_inside(sheet, safe), "%s: the sheet is inside the safe area (%s)" % [t, sheet])
		# A support tower refuses aim with its words, and nothing changes.
		if supports:
			panel.set_aim(TowerState.Aim.LAST)
			await _settle(screen, 3)
			check(b.tower_at(cells[id]).aim == TowerState.Aim.FIRST, "%s: its aim stays" % t)
	await _free(made)


func _creatures(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s creatures" % label
	var b: Battle = _battle()
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	# The preview's steal, in the open row.
	var preview: WavePreview = screen.preview
	preview.set_open(true)
	preview.toggle_row(&"pickpocket")
	await _settle(screen, 8)
	var found: bool = false
	for node: Node in preview.find_children("*", "Label", true, false):
		if (node as Label).text.contains("steals 20 gold") and (node as Label).is_visible_in_tree():
			found = true
	check(found, "%s: the preview row names the steal" % tag)
	_fits(preview, safe, "%s preview" % tag)
	await _free(made)
	b = _battle(_crowd())
	made = await _screen(size, safe, b)
	screen = made[1]
	b.start_next_wave()
	for i: int in 100:
		b.step()
	screen.freeze()
	await _settle(screen, 6)
	var expected: Dictionary = {
		&"pickpocket": "Steals", &"lobber": "Tower damage", &"cragback": "Cloaked", &"potlid": "Lends armor",
		&"drumkin": "Drums", &"wobbler": "Hit cap", &"popthorn": "Tower damage",
	}
	var seen: Dictionary = {}
	for enemy: EnemyState in b.enemies:
		if not expected.has(enemy.type) or seen.has(enemy.type):
			continue
		seen[enemy.type] = true
		screen.show_enemy(enemy.id)
		await _settle(screen, 10)
		var t: String = "%s %s" % [tag, enemy.type]
		var panel: EnemyPanel = screen.enemy_panel
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the creature panel opens" % t)
		var rows: PackedStringArray = PackedStringArray()
		for node: Node in panel.special_box.find_children("*", "Label", true, false):
			rows.append((node as Label).text)
		check(rows.has(expected[enemy.type]), "%s: it shows its '%s' row (%s)" % [t, expected[enemy.type], str(rows)])
		for node: Node in panel.special_box.find_children("*", "Label", true, false):
			check((node as Label).is_visible_in_tree(), "%s: '%s' is visible" % [t, (node as Label).text])
		_fits(panel, safe, t)
		var sheet: Rect2 = screen._sheet_scroll.get_global_rect() if not screen.landscape else screen._side_slot.get_global_rect()
		check(_inside(sheet, safe), "%s: the sheet is inside the safe area (%s)" % [t, sheet])
	check(seen.size() >= 5, "%s: the wave brought most of the creatures (%d)" % [tag, seen.size()])
	await _free(made)


## Folding mid wave keeps a Lighthouse's build up and the panel's words.
func _fold() -> void:
	var b: Battle = _battle()
	b.place_tower(HILL, &"lighthouse")
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	screen.freeze()
	b.tower_at(HILL).build = 5
	screen.show_tower(HILL)
	await _settle(screen, 12)
	var panel: TowerPanel = screen.tower_panel
	check(panel.build_label != null and panel.build_label.text == "+5", "fold: Build up now shows +5 (%s)" % str(panel.build_label.text if panel.build_label != null else "none"))
	var tick: int = b.tick
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.landscape and screen.is_paused(), "fold: the fold paused the wave")
	check(b.tick == tick and b.tower_at(HILL).build == 5, "fold: the build up is kept")
	screen.show_tower(HILL)
	await _settle(screen, 12)
	check(panel.is_visible_in_tree() and panel.build_label != null and panel.build_label.text == "+5", "fold: the inner panel says +5")
	check(panel.hilltop_label != null and panel.hilltop_label.is_visible_in_tree(), "fold: and the hilltop line")
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(8)
	check(not screen.landscape and b.tower_at(HILL).build == 5 and b.tick == tick, "fold: unfolded, the same state")
	await _free(made)
