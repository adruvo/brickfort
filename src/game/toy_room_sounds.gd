class_name ToyRoomSounds
extends RefCounted
## What the toys and the bugs sound like: every toy has its own material, every family of
## bugs its own little end and every boss a call. GameSfx registers and plays them.

## Loudest sample of the quiet, the normal and the loud ones.
const SOFT: float = 0.16
const NORMAL: float = 0.28
const LOUD: float = 0.45

## The sound a bug makes when it pops, by family.
const POPS: Array[StringName] = [
	&"pop_pip", &"pop_tick", &"pop_puff", &"pop_crack", &"pop_buzz", &"pop_squish", &"pop_zip"
]
const _PIP: int = 0
const _TICK: int = 1
const _PUFF: int = 2
const _CRACK: int = 3
const _BUZZ: int = 4
const _SQUISH: int = 5
const _ZIP: int = 6
const _FAMILY: Dictionary[int, int] = {
	EnemyCatalog.Kind.ANT: _PIP,
	EnemyCatalog.Kind.QUEEN: _PIP,
	EnemyCatalog.Kind.SPIDER: _TICK,
	EnemyCatalog.Kind.LONGLEGS: _TICK,
	EnemyCatalog.Kind.BUNNY: _PUFF,
	EnemyCatalog.Kind.DUSTLING: _PUFF,
	EnemyCatalog.Kind.BEETLE: _CRACK,
	EnemyCatalog.Kind.ROACH: _CRACK,
	EnemyCatalog.Kind.WOODLOUSE: _CRACK,
	EnemyCatalog.Kind.EARWIG: _CRACK,
	EnemyCatalog.Kind.WASP: _BUZZ,
	EnemyCatalog.Kind.FRUIT_FLY: _BUZZ,
	EnemyCatalog.Kind.FIREFLY: _BUZZ,
	EnemyCatalog.Kind.BUTTERFLY: _BUZZ,
	EnemyCatalog.Kind.SNAIL: _SQUISH,
	EnemyCatalog.Kind.CATERPILLAR: _SQUISH,
	EnemyCatalog.Kind.WOODWORM: _SQUISH,
	EnemyCatalog.Kind.SILVERFISH: _ZIP,
	EnemyCatalog.Kind.CENTI_PART: _ZIP,
	EnemyCatalog.Kind.DRUMMER: _CRACK,
	EnemyCatalog.Kind.THIEF: _CRACK,
	EnemyCatalog.Kind.MOTH: _PUFF,
	EnemyCatalog.Kind.MOLE: _SQUISH,
	EnemyCatalog.Kind.LOCKSMITH: _CRACK,
	EnemyCatalog.Kind.WEAVER: _TICK,
	EnemyCatalog.Kind.TWIN: _CRACK,
	EnemyCatalog.Kind.LAMP_MOTH: _PUFF,
}


## The sound of a bug that pops.
static func pop_of(kind: int) -> StringName:
	return &"boss_pop" if EnemyCatalog.is_boss(kind) else POPS[_FAMILY.get(kind, _PIP)]


## The call of a boss when its wave starts.
static func call_of(kind: int) -> StringName:
	return StringName("boss_%s" % EnemyCatalog.IDS[kind])


## The sound of a thing a bug lost (LuggageCatalog.Item).
static func load_of(item: int) -> StringName:
	return StringName("load_%s" % LuggageCatalog.IDS[item])


## All of them, name to stream.
static func all() -> Dictionary[StringName, AudioStreamWAV]:
	var result: Dictionary[StringName, AudioStreamWAV] = {}
	_toys(result)
	_late_toys(result)
	_bugs(result)
	_bosses(result)
	_room_things(result)
	_moments(result)
	_luggage(result)
	CardSounds.add(result)
	MazeSounds.add(result)
	PairSounds.add(result)
	return result


## What the bugs carry, and the finger of the player.
static func _luggage(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# A finger snaps off the thumb and hits something hollow.
	to[&"flick"] = (
		SfxVoice
		. new(41)
		. noise(5200.0, 1200.0, 0.035, 0.7)
		. tone(300.0, 920.0, 0.09, 0.9, 0.02, SfxVoice.Wave.TRIANGLE)
		. stream(NORMAL)
	)
	# A bite, then the coins.
	to[&"load_biscuit"] = (
		SfxVoice
		. new(42)
		. noise(3600.0, 1400.0, 0.06, 0.9)
		. noise(3200.0, 900.0, 0.07, 0.8, 0.09)
		. strike(1320.0, 0.2, 0.5, SfxVoice.GLASS, 0.16)
		. strike(1760.0, 0.26, 0.5, SfxVoice.GLASS, 0.24)
		. stream(NORMAL)
	)
	# The rubber bursts, the bug falls with a slide whistle.
	to[&"load_balloon"] = (
		SfxVoice
		. new(43)
		. noise(7000.0, 1500.0, 0.05, 1.0)
		. tone(1250.0, 330.0, 0.42, 0.45, 0.04, SfxVoice.Wave.SINE)
		. stream(NORMAL)
	)
	# The fuse; the bang is a sound of its own.
	to[&"load_firecracker"] = (SfxVoice.new(44).noise(6000.0, 7500.0, 0.09, 0.8, 0.0, 40.0).stream(
		SOFT
	))
	to[&"load_jam"] = (
		SfxVoice
		. new(45)
		. strike(1500.0, 0.09, 0.5, SfxVoice.GLASS)
		. noise(900.0, 260.0, 0.22, 1.0, 0.04)
		. tone(260.0, 110.0, 0.2, 0.6, 0.05)
		. stream(NORMAL)
	)
	# A bottle cap that rolls off over the floor.
	to[&"load_cap"] = (
		SfxVoice
		. new(47)
		. strike(2100.0, 0.09, 0.7, SfxVoice.GLASS)
		. strike(2650.0, 0.07, 0.35, SfxVoice.GLASS, 0.09)
		. strike(2300.0, 0.05, 0.2, SfxVoice.GLASS, 0.15)
		. stream(SOFT)
	)
	to[&"load_brick"] = (
		SfxVoice
		. new(46)
		. strike(700.0, 0.12, 0.8, SfxVoice.WOOD)
		. strike(1050.0, 0.12, 0.8, SfxVoice.WOOD, 0.1)
		. strike(1400.0, 0.22, 0.8, SfxVoice.WOOD, 0.2)
		. stream(NORMAL)
	)
	# The first notes of a polka on tin teeth.
	var polka: SfxVoice = SfxVoice.new(47)
	var notes: PackedInt32Array = [0, 7, 4, 7, 5, 9, 7, 12, 11, 7, 12, 12]
	for index: int in notes.size():
		var pitch: float = 784.0 * pow(2.0, float(notes[index]) / 12.0)
		polka.strike(pitch, 0.32, 0.7, SfxVoice.GLASS, 0.17 * float(index))
	to[&"load_music_box"] = polka.stream(NORMAL)


static func _toys(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# A cork out of a popgun.
	to[&"shot_soldier"] = (
		SfxVoice.new(5).noise(5200.0, 900.0, 0.03, 0.8).tone(520.0, 190.0, 0.05, 0.9).stream(SOFT)
	)
	# Two beeps of a tin robot.
	to[&"shot_robot"] = (
		SfxVoice
		. new(6)
		. tone(440.0, 440.0, 0.07, 0.5, 0.0, SfxVoice.Wave.SQUARE)
		. tone(880.0, 620.0, 0.16, 0.5, 0.06, SfxVoice.Wave.SQUARE, 38.0)
		. stream(SOFT)
	)
	to[&"shot_water"] = (
		SfxVoice.new(9).noise(1400.0, 4200.0, 0.1, 1.0).tone(620.0, 1150.0, 0.07, 0.25).stream(SOFT)
	)
	# Paper that flutters off.
	to[&"shot_plane"] = (SfxVoice.new(11).noise(2600.0, 5200.0, 0.17, 1.0, 0.0, 34.0).stream(SOFT))
	# A glass marble leaves a wooden barrel.
	to[&"shot_marble"] = (
		SfxVoice
		. new(12)
		. tone(230.0, 80.0, 0.12, 1.0)
		. strike(2350.0, 0.12, 0.28, SfxVoice.GLASS, 0.015)
		. stream(NORMAL)
	)
	to[&"shot_top"] = (
		SfxVoice
		. new(15)
		. tone(330.0, 410.0, 0.13, 0.8, 0.0, SfxVoice.Wave.TRIANGLE, 26.0)
		. noise(900.0, 1600.0, 0.1, 0.35)
		. stream(SOFT * 0.8)
	)
	# A tin drum: the skin and the rattle under it.
	to[&"shot_drum"] = (
		SfxVoice
		. new(17)
		. tone(175.0, 92.0, 0.2, 1.0)
		. noise(5200.0, 2400.0, 0.12, 0.5, 0.0, 48.0)
		. stream(NORMAL)
	)
	# The spring under the lid.
	to[&"shot_jack"] = (
		SfxVoice
		. new(18)
		. strike(1500.0, 0.05, 0.5, SfxVoice.WOOD)
		. tone(210.0, 520.0, 0.34, 0.9, 0.02, SfxVoice.Wave.TRIANGLE, 0.0, 0.5)
		. stream(NORMAL)
	)
	to[&"shot_clay"] = (
		SfxVoice.new(27).tone(330.0, 120.0, 0.1, 1.0).noise(800.0, 260.0, 0.09, 1.0).stream(SOFT)
	)
	# Light has hardly a sound: a thin glass edge.
	to[&"shot_lens"] = SfxVoice.new(28).strike(2480.0, 0.16, 1.0, SfxVoice.GLASS).stream(SOFT * 0.4)
	# Two notes of a tin whistle and a puff of steam.
	to[&"shot_train"] = (
		SfxVoice
		. new(30)
		. tone(740.0, 740.0, 0.1, 0.5, 0.0, SfxVoice.Wave.TRIANGLE)
		. tone(932.0, 915.0, 0.1, 0.35, 0.0, SfxVoice.Wave.TRIANGLE)
		. tone(740.0, 725.0, 0.2, 0.5, 0.11, SfxVoice.Wave.TRIANGLE)
		. tone(932.0, 905.0, 0.2, 0.35, 0.11, SfxVoice.Wave.TRIANGLE)
		. noise(3800.0, 1500.0, 0.18, 0.5, 0.12)
		. stream(SOFT)
	)


static func _late_toys(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	to[&"shot_paint"] = (
		SfxVoice
		. new(41)
		. tone(260.0, 560.0, 0.06, 0.8)
		. noise(2400.0, 500.0, 0.13, 1.0, 0.05)
		. tone(420.0, 160.0, 0.1, 0.6, 0.06)
		. stream(NORMAL * 0.8)
	)
	# Two halves of a wooden doll.
	to[&"shot_doll"] = (
		SfxVoice
		. new(42)
		. strike(640.0, 0.07, 1.0, SfxVoice.WOOD)
		. strike(860.0, 0.08, 0.8, SfxVoice.WOOD, 0.055)
		. stream(SOFT)
	)
	to[&"shot_frog"] = (
		SfxVoice.new(43).tone(150.0, 215.0, 0.13, 1.0, 0.0, SfxVoice.Wave.SAW, 46.0).stream(SOFT)
	)
	to[&"gulp"] = (
		SfxVoice
		. new(44)
		. tone(390.0, 120.0, 0.09, 1.0)
		. tone(140.0, 340.0, 0.07, 0.8, 0.1)
		. stream(NORMAL)
	)


static func _bugs(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	to[&"pop_pip"] = SfxVoice.new(51).tone(780.0, 1420.0, 0.045, 1.0).stream(SOFT)
	to[&"pop_tick"] = (
		SfxVoice
		. new(52)
		. strike(1750.0, 0.03, 1.0, SfxVoice.WOOD)
		. strike(2100.0, 0.03, 0.6, SfxVoice.WOOD, 0.025)
		. stream(SOFT)
	)
	to[&"pop_puff"] = SfxVoice.new(53).noise(1300.0, 350.0, 0.13, 1.0).stream(SOFT)
	to[&"pop_crack"] = (
		SfxVoice
		. new(54)
		. noise(6000.0, 1800.0, 0.04, 1.0)
		. strike(900.0, 0.05, 0.7, SfxVoice.WOOD, 0.012)
		. noise(4200.0, 1200.0, 0.04, 0.6, 0.035)
		. stream(SOFT * 1.1)
	)
	to[&"pop_buzz"] = (
		SfxVoice.new(55).tone(340.0, 110.0, 0.14, 1.0, 0.0, SfxVoice.Wave.SAW, 62.0).stream(SOFT)
	)
	to[&"pop_squish"] = (
		SfxVoice.new(56).tone(190.0, 430.0, 0.08, 1.0).noise(700.0, 1500.0, 0.07, 0.7).stream(SOFT)
	)
	to[&"pop_zip"] = (
		SfxVoice
		. new(57)
		. tone(1900.0, 560.0, 0.07, 1.0, 0.0, SfxVoice.Wave.TRIANGLE)
		. stream(SOFT * 0.9)
	)
	to[&"shell"] = (
		SfxVoice
		. new(58)
		. strike(1250.0, 0.1, 1.0, SfxVoice.TIN)
		. noise(5200.0, 900.0, 0.1, 0.9, 0.01)
		. stream(NORMAL)
	)


static func _bosses(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# The ant queen: a small, proud fanfare, hummed by an ant.
	to[&"boss_queen"] = (
		SfxVoice
		. new(61)
		. tone(196.0, 196.0, 0.16, 0.8, 0.0, SfxVoice.Wave.SAW)
		. tone(196.0, 196.0, 0.12, 0.8, 0.17, SfxVoice.Wave.SAW)
		. tone(294.0, 286.0, 0.5, 1.0, 0.3, SfxVoice.Wave.SAW, 9.0)
		. stream(LOUD)
	)
	# The roach king stamps before he comes.
	to[&"boss_roach_king"] = (
		SfxVoice
		. new(62)
		. tone(110.0, 45.0, 0.22, 1.0)
		. noise(900.0, 200.0, 0.15, 0.7)
		. tone(110.0, 45.0, 0.22, 1.0, 0.26)
		. noise(900.0, 200.0, 0.15, 0.7, 0.26)
		. tone(130.0, 90.0, 0.42, 0.7, 0.5, SfxVoice.Wave.SAW, 14.0)
		. stream(LOUD)
	)
	# The centipede: feet, feet, feet.
	var feet: SfxVoice = SfxVoice.new(63)
	for foot: int in 18:
		var pitch: float = 820.0 + 160.0 * sin(float(foot) * 1.3)
		var loud: float = 0.4 + 0.6 * sin(PI * float(foot) / 17.0)
		feet.strike(pitch, 0.05, loud, SfxVoice.WOOD, float(foot) * 0.042)
	to[&"boss_centipede"] = feet.stream(NORMAL)
	# The stag beetle blows a horn.
	to[&"boss_stag"] = (
		SfxVoice
		. new(64)
		. tone(110.0, 147.0, 0.2, 0.8, 0.0, SfxVoice.Wave.SAW)
		. tone(147.0, 143.0, 0.7, 1.0, 0.16, SfxVoice.Wave.SAW)
		. tone(220.0, 215.0, 0.6, 0.4, 0.2, SfxVoice.Wave.SAW)
		. stream(LOUD)
	)
	# The dung beetle: a heavy ball rolls up and stops.
	to[&"boss_dung_beetle"] = (
		SfxVoice
		. new(65)
		. noise(240.0, 420.0, 0.8, 1.0, 0.0, 9.0)
		. tone(62.0, 88.0, 0.7, 0.8, 0.0, SfxVoice.Wave.TRIANGLE, 9.0)
		. tone(140.0, 60.0, 0.2, 1.0, 0.72)
		. stream(LOUD)
	)
	to[&"boss_pop"] = (
		SfxVoice
		. new(66)
		. noise(4200.0, 300.0, 0.3, 1.0)
		. tone(300.0, 60.0, 0.35, 1.0)
		. strike(660.0, 0.4, 0.5, SfxVoice.TIN, 0.08)
		. strike(990.0, 0.5, 0.5, SfxVoice.TIN, 0.2)
		. stream(LOUD)
	)


static func _room_things(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# The beetle kicks the wagon: wood, and everything in it jumps.
	to[&"kick"] = (
		SfxVoice
		. new(71)
		. strike(180.0, 0.16, 1.0, SfxVoice.WOOD)
		. strike(1150.0, 0.12, 0.35, SfxVoice.TIN, 0.05)
		. strike(1430.0, 0.12, 0.3, SfxVoice.TIN, 0.11)
		. stream(LOUD)
	)
	# The wagon rolls: small wheels on sand and a bell at the end.
	var wheels: SfxVoice = SfxVoice.new(72)
	wheels.noise(500.0, 800.0, 0.7, 0.7, 0.0, 12.0)
	for knock: int in 6:
		wheels.strike(
			330.0 + 40.0 * float(knock % 2), 0.06, 0.5, SfxVoice.WOOD, float(knock) * 0.11
		)
	wheels.strike(1568.0, 0.5, 0.5, SfxVoice.GLASS, 0.66)
	to[&"wagon"] = wheels.stream(NORMAL)


## The moments a player waits for: an upgrade, a boss at the door, a cleared wave, the
## windows of the house at the end.
static func _moments(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# A toy gets better: a swish, a click into place and three rising glass notes.
	to[&"toy_upgrade"] = (
		SfxVoice
		. new(81)
		. noise(900.0, 5200.0, 0.16, 0.5)
		. strike(220.0, 0.12, 0.7, SfxVoice.WOOD, 0.02)
		. strike(784.0, 0.3, 0.55, SfxVoice.GLASS, 0.06)
		. strike(988.0, 0.3, 0.55, SfxVoice.GLASS, 0.12)
		. strike(1319.0, 0.55, 0.65, SfxVoice.GLASS, 0.18)
		. stream(NORMAL)
	)
	# Something big at the door: two deep drum hits under a rising rumble.
	to[&"boss_arrive"] = (
		SfxVoice
		. new(82)
		. noise(120.0, 900.0, 0.9, 0.55)
		. tone(70.0, 46.0, 0.45, 1.0)
		. strike(98.0, 0.5, 0.8, SfxVoice.WOOD, 0.0)
		. tone(66.0, 42.0, 0.6, 1.0, 0.42)
		. strike(92.0, 0.6, 0.9, SfxVoice.WOOD, 0.42)
		. stream(LOUD)
	)
	# A wave is done: a bright run up the scale and a ringing top note.
	var clear: SfxVoice = SfxVoice.new(83)
	var steps: PackedFloat32Array = [523.0, 659.0, 784.0, 1047.0]
	for note: int in steps.size():
		clear.strike(steps[note], 0.32 if note < 3 else 0.8, 0.7, SfxVoice.GLASS, 0.08 * note)
	clear.tone(1047.0, 1047.0, 0.7, 0.18, 0.24, SfxVoice.Wave.TRIANGLE, 7.0)
	to[&"wave_clear"] = clear.stream(NORMAL)
	# The wave of a boss is done: the same run, a chord under it and bells.
	var boss_clear: SfxVoice = SfxVoice.new(84)
	for note: int in steps.size():
		boss_clear.strike(steps[note], 0.4, 0.7, SfxVoice.TIN, 0.09 * note)
	for chord: float in [262.0, 330.0, 392.0]:
		boss_clear.tone(chord, chord, 1.1, 0.35, 0.36, SfxVoice.Wave.TRIANGLE, 5.0)
	boss_clear.strike(1568.0, 0.9, 0.6, SfxVoice.GLASS, 0.36)
	boss_clear.strike(2093.0, 0.9, 0.45, SfxVoice.GLASS, 0.5)
	to[&"boss_clear"] = boss_clear.stream(LOUD)
	# The windows of the house light up one after the other, each a note higher.
	var bells: PackedFloat32Array = [659.0, 784.0, 880.0, 1047.0, 1319.0]
	for window: int in bells.size():
		to[StringName("window_%d" % window)] = (
			SfxVoice
			. new(85 + window)
			. strike(bells[window], 0.9, 1.0, SfxVoice.GLASS)
			. strike(bells[window] * 0.5, 0.7, 0.35, SfxVoice.GLASS, 0.02)
			. stream(SOFT)
		)
	# A golden window sparkles on top of its note.
	var sparkle: SfxVoice = SfxVoice.new(91)
	for twinkle: int in 5:
		sparkle.strike(
			2093.0 + 260.0 * float(twinkle % 3), 0.2, 0.5, SfxVoice.GLASS, 0.06 * twinkle
		)
	to[&"window_gold"] = sparkle.stream(SOFT)
