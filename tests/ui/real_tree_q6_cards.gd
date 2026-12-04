# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## QA6 L3: the Play button of every level card of regions 1 to 12 shows without a scroll on a 20:9 phone
## (1080 x 2400) and on the Fold5 cover. The test runner has no scene tree, so tests/ui/test_q6_real_tree.gd
## starts this script in a second Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_q6_cards.gd
##     godot --path . --script res://tests/ui/real_tree_q6_cards.gd -- --out=<folder>   (screenshots)
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const SIZES: Array[Array] = [
	[Vector2(1080.0, 2400.0), Rect2(0.0, 80.0, 1080.0, 2250.0), "phone"],
	[Vector2(1080.0, 2767.0), Rect2(0.0, 96.0, 1080.0, 2500.0), "cover"],
]
const LAST_REGION: int = 12
const WATCHDOG_SECONDS: float = 600.0
const Bx: GDScript = preload("res://tests/ui/battle_fixtures.gd")

var failures: int = 0
var checks: int = 0
var _out: String = ""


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


func _frames(count: int = 3) -> void:
	for i: int in count:
		await process_frame


## The levels of regions 1 to LAST_REGION that exist, in id order.
func _ids(game: GameData) -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in Bx.all_level_ids():
		var parts: PackedStringArray = String(id).split("_")
		if parts.size() == 2 and parts[0].begins_with("r") and parts[0].substr(1).is_valid_int():
			if int(parts[0].substr(1)) <= LAST_REGION and game.levels.has(id):
				ids.append(id)
	return ids


func _run() -> void:
	if not _out.is_empty():
		DirAccess.make_dir_recursive_absolute(_out)
	var game: GameData = Bx.game()
	var ids: Array[StringName] = _ids(game)
	check(ids.size() >= 72, "levels of regions 1 to %d are there (%d)" % [LAST_REGION, ids.size()])
	for entry: Array in SIZES:
		await _cards(game, ids, entry[0] as Vector2, entry[1] as Rect2, entry[2] as String)
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _cards(game: GameData, ids: Array[StringName], size: Vector2, safe: Rect2, label: String) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var worst: float = 0.0
	for id: StringName in ids:
		var card: LevelCard = LevelCard.new(game, Progress.new(), id, false)
		holder.add_child(card)
		card.apply_layout(size, safe)
		await _frames(3)
		var view: Rect2 = card.scroll.get_global_rect()
		var play: Rect2 = card.play_button.get_global_rect()
		var room: float = view.end.y - play.end.y
		worst = minf(worst, room) if worst != 0.0 else room
		check(play.position.y >= view.position.y and play.end.y <= view.end.y + 0.5, "%s %s: Play shows without a scroll (button %.0f to %.0f, view ends %.0f)" % [label, id, play.position.y, play.end.y, view.end.y])
		check(play.size.y >= Layout.MIN_TOUCH, "%s %s: Play is at least 48 dp tall (%.0f)" % [label, id, play.size.y])
		if not _out.is_empty() and DisplayServer.get_name() != "headless" and (id == &"r12_l1" or id == &"r1_l1"):
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png(_out.path_join("q6_card_%s_%s.png" % [label, id]))
		card.queue_free()
		await _frames(1)
	print("INFO %s: least room under Play over %d cards: %.0f px" % [label, ids.size(), worst])
	vp.queue_free()
	await _frames(1)
