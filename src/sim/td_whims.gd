class_name TdWhims
extends RefCounted
## The whims of the house in a run (WhimCatalog): the biscuit on the rug, the moonlight, the quarrel
## of toys side by side and the scent where the last bugs fell.

## Bugs with an errand of their own: no crumbs for them.
const _BUSY: Array[int] = [
	EnemyCatalog.Kind.WOODWORM, EnemyCatalog.Kind.THIEF, EnemyCatalog.Kind.MOLE
]

## Bugs that fell on every cell in the wave under way.
var fell: PackedInt32Array = PackedInt32Array()
## May a whim take a share of a hit? Set by TdEnemies.step(), so that share() is not asked in vain.
var shield: bool = true


func _init() -> void:
	fell.resize(TdGrid.SIZE)


## Wakes the whim whose wave it is, puts the biscuit on the rug and lets the moon in.
static func lay(sim: TdSim) -> void:
	if sim.plan.now != sim.wave:
		sim.plan.now = sim.wave
		if sim.combat != null and woke(sim.plan, sim.wave):
			sim._use_rules()
	var rules: RunRules = sim.plan.rules()
	if rules.on(Rule.Kind.BISCUIT):
		if sim.grid.plate < 0:
			_put_biscuit(sim)
	if rules.on(Rule.Kind.MOONLIGHT) and sim.combat != null:
		sim.combat.moonlight = true
		sim.combat.refresh()
	if rules.on(Rule.Kind.QUARREL) and sim.combat != null:
		sim.combat.refresh()


## The whims that are awake by now.
static func awake(plan: WavePlan) -> Array[int]:
	return plan.whims if plan.now >= plan.wakes else plan.whims.slice(0, -1)


## Does a whim wake with this wave, after some waves without it?
static func woke(plan: WavePlan, wave: int) -> bool:
	return not plan.whims.is_empty() and plan.wakes > 1 and wave == plan.wakes


## On the first good place where no brick lies and a bug can walk to, close to a hole when there is
## one.
static func _put_biscuit(sim: TdSim) -> void:
	var found: int = -1
	for cell: Vector2i in WhimCatalog.biscuits(sim.room, sim.run_seed):
		var at: int = TdGrid.index_of(cell)
		if sim.grid.brick[at] != 0 or sim.grid.dist[at] <= 0 or sim.grid.entries.has(cell):
			continue
		var steps: int = _from_hole(sim.grid, cell)
		var close: bool = steps >= WhimCatalog.FROM_HOLE.x and steps <= WhimCatalog.FROM_HOLE.y
		if found < 0 or close:
			found = at
		if close:
			break
	if found >= 0:
		sim.grid.plate = found
		sim.grid.rebuild()


static func _from_hole(grid: TdGrid, cell: Vector2i) -> int:
	var least: int = TdGrid.SIZE
	for hole: Vector2i in grid.entries:
		var way: Vector2i = (hole - cell).abs()
		least = mini(least, way.x + way.y)
	return least


## A wave is over: where most of its bugs fell the next ones are warned.
static func remember(sim: TdSim) -> void:
	var fallen: PackedInt32Array = sim.enemies.whims.fell
	if sim.plan.rules().on(Rule.Kind.SCENT):
		var places: Array[Vector2i] = []
		for index: int in TdGrid.SIZE:
			if fallen[index] >= WhimCatalog.SCENT_LEAST:
				places.append(Vector2i(-fallen[index], index))
		places.sort()
		var cells: Array[int] = []
		for place: Vector2i in places.slice(0, WhimCatalog.SCENT_CELLS):
			cells.append(place.y)
		put_scent(sim.grid, cells)
	fallen.fill(0)


## On these cells the bugs of the next wave are warned.
static func put_scent(grid: TdGrid, cells: Array[int]) -> void:
	grid.scent.clear()
	if cells.is_empty():
		return
	grid.scent.resize(TdGrid.SIZE)
	for cell: int in cells:
		grid.scent[cell] = 1


## Does a toy drowse on this cell in the moonlight?
static func drowses(grid: TdGrid, cell: Vector2i) -> bool:
	var color: int = grid.brick[TdGrid.index_of(cell)] - 1
	return color >= 0 and not WhimCatalog.is_awake(color)


## Does a toy stand side by side with this cell? In the quarrel both work slowly.
static func quarrels(combat: TdCombat, cell: Vector2i) -> bool:
	for way: Vector2i in TdGrid.NEIGHBOURS:
		if combat.tower_at(cell + way) != null:
			return true
	return false


## Does this bug carry its crumb to the box?
static func has_crumb(enemies: TdEnemies, slot: int) -> bool:
	var kind: int = enemies.kind[slot]
	if enemies.ahead[slot] != 0 or enemies.air[slot] != 0 or EnemyCatalog.is_guest(kind):
		return false
	return not EnemyCatalog.is_boss(kind) and not _BUSY.has(kind)


## A bug had its crumb: it is well again and in a hurry.
static func feed(enemies: TdEnemies, slot: int) -> void:
	enemies.ahead[slot] = 0
	enemies.hp[slot] = maxf(enemies.hp[slot], enemies.max_hp[slot])
	enemies.pace[slot] *= WhimCatalog.FED_SPEED


## Does this bug fetch a crumb before it goes for the box? Everybody on foot who has no errand of
## its own and comes in through a hole.
static func is_hungry(grid: TdGrid, kind: int, target: int) -> bool:
	if grid.plate < 0 or target < 0 or grid.dist[target] < 0:
		return false
	if EnemyCatalog.is_guest(kind) or _BUSY.has(kind):
		return false
	return grid.entries.has(TdGrid.cell_of(target))


func died(enemies: TdEnemies, slot: int) -> void:
	var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
	if enemies.air[slot] == 0 and TdGrid.in_bounds(cell):
		fell[TdGrid.index_of(cell)] += 1


## What a bug feels of a hit where it is warned.
static func share(enemies: TdEnemies, slot: int) -> float:
	var grid: TdGrid = enemies.floor_here()
	if grid.plate >= 0 and has_crumb(enemies, slot):
		return WhimCatalog.FED_SHARE
	var scent: PackedByteArray = grid.scent
	if scent.is_empty() or enemies.air[slot] != 0:
		return 1.0
	var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
	if not TdGrid.in_bounds(cell) or scent[TdGrid.index_of(cell)] == 0:
		return 1.0
	return WhimCatalog.SCENT_SHARE
