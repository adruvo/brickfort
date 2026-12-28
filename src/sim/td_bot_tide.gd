class_name TdBotTide
extends RefCounted
## What a bot thinks of the water in the cellar: a toy under water is no toy, and one that will soon
## stand in it is worth less.

## Rises and falls it looks ahead.
const AHEAD: int = 4


## Would this toy work on this cell now?
static func works(sim: TdSim, cell: Vector2i, toy: int) -> bool:
	return not TdMoves.is_wet(sim.grid, cell) or TideCatalog.SWIMMERS.has(toy)


## Would it still work after the next wave? Everybody who sees the chalk line can tell.
static func chalk_says(sim: TdSim, cell: Vector2i, toy: int) -> bool:
	if not sim.grid.has_water and sim.room != RoomCatalog.Room.CELLAR:
		return true
	var ahead: TdMoves = TdMoves.ahead(sim)
	return ahead == null or TideCatalog.SWIMMERS.has(toy) or not TdMoves.is_wet(ahead.grid, cell)


## The share of the next tides it works in, 0 when it is under water now.
static func share(sim: TdSim, cell: Vector2i, toy: int) -> float:
	if not sim.grid.has_water and sim.room != RoomCatalog.Room.CELLAR:
		return 1.0
	if not works(sim, cell, toy):
		return 0.0
	if TideCatalog.SWIMMERS.has(toy) and TdDeed.of(sim) != DeedCatalog.Deed.DRY_GUNS:
		return 1.0
	var from: int = TdMoves.stage(sim.plan, sim.wave)
	var last: int = TdMoves.stage(sim.plan, WaveTable.COUNT)
	var promised: bool = TdDeed.of(sim) == DeedCatalog.Deed.DRY_GUNS and TdDeed.is_kept(sim)
	var until: int = last if promised else mini(from + AHEAD, maxi(last, from))
	var dry: int = 0
	for stage: int in range(from, until + 1):
		var easy: bool = sim.plan.evening.eases()
		var rows: int = TideCatalog.depth(sim.run_seed, stage, easy)
		dry += int(not TideCatalog.is_under(sim.run_seed, rows, cell))
	var all: int = until - from + 1
	if promised:
		return float(dry == all)
	return float(dry) / float(all)
