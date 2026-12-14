class_name GameSfx
extends RefCounted
## Every sound of the game, made in code: brick clicks, toy shots, bug pops and a small
## music box tune. Sounds that can fire many times per frame are rate limited.

const MIX_RATE: int = 22050
const GAP_MSEC: Dictionary[StringName, int] = {
	&"shot_soldier": 70,
	&"shot_robot": 140,
	&"shot_water": 110,
	&"shot_plane": 130,
	&"shot_marble": 130,
	&"shot_top": 170,
	&"shot_drum": 220,
	&"shot_jack": 160,
	&"shot_clay": 140,
	&"shot_lens": 260,
	&"shot_train": 300,
	&"shot_paint": 170,
	&"shot_doll": 120,
	&"shot_frog": 200,
	&"gulp": 110,
	&"bang": 90,
	&"shell": 80,
	&"impact": 80,
	&"pop_pip": 60,
	&"pop_tick": 60,
	&"pop_puff": 80,
	&"pop_crack": 70,
	&"pop_buzz": 90,
	&"pop_squish": 80,
	&"pop_zip": 80,
	&"ram": 90,
	&"splat": 90,
	&"pipe": 120,
	&"leak": 120,
	&"coin": 60,
}
## The sounds of a fight step back when many play at once: a late wave at double speed must
## not become a wall of noise. Every one of them adds to the crowd, the crowd fades by itself.
const CROWD_STEP: float = 0.11
const CROWD_FADE: float = 1.3
const CROWD_DB: float = -9.0
## What a phone does with its vibrator next to a sound.
const HAPTICS: Dictionary[StringName, Haptics.Kind] = {
	&"brick_pick": Haptics.Kind.TICK,
	&"brick_rotate": Haptics.Kind.TICK,
	&"brick_snap": Haptics.Kind.LIGHT,
	&"brick_bad": Haptics.Kind.MEDIUM,
	&"toy_place": Haptics.Kind.LIGHT,
	&"toy_upgrade": Haptics.Kind.LIGHT,
	&"sticker": Haptics.Kind.LIGHT,
	&"leak": Haptics.Kind.HEAVY,
	&"win": Haptics.Kind.HEAVY,
	&"lose": Haptics.Kind.HEAVY,
}
## The tune: semitone offsets from C5 per eighth note, -99 is a rest.
const TUNE: PackedInt32Array = [
	0,
	4,
	7,
	12,
	7,
	4,
	9,
	7,
	5,
	9,
	12,
	17,
	12,
	9,
	7,
	-99,
	2,
	5,
	9,
	14,
	9,
	5,
	7,
	4,
	0,
	4,
	7,
	12,
	11,
	7,
	12,
	-99,
]
const NOTE_SECONDS: float = 0.27
## The kitchen hops along in a minor key, a little faster.
const KITCHEN_TUNE: PackedInt32Array = [
	-3,
	-99,
	4,
	0,
	9,
	-99,
	7,
	4,
	-5,
	-99,
	2,
	-1,
	7,
	-99,
	5,
	2,
	-7,
	-99,
	0,
	-3,
	5,
	-99,
	9,
	5,
	-8,
	-1,
	4,
	8,
	11,
	8,
	4,
	-99,
]
const KITCHEN_NOTE_SECONDS: float = 0.23

static var _registered: bool = false
## How loud it is already, 0 to 1.
static var _crowd: float = 0.0
static var _crowd_msec: int = 0
## The thread that makes the voices, -1 when they are registered.
static var _voices_task: int = -1
static var _voices: Dictionary[StringName, AudioStreamWAV] = {}
static var _last_msec: Dictionary[StringName, int] = {}
static var _music: Dictionary[int, AudioStreamWAV] = {}


static func register() -> void:
	if _registered:
		return
	_registered = true
	# The voices of toys and bugs take a moment on a phone and nobody needs them in the menu.
	_voices_task = WorkerThreadPool.add_task(_make_voices)
	var t: Callable = SfxSynth.tone
	Audio.register(&"brick_pick", SfxSynth.tone(520.0, 700.0, 0.06, 0.25))
	Audio.register(&"brick_move", SfxSynth.tone(900.0, 820.0, 0.025, 0.1))
	Audio.register(&"brick_rotate", SfxSynth.tone(640.0, 880.0, 0.07, 0.22, 0.1))
	Audio.register(
		&"brick_snap",
		mix([t.call(1900.0, 700.0, 0.03, 0.5, 0.55, 3), t.call(210.0, 120.0, 0.11, 0.55)])
	)
	Audio.register(&"brick_bad", SfxSynth.tone(190.0, 130.0, 0.16, 0.34, 0.2))
	Audio.register(
		&"toy_place", mix([t.call(700.0, 1050.0, 0.1, 0.3), t.call(260.0, 180.0, 0.09, 0.4)])
	)
	Audio.register(
		&"toy_upgrade", mix([t.call(660.0, 990.0, 0.16, 0.26), t.call(990.0, 1480.0, 0.24, 0.2)])
	)
	Audio.register(&"toy_sell", SfxSynth.tone(880.0, 440.0, 0.16, 0.26))
	Audio.register(&"splat", SfxSynth.tone(280.0, 80.0, 0.13, 0.34, 0.5, 29))
	Audio.register(&"ram", SfxSynth.tone(230.0, 90.0, 0.09, 0.3, 0.35, 31))
	Audio.register(&"pipe", SfxSynth.tone(260.0, 620.0, 0.12, 0.12, 0.1))
	Audio.register(&"bang", SfxSynth.tone(520.0, 70.0, 0.2, 0.42, 0.7, 19))
	Audio.register(
		&"stomp", mix([t.call(90.0, 38.0, 0.42, 0.6, 0.1), t.call(300.0, 60.0, 0.2, 0.35, 0.8, 23)])
	)
	Audio.register(
		&"bark",
		chain([t.call(420.0, 240.0, 0.09, 0.4, 0.3, 25), t.call(460.0, 230.0, 0.12, 0.4, 0.3)])
	)
	Audio.register(
		&"belts",
		chain([t.call(330.0, 440.0, 0.12, 0.25, 0.3), t.call(440.0, 330.0, 0.2, 0.25, 0.3)])
	)
	Audio.register(&"impact", SfxSynth.tone(160.0, 60.0, 0.16, 0.4, 0.4, 13))
	Audio.register(&"leak", SfxSynth.tone(330.0, 150.0, 0.28, 0.4, 0.05))
	Audio.register(&"coin", SfxSynth.tone(1320.0, 1980.0, 0.09, 0.2))
	Audio.register(
		&"wave_start", mix([t.call(392.0, 392.0, 0.16, 0.3), t.call(523.0, 523.0, 0.36, 0.3)])
	)
	Audio.register(
		&"wave_clear",
		chain(
			[
				t.call(523.0, 523.0, 0.1, 0.3),
				t.call(659.0, 659.0, 0.1, 0.3),
				t.call(784.0, 784.0, 0.3, 0.3)
			]
		)
	)
	Audio.register(
		&"sticker", chain([t.call(784.0, 784.0, 0.08, 0.28), t.call(1175.0, 1175.0, 0.26, 0.28)])
	)
	Audio.register(&"star", SfxSynth.tone(1047.0, 1568.0, 0.2, 0.3))
	Audio.register(
		&"win",
		chain(
			[
				t.call(523.0, 523.0, 0.14, 0.3),
				t.call(659.0, 659.0, 0.14, 0.3),
				t.call(784.0, 784.0, 0.14, 0.3),
				t.call(1047.0, 1047.0, 0.6, 0.32)
			]
		)
	)
	Audio.register(
		&"lose",
		chain(
			[
				t.call(392.0, 370.0, 0.22, 0.3),
				t.call(311.0, 294.0, 0.22, 0.3),
				t.call(233.0, 196.0, 0.6, 0.32)
			]
		)
	)


## Plays a game sound unless the same one played a moment ago.
static func play(sound: StringName, pitch_variation: float = 0.05) -> void:
	register()
	var now: int = Time.get_ticks_msec()
	if GAP_MSEC.has(sound):
		var last: int = _last_msec.get(sound, -1000)
		if now - last < GAP_MSEC[sound]:
			return
		_last_msec[sound] = now
	if not Audio.has_sound(sound):
		_take_voices()
	Audio.play_sfx(sound, pitch_variation, _crowd_volume(sound, now))
	if HAPTICS.has(sound):
		Haptics.play(HAPTICS[sound])


static func _make_voices() -> void:
	_voices = ToyRoomSounds.all()


## Waits for the thread, which is long done when the first wave starts.
static func _take_voices() -> void:
	if _voices_task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_voices_task)
	_voices_task = -1
	for sound: StringName in _voices:
		Audio.register(sound, _voices[sound])
	_voices.clear()


## Decibels taken off a sound of the fight while the crowd is loud.
static func _crowd_volume(sound: StringName, now: int) -> float:
	_crowd = maxf(_crowd - float(now - _crowd_msec) * 0.001 * CROWD_FADE, 0.0)
	_crowd_msec = now
	if not GAP_MSEC.has(sound) or sound == &"leak":
		return 0.0
	var quieter: float = CROWD_DB * _crowd
	_crowd = minf(_crowd + CROWD_STEP, 1.0)
	return quieter


static func start_music(room: int = RoomCatalog.Room.BEDROOM) -> void:
	if not _music.has(room):
		_music[room] = make_music(room)
	Audio.play_music(_music[room])


## Sounds on top of each other.
static func mix(parts: Array) -> AudioStreamWAV:
	var longest: int = 0
	var all: Array[PackedByteArray] = []
	for part: Variant in parts:
		var wave: AudioStreamWAV = part
		var rate_step: int = 2 if wave.mix_rate > MIX_RATE else 1
		all.append(_resample(wave.data, rate_step))
		longest = maxi(longest, all[all.size() - 1].size())
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(longest)
	@warning_ignore("integer_division")
	for frame: int in longest / 2:
		var sum: int = 0
		for data: PackedByteArray in all:
			if frame * 2 < data.size():
				sum += data.decode_s16(frame * 2)
		bytes.encode_s16(frame * 2, clampi(sum, -32767, 32767))
	return _stream(bytes)


## Sounds one after another.
static func chain(parts: Array) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	for part: Variant in parts:
		var wave: AudioStreamWAV = part
		var data: PackedByteArray = _resample(wave.data, 2 if wave.mix_rate > MIX_RATE else 1)
		# Notes overlap a little so the tail of one rings into the next.
		bytes.append_array(data.slice(0, int(float(data.size()) * 0.8) & ~1))
	return _stream(bytes)


static func _resample(data: PackedByteArray, step: int) -> PackedByteArray:
	if step <= 1:
		return data
	var result: PackedByteArray = PackedByteArray()
	@warning_ignore("integer_division")
	var frames: int = data.size() / 2 / step
	result.resize(frames * 2)
	for frame: int in frames:
		result.encode_s16(frame * 2, data.decode_s16(frame * 2 * step))
	return result


static func _stream(bytes: PackedByteArray) -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	return stream


## A quiet music box loop: plucked sine notes with a soft octave.
static func make_music(room: int = RoomCatalog.Room.BEDROOM) -> AudioStreamWAV:
	var kitchen: bool = room == RoomCatalog.Room.KITCHEN
	var tune: PackedInt32Array = KITCHEN_TUNE if kitchen else TUNE
	var seconds: float = KITCHEN_NOTE_SECONDS if kitchen else NOTE_SECONDS
	var note_frames: int = int(seconds * float(MIX_RATE))
	var total: int = note_frames * tune.size()
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(total)
	var ring: int = note_frames * 4
	for note: int in tune.size():
		if tune[note] == -99:
			continue
		var freq: float = 523.25 * pow(2.0, float(tune[note]) / 12.0)
		var bass: bool = note % 4 == 0
		var start: int = note * note_frames
		for frame: int in ring:
			var time: float = float(frame) / float(MIX_RATE)
			var envelope: float = exp(-time * 5.0) * minf(float(frame) / 40.0, 1.0)
			var value: float = sin(TAU * freq * time) * 0.5 + sin(TAU * freq * 2.0 * time) * 0.14
			if bass:
				value += sin(TAU * freq * 0.25 * time) * 0.4
			samples[(start + frame) % total] += value * envelope * 0.2
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(total * 2)
	for frame: int in total:
		bytes.encode_s16(frame * 2, int(clampf(samples[frame], -1.0, 1.0) * 32767.0))
	var stream: AudioStreamWAV = _stream(bytes)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	# The last frame, not the frame count: Godot also reads the frame at loop_end, and one
	# past the buffer crashes on Android.
	stream.loop_end = total - 1
	return stream
