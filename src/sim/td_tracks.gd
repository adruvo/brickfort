class_name TdTracks
extends RefCounted
## The ways the bugs of this wave walk, and the toy trains that ride them upstream. A train
## rams every bug on the ground once, then it is gone.

const DT: float = 1.0 / 30.0

## Cells from the hole to the toy box, one list per hole that is used in this wave.
var paths: Array[PackedInt32Array] = []
## Trains on the way.
var count: int = 0
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var prev_x: PackedFloat32Array = PackedFloat32Array()
var prev_y: PackedFloat32Array = PackedFloat32Array()
var branch: PackedByteArray = PackedByteArray()
var damage: PackedFloat32Array = PackedFloat32Array()
var row: PackedInt32Array = PackedInt32Array()
## The first list that still counts: trains under way keep theirs when the toy box rolls on.
var _current: int = 0
var _push: PackedFloat32Array = PackedFloat32Array()
var _path: PackedInt32Array = PackedInt32Array()
## Where on its path a train is heading to (counted from the hole) and how far it may go.
var _next: PackedInt32Array = PackedInt32Array()
var _stop: PackedInt32Array = PackedInt32Array()
var _number: PackedInt32Array = PackedInt32Array()
var _numbers: int = 0
var _pairs: TdPairs
## Key: number of the train times 4096 plus the slot of a bug it already hit.
var _hit: Dictionary[int, int] = {}


func _init(pairs: TdPairs) -> void:
	_pairs = pairs


## ahead: somebody in this wave walks to the next stop of the toy box.
func start_wave(grid: TdGrid, entries: Array[int], ahead: bool = false) -> void:
	clear()
	paths.clear()
	reroute(grid, entries, ahead)


## The ways after the toy box rolled on in the middle of a wave.
func reroute(grid: TdGrid, entries: Array[int], ahead: bool = false) -> void:
	_current = paths.size()
	for entry: int in entries:
		paths.append(grid.path_cells(entry))
		if ahead and not grid.stops.is_empty():
			paths.append(grid.path_cells(entry, grid.ahead_dist))


func clear() -> void:
	count = 0
	_hit.clear()


## The cell of the ways within reach that lies closest to the toy box and has no lump, -1
## for none.
func free_cell(from: Vector2, reach: float, lumps: TdLumps) -> int:
	var best: int = -1
	var best_gap: float = reach * reach
	for index: int in range(_current, paths.size()):
		var path: PackedInt32Array = paths[index]
		for step: int in range(1, path.size() - 1):
			var cell: int = path[step]
			if lumps.row[cell] >= 0 or _pairs.pots.cells.has(cell):
				continue
			var gap: float = from.distance_squared_to(_center(cell))
			if gap <= best_gap:
				best_gap = gap
				best = cell
	return best


## The cells a marble rolls along that landed here, to the side with more bugs. Empty away from the
## ways.
func alley(enemies: TdEnemies, from: Vector2, cells: int) -> PackedInt32Array:
	var best: PackedInt32Array = PackedInt32Array()
	var most: int = 0
	for index: int in range(_current, paths.size()):
		var path: PackedInt32Array = paths[index]
		var at: int = -1
		var closest: float = 1.5
		for step: int in path.size():
			var gap: float = from.distance_squared_to(_center(path[step]))
			if gap < closest:
				closest = gap
				at = step
		if at < 0:
			continue
		var up: int = _bugs_on(enemies, path, maxi(at - cells, 0), at)
		var down: int = _bugs_on(enemies, path, at, mini(at + cells, path.size() - 1))
		if maxi(up, down) <= most:
			continue
		most = maxi(up, down)
		best = path.slice(maxi(at - cells, 0), at + 1)
		best.reverse()
		if down > up:
			best = path.slice(at, at + cells + 1)
	return best


## The number a train keeps for its whole ride.
func number_of(slot: int) -> int:
	return _number[slot]


## Sends a train from the spot of the way closest to the toy towards the hole. Returns the
## cell it starts on, -1 when no way is near or nobody is on it.
func send(enemies: TdEnemies, tower: TdTower, reach: float, amount: float) -> int:
	var from: Vector2 = tower.center()
	var cells: int = ToyCatalog.extra(tower.toy, tower.variant())
	var best_path: int = -1
	var best_step: int = 0
	var best_bugs: int = 0
	for index: int in range(_current, paths.size()):
		var path: PackedInt32Array = paths[index]
		var start: int = -1
		var closest: float = reach * reach
		for step: int in path.size():
			var gap: float = from.distance_squared_to(_center(path[step]))
			if gap <= closest:
				closest = gap
				start = step
		if start < 1:
			continue
		var bugs: int = _bugs_on(enemies, path, maxi(start - cells, 0), start)
		if bugs > best_bugs:
			best_bugs = bugs
			best_path = index
			best_step = start
	if best_path < 0:
		return -1
	_add(tower, best_path, best_step, maxi(best_step - cells, 0), amount)
	return paths[best_path][best_step]


func step(enemies: TdEnemies, events: TdEvents) -> void:
	var slot: int = 0
	while slot < count:
		prev_x[slot] = x[slot]
		prev_y[slot] = y[slot]
		if not _drive(slot):
			_drop(slot)
			continue
		_ram(enemies, events, slot)
		slot += 1


func _bugs_on(enemies: TdEnemies, path: PackedInt32Array, from: int, to: int) -> int:
	var stretch: Dictionary[int, bool] = {}
	for step: int in range(from, to + 1):
		stretch[path[step]] = true
	var bugs: int = 0
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and stretch.has(enemies.target_cell[slot]):
			bugs += 1
	return bugs


func _add(tower: TdTower, path: int, start: int, stop: int, amount: float) -> void:
	var slot: int = count
	count += 1
	if x.size() < count:
		x.resize(count)
		y.resize(count)
		prev_x.resize(count)
		prev_y.resize(count)
		damage.resize(count)
		_push.resize(count)
		row.resize(count)
		_path.resize(count)
		_next.resize(count)
		_stop.resize(count)
		_number.resize(count)
		branch.resize(count)
	var at: Vector2 = _center(paths[path][start])
	x[slot] = at.x
	y[slot] = at.y
	prev_x[slot] = at.x
	prev_y[slot] = at.y
	damage[slot] = amount
	row[slot] = tower.row
	branch[slot] = tower.branch if tower.level > 0 else 0
	_push[slot] = ToyCatalog.special(tower.toy, tower.variant())
	_path[slot] = path
	_next[slot] = start
	_stop[slot] = stop
	_numbers += 1
	_number[slot] = _numbers


## Moves a train along its way. Returns false at the end of the trip.
func _drive(slot: int) -> bool:
	var left: float = ToyCatalog.TRAIN_SPEED * DT
	var path: PackedInt32Array = paths[_path[slot]]
	while left > 0.0:
		var to: Vector2 = _center(path[_next[slot]])
		var gap: float = Vector2(x[slot], y[slot]).distance_to(to)
		if gap > left:
			var way: Vector2 = (to - Vector2(x[slot], y[slot])) / gap * left
			if gap > 1.5:
				# The other end of a pipe: trains ride through it, too.
				x[slot] = to.x
				y[slot] = to.y
				prev_x[slot] = to.x
				prev_y[slot] = to.y
				return true
			x[slot] += way.x
			y[slot] += way.y
			return true
		x[slot] = to.x
		y[slot] = to.y
		left -= gap
		if _next[slot] <= _stop[slot]:
			return false
		_next[slot] -= 1
	return true


func _ram(enemies: TdEnemies, events: TdEvents, slot: int) -> void:
	var reach: float = ToyCatalog.TRAIN_WIDTH * ToyCatalog.TRAIN_WIDTH
	enemies.stats.source = row[slot]
	var alive: PackedByteArray = enemies.alive
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var here_x: float = x[slot]
	var here_y: float = y[slot]
	var limit: int = enemies.count
	for bug: int in limit:
		if alive[bug] == 0 or enemies.air[bug] != 0:
			continue
		var dx: float = at_x[bug] - here_x
		var dy: float = at_y[bug] - here_y
		if dx * dx + dy * dy > reach:
			continue
		var key: int = _number[slot] * 4096 + bug
		if _hit.get(key, -1) == enemies.born_tick[bug]:
			continue
		_hit[key] = enemies.born_tick[bug]
		events.push(TdEvents.Kind.RAM, 0.0, enemies.x[bug], enemies.y[bug])
		_pairs.ram(enemies, _number[slot], bug)
		if not enemies.damage(bug, damage[slot]):
			enemies.push_back(bug, _push[slot])


func _drop(slot: int) -> void:
	count -= 1
	x[slot] = x[count]
	y[slot] = y[count]
	prev_x[slot] = prev_x[count]
	prev_y[slot] = prev_y[count]
	damage[slot] = damage[count]
	_push[slot] = _push[count]
	row[slot] = row[count]
	_path[slot] = _path[count]
	_next[slot] = _next[count]
	_stop[slot] = _stop[count]
	_number[slot] = _number[count]
	branch[slot] = branch[count]


static func _center(cell: int) -> Vector2:
	return Vector2(TdGrid.cell_of(cell)) + Vector2(0.5, 0.5)
