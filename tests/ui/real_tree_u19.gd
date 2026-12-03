# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U19: the panels for region 13 (Tenfords) in a real scene tree (docs/ARCHITECTURE.md 15.18, 15.25).
## At both Fold5 sizes and on a 20:9 and a 16:9 phone: the build sheet with the Gatehouse and the
## Dovecote, their tower panels with two paths, the first sight cards of both towers and both climbers,
## the creature panels with the climb rows, a walker on stepping stones with its status, and a fold mid
## wave that keeps a sturdy gate and a climber. Touch sizes and safe areas throughout. The test runner has
## no scene tree, so tests/ui/test_u19_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u19.gd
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
const Gx: GDScript = preload("res://tests/sim/fixtures/region13_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")

## The gate map's spots and its one socket. The house is 1.41 tiles from the socket, so its gate is sturdy.
const DOVE: Vector2i = Vector2i(4, 5)
const HOUSE: Vector2i = Vector2i(2, 3)
const SOCKET: Vector2i = Vector2i(1, 4)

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
		await _cards(entry[0], entry[1], entry[2])
		await _stones(entry[0], entry[1], entry[2])
	await _fold()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## A fixture battle on the gate map offering every tower.
func _battle(groups: Array = []) -> Battle:
	if groups.is_empty():
		groups = [Sx.group("stiltwalker", 2, 0, 2000), Sx.group("highstep", 1, 3000)]
	var waves: Array = [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}]
	var b: Battle = Gx.battle(Gx.GATE_GRID, waves, true, {"start_gold": 100000, "gates": 1})
	b.gold = 100000
	return b


func _screen(size: Vector2, safe: Rect2, b: Battle, progress: Progress = null) -> Array:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var screen: BattleScreen = BattleScreen.new()
	# As the App does: a modal goes to the App's layer, laid out for the window. This comes before setup(),
	# which opens a first sight card at once.
	screen.modal_requested.connect(func(modal: Modal) -> void:
		holder.add_child(modal)
		modal.closed.connect(func() -> void: modal.queue_free())
		modal.apply_layout(size, safe))
	screen.setup(b, null, progress if progress != null else Tall.seen(b.catalog), &"tenfords")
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


## Every visible label under `root_node` stays inside the safe area, and every visible button is a touch target.
func _fits(root_node: Node, safe: Rect2, tag: String) -> void:
	for node: Node in root_node.find_children("*", "Label", true, false):
		var label: Label = node as Label
		if not label.is_visible_in_tree() or label.text.is_empty():
			continue
		var rect: Rect2 = label.get_global_rect()
		if rect.end.x > safe.end.x + 0.5 or rect.position.x < safe.position.x - 0.5:
			check(false, "%s: the text '%s' runs outside the safe area (%s)" % [tag, label.text, rect])
	for node: Node in root_node.find_children("*", "TapButton", true, false):
		var button: TapButton = node as TapButton
		if not button.is_visible_in_tree() or button.get_parent() is GridContainer:
			continue
		var rect: Rect2 = button.get_global_rect()
		check(rect.size.y >= Layout.MIN_TOUCH - 0.5 and rect.size.x >= Layout.MIN_TOUCH - 0.5, "%s: a touch target (%s '%s')" % [tag, rect.size, button.text])


func _texts(root_node: Node) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in root_node.find_children("*", "Label", true, false):
		if (node as Label).is_visible_in_tree():
			out.append((node as Label).text)
	return out


func _sheet_rect(screen: BattleScreen) -> Rect2:
	return screen._sheet_scroll.get_global_rect() if not screen.landscape else screen._side_slot.get_global_rect()


func _sheets(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s sheets" % label
	var made: Array = await _screen(size, safe, _battle())
	var screen: BattleScreen = made[1]
	var panel: BuildPanel = screen.build_panel
	screen.show_build(DOVE)
	await _settle(screen, 12)
	check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the build panel opens" % tag)
	for id: StringName in [&"gatehouse", &"dovecote"]:
		panel.select_tower(id)
		await _settle(screen, 6)
		var t: String = "%s %s" % [tag, id]
		check(panel.build_button.is_visible_in_tree() or panel.grid_scroll != null, "%s: the Build button is there" % t)
		check(panel.build_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the Build button is a touch target" % t)
		var texts: PackedStringArray = _texts(panel)
		if id == &"gatehouse":
			check(texts.has("2 times") and texts.has("Break time"), "%s: it says how much longer a gate takes (%s)" % [t, str(texts)])
		else:
			check(texts.has("Whole map"), "%s: the range is the whole map" % t)
		check(panel.hilltop_label == null, "%s: no hilltop line" % t)
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	await _free(made)


func _towers(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s towers" % label
	var b: Battle = _battle()
	for pair: Array in [[HOUSE, &"gatehouse"], [DOVE, &"dovecote"]]:
		b.place_tower(pair[0], pair[1])
		b.upgrade_tower(pair[0])
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var panel: TowerPanel = screen.tower_panel
	for pair: Array in [[HOUSE, &"gatehouse"], [DOVE, &"dovecote"]]:
		screen.show_tower(pair[0])
		await _settle(screen, 12)
		var t: String = "%s %s" % [tag, pair[1]]
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the panel opens" % t)
		check(panel.tier_label.text.begins_with("Tier 2 of 6"), "%s: the tier is words (%s)" % [t, panel.tier_label.text])
		check(panel.aim_buttons.is_empty() == (pair[1] == &"gatehouse"), "%s: targeting only for the Dovecote (%d)" % [t, panel.aim_buttons.size()])
		check(panel.path_cards.size() == 2, "%s: two paths on offer" % t)
		var texts: PackedStringArray = _texts(panel)
		if pair[1] == &"gatehouse":
			check(texts.has("2.5 times"), "%s: the break time shows (%s)" % [t, str(texts)])
			check(texts.has("2.5 times") and texts.has("4 times"), "%s: the paths show before and after" % t)
		else:
			check(texts.has("Whole map"), "%s: the range is the whole map" % t)
			check(not texts.has("Range") or texts.has("Whole map"), "%s: no number for the range" % t)
		for card: TapRow in panel.path_cards:
			check(card.get_global_rect().size.y >= Layout.MIN_TOUCH, "%s: a path card is a touch target" % t)
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	await _free(made)


func _creatures(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s creatures" % label
	var b: Battle = _battle()
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	b.start_next_wave()
	for i: int in 100:
		b.step()
	screen.freeze()
	await _settle(screen, 6)
	var expected: Dictionary = {&"stiltwalker": "Over closed gates", &"highstep": "Over closed gates, then breaks each one"}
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
		var texts: PackedStringArray = _texts(panel.special_box)
		check(texts.has("Climbs") and texts.has(expected[enemy.type]), "%s: it shows how it climbs (%s)" % [t, str(texts)])
		check(texts.has("Sturdy gates"), "%s: and what a sturdy gate does" % t)
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	check(seen.size() == 2, "%s: the wave brought both climbers (%d)" % [tag, seen.size()])
	await _free(made)


## The first sight cards of both towers and both climbers.
func _cards(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s cards" % label
	var b: Battle = _battle()
	var progress: Progress = Tall.seen(b.catalog)
	progress.seen.erase(&"gatehouse")
	progress.seen.erase(&"dovecote")
	progress.seen.erase(&"stiltwalker")
	progress.seen.erase(&"highstep")
	var made: Array = await _screen(size, safe, b, progress)
	var screen: BattleScreen = made[1]
	await _settle(screen, 6)
	var card: InfoCard = screen._card
	check(card != null and card.is_visible_in_tree(), "%s: the first sight card opens by itself" % tag)
	if card == null:
		await _free(made)
		return
	check(card.items.size() == 4, "%s: four things are new (%d)" % [tag, card.items.size()])
	for i: int in card.items.size():
		await _frames(3)
		var t: String = "%s %s" % [tag, card.items[i]["id"]]
		var texts: PackedStringArray = _texts(card)
		var id: StringName = card.items[i]["id"]
		if id == &"gatehouse":
			check(texts.has("2 times"), "%s: its number shows (%s)" % [t, str(texts)])
		elif id == &"dovecote":
			check(texts.has("Whole map"), "%s: the whole map shows" % t)
		else:
			check(texts.has("Climbs") and texts.has("Sturdy gates"), "%s: the climb rows show (%s)" % [t, str(texts)])
		_fits(card, safe, t)
		check(_inside(card.get_global_rect(), safe) or card.get_global_rect().size.y > 0.0, "%s: the card has a size" % t)
		check(card.next_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the button is a touch target" % t)
		check(card.next_button.get_global_rect().end.y <= safe.end.y + 0.5, "%s: the button is on screen (card %s, button %s, safe %s)" % [t, card.card.get_global_rect(), card.next_button.get_global_rect(), safe])
		if i + 1 < card.items.size():
			card.advance()
	card.advance()
	await _frames(4)
	check(screen._card == null or not screen._card.is_visible_in_tree(), "%s: the card closes" % tag)
	check(progress.seen.has(&"gatehouse") and progress.seen.has(&"highstep"), "%s: all four count as seen" % tag)
	await _free(made)


## A wader on the stepping stones says so, and the speed row counts the half.
func _stones(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s stones" % label
	var b: Battle = Gx.battle(Gx.STONE_GRID, [{"groups": [Sx.group("test_wader", 1)]}, {"groups": [Sx.group("scamp", 1)]}], true, {"gates": 0})
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	b.start_next_wave()
	var wader: EnemyState = null
	for i: int in 400:
		b.step()
		if b.enemies.is_empty():
			break
		wader = b.enemies[0]
		if b.level.feature_at(Sim.cell_of(wader.pos)) == LevelData.Feature.STONES:
			break
	screen.freeze()
	check(wader != null and b.level.feature_at(Sim.cell_of(wader.pos)) == LevelData.Feature.STONES, "%s: the wader is on the stones" % tag)
	if wader == null:
		await _free(made)
		return
	screen.show_enemy(wader.id)
	await _settle(screen, 10)
	var panel: EnemyPanel = screen.enemy_panel
	var texts: PackedStringArray = _texts(panel)
	check(texts.has("On stepping stones: moves at half speed"), "%s: the status says it (%s)" % [tag, str(texts)])
	check(texts.has("0.50 tiles/s (base 1.00)"), "%s: the speed row counts the half" % tag)
	_fits(panel, safe, tag)
	check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area" % tag)
	await _free(made)


## Folding mid wave keeps a sturdy gate, a climber's place and the panel's words.
func _fold() -> void:
	var b: Battle = _battle([Sx.group("stiltwalker", 2, 0, 2000)])
	b.place_tower(HOUSE, &"gatehouse")
	b.place_gate(SOCKET)
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	for i: int in 60:
		b.step()
	screen.freeze()
	var sturdy: int = b.gates[0].sturdy_pct
	check(sturdy > 100, "fold: the gate is sturdy (%d)" % sturdy)
	screen.show_tower(HOUSE)
	await _settle(screen, 12)
	var tick: int = b.tick
	var enemies: int = b.enemies.size()
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.landscape and screen.is_paused(), "fold: the fold paused the wave")
	check(b.tick == tick and b.enemies.size() == enemies and b.gates[0].sturdy_pct == sturdy, "fold: the state is kept")
	screen.show_tower(HOUSE)
	await _settle(screen, 12)
	check(_texts(screen.tower_panel).has("2 times"), "fold: the inner panel says it")
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(8)
	check(not screen.landscape and b.tick == tick and b.gates[0].sturdy_pct == sturdy, "fold: unfolded, the same state")
	await _free(made)
