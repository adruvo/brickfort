class_name PairSounds
extends RefCounted
## The sounds of two toys that act together (TdPairs), made like all others (SfxVoice).

const SOFT: float = 0.26
const NORMAL: float = 0.42


static func add(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# A dry crackle that runs away.
	var spark: SfxVoice = SfxVoice.new(301)
	for jump: int in 6:
		var at: float = 0.045 * float(jump) + 0.004 * float(jump * jump)
		spark.noise(6800.0 - 500.0 * float(jump), 2600.0, 0.035, 0.9 - 0.1 * float(jump), at)
		spark.tone(1900.0 + 160.0 * float(jump), 900.0, 0.03, 0.3, at, SfxVoice.Wave.SAW)
	to[&"pair_spark"] = spark.stream(SOFT)
	# A wet slap and wheels that go on.
	var track: SfxVoice = SfxVoice.new(302)
	track.noise(900.0, 260.0, 0.13, 1.0)
	track.tone(210.0, 95.0, 0.12, 0.7)
	for wheel: int in 4:
		track.strike(520.0, 0.05, 0.4, SfxVoice.TIN, 0.17 + 0.09 * float(wheel))
	to[&"pair_track"] = track.stream(NORMAL)
	# Fire takes hold, then the pot rings.
	to[&"pair_pot"] = (
		SfxVoice
		. new(303)
		. noise(500.0, 1900.0, 0.34, 0.7, 0.0, 9.0)
		. strike(610.0, 0.4, 0.9, SfxVoice.TIN, 0.3)
		. strike(905.0, 0.3, 0.4, SfxVoice.TIN, 0.3)
		. stream(NORMAL)
	)
	var shards: SfxVoice = SfxVoice.new(304)
	shards.noise(2600.0, 900.0, 0.09, 1.0)
	for piece: int in 7:
		var high: float = [1450.0, 1900.0, 1240.0, 2300.0, 1620.0, 2050.0, 1380.0][piece]
		shards.strike(high, 0.07, 0.55 - 0.05 * float(piece), SfxVoice.TIN, 0.04 * float(piece))
	to[&"pot_breaks"] = shards.stream(NORMAL)
	# A click on steel and a roll that goes away.
	to[&"pair_whip"] = (
		SfxVoice
		. new(305)
		. strike(1750.0, 0.09, 1.0, SfxVoice.TIN)
		. noise(340.0, 210.0, 0.5, 0.75, 0.04, 26.0)
		. stream(NORMAL)
	)
	# Something flies past, a tongue, a gulp.
	to[&"pair_catch"] = (
		SfxVoice
		. new(306)
		. tone(320.0, 940.0, 0.16, 0.5, 0.0, SfxVoice.Wave.TRIANGLE)
		. noise(2400.0, 900.0, 0.05, 0.9, 0.16)
		. tone(240.0, 84.0, 0.17, 1.0, 0.22)
		. stream(NORMAL)
	)
	# The first time: a string is tied, five warm plucked notes.
	var found: SfxVoice = SfxVoice.new(307)
	var notes: PackedFloat32Array = [293.7, 370.0, 440.0, 587.3, 740.0]
	for note: int in notes.size():
		var at: float = 0.09 * float(note)
		found.strike(notes[note], 0.7, 0.6, SfxVoice.WOOD, at)
		found.tone(notes[note], notes[note], 0.5, 0.3, at, SfxVoice.Wave.TRIANGLE)
	to[&"pair_found"] = found.stream(NORMAL)
