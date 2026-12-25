class_name HeldPiece
extends RefCounted
## Where a brick is held while it is carried: by its middle, or above the finger.


static func middle(piece: BrickPiece, rotation: int) -> Vector2i:
	if piece == null:
		return Vector2i.ZERO
	var extent: Vector2i = BrickCatalog.extent(piece.shape, rotation)
	@warning_ignore("integer_division")
	return Vector2i((extent.x - 1) / 2, (extent.y - 1) / 2)


## The cell of the piece a finger holds: the middle of its lowest row on screen, so the piece
## floats whole above the finger. The mouse and the keys hold it by the middle.
static func grip(piece: BrickPiece, rotation: int, touch: bool, portrait: bool) -> Vector2i:
	var hold: Vector2i = middle(piece, rotation)
	if not touch or piece == null:
		return hold
	var extent: Vector2i = BrickCatalog.extent(piece.shape, rotation)
	# In landscape the room is seen from the side: down on screen is +x on the grid.
	return Vector2i(hold.x, extent.y - 1) if portrait else Vector2i(extent.x - 1, hold.y)


## The corner of the piece so that all of it stays on the rug.
static func clamped(piece: BrickPiece, rotation: int, wanted: Vector2i) -> Vector2i:
	if piece == null:
		return wanted
	var extent: Vector2i = BrickCatalog.extent(piece.shape, rotation)
	return wanted.clamp(Vector2i.ZERO, Vector2i(TdGrid.WIDTH, TdGrid.HEIGHT) - extent)
