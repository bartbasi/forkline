# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name GroupSheet
extends EditSheet
## One group of a wave (docs/design/CUSTOM_MAPS.md 3.4): the creature, how many, the entrance, when it
## starts and the gap between creatures, with a line for when the last one comes, and the buttons Delete
## group and Done. Every change goes through the editor, so it is one step of Undo and is written.

var editor: MapEditor
var wave: int = 0
var group: int = 0
var creature_row: TapRow
var creature_name: Label
var creature_icon: GlyphIcon
var count_row: StepperRow
var start_row: StepperRow
var gap_row: StepperRow
var entrance_buttons: Dictionary[int, TapButton] = {}
var last_label: Label
var delete_button: TapButton
var done_button: TapButton

var _entrance_box: HBoxContainer
var _starts: Array[int] = MapEditText.starts()
var _gaps: Array[int] = MapEditText.gaps()


func _init(edit: MapEditor, wave_index: int, group_index: int) -> void:
	super("Group")
	editor = edit
	wave = wave_index
	group = group_index
	creature_row = TapRow.new()
	creature_row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 20)
	var line: HBoxContainer = HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 20)
	creature_icon = GlyphIcon.new(96.0)
	line.add_child(creature_icon)
	var words: VBoxContainer = VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_child(UiKit.label("Creature", &"SoftLabel"))
	creature_name = UiKit.heading("")
	words.add_child(creature_name)
	line.add_child(words)
	creature_row.body.add_child(line)
	creature_row.tapped.connect(_pick_creature)
	body.add_child(creature_row)
	count_row = _stepper("How many", "count")
	start_row = _stepper("Starts", "at_ms")
	gap_row = _stepper("Gap", "every_ms")
	var entrance_title: Label = UiKit.label("Entrance", &"Label")
	body.add_child(entrance_title)
	_entrance_box = HBoxContainer.new()
	_entrance_box.add_theme_constant_override(&"separation", 12)
	body.add_child(_entrance_box)
	last_label = UiKit.label("", &"SoftLabel")
	body.add_child(last_label)
	delete_button = UiKit.button("Delete group")
	delete_button.tapped.connect(_delete)
	body.add_child(delete_button)
	done_button = UiKit.button("Done", &"PrimaryButton")
	done_button.tapped.connect(request_close)
	body.add_child(done_button)
	editor.map_changed.connect(refresh)
	refresh()


func _stepper(title: String, key: String) -> StepperRow:
	var row: StepperRow = StepperRow.new(title)
	row.stepped.connect(func(dir: int, repeat: bool) -> void: step(key, dir, repeat))
	row.hold_ended.connect(editor.finish_hold)
	body.add_child(row)
	return row


## The group's data, or an empty Dictionary when the map no longer has it.
func data() -> Dictionary:
	var waves: Array[Dictionary] = editor.map.waves
	if wave < 0 or wave >= waves.size():
		return {}
	var groups: Array = waves[wave]["groups"]
	if group < 0 or group >= groups.size():
		return {}
	return groups[group]


## True when the group's creature is a boss: a boss group holds 1 or 2.
func is_boss() -> bool:
	var type: EnemyType = editor.catalog.enemy(StringName(data().get("enemy", "")))
	return type != null and type.boss


## One step of a field: "count", "at_ms" or "every_ms", along its list. `repeat` is true for the steps of
## a held button, which the editor counts as one change.
func step(key: String, dir: int, repeat: bool = false) -> void:
	editor.change(_apply_step.bind(key, dir), repeat, "%d.%d.%s" % [wave, group, key])


func _apply_step(key: String, dir: int) -> void:
	var item: Dictionary = data()
	if item.is_empty():
		return
	var value: int = int(item[key])
	if key == "count":
		value = clampi(value + dir, 1, _count_most())
	elif key == "at_ms":
		value = MapEditText.step(_starts, value, dir)
	else:
		value = MapEditText.step(_gaps, value, dir)
	item[key] = value


func _count_most() -> int:
	return CustomMap.BOSS_GROUP_MAX if is_boss() else CustomMap.GROUP_MAX


func choose_entrance(number: int) -> void:
	editor.change(func() -> void:
		var item: Dictionary = data()
		if not item.is_empty():
			item["entrance"] = number)


func _pick_creature() -> void:
	var item: Dictionary = data()
	if item.is_empty():
		return
	var picker: CreaturePicker = CreaturePicker.new(editor.catalog, editor.unlocked["creatures"], StringName(item["enemy"]))
	picker.picked.connect(set_creature)
	editor.open_sheet(picker)


## Picks a creature. A boss group holds 1 or 2, so picking a boss sets how many to 1.
func set_creature(id: StringName) -> void:
	editor.change(func() -> void:
		var item: Dictionary = data()
		if item.is_empty():
			return
		item["enemy"] = id
		var type: EnemyType = editor.catalog.enemy(id)
		if type != null and type.boss:
			item["count"] = 1)


func _delete() -> void:
	editor.change(func() -> void:
		var groups: Array = editor.map.waves[wave]["groups"]
		if group >= 0 and group < groups.size():
			groups.remove_at(group))
	request_close()


func refresh() -> void:
	var item: Dictionary = data()
	if item.is_empty():
		request_close()
		return
	var id: StringName = StringName(item["enemy"])
	creature_name.text = MapEditText.creature_name(editor.catalog, id)
	creature_icon.show_enemy(id)
	creature_row.overlay.accessibility_name = "Creature: %s" % creature_name.text
	var count: int = int(item["count"])
	count_row.show_value(str(count), count > 1, count < _count_most())
	var at: int = int(item["at_ms"])
	start_row.show_value("%s into the wave" % MapEditText.seconds(at), MapEditText.can_step(_starts, at, -1), MapEditText.can_step(_starts, at, 1))
	var every: int = int(item["every_ms"])
	gap_row.show_value("%s apart" % MapEditText.seconds(every), MapEditText.can_step(_gaps, every, -1), MapEditText.can_step(_gaps, every, 1))
	last_label.text = MapEditText.last_line(item)
	_show_entrances(int(item["entrance"]))


func _show_entrances(current: int) -> void:
	var numbers: Array[int] = editor.entrance_numbers()
	if numbers.is_empty():
		numbers = [1] as Array[int]
	if not numbers.has(current):
		numbers.append(current)
		numbers.sort()
	if numbers == entrance_buttons.keys():
		for number: int in numbers:
			MapEditor.choose_look(entrance_buttons[number], number == current)
		return
	for button: TapButton in entrance_buttons.values():
		_entrance_box.remove_child(button)
		if is_inside_tree():
			button.queue_free()
		else:
			button.free()
	entrance_buttons.clear()
	for number: int in numbers:
		var button: TapButton = UiKit.button(MapEditText.letter(number))
		button.accessibility_name = "Entrance %s" % MapEditText.letter(number)
		button.tapped.connect(choose_entrance.bind(number))
		MapEditor.choose_look(button, number == current)
		entrance_buttons[number] = button
		_entrance_box.add_child(button)
