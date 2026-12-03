# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name CampaignMap
extends PageFrame
## The campaign as a drawn map (RULES 12, 16): a road that climbs from region 1 at the bottom
## through every region in campaign.json, one ground color and one sign per region, and a
## round node for each level with its number, its stars and its state. Which regions and
## levels exist, their names and their order all come from the data and the Progress, so a
## longer campaign needs no change here. Tapping an open level opens its card; tapping a
## closed one says why in the note under the map. The map opens scrolled so the next level
## to play is in view, and a finger that slides over it scrolls it (TapButton does that for
## every node).

## The player tapped an open level.
signal level_chosen(id: StringName)

const LEGEND: String = "A check means cleared. A diamond marks a Twist: hollow until you clear it."

## Every level by id.
var nodes: Dictionary[StringName, MapNode] = {}
## The regions, bottom to top (campaign order).
var regions: Array[MapRegion] = []
var layout: MapLayout = null
## The first level that is open and not cleared, or &"" when the whole campaign is cleared.
var next_id: StringName = &""
var note_label: Label

var _canvas: Control
var _game: GameData = null
var _progress: Progress = null
var _saved_level: StringName = &""
var _focus_wanted: bool = false
var _focused_once: bool = false
var _trash: Array[Node] = []


func _init() -> void:
	super("Campaign")
	_canvas = Control.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_canvas)
	note_label = UiKit.label(LEGEND, &"SoftLabel")
	scroll.get_parent().add_child(note_label)


## Builds the map again from the data and the player's progress. `saved_level` is the level
## that has a saved game, or &"".
func populate(game: GameData, progress: Progress, saved_level: StringName) -> void:
	_game = game
	_progress = progress
	_saved_level = saved_level
	_rebuild()
	_focus_wanted = true
	if is_inside_tree():
		_focus_soon()


func _ready() -> void:
	super()
	if _focus_wanted:
		_focus_soon()


func _relayout() -> void:
	var width: float = _width()
	column.custom_minimum_size.x = width
	if _game == null or layout == null or is_equal_approx(width, layout.size.x):
		return
	# The window changed shape (a fold, an unfold, a resize). Build again for the new width and
	# keep the same part of the map in the middle of the view.
	var anchor: float = 0.0
	if _focused_once and is_inside_tree() and layout.size.y > 0.0:
		anchor = (float(scroll.scroll_vertical) + scroll.size.y * 0.5) / layout.size.y
	_rebuild()
	if _focused_once and is_inside_tree():
		_scroll_later(anchor)


func _width() -> float:
	if window_size.x <= 0.0:
		return Layout.content_width(1080.0, Rect2(0.0, 0.0, 1080.0, 2400.0))
	return MapLayout.width_for(window_size.x, safe, pad)


# Building.

func _rebuild() -> void:
	for child: Node in _canvas.get_children():
		_canvas.remove_child(child)
		if is_inside_tree():
			child.queue_free()
		else:
			_trash.append(child)
	nodes.clear()
	regions.clear()
	next_id = &""
	var counts: Array[int] = []
	for region: Dictionary in _game.campaign:
		counts.append((region["levels"] as Array).size())
	layout = MapLayout.compute(counts, _width())
	_canvas.custom_minimum_size = layout.size
	_canvas.size = layout.size
	for index: int in counts.size():
		next_id = _next_in(index)
		if not next_id.is_empty():
			break
	for index: int in _game.campaign.size():
		_add_region(index)
	for index: int in _game.campaign.size():
		_add_nodes(index)
	note_label.text = LEGEND


func _next_in(index: int) -> StringName:
	var list: Array[StringName] = _game.campaign[index]["levels"]
	for id: StringName in list:
		if _progress.level_open(_game, id) and not _progress.cleared(id):
			return id
	return &""


func _add_region(index: int) -> void:
	var data: Dictionary = _game.campaign[index]
	var list: Array[StringName] = data["levels"]
	var region: MapRegion = MapRegion.new()
	region.index = index
	region.region_name = str(data["name"])
	region.ground = MapLayout.ground_of(data["id"], index)
	region.is_open = _progress.region_open(_game, index)
	for id: StringName in list:
		region.stars_total += 3
		region.stars_earned += StarText.count(_progress.levels.get(id, 0))
		region.reached.append(_progress.level_open(_game, id))
	region.lock_text = CampaignText.region_lock_text(_game, index)
	region.layout = layout
	region.position = layout.bands[index].position
	region.size = layout.bands[index].size
	regions.append(region)
	_canvas.add_child(region)


func _add_nodes(index: int) -> void:
	var list: Array[StringName] = _game.campaign[index]["levels"]
	for i: int in list.size():
		var id: StringName = list[i]
		var bits: int = _progress.levels.get(id, 0) & Progress.ALL_STARS
		var node: MapNode = MapNode.new(id, CampaignText.number(_game, id), _state_of(id), bits, _twist_of(id), id == _saved_level)
		node.summary = _summary(node)
		node.accessibility_name = node.summary
		node.position = layout.node_rect(index, i).position
		node.tapped.connect(_on_node.bind(id))
		nodes[id] = node
		_canvas.add_child(node)


func _state_of(id: StringName) -> MapNode.State:
	if not _progress.level_open(_game, id):
		return MapNode.State.LOCKED
	if _progress.cleared(id):
		return MapNode.State.DONE
	if id == next_id:
		return MapNode.State.NEXT
	return MapNode.State.OPEN


func _twist_of(id: StringName) -> MapNode.Twist:
	var level: LevelData = _game.levels.get(id)
	if level == null or level.twist_name.is_empty() or not _progress.twist_open(id):
		return MapNode.Twist.NONE
	return MapNode.Twist.CLEARED if _progress.twists.has(id) else MapNode.Twist.READY


func _summary(node: MapNode) -> String:
	var level: LevelData = _game.levels.get(node.level_id)
	var text: String = "Level %s" % node.number
	if level != null:
		text += ", %s" % level.name
	match node.state:
		MapNode.State.DONE:
			text += ". Cleared, %d of 3 stars." % node.stars
		MapNode.State.NEXT:
			text += ". Next to play."
		MapNode.State.OPEN:
			text += ". Open, %d of 3 stars." % node.stars
		MapNode.State.LOCKED:
			text += ". Locked."
	if node.saved:
		text += " Saved game."
	if node.twist == MapNode.Twist.READY:
		text += " A Twist is ready."
	elif node.twist == MapNode.Twist.CLEARED:
		text += " Twist cleared."
	return text


func _on_node(id: StringName) -> void:
	var node: MapNode = nodes.get(id)
	if node == null:
		return
	if node.is_open():
		note_label.text = LEGEND
		level_chosen.emit(id)
	else:
		note_label.text = CampaignText.level_lock_text(_game, _progress, id)


# Scrolling.

## Where to put the scroll position so the middle of the view is on `center_y` of the map.
func target_scroll(center_y: float, view_height: float) -> int:
	var most: float = maxf(0.0, layout.size.y - view_height)
	return roundi(clampf(center_y - view_height * 0.5, 0.0, most))


## The map y of the level the player should see first: the next one to play, or the last
## level when everything is cleared.
func focus_y() -> float:
	var id: StringName = next_id
	if id.is_empty():
		var last: Array[StringName] = _game.campaign.back()["levels"]
		id = last.back()
	var node: MapNode = nodes.get(id)
	if node == null:
		return layout.size.y
	return node.position.y + MapLayout.DISC_TOP + MapLayout.DISC_R


## Scrolls so the next level to play is in view. The scroll range is only known after the
## container has laid out, so this waits two frames.
func _focus_soon() -> void:
	_focus_wanted = false
	if _game == null or layout == null:
		return
	for i: int in 2:
		await get_tree().process_frame
		if not is_inside_tree() or layout == null:
			return
	scroll.scroll_vertical = target_scroll(focus_y(), scroll.size.y)
	_focused_once = true


func _scroll_later(anchor: float) -> void:
	for i: int in 2:
		await get_tree().process_frame
		if not is_inside_tree() or layout == null:
			return
	scroll.scroll_vertical = target_scroll(anchor * layout.size.y, scroll.size.y)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for node: Node in _trash:
			if is_instance_valid(node):
				node.free()
		_trash.clear()
