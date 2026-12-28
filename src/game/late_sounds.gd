class_name LateSounds
extends RefCounted
## What comes only after the ending, for the ear: water that rises, a beetle that snaps, a joint
## that creaks, claws in the earth.


static func add(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	_bosses(to)
	# Water runs in through a grating and settles.
	to[&"tide"] = (
		SfxVoice
		. new(141)
		. noise(300.0, 900.0, 1.3, 0.55, 0.0, 6.0)
		. noise(900.0, 260.0, 0.9, 0.35, 0.7, 4.0)
		. tone(150.0, 92.0, 1.1, 0.4, 0.2, SfxVoice.Wave.SINE, 5.0, 0.3)
		. stream(ToyRoomSounds.NORMAL)
	)
	to[&"snap"] = (
		SfxVoice
		. new(142)
		. noise(5200.0, 1800.0, 0.025, 1.0)
		. strike(880.0, 0.06, 0.8, SfxVoice.WOOD)
		. stream(ToyRoomSounds.SOFT)
	)
	# A boss stops and gathers itself: short, so that the ear looks up.
	to[&"gathers"] = (
		SfxVoice
		. new(146)
		. tone(170.0, 420.0, 0.3, 0.7, 0.0, SfxVoice.Wave.TRIANGLE, 12.0)
		. strike(660.0, 0.12, 0.6, SfxVoice.WOOD, 0.26)
		. stream(ToyRoomSounds.NORMAL)
	)
	to[&"turned"] = (
		SfxVoice
		. new(147)
		. strike(196.0, 0.3, 1.0, SfxVoice.WOOD)
		. strike(294.0, 0.3, 0.8, SfxVoice.WOOD, 0.08)
		. strike(1175.0, 0.6, 0.5, SfxVoice.GLASS, 0.12)
		. stream(ToyRoomSounds.LOUD)
	)
	to[&"creak"] = (
		SfxVoice
		. new(143)
		. tone(210.0, 330.0, 0.42, 0.6, 0.0, SfxVoice.Wave.SAW, 31.0)
		. tone(320.0, 190.0, 0.36, 0.5, 0.4, SfxVoice.Wave.SAW, 24.0)
		. stream(ToyRoomSounds.NORMAL)
	)
	to[&"dig"] = (
		SfxVoice
		. new(144)
		. noise(620.0, 180.0, 0.5, 0.9, 0.0, 17.0)
		. noise(480.0, 140.0, 0.4, 0.6, 0.35, 13.0)
		. strike(74.0, 0.3, 0.7, SfxVoice.WOOD, 0.05)
		. stream(ToyRoomSounds.NORMAL)
	)
	# Earth that moves where nothing should.
	to[&"rise"] = (
		SfxVoice
		. new(145)
		. noise(380.0, 1100.0, 0.22, 0.6)
		. tone(130.0, 240.0, 0.3, 0.5, 0.05, SfxVoice.Wave.SINE, 9.0)
		. stream(ToyRoomSounds.SOFT)
	)


static func _bosses(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# Something flat scratches along under the mattress.
	to[&"boss_bedbug"] = (
		SfxVoice
		. new(151)
		. noise(1500.0, 500.0, 0.3, 0.7, 0.0, 41.0)
		. noise(1700.0, 460.0, 0.42, 0.9, 0.34, 37.0)
		. tone(74.0, 58.0, 0.7, 0.7, 0.1, SfxVoice.Wave.TRIANGLE, 7.0)
		. stream(ToyRoomSounds.LOUD)
	)
	# A heavy hum that comes closer and hits the glass.
	to[&"boss_blowfly"] = (
		SfxVoice
		. new(152)
		. tone(142.0, 188.0, 0.7, 0.8, 0.0, SfxVoice.Wave.SAW, 29.0)
		. tone(284.0, 372.0, 0.7, 0.3, 0.0, SfxVoice.Wave.SAW, 31.0)
		. strike(620.0, 0.12, 0.9, SfxVoice.WOOD, 0.72)
		. stream(ToyRoomSounds.LOUD)
	)
	# Plates of armor slide over each other and lock.
	var plates: SfxVoice = SfxVoice.new(153)
	for plate: int in 7:
		var at: float = 0.07 * float(plate)
		plates.strike(
			260.0 - 18.0 * float(plate), 0.1, 0.4 + 0.08 * float(plate), SfxVoice.WOOD, at
		)
		plates.noise(1200.0, 400.0, 0.05, 0.4, at)
	plates.tone(82.0, 48.0, 0.4, 1.0, 0.5)
	to[&"boss_isopod"] = plates.stream(ToyRoomSounds.LOUD)
	# A dry joint, drawn out long.
	to[&"boss_longhorn"] = (
		SfxVoice
		. new(154)
		. tone(168.0, 262.0, 0.5, 0.8, 0.0, SfxVoice.Wave.SAW, 23.0)
		. tone(250.0, 150.0, 0.55, 0.8, 0.5, SfxVoice.Wave.SAW, 19.0)
		. stream(ToyRoomSounds.LOUD)
	)
	# It sings under the floor, deep and even.
	to[&"boss_mole_cricket"] = (
		SfxVoice
		. new(155)
		. tone(98.0, 96.0, 0.9, 0.9, 0.0, SfxVoice.Wave.SAW, 46.0)
		. noise(420.0, 160.0, 0.35, 0.7, 0.6, 15.0)
		. stream(ToyRoomSounds.LOUD)
	)
	# Something big turns over in black water.
	to[&"boss_diver"] = (
		SfxVoice
		. new(156)
		. noise(260.0, 760.0, 0.6, 0.8, 0.0, 5.0)
		. tone(88.0, 47.0, 0.9, 1.0, 0.2, SfxVoice.Wave.SINE, 4.0)
		. noise(700.0, 180.0, 0.7, 0.5, 0.5, 6.0)
		. stream(ToyRoomSounds.LOUD)
	)
