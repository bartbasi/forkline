# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The campaign's design rules on the real level files (RULES 3.1, 3.4, 10.3, 12.2 to
## 12.5; docs/ARCHITECTURE.md 2.4, 2.7, 10). Tests compare ids and numbers, never names.

const Files: GDScript = preload("res://tests/levels/fixtures/level_files.gd")
const Rules: GDScript = preload("res://tests/levels/fixtures/map_rules.gd")

## RULES 12.3 and 12.4, one row per level in play order:
## gates, sockets, waves, strength, Normal starting gold, star 3 kind and value,
## and the kind of cell the hint highlights ("none" for a level with no hint).
## Region 3's third stars changed on 2026-10-25 (TUNING_CAMPAIGN.md).
## 2-2's star 3 is "Use no gates" (TUNING_R2.md, 2026-10-24). 6-1's is "No tower above tier 2." (RULES 12.4, 2026-10-28).
## 16-2's is "No tower above tier 3.", not tier 5, because Sling Posts alone earned three stars under tier 5 (2026-12-04).
const PLAN: Dictionary = {
	"r1_l1": {"gates": 0, "sockets": 0, "waves": 8, "strength": 100, "gold": 200, "star3": ["tier_at_most", 1], "highlight": "spot"},
	"r1_l2": {"gates": 1, "sockets": 2, "waves": 8, "strength": 100, "gold": 250, "star3": ["tier_at_most", 1], "highlight": "socket"},
	"r1_l3": {"gates": 1, "sockets": 2, "waves": 9, "strength": 100, "gold": 250, "star3": ["towers_at_most", 2], "highlight": "spot"},
	"r1_l4": {"gates": 1, "sockets": 3, "waves": 9, "strength": 100, "gold": 300, "star3": ["tier_at_most", 1], "highlight": "spot"},
	"r1_l5": {"gates": 1, "sockets": 3, "waves": 10, "strength": 100, "gold": 300, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r1_l6": {"gates": 1, "sockets": 3, "waves": 10, "strength": 100, "gold": 350, "star3": ["gates_at_most", 0], "highlight": "spot"},
	"r2_l1": {"gates": 1, "sockets": 3, "waves": 10, "strength": 130, "gold": 350, "star3": ["early_calls_at_least", 6], "highlight": "call"},
	"r2_l2": {"gates": 1, "sockets": 3, "waves": 10, "strength": 135, "gold": 400, "star3": ["gates_at_most", 0], "highlight": "spot"},
	"r2_l3": {"gates": 1, "sockets": 3, "waves": 10, "strength": 140, "gold": 400, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r2_l4": {"gates": 2, "sockets": 4, "waves": 11, "strength": 145, "gold": 450, "star3": ["gates_at_most", 1], "highlight": "socket"},
	"r2_l5": {"gates": 2, "sockets": 4, "waves": 11, "strength": 150, "gold": 450, "star3": ["tower_ban", "longbow_loft"], "highlight": "spot"},
	"r2_l6": {"gates": 2, "sockets": 5, "waves": 12, "strength": 160, "gold": 500, "star3": ["kinds_at_most", 3], "highlight": "spot"},
	"r3_l1": {"gates": 2, "sockets": 4, "waves": 11, "strength": 170, "gold": 500, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r3_l2": {"gates": 2, "sockets": 4, "waves": 11, "strength": 175, "gold": 550, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r3_l3": {"gates": 3, "sockets": 5, "waves": 12, "strength": 180, "gold": 550, "star3": ["towers_at_most", 5], "highlight": "socket"},
	"r3_l4": {"gates": 2, "sockets": 5, "waves": 12, "strength": 185, "gold": 600, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r3_l5": {"gates": 3, "sockets": 6, "waves": 12, "strength": 190, "gold": 600, "star3": ["tier_at_most", 2], "highlight": "none"},
	"r3_l6": {"gates": 3, "sockets": 6, "waves": 12, "strength": 200, "gold": 650, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r4_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 210, "gold": 650, "star3": ["towers_at_most", 6], "highlight": "spot"},
	"r4_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 220, "gold": 700, "star3": ["tower_ban", "pumpkin_catapult"], "highlight": "spot"},
	"r4_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 230, "gold": 700, "star3": ["gates_whole", 0], "highlight": "socket"},
	"r4_l4": {"gates": 3, "sockets": 6, "waves": 12, "strength": 240, "gold": 750, "star3": ["kinds_at_most", 3], "highlight": "none"},
	"r4_l5": {"gates": 3, "sockets": 6, "waves": 12, "strength": 250, "gold": 750, "star3": ["early_calls_at_least", 6], "highlight": "none"},
	"r4_l6": {"gates": 3, "sockets": 6, "waves": 12, "strength": 260, "gold": 800, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r5_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 230, "gold": 700, "star3": ["towers_at_most", 4], "highlight": "socket"},
	"r5_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 235, "gold": 750, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r5_l3": {"gates": 2, "sockets": 5, "waves": 12, "strength": 240, "gold": 750, "star3": ["towers_at_most", 4], "highlight": "spot"},
	"r5_l4": {"gates": 3, "sockets": 6, "waves": 12, "strength": 245, "gold": 800, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r5_l5": {"gates": 3, "sockets": 6, "waves": 12, "strength": 250, "gold": 800, "star3": ["kinds_at_most", 3], "highlight": "none"},
	"r5_l6": {"gates": 3, "sockets": 6, "waves": 12, "strength": 255, "gold": 850, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r6_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 245, "gold": 750, "star3": ["tier_at_most", 2], "highlight": "socket"},
	"r6_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 250, "gold": 800, "star3": ["towers_at_most", 6], "highlight": "spot"},
	"r6_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 255, "gold": 800, "star3": ["tower_ban", "longbow_loft"], "highlight": "spot"},
	"r6_l4": {"gates": 3, "sockets": 6, "waves": 12, "strength": 260, "gold": 850, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r6_l5": {"gates": 3, "sockets": 6, "waves": 12, "strength": 265, "gold": 850, "star3": ["early_calls_at_least", 6], "highlight": "none"},
	"r6_l6": {"gates": 3, "sockets": 6, "waves": 12, "strength": 270, "gold": 900, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r7_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 255, "gold": 800, "star3": ["towers_at_most", 6], "highlight": "socket"},
	"r7_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 260, "gold": 850, "star3": ["tower_ban", "pumpkin_catapult"], "highlight": "spot"},
	"r7_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 265, "gold": 850, "star3": ["gates_at_most", 0], "highlight": "spot"},
	"r7_l4": {"gates": 3, "sockets": 6, "waves": 12, "strength": 270, "gold": 900, "star3": ["towers_at_most", 7], "highlight": "spot"},
	"r7_l5": {"gates": 3, "sockets": 7, "waves": 12, "strength": 275, "gold": 900, "star3": ["tier_at_most", 2], "highlight": "none"},
	"r7_l6": {"gates": 3, "sockets": 7, "waves": 12, "strength": 280, "gold": 950, "star3": ["kinds_at_most", 3], "highlight": "spot"},
	"r8_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 265, "gold": 850, "star3": ["towers_at_most", 6], "highlight": "socket"},
	"r8_l2": {"gates": 3, "sockets": 6, "waves": 12, "strength": 270, "gold": 900, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r8_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 275, "gold": 900, "star3": ["tier_at_most", 2], "highlight": "spot"},
	"r8_l4": {"gates": 3, "sockets": 7, "waves": 12, "strength": 280, "gold": 950, "star3": ["tower_ban", "lullaby_bell"], "highlight": "spot"},
	"r8_l5": {"gates": 3, "sockets": 7, "waves": 12, "strength": 290, "gold": 950, "star3": ["kinds_at_most", 3], "highlight": "none"},
	"r8_l6": {"gates": 3, "sockets": 7, "waves": 12, "strength": 300, "gold": 1000, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r9_l1": {"gates": 1, "sockets": 3, "waves": 12, "strength": 310, "gold": 1100, "star3": ["towers_at_most", 7], "highlight": "spot"},
	"r9_l2": {"gates": 2, "sockets": 4, "waves": 12, "strength": 315, "gold": 1100, "star3": ["tower_ban", "pumpkin_catapult"], "highlight": "spot"},
	"r9_l3": {"gates": 2, "sockets": 4, "waves": 12, "strength": 320, "gold": 1150, "star3": ["tier_at_most", 4], "highlight": "spot"},
	"r9_l4": {"gates": 2, "sockets": 4, "waves": 12, "strength": 325, "gold": 1150, "star3": ["towers_at_most", 8], "highlight": "spot"},
	"r9_l5": {"gates": 2, "sockets": 5, "waves": 12, "strength": 330, "gold": 1200, "star3": ["gates_at_most", 1], "highlight": "spot"},
	"r9_l6": {"gates": 2, "sockets": 5, "waves": 12, "strength": 335, "gold": 1250, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r10_l1": {"gates": 2, "sockets": 3, "waves": 12, "strength": 340, "gold": 1250, "star3": ["tier_at_most", 4], "highlight": "spot"},
	"r10_l2": {"gates": 2, "sockets": 4, "waves": 12, "strength": 345, "gold": 1300, "star3": ["gates_at_most", 0], "highlight": "spot"},
	"r10_l3": {"gates": 2, "sockets": 4, "waves": 12, "strength": 350, "gold": 1300, "star3": ["towers_at_most", 9], "highlight": "spot"},
	"r10_l4": {"gates": 2, "sockets": 5, "waves": 12, "strength": 355, "gold": 1350, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r10_l5": {"gates": 2, "sockets": 5, "waves": 12, "strength": 360, "gold": 1350, "star3": ["tier_at_most", 5], "highlight": "spot"},
	"r10_l6": {"gates": 2, "sockets": 5, "waves": 12, "strength": 365, "gold": 1400, "star3": ["towers_at_most", 10], "highlight": "spot"},
	"r11_l1": {"gates": 2, "sockets": 4, "waves": 12, "strength": 370, "gold": 1400, "star3": ["tower_ban", "longbow_loft"], "highlight": "spot"},
	"r11_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 375, "gold": 1450, "star3": ["towers_at_most", 9], "highlight": "spot"},
	"r11_l3": {"gates": 2, "sockets": 5, "waves": 12, "strength": 380, "gold": 1450, "star3": ["tier_at_most", 4], "highlight": "spot"},
	"r11_l4": {"gates": 2, "sockets": 5, "waves": 12, "strength": 385, "gold": 1500, "star3": ["kinds_at_most", 4], "highlight": "spot"},
	"r11_l5": {"gates": 2, "sockets": 5, "waves": 12, "strength": 390, "gold": 1500, "star3": ["early_calls_at_least", 6], "highlight": "none"},
	"r11_l6": {"gates": 2, "sockets": 5, "waves": 12, "strength": 395, "gold": 1550, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r12_l1": {"gates": 2, "sockets": 4, "waves": 12, "strength": 400, "gold": 1500, "star3": ["towers_at_most", 10], "highlight": "spot"},
	"r12_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 405, "gold": 1550, "star3": ["tier_at_most", 5], "highlight": "spot"},
	"r12_l3": {"gates": 2, "sockets": 5, "waves": 12, "strength": 410, "gold": 1550, "star3": ["tower_ban", "lullaby_bell"], "highlight": "spot"},
	"r12_l4": {"gates": 2, "sockets": 5, "waves": 12, "strength": 415, "gold": 1600, "star3": ["gates_at_most", 1], "highlight": "spot"},
	"r12_l5": {"gates": 2, "sockets": 5, "waves": 12, "strength": 420, "gold": 1600, "star3": ["early_calls_at_least", 5], "highlight": "spot"},
	"r12_l6": {"gates": 2, "sockets": 5, "waves": 12, "strength": 425, "gold": 1650, "star3": ["towers_at_most", 12], "highlight": "spot"},
	"r13_l1": {"gates": 2, "sockets": 4, "waves": 12, "strength": 430, "gold": 1600, "star3": ["tower_ban", "sling_post"], "highlight": "socket"},
	"r13_l2": {"gates": 3, "sockets": 6, "waves": 12, "strength": 435, "gold": 1650, "star3": ["gates_whole", 0], "highlight": "spot"},
	"r13_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 440, "gold": 1650, "star3": ["towers_at_most", 9], "highlight": "spot"},
	"r13_l4": {"gates": 3, "sockets": 7, "waves": 12, "strength": 445, "gold": 1700, "star3": ["kinds_at_most", 4], "highlight": "spot"},
	"r13_l5": {"gates": 3, "sockets": 7, "waves": 12, "strength": 450, "gold": 1700, "star3": ["gates_at_most", 2], "highlight": "none"},
	"r13_l6": {"gates": 3, "sockets": 7, "waves": 12, "strength": 455, "gold": 1750, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r14_l1": {"gates": 2, "sockets": 5, "waves": 12, "strength": 460, "gold": 1700, "star3": ["tower_ban", "firework_tower"], "highlight": "spot"},
	"r14_l2": {"gates": 2, "sockets": 5, "waves": 12, "strength": 465, "gold": 1750, "star3": ["towers_at_most", 10], "highlight": "spot"},
	"r14_l3": {"gates": 3, "sockets": 6, "waves": 12, "strength": 470, "gold": 1750, "star3": ["tier_at_most", 5], "highlight": "spot"},
	"r14_l4": {"gates": 3, "sockets": 6, "waves": 12, "strength": 475, "gold": 1800, "star3": ["kinds_at_most", 4], "highlight": "spot"},
	"r14_l5": {"gates": 3, "sockets": 7, "waves": 12, "strength": 480, "gold": 1800, "star3": ["early_calls_at_least", 6], "highlight": "none"},
	"r14_l6": {"gates": 3, "sockets": 7, "waves": 12, "strength": 485, "gold": 1850, "star3": ["towers_at_most", 11], "highlight": "spot"},
	"r15_l1": {"gates": 3, "sockets": 6, "waves": 12, "strength": 490, "gold": 1800, "star3": ["tier_at_most", 5], "highlight": "spot"},
	"r15_l2": {"gates": 3, "sockets": 6, "waves": 12, "strength": 495, "gold": 1850, "star3": ["towers_at_most", 10], "highlight": "spot"},
	"r15_l3": {"gates": 3, "sockets": 7, "waves": 12, "strength": 500, "gold": 1850, "star3": ["kinds_at_most", 4], "highlight": "spot"},
	"r15_l4": {"gates": 3, "sockets": 7, "waves": 12, "strength": 505, "gold": 1900, "star3": ["tower_ban", "sling_post"], "highlight": "spot"},
	"r15_l5": {"gates": 3, "sockets": 7, "waves": 12, "strength": 510, "gold": 1900, "star3": ["gates_at_most", 2], "highlight": "none"},
	"r15_l6": {"gates": 3, "sockets": 7, "waves": 12, "strength": 515, "gold": 1950, "star3": ["no_lives_lost", 0], "highlight": "spot"},
	"r16_l1": {"gates": 3, "sockets": 7, "waves": 12, "strength": 520, "gold": 1900, "star3": ["towers_at_most", 11], "highlight": "spot"},
	"r16_l2": {"gates": 3, "sockets": 7, "waves": 12, "strength": 525, "gold": 1900, "star3": ["tier_at_most", 3], "highlight": "spot"},
	"r16_l3": {"gates": 3, "sockets": 7, "waves": 12, "strength": 530, "gold": 1950, "star3": ["kinds_at_most", 4], "highlight": "spot"},
	"r16_l4": {"gates": 3, "sockets": 8, "waves": 12, "strength": 535, "gold": 1950, "star3": ["gates_at_most", 2], "highlight": "none"},
	"r16_l5": {"gates": 3, "sockets": 8, "waves": 12, "strength": 540, "gold": 2000, "star3": ["towers_at_most", 12], "highlight": "none"},
	"r16_l6": {"gates": 3, "sockets": 8, "waves": 12, "strength": 550, "gold": 2000, "star3": ["no_lives_lost", 0], "highlight": "spot"},
}

## EXPANSION2 8.3 and RULES 5.16: from region 9 on, each level's rows, build spots and top tier. Every other level
## keeps the top tier of 3 (docs/ARCHITECTURE.md 15.2).
const A13_PLAN: Dictionary = {
	"r9_l1": {"rows": 14, "spots": 12, "top_tier": 4},
	"r9_l2": {"rows": 14, "spots": 13, "top_tier": 4},
	"r9_l3": {"rows": 15, "spots": 13, "top_tier": 5},
	"r9_l4": {"rows": 15, "spots": 14, "top_tier": 5},
	"r9_l5": {"rows": 15, "spots": 14, "top_tier": 5},
	"r9_l6": {"rows": 15, "spots": 15, "top_tier": 6},
	"r10_l1": {"rows": 15, "spots": 13, "top_tier": 6},
	"r10_l2": {"rows": 15, "spots": 14, "top_tier": 6},
	"r10_l3": {"rows": 16, "spots": 14, "top_tier": 6},
	"r10_l4": {"rows": 16, "spots": 15, "top_tier": 6},
	"r10_l5": {"rows": 16, "spots": 15, "top_tier": 6},
	"r10_l6": {"rows": 16, "spots": 16, "top_tier": 6},
	"r11_l1": {"rows": 15, "spots": 14, "top_tier": 6},
	"r11_l2": {"rows": 16, "spots": 14, "top_tier": 6},
	"r11_l3": {"rows": 16, "spots": 15, "top_tier": 6},
	"r11_l4": {"rows": 16, "spots": 15, "top_tier": 6},
	"r11_l5": {"rows": 16, "spots": 16, "top_tier": 6},
	"r11_l6": {"rows": 16, "spots": 16, "top_tier": 6},
	"r12_l1": {"rows": 16, "spots": 14, "top_tier": 6},
	"r12_l2": {"rows": 16, "spots": 15, "top_tier": 6},
	"r12_l3": {"rows": 17, "spots": 15, "top_tier": 6},
	"r12_l4": {"rows": 17, "spots": 16, "top_tier": 6},
	"r12_l5": {"rows": 17, "spots": 16, "top_tier": 6},
	"r12_l6": {"rows": 17, "spots": 17, "top_tier": 6},
	"r13_l1": {"rows": 16, "spots": 15, "top_tier": 6},
	"r13_l2": {"rows": 17, "spots": 15, "top_tier": 6},
	"r13_l3": {"rows": 17, "spots": 16, "top_tier": 6},
	"r13_l4": {"rows": 18, "spots": 17, "top_tier": 6},
	"r13_l5": {"rows": 18, "spots": 18, "top_tier": 6},
	"r13_l6": {"rows": 18, "spots": 18, "top_tier": 6},
	"r14_l1": {"rows": 17, "spots": 16, "top_tier": 6},
	"r14_l2": {"rows": 17, "spots": 16, "top_tier": 6},
	"r14_l3": {"rows": 18, "spots": 17, "top_tier": 6},
	"r14_l4": {"rows": 18, "spots": 17, "top_tier": 6},
	"r14_l5": {"rows": 18, "spots": 18, "top_tier": 6},
	"r14_l6": {"rows": 18, "spots": 18, "top_tier": 6},
	"r15_l1": {"rows": 18, "spots": 17, "top_tier": 6},
	"r15_l2": {"rows": 18, "spots": 17, "top_tier": 6},
	"r15_l3": {"rows": 19, "spots": 18, "top_tier": 6},
	"r15_l4": {"rows": 19, "spots": 18, "top_tier": 6},
	"r15_l5": {"rows": 19, "spots": 19, "top_tier": 6},
	"r15_l6": {"rows": 19, "spots": 19, "top_tier": 6},
	"r16_l1": {"rows": 19, "spots": 18, "top_tier": 6},
	"r16_l2": {"rows": 19, "spots": 19, "top_tier": 6},
	"r16_l3": {"rows": 20, "spots": 20, "top_tier": 6},
	"r16_l4": {"rows": 20, "spots": 21, "top_tier": 6},
	"r16_l5": {"rows": 20, "spots": 22, "top_tier": 6},
	"r16_l6": {"rows": 20, "spots": 22, "top_tier": 6},
}

## docs/ARCHITECTURE.md 2.8 and RULES 13: each level's Twist as effects. The level designer picks
## the sockets of Stuck Gate and Stuck Gates. 1-3 is Tier 2 Cap (DM decision, 2026-10-24),
## because No Upgrades could not be won on Normal (TUNING_R1.md S4).
const TWISTS: Dictionary = {
	"r1_l1": [{"type": "start_gold_pct", "pct": 50}],
	"r1_l2": [{"type": "fixed_gates", "cells": [[6, 5]]}],
	"r1_l3": [{"type": "tier_cap", "tier": 2}],
	"r1_l4": [{"type": "ban_tower", "tower": "pumpkin_catapult"}],
	"r1_l5": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r1_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r2_l1": [{"type": "speed_pct", "pct": 120}],
	"r2_l2": [{"type": "ban_tower", "tower": "lullaby_bell"}],
	"r2_l3": [{"type": "armor_add", "amount": 2}],
	"r2_l4": [{"type": "set_gates", "count": 0}],
	"r2_l5": [{"type": "all_bubbles"}],
	"r2_l6": [{"type": "fixed_gates", "cells": [[1, 3], [5, 8]]}],
	"r3_l1": [{"type": "ban_tower", "tower": "firework_tower"}],
	"r3_l2": [{"type": "ban_tower", "tower": "pumpkin_catapult"}],
	"r3_l3": [{"type": "set_gates", "count": 1}],
	"r3_l4": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r3_l5": [{"type": "tier_cap", "tier": 2}],
	"r3_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r4_l1": [{"type": "start_gold_pct", "pct": 50}],
	"r4_l2": [{"type": "ban_tower", "tower": "longbow_loft"}],
	"r4_l3": [{"type": "break_ms", "enemy": "gatecrasher", "ms": 2000}],
	"r4_l4": [{"type": "no_selling"}],
	"r4_l5": [{"type": "set_lives", "lives": 5}],
	"r4_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r5_l1": [{"type": "set_gates", "count": 1}],
	"r5_l2": [{"type": "ban_tower", "tower": "pumpkin_catapult"}],
	"r5_l3": [{"type": "tier_cap", "tier": 2}],
	"r5_l4": [{"type": "set_gates", "count": 0}],
	"r5_l5": [{"type": "set_lives", "lives": 5}],
	"r5_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r6_l1": [{"type": "fixed_gates", "cells": [[5, 5], [3, 8]]}],
	"r6_l2": [{"type": "ban_tower", "tower": "lullaby_bell"}],
	"r6_l3": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r6_l4": [{"type": "no_selling"}],
	"r6_l5": [{"type": "start_gold_pct", "pct": 50}],
	"r6_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r7_l1": [{"type": "set_gates", "count": 0}],
	"r7_l2": [{"type": "ban_tower", "tower": "longbow_loft"}],
	"r7_l3": [{"type": "speed_pct", "pct": 120}],
	"r7_l4": [{"type": "armor_add", "amount": 2}],
	"r7_l5": [{"type": "all_bubbles"}],
	"r7_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r8_l1": [{"type": "set_gates", "count": 1}],
	"r8_l2": [{"type": "ban_tower", "tower": "firework_tower"}],
	"r8_l3": [{"type": "ban_tower", "tower": "lullaby_bell"}],
	"r8_l4": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r8_l5": [{"type": "set_lives", "lives": 5}],
	"r8_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r9_l1": [{"type": "set_gates", "count": 0}],
	"r9_l2": [{"type": "ban_tower", "tower": "sling_post"}],
	"r9_l3": [{"type": "start_gold_pct", "pct": 50}],
	"r9_l4": [{"type": "no_selling"}],
	"r9_l5": [{"type": "tier_cap", "tier": 4}],
	"r9_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r10_l1": [{"type": "fixed_gates", "cells": [[5, 2], [3, 9]]}],
	"r10_l2": [{"type": "speed_pct", "pct": 120}],
	"r10_l3": [{"type": "armor_add", "amount": 2}],
	"r10_l4": [{"type": "ban_tower", "tower": "lullaby_bell"}],
	"r10_l5": [{"type": "set_lives", "lives": 5}],
	"r10_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r11_l1": [{"type": "tier_cap", "tier": 3}],
	"r11_l2": [{"type": "all_bubbles"}],
	"r11_l3": [{"type": "ban_tower", "tower": "sling_post"}],
	"r11_l4": [{"type": "armor_add", "amount": 2}],
	"r11_l5": [{"type": "ban_tower", "tower": "longbow_loft"}],
	"r11_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r12_l1": [{"type": "no_selling"}],
	"r12_l2": [{"type": "speed_pct", "pct": 120}],
	"r12_l3": [{"type": "set_gates", "count": 1}],
	"r12_l4": [{"type": "set_lives", "lives": 5}],
	"r12_l5": [{"type": "start_gold_pct", "pct": 50}],
	"r12_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r13_l1": [{"type": "set_gates", "count": 1}],
	"r13_l2": [{"type": "break_ms", "enemy": "gatecrasher", "ms": 2000}],
	"r13_l3": [{"type": "fixed_gates", "cells": [[1, 5], [1, 10], [3, 8]]}],
	"r13_l4": [{"type": "ban_tower", "tower": "longbow_loft"}],
	"r13_l5": [{"type": "tier_cap", "tier": 4}],
	"r13_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r14_l1": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r14_l2": [{"type": "ban_tower", "tower": "firework_tower"}],
	"r14_l3": [{"type": "speed_pct", "pct": 120}],
	"r14_l4": [{"type": "armor_add", "amount": 2}],
	"r14_l5": [{"type": "set_lives", "lives": 5}],
	"r14_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r15_l1": [{"type": "no_selling"}],
	"r15_l2": [{"type": "tier_cap", "tier": 4}],
	"r15_l3": [{"type": "ban_tower", "tower": "lullaby_bell"}],
	"r15_l4": [{"type": "all_bubbles"}],
	"r15_l5": [{"type": "start_gold_pct", "pct": 50}],
	"r15_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
	"r16_l1": [{"type": "speed_pct", "pct": 120}],
	"r16_l2": [{"type": "ban_tower", "tower": "sling_post"}],
	"r16_l3": [{"type": "count_pct", "pct": 200, "flyers": true, "last_wave": false}],
	"r16_l4": [{"type": "armor_add", "amount": 2}],
	"r16_l5": [{"type": "set_lives", "lives": 5}],
	"r16_l6": [{"type": "count_pct", "pct": 200, "flyers": false, "last_wave": true}],
}

## RULES 12.2: the towers each level brings.
const NEW_TOWERS: Dictionary = {
	"r1_l1": ["sling_post", "pumpkin_catapult"],
	"r2_l2": ["lullaby_bell"],
	"r2_l3": ["longbow_loft"],
	"r3_l1": ["firework_tower"],
	"r4_l1": ["bakery"],
	"r5_l2": ["bramble_cottage"],
	"r6_l2": ["scarecrow"],
	"r7_l2": ["snow_fort"],
	"r8_l2": ["moth_lantern"],
	"r9_l2": ["firefly_jar"],
	"r9_l5": ["tinkers_shed"],
	"r10_l2": ["lighthouse"],
	"r10_l4": ["gingerbread_house"],
	"r11_l1": ["woodpecker_post"],
	"r11_l3": ["nettle_hut"],
	"r12_l1": ["wishing_well"],
	"r12_l3": ["cuckoo_clock"],
	"r13_l2": ["gatehouse"],
	"r13_l4": ["dovecote"],
	"r14_l1": ["weather_vane"],
	"r14_l3": ["kite_post"],
	"r15_l1": ["library"],
	"r15_l3": ["fox_den"],
	"r16_l1": ["rooster_coop"],
	"r16_l3": ["treehouse"],
}

## EXPANSION2 8.2: from region 10 on a level offers a list of at most 12 towers, not every tower brought so far. The
## region's starting list, with the Lighthouse in place of the Moth Lantern from 10-2 and the Gingerbread House in
## place of the Snow Fort from 10-4.
const R10_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"bramble_cottage", "scarecrow", "snow_fort", "firefly_jar", "tinkers_shed", "moth_lantern"]
const R10_LIGHT: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"bramble_cottage", "scarecrow", "snow_fort", "firefly_jar", "tinkers_shed", "lighthouse"]
const R10_HOUSE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"bramble_cottage", "scarecrow", "gingerbread_house", "firefly_jar", "tinkers_shed", "lighthouse"]
## Region 11 drops the Bramble Cottage and the Snow Fort for the Woodpecker Post, then the Firework Tower for the
## Nettle Hut from 11-3.
const R11_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"scarecrow", "firefly_jar", "tinkers_shed", "lighthouse", "gingerbread_house", "woodpecker_post"]
const R11_NETTLE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "nettle_hut", "bakery",
	"scarecrow", "firefly_jar", "tinkers_shed", "lighthouse", "gingerbread_house", "woodpecker_post"]
## Region 12 drops the Scarecrow and the Lighthouse for the Nettle Hut and the Wishing Well, keeping the Firework Tower,
## then the Nettle Hut for the Cuckoo Clock from 12-3. EXPANSION2 8.2 names the Firework Tower as the one to go, but its
## flyers need three towers that hit air (8.2 rule 4), and without it only the Sling Post and the Firefly Jar do.
const R12_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"firefly_jar", "tinkers_shed", "gingerbread_house", "woodpecker_post", "nettle_hut", "wishing_well"]
const R12_CLOCK: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"firefly_jar", "tinkers_shed", "gingerbread_house", "woodpecker_post", "wishing_well", "cuckoo_clock"]
## Region 13 (EXPANSION2 8.2): the Gatehouse takes the Woodpecker Post's place from 13-2 and the Dovecote the Firework
## Tower's from 13-4. The Dovecote hits flyers too, so the Sling Post, the Firefly Jar and the Dovecote keep three towers
## that hit air (8.2 rule 4).
const R13_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"snow_fort", "firefly_jar", "tinkers_shed", "gingerbread_house", "cuckoo_clock", "woodpecker_post"]
const R13_GATE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"snow_fort", "firefly_jar", "tinkers_shed", "gingerbread_house", "cuckoo_clock", "gatehouse"]
const R13_DOVE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "dovecote", "bakery",
	"snow_fort", "firefly_jar", "tinkers_shed", "gingerbread_house", "cuckoo_clock", "gatehouse"]
## Region 14 (EXPANSION2 8.2): the region's list brings the Moth Lantern and the Lighthouse back for its flyers, with the
## Weather Vane, and the Kite Post takes the Lighthouse's place from 14-3.
const R14_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"moth_lantern", "firefly_jar", "tinkers_shed", "gingerbread_house", "lighthouse", "weather_vane"]
const R14_KITE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"moth_lantern", "firefly_jar", "tinkers_shed", "gingerbread_house", "kite_post", "weather_vane"]
## Region 15 (EXPANSION2 8.2): the region's list, with the Library. EXPANSION2 8.2 names the Lighthouse as the tower the Fox
## Den replaces from 15-3, but the waves bring flyers and need three towers that hit air (8.2 rule 4): without the
## Lighthouse only the Sling Post and the Firework Tower do. So the Fox Den takes the Bakery's place instead.
const R15_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"scarecrow", "tinkers_shed", "gingerbread_house", "cuckoo_clock", "lighthouse", "library"]
const R15_FOX: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "fox_den",
	"scarecrow", "tinkers_shed", "gingerbread_house", "cuckoo_clock", "lighthouse", "library"]
## Region 16 (EXPANSION2 8.2): the region's list, with the Rooster Coop, and the Treehouse in the Lighthouse's place from 16-3.
## Both hit walkers and flyers, so with the Sling Post and the Firework Tower three towers always hit air (8.2 rule 4), and
## the Nettle Hut and the Rooster Coop answer the Fluffle (rule 5).
const R16_FIRST: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"tinkers_shed", "gingerbread_house", "nettle_hut", "library", "lighthouse", "rooster_coop"]
const R16_TREE: Array[String] = ["sling_post", "pumpkin_catapult", "lullaby_bell", "longbow_loft", "firework_tower", "bakery",
	"tinkers_shed", "gingerbread_house", "nettle_hut", "library", "treehouse", "rooster_coop"]
const TOWER_LISTS: Dictionary = {"r10_l1": R10_FIRST, "r10_l2": R10_LIGHT, "r10_l3": R10_LIGHT, "r10_l4": R10_HOUSE,
	"r10_l5": R10_HOUSE, "r10_l6": R10_HOUSE, "r11_l1": R11_FIRST, "r11_l2": R11_FIRST, "r11_l3": R11_NETTLE,
	"r11_l4": R11_NETTLE, "r11_l5": R11_NETTLE, "r11_l6": R11_NETTLE, "r12_l1": R12_FIRST, "r12_l2": R12_FIRST,
	"r12_l3": R12_CLOCK, "r12_l4": R12_CLOCK, "r12_l5": R12_CLOCK, "r12_l6": R12_CLOCK, "r13_l1": R13_FIRST,
	"r13_l2": R13_GATE, "r13_l3": R13_GATE, "r13_l4": R13_DOVE, "r13_l5": R13_DOVE, "r13_l6": R13_DOVE,
	"r14_l1": R14_FIRST, "r14_l2": R14_FIRST, "r14_l3": R14_KITE, "r14_l4": R14_KITE, "r14_l5": R14_KITE, "r14_l6": R14_KITE,
	"r15_l1": R15_FIRST, "r15_l2": R15_FIRST, "r15_l3": R15_FOX, "r15_l4": R15_FOX, "r15_l5": R15_FOX, "r15_l6": R15_FOX,
	"r16_l1": R16_FIRST, "r16_l2": R16_FIRST, "r16_l3": R16_TREE, "r16_l4": R16_TREE, "r16_l5": R16_TREE, "r16_l6": R16_TREE}

## RULES 12.2 and 12.3: the creature each level brings and its first wave, 1 based.
const NEW_CREATURES: Dictionary = {
	"r1_l1": ["scamp", 1],
	"r1_l4": ["pip", 3],
	"r1_l5": ["flitter", 3],
	"r1_l6": ["grumblesack", 10],
	"r2_l1": ["skitter", 2],
	"r2_l3": ["shellback", 3],
	"r2_l5": ["bubbler", 2],
	"r2_l6": ["ironshell", 12],
	"r3_l2": ["puffball", 2],
	"r3_l4": ["dusk_moth", 3],
	"r3_l6": ["moon_moth", 12],
	"r4_l2": ["mender", 2],
	"r4_l3": ["gatecrasher", 3],
	"r4_l6": ["old_tusk", 12],
	"r5_l3": ["mossbud", 2],
	"r5_l4": ["mistwisp", 3],
	"r5_l6": ["burrowbelly", 12],
	"r6_l3": ["gleamer", 2],
	"r6_l4": ["sleepyhead", 3],
	"r6_l6": ["old_hayrick", 12],
	"r7_l3": ["snowroller", 2],
	"r7_l4": ["yawner", 3],
	"r7_l6": ["snowsnore", 12],
	"r8_l3": ["blinker", 2],
	"r8_l4": ["hootling", 3],
	"r8_l6": ["glimmertoad", 12],
	"r9_l4": ["gnawler", 3],
	"r9_l6": ["rumblefoot", 12],
	"r10_l3": ["lobber", 2],
	"r10_l5": ["leafcloak", 3],
	"r10_l6": ["cragback", 12],
	"r11_l2": ["potlid", 2],
	"r11_l4": ["wobbler", 3],
	"r11_l6": ["kettlehump", 12],
	"r12_l2": ["popthorn", 2],
	"r12_l4": ["drumkin", 3],
	"r12_l5": ["pickpocket", 2],
	"r12_l6": ["boomtum", 12],
	"r13_l3": ["stiltwalker", 2],
	"r13_l6": ["highstep", 12],
	"r14_l2": ["dropper", 2],
	"r14_l4": ["dartling", 3],
	"r14_l6": ["squallwing", 12],
	"r15_l2": ["goldnose", 2],
	"r15_l4": ["slippet", 3],
	"r15_l6": ["grabblepaws", 12],
	"r16_l2": ["fluffle", 2],
	"r16_l6": ["old_midnight", 12],
}

## RULES 3.5 and 12.1: the kind of map feature each region brings (map_rules.gd FEATURE_KINDS). Regions 1 to 4 have none.
const REGION_FEATURES: Dictionary = {"lantern_hill": "", "millbrook": "", "willow_fen": "", "moonspire_keep": "", "hollow_lanes": "tunnel",
	"russet_orchards": "bridge", "frostpine_ridge": "slide", "starglen": "stump",
	"copper_gorge": "", "saltwind_heights": "", "heatherfold": "", "fairmeadow": "", "tenfords": "stones", "breezy_downs": "", "blossomvale": "",
	"dawnreach": ""}
## RULES 3.5 and 12.3: levels 5 and 6 of regions 6 to 8 may add one earlier feature, never two. 7-5 adds tunnels, 8-5 a bridge.
## EXPANSION2 4.7 and 8.3: 10-5 adds a bridge, 11-5 ice slides, 12-5 hollow stumps, 13-5 a tunnel and 14-5 a bridge. Region 10's
## hilltops are not a feature kind, since they change no road.
const EXTRA_FEATURES: Dictionary = {"r7_l5": "tunnel", "r8_l5": "bridge", "r10_l5": "bridge", "r11_l5": "slide", "r12_l5": "stump", "r13_l5": "tunnel",
	"r14_l5": "bridge"}
## EXPANSION2 4.6 and 8.3: region 15 brings no feature of its own. Its maps use earlier kinds, two of them on 15-1, 15-3, 15-5
## and 15-6 (TWO_FEATURE_LEVELS), never three. 15-2 and 15-4, which bring a new creature each, keep to one kind. Region 16
## brings none either (4.7): two kinds on 16-4 and 16-5, as 8.3 plans, and one on each of the others.
const EARLIER_FEATURES: Dictionary = {"r15_l1": ["stones", "tunnel"], "r15_l2": ["slide"], "r15_l3": ["bridge", "tunnel"],
	"r15_l4": ["stump"], "r15_l5": ["slide", "stones"], "r15_l6": ["bridge", "stones"],
	"r16_l1": ["stones"], "r16_l2": ["tunnel"], "r16_l3": ["bridge"], "r16_l4": ["stones", "tunnel"], "r16_l5": ["slide", "stump"],
	"r16_l6": ["stones"]}
const TWO_FEATURE_LEVELS: Array[String] = ["r15_l1", "r15_l3", "r15_l5", "r15_l6", "r16_l4", "r16_l5"]
## RULES 12.2: the level where each feature first appears, as that region's first level.
const NEW_FEATURES: Dictionary = {"tunnel": "r5_l1", "bridge": "r6_l1", "slide": "r7_l1", "stump": "r8_l1", "stones": "r13_l1"}
## RULES 12.5: at most 6 of each of these creatures in one wave, with the level's Twist, boss summons not counted.
## EXPANSION2 7.8 adds the Potlid, the Drumkin and the Leafcloak.
const CAPPED_CREATURES: Array[StringName] = [&"mistwisp", &"hootling", &"potlid", &"drumkin", &"leafcloak"]
const CAPPED_MOST: int = 6

## RULES 3.1 and 3.4: map rows and build spots per region, and entrances per region (12.3).
## From region 9 on they follow EXPANSION2 2.9.
const REGION_ROWS: Dictionary = {"lantern_hill": [8, 11], "millbrook": [10, 13], "willow_fen": [10, 13], "moonspire_keep": [10, 13], "hollow_lanes": [10, 13], "russet_orchards": [10, 13],
	"frostpine_ridge": [10, 13], "starglen": [10, 13], "copper_gorge": [14, 15], "saltwind_heights": [15, 16], "heatherfold": [15, 16], "fairmeadow": [16, 17], "tenfords": [16, 18],
	"breezy_downs": [17, 18], "blossomvale": [18, 19], "dawnreach": [19, 20]}
const REGION_SPOTS: Dictionary = {"lantern_hill": [5, 7], "millbrook": [7, 9], "willow_fen": [8, 10], "moonspire_keep": [9, 11], "hollow_lanes": [9, 11], "russet_orchards": [10, 12],
	"frostpine_ridge": [10, 12], "starglen": [11, 12], "copper_gorge": [12, 15], "saltwind_heights": [13, 16], "heatherfold": [14, 16], "fairmeadow": [14, 17], "tenfords": [15, 18],
	"breezy_downs": [16, 19], "blossomvale": [17, 20], "dawnreach": [18, 22]}
const REGION_ENTRANCES: Dictionary = {"lantern_hill": [1, 1], "millbrook": [1, 2], "willow_fen": [1, 2], "moonspire_keep": [2, 3], "hollow_lanes": [1, 2], "russet_orchards": [1, 2],
	"frostpine_ridge": [1, 2], "starglen": [1, 3], "copper_gorge": [1, 2], "saltwind_heights": [1, 2], "heatherfold": [2, 3], "fairmeadow": [2, 3], "tenfords": [1, 3],
	"breezy_downs": [2, 3], "blossomvale": [2, 3], "dawnreach": [3, 3]}
## RULES 12.3: region 5 has one entrance, then two from 5-5. Regions 6 and 7 have one on their first level, then two.
## Region 8 has one on 8-1, then two, and three on 8-5. Region 9 has one on 9-1 and 9-2, then two, and region 10 one on
## 10-1, then two. Regions 11 and 12 have two, and three on 11-5 and 12-5 (EXPANSION2 8.3). Region 13 has one on 13-1,
## its stepping stone level, two on 13-2 and 13-3, then three. Region 14 has two on 14-1 and 14-2, then three. Region 15
## has two on 15-1, then three. Region 16 has three on every level.
const LEVEL_ENTRANCES: Dictionary = {"r5_l1": 1, "r5_l2": 1, "r5_l3": 1, "r5_l4": 1, "r5_l5": 2, "r5_l6": 2,
	"r6_l1": 1, "r6_l2": 2, "r6_l3": 2, "r6_l4": 2, "r6_l5": 2, "r6_l6": 2,
	"r7_l1": 1, "r7_l2": 2, "r7_l3": 2, "r7_l4": 2, "r7_l5": 2, "r7_l6": 2,
	"r8_l1": 1, "r8_l2": 2, "r8_l3": 2, "r8_l4": 2, "r8_l5": 3, "r8_l6": 2,
	"r9_l1": 1, "r9_l2": 1, "r9_l3": 2, "r9_l4": 2, "r9_l5": 2, "r9_l6": 2,
	"r10_l1": 1, "r10_l2": 2, "r10_l3": 2, "r10_l4": 2, "r10_l5": 2, "r10_l6": 2,
	"r11_l1": 2, "r11_l2": 2, "r11_l3": 2, "r11_l4": 2, "r11_l5": 3, "r11_l6": 2,
	"r12_l1": 2, "r12_l2": 2, "r12_l3": 2, "r12_l4": 2, "r12_l5": 3, "r12_l6": 2,
	"r13_l1": 1, "r13_l2": 2, "r13_l3": 2, "r13_l4": 3, "r13_l5": 3, "r13_l6": 3,
	"r14_l1": 2, "r14_l2": 2, "r14_l3": 3, "r14_l4": 3, "r14_l5": 3, "r14_l6": 3,
	"r15_l1": 2, "r15_l2": 3, "r15_l3": 3, "r15_l4": 3, "r15_l5": 3, "r15_l6": 3,
	"r16_l1": 3, "r16_l2": 3, "r16_l3": 3, "r16_l4": 3, "r16_l5": 3, "r16_l6": 3}

## RULES 12.5: a new creature's first wave holds 3 to 5 of it. A boss comes alone.
const FIRST_WAVE_COUNT: Array[int] = [3, 5]
## docs/ARCHITECTURE.md 2.4 spawn bound, and RULES 12.5's aim for a readable screen. EXPANSION2 7.8 allows 100 on
## maps of 17 rows or more.
const SPAWN_BOUND: int = 120
const SPAWN_AIM: int = 80
const SPAWN_AIM_TALL: int = 100
const SPAWN_AIM_TALL_FROM_ROWS: int = 17
## RULES 12.5: a level lasts 5 to 10 minutes at 1x, counting the wave phases with no
## early calls plus 15 s for each build phase, and 8 to 12 from region 9 on. Only the floor is checked here.
const LENGTH_MS: Array[int] = [5 * 60 * 1000, 10 * 60 * 1000]
const LONG_LENGTH_MS: Array[int] = [8 * 60 * 1000, 12 * 60 * 1000]
## The first region, counted from 1, whose levels last 8 to 12 minutes and follow EXPANSION2.md.
const SECOND_EXPANSION_REGION: int = 9
const BUILD_MS: int = 15 * 1000

var catalog: Catalog = null
var order: PackedStringArray = PackedStringArray()
var levels: Dictionary = {}


func before_each() -> void:
	catalog = Files.catalog()
	order = Files.campaign_order()
	for id: String in order:
		var level: LevelData = Files.level(id, catalog)
		if level == null:
			fail("%s does not load" % id)
			continue
		levels[id] = level


func _level(id: String) -> LevelData:
	return levels.get(id, null) as LevelData


## The region a level is in, counted from 1 in campaign order, or 0 for a level campaign.json does not list.
func _region_number(id: String) -> int:
	var data: Variant = Files.campaign()
	if not (data is Dictionary) or not (data.get("regions") is Array):
		return 0
	var regions: Array = data["regions"]
	for i: int in regions.size():
		if regions[i] is Dictionary and (regions[i].get("levels", []) as Array).has(id):
			return i + 1
	return 0


## The creature kinds in one wave, in group order, without repeats.
func _kinds(wave: WaveData) -> Array[StringName]:
	var out: Array[StringName] = []
	for group: WaveGroup in wave.groups:
		if not out.has(group.enemy):
			out.append(group.enemy)
	return out


func test_every_campaign_level_has_a_plan_row() -> void:
	var planned: Array = PLAN.keys()
	assert_eq(PackedStringArray(planned), order, "PLAN rows match the campaign order")


func test_numbers_follow_rules_12_3() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or not PLAN.has(id):
			continue
		var plan: Dictionary = PLAN[id]
		assert_eq(level.gates, plan["gates"], "%s gates" % id)
		assert_eq(level.sockets.size(), plan["sockets"], "%s sockets" % id)
		assert_eq(level.waves.size(), plan["waves"], "%s waves" % id)
		assert_eq(level.strength, plan["strength"], "%s strength" % id)
		assert_eq(level.start_gold, plan["gold"], "%s starting gold" % id)


func test_map_size_spots_and_entrances_by_region() -> void:
	var regions: Dictionary = Files.region_of()
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var region: String = regions.get(id, "")
		assert_true(REGION_ROWS.has(region), "%s: region %s is known" % [id, region])
		if not REGION_ROWS.has(region):
			continue
		var rows: Array = REGION_ROWS[region]
		var spots: Array = REGION_SPOTS[region]
		assert_eq(level.grid.size(), level.rows, "%s rows" % id)
		for line: String in level.grid:
			assert_eq(line.length(), Sim.MAP_COLUMNS, "%s: every row is 7 columns" % id)
		assert_true(level.rows >= int(rows[0]) and level.rows <= int(rows[1]), "%s: %d rows, region allows %s" % [id, level.rows, rows])
		assert_true(level.spots.size() >= int(spots[0]) and level.spots.size() <= int(spots[1]), "%s: %d build spots, region allows %s" % [id, level.spots.size(), spots])
		if REGION_ENTRANCES.has(region):
			var entrances: Array = REGION_ENTRANCES[region]
			assert_true(level.entrances.size() >= int(entrances[0]) and level.entrances.size() <= int(entrances[1]), "%s: %d entrances" % [id, level.entrances.size()])


## RULES 12.2: a level offers every tower brought by then. From region 10 on, EXPANSION2 8.2's list instead (TOWER_LISTS):
## only towers brought by then, the level's own new tower among them.
func test_towers_are_every_tower_brought_by_then() -> void:
	var brought: Array[StringName] = []
	for id: String in order:
		for tower: String in NEW_TOWERS.get(id, []):
			assert_not_null(catalog.tower(StringName(tower)), "%s brings a known tower %s" % [id, tower])
			brought.append(StringName(tower))
		var level: LevelData = _level(id)
		if level == null:
			continue
		var offered: Array[StringName] = level.towers.duplicate()
		offered.sort()
		var expected: Array[StringName] = brought.duplicate()
		if TOWER_LISTS.has(id):
			expected.clear()
			for tower: String in TOWER_LISTS[id]:
				expected.append(StringName(tower))
			for tower: StringName in expected:
				assert_true(brought.has(tower), "%s offers %s, brought by then" % [id, tower])
			for tower: String in NEW_TOWERS.get(id, []):
				assert_true(expected.has(StringName(tower)), "%s offers the %s it brings" % [id, tower])
		else:
			assert_true(_region_number(id) < 10, "%s has a planned tower list (EXPANSION2 8.2)" % id)
		expected.sort()
		assert_eq(offered, expected, "%s offers the planned towers (RULES 12.2, EXPANSION2 8.2)" % id)


func test_only_creatures_brought_by_then() -> void:
	var brought: Array[StringName] = []
	for id: String in order:
		if NEW_CREATURES.has(id):
			brought.append(StringName(NEW_CREATURES[id][0]))
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			for group: WaveGroup in level.waves[i].groups:
				assert_true(brought.has(group.enemy), "%s wave %d: %s is brought by then" % [id, i + 1, group.enemy])


func test_each_new_creature_comes_alone_first_in_its_planned_wave() -> void:
	var seen: Array[StringName] = []
	var met: Dictionary = {}
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			var wave: WaveData = level.waves[i]
			var kinds: Array[StringName] = _kinds(wave)
			var fresh: Array[StringName] = []
			for kind: StringName in kinds:
				if not seen.has(kind):
					fresh.append(kind)
			assert_true(fresh.size() <= 1, "%s wave %d: never two new things in one wave, got %s" % [id, i + 1, fresh])
			if fresh.is_empty():
				continue
			var kind: StringName = fresh[0]
			met[String(kind)] = [id, i + 1]
			assert_eq(kinds.size(), 1, "%s wave %d: %s's first wave holds only it, got %s" % [id, i + 1, kind, kinds])
			var count: int = 0
			for group: WaveGroup in wave.groups:
				count += group.count
			if catalog.enemy(kind) != null and catalog.enemy(kind).boss:
				assert_eq(count, 1, "%s wave %d: a boss comes alone" % [id, i + 1])
			else:
				assert_true(count >= FIRST_WAVE_COUNT[0] and count <= FIRST_WAVE_COUNT[1], "%s wave %d: %d of the new %s, RULES 12.5 asks 3 to 5" % [id, i + 1, count, kind])
			for k: StringName in kinds:
				seen.append(k)
	for id: String in NEW_CREATURES:
		var planned: Array = NEW_CREATURES[id]
		assert_eq(met.get(str(planned[0]), []), [id, int(planned[1])], "%s first appears in %s wave %d" % [planned[0], id, planned[1]])


func test_bosses_only_in_the_final_wave_of_a_regions_last_level() -> void:
	var data: Variant = Files.campaign()
	var last_levels: Array[String] = []
	if data is Dictionary and data.get("regions") is Array:
		for region: Variant in data["regions"]:
			var region_levels: Array = region.get("levels", [])
			if not region_levels.is_empty():
				last_levels.append(str(region_levels[region_levels.size() - 1]))
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var final_has_boss: bool = false
		for i: int in level.waves.size():
			for group: WaveGroup in level.waves[i].groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy == null or not enemy.boss:
					continue
				assert_eq(i, level.waves.size() - 1, "%s: boss %s only in the final wave" % [id, group.enemy])
				assert_true(last_levels.has(id), "%s: a boss only in a region's last level" % id)
				if i == level.waves.size() - 1:
					final_has_boss = true
		if last_levels.has(id):
			assert_true(final_has_boss, "%s: a region's last level is its boss level" % id)


func test_no_group_of_puffs() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			for group: WaveGroup in level.waves[i].groups:
				assert_ne(group.enemy, &"puff", "%s wave %d: Puffs come only from Puffballs" % [id, i + 1])


func test_spawn_bound_holds() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			var total: int = 0
			for group: WaveGroup in level.waves[i].groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				var split: int = 0 if enemy == null else enemy.split_count
				total += group.count * (1 + split)
			assert_true(total <= SPAWN_BOUND, "%s wave %d spawns %d, the bound is %d" % [id, i + 1, total, SPAWN_BOUND])
			var aim: int = SPAWN_AIM_TALL if level.rows >= SPAWN_AIM_TALL_FROM_ROWS else SPAWN_AIM
			assert_true(total <= aim, "%s wave %d spawns %d, RULES 12.5 aims for %d or fewer" % [id, i + 1, total, aim])


## Every way to place up to `left` gates on the sockets, the empty set included.
func _gate_sets(sockets: Array[Vector2i], left: int, start: int, current: Array, out: Array[Array]) -> void:
	out.append(current.duplicate())
	if left == 0:
		return
	for i: int in range(start, sockets.size()):
		var next: Array = current.duplicate()
		next.append(sockets[i])
		_gate_sets(sockets, left - 1, i + 1, next, out)


## The most steps from each entrance to the base, over every gate placement the level
## allows that seals nothing. Index 0 is entrance 1.
func _longest_steps(level: LevelData) -> Array[int]:
	var map: RoadMap = RoadMap.new(level)
	var out: Array[int] = []
	for i: int in level.entrances.size():
		out.append(0)
	var sets: Array[Array] = []
	_gate_sets(level.sockets, level.gates, 0, [], sets)
	for placed: Array in sets:
		var closed: Array[Vector2i] = []
		closed.assign(placed)
		if map.seals(closed):
			continue
		var dist: PackedInt32Array = map.distances(closed)
		for i: int in level.entrances.size():
			out[i] = maxi(out[i], map.route(level.entrances[i], dist).size() - 1)
	return out


## Milliseconds to walk `steps` road cells, unslowed. Speed is hundredths of a tile a second.
func _walk_ms(speed: int, steps: int) -> int:
	return 0 if speed <= 0 else steps * 100 * 1000 / speed


## The latest a creature, and anything it releases, can still be on the map after it
## appears: it walks the whole route, waits out every gate if it breaks gates, and its
## last release walks the whole route again.
func _stay_ms(enemy: EnemyType, steps: int, gates: int) -> int:
	var own: int = _walk_ms(enemy.speed, steps) + enemy.break_ms * gates
	var after: int = 0
	if not enemy.summon.is_empty():
		var summoned: EnemyType = catalog.enemy(enemy.summon["enemy"])
		if summoned != null:
			after = maxi(after, (int(enemy.summon["count"]) - 1) * int(enemy.summon["gap_ms"]) + _walk_ms(summoned.speed, steps))
	if not enemy.release.is_empty():
		var released: EnemyType = catalog.enemy(enemy.release["enemy"])
		if released != null:
			after = maxi(after, (int(enemy.release["count"]) - 1) * int(enemy.release["gap_ms"]) + _walk_ms(released.speed, steps))
	if enemy.split_into != &"":
		var split: EnemyType = catalog.enemy(enemy.split_into)
		if split != null:
			after = maxi(after, (enemy.split_count - 1) * enemy.split_gap_ms + _walk_ms(split.speed, steps))
	return own + after


## RULES 12.5. The longest a level can last at 1x when nothing is slowed: no creature is
## popped, each walks the longest route the gates can make (a flyer's straight line is
## never longer), and every wave starts when the one before it ends. Under 5 minutes every
## play would be too short. This bound counts no kills at all, so on the long roads and slow
## creatures of region 2 it runs past any real play; the smoke test checks the 10 minute
## ceiling on the plain mixed recipe's real win instead (RULES 12.6).
func test_longest_unslowed_play_is_at_least_5_minutes() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var longest: Array[int] = _longest_steps(level)
		var total_ms: int = BUILD_MS * level.waves.size()
		for wave: WaveData in level.waves:
			var end_ms: int = 0
			for group: WaveGroup in wave.groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy == null or group.entrance < 0 or group.entrance >= longest.size():
					fail("%s: a group names an unknown creature or entrance" % id)
					continue
				var last_ms: int = (group.at_tick + (group.count - 1) * group.every_ticks) * Sim.MS_PER_TICK
				end_ms = maxi(end_ms, last_ms + _stay_ms(enemy, longest[group.entrance], level.gates))
			total_ms += end_ms
		var floor_ms: int = LONG_LENGTH_MS[0] if _region_number(id) >= SECOND_EXPANSION_REGION else LENGTH_MS[0]
		assert_true(total_ms >= floor_ms, "%s: the longest unslowed play is %.1f min, RULES 12.5 asks at least %d" % [id, total_ms / 60000.0, floor_ms / 60000])


func test_star3_follows_rules_12_4() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or not PLAN.has(id):
			continue
		var planned: Array = PLAN[id]["star3"]
		assert_eq(level.star3.get("kind"), StringName(planned[0]), "%s star 3 kind" % id)
		if planned[1] is String:
			assert_eq(level.star3.get("tower", &""), StringName(planned[1]), "%s star 3 tower" % id)
		else:
			assert_eq(level.star3.get("value", 0), int(planned[1]), "%s star 3 value" % id)


func test_star3_leaves_two_kinds_of_attacking_tower_usable() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var kind: StringName = level.star3.get("kind", &"")
		var value: int = level.star3.get("value", 0)
		var usable: Array[StringName] = []
		for tower: StringName in level.towers:
			var type: TowerType = catalog.tower(tower)
			if type == null or type.kind != &"attack":
				continue
			if kind == &"tower_ban" and level.star3.get("tower", &"") == tower:
				continue
			usable.append(tower)
		assert_true(usable.size() >= 2, "%s: star 3 leaves %s as attacking towers" % [id, usable])
		if kind == &"kinds_at_most" or kind == &"towers_at_most":
			assert_true(value >= 2, "%s: star 3 allows two attacking towers" % id)
		if kind == &"tier_at_most":
			assert_true(value >= 1, "%s: star 3 allows building" % id)


func test_hint_highlights_the_planned_kind_of_cell() -> void:
	var kinds: Dictionary = {"spot": LevelData.Kind.SPOT, "socket": LevelData.Kind.SOCKET}
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or not PLAN.has(id):
			continue
		if PLAN[id]["highlight"] == "none":
			# RULES 12.4: a level that brings nothing new, such as 3-5, has no hint and no highlight.
			assert_true(level.hint_text.is_empty(), "%s has no hint" % id)
			assert_eq(level.hint_cell, Vector2i(-1, -1), "%s highlights no cell" % id)
			assert_eq(level.hint_button, &"", "%s highlights no button" % id)
			continue
		assert_false(level.hint_text.is_empty(), "%s has a hint (RULES 9.6)" % id)
		if PLAN[id]["highlight"] == "call":
			# RULES 12.4 and contract 7.4: level 2-1 highlights the call button, not a cell.
			assert_eq(level.hint_button, &"call", "%s highlights the call button" % id)
			assert_eq(level.hint_cell, Vector2i(-1, -1), "%s highlights no cell" % id)
			continue
		assert_eq(level.hint_button, &"", "%s highlights a cell, not a button" % id)
		assert_true(level.hint_cell.x >= 0 and level.hint_cell.y >= 0, "%s highlights a cell" % id)
		var planned: String = PLAN[id]["highlight"]
		assert_eq(level.kind_at(level.hint_cell), kinds[planned], "%s: the hint cell %s is a %s" % [id, level.hint_cell, planned])


## Contract 7.4: the Paused strip and messages never cover the highlighted cell. On the Fold5 cover
## they reach up into map row 9 (measured by tests/ui/real_tree_checks.gd on 2026-10-24, when 4-6
## first glowed on row 9), so a highlighted cell sits in rows 0 to 8. tests/ui/ checks the real layout.
const HIGHLIGHT_LAST_ROW: int = 8


func test_a_highlighted_cell_sits_above_the_paused_strip() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or level.hint_cell.y < 0:
			continue
		assert_true(level.hint_cell.y <= HIGHLIGHT_LAST_ROW, "%s: the highlighted cell %s is in rows 0 to %d" % [id, level.hint_cell, HIGHLIGHT_LAST_ROW])


## RULES 12.4: on 7-4 the highlighted spot is set back from the road, out of a Yawner's yawn reach from every
## road tile, so a tower there stays awake. A tower whose tier 1 reach is no more than that yawn reach never
## touches the road from such a spot, which is the point of the hint.
const SET_BACK_HIGHLIGHT: Dictionary = {"r7_l4": &"yawner"}


## RULES 9.6: a first tower built on a highlighted spot touches the road the creatures walk
## with no gate placed. Every tower that attacks or slows reaches, at tier 1, some cell of an
## entrance's open route outside the tunnels, where a walker can be hit (RULES 3.6). (Level 2-2
## once glowed on a spot that saw road only with a gate on.) On a set-back highlight the towers
## that cannot reach past the yawn are left out (SET_BACK_HIGHLIGHT), and on a far highlight those that cannot reach
## past the creatures' attacks (FAR_HIGHLIGHT). A Gatehouse guards gates, not road, so it is left out too.
func test_a_highlighted_spot_sees_the_open_route() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or level.hint_cell.x < 0 or level.kind_at(level.hint_cell) != LevelData.Kind.SPOT:
			continue
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var dist: PackedInt32Array = map.distances(none)
		var walked: Array[Vector2i] = []
		for entrance: Vector2i in level.entrances:
			walked.append_array(map.route(entrance, dist))
		var short_reach: int = 0
		if SET_BACK_HIGHLIGHT.has(id) and catalog.enemy(SET_BACK_HIGHLIGHT[id]) != null:
			short_reach = catalog.enemy(SET_BACK_HIGHLIGHT[id]).yawn_reach
		if FAR_HIGHLIGHT.has(id):
			short_reach = _farthest_attack(level)
		for tower: StringName in level.towers:
			var type: TowerType = catalog.tower(tower)
			# A Bakery boosts and a Tinker's Shed mends towers: their reach is for towers, not road. A Gatehouse guards gates.
			if type == null or type.kind == &"boost" or type.kind == &"mend" or type.kind == &"guard":
				continue
			var reach: int = type.stats(1, -1).reach
			if reach <= short_reach:
				continue
			var seen: bool = false
			for cell: Vector2i in walked:
				if level.feature_at(cell) == LevelData.Feature.TUNNEL:
					continue
				var dx: int = (cell.x - level.hint_cell.x) * 100
				var dy: int = (cell.y - level.hint_cell.y) * 100
				if dx * dx + dy * dy <= reach * reach:
					seen = true
					break
			assert_true(seen, "%s: a %s on the highlighted spot %s reaches the open route" % [id, tower, level.hint_cell])


## docs/ARCHITECTURE.md 2.4 and 7.4, RULES 3.1: the bottom row of a 13 row map is scenery only,
## so the folded wave preview on the Fold5 cover never hides a spot, socket, entrance or home.
func test_a_13_row_maps_bottom_row_is_scenery() -> void:
	var tall: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or level.rows != 13:
			continue
		tall += 1
		assert_eq(level.grid[level.rows - 1], ".".repeat(Sim.MAP_COLUMNS), "%s: the bottom row of a 13 row map is all scenery" % id)
	assert_true(tall >= 1, "some level has 13 rows, so the rule is exercised")


## RULES 13 and docs/ARCHITECTURE.md 2.8: every level has its planned Twist.
func test_every_level_has_its_planned_twist() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		assert_true(TWISTS.has(id), "%s has a planned Twist" % id)
		assert_false(level.twist_name.is_empty(), "%s has a Twist name" % id)
		assert_false(level.twist_text.is_empty(), "%s has a Twist card text" % id)
		if TWISTS.has(id):
			assert_eq(JSON.stringify(level.twist_effects, "", true), JSON.stringify(TWISTS[id], "", true), "%s Twist effects" % id)


## RULES 13: Stuck Gate and Stuck Gates fix every gate the level gives, each on a socket,
## and the fixed gates leave every entrance a way to the base.
func test_stuck_gates_fix_every_gate_on_sockets() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var fixed: Array[Vector2i] = []
		for effect: Dictionary in level.twist_effects:
			if effect["type"] == "fixed_gates":
				for cell: Array in effect["cells"]:
					fixed.append(Vector2i(int(cell[0]), int(cell[1])))
		if fixed.is_empty():
			continue
		assert_eq(fixed.size(), level.gates, "%s: the Twist fixes every gate the level gives" % id)
		for cell: Vector2i in fixed:
			assert_true(level.sockets.has(cell), "%s: fixed gate %s is on a socket" % [id, cell])
		assert_false(RoadMap.new(level).seals(fixed), "%s: the fixed gates seal no entrance" % id)


## docs/ARCHITECTURE.md 2.4: with its Twist applied, a wave spawns at most 120 creatures.
func test_spawn_bound_holds_with_the_twist() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			var total: int = 0
			for group: WaveGroup in level.waves[i].groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy == null:
					continue
				var count: int = group.count
				for effect: Dictionary in level.twist_effects:
					if effect["type"] != "count_pct":
						continue
					if bool(effect["flyers"]) and not enemy.flying:
						continue
					if bool(effect["last_wave"]) and i != level.waves.size() - 1:
						continue
					count = ceili(count * int(effect["pct"]) / 100.0)
				total += count * (1 + enemy.split_count)
			assert_true(total <= SPAWN_BOUND, "%s wave %d spawns %d with its Twist, the bound is %d" % [id, i + 1, total, SPAWN_BOUND])


## Contract 7.4: on the Fold5 cover the first hint sits over a band of whole map rows that hold
## nothing to see or tap, when the dock has no room for it under the map. On maps of 12 and 13
## rows it never has room (289 px and 134 px under the map, against a 206 px strip and a 152 px
## hint), so those maps keep at least one such row above the bottom row: no build spot, gate
## socket, entrance, home, highlighted cell, fork or join (a road cell with three or four road
## neighbors). Shorter maps can put the hint in the dock. tests/ui/ checks the real layout.
const FREE_ROW_FROM_ROWS: int = 12


func test_tall_maps_keep_a_free_row_for_the_hint() -> void:
	var tall: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or level.rows < FREE_ROW_FROM_ROWS:
			continue
		tall += 1
		var free: Array[int] = []
		for row: int in level.rows - 1:
			if _row_is_free(level, row):
				free.append(row)
		assert_false(free.is_empty(), "%s keeps a row free for the hint" % id)
	assert_true(tall >= 1, "some level has 12 or more rows, so the rule is exercised")


func _row_is_free(level: LevelData, row: int) -> bool:
	if level.hint_cell.y == row:
		return false
	for column: int in Sim.MAP_COLUMNS:
		var cell: Vector2i = Vector2i(column, row)
		var kind: LevelData.Kind = level.kind_at(cell)
		if kind == LevelData.Kind.SPOT or kind == LevelData.Kind.SOCKET or kind == LevelData.Kind.ENTRANCE or kind == LevelData.Kind.BASE:
			return false
		if level.is_road(cell):
			var near: int = 0
			for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if level.is_road(cell + step):
					near += 1
			if near >= 3:
				return false
	return true


## The first map with a second entrance brings it in gently (brief: never two new things in one
## wave): wave 1 comes only from entrance A, and the first wave from entrance B comes from B
## alone and brings no creature the player has not met.
func test_a_second_entrance_comes_in_gently() -> void:
	_new_entrance_comes_in_gently(1, "B")


## The first map with a third entrance (4-4) brings it in the same way: wave 1 uses only
## entrances A and B, and the first wave from entrance C comes from C alone and brings no
## creature the player has not met.
func test_a_third_entrance_comes_in_gently() -> void:
	_new_entrance_comes_in_gently(2, "C")


## `index` is the entrance, 0 based. Checks the first level in play order that has it.
func _new_entrance_comes_in_gently(index: int, letter: String) -> void:
	var seen: Array[StringName] = []
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if level.entrances.size() <= index:
			for wave: WaveData in level.waves:
				for group: WaveGroup in wave.groups:
					if not seen.has(group.enemy):
						seen.append(group.enemy)
			continue
		for group: WaveGroup in level.waves[0].groups:
			assert_true(group.entrance < index, "%s wave 1 does not use entrance %s" % [id, letter])
		for i: int in level.waves.size():
			var wave: WaveData = level.waves[i]
			var from_new: bool = false
			for group: WaveGroup in wave.groups:
				if group.entrance == index:
					from_new = true
			if not from_new:
				for group: WaveGroup in wave.groups:
					if not seen.has(group.enemy):
						seen.append(group.enemy)
				continue
			for group: WaveGroup in wave.groups:
				assert_eq(group.entrance, index, "%s wave %d, the first from entrance %s, comes from %s alone" % [id, i + 1, letter, letter])
				assert_true(seen.has(group.enemy), "%s wave %d, the first from entrance %s, brings nothing new (%s)" % [id, i + 1, letter, group.enemy])
			return
		fail("%s has entrance %s but no wave uses it" % [id, letter])
		return


## RULES 10.3 "Use every gate and keep them whole" (4-3). The star must ask the player to guard a
## gate: every placement of all the level's gates that seals nothing puts at least one gate on the
## dashed line (the route with no gates placed, RULES 7.7) of every entrance a gate breaker comes
## from. Otherwise the gates could sit off the breakers' way and the star would ask nothing.
func test_gates_whole_always_puts_a_gate_on_the_dashed_line() -> void:
	var checked: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or level.star3.get("kind", &"") != &"gates_whole":
			continue
		checked += 1
		var breaker_entrances: Array[int] = []
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy != null and enemy.break_ms > 0 and not breaker_entrances.has(group.entrance):
					breaker_entrances.append(group.entrance)
		assert_false(breaker_entrances.is_empty(), "%s: a gate breaker comes" % id)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var dist: PackedInt32Array = map.distances(none)
		var sets: Array[Array] = []
		_gate_sets(level.sockets, level.gates, 0, [], sets)
		var full: int = 0
		for placed: Array in sets:
			if placed.size() != level.gates:
				continue
			var closed: Array[Vector2i] = []
			closed.assign(placed)
			if map.seals(closed):
				continue
			full += 1
			for entrance: int in breaker_entrances:
				var dashed: Array[Vector2i] = map.route(level.entrances[entrance], dist)
				var on_line: bool = false
				for cell: Vector2i in closed:
					if dashed.has(cell):
						on_line = true
				assert_true(on_line, "%s: gates %s keep off the dashed line from entrance %d" % [id, closed, entrance + 1])
		assert_true(full >= 1, "%s: all its gates can be placed" % id)
	assert_true(checked >= 1, "some level asks to keep every gate whole, so the rule is exercised")


## RULES 12.3: region 5 has one entrance on its first four levels, then two. Region 6 has one on 6-1, then two.
func test_entrances_per_level() -> void:
	for id: String in LEVEL_ENTRANCES:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level != null:
			assert_eq(level.entrances.size(), int(LEVEL_ENTRANCES[id]), "%s entrances" % id)


## RULES 3.5 and docs/ARCHITECTURE.md 14.13: each region's levels use its own map feature and no
## other. Levels 5 and 6 of regions 6 to 8 may add one earlier feature (EXTRA_FEATURES), never two.
func test_each_region_uses_its_own_feature() -> void:
	var regions: Dictionary = Files.region_of()
	for id: String in order:
		var level: LevelData = _level(id)
		var region: String = regions.get(id, "")
		if level == null or not REGION_FEATURES.has(region):
			fail("%s: region %s has no planned feature" % [id, region])
			continue
		var wanted: PackedStringArray = PackedStringArray()
		if REGION_FEATURES[region] != "":
			wanted.append(REGION_FEATURES[region])
		if EARLIER_FEATURES.has(id):
			assert_eq(REGION_FEATURES[region], "", "%s: only a region with no feature of its own uses two earlier kinds" % id)
			var kinds: Array = EARLIER_FEATURES[id]
			assert_eq(kinds.size(), 2 if TWO_FEATURE_LEVELS.has(id) else 1, "%s uses the planned number of earlier kinds" % id)
			for kind: String in kinds:
				assert_true(NEW_FEATURES.has(kind) and _region_number(NEW_FEATURES[kind]) < _region_number(id), "%s: %s is an earlier region's feature" % [id, kind])
				wanted.append(kind)
		if EXTRA_FEATURES.has(id):
			assert_true(id.ends_with("_l5") or id.ends_with("_l6"), "%s: only levels 5 and 6 add an earlier feature" % id)
			assert_true(REGION_FEATURES.values().has(EXTRA_FEATURES[id]) and REGION_FEATURES[region] != EXTRA_FEATURES[id], "%s adds an earlier region's feature" % id)
			wanted.append(EXTRA_FEATURES[id])
		wanted.sort()
		var held: PackedStringArray = Rules.feature_kinds(level.grid)
		held.sort()
		assert_eq(held, wanted, "%s holds the features %s, its region brings %s" % [id, held, wanted])


## RULES 12.2: a feature first appears on its region's first level, and from region 5 on that level
## brings only the feature: one entrance, no new tower and no new creature, so it is the one new idea.
func test_a_feature_comes_alone_on_its_regions_first_level() -> void:
	var met: Dictionary = {}
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for kind: String in Rules.feature_kinds(level.grid):
			if not met.has(kind):
				met[kind] = id
	for kind: String in NEW_FEATURES:
		var id: String = NEW_FEATURES[kind]
		assert_eq(met.get(kind, ""), id, "%s first appears on %s" % [kind, id])
		var level: LevelData = _level(id)
		if level == null:
			continue
		assert_eq(level.entrances.size(), 1, "%s has one entrance" % id)
		assert_false(NEW_TOWERS.has(id), "%s brings no new tower" % id)
		assert_false(NEW_CREATURES.has(id), "%s brings no new creature" % id)


## RULES 3.6: tunnels are straight runs of 1 to 4 tiles with no fork or bend, at most 6 tiles a map,
## never next to a socket, and at most a quarter of any entrance's shortest route with no gates.
func test_tunnels_follow_rules_3_6() -> void:
	var with_tunnels: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if not Rules.tunnel_tiles(level).is_empty():
			with_tunnels += 1
		var found: PackedStringArray = Rules.tunnel_problems(level)
		assert_eq(found, PackedStringArray(), "%s: %s" % [id, "; ".join(found)])
	assert_true(with_tunnels >= 6, "the region 5 levels have tunnels, so the rules are exercised")


## The tunnel puzzle (RULES 12.3, 5-1: "Gate them out of it."): on every map with tunnels, some
## placement of the level's gates that seals nothing gives every entrance a route that keeps out of
## every tunnel, so a gate can always bring the walkers back into reach.
func test_a_gate_placement_keeps_every_entrance_out_of_the_tunnels() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var tiles: Array[Vector2i] = Rules.tunnel_tiles(level)
		if tiles.is_empty():
			continue
		var map: RoadMap = RoadMap.new(level)
		var sets: Array[Array] = []
		Rules.gate_sets(level.sockets, level.gates, 0, [], sets)
		var found: bool = false
		for placed: Array in sets:
			var closed: Array[Vector2i] = []
			closed.assign(placed)
			if map.seals(closed):
				continue
			var dist: PackedInt32Array = map.distances(closed)
			var clear: bool = true
			for entrance: Vector2i in level.entrances:
				for cell: Vector2i in map.route(entrance, dist):
					if tiles.has(cell):
						clear = false
			if clear:
				found = true
				break
		assert_true(found, "%s: some placement of its %d gates keeps every entrance out of the tunnels" % [id, level.gates])


## RULES 12.5: at most 6 Mistwisps and 6 Hootlings in a wave, counted as the 120 bound counts them,
## with the level's Twist and without boss summons.
func test_at_most_6_mistwisps_and_hootlings_a_wave() -> void:
	var checked: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for i: int in level.waves.size():
			for capped: StringName in CAPPED_CREATURES:
				var total: int = 0
				for group: WaveGroup in level.waves[i].groups:
					if group.enemy != capped:
						continue
					checked += 1
					var count: int = group.count
					for effect: Dictionary in level.twist_effects:
						if effect["type"] != "count_pct" or bool(effect["flyers"]):
							continue
						if bool(effect["last_wave"]) and i != level.waves.size() - 1:
							continue
						count = ceili(count * int(effect["pct"]) / 100.0)
					total += count
				assert_true(total <= CAPPED_MOST, "%s wave %d brings %d %s with its Twist, at most %d" % [id, i + 1, total, capped, CAPPED_MOST])
	assert_true(checked >= 1, "some level brings Mistwisps, so the cap is exercised")


## RULES 3.7: every bridge has four road neighbors, so it is never on the map edge; a map has at most 3;
## and a plain road tile lies between two bridges.
func test_bridges_follow_rules_3_7() -> void:
	var with_bridges: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if not Rules.bridge_tiles(level).is_empty():
			with_bridges += 1
		var found: PackedStringArray = Rules.bridge_problems(level)
		assert_eq(found, PackedStringArray(), "%s: %s" % [id, "; ".join(found)])
	assert_true(with_bridges >= 6, "the region 6 levels have bridges, so the rules are exercised")


## RULES 3.7 level guide: every bridge lies on the shortest route of some placement of the level's gates,
## so it always matters.
func test_every_bridge_lies_on_some_route() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var off: Array[Vector2i] = Rules.bridges_off_every_route(level, level.gates)
		assert_true(off.is_empty(), "%s: the bridges %s lie on no route of any gate placement" % [id, off])


## The bridge lesson (RULES 12.3 and 12.4, 6-1: "A loop passes your towers twice."): on the level that brings
## bridges, a gate on the highlighted socket alone sends the walkers over the bridge and back under it, while
## with no gate they cross it once.
func test_the_first_bridge_level_highlights_the_loop() -> void:
	var id: String = NEW_FEATURES["bridge"]
	var level: LevelData = _level(id)
	assert_not_null(level, "%s loads" % id)
	if level == null:
		return
	assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SOCKET, "%s highlights a socket" % id)
	var map: RoadMap = RoadMap.new(level)
	var none: Array[Vector2i] = []
	var closed: Array[Vector2i] = [level.hint_cell]
	var open_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(none))
	var gated_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(closed))
	assert_eq(Rules.crossings(level, open_route), PackedStringArray(["over"]), "%s: with no gate the walkers cross the bridge once" % id)
	assert_eq(Rules.crossings(level, gated_route), PackedStringArray(["over", "under"]), "%s: the highlighted socket sends them over the bridge and back under it" % id)


## RULES 3.8: slides are straight runs of 2 or more tiles with every arrow along the run, each arrow points at
## road, and with no gates no slide is a dead end.
func test_slides_follow_rules_3_8() -> void:
	var with_slides: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if not Rules.slide_tiles(level).is_empty():
			with_slides += 1
		var found: PackedStringArray = Rules.slide_problems(level)
		assert_eq(found, PackedStringArray(), "%s: %s" % [id, "; ".join(found)])
	assert_true(with_slides >= 6, "the region 7 levels have slides, so the rules are exercised")


## RULES 3.8, as for bridges (3.7): every slide tile lies on the shortest route of some placement of the
## level's gates, so it always matters.
func test_every_slide_lies_on_some_route() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var off: Array[Vector2i] = Rules.slides_off_every_route(level, level.gates)
		assert_true(off.is_empty(), "%s: the slides %s lie on no route of any gate placement" % [id, off])


## The slide lesson (RULES 12.3 and 12.4, 7-1: "A gate can send walkers around a loop."): on the level that
## brings slides, with no gate the walkers take no slide, and a gate on the highlighted socket alone sends them
## down two runs of slides or more, the long way round.
func test_the_first_slide_level_highlights_the_loop() -> void:
	var id: String = NEW_FEATURES["slide"]
	var level: LevelData = _level(id)
	assert_not_null(level, "%s loads" % id)
	if level == null:
		return
	assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SOCKET, "%s highlights a socket" % id)
	var map: RoadMap = RoadMap.new(level)
	var none: Array[Vector2i] = []
	var closed: Array[Vector2i] = [level.hint_cell]
	assert_false(map.seals(closed), "%s: the highlighted socket seals nothing" % id)
	var open_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(none))
	var gated_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(closed))
	assert_eq(Rules.slides_walked(level, open_route), 0, "%s: with no gate the walkers take no slide" % id)
	var runs: int = 0
	for run: Array in Rules.slide_runs(level):
		for cell: Vector2i in run:
			if gated_route.has(cell):
				runs += 1
				break
	assert_true(runs >= 2, "%s: the highlighted socket sends the walkers down %d slide runs" % [id, runs])
	assert_true(gated_route.size() > open_route.size(), "%s: the loop is the long way round" % id)


## RULES 12.4, 7-2: "A spot at the end of a long straight road." The highlighted spot of the Snow Fort level
## lines up with the open route: the tiles in one straight line from it, out to a tier 1 Snow Fort's reach, are
## all on an entrance's route with no gates, so its first snowball rolls down the road.
const LINE_HIGHLIGHT: Dictionary = {"r7_l2": &"snow_fort"}


func test_the_snow_fort_highlight_looks_down_a_straight_road() -> void:
	for id: String in LINE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var type: TowerType = catalog.tower(LINE_HIGHLIGHT[id])
		assert_true(type != null and level.towers.has(StringName(LINE_HIGHLIGHT[id])), "%s offers the %s" % [id, LINE_HIGHLIGHT[id]])
		if type == null:
			continue
		var tiles: int = type.stats(1, -1).reach / 100
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var dist: PackedInt32Array = map.distances(none)
		var walked: Array[Vector2i] = []
		for entrance: Vector2i in level.entrances:
			walked.append_array(map.route(entrance, dist))
		var lined: bool = false
		for way: Vector2i in Rules.SIDES:
			var all_on: bool = true
			for step: int in range(1, tiles + 1):
				if not walked.has(level.hint_cell + way * step):
					all_on = false
			if all_on:
				lined = true
		assert_true(lined, "%s: the highlighted spot %s looks %d tiles straight down the open route" % [id, level.hint_cell, tiles])


## RULES 12.4: the highlighted spot of the Yawner level is set back, more than a Yawner's yawn reach from
## every road tile, so a tower there stays awake (SET_BACK_HIGHLIGHT).
func test_the_set_back_highlight_is_out_of_yawn_reach() -> void:
	for id: String in SET_BACK_HIGHLIGHT:
		var level: LevelData = _level(id)
		var yawner: EnemyType = catalog.enemy(SET_BACK_HIGHLIGHT[id])
		assert_true(level != null and yawner != null and yawner.yawn_reach > 0, "%s and the %s load" % [id, SET_BACK_HIGHLIGHT[id]])
		if level == null or yawner == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		for r: int in level.rows:
			for c: int in Sim.MAP_COLUMNS:
				var cell: Vector2i = Vector2i(c, r)
				if not level.is_road(cell):
					continue
				var dx: int = (c - level.hint_cell.x) * 100
				var dy: int = (r - level.hint_cell.y) * 100
				assert_true(dx * dx + dy * dy > yawner.yawn_reach * yawner.yawn_reach, "%s: road %s is within a yawn of the highlighted spot" % [id, cell])


## RULES 12.4, 7-3 and 7-6: "A spot near the entrance." The highlighted spot is within a tier 1 Sling Post's
## reach of an entrance, where Snowrollers and Snowsnore are still small. EXPANSION2 8.4, 10-3: where Lobbers can be
## popped before they throw at much. 12-4: where the Drumkin can be popped before its crowd speeds up.
const NEAR_ENTRANCE_HIGHLIGHT: Array[String] = ["r7_l3", "r7_l6", "r10_l3", "r12_l4"]


func test_the_near_entrance_highlights_are_near_an_entrance() -> void:
	var reach: int = catalog.tower(&"sling_post").stats(1, -1).reach
	for id: String in NEAR_ENTRANCE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var near: bool = false
		for entrance: Vector2i in level.entrances:
			var dx: int = (entrance.x - level.hint_cell.x) * 100
			var dy: int = (entrance.y - level.hint_cell.y) * 100
			if dx * dx + dy * dy <= reach * reach:
				near = true
		assert_true(near, "%s: the highlighted spot %s is within %d hundredths of a tile of an entrance" % [id, level.hint_cell, reach])


## RULES 12.4, 7-3: "Use no gates." asks the player to win on the short road. With no gates every entrance's
## route is as short as any gate placement makes it, and some placement makes a route longer.
const SHORT_OPEN_ROAD: Array[String] = ["r7_l3"]


func test_the_open_road_is_the_short_one() -> void:
	for id: String in SHORT_OPEN_ROAD:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var open_dist: PackedInt32Array = map.distances(none)
		var longer: bool = false
		var sets: Array[Array] = []
		Rules.gate_sets(level.sockets, level.gates, 0, [], sets)
		for placed: Array in sets:
			var closed: Array[Vector2i] = []
			closed.assign(placed)
			if map.seals(closed):
				continue
			var dist: PackedInt32Array = map.distances(closed)
			for entrance: Vector2i in level.entrances:
				var open_steps: int = map.route(entrance, open_dist).size()
				var steps: int = map.route(entrance, dist).size()
				assert_true(steps >= open_steps, "%s: gates %s make the road from %s shorter" % [id, placed, entrance])
				if steps > open_steps:
					longer = true
		assert_true(longer, "%s: some gate placement makes a road longer" % id)


## RULES 3.9: stumps come in pairs, one letter each, at most 2 pairs a map, and twins are never next to each other.
func test_stumps_follow_rules_3_9() -> void:
	var with_stumps: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if not Rules.stump_tiles(level).is_empty():
			with_stumps += 1
		var found: PackedStringArray = Rules.stump_problems(level)
		assert_eq(found, PackedStringArray(), "%s: %s" % [id, "; ".join(found)])
	assert_true(with_stumps >= 6, "the region 8 levels have stumps, so the rules are exercised")


## RULES 3.9 level guide: each pair of stumps lies on the shortest route of some placement of the level's gates: some
## entrance's route takes its twin step, so it always matters.
func test_every_stump_pair_lies_on_some_route() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var off: Array[Vector2i] = Rules.stump_pairs_off_every_route(level, level.gates)
		assert_true(off.is_empty(), "%s: the stump pairs at %s lie on no route of any gate placement" % [id, off])


## The stump lesson (RULES 12.3 and 12.4, 8-1: "Twin stumps join far roads. Close the way in."): on the level that
## brings stumps, with no gate the walkers take a twin step, and a gate on the highlighted socket alone closes the way
## in, so they walk the long way, in reach the whole time.
func test_the_first_stump_level_highlights_the_way_in() -> void:
	var id: String = NEW_FEATURES["stump"]
	var level: LevelData = _level(id)
	assert_not_null(level, "%s loads" % id)
	if level == null:
		return
	assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SOCKET, "%s highlights a socket" % id)
	var map: RoadMap = RoadMap.new(level)
	var none: Array[Vector2i] = []
	var closed: Array[Vector2i] = [level.hint_cell]
	assert_false(map.seals(closed), "%s: the highlighted socket seals nothing" % id)
	var open_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(none))
	var gated_route: Array[Vector2i] = map.route(level.entrances[0], map.distances(closed))
	assert_true(Rules.twin_steps(open_route) >= 1, "%s: with no gate the walkers take a twin step" % id)
	assert_eq(Rules.twin_steps(gated_route), 0, "%s: the highlighted socket closes the way into the stumps" % id)
	assert_true(gated_route.size() > open_route.size(), "%s: the way round is the long way" % id)


## RULES 12.4, 8-2 and 8-6: "A spot under the flight line". The highlighted spot's center lies within half a tile of the
## straight line from some entrance to the base, where flyers pass. On 8-2 it sits beside other build spots, where the
## ground towers go; on 8-6 it sits beside the boss's route with no gates, from entrance A (FLIGHT_HIGHLIGHT).
const FLIGHT_HIGHLIGHT: Dictionary = {"r8_l2": "spots", "r8_l6": "route"}
const FLIGHT_NEAR: float = 0.5


func test_the_flight_line_highlights_sit_under_a_flight_line() -> void:
	for id: String in FLIGHT_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var near: float = 1000.0
		for entrance: Vector2i in level.entrances:
			near = minf(near, _distance_to_line(Vector2(cell), Vector2(entrance), Vector2(level.base)))
		assert_true(near <= FLIGHT_NEAR, "%s: the highlighted spot %s is %.2f tiles from every flight line" % [id, cell, near])
		var beside: bool = false
		if FLIGHT_HIGHLIGHT[id] == "spots":
			for other: Vector2i in level.spots:
				if other != cell and absi(other.x - cell.x) <= 1 and absi(other.y - cell.y) <= 1:
					beside = true
		else:
			var map: RoadMap = RoadMap.new(level)
			var none: Array[Vector2i] = []
			for step: Vector2i in map.route(level.entrances[0], map.distances(none)):
				if absi(step.x - cell.x) <= 1 and absi(step.y - cell.y) <= 1:
					beside = true
		assert_true(beside, "%s: the highlighted spot %s sits beside the %s" % [id, cell, FLIGHT_HIGHLIGHT[id]])


## The distance in tiles from `point` to the segment from `from` to `to`.
static func _distance_to_line(point: Vector2, from: Vector2, to: Vector2) -> float:
	var along: Vector2 = to - from
	var t: float = clampf((point - from).dot(along) / along.length_squared(), 0.0, 1.0)
	return point.distance_to(from + along * t)


## EXPANSION2 8.3 and RULES 5.16: from region 9 on, each level has its planned rows, build spots and top tier.
## Every other level keeps the top tier of 3, so regions 1 to 8 play exactly as before (docs/ARCHITECTURE.md 15.2).
func test_rows_spots_and_top_tier_follow_expansion2_8_3() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if not A13_PLAN.has(id):
			assert_eq(level.top_tier, LevelData.TOP_TIER_MIN, "%s keeps the top tier of 3" % id)
			assert_true(_region_number(id) < SECOND_EXPANSION_REGION, "%s has a row in A13_PLAN" % id)
			continue
		var plan: Dictionary = A13_PLAN[id]
		assert_eq(level.rows, int(plan["rows"]), "%s rows" % id)
		assert_eq(level.spots.size(), int(plan["spots"]), "%s build spots" % id)
		assert_eq(level.top_tier, int(plan["top_tier"]), "%s top tier" % id)


## Every tower a level offers climbs to the level's top tier (docs/ARCHITECTURE.md 15.2, 15.17).
func test_every_offered_tower_has_the_levels_tiers() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		for tower: StringName in level.towers:
			var type: TowerType = catalog.tower(tower)
			assert_true(type != null and type.top_tier() >= level.top_tier, "%s: %s climbs to tier %d" % [id, tower, level.top_tier])


## docs/ARCHITECTURE.md 15.5: a level has tower damage exactly when some creature its waves bring hurts towers,
## counting what it splits into, summons or releases. Regions 1 to 8 never have it (Bart, 2026-12-02).
func test_tower_damage_exactly_when_a_creature_hurts_towers() -> void:
	var with_damage: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		var hurts: bool = false
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				if catalog.hurts_towers(group.enemy):
					hurts = true
		assert_eq(level.tower_damage, hurts, "%s: tower damage is on exactly when a creature hurts towers" % id)
		if level.tower_damage:
			with_damage += 1
			assert_true(_region_number(id) >= SECOND_EXPANSION_REGION, "%s: no tower damage before region 9" % id)
			for tower: StringName in level.towers:
				var type: TowerType = catalog.tower(tower)
				assert_true(type != null and type.stats(1, -1).health > 0, "%s: %s has health" % [id, tower])
	assert_true(with_damage >= 1, "some level has tower damage, so the rule is exercised")


## EXPANSION2 8.2, the towers a level of regions 9 to 16 offers: at most 12; the Tinker's Shed and the Gingerbread House
## only where creatures hurt towers; the Gatehouse only where gate breakers come; and on a level whose waves bring
## flyers, at least three attacking towers that hit them. (Rule 6, two attacking kinds left by star 3, is checked above.)
const MOST_TOWERS: int = 12
const DAMAGE_ONLY_TOWERS: Array[StringName] = [&"tinkers_shed", &"gingerbread_house"]
const FLYER_ANSWERS: int = 3


func test_tower_lists_follow_expansion2_8_2() -> void:
	var checked: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or _region_number(id) < SECOND_EXPANSION_REGION:
			continue
		checked += 1
		assert_true(level.towers.size() <= MOST_TOWERS, "%s offers %d towers, at most %d" % [id, level.towers.size(), MOST_TOWERS])
		for tower: StringName in DAMAGE_ONLY_TOWERS:
			if level.towers.has(tower):
				assert_true(level.tower_damage, "%s offers %s only with tower damage" % [id, tower])
		var breakers: bool = false
		var flyers: bool = false
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy == null:
					continue
				breakers = breakers or enemy.break_ms > 0
				flyers = flyers or _brings_flyers(enemy)
		if level.towers.has(&"gatehouse"):
			assert_true(breakers, "%s offers the Gatehouse only where gate breakers come" % id)
		if flyers:
			var answers: int = 0
			for tower: StringName in level.towers:
				var type: TowerType = catalog.tower(tower)
				if type != null and type.kind == &"attack" and type.stats(1, -1).hits_air:
					answers += 1
			assert_true(answers >= FLYER_ANSWERS, "%s brings flyers and offers %d towers that hit them" % [id, answers])
	assert_true(checked >= 1, "some level is in region 9 or later, so the rules are exercised")


## A flyer, or a creature that splits into, summons or releases one.
func _brings_flyers(enemy: EnemyType) -> bool:
	if enemy.flying:
		return true
	for other: Variant in [enemy.split_into, enemy.summon.get("enemy", &""), enemy.release.get("enemy", &"")]:
		var type: EnemyType = catalog.enemy(StringName(str(other)))
		if type != null and type.flying:
			return true
	return false


## RULES 12.5 and EXPANSION2 8.3: on a level with tower damage, a creature that hurts towers comes in at least one wave
## of every four waves in a row, so repairs stay part of the level.
const HURT_EVERY: int = 4


func test_a_creature_that_hurts_towers_comes_every_four_waves() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or not level.tower_damage:
			continue
		var hurting: Array[bool] = []
		for wave: WaveData in level.waves:
			var hurts: bool = false
			for group: WaveGroup in wave.groups:
				if catalog.hurts_towers(group.enemy):
					hurts = true
			hurting.append(hurts)
		for start: int in range(0, maxi(1, hurting.size() - HURT_EVERY + 1)):
			var any: bool = false
			for i: int in range(start, mini(start + HURT_EVERY, hurting.size())):
				if hurting[i]:
					any = true
			assert_true(any, "%s: waves %d to %d bring no creature that hurts towers" % [id, start + 1, mini(start + HURT_EVERY, hurting.size())])


## RULES 12.5 and EXPANSION2 12.3: on a map with tower damage, build spots stand right beside the road (within 1.5 tiles
## of a road tile), one tile back (up to 2.5) and two tiles back (further), so the reach of each attacker decides which
## spots are safe.
const BESIDE_REACH: int = 150
const ONE_BACK_REACH: int = 250


func test_damage_maps_have_spots_at_every_distance_from_the_road() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or not level.tower_damage:
			continue
		var counts: Array[int] = [0, 0, 0]
		for spot: Vector2i in level.spots:
			var near: int = _nearest_road(level, spot)
			if near <= BESIDE_REACH * BESIDE_REACH:
				counts[0] += 1
			elif near <= ONE_BACK_REACH * ONE_BACK_REACH:
				counts[1] += 1
			else:
				counts[2] += 1
		assert_true(counts[0] >= 1 and counts[1] >= 1 and counts[2] >= 1, "%s: spots beside, one back and two back from the road: %s" % [id, counts])


## The squared distance, in hundredths of a tile, from a cell's center to the nearest road tile's center.
func _nearest_road(level: LevelData, cell: Vector2i) -> int:
	var best: int = 1 << 30
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			if level.is_road(Vector2i(c, r)):
				var dx: int = (c - cell.x) * 100
				var dy: int = (r - cell.y) * 100
				best = mini(best, dx * dx + dy * dy)
	return best


## EXPANSION2 8.4, 9-4 and 9-6: "A spot two tiles from the road." The highlighted spot is exactly two tiles from the
## nearest road tile, so it is out of reach of the creature's attack from every road tile: the Gnawler's bite on 9-4,
## Rumblefoot's stomp on 9-6.
const OUT_OF_REACH_HIGHLIGHT: Dictionary = {"r9_l4": &"gnawler", "r9_l6": &"rumblefoot"}


func test_the_two_tiles_back_highlights_are_out_of_attack_reach() -> void:
	for id: String in OUT_OF_REACH_HIGHLIGHT:
		var level: LevelData = _level(id)
		var enemy: EnemyType = catalog.enemy(OUT_OF_REACH_HIGHLIGHT[id])
		assert_true(level != null and enemy != null and not enemy.tower_attack.is_empty(), "%s and the %s load" % [id, OUT_OF_REACH_HIGHLIGHT[id]])
		if level == null or enemy == null or enemy.tower_attack.is_empty():
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var reach: int = int(enemy.tower_attack["reach"])
		var near: int = _nearest_road(level, level.hint_cell)
		assert_eq(near, 200 * 200, "%s: the highlighted spot %s is two tiles from the road" % [id, level.hint_cell])
		assert_true(near > reach * reach, "%s: the highlighted spot %s is out of the %s's reach" % [id, level.hint_cell, OUT_OF_REACH_HIGHLIGHT[id]])


## EXPANSION2 8.4, 9-5: "A spot beside the two spots nearest the road." A tier 1 Tinker's Shed on the highlighted spot
## reaches at least two spots right beside the road, and the spot itself is out of a Gnawler's bite.
const MEND_HIGHLIGHT: Array[String] = ["r9_l5"]


func test_the_mend_highlight_reaches_two_spots_beside_the_road() -> void:
	var shed: TowerType = catalog.tower(&"tinkers_shed")
	var gnawler: EnemyType = catalog.enemy(&"gnawler")
	assert_true(shed != null and gnawler != null, "the Tinker's Shed and the Gnawler load")
	if shed == null or gnawler == null:
		return
	var mend_reach: int = shed.stats(1, -1).reach
	var bite: int = int(gnawler.tower_attack.get("reach", 0))
	for id: String in MEND_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_true(level.towers.has(&"tinkers_shed"), "%s offers the Tinker's Shed" % id)
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		assert_true(_nearest_road(level, level.hint_cell) > bite * bite, "%s: the highlighted spot is out of a bite" % id)
		var mended: int = 0
		for spot: Vector2i in level.spots:
			var dx: int = (spot.x - level.hint_cell.x) * 100
			var dy: int = (spot.y - level.hint_cell.y) * 100
			if spot != level.hint_cell and dx * dx + dy * dy <= mend_reach * mend_reach and _nearest_road(level, spot) <= BESIDE_REACH * BESIDE_REACH:
				mended += 1
		assert_true(mended >= 2, "%s: a Tinker's Shed on %s reaches %d spots beside the road" % [id, level.hint_cell, mended])


## RULES 12.4 and EXPANSION2 8.4: from region 9 on, no two levels in a row share a star 3 kind, 8-6 and 9-1 included.
func test_star3_kinds_change_from_level_to_level_from_region_9() -> void:
	var checked: int = 0
	for i: int in range(1, order.size()):
		if _region_number(order[i]) < SECOND_EXPANSION_REGION:
			continue
		var before: LevelData = _level(order[i - 1])
		var level: LevelData = _level(order[i])
		if before == null or level == null:
			continue
		checked += 1
		assert_ne(level.star3.get("kind", &""), before.star3.get("kind", &""), "%s and %s share a star 3 kind" % [order[i - 1], order[i]])
	assert_true(checked >= 1, "some level is in region 9 or later, so the rule is exercised")


## RULES 13 and EXPANSION2 8.4: no level's Twist repeats its star 3: a tier cap, a tower ban or a gate count.
const TWIST_OF_STAR3: Dictionary = {&"tier_at_most": "tier_cap", &"tower_ban": "ban_tower", &"gates_at_most": "set_gates"}


func test_no_twist_repeats_its_star3_from_region_9() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or _region_number(id) < SECOND_EXPANSION_REGION:
			continue
		var kind: StringName = level.star3.get("kind", &"")
		for effect: Dictionary in level.twist_effects:
			if TWIST_OF_STAR3.get(kind, "") != effect["type"]:
				continue
			if kind == &"tower_ban":
				assert_ne(StringName(str(effect["tower"])), level.star3.get("tower", &""), "%s: the Twist bans the tower star 3 bans" % id)
			else:
				fail("%s: the Twist %s repeats star 3 %s" % [id, effect["type"], kind])


## EXPANSION2 8.4, 9-1: "The spot that sees the most road." No spot sees more road tiles within 2.5 tiles than the
## highlighted one (RULES 12.6 step 1).
const MOST_ROAD_HIGHLIGHT: Array[String] = ["r9_l1"]
const SEEN_REACH: int = 250


func test_the_most_road_highlight_sees_the_most_road() -> void:
	for id: String in MOST_ROAD_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var seen: int = _road_seen(level, level.hint_cell)
		for spot: Vector2i in level.spots:
			assert_true(_road_seen(level, spot) <= seen, "%s: %s sees more road than the highlighted %s" % [id, spot, level.hint_cell])


func _road_seen(level: LevelData, cell: Vector2i) -> int:
	var seen: int = 0
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var dx: int = (c - cell.x) * 100
			var dy: int = (r - cell.y) * 100
			if level.is_road(Vector2i(c, r)) and dx * dx + dy * dy <= SEEN_REACH * SEEN_REACH:
				seen += 1
	return seen


## EXPANSION2 4.4 and 12.3: hilltops come from region 10 on, 2 to 4 a map there, and keep MapShape's hard rules (at most 4,
## at most a quarter of the spots). Each one watches a fork, a join or a bend: a road cell with three or more road
## neighbors, or with two that turn a corner, lies within 2 tiles of it, so the best seat looks over a choice.
const HILLTOP_REGION: int = 10
const HILLTOPS_PER_MAP: Array[int] = [2, 4]
const HILLTOP_WATCH: int = 200


func test_hilltops_watch_a_fork_or_a_bend() -> void:
	var checked: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if _region_number(id) < HILLTOP_REGION:
			assert_eq(level.hilltops.size(), 0, "%s: no hilltops before region 10" % id)
			continue
		if _region_number(id) == HILLTOP_REGION:
			assert_true(level.hilltops.size() >= HILLTOPS_PER_MAP[0] and level.hilltops.size() <= HILLTOPS_PER_MAP[1], "%s has %d hilltops, region 10 asks 2 to 4" % [id, level.hilltops.size()])
		assert_eq(Rules.shape_lines(level, MapShape.HILLTOPS), PackedStringArray(), "%s keeps the hilltop rules" % id)
		checked += level.hilltops.size()
		var idle: Array[Vector2i] = Rules.hilltops_watching_nothing(level, HILLTOP_WATCH)
		assert_true(idle.is_empty(), "%s: the hilltops %s watch no fork, join or bend" % [id, idle])
	assert_true(checked >= 1, "some level has hilltops, so the rule is exercised")


## The road cells every entrance walks with no gate placed.
func _open_walk(level: LevelData) -> Array[Vector2i]:
	var map: RoadMap = RoadMap.new(level)
	var none: Array[Vector2i] = []
	var dist: PackedInt32Array = map.distances(none)
	var walked: Array[Vector2i] = []
	for entrance: Vector2i in level.entrances:
		walked.append_array(map.route(entrance, dist))
	return walked


## EXPANSION2 8.4, 10-1 and 10-6: "The hilltop that watches the fork." and "A hilltop beside its road." On 10-1 the
## highlighted cell is a hilltop beside a fork the walkers reach with no gate placed; on 10-6 it is a hilltop beside the
## boss's road from its entrance with no gate placed.
const HILLTOP_HIGHLIGHT: Dictionary = {"r10_l1": "fork", "r10_l6": "boss"}


func test_the_hilltop_highlights_watch_the_fork_or_the_boss_road() -> void:
	for id: String in HILLTOP_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_true(level.is_hilltop(cell), "%s highlights a hilltop" % id)
		var road: Array[Vector2i] = []
		if HILLTOP_HIGHLIGHT[id] == "fork":
			for step: Vector2i in _open_walk(level):
				var near: int = 0
				for side: Vector2i in Rules.SIDES:
					if level.is_road(step + side):
						near += 1
				if near >= 3:
					road.append(step)
		else:
			var last: WaveData = level.waves[level.waves.size() - 1]
			var boss: WaveGroup = last.groups[0]
			assert_true(catalog.enemy(boss.enemy) != null and catalog.enemy(boss.enemy).boss, "%s: the final wave leads with its boss" % id)
			var map: RoadMap = RoadMap.new(level)
			var none: Array[Vector2i] = []
			road = map.route(level.entrances[boss.entrance], map.distances(none))
		var beside: bool = false
		for step: Vector2i in road:
			if absi(step.x - cell.x) <= 1 and absi(step.y - cell.y) <= 1:
				beside = true
		assert_true(beside, "%s: the highlighted hilltop %s sits beside the %s" % [id, cell, HILLTOP_HIGHLIGHT[id]])


## EXPANSION2 8.4, 10-2: "A spot beside a long straight road." The highlighted spot is right beside a road cell the
## walkers take with no gate, on a straight run of at least LONG_STRAIGHT of those cells along the spot's side, so a
## Lighthouse there keeps its beam on one creature. 11-3 asks "a spot beside a long road" and 11-4 "a spot beside the
## longest stretch", so a Nettle Hut stings for long. 16-1 asks "a spot beside a long stretch", where a Rooster Coop's ring
## always holds a walker to send home.
const LONG_STRAIGHT_HIGHLIGHT: Array[String] = ["r10_l2", "r11_l3", "r11_l4", "r16_l1"]
const LONG_STRAIGHT: int = 6


func test_the_lighthouse_highlight_sits_beside_a_long_straight_road() -> void:
	for id: String in LONG_STRAIGHT_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var walked: Array[Vector2i] = _open_walk(level)
		var longest: int = 0
		for side: Vector2i in Rules.SIDES:
			var start: Vector2i = cell + side
			if not walked.has(start):
				continue
			var along: Vector2i = Vector2i(side.y, side.x)
			var run: int = 1
			for way: Vector2i in [along, -along]:
				var next: Vector2i = start + way
				while walked.has(next):
					run += 1
					next += way
			longest = maxi(longest, run)
		assert_true(longest >= LONG_STRAIGHT, "%s: the highlighted spot %s sits beside a straight run of %d road cells, at least %d" % [id, cell, longest, LONG_STRAIGHT])


## EXPANSION2 8.4, 10-4 and 10-5: "A spot beside the road, in front of the best spots." and "A spot right beside the road."
## 11-2 asks a spot beside the road for a Longbow, 11-6 one for a Woodpecker.
## The highlighted spot is right beside a road cell the walkers take with no gate. On 10-4 at least two other spots within
## 1.5 tiles of it stand further back from the road, so a Gingerbread House there shields them.
const BESIDE_HIGHLIGHT: Dictionary = {"r10_l4": 2, "r10_l5": 0, "r11_l2": 0, "r11_l6": 0}


func test_the_beside_highlights_sit_right_beside_the_road() -> void:
	for id: String in BESIDE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var walked: Array[Vector2i] = _open_walk(level)
		var beside: bool = false
		for side: Vector2i in Rules.SIDES:
			if walked.has(cell + side):
				beside = true
		assert_true(beside, "%s: the highlighted spot %s is right beside the open road" % [id, cell])
		var near: int = _nearest_road(level, cell)
		var behind: int = 0
		for spot: Vector2i in level.spots:
			if spot != cell and absi(spot.x - cell.x) <= 1 and absi(spot.y - cell.y) <= 1 and _nearest_road(level, spot) > near:
				behind += 1
		assert_true(behind >= int(BESIDE_HIGHLIGHT[id]), "%s: %d spots stand behind the highlighted spot %s" % [id, behind, cell])


## EXPANSION2 8.4, 11-1: "A spot where several towers aim." The highlighted spot sees open road that at least AIM_SPOTS
## other spots also see within AIM_REACH, so its pecks help many towers.
const AIM_HIGHLIGHT: Array[String] = ["r11_l1"]
const AIM_SPOTS: int = 4
const AIM_REACH: float = 2.5


func test_the_woodpecker_highlight_sees_road_that_many_spots_see() -> void:
	for id: String in AIM_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var most: int = 0
		for step: Vector2i in _open_walk(level):
			if Vector2(step - cell).length() > AIM_REACH:
				continue
			var others: int = 0
			for spot: Vector2i in level.spots:
				if spot != cell and Vector2(step - spot).length() <= AIM_REACH:
					others += 1
			most = maxi(most, others)
		assert_true(most >= AIM_SPOTS, "%s: the highlighted spot %s shares road with %d other spots, at least %d" % [id, cell, most, AIM_SPOTS])


## EXPANSION2 8.4, 11-4: "A spot beside the longest stretch." No straight run of open road on the map is longer than the
## one beside the highlighted spot.
const LONGEST_HIGHLIGHT: Array[String] = ["r11_l4"]


func _straight_beside(walked: Array[Vector2i], cell: Vector2i) -> int:
	var longest: int = 0
	for side: Vector2i in Rules.SIDES:
		var start: Vector2i = cell + side
		if not walked.has(start):
			continue
		var along: Vector2i = Vector2i(side.y, side.x)
		var run: int = 1
		for way: Vector2i in [along, -along]:
			var next: Vector2i = start + way
			while walked.has(next):
				run += 1
				next += way
		longest = maxi(longest, run)
	return longest


func test_the_longest_stretch_highlight_sits_beside_the_longest_straight() -> void:
	for id: String in LONGEST_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var walked: Array[Vector2i] = _open_walk(level)
		var mine: int = _straight_beside(walked, level.hint_cell)
		for spot: Vector2i in level.spots:
			assert_true(_straight_beside(walked, spot) <= mine, "%s: the spot %s sits beside a longer straight than the highlight's %d" % [id, spot, mine])


## EXPANSION2 8.4, 11-6: "A spot beside its road for a Woodpecker." The highlighted spot is right beside the boss's road
## from its entrance with no gate placed. 15-6: "A spot in front of its road", where a decoy draws Grabblepaws' grabs.
const BOSS_ROAD_HIGHLIGHT: Array[String] = ["r11_l6", "r15_l6"]


func test_the_boss_road_highlight_sits_beside_the_boss_road() -> void:
	for id: String in BOSS_ROAD_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var last: WaveData = level.waves[level.waves.size() - 1]
		var boss: WaveGroup = last.groups[0]
		assert_true(catalog.enemy(boss.enemy) != null and catalog.enemy(boss.enemy).boss, "%s: the final wave leads with its boss" % id)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var road: Array[Vector2i] = map.route(level.entrances[boss.entrance], map.distances(none))
		var beside: bool = false
		for side: Vector2i in Rules.SIDES:
			if road.has(level.hint_cell + side):
				beside = true
		assert_true(beside, "%s: the highlighted spot %s sits right beside the boss road" % [id, level.hint_cell])


## EXPANSION2 8.4: every hint is at most 80 characters, from region 9 on.
const HINT_MOST: int = 80


func test_hints_are_at_most_80_characters_from_region_9() -> void:
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or _region_number(id) < SECOND_EXPANSION_REGION:
			continue
		assert_true(level.hint_text.length() <= HINT_MOST, "%s: the hint has %d characters" % [id, level.hint_text.length()])


## EXPANSION2 8.4, 12-1: "A spot beside the killing ground." A tier 1 Wishing Well on the highlighted spot covers at
## least as many cells of the open road as a well on any other spot, so most pops happen in its ring.
const WELL_HIGHLIGHT: Array[String] = ["r12_l1"]


func test_the_well_highlight_covers_the_most_open_road() -> void:
	var reach: int = catalog.tower(&"wishing_well").stats(1, -1).reach
	for id: String in WELL_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var walked: Array[Vector2i] = _open_walk(level)
		var mine: int = _walked_within(walked, level.hint_cell, reach)
		for spot: Vector2i in level.spots:
			assert_true(_walked_within(walked, spot, reach) <= mine, "%s: a well on %s covers more open road than on the highlighted %s" % [id, spot, level.hint_cell])


## The distinct cells of `walked` within `reach` hundredths of a tile of `cell`.
func _walked_within(walked: Array[Vector2i], cell: Vector2i, reach: int) -> int:
	var seen: Dictionary = {}
	for step: Vector2i in walked:
		var dx: int = (step.x - cell.x) * 100
		var dy: int = (step.y - cell.y) * 100
		if dx * dx + dy * dy <= reach * reach:
			seen[step] = true
	return seen.size()


## EXPANSION2 8.4, 12-2: "A spot well back from the road." The highlighted spot is further from every road tile than a
## Popthorn's burst reaches, so a tower there is never scratched.
const BURST_BACK_HIGHLIGHT: Dictionary = {"r12_l2": &"popthorn"}


func test_the_well_back_highlight_is_out_of_burst_reach() -> void:
	for id: String in BURST_BACK_HIGHLIGHT:
		var level: LevelData = _level(id)
		var enemy: EnemyType = catalog.enemy(BURST_BACK_HIGHLIGHT[id])
		assert_true(level != null and enemy != null and not enemy.burst.is_empty(), "%s and the %s load" % [id, BURST_BACK_HIGHLIGHT[id]])
		if level == null or enemy == null or enemy.burst.is_empty():
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var reach: int = int(enemy.burst["reach"])
		assert_true(_nearest_road(level, level.hint_cell) > reach * reach, "%s: the highlighted spot %s is out of the %s's burst" % [id, level.hint_cell, BURST_BACK_HIGHLIGHT[id]])


## EXPANSION2 8.4, 12-3: "A spot whose ring covers a bend." A tier 1 Cuckoo Clock on the highlighted spot reaches a cell of
## the open road where the road turns a corner, so held walkers bunch up there.
const BEND_HIGHLIGHT: Array[String] = ["r12_l3"]


func test_the_clock_highlight_covers_a_bend() -> void:
	var reach: int = catalog.tower(&"cuckoo_clock").stats(1, -1).reach
	for id: String in BEND_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var covered: bool = false
		for step: Vector2i in _open_walk(level):
			var dx: int = (step.x - level.hint_cell.x) * 100
			var dy: int = (step.y - level.hint_cell.y) * 100
			if dx * dx + dy * dy > reach * reach:
				continue
			var across: bool = level.is_road(step + Vector2i.LEFT) or level.is_road(step + Vector2i.RIGHT)
			var along: bool = level.is_road(step + Vector2i.UP) or level.is_road(step + Vector2i.DOWN)
			if across and along:
				covered = true
		assert_true(covered, "%s: a Cuckoo Clock on %s reaches no bend of the open road" % [id, level.hint_cell])


## EXPANSION2 8.4, 12-5: "A spot near the base." The highlighted spot is within a tier 1 Sling Post's reach of the base,
## where the last Pickpockets can still be popped.
const NEAR_BASE_HIGHLIGHT: Array[String] = ["r12_l5"]


func test_the_near_base_highlight_is_near_the_base() -> void:
	var reach: int = catalog.tower(&"sling_post").stats(1, -1).reach
	for id: String in NEAR_BASE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var dx: int = (level.base.x - level.hint_cell.x) * 100
		var dy: int = (level.base.y - level.hint_cell.y) * 100
		assert_true(dx * dx + dy * dy <= reach * reach, "%s: the highlighted spot %s is within %d hundredths of a tile of the base" % [id, level.hint_cell, reach])


## EXPANSION2 8.4, 12-6: "A spot two tiles from its road." The highlighted spot is exactly two tiles from the nearest road
## tile, and that distance is reached on the boss's road from its entrance with no gate placed. Two tiles is the edge of
## Boomtum's burst, which reaches only a tower it pops right beside. 16-6 asks the same: two tiles is the edge of Old
## Midnight's stomp, so a tower there is stomped only as the boss passes right beside it.
const BOSS_TWO_TILES_HIGHLIGHT: Array[String] = ["r12_l6", "r16_l6"]


func test_the_boss_two_tiles_highlight_is_two_tiles_from_the_boss_road() -> void:
	for id: String in BOSS_TWO_TILES_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		assert_eq(_nearest_road(level, level.hint_cell), 200 * 200, "%s: the highlighted spot %s is two tiles from the road" % [id, level.hint_cell])
		var last: WaveData = level.waves[level.waves.size() - 1]
		var boss: WaveGroup = last.groups[0]
		assert_true(catalog.enemy(boss.enemy) != null and catalog.enemy(boss.enemy).boss, "%s: the final wave leads with its boss" % id)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var nearest: int = 1 << 30
		for step: Vector2i in map.route(level.entrances[boss.entrance], map.distances(none)):
			var dx: int = (step.x - level.hint_cell.x) * 100
			var dy: int = (step.y - level.hint_cell.y) * 100
			nearest = mini(nearest, dx * dx + dy * dy)
		assert_eq(nearest, 200 * 200, "%s: the boss road passes two tiles from the highlighted spot %s" % [id, level.hint_cell])


## EXPANSION2 8.4, 13-1: "The socket that sends walkers over the stones." A gate on the highlighted socket alone gives the
## entrance's walkers a route over more stepping stones than the open road crosses.
const STONES_SOCKET_HIGHLIGHT: Array[String] = ["r13_l1"]


func test_the_stones_highlight_sends_walkers_over_the_stones() -> void:
	for id: String in STONES_SOCKET_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SOCKET, "%s highlights a socket" % id)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var one: Array[Vector2i] = [level.hint_cell]
		assert_false(map.seals(one), "%s: a gate on the highlighted socket seals nothing" % id)
		var open: int = Rules.stones_walked(level, map, none).size()
		var gated: int = Rules.stones_walked(level, map, one).size()
		assert_true(gated > open, "%s: a gate on %s sends walkers over %d stones, the open road %d" % [id, level.hint_cell, gated, open])


## EXPANSION2 4.5 and 13-1's hint: on the stepping stone level the player picks. Some placement of its gates keeps the
## walkers off every stone and some sends them over two or more.
const STONES_CHOICE: Array[String] = ["r13_l1"]


func test_the_stones_level_lets_gates_choose_the_stones() -> void:
	for id: String in STONES_CHOICE:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var map: RoadMap = RoadMap.new(level)
		var sets: Array[Array] = []
		_gate_sets(level.sockets, level.gates, 0, [], sets)
		var fewest: int = 1 << 30
		var most: int = -1
		for placed: Array in sets:
			var closed: Array[Vector2i] = []
			closed.assign(placed)
			if map.seals(closed):
				continue
			var walked: int = Rules.stones_walked(level, map, closed).size()
			fewest = mini(fewest, walked)
			most = maxi(most, walked)
		assert_eq(fewest, 0, "%s: some placement keeps the walkers off the stones" % id)
		assert_true(most >= 2, "%s: some placement sends the walkers over the stones" % id)


## EXPANSION2 4.5: every stepping stone map keeps MapShape's stone rules (straight runs of 1 to 3 tiles, at most 8, never
## beside a tunnel, bridge, slide or stump tile), and every run lies on the route of some gate placement.
func test_stones_follow_expansion2_4_5() -> void:
	var with_stones: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or Rules.stone_tiles(level).is_empty():
			continue
		with_stones += 1
		assert_eq(Rules.shape_lines(level, MapShape.STONES), PackedStringArray(), "%s keeps the stone rules" % id)
		var off: Array[Vector2i] = Rules.stone_runs_off_every_route(level, level.gates)
		assert_true(off.is_empty(), "%s: the stone runs at %s lie on no route" % [id, off])
	assert_true(with_stones >= 6, "the region 13 levels have stepping stones, so the rules are exercised")


## EXPANSION2 8.4, 13-2: "A spot beside the socket the breakers reach first." The highlighted spot is right beside the
## first socket on the dashed line of the entrance the Gatecrashers come from, and a tier 1 Gatehouse there guards it.
const GATEHOUSE_HIGHLIGHT: Array[String] = ["r13_l2"]


func test_the_gatehouse_highlight_guards_the_breakers_first_socket() -> void:
	var reach: int = catalog.tower(&"gatehouse").stats(1, -1).reach
	for id: String in GATEHOUSE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var first: Vector2i = Vector2i(-1, -1)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var dist: PackedInt32Array = map.distances(none)
		var breaker: int = -1
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				if group.enemy == &"gatecrasher" and breaker < 0:
					breaker = group.entrance
		assert_true(breaker >= 0, "%s: Gatecrashers come" % id)
		if breaker < 0:
			continue
		for step: Vector2i in map.route(level.entrances[breaker], dist):
			if first.x < 0 and level.sockets.has(step):
				first = step
		assert_true(first.x >= 0, "%s: the Gatecrashers' dashed line crosses a socket" % id)
		var dx: int = (first.x - level.hint_cell.x) * 100
		var dy: int = (first.y - level.hint_cell.y) * 100
		assert_true(dx * dx + dy * dy <= 150 * 150, "%s: the highlighted spot %s is beside the first socket %s" % [id, level.hint_cell, first])
		assert_true(dx * dx + dy * dy <= reach * reach, "%s: a tier 1 Gatehouse on %s guards %s" % [id, level.hint_cell, first])


## EXPANSION2 8.4, 13-3: "A spot on the dashed route." The highlighted spot is right beside the open road of the entrance
## the first Stiltwalkers come from, the road they walk over closed gates. 15-4: "A spot beside the road for an aimed tower",
## beside the open road of the entrance the first Slippets come from.
const DASHED_HIGHLIGHT: Dictionary = {"r13_l3": &"stiltwalker", "r15_l4": &"slippet"}


func test_the_dashed_highlight_sits_beside_the_climbers_road() -> void:
	for id: String in DASHED_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var entrance: int = -1
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				if group.enemy == DASHED_HIGHLIGHT[id] and entrance < 0:
					entrance = group.entrance
		assert_true(entrance >= 0, "%s: the %s comes" % [id, DASHED_HIGHLIGHT[id]])
		if entrance < 0:
			continue
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var nearest: int = 1 << 30
		for step: Vector2i in map.route(level.entrances[entrance], map.distances(none)):
			var dx: int = (step.x - level.hint_cell.x) * 100
			var dy: int = (step.y - level.hint_cell.y) * 100
			nearest = mini(nearest, dx * dx + dy * dy)
		assert_true(nearest <= 150 * 150, "%s: the highlighted spot %s is beside the dashed road" % [id, level.hint_cell])


## EXPANSION2 8.4, 13-4: "A spot far from every road." The highlighted spot is farther from every road tile than any
## creature of the level can attack a tower from, so a Dovecote there is never bitten.
const FAR_HIGHLIGHT: Array[String] = ["r13_l4"]


func test_the_far_highlight_is_out_of_every_attack() -> void:
	for id: String in FAR_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var reach: int = _farthest_attack(level)
		assert_true(reach > 0, "%s: some creature attacks towers" % id)
		assert_true(_nearest_road(level, level.hint_cell) > reach * reach, "%s: the highlighted spot %s is out of every attack's reach (%d)" % [id, level.hint_cell, reach])


## The farthest any creature of the level attacks a tower from, in hundredths of a tile.
func _farthest_attack(level: LevelData) -> int:
	var out: int = 0
	for wave: WaveData in level.waves:
		for group: WaveGroup in wave.groups:
			var enemy: EnemyType = catalog.enemy(group.enemy)
			if enemy != null and not enemy.tower_attack.is_empty():
				out = maxi(out, int(enemy.tower_attack.get("reach", 0)))
	return out


## EXPANSION2 8.4, 13-6: "A spot beside the first gate on its route." The highlighted spot is right beside the first socket
## on the boss's road from its entrance with no gate placed, so a Gatehouse there makes Highstep stop and break.
const BOSS_GATE_HIGHLIGHT: Array[String] = ["r13_l6"]


func test_the_boss_gate_highlight_is_beside_the_first_socket_on_the_boss_road() -> void:
	for id: String in BOSS_GATE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var last: WaveData = level.waves[level.waves.size() - 1]
		var boss: WaveGroup = last.groups[0]
		assert_true(catalog.enemy(boss.enemy) != null and catalog.enemy(boss.enemy).boss, "%s: the final wave leads with its boss" % id)
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var first: Vector2i = Vector2i(-1, -1)
		for step: Vector2i in map.route(level.entrances[boss.entrance], map.distances(none)):
			if first.x < 0 and level.sockets.has(step):
				first = step
		assert_true(first.x >= 0, "%s: the boss road crosses a socket" % id)
		var dx: int = (first.x - level.hint_cell.x) * 100
		var dy: int = (first.y - level.hint_cell.y) * 100
		assert_true(dx * dx + dy * dy <= 150 * 150, "%s: the highlighted spot %s is beside the first socket %s on the boss road" % [id, level.hint_cell, first])


## EXPANSION2 8.4, 14-1, 14-2 and 14-6: the highlighted spot is a spot for a Weather Vane. A tier 1 vane there bends the flight
## line of the entrance named (6.11): on 14-1 an entrance's flyers, on 14-2 the entrance the first Droppers come from, on 14-6
## the boss's entrance. On 14-1 ("beside the flight line, near the anti-air spots") the spot stands at least VANE_OFF tiles off
## that straight line, so the bend moves the flock, with at least two build spots beside it for the towers that hit flyers. On
## 14-2 ("away from the costly spots") no other build spot stands beside it.
const VANE_HIGHLIGHT: Dictionary = {"r14_l1": "near", "r14_l2": "alone", "r14_l6": "boss"}
const VANE_OFF: float = 1.0
const VANE_NEIGHBORS: int = 2


func test_the_vane_highlights_bend_the_flight_line() -> void:
	for id: String in VANE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		# The entrances whose flyers the hint means: every entrance flyers come from on 14-1, the first Droppers' on 14-2 and
		# the boss's on 14-6.
		var kind: String = VANE_HIGHLIGHT[id]
		var named: Array[int] = []
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy == null or not enemy.flying or named.has(group.entrance):
					continue
				if kind == "near" or (kind == "alone" and group.enemy == &"dropper" and named.is_empty()) or (kind == "boss" and enemy.boss):
					named.append(group.entrance)
		assert_false(named.is_empty(), "%s: the flyers the hint names come" % id)
		var battle: Battle = Battle.create(level, catalog, false, [])
		assert_eq(battle.place_tower(cell, &"weather_vane"), Battle.DONE, "%s: a vane is built on %s" % [id, cell])
		var none: Array[Vector2i] = []
		var lines: Array[Dictionary] = battle.routes(none)
		var entrance: int = -1
		for i: int in named:
			if lines[i]["fly_via"] == cell and entrance < 0:
				entrance = i
		assert_true(entrance >= 0, "%s: a tier 1 vane on %s bends the flyers from entrance %s" % [id, cell, named])
		if entrance < 0:
			continue
		var near: int = 0
		for spot: Vector2i in level.spots:
			if spot != cell and absi(spot.x - cell.x) <= 1 and absi(spot.y - cell.y) <= 1:
				near += 1
		if kind == "near":
			var off: float = _distance_to_line(Vector2(cell), Vector2(level.entrances[entrance]), Vector2(level.base))
			assert_true(off >= VANE_OFF, "%s: the highlighted spot %s is %.2f tiles off the flight line" % [id, cell, off])
			assert_true(near >= VANE_NEIGHBORS, "%s: %d build spots stand beside the highlighted spot %s" % [id, near, cell])
		elif kind == "alone":
			assert_eq(near, 0, "%s: no build spot stands beside the highlighted spot %s" % [id, cell])


## EXPANSION2 8.4, 14-3: "A spot at the end of a long flight leg." The highlighted spot lies within half a tile of an entrance's
## straight flight line, at least KITE_LEG tiles from that entrance, so a Kite Post there sweeps down the line the flock flies.
const KITE_HIGHLIGHT: Array[String] = ["r14_l3"]
const KITE_LEG: float = 6.0


func test_the_kite_highlight_sits_at_the_end_of_a_long_flight_leg() -> void:
	for id: String in KITE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var found: bool = false
		for entrance: Vector2i in level.entrances:
			var off: float = _distance_to_line(Vector2(cell), Vector2(entrance), Vector2(level.base))
			if off <= FLIGHT_NEAR and Vector2(cell - entrance).length() >= KITE_LEG:
				found = true
		assert_true(found, "%s: the highlighted spot %s ends no straight flight leg of %.0f tiles" % [id, cell, KITE_LEG])


## EXPANSION2 8.4, 14-4: "A spot near the flyer entrance." The highlighted spot is within a tier 1 Sling Post's reach of the
## entrance the creature named first comes from, where Dartlings can be hit early.
const FLYER_ENTRANCE_HIGHLIGHT: Dictionary = {"r14_l4": &"dartling"}


func test_the_flyer_entrance_highlight_is_near_the_flyers_entrance() -> void:
	var reach: int = catalog.tower(&"sling_post").stats(1, -1).reach
	for id: String in FLYER_ENTRANCE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var entrance: int = -1
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				if group.enemy == FLYER_ENTRANCE_HIGHLIGHT[id] and entrance < 0:
					entrance = group.entrance
		assert_true(entrance >= 0, "%s: the %s comes" % [id, FLYER_ENTRANCE_HIGHLIGHT[id]])
		if entrance < 0:
			continue
		var dx: int = (level.entrances[entrance].x - level.hint_cell.x) * 100
		var dy: int = (level.entrances[entrance].y - level.hint_cell.y) * 100
		assert_true(dx * dx + dy * dy <= reach * reach, "%s: the highlighted spot %s is within %d hundredths of a tile of entrance %d" % [id, level.hint_cell, reach, entrance + 1])


## EXPANSION2 2.6 and 12.3, flight lines from region 14 on: every entrance that sends flyers has build spots under its straight
## flight line (within FLIGHT_NEAR tiles), and some build spot off every such line (more than FLIGHT_NEAR, within a tier 1 vane's
## reach) where a vane can bend it.
const FLIGHT_REGION: int = 14


func test_flight_lines_have_spots_under_them_and_spots_for_a_vane() -> void:
	var vane: int = catalog.tower(&"weather_vane").stats(1, -1).reach
	var checked: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null or _region_number(id) < FLIGHT_REGION:
			continue
		var flyers: Array[int] = []
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				var enemy: EnemyType = catalog.enemy(group.enemy)
				if enemy != null and enemy.flying and not flyers.has(group.entrance):
					flyers.append(group.entrance)
		for entrance: int in flyers:
			checked += 1
			var under: int = 0
			var beside: int = 0
			for spot: Vector2i in level.spots:
				var off: float = _distance_to_line(Vector2(spot), Vector2(level.entrances[entrance]), Vector2(level.base))
				if off <= FLIGHT_NEAR:
					under += 1
				elif off <= vane / 100.0:
					beside += 1
			assert_true(under >= 1, "%s: some build spot sits under the flight line from entrance %d" % [id, entrance + 1])
			assert_true(beside >= 1, "%s: some build spot beside the flight line from entrance %d can hold a vane" % [id, entrance + 1])
	assert_true(checked >= 1, "some level is in region 14 or later, so the rule is exercised")


## EXPANSION2 4.6: on a map with two feature kinds, tiles of different kinds are never next to each other, so each reads on
## its own. Checked on every level and every pair of kinds (MapShape checks only stones against the rest).
func test_feature_tiles_of_different_kinds_never_touch() -> void:
	var paired: int = 0
	for id: String in order:
		var level: LevelData = _level(id)
		if level == null:
			continue
		if Rules.feature_kinds(level.grid).size() >= 2:
			paired += 1
		for r: int in level.rows:
			for c: int in Sim.MAP_COLUMNS:
				var kind: String = Rules.FEATURE_KINDS.get(level.grid[r][c], "")
				if kind == "":
					continue
				for side: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
					var next: Vector2i = Vector2i(c, r) + side
					if next.x >= Sim.MAP_COLUMNS or next.y >= level.rows:
						continue
					var other: String = Rules.FEATURE_KINDS.get(level.grid[next.y][next.x], "")
					assert_true(other == "" or other == kind, "%s: a %s tile at %s touches a %s tile at %s" % [id, kind, Vector2i(c, r), other, next])
	assert_true(paired >= 4, "some levels pair two feature kinds, so the rule is exercised")


## EXPANSION2 8.4, 15-1: "A spot whose ring covers the road beside the best spots." A tier 1 Library on the highlighted spot
## hushes at least LIBRARY_ROAD cells of open road (outside tunnels) that each have at least two other build spots right
## beside them, so the biters there cannot reach the towers on those spots.
const LIBRARY_HIGHLIGHT: Array[String] = ["r15_l1"]
const LIBRARY_ROAD: int = 3


func test_the_library_highlight_hushes_the_road_beside_the_spots() -> void:
	var ring: int = catalog.tower(&"library").stats(1, -1).reach
	for id: String in LIBRARY_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var covered: Array[Vector2i] = []
		for step: Vector2i in _open_walk(level):
			if covered.has(step) or level.feature_at(step) == LevelData.Feature.TUNNEL:
				continue
			var dx: int = (step.x - cell.x) * 100
			var dy: int = (step.y - cell.y) * 100
			if dx * dx + dy * dy > ring * ring:
				continue
			var beside: int = 0
			for spot: Vector2i in level.spots:
				if spot != cell and Vector2(spot - step).length() <= BESIDE_REACH / 100.0:
					beside += 1
			if beside >= 2:
				covered.append(step)
		assert_true(covered.size() >= LIBRARY_ROAD, "%s: a Library on %s hushes %d road cells beside two spots or more, at least %d" % [id, cell, covered.size(), LIBRARY_ROAD])


## EXPANSION2 8.4, 15-2: "A spot in front of the best spot." The best spot sees the most road within SEEN_REACH (the first
## in spot order on a tie). The highlighted spot is another spot right beside it and no farther from the road, so a
## Gingerbread House there is in a Goldnose's reach whenever the tower on the best spot is.
const FRONT_HIGHLIGHT: Array[String] = ["r15_l2"]


func test_the_front_highlight_stands_before_the_best_spot() -> void:
	for id: String in FRONT_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var best: Vector2i = level.spots[0]
		for spot: Vector2i in level.spots:
			if _road_seen(level, spot) > _road_seen(level, best):
				best = spot
		assert_ne(cell, best, "%s: the highlighted spot is not the best spot itself" % id)
		assert_true(absi(best.x - cell.x) <= 1 and absi(best.y - cell.y) <= 1, "%s: the highlighted spot %s is beside the best spot %s" % [id, cell, best])
		assert_true(_nearest_road(level, cell) <= _nearest_road(level, best), "%s: the highlighted spot %s is no farther from the road than %s" % [id, cell, best])


## EXPANSION2 8.4, 15-3: "A spot inside a Bell's reach." Some other build spot holds a Bell whose tier 1 ring slows at least
## BELL_SHARED cells of open road that a tier 1 Fox Den on the highlighted spot also reaches, so the fox pounces on slowed
## walkers.
const BELL_HIGHLIGHT: Array[String] = ["r15_l3"]
const BELL_SHARED: int = 3


func test_the_fox_highlight_shares_road_with_a_bell() -> void:
	var bell: int = catalog.tower(&"lullaby_bell").stats(1, -1).reach
	var fox: int = catalog.tower(&"fox_den").stats(1, -1).reach
	for id: String in BELL_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		assert_true(level.towers.has(&"fox_den") and level.towers.has(&"lullaby_bell"), "%s offers the Fox Den and the Bell" % id)
		var walked: Array[Vector2i] = _open_walk(level)
		var most: int = 0
		for spot: Vector2i in level.spots:
			if spot == cell:
				continue
			var shared: Array[Vector2i] = []
			for step: Vector2i in walked:
				if shared.has(step) or level.feature_at(step) == LevelData.Feature.TUNNEL:
					continue
				var to_bell: Vector2i = (step - spot) * 100
				var to_fox: Vector2i = (step - cell) * 100
				if to_bell.length_squared() <= bell * bell and to_fox.length_squared() <= fox * fox:
					shared.append(step)
			most = maxi(most, shared.size())
		assert_true(most >= BELL_SHARED, "%s: a Fox Den on %s shares %d road cells with a Bell's ring, at least %d" % [id, cell, most, BELL_SHARED])


## EXPANSION2 8.4, 16-2: "A spot in the gap between two groups of spots." On the open route of the entrance the first Fluffles
## come from, at least GAP_ROAD road cells (outside tunnels) are within SEEN_REACH of the highlighted spot and of no other
## spot, so a tower there closes the gap where a Fluffle would fluff back up.
const GAP_HIGHLIGHT: Dictionary = {"r16_l2": &"fluffle"}
const GAP_ROAD: int = 2


func test_the_gap_highlight_covers_road_no_other_spot_sees() -> void:
	for id: String in GAP_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		var cell: Vector2i = level.hint_cell
		assert_eq(level.kind_at(cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var entrance: int = -1
		for wave: WaveData in level.waves:
			for group: WaveGroup in wave.groups:
				if entrance < 0 and group.enemy == GAP_HIGHLIGHT[id]:
					entrance = group.entrance
		assert_true(entrance >= 0, "%s: the %s comes" % [id, GAP_HIGHLIGHT[id]])
		if entrance < 0:
			continue
		var map: RoadMap = RoadMap.new(level)
		var none: Array[Vector2i] = []
		var only: Array[Vector2i] = []
		for step: Vector2i in map.route(level.entrances[entrance], map.distances(none)):
			if only.has(step) or level.feature_at(step) == LevelData.Feature.TUNNEL:
				continue
			var seen_by: Array[Vector2i] = []
			for spot: Vector2i in level.spots:
				var dx: int = (step.x - spot.x) * 100
				var dy: int = (step.y - spot.y) * 100
				if dx * dx + dy * dy <= SEEN_REACH * SEEN_REACH:
					seen_by.append(spot)
			if seen_by.size() == 1 and seen_by[0] == cell:
				only.append(step)
		assert_true(only.size() >= GAP_ROAD, "%s: the highlighted spot %s alone sees %d cells of the %s's road, at least %d" % [id, cell, only.size(), GAP_HIGHLIGHT[id], GAP_ROAD])


## EXPANSION2 8.4, 16-3: "A spot set back from the road." The highlighted spot is exactly two tiles from the nearest road
## tile, so no walker's bite reaches it, and a tier 1 Treehouse there still reaches the open route (checked above for every
## offered tower).
const SET_BACK_TREE_HIGHLIGHT: Array[String] = ["r16_l3"]


func test_the_treehouse_highlight_is_set_back_from_the_road() -> void:
	var gnawler: EnemyType = catalog.enemy(&"gnawler")
	assert_not_null(gnawler, "the Gnawler loads")
	if gnawler == null:
		return
	var bite: int = int(gnawler.tower_attack.get("reach", 0))
	for id: String in SET_BACK_TREE_HIGHLIGHT:
		var level: LevelData = _level(id)
		assert_not_null(level, "%s loads" % id)
		if level == null:
			continue
		assert_true(level.towers.has(&"treehouse"), "%s offers the Treehouse" % id)
		assert_eq(level.kind_at(level.hint_cell), LevelData.Kind.SPOT, "%s highlights a spot" % id)
		var near: int = _nearest_road(level, level.hint_cell)
		assert_eq(near, 200 * 200, "%s: the highlighted spot %s is two tiles from the road" % [id, level.hint_cell])
		assert_true(near > bite * bite, "%s: the highlighted spot %s is out of a bite" % [id, level.hint_cell])
