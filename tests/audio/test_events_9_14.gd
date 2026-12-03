# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The sim's event audit for regions 9 to 14 (architecture 15.18, 15.23). Every event
## kind the sim emits has a sound. Each new event, in the shape the sim gives it, maps
## to its cue. Cooldowns hold in a crowd. Sound off is silent. The events of regions 1
## to 8 map as they always did. A sturdy gate's break is the heavier crack.

const SIM_SOURCE: String = "res://src/sim/battle.gd"
const CELL: Vector2i = Vector2i(3, 4)
const POS: Vector2i = Vector2i(30000, 50000)

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


func _fresh() -> void:
	service.set_enabled(false)
	service.set_enabled(true)
	service._last_start.clear()


func _fired(tower: StringName, spec: int) -> Dictionary:
	var targets: Array[int] = [5, 6]
	var at: Array[Vector2i] = [POS, POS]
	return {"kind": &"fired", "cell": CELL, "tower": tower, "spec": spec, "targets": targets, "at": at}


func _ids() -> Array[int]:
	var ids: Array[int] = [3, 4]
	return ids


## Every new event of regions 9 to 14, in the shapes of architecture 15.23, with the
## sound it must make.
func _new_cases() -> Array:
	var cells: Array[Vector2i] = [CELL, Vector2i(1, 1)]
	return [
		# Region 9: a jump chain (one fired event), a mend, and the two bosses' blows.
		[_fired(&"firefly_jar", -1), &"shot_firefly_jar"],
		[_fired(&"firefly_jar", 0), &"shot_firefly_swarm"],
		[{"kind": &"mended", "cell": CELL, "cells": cells}, &"mended"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"gnawler", "damage": 5, "health": 45}, &"tower_bitten"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"rumblefoot", "damage": 20, "health": 30}, &"tower_stomped"],
		# Region 10: build up hits (the Lighthouse's beam), a decoy's hit, thorns.
		[_fired(&"lighthouse", -1), &"shot_lighthouse"],
		[_fired(&"lighthouse", 1), &"shot_sweeping_lamp"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"gingerbread_house", "id": 4, "enemy": &"lobber", "damage": 5, "health": 45}, &"tower_crumbled"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"lobber", "damage": 5, "health": 45}, &"tower_pebbled"],
		[{"kind": &"thorns", "id": 4, "enemy": &"bristleback", "pos": POS}, &"thorns"],
		# Cloaks have no event of their own: a cloaked creature walks, the attack is silent.
		# Region 11: pecks and stings are the Woodpecker Post's and Nettle Hut's shots.
		[_fired(&"woodpecker_post", -1), &"shot_woodpecker_post"],
		[_fired(&"woodpecker_post", 1), &"shot_twin_beaks"],
		[_fired(&"nettle_hut", -1), &"shot_nettle_hut"],
		[_fired(&"nettle_hut", 0), &"shot_great_nettle"],
		# Region 12.
		[{"kind": &"held", "cell": CELL, "ids": [3, 4]}, &"held"],
		[{"kind": &"burst", "id": 4, "enemy": &"popthorn", "pos": POS}, &"burst"],
		[{"kind": &"burst", "id": 4, "enemy": &"boomtum", "pos": POS}, &"burst_big"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"popthorn", "damage": 4, "health": 46}, &""],
		[{"kind": &"defeated", "id": 4, "enemy": &"pip", "pos": POS, "gold": 9, "extra": 3}, &"defeated_coins"],
		[{"kind": &"leaked", "id": 4, "enemy": &"pickpocket", "lives": 1, "gold": 12}, &"stolen"],
		[{"kind": &"spawned", "id": 4, "enemy": &"drumkin"}, &"spawned_drum"],
		# Region 13.
		[{"kind": &"climbed", "id": 4, "cell": CELL}, &"climbed"],
		[{"kind": &"break_started", "id": 4, "cell": CELL}, &"break_started"],
		[{"kind": &"gate_broken", "cell": CELL}, &"gate_broken"],
		[{"kind": &"gate_broken", "cell": CELL, "sturdy": true}, &"gate_broken_sturdy"],
		[_fired(&"dovecote", -1), &"shot_dovecote"],
		[_fired(&"dovecote", 1), &"shot_dove_flock"],
		# Region 14: a Kite Post's line is one fired event, the Weather Vane never fires,
		# a hush is a faint breath. Hovering has no event.
		[_fired(&"kite_post", -1), &"shot_kite_post"],
		[_fired(&"kite_post", 0), &"shot_box_kite"],
		[_fired(&"weather_vane", -1), &"fired"],
		[{"kind": &"hushed", "id": 4, "enemy": &"hushling", "pos": POS}, &"hushed"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"dropper", "damage": 6, "health": 44}, &"tower_dropped"],
		[{"kind": &"tower_hit", "cell": CELL, "tower": &"sling_post", "id": 4, "enemy": &"goldnose", "damage": 6, "health": 44}, &"tower_nipped"],
	]


## Events of regions 1 to 8, exactly as before.
func _old_cases() -> Array:
	var cells: Array[Vector2i] = [CELL]
	return [
		[{"kind": &"wave_started"}, &"wave_started"],
		[{"kind": &"spawned", "id": 1, "enemy": &"pip"}, &"spawned"],
		[{"kind": &"spawned", "id": 1}, &"spawned"],
		[_fired(&"sling_post", -1), &"fired"],
		[_fired(&"sling_post", 0), &"shot_quickshot"],
		[_fired(&"sling_post", 1), &"shot_stone_sling"],
		[_fired(&"pumpkin_catapult", 1), &"shot_jam_pot"],
		[_fired(&"pumpkin_catapult", 0), &"shot_prize_pumpkin"],
		[_fired(&"moth_lantern", 0), &"shot_beacon_lantern"],
		[_fired(&"unknown_tower", 1), &"fired"],
		[{"kind": &"popped", "id": 1}, &"popped"],
		[{"kind": &"defeated", "id": 1, "enemy": &"pip", "pos": POS, "gold": 4}, &"defeated"],
		[{"kind": &"defeated", "id": 1, "enemy": &"pip", "pos": POS, "gold": 4, "extra": 0}, &"defeated"],
		[{"kind": &"healed", "id": 1, "ids": _ids()}, &"healed"],
		[{"kind": &"leaked", "id": 1, "enemy": &"pip", "lives": 1}, &"leaked"],
		[{"kind": &"leaked", "id": 1, "enemy": &"pip", "lives": 1, "gold": 0}, &"leaked"],
		[{"kind": &"gate_broken", "cell": CELL}, &"gate_broken"],
		[{"kind": &"gate_broken", "cell": CELL, "sturdy": false}, &"gate_broken"],
		[{"kind": &"wave_cleared"}, &"wave_cleared"],
		[{"kind": &"build_started"}, &"build_started"],
		[{"kind": &"built", "cell": CELL}, &"built"],
		[{"kind": &"upgraded", "cell": CELL}, &"upgraded"],
		[{"kind": &"sold", "cell": CELL}, &"sold"],
		[{"kind": &"gate_placed", "cell": CELL}, &"gate_placed"],
		[{"kind": &"gate_removed", "cell": CELL}, &"gate_removed"],
		[{"kind": &"won"}, &"won"],
		[{"kind": &"lost"}, &"lost"],
		[{"kind": &"released", "id": 1}, &"released"],
		[{"kind": &"released", "id": 1, "source": &"hollow_log"}, &"released"],
		[{"kind": &"break_started", "id": 1, "cell": CELL}, &"break_started"],
		[{"kind": &"sped_up", "id": 1}, &"sped_up"],
		[{"kind": &"interest", "gold": 5}, &"interest"],
		[{"kind": &"napped", "id": 1}, &"napped"],
		[{"kind": &"woke", "id": 1}, &"woke"],
		[{"kind": &"burrowed", "id": 1, "enemy": &"mole"}, &"burrowed"],
		[{"kind": &"surfaced", "id": 1, "enemy": &"mole"}, &"surfaced"],
		[{"kind": &"blinked", "id": 1}, &"blinked"],
		[{"kind": &"yawned", "cells": cells}, &"yawned"],
		[{"kind": &"yawned", "cells": [] as Array[Vector2i]}, &""],
		[{"kind": &"tower_hit", "cell": CELL, "id": 1, "enemy": &"pip", "damage": 3, "health": 47}, &"tower_hit"],
		[{"kind": &"knocked_out", "cell": CELL, "tower": &"sling_post"}, &"knocked_out"],
		[{"kind": &"repaired", "cell": CELL, "tower": &"sling_post", "gold": 10}, &"repaired"],
		[{"kind": &"no_lives_lost"}, &""],
		[{"kind": &"never_heard_of_it"}, &""],
		[{}, &""],
	]


func test_every_event_kind_the_sim_emits_has_a_sound() -> void:
	var file: FileAccess = FileAccess.open(SIM_SOURCE, FileAccess.READ)
	assert_not_null(file, "cannot read the sim source")
	if file == null:
		return
	var text: String = file.get_as_text()
	file.close()
	var regex: RegEx = RegEx.new()
	assert_eq(regex.compile("\"kind\": &\"([a-z_]+)\""), OK)
	var kinds: Dictionary[String, bool] = {}
	for found: RegExMatch in regex.search_all(text):
		kinds[found.get_string(1)] = true
	assert_true(kinds.size() >= 35, "found only %d kinds" % kinds.size())
	for kind: String in kinds:
		assert_true(AudioService.EVENT_SOUNDS.has(StringName(kind)), "the sim emits %s, which has no sound" % kind)
		var sound: StringName = AudioService.EVENT_SOUNDS.get(StringName(kind), &"")
		assert_true(SoundBank.EFFECTS.has(sound), "%s: sound %s is not in the bank" % [kind, sound])


func test_each_new_event_maps_to_its_cue() -> void:
	for pair: Array in _new_cases():
		var event: Dictionary = pair[0]
		assert_eq(AudioService.sound_for(event), pair[1], "%s" % [event])


func test_events_of_regions_1_to_8_map_exactly_as_before() -> void:
	for pair: Array in _old_cases():
		var event: Dictionary = pair[0]
		assert_eq(AudioService.sound_for(event), pair[1], "%s" % [event])


func test_a_steal_is_not_a_lost_life_and_coins_are_not_a_defeat() -> void:
	var plain: StringName = AudioService.sound_for({"kind": &"leaked", "lives": 1, "gold": 0})
	var steal: StringName = AudioService.sound_for({"kind": &"leaked", "lives": 0, "gold": 7})
	assert_eq(plain, &"leaked")
	assert_ne(steal, plain)
	var burst: StringName = AudioService.sound_for({"kind": &"burst", "enemy": &"popthorn"})
	assert_ne(burst, &"defeated")
	assert_ne(burst, &"popped")
	assert_ne(AudioService.sound_for({"kind": &"defeated", "extra": 2}), &"defeated")


func test_each_new_event_plays_one_voice_and_a_crowd_stays_one() -> void:
	for pair: Array in _new_cases():
		var sound: StringName = pair[1]
		if sound == &"" or sound == &"fired":
			continue
		_fresh()
		var event: Dictionary = pair[0]
		var crowd: Array[Dictionary] = []
		for i: int in 40:
			crowd.append(event.duplicate())
		service.play_events(crowd)
		assert_eq(service.voice_count(sound), 1, "%s should be one voice for a crowd" % sound)
		assert_eq(service.voice_count(), 1, "%s made more than one voice" % sound)
		assert_true(AudioService.GAP_MS.has(sound), "%s has no gap" % sound)
		assert_true(AudioService.GAIN_DB.has(sound), "%s has no gain" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -6.0, "%s is too loud" % sound)


func test_a_mixed_crowd_of_new_events_never_passes_the_voice_caps() -> void:
	var crowd: Array[Dictionary] = []
	for round_index: int in 6:
		for pair: Array in _new_cases():
			var event: Dictionary = (pair[0] as Dictionary).duplicate()
			event["id"] = round_index
			crowd.append(event)
	for round_index: int in 5:
		service.play_events(crowd)
		assert_true(service.voice_count() <= AudioService.VOICES)
		for pair: Array in _new_cases():
			var sound: StringName = pair[1]
			if sound != &"":
				assert_true(service.voice_count(sound) <= AudioService.MAX_SAME, "%s" % sound)
		OS.delay_msec(70)


func test_no_new_event_makes_a_sound_when_sound_is_off() -> void:
	service.set_enabled(false)
	var all: Array[Dictionary] = []
	for pair: Array in _new_cases():
		all.append(pair[0])
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	for child: Node in service.get_children():
		if child is AudioStreamPlayer:
			assert_false((child as AudioStreamPlayer).playing)
	service.set_enabled(true)
	service.play_events(all)
	assert_true(service.voice_count() >= 8)
	# The Music setting leaves sound effects alone.
	_fresh()
	service.set_music_on(false)
	service.play_events([{"kind": &"held", "cell": CELL, "ids": _ids()}] as Array[Dictionary])
	assert_eq(service.voice_count(&"held"), 1)


func test_a_sturdy_break_is_heavier_than_a_plain_one() -> void:
	var plain: AudioStreamWAV = SoundBank.render_effect(&"gate_broken")
	var heavy: AudioStreamWAV = SoundBank.render_effect(&"gate_broken_sturdy")
	assert_not_null(heavy)
	assert_true(heavy.get_length() > plain.get_length(), "the sturdy break should ring longer")
	var peak: int = 0
	for i: int in heavy.data.size() / 2:
		peak = maxi(peak, absi(heavy.data.decode_s16(i * 2)))
	assert_true(peak > 1000, "silent")
	assert_true(peak <= 32767 * 9 / 10, "too hot")
	# A break always plays, never gives way, because it is a message.
	assert_false(AudioService.OTHER_COMMON.has(&"gate_broken_sturdy"))
	assert_false(AudioService.SHOT_IDS.has(&"gate_broken_sturdy"))


func test_the_sturdy_flag_is_read_strictly() -> void:
	for bad: Variant in [null, 1, "true", [true], 0]:
		assert_eq(AudioService.sound_for({"kind": &"gate_broken", "cell": CELL, "sturdy": bad}), &"gate_broken")
