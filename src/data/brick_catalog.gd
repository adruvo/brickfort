class_name BrickCatalog
extends RefCounted
## Brick piece shapes (tetromino-like), their rotations and the special studs.

enum Stud { NONE, BOOST, SLOW, COIN }

## Shapes 0-8 are the base set. PLUS and U need the "fancy_bricks" unlock.
enum Shape { I4, O, L, J, T, S, Z, I3, CORNER, PLUS, U }

const BASE_SHAPES: Array[int] = [
	Shape.I4, Shape.O, Shape.L, Shape.J, Shape.T, Shape.S, Shape.Z, Shape.I3, Shape.CORNER
]
const FANCY_SHAPES: Array[int] = [Shape.PLUS, Shape.U]
const COLOR_COUNT: int = 6
const SHAPE_COUNT: int = 11

const _CELLS: Array[Array] = [
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2)],
	[Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(0, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
	[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],
	[Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
]


## What a special stud does, in one line.
static func stud_key(stud: int) -> String:
	return "STUD_%s_TEXT" % str(Stud.keys()[stud])


static func is_valid_shape(shape: int) -> bool:
	return shape >= 0 and shape < SHAPE_COUNT


static func cell_count(shape: int) -> int:
	if not is_valid_shape(shape):
		return 0
	return _CELLS[shape].size()


## Cells of a shape turned clockwise by rotation quarter turns, moved so the smallest x
## and y are zero. The order of the cells is stable (the special stud keeps its cell).
static func cells(shape: int, rotation: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not is_valid_shape(shape):
		return result
	var turns: int = posmod(rotation, 4)
	var min_x: int = 99
	var min_y: int = 99
	for raw: Vector2i in _CELLS[shape]:
		var cell: Vector2i = raw
		for turn: int in turns:
			cell = Vector2i(-cell.y, cell.x)
		result.append(cell)
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for index: int in result.size():
		result[index] -= Vector2i(min_x, min_y)
	return result


## Width and height of the rotated shape in cells.
static func extent(shape: int, rotation: int) -> Vector2i:
	var size: Vector2i = Vector2i.ZERO
	for cell: Vector2i in cells(shape, rotation):
		size.x = maxi(size.x, cell.x + 1)
		size.y = maxi(size.y, cell.y + 1)
	return size
