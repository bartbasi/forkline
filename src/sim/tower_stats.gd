# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name TowerStats
extends RefCounted
## One stat block of a tower tier or tier 3 path, in the file's units
## (docs/ARCHITECTURE.md 2.6, 14.4). Read only.

var cost: int = 0
var reach: int = 0
var hits_ground: bool = false
var hits_air: bool = false
var damage: int = 0
var reload_ms: int = 0
var splash: int = 0
var targets: int = 1
var pierce: bool = false
var slow_pct: int = 0
var slow_ms: int = 0
var boost_pct: int = 0
var boost_damage: int = 0
var pulse: bool = false                                # hits every creature it can hit in reach, no aim (RULES 5.12)
var line: int = 0                                      # line width in hundredths of a tile, 0 for none (RULES 5.14)
var lure_ms: int = 0                                   # a flyer it hits is low this long, 0 for none (RULES 5.15)
var fright_pct: int = 0                                # a fright tower's fright, with fright_ms left (RULES 5.13)
var fright_ms: int = 0
var health: int = 0                                    # its max health with tower damage; 0 when it has none (15.5)
var jumps: int = 0                                     # Firefly Jar: its hit jumps on this many times, 0 for none (15.21)
var jump_reach: int = 0                                # how far each jump goes, in the units of reach
var mend: int = 0                                      # Tinker's Shed: health each beat gives, 0 for none (15.21)
var mend_all: bool = false                             # it mends every damaged tower in reach, not only the most hurt
var build_step: int = 0                                # Lighthouse: each hit on the same creature adds this, 0 for none (15.21)
var build_max: int = 0                                 # the most it builds up to
var build_keep_ms: int = 0                             # Sweeping Lamp: the build up carries across creatures until this
                                                       # long with no hit; 0 for none
var thorns: int = 0                                    # a decoy: what each attack that hits it costs the attacker, 0 for none
var peck: int = 0                                      # Woodpecker Post: armor each hit takes away for good, 0 for none (15.21)
var sting: int = 0                                     # Nettle Hut: the sting a hit leaves, per tick, 0 for none (15.21)
var sting_ms: int = 0                                  # how long that sting lasts, a multiple of 500
var well_pct: int = 0                                  # Wishing Well: a pop in its ring pays this percent more, 0 for none (15.21)
var hold_ms: int = 0                                   # Cuckoo Clock: how long each beat holds a creature, 0 for none (15.21)
var sturdy_pct: int = 0                                # Gatehouse: gates in its reach take this percent as long to break,
                                                       # 101 to 1,000; 0 for none (15.21)
var whole_map: bool = false                            # Dovecote: its range is the whole map, and its block has no reach (15.21)
var hover_ms: int = 0                                  # Whirling Vane: a flyer it bends hovers at it this long, 0 for none (15.21)
var hush_ms: int = 0                                   # Library: how long a hush lingers once given, 0 for none (15.21)
var pounce_pct: int = 0                                # Fox Den: damage times this over 100 against a slowed, held, hovering
                                                       # or frightened creature, 101 to 1,000; 0 for none (15.21)
var growth_step: int = 0                               # Treehouse: growth, in percent of its damage, for each wave
var growth_max: int = 0                                # cleared, up to growth_max; 0 for none (15.21)


## The tower numbers the UI shows (docs/ARCHITECTURE.md 3.1, 14.6).
func numbers() -> Dictionary:
	return {
		"damage": damage, "reload_ms": reload_ms, "reach": reach, "splash": splash,
		"targets": targets, "pierce": pierce, "slow_pct": slow_pct, "slow_ms": slow_ms,
		"hits_ground": hits_ground, "hits_air": hits_air,
		"boost_pct": boost_pct, "boost_damage": boost_damage,
		"pulse": pulse, "line": line, "lure_ms": lure_ms, "fright_pct": fright_pct, "fright_ms": fright_ms,
		"max_health": health, "jumps": jumps, "jump_reach": jump_reach, "mend": mend, "mend_all": mend_all,
		"build_step": build_step, "build_max": build_max, "build_keep_ms": build_keep_ms, "thorns": thorns,
		"peck": peck, "sting": sting, "sting_ms": sting_ms, "well_pct": well_pct, "hold_ms": hold_ms,
		"sturdy_pct": sturdy_pct, "whole_map": whole_map, "hover_ms": hover_ms, "hush_ms": hush_ms,
		"pounce_pct": pounce_pct, "growth_step": growth_step, "growth_max": growth_max,
	}


## A copy with the same numbers.
func copy() -> TowerStats:
	var out: TowerStats = new()
	out.cost = cost
	out.reach = reach
	out.hits_ground = hits_ground
	out.hits_air = hits_air
	out.damage = damage
	out.reload_ms = reload_ms
	out.splash = splash
	out.targets = targets
	out.pierce = pierce
	out.slow_pct = slow_pct
	out.slow_ms = slow_ms
	out.boost_pct = boost_pct
	out.boost_damage = boost_damage
	out.pulse = pulse
	out.line = line
	out.lure_ms = lure_ms
	out.fright_pct = fright_pct
	out.fright_ms = fright_ms
	out.health = health
	out.jumps = jumps
	out.jump_reach = jump_reach
	out.mend = mend
	out.mend_all = mend_all
	out.build_step = build_step
	out.build_max = build_max
	out.build_keep_ms = build_keep_ms
	out.thorns = thorns
	out.peck = peck
	out.sting = sting
	out.sting_ms = sting_ms
	out.well_pct = well_pct
	out.hold_ms = hold_ms
	out.sturdy_pct = sturdy_pct
	out.whole_map = whole_map
	out.hover_ms = hover_ms
	out.hush_ms = hush_ms
	out.pounce_pct = pounce_pct
	out.growth_step = growth_step
	out.growth_max = growth_max
	return out
