class_name LocksmithAct
extends TdAct
## The locksmith: the second hole is locked. He walks around the edge of the rug to it and works at
## the lock. Once it is open, every second bug that still waits comes out there, and he walks in.

## Seconds he needs from hole to hole in every room, however far they are apart.
const ROUND_SECONDS: float = 13.0
const WORK_SECONDS: float = 4.0

## Corners of his way outside the rug, from his hole to the locked one.
var way: PackedVector2Array = PackedVector2Array()
var locksmith: int = -1
var is_open: bool = false

var _born: int = 0
var _next: int = 0
var _work: int = 0
var _speed: float = 1.0


func lay(sim: TdSim) -> void:
	way = around(sim.grid, card.door, locked_hole())


func start(sim: TdSim) -> void:
	lay(sim)
	locksmith = -1
	is_open = false
	_next = 1
	_work = int(WORK_SECONDS / DT)
	var length: float = 0.0
	for index: int in range(1, way.size()):
		length += way[index - 1].distance_to(way[index])
	_speed = length / ROUND_SECONDS


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] != EnemyCatalog.Kind.LOCKSMITH:
		return
	locksmith = slot
	_born = sim.enemies.born_tick[slot]
	sim.enemies.pace[slot] = 0.0
	sim.enemies.target_cell[slot] = -1


func step(sim: TdSim) -> void:
	if locksmith < 0 or is_open:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, locksmith, _born):
		locksmith = -1
		return
	var far: float = stride(enemies, locksmith, _speed)
	if _next < way.size():
		if go_to(enemies, locksmith, way[_next], far):
			_next += 1
		return
	if enemies.push_left[locksmith] > 0.0:
		_next = way.size() - 1
	_work -= 1 if far > 0.0 else 0
	if _work <= 0:
		_open(sim)


## How far the lock is worked open, 0 to 1.
func worked() -> float:
	return 1.0 if is_open else 1.0 - float(_work) / (WORK_SECONDS / DT)


func locked_hole() -> int:
	return 1 - card.door


func opened_hole() -> int:
	return locked_hole() if is_open else -1


func _open(sim: TdSim) -> void:
	is_open = true
	var hole: int = locked_hole()
	sim.queue.share(hole)
	var enemies: TdEnemies = sim.enemies
	enemies.target_cell[locksmith] = TdGrid.index_of(sim.grid.entries[hole])
	walk_on(enemies, sim.grid, locksmith)
	sim.floor_changed()
	var at: Vector2 = outside(sim.grid, hole)
	sim.events.push(TdEvents.Kind.LOCK_OPEN, float(hole), at.x, at.y)


## The shorter way around the rug between two holes.
static func around(grid: TdGrid, from: int, to: int) -> PackedVector2Array:
	var start: Vector2 = outside(grid, from)
	var end: Vector2 = outside(grid, to)
	var wide: float = float(TdGrid.WIDTH) + 1.0
	var high: float = float(TdGrid.HEIGHT) + 1.0
	var a: float = _place_on_edge(start, wide, high)
	var b: float = _place_on_edge(end, wide, high)
	var whole: float = 2.0 * (wide + high)
	var ahead: float = fposmod(b - a, whole)
	var turn: float = 1.0 if ahead <= whole * 0.5 else -1.0
	var length: float = minf(ahead, whole - ahead)
	var corners: Array[float] = []
	for corner: float in [0.0, wide, wide + high, 2.0 * wide + high]:
		var gone: float = fposmod((corner - a) * turn, whole)
		if gone > 0.01 and gone < length - 0.01:
			corners.append(gone)
	corners.sort()
	var result: PackedVector2Array = [start]
	for gone: float in corners:
		result.append(_point_on_edge(fposmod(a + gone * turn, whole), wide, high))
	result.append(end)
	return result


## Clockwise from the upper left corner of the ring half a cell outside the rug.
static func _place_on_edge(at: Vector2, wide: float, high: float) -> float:
	var x: float = at.x + 0.5
	var y: float = at.y + 0.5
	if y <= 0.01:
		return x
	if x >= wide - 0.01:
		return wide + y
	if y >= high - 0.01:
		return wide + high + (wide - x)
	return 2.0 * wide + high + (high - y)


static func _point_on_edge(place: float, wide: float, high: float) -> Vector2:
	var half: Vector2 = Vector2(0.5, 0.5)
	if place <= wide:
		return Vector2(place, 0.0) - half
	if place <= wide + high:
		return Vector2(wide, place - wide) - half
	if place <= 2.0 * wide + high:
		return Vector2(2.0 * wide + high - place, high) - half
	return Vector2(0.0, 2.0 * (wide + high) - place) - half
