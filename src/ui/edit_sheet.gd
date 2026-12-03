# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name EditSheet
extends Modal
## A sheet of the map editor: a modal whose rows scroll when they are taller than the window, so a long
## list (the creature picker, What to fix) can always be reached. The back button closes it. The
## editor opens sheets through the App, which lays them out, so a fold keeps them.

## The most of the window's height the card may take, as a share of the room inside the safe area.
const HEIGHT_SHARE: float = 0.92

var scroll: ScrollContainer
var _max_height: float = 2000.0


func _init(title: String, top_aligned: bool = false) -> void:
	super(title)
	card.remove_child(body)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = int(TapButton.DEADZONE)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	card.add_child(scroll)
	body.minimum_size_changed.connect(_fit)
	if top_aligned:
		# The keyboard comes up from the bottom, so a box with a text field sits at the top.
		var center: Node = card.get_parent()
		center.remove_child(card)
		_margin.remove_child(center)
		center.free()
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		_margin.add_child(card)


func apply_layout(window_size: Vector2, safe: Rect2) -> void:
	super(window_size, safe)
	_max_height = maxf(Layout.MIN_TOUCH * 2.0, safe.size.y * HEIGHT_SHARE - 2.0 * Layout.PAD - 64.0)
	_fit()


## The scroll area is as tall as its rows, up to the room there is.
func _fit() -> void:
	if scroll == null:
		return
	scroll.custom_minimum_size.y = clampf(body.get_combined_minimum_size().y, 0.0, _max_height)
