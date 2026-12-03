# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name StepButton
extends TapButton
## The minus and plus of a stepper (docs/design/CUSTOM_MAPS.md 3.5). A tap steps once. Holding it steps
## again and again: `repeat` is true for those later steps, so the editor can count a whole hold as one
## change, and `hold_ended` tells it when the finger lets go.

signal stepped(repeat: bool)
signal hold_ended()

## How long a finger must stay down before the steps repeat, and the time between repeats.
const HOLD_DELAY: float = 0.45
const HOLD_EVERY: float = 0.1

var _holding: bool = false
var _held_for: float = 0.0
var _next: float = 0.0
var _repeated: bool = false


func _init() -> void:
	set_process(false)
	tapped.connect(_on_tapped)
	button_down.connect(_on_down)
	button_up.connect(_on_up)


func _on_down() -> void:
	_holding = true
	_held_for = 0.0
	_next = 0.0
	_repeated = false
	set_process(true)


func _on_up() -> void:
	_holding = false
	set_process(false)
	if _repeated:
		hold_ended.emit()


func _on_tapped() -> void:
	if not _repeated:
		stepped.emit(false)


## Advances the hold by `delta` seconds. _process calls it; tests call it too.
func hold_for(delta: float) -> void:
	if not _holding or disabled:
		return
	_held_for += delta
	if _held_for < HOLD_DELAY:
		return
	_next -= delta
	if _next <= 0.0:
		_next = HOLD_EVERY
		_repeated = true
		stepped.emit(true)


func _process(delta: float) -> void:
	hold_for(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_EXIT_TREE:
		_holding = false
		set_process(false)
