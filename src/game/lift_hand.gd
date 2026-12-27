class_name LiftHand
extends RefCounted
## The hand on a brick that lies on the rug: where it was pressed, when the press becomes a drag,
## and what the player reads about it. BuildInput carries the brick, TdLift has the rules.

const NONE: Vector2i = Vector2i(-1, -1)
## A press becomes a drag this far from where it began, in pixels. A thumb rolls more than a mouse.
const DRAG_MOUSE: float = 9.0
const DRAG_TOUCH: float = 24.0
## Over so many times that way the brick catches up with the finger.
const CATCH_UP: float = 4.0

## The brick in the hand, null for none.
var brick: LyingBrick
## It hangs on the mouse without a pressed button: picked up by a click, laid by the next one.
var carried: bool = false

var _cell: Vector2i = NONE
var _from: Vector2 = Vector2.ZERO
## From the top of the pressed brick to the rug under it, on the screen.
var _down: Vector2 = Vector2.ZERO


## The button or the finger came down here.
func press(sim: TdSim, room: RoomView, cell: Vector2i, at: Vector2) -> void:
	_cell = cell if sim.lift.brick_at(sim, cell) != null else NONE
	_from = at
	if _cell != NONE:
		var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT)
		var under: Vector2 = room.screen_fraction(RoomSpace.cell_center(cell))
		_down = (under - room.screen_fraction(top)) * room.get_viewport().get_visible_rect().size


func release() -> void:
	_cell = NONE


## Nothing is in the hand any more.
func drop() -> void:
	brick = null
	carried = false
	_cell = NONE


## The cell of the brick that is dragged off its place now, NONE while it is still a tap.
func dragged(at: Vector2, touch: bool) -> Vector2i:
	if _cell == NONE or at.distance_to(_from) < (DRAG_TOUCH if touch else DRAG_MOUSE):
		return NONE
	return _cell


## Where the finger points on the rug. A brick is pressed on its top and with a thumb that rolls:
## right after that it stays where it lies, and it catches up on the way.
func steady(at: Vector2, touch: bool) -> Vector2:
	if brick == null or carried:
		return at
	var way: Vector2 = at - _from
	var slip: float = DRAG_TOUCH if touch else DRAG_MOUSE
	var share: float = clampf(1.0 - (way.length() - slip) / (slip * CATCH_UP), 0.0, 1.0)
	return at + (_down - way.normalized() * slip) * share


## How far above the finger the brick floats: it rises with the way of the finger, so a small slip
## leaves it where it lies.
func rise(room: RoomView, at: Vector2, grab: Vector2i, rotation: int, screen: float) -> float:
	var extent: Vector2i = BrickCatalog.extent(brick.piece.shape, rotation)
	var held: float = room.screen_fraction(RoomSpace.cell_center(grab)).y
	var lowest: float = held
	for corner: Vector2i in [
		Vector2i(extent.x - 1, 0), Vector2i(0, extent.y - 1), extent - Vector2i.ONE
	]:
		lowest = maxf(lowest, room.screen_fraction(RoomSpace.cell_center(corner)).y)
	var most: float = BuildInput.TOUCH_LIFT + (lowest - held) * screen
	return clampf((at.distance_to(_from) - DRAG_TOUCH) * 1.2, 0.0, most)


## Does it lie where it came from?
func is_home(rotation: int, origin: Vector2i) -> bool:
	return brick.covers(brick.piece.cells_at(rotation, origin))


## What the player reads while they carry it, and what is asked of them.
static func line(sim: TdSim) -> String:
	var price: int = sim.lift.price(sim)
	if price == 0:
		return _tr("HUD_LIFT_FREE")
	return _tr("HUD_LIFT_PAID").format({"coins": price})


## Why the brick on this cell stays where it is, "" when nobody asked.
static func refusal(sim: TdSim, cell: Vector2i) -> String:
	if not sim.lift.is_open(sim) or not sim.grid.is_brick(cell):
		return ""
	if sim.coins >= sim.lift.price(sim):
		return ""
	return _tr("HUD_LIFT_POOR").format({"coins": sim.lift.price(sim)})


## The brick that does the least where it lies: the one to try the first lift with. 0 for none.
static func idle_brick(sim: TdSim) -> int:
	var best: int = 0
	var longest: int = -1
	var tried: Dictionary[int, bool] = {0: true}
	for index: int in TdGrid.SIZE:
		var id: int = sim.grid.piece[index]
		if tried.has(id):
			continue
		tried[id] = true
		var walk: int = sim.grid.shortest_walk(sim.grid.field_with([], id))
		if walk > longest and LyingBrick.of(sim.grid, id) != null:
			longest = walk
			best = id
	return best


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
