# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name WavesTab
extends VBoxContainer
## The Waves tab of the map editor (docs/design/CUSTOM_MAPS.md 3.2): one row for each wave, "Wave 3",
## then its groups as the folded wave preview shows them (a picture, how many, the entrance letter),
## then "Strength 120%" when it is not 100%. "Add a wave" at the end. A tap on a row opens the wave.

signal wave_chosen(index: int)
signal add_requested()

var editor: MapEditor
var rows: Array[TapRow] = []
var add_button: TapButton
var note_label: Label

var _list: VBoxContainer


func _init(owner_editor: MapEditor) -> void:
	editor = owner_editor
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 16)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 16)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_list)
	add_button = UiKit.button("Add a wave", &"PrimaryButton")
	add_button.tapped.connect(func() -> void: add_requested.emit())
	add_child(add_button)
	note_label = UiKit.label("", &"Label")
	note_label.visible = false
	add_child(note_label)


func say(text: String) -> void:
	note_label.text = text
	note_label.visible = not text.is_empty()


func refresh() -> void:
	for row: TapRow in rows:
		_list.remove_child(row)
		if is_inside_tree():
			row.queue_free()
		else:
			row.free()
	rows.clear()
	var waves: Array[Dictionary] = editor.map.waves
	for index: int in waves.size():
		var row: TapRow = _row(index, waves[index])
		row.tapped.connect(func() -> void: wave_chosen.emit(index))
		rows.append(row)
		_list.add_child(row)


func _row(index: int, wave: Dictionary) -> TapRow:
	var row: TapRow = TapRow.new()
	row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 20)
	var strength: int = int(wave["strength"])
	var head: HBoxContainer = HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override(&"separation", 20)
	var title: Label = UiKit.heading("Wave %d" % (index + 1))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(title)
	var summary: String = "Wave %d" % (index + 1)
	if strength != 100:
		var level: Label = UiKit.label("Strength %s" % MapEditText.percent(strength), &"SoftLabel")
		level.autowrap_mode = TextServer.AUTOWRAP_OFF
		head.add_child(level)
		summary += ". Strength %s" % MapEditText.percent(strength)
	row.body.add_child(head)
	var chips: HFlowContainer = HFlowContainer.new()
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_constant_override(&"h_separation", 24)
	chips.add_theme_constant_override(&"v_separation", 4)
	for group: Dictionary in wave["groups"]:
		var chip: HBoxContainer = HBoxContainer.new()
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_theme_constant_override(&"separation", 4)
		var id: StringName = StringName(group["enemy"])
		chip.add_child(GlyphIcon.new(72.0).show_enemy(id))
		var text: Label = UiKit.label("%d %s" % [int(group["count"]), MapEditText.letter(int(group["entrance"]))])
		text.autowrap_mode = TextServer.AUTOWRAP_OFF
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.add_child(text)
		chips.add_child(chip)
		summary += ". %d %s from %s" % [int(group["count"]), MapEditText.creature_name(editor.catalog, id), MapEditText.letter(int(group["entrance"]))]
	row.body.add_child(chips)
	row.overlay.accessibility_name = summary
	return row
