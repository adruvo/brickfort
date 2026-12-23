class_name MusicVoices
extends RefCounted
## The instruments. Every function renders one note into a mono buffer at MusicRenderer.RATE.
## Nothing here knows about notes, bars or layers.
##
## The steel comb of a music box is three decaying resonators, and an old one is not quite in
## tune (WORN). A soft piano is a row of strings that are a little too stiff, bowed strings are a
## wave with a slow arm and a late vibrato, breath is noise that sings. Plucked strings are a delay
## line that feeds itself through a filter (Karplus-Strong), plucked from its own overtones, not
## from noise.
## Mallets and wood are decaying resonators. Pads and basses read a short table that
## holds one period built from a few harmonics, twice and slightly out of tune, through a low
## pass. Drums are a falling sine and filtered noise.

## Nothing here sounds above 10 kHz, and every sample more costs time and memory.
const RATE: int = 24000
const TABLE: int = 2048
const MASK: int = TABLE - 1
const END_FADE: int = 160
## Seconds until a string of the soft piano is still after the key was let go.
const FELT_RELEASE: float = 0.9
## Loudness of the second, detuned wave. Equal ones would cancel each other now and then.
const SECOND: float = 0.45
## How far the worst tine of the old comb is off, as a share of its pitch: four cents.
const WORN: float = 0.0023
## Frames a stroke takes to reach its full level: 3 ms, steep enough and never a click.
const STROKE: int = 72
## Frames a finger takes to let go of a string: 5 ms. Anything shorter is heard as a tick.
const PLUCK_STROKE: int = 120
## Hz above which the overtones of a plucked string die away: a soft fingertip, not a nail.
const PLUCK_EDGE: float = 1800.0

## Loudness (RMS) of the air in a breath.
const BREATH: float = 0.4
const PERCUSSION: Array[StringName] = [&"thump", &"tom", &"wood", &"tick", &"brush"]
const MALLETS: Array[StringName] = [&"comb", &"kalimba", &"marimba", &"bell", &"iron"]
const BLOWN: Array[StringName] = [&"felt", &"bow", &"breath"]
const SUSTAINED: Array[StringName] = [&"pad", &"bass", &"drone"]

var _tables: Dictionary[StringName, PackedFloat32Array] = {}


static func is_percussion(voice: StringName) -> bool:
	return PERCUSSION.has(voice)


static func has_voice(voice: StringName) -> bool:
	return (
		voice == &"pluck"
		or PERCUSSION.has(voice)
		or MALLETS.has(voice)
		or BLOWN.has(voice)
		or SUSTAINED.has(voice)
	)


## [ratio, loudness, seconds to silence] for three partials at middle C, then the loudness of
## the noise of the stroke. These are functions because a constant dictionary of packed
## arrays comes out broken in Godot 4.7.2.
static func _mallet_shape(voice: StringName) -> PackedFloat32Array:
	match voice:
		&"kalimba":
			return [1.0, 1.0, 2.4, 2.0, 0.12, 1.1, 5.42, 0.16, 0.22, 0.1]
		&"marimba":
			return [1.0, 1.0, 1.1, 3.93, 0.2, 0.3, 9.2, 0.05, 0.08, 0.12]
		&"comb":
			return [1.0, 1.0, 2.1, 2.0, 0.16, 1.2, 6.27, 0.05, 0.24, 0.02]
		&"iron":
			return [1.0, 1.0, 3.6, 1.503, 0.22, 2.4, 2.76, 0.16, 1.2, 0.02]
	return [1.0, 1.0, 2.8, 2.76, 0.3, 1.3, 5.4, 0.12, 0.6, 0.02]


## Attack s, decay s to -60 dB (0 holds), release s, low pass at the start Hz, low pass at
## the end Hz, detune cents.
static func _sustained_shape(voice: StringName) -> PackedFloat32Array:
	match voice:
		&"pad":
			return [0.9, 0.0, 1.5, 500.0, 1500.0, 7.0]
		&"bass":
			return [0.012, 2.6, 0.2, 1100.0, 260.0, 3.0]
	return [1.4, 0.0, 1.6, 240.0, 620.0, 11.0]


static func _harmonics(voice: StringName) -> PackedFloat32Array:
	match voice:
		&"pad":
			return [1.0, 0.42, 0.3, 0.16, 0.12, 0.07, 0.05, 0.03]
		&"bass":
			return [1.0, 0.5, 0.2, 0.08, 0.03]
		&"bow":
			return [1.0, 0.62, 0.46, 0.34, 0.22, 0.17, 0.1, 0.08, 0.05, 0.03]
	return [1.0, 0.1, 0.5, 0.06, 0.28, 0.04, 0.14]


## Renders a note. length is how long it is held, the buffer is longer by the tail.
## take 0 and 1 are two slightly different performances, for the left and the right side.
func render(voice: StringName, note: MusicNote, take: int = 0) -> PackedFloat32Array:
	var freq: float = note.frequency()
	var seed_value: int = note.pitch * 31 + take * 1009 + 5
	var out: PackedFloat32Array
	if is_percussion(voice):
		out = _drum(voice, pow(2.0, float(note.pitch - 60) / 8.0), seed_value)
	elif MALLETS.has(voice):
		if voice == &"comb":
			freq *= 1.0 + WORN * sin(float(note.pitch) * 2.4)
		out = _mallet(_mallet_shape(voice), freq * (1.0 + 0.0008 * float(take)), seed_value)
	elif SUSTAINED.has(voice):
		out = _sustained(voice, freq, note.length, take)
	elif voice == &"felt":
		out = _felt(freq, note.length, seed_value, take)
	elif voice == &"bow":
		out = _bow(freq, note.length, take)
	elif voice == &"breath":
		out = _breath(freq, note.length, seed_value)
	else:
		out = _pluck(freq, note.length + 0.5, 2.6, PLUCK_EDGE, seed_value)
	_fade_end(out)
	return out


## A piano with felt between hammer and string: eight strings of overtones that are a little
## sharp and die the sooner the higher they are, the lowest two doubled and slightly apart.
func _felt(freq: float, held: float, seed_value: int, take: int) -> PackedFloat32Array:
	var ring: float = clampf(6.5 * sqrt(130.0 / freq), 1.4, 7.5)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(int(minf(held + FELT_RELEASE, ring) * float(RATE)))
	var loud: float = 0.62
	for partial: int in range(1, 9):
		var order: float = float(partial)
		var pitch: float = freq * order * sqrt(1.0 + 0.0004 * order * order)
		if pitch > float(RATE) * 0.42:
			break
		var life: int = int(ring / (1.0 + 0.5 * (order - 1.0)) * float(RATE))
		_add_ring(out, pitch, loud, life)
		if partial < 3:
			_add_ring(out, pitch * (1.0011 + 0.0004 * float(take)), loud * 0.45, life)
		loud *= 0.44
	_add_noise(out, 0.05, 0.01, 0.16, seed_value)
	_soften(out, int(0.007 * float(RATE)))
	# The damper comes down.
	var from: int = int(held * float(RATE))
	var keep: float = pow(0.002, 1.0 / (FELT_RELEASE * float(RATE)))
	var level: float = 1.0
	for frame: int in range(from, out.size()):
		level *= keep
		out[frame] *= level
	return out


## A low string under a bow: it needs time to speak, opens while it swells, and the hand only
## begins to move when the note has stood for a while.
func _bow(freq: float, held: float, take: int) -> PackedFloat32Array:
	var table: PackedFloat32Array = _table(&"bow")
	var attack: float = minf(0.7, held * 0.5) * float(RATE)
	var hold: int = int(held * float(RATE))
	var frames: int = hold + int(1.1 * float(RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(frames)
	var turn: float = freq * float(TABLE) / float(RATE) * (1.0 if take == 0 else 1.0035)
	var sway: float = TAU * (4.7 if take == 0 else 5.1) / float(RATE)
	var leave: float = pow(0.001, 1.0 / float(frames - hold))
	var phase: float = float(take) * 611.0
	var level: float = 0.0
	var low: float = 0.0
	var lower: float = 0.0
	for frame: int in frames:
		var hand: float = clampf((float(frame) - 0.6 * float(RATE)) / float(RATE), 0.0, 1.0)
		phase += turn * (1.0 + 0.0028 * hand * sin(float(frame) * sway))
		if frame < hold:
			var share: float = minf(float(frame) / attack, 1.0)
			level = share * share * (3.0 - 2.0 * share)
		else:
			level *= leave
		var open: float = 0.075 + 0.085 * level
		low += (table[int(phase) & MASK] - low) * open
		lower += (low - lower) * open
		out[frame] = lower * level * 0.8
	return out


## Air that sings: noise through a narrow gap at the pitch of the note, and a little of the
## note itself.
func _breath(freq: float, held: float, seed_value: int) -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var attack: float = minf(1.2, held * 0.5) * float(RATE)
	var hold: int = int(held * float(RATE))
	var frames: int = hold + int(1.4 * float(RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(frames)
	var narrow: float = exp(-PI * freq * 0.035 / float(RATE))
	var turn: float = TAU * freq / float(RATE)
	var first: float = 2.0 * narrow * cos(turn)
	var second: float = narrow * narrow
	# What the gap makes of the noise, taken back: the same loudness for every pitch.
	var spread: float = 1.0 + second * second - 2.0 * second * cos(2.0 * turn)
	var gain: float = BREATH * sqrt(3.0 * (1.0 - second) * spread / (1.0 + second))
	var before: float = 0.0
	var now: float = 0.0
	var level: float = 0.0
	var leave: float = pow(0.001, 1.0 / float(frames - hold))
	for frame: int in frames:
		var next: float = first * now - second * before + rng.randf_range(-1.0, 1.0) * gain
		before = now
		now = next
		if frame < hold:
			var share: float = minf(float(frame) / attack, 1.0)
			level = share * share * (3.0 - 2.0 * share)
		else:
			level *= leave
		out[frame] = (now * 0.5 + sin(turn * float(frame)) * 0.12) * level
	return out


## Karplus-Strong string. ring: seconds to -60 dB, edge Hz: how hard it is plucked.
func _pluck(
	freq: float, seconds: float, ring: float, edge: float, seed_value: int
) -> PackedFloat32Array:
	var frames: int = int(seconds * float(RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(frames)
	# The filter of the loop delays by half a frame, the all-pass by the rest (0.1 to 1.1).
	var period: float = float(RATE) / freq - 0.5
	var size: int = maxi(int(period - 0.1), 2)
	var rest: float = period - float(size)
	var pass_gain: float = (1.0 - rest) / (1.0 + rest)
	var line: PackedFloat32Array = _excitation(size, edge, seed_value)
	var damp: float = pow(0.001, 1.0 / (freq * ring))
	var at: int = 0
	var last: float = 0.0
	var pass_in: float = 0.0
	var pass_out: float = 0.0
	# The filters swing already when the note begins. Empty ones put one wrong sample, a click,
	# at the start of the second period.
	for value: float in line:
		var warm: float = (value + last) * 0.5 * damp
		last = value
		pass_out = pass_gain * (warm - pass_out) + pass_in
		pass_in = warm
	for frame: int in frames:
		var value: float = line[at]
		var low: float = (value + last) * 0.5 * damp
		last = value
		pass_out = pass_gain * (low - pass_out) + pass_in
		pass_in = low
		line[at] = pass_out
		at += 1
		if at == size:
			at = 0
		out[frame] = value
	_soften(out, PLUCK_STROKE)
	# The finger leaves the string.
	var release: int = mini(int(0.12 * float(RATE)), frames)
	var keep: float = pow(0.01, 1.0 / float(maxi(release, 1)))
	var level: float = 1.0
	for frame: int in range(frames - release, frames):
		level *= keep
		out[frame] *= level
	return out


## One period of a plucked string without an offset: its overtones, each a little out of step with
## the others. The finger sits at a fifth of the string, so every fifth is missing, and what is
## above edge Hz dies away. It used to be one period of noise, which began every note with a tick.
func _excitation(size: int, edge: float, seed_value: int) -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var line: PackedFloat32Array = PackedFloat32Array()
	line.resize(size)
	var base: float = float(RATE) / float(size)
	var power: float = 0.000001
	for order: int in range(1, int(float(size) * 0.4)):
		var pitch: float = base * float(order)
		var loud: float = absf(sin(PI * 0.21 * float(order))) / float(order)
		loud *= exp(-pitch / edge) * rng.randf_range(0.8, 1.2)
		if loud < 0.0004:
			continue
		power += loud * loud * 0.5
		var turn: float = TAU * float(order) / float(size)
		# Phases that run apart slowly: no moment at which all overtones meet in one spike.
		var shift: float = float(order * order) * 0.35 + rng.randf_range(-0.4, 0.4)
		for frame: int in size:
			line[frame] += sin(float(frame) * turn + shift) * loud
	# The same loudness for every pitch and every random seed.
	var gain: float = 0.35 / sqrt(power)
	for frame: int in size:
		line[frame] *= gain
	return line


## Three decaying resonators and the noise of the stroke. High notes ring shorter.
func _mallet(shape: PackedFloat32Array, freq: float, seed_value: int) -> PackedFloat32Array:
	var short: float = clampf(pow(262.0 / freq, 0.45), 0.35, 1.7)
	var frames: int = int(shape[2] * short * float(RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(frames)
	for partial: int in 3:
		var pitch: float = freq * shape[partial * 3]
		if pitch > float(RATE) * 0.45:
			continue
		var life: int = mini(int(shape[partial * 3 + 2] * short * float(RATE)), frames)
		_add_ring(out, pitch, shape[partial * 3 + 1], life)
	_add_noise(out, shape[9], 0.006, 0.6, seed_value)
	# A stroke has no infinitely sharp edge.
	_soften(out, STROKE)
	return out


## Adds a sine that falls by 60 dB in life frames.
func _add_ring(out: PackedFloat32Array, freq: float, loud: float, life: int) -> void:
	var turn: float = TAU * freq / float(RATE)
	var keep: float = pow(0.001, 1.0 / float(maxi(life, 1)))
	var first: float = 2.0 * cos(turn) * keep
	var second: float = keep * keep
	var before: float = 0.0
	var now: float = loud * sin(turn)
	for frame: int in mini(life, out.size()):
		out[frame] += now
		var next: float = first * now - second * before
		before = now
		now = next


func _sustained(voice: StringName, freq: float, held: float, take: int) -> PackedFloat32Array:
	var shape: PackedFloat32Array = _sustained_shape(voice)
	var table: PackedFloat32Array = _table(voice)
	var attack: int = maxi(int(minf(shape[0], held * 0.6) * float(RATE)), 1)
	var hold: int = maxi(int(held * float(RATE)), attack)
	var frames: int = hold + int(shape[2] * float(RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(frames)
	var spread: float = pow(2.0, shape[5] * (1.0 if take == 0 else 1.35) / 1200.0)
	var turn: float = freq * float(TABLE) / float(RATE)
	var step_a: float = turn * (spread if take == 0 else 1.0)
	var step_b: float = turn / (1.0 if take == 0 else spread)
	var phase_a: float = float(take) * 700.0
	var phase_b: float = 1024.0 * 0.37
	var up: float = 1.0 / float(attack)
	var fall: float = 1.0 if shape[1] <= 0.0 else pow(0.001, 1.0 / (shape[1] * float(RATE)))
	var leave: float = pow(0.001, 1.0 / float(maxi(frames - hold, 1)))
	var level: float = 0.0
	var open: float = 1.0 - exp(-TAU * shape[3] / float(RATE))
	var open_step: float = (1.0 - exp(-TAU * shape[4] / float(RATE)) - open) / float(hold)
	var low: float = 0.0
	var lower: float = 0.0
	for frame: int in frames:
		phase_a += step_a
		phase_b += step_b
		if frame < attack:
			level += up
		elif frame < hold:
			level *= fall
		else:
			level *= leave
		if frame < hold:
			open += open_step
		var wave: float = table[int(phase_a) & MASK] + table[int(phase_b) & MASK] * SECOND
		low += (wave - low) * open
		lower += (low - lower) * open
		out[frame] = lower * level * 0.65
	return out


## One period of a voice made of its harmonics, scaled to the same loudness.
func _table(voice: StringName) -> PackedFloat32Array:
	if _tables.has(voice):
		return _tables[voice]
	var table: PackedFloat32Array = PackedFloat32Array()
	table.resize(TABLE)
	var harmonics: PackedFloat32Array = _harmonics(voice)
	var power: float = 0.0
	for index: int in harmonics.size():
		var turn: float = TAU * float(index + 1) / float(TABLE)
		# Shifted phases keep the peaks of the wave low.
		var shift: float = float(index * index) * 0.9
		power += harmonics[index] * harmonics[index] * 0.5
		for frame: int in TABLE:
			table[frame] += sin(float(frame) * turn + shift) * harmonics[index]
	for frame: int in TABLE:
		table[frame] *= 0.5 / sqrt(power)
	_tables[voice] = table
	return table


func _drum(voice: StringName, higher: float, seed_value: int) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	match voice:
		&"thump":
			out.resize(int(0.32 * float(RATE)))
			_add_drop(out, 112.0 * higher, 52.0 * higher, 1.0)
			_add_noise(out, 0.25, 0.012, 0.18, seed_value)
		&"tom":
			out.resize(int(0.4 * float(RATE)))
			_add_drop(out, 170.0 * higher, 118.0 * higher, 0.9)
			_add_noise(out, 0.3, 0.03, 0.3, seed_value)
		&"wood":
			out.resize(int(0.14 * float(RATE)))
			_add_ring(out, 780.0 * higher, 0.8, out.size())
			_add_ring(out, 1930.0 * higher, 0.2, int(0.05 * float(RATE)))
			_add_noise(out, 0.16, 0.004, 0.4, seed_value)
		&"tick":
			out.resize(int(0.06 * float(RATE)))
			_add_ring(out, 1650.0 * higher, 0.5, out.size())
			_add_ring(out, 3300.0 * higher, 0.12, int(0.02 * float(RATE)))
			_add_noise(out, 0.12, 0.003, 0.5, seed_value)
		_:
			out.resize(int(0.2 * float(RATE)))
			_add_hiss(out, 0.03, 0.17, 0.5, seed_value)
	_soften(out, STROKE)
	return out


## A sine that falls in pitch and loudness: the skin of a drum.
func _add_drop(out: PackedFloat32Array, from: float, to: float, loud: float) -> void:
	var phase: float = 0.0
	var pitch: float = from
	for frame: int in out.size():
		pitch += (to - pitch) * 0.0011
		phase += TAU * pitch / float(RATE)
		var fade: float = 1.0 - float(frame) / float(out.size())
		out[frame] += sin(phase) * loud * fade * fade * fade


## A short burst of noise at the start. bright 0..1 is the low pass.
func _add_noise(
	out: PackedFloat32Array, loud: float, seconds: float, bright: float, seed_value: int
) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var keep: float = pow(0.05, 1.0 / (seconds * float(RATE)))
	var level: float = loud
	var low: float = 0.0
	for frame: int in mini(int(seconds * 3.0 * float(RATE)), out.size()):
		low += (rng.randf_range(-1.0, 1.0) - low) * bright
		level *= keep
		out[frame] += low * level


## Noise without its deep part that swells and fades: a brush.
func _add_hiss(
	out: PackedFloat32Array, attack: float, fall: float, floor_cut: float, seed_value: int
) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var low: float = 0.0
	var top: float = 0.0
	var rise: float = attack * float(RATE)
	var down: float = fall * float(RATE)
	for frame: int in out.size():
		var value: float = rng.randf_range(-1.0, 1.0)
		low += (value - low) * floor_cut
		top += (value - low - top) * 0.55
		var level: float = float(frame) / rise
		if level > 1.0:
			level = maxf(1.0 - (float(frame) - rise) / down, 0.0)
		out[frame] += top * level * level * 0.8


## The first frames rise along half a cosine.
func _soften(out: PackedFloat32Array, count: int) -> void:
	var frames: int = mini(count, out.size())
	for frame: int in frames:
		out[frame] *= 0.5 - 0.5 * cos(PI * float(frame) / float(frames))


func _fade_end(out: PackedFloat32Array) -> void:
	var fade: int = mini(END_FADE, out.size())
	for index: int in fade:
		out[out.size() - 1 - index] *= float(index) / float(fade)
