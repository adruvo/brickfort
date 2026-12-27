class_name BrickPiece
extends RefCounted
## One offered brick piece: a shape, a color and maybe a special stud on one of its cells.

var shape: int = 0
var color: int = 0
var stud: int = BrickCatalog.Stud.NONE
var stud_cell: int = 0


static func create(piece_shape: int, piece_color: int, piece_stud: int, cell: int) -> BrickPiece:
	var piece: BrickPiece = BrickPiece.new()
	piece.shape = piece_shape
	piece.color = piece_color
	piece.stud = piece_stud
	piece.stud_cell = cell
	return piece


## Grid cells the piece covers with its top left corner at origin.
func cells_at(rotation: int, origin: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = BrickCatalog.cells(shape, rotation)
	for index: int in result.size():
		result[index] += origin
	return result


func to_dict() -> Dictionary:
	return {"shape": shape, "color": color, "stud": stud, "stud_cell": stud_cell}


static func from_dict(data: Dictionary) -> BrickPiece:
	var piece: BrickPiece = BrickPiece.new()
	piece.shape = clampi(SimJson.int_of(data.get("shape")), 0, BrickCatalog.SHAPE_COUNT - 1)
	piece.color = clampi(SimJson.int_of(data.get("color")), 0, BrickCatalog.COLOR_COUNT - 1)
	piece.stud = clampi(SimJson.int_of(data.get("stud")), 0, 3)
	var cells: int = BrickCatalog.cell_count(piece.shape)
	piece.stud_cell = clampi(SimJson.int_of(data.get("stud_cell")), 0, cells - 1)
	return piece
