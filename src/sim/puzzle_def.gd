class_name PuzzleDef
extends RefCounted
## One puzzle box: the bricks and toys that are glued to the floor, what the player may
## add, and the bugs of its single wave. Built from a row of PuzzleCatalog.

## Map letters: a to f are bricks in the six colors, B a boost pad, S a fluffy carpet.
const _BOOST: String = "B"
const _CARPET: String = "S"
const _COLORS: String = "abcdef"

var id: String = ""
var room: int = RoomCatalog.Room.BEDROOM
## Layout of the belts in the kitchen, the number of RoomCatalog.belts().
var floor_seed: int = 0
var map: PackedStringArray = PackedStringArray()
var pieces: Array[BrickPiece] = []
## Toys to place as Vector2i(toy, ToyCatalog column), and glued ones with their cells.
var toys: Array[Vector2i] = []
var glued: Array[Vector4i] = []
var groups: Array = []
var hp: float = 1.0
## How many bugs may get through.
var lives: int = 1
## Vector4i(index of the piece, rotation, x, y) and Vector4i(toy, column, x, y).
var solution_bricks: Array[Vector4i] = []
var solution_toys: Array[Vector4i] = []
var naive_bricks: Array[Vector4i] = []
var naive_toys: Array[Vector4i] = []


func name_key() -> String:
	return "PUZZLE_%s_NAME" % id.to_upper()


func text_key() -> String:
	return "PUZZLE_%s_TEXT" % id.to_upper()


func hint_key() -> String:
	return "PUZZLE_%s_HINT" % id.to_upper()


## Brick color of a letter of the map, -1 for the open floor.
static func color_of(letter: String) -> int:
	if letter == _BOOST:
		return 1
	return 4 if letter == _CARPET else _COLORS.find(letter)


## Puts the glued bricks of the map on the floor.
func build(grid: TdGrid) -> void:
	for y: int in mini(map.size(), TdGrid.HEIGHT):
		for x: int in mini(map[y].length(), TdGrid.WIDTH):
			var letter: String = map[y][x]
			var cell: Array[Vector2i] = [Vector2i(x, y)]
			if letter == _BOOST:
				grid.place(cell, 1, 0, BrickCatalog.Stud.BOOST)
			elif letter == _CARPET:
				grid.place(cell, 4, 0, BrickCatalog.Stud.SLOW)
			elif _COLORS.contains(letter):
				grid.place(cell, _COLORS.find(letter), 0, BrickCatalog.Stud.NONE)


## Entries the bugs of the wave use, in order.
func entries_used() -> Array[int]:
	var result: Array[int] = []
	for group: Array in groups:
		var entry: int = group[4]
		if not result.has(entry):
			result.append(entry)
	result.sort()
	return result
