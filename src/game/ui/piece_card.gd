class_name PieceCard
extends Button
## A brick piece offer: the shape drawn as little bricks. Press and drag it onto the rug,
## or activate it with the keyboard or gamepad.

var piece: BrickPiece
var rotation_steps: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(110.0, 150.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS


func show_piece(offered: BrickPiece) -> void:
	piece = offered
	queue_redraw()


func _draw() -> void:
	if piece == null:
		return
	paint(self, piece, rotation_steps, Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 26.0)))


## Draws a piece centered in rect.
static func paint(canvas: CanvasItem, offered: BrickPiece, rotation: int, rect: Rect2) -> void:
	var cells: Array[Vector2i] = BrickCatalog.cells(offered.shape, rotation)
	var extent: Vector2i = BrickCatalog.extent(offered.shape, rotation)
	var cell: float = minf(
		rect.size.x / maxf(float(extent.x), 2.5), rect.size.y / maxf(float(extent.y), 2.5)
	)
	var origin: Vector2 = rect.get_center() - Vector2(extent) * cell * 0.5
	var color: Color = GameColors.brick(offered.color)
	for index: int in cells.size():
		var at: Vector2 = origin + Vector2(cells[index]) * cell
		var body: Rect2 = Rect2(at + Vector2(1.0, 1.0), Vector2(cell - 2.0, cell - 2.0))
		canvas.draw_rect(
			Rect2(body.position + Vector2(0.0, cell * 0.12), body.size), color.darkened(0.35)
		)
		canvas.draw_rect(Rect2(body.position, body.size - Vector2(0.0, cell * 0.06)), color)
		var special: bool = index == offered.stud_cell and offered.stud != BrickCatalog.Stud.NONE
		if special:
			var mark: Color = GameColors.stud(offered.stud)
			canvas.draw_circle(body.get_center(), cell * 0.36, Color.WHITE, true, -1.0, true)
			canvas.draw_circle(body.get_center(), cell * 0.28, mark, true, -1.0, true)
			continue
		for sx: float in [0.28, 0.72]:
			for sy: float in [0.26, 0.68]:
				var stud_at: Vector2 = body.position + Vector2(sx, sy) * body.size
				canvas.draw_circle(
					stud_at + Vector2(0.0, cell * 0.03),
					cell * 0.13,
					color.darkened(0.25),
					true,
					-1.0,
					true
				)
				canvas.draw_circle(stud_at, cell * 0.13, color.lightened(0.22), true, -1.0, true)
