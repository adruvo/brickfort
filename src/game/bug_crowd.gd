class_name BugCrowd
extends RefCounted
## Who stands in which cell of the rug, and how bugs in one cell make room for each other in the
## picture (EnemyLayer). Counted while the bugs of a round are posed, used in the next round. The
## sim keeps its own distances.

## From so many bugs in a cell on it is a crowd, and with so many it is full.
const FROM: float = 1.0
const FULL: float = 4.0
## Bugs that would stand in each other push each other aside: to this distance, a few of them in
## every round, but never onto the bricks beside the way.
const APART: float = 0.44
const SHARE: int = 4
const SIDE: float = 0.4
const ALONG: float = 0.55
const MOST: int = 8

## The last round: how many bugs stood in a cell and the first of them, and for every slot the next
## one in its cell.
var many: PackedInt32Array = PackedInt32Array()
var first: PackedInt32Array = PackedInt32Array()
var next: PackedInt32Array = PackedInt32Array()
## The same for the round that is running. EnemyLayer writes here itself, as stand() does.
var many_now: PackedInt32Array = PackedInt32Array()
var first_now: PackedInt32Array = PackedInt32Array()
var next_now: PackedInt32Array = PackedInt32Array()

## How far a slot is pushed aside, and where it is pushed to.
var _apart: PackedVector2Array = PackedVector2Array()
var _apart_to: PackedVector2Array = PackedVector2Array()
var _turn_of: int = 0


func _init() -> void:
	for list: PackedInt32Array in [many, many_now, first, first_now]:
		list.resize(TdGrid.SIZE)
	first.fill(-1)
	first_now.fill(-1)


func make_room(slots: int) -> void:
	if _apart.size() < slots:
		next_now.resize(slots)
		_apart.resize(slots)
		_apart_to.resize(slots)


## Everybody was counted.
func start_round() -> void:
	many = many_now.duplicate()
	many_now.fill(0)
	first = first_now.duplicate()
	first_now.fill(-1)
	next = next_now.duplicate()
	_turn_of = (_turn_of + 1) % SHARE


func born(slot: int) -> void:
	_apart[slot] = Vector2.ZERO
	_apart_to[slot] = Vector2.ZERO


## Counts a bug in its cell and puts it on the chain of the cell.
func stand(cell: int, slot: int) -> void:
	many_now[cell] += 1
	next_now[slot] = first_now[cell]
	first_now[cell] = slot


## 0 with room around a bug, 1 in a crowd of so many.
static func fullness(bugs: int) -> float:
	return clampf((float(bugs) - FROM) / (FULL - FROM), 0.0, 1.0)


## Is it the turn of this bug to look around for others?
func is_turn_of(slot: int) -> bool:
	return (slot >> 1) % SHARE == _turn_of


## How far a bug stands aside now. It walks there slowly.
func eased(slot: int, share: float) -> Vector2:
	var apart: Vector2 = _apart[slot]
	apart += (_apart_to[slot] - apart) * share
	_apart[slot] = apart
	return apart


## Where a bug has to stand so that the others in its cell do not hide it. seen: where every slot
## was drawn last. A slot that is gone since does no harm for one step.
func push_apart(
	slot: int, seen: PackedVector3Array, x: float, y: float, across: Vector2, aside: Vector2
) -> void:
	var here: Vector3 = seen[slot]
	var push: Vector2 = _apart_to[slot] * 0.9
	var cell: Vector2i = Vector2i(floori(x), floori(y))
	if not TdGrid.in_bounds(cell):
		return
	var other: int = first[TdGrid.index_of(cell)]
	var met: int = 0
	while other >= 0 and met < MOST:
		met += 1
		if other != slot:
			var there: Vector3 = seen[other]
			var away: Vector2 = Vector2(here.x - there.x, here.z - there.z)
			var far: float = away.length()
			if far < 0.01:
				# Two in one place: the slot decides who goes ahead.
				away = Vector2(-across.y, across.x) * (0.01 if slot > other else -0.01)
				far = 0.01
			if far < APART:
				push += away * ((APART - far) / far * 0.5)
		other = next[other]
	# Kept on the way: aside is where it walks without the push.
	var side: float = across.dot(aside)
	var along: Vector2 = Vector2(-across.y, across.x)
	var sideways: float = clampf(across.dot(push) + side, -SIDE, SIDE) - side
	var ahead: float = clampf(along.dot(push), -ALONG, ALONG)
	_apart_to[slot] = across * sideways + along * ahead


## The closest cell of the rug.
static func cell_index(x: float, y: float) -> int:
	return (
		clampi(floori(y), 0, TdGrid.HEIGHT - 1) * TdGrid.WIDTH
		+ clampi(floori(x), 0, TdGrid.WIDTH - 1)
	)
