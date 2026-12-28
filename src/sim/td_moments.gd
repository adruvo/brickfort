class_name TdMoments
extends RefCounted
## What a boss asks of the player during the fight (docs/bosses.md). Before it does its thing it
## stops and gathers itself: that is the moment. A flick then spoils it and throws the boss on its
## back, where it lies still and every hit counts three times. A toy that holds it in the moment
## makes the moment longer. Who misses it gets the stomp, the ants, the charge, and the boss makes
## up for the time it stood: without a hand nobody has an easier fight than before.

const DT: float = 1.0 / 30.0
## How long a boss gathers itself. Long enough for a finger that was somewhere else.
const SECONDS: float = 1.6
## How long it lies on its back, and what a hit counts there.
const OPEN_SECONDS: float = 3.0
const OPEN_DAMAGE: float = 3.0
## Seconds between two moments of the bosses that had none of their own.
const DRINK_PAUSE: float = 7.0
const BREATH_PAUSE: float = 6.0
const THROW_PAUSE: float = 7.0
const RUN_PAUSE: float = 7.0
const SHORT_DIG_PAUSE: float = 8.0
## What they do when nobody answers: a ball of dung silences the closest toy, the centipede runs,
## the mole cricket digs a few cells on.
const THROW_RADIUS: float = 3.2
const THROW_SLEEP: float = 3.5
const RUN_SECONDS: float = 2.0
const RUN_SPEED: float = 2.0
const SHORT_DIG: int = 3
## The bed bug drinks from the toy that is closest to it, and that toy sleeps.
const DRINK_RADIUS: float = 2.6
const DRINK_SLEEP: float = 5.0
## Bosses that gather themselves.
const GATHERS: Array[int] = [
	EnemyCatalog.Kind.QUEEN,
	EnemyCatalog.Kind.ROACH_KING,
	EnemyCatalog.Kind.CENTIPEDE,
	EnemyCatalog.Kind.STAG,
	EnemyCatalog.Kind.DUNG_BEETLE,
	EnemyCatalog.Kind.BEDBUG,
	EnemyCatalog.Kind.LONGHORN,
	EnemyCatalog.Kind.MOLE_CRICKET,
	EnemyCatalog.Kind.DIVER,
]
## Bosses whose moment is the thing itself: while they roll, run or sit.
const IN_THE_ACT: Array[int] = [
	EnemyCatalog.Kind.STAG, EnemyCatalog.Kind.ISOPOD, EnemyCatalog.Kind.BLOWFLY
]

## Off in a puzzle box: there is no hand in it.
var enabled: bool = true
## Moments that passed without an answer, and the ones that were used, by EnemyCatalog.Kind.
var missed: PackedInt32Array = PackedInt32Array()
var used: PackedInt32Array = PackedInt32Array()

## Slot to the tick of birth, so that nobody inherits the moment of the dead: x born, y until.
var _gathers: Dictionary[int, Vector2i] = {}
var _open: Dictionary[int, Vector2i] = {}
## x born, y ticks left in which it walks faster.
var _late: Dictionary[int, Vector2i] = {}
## x born, y the tick of the next moment, for bosses whose clock looks for wounds as well.
var _next: Dictionary[int, Vector2i] = {}


func _init() -> void:
	missed.resize(EnemyCatalog.COUNT)
	used.resize(EnemyCatalog.COUNT)


func clear() -> void:
	_gathers.clear()
	_open.clear()
	_late.clear()
	_next.clear()


## The clock of a boss ran out. True when it only starts to gather itself: its thing comes the next
## time.
func hold_on(enemies: TdEnemies, events: TdEvents, slot: int) -> bool:
	var kind: int = enemies.kind[slot]
	if not enabled or not GATHERS.has(kind):
		return false
	if gathers(enemies, slot):
		_end(enemies, slot)
		_hurry(enemies, slot, int(SECONDS / DT))
		missed[kind] += 1
		return false
	var ticks: int = int(SECONDS / DT)
	_gathers[slot] = Vector2i(enemies.born_tick[slot], enemies.tick + ticks)
	enemies.brood_ticks[slot] = ticks
	enemies.pace[slot] = 0.0
	events.push(TdEvents.Kind.GATHERS, float(kind), enemies.x[slot], enemies.y[slot], SECONDS)
	return true


func gathers(enemies: TdEnemies, slot: int) -> bool:
	return _gathers.has(slot) and _gathers[slot].x == enemies.born_tick[slot]


## Does it lie on its back?
func is_open(enemies: TdEnemies, slot: int) -> bool:
	if not _open.has(slot) or _open[slot].x != enemies.born_tick[slot]:
		return false
	return _open[slot].y > enemies.tick


## Did it lie on its back until just now?
func was_open(enemies: TdEnemies, slot: int) -> bool:
	if not _open.has(slot) or _open[slot].x != enemies.born_tick[slot]:
		return false
	return enemies.tick - _open[slot].y < 6


## How far it is through the seconds on its back, 0 to 1.
func open_share(enemies: TdEnemies, slot: int) -> float:
	if not is_open(enemies, slot):
		return 0.0
	return 1.0 - float(_open[slot].y - enemies.tick) * DT / OPEN_SECONDS


## Would a flick do more than bruise it now?
func asks(enemies: TdEnemies, slot: int) -> bool:
	if not enabled or enemies.alive[slot] == 0 or is_open(enemies, slot):
		return false
	var kind: int = enemies.kind[slot]
	if kind == EnemyCatalog.Kind.CENTI_PART:
		return enemies.leader[slot] >= 0
	if gathers(enemies, slot):
		return true
	return IN_THE_ACT.has(kind) and _acts(enemies, slot) and not was_open(enemies, slot)


## How much of the moment is left, 1 to 0, for the ring on the rug.
func left(enemies: TdEnemies, slot: int) -> float:
	if gathers(enemies, slot):
		return clampf(float(enemies.brood_ticks[slot]) * DT / SECONDS, 0.0, 1.0)
	match enemies.kind[slot]:
		EnemyCatalog.Kind.STAG:
			return float(enemies.dash_ticks[slot]) * DT / EnemyCatalog.CHARGE_SECONDS
		EnemyCatalog.Kind.ISOPOD:
			return float(enemies.dash_ticks[slot]) * DT / LateCatalog.ROLL_SECONDS
		EnemyCatalog.Kind.BLOWFLY:
			return float(enemies.brood_ticks[slot]) * DT / LateCatalog.SIT_SECONDS
	return 1.0


## The boss that asks for something now, -1 for none. A tail always asks, for its last piece.
func who_asks(enemies: TdEnemies) -> int:
	var last: int = -1
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0:
			continue
		var kind: int = enemies.kind[slot]
		if kind == EnemyCatalog.Kind.CENTI_PART:
			if (
				asks(enemies, slot)
				and (last < 0 or enemies.progress[slot] > enemies.progress[last])
			):
				last = slot
		elif EnemyCatalog.is_boss(kind) and asks(enemies, slot):
			return slot
	return last


## What a hit counts more on somebody who lies on its back.
func more(enemies: TdEnemies, slot: int) -> float:
	if _open.is_empty() or not is_open(enemies, slot):
		return 1.0
	return OPEN_DAMAGE / maxf(enemies.guard[slot], 0.01)


## Are so many seconds over since its last moment?
func is_time(enemies: TdEnemies, slot: int, seconds: float) -> bool:
	if not enabled:
		return false
	if gathers(enemies, slot):
		return true
	var born: int = enemies.born_tick[slot]
	if _next.has(slot) and _next[slot].x == born:
		if enemies.tick < _next[slot].y:
			return false
	else:
		_next[slot] = Vector2i(born, enemies.tick + int(seconds / DT))
		return false
	_next[slot].y = enemies.tick + int(seconds / DT)
	return true


## The finger hit this bug. True when that was the answer it asked for.
func flicked(enemies: TdEnemies, events: TdEvents, slot: int) -> bool:
	if not asks(enemies, slot):
		return false
	var kind: int = enemies.kind[slot]
	if kind == EnemyCatalog.Kind.CENTI_PART:
		var head: int = enemies.leader[slot]
		TdHabits.tail_broke(enemies, slot)
		enemies.pace[slot] *= EnemyCatalog.LOST_TAIL_SPEED
		used[EnemyCatalog.Kind.CENTIPEDE] += 1
		if TdHabits.tail_parts(enemies, head) == 0:
			_turn_over(enemies, events, head)
		return true
	used[kind] += 1
	_spoil(enemies, slot)
	_turn_over(enemies, events, slot)
	return true


## A toy stopped this bug. That ends a charge; a boss that gathers itself only waits longer in its
## ring, which gives the finger more time.
func held(enemies: TdEnemies, slot: int) -> void:
	if enemies.kind[slot] == EnemyCatalog.Kind.STAG:
		enemies.dash_ticks[slot] = 0


## One tick of a boss on its legs.
func walk_on(enemies: TdEnemies, slot: int) -> void:
	if _late.is_empty() or not _late.has(slot):
		return
	_late[slot].y -= 1
	var same: bool = _late[slot].x == enemies.born_tick[slot]
	if same and _late[slot].y > 0:
		return
	_late.erase(slot)
	if same and not gathers(enemies, slot):
		enemies.pace[slot] = EnemyCatalog.SPEED[enemies.kind[slot]]


## Makes up for so many ticks of standing. Who runs now anyway needs less for it.
func _hurry(enemies: TdEnemies, slot: int, ticks: int) -> void:
	var kind: int = enemies.kind[slot]
	var runs: float = 1.0
	if kind == EnemyCatalog.Kind.STAG:
		runs = EnemyCatalog.CHARGE_SPEED
	elif kind == EnemyCatalog.Kind.CENTIPEDE:
		runs = RUN_SPEED
	_late[slot] = Vector2i(enemies.born_tick[slot], ticks)
	enemies.pace[slot] = EnemyCatalog.SPEED[kind] * (1.0 + 1.0 / runs)


func _acts(enemies: TdEnemies, slot: int) -> bool:
	if enemies.kind[slot] == EnemyCatalog.Kind.BLOWFLY:
		return enemies.air[slot] == 0
	return enemies.dash_ticks[slot] > 0


## The next turn of its habit comes after a whole pause.
func _spoil(enemies: TdEnemies, slot: int) -> void:
	_end(enemies, slot)
	var kind: int = enemies.kind[slot]
	enemies.dash_ticks[slot] = 0
	if kind == EnemyCatalog.Kind.BLOWFLY:
		# Back on its legs it flies on, or a quick finger would hold it down for good.
		enemies.brood_ticks[slot] = 1
		return
	enemies.brood_ticks[slot] = int(TdHabits.pause(kind) / DT)
	if TdHabits.is_wounded(enemies, slot):
		enemies.kicks[slot] += 1


func _end(enemies: TdEnemies, slot: int) -> void:
	if gathers(enemies, slot):
		_gathers.erase(slot)
		enemies.pace[slot] = EnemyCatalog.SPEED[enemies.kind[slot]]


func _turn_over(enemies: TdEnemies, events: TdEvents, slot: int) -> void:
	var kind: int = enemies.kind[slot]
	var ticks: int = int(OPEN_SECONDS / DT)
	_open[slot] = Vector2i(enemies.born_tick[slot], enemies.tick + ticks)
	if kind != EnemyCatalog.Kind.CENTIPEDE:
		enemies.guard[slot] = 1.0
	enemies.stun_ticks[slot] = ticks
	enemies.stun_rest[slot] = ticks
	var at: Vector2 = Vector2(enemies.x[slot], enemies.y[slot])
	events.push(TdEvents.Kind.TURNED, float(kind), at.x, at.y, OPEN_SECONDS)
