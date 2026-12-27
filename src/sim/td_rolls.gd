class_name TdRolls
extends RefCounted
## Marbles a top whipped on. They roll along the way of the bugs, around every corner, and hit
## everybody on the floor once.

const DT: float = 1.0 / 30.0

var count: int = 0
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var prev_x: PackedFloat32Array = PackedFloat32Array()
var prev_y: PackedFloat32Array = PackedFloat32Array()

var _damage: PackedFloat32Array = PackedFloat32Array()
var _row: PackedInt32Array = PackedInt32Array()
## Where each of them passed last: its trail is drawn from corner to corner.
var _last: PackedVector2Array = PackedVector2Array()
## The cells each of them still rolls to, the next one first.
var _ways: Array[PackedInt32Array] = []
## The bugs each of them hit, by the tick they were born.
var _hit: Array[Dictionary] = []


func clear() -> void:
	count = 0
	x.clear()
	y.clear()
	prev_x.clear()
	prev_y.clear()
	_damage.clear()
	_row.clear()
	_last.clear()
	_ways.clear()
	_hit.clear()


func add(from: Vector2, way: PackedInt32Array, amount: float, row: int) -> void:
	count += 1
	x.append(from.x)
	y.append(from.y)
	prev_x.append(from.x)
	prev_y.append(from.y)
	_damage.append(amount)
	_row.append(row)
	_last.append(from)
	_ways.append(way)
	_hit.append({})


func step(enemies: TdEnemies, events: TdEvents) -> void:
	var index: int = 0
	while index < count:
		prev_x[index] = x[index]
		prev_y[index] = y[index]
		if _roll(index, events):
			_strike(enemies, index)
			index += 1
		else:
			_drop(index)


## Returns false at the end of its way.
func _roll(index: int, events: TdEvents) -> bool:
	var left: float = PairCatalog.WHIP_SPEED * DT
	while left > 0.0:
		if _ways[index].is_empty():
			return false
		var to: Vector2 = Vector2(TdGrid.cell_of(_ways[index][0])) + Vector2(0.5, 0.5)
		var here: Vector2 = Vector2(x[index], y[index])
		var gap: float = here.distance_to(to)
		if gap > 1.6:
			# Through the pipe like a train.
			prev_x[index] = to.x
			prev_y[index] = to.y
			gap = 0.0
		if gap > left:
			here += (to - here) / gap * left
			x[index] = here.x
			y[index] = here.y
			return true
		var from: Vector2 = _last[index]
		if from.distance_to(to) < 1.6:
			events.push(TdEvents.Kind.ROLL, from.x, from.y, to.x, to.y)
		_last[index] = to
		x[index] = to.x
		y[index] = to.y
		left -= gap
		_ways[index].remove_at(0)
	return true


func _strike(enemies: TdEnemies, index: int) -> void:
	enemies.stats.source = _row[index]
	var hit: Dictionary = _hit[index]
	for bug: int in TdAreas.near(
		enemies, Vector2(x[index], y[index]), PairCatalog.WHIP_WIDTH, false
	):
		if hit.get(bug, -1) == enemies.born_tick[bug]:
			continue
		hit[bug] = enemies.born_tick[bug]
		enemies.damage(bug, _damage[index])


func _drop(index: int) -> void:
	count -= 1
	x.remove_at(index)
	y.remove_at(index)
	prev_x.remove_at(index)
	prev_y.remove_at(index)
	_damage.remove_at(index)
	_row.remove_at(index)
	_last.remove_at(index)
	_ways.remove_at(index)
	_hit.remove_at(index)
