# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## E9.0: the sounds of region 9, Copper Gorge (architecture 15.23, 15.25). The
## Firefly Jar's shots by path, the Tinker's Shed's mend, and the tower hits of
## the Gnawler (a nibble) and Rumblefoot (a stomp): mapping, caps, the toggle
## and the mix.

const JAR_SHOTS: Array[StringName] = [&"shot_firefly_jar", &"shot_firefly_swarm", &"shot_far_flicker"]
const NEW_SOUNDS: Array[StringName] = [
	&"shot_firefly_jar", &"shot_firefly_swarm", &"shot_far_flicker",
	&"mended", &"tower_bitten", &"tower_stomped",
]

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


func _jar(spec: int, cell: Vector2i = Vector2i(1, 1)) -> Dictionary:
	var targets: Array[int] = [4, 5, 6]
	var at: Array[Vector2i] = [Vector2i(30000, 50000), Vector2i(34000, 52000), Vector2i(38000, 50000)]
	return {"kind": &"fired", "cell": cell, "tower": &"firefly_jar", "spec": spec, "targets": targets, "at": at}


func _mend(cell: Vector2i = Vector2i(2, 2)) -> Dictionary:
	var cells: Array[Vector2i] = [Vector2i(0, 1), Vector2i(3, 3)]
	return {"kind": &"mended", "cell": cell, "cells": cells}


func _hit(enemy: StringName, cell: Vector2i = Vector2i(2, 3)) -> Dictionary:
	return {"kind": &"tower_hit", "cell": cell, "id": 4, "enemy": enemy, "damage": 5, "health": 95}


func _hits(enemy: StringName, count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_hit(enemy, Vector2i(i % 7, i / 7)))
	return out


func _playing_players() -> int:
	var count: int = 0
	for child: Node in service.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


func _fill_with_frequent() -> void:
	var frequent: Array[StringName] = [&"defeated", &"spawned", &"popped", &"healed"]
	for i: int in AudioService.VOICES:
		service._voice_sound[i] = frequent[i % frequent.size()]
		service._voice_end[i] = Time.get_ticks_msec() + 5000


func test_the_jar_picks_its_shot_by_path() -> void:
	assert_eq(AudioService.sound_for(_jar(-1)), JAR_SHOTS[0])
	assert_eq(AudioService.sound_for(_jar(0)), JAR_SHOTS[1])
	assert_eq(AudioService.sound_for(_jar(1)), JAR_SHOTS[2])
	assert_eq(AudioService.sound_for(_jar(2)), JAR_SHOTS[0])
	assert_eq(AudioService.SHOT_SOUNDS[&"firefly_jar"], JAR_SHOTS)
	for sound: StringName in JAR_SHOTS:
		assert_not_null(service._bank.stream(sound), "%s has no stream" % sound)
		assert_true(AudioService.SHOT_IDS.has(sound), "%s is not capped as a shot" % sound)


func test_the_shed_never_fires_so_it_has_no_shot() -> void:
	assert_false(AudioService.SHOT_SOUNDS.has(&"tinkers_shed"))
	var stray: Dictionary = _jar(-1)
	stray["tower"] = &"tinkers_shed"
	assert_eq(AudioService.sound_for(stray), &"fired")


func test_a_jump_chain_is_one_sound() -> void:
	var targets: Array[int] = []
	var at: Array[Vector2i] = []
	for i: int in 8:
		targets.append(i)
		at.append(Vector2i(10000 + i * 100, 20000))
	var event: Dictionary = _jar(0)
	event["targets"] = targets
	event["at"] = at
	service.play_events([event] as Array[Dictionary])
	assert_eq(service.voice_count(&"shot_firefly_swarm"), 1)
	assert_eq(service.voice_count(), 1)
	var many: Array[Dictionary] = []
	for i: int in 20:
		many.append(_jar(-1, Vector2i(i % 7, i / 7)))
	service.set_enabled(false)
	service.set_enabled(true)
	service.play_events(many)
	assert_eq(service.voice_count(&"shot_firefly_jar"), 1)


func test_jars_over_time_stay_under_the_caps() -> void:
	var round_events: Array[Dictionary] = []
	for spec: int in [-1, 0, 1]:
		for i: int in 4:
			round_events.append(_jar(spec, Vector2i(i, spec + 2)))
	var gap: int = int(AudioService.GAP_MS[&"shot_firefly_jar"]) + 15
	for round_index: int in 10:
		service.play_events(round_events)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		for sound: StringName in JAR_SHOTS:
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(gap)


func test_the_mend_maps_and_plays_one_quiet_voice() -> void:
	assert_eq(AudioService.sound_for(_mend()), &"mended")
	assert_eq(AudioService.EVENT_SOUNDS[&"mended"], &"mended")
	assert_false(AudioService.SHOT_IDS.has(&"mended"))
	service.play_events([_mend()] as Array[Dictionary])
	assert_eq(service.voice_count(&"mended"), 1)
	assert_eq(service.voice_count(), 1)
	assert_true(float(AudioService.GAIN_DB[&"mended"]) <= -15.0)
	assert_true(int(AudioService.GAP_MS[&"mended"]) >= 300)
	assert_true(AudioService.OTHER_COMMON.has(&"mended"))
	# It is lighter than the repair the player asks for.
	assert_true(float(AudioService.GAIN_DB[&"mended"]) < float(AudioService.GAIN_DB[&"repaired"]))


func test_many_sheds_in_one_frame_make_one_mend() -> void:
	var all: Array[Dictionary] = []
	for i: int in 12:
		all.append(_mend(Vector2i(i % 7, i / 7)))
	service.play_events(all)
	assert_eq(service.voice_count(&"mended"), 1)
	for bad: Variant in [null, 5, "x", &"y", [1]]:
		service.play_events([{"kind": &"mended", "cell": bad, "cells": bad}] as Array[Dictionary])
	service.play_events([{"kind": &"mended"}] as Array[Dictionary])
	assert_eq(service._pitch_for(&"mended", {"kind": &"mended"}), 1.0)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_a_mend_gives_way_when_every_voice_is_busy() -> void:
	_fill_with_frequent()
	service.play_events([_mend()] as Array[Dictionary])
	assert_eq(service.voice_count(&"mended"), 0)


func test_a_hit_picks_its_sound_by_the_attacker() -> void:
	assert_eq(AudioService.sound_for(_hit(&"gnawler")), &"tower_bitten")
	assert_eq(AudioService.sound_for(_hit(&"rumblefoot")), &"tower_stomped")
	assert_eq(AudioService.sound_for(_hit(&"goldnose")), &"tower_hit")
	assert_eq(AudioService.sound_for({"kind": &"tower_hit"}), &"tower_hit")
	for bad: Variant in [null, 5, Vector2i(1, 1), [1]]:
		assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": bad}), &"tower_hit")
	assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": "gnawler"}), &"tower_bitten")
	for enemy: StringName in AudioService.HIT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.HIT_SOUNDS[enemy]))
		assert_not_null(service._bank.stream(AudioService.HIT_SOUNDS[enemy]))


func test_the_nibble_is_quiet_limited_and_gives_way() -> void:
	assert_true(AudioService.OTHER_COMMON.has(&"tower_bitten"))
	assert_true(float(AudioService.GAIN_DB[&"tower_bitten"]) <= -15.0)
	assert_true(int(AudioService.GAP_MS[&"tower_bitten"]) >= 120)
	service.play_events(_hits(&"gnawler", 40))
	assert_eq(service.voice_count(&"tower_bitten"), 1)
	assert_eq(service.voice_count(), 1)
	var gap: int = int(AudioService.GAP_MS[&"tower_bitten"]) + 15
	for i: int in 10:
		service.play_events(_hits(&"gnawler", 20))
		assert_true(service.voice_count(&"tower_bitten") <= AudioService.MAX_SAME)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(gap)
	_fill_with_frequent()
	service.play_events(_hits(&"gnawler", 1))
	assert_eq(service.voice_count(&"tower_bitten"), 0)


func test_a_stomp_is_one_gentle_sound_that_always_plays() -> void:
	assert_false(AudioService.OTHER_COMMON.has(&"tower_stomped"))
	assert_false(AudioService.SHOT_IDS.has(&"tower_stomped"))
	var gain: float = float(AudioService.GAIN_DB[&"tower_stomped"])
	assert_true(gain >= -12.0, "the stomp is too faint to read")
	assert_true(gain <= -8.0, "the stomp is too loud for a cozy game")
	assert_true(int(AudioService.GAP_MS[&"tower_stomped"]) >= 500)
	# One stomp hits every tower in reach, and two Rumblefoots may land together.
	service.play_events(_hits(&"rumblefoot", 30))
	assert_eq(service.voice_count(&"tower_stomped"), 1)
	assert_eq(service.voice_count(), 1)
	# A busy mix gives way to it, as it does to the other messages.
	service.set_enabled(false)
	service.set_enabled(true)
	service._last_start.clear()
	_fill_with_frequent()
	service.play_events(_hits(&"rumblefoot", 1))
	assert_eq(service.voice_count(&"tower_stomped"), 1)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_a_stomp_and_a_nibble_in_one_frame_each_sound_once() -> void:
	var all: Array[Dictionary] = _hits(&"rumblefoot", 6)
	all.append_array(_hits(&"gnawler", 6))
	service.play_events(all)
	assert_eq(service.voice_count(&"tower_stomped"), 1)
	assert_eq(service.voice_count(&"tower_bitten"), 1)
	assert_eq(service.voice_count(), 2)


func test_nibble_pitch_varies_by_tower_cell() -> void:
	var seen: Dictionary[float, bool] = {}
	for x: int in 6:
		seen[service._pitch_for(&"tower_bitten", _hit(&"gnawler", Vector2i(x, 1)))] = true
	assert_eq(seen.size(), AudioService.PUFF_PITCHES.size())
	assert_eq(service._pitch_for(&"tower_stomped", _hit(&"rumblefoot")), 1.0)


func test_the_toggle_silences_the_region_sounds() -> void:
	service.set_enabled(false)
	var all: Array[Dictionary] = [_mend(), _hit(&"gnawler"), _hit(&"rumblefoot")]
	for spec: int in [-1, 0, 1]:
		all.append(_jar(spec))
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.play_events(all)
	assert_true(service.voice_count() >= 3)
	service.set_enabled(false)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.set_music_on(false)
	service._last_start.clear()
	service.play_events([_mend()] as Array[Dictionary])
	assert_eq(service.voice_count(&"mended"), 1)


func test_every_region_sound_is_built_short_and_soft() -> void:
	for sound: StringName in NEW_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(sound), sound)
		assert_true(AudioService.GAIN_DB.has(sound), sound)
		assert_true(AudioService.GAP_MS.has(sound), sound)
		var wav: AudioStreamWAV = SoundBank.render_effect(sound)
		assert_not_null(wav, sound)
		assert_true(wav.get_length() > 0.05, "%s is too short to hear" % sound)
		assert_true(wav.get_length() <= 0.6, "%s is too long" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -9.0, "%s is too loud" % sound)
	for sound: StringName in JAR_SHOTS:
		assert_true(float(AudioService.GAIN_DB[sound]) <= -12.0, sound)
		assert_true(int(AudioService.GAP_MS[sound]) >= 70, sound)
	# The three jar sounds differ from each other.
	assert_ne(SoundBank.render_effect(JAR_SHOTS[0]).data, SoundBank.render_effect(JAR_SHOTS[1]).data)
	assert_ne(SoundBank.render_effect(JAR_SHOTS[1]).data, SoundBank.render_effect(JAR_SHOTS[2]).data)


func test_no_region_sound_clips() -> void:
	for sound: StringName in NEW_SOUNDS:
		var data: PackedByteArray = SoundBank.render_effect(sound).data
		var peak: int = 0
		for i: int in range(0, data.size() - 1, 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		assert_true(peak < 32767, "%s clips" % sound)
		assert_true(peak > 1000, "%s is silent" % sound)
