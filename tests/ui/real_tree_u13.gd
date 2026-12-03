# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U13 checks that need a running scene tree: the Scores screen at the Fold5 cover, the
## inner screen and an ordinary 1080 x 2400 phone. The tabs and the list stay inside the safe
## area, every tab is a touch target of at least 48 dp, a tap on a tab switches the board, a
## input over the list reaches its scroll container, nothing in the list stops a drag, no text runs past
## the list, and a fold keeps the board and its tab. The test runner has no tree, so
## tests/ui/test_u13_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u13.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const SIZES: Array[Array] = [
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
]
const WATCHDOG_SECONDS: float = 300.0
const BattleFixtures: GDScript = preload("res://tests/ui/battle_fixtures.gd")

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


func _viewport(size: Vector2) -> SubViewport:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	return vp


func _hosted(vp: SubViewport, screen: Control, size: Vector2, safe: Rect2) -> void:
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	holder.add_child(screen)
	screen.call("apply_layout", size, safe)
	await _frames(5)


func _run() -> void:
	var game: GameData = BattleFixtures.game()
	for entry: Array in SIZES:
		await _at(game, entry[0] as Vector2, entry[1] as Rect2, entry[2] as String)
	await _fold(game)
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## The most the fixture can show: every region the stars open, all cleared with three stars, a
## score on every level and Twist, 10 runs of each kind, 30 days and 12 maps.
static func fixture(game: GameData) -> Array:
	var progress: Progress = Progress.new()
	var scores: Scores = Scores.new()
	var number: int = 0
	for index: int in game.campaign.size():
		if not progress.region_open(game, index):
			break
		for id: StringName in (game.campaign[index]["levels"] as Array):
			progress.record_level(id, 7)
			number += 1
			scores.record_level(id, false, 1000 + number * 137)
			scores.record_level(id, true, 500 + number * 11)
	for n: int in 12:
		scores.record_run({"won": n % 3 != 0, "waves": 6 + n, "lives": 3 + n}, n % 2 == 0, false, "2026-11-%02d" % (n + 1))
		scores.record_run({"won": n % 2 == 0, "waves": 4 + n, "lives": 2 + n}, n % 3 == 0, true, "2026-11-%02d" % (n + 1))
	for n: int in 35:
		scores.record_day("2026-%02d-%02d" % [10 if n < 31 else 11, n + 1 if n < 31 else n - 30], {"won": n % 2 == 0, "waves": 5 + n % 13, "lives": n % 20})
	var maps: Array[CustomMap] = []
	for n: int in 12:
		var map: CustomMap = CustomMap.new()
		map.name = "Map number %d with a longer name" % n
		map.best = -1 if n % 4 == 0 else 2000 + n * 321
		maps.append(map)
	return [progress, scores, maps]


func _screen(game: GameData) -> ScoreScreen:
	var made: Array = fixture(game)
	var screen: ScoreScreen = ScoreScreen.new()
	screen.populate(game, made[0] as Progress, made[1] as Scores, true, true, made[2] as Array[CustomMap], 5)
	return screen


func _at(game: GameData, size: Vector2, safe: Rect2, label: String) -> void:
	var vp: SubViewport = _viewport(size)
	var screen: ScoreScreen = _screen(game)
	await _hosted(vp, screen, size, safe)
	var bounds: Rect2 = Rect2(Vector2.ZERO, size)
	check(screen.tab_bar.visible, "%s: the tab bar shows" % label)
	for id: StringName in screen.tab_buttons:
		var button: TapButton = screen.tab_buttons[id]
		var rect: Rect2 = button.get_global_rect()
		check(rect.size.x >= Layout.MIN_TOUCH and rect.size.y >= Layout.MIN_TOUCH, "%s: tab %s is at least 48 dp (%s)" % [label, id, rect.size])
		check(_inside(rect, safe), "%s: tab %s is inside the safe area (%s)" % [label, id, rect])
		check(_text_fits(button), "%s: tab %s shows its whole word" % [label, id])
	var view: Rect2 = screen.scroll.get_global_rect()
	check(bounds.encloses(view), "%s: the list is on screen" % label)
	check(_inside(view, safe), "%s: the list stays inside the safe area" % label)
	check(screen.back_button.get_global_rect().size.x >= Layout.MIN_TOUCH, "%s: the back arrow is at least 48 dp" % label)
	check(screen.note_label.get_global_rect().position.y < view.position.y, "%s: the note sits above the list" % label)
	check(screen.column.size.x <= Layout.CONTENT_MAX + 0.5, "%s: the column is not wider than the reading width" % label)
	for id: StringName in ScoreScreen.ORDER:
		await _board(vp, screen, id, view, label)
	vp.queue_free()
	await _frames(1)


## One board: nothing runs past the list, nothing in it stops a drag, and a finger scrolls it.
func _board(vp: SubViewport, screen: ScoreScreen, id: StringName, view: Rect2, label: String) -> void:
	_tap(vp, screen.tab_buttons[id].get_global_rect().get_center())
	await _frames(4)
	check(screen.tab == id, "%s: a tap on the %s tab opens it" % [label, id])
	check(screen.scroll.scroll_vertical == 0, "%s: %s opens at the top" % [label, id])
	var wide: float = view.end.x + 0.5
	for node: Node in screen.column.find_children("*", "Label", true, false):
		var text: Label = node as Label
		check(text.get_global_rect().end.x <= wide, "%s: %s text '%s' stays inside the list" % [label, id, text.text.left(24)])
		check(not text.text.is_empty(), "%s: %s has no empty label" % [label, id])
	for node: Node in screen.scroll.find_children("*", "Control", true, false):
		var control: Control = node as Control
		if control is ScrollBar:
			continue
		check(control.mouse_filter != Control.MOUSE_FILTER_STOP and not control is BaseButton, "%s: %s (%s) stops a drag" % [label, id, control.get_class()])
	var bar: VScrollBar = screen.scroll.get_v_scroll_bar()
	var most: float = bar.max_value - bar.page
	if most < 50.0:
		return
	# A touch drag is scrolled by the ScrollContainer itself, and only a phone reports a touch
	# screen, so a desktop run cannot send one. What is checked here: the container takes vertical
	# scrolling with the same dead zone as every button, and an input that lands on the list's
	# text and panels (a mouse wheel turn, which Godot routes the same way) reaches the container.
	check(screen.scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED, "%s: the %s board scrolls up and down" % [label, id])
	check(screen.scroll.scroll_deadzone == int(TapButton.DEADZONE), "%s: the %s board has the app's drag dead zone" % [label, id])
	var from: Vector2 = view.get_center()
	_wheel(vp, from, MOUSE_BUTTON_WHEEL_DOWN)
	await _frames(2)
	check(screen.scroll.scroll_vertical > 0, "%s: input over the %s board's text reaches the list (%d)" % [label, id, screen.scroll.scroll_vertical])
	screen.scroll.scroll_vertical = int(most)
	await _frames(2)
	var last: Control = _last_label(screen)
	if last != null:
		check(view.encloses(last.get_global_rect().intersection(view)) and last.get_global_rect().end.y <= view.end.y + 40.0, "%s: the end of the %s board can be reached (%s in %s)" % [label, id, last.get_global_rect(), view])


func _last_label(screen: ScoreScreen) -> Label:
	var all: Array[Node] = screen.column.find_children("*", "Label", true, false)
	return null if all.is_empty() else all.back() as Label


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.end.x <= safe.end.x + 0.5 \
		and rect.position.y >= safe.position.y - 0.5 and rect.end.y <= safe.end.y + 0.5


## The button's text fits in its width: the minimum size asked for is what it got.
func _text_fits(button: TapButton) -> bool:
	return button.get_minimum_size().x <= button.size.x + 0.5


## A fold keeps the board, the tab and the content.
func _fold(game: GameData) -> void:
	var cover: Array = SIZES[0]
	var inner: Array = SIZES[1]
	var vp: SubViewport = _viewport(Vector2(1998.0, 2767.0))
	var screen: ScoreScreen = _screen(game)
	await _hosted(vp, screen, cover[0] as Vector2, cover[1] as Rect2)
	screen.show_tab(ScoreScreen.DAILY)
	await _frames(3)
	var before: PackedStringArray = PackedStringArray()
	for node: Node in screen.column.find_children("*", "Label", true, false):
		before.append((node as Label).text)
	screen.apply_layout(inner[0] as Vector2, inner[1] as Rect2)
	await _frames(5)
	var after: PackedStringArray = PackedStringArray()
	for node: Node in screen.column.find_children("*", "Label", true, false):
		after.append((node as Label).text)
	check(screen.tab == ScoreScreen.DAILY, "fold: the Daily tab stays open")
	check(before == after and before.size() > 10, "fold: the same rows stay (%d)" % before.size())
	screen.apply_layout(cover[0] as Vector2, cover[1] as Rect2)
	await _frames(5)
	check(screen.tab == ScoreScreen.DAILY, "fold: and after folding back")
	vp.queue_free()
	await _frames(1)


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
	_up(vp, at)


func _wheel(vp: SubViewport, at: Vector2, button: MouseButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = at
		event.global_position = at
		vp.push_input(event)


func _swipe(vp: SubViewport, from: Vector2, travel: Vector2, steps: int = 8) -> void:
	_down(vp, from)
	var last: Vector2 = from
	for i: int in steps:
		var to: Vector2 = from + travel * float(i + 1) / float(steps)
		_move(vp, last, to)
		last = to
	_up(vp, last)
