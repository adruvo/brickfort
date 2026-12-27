class_name TdBotKit
extends RefCounted
## How a bot packs its six toys (TdKit) and where it puts two that belong together (PairCatalog).
## A careful bot plays one of the four builds of KitCatalog, a new player takes what comes first.

## What a good place beside the partner counts, against two for every cell of the way in reach.
const PAIR_WORTH: int = 10
## How far apart the two toys of a pair may stand to work, by PairCatalog.Pair.
const NEAR: PackedFloat32Array = [4.0, 2.6, 2.4, 3.2, 0.0]
## Steps up the way from a surprise box to where a thrown bug flies by.
const FLIGHT: int = 3
const DRUM_FROM: int = 5
## What it buys against flyers, the best first. A magnifier needs too long for a wasp.
const GUNS: Array[int] = [ToyCatalog.Toy.PLANE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.SOLDIER]

## KitCatalog.Build, -1 to toss for one when the kit is chosen.
var build: int = -1
## Exactly these toys in this order, for trying out kits (balance report).
var wanted: Array[int] = []
## Never puts toys together on purpose, for the balance report.
var alone: bool = false
## The six toys, empty when there was nothing to choose.
var packed: Array[int] = []


func pack(bot: TdBot, sim: TdSim, rng: SimRng) -> void:
	if not TdKit.is_open(sim):
		return
	var owned: Array[int] = TdKit.owned(sim)
	if build < 0:
		build = rng.range_int(0, KitCatalog.COUNT - 1)
	var kit: Array[int] = KitCatalog.suggest(build, owned)
	if not wanted.is_empty():
		kit = wanted.duplicate()
	if bot.favorite >= 0 and owned.has(bot.favorite) and not kit.has(bot.favorite):
		kit[_least_missed(kit)] = bot.favorite
	if TdKit.choose(sim, kit):
		packed = kit


## The place for the favourite toy: the last toy of the kit without which it is still whole.
static func _least_missed(kit: Array[int]) -> int:
	return kit.size() - 1


## What the bot buys as its next toy: the kit in turn, the drum once there is somebody to hurry.
## -1 without a kit.
func next_toy(sim: TdSim, bought: int) -> int:
	if packed.is_empty():
		return -1
	if bought < 2 and packed.has(ToyCatalog.Toy.SOLDIER):
		return ToyCatalog.Toy.SOLDIER
	if _needs_guns(sim):
		for toy: int in GUNS:
			if packed.has(toy) and _count(sim, toy) <= _count(sim, ToyCatalog.Toy.SOLDIER):
				return toy
	for offset: int in packed.size():
		var toy: int = packed[(bought - 1 + offset) % packed.size()]
		if not ToyCatalog.is_support(toy) or sim.combat.towers.size() >= DRUM_FROM:
			return toy
	return -1


## Flyers come soon and fewer than half of the toys reach them.
static func _needs_guns(sim: TdSim) -> bool:
	var up: int = 0
	for tower: TdTower in sim.combat.towers:
		up += int(GUNS.has(tower.toy))
	if up * 2 >= sim.combat.towers.size():
		return false
	for wave: int in range(sim.wave, sim.wave + 3):
		for entry: Vector2i in sim.plan.summary(wave):
			if EnemyCatalog.FLYING[entry.x]:
				return true
	return false


static func _count(sim: TdSim, toy: int) -> int:
	var many: int = 0
	for tower: TdTower in sim.combat.towers:
		many += int(tower.toy == toy)
	return many


## What this place is worth for the toy because of its partner.
func bonus(sim: TdSim, cell: Vector2i, toy: int) -> int:
	var partner: int = PairCatalog.partner(toy)
	if alone or partner < 0:
		return 0
	var pair: int = 0
	for index: int in PairCatalog.COUNT:
		if PairCatalog.TOYS[index].x == toy or PairCatalog.TOYS[index].y == toy:
			pair = index
	for tower: TdTower in sim.combat.towers:
		if tower.toy != partner:
			continue
		if pair == PairCatalog.Pair.CATCH:
			var box: Vector2i = cell if toy == ToyCatalog.Toy.JACK else tower.cell
			var frog: Vector2i = tower.cell if toy == ToyCatalog.Toy.JACK else cell
			if _flies_by(sim, box, frog):
				return PAIR_WORTH
		elif Vector2(tower.cell).distance_to(Vector2(cell)) <= NEAR[pair]:
			return PAIR_WORTH
	return 0


## Would a bug thrown by a box here fly past a frog there?
static func _flies_by(sim: TdSim, box: Vector2i, frog: Vector2i) -> bool:
	for entry: int in sim.grid.open_entries:
		var path: PackedInt32Array = sim.grid.path_cells(entry)
		var at: int = -1
		var closest: float = 4.0
		for step: int in path.size():
			var gap: float = Vector2(box).distance_squared_to(Vector2(TdGrid.cell_of(path[step])))
			if gap < closest:
				closest = gap
				at = step
		if at < FLIGHT:
			continue
		var by: Vector2 = Vector2(TdGrid.cell_of(path[at - FLIGHT]))
		if by.distance_to(Vector2(frog)) <= ToyCatalog.reach(ToyCatalog.Toy.FROG, 0):
			return true
	return false
