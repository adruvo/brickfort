class_name LyingBrick
extends RefCounted
## A brick on the rug, read back from its cells: which piece it is, how it is turned and where it
## lies. The rug itself only knows which cells belong together (TdGrid.piece).

var id: int = 0
var piece: BrickPiece = BrickPiece.new()
var rotation: int = 0
var origin: Vector2i = Vector2i.ZERO
## In the order of the piece, so a stud and a toy keep their place on it.
var cells: Array[Vector2i] = []


## Null for a cell without a brick, and for a brick that is no piece of the box (tests, puzzles).
static func at(grid: TdGrid, cell: Vector2i) -> LyingBrick:
	return of(grid, grid.piece[TdGrid.index_of(cell)]) if grid.is_brick(cell) else null


static func of(grid: TdGrid, brick: int) -> LyingBrick:
	var on_rug: Array[Vector2i] = TdRug.cells_of(grid, brick)
	if on_rug.is_empty():
		return null
	var corner: Vector2i = on_rug[0]
	for cell: Vector2i in on_rug:
		corner = corner.min(cell)
	for shape: int in BrickCatalog.SHAPE_COUNT:
		if BrickCatalog.cell_count(shape) != on_rug.size():
			continue
		for turn: int in 4:
			var lying: LyingBrick = LyingBrick.new()
			lying.piece.shape = shape
			lying.cells = lying.piece.cells_at(turn, corner)
			if not _same(lying.cells, on_rug):
				continue
			lying.id = brick
			lying.rotation = turn
			lying.origin = corner
			lying._read(grid)
			return lying
	return null


func covers(other: Array[Vector2i]) -> bool:
	return _same(cells, other)


func _read(grid: TdGrid) -> void:
	piece.color = grid.brick[TdGrid.index_of(cells[0])] - 1
	for index: int in cells.size():
		var stud: int = grid.stud[TdGrid.index_of(cells[index])]
		if stud != BrickCatalog.Stud.NONE:
			piece.stud = stud
			piece.stud_cell = index


static func _same(some: Array[Vector2i], others: Array[Vector2i]) -> bool:
	for cell: Vector2i in some:
		if not others.has(cell):
			return false
	return some.size() == others.size()
