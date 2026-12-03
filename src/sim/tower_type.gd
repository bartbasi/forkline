# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name TowerType
extends RefCounted
## One tower from data/stats/towers.json, in the file's units (docs/ARCHITECTURE.md 2.6).
## Read only.

var id: StringName = &""
var name: String = ""
var plural: String = ""
var info: String = ""
var kind: StringName = &"attack"                       # &"attack", &"slow", &"boost", &"fright", or from region 9 on
                                                       # a support kind: &"mend" (9), &"decoy" (10), &"well" and &"hold" (12),
                                                       # &"guard" (13), &"vane" (14), &"hush" (15), &"crow" (16) (15.21)
var specs: Array[StringName] = []                      # the 2 path ids, spec 0 first

var _tiers: Array[TowerStats] = []                     # tier 1, tier 2
var _spec_stats: Array[TowerStats] = []                # spec 0, spec 1
var _high_stats: Array[Array] = []                     # per spec: tiers 4, 5 and 6 (15.2); [] for a tower of 3 tiers
var _spec_names: PackedStringArray = PackedStringArray()
var _spec_infos: PackedStringArray = PackedStringArray()


## 3, or 6 when its paths hold high_tiers (docs/ARCHITECTURE.md 15.2).
func top_tier() -> int:
	return 6 if _high_stats.size() == 2 else 3


## Tier 1 or 2 with spec -1, or tier 3 to top_tier() with spec 0 or 1. Null for anything else.
func stats(tier: int, spec: int) -> TowerStats:
	if (tier == 1 or tier == 2) and spec == -1 and _tiers.size() == 2:
		return _tiers[tier - 1]
	if spec != 0 and spec != 1:
		return null
	if tier == 3 and _spec_stats.size() == 2:
		return _spec_stats[spec]
	if tier >= 4 and tier <= top_tier():
		var blocks: Array = _high_stats[spec]
		return blocks[tier - 4] if blocks.size() == 3 else null
	return null


func spec_name(spec: int) -> String:
	if spec < 0 or spec >= _spec_names.size():
		return ""
	return _spec_names[spec]


func spec_info(spec: int) -> String:
	if spec < 0 or spec >= _spec_infos.size():
		return ""
	return _spec_infos[spec]
