class_name CardSounds
extends RefCounted
## The sounds of the cards of an evening and of the guests, made like all others (SfxVoice). Dry and
## small: wood, tin, paper, a low string.

## Loudest sample, on the scale of ToyRoomSounds: its normal and its loud one.
const SOFT: float = 0.28
const NORMAL: float = 0.45


static func add(to: Dictionary[StringName, AudioStreamWAV]) -> void:
	# Two cards slide over a table.
	to[&"card_deal"] = (
		SfxVoice
		. new(201)
		. noise(3200.0, 1100.0, 0.13, 0.8)
		. noise(3000.0, 900.0, 0.14, 0.9, 0.16)
		. strike(190.0, 0.06, 0.5, SfxVoice.WOOD, 0.27)
		. stream(SOFT)
	)
	# One is put down flat.
	to[&"card_pick"] = (
		SfxVoice
		. new(202)
		. noise(2400.0, 700.0, 0.07, 0.7)
		. strike(150.0, 0.12, 1.0, SfxVoice.WOOD, 0.05)
		. strike(98.0, 0.3, 0.5, SfxVoice.WOOD, 0.06)
		. stream(NORMAL)
	)
	var march: SfxVoice = SfxVoice.new(203)
	for beat: int in 5:
		var at: float = [0.0, 0.22, 0.44, 0.55, 0.66][beat]
		march.strike(330.0, 0.07, 0.9 if beat % 2 == 0 else 0.6, SfxVoice.TIN, at)
		march.noise(2600.0, 1400.0, 0.05, 0.5, at)
	to[&"drum_march"] = march.stream(SOFT * 0.7)
	to[&"drum_stop"] = (
		SfxVoice
		. new(204)
		. strike(300.0, 0.1, 1.0, SfxVoice.TIN)
		. strike(1500.0, 0.05, 0.4, SfxVoice.WOOD, 0.09)
		. strike(1250.0, 0.05, 0.35, SfxVoice.WOOD, 0.16)
		. stream(NORMAL)
	)
	to[&"stud_out"] = (
		SfxVoice
		. new(205)
		. tone(180.0, 520.0, 0.09, 0.9)
		. strike(1650.0, 0.12, 0.5, SfxVoice.TIN, 0.08)
		. stream(NORMAL)
	)
	to[&"stud_back"] = (
		SfxVoice
		. new(206)
		. strike(1650.0, 0.1, 0.5, SfxVoice.TIN)
		. tone(420.0, 170.0, 0.07, 0.9, 0.05)
		. stream(NORMAL)
	)
	# A toy winds down.
	to[&"toy_sleeps"] = (
		SfxVoice
		. new(207)
		. tone(300.0, 90.0, 0.5, 0.7, 0.0, SfxVoice.Wave.TRIANGLE, 11.0)
		. noise(900.0, 300.0, 0.3, 0.4)
		. stream(SOFT)
	)
	to[&"toy_wakes"] = (
		SfxVoice
		. new(208)
		. tone(110.0, 330.0, 0.24, 0.7, 0.0, SfxVoice.Wave.TRIANGLE, 16.0)
		. strike(880.0, 0.12, 0.35, SfxVoice.TIN, 0.2)
		. stream(SOFT)
	)
	to[&"tunnel_open"] = (
		SfxVoice
		. new(209)
		. noise(420.0, 160.0, 0.55, 1.0, 0.0, 14.0)
		. tone(80.0, 48.0, 0.3, 0.9, 0.3)
		. stream(NORMAL)
	)
	to[&"tunnel_shut"] = (
		SfxVoice
		. new(210)
		. tone(95.0, 40.0, 0.3, 1.0)
		. noise(600.0, 120.0, 0.5, 0.9, 0.04)
		. stream(NORMAL)
	)
	# Three clicks of a pick, the bolt, a hinge.
	to[&"lock_open"] = (
		SfxVoice
		. new(211)
		. strike(2100.0, 0.04, 0.5, SfxVoice.TIN)
		. strike(2300.0, 0.04, 0.5, SfxVoice.TIN, 0.13)
		. strike(420.0, 0.18, 1.0, SfxVoice.TIN, 0.3)
		. tone(150.0, 230.0, 0.45, 0.35, 0.42, SfxVoice.Wave.SAW, 21.0)
		. stream(NORMAL)
	)
	to[&"thread_torn"] = (
		SfxVoice
		. new(212)
		. tone(880.0, 210.0, 0.3, 0.8, 0.0, SfxVoice.Wave.TRIANGLE)
		. noise(5200.0, 2200.0, 0.05, 0.7)
		. stream(NORMAL)
	)
	to[&"twin_back"] = (
		SfxVoice
		. new(213)
		. strike(330.0, 0.25, 0.7, SfxVoice.WOOD)
		. strike(330.0, 0.25, 0.9, SfxVoice.WOOD, 0.12)
		. tone(165.0, 247.0, 0.3, 0.4, 0.1, SfxVoice.Wave.SAW)
		. stream(NORMAL)
	)
	# The lamp goes down: big slow wings.
	to[&"lamp_dark"] = (
		SfxVoice
		. new(214)
		. noise(260.0, 520.0, 0.22, 0.9)
		. noise(240.0, 480.0, 0.22, 0.8, 0.27)
		. tone(124.0, 98.0, 0.7, 0.35, 0.1, SfxVoice.Wave.TRIANGLE)
		. stream(NORMAL)
	)
	# Somebody knocks, and a low string answers with four notes.
	var guest: SfxVoice = SfxVoice.new(215)
	for knock: int in 3:
		guest.strike(140.0, 0.12, 1.0, SfxVoice.WOOD, 0.2 * float(knock))
	var notes: PackedFloat32Array = [146.8, 174.6, 164.8, 110.0]
	for note: int in notes.size():
		var at: float = 0.75 + 0.34 * float(note)
		var long: float = 0.42 if note < 3 else 1.3
		guest.tone(notes[note], notes[note], long, 0.55, at, SfxVoice.Wave.TRIANGLE, 5.0)
		guest.tone(notes[note] * 0.5, notes[note] * 0.5, long, 0.5, at, SfxVoice.Wave.SAW, 4.0)
	to[&"guest_in"] = guest.stream(NORMAL)
