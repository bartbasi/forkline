# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends SceneTree
## Step U12a: tiers 4 to 6 and tower damage on the battle screen in a real scene tree
## (docs/ARCHITECTURE.md 15.2, 15.5, 15.14). At both Fold5 sizes and on a 20:9 and a 16:9 phone,
## on a map of 12 rows (it fits) and one of 20 (it scrolls): the Repair all bar (where it sits,
## its size, the safe area, it never moves the map), the tower sheet with its health and Repair
## button, the upgrade to tier 5, and a fold mid wave that keeps every tower's health. The test
## runner has no scene tree, so tests/ui/test_u12a_real_tree.gd starts this script in a second
## Godot process.
##
##     godot --headless --path . --script res://tests/ui/real_tree_u12a.gd
##
## Every problem prints a line starting with "FAIL". The exit code is 0 when nothing failed.

const COVER: Vector2 = Vector2(1080.0, 2767.0)
const COVER_SAFE: Rect2 = Rect2(0.0, 96.0, 1080.0, 2500.0)
const INNER: Vector2 = Vector2(1998.0, 2400.0)
const INNER_SAFE: Rect2 = Rect2(0.0, 0.0, 1998.0, 2250.0)
const P20_9: Vector2 = Vector2(1080.0, 2400.0)
const P20_9_SAFE: Rect2 = Rect2(0.0, 85.0, 1080.0, 2251.0)
const P16_9: Vector2 = Vector2(1080.0, 1920.0)
const P16_9_SAFE: Rect2 = Rect2(0.0, 60.0, 1080.0, 1796.0)
const SIZES: Array = [["cover", COVER, COVER_SAFE], ["inner", INNER, INNER_SAFE], ["20:9", P20_9, P20_9_SAFE], ["16:9", P16_9, P16_9_SAFE]]
const WATCHDOG_SECONDS: float = 900.0
const Tall: GDScript = preload("res://tests/ui/tall_fixtures.gd")
const Tx: GDScript = preload("res://tests/sim/fixtures/tower_fixtures.gd")
const Df: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")
## Three spots of the tall test maps (12 rows and 20 rows have different ones).
const SPOTS_12: Array[Vector2i] = [Vector2i(0, 2), Vector2i(2, 2), Vector2i(0, 3)]
const SPOTS_20: Array[Vector2i] = [Vector2i(1, 1), Vector2i(3, 3), Vector2i(5, 5)]

var failures: int = 0
var checks: int = 0


func _initialize() -> void:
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


func _run() -> void:
	for rows: int in [12, 20]:
		for entry: Array in SIZES:
			await _bar_and_sheet(entry[0], entry[1], entry[2], rows)
	await _no_damage_level()
	await _fold()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)


## A battle with tower damage on a tall fixture map: three towers (tier 1, tier 4 and tier 2),
## the first damaged, the second knocked out.
func _spots(rows: int) -> Array[Vector2i]:
	return SPOTS_20 if rows >= 20 else SPOTS_12


func _battle(rows: int) -> Battle:
	var b: Battle = Df.battle(Tall.grid(rows), Tall.waves(), {"start_gold": 100000, "gates": 1})
	var spots: Array[Vector2i] = _spots(rows)
	Tx.build(b, spots[0], &"sling_post")
	Tx.build(b, spots[1], &"pumpkin_catapult")
	for tier: int in [2, 3, 4]:
		b.upgrade_tower(spots[1], 0 if tier == 3 else -1)
	Tx.build(b, spots[2], &"sling_post")
	b.upgrade_tower(spots[2])
	var first: TowerState = b.tower_at(spots[0])
	first.health = 55
	var second: TowerState = b.tower_at(spots[2])
	second.health = 0
	second.knocked_out = true
	return b


## A screen in its own viewport. Returns [viewport, screen].
func _screen(size: Vector2, safe: Rect2, b: Battle) -> Array:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(size)
	root.add_child(vp)
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = UiTheme.build()
	vp.add_child(holder)
	var screen: BattleScreen = BattleScreen.new()
	screen.setup(b, null, Tall.seen(b.catalog))
	holder.add_child(screen)
	screen.apply_layout(size, safe)
	await _frames(6)
	screen.hint_banner.dismiss()
	await _frames(6)
	return [vp, screen]


func _free(made: Array) -> void:
	(made[0] as SubViewport).queue_free()
	await _frames(2)


func _inside(rect: Rect2, safe: Rect2) -> bool:
	return rect.position.x >= safe.position.x - 0.5 and rect.position.y >= safe.position.y - 0.5 \
			and rect.end.x <= safe.end.x + 0.5 and rect.end.y <= safe.end.y + 0.5


func _bar_and_sheet(label: String, size: Vector2, safe: Rect2, rows: int) -> void:
	var tag: String = "%s, %d rows" % [label, rows]
	var SPOTS: Array[Vector2i] = _spots(rows)
	var b: Battle = _battle(rows)
	var made: Array = await _screen(size, safe, b)
	var screen: BattleScreen = made[1]
	var bar: RepairBar = screen.repair_bar
	var landscape: bool = size.y < Layout.LANDSCAPE_BELOW * size.x
	check(screen.landscape == landscape, "%s: the layout follows the window" % tag)
	check(bar.visible and bar.is_inside_tree() and bar.is_visible_in_tree(), "%s: Repair all shows in a build phase with damage" % tag)
	var total: int = b.repair_all_cost()
	check(bar.button.text == "Repair all for %d" % total and total > 0, "%s: its price is the total (%s)" % [tag, bar.button.text])
	var rect: Rect2 = bar.button.get_global_rect()
	check(rect.size.y >= Layout.MIN_TOUCH - 0.5 and rect.size.x >= Layout.MIN_TOUCH, "%s: the button is a touch target (%s)" % [tag, rect.size])
	check(_inside(rect, safe), "%s: the button is inside the safe area (%s in %s)" % [tag, rect, safe])
	var hud_rect: Rect2 = screen.hud.get_global_rect()
	check(not rect.intersects(hud_rect), "%s: it does not cover the HUD" % tag)
	check(bar.get_parent() == (screen._side_box if landscape else screen._dock), "%s: it sits in the %s" % [tag, "side column" if landscape else "dock"])
	# It never moves the map or changes the HUD.
	var map_at: Vector2 = screen.map_view.global_position
	var map_scale: Vector2 = screen.map_view.scale
	var hud_height: float = hud_rect.size.y
	# Tap the tower sheet first, then repair all.
	screen.show_tower(SPOTS[1])
	for i: int in 12:
		screen.frame(0.1)
		await process_frame
	var panel: TowerPanel = screen.tower_panel
	check(screen.context_panel() == panel and panel.is_visible_in_tree(), "%s: the tower panel opens" % tag)
	check(panel.tier_label.text.begins_with("Tier 4 of 6"), "%s: the tier is words (%s)" % [tag, panel.tier_label.text])
	check(panel.upgrade_button != null and panel.upgrade_button.text.begins_with("Upgrade for"), "%s: tier 5 is on offer" % tag)
	check(panel.health_label != null and panel.health_label.text == "100 of 100", "%s: its health shows" % tag)
	var panel_rect: Rect2 = panel.get_global_rect()
	var sheet_rect: Rect2 = screen._sheet_scroll.get_global_rect() if not landscape else screen._side_slot.get_global_rect()
	check(_inside(sheet_rect, safe), "%s: the panel is inside the safe area (%s)" % [tag, sheet_rect])
	check(panel_rect.size.x > 0.0, "%s: the panel has a size" % tag)
	panel.upgrade_button.tapped.emit()
	await _frames(2)
	check(b.tower_at(SPOTS[1]).tier == 5 and panel.tier_label.text.begins_with("Tier 5 of 6"), "%s: it upgraded to tier 5 (%s)" % [tag, panel.tier_label.text])
	# The knocked out tower: its panel says so and its Repair button works.
	screen.show_tower(SPOTS[2])
	for i: int in 12:
		screen.frame(0.1)
		await process_frame
	check(panel.health_label != null and panel.health_label.text == "Knocked out", "%s: a knocked out tower says so" % tag)
	check(panel.knocked_label != null and panel.knocked_label.is_visible_in_tree(), "%s: with its line" % tag)
	check(panel.repair_button != null and panel.repair_button.get_global_rect().size.y >= Layout.MIN_TOUCH - 0.5, "%s: its Repair button is a touch target" % tag)
	var first_label: Label = panel.find_child("RepairFirstLabel", true, false) as Label
	check(first_label != null and first_label.text == "Repair it first." and first_label.is_visible_in_tree(), "%s: its upgrade says to repair first" % tag)
	var gold: int = b.gold
	var price: int = b.repair_cost(SPOTS[2])
	panel.repair_button.tapped.emit()
	await _frames(2)
	check(not b.tower_at(SPOTS[2]).knocked_out and b.gold == gold - price, "%s: it repairs for its price" % tag)
	screen.close_context()
	for i: int in 12:
		screen.frame(0.1)
		await process_frame
	check(bar.visible, "%s: one tower is still damaged, so the bar stays" % tag)
	check(bar.button.text == "Repair all for %d" % b.repair_all_cost(), "%s: and its price is the rest (%s)" % [tag, bar.button.text])
	bar.button.tapped.emit()
	for i: int in 6:
		screen.frame(0.1)
		await process_frame
	check(b.tower_at(SPOTS[0]).health == 100 and not bar.visible, "%s: Repair all mended it, and the bar is gone" % tag)
	check(screen.map_view.scale.is_equal_approx(map_scale), "%s: the map kept its scale" % tag)
	check(absf(screen.hud.get_global_rect().size.y - hud_height) < 0.5, "%s: the HUD kept its height" % tag)
	if not screen.map_is_tall() or rows <= Layout.FIT_ROWS:
		check(screen.map_view.global_position.is_equal_approx(map_at), "%s: the map never moved (%s, was %s)" % [tag, screen.map_view.global_position, map_at])
	# A wave hides it and a damaged tower brings it back only in the next build phase.
	b.tower_at(SPOTS[0]).health = 70
	screen.frame(0.1)
	check(bar.visible, "%s: damaged again, the bar is back" % tag)
	screen.hud.call_button.tapped.emit()
	await _frames(4)
	check(b.phase == Battle.Phase.WAVE and not bar.visible, "%s: a wave hides Repair all" % tag)
	await _free(made)


## A level without tower damage never shows the bar or the health rows.
func _no_damage_level() -> void:
	var b: Battle = Tall.battle(12)
	var made: Array = await _screen(COVER, COVER_SAFE, b)
	var screen: BattleScreen = made[1]
	var SPOTS: Array[Vector2i] = _spots(12)
	Tx.build(b, SPOTS[0], &"sling_post")
	b.tower_at(SPOTS[0]).health = 0
	screen.frame(0.1)
	check(not screen.repair_bar.visible, "no tower damage: no Repair all bar")
	screen.show_tower(SPOTS[0])
	for i: int in 8:
		screen.frame(0.1)
		await process_frame
	check(screen.tower_panel.health_label == null and screen.tower_panel.repair_button == null, "no tower damage: no health row and no Repair button")
	check(screen.tower_panel.tier_label.text == "Tier 1", "no tower damage and top tier 3: the tier line is as before (%s)" % screen.tower_panel.tier_label.text)
	await _free(made)


## Folding mid wave keeps every tower's health, and the bar follows the layout.
func _fold() -> void:
	for rows: int in [12, 20]:
		var SPOTS: Array[Vector2i] = _spots(rows)
		var b: Battle = _battle(rows)
		var made: Array = await _screen(COVER, COVER_SAFE, b)
		var vp: SubViewport = made[0]
		var screen: BattleScreen = made[1]
		var bar: RepairBar = screen.repair_bar
		var healths: Array[int] = []
		for cell: Vector2i in SPOTS:
			healths.append(b.tower_at(cell).health)
		var total: int = b.repair_all_cost()
		check(bar.visible and bar.get_parent() == screen._dock, "fold %d rows: the bar is in the dock on the cover" % rows)
		vp.size = Vector2i(INNER)
		screen.apply_layout(INNER, INNER_SAFE)
		await _frames(8)
		check(screen.landscape and bar.visible and bar.get_parent() == screen._side_box, "fold %d rows: on the inner screen it is in the side column" % rows)
		check(bar.button.text == "Repair all for %d" % total, "fold %d rows: the same price" % rows)
		check(_inside(bar.button.get_global_rect(), INNER_SAFE), "fold %d rows: inside the inner safe area" % rows)
		vp.size = Vector2i(COVER)
		screen.apply_layout(COVER, COVER_SAFE)
		await _frames(8)
		check(not screen.landscape and bar.visible and bar.get_parent() == screen._dock and bar.button.text == "Repair all for %d" % total, "fold %d rows: unfolded, back in the dock" % rows)
		# Now a wave, with a tower hit during it, then a fold.
		screen.hud.call_button.tapped.emit()
		await _frames(4)
		b.tower_at(SPOTS[0]).health = 20
		b.tower_at(SPOTS[0]).knocked_out = false
		var lives: int = b.lives
		var tick: int = b.tick
		vp.size = Vector2i(INNER)
		screen.apply_layout(INNER, INNER_SAFE)
		await _frames(8)
		check(screen.pause_menu_open() and screen.is_paused(), "fold %d rows: the fold paused the wave" % rows)
		check(b.tick == tick and b.lives == lives and b.phase == Battle.Phase.WAVE, "fold %d rows: the battle kept its state" % rows)
		check(b.tower_at(SPOTS[0]).health == 20 and b.tower_at(SPOTS[1]).health == healths[1] and b.tower_at(SPOTS[2]).health == healths[2], "fold %d rows: every tower kept its health" % rows)
		check(not bar.visible, "fold %d rows: no Repair all during a wave" % rows)
		await _free(made)
