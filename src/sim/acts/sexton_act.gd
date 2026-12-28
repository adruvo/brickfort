class_name SextonAct
extends TdAct
## The sexton comes late and walks over the graves of the others: who fell since the wave began gets
## up again where he passes. Pop him first, or pop them where he does not come by.

var sexton: int = -1

var _born: int = 0


func start(sim: TdSim) -> void:
	sexton = -1
	sim.enemies.late.digs = true


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] == EnemyCatalog.Kind.SEXTON:
		sexton = slot
		_born = sim.enemies.born_tick[slot]


func step(sim: TdSim) -> void:
	if sexton < 0:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, sexton, _born):
		finish(sim)
		return
	if enemies.stun_ticks[sexton] <= 0:
		enemies.late.raise_near(enemies, sim.events, enemies.x[sexton], enemies.y[sexton])


func finish(sim: TdSim) -> void:
	sexton = -1
	sim.enemies.late.digs = false
	sim.enemies.late.graves.clear()
