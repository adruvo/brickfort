class_name TdMoves
extends RefCounted
## The moving maze of a run: when bricks can be lifted, when the woodworm comes and when the room
## itself moves (MoveCatalog has the tables). What the room hits comes back into the hand.

## No two tides are farther apart than that.
const TIDE_SEEN: int = 6

## The rug as it will be after the next move of the room, null for the one it is.
var grid: TdGrid
## The bricks that come out of the wall with it.
var falls: Array[int] = []


## Can bricks be lifted before this wave?
static func lifts(plan: WavePlan, wave: int) -> bool:
	return plan.moving and not plan.is_puzzle() and plan.table_wave(wave) >= MoveCatalog.LIFT_FROM


## The holes the woodworms of this wave come out of, one for each.
static func worms(plan: WavePlan, wave: int) -> Array[int]:
	var holes: Array[int] = []
	var at: int = plan.table_wave(wave)
	var since: int = at - MoveCatalog.WORM_FROM
	if plan.endless:
		since = at - MoveCatalog.WORM_FROM_ENDLESS
	var pause: int = MoveCatalog.WORM_EVERY * (2 if plan.evening.eases() else 1)
	if not plan.moving or plan.is_puzzle() or since < 0 or since % pause != 0:
		return holes
	var played: WaveCard = plan.evening.card(wave)
	var shut: int = played.shut if played != null else -1
	holes.append(1 if shut == 0 else 0)
	if at >= MoveCatalog.WORMS_TWO and not plan.evening.eases():
		holes.append(0 if shut == 1 else 1)
	return holes


## The same as groups of WaveTable.
static func worm_groups(plan: WavePlan, wave: int) -> Array:
	var groups: Array = []
	for hole: int in worms(plan, wave):
		var delay: float = MoveCatalog.WORM_DELAY * float(1 + groups.size())
		groups.append([EnemyCatalog.Kind.WOODWORM, 1, 1.0, delay, hole])
	return groups


## How many times the room has moved before this wave.
static func stage(plan: WavePlan, wave: int) -> int:
	if not plan.moving or plan.is_puzzle() or not MoveCatalog.moves(plan.room):
		return 0
	if plan is NightPlan:
		return int(wave > MoveCatalog.NIGHT_AFTER)
	if plan.room == RoomCatalog.Room.CELLAR:
		# The water is the room: it comes from the first time on, only not so far.
		return MoveCatalog.stage(plan.room, wave, plan.endless)
	if plan.evening.eases():
		# Late and only once for somebody who still learns the room.
		return int(MoveCatalog.stage(plan.room, wave, false) > 1)
	var at: int = MoveCatalog.stage(plan.room, wave, plan.endless)
	if plan.drains < MoveCatalog.DRAINS and not plan.endless:
		at = mini(at, plan.drains)
	return at


## Does the room move after this wave?
static func soon(plan: WavePlan, wave: int) -> bool:
	return wave != plan.last_wave() and stage(plan, wave + 1) != stage(plan, wave)


## Is the room not as it was in the wave before this one?
static func just_moved(plan: WavePlan, wave: int) -> bool:
	if not lifts(plan, wave):
		return false
	return stage(plan, wave) != stage(plan, wave - 1) or wagon_rolled(plan, wave)


## Did the wagon roll on since the wave before this one?
static func wagon_rolled(plan: WavePlan, wave: int) -> bool:
	return (
		plan.room == RoomCatalog.Room.GARDEN
		and wave > 1
		and plan.box_moves(wave) != plan.box_moves(wave - 1)
	)


## Waves until the wagon rolls on, this one included. 0 where the box stands still.
static func wagon_stays(plan: WavePlan, wave: int) -> int:
	if plan.room != RoomCatalog.Room.GARDEN or plan.is_puzzle():
		return 0
	var left: int = 1
	while plan.box_moves(wave + left) == plan.box_moves(wave):
		left += 1
	return left


## Puts ball, pipe and holes where they are in this wave.
static func lay(on: TdGrid, plan: WavePlan, run_seed: int, wave: int) -> void:
	if not MoveCatalog.moves(plan.room):
		return
	var at: int = stage(plan, wave)
	var ball: Array[Vector2i] = MoveCatalog.ball(plan.room, run_seed, at)
	on.set_room(MoveCatalog.entries(plan.room, run_seed, at), ball)
	if plan.room == RoomCatalog.Room.CELLAR:
		var rows: int = TideCatalog.depth(run_seed, at, plan.evening.eases())
		_flood(on, TideCatalog.cells(run_seed, rows))
	var ends: Array[Vector2i] = MoveCatalog.pipe(plan.room, run_seed, at, plan.drains)
	if ends.size() == 2 and on.pipe[TdGrid.index_of(ends[0])] != TdGrid.index_of(ends[1]):
		on.set_pipe(ends)


## The rug after the wave that comes, when the room moves then. Null when it does not.
static func ahead(sim: TdSim) -> TdMoves:
	if sim.is_over() or not soon(sim.plan, sim.wave):
		return null
	return _after(sim.grid, sim.plan, sim.run_seed, sim.wave + 1)


## The wave is over and sim.wave is the next one: the room moves. False when it does not.
static func move(sim: TdSim) -> bool:
	if stage(sim.plan, sim.wave) == stage(sim.plan, sim.wave - 1):
		return false
	for id: int in _after(sim.grid, sim.plan, sim.run_seed, sim.wave).falls:
		LooseBrick.take(sim, id, TdSim.Gone.PUSHED)
	lay(sim.grid, sim.plan, sim.run_seed, sim.wave)
	sim.combat.refresh()
	sim.events.push(TdEvents.Kind.FLOOR_MOVED, float(stage(sim.plan, sim.wave)))
	return true


## What the room will need, as cells of the rug.
static func places(on: TdGrid) -> Array[Vector2i]:
	var cells: Array[Vector2i] = on.ball.duplicate()
	for cell: Vector2i in on.entries:
		cells.append(cell)
	for index: int in TdGrid.SIZE:
		if on.pipe[index] >= 0:
			cells.append(TdGrid.cell_of(index))
	return cells


static func _after(now: TdGrid, plan: WavePlan, run_seed: int, wave: int) -> TdMoves:
	var next: TdMoves = TdMoves.new()
	next.grid = TdRug.copy(now)
	lay(next.grid, plan, run_seed, wave)
	for cell: Vector2i in places(next.grid):
		next._drop(next.grid.piece[TdGrid.index_of(cell)])
		if next.grid.is_brick(cell):
			# A brick without a number: only in tests and in old saves.
			next.grid.clear_cells([cell])
	while not next.grid.is_open():
		var out: int = next._way_out()
		if out == 0:
			break
		next._drop(out)
	return next


func _drop(id: int) -> void:
	if id > 0:
		falls.append(id)
		grid.clear_cells(TdRug.cells_of(grid, id))


## The brick that opens the way when it falls, and leaves the longest one. When one is not enough:
## the first that touches the part of the rug with the toy box.
func _way_out() -> int:
	var best: int = 0
	var longest: int = -1
	var beside: int = 0
	var tried: Dictionary[int, bool] = {}
	for index: int in TdGrid.SIZE:
		var id: int = grid.piece[index]
		if id == 0 or tried.has(id):
			continue
		tried[id] = true
		var field: PackedInt32Array = grid.field_with([], id)
		if grid.is_open(field):
			if grid.shortest_walk(field) > longest:
				longest = grid.shortest_walk(field)
				best = id
		elif beside == 0:
			for cell: Vector2i in TdRug.cells_of(grid, id):
				for way: Vector2i in TdGrid.NEIGHBOURS:
					var near: Vector2i = cell + way
					if TdGrid.in_bounds(near) and grid.dist[TdGrid.index_of(near)] >= 0:
						beside = id
	return best if best > 0 else beside


## The next tide of the cellar: x how many rows it will cover, y the wave after which it comes. y is
## 0 when the water stays where it is until the end.
static func next_tide(plan: WavePlan, run_seed: int, wave: int) -> Vector2i:
	if plan.room != RoomCatalog.Room.CELLAR:
		return Vector2i.ZERO
	var now: int = stage(plan, wave)
	for later: int in range(wave, wave + TIDE_SEEN):
		if later == plan.last_wave():
			break
		if stage(plan, later + 1) != now:
			return Vector2i(TideCatalog.depth(run_seed, now + 1, plan.evening.eases()), later)
	return Vector2i.ZERO


## Does the water of the cellar stand on this cell?
static func is_wet(grid: TdGrid, cell: Vector2i) -> bool:
	return grid.has_water and grid.water[TdGrid.index_of(cell)] != 0


static func _flood(on: TdGrid, cells: Array[Vector2i]) -> void:
	on.water.fill(0)
	for cell: Vector2i in cells:
		on.water[TdGrid.index_of(cell)] = 1
	on.has_water = not cells.is_empty()
