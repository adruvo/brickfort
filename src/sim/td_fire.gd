class_name TdFire
extends RefCounted
## Bugs a burning glass set on fire. They lose health until it goes out, and a bug that pops
## while it burns passes the fire on to the bugs around it.

const DT: float = 1.0 / 30.0
const EVERY: int = 15
const CAPACITY: int = 64

var count: int = 0
var slot: PackedInt32Array = PackedInt32Array()
var ticks: PackedInt32Array = PackedInt32Array()
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var _born: PackedInt32Array = PackedInt32Array()
var _row: PackedInt32Array = PackedInt32Array()
## Damage per EVERY ticks.
var _hurt: PackedFloat32Array = PackedFloat32Array()


func _init() -> void:
	slot.resize(CAPACITY)
	ticks.resize(CAPACITY)
	_born.resize(CAPACITY)
	_row.resize(CAPACITY)
	x.resize(CAPACITY)
	y.resize(CAPACITY)
	_hurt.resize(CAPACITY)


func clear() -> void:
	count = 0


## Sets a bug on fire, or feeds the fire it already has.
func light(enemies: TdEnemies, bug: int, hurt: float, row: int) -> void:
	if not enemies.is_alive(bug):
		return
	var at: int = -1
	for index: int in count:
		if slot[index] == bug and _born[index] == enemies.born_tick[bug]:
			at = index
			break
	if at < 0:
		if count >= CAPACITY:
			return
		at = count
		count += 1
		slot[at] = bug
		_born[at] = enemies.born_tick[bug]
		_hurt[at] = 0.0
	ticks[at] = int(ToyCatalog.BURN_SECONDS / DT)
	_hurt[at] = maxf(_hurt[at], hurt)
	_row[at] = row
	x[at] = enemies.x[bug]
	y[at] = enemies.y[bug]


func step(enemies: TdEnemies) -> void:
	var index: int = 0
	while index < count:
		var bug: int = slot[index]
		var burning: bool = enemies.is_alive(bug) and enemies.born_tick[bug] == _born[index]
		if burning:
			x[index] = enemies.x[bug]
			y[index] = enemies.y[bug]
			ticks[index] -= 1
			if ticks[index] % EVERY == 0:
				enemies.stats.source = _row[index]
				burning = not enemies.damage(bug, _hurt[index], true)
		if not burning:
			_spread(enemies, index)
		if not burning or ticks[index] <= 0:
			_drop(index)
		else:
			index += 1


func _spread(enemies: TdEnemies, index: int) -> void:
	var from: Vector2 = Vector2(x[index], y[index])
	var hurt: float = _hurt[index]
	var row: int = _row[index]
	for bug: int in enemies.count:
		if enemies.alive[bug] == 0:
			continue
		if from.distance_to(Vector2(enemies.x[bug], enemies.y[bug])) <= ToyCatalog.BURN_JUMP:
			light(enemies, bug, hurt, row)


func _drop(index: int) -> void:
	count -= 1
	slot[index] = slot[count]
	ticks[index] = ticks[count]
	_born[index] = _born[count]
	_row[index] = _row[count]
	x[index] = x[count]
	y[index] = y[count]
	_hurt[index] = _hurt[count]
