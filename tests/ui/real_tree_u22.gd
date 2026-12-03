# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U22: the panels for region 16 (Dawnreach) in a real scene tree (docs/ARCHITECTURE.md 15.18, 15.25).
## At both Fold5 sizes and on a 20:9 and a 16:9 phone: the build sheet with the Rooster Coop and the Treehouse,
## their tower panels with two paths and the Treehouse's growth written in place, the first sight cards of both
## towers and both creatures, the panels of a hurt Fluffle and Old Midnight, and a fold mid wave that keeps a
## Fluffle's count. Touch sizes and safe areas throughout. The test runner has no scene tree, so
## tests/ui/test_u22_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u22.gd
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
const Hx: GDScript = preload("res://tests/sim/fixtures/region16_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")

## The row map (7 by 8): a road down column 0 and along row 2 to the base. A spot for a Rooster Coop, one for a
## Treehouse, and a spot to spare.
const COOP: Vector2i = Vector2i(3, 1)
const TREE: Vector2i = Vector2i(4, 3)
const SPARE: Vector2i = Vector2i(2, 3)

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
	await _fold()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## A fixture battle on the row map offering every tower.
func _battle(groups: Array = []) -> Battle:
	if groups.is_empty():
		groups = [Sx.group("fluffle", 2, 0, 1000), Sx.group("old_midnight", 1, 4000)]
	var waves: Array = [{"groups": groups}, {"groups": [Sx.group("scamp", 3)]}]
	var b: Battle = Hx.battle(Rx.ROW_GRID, waves, true, {"start_gold": 100000})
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
	screen.setup(b, null, progress if progress != null else Tall.seen(b.catalog), &"dawnreach")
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
	screen.show_build(SPARE)
	await _settle(screen, 12)
	check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the build panel opens" % tag)
	for id: StringName in [&"rooster_coop", &"treehouse"]:
		panel.select_tower(id)
		await _settle(screen, 6)
		var t: String = "%s %s" % [tag, id]
		check(panel.build_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the Build button is a touch target" % t)
		var texts: PackedStringArray = _texts(panel)
		if id == &"rooster_coop":
			check(texts.has("The walker with the most health in its ring") and texts.has("A boss or a flyer") and texts.has("Crows every"), "%s: it says what it does (%s)" % [t, str(texts)])
			check(not texts.has("Damage"), "%s: no damage row" % t)
		else:
			check(texts.has("Grows by") and texts.has("Most growth") and texts.has("It is at full health as a wave ends"), "%s: the growth shows (%s)" % [t, str(texts)])
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	await _free(made)


func _towers(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s towers" % label
	var b: Battle = _battle()
	for pair: Array in [[COOP, &"rooster_coop"], [TREE, &"treehouse"]]:
		b.place_tower(pair[0], pair[1])
		b.upgrade_tower(pair[0])
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var panel: TowerPanel = screen.tower_panel
	for pair: Array in [[COOP, &"rooster_coop"], [TREE, &"treehouse"]]:
		screen.show_tower(pair[0])
		await _settle(screen, 12)
		var t: String = "%s %s" % [tag, pair[1]]
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the panel opens" % t)
		check(panel.tier_label.text.begins_with("Tier 2 of 6"), "%s: the tier is words (%s)" % [t, panel.tier_label.text])
		check(panel.aim_buttons.is_empty() == (pair[1] == &"rooster_coop"), "%s: targeting only for the Treehouse (%d)" % [t, panel.aim_buttons.size()])
		check(panel.path_cards.size() == 2, "%s: two paths on offer" % t)
		var texts: PackedStringArray = _texts(panel)
		if pair[1] == &"rooster_coop":
			check(texts.has("15.0 s") and texts.has("10.0 s") and texts.has("2.5 tiles"), "%s: the beat shows now and on the Loud Rooster (%s)" % [t, str(texts)])
			check(texts.has("Sent at once"), "%s: how many go home shows on the Dawn Chorus path" % t)
		else:
			check(texts.has("Growth now") and texts.has("0%") and texts.has("100%"), "%s: the growth shows now and on the Mighty Oak (%s)" % [t, str(texts)])
		for card: TapRow in panel.path_cards:
			check(card.get_global_rect().size.y >= Layout.MIN_TOUCH, "%s: a path card is a touch target" % t)
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	# The growth is written in place: the panel is not rebuilt under a finger.
	screen.show_tower(TREE)
	await _settle(screen, 8)
	var label_node: Label = panel.growth_label
	check(label_node != null and label_node.text == "0%", "%s: Growth now starts at 0%%" % tag)
	b.tower_at(TREE).growth = 20
	await _settle(screen, 6)
	check(panel.growth_label == label_node and label_node.text == "20%", "%s: Growth now is written in place (%s)" % [tag, label_node.text if label_node != null else "none"])
	await _free(made)


## The panels of a hurt Fluffle and of Old Midnight, and Old Midnight wrapped in night.
func _creatures(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s creatures" % label
	var b: Battle = _battle([Sx.group("fluffle", 1), Sx.group("old_midnight", 1, 500)])
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	b.start_next_wave()
	for i: int in 60:
		b.step()
	var fluffle: EnemyState = null
	var boss: EnemyState = null
	for enemy: EnemyState in b.enemies:
		if enemy.type == &"fluffle" and fluffle == null:
			fluffle = enemy
		elif enemy.type == &"old_midnight":
			boss = enemy
	check(fluffle != null and boss != null, "%s: both are on the map" % tag)
	screen.freeze()
	await _settle(screen, 6)
	if fluffle != null:
		fluffle.health = 30
		fluffle.calm_ticks = 20
		screen.show_enemy(fluffle.id)
		await _settle(screen, 10)
		var panel: EnemyPanel = screen.enemy_panel
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the Fluffle panel opens" % tag)
		var texts: PackedStringArray = _texts(panel)
		check(texts.has("Back to full health after 3.0 s with no damage"), "%s: it says how it fluffs (%s)" % [tag, str(texts)])
		check(texts.has("Fluffing back to full health in 2.0 s if left alone"), "%s: it says the count (%s)" % [tag, str(texts)])
		_fits(panel, safe, "%s fluffle" % tag)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area" % tag)
	if boss != null:
		screen.show_enemy(boss.id)
		await _settle(screen, 10)
		var texts: PackedStringArray = _texts(screen.enemy_panel)
		check(texts.has("25 every 6.0 s") and texts.has("In night for 2.0 s every 10.0 s, out of reach") and texts.has("Fluffle, 2 every 8.0 s"), "%s: Old Midnight says what it does (%s)" % [tag, str(texts)])
		_fits(screen.enemy_panel, safe, "%s boss" % tag)
		check(_inside(_sheet_rect(screen), safe), "%s: the boss sheet is inside the safe area" % tag)
		boss.out_of_reach = true
		boss.dig_ticks = 30
		await _settle(screen, 6)
		var night: bool = false
		for text: String in _texts(screen.enemy_panel):
			night = night or text.begins_with("Wrapped in night: out of reach for ")
		check(night, "%s: it says it is wrapped in night" % tag)
		_fits(screen.enemy_panel, safe, "%s night" % tag)
	await _free(made)


## The first sight cards of both towers and both creatures.
func _cards(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s cards" % label
	var b: Battle = _battle([Sx.group("fluffle", 2), Sx.group("old_midnight", 1, 2000)])
	var progress: Progress = Tall.seen(b.catalog)
	for id: StringName in [&"rooster_coop", &"treehouse", &"fluffle", &"old_midnight"]:
		progress.seen.erase(id)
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
		var id: StringName = card.items[i]["id"]
		var t: String = "%s %s" % [tag, id]
		var texts: PackedStringArray = _texts(card)
		if id == &"rooster_coop":
			check(texts.has("The walker with the most health in its ring"), "%s: it says what it does (%s)" % [t, str(texts)])
		elif id == &"treehouse":
			check(texts.has("Grows by") and texts.has("It is at full health as a wave ends"), "%s: the growth shows" % t)
		elif id == &"fluffle":
			check(texts.has("Fluffs"), "%s: it says it fluffs" % t)
		else:
			check(texts.has("Vanishes") and texts.has("Calls") and texts.has("Tower damage"), "%s: the boss says what it does" % t)
		_fits(card, safe, t)
		check(card.next_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the button is a touch target" % t)
		check(card.next_button.get_global_rect().end.y <= safe.end.y + 0.5, "%s: the button is on screen (card %s, button %s, safe %s)" % [t, card.card.get_global_rect(), card.next_button.get_global_rect(), safe])
		if i + 1 < card.items.size():
			card.advance()
	card.advance()
	await _frames(4)
	check(screen._card == null or not screen._card.is_visible_in_tree(), "%s: the card closes" % tag)
	check(progress.seen.has(&"rooster_coop") and progress.seen.has(&"old_midnight"), "%s: all four count as seen" % tag)
	await _free(made)


## Folding mid wave keeps a hurt Fluffle's count and the panel's words.
func _fold() -> void:
	var b: Battle = _battle([Sx.group("fluffle", 1)])
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	for i: int in 40:
		b.step()
	var walker: EnemyState = b.enemies[0] if not b.enemies.is_empty() else null
	screen.freeze()
	check(walker != null, "fold: the Fluffle is on the map")
	if walker == null:
		await _free(made)
		return
	walker.health = 40
	walker.calm_ticks = 10
	var calm: int = walker.calm_ticks
	screen.show_enemy(walker.id)
	await _settle(screen, 12)
	var tick: int = b.tick
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.landscape and screen.is_paused(), "fold: the fold paused the wave")
	check(b.tick == tick and walker.calm_ticks == calm, "fold: the fluff count is kept")
	screen.show_enemy(walker.id)
	await _settle(screen, 12)
	var said: bool = false
	for text: String in _texts(screen.enemy_panel):
		said = said or text.begins_with("Fluffing back to full health in 2.5 s")
	check(said, "fold: the inner panel says it is fluffing (%s)" % str(_texts(screen.enemy_panel)))
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(8)
	check(not screen.landscape and b.tick == tick and walker.calm_ticks == calm, "fold: unfolded, the same state")
	await _free(made)
