class_name RoomSpace
extends RefCounted
## Converts between sim cells and world positions. One cell is one world unit; the rug
## is centered on the origin; sim y runs along world z.

const BRICK_HEIGHT: float = 0.55
const HALF: Vector2 = Vector2(TdGrid.WIDTH * 0.5, TdGrid.HEIGHT * 0.5)


## World position of a sim position (cell centers are at +0.5).
static func world(x: float, y: float, height: float = 0.0) -> Vector3:
	return Vector3(x - HALF.x, height, y - HALF.y)


static func cell_center(cell: Vector2i, height: float = 0.0) -> Vector3:
	return world(float(cell.x) + 0.5, float(cell.y) + 0.5, height)


static func cell_of_world(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x + HALF.x), floori(point.z + HALF.y))


## Grid step for a direction press. In landscape the room is seen from the side.
static func grid_step(event: InputEvent, portrait: bool) -> Vector2i:
	var screen: Vector2i = Vector2i.ZERO
	if event.is_action_pressed(&"move_left", true) or event.is_action_pressed(&"ui_left", true):
		screen = Vector2i.LEFT
	elif event.is_action_pressed(&"move_right", true) or event.is_action_pressed(&"ui_right", true):
		screen = Vector2i.RIGHT
	elif event.is_action_pressed(&"move_up", true) or event.is_action_pressed(&"ui_up", true):
		screen = Vector2i.UP
	elif event.is_action_pressed(&"move_down", true) or event.is_action_pressed(&"ui_down", true):
		screen = Vector2i.DOWN
	return screen if portrait else Vector2i(screen.y, -screen.x)
