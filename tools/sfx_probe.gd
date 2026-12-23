extends Node
## Measures the sounds without listening: peak, length, clipped samples and silence at the end
## of every sound, and what the speaker gets when many bugs pop at once. The fight is mixed
## offline the way the game plays it: GameSfx's gate, its pooled players and which sounds they
## leave out when all of them are busy, the volume the gate gives.
##   godot --headless --path . -- --sfx-probe

const RATE: int = 22050
const PLAYERS: int = 14
## A sound cut with more than this share of it left counts as cut off.
const CUT_SHARE: float = 0.25

## Set by DevTools from --sfx-probe.
var argument: String = ""
var _sounds: Dictionary[StringName, PackedFloat32Array] = {}


func _ready() -> void:
	var streams: Dictionary[StringName, AudioStreamWAV] = GameSfx.basics()
	var voices: Dictionary[StringName, AudioStreamWAV] = ToyRoomSounds.all()
	for sound: StringName in voices:
		streams[sound] = voices[sound]
	print("sound                peak  clipped  ms   end")
	var names: Array[StringName] = streams.keys()
	names.sort_custom(func(a: StringName, b: StringName) -> bool: return str(a) < str(b))
	var loudest: float = 0.0
	for sound: StringName in names:
		var samples: PackedFloat32Array = _samples(streams[sound])
		_sounds[sound] = samples
		var peak: float = 0.0
		var clipped: int = 0
		for value: float in samples:
			peak = maxf(peak, absf(value))
			clipped += int(absf(value) >= 0.9999)
		loudest = maxf(loudest, peak)
		var end: float = absf(samples[samples.size() - 1])
		print(
			"%-20s %.2f  %7d  %4d  %.3f" % [sound, peak, clipped, samples.size() * 1000 / RATE, end]
		)
	print("loudest single sound: %.2f" % loudest)
	_scene("50 bugs pop in one tick, after a firecracker", _burst())
	_scene("50 bugs pop over a second at 3x, eight toys firing", _stream())
	_scene("a boss pops among 20 bugs, the wave is cleared", _boss())
	get_tree().quit(0)


## Start times in milliseconds and sound names, in the order the game would play them.
func _burst() -> Array:
	var plays: Array = [[0, &"bang"]]
	var kinds: Array[int] = _crowd_kinds()
	for index: int in 50:
		plays.append([0, ToyRoomSounds.pop_of(kinds[index % kinds.size()])])
	return plays


func _stream() -> Array:
	var plays: Array = []
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var kinds: Array[int] = _crowd_kinds()
	var toys: Array[StringName] = [
		&"shot_soldier",
		&"shot_soldier",
		&"shot_water",
		&"shot_marble",
		&"shot_plane",
		&"shot_top",
		&"shot_robot",
		&"shot_drum"
	]
	var popped: int = 0
	for frame: int in 60:
		var now: int = frame * 16
		for toy: StringName in toys:
			if rng.randf() < 0.3:
				plays.append([now, toy])
				plays.append([now, &"impact"])
		var pops: int = 50 * (frame + 1) / 60 - popped
		for index: int in pops:
			plays.append([now, ToyRoomSounds.pop_of(kinds[(popped + index) % kinds.size()])])
		popped += pops
	return plays


func _boss() -> Array:
	var plays: Array = [[0, &"boss_pop"]]
	var kinds: Array[int] = _crowd_kinds()
	for index: int in 20:
		plays.append([index * 8, ToyRoomSounds.pop_of(kinds[index % kinds.size()])])
	plays.append([300, &"wave_clear"])
	return plays


func _crowd_kinds() -> Array[int]:
	return [
		EnemyCatalog.Kind.ANT,
		EnemyCatalog.Kind.SPIDER,
		EnemyCatalog.Kind.BEETLE,
		EnemyCatalog.Kind.BUNNY,
		EnemyCatalog.Kind.WASP,
		EnemyCatalog.Kind.SNAIL,
	]


func _scene(title: String, plays: Array) -> void:
	var gate: SfxGate = SfxGate.new(GameSfx.GAP_MSEC)
	var mix: PackedFloat32Array = PackedFloat32Array()
	mix.resize(RATE * 3)
	var player_sound: Array[StringName] = []
	var player_start: PackedInt32Array = PackedInt32Array()
	var player_gain: PackedFloat32Array = PackedFloat32Array()
	for index: int in PLAYERS:
		player_sound.append(&"")
		player_start.append(0)
		player_gain.append(0.0)
	var next: int = 0
	var started: int = 0
	var refused: int = 0
	var left_out: int = 0
	var cut: Array[String] = []
	var busiest: Dictionary[int, int] = {}
	for play: Array in plays:
		var now: int = play[0]
		var sound: StringName = play[1]
		if not gate.admit(sound, now):
			refused += 1
			continue
		var gain: float = db_to_linear(gate.volume_db(sound, now))
		var start: int = now * RATE / 1000
		# Which players still sound, and which of them hold a moment: as Audio.play_sfx.
		var busy: Array[bool] = []
		var kept: Array[bool] = []
		for index: int in PLAYERS:
			var holds: StringName = player_sound[index]
			var playing: bool = holds != &"" and start - player_start[index] < _sounds[holds].size()
			busy.append(playing)
			kept.append(playing and gate.keeps(holds))
		var slot: int = SfxGate.pick(busy, kept, next, gate.keeps(sound))
		if slot < 0:
			left_out += 1
			continue
		next = slot
		# The player taken over stops its sound here.
		var old: StringName = player_sound[next]
		if old != &"":
			var length: int = _sounds[old].size()
			var played: int = start - player_start[next]
			if played < length:
				_cut_off(mix, _sounds[old], played, player_start[next], player_gain[next])
				if float(length - played) / float(length) > CUT_SHARE:
					cut.append(str(old))
		player_sound[next] = sound
		player_start[next] = start
		player_gain[next] = gain
		next = (next + 1) % PLAYERS
		var samples: PackedFloat32Array = _sounds[sound]
		for index: int in samples.size():
			if start + index < mix.size():
				mix[start + index] += samples[index] * gain
		started += 1
		busiest[now / 100] = busiest.get(now / 100, 0) + 1
	var peak: float = 0.0
	var over: int = 0
	for value: float in mix:
		peak = maxf(peak, absf(value))
		over += int(absf(value) > 0.891)
	var most: int = 0
	for window: int in busiest:
		most = maxi(most, busiest[window])
	print("")
	print(title)
	print(
		(
			"  asked %d, started %d, refused %d, most starts in 100 ms %d"
			% [plays.size(), started, refused, most]
		)
	)
	print(
		(
			"  mix peak %.2f (%.1f dB), samples over the -1 dB limiter %d"
			% [peak, linear_to_db(peak), over]
		)
	)
	print("  left out: %d, cut off early: %d %s" % [left_out, cut.size(), ", ".join(cut)])


## Takes back the rest of a sound that a player stopped.
func _cut_off(
	mix: PackedFloat32Array, samples: PackedFloat32Array, played: int, start: int, gain: float
) -> void:
	for index: int in range(played, samples.size()):
		if start + index < mix.size():
			mix[start + index] -= samples[index] * gain


func _samples(stream: AudioStreamWAV) -> PackedFloat32Array:
	var step: int = maxi(stream.mix_rate / RATE, 1)
	var frames: int = stream.data.size() / 2 / step
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(frames)
	for frame: int in frames:
		result[frame] = float(stream.data.decode_s16(frame * 2 * step)) / 32767.0
	return result
