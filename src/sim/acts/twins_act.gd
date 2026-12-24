class_name TwinsAct
extends TdAct
## The twins come out of both holes. When one falls and the other still stands after a few
## seconds, it brings its twin back with half the health it had, three times at most.

const SECONDS: float = 5.0
const HEALTH: float = 0.5
const MOST: int = 3

## Slots of the twins on the rug.
var twins: Array[int] = []
## Ticks until the fallen one is back, 0 when nobody is brought back.
var ticks: int = 0

var _born: Dictionary[int, int] = {}
var _backs: int = 0
var _health: float = 0.0


func start(_sim: TdSim) -> void:
	twins.clear()
	_born.clear()
	ticks = 0
	_backs = 0
	_health = 0.0


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] == EnemyCatalog.Kind.TWIN:
		twins.append(slot)
		_born[slot] = sim.enemies.born_tick[slot]
		_health = sim.enemies.max_hp[slot]


func step(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	for index: int in range(twins.size() - 1, -1, -1):
		if not is_same_bug(enemies, twins[index], _born[twins[index]]):
			twins.remove_at(index)
			if twins.size() == 1 and _backs < MOST:
				ticks = int(SECONDS / DT)
	if ticks <= 0:
		return
	if twins.is_empty():
		ticks = 0
		return
	ticks -= 1
	if ticks == 0:
		_bring_back(sim, twins[0])


func _bring_back(sim: TdSim, other: int) -> void:
	var enemies: TdEnemies = sim.enemies
	var x: float = enemies.x[other]
	var y: float = enemies.y[other]
	_backs += 1
	_health *= HEALTH
	var slot: int = enemies.spawn(EnemyCatalog.Kind.TWIN, x, y, enemies.target_cell[other])
	enemies.max_hp[slot] = _health
	enemies.hp[slot] = _health
	twins.append(slot)
	_born[slot] = enemies.born_tick[slot]
	sim.events.push(TdEvents.Kind.TWIN_BACK, 0.0, x, y)
