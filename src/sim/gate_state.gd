# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name GateState
extends RefCounted
## One placed gate. Read only outside src/sim/.

var cell: Vector2i = Vector2i(-1, -1)
var fixed: bool = false                                # cannot be moved or removed
var broken: bool = false                               # broken; mends, closed, when the next build phase begins
## docs/ARCHITECTURE.md 15.22: the best sturdy_pct of the working Gatehouses whose reach holds
## the socket's center, 100 when none does. Worked out whenever a tower or a gate changes and
## on load, never saved. Above 100 the gate is sturdy: slower to break, and no climbing.
var sturdy_pct: int = 100
