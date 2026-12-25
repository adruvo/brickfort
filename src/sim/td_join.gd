class_name TdJoin
extends RefCounted
## Few strong toys instead of many: in an endless run only so many toys stand on the rug
## (EndlessTable.MOST_TOYS), and two finished ones of a kind can be joined into one. The toy the
## player looks at keeps its place and its branch, the other one leaves its brick free.

## The way of TdSim.upgrade_toy() that joins, beside the two of ToyCatalog.Branch.
const WAY: int = 7


## How many toys may stand on the rug, 0 for as many as fit.
static func most(sim: TdSim) -> int:
	return EndlessTable.MOST_TOYS if sim.plan.endless else 0


## The toys that wait on a brick a worm gnawed out count too: they come back with it.
static func is_full(sim: TdSim) -> bool:
	var toys: int = sim.combat.towers.size()
	for brick: LooseBrick in sim.loose:
		toys += brick.toys.size()
	return most(sim) > 0 and toys >= most(sim)


## Is this a toy that can take in another one at all?
static func is_open(sim: TdSim, tower: TdTower) -> bool:
	if not sim.plan.endless or tower.level < ToyCatalog.MAX_LEVEL:
		return false
	# A drum only sets the pace of others: two of them in one place do no more than one.
	return tower.joined < EndlessTable.MAX_JOINED and not ToyCatalog.is_support(tower.toy)


## The toy that would go into this one, null without any: of all finished ones of its kind that fit
## in, the one that popped the fewest bugs so far.
static func partner(sim: TdSim, tower: TdTower) -> TdTower:
	if not is_open(sim, tower):
		return null
	var best: TdTower = null
	for other: TdTower in sim.combat.towers:
		var fits: bool = other.toy == tower.toy and other != tower and is_open(sim, other)
		if not fits or tower.joined + other.joined + 1 > EndlessTable.MAX_JOINED:
			continue
		var pops: PackedInt32Array = sim.combat.stats.pops
		if best == null or pops[other.row] < pops[best.row]:
			best = other
	return best


## All that was paid for the other toy goes along: its turns, its waves on the rug, its price.
static func join(sim: TdSim, tower: TdTower) -> bool:
	var other: TdTower = partner(sim, tower)
	if other == null or sim.is_over():
		return false
	tower.joined += other.joined + 1
	tower.turns = mini(tower.turns + other.turns, EndlessTable.MAX_TURNS)
	tower.age = maxi(tower.age, other.age)
	tower.spent += other.spent
	tower.fresh = tower.fresh and other.fresh
	sim.combat.remove(other)
	return true
