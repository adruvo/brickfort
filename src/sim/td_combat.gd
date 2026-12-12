class_name TdCombat
extends RefCounted
## Toys choosing targets and shooting, and the projectiles in the air.

enum Shot { PLANE, MARBLE }

const DT: float = 1.0 / 30.0
const RETRY_TICKS: int = 3
const STRIDE: int = 11
const F_X: int = 0
const F_Y: int = 1
const F_PREV_X: int = 2
const F_PREV_Y: int = 3
const F_FROM_X: int = 4
const F_FROM_Y: int = 5
const F_TO_X: int = 6
const F_TO_Y: int = 7
const F_PROGRESS: int = 8
const F_DAMAGE: int = 9
const F_RADIUS: int = 10

var towers: Array[TdTower] = []
var mods: RunMods = RunMods.new()

## Projectiles: shot_count in flight, STRIDE floats each in shot_data (see the F_ consts).
var shot_count: int = 0
var shot_kind: PackedInt32Array = PackedInt32Array()
var shot_data: PackedFloat32Array = PackedFloat32Array()
var shot_target: PackedInt32Array = PackedInt32Array()
var shot_target_born: PackedInt32Array = PackedInt32Array()

var _enemies: TdEnemies
var _events: TdEvents
var _rng: SimRng
var _by_cell: Dictionary[int, TdTower] = {}


func _init(enemies: TdEnemies, events: TdEvents, rng: SimRng) -> void:
	_enemies = enemies
	_events = events
	_rng = rng


func tower_at(cell: Vector2i) -> TdTower:
	return _by_cell.get(TdGrid.index_of(cell))


func add(tower: TdTower) -> void:
	towers.append(tower)
	_by_cell[TdGrid.index_of(tower.cell)] = tower


func remove(tower: TdTower) -> void:
	towers.erase(tower)
	_by_cell.erase(TdGrid.index_of(tower.cell))


func reach_of(tower: TdTower) -> float:
	return ToyCatalog.reach(tower.toy, tower.level) * mods.range_mult


func damage_of(tower: TdTower) -> float:
	var boost: float = ToyCatalog.BOOST_DAMAGE if tower.boosted else 1.0
	return ToyCatalog.damage(tower.toy, tower.level) * mods.damage_mult * boost


func cooldown_ticks(tower: TdTower) -> int:
	var seconds: float = ToyCatalog.cooldown(tower.toy, tower.level) / mods.rate_mult
	return maxi(roundi(seconds / DT), 1)


func clear_shots() -> void:
	shot_count = 0


func step() -> void:
	for index: int in towers.size():
		var tower: TdTower = towers[index]
		tower.cooldown -= 1
		if tower.cooldown > 0:
			continue
		if _fire(index, tower):
			tower.cooldown = cooldown_ticks(tower)
			tower.shots += 1
		else:
			tower.cooldown = RETRY_TICKS
	_step_shots()


func _fire(index: int, tower: TdTower) -> bool:
	var from: Vector2 = tower.center()
	var reach: float = reach_of(tower)
	var prefer: int = 0
	if tower.toy == ToyCatalog.Toy.WATER:
		prefer = 1
	elif tower.toy == ToyCatalog.Toy.PLANE:
		prefer = 2
	var flying: bool = ToyCatalog.hits_flying(tower.toy)
	var target: int = _enemies.first_in_range(from.x, from.y, reach, true, flying, prefer)
	if target < 0:
		return false
	var at: Vector2 = Vector2(_enemies.x[target], _enemies.y[target])
	var amount: float = damage_of(tower)
	var crit: bool = mods.crit_chance > 0.0 and _rng.chance(mods.crit_chance)
	if crit:
		amount *= 2.0
	tower.aim = at
	_events.push(TdEvents.Kind.FIRE, float(index), at.x, at.y, 1.0 if crit else 0.0)
	match tower.toy:
		ToyCatalog.Toy.SOLDIER:
			_enemies.damage(target, amount)
		ToyCatalog.Toy.ROBOT:
			var end: Vector2 = from + (at - from).normalized() * reach
			if at.distance_squared_to(from) < 0.0001:
				end = at
			_enemies.damage_line(from, end, ToyCatalog.BEAM_WIDTH, amount)
		ToyCatalog.Toy.WATER:
			var keep: float = 1.0 - ToyCatalog.special(tower.toy, tower.level)
			var seconds: float = ToyCatalog.SLOW_SECONDS * mods.slow_time_mult
			_enemies.slow(target, keep, int(seconds / DT))
			_enemies.damage(target, amount)
		ToyCatalog.Toy.PLANE:
			_launch(Shot.PLANE, from, at, amount, ToyCatalog.PLANE_SPLASH, target)
		ToyCatalog.Toy.MARBLE:
			var lead: Vector2 = Vector2(
				_enemies.x[target] - _enemies.prev_x[target],
				_enemies.y[target] - _enemies.prev_y[target]
			)
			var land: Vector2 = at + lead * (ToyCatalog.MARBLE_FLIGHT / DT) * 0.8
			var radius: float = ToyCatalog.special(tower.toy, tower.level) * mods.splash_mult
			_launch(Shot.MARBLE, from, land, amount, radius, -1)
	return true


func _launch(
	kind: int, from: Vector2, to: Vector2, amount: float, radius: float, target: int
) -> void:
	var slot: int = shot_count
	shot_count += 1
	if shot_kind.size() < shot_count:
		shot_kind.append(0)
		shot_target.append(-1)
		shot_target_born.append(0)
		shot_data.resize(shot_count * STRIDE)
	var at: int = slot * STRIDE
	shot_kind[slot] = kind
	shot_data[at + F_X] = from.x
	shot_data[at + F_Y] = from.y
	shot_data[at + F_PREV_X] = from.x
	shot_data[at + F_PREV_Y] = from.y
	shot_data[at + F_FROM_X] = from.x
	shot_data[at + F_FROM_Y] = from.y
	shot_data[at + F_TO_X] = to.x
	shot_data[at + F_TO_Y] = to.y
	shot_data[at + F_PROGRESS] = 0.0
	shot_data[at + F_DAMAGE] = amount
	shot_data[at + F_RADIUS] = radius
	shot_target[slot] = target
	shot_target_born[slot] = _enemies.born_tick[target] if target >= 0 else 0


func _step_shots() -> void:
	var slot: int = 0
	var marble_step: float = DT / ToyCatalog.MARBLE_FLIGHT
	while slot < shot_count:
		var at: int = slot * STRIDE
		shot_data[at + F_PREV_X] = shot_data[at + F_X]
		shot_data[at + F_PREV_Y] = shot_data[at + F_Y]
		var landed: bool = false
		if shot_kind[slot] == Shot.MARBLE:
			var t: float = minf(shot_data[at + F_PROGRESS] + marble_step, 1.0)
			shot_data[at + F_PROGRESS] = t
			shot_data[at + F_X] = lerpf(shot_data[at + F_FROM_X], shot_data[at + F_TO_X], t)
			shot_data[at + F_Y] = lerpf(shot_data[at + F_FROM_Y], shot_data[at + F_TO_Y], t)
			landed = t >= 1.0
		else:
			landed = _step_plane(slot, at)
		if landed:
			_land(slot, at)
			_drop_shot(slot)
		else:
			slot += 1


## Planes home in on their target while it lives, then finish on its last position.
func _step_plane(slot: int, at: int) -> bool:
	var target: int = shot_target[slot]
	if _enemies.is_alive(target) and _enemies.born_tick[target] == shot_target_born[slot]:
		shot_data[at + F_TO_X] = _enemies.x[target]
		shot_data[at + F_TO_Y] = _enemies.y[target]
	var dx: float = shot_data[at + F_TO_X] - shot_data[at + F_X]
	var dy: float = shot_data[at + F_TO_Y] - shot_data[at + F_Y]
	var gap: float = sqrt(dx * dx + dy * dy)
	var move: float = ToyCatalog.PLANE_SPEED * DT
	if gap <= move:
		shot_data[at + F_X] = shot_data[at + F_TO_X]
		shot_data[at + F_Y] = shot_data[at + F_TO_Y]
		return true
	shot_data[at + F_X] += dx / gap * move
	shot_data[at + F_Y] += dy / gap * move
	return false


func _land(slot: int, at: int) -> void:
	var kind: int = shot_kind[slot]
	var flying: bool = kind == Shot.PLANE
	var x: float = shot_data[at + F_X]
	var y: float = shot_data[at + F_Y]
	var radius: float = shot_data[at + F_RADIUS]
	_enemies.damage_area(x, y, radius, shot_data[at + F_DAMAGE], true, flying)
	_events.push(TdEvents.Kind.IMPACT, float(kind), x, y, radius)


func _drop_shot(slot: int) -> void:
	var last: int = shot_count - 1
	if slot != last:
		shot_kind[slot] = shot_kind[last]
		shot_target[slot] = shot_target[last]
		shot_target_born[slot] = shot_target_born[last]
		for field: int in STRIDE:
			shot_data[slot * STRIDE + field] = shot_data[last * STRIDE + field]
	shot_count = last
