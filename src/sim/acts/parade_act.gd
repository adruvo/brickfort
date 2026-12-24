class_name ParadeAct
extends TdAct
## The parade: while the drummer beats, every ant takes half the damage. Who throws or holds him
## stops the drum for a while, and when he falls all ants stand still for a moment.

const GUARD: float = 0.5
const SILENT_SECONDS: float = 4.0
const LOST_SECONDS: float = 2.0

## Slot of the drummer, -1 before he came and after he fell.
var drummer: int = -1
## Do the ants march to the drum?
var beats: bool = false

var _born: int = 0
var _silent: int = 0


func start(_sim: TdSim) -> void:
	drummer = -1
	beats = false
	_silent = 0


func spawned(sim: TdSim, slot: int) -> void:
	var enemies: TdEnemies = sim.enemies
	if enemies.kind[slot] == EnemyCatalog.Kind.DRUMMER:
		drummer = slot
		_born = enemies.born_tick[slot]
		_play(sim, true)
	elif beats and enemies.kind[slot] == EnemyCatalog.Kind.ANT:
		enemies.guard[slot] = GUARD


func step(sim: TdSim) -> void:
	if drummer < 0:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, drummer, _born):
		drummer = -1
		_play(sim, false)
		enemies.stats.source = -1
		for slot: int in enemies.count:
			if enemies.alive[slot] != 0 and enemies.kind[slot] == EnemyCatalog.Kind.ANT:
				enemies.stun(slot, LOST_SECONDS)
		return
	if enemies.push_left[drummer] > 0.0 or enemies.stun_ticks[drummer] > 0:
		_silent = int(SILENT_SECONDS / DT)
	_silent = maxi(_silent - 1, 0)
	if beats != (_silent == 0):
		_play(sim, _silent == 0)


func _play(sim: TdSim, on: bool) -> void:
	beats = on
	var enemies: TdEnemies = sim.enemies
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and enemies.kind[slot] == EnemyCatalog.Kind.ANT:
			enemies.guard[slot] = GUARD if on else 1.0
	var at: Vector2 = Vector2.ZERO
	if drummer >= 0:
		at = Vector2(enemies.x[drummer], enemies.y[drummer])
	sim.events.push(TdEvents.Kind.DRUM, 1.0 if on else 0.0, at.x, at.y)
