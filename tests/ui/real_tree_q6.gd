# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## QA6 H1: no word of a tower's numbers ever breaks inside the word. Every tower panel at every
## tier and path, and every row of the build sheet, is opened in the real battle screen at the
## Fold5 inner size (the landscape side column), a narrow landscape window and the cover, and
## every text in the panel must be at least as wide as its longest word. The test runner has no
## scene tree, so tests/ui/test_q6_real_tree.gd starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_q6.gd
##     godot --path . --script res://tests/ui/real_tree_q6.gd -- --out=<folder>   (screenshots)
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const SIZES: Array = [
	[Vector2(1998.0, 2400.0), Rect2(0.0, 0.0, 1998.0, 2250.0), "inner"],
	[Vector2(1300.0, 1700.0), Rect2(0.0, 0.0, 1300.0, 1600.0), "narrow"],
	[Vector2(1080.0, 2767.0), Rect2(0.0, 0.0, 1080.0, 2617.0), "cover"],
]
const WATCHDOG_SECONDS: float = 1500.0
const LEVEL: StringName = &"r12_l1"
## Tower types whose panels are also shot, with the tier.
const SHOT_PANELS: Array = [[&"tinkers_shed", 6], [&"lighthouse", 1]]

const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

var failures: int = 0
var checks: int = 0
var _out: String = ""
var _shot_count: int = 0


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	create_timer(WATCHDOG_SECONDS).timeout.connect(func() -> void:
		print("FAIL watchdog: the checks did not finish")
		quit(2))
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL %s" % message)


func _frames(count: int = 5) -> void:
	for i: int in count:
		await process_frame


func _seen(catalog: Catalog) -> Progress:
	var progress: Progress = Progress.new()
	for id: StringName in catalog.tower_ids():
		progress.mark_seen(id)
	for id: StringName in catalog.enemy_ids():
		progress.mark_seen(id)
	return progress


func _run() -> void:
	if not _out.is_empty():
		DirAccess.make_dir_recursive_absolute(_out)
	for entry: Array in SIZES:
		await _size(entry[0], entry[1], entry[2])
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _battle() -> Battle:
	var data: Dictionary = Bx.game().levels[LEVEL].to_data()
	data["towers"] = Bx.game().catalog.tower_ids()
	data["start_gold"] = 5000
	var level: LevelData = LevelData.from_data(data, Bx.game().catalog)
	return Battle.create(level, Bx.game().catalog, false, [] as Array[Dictionary])


func _screen(size: Vector2, safe: Rect2, b: Battle) -> Array:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, _seen(b.catalog))
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _frames(6)
	screen.hint_banner.dismiss()
	await _frames(3)
	return [vp, screen]


## The widest word of a label's text, in pixels, in the font the label really uses.
static func widest_word(label: Label) -> float:
	var font: Font = label.get_theme_font(&"font")
	var font_size: int = label.get_theme_font_size(&"font_size")
	var widest: float = 0.0
	for word: String in label.text.split(" ", false):
		widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return widest


## Every visible label under `panel` is at least as wide as its longest word.
func _words(panel: Control, where: String) -> void:
	var bad: int = 0
	var seen: int = 0
	for node: Node in panel.find_children("*", "Label", true, false):
		var label: Label = node as Label
		if not label.is_visible_in_tree() or label.text.is_empty():
			continue
		seen += 1
		var need: float = widest_word(label)
		if label.size.x + 1.0 < need:
			bad += 1
			if bad <= 3:
				print("INFO %s: \"%s\" is %.0f wide, its longest word needs %.0f (%s)" % [where, label.text, label.size.x, need, _chain(label, panel)])
	check(seen > 0, "%s: the panel has text" % where)
	check(bad == 0, "%s: %d labels are narrower than their longest word" % [where, bad])


func _chain(node: Node, stop: Node) -> String:
	var parts: PackedStringArray = []
	var at: Node = node
	while at != null and at != stop:
		parts.append(at.get_class() + ("[%s]" % at.get("autowrap_mode") if at is Label else ""))
		at = at.get_parent()
	return " < ".join(parts)


func _shot(vp: SubViewport, name: String) -> void:
	if _out.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(_out.path_join("%s.png" % name))
	_shot_count += 1


func _size(size: Vector2, safe: Rect2, label: String) -> void:
	var catalog: Catalog = Bx.game().catalog
	var b: Battle = _battle()
	var made: Array = await _screen(size, safe, b)
	var vp: SubViewport = made[0]
	var screen: BattleScreen = made[1]
	var cell: Vector2i = b.level.spots[0]
	var count: int = 0
	for id: StringName in catalog.tower_ids():
		var type: TowerType = catalog.tower(id)
		# The build sheet: the numbers of this tower at tier 1.
		screen.tap_at(cell)
		await _frames()
		var sheet_ok: bool = screen.build_panel.is_open() and screen.build_panel.card_buttons.has(id)
		check(sheet_ok, "%s build sheet offers %s" % [label, id])
		if sheet_ok:
			screen.build_panel.select_tower(id)
			await _frames()
			_words(screen.build_panel, "%s build sheet, %s" % [label, id])
			if id == SHOT_PANELS[1][0]:
				await _shot(vp, "q6_%s_build_%s" % [label, id])
		screen.build_panel.close()
		await _frames(2)
		# The tower panel at every tier and path.
		var combos: Array = [[1, -1], [2, -1]]
		for tier: int in range(3, type.top_tier() + 1):
			combos.append([tier, 0])
			combos.append([tier, 1])
		for combo: Array in combos:
			var tier: int = combo[0]
			var spec: int = combo[1]
			if b.tower_at(cell) != null:
				b.sell_tower(cell)
			b.gold = 1000000
			var placed: StringName = b.place_tower(cell, id)
			check(placed == Battle.DONE, "%s: %s is placed (%s)" % [label, id, placed])
			if placed != Battle.DONE:
				continue
			var step: int = 2
			while step <= tier:
				var result: StringName = b.upgrade_tower(cell, spec if step == 3 else -1)
				check(result == Battle.DONE, "%s: %s reaches tier %d (%s)" % [label, id, step, result])
				if result != Battle.DONE:
					break
				step += 1
			await _frames(2)
			screen.tap_at(cell)
			await _frames()
			var where: String = "%s tower panel, %s tier %d path %d" % [label, id, tier, spec]
			check(screen.tower_panel.is_open() and screen.tower_panel.is_visible_in_tree(), "%s opens" % where)
			if screen.tower_panel.is_open():
				_words(screen.tower_panel, where)
				if tier == SHOT_PANELS[0][1] and id == SHOT_PANELS[0][0] and spec == 1:
					await _shot(vp, "q6_%s_tower_%s_t%d" % [label, id, tier])
				screen.tower_panel.close()
			count += 1
		if b.tower_at(cell) != null:
			b.sell_tower(cell)
		await _frames(2)
	print("INFO %s: %d tower panels opened" % [label, count])
	vp.queue_free()
	await _frames(2)
