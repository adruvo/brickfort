class_name BossTilt
extends RefCounted
## How a boss stands during its moment (TdMoments): it rears up while it gathers itself, and lies on
## its back after the right flick. Both come and go softly.

const REAR: float = 0.5
## A boss of size 1 on its back lies so much higher than its feet stood.
const THICK: float = 0.62
const RISE: float = 5.0
const ROLL: float = 6.0

## Slot to how far it has reared up and rolled over, 0 to 1 each.
var _of: Dictionary[int, Vector2] = {}


## Moves a boss toward the pose of this moment. Returns how far it lies on its back.
func lie(bugs: TdEnemies, slot: int, delta: float) -> float:
	var now: Vector2 = _of.get(slot, Vector2.ZERO)
	var rears: float = float(bugs.moments.gathers(bugs, slot))
	var lies: float = float(bugs.moments.is_open(bugs, slot))
	if bugs.tick - bugs.born_tick[slot] < 2:
		now = Vector2.ZERO
	now.x = move_toward(now.x, rears, delta * RISE)
	now.y = move_toward(now.y, lies, delta * ROLL)
	_of[slot] = now
	return smoothstep(0.0, 1.0, now.y)


func turn(slot: int) -> Basis:
	var now: Vector2 = _of.get(slot, Vector2.ZERO)
	var up: Basis = Basis(Vector3.RIGHT, -REAR * smoothstep(0.0, 1.0, now.x))
	return up * Basis(Vector3.BACK, PI * smoothstep(0.0, 1.0, now.y))
