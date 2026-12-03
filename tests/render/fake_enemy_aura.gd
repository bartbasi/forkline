# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends EnemyState
## A creature with the state fields S19 and S21 will add (docs/ARCHITECTURE.md 15.22), for render checks:
## the clock's hold, the drum's speed and a hover. When the sim has a field, delete its line here and the
## fixture reads the sim's own.

var hold_ticks: int = 0
var drum_pct: int = 0
var hovering: bool = false
