class_name TideCatalog
extends RefCounted
## The water in the cellar (docs/second-half.md): from which side it comes, how far it stands in
## which wave and what it does. The seed picks the side, like every other floor.

enum Side { FRONT, BACK, RIGHT }

const SIDES: int = 3
## The water rises or falls after these waves, never when a choice of cards comes too, and in an
## endless run so often after the last.
const AFTER: Array[int] = [2, 4, 6, 9, 11, 14, 17]
const EVERY: int = 2
## Rows under water one after the other. It never stands where it stood before.
const ROWS: PackedInt32Array = [0, 2, 5, 3, 6, 4, 8, 3, 7, 5]
## From the side the rug is narrower.
const COLUMNS: PackedInt32Array = [0, 2, 4, 3, 5, 2, 6, 3, 5, 4]
## Rows less while somebody still learns the room.
const EASIER: int = 2
## How fast a bug wades, and how much faster than on the floor the ones are that live in it.
const WADE: float = 0.5
const SKATE: float = 2.2
## Toys that do not mind water.
const SWIMMERS: Array[int] = [ToyCatalog.Toy.WATER, ToyCatalog.Toy.FROG]


static func side(run_seed: int) -> int:
	return posmod(run_seed, SIDES)


## How many rows from its side the water stands at this stage.
static func depth(run_seed: int, stage: int, easier: bool = false) -> int:
	var list: PackedInt32Array = COLUMNS if side(run_seed) == Side.RIGHT else ROWS
	# After the last one it goes round without the dry start.
	var at: int = stage if stage < list.size() else 1 + (stage - 1) % (list.size() - 1)
	return maxi(list[at] - EASIER, mini(at, 1)) if easier else list[at]


static func cells(run_seed: int, rows: int) -> Array[Vector2i]:
	var under: Array[Vector2i] = []
	for index: int in RugSize.SIZE:
		var cell: Vector2i = RugSize.cell_of(index)
		if is_under(run_seed, rows, cell):
			under.append(cell)
	return under


## Is a cell under water when it stands so many rows high?
static func is_under(run_seed: int, rows: int, cell: Vector2i) -> bool:
	return _from_side(run_seed, cell) < rows


static func _from_side(run_seed: int, cell: Vector2i) -> int:
	match side(run_seed):
		Side.FRONT:
			return RugSize.HEIGHT - 1 - cell.y
		Side.BACK:
			return cell.y
	return RugSize.WIDTH - 1 - cell.x
