class_name TdDeed
extends RefCounted
## Looks whether a run keeps its deed (DeedCatalog): counted while building, judged when a wave
## starts. The worm, the cards and the room cannot break it: until the next start the player can
## put it right.


## A deed is only asked for in a normal run.
static func of(sim: TdSim) -> int:
	return sim.plan.deed


## Is the run still on the way to its deed?
static func is_kept(sim: TdSim) -> bool:
	return DeedCatalog.is_valid(sim.plan.deed) and sim.plan.deed_lost == 0


## Does it count already in the wave that comes?
static func counts_now(sim: TdSim) -> bool:
	return sim.wave >= DeedCatalog.FROM_WAVE[sim.plan.deed]


## Would the start of the wave break it?
static func would_break(sim: TdSim) -> bool:
	if sim.phase != TdSim.Phase.BUILD or not is_kept(sim) or not counts_now(sim):
		return false
	return not DeedCatalog.holds(sim.plan.deed, count(sim))


## Called when a wave starts.
static func judge(sim: TdSim) -> void:
	if would_break(sim):
		sim.plan.deed_lost = sim.wave


## Was the promise kept to the end of a run that was won?
static func is_done(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.WON and is_kept(sim)


static func count(sim: TdSim) -> int:
	match sim.plan.deed:
		DeedCatalog.Deed.HANDS_OFF:
			return sim.lift.used
		DeedCatalog.Deed.DRY_GUNS:
			var wet: int = 0
			for tower: TdTower in sim.combat.towers:
				wet += int(TdMoves.is_wet(sim.grid, tower.cell))
			return wet
	if DeedCatalog.ABOUT_TOYS.has(sim.plan.deed):
		return count_toys(sim.plan.deed, sim.combat.towers)
	return count_on(sim.plan.deed, sim.grid, sim.grid.dist, sim.grid.piece)


## The number of a promise about these toys: how many, the finished ones, the most of one kind or
## the kinds.
static func count_toys(deed: int, towers: Array[TdTower]) -> int:
	var many: int = 0
	var kinds: Dictionary[int, int] = {}
	for tower: TdTower in towers:
		kinds[tower.toy] = kinds.get(tower.toy, 0) + 1
		many += int(tower.level >= ToyCatalog.MAX_LEVEL)
	match deed:
		DeedCatalog.Deed.HANDFUL:
			return towers.size()
		DeedCatalog.Deed.FOUR_KINDS:
			return kinds.size()
		DeedCatalog.Deed.OFF_DUTY:
			return kinds.get(ToyCatalog.Toy.SOLDIER, 0)
		DeedCatalog.Deed.TWO_EACH:
			return 0 if kinds.is_empty() else kinds.values().max()
	return many


## The number the promise is about. field: the steps to the toy box, pieces: which brick lies on
## which cell. So a bot can ask about a rug that is only an idea.
static func count_on(
	deed: int, grid: TdGrid, field: PackedInt32Array, pieces: PackedInt32Array
) -> int:
	if DeedCatalog.has_area(deed):
		return _bricks_in(deed, grid.stops, pieces)
	if deed == DeedCatalog.Deed.ISLANDS:
		return _touching(pieces)
	var counts: Array[int] = []
	for entry: int in grid.open_entries:
		counts.append(_of_way(deed, grid, grid.path_cells(entry, field)))
	return counts.max()


## What the promise reads from the way out of one hole: its steps or the belts on it.
static func _of_way(deed: int, grid: TdGrid, way: PackedInt32Array) -> int:
	match deed:
		DeedCatalog.Deed.DRY_FEET:
			var ridden: int = 0
			for index: int in way:
				ridden += int(grid.belt[index] != RoomCatalog.Belt.NONE)
			return ridden
		DeedCatalog.Deed.WADERS:
			var waded: int = 0
			for index: int in way:
				waded += grid.water[index]
			return maxi(DeedCatalog.WET_STEPS - waded, 0)
	return way.size() - 1


static func _bricks_in(deed: int, stops: Array[Vector2i], pieces: PackedInt32Array) -> int:
	var many: int = 0
	for index: int in TdGrid.SIZE:
		if pieces[index] != 0 and DeedCatalog.bars_brick(deed, TdGrid.cell_of(index), stops):
			many += 1
	return many


## Pairs of cells side by side that belong to two bricks.
static func _touching(pieces: PackedInt32Array) -> int:
	var many: int = 0
	for index: int in TdGrid.SIZE:
		if pieces[index] == 0:
			continue
		if index % TdGrid.WIDTH < TdGrid.WIDTH - 1:
			many += int(pieces[index + 1] != 0 and pieces[index + 1] != pieces[index])
		if index + TdGrid.WIDTH < TdGrid.SIZE:
			var under: int = pieces[index + TdGrid.WIDTH]
			many += int(under != 0 and under != pieces[index])
	return many
