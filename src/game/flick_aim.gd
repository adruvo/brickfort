class_name FlickAim
extends RefCounted
## Finds the bug the player means: under the mouse, under a finger or beside the rug cursor. The
## hand of the room (FlickHand) follows it.

## How far beside a bug a click or a finger still means it, in cells, and the rug cursor.
const MOUSE: float = 0.7
const TOUCH: float = 1.0
const CURSOR: float = 1.5
## The part of a bug the pointer looks for is this high over its feet.
const BODY: float = 0.3
## Share of its distance that counts for a boss in its moment.
const BOSS_WISH: float = 0.35

## Where the mouse is over the room, as a share of the screen.
var pointer: Vector2 = Vector2(-1.0, -1.0)

var _turn: int = 0


## The hand goes to the bug the player means now. Bugs walk on under a mouse that rests, so it
## looks every second frame.
func follow(build: BuildInput, by_mouse: bool) -> void:
	_turn += 1
	if _turn % 2 != 0:
		return
	var hand: FlickHand = build.room.hand
	hand.ready_now = build.sim.flicks.charges > 0
	hand.aim = -1
	if build.blocked:
		return
	if build.mode == BuildInput.Mode.CURSOR:
		hand.aim = beside(build.sim, build.room, build.cursor)
	elif by_mouse and build.hud.free_rect().has_point(pointer):
		hand.aim = under(build, MOUSE)
	hand.ready_now = hand.ready_now or build.sim.flicks.is_free(build.sim, hand.aim)


## The bug under the pointer, -1 for none. A toy there comes first, and a brick for a toy
## in the hand.
func under(build: BuildInput, reach: float) -> int:
	var sim: TdSim = build.sim
	if not _fights(sim):
		return -1
	var cell: Vector2i = build.room.pick_cell(pointer)
	if TdGrid.in_bounds(cell):
		var toy: bool = build.mode == BuildInput.Mode.TOY
		if sim.combat.tower_at(cell) != null or (toy and sim.grid.is_brick(cell)):
			return -1
	var ray: Array[Vector3] = build.room.ray(pointer)
	if ray[1].y >= -0.001:
		return -1
	# Where the ray meets the floor, and how far it moves there with every unit of height.
	var slope: Vector3 = ray[1] / ray[1].y
	var from: Vector3 = ray[0] - slope * ray[0].y
	var best: int = -1
	var least: float = reach * reach
	var bugs: EnemyLayer = build.room.enemies
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] == 0 or not bugs.is_shown(slot):
			continue
		var at: Vector3 = bugs.spot(slot)
		var high: float = at.y + BODY
		var dx: float = at.x - from.x - slope.x * high
		var dz: float = at.z - from.z - slope.z * high
		var gap: float = (dx * dx + dz * dz) * _wish(sim, slot)
		if gap < least:
			least = gap
			best = slot
	return best


## The bug closest to a cell of the rug, -1 when none is near.
static func beside(sim: TdSim, room: RoomView, cell: Vector2i) -> int:
	var best: int = -1
	var least: float = CURSOR
	if not _fights(sim):
		return best
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] == 0 or not room.enemies.is_shown(slot):
			continue
		var at: Vector2 = Vector2(sim.enemies.x[slot], sim.enemies.y[slot])
		var away: float = at.distance_to(Vector2(cell) + Vector2(0.5, 0.5))
		away *= _wish(sim, slot)
		if away < least:
			least = away
			best = slot
	return best


## The bug the rug cursor means. A toy under it comes first.
static func at_cursor(build: BuildInput) -> int:
	if build.sim.combat.tower_at(build.cursor) != null:
		return -1
	return beside(build.sim, build.room, build.cursor)


## A boss in its moment is easier to hit than the ants around it.
static func _wish(sim: TdSim, slot: int) -> float:
	var big: bool = EnemyCatalog.is_boss(sim.enemies.kind[slot])
	return BOSS_WISH if big and sim.enemies.moments.asks(sim.enemies, slot) else 1.0


static func _fights(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.WAVE and TdFlick.allowed(sim.plan)
