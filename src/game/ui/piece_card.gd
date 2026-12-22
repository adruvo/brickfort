class_name PieceCard
extends Button
## A brick piece offer: the shape drawn as little bricks. Press and drag it onto the rug,
## or activate it with the keyboard or gamepad.

var piece: BrickPiece
var rotation_steps: int = 0


func _init() -> void:
	theme_type_variation = &"DrawerButton"
	custom_minimum_size = Vector2(110.0, 150.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS


func show_piece(offered: BrickPiece) -> void:
	piece = offered
	queue_redraw()


func _draw() -> void:
	if piece == null:
		return
	paint(self, piece, rotation_steps, Rect2(Vector2(12.0, 16.0), size - Vector2(24.0, 30.0)))


## The sign of a special stud: an arrow up for strength, a snowflake, a coin.
static func _paint_stud(canvas: CanvasItem, stud: int, at: Vector2, reach: float) -> void:
	match stud:
		BrickCatalog.Stud.BOOST:
			for step: float in [-0.35, 0.45]:
				canvas.draw_polyline(
					[
						at + Vector2(-0.75, step + 0.35) * reach,
						at + Vector2(0.0, step - 0.4) * reach,
						at + Vector2(0.75, step + 0.35) * reach
					],
					Color.WHITE,
					reach * 0.32,
					true
				)
		BrickCatalog.Stud.SLOW:
			for turn: int in 3:
				var arm: Vector2 = Vector2.UP.rotated(float(turn) * PI / 3.0) * reach
				canvas.draw_line(at - arm, at + arm, Color.WHITE, reach * 0.28, true)
		_:
			var box: Rect2 = Rect2(at - Vector2(reach, reach) * 1.3, Vector2(reach, reach) * 2.6)
			HudIcon.paint(canvas, HudIcon.Kind.COIN, box, Color.WHITE)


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
			canvas.draw_circle(body.get_center(), cell * 0.31, mark, true, -1.0, true)
			_paint_stud(canvas, offered.stud, body.get_center(), cell * 0.2)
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
