class_name TdPuddles
extends RefCounted
## Jam on the floor: round spots that slow the bugs walking through and maybe hurt them.
## Parallel packed arrays; the oldest spot makes room when the floor is full.

const CAPACITY: int = 24
const SLOW_EVERY: int = 5
const HURT_EVERY: int = 15
const DT: float = 1.0 / 30.0

var count: int = 0
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var radius: PackedFloat32Array = PackedFloat32Array()
var ticks: PackedInt32Array = PackedInt32Array()
var total: PackedInt32Array = PackedInt32Array()
## Damage per HURT_EVERY ticks.
var hurt: PackedFloat32Array = PackedFloat32Array()
var source: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	x.resize(CAPACITY)
	y.resize(CAPACITY)
	radius.resize(CAPACITY)
	hurt.resize(CAPACITY)
	ticks.resize(CAPACITY)
	total.resize(CAPACITY)
	source.resize(CAPACITY)


func add(at_x: float, at_y: float, size: float, seconds: float, damage: float, row: int) -> void:
	var slot: int = count
	if count >= CAPACITY:
		slot = 0
		for index: int in count:
			if ticks[index] < ticks[slot]:
				slot = index
	else:
		count += 1
	x[slot] = at_x
	y[slot] = at_y
	radius[slot] = size
	ticks[slot] = int(seconds / DT)
	total[slot] = ticks[slot]
	hurt[slot] = damage
	source[slot] = row


func clear() -> void:
	count = 0


func step(enemies: TdEnemies) -> void:
	var slot: int = 0
	while slot < count:
		ticks[slot] -= 1
		if ticks[slot] <= 0:
			_drop(slot)
			continue
		enemies.stats.source = source[slot]
		if ticks[slot] % SLOW_EVERY == 0:
			var at: Vector2 = Vector2(x[slot], y[slot])
			TdAreas.slow(enemies, at, radius[slot], ToyCatalog.JAM_KEEP_SPEED, SLOW_EVERY + 3)
		if hurt[slot] > 0.0 and ticks[slot] % HURT_EVERY == 0:
			enemies.damage_area(x[slot], y[slot], radius[slot], hurt[slot], true, false)
		slot += 1


func _drop(slot: int) -> void:
	count -= 1
	x[slot] = x[count]
	y[slot] = y[count]
	radius[slot] = radius[count]
	ticks[slot] = ticks[count]
	total[slot] = total[count]
	hurt[slot] = hurt[count]
	source[slot] = source[count]
