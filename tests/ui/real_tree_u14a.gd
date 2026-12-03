# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U14a checks that need a running scene tree: My maps, the map card, Copy a level and the
## map end panel at the Fold5 cover, the inner screen and an ordinary 1080 x 2400 phone. Every
## button is a touch target of at least 48 dp and inside the safe area, no text runs past its
## column, a finger can scroll the list, the end of the list can be reached, and a fold keeps the
## rows. The test runner has no tree, so tests/ui/test_u14a_real_tree.gd starts this script in a
## second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u14a.gd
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


## Twelve maps: copies of the first levels with long names, one with a best, one that cannot be
## played, and the saved custom game on the second. The progress has the first region cleared.
static func fixture(game: GameData) -> Array:
	var progress: Progress = Progress.new()
	for id: StringName in (game.campaign[0]["levels"] as Array):
		progress.record_level(id, 7)
	var ids: Array = game.campaign[0]["levels"]
	var names: Array[String] = ["Twin Forks", "A very long map name xyz", "apple tree hill", "Zebra Crossing", "Help!", "Narrow Bridge",
		"Moonlit Road", "My map 1", "My map 2", "My map 3", "Quiet Corner", "Wide Open Fields"]
	var maps: Array[CustomMap] = []
	for n: int in names.size():
		var map: CustomMap = CustomMap.from_level(game.levels[ids[n % ids.size()]], names[n])
		map.id = StringName("map_%d" % (n + 1))
		map.best = 4500 + n * 111 if n % 3 == 0 else -1
		maps.append(map)
	maps[5] = CustomMap.new_map("Narrow Bridge", CustomMap.unlocked(game, progress))
	maps[5].id = &"map_6"
	var data: Dictionary = (maps[1] as CustomMap).level_data(game.catalog)
	var saved: SavedGame = SavedGame.new()
	saved.mode = SavedGame.CUSTOM
	saved.level_id = &"map_2"
	saved.battle = Battle.create(LevelData.from_data(data, game.catalog), game.catalog, false, [] as Array[Dictionary])
	return [progress, maps, saved]


func _list(game: GameData) -> MapsScreen:
	var made: Array = fixture(game)
	var screen: MapsScreen = MapsScreen.new()
	screen.populate(game, made[0] as Progress, made[1] as Array[CustomMap], made[2] as SavedGame)
	return screen


func _at(game: GameData, size: Vector2, safe: Rect2, label: String) -> void:
	var vp: SubViewport = _viewport(size)
	var screen: MapsScreen = _list(game)
	await _hosted(vp, screen, size, safe)
	await _page(vp, screen, screen.scroll, size, safe, "%s list" % label)
	check(screen.rows.size() == 12, "%s: twelve rows" % label)
	for id: StringName in screen.rows:
		var row: TapButton = screen.rows[id]
		check(row.get_minimum_size().y <= row.size.y + 0.5, "%s: row %s holds its text" % [label, id])
	check(screen.new_button.get_global_rect().size.x >= Layout.MIN_TOUCH, "%s: New map is at least 48 dp" % label)
	var first: Rect2 = screen.new_button.get_global_rect()
	var second: Rect2 = screen.copy_button.get_global_rect()
	check(absf(first.position.y - second.position.y) < 1.0, "%s: the two buttons sit side by side" % label)
	vp.queue_free()
	await _frames(1)
	# The card, a ready map, a map with a saved game and one that cannot be played.
	var made: Array = fixture(game)
	var maps: Array[CustomMap] = made[1] as Array[CustomMap]
	for which: int in [0, 1, 5]:
		var card_vp: SubViewport = _viewport(size)
		var saved: SavedGame = made[2] as SavedGame if which == 1 else null
		var card: MapCard = MapCard.new(maps[which], game.catalog, which != 5, saved)
		await _hosted(card_vp, card, size, safe)
		await _page(card_vp, card, card.scroll, size, safe, "%s card %d" % [label, which])
		card_vp.queue_free()
		await _frames(1)
	# Copy a level.
	var copy_vp: SubViewport = _viewport(size)
	var copy: CopyLevelScreen = CopyLevelScreen.new()
	copy.populate(game, made[0] as Progress)
	await _hosted(copy_vp, copy, size, safe)
	await _page(copy_vp, copy, copy.scroll, size, safe, "%s copy" % label)
	check(copy.rows.size() == 6, "%s: six cleared levels listed" % label)
	copy_vp.queue_free()
	await _frames(1)
	# The end panel, won and lost.
	for won: bool in [true, false]:
		var panel_vp: SubViewport = _viewport(size)
		var result: Dictionary = {"won": won, "lives_left": 14 if won else 0, "score": 4500, "score_life": 130, "score_worth": 2680}
		var panel: MapEndPanel = MapEndPanel.new(result, "A very long map name xyz", 4180, true)
		await _hosted(panel_vp, panel, size, safe)
		_panel(panel, size, safe, "%s end %s" % [label, "won" if won else "lost"])
		panel_vp.queue_free()
		await _frames(1)


## Touch size, the safe area, text that fits and a scroll that works, for one page.
func _page(vp: SubViewport, screen: Control, scroll: ScrollContainer, size: Vector2, safe: Rect2, label: String) -> void:
	var view: Rect2 = scroll.get_global_rect()
	check(Rect2(Vector2.ZERO, size).encloses(view), "%s: the page is on screen" % label)
	check(_inside(view, safe), "%s: the page stays inside the safe area" % label)
	for node: Node in screen.find_children("*", "TapButton", true, false):
		var button: TapButton = node as TapButton
		if not button.is_visible_in_tree():
			continue
		var rect: Rect2 = button.get_global_rect()
		# A button below the fold of the list is reached by scrolling; only its size is checked.
		check(rect.size.x >= Layout.MIN_TOUCH and rect.size.y >= Layout.MIN_TOUCH, "%s: '%s' is at least 48 dp (%s)" % [label, button.text, rect.size])
		if scroll.is_ancestor_of(button):
			check(rect.position.x >= view.position.x - 0.5 and rect.end.x <= view.end.x + 0.5, "%s: '%s' stays inside the column" % [label, button.text])
		else:
			check(_inside(rect, safe), "%s: '%s' is inside the safe area (%s)" % [label, button.text, rect])
	var wide: float = view.end.x + 0.5
	for node: Node in scroll.find_children("*", "Label", true, false):
		var text: Label = node as Label
		if text.is_visible_in_tree():
			check(text.get_global_rect().end.x <= wide, "%s: text '%s' stays inside the list" % [label, text.text.left(24)])
	for node: Node in scroll.find_children("*", "Control", true, false):
		var control: Control = node as Control
		if control is ScrollBar or control is BaseButton:
			continue
		check(control.mouse_filter != Control.MOUSE_FILTER_STOP, "%s: %s stops a drag" % [label, control.get_class()])
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	var most: float = bar.max_value - bar.page
	if most < 50.0:
		return
	check(scroll.scroll_deadzone == int(TapButton.DEADZONE), "%s: the app's drag dead zone" % label)
	# A drag that starts on a button scrolls the list (TapButton does it), and the lift is no tap.
	var buttons: Array[TapButton] = []
	for node: Node in scroll.find_children("*", "TapButton", true, false):
		if (node as TapButton).is_visible_in_tree():
			buttons.append(node as TapButton)
	if not buttons.is_empty():
		var from: Vector2 = buttons[0].get_global_rect().get_center()
		var before: int = scroll.scroll_vertical
		_swipe(vp, from, Vector2(0.0, -300.0))
		await _frames(3)
		check(scroll.scroll_vertical > before, "%s: a finger that starts on a button scrolls the list (%d)" % [label, scroll.scroll_vertical])
	scroll.scroll_vertical = int(most)
	await _frames(2)
	var column_end: float = scroll.get_child(0).get_global_rect().end.y
	check(column_end <= view.end.y + 40.0, "%s: the end of the page can be reached (%s in %s)" % [label, column_end, view])
	scroll.scroll_vertical = 0
	await _frames(1)


## The panel's card is on screen inside the safe area and every button is a touch target.
func _panel(panel: Modal, size: Vector2, safe: Rect2, label: String) -> void:
	var rect: Rect2 = panel.card.get_global_rect()
	check(Rect2(Vector2.ZERO, size).encloses(rect), "%s: the card is on screen (%s)" % [label, rect])
	check(_inside(rect, safe), "%s: the card is inside the safe area (%s)" % [label, rect])
	for node: Node in panel.find_children("*", "TapButton", true, false):
		var button: TapButton = node as TapButton
		var r: Rect2 = button.get_global_rect()
		check(r.size.x >= Layout.MIN_TOUCH and r.size.y >= Layout.MIN_TOUCH, "%s: '%s' is at least 48 dp" % [label, button.text])
	for node: Node in panel.find_children("*", "Label", true, false):
		var text: Label = node as Label
		check(text.get_global_rect().end.x <= rect.end.x + 0.5, "%s: text '%s' stays in the card" % [label, text.text.left(24)])


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.end.x <= safe.end.x + 0.5 \
		and rect.position.y >= safe.position.y - 0.5 and rect.end.y <= safe.end.y + 0.5


## A fold keeps the rows, the saved game line and the note.
func _fold(game: GameData) -> void:
	var cover: Array = SIZES[0]
	var inner: Array = SIZES[1]
	var vp: SubViewport = _viewport(Vector2(1998.0, 2767.0))
	var screen: MapsScreen = _list(game)
	await _hosted(vp, screen, cover[0] as Vector2, cover[1] as Rect2)
	screen.say("The map editor comes in the next build.")
	await _frames(2)
	var before: PackedStringArray = _texts(screen)
	screen.apply_layout(inner[0] as Vector2, inner[1] as Rect2)
	await _frames(5)
	var after: PackedStringArray = _texts(screen)
	check(before == after and before.size() > 20, "fold: the same rows stay (%d)" % before.size())
	check(screen.note_label.visible, "fold: the note stays")
	screen.apply_layout(cover[0] as Vector2, cover[1] as Rect2)
	await _frames(5)
	check(_texts(screen) == before, "fold: and after folding back")
	vp.queue_free()
	await _frames(1)


func _texts(screen: Control) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in screen.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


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


func _swipe(vp: SubViewport, from: Vector2, travel: Vector2, steps: int = 8) -> void:
	_down(vp, from)
	var last: Vector2 = from
	for i: int in steps:
		var to: Vector2 = from + travel * float(i + 1) / float(steps)
		_move(vp, last, to)
		last = to
	_up(vp, last)
