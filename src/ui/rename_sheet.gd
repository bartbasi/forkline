# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name RenameSheet
extends EditSheet
## "Rename map" (docs/design/CUSTOM_MAPS.md 1.5): a text field that drops every character a name may
## not hold as it is typed, the rule line, and the buttons Rename and Cancel. An empty name and a name
## another map already uses (ignoring case) are refused with a line, and the old name stays. The name
## is only ever shown as plain text.

signal name_chosen(new_name: String)

var field: LineEdit
var rule_label: Label
var message_label: Label
var rename_button: TapButton
var cancel_button: TapButton

var _current: String = ""
var _others: Array[String] = []


## `current` is the map's name now. `others` are the names of the player's other maps.
func _init(current: String, others: Array[String]) -> void:
	super("Rename map", true)
	_current = current
	_others = others.duplicate()
	field = LineEdit.new()
	field.text = current
	field.max_length = CustomMap.NAME_MAX
	field.custom_minimum_size = Vector2(0.0, Layout.MIN_TOUCH)
	field.select_all_on_focus = true
	field.add_theme_font_override(&"font", UiTheme.font(UiTheme.WEIGHT_BOLD))
	field.add_theme_font_size_override(&"font_size", UiTheme.FONT_BUTTON)
	for state: StringName in [&"font_color", &"font_selected_color", &"font_uneditable_color", &"caret_color"]:
		field.add_theme_color_override(state, Palette.TEXT_LIGHT)
	for style: StringName in [&"normal", &"focus", &"read_only"]:
		field.add_theme_stylebox_override(style, UiKit.box(Palette.PANEL_RAISED, Palette.HONEY if style == &"focus" else Palette.PANEL_EDGE, 5, 20, 24))
	field.text_changed.connect(_on_typed)
	field.text_submitted.connect(func(_text: String) -> void: _commit())
	body.add_child(field)
	rule_label = UiKit.label(MapEditText.NAME_RULE, &"SoftLabel")
	body.add_child(rule_label)
	message_label = UiKit.label("", &"Label")
	message_label.visible = false
	body.add_child(message_label)
	rename_button = UiKit.button("Rename", &"PrimaryButton")
	rename_button.tapped.connect(_commit)
	body.add_child(rename_button)
	cancel_button = UiKit.button("Cancel")
	cancel_button.tapped.connect(request_close)
	body.add_child(cancel_button)


## Types `text` into the field, as a player does: characters a name may not hold do not appear.
func type_text(text: String) -> void:
	field.text = text
	_on_typed(text)


func _on_typed(text: String) -> void:
	var kept: String = typing(text)
	if kept != text:
		var caret: int = field.caret_column - (text.length() - kept.length())
		field.text = kept
		field.caret_column = clampi(caret, 0, kept.length())
	message_label.visible = false


## What stays of typed text: letters, digits and the marks a name may hold, with a run of spaces made
## one, no space first and at most NAME_MAX characters. A space at the end stays, so words can be typed.
static func typing(text: String) -> String:
	var kept: String = ""
	for i: int in text.length():
		var c: int = text.unicode_at(i)
		var letter: bool = (c >= 65 and c <= 90) or (c >= 97 and c <= 122)
		var digit: bool = c >= 48 and c <= 57
		if not letter and not digit and not CustomMap.NAME_MARK_CODES.has(c):
			continue
		if c == 32 and (kept.is_empty() or kept.ends_with(" ")):
			continue
		kept += char(c)
	return kept.left(CustomMap.NAME_MAX)


## Taps Rename: the cleaned name goes on, or the reason it cannot shows.
func _commit() -> void:
	var clean: String = CustomMap.clean_name(field.text)
	if clean.is_empty():
		_say(MapEditText.NAME_EMPTY)
		return
	if clean.to_lower() != _current.to_lower() and MapText.is_taken(clean, _others):
		_say(MapEditText.NAME_TAKEN)
		return
	name_chosen.emit(clean)
	request_close()


func _say(text: String) -> void:
	message_label.text = text
	message_label.visible = true
