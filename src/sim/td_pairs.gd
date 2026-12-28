class_name TdPairs
extends RefCounted
## What two toys do together (PairCatalog, docs/together.md). Every pair is asked by distance in the
## moment it matters, never remembered between two toys: a toy may leave with its brick at any time.

const DT: float = 1.0 / 30.0
## The painted track looks for feet this often, in ticks.
const TRACK_EVERY: int = 6

## How often each pair happened in this run, for the shelf and the bots.
var counts: PackedInt32Array = PackedInt32Array()
var pots: TdPots
var rolls: TdRolls = TdRolls.new()
## Painted rails: the tick they dry at, by cell, and the paint on them.
var track_until: PackedInt32Array = PackedInt32Array()
var track_branch: PackedByteArray = PackedByteArray()

var _grid: TdGrid
var _events: TdEvents
## The tick a bug dries at and the bug it was, by slot.
var _wet: PackedInt32Array = PackedInt32Array()
var _wet_born: PackedInt32Array = PackedInt32Array()
var _track_more: PackedFloat32Array = PackedFloat32Array()
var _track_pay: PackedByteArray = PackedByteArray()
var _tracks_left: int = 0
## Paint a train carries by its number: x share, y eats armor, z coins, w branch.
var _dye: Dictionary[int, Vector4] = {}
## Bugs a surprise box threw: slot, tick of birth, cells it still had to fly, number of the throw.
var _thrown: Array[Vector4] = []
var _throws: int = 0
## Bugs taken by a frog in a throw: throw * 1024 + row of the frog.
var _caught: Dictionary[int, int] = {}
## The tick a top may whip again, by its row.
var _whip_at: Dictionary[int, int] = {}


func _init(grid: TdGrid, events: TdEvents) -> void:
	_grid = grid
	_events = events
	pots = TdPots.new(grid)
	counts.resize(PairCatalog.COUNT)
	track_until.resize(TdGrid.SIZE)
	track_branch.resize(TdGrid.SIZE)
	_track_more.resize(TdGrid.SIZE)
	_track_pay.resize(TdGrid.SIZE)


func clear() -> void:
	_wet.fill(0)
	track_until.fill(0)
	_tracks_left = 0
	_dye.clear()
	_thrown.clear()
	_caught.clear()
	_whip_at.clear()
	rolls.clear()
	pots.clear()


func step(combat: TdCombat, enemies: TdEnemies) -> void:
	_lay_tracks(combat.tracks, enemies)
	if _tracks_left > 0:
		_tracks_left -= 1
		if enemies.tick % TRACK_EVERY == 0:
			_paint_feet(enemies)
	rolls.step(enemies, _events)
	if not _thrown.is_empty():
		_catch(combat, enemies)
	if not pots.cells.is_empty() or pots.rest > 0:
		pots.step(enemies, _events)


## Is any part of a painted track still wet?
func has_tracks() -> bool:
	return _tracks_left > 0


## A pair happened here.
func _happens(pair: int, x: float, y: float, strength: float = 0.0) -> void:
	counts[pair] += 1
	_events.push(TdEvents.Kind.PAIR, float(pair), x, y, strength)


# Water pistol and robot


func soak(enemies: TdEnemies, slot: int) -> void:
	if not enemies.is_alive(slot):
		return
	if _wet.size() < enemies.count:
		_wet.resize(enemies.count)
		_wet_born.resize(enemies.count)
	_wet[slot] = enemies.tick + int(PairCatalog.WET_SECONDS / DT)
	_wet_born[slot] = enemies.born_tick[slot]


## Everybody who walks through the water of the cellar gets wet.
func soak_walkers(enemies: TdEnemies, grid: TdGrid) -> void:
	for slot: int in enemies.count:
		var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
		if enemies.air[slot] == 0 and TdGrid.in_bounds(cell) and TdMoves.is_wet(grid, cell):
			soak(enemies, slot)


func is_soaked(enemies: TdEnemies, slot: int) -> bool:
	return (
		slot < _wet.size()
		and _wet[slot] > enemies.tick
		and _wet_born[slot] == enemies.born_tick[slot]
	)


## The wet bug in a beam that is farthest from the robot, -1 for none. Ask before the beam hurts.
func wet_in_beam(enemies: TdEnemies, from: Vector2, to: Vector2) -> int:
	var best: int = -1
	var most: float = -1.0
	var width: float = ToyCatalog.BEAM_WIDTH
	for slot: int in _wet.size():
		if slot >= enemies.count or enemies.alive[slot] == 0 or not is_soaked(enemies, slot):
			continue
		var point: Vector2 = Vector2(enemies.x[slot], enemies.y[slot])
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(point, from, to)
		if near.distance_squared_to(point) > width * width:
			continue
		var gap: float = from.distance_squared_to(point)
		if gap > most:
			most = gap
			best = slot
	return best


## The spark runs from a wet bug that stood here to the wet bugs near it, one after the other.
func spark(enemies: TdEnemies, first: int, at: Vector2, amount: float) -> void:
	var struck: PackedInt32Array = PackedInt32Array([first])
	var here: Vector2 = at
	var left: float = amount
	for jump: int in PairCatalog.SPARK_JUMPS:
		var next: int = -1
		var closest: float = PairCatalog.SPARK_FAR * PairCatalog.SPARK_FAR
		for slot: int in mini(_wet.size(), enemies.count):
			if enemies.alive[slot] == 0 or not is_soaked(enemies, slot) or struck.has(slot):
				continue
			var gap: float = here.distance_squared_to(Vector2(enemies.x[slot], enemies.y[slot]))
			if gap <= closest:
				closest = gap
				next = slot
		if next < 0:
			break
		var there: Vector2 = Vector2(enemies.x[next], enemies.y[next])
		_events.push(TdEvents.Kind.SPARK, here.x, here.y, there.x, there.y)
		struck.append(next)
		left *= PairCatalog.SPARK_KEEP
		enemies.damage(next, left, true)
		here = there
	if struck.size() > 2:
		_happens(PairCatalog.Pair.SPARK, here.x, here.y, float(struck.size() - 1))


# Paint pot and train


## A train is about to ram a bug: paint goes from one to the other.
func ram(enemies: TdEnemies, train: int, bug: int) -> void:
	if _dye.has(train):
		var dye: Vector4 = _dye[train]
		enemies.paint.cover(enemies, bug, dye.x, ToyCatalog.PAINT_SECONDS, dye.y > 0.5, int(dye.z))
		return
	if not enemies.paint.is_wet(enemies, bug):
		return
	var rust: float = float(enemies.paint.rust[bug])
	var pay: float = float(enemies.paint.pay[bug])
	var branch: float = 1.0 if rust > 0.0 else (2.0 if pay > 0.0 else 0.0)
	_dye[train] = Vector4(enemies.paint.more[bug], rust, pay, branch)
	_happens(PairCatalog.Pair.TRACK, enemies.x[bug], enemies.y[bug], branch)


func _lay_tracks(tracks: TdTracks, enemies: TdEnemies) -> void:
	if _dye.is_empty():
		return
	for slot: int in tracks.count:
		var train: int = tracks.number_of(slot)
		if not _dye.has(train):
			continue
		var cell: Vector2i = Vector2i(floori(tracks.x[slot]), floori(tracks.y[slot]))
		if not TdGrid.in_bounds(cell):
			continue
		var at: int = TdGrid.index_of(cell)
		var dye: Vector4 = _dye[train]
		_tracks_left = int(PairCatalog.TRACK_SECONDS / DT)
		track_until[at] = enemies.tick + _tracks_left
		track_branch[at] = int(dye.w)
		_track_more[at] = dye.x
		_track_pay[at] = int(dye.z)


func _paint_feet(enemies: TdEnemies) -> void:
	enemies.stats.source = -1
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or enemies.air[slot] != 0:
			continue
		var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
		if not TdGrid.in_bounds(cell):
			continue
		var at: int = TdGrid.index_of(cell)
		if track_until[at] <= enemies.tick or enemies.paint.is_wet(enemies, slot):
			continue
		var eats: bool = track_branch[at] == ToyCatalog.Branch.A
		enemies.paint.cover(
			enemies, slot, _track_more[at], ToyCatalog.PAINT_SECONDS, eats, _track_pay[at]
		)


# Clay and magnifier


## A magnifier shines on somebody: the lump next to it in its reach gets hot as well.
func heat(combat: TdCombat, enemies: TdEnemies, tower: TdTower, seconds: float) -> void:
	var best: int = -1
	var reach: float = combat.reach_of(tower)
	var closest: float = reach * reach
	for cell: int in combat.lumps.cells:
		var at: Vector2 = Vector2(_grid.middle_x[cell], _grid.middle_y[cell])
		var gap: float = tower.center().distance_squared_to(at)
		if gap <= closest:
			closest = gap
			best = cell
	if best < 0:
		return
	var done: int = pots.shine(enemies, combat.lumps, best, seconds)
	if done >= 0:
		var shut: float = float(_grid.shut == done)
		_happens(PairCatalog.Pair.POT, _grid.middle_x[done], _grid.middle_y[done], shut)


# Top and marble cannon


## A marble landed here. Returns true when a top whipped it on.
func whip(combat: TdCombat, enemies: TdEnemies, at: Vector2, amount: float, row: int) -> bool:
	for tower: TdTower in combat.towers:
		if tower.toy != ToyCatalog.Toy.TOP or tower.stunned > 0 or tower.is_out():
			continue
		if _whip_at.get(tower.row, 0) > enemies.tick:
			continue
		if tower.center().distance_to(at) > combat.reach_of(tower):
			continue
		var way: PackedInt32Array = combat.tracks.alley(enemies, at, PairCatalog.WHIP_CELLS)
		if way.size() < 2:
			return false
		_whip_at[tower.row] = enemies.tick + int(PairCatalog.WHIP_REST / DT)
		rolls.add(at, way, amount * PairCatalog.WHIP_KEEP, row)
		tower.aim = at
		_happens(PairCatalog.Pair.WHIP, at.x, at.y)
		return true
	return false


# Surprise box and frog


## A surprise box springs: the bugs it throws from here on belong to one throw.
func new_throw() -> void:
	_throws += 1


func throw(enemies: TdEnemies, slot: int) -> void:
	if enemies.push_left[slot] > PairCatalog.CATCH_AFTER:
		_thrown.append(
			Vector4(slot, enemies.born_tick[slot], enemies.push_left[slot], float(_throws))
		)


func _catch(combat: TdCombat, enemies: TdEnemies) -> void:
	for index: int in range(_thrown.size() - 1, -1, -1):
		var bug: Vector4 = _thrown[index]
		var slot: int = int(bug.x)
		var flies: bool = enemies.is_alive(slot) and enemies.born_tick[slot] == int(bug.y)
		if not flies or enemies.push_left[slot] <= 0.0:
			_thrown.remove_at(index)
			continue
		if bug.z - enemies.push_left[slot] < PairCatalog.CATCH_AFTER:
			continue
		if _snap(combat, enemies, slot, int(bug.w)):
			_thrown.remove_at(index)


func _snap(combat: TdCombat, enemies: TdEnemies, slot: int, throw_number: int) -> bool:
	if EnemyCatalog.is_boss(enemies.kind[slot]) or enemies.shell[slot] > 0:
		return false
	var at: Vector2 = Vector2(enemies.x[slot], enemies.y[slot])
	for index: int in combat.towers.size():
		var frog: TdTower = combat.towers[index]
		if frog.toy != ToyCatalog.Toy.FROG or frog.stunned > 0 or frog.is_out():
			continue
		if frog.center().distance_to(at) > combat.reach_of(frog):
			continue
		var key: int = throw_number * 1024 + frog.row
		var eaten: int = _caught.get(key, 0)
		if eaten >= ToyCatalog.extra(frog.toy, frog.variant()):
			continue
		_caught[key] = eaten + 1
		frog.aim = at
		# Its mouth is full again, however long it had been chewing.
		frog.cooldown = combat.cooldown_ticks(frog)
		enemies.stats.source = frog.row
		_events.push(TdEvents.Kind.FIRE, float(index), at.x, at.y)
		_events.push(TdEvents.Kind.GULP, float(index), at.x, at.y, float(enemies.kind[slot]))
		enemies.swallow(slot)
		_happens(PairCatalog.Pair.CATCH, at.x, at.y)
		return true
	return false
