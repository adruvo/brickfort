class_name TdPots
extends RefCounted
## Lumps of clay a magnifier fired. One of them may close a cell for some seconds, when the bugs
## have another way. All others stand on the last way and burst when somebody bumps into them.

const DT: float = 1.0 / 30.0

var cells: PackedInt32Array = PackedInt32Array()
var row: PackedInt32Array = PackedInt32Array()
var damage: PackedFloat32Array = PackedFloat32Array()
var hold: PackedFloat32Array = PackedFloat32Array()
## Ticks until the pot that closes its cell falls apart, 0 for one that only stands there.
var ticks: PackedInt32Array = PackedInt32Array()
## Ticks until the next pot may close a cell.
var rest: int = 0
## The floor is not what it was: TdSim tells everybody and clears it.
var floor_moved: bool = false
## Heat of the lumps by cell, in seconds of light.
var heat: Dictionary[int, float] = {}

var _grid: TdGrid


func _init(grid: TdGrid) -> void:
	_grid = grid


func clear() -> void:
	cells.clear()
	row.clear()
	damage.clear()
	hold.clear()
	ticks.clear()
	heat.clear()
	rest = 0
	floor_moved = false
	_shut(-1)


func count_of(toy_row: int) -> int:
	return row.count(toy_row)


## Light on a lump for so many seconds. Returns the cell of a pot that is ready, -1 before.
func shine(enemies: TdEnemies, lumps: TdLumps, cell: int, seconds: float) -> int:
	var hot: float = heat.get(cell, 0.0) + seconds
	heat[cell] = hot
	if hot < PairCatalog.FIRE_SECONDS or lumps.row[cell] < 0:
		return -1
	heat.erase(cell)
	cells.append(cell)
	row.append(lumps.row[cell])
	damage.append(lumps.damage[cell])
	hold.append(lumps.hold[cell])
	lumps.take(cell)
	var closes: bool = rest <= 0 and not closed() and _can_close(enemies, cell)
	ticks.append(int(PairCatalog.POT_SECONDS / DT) if closes else 0)
	if closes:
		rest = int((PairCatalog.POT_SECONDS + PairCatalog.POT_REST) / DT)
		_shut(cell)
		floor_moved = true
	return cell


## Does one of them close a cell now?
func closed() -> bool:
	return _grid.shut >= 0


func _shut(cell: int) -> void:
	if _grid.shut != cell:
		_grid.shut = cell
		_grid.rebuild()


## A brick fell or the room moved: a pot on what is now the last way must not stand.
func ask_again(enemies: TdEnemies) -> void:
	if closed() and not _leaves_a_way(enemies, _grid.dist):
		var at: int = cells.find(_grid.shut)
		if at >= 0:
			ticks[at] = 1
		_shut(-1)


func step(enemies: TdEnemies, events: TdEvents) -> void:
	rest = maxi(rest - 1, 0)
	var index: int = 0
	while index < cells.size():
		var done: bool = false
		if ticks[index] > 0:
			ticks[index] -= 1
			done = ticks[index] == 0
		else:
			done = _is_bumped(enemies, cells[index])
		if done:
			_burst(enemies, events, index)
		else:
			index += 1


func _is_bumped(enemies: TdEnemies, cell: int) -> bool:
	var x: float = _grid.middle_x[cell]
	var y: float = _grid.middle_y[cell]
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or enemies.air[slot] != 0:
			continue
		if absf(enemies.x[slot] - x) + absf(enemies.y[slot] - y) <= PairCatalog.POT_STEP:
			return true
	return false


func _burst(enemies: TdEnemies, events: TdEvents, index: int) -> void:
	var cell: int = cells[index]
	var at: Vector2 = Vector2(_grid.middle_x[cell], _grid.middle_y[cell])
	var amount: float = damage[index] * PairCatalog.SHARDS_MULT
	var seconds: float = hold[index]
	enemies.stats.source = row[index]
	cells.remove_at(index)
	row.remove_at(index)
	damage.remove_at(index)
	hold.remove_at(index)
	ticks.remove_at(index)
	if _grid.shut == cell:
		_shut(-1)
		floor_moved = true
	enemies.damage_area(at.x, at.y, PairCatalog.SHARDS_FAR, amount, true, false)
	if seconds > 0.0:
		TdAreas.stun(enemies, at, PairCatalog.SHARDS_FAR, seconds, false)
	events.push(TdEvents.Kind.POT, 0.0, at.x, at.y, PairCatalog.SHARDS_FAR)


## A cell may be closed when nobody stands in it and everybody still has a way.
func _can_close(enemies: TdEnemies, cell: int) -> bool:
	if _grid.is_reserved(TdGrid.cell_of(cell)) or _grid.pipe[cell] >= 0:
		return false
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and enemies.air[slot] == 0 and enemies.target_cell[slot] >= 0:
			if TdGrid.index_of(Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))) == cell:
				return false
	return _leaves_a_way(enemies, _grid.field_with([TdGrid.cell_of(cell)]))


func _leaves_a_way(enemies: TdEnemies, field: PackedInt32Array) -> bool:
	for entry: int in _grid.open_entries:
		if field[TdGrid.index_of(_grid.entries[entry])] < 0:
			return false
	for stop: Vector2i in _grid.stops:
		if field[TdGrid.index_of(stop)] < 0:
			return false
	for slot: int in enemies.count:
		var target: int = enemies.target_cell[slot]
		if enemies.alive[slot] == 0 or target < 0 or enemies.leader[slot] >= 0:
			continue
		if field[target] < 0 and _all_around_shut(field, target):
			return false
	return true


## The next cell of a bug may be the pot itself: then it needs a way from the cell beside it.
static func _all_around_shut(field: PackedInt32Array, cell: int) -> bool:
	for way: Vector2i in TdGrid.NEIGHBOURS:
		var near: Vector2i = TdGrid.cell_of(cell) + way
		if TdGrid.in_bounds(near) and field[TdGrid.index_of(near)] >= 0:
			return false
	return true
