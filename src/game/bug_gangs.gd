class_name BugGangs
extends RefCounted
## Where many bugs of a kind walk as one heap, they are drawn as one gang: a bigger bug with the
## number of them over it (GangBadges). A heap of forty legs says nothing, "x7" does. A bug that
## joins shrinks into its leader and is not drawn any more; when the leader pops, the next one
## leads, when they drift apart everybody walks alone again. Only the picture: the sim knows
## nothing of it. EnemyLayer asks for every slot once in a round of frames.

## Up to so many bugs in one gang, from this many in a cell on, out of this distance, and it falls
## apart at the other one.
const MOST: int = 24
const CROWD: int = 5
const NEAR: float = 0.75
const FAR: float = 1.25
## How fast a bug shrinks into its leader, in shares per second.
const SPEED: float = 4.0
## A gang grows by this much with every bug, up to so many of them.
const GROWS: float = 0.075
const FULL: float = 8.0

## How much of a bug is still drawn beside its leader, 1 for who walks alone.
var shown: PackedFloat32Array = PackedFloat32Array()
## How many bugs follow a leader, as of the last frame.
var many: PackedInt32Array = PackedInt32Array()
## How far a leader grew, in bugs.
var grown: PackedFloat32Array = PackedFloat32Array()
## Whom a bug follows, -1 for nobody.
var ahead: PackedInt32Array = PackedInt32Array()

## When that one was born: slots are used again.
var _leader_born: PackedInt32Array = PackedInt32Array()
var _count: PackedInt32Array = PackedInt32Array()
## Who leads the gang of a leader that popped.
var _heir: PackedInt32Array = PackedInt32Array()


func make_room(slots: int) -> void:
	if shown.size() < slots:
		shown.resize(slots)
		grown.resize(slots)
		many.resize(slots)
		ahead.resize(slots)
		_leader_born.resize(slots)
		_count.resize(slots)
		_heir.resize(slots)


## Every bug was asked once: the gangs are counted anew.
func start() -> void:
	many = _count.duplicate()
	_count.fill(0)


## A bug came into this slot.
func born(slot: int) -> void:
	ahead[slot] = -1
	_heir[slot] = -1
	shown[slot] = 1.0
	grown[slot] = 0.0
	many[slot] = 0


## One pose of a bug. alone: it leads the wave or flies through the air. Returns the slot of its
## leader when it vanished in it, -1 when it is drawn.
func walk(enemies: TdEnemies, slot: int, alone: bool, delta: float) -> int:
	if ahead[slot] < 0:
		if shown[slot] < 1.0:
			shown[slot] = minf(shown[slot] + delta * SPEED, 1.0)
		return -1
	if alone or not _follows(enemies, slot):
		ahead[slot] = -1
		return -1
	_count[ahead[slot]] += 1
	shown[slot] = maxf(shown[slot] - delta * SPEED, 0.0)
	return ahead[slot] if shown[slot] <= 0.0 else -1


## The size of a bug by its gang. small: what a crowd leaves of it, narrow: how full its cell is.
## The leader of a gang stands out of the crowd instead of ducking in it.
func size(slot: int, small: float, narrow: float, delta: float) -> float:
	var now: float = grown[slot]
	var wanted: float = minf(float(many[slot]), FULL)
	if now != wanted:
		now = move_toward(now, wanted, delta * 14.0)
		grown[slot] = now
	var ducks: float = narrow * (1.0 - minf(now * 0.4, 1.0))
	return (1.0 + (small - 1.0) * ducks + now * GROWS) * shown[slot]


## A bug in a heap goes into the gang of one beside it that is of its kind. crowd: how many bugs
## stand in its cell; first and next: the chain of them (EnemyLayer).
func join(enemies: TdEnemies, slot: int, crowd: int, first: int, next: PackedInt32Array) -> void:
	if crowd < CROWD or ahead[slot] >= 0 or _count[slot] > 0 or many[slot] > 0:
		return
	var kind: int = enemies.kind[slot]
	if kind == EnemyCatalog.Kind.CENTI_PART or not _is_free(enemies, slot, kind):
		return
	var other: int = first
	var met: int = 0
	while other >= 0 and met < MOST * 2:
		met += 1
		var leader: int = other if ahead[other] < 0 else ahead[other]
		other = next[other]
		if leader == slot or ahead[leader] >= 0 or not _is_free(enemies, leader, kind):
			continue
		if maxi(_count[leader], many[leader]) >= MOST - 1:
			continue
		if _gap(enemies, leader, slot) > NEAR * NEAR:
			continue
		ahead[slot] = leader
		_leader_born[slot] = enemies.born_tick[leader]
		_count[leader] += 1
		return


## Can it be in a gang? Champions and who carries something always stand for themselves.
func _is_free(enemies: TdEnemies, slot: int, kind: int) -> bool:
	return (
		enemies.alive[slot] != 0
		and enemies.kind[slot] == kind
		and enemies.elite[slot] == 0
		and enemies.push_left[slot] <= 0.0
		and enemies.loads.carry[slot] == 0
	)


## Is the leader of this bug still there and near? One that popped is followed by its heir, the
## first of the gang that asks: that one leads now and is as big as the gang is.
func _follows(enemies: TdEnemies, slot: int) -> bool:
	var leader: int = ahead[slot]
	if enemies.alive[leader] == 0 or enemies.born_tick[leader] != _leader_born[slot]:
		var heir: int = _heir[leader]
		if heir < 0 or enemies.alive[heir] == 0 or enemies.kind[heir] != enemies.kind[slot]:
			_heir[leader] = slot
			_heir[slot] = -1
			grown[slot] = maxf(grown[leader] - 1.0, 0.0)
			many[slot] = maxi(many[leader] - 1, 0)
			shown[slot] = 1.0
			return false
		if heir == slot or ahead[heir] >= 0:
			return false
		leader = heir
		ahead[slot] = heir
		_leader_born[slot] = enemies.born_tick[heir]
	return enemies.push_left[leader] <= 0.0 and _gap(enemies, leader, slot) < FAR * FAR


static func _gap(enemies: TdEnemies, one: int, two: int) -> float:
	var dx: float = enemies.x[one] - enemies.x[two]
	var dy: float = enemies.y[one] - enemies.y[two]
	return dx * dx + dy * dy
