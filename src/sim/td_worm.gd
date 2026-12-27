class_name TdWorm
extends RefCounted
## The woodworms of a wave. Each one looks for the brick that costs it the most steps, walks up to
## it, gnaws it out of the wall and goes through. One brick is enough for it.

## Ticks between two bites the player hears.
const BITE_TICKS: int = 20
## How close to the middle of its cell it starts.
const CLOSE: float = 0.3

## What every worm of this wave wants: the number of the brick, the cell it gnaws from and the steps
## it saves, all 0 when nothing is worth it. In the order they come in.
var marks: Array[Vector3i] = []
## Worms that came and bricks they gnawed out so far, for the balance report.
var came: int = 0
var eaten: int = 0

## Bug slots of the worms on the rug, and for each: its mark, the ticks it still gnaws, and
## 1 while it does.
var _slots: Array[int] = []
var _wants: Array[Vector3i] = []
var _left: PackedInt32Array = PackedInt32Array()
var _biting: PackedByteArray = PackedByteArray()
var _came: int = 0


## What the worms of the wave that comes would do on this rug.
static func marks_of(sim: TdSim, grid: TdGrid = null) -> Array[Vector3i]:
	var on: TdGrid = sim.grid if grid == null else grid
	var found: Array[Vector3i] = []
	var taken: Array[int] = []
	for hole: int in TdMoves.worms(sim.plan, sim.wave):
		var mark: Vector3i = look(on, TdGrid.index_of(on.entries[hole]), taken)
		found.append(mark)
		taken.append(mark.x)
	return found


## The brick that costs the most steps on the way from a cell: its number, the cell of the way it
## is gnawed from and the steps it saves. All 0 when none is worth the trouble.
static func look(grid: TdGrid, from: int, taken: Array[int] = []) -> Vector3i:
	var best: Vector3i = Vector3i.ZERO
	var full: int = grid.dist[from]
	var out: Dictionary[int, PackedInt32Array] = {}
	var at: int = from
	var walked: int = 0
	while at >= 0 and walked <= full:
		for way: Vector2i in TdGrid.NEIGHBOURS:
			var beside: Vector2i = TdGrid.cell_of(at) + way
			if not grid.is_brick(beside):
				continue
			var id: int = grid.piece[TdGrid.index_of(beside)]
			if id == 0 or taken.has(id):
				continue
			if not out.has(id):
				out[id] = _through(grid, id)
			var rest: int = out[id][TdGrid.index_of(beside)]
			var saves: int = full - walked - 1 - rest
			if rest >= 0 and saves >= EnemyCatalog.GNAW_WORTH and saves > best.z:
				best = Vector3i(id, at, saves)
		at = grid.next_cell(at)
		walked += 1
	return best


func start(sim: TdSim) -> void:
	marks = marks_of(sim)
	_slots.clear()
	_wants.clear()
	_left.clear()
	_biting.clear()
	_came = 0


func spawned(sim: TdSim, slot: int, _hole: int) -> void:
	if sim.enemies.kind[slot] != EnemyCatalog.Kind.WOODWORM:
		return
	_slots.append(slot)
	_wants.append(marks[_came] if _came < marks.size() else Vector3i.ZERO)
	_left.append(gnaw_ticks())
	_biting.append(0)
	_came += 1
	came += 1


static func gnaw_ticks() -> int:
	return int(EnemyCatalog.GNAW_SECONDS * float(TdSim.TICKS_PER_SECOND))


## Is this bug gnawing, and how far is it, 0 to 1. -1 when it does not.
func progress(slot: int) -> float:
	var at: int = _slots.find(slot)
	if at < 0 or _biting[at] == 0:
		return -1.0
	return 1.0 - float(_left[at]) / float(gnaw_ticks())


## Bug slots of the worms that gnaw now, and the middle of the cell of the brick before a worm.
func gnawing() -> Array[int]:
	var slots: Array[int] = []
	for index: int in _slots.size():
		if _biting[index] != 0:
			slots.append(_slots[index])
	return slots


func wall_of(grid: TdGrid, slot: int) -> Vector2:
	var mark: Vector3i = _wants[_slots.find(slot)]
	var stand: Vector2i = TdGrid.cell_of(mark.y)
	for way: Vector2i in TdGrid.NEIGHBOURS:
		var beside: Vector2i = stand + way
		if TdGrid.in_bounds(beside) and grid.piece[TdGrid.index_of(beside)] == mark.x:
			return Vector2(beside) + Vector2(0.5, 0.5)
	return Vector2(stand) + Vector2(0.5, 0.5)


func step(sim: TdSim) -> void:
	for index: int in range(_slots.size() - 1, -1, -1):
		var slot: int = _slots[index]
		if not sim.enemies.is_alive(slot):
			_slots.remove_at(index)
			_wants.remove_at(index)
			_left.remove_at(index)
			_biting.remove_at(index)
		elif _wants[index].x > 0:
			_work(sim, index, slot)


func _work(sim: TdSim, index: int, slot: int) -> void:
	var bugs: TdEnemies = sim.enemies
	if _biting[index] != 0:
		if bugs.push_left[slot] > 0.0:
			# Off the wall: it has to begin anew.
			_walk_on(bugs, index, slot)
			_left[index] = gnaw_ticks()
		elif sim.grid.piece.has(_wants[index].x):
			_gnaw(sim, index, slot)
		else:
			_walk_on(bugs, index, slot)
		return
	var here: Vector2i = Vector2i(floori(bugs.x[slot]), floori(bugs.y[slot]))
	if not TdGrid.in_bounds(here) or bugs.push_left[slot] > 0.0:
		return
	var at: int = TdGrid.index_of(here)
	if at == _wants[index].y and sim.grid.piece.has(_wants[index].x):
		var off: float = absf(sim.grid.middle_x[at] - bugs.x[slot])
		off += absf(sim.grid.middle_y[at] - bugs.y[slot])
		if off <= CLOSE:
			_biting[index] = 1
			bugs.pace[slot] = 0.0
	elif sim.grid.shut >= 0:
		# A clay pot closes the way for some seconds. It keeps to the brick that is marked.
		return
	elif sim.grid.dist[at] < sim.grid.dist[_wants[index].y] or not _still_there(sim, index):
		# Somebody else was faster, or the way goes another way now.
		_wants[index] = look(sim.grid, at)


func _still_there(sim: TdSim, index: int) -> bool:
	return sim.grid.piece.has(_wants[index].x)


func _gnaw(sim: TdSim, index: int, slot: int) -> void:
	var bugs: TdEnemies = sim.enemies
	if bugs.stun_ticks[slot] > 0:
		return
	if _left[index] % BITE_TICKS == 0:
		var share: float = 1.0 - float(_left[index]) / float(gnaw_ticks())
		sim.events.push(TdEvents.Kind.GNAW, share, bugs.x[slot], bugs.y[slot])
	_left[index] -= 1
	if _left[index] > 0:
		return
	LooseBrick.take(sim, _wants[index].x, TdSim.Gone.GNAWED)
	eaten += 1
	_walk_on(bugs, index, slot)
	_wants[index] = Vector3i.ZERO
	sim.floor_changed()
	bugs.target_cell[slot] = sim.grid.floor_near(bugs.x[slot], bugs.y[slot])


func _walk_on(bugs: TdEnemies, index: int, slot: int) -> void:
	_biting[index] = 0
	bugs.pace[slot] = EnemyCatalog.SPEED[EnemyCatalog.Kind.WOODWORM]


## Steps to the toy box from every cell of a brick, as if only this brick were gone. By cell index.
static func _through(grid: TdGrid, id: int) -> PackedInt32Array:
	var steps: PackedInt32Array = PackedInt32Array()
	steps.resize(TdGrid.SIZE)
	steps.fill(-1)
	var cells: Array[Vector2i] = TdRug.cells_of(grid, id)
	# So often that a step from one end of the brick reaches the other.
	for turn: int in cells.size() + 1:
		for cell: Vector2i in cells:
			var at: int = TdGrid.index_of(cell)
			for way: Vector2i in TdGrid.NEIGHBOURS:
				var near: Vector2i = cell + way
				if not TdGrid.in_bounds(near):
					continue
				var next: int = TdGrid.index_of(near)
				var rest: int = steps[next] if grid.piece[next] == id else grid.dist[next]
				if rest >= 0 and (steps[at] < 0 or rest + 1 < steps[at]):
					steps[at] = rest + 1
	return steps
