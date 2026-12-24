class_name QueueAct
extends TdAct
## The queue: nobody overtakes. The fast bugs behind have to wait behind the last snail, and run
## once no snail is left in front of them.

const GAP: float = 0.6


func step(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	var last: float = -1.0
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and enemies.kind[slot] == EnemyCatalog.Kind.SNAIL:
			last = maxf(last, enemies.progress[slot])
	var free: float = EnemyCatalog.SPEED[EnemyCatalog.Kind.ROACH]
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or enemies.kind[slot] != EnemyCatalog.Kind.ROACH:
			continue
		var waits: bool = last >= 0.0 and enemies.progress[slot] < last + GAP
		enemies.pace[slot] = 0.0 if waits else free
