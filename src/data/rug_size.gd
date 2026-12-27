class_name RugSize
extends RefCounted
## How big the rug is and how its cells are numbered. TdGrid is the rug itself.

const WIDTH: int = 11
const HEIGHT: int = 15
const SIZE: int = WIDTH * HEIGHT


static func index_of(cell: Vector2i) -> int:
	return cell.y * WIDTH + cell.x


static func cell_of(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % WIDTH, index / WIDTH)
