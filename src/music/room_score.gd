class_name RoomScore
extends RefCounted
## The music of the six rooms, see MusicBook. Every room has the same eight layers:
##   bed     the air of the room, nearly always there
##   voice   one bowed voice in the middle, over the bed: small speakers play nothing below 500 Hz
##   tune    what the old music box became in this room, twice as long as the bed
##   answer  a few tones from far away, with a length of its own
##   clock   somebody wound something up: it runs while a wave does
##   march   what comes over the rug, more of it in later waves
##   strain  the last waves, and a toy box that is nearly empty
##   boss    while the boss is in the room
## Building is bed, tune and answer. A wave grows out of that: clock and march play the chords of
## the same bed, so nothing has to stop and nothing starts anew. MusicPlan sets the levels.

const FADE: float = 3.5
const PHRYGIAN: PackedInt32Array = [0, 1, 3, 5, 7, 8, 10]
## Harmonic minor: a step that is too wide right under the root.
const DUSTY: PackedInt32Array = [0, 2, 3, 5, 7, 8, 11]
const ANSWER_BARS: int = 11
## Loudness of the layers in every room, see MusicLayer.loud.
const LOUD: Dictionary[StringName, float] = {
	&"bed": 0.058,
	&"voice": 0.08,
	&"tune": 0.087,
	&"answer": 0.045,
	&"clock": 0.036,
	&"march": 0.075,
	&"strain": 0.06,
	&"boss": 0.087,
}


static func themes() -> Array[MusicTheme]:
	return [bedroom(), kitchen(), bathroom(), attic(), garden(), CellarScore.cellar()]


static func _theme(
	room: int, root: int, scale: PackedInt32Array, beats: float, chords: PackedInt32Array
) -> MusicTheme:
	var theme: MusicTheme = MusicTheme.create(StringName(RoomCatalog.IDS[room]), root, scale)
	theme.tempo(beats, 4.0)
	theme.bar_count = chords.size()
	theme.chords = chords
	theme.room = 1.9
	theme.layer_fade = FADE
	return theme


static func _layer(id: StringName, parts: Array[MusicPart], bars: int = 0) -> MusicLayer:
	var stereo: bool = id == &"bed" or id == &"tune"
	var layer: MusicLayer = MusicLayer.of(id, parts, stereo, 1.0 if id == &"bed" else 0.0)
	return layer.lasting(bars).as_loud_as(LOUD[id])


## Long chords close together, two bars each. Their root is left to deeper instruments.
static func _air(voice: StringName, octave: int, gain: float) -> MusicPart:
	return MusicBook.part(voice, octave, gain, ["2+3+4 -*", "- -*"]).chordal().placed(0.0, 0.9).wet(
		0.4
	)


## The voice that is left on a phone: long tones of the chord, a bar or more each, and a breath.
static func _voice(loud: float, bars: PackedStringArray, octave: int = 1) -> MusicLayer:
	var part: MusicPart = MusicBook.part(&"bow", octave, 0.3, bars).chordal().wet(0.55)
	return _layer(&"voice", [part]).as_loud_as(loud)


## The ticking of a clockwork, the second stroke of a pair a little lower.
static func _ticks(gain: float, bars: PackedStringArray) -> MusicPart:
	return MusicBook.part(&"tick", 0, gain, bars).wet(0.35)


## Bedroom: the box itself stands here. A comb with worn tines over a few felt keys; in a wave
## somebody plucks a low string to its clockwork.
static func bedroom() -> MusicTheme:
	var chords: PackedInt32Array = [0, 0, -1, -1, 2, 2, -3, -3, 0, 0, 3, 3, -1, -1, -3, -3]
	var theme: MusicTheme = _theme(RoomCatalog.Room.BEDROOM, 50, MusicTheme.DORIAN, 58.0, chords)
	var hands: MusicPart = (
		MusicBook
		. part(&"felt", -1, 0.4, ["0 - - - 2? - - -", ". . 4? - - - . ."])
		. chordal()
		. placed(-0.2)
		. wet(0.35)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"comb",
			1,
			0.5,
			[
				"4 - - 5 2 - - -",
				". . 1 - 4 - - -",
				"3 - - 4 1 - - -",
				"- - - - . . . .",
				"2 - - 3 6 - - -",
				". . 5 - 4 - - -",
				"1 - - 2 -1 - - -",
				"- - - - . . . .",
				"7 - - 8 4 - - -",
				". . 5 - 2 - - -",
				"3 - - 5 7 - - -",
				". . 5 - 3 - - -",
				"6 - - 4 1 - - -",
				". . 3 - 1 - - -",
				"-1 - - 0 -3 - - -",
				"- - - - . . . .",
				"",
				". . 4? - 5 - - -",
				"8 - - 6 3 - - -",
				"- - - - . . . .",
				"9 - - 8 6 - - -",
				". . 4 - 2 - - -",
				"4 - - 6 1 - - -",
				"- - - - . . . .",
				"4 - - 5 2 - - -",
				". . 1 - 0 - - -",
				"3 - - 2 0 - - -",
				". . -2 - 0 - - -",
				"1 - - 0 -1 - - -",
				"- - - - . . . .",
				"-1? - - - 1? - - -",
				"",
			]
		)
		. placed(0.15, 0.3)
		. wet(0.5)
	)
	var far: MusicPart = (
		MusicBook
		. part(&"felt", 1, 0.3, ["", ". . . . 4? - 3? -", "", "", "0? - - - - . . .", ""])
		. wet(0.8)
	)
	var strings: MusicPart = (
		MusicBook
		. part(&"pluck", -1, 0.42, ["0 . 2? . 3 . 2? .", "0 . 2? . 4 . 2? ."])
		. chordal()
		. wet(0.3)
	)
	var feet: MusicPart = (
		MusicBook.part(&"thump", 0, 0.34, ["0 . . . 0? . . .", "0 . . 0? . . . ."]).wet(0.25)
	)
	var climb: MusicPart = (
		MusicBook.part(&"bow", 0, 0.34, ["0 - - - 1 - - -", "2 - - - 1 - - -"]).chordal().wet(0.35)
	)
	var queen: MusicPart = (
		MusicBook.part(&"bow", 0, 0.44, ["0 - - 1 -3 - - -", "- - - - 0 - - -"]).wet(0.35)
	)
	var steps: MusicPart = (
		MusicBook.part(&"tom", -6, 0.5, ["0 . . 0? . . 0 .", "0 . . 0? . 2? . ."]).wet(0.3)
	)
	theme.layers = [
		_layer(&"bed", [_air(&"pad", 0, 0.2), hands]),
		_voice(0.092, ["4 - - - 5 - - -", "- - - - 4 - - -", "5 - - - - - - -", "4 - - - - - . ."]),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [far], ANSWER_BARS),
		_layer(&"clock", [_ticks(0.12, ["0 . -4 . 0 . -4 ."]), _pulse(&"kalimba", 0, 0.2)]),
		_layer(&"march", [strings, feet]),
		_layer(&"strain", [climb, _pulse(&"felt", -1, 0.24)]),
		_layer(&"boss", [queen, steps]),
	]
	return theme


## The same tone on every half beat, on the root of the bar.
static func _pulse(voice: StringName, octave: int, gain: float) -> MusicPart:
	return MusicBook.part(voice, octave, gain, ["0? . 0? . 0? . 0? ."]).chordal().wet(0.35)


## Kitchen: three beats that limp, on wood and gut, with a pot somewhere. The belts are a
## plucked line that never stops.
static func kitchen() -> MusicTheme:
	var chords: PackedInt32Array = [
		0, 0, -2, -2, 3, 3, -3, -3, 0, 0, 2, 2, -4, -4, -3, -3, -2, -2, 3, 3, -3, -3, 0, 0
	]
	var theme: MusicTheme = _theme(RoomCatalog.Room.KITCHEN, 45, MusicTheme.MINOR, 66.0, chords)
	theme.tempo(66.0, 3.0)
	theme.steps_per_bar = 6
	theme.room = 1.5
	var hands: MusicPart = (
		MusicBook
		. part(&"pluck", 0, 0.34, ["0 - . 2? . .", ". . 4? . 2? ."])
		. chordal()
		. placed(-0.25)
		. wet(0.4)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"marimba",
			1,
			0.56,
			[
				"4 - 5 2 - -",
				". . 1 4 - -",
				"5 - 4 0 - -",
				"- - - . . .",
				"3 - 5 7 - -",
				". . 5 3 - -",
				"4 - 3 1 - -",
				"- - - . . .",
				"7 - 8 4 - -",
				". . 2 4 - -",
				"6 - 4 2 - -",
				". . 4 6 - -",
				"5 - 3 0 - -",
				". . 1 3 - -",
				"1 - 2 -1 - -",
				"- - - . . .",
				"0 - 2 5 - -",
				". . 4 2 - -",
				"3 - 2 0 - -",
				"",
				"1 - -1 -3 - -",
				". . -1 1 - -",
				"0 - - - - -",
				"- - - . . .",
				"",
				"",
				". . 7? 5 - -",
				"- - - . . .",
				"7 - 5 3 - -",
				". . 0? 3 - -",
				"8 - 6 4 - -",
				"- - - . . .",
				"9 - 8 7 - -",
				". . 4 2 - -",
				"4 - 2 6 - -",
				"- - - . . .",
				"3 - 5 0 - -",
				". . 3 5 - -",
				"4 - 1 3 - -",
				"- - - . . .",
				"2 - 0 5 - -",
				"",
				"3 - 5 7 - -",
				". . 5 3 - -",
				"4 - 3 1 - -",
				"- - - . . .",
				"2? - 1? 0 - -",
				"",
			]
		)
		. placed(0.15, 0.3)
		. wet(0.45)
	)
	var pots: MusicPart = (
		MusicBook
		. part(&"iron", 1, 0.16, ["", ". . . 4? - -", "", "", "", "0? - - - - -", ""])
		. wet(0.8)
	)
	var belt: MusicPart = (
		MusicBook.part(&"pluck", -1, 0.4, ["0 2? 0 3 0 2?", "0 2? 0 4 0 2?"]).chordal().wet(0.25)
	)
	var knock: MusicPart = MusicBook.part(&"thump", 1, 0.32, ["0 . . 0? . .", "0 . . . . 0?"])
	var saw: MusicPart = (
		MusicBook
		. part(&"bow", 0, 0.34, ["0 - - 1 - -", "2 - - 1 - -", "2 - - 3 - -", "2 - - 1 - -"])
		. chordal()
		. wet(0.35)
	)
	var king: MusicPart = MusicBook.part(&"bow", 0, 0.44, ["0 - 1 -3 - -", "- - - 0 - -"]).wet(0.35)
	var lids: MusicPart = (
		MusicBook.part(&"iron", -1, 0.2, ["0 - - - - -", "- - - - - -"]).chordal().wet(0.5)
	)
	var stomp: MusicPart = MusicBook.part(&"tom", -8, 0.5, ["0 . 0? 0 . .", "0 . . 0 . 3?"])
	theme.layers = [
		_layer(&"bed", [_air(&"pad", 0, 0.2), hands]),
		_voice(0.128, ["6 - - 7 - -", "- - - 6 - -", "5 - - - - -", "6 - - - - ."]),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [pots], 17),
		_layer(
			&"clock",
			[_ticks(0.12, ["0 . -4 0 . -4"]), MusicBook.part(&"wood", -6, 0.1, [". . . 0? . ."])]
		),
		_layer(&"march", [belt, knock.wet(0.25)]),
		_layer(&"strain", [saw]),
		_layer(&"boss", [king, lids, stomp.wet(0.3)]),
	]
	return theme


## Bathroom: tiles that keep every tone for a long time, drops, and something in the pipe that
## breathes.
static func bathroom() -> MusicTheme:
	var chords: PackedInt32Array = [0, 0, 1, 1, -1, -1, 0, 0, -2, -2, 1, 1]
	var theme: MusicTheme = _theme(RoomCatalog.Room.BATHROOM, 52, PHRYGIAN, 47.0, chords)
	theme.room = 3.4
	var pipe: MusicPart = (
		MusicBook.part(&"breath", 1, 0.025, ["0 -*", "- - - - . . . ."]).chordal().wet(0.5)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"bell",
			1,
			0.3,
			[
				"4 - - 5 2 - - -",
				"- - - - . . . .",
				"3 - - 5 1 - - -",
				"- - - - . . . .",
				"6 - - 3 1 - - -",
				". . . . 3 - - -",
				"2 - - 1 0 - - -",
				"",
				"7 - - 5 2 - - -",
				". . 4 - 5 - - -",
				"5 - - 3 1 - - -",
				"- - - - . . . .",
				"",
				". . 7 - 4 - - -",
				"8 - - 7 5 - - -",
				"- - - - . . . .",
				"3 - - 4 6 - - -",
				"- - - - . . . .",
				"4 - - 2 0 - - -",
				"- - - - . . . .",
				"2 - - 3 5 - - -",
				". . 4 - 2 - - -",
				"1 - - 0 -2 - - -",
				"- - - - . . . .",
			]
		)
		. placed(0.1, 0.5)
		. wet(0.6)
	)
	var drops: MusicPart = (
		MusicBook
		. part(
			&"kalimba",
			2,
			0.34,
			[
				". . 4? . . . . .",
				"",
				". . . . . 0? . .",
				"2? . . . . . 4? .",
				"",
				"",
				"0? . . . . . . ."
			]
		)
		. wet(0.9)
	)
	var leak: MusicPart = (
		MusicBook
		. part(&"kalimba", 0, 0.34, ["0 . 3? . 2 . . 3?", "0 . 3? . 4 . 2? ."])
		. chordal()
		. wet(0.4)
	)
	var legs: MusicPart = (
		MusicBook
		. part(&"marimba", -1, 0.5, ["0 . 0? 2? 0 . 0? .", "0 . 0? 2? 3 . 2? ."])
		. chordal()
		. wet(0.35)
	)
	var skin: MusicPart = MusicBook.part(
		&"thump", -2, 0.36, ["0 . . . . . 0? .", "0 . . . 0? . . ."]
	)
	var high: MusicPart = (
		MusicBook.part(&"bow", 1, 0.24, ["0 - - - - - - -", "1 - - - 0 - - -"]).chordal().wet(0.5)
	)
	var tail: MusicPart = (
		MusicBook.part(&"marimba", -1, 0.5, ["0 0? 1 0? -3 0? 0 .", "0 0? 1 0? 2 1? 0 ."]).wet(0.4)
	)
	var deep: MusicPart = MusicBook.part(&"drone", 0, 0.4, ["0 -*", "- -*", "1 -*", "- -*"]).wet(
		0.3
	)
	theme.layers = [
		_layer(&"bed", [_air(&"pad", 0, 0.2), pipe]),
		_voice(0.054, ["4 - - - - - - -", "5 - - - 4 - - -", "3 - - - - - - -", "- - - - . . . ."]),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [drops], ANSWER_BARS),
		_layer(&"clock", [leak, _ticks(0.07, ["0 . . . -4 . . ."])]),
		_layer(&"march", [legs, skin.wet(0.4)]),
		_layer(&"strain", [high, _pulse(&"bass", 0, 0.3)]),
		_layer(&"boss", [tail, deep]),
	]
	return theme


## Attic: everything under dust. Two bowed strings that were not tuned for years, wood that
## works, and the tune one string at a time.
static func attic() -> MusicTheme:
	var chords: PackedInt32Array = [0, 0, 3, 3, -2, -2, -3, -3, 0, 0, 3, -3]
	var theme: MusicTheme = _theme(RoomCatalog.Room.ATTIC, 48, DUSTY, 51.0, chords)
	theme.room = 2.2
	var ground: MusicPart = (
		MusicBook.part(&"bow", 0, 0.24, ["0+2 -*", "- -*"]).chordal().placed(0.0, 0.9).wet(0.4)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"pluck",
			1,
			0.5,
			[
				"4 - - 5 2 - - -",
				". . 1 - 0 - - -",
				"3 - - 5 7 - - -",
				"- - - - . . . .",
				"7 - - 5 2 - - -",
				". . 3 - 2 - - -",
				"1 - - 3 -1 - - -",
				"- - - - . . . .",
				"2 - - 4 7 - - -",
				". . 6 - 7 - - -",
				"5 - - 3 0 - - -",
				"-1 - - 1 - - . .",
				"",
				". . 4? - 2 - - -",
				"5 - - 7 3 - - -",
				"- - - - . . . .",
				"2 - - 4 5 - - -",
				"- - - - . . . .",
				"4 - - 3 1 - - -",
				"- - - - . . . .",
				"0 - - 1 2 - - -",
				". . 4 - 2 - - -",
				"3 - - 2 0 - - -",
				"-1? - - - . . . .",
			]
		)
		. placed(0.1, 0.4)
		. wet(0.5)
	)
	var creak: MusicPart = (
		MusicBook
		. part(&"wood", -9, 0.14, ["", ". . . 0? . . . .", "", "", ". 0? -1? . . . . .", "", ""])
		. wet(0.8)
	)
	var lost: MusicPart = (
		MusicBook
		. part(&"comb", 2, 0.22, ["", "", ". . . . 4? - - -", "", "", "", "0? - - - - - - -"])
		. wet(0.9)
	)
	var wheel: MusicPart = (
		MusicBook
		. part(&"pluck", 0, 0.34, ["0 . . 2? . . 3? .", ". . 2? . . 4? . ."])
		. chordal()
		. wet(0.4)
	)
	var both: MusicPart = (
		MusicBook
		. part(&"pluck", -1, 0.44, ["0 . 0? 0 . 0? 2 .", "0 . 0? 0 . 0? 3 ."])
		. chordal()
		. wet(0.3)
	)
	var boards: MusicPart = MusicBook.part(&"thump", -1, 0.36, ["0 . . 0? . . 0 ."])
	var wire: MusicPart = (
		MusicBook.part(&"bow", 1, 0.26, ["0 - - - 1 - - -", "2 - - - - - - -"]).chordal().wet(0.45)
	)
	var horns: MusicPart = (
		MusicBook.part(&"bow", 0, 0.44, ["0 - - 1 -1 - - -", "- - - - 0 - - -"]).wet(0.35)
	)
	var charge: MusicPart = (
		MusicBook.part(&"tom", -7, 0.5, ["0 . 0? 0 . . 0 0?", "0 . . 0 . 2? . ."]).wet(0.35)
	)
	theme.layers = [
		_layer(&"bed", [ground, _air(&"pad", 0, 0.13)]),
		_voice(0.08, ["5 - - - - - - -", "4 - - - 5 - - -", "6 - - - 5 - - -", "- - - - - - . ."]),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [creak, lost], ANSWER_BARS),
		_layer(&"clock", [wheel, _ticks(0.09, ["0 . . -4 . . 0 ."])]),
		_layer(&"march", [both, boards.wet(0.3)]),
		_layer(&"strain", [wire, _pulse(&"felt", -1, 0.26)]),
		_layer(&"boss", [horns, charge]),
	]
	return theme


## Garden: outside at last, wind in it and more air between the tones. The strings are those of
## the bedroom and the box plays with them: all that was heard on the way comes together.
static func garden() -> MusicTheme:
	var chords: PackedInt32Array = [0, 0, 3, 3, -1, -1, 0, 0, 2, 2, 3, 3, -1, -1, -3, -3]
	var theme: MusicTheme = _theme(RoomCatalog.Room.GARDEN, 43, MusicTheme.DORIAN, 62.0, chords)
	theme.room = 2.4
	var wind: MusicPart = (
		MusicBook
		. part(&"breath", 1, 0.02, ["0 -*", "- -*", "1 - - - - . . .", ""])
		. chordal()
		. wet(0.5)
	)
	var harp: MusicPart = (
		MusicBook
		. part(&"pluck", 0, 0.32, ["0 . 2 . 4? . . .", ". . 5? . 4? . 2? ."])
		. chordal()
		. placed(-0.25)
		. wet(0.45)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"kalimba",
			2,
			0.5,
			[
				"0 - - 1 4 - - -",
				". . 5 - 2 - - -",
				"3 - - 5 7 - - -",
				"- - - - . . . .",
				"8 - - 6 3 - - -",
				". . 4 - 1 - - -",
				"2 - - 1 0 - - -",
				"- - - - . . . .",
				"4 - - 6 9 - - -",
				". . 8 - 6 - - -",
				"7 - - 5 3 - - -",
				". . 2 - 3 - - -",
				"1 - - 3 6 - - -",
				"- - - - . . . .",
				"4 - - 3 1 - - -",
				"-1 - - - . . . .",
				"",
				"",
				"5 - - 7 10 - - -",
				"- - - - . . . .",
				"10 - - 8 6 - - -",
				". . 3 - 1 - - -",
				"4 - - 2 0 - - -",
				"- - - - . . . .",
				"2 - - 4 6 - - -",
				". . 4 - 2 - - -",
				"3 - - 5 0 - - -",
				"",
				"-1 - - 1 3 - - -",
				"- - - - . . . .",
				"1 - - -1 -3 - - -",
				"- - - - . . . .",
			]
		)
		. placed(0.15, 0.3)
		. wet(0.5)
	)
	var box: MusicPart = (
		MusicBook
		. part(&"comb", 2, 0.24, ["", ". . . . 4? - 5? -", "2? - - - - - . .", "", "", "", ""])
		. wet(0.9)
	)
	var wheel: MusicPart = MusicBook.part(&"kalimba", 0, 0.3, ["0 . 2? . 3? . 2? ."]).chordal().wet(
		0.35
	)
	var strings: MusicPart = (
		MusicBook
		. part(&"pluck", 0, 0.44, ["0 . 2? 0 3 . 2? .", "0 . 2? 0 4 . 3? 2?"])
		. chordal()
		. wet(0.3)
	)
	var ground: MusicPart = (
		MusicBook.part(&"thump", 0, 0.38, ["0 . . 0? . . 0? .", "0 . . . 0? . . ."]).wet(0.25)
	)
	var climb: MusicPart = (
		MusicBook
		. part(&"bow", 0, 0.36, ["0 - - - 1 - - -", "2 - - - 3 - - -", "4 - - - 3 - - -", "2 -*"])
		. chordal()
		. wet(0.4)
	)
	var ball: MusicPart = (
		MusicBook
		. part(&"bow", 0, 0.44, ["0 - - 1 -3 - - -", "- - - - 0 - 2 -", "1 - - 0 -1 - - -", "0 -*"])
		. wet(0.35)
	)
	var kick: MusicPart = (
		MusicBook.part(&"tom", -8, 0.52, ["0 . 0? . 0 . 0? 0?", "0 . . 0 . 0? 2? ."]).wet(0.3)
	)
	theme.layers = [
		_layer(&"bed", [_air(&"pad", 0, 0.17), wind, harp]),
		_voice(0.088, ["6 - - - - - 7 -", "5 - - - - - - -", "6 - - - 7 - - -", "5 - - - - . . ."]),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [box], ANSWER_BARS),
		_layer(&"clock", [wheel, _ticks(0.09, ["0 . -4 . 0 . -4 ."])]),
		_layer(&"march", [strings, ground]),
		_layer(&"strain", [climb, _pulse(&"felt", 0, 0.24)]),
		_layer(&"boss", [ball, kick]),
	]
	return theme
