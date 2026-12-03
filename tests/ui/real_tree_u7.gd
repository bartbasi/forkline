# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U7 checks that need a running scene tree: the campaign map at the Fold5 cover, the
## inner screen and an ordinary 1080 x 2400 phone. The next level is scrolled into view, every
## node is a touch target of at least 48 dp, a tap on a node chooses its level, a finger that
## slides over a node scrolls the map and presses nothing, nothing in the map stops a drag,
## the map stays inside the safe area, and a fold keeps the map. The test runner has no tree,
## so tests/ui/test_u7_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u7.gd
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


## Progress with the first two regions cleared, so the next level is far from the top.
func _progress(game: GameData, cleared: int) -> Progress:
	var progress: Progress = Progress.new()
	var done: int = 0
	for region: Dictionary in game.campaign:
		for id: StringName in (region["levels"] as Array):
			if done < cleared:
				progress.record_level(id, 7 if done % 3 == 0 else 3)
				done += 1
	return progress


func _at(game: GameData, size: Vector2, safe: Rect2, label: String) -> void:
	var progress: Progress = _progress(game, 9)
	var vp: SubViewport = _viewport(size)
	var map: CampaignMap = CampaignMap.new()
	map.populate(game, progress, &"r1_l2")
	await _hosted(vp, map, size, safe)
	check(map.next_id == &"r2_l4", "%s: the next level is 2-4 (%s)" % [label, map.next_id])
	var view: Rect2 = map.scroll.get_global_rect()
	check(Rect2(Vector2.ZERO, size).encloses(view), "%s: the map is on screen" % label)
	check(view.position.y >= safe.position.y - 0.5 and view.end.y <= safe.end.y + 0.5, "%s: the map stays inside the safe area" % label)
	check(view.position.x >= safe.position.x - 0.5 and view.end.x <= safe.end.x + 0.5, "%s: and inside it sideways" % label)
	var next: MapNode = map.nodes[map.next_id]
	check(view.encloses(next.get_global_rect()), "%s: the next level is in view (%s in %s)" % [label, next.get_global_rect(), view])
	check(map.scroll.scroll_vertical > 0, "%s: the map did not stay at the top" % label)
	for id: StringName in map.nodes:
		var node: MapNode = map.nodes[id]
		check(node.size.x >= Layout.MIN_TOUCH and node.size.y >= Layout.MIN_TOUCH, "%s: %s is at least 48 dp" % [label, id])
	# The nodes on screen are not under each other.
	var shown: Array[MapNode] = []
	for id: StringName in map.nodes:
		if view.intersects(map.nodes[id].get_global_rect()):
			shown.append(map.nodes[id])
	check(shown.size() >= 3, "%s: several levels show at once (%d)" % [label, shown.size()])
	for a: int in shown.size():
		for b: int in range(a + 1, shown.size()):
			check(not shown[a].get_global_rect().intersects(shown[b].get_global_rect()), "%s: %s and %s overlap" % [label, shown[a].level_id, shown[b].level_id])
	# Nothing but nodes stops a touch, so a drag always reaches the scroll container.
	var seen: int = 0
	for node: Node in map.scroll.find_children("*", "Control", true, false):
		var control: Control = node as Control
		seen += 1
		if control is BaseButton or control is ScrollBar:
			continue
		check(control.mouse_filter != Control.MOUSE_FILTER_STOP, "%s: %s (%s) stops a drag" % [label, control.get_class(), control.name])
	check(seen > 20, "%s: the scan found the map's controls (%d)" % [label, seen])
	# A tap chooses the level. A tap on a locked one chooses nothing and says why.
	var chosen: Array[StringName] = []
	map.level_chosen.connect(func(id: StringName) -> void: chosen.append(id))
	_tap(vp, next.get_global_rect().get_center())
	var expected: Array[StringName] = [map.next_id]
	check(chosen == expected, "%s: a tap on the next level chooses it (%s)" % [label, chosen])
	# A drag that starts on a node scrolls the map and chooses nothing.
	chosen.clear()
	var before: int = map.scroll.scroll_vertical
	var at: Vector2 = next.get_global_rect().get_center()
	_swipe(vp, at, Vector2(0.0, 100.0))
	check(chosen.is_empty(), "%s: a drag that starts on a node chooses nothing" % label)
	check(absi(map.scroll.scroll_vertical - (before - 100)) <= 2, "%s: the map follows the finger (%d to %d)" % [label, before, map.scroll.scroll_vertical])
	await _frames(2)
	# A level that is still locked says why.
	var locked: MapNode = null
	for id: StringName in map.nodes:
		if map.nodes[id].state == MapNode.State.LOCKED and map.nodes[id].get_global_rect().intersects(view):
			locked = map.nodes[id]
			break
	if locked != null:
		var seen_rect: Rect2 = locked.get_global_rect().intersection(view)
		_tap(vp, seen_rect.get_center())
		check(chosen.is_empty(), "%s: a locked level chooses nothing" % label)
		check(map.note_label.text.contains("is locked"), "%s: and says why (%s)" % [label, map.note_label.text])
	vp.queue_free()
	await _frames(1)


## A fold keeps the map: the same nodes, and the same place in the road stays in view.
func _fold(game: GameData) -> void:
	var cover: Array = SIZES[0]
	var inner: Array = SIZES[1]
	var vp: SubViewport = _viewport(Vector2(1998.0, 2767.0))
	var map: CampaignMap = CampaignMap.new()
	map.populate(game, _progress(game, 20), &"")
	await _hosted(vp, map, cover[0] as Vector2, cover[1] as Rect2)
	var count: int = map.nodes.size()
	var next: MapNode = map.nodes[map.next_id]
	check(map.scroll.get_global_rect().encloses(next.get_global_rect()), "fold: the next level is in view on the cover")
	map.scroll.scroll_vertical = maxi(0, map.scroll.scroll_vertical - 1500)
	await _frames(3)
	var middle: float = (float(map.scroll.scroll_vertical) + map.scroll.size.y * 0.5) / map.layout.size.y
	map.apply_layout(inner[0] as Vector2, inner[1] as Rect2)
	await _frames(5)
	check(map.nodes.size() == count, "fold: every level is still on the map")
	var after: float = (float(map.scroll.scroll_vertical) + map.scroll.size.y * 0.5) / map.layout.size.y
	check(absf(after - middle) < 0.03, "fold: the same part of the map stays in the middle (%.3f to %.3f)" % [middle, after])
	map.apply_layout(cover[0] as Vector2, cover[1] as Rect2)
	await _frames(5)
	check(map.nodes.size() == count, "fold: and after folding back")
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


func _swipe(vp: SubViewport, from: Vector2, travel: Vector2, steps: int = 8) -> void:
	_down(vp, from)
	var last: Vector2 = from
	for i: int in steps:
		var to: Vector2 = from + travel * float(i + 1) / float(steps)
		_move(vp, last, to)
		last = to
	_up(vp, last)
