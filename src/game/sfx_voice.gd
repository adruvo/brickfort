class_name SfxVoice
extends RefCounted
## Builds one sound out of layers: gliding tones, struck tin, glass or wood, and filtered
## noise. Every layer is added to the same samples, stream() brings the result to one peak,
## so no sound can clip and all of them have a known loudness.

enum Wave { SINE, TRIANGLE, SAW, SQUARE }

const RATE: int = 22050
## Overtones of things that are hit: ratio and share, one after the other.
const TIN: PackedFloat32Array = [1.0, 1.0, 2.76, 0.6, 5.4, 0.35, 8.9, 0.18]
const GLASS: PackedFloat32Array = [1.0, 1.0, 2.32, 0.45, 4.25, 0.25]
const WOOD: PackedFloat32Array = [1.0, 1.0, 2.57, 0.3]
const FADE_FRAMES: int = 110

var _samples: PackedFloat32Array = PackedFloat32Array()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int = 7) -> void:
	_rng.seed = seed_value


## A tone that glides from one pitch to the other. decay is how fast it dies, beat makes its
## loudness flutter that many times a second, spring lets the pitch swing and settle.
func tone(
	from: float,
	to: float,
	seconds: float,
	volume: float,
	delay: float = 0.0,
	wave: Wave = Wave.SINE,
	beat: float = 0.0,
	spring: float = 0.0
) -> SfxVoice:
	var start: int = _room(delay, seconds)
	var frames: int = int(seconds * RATE)
	var phase: float = 0.0
	for frame: int in frames:
		var t: float = float(frame) / float(frames)
		var time: float = float(frame) / float(RATE)
		var freq: float = lerpf(from, to, t)
		if spring > 0.0:
			freq *= 1.0 + spring * (1.0 - t) * sin(TAU * 13.0 * time)
		phase = fmod(phase + freq / float(RATE), 1.0)
		var value: float = _wave(wave, phase)
		if beat > 0.0:
			value *= 0.55 + 0.45 * sin(TAU * beat * time)
		_samples[start + frame] += value * volume * _envelope(t, time)
	return self


## Something that is hit: partials is TIN, GLASS or WOOD.
func strike(
	freq: float, seconds: float, volume: float, partials: PackedFloat32Array, delay: float = 0.0
) -> SfxVoice:
	var start: int = _room(delay, seconds)
	var frames: int = int(seconds * RATE)
	@warning_ignore("integer_division")
	for partial: int in partials.size() / 2:
		var ratio: float = partials[partial * 2]
		var share: float = partials[partial * 2 + 1] * volume
		var step: float = TAU * freq * ratio / float(RATE)
		if step > PI:
			continue
		for frame: int in frames:
			var t: float = float(frame) / float(frames)
			# High overtones die first.
			var ring: float = exp(-t * (3.0 + ratio * 1.6)) * (1.0 - t)
			_samples[start + frame] += sin(step * float(frame)) * share * ring
	return self


## Noise through a low pass that moves from one cutoff (in hertz) to the other: steam,
## water, paper and dust.
func noise(
	from: float, to: float, seconds: float, volume: float, delay: float = 0.0, beat: float = 0.0
) -> SfxVoice:
	var start: int = _room(delay, seconds)
	var frames: int = int(seconds * RATE)
	var low: float = 0.0
	for frame: int in frames:
		var t: float = float(frame) / float(frames)
		var time: float = float(frame) / float(RATE)
		var cut: float = 1.0 - exp(-TAU * lerpf(from, to, t) / float(RATE))
		low += (_rng.randf_range(-1.0, 1.0) - low) * cut
		var value: float = low
		if beat > 0.0:
			value *= 0.5 + 0.5 * sin(TAU * beat * time)
		_samples[start + frame] += value * volume * _envelope(t, time)
	return self


## The finished sound. peak is the loudest sample, from 0 to 1.
func stream(peak: float) -> AudioStreamWAV:
	var loudest: float = 0.0001
	for sample: float in _samples:
		loudest = maxf(loudest, absf(sample))
	var gain: float = clampf(peak, 0.0, 0.9) / loudest
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(_samples.size() * 2)
	for frame: int in _samples.size():
		var end: float = minf(float(_samples.size() - 1 - frame) / float(FADE_FRAMES), 1.0)
		bytes.encode_s16(frame * 2, int(_samples[frame] * gain * end * 32767.0))
	var result: AudioStreamWAV = AudioStreamWAV.new()
	result.format = AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate = RATE
	result.stereo = false
	result.data = bytes
	return result


func _room(delay: float, seconds: float) -> int:
	var start: int = int(delay * RATE)
	var needed: int = start + int(seconds * RATE) + 1
	if _samples.size() < needed:
		_samples.resize(needed)
	return start


static func _envelope(t: float, time: float) -> float:
	return minf(time / 0.004, 1.0) * pow(1.0 - t, 2.0)


static func _wave(wave: Wave, phase: float) -> float:
	match wave:
		Wave.TRIANGLE:
			return 1.0 - 4.0 * absf(phase - 0.5)
		Wave.SAW:
			# Two overtones short of a real saw: less sharp on small speakers.
			return (
				(sin(TAU * phase) + 0.5 * sin(TAU * 2.0 * phase) + 0.33 * sin(TAU * 3.0 * phase))
				* 0.6
			)
		Wave.SQUARE:
			return (
				(sin(TAU * phase) + 0.33 * sin(TAU * 3.0 * phase) + 0.2 * sin(TAU * 5.0 * phase))
				* 0.8
			)
	return sin(TAU * phase)
