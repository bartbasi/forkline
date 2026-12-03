# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U21: the panels for region 15 (Blossomvale) in a real scene tree (docs/ARCHITECTURE.md 15.18, 15.25).
## At both Fold5 sizes and on a 20:9 and a 16:9 phone: the build sheet with the Library and the Fox Den, their
## tower panels with two paths, the first sight cards of both towers and the three creatures, the panels of a
## hushed Slippet, a Goldnose and Grabblepaws, and a fold mid wave that keeps a hushed creature. Touch sizes and
## safe areas throughout. The test runner has no scene tree, so tests/ui/test_u21_real_tree.gd starts this
## script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u21.gd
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
const Hx: GDScript = preload("res://tests/sim/fixtures/region15_fixtures.gd")
const Rx: GDScript = preload("res://tests/sim/fixtures/region9_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")

## The row map (7 by 8): a road down column 0 and along row 2 to the base. A spot for a Library, one for a Fox
## Den, and a spot to spare.
const LIB: Vector2i = Vector2i(3, 1)
const FOX: Vector2i = Vector2i(4, 3)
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
		groups = [Sx.group("goldnose", 2, 0, 1000), Sx.group("slippet", 2, 4000)]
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
	screen.setup(b, null, progress if progress != null else Tall.seen(b.catalog), &"blossomvale")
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
	for id: StringName in [&"library", &"fox_den"]:
		panel.select_tower(id)
		await _settle(screen, 6)
		var t: String = "%s %s" % [tag, id]
		check(panel.build_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the Build button is a touch target" % t)
		var texts: PackedStringArray = _texts(panel)
		if id == &"library":
			check(texts.has("Cannot hurt towers") and texts.has("Ring") and texts.has("Linger"), "%s: it says what it does to creatures (%s)" % [t, str(texts)])
			check(not texts.has("Damage"), "%s: no damage row" % t)
		else:
			check(texts.has("Pounce") and texts.has("Aims first at"), "%s: the pounce shows (%s)" % [t, str(texts)])
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	await _free(made)


func _towers(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s towers" % label
	var b: Battle = _battle()
	for pair: Array in [[LIB, &"library"], [FOX, &"fox_den"]]:
		b.place_tower(pair[0], pair[1])
		b.upgrade_tower(pair[0])
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var panel: TowerPanel = screen.tower_panel
	for pair: Array in [[LIB, &"library"], [FOX, &"fox_den"]]:
		screen.show_tower(pair[0])
		await _settle(screen, 12)
		var t: String = "%s %s" % [tag, pair[1]]
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the panel opens" % t)
		check(panel.tier_label.text.begins_with("Tier 2 of 6"), "%s: the tier is words (%s)" % [t, panel.tier_label.text])
		check(panel.aim_buttons.is_empty() == (pair[1] == &"library"), "%s: targeting only for the Fox Den (%d)" % [t, panel.aim_buttons.size()])
		check(panel.path_cards.size() == 2, "%s: two paths on offer" % t)
		var texts: PackedStringArray = _texts(panel)
		if pair[1] == &"library":
			check(texts.has("2.5 tiles") and texts.has("3.5 tiles") and texts.has("3 tiles"), "%s: the ring shows now and on both paths (%s)" % [t, str(texts)])
			check(texts.has("Affects") and texts.has("Walkers and flyers"), "%s: the Rooftop Library's flyers show before and after" % t)
		else:
			check(texts.has("Pounce") and texts.has("Hits"), "%s: the pounce and what it hits show" % t)
		for card: TapRow in panel.path_cards:
			check(card.get_global_rect().size.y >= Layout.MIN_TOUCH, "%s: a path card is a touch target" % t)
		_fits(panel, safe, t)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area (%s)" % [t, _sheet_rect(screen)])
	await _free(made)


## The panels of a hushed Slippet, a Goldnose and Grabblepaws.
func _creatures(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s creatures" % label
	var b: Battle = _battle([Sx.group("slippet", 1), Sx.group("goldnose", 1, 500), Sx.group("grabblepaws", 1, 1000)])
	b.place_tower(LIB, &"library")
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	b.start_next_wave()
	var hushed: EnemyState = null
	for i: int in 800:
		b.step()
		for enemy: EnemyState in b.enemies:
			if enemy.hush_ticks > 0 and hushed == null:
				hushed = enemy
		if hushed != null:
			break
	check(hushed != null, "%s: a creature is hushed in the ring" % tag)
	screen.freeze()
	await _settle(screen, 6)
	if hushed != null:
		screen.show_enemy(hushed.id)
		await _settle(screen, 10)
		var panel: EnemyPanel = screen.enemy_panel
		check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the creature panel opens" % tag)
		var texts: PackedStringArray = _texts(panel)
		var said: bool = false
		for text: String in texts:
			said = said or (text.begins_with("Hushed: ") and text.contains(" s left"))
		check(said, "%s: it says it is hushed (%s)" % [tag, str(texts)])
		check(texts.has("Slippery"), "%s: the Slippet says it is slippery" % tag)
		_fits(panel, safe, tag)
		check(_inside(_sheet_rect(screen), safe), "%s: the sheet is inside the safe area" % tag)
	for enemy: EnemyState in b.enemies:
		if enemy.type == &"goldnose" or enemy.type == &"grabblepaws":
			screen.show_enemy(enemy.id)
			await _settle(screen, 10)
			var t: String = "%s %s" % [tag, enemy.type]
			check(_texts(screen.enemy_panel).has("The most costly tower in reach"), "%s: it says what it goes for (%s)" % [t, str(_texts(screen.enemy_panel))])
			if enemy.type == &"grabblepaws":
				check(_texts(screen.enemy_panel).has("Slippery") and _texts(screen.enemy_panel).has("30 every 3.0 s"), "%s: the boss is slippery and grabs" % t)
			_fits(screen.enemy_panel, safe, t)
	await _free(made)


## The first sight cards of both towers and the three creatures.
func _cards(label: String, size: Vector2, safe: Rect2) -> void:
	var tag: String = "%s cards" % label
	var b: Battle = _battle([Sx.group("goldnose", 2), Sx.group("slippet", 1, 1000), Sx.group("grabblepaws", 1, 2000)])
	var progress: Progress = Tall.seen(b.catalog)
	for id: StringName in [&"library", &"fox_den", &"goldnose", &"slippet", &"grabblepaws"]:
		progress.seen.erase(id)
	var made: Array = await _screen(size, safe, b, progress)
	var screen: BattleScreen = made[1]
	await _settle(screen, 6)
	var card: InfoCard = screen._card
	check(card != null and card.is_visible_in_tree(), "%s: the first sight card opens by itself" % tag)
	if card == null:
		await _free(made)
		return
	check(card.items.size() == 5, "%s: five things are new (%d)" % [tag, card.items.size()])
	for i: int in card.items.size():
		await _frames(3)
		var id: StringName = card.items[i]["id"]
		var t: String = "%s %s" % [tag, id]
		var texts: PackedStringArray = _texts(card)
		if id == &"library":
			check(texts.has("Cannot hurt towers"), "%s: it says what it does (%s)" % [t, str(texts)])
		elif id == &"fox_den":
			check(texts.has("Pounce"), "%s: the pounce shows" % t)
		elif id == &"goldnose":
			check(texts.has("The most costly tower in reach"), "%s: what it goes for shows (%s)" % [t, str(texts)])
		elif id == &"slippet":
			check(texts.has("Slippery"), "%s: it says it is slippery" % t)
		else:
			check(texts.has("Slippery") and texts.has("Tower damage"), "%s: the boss is slippery and grabs" % t)
		_fits(card, safe, t)
		check(card.next_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the button is a touch target" % t)
		check(card.next_button.get_global_rect().end.y <= safe.end.y + 0.5, "%s: the button is on screen (card %s, button %s, safe %s)" % [t, card.card.get_global_rect(), card.next_button.get_global_rect(), safe])
		if i + 1 < card.items.size():
			card.advance()
	card.advance()
	await _frames(4)
	check(screen._card == null or not screen._card.is_visible_in_tree(), "%s: the card closes" % tag)
	check(progress.seen.has(&"library") and progress.seen.has(&"grabblepaws"), "%s: all five count as seen" % tag)
	await _free(made)


## Folding mid wave keeps a hushed creature and the panel's words.
func _fold() -> void:
	var b: Battle = _battle([Sx.group("slippet", 1)])
	b.place_tower(LIB, &"library")
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	var walker: EnemyState = null
	for i: int in 800:
		b.step()
		if not b.enemies.is_empty() and b.enemies[0].hush_ticks > 0:
			walker = b.enemies[0]
			break
	screen.freeze()
	check(walker != null, "fold: the walker is hushed")
	if walker == null:
		await _free(made)
		return
	var hush: int = walker.hush_ticks
	screen.show_enemy(walker.id)
	await _settle(screen, 12)
	var tick: int = b.tick
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(8)
	check(screen.landscape and screen.is_paused(), "fold: the fold paused the wave")
	check(b.tick == tick and walker.hush_ticks == hush, "fold: the hush is kept")
	screen.show_enemy(walker.id)
	await _settle(screen, 12)
	var said: bool = false
	for text: String in _texts(screen.enemy_panel):
		said = said or text.begins_with("Hushed: ")
	check(said, "fold: the inner panel says it is hushed")
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(8)
	check(not screen.landscape and b.tick == tick and walker.hush_ticks == hush, "fold: unfolded, the same state")
	await _free(made)
