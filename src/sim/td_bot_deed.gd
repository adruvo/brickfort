class_name TdBotDeed
extends RefCounted
## How a bot keeps a deed: every place for a brick that would break it costs more than any good way
## brings.

## What one step away from the promise costs, against points of TdBot.maze_score().
const COST: float = 60.0
## The same before the wave the promise counts from: it is better to be on the way there.
const EARLY: float = 2.0
## Keeping every way off the belts has to be planned from the first brick on.
const EARLY_BELTS: float = 14.0


## Points off for a rug with these cells laid and this brick lifted.
static func cost(
	sim: TdSim, cells: Array[Vector2i], without: int, field: PackedInt32Array
) -> float:
	var deed: int = TdDeed.of(sim)
	if not TdDeed.is_kept(sim):
		return 0.0
	var pieces: PackedInt32Array = sim.grid.piece.duplicate()
	if without > 0:
		for index: int in TdGrid.SIZE:
			if pieces[index] == without:
				pieces[index] = 0
	for cell: Vector2i in cells:
		pieces[TdGrid.index_of(cell)] = without if without > 0 else 1 << 20
	var count: int = TdDeed.count_on(deed, sim.grid, field, pieces)
	var price: float = EARLY_BELTS if deed == DeedCatalog.Deed.DRY_FEET else EARLY
	if TdDeed.counts_now(sim):
		price = COST
	return price * float(DeedCatalog.miss(deed, count))
