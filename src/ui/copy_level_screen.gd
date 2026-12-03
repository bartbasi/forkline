# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name CopyLevelScreen
extends PageFrame
## "Copy a level" (CUSTOM_MAPS 1.4): every cleared campaign level that the map maker can hold
## (CustomMap.from_level accepts it), under its region's heading, each row with the level's number and
## name as the campaign shows them. A tap asks the App to copy that level into a new map. Nothing is
## copied here.

signal level_chosen(id: StringName)

var note_label: Label
## The rows by level id.
var rows: Dictionary[StringName, TapButton] = {}


func _init() -> void:
	super("Copy a level")
	note_label = UiKit.label(MapText.COPY_LINE, &"SoftLabel")
	column.add_child(note_label)


## The levels this screen lists, in campaign order: cleared, and accepted by CustomMap.from_level.
static func copyable(game: GameData, progress: Progress) -> Array[StringName]:
	var out: Array[StringName] = []
	for region: Dictionary in game.campaign:
		for id: StringName in region["levels"]:
			var level: LevelData = game.levels.get(id)
			if level != null and progress.cleared(id) and CustomMap.from_level(level, "Copy") != null:
				out.append(id)
	return out


func populate(game: GameData, progress: Progress) -> void:
	var list: Array[StringName] = copyable(game, progress)
	if list.is_empty():
		column.add_child(UiKit.label(MapText.COPY_NONE, &"SoftLabel"))
		return
	for index: int in game.campaign.size():
		var shown: Array[StringName] = []
		for id: StringName in game.campaign[index]["levels"]:
			if list.has(id):
				shown.append(id)
		if shown.is_empty():
			continue
		var box: VBoxContainer = UiKit.section()
		box.add_child(UiKit.heading(ScoreScreen.region_heading(index + 1, str(game.campaign[index]["name"]))))
		for id: StringName in shown:
			var row: TapButton = UiKit.button(CampaignText.title(game, id), &"CardButton")
			row.custom_minimum_size.y = Layout.MIN_TOUCH
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			row.tapped.connect(func() -> void: level_chosen.emit(id))
			rows[id] = row
			box.add_child(row)
		column.add_child(box.get_parent())
