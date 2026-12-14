class_name ShelfPicture
extends Control
## The picture of one thing on the toy shelf: the toy itself, the brick shape, the special
## stud or the first stickers of a sheet.

const SIDE: float = 92.0

var _piece: BrickPiece


static func create(id: String, icons: ToyIcons) -> ShelfPicture:
	var picture: ShelfPicture = ShelfPicture.new()
	picture.custom_minimum_size = Vector2(SIDE, SIDE)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var toy: int = MetaCatalog.toy_of(id)
	var sheet: Array[int] = MetaCatalog.stickers_of(id)
	if toy >= 0:
		picture._show_toy(icons.texture(toy))
	elif not sheet.is_empty():
		picture._show_stickers(sheet.slice(0, 3))
	else:
		picture._show_brick(MetaCatalog.stud_of(id))
	return picture


func _show_toy(texture: Texture2D) -> void:
	var rect: TextureRect = TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size = Vector2(SIDE, SIDE)
	add_child(rect)


func _show_stickers(stickers: Array[int]) -> void:
	for index: int in stickers.size():
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = stickers[index]
		badge.custom_minimum_size = Vector2.ZERO
		badge.size = Vector2(54.0, 54.0)
		badge.position = Vector2(float(index) * 19.0, 2.0 + float(index % 2) * 34.0)
		add_child(badge)


func _show_brick(stud: int) -> void:
	_piece = BrickPiece.new()
	_piece.stud = stud
	if stud == BrickCatalog.Stud.NONE:
		_piece.shape = BrickCatalog.Shape.PLUS
	else:
		_piece.shape = BrickCatalog.Shape.CORNER
		_piece.stud_cell = 0
	_piece.color = 3 if stud == BrickCatalog.Stud.COIN else 1
	queue_redraw()


func _draw() -> void:
	if _piece != null:
		PieceCard.paint(
			self, _piece, 0, Rect2(Vector2(6.0, 6.0), Vector2(SIDE - 12.0, SIDE - 12.0))
		)
