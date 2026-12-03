# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## E14.0 and E15.0: the sounds of Breezy Downs and Blossomvale (architecture 15.23,
## 15.25). The shots of the Kite Post and Fox Den by path; the hits of a Dropper,
## Squallwing, a Goldnose and Grabblepaws; the hushed event: mapping, caps, the toggle
## and the mix. It also pins the exact event shapes of region 9 that the sim sends
## (`mended` with `cells`, the Firefly Jar's `fired` with `at`, `tower_hit` with `tower`).

const SHOTS: Dictionary[StringName, Array] = {
	&"kite_post": [&"shot_kite_post", &"shot_box_kite", &"shot_kite_train"],
	&"fox_den": [&"shot_fox_den", &"shot_silver_fox", &"shot_leaping_fox"],
}
## Towers of these regions that never fire.
const SILENT_TOWERS: Array[StringName] = [&"weather_vane", &"library"]
const HITS: Dictionary[StringName, StringName] = {
	&"dropper": &"tower_dropped",
	&"squallwing": &"tower_squalled",
	&"goldnose": &"tower_nipped",
	&"grabblepaws": &"tower_grabbed",
}
const NEW_SOUNDS: Array[StringName] = [
	&"shot_kite_post", &"shot_box_kite", &"shot_kite_train",
	&"shot_fox_den", &"shot_silver_fox", &"shot_leaping_fox",
	&"tower_dropped", &"tower_squalled", &"tower_nipped", &"tower_grabbed", &"hushed",
]
## The new sounds that repeat all wave and so give way to every other sound.
const FREQUENT: Array[StringName] = [&"tower_dropped", &"tower_nipped", &"hushed"]
## The new sounds that carry a message (a boss blow) and so always play.
const MESSAGES: Array[StringName] = [&"tower_squalled", &"tower_grabbed"]

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


func _shot(tower: StringName, spec: int, cell: Vector2i = Vector2i(1, 1)) -> Dictionary:
	var targets: Array[int] = [4]
	var at: Array[Vector2i] = [Vector2i(30000, 50000)]
	return {"kind": &"fired", "cell": cell, "tower": tower, "spec": spec, "targets": targets, "at": at}


func _hit(enemy: StringName, cell: Vector2i = Vector2i(2, 3), tower: StringName = &"sling_post") -> Dictionary:
	return {"kind": &"tower_hit", "cell": cell, "tower": tower, "id": 4, "enemy": enemy, "damage": 8, "health": 92}


func _hits(enemy: StringName, count: int, tower: StringName = &"sling_post") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_hit(enemy, Vector2i(i % 7, i / 7), tower))
	return out


func _hushed(id: int = 7) -> Dictionary:
	return {"kind": &"hushed", "id": id, "enemy": &"goldnose", "pos": Vector2i(30000, 50000)}


func _hushes(count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_hushed(i))
	return out


func _fill_with_frequent() -> void:
	var frequent: Array[StringName] = [&"defeated", &"spawned", &"popped", &"healed"]
	for i: int in AudioService.VOICES:
		service._voice_sound[i] = frequent[i % frequent.size()]
		service._voice_end[i] = Time.get_ticks_msec() + 5000


func _fresh() -> void:
	service.set_enabled(false)
	service.set_enabled(true)
	service._last_start.clear()


func _playing_players() -> int:
	var count: int = 0
	for child: Node in service.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


# Shots.

func test_each_attacker_picks_its_shot_by_path() -> void:
	for tower: StringName in SHOTS:
		var row: Array = SHOTS[tower]
		assert_eq(AudioService.SHOT_SOUNDS[tower], row, tower)
		assert_eq(AudioService.sound_for(_shot(tower, -1)), row[0], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 0)), row[1], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 1)), row[2], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 9)), row[0], tower)
		for sound: StringName in row:
			assert_not_null(service._bank.stream(sound), "%s has no stream" % sound)
			assert_true(AudioService.SHOT_IDS.has(sound), "%s is not capped as a shot" % sound)


func test_the_vane_and_the_library_have_no_shot_sound() -> void:
	for tower: StringName in SILENT_TOWERS:
		assert_false(AudioService.SHOT_SOUNDS.has(tower), "%s has a shot row" % tower)
		assert_eq(AudioService.sound_for(_shot(tower, -1)), &"fired")


func test_the_kite_line_and_the_fox_pounce_are_one_sound_each() -> void:
	# A Kite Post's line lists every flyer it hits, and carries `to`. Still one sound.
	var line: Dictionary = _shot(&"kite_post", 1)
	var targets: Array[int] = [1, 2, 3, 4, 5]
	var at: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4), Vector2i(5, 5)]
	line["targets"] = targets
	line["at"] = at
	line["to"] = Vector2i(90000, 90000)
	service.play_events([line] as Array[Dictionary])
	assert_eq(service.voice_count(&"shot_kite_train"), 1)
	assert_eq(service.voice_count(), 1)


func test_new_shots_are_soft_spaced_and_short() -> void:
	for tower: StringName in SHOTS:
		for sound: StringName in SHOTS[tower]:
			assert_true(float(AudioService.GAIN_DB[sound]) <= -13.0, "%s is too loud for a shot" % sound)
			assert_true(int(AudioService.GAP_MS[sound]) >= 80, "%s repeats too fast" % sound)
			assert_true(SoundBank.render_effect(sound).get_length() <= 0.45, "%s is too long for a shot" % sound)
	# The towers that shoot once a second are no louder than the plain pip.
	for sound: StringName in [&"shot_kite_train", &"shot_fox_den", &"shot_silver_fox", &"shot_leaping_fox"]:
		assert_true(float(AudioService.GAIN_DB[sound]) <= float(AudioService.GAIN_DB[&"fired"]) - 0.0, sound)


func test_a_busy_round_of_every_new_shot_stays_under_the_shot_cap() -> void:
	var all: Array[Dictionary] = []
	for tower: StringName in SHOTS:
		for spec: int in [-1, 0, 1]:
			for i: int in 3:
				all.append(_shot(tower, spec, Vector2i(i + spec + 1, 2)))
	var most: int = 0
	for round_index: int in 8:
		service.play_events(all)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME)
		most = maxi(most, shots)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(100)
	assert_eq(most, AudioService.MAX_SHOTS)


# Tower hits.

func test_a_hit_picks_its_sound_by_the_attacker() -> void:
	for enemy: StringName in HITS:
		assert_eq(AudioService.HIT_SOUNDS[enemy], HITS[enemy], enemy)
		assert_eq(AudioService.sound_for(_hit(enemy)), HITS[enemy], enemy)
		assert_eq(AudioService.sound_for(_hit(enemy, Vector2i(1, 1), &"")), HITS[enemy], enemy)
		assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": String(enemy)}), HITS[enemy], enemy)
		assert_not_null(service._bank.stream(HITS[enemy]), enemy)
	# Older attackers are unchanged.
	assert_eq(AudioService.sound_for(_hit(&"gnawler")), &"tower_bitten")
	assert_eq(AudioService.sound_for(_hit(&"rumblefoot")), &"tower_stomped")
	assert_eq(AudioService.sound_for(_hit(&"scamp")), &"tower_hit")


func test_hits_on_a_decoy_crunch_except_squallwing_whose_drop_covers_every_tower() -> void:
	for enemy: StringName in [&"dropper", &"goldnose", &"grabblepaws"]:
		assert_eq(AudioService.sound_for(_hit(enemy, Vector2i(1, 1), &"gingerbread_house")), &"tower_crumbled", enemy)
	assert_eq(AudioService.sound_for(_hit(&"squallwing", Vector2i(1, 1), &"gingerbread_house")), &"tower_squalled")
	assert_eq(AudioService.sound_for(_hit(&"rumblefoot", Vector2i(1, 1), &"gingerbread_house")), &"tower_stomped")
	# A drop on many towers, a decoy among them: one sound, however many hits.
	var drop: Array[Dictionary] = _hits(&"squallwing", 12)
	drop.append(_hit(&"squallwing", Vector2i(6, 6), &"gingerbread_house"))
	service.play_events(drop)
	assert_eq(service.voice_count(&"tower_squalled"), 1)
	assert_eq(service.voice_count(&"tower_crumbled"), 0)
	assert_eq(service.voice_count(), 1)


func test_a_dropper_and_a_goldnose_are_quiet_limited_and_give_way() -> void:
	for sound: StringName in [&"tower_dropped", &"tower_nipped"]:
		assert_true(AudioService.OTHER_COMMON.has(sound), sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -15.0, sound)
		assert_true(int(AudioService.GAP_MS[sound]) >= 130, sound)
		assert_true(AudioService.CELL_PITCHED.has(sound), sound)
	for enemy: StringName in [&"dropper", &"goldnose"]:
		_fresh()
		service.play_events(_hits(enemy, 40))
		assert_eq(service.voice_count(HITS[enemy]), 1, enemy)
		var gap: int = int(AudioService.GAP_MS[HITS[enemy]]) + 15
		for i: int in 8:
			service.play_events(_hits(enemy, 20))
			assert_true(service.voice_count(HITS[enemy]) <= AudioService.MAX_SAME)
			assert_true(service.voice_count() <= AudioService.VOICES)
			OS.delay_msec(gap)


func test_a_boss_blow_is_one_gentle_sound_that_always_plays() -> void:
	for enemy: StringName in [&"squallwing", &"grabblepaws"]:
		var sound: StringName = HITS[enemy]
		assert_false(AudioService.OTHER_COMMON.has(sound), sound)
		var gain: float = float(AudioService.GAIN_DB[sound])
		assert_true(gain >= -12.0 and gain <= -8.0, "%s gain is %f" % [sound, gain])
		assert_true(int(AudioService.GAP_MS[sound]) >= 500, sound)
		_fresh()
		service.play_events(_hits(enemy, 30))
		assert_eq(service.voice_count(sound), 1, enemy)
		assert_eq(service.voice_count(), 1, enemy)
		_fresh()
		_fill_with_frequent()
		service.play_events(_hits(enemy, 1))
		assert_eq(service.voice_count(sound), 1, "%s was swallowed" % sound)


func test_hit_pitch_varies_by_tower_cell() -> void:
	for sound: StringName in [&"tower_dropped", &"tower_nipped"]:
		var seen: Dictionary[float, bool] = {}
		for x: int in 6:
			seen[service._pitch_for(sound, {"cell": Vector2i(x, 1)})] = true
		assert_eq(seen.size(), AudioService.PUFF_PITCHES.size(), sound)
		assert_eq(service._pitch_for(sound, {}), 1.0, sound)
		assert_eq(service._pitch_for(sound, {"cell": "x"}), 1.0, sound)


# The hushed event.

func test_hushed_maps_to_a_faint_spaced_sound_that_gives_way() -> void:
	assert_eq(AudioService.EVENT_SOUNDS[&"hushed"], &"hushed")
	assert_eq(AudioService.sound_for(_hushed()), &"hushed")
	assert_eq(AudioService.sound_for({"kind": &"hushed"}), &"hushed")
	assert_false(AudioService.SHOT_IDS.has(&"hushed"))
	assert_true(AudioService.OTHER_COMMON.has(&"hushed"))
	# The quietest sounds of the game are the blink and the hush.
	assert_true(float(AudioService.GAIN_DB[&"hushed"]) <= -18.0)
	assert_true(int(AudioService.GAP_MS[&"hushed"]) >= 500)
	assert_true(SoundBank.render_effect(&"hushed").get_length() <= 0.4)


func test_hushed_is_one_sound_however_many_creatures_are_hushed() -> void:
	service.play_events(_hushes(40))
	assert_eq(service.voice_count(&"hushed"), 1)
	assert_eq(service.voice_count(), 1)
	var gap: int = int(AudioService.GAP_MS[&"hushed"]) + 15
	for i: int in 4:
		OS.delay_msec(gap)
		service.play_events(_hushes(20))
		assert_true(service.voice_count(&"hushed") <= AudioService.MAX_SAME)
	_fresh()
	_fill_with_frequent()
	service.play_events(_hushes(3))
	assert_eq(service.voice_count(&"hushed"), 0, "the shh did not give way")


func test_hushed_pitch_varies_by_creature_id() -> void:
	var seen: Dictionary[float, bool] = {}
	for id: int in 6:
		seen[service._pitch_for(&"hushed", {"id": id})] = true
	assert_eq(seen.size(), AudioService.PUFF_PITCHES.size())
	assert_eq(service._pitch_for(&"hushed", {"id": "x"}), 1.0)


func test_the_hush_is_a_breath_not_a_tone() -> void:
	# A whisper swells and fades: silent at both ends, no click, and it peaks in the
	# middle. The noise helper alone would start at full and pop.
	var wav: AudioStreamWAV = SoundBank.render_effect(&"hushed")
	var data: PackedByteArray = wav.data
	var count: int = data.size() / 2
	assert_true(absi(data.decode_s16(0)) < 800, "the shh starts with a click")
	assert_true(absi(data.decode_s16((count - 1) * 2)) < 800, "the shh ends with a click")
	var edge: int = 0
	var middle: int = 0
	for i: int in range(0, count / 10):
		edge = maxi(edge, absi(data.decode_s16(i * 2)))
	for i: int in range(count * 3 / 10, count * 5 / 10):
		middle = maxi(middle, absi(data.decode_s16(i * 2)))
	assert_true(middle > edge * 2, "the shh has no swell")


func test_breath_swells_and_is_seeded() -> void:
	var a: PackedFloat32Array = AudioSynth.buffer(0.2, AudioSynth.EFFECT_RATE)
	var b: PackedFloat32Array = AudioSynth.buffer(0.2, AudioSynth.EFFECT_RATE)
	AudioSynth.breath(a, AudioSynth.EFFECT_RATE, 0.0, 0.2, 0.5, 0.3, 5, 0.4)
	AudioSynth.breath(b, AudioSynth.EFFECT_RATE, 0.0, 0.2, 0.5, 0.3, 5, 0.4)
	assert_eq(a, b)
	assert_true(AudioSynth.peak_of(a) > 0.05)
	assert_true(AudioSynth.peak_of(a) <= 0.5)
	# A start beyond the buffer, or a zero length, adds nothing and does not crash.
	var c: PackedFloat32Array = AudioSynth.buffer(0.05, AudioSynth.EFFECT_RATE)
	AudioSynth.breath(c, AudioSynth.EFFECT_RATE, 0.5, 0.2, 0.5, 0.3, 5, 0.4)
	AudioSynth.breath(c, AudioSynth.EFFECT_RATE, 0.0, 0.0, 0.5, 0.3, 5, 0.4)
	assert_eq(AudioSynth.peak_of(c), 0.0)


# Region 9's events, in the exact shapes the sim sends (S16).

func test_region_9_events_in_the_sims_shapes() -> void:
	var cells: Array[Vector2i] = [Vector2i(1, 2), Vector2i(4, 4)]
	var mended: Dictionary = {"kind": &"mended", "cell": Vector2i(3, 3), "cells": cells}
	assert_eq(AudioService.sound_for(mended), &"mended")
	assert_eq(service._pitch_for(&"mended", mended), AudioService.PUFF_PITCHES[absi(3 * 5 + 3 * 7) % 3])
	# The Firefly Jar lists the target, then the jumps, in hit order, with `at`.
	var targets: Array[int] = [9, 4, 6]
	var at: Array[Vector2i] = [Vector2i(100, 100), Vector2i(300, 120), Vector2i(500, 140)]
	var jar: Dictionary = {"kind": &"fired", "cell": Vector2i(2, 2), "tower": &"firefly_jar", "spec": 0, "targets": targets, "at": at}
	assert_eq(AudioService.sound_for(jar), &"shot_firefly_swarm")
	service.play_events([jar] as Array[Dictionary])
	assert_eq(service.voice_count(&"shot_firefly_swarm"), 1)
	# A hit carries the tower hit: a plain tower keeps the attacker's sound.
	assert_eq(AudioService.sound_for(_hit(&"gnawler", Vector2i(1, 1), &"firefly_jar")), &"tower_bitten")
	assert_eq(AudioService.sound_for(_hit(&"gnawler", Vector2i(1, 1), &"gingerbread_house")), &"tower_crumbled")


# The mix.

func test_the_frequent_sounds_give_way_and_the_messages_do_not() -> void:
	for sound: StringName in FREQUENT:
		assert_true(AudioService.OTHER_COMMON.has(sound), "%s should give way" % sound)
	for sound: StringName in MESSAGES:
		assert_false(AudioService.OTHER_COMMON.has(sound), "%s carries a message and should play" % sound)
	_fresh()
	_fill_with_frequent()
	service.play_events([_hit(&"dropper"), _hit(&"goldnose"), _hushed()] as Array[Dictionary])
	for sound: StringName in FREQUENT:
		assert_eq(service.voice_count(sound), 0, "%s did not give way" % sound)
	service.play_events([_hit(&"squallwing"), _hit(&"grabblepaws")] as Array[Dictionary])
	for sound: StringName in MESSAGES:
		assert_eq(service.voice_count(sound), 1, "%s was swallowed" % sound)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_a_big_late_wave_with_every_new_sound_stays_inside_every_cap() -> void:
	var round_events: Array[Dictionary] = []
	# Regions 9 to 13's busiest sounds, so the new ones are tried among the old.
	for tower: StringName in [&"firefly_jar", &"lighthouse", &"woodpecker_post", &"nettle_hut", &"dovecote"]:
		for spec: int in [-1, 0, 1]:
			round_events.append(_shot(tower, spec, Vector2i(spec + 1, 3)))
	for tower: StringName in SHOTS:
		for spec: int in [-1, 0, 1]:
			for i: int in 2:
				round_events.append(_shot(tower, spec, Vector2i(spec + 1 + i, 3)))
	round_events.append_array(_hushes(10))
	for enemy: StringName in [&"dropper", &"squallwing", &"goldnose", &"grabblepaws", &"gnawler", &"rumblefoot", &"lobber", &"cragback"]:
		round_events.append_array(_hits(enemy, 8, &"gingerbread_house"))
		round_events.append_array(_hits(enemy, 8))
	for kind: StringName in [&"thorns", &"held", &"burst", &"climbed", &"mended"]:
		for i: int in 5:
			round_events.append({"kind": kind, "id": i, "cell": Vector2i(i, 1), "enemy": &"popthorn", "pos": Vector2i(1, 1)})
	round_events.append_array(_hits(&"dropper", 4))
	for round_index: int in 12:
		service.play_events(round_events)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		assert_true(service.voice_count() <= AudioService.VOICES, "%d voices" % service.voice_count())
		for sound: StringName in NEW_SOUNDS:
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME, sound)
		OS.delay_msec(70)


func test_the_toggle_silences_the_new_sounds() -> void:
	service.set_enabled(false)
	var all: Array[Dictionary] = [
		_shot(&"kite_post", -1), _shot(&"fox_den", 0), _shot(&"kite_post", 1), _shot(&"fox_den", 1),
		_hit(&"dropper"), _hit(&"squallwing"), _hit(&"goldnose"), _hit(&"grabblepaws"), _hushed(),
	]
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.play_events(all)
	assert_true(service.voice_count() >= 7)
	service.set_enabled(false)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	# The Music setting does not touch sound effects.
	service.set_enabled(true)
	service.set_music_on(false)
	service._last_start.clear()
	service.play_events([_hushed()] as Array[Dictionary])
	assert_eq(service.voice_count(&"hushed"), 1)


func test_malformed_new_events_never_crash() -> void:
	var hostile: Array[Dictionary] = [
		{"kind": &"hushed", "id": "x", "enemy": [], "pos": null}, {"kind": &"hushed", "id": 1.5},
		{"kind": &"tower_hit", "enemy": &"squallwing", "tower": 5, "cell": "x"},
		{"kind": &"tower_hit", "enemy": &"grabblepaws", "tower": null},
		{"kind": &"tower_hit", "enemy": {}, "tower": &"gingerbread_house"},
		{"kind": &"fired", "tower": &"fox_den", "spec": "x", "cell": null},
		{"kind": &"fired", "tower": &"kite_post", "spec": 99},
	]
	service.play_events(hostile)
	assert_true(service.voice_count() <= AudioService.VOICES)
	assert_eq(AudioService.sound_for({"kind": &"fired", "tower": &"fox_den", "spec": "x"}), &"shot_fox_den")


# The sounds themselves.

func test_every_new_sound_is_built_short_soft_and_not_silent() -> void:
	var seen: Dictionary[PackedByteArray, StringName] = {}
	for sound: StringName in NEW_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(sound), sound)
		assert_true(AudioService.GAIN_DB.has(sound), sound)
		assert_true(AudioService.GAP_MS.has(sound), sound)
		assert_not_null(service._bank.stream(sound), sound)
		var wav: AudioStreamWAV = SoundBank.render_effect(sound)
		assert_not_null(wav, sound)
		assert_true(wav.get_length() > 0.05, "%s is too short to hear" % sound)
		assert_true(wav.get_length() <= 0.6, "%s is too long" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -8.0, "%s is too loud" % sound)
		assert_false(seen.has(wav.data), "%s sounds the same as %s" % [sound, seen.get(wav.data, &"")])
		seen[wav.data] = sound
		var data: PackedByteArray = wav.data
		var peak: int = 0
		for i: int in range(0, data.size() - 1, 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		assert_true(peak < 32767, "%s clips" % sound)
		assert_true(peak > 2500, "%s is silent" % sound)


func test_the_event_table_only_names_built_sounds() -> void:
	for kind: StringName in AudioService.EVENT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.EVENT_SOUNDS[kind]), kind)
	for enemy: StringName in AudioService.HIT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.HIT_SOUNDS[enemy]), enemy)
	for tower: StringName in AudioService.SHOT_SOUNDS:
		for sound: StringName in AudioService.SHOT_SOUNDS[tower]:
			assert_true(SoundBank.EFFECTS.has(sound), sound)
	for sound: StringName in AudioService.AREA_HITS:
		assert_true(SoundBank.EFFECTS.has(sound), sound)
