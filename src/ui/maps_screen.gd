# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapsScreen
extends PageFrame
## "My maps" (CUSTOM_MAPS 1.2, docs/ARCHITECTURE.md 15.9): the buttons New map and Copy a level, the
## line "Maps: 7 of 50.", then one row for each map, sorted by name from A to Z ignoring case. A row
## shows the name, the size, the best score or "Not ready to play", and, for the map that has the saved
## custom game, where that game is. A tap on a row asks the App for the map's card. With no room left,
## New map and Copy a level make nothing and say so. The screen reads and records nothing.

signal new_requested()
signal copy_level_requested()
signal map_chosen(id: StringName)

## The height of a row without and with the saved game line.
const ROW_HEIGHT: float = 230.0
const ROW_SAVED_HEIGHT: float = 290.0

var new_button: TapButton
var copy_button: TapButton
var count_label: Label
## A refusal or a plain note, under the buttons. Hidden while empty.
var note_label: Label
var empty_label: Label
## The rows by map id, and the maps in the order they are listed.
var rows: Dictionary[StringName, TapButton] = {}
var listed: Array[CustomMap] = []

var _list: VBoxContainer
var _count: int = 0
var _trash: Array[Node] = []


func _init() -> void:
	super("My maps")
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 20)
	new_button = UiKit.button("New map", &"PrimaryButton")
	new_button.tapped.connect(_on_new)
	buttons.add_child(new_button)
	copy_button = UiKit.button("Copy a level")
	copy_button.tapped.connect(_on_copy)
	buttons.add_child(copy_button)
	column.add_child(buttons)
	count_label = UiKit.label("", &"SoftLabel")
	column.add_child(count_label)
	note_label = UiKit.label("", &"Label")
	note_label.visible = false
	column.add_child(note_label)
	empty_label = UiKit.label(MapText.EMPTY, &"SoftLabel")
	column.add_child(empty_label)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 20)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_list)


## Lists `maps` for the player. `saved` is the saved custom game, or null.
func populate(game: GameData, progress: Progress, maps: Array[CustomMap], saved: SavedGame) -> void:
	for row: TapButton in rows.values():
		_list.remove_child(row)
		_drop(row)
	rows.clear()
	listed = ScoreScreen.maps_in_order(maps)
	_count = listed.size()
	count_label.text = MapText.count_line(_count)
	empty_label.visible = listed.is_empty()
	var unlocked: Dictionary = CustomMap.unlocked(game, progress)
	for map: CustomMap in listed:
		var playable: bool = map.problems(game.catalog, unlocked).is_empty()
		var row: TapButton = _map_row(map, playable, saved)
		row.tapped.connect(func() -> void: map_chosen.emit(map.id))
		rows[map.id] = row
		_list.add_child(row)


## Shows a note under the buttons. An empty text takes it away.
func say(text: String) -> void:
	note_label.text = text
	note_label.visible = not text.is_empty()


## True when no other map fits.
func is_full() -> bool:
	return _count >= CustomMap.MAX_MAPS


func _on_new() -> void:
	if is_full():
		say(MapText.FULL)
		return
	say("")
	new_requested.emit()


func _on_copy() -> void:
	if is_full():
		say(MapText.FULL)
		return
	say("")
	copy_level_requested.emit()


func _map_row(map: CustomMap, playable: bool, saved: SavedGame) -> TapButton:
	var line: String = "%s %s" % [MapText.row_facts(map), MapText.row_status(map, playable)]
	var row: TapButton = UiKit.two_line_button(map.name, line, &"CardButton", &"CardLabel", &"CardMutedLabel")
	row.custom_minimum_size.y = ROW_HEIGHT
	var summary: String = "%s. %s" % [map.name, line]
	if saved != null and saved.level_id == map.id and saved.battle != null:
		var text: String = MapText.row_saved(saved.battle)
		var box: VBoxContainer = row.get_child(0).get_child(0) as VBoxContainer
		box.add_child(UiKit.label(text, &"CardLabel"))
		row.custom_minimum_size.y = ROW_SAVED_HEIGHT
		summary += " " + text
	row.accessibility_name = summary
	return row


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for node: Node in _trash:
			if is_instance_valid(node):
				node.free()
		_trash.clear()


func _drop(node: Node) -> void:
	if is_inside_tree():
		node.queue_free()
	else:
		_trash.append(node)
