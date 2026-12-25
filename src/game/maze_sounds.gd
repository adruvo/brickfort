class_name MazeSounds
extends RefCounted
## What the moving maze sounds like: old bricks that come apart, teeth in wood, a hollow ball, a
## drain and a trapdoor.


static func add(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	_bricks(to)
	_worm(to)
	_rooms(to)


static func _bricks(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# Two old bricks let go of each other: they grind, then the studs pop out one after the other.
	to[&"brick_lift"] = (
		SfxVoice
		. new(121)
		. noise(700.0, 1900.0, 0.11, 0.5, 0.0, 70.0)
		. strike(310.0, 0.07, 0.6, SfxVoice.WOOD, 0.07)
		. strike(390.0, 0.07, 0.7, SfxVoice.WOOD, 0.105)
		. strike(470.0, 0.1, 0.8, SfxVoice.WOOD, 0.135)
		. noise(2600.0, 900.0, 0.03, 0.6, 0.135)
		. stream(ToyRoomSounds.NORMAL)
	)
	# A brick breaks out of the wall and the pieces roll away.
	var out: SfxVoice = SfxVoice.new(122)
	out.noise(3400.0, 300.0, 0.16, 1.0)
	out.strike(150.0, 0.25, 0.9, SfxVoice.WOOD)
	for piece: int in 6:
		var pitch: float = 420.0 + 90.0 * float((piece * 5) % 4)
		out.strike(pitch, 0.08, 0.6 - 0.07 * piece, SfxVoice.WOOD, 0.12 + 0.07 * piece)
	to[&"brick_out"] = out.stream(ToyRoomSounds.LOUD)


static func _worm(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# The death watch: something knocks inside the wood, six times, dry and even.
	var knock: SfxVoice = SfxVoice.new(123)
	for beat: int in 6:
		knock.strike(178.0, 0.07, 0.9, SfxVoice.WOOD, 0.13 * float(beat))
		knock.noise(900.0, 300.0, 0.02, 0.5, 0.13 * float(beat))
	to[&"worm_knock"] = knock.stream(ToyRoomSounds.SOFT)
	# Two chisels scrape through wood.
	to[&"gnaw"] = (
		SfxVoice
		. new(124)
		. noise(1500.0, 3300.0, 0.13, 0.9, 0.0, 34.0)
		. noise(3000.0, 1100.0, 0.12, 0.8, 0.15, 41.0)
		. strike(240.0, 0.05, 0.5, SfxVoice.WOOD, 0.13)
		. stream(ToyRoomSounds.SOFT)
	)


static func _rooms(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# Three hollow bounces of rubber full of air, and it rolls out.
	var ball: SfxVoice = SfxVoice.new(125)
	for bounce: int in 3:
		var at: float = 0.5 * float(bounce)
		var loud: float = 1.0 - 0.25 * float(bounce)
		ball.tone(170.0, 96.0, 0.24, loud, at, SfxVoice.Wave.SINE, 0.0, 0.25)
		ball.strike(520.0, 0.12, 0.25 * loud, SfxVoice.TIN, at)
	ball.noise(420.0, 200.0, 0.8, 0.35, 0.8, 5.0)
	to[&"ball_roll"] = ball.stream(ToyRoomSounds.NORMAL)
	# The plug comes out, the water turns and is swallowed.
	to[&"plug"] = (
		SfxVoice
		. new(126)
		. tone(210.0, 760.0, 0.07, 0.9)
		. noise(500.0, 1300.0, 0.9, 0.5, 0.08, 9.0)
		. tone(190.0, 420.0, 0.7, 0.4, 0.25, SfxVoice.Wave.SINE, 13.0, 0.35)
		. tone(320.0, 130.0, 0.16, 0.8, 0.98)
		. stream(ToyRoomSounds.NORMAL)
	)
	# A hinge that nobody oiled, then the boards fall shut.
	to[&"hatch"] = (
		SfxVoice
		. new(127)
		. tone(540.0, 780.0, 0.34, 0.35, 0.0, SfxVoice.Wave.SAW, 27.0)
		. tone(780.0, 610.0, 0.2, 0.28, 0.32, SfxVoice.Wave.SAW, 33.0)
		. strike(120.0, 0.3, 1.0, SfxVoice.WOOD, 0.56)
		. noise(1400.0, 200.0, 0.12, 0.8, 0.56)
		. stream(ToyRoomSounds.NORMAL)
	)
