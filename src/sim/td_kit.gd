class_name TdKit
extends RefCounted
## Six toys go along into a run. While the choice is open nothing can be bought and no wave starts.


## The toys this run may use now.
static func owned(sim: TdSim) -> Array[int]:
	var toys: Array[int] = []
	for toy: int in ToyCatalog.COUNT:
		if sim.setup.allows_toy(toy):
			toys.append(toy)
	return toys


## Does the player still have to choose? Never with so few toys that all of them come along.
static func is_open(sim: TdSim) -> bool:
	if not sim.setup.picks_kit or sim.phase != TdSim.Phase.BUILD:
		return false
	return owned(sim).size() > KitCatalog.SIZE


## Leaves everything but these toys on the shelf. Returns false when the kit is not whole.
static func choose(sim: TdSim, kit: Array[int]) -> bool:
	if not is_open(sim) or KitCatalog.flaw(kit, owned(sim)) != KitCatalog.Flaw.NONE:
		return false
	for toy: int in kit:
		if not sim.setup.allows_toy(toy) or kit.count(toy) > 1:
			return false
	for toy: int in owned(sim):
		if not kit.has(toy):
			sim.setup.toys[toy] = false
			sim.setup.shelf.append(toy)
	sim.setup.picks_kit = false
	return true
