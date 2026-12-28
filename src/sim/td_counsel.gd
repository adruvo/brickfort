class_name TdCounsel
extends RefCounted
## Which toy the floor lacks for the wave that comes: the shop marks it with gold. It is advice and
## changes nothing.

## A group lighter than this share of the wave is no reason to buy a toy.
const WEIGHT: float = 0.12


## The first affordable answer to the heaviest group of the next wave that no toy on the floor
## answers, -1 when nothing is missing.
static func missing(sim: TdSim) -> int:
	if sim.phase != TdSim.Phase.BUILD or sim.plan.is_puzzle() or sim.combat.towers.is_empty():
		return -1
	var there: Dictionary[int, bool] = {}
	for tower: TdTower in sim.combat.towers:
		there[tower.toy] = true
	var whole: float = 0.0
	var heaviest: float = 0.0
	var toy: int = -1
	var summary: Array[Vector2i] = sim.plan.summary(sim.wave)
	for entry: Vector2i in summary:
		whole += EnemyCatalog.threat(entry.x) * float(entry.y)
	for entry: Vector2i in summary:
		var weight: float = EnemyCatalog.threat(entry.x) * float(entry.y)
		if weight <= heaviest or weight < whole * WEIGHT:
			continue
		var answer: int = _answer(sim, entry.x, there)
		if answer >= 0:
			heaviest = weight
			toy = answer
	return toy


## The answer to this bug that is missing, -1 when one of them stands there or none can be had.
static func _answer(sim: TdSim, kind: int, there: Dictionary[int, bool]) -> int:
	var first: int = -1
	for toy: int in ToyFacts.ANSWERS.get(kind, []):
		if there.has(toy):
			return -1
		if first < 0 and sim.setup.allows_toy(toy) and TdBotDeed.toy_for(sim, toy) == toy:
			first = toy
	return first
