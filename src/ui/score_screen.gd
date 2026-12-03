# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name ScoreScreen
extends PageFrame
## The scoreboards (RULES 9.8, PROGRESSION 5, docs/ARCHITECTURE.md 15.8): one read only screen
## with a tab for each board. Campaign: the total and stars, then every opened region with its
## score and stars, then every opened level in campaign order. Twists are listed under their level
## and are never added to a total. Roguelite: the 10 best normal runs, and the 10 best Advanced
## runs once Advanced runs exist. Daily: the streak, then the last 30 days played, newest first.
## My maps: each custom map's best, in the map list's order. Every number is written out, so no
## result rests on color. The screen records nothing and sends nothing. The Roguelite, Daily and
## My maps tabs show once the roguelite is open (12 stars); a player with only the Campaign board
## sees no tab bar.

## The player chose another board.
signal tab_changed(tab: StringName)

const CAMPAIGN: StringName = &"campaign"
const ROGUELITE: StringName = &"roguelite"
const DAILY: StringName = &"daily"
const MAPS: StringName = &"maps"
const ORDER: Array[StringName] = [CAMPAIGN, ROGUELITE, DAILY, MAPS]
const NOTE: String = "Your best results on this phone."
const EMPTY: String = "No scores yet."
## The star icon beside "2 of 3 stars", in logical px.
const STAR_SIDE: float = 48.0

## The tab buttons by tab. Only the tabs the player has open exist.
var tab_buttons: Dictionary[StringName, TapButton] = {}
var tab_bar: GridContainer
var note_label: Label
## The board on show.
var tab: StringName = CAMPAIGN

var _game: GameData = null
var _progress: Progress = null
var _scores: Scores = null
var _runs_open: bool = false
var _advanced_shown: bool = false
var _maps: Array[CustomMap] = []
var _streak: int = 0
var _head: MarginContainer
var _trash: Array[Node] = []


func _init() -> void:
	super("Scores")
	tab_bar = GridContainer.new()
	tab_bar.columns = 2
	tab_bar.add_theme_constant_override(&"h_separation", 16)
	tab_bar.add_theme_constant_override(&"v_separation", 16)
	tab_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	note_label = UiKit.label(NOTE, &"SoftLabel")
	note_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# The tabs and the note sit above the list, centered over the same width as its column. The
	# list keeps room for its scroll bar, so the head leaves the same room on the right.
	_head = MarginContainer.new()
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head_box: VBoxContainer = VBoxContainer.new()
	head_box.add_theme_constant_override(&"separation", 12)
	head_box.add_child(tab_bar)
	head_box.add_child(note_label)
	_head.add_child(head_box)
	scroll.get_v_scroll_bar().visibility_changed.connect(_fit_head)
	var root: Node = scroll.get_parent()
	root.add_child(_head)
	root.move_child(_head, scroll.get_index())


## Fills the boards from the data, the player's progress and scores. `runs_open` is the roguelite
## being open (12 stars), which opens the Roguelite, Daily and My maps tabs. `advanced_shown` is
## advanced_cleared(). `maps` are the custom maps, `streak` the streak the Daily card shows.
func populate(game: GameData, progress: Progress, scores: Scores, runs_open: bool, advanced_shown: bool, maps: Array[CustomMap], streak: int) -> void:
	_game = game
	_progress = progress
	_scores = scores
	_runs_open = runs_open
	_advanced_shown = advanced_shown
	_maps = maps
	_streak = streak
	_build_tabs()
	show_tab(tab)


## The boards the player has open, in tab order. Campaign is always one of them.
func available_tabs() -> Array[StringName]:
	if _runs_open:
		return ORDER.duplicate()
	return [CAMPAIGN]


## Shows one board. A tab that is not open shows the Campaign board.
func show_tab(wanted: StringName) -> void:
	tab = wanted if available_tabs().has(wanted) else CAMPAIGN
	for id: StringName in tab_buttons:
		BattlePanel.mark_chosen(tab_buttons[id], id == tab)
	_clear_body()
	if _game == null or _progress == null or _scores == null:
		return
	match tab:
		ROGUELITE:
			_build_roguelite()
		DAILY:
			_build_daily()
		MAPS:
			_build_maps()
		_:
			_build_campaign()
	scroll.scroll_vertical = 0


func _relayout() -> void:
	super()
	var width: float = Layout.content_width(window_size.x, safe)
	tab_bar.custom_minimum_size.x = width
	note_label.custom_minimum_size.x = width
	_fit_head()


## The head leaves the room the list keeps for its scroll bar, while the bar shows.
func _fit_head() -> void:
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	_head.add_theme_constant_override(&"margin_right", roundi(bar.get_combined_minimum_size().x) if bar.visible else 0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for node: Node in _trash:
			if is_instance_valid(node):
				node.free()
		_trash.clear()


# Texts. Static so the App and the tests can use them.

## True once the level that opens Advanced runs is cleared (15.7). False when the data has no
## Advanced block, so nothing about Advanced runs shows.
static func advanced_cleared(game: GameData, progress: Progress) -> bool:
	if game == null or game.run == null or progress == null or game.run.advanced.is_empty():
		return false
	return progress.cleared(StringName(game.run.advanced.get("level", &"")))


## 4500 is "4,500". Numbers of 1,000 and more use commas (PROGRESSION 5.1).
static func commas(value: int) -> String:
	var digits: String = str(absi(value))
	var out: String = ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("-" if value < 0 else "") + digits + out


## "Total: 45,210. Stars: 96 of 288."
static func total_text(total: int, stars: int, stars_of: int) -> String:
	return "Total: %s. Stars: %d of %d." % [commas(total), stars, stars_of]


## "Region 3: Willow Fen"
static func region_heading(number: int, region_name: String) -> String:
	return "Region %d: %s" % [number, region_name]


## "Score: 14,520. Stars: 16 of 18."
static func region_text(score: int, stars: int, stars_of: int) -> String:
	return "Score: %s. Stars: %d of %d." % [commas(score), stars, stars_of]


## "2 of 3 stars", and "1 of 3 stars" for one.
static func stars_text(stars: int) -> String:
	return "%d of 3 stars" % stars


## "Best: 4,500", or "No score yet" for a score below 0 (none).
static func best_text(score: int) -> String:
	return "No score yet" if score < 0 else "Best: %s" % commas(score)


## "1. Won with 14 lives left." or "4. Lost with 9 of 18 waves cleared."
static func run_text(rank: int, entry: Dictionary) -> String:
	return "%d. %s" % [rank, RunCard.best_text(entry)]


## "Normal, 2026-12-02" or "Relaxed, 2026-12-02". A run with no date says just "Normal".
static func run_detail(entry: Dictionary) -> String:
	var mode: String = "Relaxed" if bool(entry.get("relaxed", false)) else "Normal"
	var day: String = str(entry.get("day", ""))
	return mode if day.is_empty() else "%s, %s" % [mode, day]


## "2026-12-02: Won with 14 lives left."
static func day_text(entry: Dictionary) -> String:
	return "%s: %s" % [str(entry.get("day", "")), RunCard.best_text(entry)]


## The custom maps in the order of the player's map list: by name, A to Z, ignoring case
## (CUSTOM_MAPS 1.2), then by id number, so two maps that differ only in case keep a fixed order.
## MapsScreen lists its maps with this same function.
static func maps_in_order(maps: Array[CustomMap]) -> Array[CustomMap]:
	var out: Array[CustomMap] = maps.duplicate()
	out.sort_custom(func(a: CustomMap, b: CustomMap) -> bool:
		var left: String = a.name.to_lower()
		var right: String = b.name.to_lower()
		if left != right:
			return left < right
		return _id_number(a.id) < _id_number(b.id))
	return out


## The number in "map_12", or 0 for an id that has none (a map never saved).
static func _id_number(id: StringName) -> int:
	var text: String = String(id)
	return text.substr(4).to_int() if text.begins_with("map_") else 0


# The tab bar.

func _build_tabs() -> void:
	for id: StringName in tab_buttons:
		var old: TapButton = tab_buttons[id]
		tab_bar.remove_child(old)
		_drop(old)
	tab_buttons.clear()
	var shown: Array[StringName] = available_tabs()
	tab_bar.visible = shown.size() > 1
	for id: StringName in shown:
		var button: TapButton = UiKit.button(_tab_title(id), &"Button")
		button.tapped.connect(_on_tab.bind(id))
		tab_bar.add_child(button)
		tab_buttons[id] = button


static func _tab_title(id: StringName) -> String:
	match id:
		ROGUELITE:
			return "Roguelite"
		DAILY:
			return "Daily"
		MAPS:
			return "My maps"
	return "Campaign"


func _on_tab(id: StringName) -> void:
	if id == tab:
		return
	show_tab(id)
	tab_changed.emit(id)


# The Campaign board.

func _build_campaign() -> void:
	var stars_of: int = 0
	var stars: int = 0
	for region: Dictionary in _game.campaign:
		var list: Array[StringName] = region["levels"]
		stars_of += 3 * list.size()
		for id: StringName in list:
			stars += StarText.count(_progress.levels.get(id, 0))
	var top: VBoxContainer = UiKit.section()
	top.add_child(UiKit.heading(total_text(_scores.total(_game), stars, stars_of)))
	if _scores.levels.is_empty() and _scores.twists.is_empty():
		top.add_child(UiKit.label(EMPTY, &"SoftLabel"))
	column.add_child(top.get_parent())
	for index: int in _game.campaign.size():
		if _progress.region_open(_game, index):
			_add_region(index)


func _add_region(index: int) -> void:
	var data: Dictionary = _game.campaign[index]
	var list: Array[StringName] = data["levels"]
	var score: int = 0
	var stars: int = 0
	for id: StringName in list:
		score += maxi(_scores.best(id, false), 0)
		stars += StarText.count(_progress.levels.get(id, 0))
	var box: VBoxContainer = UiKit.section()
	box.add_child(UiKit.heading(region_heading(index + 1, str(data["name"]))))
	box.add_child(UiKit.label(region_text(score, stars, 3 * list.size()), &"SoftLabel"))
	for id: StringName in list:
		if _progress.level_open(_game, id):
			box.add_child(_level_row(id))
	column.add_child(box.get_parent())


## One level: its number and name, its stars as icons and in words, its best score, and under
## it its Twist when that is open.
func _level_row(id: StringName) -> Control:
	var rows: VBoxContainer = VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override(&"separation", 8)
	var title: Label = UiKit.label(CampaignText.title(_game, id))
	title.add_theme_font_override(&"font", UiTheme.font(UiTheme.WEIGHT_BOLD))
	rows.add_child(title)
	var count: int = StarText.count(_progress.levels.get(id, 0))
	var line: HBoxContainer = _line()
	for i: int in 3:
		line.add_child(StarIcon.new(STAR_SIDE, i < count))
	var words: Label = UiKit.label(stars_text(count), &"SoftLabel")
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	line.add_child(_best_label(_scores.best(id, false)))
	rows.add_child(line)
	var level: LevelData = _game.levels.get(id)
	if level != null and not level.twist_name.is_empty() and _progress.twist_open(id):
		var twist: HBoxContainer = _line()
		var name_label: Label = UiKit.label("Twist: %s" % level.twist_name, &"SoftLabel")
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		twist.add_child(name_label)
		twist.add_child(_best_label(_scores.best(id, true)))
		rows.add_child(twist)
	return rows


# The Roguelite board.

func _build_roguelite() -> void:
	column.add_child(_run_list("Runs", _scores.runs))
	if _advanced_shown:
		column.add_child(_run_list("Advanced runs", _scores.runs_advanced))


func _run_list(heading_text: String, list: Array[Dictionary]) -> Control:
	var box: VBoxContainer = UiKit.section()
	box.add_child(UiKit.heading(heading_text))
	if list.is_empty():
		box.add_child(UiKit.label(EMPTY, &"SoftLabel"))
	for i: int in list.size():
		var row: VBoxContainer = VBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override(&"separation", 4)
		row.add_child(UiKit.label(run_text(i + 1, list[i])))
		row.add_child(UiKit.label(run_detail(list[i]), &"SoftLabel"))
		box.add_child(row)
	return box.get_parent() as Control


# The Daily board.

func _build_daily() -> void:
	var box: VBoxContainer = UiKit.section()
	box.add_child(UiKit.heading(RunCard.streak_text(_streak)))
	if _scores.days.is_empty():
		box.add_child(UiKit.label(EMPTY, &"SoftLabel"))
	for entry: Dictionary in _scores.days:
		box.add_child(UiKit.label(day_text(entry)))
	column.add_child(box.get_parent())


# The My maps board.

func _build_maps() -> void:
	var box: VBoxContainer = UiKit.section()
	var maps: Array[CustomMap] = maps_in_order(_maps)
	if maps.is_empty():
		box.add_child(UiKit.label(EMPTY, &"SoftLabel"))
	for map: CustomMap in maps:
		var line: HBoxContainer = _line()
		var name_label: Label = UiKit.label(map.name)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(name_label)
		line.add_child(_best_label(map.best))
		box.add_child(line)
	column.add_child(box.get_parent())


# Small builders.

func _line() -> HBoxContainer:
	var line: HBoxContainer = HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 12)
	return line


## "Best: 4,500" in honey and bold, or "No score yet" in the soft text. The words say which.
func _best_label(score: int) -> Label:
	var label: Label = UiKit.label(best_text(score), &"Label" if score >= 0 else &"SoftLabel")
	label.size_flags_horizontal = Control.SIZE_SHRINK_END
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	if score >= 0:
		label.add_theme_font_override(&"font", UiTheme.font(UiTheme.WEIGHT_BOLD))
		label.add_theme_color_override(&"font_color", Palette.HONEY)
	return label


func _clear_body() -> void:
	for child: Node in column.get_children():
		column.remove_child(child)
		_drop(child)


func _drop(node: Node) -> void:
	if is_inside_tree():
		node.queue_free()
	else:
		_trash.append(node)
