class_name MusicLayer
extends RefCounted
## A stem: parts that always fade together. The game sets its level while the theme plays.

var id: StringName = &"layer"
var parts: Array[MusicPart] = []
## Stereo stems take twice the memory. Bass and drums do not need it.
var stereo: bool = true
## Level 0..1 the layer has when the theme starts.
var start_level: float = 1.0
## Loudness of the loudest half second (RMS, 1.0 is full scale). The sounds of the game peak
## between 0.1 and 0.5.
var loud: float = 0.05
## Bars until the layer starts again, 0 for as many as the theme has. Layers of different
## lengths meet in another way every time round, so a short score is long to listen to.
var bar_count: int = 0


static func of(
	new_id: StringName,
	new_parts: Array[MusicPart],
	new_stereo: bool = true,
	new_start_level: float = 1.0
) -> MusicLayer:
	var layer: MusicLayer = MusicLayer.new()
	layer.id = new_id
	layer.parts = new_parts
	layer.stereo = new_stereo
	layer.start_level = new_start_level
	return layer


## Its own length, see bar_count.
func lasting(bars: int) -> MusicLayer:
	bar_count = bars
	return self


func as_loud_as(level: float) -> MusicLayer:
	loud = level
	return self


func describe() -> String:
	var text: String = str([id, stereo, bar_count, loud])
	for part: MusicPart in parts:
		text += "\n" + part.describe()
	return text
