class_name TdEnemies
extends RefCounted
## All enemies of a run as parallel packed arrays (no object per enemy). Positions are
## in cells; the center of cell (x, y) is (x + 0.5, y + 0.5).

const DT: float = 1.0 / 30.0

var count: int = 0
var alive_count: int = 0
var tick: int = 0
var hp_mult: float = 1.0
var speed_mult: float = 1.0
var kills: int = 0
## Coins and lost lives since the sim last collected them.
var pending_bounty: int = 0
var pending_lives: int = 0

var kind: PackedInt32Array = PackedInt32Array()
var alive: PackedByteArray = PackedByteArray()
var hp: PackedFloat32Array = PackedFloat32Array()
var max_hp: PackedFloat32Array = PackedFloat32Array()
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var prev_x: PackedFloat32Array = PackedFloat32Array()
var prev_y: PackedFloat32Array = PackedFloat32Array()
## Cell the enemy walks to, -1 for flyers.
var target_cell: PackedInt32Array = PackedInt32Array()
## Distance left to the toy box in cells: the smallest is the "first" enemy.
var progress: PackedFloat32Array = PackedFloat32Array()
var slow_ticks: PackedInt32Array = PackedInt32Array()
var slow_factor: PackedFloat32Array = PackedFloat32Array()
var hit_tick: PackedInt32Array = PackedInt32Array()
var born_tick: PackedInt32Array = PackedInt32Array()
var brood_ticks: PackedInt32Array = PackedInt32Array()

var _grid: TdGrid
var _events: TdEvents
var _free: PackedInt32Array = PackedInt32Array()


func _init(grid: TdGrid, events: TdEvents) -> void:
	_grid = grid
	_events = events


func clear() -> void:
	count = 0
	alive_count = 0
	_free.clear()
	kind.clear()
	target_cell.clear()
	slow_ticks.clear()
	hit_tick.clear()
	born_tick.clear()
	brood_ticks.clear()
	alive.clear()
	hp.clear()
	max_hp.clear()
	x.clear()
	y.clear()
	prev_x.clear()
	prev_y.clear()
	progress.clear()
	slow_factor.clear()


## Spawns just outside the rug at an entry. Returns the slot.
func spawn_at_entry(enemy_kind: int, entry: int) -> int:
	var cell: Vector2i = TdGrid.ENTRIES[entry]
	var outside: Vector2i = TdGrid.ENTRY_OUTSIDE[entry]
	var start_x: float = float(cell.x) + 0.5 + float(outside.x)
	var start_y: float = float(cell.y) + 0.5 + float(outside.y)
	var target: int = -1 if EnemyCatalog.FLYING[enemy_kind] else TdGrid.index_of(cell)
	return spawn(enemy_kind, start_x, start_y, target)


func spawn(enemy_kind: int, at_x: float, at_y: float, target: int) -> int:
	var slot: int = _take_slot()
	kind[slot] = enemy_kind
	alive[slot] = 1
	max_hp[slot] = EnemyCatalog.HP[enemy_kind] * hp_mult
	hp[slot] = max_hp[slot]
	x[slot] = at_x
	y[slot] = at_y
	prev_x[slot] = at_x
	prev_y[slot] = at_y
	target_cell[slot] = target
	slow_ticks[slot] = 0
	slow_factor[slot] = 1.0
	hit_tick[slot] = -1000
	born_tick[slot] = tick
	brood_ticks[slot] = int(EnemyCatalog.QUEEN_BROOD_SECONDS / DT)
	progress[slot] = _progress_of(slot)
	alive_count += 1
	return slot


## Moves every enemy by one tick. Lost lives land in pending_lives.
func step() -> void:
	tick += 1
	var goal: int = TdGrid.index_of(TdGrid.GOAL)
	var goal_x: float = float(TdGrid.GOAL.x) + 0.5
	var goal_y: float = float(TdGrid.GOAL.y) + 0.5
	for slot: int in count:
		if alive[slot] == 0:
			continue
		prev_x[slot] = x[slot]
		prev_y[slot] = y[slot]
		var enemy_kind: int = kind[slot]
		var speed: float = EnemyCatalog.SPEED[enemy_kind] * speed_mult
		if slow_ticks[slot] > 0:
			slow_ticks[slot] -= 1
			speed *= slow_factor[slot]
		var target: int = target_cell[slot]
		if target < 0:
			_fly(slot, speed * DT, goal_x, goal_y)
			continue
		var cell_x: int = clampi(floori(x[slot]), 0, TdGrid.WIDTH - 1)
		var cell_y: int = clampi(floori(y[slot]), 0, TdGrid.HEIGHT - 1)
		if _grid.slow_zone[cell_y * TdGrid.WIDTH + cell_x] != 0:
			speed *= TdGrid.SLOW_ZONE_FACTOR
		_walk(slot, speed * DT, goal)
		if alive[slot] != 0 and enemy_kind == EnemyCatalog.Kind.QUEEN:
			_brood(slot)


## Returns true when the hit killed the enemy. pierce ignores armor.
func damage(slot: int, amount: float, pierce: bool = false) -> bool:
	if slot < 0 or slot >= count or alive[slot] == 0:
		return false
	var dealt: float = amount
	if not pierce:
		var armor: float = EnemyCatalog.ARMOR[kind[slot]]
		dealt = maxf(amount - armor, amount * EnemyCatalog.MIN_ARMOR_DAMAGE)
	hp[slot] -= dealt
	hit_tick[slot] = tick
	if hp[slot] > 0.0:
		return false
	_die(slot)
	return true


## factor is the share of speed kept. A stronger slow replaces a weaker one.
func slow(slot: int, factor: float, ticks: int) -> void:
	if slot < 0 or slot >= count or alive[slot] == 0:
		return
	if slow_ticks[slot] <= 0 or factor <= slow_factor[slot]:
		slow_factor[slot] = factor
	slow_ticks[slot] = maxi(slow_ticks[slot], ticks)


## The enemy inside the range that is closest to the toy box, -1 when none.
## prefer: 0 nothing, 1 enemies that are not slowed, 2 flyers.
func first_in_range(
	from_x: float, from_y: float, reach: float, ground: bool, flying: bool, prefer: int = 0
) -> int:
	var best: int = -1
	var best_score: float = 1.0e9
	var reach_sq: float = reach * reach
	for slot: int in count:
		if alive[slot] == 0:
			continue
		var dx: float = x[slot] - from_x
		var dy: float = y[slot] - from_y
		if dx * dx + dy * dy > reach_sq:
			continue
		var flies: bool = target_cell[slot] < 0
		if (flies and not flying) or (not flies and not ground):
			continue
		var score: float = progress[slot]
		if prefer == 1 and slow_ticks[slot] <= 0:
			score -= 1000.0
		elif prefer == 2 and flies:
			score -= 1000.0
		if score < best_score:
			best_score = score
			best = slot
	return best


## Damages everything within radius. Returns how many enemies were hit.
func damage_area(
	at_x: float, at_y: float, radius: float, amount: float, ground: bool, flying: bool
) -> int:
	var hits: int = 0
	var radius_sq: float = radius * radius
	var limit: int = count
	for slot: int in limit:
		if alive[slot] == 0:
			continue
		var dx: float = x[slot] - at_x
		var dy: float = y[slot] - at_y
		if dx * dx + dy * dy > radius_sq:
			continue
		var flies: bool = target_cell[slot] < 0
		if (flies and not flying) or (not flies and not ground):
			continue
		damage(slot, amount)
		hits += 1
	return hits


## Damages everything within width of the segment, ignoring armor. Returns the hits.
func damage_line(from: Vector2, to: Vector2, width: float, amount: float) -> int:
	var hits: int = 0
	var along: Vector2 = to - from
	var length_sq: float = maxf(along.length_squared(), 0.0001)
	var width_sq: float = width * width
	var limit: int = count
	for slot: int in limit:
		if alive[slot] == 0:
			continue
		var point: Vector2 = Vector2(x[slot], y[slot])
		var t: float = clampf((point - from).dot(along) / length_sq, 0.0, 1.0)
		if (from + along * t).distance_squared_to(point) > width_sq:
			continue
		damage(slot, amount, true)
		hits += 1
	return hits


func is_alive(slot: int) -> bool:
	return slot >= 0 and slot < count and alive[slot] != 0


func _take_slot() -> int:
	if not _free.is_empty():
		var reused: int = _free[_free.size() - 1]
		_free.remove_at(_free.size() - 1)
		return reused
	count += 1
	kind.append(0)
	alive.append(0)
	hp.append(0.0)
	max_hp.append(0.0)
	x.append(0.0)
	y.append(0.0)
	prev_x.append(0.0)
	prev_y.append(0.0)
	target_cell.append(-1)
	progress.append(0.0)
	slow_ticks.append(0)
	slow_factor.append(1.0)
	hit_tick.append(0)
	born_tick.append(0)
	brood_ticks.append(0)
	return count - 1


func _walk(slot: int, distance: float, goal: int) -> void:
	var left: float = distance
	var target: int = target_cell[slot]
	for guard: int in 4:
		var target_x: float = float(target % TdGrid.WIDTH) + 0.5
		@warning_ignore("integer_division")
		var target_y: float = float(target / TdGrid.WIDTH) + 0.5
		var dx: float = target_x - x[slot]
		var dy: float = target_y - y[slot]
		var gap: float = sqrt(dx * dx + dy * dy)
		if gap > left:
			x[slot] += dx / gap * left
			y[slot] += dy / gap * left
			break
		x[slot] = target_x
		y[slot] = target_y
		left -= gap
		if target == goal:
			_leak(slot)
			return
		var next: int = _grid.next_cell(target)
		if next < 0:
			break
		target = next
	target_cell[slot] = target
	progress[slot] = _progress_of(slot)


func _fly(slot: int, distance: float, goal_x: float, goal_y: float) -> void:
	var dx: float = goal_x - x[slot]
	var dy: float = goal_y - y[slot]
	var gap: float = sqrt(dx * dx + dy * dy)
	if gap <= distance:
		x[slot] = goal_x
		y[slot] = goal_y
		_leak(slot)
		return
	x[slot] += dx / gap * distance
	y[slot] += dy / gap * distance
	progress[slot] = gap - distance


func _progress_of(slot: int) -> float:
	var target: int = target_cell[slot]
	if target < 0:
		var goal: Vector2 = Vector2(TdGrid.GOAL) + Vector2(0.5, 0.5)
		return goal.distance_to(Vector2(x[slot], y[slot]))
	var target_x: float = float(target % TdGrid.WIDTH) + 0.5
	@warning_ignore("integer_division")
	var target_y: float = float(target / TdGrid.WIDTH) + 0.5
	var gap: float = absf(target_x - x[slot]) + absf(target_y - y[slot])
	return float(maxi(_grid.dist[target], 0)) + gap


func _brood(slot: int) -> void:
	brood_ticks[slot] -= 1
	if brood_ticks[slot] > 0:
		return
	brood_ticks[slot] = int(EnemyCatalog.QUEEN_BROOD_SECONDS / DT)
	for index: int in EnemyCatalog.QUEEN_BROOD_SIZE:
		var side: float = 0.22 if index % 2 == 0 else -0.22
		spawn(EnemyCatalog.Kind.ANT, x[slot] + side, y[slot] - side, target_cell[slot])


func _remove(slot: int) -> void:
	alive[slot] = 0
	alive_count -= 1
	_free.append(slot)


func _leak(slot: int) -> void:
	var lives: int = EnemyCatalog.LIVES[kind[slot]]
	pending_lives += lives
	_events.push(TdEvents.Kind.LEAKED, float(kind[slot]), x[slot], y[slot], float(lives))
	_remove(slot)


func _die(slot: int) -> void:
	var enemy_kind: int = kind[slot]
	var bounty: int = EnemyCatalog.BOUNTY[enemy_kind]
	pending_bounty += bounty
	kills += 1
	_events.push(TdEvents.Kind.DIED, float(enemy_kind), x[slot], y[slot], float(bounty))
	var at_x: float = x[slot]
	var at_y: float = y[slot]
	var target: int = target_cell[slot]
	_remove(slot)
	if enemy_kind == EnemyCatalog.Kind.BUNNY:
		for index: int in EnemyCatalog.SPLIT_COUNT:
			var side: float = 0.18 if index % 2 == 0 else -0.18
			spawn(EnemyCatalog.Kind.DUSTLING, at_x + side, at_y + side * 0.5, target)
