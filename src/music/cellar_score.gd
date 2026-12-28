class_name CellarScore
extends RoomScore
## The music of the cellar, built like that of the other rooms (RoomScore).


## Cellar: the lowest place of the house. A drop falls into water with a long echo, the strings lie
## two floors down, and the tune of the box comes in pieces, as if it had to cross the ceiling.
static func cellar() -> MusicTheme:
	var chords: PackedInt32Array = [0, 0, -2, -2, 1, 1, 0, 0, 3, 3, -2, -2, 1, 1, 0, 0]
	var theme: MusicTheme = _theme(RoomCatalog.Room.CELLAR, 38, PHRYGIAN, 54.0, chords)
	theme.room = 3.1
	var drops: MusicPart = (
		MusicBook
		. part(
			&"kalimba", 3, 0.16, ["4? . . . . . . .", ". . . . . 2? . .", "", ". 0? . . . . . ."]
		)
		. placed(-0.35)
		. wet(0.95)
	)
	var tune: MusicPart = (
		MusicBook
		. part(
			&"comb",
			1,
			0.42,
			[
				"0 - - 1 4 - - -",
				"- - - - . . . .",
				"3 - - 1 -2 - - -",
				"- - - - . . . .",
				"1 - - 3 5 - - -",
				". . 4 - 3 - - -",
				"0 - - - - - - -",
				"",
				"7 - - 5 3 - - -",
				"- - - - . . . .",
				"5 - - 3 -2 - - -",
				"",
				"1 - - 0 1 - - -",
				". . 3 - 1 - - -",
				"0 - - - - - - -",
				"",
			]
		)
		. placed(0.2, 0.3)
		. wet(0.7)
	)
	var far: MusicPart = (
		MusicBook
		. part(&"felt", 2, 0.2, ["", "", ". . 4? - 1? - - -", "", "", "0? - - - - . . .", ""])
		. wet(0.95)
	)
	var pump: MusicPart = (
		MusicBook.part(&"thump", 0, 0.34, ["0 . . . 0 . 0? .", "0 . . . 0 . . 0?"]).wet(0.5)
	)
	var low: MusicPart = (
		MusicBook.part(&"bow", 0, 0.4, ["0 - - 0? - - 1 -", "0 - - - - - -1? -"]).chordal().wet(0.4)
	)
	var pluck: MusicPart = (
		MusicBook
		. part(&"pluck", 0, 0.34, ["0 . 2? . 0 . 1? .", "0 . 2? 4? . . 1? ."])
		. chordal()
		. wet(0.45)
	)
	var rising: MusicPart = (
		MusicBook
		. part(&"bow", 1, 0.26, ["0 - - - 1 - - -", "2 - - - 1 - - -", "3 -*", "- -*"])
		. chordal()
		. wet(0.55)
	)
	var deep: MusicPart = (
		MusicBook
		. part(&"bow", 0, 0.48, ["0 - - 1 0 - - -", "- - - - -2 - 0 -", "1 - - 3 1 - - -", "0 -*"])
		. wet(0.4)
	)
	var kick: MusicPart = (
		MusicBook.part(&"tom", -10, 0.52, ["0 . . 0 . . 0? .", "0 . 0? . 0 . . 0?"]).wet(0.45)
	)
	theme.layers = [
		_layer(&"bed", [_air(&"pad", 0, 0.17), drops]).as_loud_as(0.049),
		_voice(
			0.079, ["4 - - - - - - -", "3 - - - 4 - - -", "2 - - - - - - -", "- - - - - . . ."], 2
		),
		_layer(&"tune", [tune], chords.size() * 2),
		_layer(&"answer", [far], ANSWER_BARS),
		_layer(&"clock", [pump, _ticks(0.07, ["0 . . . -4 . . ."])]),
		_layer(&"march", [low, pluck]),
		_layer(&"strain", [rising, _pulse(&"felt", 0, 0.24)]),
		_layer(&"boss", [deep, kick]),
	]
	return theme
