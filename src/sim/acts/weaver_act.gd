class_name WeaverAct
extends TdAct
## The weaver steps over the bricks straight to the toy box and pulls a thread behind her. While
## she lives, everybody who walks goes along the thread and never past her. When she falls it
## tears: they drop to the closest floor, dizzy, and have to walk the maze from there.

const GAP: float = 0.7
const DIZZY_SECONDS: float = 1.0

var weaver: int = -1

var _born: int = 0
var _on_thread: Dictionary[int, int] = {}


func start(_sim: TdSim) -> void:
	weaver = -1
	_on_thread.clear()


func spawned(sim: TdSim, slot: int) -> void:
	var enemies: TdEnemies = sim.enemies
	var kind: int = enemies.kind[slot]
	if kind == EnemyCatalog.Kind.WEAVER:
		weaver = slot
		_born = enemies.born_tick[slot]
	elif weaver >= 0 and enemies.target_cell[slot] >= 0 and enemies.leader[slot] < 0:
		enemies.target_cell[slot] = -1
		_on_thread[slot] = enemies.born_tick[slot]


func step(sim: TdSim) -> void:
	if weaver < 0:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, weaver, _born):
		weaver = -1
		_tear(sim)
		return
	var front: float = enemies.progress[weaver]
	for slot: int in _on_thread.keys():
		if not is_same_bug(enemies, slot, _on_thread[slot]):
			_on_thread.erase(slot)
			continue
		var waits: bool = enemies.progress[slot] < front + GAP
		enemies.pace[slot] = 0.0 if waits else EnemyCatalog.SPEED[enemies.kind[slot]]


## Bugs on the thread now.
func followers() -> Array[int]:
	return _on_thread.keys()


func _tear(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	for slot: int in _on_thread:
		if not is_same_bug(enemies, slot, _on_thread[slot]):
			continue
		var x: float = enemies.x[slot]
		var y: float = enemies.y[slot]
		var cell: int = sim.grid.floor_near(x, y)
		enemies.target_cell[slot] = cell
		enemies.pace[slot] = EnemyCatalog.SPEED[enemies.kind[slot]]
		# It slides there like a bug that was pushed (TdPush).
		var gap: float = absf(sim.grid.middle_x[cell] - x) + absf(sim.grid.middle_y[cell] - y)
		enemies.push_left[slot] = maxf(gap - 0.02, 0.0)
		enemies.stun_ticks[slot] = int(DIZZY_SECONDS / DT)
		enemies.stun_rest[slot] = enemies.stun_ticks[slot]
	_on_thread.clear()
	sim.events.push(TdEvents.Kind.THREAD_TORN)
