# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name SoundBank
extends RefCounted
## Every sound and both music tracks, synthesized in code. The recipes are
## static and repeatable. An instance builds them all once on worker threads
## (start), then hands out the finished streams (stream). No audio files.

## Effect ids. Event sounds are named like the event kinds of the sim (contract 3.1).
const EFFECTS: Array[StringName] = [
	&"wave_started", &"spawned", &"fired", &"popped", &"defeated", &"healed",
	&"leaked", &"gate_broken", &"wave_cleared", &"build_started", &"built",
	&"upgraded", &"sold", &"gate_placed", &"gate_removed", &"won", &"lost",
	&"tap", &"refuse", &"star",
	# Released creatures, a gate being broken, Ironshell speeding up, interest gold.
	&"released", &"break_started", &"sped_up", &"interest",
	# Shot sounds by tower and tier 3 path. The Sling Post's plain shot is &"fired".
	# The Lullaby Bell and the Bakery never fire (architecture 3.1), so they have none.
	&"shot_quickshot", &"shot_stone_sling",
	&"shot_pumpkin_catapult", &"shot_prize_pumpkin", &"shot_jam_pot",
	&"shot_longbow_loft", &"shot_giant_bow", &"shot_triple_bow",
	&"shot_firework_tower", &"shot_star_bloom", &"shot_skyrocket",
	# The expansion's attacking towers. The Scarecrow never fires, so it has none.
	&"shot_bramble_cottage", &"shot_wild_bramble", &"shot_holly_crown",
	&"shot_snow_fort", &"shot_big_snowball", &"shot_flurry",
	&"shot_moth_lantern", &"shot_beacon_lantern", &"shot_lantern_garland",
	# Expansion creature events: a nap, a wake, a dig, a surfacing, a blink, a yawn.
	&"napped", &"woke", &"burrowed", &"surfaced", &"blinked", &"yawned",
	# Tower damage (architecture 15.5): a hit, a knock out, a repair.
	&"tower_hit", &"knocked_out", &"repaired",
	# Region 9 (architecture 15.23, 15.25): the Firefly Jar's shots by path, the Tinker's
	# Shed's mend (it never fires, so it has no shot), and a tower hit by a Gnawler's
	# bite or Rumblefoot's stomp. Other creatures keep the plain tower_hit.
	&"shot_firefly_jar", &"shot_firefly_swarm", &"shot_far_flicker",
	&"mended", &"tower_bitten", &"tower_stomped",
	# Regions 10 to 13: the shots of the four new attackers by path (the Gingerbread
	# House, Wishing Well, Cuckoo Clock and Gatehouse never fire, so they have none).
	&"shot_lighthouse", &"shot_storm_lamp", &"shot_sweeping_lamp",
	&"shot_woodpecker_post", &"shot_ironbeak", &"shot_twin_beaks",
	&"shot_nettle_hut", &"shot_great_nettle", &"shot_nettle_patch",
	&"shot_dovecote", &"shot_royal_dovecote", &"shot_dove_flock",
	# Tower hits by attacker (a Lobber's pebble, Cragback's boulder) and a hit on a
	# decoy, then the new events: thorns, a burst, a hold, a climb, a steal, coins
	# from a Well, and the drums that announce a Drumkin or Boomtum.
	&"tower_pebbled", &"tower_boulder", &"tower_crumbled",
	&"thorns", &"burst", &"burst_big", &"held", &"climbed", &"stolen",
	&"defeated_coins", &"spawned_drum", &"spawned_boom",
	# Regions 14 and 15: the Kite Post's and Fox Den's shots by path (the Weather Vane and
	# the Library never fire, so they have none), the hits of a Dropper, Squallwing,
	# Goldnose and Grabblepaws, and the quiet shh of a hushed creature.
	&"shot_kite_post", &"shot_box_kite", &"shot_kite_train",
	&"shot_fox_den", &"shot_silver_fox", &"shot_leaping_fox",
	&"tower_dropped", &"tower_squalled", &"tower_nipped", &"tower_grabbed", &"hushed",
	# Region 16: the Rooster Coop's crow when it sends a walker home (plain, Loud Rooster,
	# Dawn Chorus), the Treehouse's acorns by path (the plain throw, Mighty Oak, Acorn
	# Storm), a Fluffle fluffing back, and Old Midnight's cloak, its lifting, its call
	# for Fluffles and its stomp.
	&"sent_home", &"sent_home_loud", &"sent_home_chorus",
	&"shot_treehouse", &"shot_mighty_oak", &"shot_acorn_storm",
	&"fluffed", &"midnight_cloak", &"midnight_lift", &"midnight_call", &"tower_midnight",
	# A sturdy gate (a Gatehouse's) that finally breaks: the same crack, heavier.
	&"gate_broken_sturdy",
]
const TRACKS: Array[StringName] = [&"menu", &"battle"]

# The menu tune: a short waltz lullaby in F major (the theme slice's loop).
# Each note: [beat, midi note, length in beats].
const MENU_MELODY: Array = [
	[0.0, 72, 1.0], [1.0, 69, 1.0], [2.0, 72, 1.0],
	[3.0, 77, 2.0], [5.0, 74, 1.0],
	[6.0, 74, 1.0], [7.0, 72, 1.0], [8.0, 70, 1.0],
	[9.0, 67, 2.0], [11.0, 72, 1.0],
	[12.0, 69, 1.0], [13.0, 72, 1.0], [14.0, 77, 1.0],
	[15.0, 76, 1.0], [16.0, 74, 0.5], [16.5, 72, 0.5], [17.0, 69, 1.0],
	[18.0, 67, 1.0], [19.0, 70, 1.0], [20.0, 76, 1.0],
	[21.0, 77, 2.0], [23.0, 69, 1.0],
]
# One chord per bar: bass note, then the chord tones for the soft plucks.
const MENU_CHORDS: Array = [
	[41, [57, 60, 65]], [38, [57, 62, 65]], [46, [58, 62, 65]], [48, [55, 60, 64]],
	[41, [57, 60, 65]], [45, [57, 60, 64]], [43, [55, 58, 62]], [41, [57, 60, 65]],
]
# The battle tune: a gentle 4/4 stroll in C major. Same instruments, a little
# more lift, and nothing sharp, so it stays easy to hear for a long wave.
const BATTLE_MELODY: Array = [
	[0.0, 76, 1.0], [1.0, 79, 0.5], [1.5, 76, 0.5], [2.0, 72, 2.0],
	[4.0, 72, 1.0], [5.0, 69, 1.0], [6.0, 72, 2.0],
	[8.0, 77, 1.0], [9.0, 74, 1.0], [10.0, 72, 1.0], [11.0, 69, 1.0],
	[12.0, 71, 1.5], [13.5, 74, 0.5], [14.0, 67, 2.0],
	[16.0, 76, 1.0], [17.0, 79, 0.5], [17.5, 81, 0.5], [18.0, 79, 2.0],
	[20.0, 76, 1.0], [21.0, 71, 1.0], [22.0, 76, 1.0], [23.0, 79, 1.0],
	[24.0, 77, 1.5], [25.5, 76, 0.5], [26.0, 74, 1.0], [27.0, 72, 1.0],
	[28.0, 74, 1.0], [29.0, 71, 1.0], [30.0, 72, 2.0],
]
const BATTLE_CHORDS: Array = [
	[48, [60, 64, 67]], [45, [57, 60, 64]], [41, [57, 60, 65]], [43, [55, 59, 62]],
	[48, [60, 64, 67]], [40, [55, 59, 64]], [41, [57, 60, 65]], [43, [55, 59, 62]],
]

var _mutex: Mutex = Mutex.new()
var _streams: Dictionary[StringName, AudioStreamWAV] = {}
var _tasks: PackedInt64Array = PackedInt64Array()
var _waited: bool = false


## Starts building every sound on worker threads: the effects on one, each
## music track on its own. Returns at once. Calling it twice does nothing.
func start() -> void:
	if not _tasks.is_empty():
		return
	_tasks.append(WorkerThreadPool.add_task(_build_effects, false, "Forkline effects"))
	for track: StringName in TRACKS:
		_tasks.append(WorkerThreadPool.add_task(_build_track.bind(track), false, "Forkline music"))


## Blocks until every sound is built. Safe to call more than once. Call it
## before the bank is dropped, so no task is left unwaited.
func wait() -> void:
	if _waited:
		return
	_waited = true
	for task: int in _tasks:
		WorkerThreadPool.wait_for_task_completion(task)


## True once every effect and track is built.
func is_complete() -> bool:
	_mutex.lock()
	var done: bool = _streams.size() == EFFECTS.size() + TRACKS.size()
	_mutex.unlock()
	return done


## The finished stream for a sound or track id, or null while it is still
## being built (or when the id is unknown).
func stream(id: StringName) -> AudioStreamWAV:
	_mutex.lock()
	var found: AudioStreamWAV = _streams.get(id)
	_mutex.unlock()
	return found


func _build_effects() -> void:
	for id: StringName in EFFECTS:
		_store(id, render_effect(id))


func _build_track(track: StringName) -> void:
	_store(track, render_music(track))


func _store(id: StringName, wav: AudioStreamWAV) -> void:
	_mutex.lock()
	_streams[id] = wav
	_mutex.unlock()


## Builds one effect. Null for an unknown id.
static func render_effect(id: StringName) -> AudioStreamWAV:
	match id:
		&"wave_started": return _wave_started()
		&"spawned": return _spawned()
		&"fired": return _fired()
		&"popped": return _popped()
		&"defeated": return _defeated()
		&"healed": return _healed()
		&"leaked": return _leaked()
		&"gate_broken": return _gate_broken()
		&"gate_broken_sturdy": return _gate_broken_sturdy()
		&"wave_cleared": return _wave_cleared()
		&"build_started": return _build_started()
		&"built": return _built()
		&"upgraded": return _upgraded()
		&"sold": return _sold()
		&"gate_placed": return _gate_placed()
		&"gate_removed": return _gate_removed()
		&"won": return _won()
		&"lost": return _lost()
		&"tap": return _tap()
		&"refuse": return _refuse()
		&"star": return _star()
		&"released": return _released()
		&"break_started": return _break_started()
		&"sped_up": return _sped_up()
		&"interest": return _interest()
		&"shot_quickshot": return _shot_quickshot()
		&"shot_stone_sling": return _shot_stone_sling()
		&"shot_pumpkin_catapult": return _lob(260.0, 110.0, 0.22, 16.0, 0.8, 7)
		&"shot_prize_pumpkin": return _lob(200.0, 80.0, 0.3, 11.0, 0.85, 8)
		&"shot_jam_pot": return _shot_jam_pot()
		&"shot_longbow_loft": return _twang(1, 520.0, 380.0, 0.12, 22.0, 0.45)
		&"shot_giant_bow": return _twang(1, 300.0, 210.0, 0.18, 16.0, 0.6)
		&"shot_triple_bow": return _twang(3, 560.0, 420.0, 0.06, 40.0, 0.35)
		&"shot_firework_tower": return _firework(&"shot_firework_tower")
		&"shot_star_bloom": return _firework(&"shot_star_bloom")
		&"shot_skyrocket": return _firework(&"shot_skyrocket")
		&"shot_bramble_cottage", &"shot_wild_bramble", &"shot_holly_crown":
			return _bramble(id)
		&"shot_snow_fort", &"shot_big_snowball", &"shot_flurry":
			return _snowball(id)
		&"shot_moth_lantern", &"shot_beacon_lantern", &"shot_lantern_garland":
			return _lantern(id)
		&"napped": return _napped()
		&"woke": return _woke()
		&"burrowed": return _burrowed()
		&"surfaced": return _surfaced()
		&"blinked": return _blinked()
		&"yawned": return _yawned()
		&"tower_hit": return _tower_hit()
		&"knocked_out": return _knocked_out()
		&"repaired": return _repaired()
		&"shot_firefly_jar", &"shot_firefly_swarm", &"shot_far_flicker":
			return _firefly(id)
		&"mended": return _mended()
		&"tower_bitten": return _tower_bitten()
		&"tower_stomped": return _tower_stomped()
		&"shot_lighthouse", &"shot_storm_lamp", &"shot_sweeping_lamp":
			return _lamp(id)
		&"shot_woodpecker_post", &"shot_ironbeak", &"shot_twin_beaks":
			return _peck(id)
		&"shot_nettle_hut", &"shot_great_nettle", &"shot_nettle_patch":
			return _prick(id)
		&"shot_dovecote", &"shot_royal_dovecote", &"shot_dove_flock":
			return _dove(id)
		&"tower_pebbled": return _tower_pebbled()
		&"tower_boulder": return _tower_boulder()
		&"tower_crumbled": return _tower_crumbled()
		&"thorns": return _thorns()
		&"burst": return _burst()
		&"burst_big": return _burst_big()
		&"held": return _held()
		&"climbed": return _climbed()
		&"stolen": return _stolen()
		&"defeated_coins": return _defeated_coins()
		&"spawned_drum": return _spawned_drum(false)
		&"spawned_boom": return _spawned_drum(true)
		&"shot_kite_post", &"shot_box_kite", &"shot_kite_train":
			return _kite(id)
		&"shot_fox_den", &"shot_silver_fox", &"shot_leaping_fox":
			return _pounce(id)
		&"tower_dropped": return _tower_dropped()
		&"tower_squalled": return _tower_squalled()
		&"tower_nipped": return _tower_nipped()
		&"tower_grabbed": return _tower_grabbed()
		&"hushed": return _hushed()
		&"sent_home", &"sent_home_loud", &"sent_home_chorus": return _crow(id)
		&"shot_treehouse", &"shot_mighty_oak", &"shot_acorn_storm": return _acorn(id)
		&"fluffed": return _fluffed()
		&"midnight_cloak": return _midnight_cloak(false)
		&"midnight_lift": return _midnight_cloak(true)
		&"midnight_call": return _midnight_call()
		&"tower_midnight": return _tower_midnight()
	return null


## Builds one looping music track. Null for an unknown track. Slow in
## GDScript (a second or more), so call it off the main thread.
static func render_music(track: StringName) -> AudioStreamWAV:
	match track:
		&"menu":
			return _compose(96.0, 3, MENU_MELODY, MENU_CHORDS, [1.0, 2.0], [[0.0, 0, 1.0]], 0.26)
		&"battle":
			return _compose(104.0, 4, BATTLE_MELODY, BATTLE_CHORDS, [1.0, 3.0], [[0.0, 0, 1.0], [2.0, 7, 0.6]], 0.24)
	return null


# Music.

static func _compose(bpm: float, beats_per_bar: int, melody: Array, chords: Array, pluck_beats: Array, bass_beats: Array, melody_amp: float) -> AudioStreamWAV:
	var rate: int = AudioSynth.MUSIC_RATE
	var beat: float = 60.0 / bpm
	var buf: PackedFloat32Array = AudioSynth.buffer(float(chords.size() * beats_per_bar) * beat, rate)
	var total: int = buf.size()
	for n: Array in melody:
		AudioSynth.music_box(buf, rate, float(n[0]) * beat, AudioSynth.hz(int(n[1])), melody_amp, true)
	for bar: int in chords.size():
		var chord: Array = chords[bar]
		var start: float = float(bar * beats_per_bar) * beat
		var root: int = chord[0]
		for b: Array in bass_beats:
			AudioSynth.bass(buf, rate, start + float(b[0]) * beat, AudioSynth.hz(root + int(b[1])), 0.30 * float(b[2]), true)
		for pluck_beat: float in pluck_beats:
			for tone: int in chord[1]:
				AudioSynth.pluck(buf, rate, start + pluck_beat * beat, AudioSynth.hz(tone), 0.07, true)
	# A soft echo, wrapped around the loop so the seam stays clean.
	var delay: int = int(beat * 0.5 * float(rate))
	for _pass: int in 2:
		for i: int in total:
			var j: int = i - delay
			if j < 0:
				j += total
			buf[i] += buf[j] * 0.22
	return AudioSynth.to_stream(buf, rate, true)


# Effects. Each is a short mono stream. The mixer sets how loud each plays.

static func _tap() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.05, r)
	AudioSynth.sweep(buf, r, 0.0, 0.05, 1800.0, 1800.0, 0.35, 90.0)
	return AudioSynth.to_stream(buf, r, false)


## Two soft low knocks, a gentle no.
static func _refuse() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.26, r)
	AudioSynth.noise(buf, r, 0.0, 0.02, 0.2, 0.3, 29)
	AudioSynth.sweep(buf, r, 0.0, 0.08, 230.0, 170.0, 0.5, 35.0)
	AudioSynth.noise(buf, r, 0.1, 0.02, 0.18, 0.3, 31)
	AudioSynth.sweep(buf, r, 0.1, 0.1, 200.0, 140.0, 0.45, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## A star earned: four sparkling bell notes going up.
static func _star() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(1.1, r)
	AudioSynth.bell(buf, r, 0.0, 1047.0, 0.2, 5.0)
	AudioSynth.bell(buf, r, 0.07, 1319.0, 0.2, 5.0)
	AudioSynth.bell(buf, r, 0.14, 1568.0, 0.2, 5.0)
	AudioSynth.bell(buf, r, 0.21, 2093.0, 0.16, 5.0)
	return AudioSynth.to_stream(buf, r, false)


## A new wave: two music box notes, a rising fifth.
static func _wave_started() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(1.2, r)
	AudioSynth.music_box(buf, r, 0.0, AudioSynth.hz(72), 0.3, false)
	AudioSynth.music_box(buf, r, 0.22, AudioSynth.hz(79), 0.3, false)
	return AudioSynth.to_stream(buf, r, false)


## A creature arrives: a very quiet low blip. It fires a lot, so it stays faint.
static func _spawned() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.08, r)
	AudioSynth.sweep(buf, r, 0.0, 0.08, 300.0, 430.0, 0.4, 28.0)
	return AudioSynth.to_stream(buf, r, false)


## Tower shot: a short soft pip with a falling pitch.
static func _fired() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.09, r)
	AudioSynth.sweep(buf, r, 0.0, 0.09, 1250.0, 650.0, 0.5, 40.0)
	return AudioSynth.to_stream(buf, r, false)


## A bubble pops: a quick rising blip with a breath of noise.
static func _popped() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.08, r)
	AudioSynth.noise(buf, r, 0.0, 0.015, 0.25, 0.3, 19)
	AudioSynth.sweep(buf, r, 0.0, 0.06, 500.0, 1500.0, 0.4, 55.0)
	return AudioSynth.to_stream(buf, r, false)


## Creature puff: a soft breath of noise and two rising chimes.
static func _defeated() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.22, 0.45, 0.12, 11)
	AudioSynth.bell(buf, r, 0.03, 1568.0, 0.16, 11.0)
	AudioSynth.bell(buf, r, 0.09, 2093.0, 0.13, 10.0)
	return AudioSynth.to_stream(buf, r, false)


## A Mender heals: three quick shimmering notes going up.
static func _healed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.6, r)
	AudioSynth.bell(buf, r, 0.0, 1319.0, 0.14, 12.0)
	AudioSynth.bell(buf, r, 0.06, 1568.0, 0.14, 12.0)
	AudioSynth.bell(buf, r, 0.12, 1976.0, 0.14, 12.0)
	return AudioSynth.to_stream(buf, r, false)


## A creature reached the village: two soft falling notes.
static func _leaked() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.6, r)
	AudioSynth.bell(buf, r, 0.0, 523.0, 0.25, 7.0)
	AudioSynth.bell(buf, r, 0.16, 392.0, 0.25, 6.0)
	return AudioSynth.to_stream(buf, r, false)


## A gate breaks: a dull wooden crack and two small splinters. Soft, not sharp.
static func _gate_broken() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.4, r)
	AudioSynth.noise(buf, r, 0.0, 0.07, 0.6, 0.35, 21)
	AudioSynth.sweep(buf, r, 0.0, 0.2, 170.0, 70.0, 0.6, 14.0)
	AudioSynth.noise(buf, r, 0.07, 0.05, 0.3, 0.3, 23)
	AudioSynth.noise(buf, r, 0.13, 0.04, 0.2, 0.3, 25)
	return AudioSynth.to_stream(buf, r, false)


## A sturdy gate breaks, after a long fight: the same dull crack, but lower, with a
## deeper thud under it and a longer fall of splinters. Heavier, still soft.
static func _gate_broken_sturdy() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.55, r)
	AudioSynth.noise(buf, r, 0.0, 0.09, 0.6, 0.4, 131)
	AudioSynth.sweep(buf, r, 0.0, 0.28, 130.0, 50.0, 0.65, 11.0)
	AudioSynth.sweep(buf, r, 0.02, 0.2, 260.0, 110.0, 0.2, 16.0)
	AudioSynth.noise(buf, r, 0.09, 0.06, 0.3, 0.35, 133)
	AudioSynth.noise(buf, r, 0.16, 0.05, 0.22, 0.35, 135)
	AudioSynth.noise(buf, r, 0.23, 0.04, 0.15, 0.35, 137)
	return AudioSynth.to_stream(buf, r, false)


## A wave is cleared: a bright little arpeggio.
static func _wave_cleared() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(1.1, r)
	AudioSynth.bell(buf, r, 0.0, 523.0, 0.2, 6.0)
	AudioSynth.bell(buf, r, 0.09, 659.0, 0.2, 6.0)
	AudioSynth.bell(buf, r, 0.18, 784.0, 0.2, 6.0)
	AudioSynth.bell(buf, r, 0.27, 1047.0, 0.2, 6.0)
	return AudioSynth.to_stream(buf, r, false)


## Build time begins: one quiet chime. It often follows a cleared wave, so it stays small.
static func _build_started() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.bell(buf, r, 0.0, 659.0, 0.14, 10.0)
	return AudioSynth.to_stream(buf, r, false)


## Tower built: a knock and two bell notes going up.
static func _built() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.05, 0.5, 0.45, 9)
	AudioSynth.bell(buf, r, 0.04, 784.0, 0.22, 9.0)
	AudioSynth.bell(buf, r, 0.12, 1175.0, 0.2, 9.0)
	return AudioSynth.to_stream(buf, r, false)


## Tower upgraded: a knock and three bell notes going up.
static func _upgraded() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.7, r)
	AudioSynth.noise(buf, r, 0.0, 0.05, 0.45, 0.45, 13)
	AudioSynth.bell(buf, r, 0.04, 784.0, 0.2, 8.0)
	AudioSynth.bell(buf, r, 0.11, 1175.0, 0.2, 8.0)
	AudioSynth.bell(buf, r, 0.18, 1568.0, 0.18, 8.0)
	return AudioSynth.to_stream(buf, r, false)


## Tower sold: a small tick and two coin notes going down.
static func _sold() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.45, r)
	AudioSynth.noise(buf, r, 0.0, 0.03, 0.3, 0.5, 17)
	AudioSynth.bell(buf, r, 0.0, 1175.0, 0.2, 12.0)
	AudioSynth.bell(buf, r, 0.07, 880.0, 0.2, 12.0)
	return AudioSynth.to_stream(buf, r, false)


## Gate placed: a wooden knock and a warm bell.
static func _gate_placed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.6, r)
	AudioSynth.noise(buf, r, 0.0, 0.05, 0.6, 0.5, 3)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 200.0, 120.0, 0.6, 30.0)
	AudioSynth.bell(buf, r, 0.05, 880.0, 0.3, 6.0)
	return AudioSynth.to_stream(buf, r, false)


## Gate lifted: a lighter knock and a lower bell.
static func _gate_removed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.04, 0.4, 0.5, 5)
	AudioSynth.bell(buf, r, 0.03, 660.0, 0.25, 8.0)
	return AudioSynth.to_stream(buf, r, false)


## The level is won: a bright music box run up, then a warm held chord.
static func _won() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(2.6, r)
	AudioSynth.music_box(buf, r, 0.0, AudioSynth.hz(72), 0.26, false)
	AudioSynth.music_box(buf, r, 0.2, AudioSynth.hz(77), 0.26, false)
	AudioSynth.music_box(buf, r, 0.4, AudioSynth.hz(81), 0.26, false)
	AudioSynth.music_box(buf, r, 0.6, AudioSynth.hz(84), 0.3, false)
	for midi: int in [65, 69, 72]:
		AudioSynth.music_box(buf, r, 0.6, AudioSynth.hz(midi), 0.12, false)
	return AudioSynth.to_stream(buf, r, false)


## The level is lost: four slow falling music box notes. Sad, never harsh.
static func _lost() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(2.6, r)
	AudioSynth.music_box(buf, r, 0.0, AudioSynth.hz(69), 0.26, false)
	AudioSynth.music_box(buf, r, 0.4, AudioSynth.hz(65), 0.26, false)
	AudioSynth.music_box(buf, r, 0.8, AudioSynth.hz(62), 0.26, false)
	AudioSynth.music_box(buf, r, 1.25, AudioSynth.hz(57), 0.28, false)
	return AudioSynth.to_stream(buf, r, false)


## Creatures released: two tiny soft bubbles, the second a little higher. It
## stays quiet because a split can release a whole batch.
static func _released() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.22, r)
	AudioSynth.noise(buf, r, 0.0, 0.03, 0.15, 0.2, 51)
	AudioSynth.sweep(buf, r, 0.0, 0.08, 340.0, 520.0, 0.45, 30.0)
	AudioSynth.sweep(buf, r, 0.07, 0.09, 420.0, 640.0, 0.4, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## A creature starts to break a gate: two soft wooden knocks under a small bell.
## Gentle, but different from every other sound, so the player looks up.
static func _break_started() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.04, 0.45, 0.3, 53)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 190.0, 120.0, 0.6, 28.0)
	AudioSynth.noise(buf, r, 0.12, 0.04, 0.4, 0.3, 55)
	AudioSynth.sweep(buf, r, 0.12, 0.1, 180.0, 115.0, 0.55, 28.0)
	AudioSynth.bell(buf, r, 0.0, 698.0, 0.14, 8.0)
	AudioSynth.bell(buf, r, 0.24, 698.0, 0.12, 8.0)
	return AudioSynth.to_stream(buf, r, false)


## A creature speeds up: a soft rising whoosh that ends in a small bell.
static func _sped_up() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.45, r)
	AudioSynth.noise(buf, r, 0.0, 0.2, 0.12, 0.15, 57)
	AudioSynth.sweep(buf, r, 0.0, 0.22, 330.0, 820.0, 0.4, 7.0)
	AudioSynth.bell(buf, r, 0.2, 1047.0, 0.16, 9.0)
	return AudioSynth.to_stream(buf, r, false)


## Interest gold: a tiny coin tick and two quick high notes. Soft and short.
static func _interest() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.35, r)
	AudioSynth.noise(buf, r, 0.0, 0.015, 0.2, 0.5, 59)
	AudioSynth.bell(buf, r, 0.0, 1760.0, 0.16, 14.0)
	AudioSynth.bell(buf, r, 0.06, 2349.0, 0.14, 14.0)
	return AudioSynth.to_stream(buf, r, false)


# Shot sounds. Short and soft; the mixer keeps them in the background.

## Quickshot: two quick pips.
static func _shot_quickshot() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.13, r)
	AudioSynth.sweep(buf, r, 0.0, 0.05, 1500.0, 900.0, 0.4, 55.0)
	AudioSynth.sweep(buf, r, 0.06, 0.05, 1500.0, 900.0, 0.35, 55.0)
	return AudioSynth.to_stream(buf, r, false)


## Stone Sling: a lower, heavier pip with a little grit.
static func _shot_stone_sling() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.11, r)
	AudioSynth.noise(buf, r, 0.0, 0.012, 0.2, 0.3, 41)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 700.0, 330.0, 0.55, 32.0)
	return AudioSynth.to_stream(buf, r, false)


## A catapult lob: a low round thump with a puff of noise. The slice's lob.
static func _lob(f0: float, f1: float, length: float, decay: float, amp: float, seed_value: int) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(length, r)
	AudioSynth.sweep(buf, r, 0.0, length, f0, f1, amp, decay)
	AudioSynth.noise(buf, r, 0.0, 0.06, 0.15, 0.3, seed_value)
	return AudioSynth.to_stream(buf, r, false)


## Jam Pot: a lob with a glossy little bell on top.
static func _shot_jam_pot() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.3, r)
	AudioSynth.sweep(buf, r, 0.0, 0.2, 280.0, 130.0, 0.7, 16.0)
	AudioSynth.noise(buf, r, 0.0, 0.05, 0.12, 0.3, 9)
	AudioSynth.bell(buf, r, 0.05, 1175.0, 0.12, 14.0)
	return AudioSynth.to_stream(buf, r, false)


## Longbow Loft: a soft string twang. `count` twangs, `step` seconds apart.
static func _twang(count: int, f0: float, f1: float, step: float, decay: float, amp: float) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.1 + step * float(count), r)
	for i: int in count:
		var at: float = step * float(i)
		AudioSynth.sweep(buf, r, at, 0.1, f0, f1, amp, decay)
		AudioSynth.sweep(buf, r, at, 0.08, f0 * 2.0, f1 * 2.0, amp * 0.3, decay * 1.4)
	return AudioSynth.to_stream(buf, r, false)


## Firework Tower: a soft whoosh up and a bell pop. Bloom adds sparkles,
## Skyrocket goes higher and quicker.
static func _firework(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.4, r)
	if id == &"shot_skyrocket":
		AudioSynth.noise(buf, r, 0.0, 0.1, 0.12, 0.15, 43)
		AudioSynth.sweep(buf, r, 0.0, 0.1, 700.0, 2000.0, 0.18, 10.0)
		AudioSynth.noise(buf, r, 0.1, 0.03, 0.2, 0.3, 45)
		AudioSynth.bell(buf, r, 0.1, 2093.0, 0.14, 14.0)
		return AudioSynth.to_stream(buf, r, false)
	AudioSynth.noise(buf, r, 0.0, 0.12, 0.12, 0.15, 43)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 500.0, 1400.0, 0.2, 12.0)
	AudioSynth.bell(buf, r, 0.12, 1568.0, 0.15, 14.0)
	if id == &"shot_star_bloom":
		AudioSynth.bell(buf, r, 0.16, 1976.0, 0.1, 14.0)
		AudioSynth.bell(buf, r, 0.2, 2349.0, 0.08, 14.0)
	return AudioSynth.to_stream(buf, r, false)


# The expansion (architecture 14.11). Same gentle voice as the rest.

## Bramble Cottage pulse: a dry leafy rustle and a soft thorn knock. One sound for
## the whole ring. Wild Bramble rustles wider and lower, Holly Crown adds a bright
## holly tick on top.
static func _bramble(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_wild_bramble":
		var wide: PackedFloat32Array = AudioSynth.buffer(0.3, r)
		AudioSynth.noise(wide, r, 0.0, 0.18, 0.55, 0.28, 61)
		AudioSynth.noise(wide, r, 0.06, 0.14, 0.45, 0.32, 62)
		AudioSynth.noise(wide, r, 0.12, 0.12, 0.35, 0.36, 63)
		AudioSynth.sweep(wide, r, 0.0, 0.12, 430.0, 300.0, 0.35, 22.0)
		return AudioSynth.to_stream(wide, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.22, r)
	AudioSynth.noise(buf, r, 0.0, 0.12, 0.5, 0.35, 61)
	AudioSynth.noise(buf, r, 0.05, 0.09, 0.4, 0.45, 62)
	AudioSynth.sweep(buf, r, 0.0, 0.08, 540.0, 390.0, 0.35, 30.0)
	if id == &"shot_holly_crown":
		AudioSynth.bell(buf, r, 0.03, 1568.0, 0.1, 16.0)
	return AudioSynth.to_stream(buf, r, false)


## Snow Fort line: a soft low whoomph and a breath of snow rolling away. Big
## Snowball is deeper and longer, Flurry is two light puffs.
static func _snowball(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_flurry":
		var flurry: PackedFloat32Array = AudioSynth.buffer(0.26, r)
		AudioSynth.noise(flurry, r, 0.0, 0.1, 0.35, 0.2, 67)
		AudioSynth.sweep(flurry, r, 0.0, 0.1, 300.0, 190.0, 0.4, 24.0)
		AudioSynth.noise(flurry, r, 0.11, 0.1, 0.3, 0.2, 68)
		AudioSynth.sweep(flurry, r, 0.11, 0.1, 340.0, 210.0, 0.35, 24.0)
		return AudioSynth.to_stream(flurry, r, false)
	if id == &"shot_big_snowball":
		var big: PackedFloat32Array = AudioSynth.buffer(0.5, r)
		AudioSynth.noise(big, r, 0.0, 0.4, 0.5, 0.1, 65)
		AudioSynth.sweep(big, r, 0.0, 0.4, 130.0, 60.0, 0.75, 6.0)
		AudioSynth.sweep(big, r, 0.0, 0.3, 260.0, 120.0, 0.2, 9.0)
		return AudioSynth.to_stream(big, r, false)
	var plain: PackedFloat32Array = AudioSynth.buffer(0.36, r)
	AudioSynth.noise(plain, r, 0.0, 0.28, 0.45, 0.12, 63)
	AudioSynth.sweep(plain, r, 0.0, 0.3, 180.0, 90.0, 0.6, 9.0)
	return AudioSynth.to_stream(plain, r, false)


## Moth Lantern lure: a warm glow note with a second one a hair off, so the pair
## flutters like wings. Beacon Lantern is lower and rings longer, Lantern Garland
## lights three notes in a row, one for each flyer.
static func _lantern(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_lantern_garland":
		var garland: PackedFloat32Array = AudioSynth.buffer(0.45, r)
		AudioSynth.bell(garland, r, 0.0, 988.0, 0.15, 11.0)
		AudioSynth.bell(garland, r, 0.06, 1175.0, 0.15, 11.0)
		AudioSynth.bell(garland, r, 0.12, 1480.0, 0.14, 11.0)
		return AudioSynth.to_stream(garland, r, false)
	if id == &"shot_beacon_lantern":
		var beacon: PackedFloat32Array = AudioSynth.buffer(0.6, r)
		AudioSynth.partial(beacon, r, 0.0, 0.6, 784.0, 0.14, 6.0, 300.0, false)
		AudioSynth.partial(beacon, r, 0.0, 0.6, 791.0, 0.14, 6.0, 300.0, false)
		AudioSynth.bell(beacon, r, 0.08, 1175.0, 0.12, 7.0)
		return AudioSynth.to_stream(beacon, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.36, r)
	AudioSynth.partial(buf, r, 0.0, 0.36, 988.0, 0.13, 10.0, 300.0, false)
	AudioSynth.partial(buf, r, 0.0, 0.36, 997.0, 0.13, 10.0, 300.0, false)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 700.0, 1000.0, 0.1, 22.0)
	AudioSynth.bell(buf, r, 0.06, 1319.0, 0.1, 11.0)
	return AudioSynth.to_stream(buf, r, false)


## A sleeper naps instead of popping: a soft sigh sliding down and one drowsy
## music box note. Gentle, so the player reads "asleep" and not "defeated".
static func _napped() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.7, r)
	AudioSynth.noise(buf, r, 0.0, 0.25, 0.2, 0.1, 71)
	AudioSynth.sweep(buf, r, 0.0, 0.3, 620.0, 380.0, 0.35, 7.0)
	AudioSynth.music_box(buf, r, 0.2, AudioSynth.hz(79), 0.14, false)
	return AudioSynth.to_stream(buf, r, false)


## The sleeper wakes: a small rising blip and two warm music box notes going up.
static func _woke() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.7, r)
	AudioSynth.sweep(buf, r, 0.0, 0.14, 420.0, 760.0, 0.3, 14.0)
	AudioSynth.music_box(buf, r, 0.08, AudioSynth.hz(72), 0.16, false)
	AudioSynth.music_box(buf, r, 0.18, AudioSynth.hz(76), 0.16, false)
	return AudioSynth.to_stream(buf, r, false)


## A digger goes under: a dull scoop of earth and a low falling thump.
static func _burrowed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.3, r)
	AudioSynth.noise(buf, r, 0.0, 0.14, 0.5, 0.15, 73)
	AudioSynth.noise(buf, r, 0.09, 0.1, 0.35, 0.15, 74)
	AudioSynth.sweep(buf, r, 0.0, 0.16, 220.0, 80.0, 0.55, 18.0)
	return AudioSynth.to_stream(buf, r, false)


## A digger comes up: a short crumble and a low thump rising.
static func _surfaced() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.26, r)
	AudioSynth.noise(buf, r, 0.0, 0.1, 0.45, 0.2, 75)
	AudioSynth.sweep(buf, r, 0.0, 0.14, 90.0, 250.0, 0.5, 16.0)
	AudioSynth.noise(buf, r, 0.1, 0.06, 0.25, 0.2, 76)
	return AudioSynth.to_stream(buf, r, false)


## A blink: a faint high sparkle, two tiny notes and a quick glide. It is the
## quietest sound in the game, because blinkers repeat all wave long.
static func _blinked() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.2, r)
	AudioSynth.sweep(buf, r, 0.0, 0.05, 1400.0, 2400.0, 0.2, 20.0)
	AudioSynth.bell(buf, r, 0.0, 2093.0, 0.16, 22.0)
	AudioSynth.bell(buf, r, 0.04, 2794.0, 0.12, 22.0)
	return AudioSynth.to_stream(buf, r, false)


## A yawn: a slow sigh that falls, with a breath of air. Soft and sleepy, so
## the player reads "the towers are drowsy" and not "something broke".
static func _yawned() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.8, r)
	AudioSynth.noise(buf, r, 0.0, 0.5, 0.2, 0.1, 77)
	AudioSynth.sweep(buf, r, 0.0, 0.6, 330.0, 200.0, 0.4, 3.5)
	AudioSynth.sweep(buf, r, 0.0, 0.5, 660.0, 400.0, 0.1, 5.0)
	return AudioSynth.to_stream(buf, r, false)


## A tower takes a hit: a soft low thud and a puff of dull air, like a cushion
## being patted. No crack and no high edge, so it stays pleasant when many
## towers are hit in a big wave.
static func _tower_hit() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.2, r)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 190.0, 95.0, 0.55, 20.0)
	AudioSynth.noise(buf, r, 0.0, 0.07, 0.25, 0.12, 81)
	AudioSynth.partial(buf, r, 0.0, 0.15, 140.0, 0.2, 24.0, 600.0, false)
	return AudioSynth.to_stream(buf, r, false)


## A tower is knocked out: a deflating sigh that slides down, a breath of air,
## and one low music box note settling. Clear to read as "it stopped", never
## harsh, and nothing breaks.
static func _knocked_out() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.85, r)
	AudioSynth.noise(buf, r, 0.0, 0.4, 0.18, 0.1, 82)
	AudioSynth.sweep(buf, r, 0.0, 0.55, 520.0, 170.0, 0.4, 4.0)
	AudioSynth.sweep(buf, r, 0.0, 0.45, 780.0, 255.0, 0.1, 5.5)
	AudioSynth.music_box(buf, r, 0.35, AudioSynth.hz(60), 0.18, false)
	return AudioSynth.to_stream(buf, r, false)


## A tower is repaired: a small wooden hammer tap, then a warm two note chime
## going up.
static func _repaired() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.75, r)
	AudioSynth.noise(buf, r, 0.0, 0.03, 0.3, 0.3, 83)
	AudioSynth.sweep(buf, r, 0.0, 0.07, 330.0, 210.0, 0.45, 30.0)
	AudioSynth.music_box(buf, r, 0.1, AudioSynth.hz(76), 0.2, false)
	AudioSynth.music_box(buf, r, 0.2, AudioSynth.hz(83), 0.2, false)
	return AudioSynth.to_stream(buf, r, false)


# Region 9 (Copper Gorge). Same gentle voice as the rest.

## Firefly Jar spark: tiny glow notes hopping in a zigzag, high, low, high, one for
## each creature the spark visits. Firefly Swarm hops five times and adds a faint
## shimmer. Far Flicker leaps wide: a soft rising glide and two spaced, airy notes.
static func _firefly(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_far_flicker":
		var far: PackedFloat32Array = AudioSynth.buffer(0.42, r)
		AudioSynth.sweep(far, r, 0.0, 0.14, 600.0, 1500.0, 0.12, 9.0)
		AudioSynth.bell(far, r, 0.06, 1319.0, 0.13, 10.0)
		AudioSynth.bell(far, r, 0.17, 1760.0, 0.12, 10.0)
		AudioSynth.bell(far, r, 0.27, 1175.0, 0.1, 10.0)
		return AudioSynth.to_stream(far, r, false)
	if id == &"shot_firefly_swarm":
		var swarm: PackedFloat32Array = AudioSynth.buffer(0.34, r)
		var tones: Array[float] = [1319.0, 1760.0, 1175.0, 1568.0, 1397.0]
		for i: int in tones.size():
			AudioSynth.bell(swarm, r, 0.035 * float(i), tones[i], 0.1, 16.0)
		AudioSynth.partial(swarm, r, 0.0, 0.3, 2093.0, 0.04, 9.0, 200.0, false)
		AudioSynth.partial(swarm, r, 0.0, 0.3, 2105.0, 0.04, 9.0, 200.0, false)
		return AudioSynth.to_stream(swarm, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.26, r)
	AudioSynth.bell(buf, r, 0.0, 1319.0, 0.14, 15.0)
	AudioSynth.bell(buf, r, 0.045, 1760.0, 0.13, 15.0)
	AudioSynth.bell(buf, r, 0.09, 1175.0, 0.12, 15.0)
	return AudioSynth.to_stream(buf, r, false)


## The Tinker's Shed mends a tower: two tiny wooden taps and one soft high chime.
## A shed mends every second while something is damaged, so it stays small and is
## lighter than the repair sound, which answers a button the player pressed.
static func _mended() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.36, r)
	AudioSynth.noise(buf, r, 0.0, 0.02, 0.25, 0.3, 91)
	AudioSynth.sweep(buf, r, 0.0, 0.05, 420.0, 300.0, 0.35, 40.0)
	AudioSynth.noise(buf, r, 0.07, 0.02, 0.2, 0.3, 92)
	AudioSynth.sweep(buf, r, 0.07, 0.05, 460.0, 330.0, 0.3, 40.0)
	AudioSynth.bell(buf, r, 0.12, 1568.0, 0.15, 12.0)
	return AudioSynth.to_stream(buf, r, false)


## A Gnawler bites a tower: two quick small wooden nibbles, like a mouse at a
## crust. Higher and lighter than the thud of other hits, and no edge.
static func _tower_bitten() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.17, r)
	AudioSynth.noise(buf, r, 0.0, 0.02, 0.2, 0.25, 93)
	AudioSynth.sweep(buf, r, 0.0, 0.05, 330.0, 220.0, 0.45, 45.0)
	AudioSynth.noise(buf, r, 0.06, 0.02, 0.18, 0.25, 94)
	AudioSynth.sweep(buf, r, 0.06, 0.05, 360.0, 240.0, 0.4, 45.0)
	return AudioSynth.to_stream(buf, r, false)


## Rumblefoot stomps: a big, round, slow thump with a soft puff of dust, then a
## smaller second thump as the other foot settles and a low music box note. It
## plays once for a whole stomp, so it can be big and still gentle.
static func _tower_stomped() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.55, r)
	AudioSynth.sweep(buf, r, 0.0, 0.35, 120.0, 52.0, 0.8, 7.0)
	AudioSynth.sweep(buf, r, 0.0, 0.25, 240.0, 110.0, 0.22, 9.0)
	AudioSynth.noise(buf, r, 0.0, 0.3, 0.3, 0.08, 95)
	AudioSynth.sweep(buf, r, 0.16, 0.25, 95.0, 48.0, 0.4, 9.0)
	AudioSynth.noise(buf, r, 0.16, 0.14, 0.15, 0.08, 96)
	AudioSynth.music_box(buf, r, 0.2, AudioSynth.hz(48), 0.12, false)
	return AudioSynth.to_stream(buf, r, false)


# Regions 10 to 13 (Saltwind Heights, Heatherfold, Fairmeadow, Tenfords). Same gentle
# voice as the rest. Nothing here has a high edge or a hard click.

## Lighthouse beam: a warm glow note that rises a little, like a lamp coming up. It
## fires twice a second, so it is the softest shot. Storm Lamp adds a low, dull
## rumble under a deeper note. Sweeping Lamp glides up through two notes.
static func _lamp(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_storm_lamp":
		var storm: PackedFloat32Array = AudioSynth.buffer(0.24, r)
		AudioSynth.sweep(storm, r, 0.0, 0.2, 420.0, 520.0, 0.45, 14.0)
		AudioSynth.sweep(storm, r, 0.0, 0.2, 110.0, 80.0, 0.35, 14.0)
		AudioSynth.bell(storm, r, 0.02, 1175.0, 0.08, 14.0)
		return AudioSynth.to_stream(storm, r, false)
	if id == &"shot_sweeping_lamp":
		var sweeping: PackedFloat32Array = AudioSynth.buffer(0.2, r)
		AudioSynth.sweep(sweeping, r, 0.0, 0.09, 560.0, 700.0, 0.4, 18.0)
		AudioSynth.sweep(sweeping, r, 0.07, 0.11, 700.0, 840.0, 0.35, 18.0)
		return AudioSynth.to_stream(sweeping, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.14, r)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 620.0, 740.0, 0.45, 24.0)
	AudioSynth.partial(buf, r, 0.0, 0.12, 1240.0, 0.1, 30.0, 300.0, false)
	return AudioSynth.to_stream(buf, r, false)


## Woodpecker Post: a dry little wooden tap. Ironbeak taps deeper with a faint metal
## tick. Twin Beaks taps twice, the second a touch higher.
static func _peck(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_ironbeak":
		var iron: PackedFloat32Array = AudioSynth.buffer(0.13, r)
		AudioSynth.noise(iron, r, 0.0, 0.015, 0.3, 0.4, 101)
		AudioSynth.sweep(iron, r, 0.0, 0.07, 800.0, 450.0, 0.55, 45.0)
		AudioSynth.bell(iron, r, 0.0, 2093.0, 0.06, 40.0)
		return AudioSynth.to_stream(iron, r, false)
	if id == &"shot_twin_beaks":
		var twin: PackedFloat32Array = AudioSynth.buffer(0.17, r)
		AudioSynth.noise(twin, r, 0.0, 0.012, 0.28, 0.45, 102)
		AudioSynth.sweep(twin, r, 0.0, 0.05, 1050.0, 600.0, 0.45, 55.0)
		AudioSynth.noise(twin, r, 0.07, 0.012, 0.25, 0.45, 103)
		AudioSynth.sweep(twin, r, 0.07, 0.05, 1200.0, 680.0, 0.4, 55.0)
		return AudioSynth.to_stream(twin, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.1, r)
	AudioSynth.noise(buf, r, 0.0, 0.012, 0.35, 0.45, 104)
	AudioSynth.sweep(buf, r, 0.0, 0.06, 1100.0, 620.0, 0.5, 55.0)
	return AudioSynth.to_stream(buf, r, false)


## Nettle Hut: a tiny leafy prick, a breath of rustle and a pin of a note. Great
## Nettle is lower and the sting rings on a little. Nettle Patch pricks three times.
static func _prick(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_great_nettle":
		var great: PackedFloat32Array = AudioSynth.buffer(0.22, r)
		AudioSynth.noise(great, r, 0.0, 0.07, 0.3, 0.3, 105)
		AudioSynth.sweep(great, r, 0.0, 0.08, 700.0, 420.0, 0.4, 24.0)
		AudioSynth.bell(great, r, 0.03, 1568.0, 0.09, 18.0)
		return AudioSynth.to_stream(great, r, false)
	if id == &"shot_nettle_patch":
		var patch: PackedFloat32Array = AudioSynth.buffer(0.2, r)
		var tones: Array[float] = [1400.0, 1700.0, 1250.0]
		for i: int in tones.size():
			var at: float = 0.045 * float(i)
			AudioSynth.noise(patch, r, at, 0.025, 0.22, 0.4, 106 + i)
			AudioSynth.sweep(patch, r, at, 0.04, tones[i], tones[i] * 0.65, 0.3, 50.0)
		return AudioSynth.to_stream(patch, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.14, r)
	AudioSynth.noise(buf, r, 0.0, 0.04, 0.25, 0.35, 109)
	AudioSynth.sweep(buf, r, 0.0, 0.04, 1400.0, 900.0, 0.35, 50.0)
	AudioSynth.bell(buf, r, 0.02, 2349.0, 0.08, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## Dovecote: a soft flutter of wings and a low coo. It fires every two seconds, so it
## may be a little fuller than the quick shots. Royal Dovecote coos lower, with a
## small crown note. Dove Flock flutters and coos three times in a row.
static func _dove(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_royal_dovecote":
		var royal: PackedFloat32Array = AudioSynth.buffer(0.4, r)
		AudioSynth.noise(royal, r, 0.0, 0.12, 0.3, 0.12, 110)
		AudioSynth.sweep(royal, r, 0.03, 0.2, 380.0, 300.0, 0.45, 8.0)
		AudioSynth.sweep(royal, r, 0.03, 0.2, 760.0, 600.0, 0.07, 10.0)
		AudioSynth.bell(royal, r, 0.14, 1175.0, 0.1, 9.0)
		return AudioSynth.to_stream(royal, r, false)
	if id == &"shot_dove_flock":
		var flock: PackedFloat32Array = AudioSynth.buffer(0.4, r)
		var coos: Array[float] = [560.0, 500.0, 600.0]
		for i: int in coos.size():
			var at: float = 0.08 * float(i)
			AudioSynth.noise(flock, r, at, 0.07, 0.22, 0.12, 111 + i)
			AudioSynth.sweep(flock, r, at + 0.02, 0.1, coos[i], coos[i] * 0.84, 0.28, 14.0)
		return AudioSynth.to_stream(flock, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.36, r)
	AudioSynth.noise(buf, r, 0.0, 0.1, 0.3, 0.12, 114)
	AudioSynth.sweep(buf, r, 0.03, 0.14, 520.0, 430.0, 0.4, 9.0)
	AudioSynth.sweep(buf, r, 0.03, 0.14, 1040.0, 860.0, 0.06, 12.0)
	AudioSynth.sweep(buf, r, 0.17, 0.16, 480.0, 390.0, 0.35, 9.0)
	return AudioSynth.to_stream(buf, r, false)


## A Lobber's pebble lands on a tower: one low, dry tok and a tiny bounce.
static func _tower_pebbled() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.16, r)
	AudioSynth.noise(buf, r, 0.0, 0.03, 0.22, 0.25, 115)
	AudioSynth.sweep(buf, r, 0.0, 0.07, 200.0, 130.0, 0.5, 35.0)
	AudioSynth.sweep(buf, r, 0.08, 0.05, 520.0, 400.0, 0.14, 45.0)
	return AudioSynth.to_stream(buf, r, false)


## Cragback's boulder lands: one big round thump and a short low rumble, with a
## wooden creak above it. It is a boss throw, every four seconds at most.
static func _tower_boulder() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.sweep(buf, r, 0.0, 0.3, 150.0, 60.0, 0.8, 8.0)
	AudioSynth.sweep(buf, r, 0.05, 0.3, 80.0, 50.0, 0.3, 8.0)
	AudioSynth.noise(buf, r, 0.0, 0.2, 0.3, 0.1, 116)
	AudioSynth.sweep(buf, r, 0.02, 0.15, 300.0, 200.0, 0.14, 14.0)
	return AudioSynth.to_stream(buf, r, false)


## A decoy takes a hit: a soft cookie crunch with a pinch of sugar sparkle. It tells
## the player the Gingerbread House did its job.
static func _tower_crumbled() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.2, r)
	AudioSynth.noise(buf, r, 0.0, 0.025, 0.3, 0.55, 117)
	AudioSynth.noise(buf, r, 0.04, 0.03, 0.28, 0.5, 118)
	AudioSynth.noise(buf, r, 0.09, 0.03, 0.2, 0.5, 119)
	AudioSynth.sweep(buf, r, 0.0, 0.06, 300.0, 200.0, 0.3, 35.0)
	AudioSynth.bell(buf, r, 0.03, 2349.0, 0.07, 25.0)
	return AudioSynth.to_stream(buf, r, false)


## Candy cane thorns land on a biter: a tiny, bright tink, like a spoon on a cup.
static func _thorns() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.16, r)
	AudioSynth.noise(buf, r, 0.0, 0.01, 0.2, 0.6, 120)
	AudioSynth.bell(buf, r, 0.0, 2637.0, 0.16, 28.0)
	AudioSynth.bell(buf, r, 0.03, 3136.0, 0.09, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## A Popthorn bursts: a soft puff, a falling thud and three tiny spines flicking
## away. It also covers the hits on the towers it reaches, which are silent.
static func _burst() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.3, r)
	AudioSynth.noise(buf, r, 0.0, 0.1, 0.4, 0.15, 121)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 520.0, 200.0, 0.5, 20.0)
	AudioSynth.bell(buf, r, 0.04, 1760.0, 0.06, 30.0)
	AudioSynth.bell(buf, r, 0.07, 2093.0, 0.06, 30.0)
	AudioSynth.bell(buf, r, 0.1, 1568.0, 0.06, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## Boomtum bursts: a big round boom, a billow of dust and a low music box note
## settling. It plays once, for a boss.
static func _burst_big() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.6, r)
	AudioSynth.noise(buf, r, 0.0, 0.3, 0.45, 0.1, 122)
	AudioSynth.sweep(buf, r, 0.0, 0.3, 200.0, 70.0, 0.8, 8.0)
	AudioSynth.sweep(buf, r, 0.0, 0.15, 400.0, 150.0, 0.3, 14.0)
	AudioSynth.music_box(buf, r, 0.12, AudioSynth.hz(50), 0.12, false)
	for i: int in 4:
		AudioSynth.bell(buf, r, 0.06 + 0.035 * float(i), 1568.0 + 220.0 * float(i), 0.05, 30.0)
	return AudioSynth.to_stream(buf, r, false)


## A Cuckoo Clock holds the walkers: a small wooden door tick and two hollow falling
## notes, cu-coo. Never a bell, so it is not mistaken for a chime of the Lullaby Bell.
static func _held() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.015, 0.2, 0.3, 123)
	AudioSynth.sweep(buf, r, 0.01, 0.12, 988.0, 932.0, 0.4, 10.0)
	AudioSynth.sweep(buf, r, 0.01, 0.12, 1976.0, 1864.0, 0.06, 12.0)
	AudioSynth.sweep(buf, r, 0.17, 0.25, 784.0, 740.0, 0.4, 7.0)
	AudioSynth.sweep(buf, r, 0.17, 0.25, 1568.0, 1480.0, 0.06, 9.0)
	return AudioSynth.to_stream(buf, r, false)


## A stilted climber hops onto a gate: two soft wooden steps and a little rising
## hop. Not a crack, because the gate stays whole.
static func _climbed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.32, r)
	AudioSynth.noise(buf, r, 0.0, 0.02, 0.3, 0.3, 124)
	AudioSynth.sweep(buf, r, 0.0, 0.06, 250.0, 170.0, 0.45, 40.0)
	AudioSynth.noise(buf, r, 0.09, 0.02, 0.28, 0.3, 125)
	AudioSynth.sweep(buf, r, 0.09, 0.06, 330.0, 230.0, 0.4, 40.0)
	AudioSynth.sweep(buf, r, 0.14, 0.14, 300.0, 520.0, 0.12, 12.0)
	return AudioSynth.to_stream(buf, r, false)


## A Pickpocket gets away with gold: a quick swish, the jingle of a purse, and one
## small, low, sorry bump. Gentle, but unlike any other sound, so the player knows.
static func _stolen() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.55, r)
	AudioSynth.noise(buf, r, 0.0, 0.12, 0.15, 0.1, 126)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 300.0, 800.0, 0.15, 7.0)
	var tones: Array[float] = [2349.0, 2794.0, 2093.0, 2637.0]
	for i: int in tones.size():
		AudioSynth.bell(buf, r, 0.1 + 0.04 * float(i), tones[i], 0.14, 16.0)
	AudioSynth.sweep(buf, r, 0.3, 0.15, 260.0, 160.0, 0.35, 14.0)
	return AudioSynth.to_stream(buf, r, false)


## A creature popped inside a Wishing Well's ring: the usual puff, with two quick
## round coin notes on top.
static func _defeated_coins() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.noise(buf, r, 0.0, 0.22, 0.4, 0.12, 11)
	AudioSynth.bell(buf, r, 0.03, 1568.0, 0.13, 11.0)
	AudioSynth.bell(buf, r, 0.09, 2093.0, 0.1, 10.0)
	AudioSynth.bell(buf, r, 0.07, 2637.0, 0.1, 16.0)
	AudioSynth.bell(buf, r, 0.12, 3136.0, 0.08, 16.0)
	return AudioSynth.to_stream(buf, r, false)


## A Drumkin arrives with two soft drum taps. Boomtum arrives with two deep ones.
static func _spawned_drum(boss: bool) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if boss:
		var big: PackedFloat32Array = AudioSynth.buffer(0.6, r)
		AudioSynth.noise(big, r, 0.0, 0.1, 0.25, 0.08, 127)
		AudioSynth.sweep(big, r, 0.0, 0.3, 110.0, 55.0, 0.8, 9.0)
		AudioSynth.sweep(big, r, 0.22, 0.3, 95.0, 50.0, 0.6, 9.0)
		return AudioSynth.to_stream(big, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.3, r)
	AudioSynth.noise(buf, r, 0.0, 0.02, 0.2, 0.1, 128)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 160.0, 90.0, 0.5, 25.0)
	AudioSynth.sweep(buf, r, 0.12, 0.1, 190.0, 110.0, 0.4, 25.0)
	return AudioSynth.to_stream(buf, r, false)


# Regions 14 and 15 (Breezy Downs, Blossomvale). Same gentle voice as the rest. A drop,
# a nip and a grab are low and dull, a kite is airy, a fox lands on soft paws.

## Kite Post: a breath of wind, a thin line lifting and one faint high note, like a kite
## catching a gust. Box Kite is wider and lower, a big soft flap of cloth. Kite Train
## flutters three small paper ticks in a row.
static func _kite(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_box_kite":
		var box: PackedFloat32Array = AudioSynth.buffer(0.38, r)
		AudioSynth.breath(box, r, 0.0, 0.3, 0.3, 0.14, 130, 0.3)
		AudioSynth.sweep(box, r, 0.0, 0.2, 260.0, 480.0, 0.3, 9.0)
		AudioSynth.sweep(box, r, 0.06, 0.2, 520.0, 380.0, 0.12, 10.0)
		AudioSynth.bell(box, r, 0.1, 988.0, 0.07, 12.0)
		return AudioSynth.to_stream(box, r, false)
	if id == &"shot_kite_train":
		var train: PackedFloat32Array = AudioSynth.buffer(0.22, r)
		var tones: Array[float] = [760.0, 900.0, 1040.0]
		for i: int in tones.size():
			var at: float = 0.05 * float(i)
			AudioSynth.noise(train, r, at, 0.03, 0.2, 0.3, 131 + i)
			AudioSynth.sweep(train, r, at, 0.045, tones[i], tones[i] * 1.3, 0.25, 40.0)
		return AudioSynth.to_stream(train, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.26, r)
	AudioSynth.breath(buf, r, 0.0, 0.2, 0.25, 0.14, 134, 0.3)
	AudioSynth.sweep(buf, r, 0.0, 0.14, 420.0, 760.0, 0.3, 14.0)
	AudioSynth.bell(buf, r, 0.07, 1319.0, 0.06, 18.0)
	return AudioSynth.to_stream(buf, r, false)


## Fox Den pounce: a quick soft rise as the fox springs and a padded landing, a dull
## pat, no claws. Silver Fox lands deeper with a faint silver shimmer. Leaping Fox
## springs higher, so its rise is longer, and it lands with a small chime for the leap.
static func _pounce(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_leaping_fox":
		var leap: PackedFloat32Array = AudioSynth.buffer(0.34, r)
		AudioSynth.breath(leap, r, 0.0, 0.14, 0.18, 0.12, 135, 0.6)
		AudioSynth.sweep(leap, r, 0.0, 0.15, 280.0, 700.0, 0.22, 10.0)
		AudioSynth.sweep(leap, r, 0.15, 0.1, 230.0, 120.0, 0.5, 26.0)
		AudioSynth.noise(leap, r, 0.15, 0.04, 0.2, 0.2, 136)
		AudioSynth.bell(leap, r, 0.14, 1568.0, 0.07, 16.0)
		return AudioSynth.to_stream(leap, r, false)
	if id == &"shot_silver_fox":
		var silver: PackedFloat32Array = AudioSynth.buffer(0.3, r)
		AudioSynth.sweep(silver, r, 0.0, 0.07, 240.0, 420.0, 0.2, 12.0)
		AudioSynth.sweep(silver, r, 0.07, 0.12, 190.0, 90.0, 0.6, 22.0)
		AudioSynth.noise(silver, r, 0.07, 0.05, 0.2, 0.2, 137)
		AudioSynth.bell(silver, r, 0.08, 1319.0, 0.07, 14.0)
		AudioSynth.bell(silver, r, 0.12, 1976.0, 0.05, 16.0)
		return AudioSynth.to_stream(silver, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.2, r)
	AudioSynth.sweep(buf, r, 0.0, 0.06, 300.0, 520.0, 0.2, 14.0)
	AudioSynth.sweep(buf, r, 0.06, 0.1, 210.0, 110.0, 0.5, 26.0)
	AudioSynth.noise(buf, r, 0.06, 0.04, 0.18, 0.2, 138)
	return AudioSynth.to_stream(buf, r, false)


## A Dropper lets go of a stone: a soft falling whistle and a dull plop with a tiny
## bounce. Small and round, like a pebble into a pillow.
static func _tower_dropped() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.3, r)
	AudioSynth.sweep(buf, r, 0.0, 0.1, 720.0, 320.0, 0.1, 9.0)
	AudioSynth.sweep(buf, r, 0.09, 0.1, 190.0, 100.0, 0.5, 24.0)
	AudioSynth.noise(buf, r, 0.09, 0.04, 0.2, 0.2, 139)
	AudioSynth.sweep(buf, r, 0.2, 0.05, 420.0, 330.0, 0.1, 40.0)
	return AudioSynth.to_stream(buf, r, false)


## Squallwing's sack empties over every tower in reach: a gust of wind, a falling
## rustle and one big, dull, round thump with a low music box note under it. One
## sound for the whole drop, every five seconds at most.
static func _tower_squalled() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.55, r)
	AudioSynth.breath(buf, r, 0.0, 0.25, 0.3, 0.15, 140, 0.4)
	AudioSynth.sweep(buf, r, 0.0, 0.2, 600.0, 260.0, 0.12, 6.0)
	AudioSynth.sweep(buf, r, 0.17, 0.3, 135.0, 55.0, 0.8, 8.0)
	AudioSynth.sweep(buf, r, 0.17, 0.2, 270.0, 120.0, 0.2, 12.0)
	AudioSynth.noise(buf, r, 0.17, 0.2, 0.3, 0.1, 141)
	AudioSynth.noise(buf, r, 0.3, 0.1, 0.12, 0.2, 142)
	AudioSynth.music_box(buf, r, 0.22, AudioSynth.hz(46), 0.12, false)
	return AudioSynth.to_stream(buf, r, false)


## A Goldnose bites the costliest tower: a sniff, one soft round chomp and a tiny
## gold tink. Lower and rounder than a Gnawler's nibble.
static func _tower_nipped() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.22, r)
	AudioSynth.breath(buf, r, 0.0, 0.07, 0.1, 0.3, 143, 0.7)
	AudioSynth.noise(buf, r, 0.06, 0.03, 0.22, 0.25, 144)
	AudioSynth.sweep(buf, r, 0.06, 0.07, 250.0, 140.0, 0.5, 30.0)
	AudioSynth.bell(buf, r, 0.08, 1976.0, 0.07, 26.0)
	return AudioSynth.to_stream(buf, r, false)


## Grabblepaws grabs a tower: a soft rising "hup", two big padded pats and a low
## rubbery squeeze. Heavy, but all pillow and no edge. A boss move, every three seconds.
static func _tower_grabbed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	AudioSynth.sweep(buf, r, 0.0, 0.12, 180.0, 330.0, 0.25, 12.0)
	AudioSynth.sweep(buf, r, 0.1, 0.2, 110.0, 55.0, 0.75, 11.0)
	AudioSynth.noise(buf, r, 0.1, 0.12, 0.25, 0.1, 145)
	AudioSynth.sweep(buf, r, 0.22, 0.2, 95.0, 50.0, 0.5, 11.0)
	AudioSynth.noise(buf, r, 0.22, 0.08, 0.15, 0.1, 146)
	AudioSynth.sweep(buf, r, 0.3, 0.18, 150.0, 210.0, 0.14, 8.0)
	AudioSynth.music_box(buf, r, 0.12, AudioSynth.hz(45), 0.1, false)
	return AudioSynth.to_stream(buf, r, false)


## A hushed creature loses an attack: a quiet, breathy "shh" that swells and fades.
## No pitch, no bell, so it reads as a whisper and not as a tone. It repeats while
## hushed creatures stand in a Library's ring, so it is faint and spaced.
static func _hushed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.36, r)
	AudioSynth.breath(buf, r, 0.0, 0.32, 0.4, 0.42, 147, 0.35)
	AudioSynth.breath(buf, r, 0.02, 0.3, 0.15, 0.18, 148, 0.35)
	return AudioSynth.to_stream(buf, r, false)


# Region 16 (Dawnreach). The same gentle voice. A crow is a cozy sing-song, never a
# screech, and the finale's sounds are low and soft.

## One soft bird note that glides from f0 to f1: a round sine with a quiet second
## partial and a slightly detuned twin, so it warbles a little like a throat.
static func _cluck(buf: PackedFloat32Array, rate: int, start: float, length: float, f0: float, f1: float, amp: float) -> void:
	var decay: float = 3.2 / length
	AudioSynth.sweep(buf, rate, start, length, f0, f1, amp, decay)
	AudioSynth.sweep(buf, rate, start, length, f0 * 1.011, f1 * 1.011, amp * 0.5, decay)
	AudioSynth.sweep(buf, rate, start, length, f0 * 2.0, f1 * 2.0, amp * 0.22, decay * 1.3)


## The little hop off at the end of a crow: a soft rising spring and a puff of dust.
static func _hop(buf: PackedFloat32Array, rate: int, start: float, seed_value: int) -> void:
	AudioSynth.sweep(buf, rate, start, 0.08, 260.0, 470.0, 0.14, 22.0)
	AudioSynth.breath(buf, rate, start + 0.02, 0.1, 0.14, 0.2, seed_value, 0.4)


## The Rooster Coop sends a walker home: a short cozy crow, "cock-a-doo", and a small
## hop off. The Loud Rooster is bigger and lower and holds its note. The Dawn Chorus is
## three voices a little apart, on a major chord. Nobody is hurt, so it is all warmth.
## Crows are rare but a big wave has many coops, so each stays soft.
static func _crow(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"sent_home_loud":
		var loud: PackedFloat32Array = AudioSynth.buffer(0.64, r)
		_cluck(loud, r, 0.0, 0.09, 380.0, 540.0, 0.3)
		_cluck(loud, r, 0.11, 0.32, 600.0, 400.0, 0.32)
		AudioSynth.sweep(loud, r, 0.0, 0.3, 150.0, 120.0, 0.1, 9.0)
		_hop(loud, r, 0.46, 152)
		return AudioSynth.to_stream(loud, r, false)
	if id == &"sent_home_chorus":
		var chorus: PackedFloat32Array = AudioSynth.buffer(0.62, r)
		var ratios: Array[float] = [1.0, 1.26, 1.5]
		for i: int in ratios.size():
			var at: float = 0.05 * float(i)
			_cluck(chorus, r, at, 0.07, 450.0 * ratios[i], 630.0 * ratios[i], 0.15)
			_cluck(chorus, r, at + 0.09, 0.26, 680.0 * ratios[i], 500.0 * ratios[i], 0.16)
		_hop(chorus, r, 0.46, 153)
		return AudioSynth.to_stream(chorus, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.5, r)
	_cluck(buf, r, 0.0, 0.07, 500.0, 700.0, 0.28)
	_cluck(buf, r, 0.09, 0.22, 760.0, 560.0, 0.3)
	_hop(buf, r, 0.34, 154)
	return AudioSynth.to_stream(buf, r, false)


## A Treehouse throws an acorn: a soft wooden "pok", a short round note with a hollow
## knock above it and a leaf rustle. The Mighty Oak throws a big one, deeper and
## rounder with a low thump. The Acorn Storm throws three times as often, so its pop
## is the tiniest and the quietest.
static func _acorn(id: StringName) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	if id == &"shot_mighty_oak":
		var oak: PackedFloat32Array = AudioSynth.buffer(0.34, r)
		AudioSynth.sweep(oak, r, 0.0, 0.12, 360.0, 170.0, 0.6, 16.0)
		AudioSynth.sweep(oak, r, 0.0, 0.14, 95.0, 60.0, 0.3, 14.0)
		AudioSynth.noise(oak, r, 0.0, 0.025, 0.2, 0.3, 155)
		AudioSynth.breath(oak, r, 0.04, 0.22, 0.1, 0.15, 156, 0.3)
		AudioSynth.bell(oak, r, 0.05, 659.0, 0.06, 16.0)
		return AudioSynth.to_stream(oak, r, false)
	if id == &"shot_acorn_storm":
		var storm: PackedFloat32Array = AudioSynth.buffer(0.14, r)
		AudioSynth.sweep(storm, r, 0.0, 0.06, 780.0, 480.0, 0.4, 36.0)
		AudioSynth.partial(storm, r, 0.0, 0.08, 1500.0, 0.07, 55.0, 400.0, false)
		AudioSynth.noise(storm, r, 0.0, 0.01, 0.1, 0.3, 157)
		return AudioSynth.to_stream(storm, r, false)
	var buf: PackedFloat32Array = AudioSynth.buffer(0.22, r)
	AudioSynth.sweep(buf, r, 0.0, 0.08, 620.0, 360.0, 0.5, 28.0)
	AudioSynth.partial(buf, r, 0.0, 0.1, 1050.0, 0.1, 40.0, 400.0, false)
	AudioSynth.noise(buf, r, 0.0, 0.015, 0.14, 0.3, 158)
	AudioSynth.breath(buf, r, 0.04, 0.16, 0.07, 0.2, 159, 0.3)
	return AudioSynth.to_stream(buf, r, false)


## A Fluffle fluffs back to full health: a light feathery puff that swells and fades,
## a faint rising airy note under it, and one tiny seed glint. Higher and lighter than
## the library's shh, which is a plain breath with no note. A big meadow has many
## Fluffles, so it is faint.
static func _fluffed() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.4, r)
	AudioSynth.breath(buf, r, 0.0, 0.34, 0.3, 0.5, 160, 0.4)
	AudioSynth.breath(buf, r, 0.03, 0.3, 0.12, 0.25, 161, 0.45)
	AudioSynth.sweep(buf, r, 0.04, 0.26, 700.0, 1000.0, 0.05, 6.0)
	AudioSynth.bell(buf, r, 0.14, 1760.0, 0.04, 14.0)
	return AudioSynth.to_stream(buf, r, false)


## Old Midnight wraps itself in night: a slow soft fall of a low note, a dusk breath,
## and three small glints sinking like cream dots in its coat. The cloak lifting is the
## same thing the other way: a note that swells up, a breath, glints rising.
static func _midnight_cloak(lifting: bool) -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.8, r)
	var glints: Array[int] = [76, 72, 69]
	if lifting:
		glints = [69, 72, 76]
		AudioSynth.partial(buf, r, 0.0, 0.6, 165.0, 0.3, 4.0, 6.0, false)
		AudioSynth.partial(buf, r, 0.0, 0.6, 330.0, 0.12, 4.5, 6.0, false)
		AudioSynth.breath(buf, r, 0.0, 0.55, 0.2, 0.08, 162, 0.55)
	else:
		AudioSynth.sweep(buf, r, 0.0, 0.6, 330.0, 150.0, 0.3, 4.5)
		AudioSynth.sweep(buf, r, 0.0, 0.6, 165.0, 75.0, 0.18, 4.5)
		AudioSynth.breath(buf, r, 0.0, 0.55, 0.2, 0.08, 163, 0.3)
	for i: int in glints.size():
		AudioSynth.music_box(buf, r, 0.08 + 0.14 * float(i), AudioSynth.hz(glints[i] + 12), 0.07, false)
	return AudioSynth.to_stream(buf, r, false)


## Old Midnight calls its Fluffles: a deep, sleepy "hoo-hoo" of two low notes and two
## soft feathery puffs, as the two little ones appear 0.3 s apart. It is the finale's
## voice, so it has a little character, and it stays low and gentle.
static func _midnight_call() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.9, r)
	AudioSynth.partial(buf, r, 0.0, 0.4, 196.0, 0.3, 5.0, 16.0, false)
	AudioSynth.partial(buf, r, 0.0, 0.4, 392.0, 0.08, 6.0, 16.0, false)
	AudioSynth.partial(buf, r, 0.3, 0.5, 174.6, 0.3, 4.5, 16.0, false)
	AudioSynth.partial(buf, r, 0.3, 0.5, 349.2, 0.08, 5.5, 16.0, false)
	AudioSynth.breath(buf, r, 0.38, 0.3, 0.22, 0.5, 164, 0.4)
	AudioSynth.breath(buf, r, 0.68, 0.2, 0.2, 0.5, 165, 0.4)
	AudioSynth.bell(buf, r, 0.5, 1760.0, 0.04, 14.0)
	AudioSynth.bell(buf, r, 0.72, 2093.0, 0.04, 14.0)
	return AudioSynth.to_stream(buf, r, false)


## Old Midnight stomps every tower in reach: a big round slow thump like Rumblefoot's
## but deeper and softer, a small second thump, and two falling lullaby notes instead
## of a music box tap. One sound for the whole stomp, every six seconds at most.
static func _tower_midnight() -> AudioStreamWAV:
	var r: int = AudioSynth.EFFECT_RATE
	var buf: PackedFloat32Array = AudioSynth.buffer(0.65, r)
	AudioSynth.sweep(buf, r, 0.0, 0.4, 105.0, 45.0, 0.8, 6.5)
	AudioSynth.sweep(buf, r, 0.0, 0.25, 210.0, 95.0, 0.2, 9.0)
	AudioSynth.noise(buf, r, 0.0, 0.3, 0.25, 0.07, 166)
	AudioSynth.sweep(buf, r, 0.2, 0.25, 85.0, 42.0, 0.35, 9.0)
	AudioSynth.noise(buf, r, 0.2, 0.14, 0.12, 0.07, 167)
	AudioSynth.music_box(buf, r, 0.22, AudioSynth.hz(55), 0.1, false)
	AudioSynth.music_box(buf, r, 0.36, AudioSynth.hz(50), 0.09, false)
	return AudioSynth.to_stream(buf, r, false)
