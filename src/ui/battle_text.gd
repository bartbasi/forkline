# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name BattleText
extends RefCounted
## The words and numbers of the battle panels, as pure functions.
##
## Tower, path and creature names are never written here. They come from the
## Catalog (data/stats/), so a rename changes data only (docs/ARCHITECTURE.md
## 2.1). What is written here is fixed UI text: labels like "Damage", the
## refusal messages, and number formats.
##
## Units follow the contract: reach and splash in hundredths of a tile, time in
## milliseconds, speed in hundredths of a tile a second.

const AIM_NAMES: PackedStringArray = ["First", "Last", "Strong"]
## The change rows of regions 9 to 12 that may stack (see `stacks`).
const STACKABLE_LABELS: PackedStringArray = [
	"Mends", "Jump reach", "Keeps build up", "Armor taken", "Sting length", "Hold time", "Chimes every", "Most build up",
	"Extra gold", "Towers mended", "Top hit", "Break time", "Flyers hover", "Bosses hover", "Crows every",
]
## The tower panel rows whose words are too long for half a column: they go under the grid, a row each.
const FULL_WIDTH_ROWS: PackedStringArray = ["Hushed", "Pounces on", "Aims first at", "Sends home", "Never", "Grows when"]
## A change row stacks above this many characters of its name and both values.
const STACK_ABOVE: int = 22
## The support kinds of regions 9 to 16 (docs/ARCHITECTURE.md 15.21). They have no damage, rate or
## targeting, so their panels show their own numbers (EXPANSION2 6). Region 16 adds the Rooster Coop's `crow`.
const SUPPORT_KINDS: Array[StringName] = [&"mend", &"decoy", &"well", &"hold", &"guard", &"vane", &"hush", &"crow"]
## The creature whose cloak the screens call night, as the render draws it (EXPANSION2 7.3): a dig under its own name.
const NIGHT_BOSS: StringName = &"old_midnight"


## Hundredths of a tile as tiles with no needless zeros: 250 is "2.5", 75 is "0.75".
static func tiles(hundredths: int) -> String:
	@warning_ignore("integer_division")
	var whole: int = hundredths / 100
	var frac: int = hundredths % 100
	if frac == 0:
		return str(whole)
	if frac % 10 == 0:
		@warning_ignore("integer_division")
		return "%d.%d" % [whole, frac / 10]
	return "%d.%02d" % [whole, frac]


## Reach, range or splash the one way everywhere: "3 tiles", "2.5 tiles", "0.75 tiles", "1 tile".
static func tiles_text(hundredths: int) -> String:
	if hundredths == 100:
		return "1 tile"
	return "%s tiles" % tiles(hundredths)


## Milliseconds as seconds, exactly: 4000 is "4.0 s" and 750 is "0.75 s". `seconds` rounds up to
## a tenth, which would turn a 0.75 s hold into "0.8 s", so the new tower rows use this.
static func time_text(ms: int) -> String:
	if ms % 100 == 0:
		return "%s s" % seconds(ms)
	@warning_ignore("integer_division")
	return "%s s" % tiles(ms / 10)


## The line for a spot on a hilltop (EXPANSION2 4.4).
static func hilltop_line() -> String:
	return "On a hilltop: reaches %s tiles further." % tiles(Battle.HILLTOP_REACH)


## A Gatehouse's number as the design words it: 200 is "2 times", 250 is "2.5 times".
static func times_text(pct: int) -> String:
	return "%s times" % tiles(pct)


## What a tower's range row says: "Whole map" for a Dovecote, whose range has no number, else the tiles.
static func reach_text(numbers: Dictionary) -> String:
	if bool(numbers.get("whole_map", false)):
		return "Whole map"
	return tiles_text(int(numbers.get("reach", 0)))


## How long a vane makes a boss hover: half the flyer's time, in whole ticks (docs/ARCHITECTURE.md 15.22).
static func boss_hover_ms(hover_ms: int) -> int:
	@warning_ignore("integer_division")
	return hover_ms / (2 * Sim.MS_PER_TICK) * Sim.MS_PER_TICK


## What a mend gives, long ("5 health a second") or short for a before and after row ("5 a second").
static func mend_text(mend: int, every_ms: int, long: bool = true) -> String:
	var unit: String = " health" if long else ""
	if every_ms == 1000:
		return "%d%s a second" % [mend, unit]
	return "%d%s every %s" % [mend, unit, time_text(every_ms)]


## A creature count: "1 more creature", "4 more creatures".
static func more_creatures(count: int) -> String:
	return "%d more creature%s" % [count, "" if count == 1 else "s"]


## The wave number the HUD and the Continue card both show: the wave being played,
## or the next one in a build phase.
static func wave_number(battle: Battle) -> int:
	var now: int = battle.waves_started
	if battle.phase == Battle.Phase.BUILD:
		now += 1
	return clampi(now, 0, battle.wave_count())


## Milliseconds as seconds with one decimal, rounded up to the next tenth: 1000 is "1.0" and
## 50 is "0.1", so any time left above zero never reads "0.0". Zero or less reads "0.0".
static func seconds(ms: int) -> String:
	var tenths: int = 0
	if ms > 0:
		@warning_ignore("integer_division")
		tenths = (ms + 99) / 100
	@warning_ignore("integer_division")
	return "%d.%d" % [tenths / 10, tenths % 10]


## Speed in hundredths of a tile a second as tiles a second with two decimals.
static func speed(hundredths: int) -> String:
	return "%.2f" % (float(hundredths) / 100.0)


## Attacks a second for a reload time and a Bakery rate boost (RULES 5.2, 9.3), one decimal.
static func rate(reload_ms: int, boost_pct: int = 0) -> String:
	if reload_ms <= 0:
		return "0.0"
	return "%.1f" % (float(100 + boost_pct) * 10.0 / float(reload_ms))


static func entrance_letter(entrance: int) -> String:
	return char(64 + clampi(entrance, 1, 4))


static func aim_name(aim: int) -> String:
	if aim < 0 or aim >= AIM_NAMES.size():
		return ""
	return AIM_NAMES[aim]


## What a tower can hit, in full words.
static func hits_text(numbers: Dictionary) -> String:
	var ground: bool = bool(numbers.get("hits_ground", false))
	var air: bool = bool(numbers.get("hits_air", false))
	if ground and air:
		return "Walkers and flyers"
	if air:
		return "Flyers"
	if ground:
		return "Walkers"
	return "Nothing"


## The same in one short word, for the narrow before and after rows.
static func hits_short(numbers: Dictionary) -> String:
	var ground: bool = bool(numbers.get("hits_ground", false))
	var air: bool = bool(numbers.get("hits_air", false))
	if ground and air:
		return "Both"
	if air:
		return "Flyers"
	if ground:
		return "Walkers"
	return "None"


## One short, plain sentence for a refusal of docs/ARCHITECTURE.md 3.1. `need` is
## the gold still missing, used by `too_poor`.
static func refusal(reason: StringName, need: int = 0) -> String:
	match reason:
		&"over":
			return "The battle is over."
		&"not_a_spot":
			return "You can only build on a build spot."
		&"occupied":
			return "A tower is already there."
		&"not_offered":
			return "This level does not offer that tower."
		&"too_poor":
			if need > 0:
				return "Need %d more gold." % need
			return "Not enough gold."
		&"no_tower":
			return "There is no tower there."
		&"top_tier":
			return "This tower is fully upgraded."
		&"tier_cap":
			return "This level caps the tower tier."
		&"pick_spec":
			return "Pick a path first."
		&"bad_spec":
			return "That path is not available."
		&"no_selling":
			return "Towers cannot be sold on this level."
		&"no_aim":
			return "This tower has no targeting."
		&"bad_aim":
			return "That targeting is not available."
		&"gates_locked":
			return "Gates are locked until the wave is over."
		&"not_a_socket":
			return "Gates go on the marked roads."
		&"has_gate":
			return "A gate is already there."
		&"no_gate":
			return "There is no gate there."
		&"no_gates_left":
			return "No gates left in hand."
		&"fixed_gate":
			return "That gate cannot be moved."
		&"would_seal":
			return "That would close every road."
		&"no_more_waves":
			return "That was the last wave."
		&"still_spawning":
			return "The wave is still arriving."
		&"too_many_waves":
			return "Too many waves on the map."
		&"risk_waiting":
			return "A risk card is already waiting."
		&"draft_waiting":
			return "Pick a card first."
		&"bad_effect":
			return "That card cannot be used."
		&"not_damaged":
			return "That tower is not damaged."
		&"knocked_out":
			return "Repair it first."
		&"repairs_locked":
			return "Repairs wait until the wave is over."
	return "That did not work."


## The line under a tower's picture: "Tier 5 of 6" and a path name. The "of N" shows only where towers
## can go above tier 3 (`top` is the most this level lets this tower reach), so levels of regions
## 1 to 8 read as ever. From tier 3 on, the path's name follows.
static func tier_line(tier: int, top: int, path_name: String = "") -> String:
	var text: String = "Tier %d of %d" % [tier, top] if top > 3 else "Tier %d" % tier
	if tier >= 3 and not path_name.is_empty():
		text += ": %s" % path_name
	return text


## The tower panel's "Health" value (EXPANSION2 5.9): "60 of 100", or "Knocked out" at 0.
static func health_text(health: int, max_health: int, knocked_out: bool) -> String:
	if knocked_out:
		return "Knocked out"
	return "%d of %d" % [health, max_health]


## The line under the health row of a knocked out tower. In a build phase the repair is at hand.
static func knocked_out_text(build_phase: bool) -> String:
	if build_phase:
		return "Knocked out. It does nothing until repaired."
	return "Knocked out. Repair it in the next build phase."


static func repair_text(price: int) -> String:
	return "Repair for %d" % price


static func repair_all_text(price: int) -> String:
	return "Repair all for %d" % price


## The reason a repair button is off, or "" when it is on: "locked" (a wave is on) or "poor"
## (`need` gold short). Both are the design's sentences (EXPANSION2 5.9).
static func repair_note(state: StringName, need: int = 0) -> String:
	if state == &"locked":
		return refusal(&"repairs_locked")
	if state == &"poor":
		return refusal(&"too_poor", maxi(need, 1))
	return ""


## What a damaged tower's sale loses: the usual refund and the part the damage takes off.
static func damage_sell_text(usual: int, less: int) -> String:
	return "Usual refund %d, less %d for the damage." % [usual, less]


## The sentence for a call that waits for a card (RULES 14.4): during a wave, or in a build phase.
static func draft_wait_text(in_wave: bool) -> String:
	return "Pick your card after this wave." if in_wave else "Pick a card first."


## The sentence for a card that was not taken. A card that is not on offer is not a tower
## the level lacks, so it does not use the build text.
static func pick_refusal(reason: StringName) -> String:
	if reason == &"not_offered":
		return "That card is not on offer."
	return refusal(reason)


## A HUD number that never gets wider than five characters, so a tampered save with huge lives
## or gold cannot push the HUD off the screen. Up to 99999 it is shown whole. Then 100K to 999K,
## 1M to 999M and 1B (a K is a thousand). Below zero it is 0.
@warning_ignore("integer_division")
static func short_number(value: int) -> String:
	if value < 100000:
		return str(maxi(value, 0))
	if value < 1000000:
		return "%dK" % (value / 1000)
	if value < 1000000000:
		return "%dM" % (value / 1000000)
	return "%dB" % mini(value / 1000000000, 999)


## The message when a wave is cleared (event wave_cleared, 0 based wave, the clear bonus).
static func cleared_text(wave: int, gold: int) -> String:
	if gold <= 0:
		return "Wave %d cleared." % (wave + 1)
	return "Wave %d cleared: +%d gold." % [wave + 1, gold]


## Gold still missing for a refusal, from the price and the gold in hand.
static func shortfall(reason: StringName, price: int, gold: int) -> int:
	if reason == &"too_poor":
		return maxi(0, price - gold)
	return 0


## The rows of a tower's own numbers, as [label, value] pairs, for the build card
## and the tapped tower (RULES 9.3). `numbers` comes from the Battle queries. `with_health` adds a
## decoy's health, for the build card and the first sight card: the tapped tower has its own
## health section. `tower_damage` says the level has tower damage: a Treehouse then grows only at full health,
## and its rows say so.
static func tower_rows(numbers: Dictionary, kind: StringName, with_health: bool = false, tower_damage: bool = false) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	if SUPPORT_KINDS.has(kind):
		return _support_rows(numbers, kind, with_health)
	var got_pct: int = int(numbers.get("got_pct", 0))
	var got_damage: int = int(numbers.get("got_damage", 0))
	var reach: int = int(numbers.get("reach", 0))
	var doze_ms: int = int(numbers.get("doze_ms", 0))
	if kind == &"boost":
		rows.append(PackedStringArray(["Rate boost", "+%d%%" % int(numbers.get("boost_pct", 0))]))
		rows.append(PackedStringArray(["Damage bonus", "+%d" % int(numbers.get("boost_damage", 0))]))
		rows.append(PackedStringArray(["Reach", tiles_text(reach)]))
		if numbers.has("boosting"):
			rows.append(PackedStringArray(["Boosting now", str(int(numbers["boosting"]))]))
		return rows
	if kind == &"slow":
		rows.append(PackedStringArray(["Slow", "%d%%" % int(numbers.get("slow_pct", 0))]))
		rows.append(PackedStringArray(["Range", tiles_text(reach)]))
		rows.append(PackedStringArray(["Linger", "%s s" % seconds(int(numbers.get("slow_ms", 0)))]))
		rows.append(PackedStringArray(["Affects", hits_text(numbers)]))
		return rows
	if kind == &"fright":
		rows.append(PackedStringArray(["Fright", "%d%%" % int(numbers.get("fright_pct", 0))]))
		rows.append(PackedStringArray(["Range", tiles_text(reach)]))
		rows.append(PackedStringArray(["Linger", "%s s" % seconds(int(numbers.get("fright_ms", 0)))]))
		rows.append(PackedStringArray(["Affects", hits_text(numbers)]))
		return rows
	var pulse: bool = bool(numbers.get("pulse", false))
	if doze_ms > 0:
		rows.append(PackedStringArray(["Dozing", doze_text(doze_ms)]))
	var damage: String = str(int(numbers.get("damage", 0)))
	if got_damage > 0:
		damage += " +%d" % got_damage
	var builds: bool = int(numbers.get("build_step", 0)) > 0
	# A Lighthouse's own damage is its first hit; the build up comes on top (EXPANSION2 6.3).
	rows.append(PackedStringArray(["First hit" if builds else "Damage", damage]))
	rows.append(PackedStringArray(["Rate", "%s/s" % rate(int(numbers.get("reload_ms", 0)), got_pct)]))
	rows.append(PackedStringArray([range_label(pulse), reach_text(numbers)]))
	rows.append(PackedStringArray(["Hits", hits_text(numbers)]))
	rows.append_array(_attack_extra_rows(numbers, tower_damage))
	if pulse:
		rows.append(PackedStringArray(["Pulse", "All in ring"]))
	if int(numbers.get("line", 0)) > 0:
		rows.append(PackedStringArray(["Line width", tiles_text(int(numbers["line"]))]))
	if int(numbers.get("lure_ms", 0)) > 0:
		rows.append(PackedStringArray(["Stays low", "%s s" % seconds(int(numbers["lure_ms"]))]))
	if int(numbers.get("splash", 0)) > 0:
		rows.append(PackedStringArray(["Splash", tiles_text(int(numbers["splash"]))]))
	if bool(numbers.get("pierce", false)):
		rows.append(PackedStringArray(["Armor", "Ignored"]))
	if int(numbers.get("targets", 1)) > 1:
		rows.append(PackedStringArray(["Targets", str(int(numbers["targets"]))]))
	if int(numbers.get("slow_pct", 0)) > 0:
		rows.append(PackedStringArray(["Slow", "%d%% for %s s" % [int(numbers["slow_pct"]), seconds(int(numbers.get("slow_ms", 0)))]]))
	if got_pct > 0 or got_damage > 0:
		rows.append(PackedStringArray(["Boost received", "+%d%% rate, +%d damage" % [got_pct, got_damage]]))
	return rows


## The rows of the attack towers of regions 9 to 16, each only when the tower has the number: a
## chain's jumps (EXPANSION2 6.1), a build up (6.3), pecks (6.5), a sting (6.6), a pounce (6.14) and a
## Treehouse's growth (6.16). The growth the tower has now is the panel's row, written in place.
static func _attack_extra_rows(numbers: Dictionary, tower_damage: bool = false) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	if int(numbers.get("growth_step", 0)) > 0:
		rows.append(PackedStringArray(["Grows by", "%d%% a wave" % int(numbers["growth_step"])]))
		rows.append(PackedStringArray(["Most growth", "%d%%" % int(numbers.get("growth_max", 0))]))
		if tower_damage:
			rows.append(PackedStringArray(["Grows when", "It is at full health as a wave ends"]))
	if int(numbers.get("jumps", 0)) > 0:
		rows.append(PackedStringArray(["Jumps", "To %s" % more_creatures(int(numbers["jumps"]))]))
		rows.append(PackedStringArray(["Jump reach", tiles_text(int(numbers.get("jump_reach", 0)))]))
	if int(numbers.get("build_step", 0)) > 0:
		rows.append(PackedStringArray(["Build up", "Up to %d more damage on one creature" % int(numbers.get("build_max", 0))]))
		rows.append(PackedStringArray(["Each hit adds", "+%d" % int(numbers["build_step"])]))
		if int(numbers.get("build_keep_ms", 0)) > 0:
			rows.append(PackedStringArray(["Keeps build up", "Until %s with no hit" % time_text(int(numbers["build_keep_ms"]))]))
		rows.append(PackedStringArray(["Top hit", str(int(numbers.get("damage", 0)) + int(numbers.get("build_max", 0)))]))
	if int(numbers.get("peck", 0)) > 0:
		rows.append(PackedStringArray(["Armor taken", "%d a hit, for good" % int(numbers["peck"])]))
	if int(numbers.get("sting", 0)) > 0:
		rows.append(PackedStringArray(["Sting", "%d every 0.5 s for %s" % [int(numbers["sting"]), time_text(int(numbers.get("sting_ms", 0)))]]))
	if int(numbers.get("pounce_pct", 0)) > 0:
		# Short rows: the tower panel's two columns would wrap one long sentence into a strip of words.
		rows.append(PackedStringArray(["Pounce", "%s damage" % times_text(int(numbers["pounce_pct"]))]))
		rows.append(PackedStringArray(["Pounces on", "Slowed, held, hovering or frightened"]))
		rows.append(PackedStringArray(["Aims first at", "The same creatures"]))
	return rows


## The rows of a mend, decoy, well or hold tower (EXPANSION2 6.2, 6.4, 6.7, 6.8).
static func _support_rows(numbers: Dictionary, kind: StringName, with_health: bool) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	var reach: int = int(numbers.get("reach", 0))
	match kind:
		&"mend":
			rows.append(PackedStringArray(["Mends", mend_text(int(numbers.get("mend", 0)), int(numbers.get("reload_ms", 0)))]))
			rows.append(PackedStringArray(["Reach", tiles_text(reach)]))
			rows.append(PackedStringArray(["Towers mended", "Every damaged one in reach" if bool(numbers.get("mend_all", false)) else "1"]))
		&"decoy":
			if with_health:
				rows.append(PackedStringArray(["Health", str(int(numbers.get("max_health", 0)))]))
			if int(numbers.get("thorns", 0)) > 0:
				rows.append(PackedStringArray(["Thorns", "Pays back %d when hit" % int(numbers["thorns"])]))
		&"well":
			rows.append(PackedStringArray(["Extra gold", "%d%% on each pop" % int(numbers.get("well_pct", 0))]))
			rows.append(PackedStringArray(["Ring", tiles_text(reach)]))
		&"hold":
			rows.append(PackedStringArray(["Hold time", time_text(int(numbers.get("hold_ms", 0)))]))
			rows.append(PackedStringArray(["Chimes every", time_text(int(numbers.get("reload_ms", 0)))]))
			rows.append(PackedStringArray(["Ring", tiles_text(reach)]))
			rows.append(PackedStringArray(["Affects", hits_text(numbers)]))
		&"guard":
			rows.append(PackedStringArray(["Break time", times_text(int(numbers.get("sturdy_pct", 0)))]))
			rows.append(PackedStringArray(["Reach", tiles_text(reach)]))
			rows.append(PackedStringArray(["Climbers", "Cannot climb"]))
		&"vane":
			rows.append(PackedStringArray(["Reach", tiles_text(reach)]))
			rows.append(PackedStringArray(["Flyers", "Turn to fly over it"]))
			var hover_ms: int = int(numbers.get("hover_ms", 0))
			if hover_ms > 0:
				rows.append(PackedStringArray(["Flyers hover", time_text(hover_ms)]))
				rows.append(PackedStringArray(["Bosses hover", time_text(boss_hover_ms(hover_ms))]))
		&"hush":
			rows.append(PackedStringArray(["Ring", tiles_text(reach)]))
			rows.append(PackedStringArray(["Affects", hits_text(numbers)]))
			rows.append(PackedStringArray(["Hushed", "Cannot hurt towers"]))
			rows.append(PackedStringArray(["Linger", time_text(int(numbers.get("hush_ms", 0)))]))
		&"crow":
			rows.append(PackedStringArray(["Sends home", "The walker with the most health in its ring"]))
			rows.append(PackedStringArray(["Crows every", time_text(int(numbers.get("reload_ms", 0)))]))
			rows.append(PackedStringArray(["Ring", tiles_text(reach)]))
			rows.append(PackedStringArray(["Sent at once", str(maxi(int(numbers.get("targets", 1)), 1))]))
			rows.append(PackedStringArray(["Never", "A boss or a flyer"]))
			rows.append(PackedStringArray(["Gold for it", "None"]))
	return rows


## "Ring" for a pulse, which hits everything in it, and "Range" for every other attack.
static func range_label(pulse: bool) -> String:
	return "Ring" if pulse else "Range"


## The time a dozing tower has left (RULES 8.8), as it reads on the tower's panel.
static func doze_text(ms: int) -> String:
	return "%s s left" % seconds(ms)


## The numbers an upgrade changes, as one entry each: {"label", "before", "after"}.
## Only numbers that differ are listed (RULES 9.5). `got_pct` is the Bakery boost
## the tower gets now, so a rate is shown as it will really be.
static func change_rows(before: Dictionary, after: Dictionary, kind: StringName, got_pct: int = 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if SUPPORT_KINDS.has(kind):
		_support_changes(out, before, after, kind)
		return out
	var ring_kind: bool = kind == &"slow" or kind == &"fright"
	if kind != &"slow" and kind != &"boost" and kind != &"fright":
		var builds: bool = int(after.get("build_step", 0)) > 0
		_change(out, "First hit" if builds else "Damage", str(int(before.get("damage", 0))), str(int(after.get("damage", 0))))
		_change(out, "Rate", rate(int(before.get("reload_ms", 0)), got_pct), rate(int(after.get("reload_ms", 0)), got_pct))
		_change(out, "Targets", str(int(before.get("targets", 1))), str(int(after.get("targets", 1))))
		_attack_changes(out, before, after)
	if kind == &"boost":
		_change(out, "Rate boost", "+%d%%" % int(before.get("boost_pct", 0)), "+%d%%" % int(after.get("boost_pct", 0)))
		_change(out, "Damage bonus", "+%d" % int(before.get("boost_damage", 0)), "+%d" % int(after.get("boost_damage", 0)))
	if kind == &"fright":
		_change(out, "Fright", _percent_or_none(int(before.get("fright_pct", 0))), _percent_or_none(int(after.get("fright_pct", 0))))
	var reach_label: String = "Reach" if kind == &"boost" else range_label(bool(after.get("pulse", false)))
	_change(out, reach_label, reach_text(before), reach_text(after))
	_change(out, "Splash", _tiles_or_none(int(before.get("splash", 0))), _tiles_or_none(int(after.get("splash", 0))))
	_change(out, "Slow", _percent_or_none(int(before.get("slow_pct", 0))), _percent_or_none(int(after.get("slow_pct", 0))))
	if kind == &"fright":
		_change(out, "Linger", _seconds_or_none(int(before.get("fright_ms", 0))), _seconds_or_none(int(after.get("fright_ms", 0))))
	else:
		_change(out, "Linger", _seconds_or_none(int(before.get("slow_ms", 0))), _seconds_or_none(int(after.get("slow_ms", 0))))
	_change(out, "Line width", _tiles_or_none(int(before.get("line", 0))), _tiles_or_none(int(after.get("line", 0))))
	_change(out, "Stays low", _seconds_or_none(int(before.get("lure_ms", 0))), _seconds_or_none(int(after.get("lure_ms", 0))))
	if ring_kind:
		# The same label and words as the tapped tower's row (RULES 9.3).
		_change(out, "Affects", hits_text(before), hits_text(after))
	else:
		_change(out, "Hits", hits_short(before), hits_short(after))
	_change(out, "Armor", "Blunts" if not bool(before.get("pierce", false)) else "Ignored", "Blunts" if not bool(after.get("pierce", false)) else "Ignored")
	return out


## True when an upgrade's change row should stack in a narrow path card: the name on its own line, the
## words below. "Affects" always did. The rows of regions 9 to 12 stack when their words would run wider
## than the card (about 22 characters with the name), so the cards of regions 1 to 8 look as before.
static func stacks(change: Dictionary) -> bool:
	var label: String = change["label"]
	if label == "Affects":
		return true
	if not STACKABLE_LABELS.has(label):
		return false
	return label.length() + String(change["before"]).length() + String(change["after"]).length() > STACK_ABOVE


## The numbers an upgrade changes on the attack towers of regions 9 to 12.
static func _attack_changes(out: Array[Dictionary], before: Dictionary, after: Dictionary) -> void:
	_change(out, "Jumps", str(int(before.get("jumps", 0))), str(int(after.get("jumps", 0))))
	if int(after.get("jumps", 0)) > 0:
		_change(out, "Jump reach", tiles_text(int(before.get("jump_reach", 0))), tiles_text(int(after.get("jump_reach", 0))))
	if int(after.get("build_step", 0)) > 0:
		_change(out, "Each hit adds", "+%d" % int(before.get("build_step", 0)), "+%d" % int(after.get("build_step", 0)))
		_change(out, "Most build up", "+%d" % int(before.get("build_max", 0)), "+%d" % int(after.get("build_max", 0)))
		_change(out, "Top hit", str(int(before.get("damage", 0)) + int(before.get("build_max", 0))), str(int(after.get("damage", 0)) + int(after.get("build_max", 0))))
		_change(out, "Keeps build up", _keep_or_no(int(before.get("build_keep_ms", 0))), _keep_or_no(int(after.get("build_keep_ms", 0))))
	_change(out, "Armor taken", "%d a hit" % int(before.get("peck", 0)), "%d a hit" % int(after.get("peck", 0)))
	_change(out, "Sting a tick", str(int(before.get("sting", 0))), str(int(after.get("sting", 0))))
	_change(out, "Sting length", time_text(int(before.get("sting_ms", 0))), time_text(int(after.get("sting_ms", 0))))
	if int(after.get("pounce_pct", 0)) > 0:
		_change(out, "Pounce", times_text(int(before.get("pounce_pct", 0))), times_text(int(after.get("pounce_pct", 0))))
	if int(after.get("growth_step", 0)) > 0:
		_change(out, "Grows by", "%d%%" % int(before.get("growth_step", 0)), "%d%%" % int(after.get("growth_step", 0)))
		_change(out, "Most growth", "%d%%" % int(before.get("growth_max", 0)), "%d%%" % int(after.get("growth_max", 0)))


## The numbers an upgrade changes on a mend, decoy, well or hold tower.
static func _support_changes(out: Array[Dictionary], before: Dictionary, after: Dictionary, kind: StringName) -> void:
	match kind:
		&"mend":
			_change(out, "Mends", mend_text(int(before.get("mend", 0)), int(before.get("reload_ms", 0)), false), mend_text(int(after.get("mend", 0)), int(after.get("reload_ms", 0)), false))
			_change(out, "Reach", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
			_change(out, "Towers mended", "1" if not bool(before.get("mend_all", false)) else "All", "1" if not bool(after.get("mend_all", false)) else "All")
		&"decoy":
			_change(out, "Health", str(int(before.get("max_health", 0))), str(int(after.get("max_health", 0))))
			_change(out, "Thorns", _number_or_none(int(before.get("thorns", 0))), _number_or_none(int(after.get("thorns", 0))))
		&"well":
			_change(out, "Extra gold", "%d%%" % int(before.get("well_pct", 0)), "%d%%" % int(after.get("well_pct", 0)))
			_change(out, "Ring", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
		&"hold":
			_change(out, "Hold time", time_text(int(before.get("hold_ms", 0))), time_text(int(after.get("hold_ms", 0))))
			_change(out, "Chimes every", time_text(int(before.get("reload_ms", 0))), time_text(int(after.get("reload_ms", 0))))
			_change(out, "Ring", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
			_change(out, "Affects", hits_text(before), hits_text(after))
		&"guard":
			_change(out, "Break time", times_text(int(before.get("sturdy_pct", 0))), times_text(int(after.get("sturdy_pct", 0))))
			_change(out, "Reach", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
		&"hush":
			_change(out, "Ring", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
			_change(out, "Affects", hits_text(before), hits_text(after))
			_change(out, "Linger", time_text(int(before.get("hush_ms", 0))), time_text(int(after.get("hush_ms", 0))))
		&"crow":
			_change(out, "Crows every", time_text(int(before.get("reload_ms", 0))), time_text(int(after.get("reload_ms", 0))))
			_change(out, "Ring", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
			_change(out, "Sent at once", str(maxi(int(before.get("targets", 1)), 1)), str(maxi(int(after.get("targets", 1)), 1)))
		&"vane":
			_change(out, "Reach", tiles_text(int(before.get("reach", 0))), tiles_text(int(after.get("reach", 0))))
			var was: int = int(before.get("hover_ms", 0))
			var now: int = int(after.get("hover_ms", 0))
			_change(out, "Flyers hover", _hover_or_none(was), _hover_or_none(now))
			_change(out, "Bosses hover", _hover_or_none(boss_hover_ms(was) if was > 0 else 0), _hover_or_none(boss_hover_ms(now) if now > 0 else 0))


## The name of the tower that makes gates sturdy, read from the data (no display name is written here).
static func _guard_name(catalog: Catalog) -> String:
	if catalog != null:
		for id: StringName in catalog.tower_ids():
			var tower: TowerType = catalog.tower(id)
			if tower.kind == &"guard":
				return tower.name
	return "gate guard"


static func _hover_or_none(ms: int) -> String:
	return time_text(ms) if ms > 0 else "none"


static func _keep_or_no(ms: int) -> String:
	return time_text(ms) if ms > 0 else "No"


static func _number_or_none(value: int) -> String:
	return str(value) if value > 0 else "none"


## A splash of 0 is "none" (RULES 5.7), never "0 tiles".
static func _tiles_or_none(hundredths: int) -> String:
	return tiles_text(hundredths) if hundredths > 0 else "none"


static func _percent_or_none(pct: int) -> String:
	return "%d%%" % pct


static func _seconds_or_none(ms: int) -> String:
	return "%s s" % seconds(ms) if ms > 0 else "0 s"


static func _change(out: Array[Dictionary], label: String, before_text: String, after_text: String) -> void:
	if before_text != after_text:
		out.append({"label": label, "before": before_text, "after": after_text})


## The sentence under the sell button: what the refund is made of (RULES 4.6).
## `now` was bought in this build phase, `before` earlier; `percent` is the refund rule.
static func refund_text(now: int, before: int, percent: int) -> String:
	if now > 0 and before > 0:
		return "Full price for the %d bought this build phase, %d%% of the other %d." % [now, percent, before]
	if before > 0:
		return "%d%% of the %d you paid." % [percent, before]
	return "Full refund: bought this build phase."


## The rows for what a creature does that the five plain numbers leave out, from its data
## (EXPANSION2 5.9, 7.2): the damage it does to towers, its cloak, the armor it lends, its drum, its
## hit cap and its steal. `max_health` is the creature's own (the cap is a share of it), `steal` its take at
## its wave's strength, and `tower_damage` whether the level has tower damage, which the tower attack
## rows need. Nothing for a creature with none of them, so the creatures of regions 1 to 15 read as ever.
## `catalog` gives the name of what Old Midnight calls; without it that row is left out.
static func creature_rows(type: EnemyType, max_health: int, steal: int, tower_damage: bool, catalog: Catalog = null) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	if tower_damage and not type.tower_attack.is_empty():
		var attack: Dictionary = type.tower_attack
		rows.append(PackedStringArray(["Tower damage", "%d every %s" % [int(attack["damage"]), time_text(int(attack["every_ms"]))]]))
		rows.append(PackedStringArray(["Tower reach", tiles_text(int(attack["reach"]))]))
		if attack.get("pick", &"nearest") == &"costly":
			rows.append(PackedStringArray(["Goes for", "The most costly tower in reach"]))
	if tower_damage and not type.burst.is_empty():
		var named: bool = not type.tower_attack.is_empty()
		rows.append(PackedStringArray(["Burst damage" if named else "Tower damage", "%d when popped" % int(type.burst["damage"])]))
		rows.append(PackedStringArray(["Burst reach" if named else "Tower reach", tiles_text(int(type.burst["reach"]))]))
	if type.slippery:
		rows.append(PackedStringArray(["Slippery", "Splash, pulses, lines, jumps, stings and thorns slide off it"]))
	if type.cloak > 0:
		rows.append(PackedStringArray(["Cloaked", "Only towers within %s can aim at it" % tiles_text(type.cloak)]))
	if not type.lend.is_empty():
		rows.append(PackedStringArray(["Lends armor", "%d to others within %s" % [int(type.lend["armor"]), tiles_text(int(type.lend["reach"]))]]))
	if not type.drum.is_empty():
		rows.append(PackedStringArray(["Drums", "Others within %s move %d%% faster" % [tiles_text(int(type.drum["reach"])), int(type.drum["pct"])]]))
	if type.cap_pct > 0:
		rows.append(PackedStringArray(["Hit cap", "%d%% of its health, %d a hit" % [type.cap_pct, hit_cap(max_health, type.cap_pct)]]))
	if type.steal > 0:
		rows.append(PackedStringArray(["Steals", "%d gold if it gets through" % steal]))
	if type.climb == &"over":
		rows.append(PackedStringArray(["Climbs", "Over closed gates"]))
	elif type.climb == &"break":
		rows.append(PackedStringArray(["Climbs", "Over closed gates, then breaks each one"]))
	if type.climb != &"":
		rows.append(PackedStringArray(["Sturdy gates", "Breaks them in %s times the %s's number" % [time_text(type.break_ms), _guard_name(catalog)]]))
	if type.fluff_ms > 0:
		rows.append(PackedStringArray(["Fluffs", "Back to full health after %s with no damage" % time_text(type.fluff_ms)]))
	if type.id == NIGHT_BOSS:
		rows.append_array(_night_rows(type, catalog))
	return rows


## What Old Midnight does besides its stomp (EXPANSION2 7.3): it wraps itself in night, out of reach, and it
## calls creatures. The stomp is the tower attack rows above.
static func _night_rows(type: EnemyType, catalog: Catalog) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	if type.dig_ms > 0:
		rows.append(PackedStringArray(["Vanishes", "In night for %s every %s, out of reach" % [time_text(type.dig_ms), time_text(type.dig_every_ms)]]))
	if not type.summon.is_empty() and catalog != null:
		var called: EnemyType = catalog.enemy(type.summon["enemy"])
		if called != null:
			rows.append(PackedStringArray(["Calls", "%s, %d every %s" % [called.name, int(type.summon["count"]), time_text(int(type.summon["every_ms"]))]]))
	return rows


## The most one hit can take from a capped creature: its share of max health, rounded half up, at least 1
## (EXPANSION2 7.2).
static func hit_cap(max_health: int, cap_pct: int) -> int:
	@warning_ignore("integer_division")
	return maxi(1, (max_health * cap_pct + 50) / 100)


## The status lines of a tapped creature (RULES 8.8, 9.4). Empty when there are none.
## `more` holds what the numbers do not: `dig_ms`, the time left dug under (a dug creature is
## out of reach, and says why), `grown_from`, the max health a grower started with, and `on_stones`,
## true for a walker on stepping stones (its speed above already counts the half), `night`, true for the
## creature whose cloak is night, and `fluff_ms`, the time left before a hurt creature that fluffs is whole.
static func status_lines(numbers: Dictionary, more: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if int(numbers.get("slow_pct", 0)) > 0 and int(numbers.get("slow_ms", 0)) > 0:
		out.append("Slowed %d%% for %s s" % [int(numbers["slow_pct"]), seconds(int(numbers["slow_ms"]))])
	if int(numbers.get("fright_pct", 0)) > 0 and int(numbers.get("fright_ms", 0)) > 0:
		out.append("Frightened: takes %d%% more damage for %s s" % [int(numbers["fright_pct"]), seconds(int(numbers["fright_ms"]))])
	if int(numbers.get("sting", 0)) > 0 and int(numbers.get("sting_ms", 0)) > 0:
		out.append("Stung: %d every 0.5 s, %s left" % [int(numbers["sting"]), time_text(int(numbers["sting_ms"]))])
	if int(numbers.get("held_ms", 0)) > 0:
		out.append("Held: %s left" % time_text(int(numbers["held_ms"])))
	if int(numbers.get("hover_ms", 0)) > 0:
		out.append("Hovering: %s left" % time_text(int(numbers["hover_ms"])))
	if int(numbers.get("hushed_ms", 0)) > 0:
		out.append("Hushed: %s left. It cannot hurt towers." % time_text(int(numbers["hushed_ms"])))
	if int(numbers.get("lent", 0)) > 0:
		out.append("Lent armor: %d more from a creature beside it" % int(numbers["lent"]))
	if int(numbers.get("pecks", 0)) > 0:
		out.append("Pecked: %d armor taken for good" % int(numbers["pecks"]))
	if int(numbers.get("drum_pct", 0)) > 0:
		out.append("Drummed: %d%% faster" % int(numbers["drum_pct"]))
	if bool(numbers.get("bubble", false)):
		out.append("Bubble up")
	elif int(numbers.get("bubble_ms", 0)) > 0:
		out.append("Bubble back in %s s" % seconds(int(numbers["bubble_ms"])))
	if int(numbers.get("breaking_ms", 0)) > 0:
		out.append("Breaking a gate: %s s left" % seconds(int(numbers["breaking_ms"])))
	if int(numbers.get("low_ms", 0)) > 0:
		out.append("Low: every tower can hit it for %s s" % seconds(int(numbers["low_ms"])))
	if int(numbers.get("nap_ms", 0)) > 0:
		out.append("Napping: %s s left. Health shows what it wakes with." % seconds(int(numbers["nap_ms"])))
	elif int(more.get("dig_ms", 0)) > 0 and bool(numbers.get("out_of_reach", false)):
		out.append("%s: out of reach for %s s" % ["Wrapped in night" if bool(more.get("night", false)) else "Dug under", seconds(int(more["dig_ms"]))])
	elif bool(numbers.get("out_of_reach", false)):
		out.append("Out of reach: no tower can hit it")
	if bool(numbers.get("hidden", false)):
		out.append("Hidden: no tower can aim at it")
	if bool(more.get("on_stones", false)):
		out.append("On stepping stones: moves at %s speed" % ("half" if Battle.STONE_PCT == 50 else "%d%%" % Battle.STONE_PCT))
	if bool(numbers.get("awake", false)):
		out.append("Awake: it cannot be slowed")
	if int(more.get("fluff_ms", 0)) > 0:
		out.append("Fluffing back to full health in %s if left alone" % time_text(int(more["fluff_ms"])))
	var grown_from: int = int(more.get("grown_from", 0))
	if grown_from > 0 and int(numbers.get("max_health", 0)) > grown_from:
		out.append("Grown: max health %d, started at %d" % [int(numbers["max_health"]), grown_from])
	return out
