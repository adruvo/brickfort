class_name TdHabits
extends RefCounted
## What some bugs do by themselves while they walk: bosses lay ants or stamp.

const DT: float = 1.0 / 30.0


## Seconds until a bug of this kind does its thing for the first time, 0 for never.
static func pause(kind: int) -> float:
	match kind:
		EnemyCatalog.Kind.QUEEN:
			return EnemyCatalog.QUEEN_BROOD_SECONDS
		EnemyCatalog.Kind.ROACH_KING:
			return EnemyCatalog.STOMP_SECONDS
	return 0.0


## One tick of a bug with a habit. Its clock is brood_ticks.
static func turn(enemies: TdEnemies, events: TdEvents, slot: int) -> void:
	enemies.brood_ticks[slot] -= 1
	if enemies.brood_ticks[slot] > 0:
		return
	var kind: int = enemies.kind[slot]
	enemies.brood_ticks[slot] = int(pause(kind) / DT)
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	match kind:
		EnemyCatalog.Kind.QUEEN:
			for index: int in EnemyCatalog.QUEEN_BROOD_SIZE:
				var side: float = 0.22 if index % 2 == 0 else -0.22
				var target: int = enemies.target_cell[slot]
				enemies.spawn(EnemyCatalog.Kind.ANT, x + side, y - side, target)
		EnemyCatalog.Kind.ROACH_KING:
			enemies.stomps.append(x)
			enemies.stomps.append(y)
			events.push(TdEvents.Kind.STOMP, 0.0, x, y, EnemyCatalog.STOMP_RADIUS)
