class_name MusicBook
extends RefCounted
## The music of Brickfort, written for this game. See docs/music.md for the notation.
##
## An old music box stands somewhere in the house and somebody keeps winding it up. Its tune
## begins with a tone, the one above it and a fall ("4 - - 5 2"), and every room turns that
## into something of its own, in another scale. The rooms are in RoomScore, here is what
## belongs to none of them: the menu, the end of a run and the ending.
##
## MusicPlan and RoomMusic decide what plays when.

const MENU: StringName = &"menu"
const VICTORY: StringName = &"victory"
const DEFEAT: StringName = &"defeat"
const ENDING: StringName = &"ending"


## The theme of the first screen comes first: it is rendered first.
static func themes() -> Array[MusicTheme]:
	var all: Array[MusicTheme] = [menu(), victory(), defeat()]
	all.append_array(RoomScore.themes())
	all.append(ending())
	return all


static func part(voice: StringName, octave: int, gain: float, bars: PackedStringArray) -> MusicPart:
	return MusicPart.of(voice, octave, gain, bars)


## The house at night: a felt piano that plays for itself, and the box answers from another room.
static func menu() -> MusicTheme:
	var theme: MusicTheme = MusicTheme.create(MENU, 45, MusicTheme.MINOR)
	theme.tempo(50.0, 4.0)
	theme.bar_count = 12
	theme.chords = [0, 0, -2, -2, 2, 2, -1, -1, -4, -4, -3, -3]
	theme.room = 2.6
	theme.layer_fade = 5.0
	var chords: MusicPart = (
		part(
			&"pad",
			0,
			0.2,
			[
				"0+4+9 -*",
				"- -*",
				"-2+2+7 -*",
				"- -*",
				"2+4+8 -*",
				"- -*",
				"-1+3+8 -*",
				"- -*",
				"-4+3+7 -*",
				"- -*",
				"-3+1+6 -*",
				"- -*",
			]
		)
		. placed(0.0, 1.0)
		. wet(0.4)
	)
	var low: MusicPart = (
		part(&"felt", 0, 0.42, ["0 - - - 2? - - -", ". . 4? - - - . ."])
		. chordal()
		. placed(-0.2)
		. wet(0.35)
	)
	var tune: MusicPart = (
		part(
			&"felt",
			1,
			0.62,
			[
				"4 - - 5 2 - - -",
				". . 1 - 0 - - -",
				"2 - - 0 -2 - - -",
				"- - - - . . . .",
				"4 - - 6 9 - - -",
				". . 8 - 6 - - -",
				"8 - - 6 3 - - -",
				"- - - - . . . .",
				"5 - - 7 3 - - -",
				". . 4 - 5 - - -",
				"4 - - 3 1 - - -",
				"- - - - . . . .",
				"",
				". . 4? - 7 - - -",
				"9 - - 7 5 - - -",
				"- - - - . . . .",
				"6 - - 4 2 - - -",
				". . 3 - 4 - - -",
				"3 - - 1 -1 - - -",
				"- - - - . . . .",
				"0 - - 2 3 - - -",
				". . 5 - 3 - - -",
				"1 - - 2? 1 - - -",
				"- - - - . . . .",
			]
		)
		. placed(0.12)
		. wet(0.5)
	)
	var under: MusicPart = (
		part(&"felt", 1, 0.26, ["", ". . . . -3? - - -", "", "", "", "-1? - - - . . . ."])
		. placed(-0.25)
		. wet(0.5)
	)
	var box: MusicPart = (
		part(
			&"comb",
			2,
			0.3,
			[
				"",
				". . . . 4? - 5? -",
				"2 - - - - - . .",
				"",
				"",
				". 4? - - 1 - - -",
				"",
				"",
				". . 4? - 0 - - -",
				"",
				"",
			]
		)
		. placed(0.45)
		. wet(0.85)
	)
	theme.layers = [
		MusicLayer.of(&"bed", [chords, low]).as_loud_as(0.0675),
		MusicLayer.of(&"tune", [tune, under], true, 0.0).lasting(24).as_loud_as(0.093),
		MusicLayer.of(&"answer", [box], false, 0.0).lasting(11).as_loud_as(0.048),
	]
	return theme


## The run is won: the box plays its first bar the right way round, and it is a major one.
static func victory() -> MusicTheme:
	var theme: MusicTheme = _sting(VICTORY, 48, MusicTheme.MAJOR, 84.0, 4, [0, 3, 4, 0])
	var box: MusicPart = (
		part(
			&"comb",
			2,
			0.5,
			["4 - 5 - 2 - 4 -", "5 - 7 - 3 - 5 -", "6 - 8 - 4 - 6 -", "9 - - - - - - -"]
		)
		. placed(0.15, 0.5)
		. wet(0.6)
	)
	var hands: MusicPart = (
		part(&"felt", 0, 0.5, ["0 2 4 - - - - -", "0 2 4 - - - - -", "0 2 4 - - - - -", "0+4+7 -*"])
		. chordal()
		. wet(0.4)
	)
	var strings: MusicPart = part(&"bow", 0, 0.3, ["0+4 -*", "0+5 -*", "1+4 -*", "0+4 -*"])
	theme.layers = [
		MusicLayer.of(&"all", [box, hands, strings.placed(0.0, 0.8).wet(0.4)]).as_loud_as(0.127)
	]
	return theme


## The run is lost: the same bar in minor, and nobody has wound the box up. The gaps grow.
static func defeat() -> MusicTheme:
	var theme: MusicTheme = _sting(DEFEAT, 48, MusicTheme.MINOR, 66.0, 5, [0, 0, -2, 0, 0])
	var box: MusicPart = (
		part(
			&"comb",
			1,
			0.55,
			[
				"4 . 5 . 2 . . 4",
				". . 1 . . . 2 .",
				". . 0 - - - . .",
				". -1? - - - - . .",
				"-3? - - - - - - -",
			]
		)
		. placed(0.1)
		. wet(0.65)
	)
	var ticks: MusicPart = (
		part(&"tick", 0, 0.1, ["0 . 0 . 0 . . 0", ". . 0 . . . 0? .", ". . 0? . . . . .", "", ""])
		. placed(-0.2)
		. wet(0.4)
	)
	var low: MusicPart = (
		part(&"bow", -1, 0.4, ["0 -*", "- -*", "-2 -*", "0 -*", "- - - - . . . ."])
		. placed(0.0, 0.7)
		. wet(0.35)
	)
	theme.layers = [MusicLayer.of(&"all", [box, ticks, low]).as_loud_as(0.115)]
	return theme


## Both stand on C, where the short sounds of a won and a lost run end.
static func _sting(
	id: StringName,
	root: int,
	scale: PackedInt32Array,
	beats: float,
	bars: int,
	chords: PackedInt32Array
) -> MusicTheme:
	var theme: MusicTheme = MusicTheme.create(id, root, scale)
	theme.tempo(beats, 4.0)
	theme.bar_count = bars
	theme.chords = chords
	theme.loops = false
	theme.room = 2.2
	return theme


## The house from outside, one window after the other: the whole tune in major, at last with
## strings under it.
static func ending() -> MusicTheme:
	var theme: MusicTheme = MusicTheme.create(ENDING, 50, MusicTheme.MAJOR)
	theme.tempo(58.0, 4.0)
	theme.bar_count = 16
	theme.chords = [0, 0, 3, 3, 1, 1, -3, -3, -2, -2, 3, 3, -3, -3, 0, 0]
	theme.room = 2.6
	theme.layer_fade = 4.0
	var chords: MusicPart = (
		part(
			&"pad",
			0,
			0.2,
			[
				"0+4+9 -*",
				"- -*",
				"-4+3+7 -*",
				"- -*",
				"1+5+8 -*",
				"- -*",
				"-3+4+8 -*",
				"- -*",
				"-2+2+7 -*",
				"- -*",
				"-4+3+5 -*",
				"- -*",
				"-3+1+6 -*",
				"- -*",
				"0+4+7 -*",
				"- -*",
			]
		)
		. placed(0.0, 1.0)
		. wet(0.4)
	)
	var hands: MusicPart = (
		part(&"felt", 0, 0.34, ["0 - 2 - 4? - 2 -", "3? - 2 - . . . ."])
		. chordal()
		. placed(-0.2)
		. wet(0.4)
	)
	var tune: MusicPart = (
		part(
			&"comb",
			1,
			0.5,
			[
				"4 - - 5 2 - - -",
				". . 1 - 4 - - -",
				"3 - - 5 7 - - -",
				"- - - - . . . .",
				"8 - - 7 5 - - -",
				". . 3 - 1 - - -",
				"4 - - 6 8 - - -",
				"- - - - . . . .",
				"9 - - 8 7 - - -",
				". . 5 - 2 - - -",
				"3 - - 4 5 - - -",
				". . 7 - 5 - - -",
				"6 - - 4 1 - - -",
				". . 3 - 1 - - -",
				"2 - - 1 0 - - -",
				"- - - - . . . .",
			]
		)
		. placed(0.12, 0.4)
		. wet(0.55)
	)
	var strings: MusicPart = (
		part(
			&"bow",
			1,
			0.24,
			[
				"2 -*",
				"- - - - 4 - - -",
				"5 -*",
				"- - - - 3 - - -",
				"5 -*",
				"- - - - 3 - - -",
				"4 -*",
				"- - - - 1 - - -",
				"2 -*",
				"- - - - 0 - - -",
				"3 -*",
				"- - - - 5 - - -",
				"4 -*",
				"- - - - 3 - - -",
				"2 -*",
				"- -*",
			]
		)
		. placed(-0.1, 0.6)
		. wet(0.45)
	)
	theme.layers = [
		MusicLayer.of(&"bed", [chords, hands]).as_loud_as(0.072),
		MusicLayer.of(&"tune", [tune]).as_loud_as(0.099),
		MusicLayer.of(&"strings", [strings], true, 0.0).as_loud_as(0.054),
	]
	return theme
