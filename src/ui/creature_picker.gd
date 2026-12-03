# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name CreaturePicker
extends EditSheet
## "Pick a creature" (docs/design/CUSTOM_MAPS.md 3.4): every creature the player has unlocked, in the
## order the campaign brings them, with "Flies" under each flyer. Then the heading "Bosses" and every
## unlocked boss. The Puff is never offered, because it only comes out of Puffballs.

signal picked(id: StringName)

var rows: Dictionary[StringName, TapRow] = {}
var bosses_heading: Label = null


## `unlocked` is CustomMap.unlocked()'s creature list. `current` is the creature chosen now.
func _init(catalog: Catalog, unlocked: Array[StringName], current: StringName) -> void:
	super("Pick a creature")
	var plain: Array[StringName] = []
	var bosses: Array[StringName] = []
	for id: StringName in unlocked:
		var type: EnemyType = catalog.enemy(id)
		if type == null or MapEditText.NEVER_OFFERED.has(id) or not Silhouettes.has_enemy(id):
			continue
		if type.boss:
			bosses.append(id)
		else:
			plain.append(id)
	for id: StringName in plain:
		_add_row(catalog.enemy(id), id == current)
	if not bosses.is_empty():
		bosses_heading = UiKit.heading("Bosses")
		body.add_child(bosses_heading)
		for id: StringName in bosses:
			_add_row(catalog.enemy(id), id == current)
	var cancel: TapButton = UiKit.button("Cancel")
	cancel.tapped.connect(request_close)
	body.add_child(cancel)


func _add_row(type: EnemyType, chosen: bool) -> void:
	var row: TapRow = TapRow.new()
	row.set_look(Palette.PANEL_RAISED, Palette.HONEY if chosen else Palette.PANEL_EDGE, 8 if chosen else 3, 20)
	var line: HBoxContainer = HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 20)
	line.add_child(GlyphIcon.new(96.0).show_enemy(type.id))
	var words: VBoxContainer = VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_child(UiKit.heading(type.name))
	if type.flying:
		words.add_child(UiKit.label("Flies", &"SoftLabel"))
	line.add_child(words)
	row.body.add_child(line)
	var id: StringName = type.id
	row.tapped.connect(func() -> void:
		request_close()
		picked.emit(id))
	rows[type.id] = row
	body.add_child(row)
