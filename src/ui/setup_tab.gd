# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name SetupTab
extends VBoxContainer
## The Setup tab of the map editor (docs/design/CUSTOM_MAPS.md 4.1): Rows, Starting gold, Gates, Towers up
## to tier (once tier 4 is unlocked), Lives (always the game's start lives), and the towers the map allows,
## one row each with its picture, its name and a check box. The rows update in place, so a held minus or
## plus is never rebuilt under the finger.

var editor: MapEditor
var rows_row: StepperRow
var gold_row: StepperRow
var gates_row: StepperRow
var tier_row: StepperRow
var lives_label: Label
var damage_label: Label
## The line under the Towers heading while the top tier is above 3: the most towers a map allows.
var cap_label: Label
## The reason for the last refusal in Setup, until the next change.
var note_label: Label
## A tower row's lock mark and reason line, shown while that row cannot be ticked.
var tower_locks: Dictionary[StringName, TextureRect] = {}
var tower_reasons: Dictionary[StringName, Label] = {}
var tower_rows: Dictionary[StringName, TapRow] = {}
var tower_ticks: Dictionary[StringName, TickBox] = {}

var _towers_box: VBoxContainer
var _signature: Array[StringName] = []
var _golds: Array[int] = MapEditText.GOLDS


func _init(owner_editor: MapEditor) -> void:
	editor = owner_editor
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 20)
	rows_row = _stepper("Rows", &"rows", "Rows are added and taken away at the bottom.")
	gold_row = _stepper("Starting gold", &"gold", "")
	gates_row = _stepper("Gates", &"gates", "Each gate needs a socket on the map.")
	tier_row = _stepper("Towers up to tier", &"tier", "")
	var lives: HBoxContainer = HBoxContainer.new()
	lives.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lives_title: Label = UiKit.label("Lives", &"Label")
	lives_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lives.add_child(lives_title)
	lives_label = UiKit.heading("")
	lives_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	lives.add_child(lives_label)
	add_child(lives)
	add_child(UiKit.label("Every map starts with %d lives." % editor.catalog.rules.start_lives, &"SoftLabel"))
	add_child(UiKit.heading("Towers"))
	add_child(UiKit.label("Pick the towers you can build on this map.", &"SoftLabel"))
	cap_label = UiKit.label(MapEditText.tower_cap_line(), &"SoftLabel")
	add_child(cap_label)
	note_label = UiKit.label("", &"Label")
	note_label.visible = false
	add_child(note_label)
	_towers_box = VBoxContainer.new()
	_towers_box.add_theme_constant_override(&"separation", 12)
	_towers_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_towers_box)
	damage_label = UiKit.label("Towers can be damaged on this map, because its waves bring creatures that hurt towers.", &"Label")
	add_child(damage_label)


func _stepper(title: String, field: StringName, note: String) -> StepperRow:
	var row: StepperRow = StepperRow.new(title)
	row.stepped.connect(func(dir: int, repeat: bool) -> void: editor.step_setup(field, dir, repeat))
	row.hold_ended.connect(editor.finish_hold)
	add_child(row)
	if not note.is_empty():
		add_child(UiKit.label(note, &"SoftLabel"))
	return row


## The towers to list: every unlocked tower in the campaign's order, then any tower the map holds that
## is not unlocked (from a changed file), so the player can untick it.
func listed() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in editor.unlocked["towers"]:
		out.append(id)
	for id: StringName in editor.map.towers:
		if not out.has(id):
			out.append(id)
	return out


## Says why a tick or a step was refused, under the Towers list.
func say(text: String) -> void:
	note_label.text = text
	note_label.visible = not text.is_empty()


func refresh() -> void:
	say("")
	var map: CustomMap = editor.map
	var rows: int = map.grid.size()
	rows_row.show_value(str(rows), rows > CustomMap.ROWS_MIN, rows < CustomMap.ROWS_MAX)
	gold_row.show_value(ScoreScreen.commas(map.start_gold), MapEditText.can_step(_golds, map.start_gold, -1), MapEditText.can_step(_golds, map.start_gold, 1))
	gates_row.show_value(str(map.gates), map.gates > 0, map.gates < CustomMap.GATES_MAX)
	var open_tier: int = maxi(int(editor.unlocked["top_tier"]), map.top_tier)
	tier_row.visible = open_tier > LevelData.TOP_TIER_MIN
	tier_row.show_value(str(map.top_tier), map.top_tier > LevelData.TOP_TIER_MIN, map.top_tier < open_tier)
	lives_label.text = str(editor.catalog.rules.start_lives)
	var order: Array[StringName] = listed()
	if order != _signature:
		_rebuild_towers(order)
	for id: StringName in tower_ticks:
		tower_ticks[id].set_on(map.towers.has(id))
		var blocked: bool = editor.tower_tick_refused(id)
		tower_ticks[id].visible = not blocked
		tower_locks[id].visible = blocked
		tower_reasons[id].visible = blocked
		MapEditor.choose_row(tower_rows[id], map.towers.has(id))
	cap_label.visible = map.top_tier > LevelData.TOP_TIER_MIN
	damage_label.visible = bool(map.level_data(editor.catalog).get("tower_damage", false))


func _rebuild_towers(order: Array[StringName]) -> void:
	for row: TapRow in tower_rows.values():
		_towers_box.remove_child(row)
		if is_inside_tree():
			row.queue_free()
		else:
			row.free()
	tower_rows.clear()
	tower_ticks.clear()
	tower_locks.clear()
	tower_reasons.clear()
	_signature = order.duplicate()
	for id: StringName in order:
		var open: bool = editor.unlocked["towers"].has(id)
		var row: TapRow = TapRow.new()
		row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 20)
		var line: HBoxContainer = HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override(&"separation", 20)
		line.add_child(GlyphIcon.new(96.0).show_tower(id))
		var words: VBoxContainer = VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_child(UiKit.heading(MapEditText.tower_name(editor.catalog, id)))
		if not open:
			words.add_child(UiKit.label("Not unlocked yet", &"SoftLabel"))
		var reason: Label = UiKit.label(MapEditText.tower_cap_row(), &"SoftLabel")
		reason.visible = false
		words.add_child(reason)
		line.add_child(words)
		var tick: TickBox = TickBox.new()
		line.add_child(tick)
		var lock: TextureRect = TextureRect.new()
		lock.texture = IconTex.make(&"lock", 72)
		lock.custom_minimum_size = Vector2(72.0, 72.0)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.accessibility_name = "Locked: %s" % MapEditText.tower_cap_row()
		lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lock.visible = false
		line.add_child(lock)
		row.body.add_child(line)
		row.overlay.accessibility_name = MapEditText.tower_name(editor.catalog, id)
		row.tapped.connect(editor.toggle_tower.bind(id))
		tower_rows[id] = row
		tower_ticks[id] = tick
		tower_locks[id] = lock
		tower_reasons[id] = reason
		_towers_box.add_child(row)
