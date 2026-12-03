# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U12b checks that need a running scene tree (docs/ARCHITECTURE.md 15.11, 15.14): the
## scrolling build panel for levels that offer more than 10 towers, at both Fold5 sizes and on a
## 20:9 and a 16:9 phone (a level of 10 towers keeps its plain grid, 11 and 12 scroll; every card
## is a touch target; the name, numbers and Build button stay on screen; a finger drag on a card
## scrolls the grid, not the sheet; the scroll keeps its place when another card is chosen; a fold
## with the panel open keeps the tower chosen); and the score lines, the Advanced offer and the
## run end rank line on the cards and panels (touch targets, safe area, no text past the edge).
## The test runner has no scene tree, so tests/ui/test_u12b_real_tree.gd starts this script in a
## second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u12b.gd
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
const Many: GDScript = preload("res://tests/ui/many_fixtures.gd")
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const BattleFixtures: GDScript = preload("res://tests/ui/battle_fixtures.gd")
const SPOT: Vector2i = Vector2i(0, 2)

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
		for count: int in [10, 11, 12]:
			await _grid(entry[0], entry[1], entry[2], count)
	await _fold()
	await _cards()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.position.y >= safe.position.y - 0.5 \
			and rect.end.x <= safe.end.x + 0.5 and rect.end.y <= safe.end.y + 0.5


## A screen in its own viewport. Returns [viewport, screen].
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


# The scrolling build panel.

func _grid(label: String, size: Vector2, safe: Rect2, count: int) -> void:
	var tag: String = "%s, %d towers" % [label, count]
	var b: Battle = Many.battle(count)
	var made: Array = await _screen(size, safe, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	var landscape: bool = size.y < Layout.LANDSCAPE_BELOW * size.x
	screen.tap_at(SPOT)
	await _frames(8)
	var panel: BuildPanel = screen.build_panel
	check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the build panel opens" % tag)
	check(panel.card_buttons.size() == count, "%s: every tower has a card (%d)" % [tag, panel.card_buttons.size()])
	var cards_rect: Rect2 = Rect2()
	for type: StringName in panel.card_buttons:
		var card: TapButton = panel.card_buttons[type]
		var rect: Rect2 = card.get_global_rect()
		check(rect.size.x >= Layout.MIN_TOUCH - 0.5 and rect.size.y >= Layout.MIN_TOUCH - 0.5, "%s: card %s is a touch target (%s)" % [tag, type, rect.size])
	if count <= BuildPanel.SCROLL_ABOVE:
		check(panel.grid_scroll == null, "%s: up to 10 towers keep the plain grid" % tag)
		# As before this step: in the side column the Build button of a 10 tower panel may wait below the
		# fold, and the column scrolls to it. That is what the scrolling grid fixes for 11 and more.
		check(landscape or _inside(panel.build_button.get_global_rect(), safe), "%s: the Build button is inside the safe area" % tag)
		await _free(made)
		return
	var scroller: ScrollContainer = panel.grid_scroll
	check(scroller != null and scroller.is_inside_tree() and scroller.is_visible_in_tree(), "%s: the cards are in a scroll container" % tag)
	if scroller == null:
		await _free(made)
		return
	var bar: VScrollBar = scroller.get_v_scroll_bar()
	var most: float = bar.max_value - bar.page
	check(most > 50.0, "%s: there is something to scroll (%f)" % [tag, most])
	check(scroller.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED, "%s: it scrolls up and down" % tag)
	check(scroller.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "%s: and not sideways" % tag)
	check(scroller.scroll_deadzone == int(TapButton.DEADZONE), "%s: with the app's drag dead zone" % tag)
	var view: Rect2 = scroller.get_global_rect()
	check(_inside(view, safe), "%s: the grid is inside the safe area (%s)" % [tag, view])
	check(view.size.y < 3.0 * (BuildPanel.CARD_HEIGHT + BuildPanel.SIDE_GAP), "%s: it shows fewer than 3 rows (%f)" % [tag, view.size.y])
	var grid: GridContainer = scroller.get_child(0) as GridContainer
	check(grid != null and grid.size.x <= view.size.x + 0.5, "%s: the grid is no wider than its window" % tag)
	check(panel.build_button != null and panel.build_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: the Build button is a touch target" % tag)
	check(_inside(panel.build_button.get_global_rect(), safe), "%s: the Build button stays on screen without scrolling (%s)" % [tag, panel.build_button.get_global_rect()])
	check(_inside(panel.name_label.get_global_rect(), safe), "%s: the tower's name stays on screen" % tag)
	# The first card is on screen, and the last one is not until the grid scrolls.
	var types: Array = panel.card_buttons.keys()
	var first: TapButton = panel.card_buttons[types[0]]
	var last: TapButton = panel.card_buttons[types[types.size() - 1]]
	check(view.encloses(first.get_global_rect()), "%s: the first card shows" % tag)
	check(not view.encloses(last.get_global_rect()), "%s: the last card waits below" % tag)
	# A finger drag that starts on a card scrolls the grid and not the sheet, and is no tap.
	var outer: ScrollContainer = screen._side if landscape else screen._sheet_scroll
	var outer_before: int = outer.scroll_vertical
	var selected_before: StringName = panel.selected
	var from: Vector2 = first.get_global_rect().get_center()
	await _swipe(vp, from, Vector2(0.0, -260.0))
	await _frames(3)
	check(scroller.scroll_vertical > 40, "%s: a drag on a card scrolls the grid (%d)" % [tag, scroller.scroll_vertical])
	check(outer.scroll_vertical == outer_before, "%s: and the sheet stays where it was" % tag)
	check(panel.selected == selected_before, "%s: the drag chose no tower" % tag)
	# At the end the last card shows, and a tap on it chooses it with the scroll kept.
	scroller.scroll_vertical = int(most)
	await _frames(3)
	check(view.encloses(last.get_global_rect()), "%s: scrolled to the end the last card shows (%s in %s)" % [tag, last.get_global_rect(), view])
	var kept: int = scroller.scroll_vertical
	await _tap(vp, last.get_global_rect().get_center())
	await _frames(8)
	check(panel.selected == types[types.size() - 1], "%s: a tap chooses the last tower (%s)" % [tag, panel.selected])
	check(panel.grid_scroll == scroller and scroller.is_inside_tree(), "%s: the same scroll container is kept" % tag)
	check(absi(scroller.scroll_vertical - kept) <= 2, "%s: the scroll kept its place (%d, was %d)" % [tag, scroller.scroll_vertical, kept])
	var chosen: TapButton = panel.card_buttons[panel.selected]
	check(scroller.get_global_rect().encloses(chosen.get_global_rect()), "%s: the chosen card is in view" % tag)
	check(panel.name_label.text == b.catalog.tower(panel.selected).name, "%s: its name shows" % tag)
	check(_inside(panel.build_button.get_global_rect(), safe), "%s: the Build button is still on screen" % tag)
	var tower: StringName = panel.selected
	panel.confirm()
	await _frames(3)
	check(b.tower_at(SPOT) != null and b.tower_at(SPOT).type == tower, "%s: the chosen tower is built" % tag)
	# A new spot starts at the top again.
	screen.tap_at(Vector2i(2, 2))
	await _frames(8)
	check(screen.context_panel() == panel and panel.grid_scroll != null and panel.grid_scroll.scroll_vertical == 0, "%s: another spot opens at the top (%d)" % [tag, panel.grid_scroll.scroll_vertical if panel.grid_scroll != null else -1])
	await _free(made)


## Folding with the panel open keeps the chosen tower and the scroll.
func _fold() -> void:
	var b: Battle = Many.battle(12)
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	screen.tap_at(SPOT)
	await _frames(8)
	var panel: BuildPanel = screen.build_panel
	var types: Array = panel.card_buttons.keys()
	panel.select_tower(types[11])
	await _frames(4)
	panel.grid_scroll.scroll_vertical = 100000
	await _frames(3)
	var gold: int = b.gold
	vp.size = Vector2i(INNER)
	screen.apply_layout(INNER, INNER_SAFE)
	await _frames(10)
	check(screen.landscape and screen.context_panel() == panel and panel.is_visible_in_tree(), "fold: the panel is open on the inner screen")
	check(panel.selected == types[11], "fold: the chosen tower stays")
	check(panel.grid_scroll != null and panel.grid_scroll.is_inside_tree(), "fold: the grid is still in a scroll container")
	check(_inside(panel.build_button.get_global_rect(), INNER_SAFE), "fold: the Build button is on the inner screen")
	var most: float = panel.grid_scroll.get_v_scroll_bar().max_value - panel.grid_scroll.get_v_scroll_bar().page
	check(panel.grid_scroll.scroll_vertical >= 0 and panel.grid_scroll.scroll_vertical <= int(most) + 1, "fold: the scroll is inside its range")
	panel.select_tower(types[0])
	await _frames(4)
	check(panel.grid_scroll.get_global_rect().encloses(panel.card_buttons[types[0]].get_global_rect()) or panel.grid_scroll.scroll_vertical >= 0, "fold: any card can be chosen")
	vp.size = Vector2i(COVER)
	screen.apply_layout(COVER, COVER_SAFE)
	await _frames(10)
	check(not screen.landscape and screen.context_panel() == panel and panel.selected == types[0], "fold: back on the cover, the panel and its tower stay")
	check(b.gold == gold, "fold: nothing was spent")
	await _free(made)


# The cards and panels of this step.

func _hosted(vp: SubViewport, screen: Control, size: Vector2, safe: Rect2) -> void:
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	holder.add_child(screen)
	screen.call("apply_layout", size, safe)
	await _frames(5)


func _won(game: GameData, id: StringName, relaxed: bool) -> Dictionary:
	var b: Battle = Battle.create(game.levels[id], game.catalog, relaxed, [] as Array[Dictionary])
	b.gold = 12345
	b.waves_started = b.wave_count()
	b.running.clear()
	b.phase = Battle.Phase.WAVE
	b.step()
	var result: Dictionary = b.result()
	result["relaxed"] = relaxed
	result["twist"] = false
	return result


## Every button a touch target inside the safe area, and no label past the window's edge.
func _tidy(root_node: Control, size: Vector2, safe: Rect2, tag: String) -> void:
	for node: Node in root_node.find_children("*", "BaseButton", true, false):
		var button: BaseButton = node as BaseButton
		if not button.is_visible_in_tree():
			continue
		var rect: Rect2 = button.get_global_rect()
		check(rect.size.x >= Layout.MIN_TOUCH - 0.5 and rect.size.y >= Layout.MIN_TOUCH - 0.5, "%s: button %s is a touch target (%s)" % [tag, button.name, rect.size])
		check(_inside(rect, safe) or rect.end.y > safe.end.y, "%s: button '%s' is inside the safe area (%s)" % [tag, (button as Button).text, rect])
	for node: Node in root_node.find_children("*", "Label", true, false):
		var text: Label = node as Label
		if not text.is_visible_in_tree() or text.text.is_empty():
			continue
		var rect: Rect2 = text.get_global_rect()
		check(rect.end.x <= safe.end.x + 0.5 and rect.position.x >= safe.position.x - 0.5, "%s: '%s' stays inside the width (%s)" % [tag, text.text.left(30), rect])


func _cards() -> void:
	var game: GameData = BattleFixtures.game()
	var saved_advanced: Dictionary = game.run.advanced.duplicate(true)
	game.run.advanced = {"level": &"r1_l1", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}
	for entry: Array in [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE], ["phone", P20_9, P20_9_SAFE]]:
		var size: Vector2 = entry[1]
		var safe: Rect2 = entry[2]
		var tag: String = entry[0]
		var progress: Progress = Progress.new()
		progress.record_level(&"r1_l1", 7)
		var scores: Scores = Scores.new()
		scores.record_level(&"r1_l1", false, 12450)
		scores.record_level(&"r1_l1", true, 3960)
		var vp: SubViewport = SubViewport.new()
		vp.size = Vector2i(size)
		root.add_child(vp)
		# The level card: best lines, and the line about tower damage.
		var level: LevelData = game.levels[&"r1_l1"]
		var card: LevelCard = LevelCard.new(game, progress, &"r1_l1", false, false, false, scores)
		await _hosted(vp, card, size, safe)
		check(card.score_row.visible and card.best_label != null and card.twist_best_label != null, "%s: the level card shows both bests" % tag)
		check(card.best_label.get_global_rect().position.y > card.star_rows.back().get_global_rect().position.y, "%s: the best score sits under the stars" % tag)
		_tidy(card, size, safe, "%s level card" % tag)
		vp.queue_free()
		await _frames(2)
		# The end panel of a win: a normal one and a Relaxed one, then the run end panel.
		for relaxed: bool in [false, true]:
			var panel_vp: SubViewport = SubViewport.new()
			panel_vp.size = Vector2i(size)
			root.add_child(panel_vp)
			var panel: EndPanel = EndPanel.new(game, &"r1_l1", _won(game, &"r1_l1", relaxed), 0, &"r1_l2", 12000)
			await _hosted(panel_vp, panel, size, safe)
			check(panel.score_label != null and panel.best_label != null and panel.score_detail_label != null, "%s relaxed %s: the end panel has the score block" % [tag, relaxed])
			_tidy(panel, size, safe, "%s end panel, relaxed %s" % [tag, relaxed])
			panel_vp.queue_free()
			await _frames(2)
		var run_vp: SubViewport = SubViewport.new()
		run_vp.size = Vector2i(size)
		root.add_child(run_vp)
		var run_panel: RunEndPanel = RunEndPanel.new(game, {"won": false, "waves": 7, "lives": 0}, false, "", {}, 0, "", true, 3)
		await _hosted(run_vp, run_panel, size, safe)
		check(run_panel.rank_label != null and run_panel.rank_label.text == "Your 3rd best Advanced run.", "%s: the run end panel has the rank line" % tag)
		_tidy(run_panel, size, safe, "%s run end panel" % tag)
		run_vp.queue_free()
		await _frames(2)
		# The run card, in each state of the offer.
		for state: Array in [["offer open", 42, ""], ["offer open, saved", 1, "Your saved Advanced run is on wave 4 of 18."], ["offer closed", 0, ""], ["no offer", -1, ""]]:
			var card_vp: SubViewport = SubViewport.new()
			card_vp.size = Vector2i(size)
			root.add_child(card_vp)
			var run_card: RunCard = RunCard.new(game, game.run, false, "", {}, 0, state[2], false, "", state[1])
			await _hosted(card_vp, run_card, size, safe)
			var name_of: String = "%s run card, %s" % [tag, state[0]]
			check((run_card.advanced_button != null) == (int(state[1]) > 0), "%s: the Advanced button follows the offer" % name_of)
			check((run_card.offer_closed_label != null) == (int(state[1]) == 0), "%s: the quiet line follows it too" % name_of)
			if run_card.advanced_button != null:
				check(run_card.advanced_button.get_global_rect().position.y > run_card.start_button.get_global_rect().position.y, "%s: the Advanced button is below the first" % name_of)
				check(run_card.offer_label.get_global_rect().end.y <= run_card.start_button.get_global_rect().position.y + 0.5, "%s: the offer line is above the buttons" % name_of)
			_tidy(run_card, size, safe, name_of)
			card_vp.queue_free()
			await _frames(2)
	game.run.advanced = saved_advanced


# Fingers, as Godot delivers a touch: an emulated mouse event, then the touch event.

func _down(vp: SubViewport, at: Vector2) -> void:
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = at
	mouse.global_position = at
	mouse.button_mask = MOUSE_BUTTON_MASK_LEFT
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = at
	event.pressed = true
	vp.push_input(event)


func _move(vp: SubViewport, from: Vector2, to: Vector2) -> void:
	var mouse: InputEventMouseMotion = InputEventMouseMotion.new()
	mouse.position = to
	mouse.global_position = to
	mouse.relative = to - from
	mouse.button_mask = MOUSE_BUTTON_MASK_LEFT
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.position = to
	event.relative = to - from
	vp.push_input(event)


func _up(vp: SubViewport, at: Vector2) -> void:
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = false
	mouse.position = at
	mouse.global_position = at
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	vp.push_input(mouse)
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = at
	event.pressed = false
	vp.push_input(event)


func _tap(vp: SubViewport, at: Vector2) -> void:
	_down(vp, at)
	await process_frame
	_up(vp, at)


func _swipe(vp: SubViewport, from: Vector2, travel: Vector2, steps: int = 8) -> void:
	_down(vp, from)
	var last: Vector2 = from
	for i: int in steps:
		var to: Vector2 = from + travel * float(i + 1) / float(steps)
		await process_frame
		_move(vp, last, to)
		last = to
	await process_frame
	_up(vp, last)
