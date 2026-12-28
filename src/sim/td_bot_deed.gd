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
	if not TdDeed.is_kept(sim) or DeedCatalog.ABOUT_TOYS.has(deed):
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


## May the bot buy one more toy, whatever it is?
static func may_buy(sim: TdSim) -> bool:
	if TdDeed.of(sim) != DeedCatalog.Deed.HANDFUL or not TdDeed.is_kept(sim):
		return true
	return sim.combat.towers.size() < DeedCatalog.LIMIT[DeedCatalog.Deed.HANDFUL]


## May it give this toy its next upgrade?
static func may_wind(sim: TdSim, tower: TdTower) -> bool:
	if TdDeed.of(sim) != DeedCatalog.Deed.HALF_WOUND or not TdDeed.is_kept(sim):
		return true
	return tower.level < ToyCatalog.MAX_LEVEL - 1


## The toy the bot wants, or the one of the kit that the promise allows and that stands there the
## least often. -1 when there is none.
static func toy_for(sim: TdSim, wanted: int) -> int:
	if wanted < 0 or not TdDeed.is_kept(sim) or not DeedCatalog.ABOUT_TOYS.has(TdDeed.of(sim)):
		return wanted
	if not may_buy(sim):
		return -1
	if _allows(sim, wanted):
		return wanted
	var best: int = -1
	for toy: int in ToyCatalog.COUNT:
		if not sim.setup.allows_toy(toy) or not _allows(sim, toy):
			continue
		if best < 0 or _many(sim, toy) < _many(sim, best):
			best = toy
	return best


static func _allows(sim: TdSim, toy: int) -> bool:
	var there: int = _many(sim, toy)
	match TdDeed.of(sim):
		DeedCatalog.Deed.TWO_EACH:
			return there < DeedCatalog.LIMIT[DeedCatalog.Deed.TWO_EACH]
		DeedCatalog.Deed.OFF_DUTY:
			return toy != ToyCatalog.Toy.SOLDIER
		DeedCatalog.Deed.LANDLUBBERS:
			return not TideCatalog.SWIMMERS.has(toy)
		DeedCatalog.Deed.FOUR_KINDS:
			var kinds: Dictionary[int, bool] = {}
			var flyers: bool = ToyCatalog.hits_flying(toy)
			for tower: TdTower in sim.combat.towers:
				kinds[tower.toy] = true
				flyers = flyers or ToyCatalog.hits_flying(tower.toy)
			var most: int = DeedCatalog.LIMIT[DeedCatalog.Deed.FOUR_KINDS]
			# One of the three has to reach flyers.
			return there > 0 or kinds.size() < most - 1 or (kinds.size() < most and flyers)
	return true


static func _many(sim: TdSim, toy: int) -> int:
	var many: int = 0
	for tower: TdTower in sim.combat.towers:
		many += int(tower.toy == toy)
	return many
