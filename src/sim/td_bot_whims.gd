class_name TdBotWhims
extends RefCounted
## What a bot makes of the whims of the house (WhimCatalog). One that does not know them builds the
## floor it always builds: that is how a whim is measured.

## What a place is worth on a pale brick in the moonlight, or beside another toy in the quarrel.
const DROWSY: float = 0.3
## With the scent every toy that already looks at the same stretch takes so much off a place.
const CROWDED: float = 0.12
const CLOSE: float = 3.0


## What this place is worth beside another one: the tides, the moonlight, the quarrel and the scent.
static func share(bot: TdBot, sim: TdSim, cell: Vector2i, toy: int) -> float:
	var worth: float = TdBotTide.share(sim, cell, toy)
	if not bot.knows_whims:
		return worth
	if sim.combat.moonlight and TdWhims.drowses(sim.grid, cell):
		worth *= DROWSY
	if sim.plan.rules().on(Rule.Kind.QUARREL) and TdWhims.quarrels(sim.combat, cell):
		worth *= DROWSY
	if sim.plan.rules().on(Rule.Kind.SCENT):
		var near: int = 0
		for tower: TdTower in sim.combat.towers:
			near += int(tower.cell != cell and Vector2(tower.cell - cell).length() < CLOSE)
		worth /= 1.0 + CROWDED * float(near)
	return worth


static func walk(bot: TdBot, grid: TdGrid, field: PackedInt32Array) -> int:
	if grid.plate < 0:
		return grid.shortest_walk(field)
	var best: int = TdGrid.SIZE * 3
	for entry: int in grid.open_entries:
		var steps: int = field[TdGrid.index_of(grid.entries[entry])]
		if bot.knows_whims:
			steps = 3 * grid.path_length(entry, field) - 2 * field[grid.plate]
		best = mini(best, steps)
	return best


## The way a bot builds for: one that does not know the biscuit sees only the way to the box.
static func way(bot: TdBot, grid: TdGrid, entry: int, field: PackedInt32Array) -> PackedInt32Array:
	if grid.plate < 0:
		return grid.path_cells(entry, field)
	if bot.knows_whims:
		# Before the biscuit counts: behind it they are well again.
		var whole: PackedInt32Array = grid.path_cells(entry, field)
		var before: PackedInt32Array = whole.slice(0, whole.find(grid.plate))
		return whole + before + before
	var cells: PackedInt32Array = PackedInt32Array()
	var at: int = TdGrid.index_of(grid.entries[entry])
	while at >= 0 and field[at] >= 0:
		cells.append(at)
		at = grid.next_cell(at, field)
	return cells
