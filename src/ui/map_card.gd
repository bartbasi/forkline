# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapCard
extends PageFrame
## The map card (CUSTOM_MAPS 1.3): the map's name, its size and setup, the towers it allows by
## silhouette, whether towers can be damaged on it, its best score, and the buttons Play, Edit, Copy
## and Delete. A map that is not playable says so, turns Play off and makes Edit the main button. The map
## with the saved custom game says where that game is and offers Resume and Start over in place of
## Play. There is no Normal or Relaxed choice: custom maps are always Normal. The card asks the App
## and records nothing.

signal play_requested()
signal resume_requested()
signal edit_requested()
signal copy_requested()
signal delete_requested()

## The side of one allowed tower's silhouette.
const TOWER_SIDE: float = 96.0

var map_id: StringName
var playable: bool = false
var facts_label: Label
var setup_label: Label
var damage_label: Label
var best_label: Label
var not_ready_label: Label
var saved_label: Label
var tower_icons: Array[GlyphIcon] = []
var play_button: TapButton
var resume_button: TapButton
var edit_button: TapButton
var copy_button: TapButton
var delete_button: TapButton
## A refusal or a plain note under the buttons. Hidden while empty.
var note_label: Label


## `is_ready` is the play check passing. `saved` is the saved custom game when it is on this map,
## else null. `catalog` names the towers for the screen reader and says whether towers can be damaged.
func _init(map: CustomMap, catalog: Catalog, is_ready: bool, saved: SavedGame) -> void:
	super(map.name)
	map_id = map.id
	playable = is_ready
	facts_label = UiKit.label(MapText.card_facts(map), &"Label")
	column.add_child(facts_label)
	setup_label = UiKit.label(MapText.card_setup(map), &"Label")
	column.add_child(setup_label)
	column.add_child(_towers(map, catalog))
	if bool(map.level_data(catalog).get("tower_damage", false)):
		damage_label = UiKit.label(MapText.DAMAGE, &"Label")
		column.add_child(damage_label)
	best_label = UiKit.label(MapText.card_best(map), &"Label" if map.best >= 0 else &"SoftLabel")
	column.add_child(best_label)
	if not playable:
		not_ready_label = UiKit.label(MapText.NOT_READY, &"Label")
		column.add_child(not_ready_label)
	if saved != null and saved.battle != null:
		saved_label = UiKit.label(MapText.card_saved(saved.battle), &"Label")
		column.add_child(saved_label)
		resume_button = UiKit.button("Resume", &"PrimaryButton")
		resume_button.custom_minimum_size.y = 200.0
		resume_button.tapped.connect(func() -> void: resume_requested.emit())
		column.add_child(resume_button)
		play_button = UiKit.button("Start over", &"Button")
	else:
		play_button = UiKit.button("Play", &"PrimaryButton" if playable else &"Button")
		play_button.custom_minimum_size.y = 200.0
	play_button.disabled = not playable
	play_button.tapped.connect(func() -> void: play_requested.emit())
	column.add_child(play_button)
	var more: HBoxContainer = HBoxContainer.new()
	more.add_theme_constant_override(&"separation", 16)
	edit_button = UiKit.button("Edit", &"PrimaryButton" if not playable else &"Button")
	edit_button.tapped.connect(func() -> void: edit_requested.emit())
	more.add_child(edit_button)
	copy_button = UiKit.button("Copy")
	copy_button.tapped.connect(func() -> void: copy_requested.emit())
	more.add_child(copy_button)
	delete_button = UiKit.button("Delete")
	delete_button.tapped.connect(func() -> void: delete_requested.emit())
	more.add_child(delete_button)
	column.add_child(more)
	note_label = UiKit.label("", &"Label")
	note_label.visible = false
	column.add_child(note_label)
	if not playable:
		# Edit is the main button of a map that cannot be played yet: it goes first.
		column.move_child(more, play_button.get_index())


## Shows a note under the buttons. An empty text takes it away.
func say(text: String) -> void:
	note_label.text = text
	note_label.visible = not text.is_empty()


## The allowed towers, one silhouette each. The shape tells them apart, and the screen reader gets
## the tower's name.
func _towers(map: CustomMap, catalog: Catalog) -> Control:
	var flow: HFlowContainer = HFlowContainer.new()
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_theme_constant_override(&"h_separation", 12)
	flow.add_theme_constant_override(&"v_separation", 12)
	for type: StringName in map.towers:
		var icon: GlyphIcon = GlyphIcon.new(TOWER_SIDE).show_tower(type)
		var known: TowerType = catalog.tower(type) if catalog != null else null
		icon.accessibility_name = known.name if known != null else String(type)
		tower_icons.append(icon)
		flow.add_child(icon)
	return flow
