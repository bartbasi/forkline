# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name StepperRow
extends HBoxContainer
## A name, a minus button, the value and a plus button (docs/design/CUSTOM_MAPS.md 3.5). The buttons are
## 48 dp or more. The row only reports the steps; the editor changes the map and sets the new value.

signal stepped(dir: int, repeat: bool)
signal hold_ended()

var title_label: Label
var value_label: Label
var minus: StepButton
var plus: StepButton


func _init(title: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 12)
	title_label = UiKit.label(title, &"Label")
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(title_label)
	minus = _button("-", "%s: less" % title, -1)
	add_child(minus)
	value_label = UiKit.heading("")
	value_label.custom_minimum_size.x = 400.0
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(value_label)
	plus = _button("+", "%s: more" % title, 1)
	add_child(plus)


func _button(text: String, spoken: String, dir: int) -> StepButton:
	var b: StepButton = StepButton.new()
	b.text = text
	b.accessibility_name = spoken
	b.theme_type_variation = &"Button"
	b.custom_minimum_size = Vector2(Layout.MIN_TOUCH, Layout.MIN_TOUCH)
	b.stepped.connect(func(repeat: bool) -> void: stepped.emit(dir, repeat))
	b.hold_ended.connect(func() -> void: hold_ended.emit())
	return b


## Shows `text` as the value and turns each button off when it cannot step.
func show_value(text: String, can_less: bool, can_more: bool) -> void:
	value_label.text = text
	minus.disabled = not can_less
	plus.disabled = not can_more
