# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name WaveSheet
extends EditSheet
## One wave (docs/design/CUSTOM_MAPS.md 3.3): its strength with minus and plus, what that means, how many
## creatures it spawns of the most a wave may, its groups in order (a tap opens the group), and the
## buttons Add a group, Copy wave and Delete wave. Every change goes through the editor.

const MAX_GROUPS_LINE: String = "A wave has at most 8 groups."

var editor: MapEditor
var wave: int = 0
var strength_row: StepperRow
var strength_label: Label
var count_label: Label
var group_rows: Array[TapRow] = []
var add_button: TapButton
var copy_button: TapButton
var delete_button: TapButton
var done_button: TapButton
var note_label: Label

var _group_box: VBoxContainer
var _strengths: Array[int] = MapEditText.STRENGTHS


func _init(edit: MapEditor, wave_index: int) -> void:
	super("Wave %d" % (wave_index + 1))
	editor = edit
	wave = wave_index
	strength_row = StepperRow.new("Strength")
	strength_row.stepped.connect(func(dir: int, repeat: bool) -> void: step_strength(dir, repeat))
	strength_row.hold_ended.connect(editor.finish_hold)
	body.add_child(strength_row)
	strength_label = UiKit.label("", &"SoftLabel")
	body.add_child(strength_label)
	count_label = UiKit.label("", &"Label")
	body.add_child(count_label)
	_group_box = VBoxContainer.new()
	_group_box.add_theme_constant_override(&"separation", 12)
	_group_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_group_box)
	add_button = UiKit.button("Add a group")
	add_button.tapped.connect(add_group)
	body.add_child(add_button)
	note_label = UiKit.label("", &"Label")
	note_label.visible = false
	body.add_child(note_label)
	copy_button = UiKit.button("Copy wave")
	copy_button.tapped.connect(copy_wave)
	body.add_child(copy_button)
	delete_button = UiKit.button("Delete wave")
	delete_button.tapped.connect(delete_wave)
	body.add_child(delete_button)
	done_button = UiKit.button("Done", &"PrimaryButton")
	done_button.tapped.connect(request_close)
	body.add_child(done_button)
	editor.map_changed.connect(refresh)
	refresh()


## The wave's data, or an empty Dictionary when the map no longer has it.
func data() -> Dictionary:
	var waves: Array[Dictionary] = editor.map.waves
	return waves[wave] if wave >= 0 and wave < waves.size() else {}


func step_strength(dir: int, repeat: bool = false) -> void:
	editor.change(_apply_strength.bind(dir), repeat, "%d.strength" % wave)


func _apply_strength(dir: int) -> void:
	var item: Dictionary = data()
	if not item.is_empty():
		item["strength"] = MapEditText.step(_strengths, int(item["strength"]), dir)


func add_group() -> void:
	var item: Dictionary = data()
	if item.is_empty():
		return
	if (item["groups"] as Array).size() >= CustomMap.MAX_GROUPS:
		_say(MAX_GROUPS_LINE)
		return
	_say("")
	editor.change(func() -> void:
		var groups: Array = data()["groups"]
		groups.append(MapEditor.default_group()))


func copy_wave() -> void:
	var item: Dictionary = data()
	if item.is_empty():
		return
	if editor.map.waves.size() >= CustomMap.MAX_WAVES:
		_say("A map has at most %d waves." % CustomMap.MAX_WAVES)
		return
	_say("")
	editor.change(func() -> void:
		editor.map.waves.insert(wave + 1, MapEditor.copy_wave_data(data())))


func delete_wave() -> void:
	editor.change(func() -> void:
		if wave >= 0 and wave < editor.map.waves.size():
			editor.map.waves.remove_at(wave))
	request_close()


func _open_group(index: int) -> void:
	editor.open_sheet(GroupSheet.new(editor, wave, index))


func _say(text: String) -> void:
	note_label.text = text
	note_label.visible = not text.is_empty()


func refresh() -> void:
	var item: Dictionary = data()
	if item.is_empty():
		request_close()
		return
	var strength: int = int(item["strength"])
	strength_row.show_value(MapEditText.percent(strength), MapEditText.can_step(_strengths, strength, -1), MapEditText.can_step(_strengths, strength, 1))
	strength_label.text = MapEditText.strength_line(strength)
	count_label.text = MapEditText.creature_line(item, editor.catalog)
	for row: TapRow in group_rows:
		_group_box.remove_child(row)
		if is_inside_tree():
			row.queue_free()
		else:
			row.free()
	group_rows.clear()
	var groups: Array = item["groups"]
	for index: int in groups.size():
		var group: Dictionary = groups[index]
		var id: StringName = StringName(group["enemy"])
		var row: TapRow = TapRow.new()
		row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 20)
		var line: HBoxContainer = HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override(&"separation", 20)
		line.add_child(GlyphIcon.new(96.0).show_enemy(id))
		var words: VBoxContainer = VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_child(UiKit.heading(MapEditText.creature_name(editor.catalog, id)))
		words.add_child(UiKit.label(MapEditText.group_line(group), &"SoftLabel"))
		line.add_child(words)
		row.body.add_child(line)
		row.overlay.accessibility_name = "%s. %s" % [MapEditText.creature_name(editor.catalog, id), MapEditText.group_line(group)]
		row.tapped.connect(_open_group.bind(index))
		group_rows.append(row)
		_group_box.add_child(row)
