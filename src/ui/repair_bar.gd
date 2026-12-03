# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name RepairBar
extends BattlePanel
## The "Repair all for 120" button (EXPANSION2 5.5, 5.9). It shows in a build phase on a level with
## tower damage, while any tower is below full health, and nowhere else. One tap repairs every
## damaged and knocked out tower, all or nothing. When the gold is short the button wears a lock and
## a line says how much more is needed. A tap on a locked button is refused by the sim, which
## explains it in words. The button keeps the plain look, so "Start wave" stays the one honey
## button of the HUD (FUN_REVIEW_R1 item 3).
##
## Where it sits: in portrait in the dock, above the Paused strip and the preview, so the HUD never
## changes height and the map never moves; in landscape in the side column under the HUD.

var button: TapButton
var note_label: Label
## The gold it costs now, 0 while the bar is hidden.
var price: int = 0

var _box: BoxContainer
var _state: StringName = &"none"


func _init() -> void:
	super()
	_box = BoxContainer.new()
	_box.add_theme_constant_override(&"separation", 12)
	button = UiKit.wrapped(UiKit.button("", &"Button"))
	button.tapped.connect(repair_all)
	_box.add_child(button)
	note_label = UiKit.label("", &"SoftLabel")
	note_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	note_label.name = "RepairAllNote"
	_box.add_child(note_label)
	button.size_flags_stretch_ratio = 3.0
	note_label.size_flags_stretch_ratio = 2.0
	note_label.visible = false
	column.add_child(_box)
	visible = false


## True when this battle has tower damage and some tower is below its full health.
static func any_damaged(battle: Battle) -> bool:
	if battle == null or not battle.level.tower_damage:
		return false
	for tower: TowerState in battle.towers:
		if tower.stats != null and tower.stats.health > 0 and tower.health < tower.stats.health:
			return true
	return false


## True while the button is on offer: a build phase with a damaged tower.
func is_offered() -> bool:
	return battle != null and battle.phase == Battle.Phase.BUILD and any_damaged(battle)


func set_wide(value: bool) -> void:
	super(value)
	# Side by side in portrait, where height is dear. Stacked in the side column, which is narrow.
	_box.vertical = not value
	_state = &"none"
	refresh()


## Repairs every damaged tower, as a tap on the button does.
func repair_all() -> void:
	if battle == null:
		return
	var cost: int = battle.repair_all_cost()
	var result: StringName = battle.repair_all()
	finish(result, BattleText.shortfall(result, cost, battle.gold))
	refresh()


func refresh() -> void:
	if battle == null:
		return
	if not is_offered():
		visible = false
		price = 0
		_state = &"none"
		return
	price = battle.repair_all_cost()
	var ready: bool = battle.gold >= price
	button.text = BattleText.repair_all_text(price)
	var state: StringName = &"ready" if ready else &"poor"
	if state != _state:
		_state = state
		# Never by color alone: a repair that cannot be paid wears a lock and says why.
		button.icon = null if ready else IconTex.make(&"lock", 56)
		for color_state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color"]:
			button.add_theme_color_override(color_state, Palette.TEXT_SOFT)
		note_label.visible = not ready
	if not ready:
		note_label.text = BattleText.repair_note(&"poor", price - battle.gold)
	visible = true
