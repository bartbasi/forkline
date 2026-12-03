# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name TowerState
extends RefCounted
## One tower on the map. Read only outside src/sim/.

enum Aim { FIRST, LAST, STRONG }                       # RULES 8.2; FIRST is the default

var cell: Vector2i = Vector2i(-1, -1)
var type: StringName = &""
var tier: int = 1                                      # 1 to 6 (docs/ARCHITECTURE.md 15.2)
var spec: int = -1                                     # -1 below tier 3; 0 or 1 from tier 3 on, kept by every later upgrade
var aim: Aim = Aim.FIRST
var reload: int = 0                                    # 1/100 ms until it may fire, or until a beat tower acts (15.22),
                                                       # 0 to its reload between ticks; 0 is ready
var spent_now: int = 0                                 # bought in the current build phase: refunded in full
var spent_before: int = 0                              # every other purchase: refunded at the refund percent
var doze_ticks: int = 0                                # ticks of doze left, above 0 while dozing (RULES 6.2, Yawn)
var health: int = 0                                    # with tower damage: 0 (knocked out) to its max health; otherwise 0
                                                       # and unused (docs/ARCHITECTURE.md 15.5)
var knocked_out: bool = false                          # worked out: tower damage is on and health is 0
## The Lighthouse's build up (docs/ARCHITECTURE.md 15.22), on towers with build_step only:
## what it adds to each hit, 0 to its build_max; the creature it belongs to, -1 for none
## (without a keep); and with a keep, the ticks left before it fades, 0 for none.
var build: int = 0
var build_id: int = -1
var build_idle: int = 0
## The Treehouse's growth (docs/ARCHITECTURE.md 15.22), on towers with growth_step only: the
## percent its damage has grown, 0 to its growth_max. Saved when not 0.
var growth: int = 0

## Internal to src/sim/, worked out again whenever towers or card effects change:
## cell indexes a walker in reach could stand on, the tower's own stats with card
## effects, the best Bakery rate boost and damage bonus it gets (RULES 8.6), and for a
## Bakery, how many attacking towers it reaches.
var near_cells: PackedInt32Array = PackedInt32Array()
var kind: StringName = &"attack"                       # the tower type's kind: attack, slow, boost, fright, mend, decoy, well,
                                                       # hold, guard, vane, hush or crow
var stats: TowerStats = null
var got_pct: int = 0
var got_damage: int = 0
var boosting: int = 0
