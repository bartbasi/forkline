# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name TowerPanel
extends BattlePanel
## The panel for a tapped tower (RULES 4.6, 8.2, 9.3, 9.5): its real numbers and
## targeting, the upgrade with before and after numbers, the two tier 3 paths side
## by side, and selling with the exact refund.
##
## Choosing a tier 3 path is permanent, so a tap on a path only chooses it. The
## panel then says so and a second button confirms: the player is asked once.
## Selling asks the same way, with a second tap on the same button. That second tap only
## counts after a short wait (SELL_DELAY_MS), so a quick double tap never sells.
## Everything works while paused: the panel only sends commands to the Battle.
##
## Above tier 3 (levels whose top tier allows it, docs/ARCHITECTURE.md 15.2) the line under the
## picture reads "Tier 5 of 6" and the panel offers the next tier with its before and after
## numbers, until the level's top. On a level with tower damage (15.5) the panel also shows the
## tower's health as words, numbers and a bar, a Repair button with its price (on only in a
## build phase), the reduced sell value, and says so when the tower is knocked out. The health,
## the repair price and the sell value change with every hit, so they are written in place:
## the panel is never rebuilt under a finger for a hit.

## The map should draw this tower's range ring (see BuildPanel.range_changed).
signal range_changed(cell: Vector2i, reach: int, boost: bool)
## The tower was sold.
signal sold(cell: Vector2i)

const NO_CELL: Vector2i = Vector2i(-1, -1)
## A second tap on Sell that comes sooner than this after the first is ignored.
const SELL_DELAY_MS: int = 600
const STAR_WARNING: String = StarNote.TEXT

var cell: Vector2i = NO_CELL
## The tier 3 path chosen but not yet confirmed, -1 for none.
var picked_spec: int = -1
var sell_armed: bool = false
## When Sell was armed, in Time.get_ticks_msec(). Tests move it back to skip the wait.
var armed_at_msec: int = 0
## The cost line of each tier 3 path card, updated in place as gold changes.
var cost_labels: Dictionary[int, Label] = {}

var name_label: Label = null
var tier_label: Label = null
var aim_buttons: Array[TapButton] = []
var upgrade_button: TapButton = null
var confirm_button: TapButton = null
var path_cards: Array[TapRow] = []
var sell_button: TapButton = null
var refund_label: Label = null
var star_warning_label: Label = null
var permanent_label: Label = null
## The value of the "Dozing" row, or null while the tower is awake. Updated in place every tick,
## so the panel is never rebuilt under a finger while a tower dozes.
var doze_label: Label = null
## The "Health" value and the bar under it, null on a level without tower damage.
var health_label: Label = null
var health_bar: HealthBar = null
## The "Build up now" value of a Lighthouse, or null. It changes with every hit, so it is written in place.
var build_label: Label = null
## The "Growth now" value of a Treehouse, or null. It changes after a wave, a knock-out or a repair, so it is
## written in place too.
var growth_label: Label = null
## "On a hilltop: reaches 0.5 tiles further." under the numbers, or null when the tower is not on a hilltop
## or has no reach (EXPANSION2 4.4).
var hilltop_label: Label = null
var knocked_label: Label = null
## The Repair button, null while the tower is at full health. Its note says why it is off.
var repair_button: TapButton = null
var repair_note_label: Label = null
## The wide panel's "Sell value" row and the sentence about a damaged tower's lower refund.
var sell_value_label: Label = null
var damage_sell_label: Label = null

var _signature: Array = []
var _open: bool = false
var _last_range: Array = []
var _refund_shown: int = 0


## Opens the panel on the tower at `new_cell`.
func show_tower(new_cell: Vector2i) -> void:
	cell = new_cell
	picked_spec = -1
	sell_armed = false
	_signature = []
	_last_range = []
	_open = true
	clear_feedback()
	refresh()


func is_open() -> bool:
	return _open


func set_wide(value: bool) -> void:
	if value != wide:
		super(value)
		_signature = []
		refresh()


## Closes the panel and hides the range ring.
func close() -> void:
	if not _open:
		return
	_open = false
	_last_range = []
	range_changed.emit(NO_CELL, 0, false)
	closed.emit()


## Changes the targeting mode, as a tap on its button does.
func set_aim(aim: TowerState.Aim) -> void:
	if battle == null or not _open:
		return
	sell_armed = false
	finish(battle.set_aim(cell, aim))
	_signature = []
	refresh()


## Chooses a tier 3 path to look at. Nothing is bought until it is confirmed.
func pick_path(spec: int) -> void:
	if battle == null or not _open:
		return
	sell_armed = false
	picked_spec = spec
	clear_feedback()
	refresh()


## Buys the next tier for a tier 1 tower, as a tap on the Upgrade button does.
func upgrade() -> void:
	if battle == null or not _open:
		return
	sell_armed = false
	var price: int = _price(-1)
	var result: StringName = battle.upgrade_tower(cell)
	finish(result, BattleText.shortfall(result, price, battle.gold))
	refresh()


## Buys the picked tier 3 path, as a tap on the confirm button does.
func confirm_path() -> void:
	if battle == null or not _open or picked_spec < 0:
		return
	var price: int = _price(picked_spec)
	var result: StringName = battle.upgrade_tower(cell, picked_spec)
	if finish(result, BattleText.shortfall(result, price, battle.gold)):
		picked_spec = -1
	refresh()


## The first tap arms the sale, the second sells. The refund is the exact amount.
func sell() -> void:
	if battle == null or not _open:
		return
	if _selling_off():
		finish(&"no_selling")
		return
	if not sell_armed:
		sell_armed = true
		armed_at_msec = Time.get_ticks_msec()
		_signature = []
		clear_feedback()
		refresh()
		return
	if Time.get_ticks_msec() - armed_at_msec < SELL_DELAY_MS:
		return
	var refund: int = battle.sell_value(cell)
	var sold_cell: Vector2i = cell
	if finish(battle.sell_tower(cell)):
		sold.emit(sold_cell)
		_refund_shown = refund
		close()
	else:
		sell_armed = false
		_signature = []
		refresh()


## Repairs this tower fully, as a tap on the Repair button does. Only a build phase allows it.
func repair() -> void:
	if battle == null or not _open:
		return
	sell_armed = false
	var price: int = battle.repair_cost(cell)
	var result: StringName = battle.repair_tower(cell)
	finish(result, BattleText.shortfall(result, price, battle.gold))
	refresh()


## The gold the last sale paid, for the screen's floating text.
func last_refund() -> int:
	return _refund_shown


func refresh() -> void:
	if battle == null or not _open:
		return
	var tower: TowerState = battle.tower_at(cell)
	if tower == null:
		close()
		return
	var numbers: Dictionary = _numbers()
	var options: Array[Dictionary] = battle.upgrade_options(cell)
	if tower.tier != 2 and picked_spec >= 0:
		picked_spec = -1
	var warn: Array[bool] = []
	for new_tier: int in range(2, 7):
		warn.append(warns(&"upgrade", &"", new_tier))
	# The time left dozing changes every tick, so only whether the tower dozes is part of the signature.
	var shown: Dictionary = numbers.duplicate()
	shown["doze_ms"] = int(numbers.get("doze_ms", 0)) > 0
	# The build up changes with every hit: it is written in place (_update_build).
	shown.erase("build")
	shown.erase("growth")
	if _damage_on():
		# A hit changes these every few seconds: they are written in place (_update_damage).
		for key: String in ["health", "repair", "sell"]:
			shown.erase(key)
	var signature: Array = [cell, wide, shown, options, picked_spec, sell_armed, tower.spent_now, tower.spent_before, warn, _repair_state(numbers), _is_damaged(numbers)]
	if signature != _signature:
		_signature = signature
		_rebuild(tower, numbers, options)
		_announce_range(numbers)
	_update_costs(options)
	if doze_label != null:
		doze_label.text = BattleText.doze_text(int(numbers.get("doze_ms", 0)))
	_update_damage(tower, numbers)
	if build_label != null:
		build_label.text = "+%d" % int(numbers.get("build", 0))
	if growth_label != null:
		growth_label.text = "%d%%" % int(numbers.get("growth", 0))


## The tapped tower's numbers. Tests replace this to give a tower a doze time.
func _numbers() -> Dictionary:
	return battle.tower_numbers(cell)


## "need N more" on a path card is the gold still missing now.
func _update_costs(options: Array[Dictionary]) -> void:
	for option: Dictionary in options:
		var label: Label = cost_labels.get(int(option["spec"]))
		if label != null:
			label.text = _cost_text(option)


func _cost_text(option: Dictionary) -> String:
	var text: String = "Cost %d" % int(option["cost"])
	if option["refusal"] == &"too_poor":
		text += ", need %d more" % maxi(0, int(option["cost"]) - battle.gold)
	return text


func _rebuild(tower: TowerState, numbers: Dictionary, options: Array[Dictionary]) -> void:
	clear_column()
	aim_buttons.clear()
	path_cards.clear()
	cost_labels.clear()
	star_warning_label = null
	upgrade_button = null
	confirm_button = null
	permanent_label = null
	doze_label = null
	build_label = null
	growth_label = null
	hilltop_label = null
	health_label = null
	health_bar = null
	knocked_label = null
	repair_button = null
	repair_note_label = null
	sell_value_label = null
	damage_sell_label = null
	var type: TowerType = battle.catalog.tower(tower.type)
	column.add_child(_header(tower, type))
	column.add_child(_stats(numbers, type))
	if _damage_on() and int(numbers.get("max_health", 0)) > 0:
		column.add_child(_health_section(numbers))
	if has_aim(numbers, type):
		column.add_child(_aim_row(tower))
	column.add_child(_upgrade_section(tower, type, numbers, options))
	column.add_child(_sell_section(tower))
	column.add_child(feedback_box)


func _header(tower: TowerState, type: TowerType) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	var picture: GlyphIcon = GlyphIcon.new(128.0).show_tower(tower.type, tower.tier, tower.spec)
	if tower.knocked_out:
		picture.modulate = Color(1.0, 1.0, 1.0, 0.55)
	row.add_child(picture)
	var names: VBoxContainer = VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	names.add_theme_constant_override(&"separation", 0)
	name_label = UiKit.heading(type.name)
	names.add_child(name_label)
	tier_label = UiKit.label(BattleText.tier_line(tower.tier, _top_tier(type), type.spec_name(tower.spec) if tower.tier >= 3 else ""), &"SoftLabel")
	names.add_child(tier_label)
	row.add_child(names)
	var close_it: TapButton = UiKit.icon_button(&"close")
	close_it.tapped.connect(close)
	row.add_child(close_it)
	return row


func _stats(numbers: Dictionary, type: TowerType) -> Control:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 48)
	grid.add_theme_constant_override(&"v_separation", 6)
	var rows: Array[PackedStringArray] = BattleText.tower_rows(numbers, type.kind, false, _damage_on())
	if int(numbers.get("build_step", 0)) > 0:
		# The build it has now, beside the numbers it can reach (EXPANSION2 6.3).
		rows.append(PackedStringArray(["Build up now", "+%d" % int(numbers.get("build", 0))]))
	if int(numbers.get("growth_step", 0)) > 0:
		# What it has grown to, beside what it can reach: written in place (refresh).
		rows.append(PackedStringArray(["Growth now", "%d%%" % int(numbers.get("growth", 0))]))
	rows.append(PackedStringArray(["Total spent", str(int(numbers["spent"]))]))
	if wide and not _selling_off():
		# The narrow side panel leaves it out: the Sell button right below shows the same number.
		rows.append(PackedStringArray(["Sell value", str(int(numbers["sell"]))]))
	var wide_rows: Array[StatRow] = []
	for row: PackedStringArray in rows:
		var r: StatRow = StatRow.pair(row[0], row[1])
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if row[0] == "Dozing":
			doze_label = r.value_label
		elif row[0] == "Sell value":
			sell_value_label = r.value_label
		elif row[0] == "Build up now":
			build_label = r.value_label
		elif row[0] == "Growth now":
			growth_label = r.value_label
		if BattleText.FULL_WIDTH_ROWS.has(row[0]):
			wide_rows.append(r)
		else:
			grid.add_child(r)
	var on_hilltop: bool = battle.level.is_hilltop(cell) and int(numbers.get("reach", 0)) > 0
	if not on_hilltop and wide_rows.is_empty():
		return grid
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	box.add_child(grid)
	# Words too long for half a column go under the grid, a row each, so none breaks inside a word.
	for r: StatRow in wide_rows:
		box.add_child(r)
	if on_hilltop:
		# The range above already counts the hilltop (docs/ARCHITECTURE.md 15.20): the line says why.
		hilltop_label = UiKit.label(BattleText.hilltop_line(), &"SoftLabel")
		hilltop_label.name = "HilltopLabel"
		box.add_child(hilltop_label)
	return box


## Targeting belongs to attacking towers that aim. A pulse (the Bramble Cottage) aims at nothing,
## and the Bell, Scarecrow and Bakery are not attackers (RULES 9.3). The support towers of regions 9
## to 12 (Tinker's Shed, Gingerbread House, Wishing Well, Cuckoo Clock) are not attackers either: the
## Battle refuses `set_aim` for them with `no_aim`, so they get no targeting row.
func has_aim(numbers: Dictionary, type: TowerType) -> bool:
	return type.kind == &"attack" and not bool(numbers.get("pulse", false))


func _aim_row(tower: TowerState) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	box.add_child(UiKit.label("Targeting", &"SoftLabel"))
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	for aim: int in BattleText.AIM_NAMES.size():
		var b: TapButton = UiKit.button(BattleText.aim_name(aim))
		if not wide:
			# The side column has no width to spare: with its scroll bar, 664 px for the row.
			b.add_theme_font_size_override(&"font_size", UiTheme.FONT_BODY)
		mark_chosen(b, tower.aim == aim)
		b.tapped.connect(set_aim.bind(aim))
		aim_buttons.append(b)
		row.add_child(b)
	box.add_child(row)
	return box


func _upgrade_section(tower: TowerState, type: TowerType, numbers: Dictionary, options: Array[Dictionary]) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	if options.is_empty():
		box.add_child(UiKit.label("Fully upgraded.", &"SoftLabel"))
		return box
	if _at_cap(options):
		var cap_label: Label = UiKit.label("At the tier cap. This level stops towers at tier %d." % tower.tier, &"SoftLabel")
		cap_label.name = "CapLabel"
		box.add_child(cap_label)
		return box
	var got_pct: int = int(numbers.get("got_pct", 0))
	if tower.knocked_out:
		# The sim refuses every upgrade of a knocked out tower. Say why, in words (EXPANSION2 5.9).
		var out_note: Label = UiKit.label(BattleText.refusal(&"knocked_out"), &"SoftLabel")
		out_note.name = "RepairFirstLabel"
		box.add_child(out_note)
	if tower.tier == 1 or tower.tier >= 3:
		# One step on the same path: tier 2 from tier 1, and tiers 4 to 6 after the path was chosen.
		var option: Dictionary = options[0]
		box.add_child(UiKit.label("Upgrade to tier %d" % (tower.tier + 1), &"SoftLabel"))
		for change: Dictionary in BattleText.change_rows(option["before"], option["after"], type.kind, got_pct):
			box.add_child(StatRow.change(change["label"], change["before"], change["after"]))
		_add_star_warning(box, tower.tier + 1)
		upgrade_button = UiKit.wrapped(UiKit.button("Upgrade for %d" % int(option["cost"]), &"PrimaryButton" if option["refusal"] == &"" else &"Button"))
		_lock_if_refused(upgrade_button, option["refusal"])
		upgrade_button.tapped.connect(upgrade)
		box.add_child(upgrade_button)
		return box
	if picked_spec < 0:
		box.add_child(UiKit.label("Pick a path for tier 3. The choice is permanent.", &"SoftLabel"))
		_add_star_warning(box, 3)
	# Side by side in the roomy portrait sheet. In the narrow side panel they stack, so the
	# numbers (with their units) are never squeezed.
	var cards: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	cards.add_theme_constant_override(&"separation", 14)
	for option: Dictionary in options:
		var card: TapRow = _path_card(type, option, got_pct)
		path_cards.append(card)
		cards.add_child(card)
	box.add_child(cards)
	if picked_spec >= 0:
		var chosen: Dictionary = _option_for(options, picked_spec)
		var note: HBoxContainer = HBoxContainer.new()
		note.add_theme_constant_override(&"separation", 12)
		var lock: TextureRect = TextureRect.new()
		lock.texture = IconTex.make(&"lock", 64)
		lock.custom_minimum_size = Vector2(52.0, 52.0)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lock.modulate = Palette.HONEY
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note.add_child(lock)
		permanent_label = UiKit.label("This choice is permanent for this tower. Only selling it lets you choose again.", &"SoftLabel")
		permanent_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		note.add_child(permanent_label)
		box.add_child(note)
		var ready: bool = chosen["refusal"] == &""
		_add_star_warning(box, 3)
		confirm_button = UiKit.wrapped(UiKit.button("Choose %s for %d" % [type.spec_name(picked_spec), int(chosen["cost"])], &"PrimaryButton" if ready else &"Button"))
		_lock_if_refused(confirm_button, chosen["refusal"])
		confirm_button.tapped.connect(confirm_path)
		box.add_child(confirm_button)
	return box


## The upgrade that would lose the third star says so before it is tapped. The sim decides
## (Battle.loses_star3), so a tower that went above the cap and was sold is counted too.
func _add_star_warning(box: VBoxContainer, new_tier: int) -> void:
	if not breaks_star3(new_tier):
		return
	var note: StarNote = StarNote.new()
	star_warning_label = note.label
	box.add_child(note)


## True when a tower reaching `new_tier` would end a third star that is still possible.
func breaks_star3(new_tier: int) -> bool:
	return warns(&"upgrade", &"", new_tier)


func _path_card(type: TowerType, option: Dictionary, got_pct: int) -> TapRow:
	var spec: int = option["spec"]
	var affordable: bool = option["refusal"] == &""
	var card: TapRow = TapRow.new(&"CardPanel")
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chosen: bool = spec == picked_spec
	card.set_look(Palette.CARD if affordable else Palette.CARD_DIM, Palette.HONEY if chosen else Palette.INK_LINE, 12 if chosen else 4, 12)
	var top: HBoxContainer = HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override(&"separation", 8)
	top.add_child(GlyphIcon.new(80.0).show_tower(type.id, 3, spec))
	var path_name: Label = UiKit.label(type.spec_name(spec), &"CardLabel")
	path_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	path_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(path_name)
	card.body.add_child(top)
	card.body.add_child(UiKit.label(type.spec_info(spec), &"CardMutedLabel"))
	for change: Dictionary in BattleText.change_rows(option["before"], option["after"], type.kind, got_pct):
		# "Affects" holds whole words, too long for the narrow card beside its name, and so do the longer
		# rows of regions 9 to 12 (BattleText.stacks).
		card.body.add_child(StatRow.change(change["label"], change["before"], change["after"], &"CardMutedLabel", &"CardLabel", Palette.TEXT_DARK, 36, BattleText.stacks(change)))
	var cost_line: Label = UiKit.label(_cost_text(option), &"CardLabel")
	cost_labels[spec] = cost_line
	card.body.add_child(cost_line)
	card.tapped.connect(pick_path.bind(spec))
	return card


func _sell_section(tower: TowerState) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	sell_button = null
	refund_label = null
	if _selling_off():
		# The No Selling Twist: say so once, with no value and no button.
		var off: Label = UiKit.label(BattleText.refusal(&"no_selling"), &"SoftLabel")
		off.name = "NoSellLabel"
		box.add_child(off)
		return box
	var refund: int = battle.sell_value(cell)
	refund_label = UiKit.label(BattleText.refund_text(tower.spent_now, tower.spent_before, battle.catalog.rules.refund_pct), &"SoftLabel")
	box.add_child(refund_label)
	if _damage_on() and battle.repair_cost(cell) > 0:
		# A damaged tower sells for what it would pay after a repair (RULES 8.9).
		damage_sell_label = UiKit.label(_damage_sell_text(tower, refund), &"SoftLabel")
		damage_sell_label.name = "DamageSellLabel"
		box.add_child(damage_sell_label)
	if sell_armed:
		sell_button = UiKit.wrapped(UiKit.button(_sell_text(refund), &"PrimaryButton"))
	else:
		sell_button = UiKit.wrapped(UiKit.button(_sell_text(refund)))
	sell_button.tapped.connect(sell)
	box.add_child(sell_button)
	return box


func _sell_text(refund: int) -> String:
	return "Tap again to sell for %d" % refund if sell_armed else "Sell for %d" % refund


## "Usual refund 413, less 142 for the damage." The usual refund is the sale without the damage.
func _damage_sell_text(tower: TowerState, refund: int) -> String:
	var usual: int = tower.spent_now + tower.spent_before * battle.catalog.rules.refund_pct / 100
	return BattleText.damage_sell_text(usual, maxi(0, usual - refund))


## True under the No Selling Twist. Battle refuses the sale too; the panel just does not offer it.
func _selling_off() -> bool:
	return Modifiers.has_type(battle.twist_effects, "no_selling")


# Tiers 4 to 6 and tower damage (docs/ARCHITECTURE.md 15.2, 15.5).

## The most tiers this tower can have on this level, for "Tier 5 of 6". Levels whose top tier is 3
## (regions 1 to 8) give 3, and the line then has no "of".
func _top_tier(type: TowerType) -> int:
	if battle.level.top_tier <= LevelData.TOP_TIER_MIN:
		return LevelData.TOP_TIER_MIN
	return mini(battle.level.top_tier, type.top_tier())


## Health is shown only on a level with tower damage.
func _damage_on() -> bool:
	return battle != null and battle.level.tower_damage


func _is_damaged(numbers: Dictionary) -> bool:
	return _damage_on() and int(numbers.get("max_health", 0)) > 0 and int(numbers.get("health", 0)) < int(numbers["max_health"])


## What the Repair button is now: "none" (nothing to repair), "locked" (a wave is on), "poor" (the
## build phase, not enough gold) or "ready".
func _repair_state(numbers: Dictionary) -> StringName:
	if not _is_damaged(numbers):
		return &"none"
	if battle.phase != Battle.Phase.BUILD:
		return &"locked"
	if battle.gold < int(numbers.get("repair", 0)):
		return &"poor"
	return &"ready"


## The health row, its bar, the knocked out line and the Repair button with the reason it is off.
## Health is words and numbers first; the bar only repeats them (RULES 9.7).
func _health_section(numbers: Dictionary) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	var health: int = int(numbers.get("health", 0))
	var most: int = int(numbers.get("max_health", 0))
	var out: bool = bool(numbers.get("knocked_out", false))
	var row: StatRow = StatRow.pair("Health", BattleText.health_text(health, most, out))
	health_label = row.value_label
	box.add_child(row)
	health_bar = HealthBar.new()
	health_bar.custom_minimum_size.y = 28.0
	health_bar.set_values(health, most)
	box.add_child(health_bar)
	if out:
		knocked_label = UiKit.label(BattleText.knocked_out_text(battle.phase == Battle.Phase.BUILD), &"SoftLabel")
		knocked_label.name = "KnockedOutLabel"
		box.add_child(knocked_label)
	var state: StringName = _repair_state(numbers)
	if state == &"none":
		return box
	repair_button = UiKit.wrapped(UiKit.button(BattleText.repair_text(int(numbers.get("repair", 0))), &"PrimaryButton" if state == &"ready" else &"Button"))
	_lock_if_refused(repair_button, &"" if state == &"ready" else state)
	repair_button.tapped.connect(repair)
	box.add_child(repair_button)
	if state != &"ready":
		repair_note_label = UiKit.label(BattleText.repair_note(state, int(numbers.get("repair", 0)) - battle.gold), &"SoftLabel")
		repair_note_label.name = "RepairNoteLabel"
		box.add_child(repair_note_label)
	return box


## Writes what a hit or a kill changed, in place: health, its bar, the repair price and the need,
## the sell value and the button that sells.
func _update_damage(tower: TowerState, numbers: Dictionary) -> void:
	if not _damage_on():
		return
	var health: int = int(numbers.get("health", 0))
	var most: int = int(numbers.get("max_health", 0))
	if health_label != null:
		health_label.text = BattleText.health_text(health, most, bool(numbers.get("knocked_out", false)))
		health_bar.set_values(health, most)
	var price: int = int(numbers.get("repair", 0))
	if repair_button != null:
		repair_button.text = BattleText.repair_text(price)
	if repair_note_label != null:
		repair_note_label.text = BattleText.repair_note(_repair_state(numbers), price - battle.gold)
	var refund: int = int(numbers.get("sell", 0))
	if sell_value_label != null:
		sell_value_label.text = str(refund)
	if sell_button != null:
		sell_button.text = _sell_text(refund)
	if damage_sell_label != null:
		damage_sell_label.text = _damage_sell_text(tower, refund)


## True when every upgrade is refused for the level's tier cap (a Twist).
func _at_cap(options: Array[Dictionary]) -> bool:
	for option: Dictionary in options:
		if option["refusal"] != &"tier_cap":
			return false
	return not options.is_empty()


func _lock_if_refused(button: TapButton, refusal: StringName) -> void:
	if refusal == &"":
		return
	# The button stays tappable so a tap explains the refusal, and it wears a lock.
	button.icon = IconTex.make(&"lock", 56)
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color"]:
		button.add_theme_color_override(state, Palette.TEXT_SOFT)


func _option_for(options: Array[Dictionary], spec: int) -> Dictionary:
	for option: Dictionary in options:
		if option["spec"] == spec:
			return option
	return {}


func _price(spec: int) -> int:
	return int(_option_for(battle.upgrade_options(cell), spec).get("cost", 0))


## Tells the map this tower's range, when it changed.
func _announce_range(numbers: Dictionary) -> void:
	var kind: StringName = battle.catalog.tower(battle.tower_at(cell).type).kind
	var now: Array = [cell, int(numbers["reach"]), kind == &"boost"]
	if now != _last_range:
		_last_range = now
		range_changed.emit(cell, int(numbers["reach"]), kind == &"boost")
