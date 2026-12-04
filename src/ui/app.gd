# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name App
extends Control
## The app glue (docs/ARCHITECTURE.md 3.6): boots the data, the saves and the sound,
## switches between screens, keeps panels above them, runs the game flow, saves
## when the app is left, lays everything out for the window and handles the back
## button.
##
## Screens form a stack. Only the top one shows. Modals (Settings, Pause, a
## confirm) sit above the stack; a page opened from a modal hides the modals
## until the player comes back to where it started. The back button closes the
## top modal first, then goes back one page, in a battle it opens Pause, and on
## the front door it quits. Everything is saved the moment it changes, so quitting
## loses nothing.
##
## The flow: Play opens the mode screen. Campaign opens the level list and a
## level's card. Roguelite and Daily open their run card. A battle starts from a card,
## or resumes from the Continue card. One game is saved per mode: a campaign level, a
## run, a daily and a custom map. A win records its stars; a level that is left or abandoned records
## nothing. A run or daily records its counters when it ends, and an abandoned one
## counts as lost at its current wave (RULES 14.7). Scores (scores.json, 15.8) are written at
## every end that earns one: a won level or Twist, a run, a daily. A scores file that cannot be
## written is logged once and play goes on.

## The map editor is asked to open on this map. The App builds it and pushes it.
signal editor_requested(map: CustomMap)
## The player turned sound effects on or off in Settings.
signal sound_changed(on: bool)
## The player turned music on or off in Settings.
signal music_changed(on: bool)
## Taps on the mode screen. The App answers all four itself.
signal continue_requested()
signal campaign_requested()
signal roguelite_requested()
signal daily_requested()

## Stars the roguelite and the daily need until the rules file says otherwise.
const RUN_STARS_DEFAULT: int = 12
## The run mode exists. Roguelite and Daily open with the stars rules.json asks for (RULES 16).
const RUNS_BUILT: bool = true
## The map editor exists (U14b). A test may set `editor_ready` to false to try the doors without it.
const EDITOR_BUILT: bool = true
## Two back presses closer than this are one press.
const BACK_GUARD_MS: int = 150

## Tests set these before build(); a real launch leaves them and the App makes its own.
## The App frees only the AudioService it made itself.
var data_root: String = "res://data"
var game: GameData = null
var store: SaveStore = null
## The map list in memory while the map screens are open (N17). Read once when My maps opens, kept in step
## with every write the App and the editor make, dropped when the last map screen closes.
var _maps_cache: Array[CustomMap] = []
var _maps_cached: bool = false
var audio: AudioService = null
## Seconds between the last creature and the end panel, so the last sparkles show.
var end_delay: float = 1.2
## Where the phone's date comes from: a Callable that returns a Time date dictionary
## (year, month, day). Empty means the phone's clock. Tests put a stand-in here.
var date_source: Callable = Callable()
## Where a new run's seed comes from: a Callable that returns a whole number from 0 to
## 2^32 - 1. Empty means a fresh random draw, the one unseeded draw in the game.
var seed_source: Callable = Callable()
## Where the time of day comes from, for the Advanced run offer (15.7): a Callable that returns
## whole seconds since 1970. Empty means the phone's clock. Tests put a stand-in here.
var clock_source: Callable = Callable()
## True when the map editor can open. Tests set it to try the editor's doors before it exists.
var editor_ready: bool = EDITOR_BUILT

var settings: Settings = null
var progress: Progress = null
## The daily's best result and streak.
var daily_record: DailyRecord = null
## The level, run and daily scores (scores.json). The Scores screen reads them.
var scores: Scores = null
## Every saved game, most recent first.
var saved_games: Array[SavedGame] = []
var probe: PerfProbe = null
## True when a bundled data file failed its check. Nothing else starts then.
var damaged: bool = false

var sound_on: bool = true
var music_on: bool = true
## rules.json keys, once the data is loaded. Only the Info guide uses them.
var rules: Dictionary = {}
## Creature and tower names by id, once the data is loaded. Only Info uses them.
var names: Dictionary = {}
var stars: int = 0
var runs_open: bool = false

var _backdrop: Backdrop
var _screens: Control
var _modal_layer: Control
var _stack: Array[ScreenFrame] = []
var _modals: Array[Modal] = []
var _front_door: FrontDoor
var _trash: Array[Node] = []
var _window: Vector2 = Vector2(1080.0, 2400.0)
var _safe: Rect2 = Rect2(0.0, 0.0, 1080.0, 2400.0)
## The stack size when a page first hid the modals; -1 when they are showing.
var _hidden_depth: int = -1

var _active: SavedGame = null
var _battle_screen: BattleScreen = null
var _end: Dictionary = {}
var _end_wait: float = 0.0
var _save_failed: bool = false
var _last_back_ms: int = -1000
## True while the App is pulling every screen off to reach the front door, so no list refills on the way.
var _leaving: bool = false


func _ready() -> void:
	build()
	get_tree().quit_on_go_back = false
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()


## Builds the backdrop, the layers and the front door, then loads the data, the saves
## and the sound. _ready calls it; a test may call it first to work without a scene
## tree. It runs once.
func build() -> void:
	if _front_door != null:
		return
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# The icons are drawn in code. Draw them now, not in the first wave.
	IconTex.prewarm()
	theme = UiTheme.build()
	_backdrop = Backdrop.new()
	# Behind the battle map, which sits at -5.
	_backdrop.z_index = -10
	add_child(_backdrop)
	_screens = _full_rect_control()
	add_child(_screens)
	_modal_layer = _full_rect_control()
	add_child(_modal_layer)
	_front_door = FrontDoor.new()
	_front_door.play_pressed.connect(open_mode)
	_front_door.info_pressed.connect(open_info)
	_front_door.about_pressed.connect(open_about)
	_front_door.settings_pressed.connect(open_settings)
	_screens.add_child(_front_door)
	_stack.append(_front_door)
	set_process(false)
	continue_requested.connect(_on_continue)
	campaign_requested.connect(_on_campaign)
	roguelite_requested.connect(_on_roguelite)
	daily_requested.connect(_on_daily)
	editor_requested.connect(_open_editor)
	_boot()
	apply_layout(_window, _safe)


# Boot (flow step 1).

func _boot() -> void:
	if game == null:
		game = GameData.load_from(data_root)
	if not game.problems.is_empty():
		_show_damaged()
		return
	if store == null:
		store = SaveStore.new()
	settings = store.load_settings()
	progress = store.load_progress()
	daily_record = store.load_daily()
	scores = store.load_scores()
	_merge_daily_record()
	saved_games = store.load_games(game)
	sound_on = settings.sound_on
	music_on = settings.music_on
	if audio == null:
		# The App owns the service it makes. A test that passes its own keeps it.
		audio = AudioService.new()
		add_child(audio)
	audio.set_enabled(sound_on)
	audio.set_music_on(music_on)
	audio.set_music(&"menu")
	_fill_info()
	_refresh_progress()


## Puts the daily that daily.json holds on the board of days, so a day played before the board
## existed shows there (15.8). Safe to repeat: the same day keeps its better result. The file is
## written only when something changed.
func _merge_daily_record() -> void:
	if daily_record == null or daily_record.best.is_empty():
		return
	var before: Dictionary = scores.to_data()
	scores.record_day(daily_record.day, daily_record.best)
	if scores.to_data() != before:
		_save_scores()


## Writes scores.json. A failed write is logged once and never stops play.
func _save_scores() -> void:
	if store != null and scores != null and not store.save_scores(scores):
		_log_save_failure()


## The phone's clock in whole seconds since 1970, or the stand-in tests put in `clock_source`.
func clock_now() -> int:
	return int(clock_source.call()) if clock_source.is_valid() else int(Time.get_unix_time_from_system())


## The Advanced offer, for the run card (15.7, PROGRESSION 3.1 and 3.2): -1 when Advanced runs do not
## show (run.json has no `advanced` block, or its level is not cleared), 0 when the offer is closed,
## and from 1 the minutes it has left. Open means the last counted run ended from `slack_s` before
## now to `window_s` ago.
func advanced_minutes() -> int:
	if game == null or scores == null or not ScoreScreen.advanced_cleared(game, progress):
		return -1
	var data: Dictionary = game.run.advanced
	var now: int = clock_now()
	if not scores.advanced_open(now, int(data["window_s"]), int(data["slack_s"])):
		return 0
	return RunOffer.minutes_left(data, true, now, scores.last_run_end)

func _show_damaged() -> void:
	damaged = true
	var screen: DamagedScreen = DamagedScreen.new()
	screen.close_requested.connect(_quit)
	push_screen(screen)


## The numbers and names the Info guide reads, from the Catalog.
func _fill_info() -> void:
	var r: GameRules = game.catalog.rules
	rules = {
		"start_lives": r.start_lives, "relaxed_lives_pct": r.relaxed_lives_pct,
		"relaxed_gold_pct": r.relaxed_gold_pct, "refund_pct": r.refund_pct,
		"early_bonus_pct": r.early_bonus_pct, "star2_lives": r.star2_lives,
		"max_waves_running": r.max_waves_running, "max_gates": r.max_gates, "run_stars": r.run_stars,
		"runs_built": RUNS_BUILT,
	}
	names = {}
	for id: StringName in game.catalog.tower_ids():
		names[id] = game.catalog.tower(id).name
	for id: StringName in game.catalog.enemy_ids():
		names[id] = game.catalog.enemy(id).name


func _refresh_progress() -> void:
	stars = progress.stars()
	runs_open = progress.runs_open(game)


func _exit_tree() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null and viewport.size_changed.is_connected(_on_viewport_resized):
		viewport.size_changed.disconnect(_on_viewport_resized)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back_pressed()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		leave_app()
	elif what == NOTIFICATION_PREDELETE:
		for node: Node in _trash:
			if is_instance_valid(node):
				node.free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_back_pressed()


func _process(delta: float) -> void:
	if _end.is_empty():
		set_process(false)
		return
	_end_wait -= delta
	if _end_wait <= 0.0:
		_show_end()


# Screens.

## The screen that is showing.
func current_screen() -> ScreenFrame:
	return _stack.back()


func screen_count() -> int:
	return _stack.size()


func modal_count() -> int:
	return _modals.size()


## The modal on top, or null.
func top_modal() -> Modal:
	return null if _modals.is_empty() else _modals.back()


## False while a page hides the modals.
func modals_showing() -> bool:
	return _modal_layer.visible


func front_door() -> FrontDoor:
	return _front_door


## The battle on screen, or null.
func battle_screen() -> BattleScreen:
	return _battle_screen


## The game being played, or null.
func active_game() -> SavedGame:
	return _active


## Puts a screen on top of the stack. Only it shows until it is popped.
func push_screen(screen: ScreenFrame) -> void:
	if not _modals.is_empty() and _hidden_depth < 0:
		_hidden_depth = _stack.size()
		_modal_layer.visible = false
	_stack.back().visible = false
	_stack.append(screen)
	_screens.add_child(screen)
	screen.back_requested.connect(pop_screen)
	screen.apply_layout(_window, _safe)


## Removes the top screen. The front door is never removed.
func pop_screen() -> void:
	if _stack.size() <= 1:
		return
	var gone: ScreenFrame = _stack.pop_back()
	if gone == _battle_screen:
		_battle_screen = null
	_screens.remove_child(gone)
	_discard(gone)
	_stack.back().visible = true
	if _hidden_depth == _stack.size():
		_hidden_depth = -1
		_modal_layer.visible = true
	var top: ScreenFrame = _stack.back()
	if top is ModeScreen and progress != null:
		_fill_mode(top as ModeScreen)
	elif top is MapsScreen and not _leaving and store != null:
		_fill_maps(top as MapsScreen)
	if _maps_cached and not _in_map_section():
		_drop_maps_cache()


func open_mode() -> void:
	if damaged:
		return
	var screen: ModeScreen = ModeScreen.new()
	_fill_mode(screen)
	screen.continue_pressed.connect(func() -> void: continue_requested.emit())
	screen.campaign_pressed.connect(func() -> void: campaign_requested.emit())
	screen.roguelite_pressed.connect(func() -> void: roguelite_requested.emit())
	screen.daily_pressed.connect(func() -> void: daily_requested.emit())
	screen.maps_pressed.connect(open_maps)
	screen.scores_pressed.connect(open_scores)
	push_screen(screen)


## The Scores screen (RULES 9.8). Read only: it shows the saved results and records nothing.
func open_scores() -> void:
	if damaged or scores == null:
		return
	var screen: ScoreScreen = ScoreScreen.new()
	var maps: Array[CustomMap] = _maps() if runs_open else ([] as Array[CustomMap])
	screen.populate(game, progress, scores, runs_open, ScoreScreen.advanced_cleared(game, progress), maps, _shown_streak(today()))
	push_screen(screen)


## The Continue card and the run locks, from the saved games and the progress.
func _fill_mode(screen: ModeScreen) -> void:
	screen.set_runs(runs_open, stars, int(rules.get("run_stars", RUN_STARS_DEFAULT)), RUNS_BUILT, daily_detail(), daily_regions())
	if saved_games.is_empty():
		screen.set_continue("", "")
		return
	screen.set_continue("Continue", _saved_text(saved_games[0]))


## The Daily button's second line: the day's best and the shown streak. "" keeps the plain line.
func daily_detail() -> String:
	var day: String = today()
	if day.is_empty():
		return "Check the phone's date."
	var saved: SavedGame = saved_game(SavedGame.DAILY)
	var saved_today: bool = saved != null and saved.run.day == day
	return ModeScreen.daily_detail(_best_for(day), _shown_streak(day), saved_today)


## The tier of the daily that is saved for today, or else of the day's record, or else the
## player's tier, and never above the tiers run.json has (contract 14.8). A daily in progress
## keeps its own tier, so the buttons and the card always name the regions it covers.
func daily_tier() -> int:
	if game == null or game.run == null:
		return 0
	var day: String = today()
	var tier: int = progress.tier(game)
	var saved: SavedGame = saved_game(SavedGame.DAILY)
	if saved != null and not day.is_empty() and saved.run.day == day:
		tier = saved.run.tier
	elif daily_record != null and daily_record.day == day and not day.is_empty():
		tier = daily_record.tier
	return clampi(tier, 0, mini(game.run.tiers.size(), RunData.NORMAL_TIERS))


## "Regions 1 to 6": what the daily covers (RULES 15). "" without run data.
func daily_regions() -> String:
	if game == null or game.run == null:
		return ""
	return RunCard.regions_text(RunCard.regions_last(game, daily_tier()))


## The phone's date as a day key such as "2026-10-24". "" when the date is not one a daily
## can use (before 2026 or after 2200), so no new daily starts (RULES 15).
func today() -> String:
	var date: Dictionary = date_source.call() if date_source.is_valid() else Time.get_date_dict_from_system()
	var key: String = RunSeeds.day_key(date)
	return key if RunSeeds.is_day_key(key) else ""


## The best daily result of this day, or {} for none. Another day's best is not shown.
func _best_for(day: String) -> Dictionary:
	if daily_record == null or daily_record.day != day:
		return {}
	return daily_record.best.duplicate()


## The streak the screens show: the saved one while its last day is today or yesterday.
func _shown_streak(day: String) -> int:
	if daily_record == null:
		return 0
	return Daily.shown_streak(daily_record.streak, daily_record.streak_day, day)


## "Level 1-2, The Fork. Wave 3 of 8." for the Continue card. A Twist says so: "Level 1-2 Twist".
## A run says "Roguelite run. Wave 3 of 18." (an Advanced one "Advanced run. Wave 3 of 18.") and a daily "Daily 2026-10-24. Wave 3 of 18.". A custom
## map says "Map: Twin Forks. Wave 3 of 10.".
func _saved_text(saved: SavedGame) -> String:
	if saved.mode == SavedGame.CUSTOM:
		# The battle holds its level, so the name is the map's as it was when the game began.
		return MapText.continue_text(saved.battle.level.name, saved.battle)
	if saved.mode != SavedGame.LEVEL:
		var head: String = "Daily %s" % saved.run.day if saved.mode == SavedGame.DAILY else ("Advanced run" if saved.run.advanced else "Roguelite run")
		return head + _progress_text(saved.battle)
	var level: LevelData = saved.battle.level
	var text: String = "Level %s, %s" % [CampaignText.number(game, saved.level_id), level.name]
	if saved.twist:
		text = "Level %s Twist, %s" % [CampaignText.number(game, saved.level_id), level.name]
	return text + _progress_text(saved.battle)


## ". Wave 3 of 8." or ". Ready to start.", then " Relaxed." on Relaxed.
func _progress_text(battle: Battle) -> String:
	var text: String = ". Ready to start."
	if battle.waves_started > 0:
		text = ". Wave %d of %d." % [BattleText.wave_number(battle), battle.wave_count()]
	if battle.relaxed:
		text += " Relaxed."
	return text


func open_info() -> void:
	push_screen(InfoScreen.new(rules, names, InfoContent.from_game(game)))


func open_about() -> void:
	var screen: AboutScreen = AboutScreen.new()
	screen.license_requested.connect(open_license)
	push_screen(screen)


## The license reader for one About row (a LicenseText kind).
func open_license(kind: StringName) -> void:
	var titles: Dictionary[StringName, String] = {
		LicenseText.FORKLINE: "Forkline",
		LicenseText.GODOT: "Godot Engine",
		LicenseText.FONT: "Outfit font",
	}
	push_screen(LicenseViewer.new(titles.get(kind, "License"), LicenseText.build(kind)))


# Modals.

func open_settings() -> void:
	var panel: SettingsPanel = SettingsPanel.new(sound_on, music_on)
	panel.sound_changed.connect(_on_sound_changed)
	panel.music_changed.connect(_on_music_changed)
	panel.about_requested.connect(open_about)
	open_modal(panel)


## Shows a modal above everything. It frees itself from here when it closes.
func open_modal(modal: Modal) -> void:
	_modals.append(modal)
	_modal_layer.add_child(modal)
	modal.closed.connect(_modal_closed.bind(modal))
	modal.apply_layout(_window, _safe)


func _modal_closed(modal: Modal) -> void:
	if not _modals.has(modal):
		return
	_modals.erase(modal)
	_modal_layer.remove_child(modal)
	_discard(modal)


## Closes every modal, the top one first.
func close_all_modals() -> void:
	for modal: Modal in _modals.duplicate():
		modal.closed.emit()
	_hidden_depth = -1
	_modal_layer.visible = true


## The sound toggle (the master switch, sound effects and music together), from Settings or the
## level's sound button: kept in Settings, saved, applied to the AudioService, and shown on the
## level's button. The music setting is not touched.
func _on_sound_changed(on: bool) -> void:
	sound_on = on
	if settings != null:
		settings.sound_on = on
		if store != null and not store.save_settings(settings):
			_log_save_failure()
	if audio != null:
		audio.set_enabled(on)
	_show_sound_state()
	sound_changed.emit(on)


## The music toggle, from Settings: kept in Settings, saved, applied to the AudioService.
func _on_music_changed(on: bool) -> void:
	music_on = on
	if settings != null:
		settings.music_on = on
		if store != null and not store.save_settings(settings):
			_log_save_failure()
	if audio != null:
		audio.set_music_on(on)
	music_changed.emit(on)


## Tells the level on screen whether the sound is on.
func _show_sound_state() -> void:
	if _battle_screen != null:
		_battle_screen.set_sound_state(sound_on)


# Back button.

## Does what the back button does and says what it did: &"modal" (closed or
## answered the top modal, or opened Pause in a battle), &"page" (went back one
## page), or &"quit" (nothing left to close; the caller quits).
func handle_back() -> StringName:
	if damaged:
		return &"quit"
	if not _modals.is_empty() and _modal_layer.visible:
		_modals.back().request_close()
		return &"modal"
	if not _end.is_empty():
		_show_end()
		return &"modal"
	if _battle_screen != null and current_screen() == _battle_screen:
		# One press, one step: an open panel closes first, then the next press opens Pause.
		if not _battle_screen.close_panel_for_back():
			_battle_screen.pause()
		return &"modal"
	var editor: MapEditor = current_editor()
	if editor != null:
		# Done: the editor writes its map, and asks first when it could not.
		editor.back_pressed()
		return &"page"
	if _stack.size() > 1:
		pop_screen()
		return &"page"
	return &"quit"


## The one entry for a back press from the phone (the go-back notification) or from a
## keyboard (ui_cancel). If both ever arrive for one press, the second is ignored, so a
## press does exactly one step.
func _back_pressed() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_back_ms < BACK_GUARD_MS:
		return
	_last_back_ms = now
	if handle_back() == &"quit":
		_quit()


func _quit() -> void:
	leave_app()
	get_tree().quit()


# Layout.

## Lays every screen and panel out for a window of this size. The App calls it
## on every resize; tests call it directly.
func apply_layout(window: Vector2, safe: Rect2) -> void:
	_window = window
	_safe = safe
	for screen: ScreenFrame in _stack.duplicate():
		screen.apply_layout(window, safe)
	for modal: Modal in _modals.duplicate():
		modal.apply_layout(window, safe)


func _on_viewport_resized() -> void:
	var viewport: Viewport = get_viewport()
	apply_layout(viewport.get_visible_rect().size, Layout.safe_rect(viewport))


func _full_rect_control() -> Control:
	var c: Control = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Frees a node that has been taken off the screen: at the end of the frame
## when the app is running. With no running scene tree (tests) the node waits in
## the trash and goes when the App itself is freed.
func _discard(node: Node) -> void:
	if is_inside_tree():
		node.queue_free()
	else:
		_trash.append(node)


# Saving (flow step 4, docs/ARCHITECTURE.md 5.1).

## The app is being left: home, another app, a call, a close. A wave that is running
## is paused first, then the game is saved at that exact moment.
func leave_app() -> void:
	var editor: MapEditor = current_editor()
	if editor != null:
		editor.flush()
	if _active == null:
		return
	if _battle_screen != null and _battle_screen.pause_for_leave():
		return
	save_active()


## Saves the game on screen at this moment, and remembers it for the Continue card.
func save_active() -> void:
	if _active == null or store == null or not _active.can_save():
		return
	if store.save_game(_active):
		_remember(_active)
	else:
		_log_save_failure()


## Saves the progress (stars, Twists, first sights) and refreshes the star count.
func save_progress() -> void:
	if store != null and progress != null and not store.save_progress(progress):
		_log_save_failure()
	if progress != null:
		_refresh_progress()


func _log_save_failure() -> void:
	if not _save_failed:
		_save_failed = true
		push_warning("Forkline: a save could not be written. The game goes on.")


## Keeps the saved game in the list: one per mode, the most recent first.
func _remember(saved: SavedGame) -> void:
	_forget(saved.mode)
	saved_games.insert(0, saved)
	saved_games.sort_custom(func(a: SavedGame, b: SavedGame) -> bool: return a.order > b.order)


func _forget(mode: StringName) -> void:
	for i: int in range(saved_games.size() - 1, -1, -1):
		if saved_games[i].mode == mode:
			saved_games.remove_at(i)


func saved_game(mode: StringName) -> SavedGame:
	for saved: SavedGame in saved_games:
		if saved.mode == mode:
			return saved
	return null


## Ends the saved game of a mode, as if it were abandoned: deleted, nothing recorded.
func _end_saved(mode: StringName) -> void:
	if store != null:
		store.delete_game(mode)
	_forget(mode)


# The flow (flow steps 2, 3 and 5).

func _on_continue() -> void:
	if damaged or _battle_screen != null or saved_games.is_empty():
		return
	resume_game(saved_games[0])


func _on_campaign() -> void:
	if damaged:
		return
	var screen: CampaignMap = CampaignMap.new()
	_fill_levels(screen)
	screen.level_chosen.connect(open_level_card)
	push_screen(screen)


func _fill_levels(screen: CampaignMap) -> void:
	var saved: SavedGame = saved_game(SavedGame.LEVEL)
	screen.populate(game, progress, saved.level_id if saved != null else &"")


## Pushes the card of an open level.
func open_level_card(id: StringName) -> void:
	if damaged or not game.levels.has(id) or not progress.level_open(game, id):
		return
	var saved: SavedGame = saved_game(SavedGame.LEVEL)
	var is_saved: bool = saved != null and saved.level_id == id
	var card: LevelCard = LevelCard.new(game, progress, id, is_saved, is_saved and saved.battle.relaxed, is_saved and saved.twist, scores)
	card.play_requested.connect(request_start.bind(id))
	card.twist_requested.connect(request_start.bind(id, true))
	card.resume_requested.connect(func() -> void: resume_game(saved_game(SavedGame.LEVEL)))
	card.twist_resume_requested.connect(func() -> void: resume_game(saved_game(SavedGame.LEVEL)))
	push_screen(card)


## Starts a level, or its Twist. A saved level game ends first, and asks before it does.
func request_start(relaxed: bool, id: StringName, twist: bool = false) -> void:
	var saved: SavedGame = saved_game(SavedGame.LEVEL)
	if saved == null:
		start_level(id, relaxed, twist)
		return
	var dialog: ConfirmDialog = ConfirmDialog.new("Start a new game?",
		"Your saved game on %s ends. Nothing from it is recorded." % _saved_name(saved),
		"Start new game", "Keep saved game")
	dialog.confirmed.connect(func() -> void: start_level(id, relaxed, twist))
	open_modal(dialog)


## "level 1-2" or "the Twist of level 1-2", for the question above.
func _saved_name(saved: SavedGame) -> String:
	if saved.twist:
		return "the Twist of level %s" % CampaignText.number(game, saved.level_id)
	return "level %s" % CampaignText.number(game, saved.level_id)


## Starts a fresh level, or its Twist with the Twist's effects (docs/ARCHITECTURE.md 3.6). A Twist
## needs the level's three stars. Any saved level game is ended first.
func start_level(id: StringName, relaxed: bool, twist: bool = false) -> void:
	if damaged or _battle_screen != null or not game.levels.has(id):
		return
	var level: LevelData = game.levels[id]
	var effects: Array[Dictionary] = [] as Array[Dictionary]
	if twist:
		if level.twist_effects.is_empty() or not progress.twist_open(id):
			return
		effects = level.twist_effects
	var battle: Battle = Battle.create(level, game.catalog, relaxed, effects)
	if battle == null:
		return
	_end_saved(SavedGame.LEVEL)
	var saved: SavedGame = SavedGame.new()
	saved.mode = SavedGame.LEVEL
	saved.level_id = id
	saved.twist = twist
	saved.battle = battle
	_begin(saved, false)


## Opens a saved game on the Pause menu, at the exact moment it was left.
func resume_game(saved: SavedGame) -> void:
	if saved == null or _battle_screen != null or damaged:
		return
	_begin(saved, true)


func _begin(saved: SavedGame, resumed: bool) -> void:
	_active = saved
	_end = {}
	if probe == null and OS.is_debug_build():
		probe = PerfProbe.new()
		add_child(probe)
	var screen: BattleScreen = BattleScreen.new()
	screen.info_requested.connect(open_info)
	screen.settings_requested.connect(open_settings)
	screen.modal_requested.connect(open_modal)
	screen.probe = probe
	screen.save_requested.connect(save_active)
	screen.progress_changed.connect(save_progress)
	screen.ended.connect(_on_battle_ended)
	screen.restart_confirmed.connect(_on_battle_restart)
	screen.left.connect(_on_battle_left)
	screen.sound_changed.connect(_on_sound_changed)
	_battle_screen = screen
	push_screen(screen)
	# A custom map never touches the player's progress: its first sights go on a copy.
	screen.setup(saved.battle, audio, _scratch_progress() if saved.mode == SavedGame.CUSTOM else progress, region_of(saved))
	screen.set_sound_state(sound_on)
	if saved.run != null:
		screen.set_run(saved.run)
	if saved.mode == SavedGame.CUSTOM:
		screen.set_custom()
	audio.set_music(&"battle")
	if resumed:
		screen.pause()
	else:
		save_active()


## The ground a saved game is played on (docs/ARCHITECTURE.md 14.11): the campaign region that holds
## its level or Twist, and &"" for a run, a daily or a custom map, whose ground comes from the map's own features.
func region_of(saved: SavedGame) -> StringName:
	if saved.run != null or saved.mode == SavedGame.CUSTOM:
		return &""
	for region: Dictionary in game.campaign:
		if (region["levels"] as Array).has(saved.level_id):
			return region["id"]
	return &""


## "Restart" in Pause, after its question (RULES 4.10, 14.7). The game on screen ends and the
## same one starts again, on the same difficulty, at 1x. A campaign level or Twist records
## nothing, as when it is abandoned. A run or daily counts as lost at its current wave and
## records what an ended run records, then a new run starts (the daily starts again for the
## day it belongs to, at its tier).
func _on_battle_restart() -> void:
	var saved: SavedGame = _active
	if saved == null:
		return
	_active = null
	_end = {}
	close_all_modals()
	if saved.run != null:
		_record_run(saved.run)
	_end_saved(saved.mode)
	if _battle_screen != null and current_screen() == _battle_screen:
		pop_screen()
	if saved.mode == SavedGame.CUSTOM:
		# A map starts over on the level it was playing, and records nothing (CUSTOM_MAPS 6.2).
		start_custom_level(saved.battle.level)
	elif saved.run == null:
		start_level(saved.level_id, saved.battle.relaxed, saved.twist)
	elif saved.run.daily:
		if not damaged and _battle_screen == null and RUNS_BUILT and runs_open:
			_begin_daily(saved.run.day, saved.run.tier)
	else:
		start_run(saved.battle.relaxed, saved.run.advanced)


## "Back to menu" in Pause: the game stays saved.
func _on_battle_left() -> void:
	save_active()
	_active = null
	_leave_to_front_door()


func _leave_to_front_door() -> void:
	close_all_modals()
	_end = {}
	_battle_screen = null
	_leaving = true
	while _stack.size() > 1:
		pop_screen()
	_leaving = false
	if audio != null:
		audio.set_music(&"menu")


## The level was won, lost or abandoned (flow step 5).
func _on_battle_ended(result: Dictionary) -> void:
	var saved: SavedGame = _active
	if saved == null:
		return
	_active = null
	_end_saved(saved.mode)
	if saved.mode == SavedGame.CUSTOM:
		_custom_ended(saved, result)
		return
	if saved.run != null:
		_run_ended(saved, bool(result.get("abandoned", false)))
		return
	if bool(result.get("abandoned", false)):
		_leave_to_front_door()
		return
	var id: StringName = saved.level_id
	var previous: int = progress.levels.get(id, 0)
	var previous_score: int = -1
	if bool(result.get("won", false)):
		if saved.twist:
			# A won Twist is cleared on either difficulty and earns no stars (RULES 13).
			progress.record_twist(id)
		else:
			progress.record_level(id, int(result.get("stars", 0)))
		save_progress()
		# The score is read against the best from before this win, then kept if it is higher (15.6, 15.8).
		# A level or Twist keeps its own best, and a loss records nothing.
		if scores != null and result.has("score"):
			previous_score = scores.best(id, saved.twist)
			scores.record_level(id, saved.twist, int(result["score"]))
			_save_scores()
	_end = {"result": result, "level": id, "previous": previous, "twist": saved.twist, "previous_score": previous_score}
	_end_wait = end_delay
	if end_delay <= 0.0 or not is_inside_tree():
		_show_end()
	else:
		set_process(true)


func end_pending() -> bool:
	return not _end.is_empty()


func _show_end() -> void:
	if _end.is_empty():
		return
	var pending: Dictionary = _end
	_end = {}
	set_process(false)
	close_all_modals()
	if pending.has("run"):
		_show_run_end(pending)
		return
	if pending.has("map"):
		_show_map_end(pending)
		return
	var id: StringName = pending["level"]
	var result: Dictionary = pending["result"]
	var twist: bool = bool(pending.get("twist", false))
	result["twist"] = twist
	# A Twist leads nowhere new: no next level, only a replay or the list.
	var next_id: StringName = &"" if twist else CampaignText.next_level(game, id)
	var panel: EndPanel = EndPanel.new(game, id, result, int(pending["previous"]), next_id, int(pending.get("previous_score", -1)))
	panel.next_requested.connect(_end_next.bind(id))
	panel.retry_requested.connect(_end_retry.bind(id, bool(result.get("relaxed", false)), twist))
	panel.levels_requested.connect(_end_levels)
	open_modal(panel)
	if audio != null and bool(result.get("won", false)):
		audio.play_ui(&"star")


func _end_levels() -> void:
	_show_levels()


func _end_next(id: StringName) -> void:
	_show_levels()
	var next: StringName = CampaignText.next_level(game, id)
	if next != &"":
		open_level_card(next)


func _end_retry(id: StringName, relaxed: bool, twist: bool = false) -> void:
	if _battle_screen != null and current_screen() == _battle_screen:
		pop_screen()
	start_level(id, relaxed, twist)


# Runs and the daily (flow steps 2, 3 and 5; RULES 14, 15).

func _on_roguelite() -> void:
	open_run_card(false)


func _on_daily() -> void:
	open_run_card(true)


## Pushes the card before a run or the daily. It needs the stars of RULES 16.
func open_run_card(daily: bool) -> void:
	if damaged or _battle_screen != null or not RUNS_BUILT or not runs_open:
		return
	var mode: StringName = SavedGame.DAILY if daily else SavedGame.RUN
	var day: String = today() if daily else ""
	var saved: SavedGame = saved_game(mode)
	var card: RunCard = RunCard.new(game, game.run, daily, day, _best_for(day) if daily else {}, _shown_streak(day) if daily else 0,
		_saved_run_line(saved), saved != null and saved.battle.relaxed, daily_regions() if daily else "",
		-1 if daily else advanced_minutes())
	card.start_requested.connect(request_start_run.bind(daily))
	card.advanced_requested.connect(func(relaxed: bool) -> void: request_start_run(relaxed, false, true))
	card.resume_requested.connect(func() -> void: resume_game(saved_game(mode)))
	push_screen(card)


## "Your saved run is on wave 4 of 18." for the run card, or "" when no game is saved.
func _saved_run_line(saved: SavedGame) -> String:
	if saved == null:
		return ""
	var what: String = "Advanced run" if saved.run.advanced else "run"
	if saved.mode == SavedGame.DAILY:
		what = "daily" if saved.run.day == today() else "daily from %s" % saved.run.day
	if saved.battle.waves_started == 0:
		return "Your saved %s is ready to start." % what
	return "Your saved %s is on wave %d of %d." % [what, BattleText.wave_number(saved.battle), saved.battle.wave_count()]


## Starts a run, an Advanced run or the daily. A saved game of that mode ends first, after a question,
## and it counts as lost at its current wave (RULES 14.7), so starting over never dodges a loss. The
## run card only offers `advanced` while the offer is open (15.7), so the clock is not asked here.
func request_start_run(relaxed: bool, daily: bool, advanced: bool = false) -> void:
	var saved: SavedGame = saved_game(SavedGame.DAILY if daily else SavedGame.RUN)
	if saved == null:
		_start_mode(daily, relaxed, advanced)
		return
	var what: String = "daily" if daily else ("Advanced run" if advanced else "run")
	var ends: String = "daily" if daily else ("Advanced run" if saved.run.advanced else "run")
	var dialog: ConfirmDialog = ConfirmDialog.new("Start a new %s?" % what,
		"Your saved %s ends now and counts as lost on its current wave." % ends,
		"Start new %s" % what, "Keep saved game")
	dialog.confirmed.connect(func() -> void:
		if _battle_screen != null or saved_game(saved.mode) != saved:
			return
		_record_run(saved.run)
		_end_saved(saved.mode)
		_start_mode(daily, relaxed, advanced))
	open_modal(dialog)


func _start_mode(daily: bool, relaxed: bool, advanced: bool = false) -> void:
	if daily:
		start_daily()
	else:
		start_run(relaxed, advanced)


## Starts a run: a fresh seed and the pool the progress unlocked. Any saved run is ended by the
## caller first. An Advanced run (15.7) takes the player's whole tier, so tiers 5 to 12 as their
## regions are cleared, and needs run.json's `advanced` block with its level cleared; a normal run
## takes at most the tier of RunData.NORMAL_TIERS.
func start_run(relaxed: bool = false, advanced: bool = false) -> void:
	if damaged or _battle_screen != null or not RUNS_BUILT or not runs_open:
		return
	if advanced and not ScoreScreen.advanced_cleared(game, progress):
		return
	var most: int = game.run.tiers.size() if advanced else mini(game.run.tiers.size(), RunData.NORMAL_TIERS)
	var tier: int = clampi(progress.tier(game), 0, most)
	var pool: Array[StringName] = game.run.pool(progress.unlock_counters(), tier)
	_begin_run(RunSession.start(_new_seed(), "", relaxed, pool, game.run, game.catalog, tier, advanced), SavedGame.RUN)


## Starts today's daily: the seed is the phone's date, always Normal, with every card in the pool.
## It does nothing when the date is no good (the card says so).
func start_daily() -> void:
	if damaged or _battle_screen != null or not RUNS_BUILT or not runs_open:
		return
	var day: String = today()
	if day.is_empty():
		return
	_begin_daily(day, daily_tier())


## Starts the daily of `day` at `tier`: always Normal, every card of the tier in the pool.
func _begin_daily(day: String, tier: int) -> void:
	_begin_run(RunSession.start(RunSeeds.daily_seed(day), day, false, game.run.card_ids(tier), game.run, game.catalog, tier), SavedGame.DAILY)


## A run that could not be made means the bundled files are broken (docs/ARCHITECTURE.md 3.4).
func _begin_run(session: RunSession, mode: StringName) -> void:
	if session == null:
		_show_damaged()
		return
	_end_saved(mode)
	var saved: SavedGame = SavedGame.new()
	saved.mode = mode
	saved.battle = session.battle
	saved.run = session
	_begin(saved, false)


func _new_seed() -> int:
	if seed_source.is_valid():
		return int(seed_source.call())
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.randomize()
	return int(generator.randi())


## A run or daily ended: won, lost or abandoned. The counters and the daily record are
## written, and a won or lost one shows its end panel.
func _run_ended(saved: SavedGame, abandoned: bool) -> void:
	var run: RunSession = saved.run
	var outcome: Dictionary = _record_run(run)
	if abandoned:
		_leave_to_front_door()
		return
	_end = {"run": outcome, "relaxed": saved.battle.relaxed, "daily": run.daily, "day": run.day,
		"advanced": run.advanced, "rank": int(outcome.get("rank", 0))}
	_end_wait = end_delay
	if end_delay <= 0.0 or not is_inside_tree():
		_show_end()
	else:
		set_process(true)


## Records a finished run (flow step 5, RULES 14.6, 15): the highest wave reached, the wins,
## and for a daily the count, the day's best and the streak. An abandoned run counts as lost
## at its current wave, which is what `result()` says of it. Then the scores (15.8): a daily goes on
## the board of days; a normal or Advanced run goes on its board of runs, and a run that counts for
## the Advanced offer (15.7) writes the time it ended. Returns the run's result with "rank", the
## place it took on its board (1 to 10, 0 for none and for a daily).
func _record_run(run: RunSession) -> Dictionary:
	var outcome: Dictionary = run.result()
	progress.raise(&"best_run_wave", int(outcome["reached"]))
	if bool(outcome["won"]):
		progress.bump(&"runs_won", 1)
		if not run.battle.relaxed:
			progress.bump(&"runs_won_normal", 1)
		if int(outcome["risks"]) >= 3:
			progress.bump(&"risky_wins", 1)
	if run.daily:
		progress.bump(&"dailies_finished", 1)
		daily_record.record_finish(run.day, {"won": outcome["won"], "waves": outcome["waves"], "lives": outcome["lives"]}, run.tier)
		if store != null and not store.save_daily(daily_record):
			_log_save_failure()
	save_progress()
	outcome["rank"] = _record_scores(run, outcome)
	return outcome


## The scores of a finished run, then scores.json. Returns the rank (0 for a daily or none).
func _record_scores(run: RunSession, outcome: Dictionary) -> int:
	if scores == null:
		return 0
	var rank: int = 0
	if run.daily:
		scores.record_day(run.day, outcome)
	else:
		rank = scores.record_run(outcome, run.battle.relaxed, run.advanced, today())
		if run.counts_for_offer():
			scores.end_run(clock_now())
	_save_scores()
	return rank


func _show_run_end(pending: Dictionary) -> void:
	var outcome: Dictionary = pending["run"]
	var daily: bool = bool(pending.get("daily", false))
	var relaxed: bool = bool(pending.get("relaxed", false))
	var day: String = String(pending.get("day", ""))
	var best: Dictionary = {}
	var streak: int = 0
	var now: String = ""
	if daily:
		best = _best_for(day)
		now = today()
		streak = _shown_streak(now if not now.is_empty() else day)
	var advanced: bool = bool(pending.get("advanced", false))
	var panel: RunEndPanel = RunEndPanel.new(game, outcome, relaxed, day, best, streak, now, advanced, int(pending.get("rank", 0)))
	panel.retry_requested.connect(_run_retry.bind(daily, relaxed, advanced))
	panel.menu_requested.connect(_run_menu)
	open_modal(panel)
	if audio != null and bool(outcome.get("won", false)):
		audio.play_ui(&"star")


## Play again and Try again: a new game of the kind that just ended, so an Advanced run repeats as
## Advanced, whether or not the offer is still open (as Restart in Pause does, 15.7).
func _run_retry(daily: bool, relaxed: bool, advanced: bool) -> void:
	if _battle_screen != null and current_screen() == _battle_screen:
		pop_screen()
	_start_mode(daily, relaxed, advanced)


## Back to the mode screen, where the Daily button shows the new best and streak.
func _run_menu() -> void:
	_leave_to_front_door()
	open_mode()


## The front door, the mode screen and the level list, with the lists up to date.
func _show_levels() -> void:
	_battle_screen = null
	_leaving = true
	while _stack.size() > 1:
		pop_screen()
	_leaving = false
	if audio != null:
		audio.set_music(&"menu")
	open_mode()
	_on_campaign()


# Custom maps (docs/ARCHITECTURE.md 15.9, CUSTOM_MAPS.md). The map maker opens with the roguelite. A map
# is always Normal, scores only and has no stars. Nothing here writes the progress, the daily or the
# scores: a win writes only the map's own best, and only when the stored map still has the content that
# was played.

## The My maps list, from the map files.
func open_maps() -> void:
	if damaged or not runs_open or store == null:
		return
	var screen: MapsScreen = MapsScreen.new()
	_maps_cache = store.load_maps()
	_maps_cached = true
	_fill_maps(screen)
	screen.new_requested.connect(request_new_map)
	screen.copy_level_requested.connect(open_copy_level)
	screen.map_chosen.connect(open_map_card)
	push_screen(screen)


func _fill_maps(screen: MapsScreen) -> void:
	screen.populate(game, progress, _maps(), saved_game(SavedGame.CUSTOM))


## The map list. While a map screen is open it is the list in memory, which no caller changes. Otherwise
## one read of the files, not kept.
func _maps() -> Array[CustomMap]:
	if _maps_cached:
		return _maps_cache
	var loaded: Array[CustomMap] = store.load_maps()
	if _in_map_section():
		_maps_cache = loaded
		_maps_cached = true
	return loaded


## True while My maps, a map card or the Copy a level page is on the stack.
func _in_map_section() -> bool:
	for screen: ScreenFrame in _stack:
		if screen is MapsScreen:
			return true
	return false


func _drop_maps_cache() -> void:
	_maps_cache = []
	_maps_cached = false


## The map with this id, or null. A copy the caller may change: the list in memory only changes when a
## write worked.
func _stored_map(id: StringName) -> CustomMap:
	for map: CustomMap in _maps():
		if map.id == id:
			return CustomMap.from_data(map.to_data()) if _maps_cached else map
	return null


## Writes a map. When it worked, the list in memory takes the written map. A failed write changes nothing.
func _save_map(map: CustomMap) -> bool:
	if not store.save_map(map):
		return false
	_cache_put(map)
	return true


## Puts a copy of a map that was just written into the list in memory, in id order. A map that cannot be
## copied drops the list, so the next use reads the files.
func _cache_put(map: CustomMap) -> void:
	if not _maps_cached:
		return
	var copy: CustomMap = CustomMap.from_data(map.to_data())
	if copy == null:
		_drop_maps_cache()
		return
	var at: int = _maps_cache.size()
	for i: int in _maps_cache.size():
		if _maps_cache[i].id == copy.id:
			_maps_cache[i] = copy
			return
		if at == _maps_cache.size() and _map_number(_maps_cache[i].id) > _map_number(copy.id):
			at = i
	_maps_cache.insert(at, copy)


## Takes a deleted map out of the list in memory.
func _cache_remove(id: StringName) -> void:
	for i: int in _maps_cache.size():
		if _maps_cache[i].id == id:
			_maps_cache.remove_at(i)
			return


static func _map_number(id: StringName) -> int:
	return String(id).substr(4).to_int()


## True when the saved custom game is on this map.
func _saved_on(id: StringName) -> SavedGame:
	var saved: SavedGame = saved_game(SavedGame.CUSTOM)
	return saved if saved != null and saved.level_id == id else null


## Pushes the card of a map.
func open_map_card(id: StringName) -> void:
	if damaged or not runs_open or store == null:
		return
	var map: CustomMap = _stored_map(id)
	if map == null:
		return
	var playable: bool = map.problems(game.catalog, CustomMap.unlocked(game, progress)).is_empty()
	var card: MapCard = MapCard.new(map, game.catalog, playable, _saved_on(id))
	card.play_requested.connect(request_start_map.bind(id))
	card.resume_requested.connect(func() -> void: resume_game(saved_game(SavedGame.CUSTOM)))
	card.edit_requested.connect(request_edit.bind(id))
	card.copy_requested.connect(copy_map.bind(id))
	card.delete_requested.connect(request_delete.bind(id))
	push_screen(card)


## Tells the player something on the map screen that is showing (a refusal, or that the editor is coming).
func _say_here(text: String) -> void:
	var top: ScreenFrame = current_screen()
	if top is MapsScreen:
		(top as MapsScreen).say(text)
	elif top is MapCard:
		(top as MapCard).say(text)


# New map, Copy a level, Copy.

## New map: a map with the defaults, in the editor. Until the editor exists it only says so.
func request_new_map() -> void:
	if not editor_ready:
		_say_here(MapText.EDITOR_SOON)
		return
	var maps: Array[CustomMap] = _maps()
	if maps.size() >= CustomMap.MAX_MAPS:
		_say_here(MapText.FULL)
		return
	var map: CustomMap = CustomMap.new_map(MapText.new_name(MapText.names_of(maps)), CustomMap.unlocked(game, progress))
	if not _save_map(map):
		_say_here(MapText.FULL)
		return
	_after_new_map(map)


func open_copy_level() -> void:
	if damaged or not runs_open:
		return
	var screen: CopyLevelScreen = CopyLevelScreen.new()
	screen.populate(game, progress)
	screen.level_chosen.connect(copy_level)
	push_screen(screen)


## Copy a level: a new map from a cleared level, under the level's name, numbered when taken.
func copy_level(id: StringName) -> void:
	var level: LevelData = game.levels.get(id)
	if damaged or not runs_open or level == null or not progress.cleared(id):
		return
	var maps: Array[CustomMap] = _maps()
	var copy: CustomMap = CustomMap.from_level(level, MapText.unique_name(level.name, MapText.names_of(maps)))
	if copy == null:
		return
	if maps.size() >= CustomMap.MAX_MAPS or not _save_map(copy):
		_close_map_pages()
		_say_here(MapText.FULL)
		return
	_after_new_map(copy)


## Copy, on a map card: the same map under the next free name, with no best.
func copy_map(id: StringName) -> void:
	var map: CustomMap = _stored_map(id)
	if damaged or map == null:
		return
	var maps: Array[CustomMap] = _maps()
	var copy: CustomMap = CustomMap.from_data(map.to_data())
	if copy == null:
		return
	copy.id = &""
	copy.best = -1
	copy.name = MapText.unique_name(map.name, MapText.names_of(maps))
	if maps.size() >= CustomMap.MAX_MAPS or not _save_map(copy):
		_say_here(MapText.FULL)
		return
	_after_new_map(copy)


## A map was made: back to the list, then into the editor, or, before the editor exists, to the new map's card.
func _after_new_map(map: CustomMap) -> void:
	_close_map_pages()
	if editor_ready:
		open_editor(map)
	else:
		open_map_card(map.id)


## Takes a map card or the Copy a level page off, so the list shows again.
func _close_map_pages() -> void:
	while current_screen() is MapCard or current_screen() is CopyLevelScreen:
		pop_screen()


## Opens the editor on a map: the signal builds it and pushes it.
func open_editor(map: CustomMap) -> void:
	editor_requested.emit(map)


## The map editor on screen, or null.
func current_editor() -> MapEditor:
	return _stack.back() as MapEditor


func _open_editor(map: CustomMap) -> void:
	if damaged or not runs_open or store == null or game == null or _battle_screen != null or map == null:
		return
	if current_editor() != null:
		return
	var editor: MapEditor = MapEditor.new(map, game, progress, store)
	editor.known_maps = _maps
	editor.written.connect(_cache_put)
	editor.done_requested.connect(_editor_done)
	editor.play_requested.connect(_editor_play.bind(editor))
	editor.sheet_requested.connect(open_modal)
	editor.refused.connect(_editor_refused)
	push_screen(editor)


## Done in the editor: the map is written, and the editor closes. When the write failed, it asks first.
func _editor_done() -> void:
	var editor: MapEditor = current_editor()
	if editor == null:
		return
	if editor.flush():
		pop_screen()
		return
	var dialog: ConfirmDialog = ConfirmDialog.new(MapEditText.UNSAVED_TITLE, MapEditText.UNSAVED_LINE, "Leave", "Keep editing")
	dialog.confirmed.connect(func() -> void:
		if current_editor() == editor:
			pop_screen())
	open_modal(dialog)


## Play in the editor: it has written the map. The editor closes and the map starts, with the question
## about a saved custom game on another map first.
func _editor_play(editor: MapEditor) -> void:
	if current_editor() != editor:
		return
	var id: StringName = editor.map.id
	pop_screen()
	request_start_map(id)


func _editor_refused() -> void:
	if audio != null:
		audio.play_ui(&"refuse")


# Edit and Delete.

## Edit, on a map card: asks first when the saved custom game is on this map, because editing ends it.
func request_edit(id: StringName) -> void:
	var map: CustomMap = _stored_map(id)
	if damaged or map == null:
		return
	var saved: SavedGame = _saved_on(id)
	if saved == null:
		_edit_map(map)
		return
	var dialog: ConfirmDialog = ConfirmDialog.new("Edit this map?", "Your saved game on it ends. Nothing from it is recorded.",
		"Edit map", "Keep saved game")
	dialog.confirmed.connect(func() -> void:
		if saved_game(SavedGame.CUSTOM) == saved:
			_edit_map(map))
	open_modal(dialog)


func _edit_map(map: CustomMap) -> void:
	if not editor_ready:
		_say_here(MapText.EDITOR_SOON)
		return
	if _saved_on(map.id) != null:
		_end_saved(SavedGame.CUSTOM)
	_close_map_pages()
	open_editor(map)


## Delete, on a map card: always asks. The map and its best go, and so does a saved game on it.
func request_delete(id: StringName) -> void:
	if damaged or _stored_map(id) == null:
		return
	var dialog: ConfirmDialog = ConfirmDialog.new("Delete this map?", MapText.delete_line(_saved_on(id) != null), "Delete map", "Keep map")
	dialog.confirmed.connect(_delete_map.bind(id))
	open_modal(dialog)


func _delete_map(id: StringName) -> void:
	if _saved_on(id) != null:
		_end_saved(SavedGame.CUSTOM)
	store.delete_map(id)
	_cache_remove(id)
	_close_map_pages()


# Playing a map.

## Play or Start over on a map card. A saved custom game, on any map, ends first, after a question.
func request_start_map(id: StringName) -> void:
	var saved: SavedGame = saved_game(SavedGame.CUSTOM)
	if saved == null:
		start_map(id)
		return
	var dialog: ConfirmDialog = ConfirmDialog.new("Start a new game?", MapText.start_over_line(saved.battle.level.name),
		"Start new game", "Keep saved game")
	dialog.confirmed.connect(func() -> void:
		if _battle_screen == null and saved_game(SavedGame.CUSTOM) == saved:
			start_map(id))
	open_modal(dialog)


## Starts a map from its first build phase. It needs the play check to pass. The map is written first,
## so the battle's level is the one on disk.
func start_map(id: StringName) -> void:
	if damaged or _battle_screen != null or not runs_open:
		return
	var map: CustomMap = _stored_map(id)
	if map == null or not map.problems(game.catalog, CustomMap.unlocked(game, progress)).is_empty():
		return
	if not _save_map(map):
		_log_save_failure()
	var level: LevelData = LevelData.from_data(map.level_data(game.catalog), game.catalog)
	if level == null:
		return
	start_custom_level(level)


## Starts a fresh battle on a custom level, always Normal. Any saved custom game ends first.
func start_custom_level(level: LevelData) -> void:
	if damaged or _battle_screen != null or level == null or not CustomMap.is_map_id(level.id):
		return
	var battle: Battle = Battle.create(level, game.catalog, false, [] as Array[Dictionary])
	if battle == null:
		return
	_end_saved(SavedGame.CUSTOM)
	var saved: SavedGame = SavedGame.new()
	saved.mode = SavedGame.CUSTOM
	saved.level_id = level.id
	saved.battle = battle
	_begin(saved, false)


## A copy of the progress, for the first sights of a map's game, so playing a map writes nothing to it.
func _scratch_progress() -> Progress:
	var copy: Progress = Progress.from_data(progress.to_data()) if progress != null else null
	return copy if copy != null else Progress.new()


## A map's game ended. Abandoning shows nothing. A win records the score as the map's best when the
## stored map still matches what was played (docs/ARCHITECTURE.md 15.9); a loss records nothing.
func _custom_ended(saved: SavedGame, result: Dictionary) -> void:
	if bool(result.get("abandoned", false)):
		_leave_to_front_door()
		return
	var shown: Dictionary = {"result": result, "name": saved.battle.level.name, "level": saved.battle.level,
		"id": saved.level_id, "previous": -1, "recorded": false}
	if bool(result.get("won", false)) and result.has("score"):
		shown.merge(_record_map_best(saved.battle.level, int(result["score"])), true)
	_end = {"map": shown}
	_end_wait = end_delay
	if end_delay <= 0.0 or not is_inside_tree():
		_show_end()
	else:
		set_process(true)


## Raises the best of the stored map with this level's id, when that map still has this level's
## content. {"previous": the best before (-1 for none), "recorded": whether this win counts}. A map that
## is gone, one that changed, and a write that failed all record nothing.
func _record_map_best(level: LevelData, score: int) -> Dictionary:
	var map: CustomMap = _stored_map(level.id)
	if map == null or not map.matches(level, game.catalog):
		return {"previous": -1, "recorded": false}
	var before: int = map.best
	if score > map.best:
		map.best = score
		if not _save_map(map):
			_log_save_failure()
			return {"previous": before, "recorded": false}
	return {"previous": before, "recorded": true}


func _show_map_end(pending: Dictionary) -> void:
	var shown: Dictionary = pending["map"]
	var panel: MapEndPanel = MapEndPanel.new(shown["result"], str(shown["name"]), int(shown["previous"]), bool(shown["recorded"]))
	panel.retry_requested.connect(_map_retry.bind(shown["level"]))
	panel.edit_requested.connect(_map_edit.bind(shown["id"]))
	panel.maps_requested.connect(_map_list)
	open_modal(panel)
	if audio != null and bool(shown["result"].get("won", false)):
		audio.play_ui(&"star")


## Play again and Try again: a new battle on the level that just ended.
func _map_retry(level: LevelData) -> void:
	if _battle_screen != null and current_screen() == _battle_screen:
		pop_screen()
	start_custom_level(level)


## "My maps" on the end panel: the front door, the mode screen and the map list.
func _map_list() -> void:
	_leave_to_front_door()
	open_mode()
	open_maps()


## "Edit map" on the end panel: the map list, then the editor on this map.
func _map_edit(id: StringName) -> void:
	_map_list()
	var map: CustomMap = _stored_map(id)
	if map != null:
		_edit_map(map)
