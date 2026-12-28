class_name TdGrid
extends RefCounted
## The rug: a grid of floor cells where bricks become walls. Enemies walk the shortest
## floor path from an entry to the toy box; the distance field is rebuilt on placement.

enum Check { OK, OUT_OF_BOUNDS, OCCUPIED, RESERVED, BLOCKS_PATH, BELT, PIPE }

const WIDTH: int = RugSize.WIDTH
const HEIGHT: int = RugSize.HEIGHT
const SIZE: int = RugSize.SIZE
const ENTRY_COUNT: int = 2
## Neighbour order decides ties, so it is part of the rules: down, left, right, up.
const NEIGHBOURS: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)
]
const SLOW_ZONE_FACTOR: float = 0.7
const NO_TUNNEL: Vector2i = Vector2i(-1, -1)

## Where the toy box stands and where the bugs come in (see RoomCatalog).
var goal: Vector2i = RoomCatalog.goal(RoomCatalog.Room.BEDROOM)
var entries: Array[Vector2i] = RoomCatalog.entries(RoomCatalog.Room.BEDROOM)

## The places the toy box rolls to one after the other, empty when it stands still, and which
## of them it stands on now.
var stops: Array[Vector2i] = []
var stop: int = 0

## Entries the bugs of this run can use. The maze must leave a way for each of them, and
## the length of the walk counts only these (a puzzle may use one hole).
var open_entries: Array[int] = [0, 1]

## 0 = floor, otherwise brick color + 1.
var brick: PackedByteArray = PackedByteArray()
## Which cells are one brick: the same number above 0, and 0 for the floor.
var piece: PackedInt32Array = PackedInt32Array()
## 1 where nobody can walk: the bricks and the beach ball. Follows from them in rebuild().
var wall: PackedByteArray = PackedByteArray()
## The cells under the beach ball of the bedroom, empty without it.
var ball: Array[Vector2i] = []
## BrickCatalog.Stud of a brick cell.
var stud: PackedByteArray = PackedByteArray()
## Steps to the toy box for every floor cell, -1 when walled in or a brick.
var dist: PackedInt32Array = PackedInt32Array()
## The next cell on the way for every floor cell (next_cell of the current field).
var flow: PackedInt32Array = PackedInt32Array()
## The same two fields for the next stop of the toy box: earwigs already walk there.
var ahead_dist: PackedInt32Array = PackedInt32Array()
var ahead_flow: PackedInt32Array = PackedInt32Array()
## 1 on floor cells next to a slow carpet stud.
var slow_zone: PackedByteArray = PackedByteArray()
## The middle of every cell, looked up instead of worked out for every bug in every tick.
var middle_x: PackedFloat32Array = PackedFloat32Array()
var middle_y: PackedFloat32Array = PackedFloat32Array()
## RoomCatalog.Belt of the floor cells with a conveyor belt. No brick can stand there.
var belt: PackedByteArray = PackedByteArray()
var has_belts: bool = false
## Cell index of the other end for the two ends of a pipe, -1 everywhere else. The step
## through a pipe is as long as a step to the next cell.
var pipe: PackedInt32Array = PackedInt32Array()
var has_pipe: bool = false
## 1 for the cells under water in the cellar (TideCatalog).
var water: PackedByteArray = PackedByteArray()
var has_water: bool = false
## The two ends of the tunnel (cell indices), NO_TUNNEL without one.
var tunnel: Vector2i = NO_TUNNEL
## The cell with the biscuit, -1 without one: bugs on foot go there first (WhimCatalog). ahead_dist
## and ahead_flow then lead to it, and count the rest of the way to the box as well.
var plate: int = -1
## 1 for the cells where bugs are warned, empty without the scent.
var scent: PackedByteArray = PackedByteArray()
## The floor cell a clay pot closes for a while (TdPots), -1 without one.
var shut: int = -1

var _queue: PackedInt32Array = PackedInt32Array()
## The number of the brick laid last.


func _init(room: int = RoomCatalog.Room.BEDROOM) -> void:
	goal = RoomCatalog.goal(room)
	entries = RoomCatalog.entries(room)
	belt.resize(SIZE)
	water.resize(SIZE)
	brick.resize(SIZE)
	piece.resize(SIZE)
	stud.resize(SIZE)
	slow_zone.resize(SIZE)
	for index: int in SIZE:
		var cell: Vector2i = cell_of(index)
		middle_x.append(float(cell.x) + 0.5)
		middle_y.append(float(cell.y) + 0.5)
	flow.resize(SIZE)
	ahead_flow.resize(SIZE)
	pipe.resize(SIZE)
	pipe.fill(-1)
	_queue.resize(SIZE)
	rebuild()


static func index_of(cell: Vector2i) -> int:
	return cell.y * WIDTH + cell.x


static func cell_of(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % WIDTH, index / WIDTH)


static func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < WIDTH and cell.y >= 0 and cell.y < HEIGHT


func is_reserved(cell: Vector2i) -> bool:
	return cell == goal or entries.has(cell) or stops.has(cell) or index_of(cell) == plate


## The toy box stands on a wagon that rolls along these places.
func set_stops(places: Array[Vector2i], at: int) -> void:
	stops = places
	if places.is_empty():
		return
	stop = posmod(at, places.size())
	goal = places[stop]
	rebuild()


## Where the bugs come in and where the beach ball lies now (TdMoves).
func set_room(holes: Array[Vector2i], under_ball: Array[Vector2i]) -> void:
	if holes == entries and under_ball == ball:
		return
	entries = holes
	ball = under_ball
	rebuild()


func next_stop() -> Vector2i:
	if plate >= 0:
		return cell_of(plate)
	return goal if stops.is_empty() else stops[(stop + 1) % stops.size()]


## The walk once the wagon with the toy box rolled on, -1 where it stands still.
func walk_ahead() -> int:
	return -1 if stops.is_empty() else shortest_walk(ahead_dist)


## Distance fields to every place of the toy box with the given extra bricks, the current one
## first. One field when it stands still.
func fields_with(extra: Array[Vector2i], without: int = 0) -> Array[PackedInt32Array]:
	var blocked: PackedByteArray = _blocked_with(extra, without)
	var result: Array[PackedInt32Array] = [_flood(blocked, goal)]
	for offset: int in range(1, stops.size()):
		result.append(_flood(blocked, stops[(stop + offset) % stops.size()]))
	return result


## Lays the conveyor belts of the room (cell -> RoomCatalog.Belt).
func set_belts(tiles: Dictionary[Vector2i, int]) -> void:
	belt.fill(0)
	for cell: Vector2i in tiles:
		belt[index_of(cell)] = tiles[cell]
	has_belts = not tiles.is_empty()


## Cells a bug still has to walk when it heads for this cell. -1 goes straight to the box.
## ahead: to its next stop.
func way_left(target: int, x: float, y: float, ahead: bool = false) -> float:
	if target < 0:
		return Vector2(goal).distance_to(Vector2(x - 0.5, y - 0.5))
	var target_x: float = float(target % WIDTH) + 0.5
	@warning_ignore("integer_division")
	var target_y: float = float(target / WIDTH) + 0.5
	var steps: int = ahead_dist[target] if ahead else dist[target]
	return float(maxi(steps, 0)) + absf(target_x - x) + absf(target_y - y)


## Lays the pipe of the room between two cells.
func set_pipe(ends: Array[Vector2i]) -> void:
	pipe.fill(-1)
	has_pipe = ends.size() == 2
	if has_pipe:
		pipe[index_of(ends[0])] = index_of(ends[1])
		pipe[index_of(ends[1])] = index_of(ends[0])
	rebuild()


## Opens a second short cut beside the pipe between two floor cells, for bugs only: it is there for
## a part of a wave (TunnelAct).
func tunnel_open(from: Vector2i, to: Vector2i) -> bool:
	if from == to or not is_floor(from) or not is_floor(to) or tunnel.x >= 0:
		return false
	tunnel = Vector2i(index_of(from), index_of(to))
	if pipe[tunnel.x] >= 0 or pipe[tunnel.y] >= 0:
		tunnel = NO_TUNNEL
		return false
	pipe[tunnel.x] = tunnel.y
	pipe[tunnel.y] = tunnel.x
	has_pipe = true
	rebuild()
	return true


func tunnel_shut() -> void:
	if tunnel.x < 0:
		return
	pipe[tunnel.x] = -1
	pipe[tunnel.y] = -1
	tunnel = NO_TUNNEL
	has_pipe = pipe.count(-1) < SIZE
	rebuild()


## Steps from every cell to this one, for a bug that does not walk to the toy box.
func field_to(cell: Vector2i) -> PackedInt32Array:
	return _flood(wall, cell)


## How much faster or slower a walker gets on this cell when it moves by (dx, dy).
func belt_factor(index: int, dx: float, dy: float) -> float:
	var flow: float = 0.0
	match belt[index]:
		RoomCatalog.Belt.RIGHT:
			flow = dx
		RoomCatalog.Belt.LEFT:
			flow = -dx
		RoomCatalog.Belt.UP:
			flow = -dy
		RoomCatalog.Belt.DOWN:
			flow = dy
	if flow > 0.01:
		return RoomCatalog.BELT_WITH
	return RoomCatalog.BELT_AGAINST if flow < -0.01 else 1.0


## Can a bug stand here?
func is_floor(cell: Vector2i) -> bool:
	return in_bounds(cell) and wall[index_of(cell)] == 0


## The floor cell with a way to the toy box that is closest to a point.
func floor_near(x: float, y: float) -> int:
	var best: int = index_of(goal)
	var least: float = INF
	for index: int in SIZE:
		if dist[index] < 0:
			continue
		var away: float = Vector2(middle_x[index] - x, middle_y[index] - y).length_squared()
		if away < least:
			least = away
			best = index
	return best


func is_brick(cell: Vector2i) -> bool:
	return in_bounds(cell) and brick[index_of(cell)] != 0


func brick_count() -> int:
	var total: int = 0
	for value: int in brick:
		if value != 0:
			total += 1
	return total


## Distance field with the given extra cells treated as bricks, and without one brick that lies.
func field_with(extra: Array[Vector2i], without: int = 0) -> PackedInt32Array:
	return _flood(_blocked_with(extra, without), goal)


## Is there a way from every hole in use to every place of the toy box?
func is_open(field: PackedInt32Array = dist) -> bool:
	for entry: int in open_entries:
		if field[index_of(entries[entry])] < 0:
			return false
	if plate >= 0 and field[plate] < 0:
		return false
	for place_of_box: Vector2i in stops:
		if field[index_of(place_of_box)] < 0:
			return false
	return true


## May a piece with these cells be placed? without: a brick that is lifted off for it.
func check(cells: Array[Vector2i], without: int = 0) -> Check:
	for cell: Vector2i in cells:
		if not in_bounds(cell):
			return Check.OUT_OF_BOUNDS
	for cell: Vector2i in cells:
		if wall[index_of(cell)] != 0 and (without == 0 or piece[index_of(cell)] != without):
			return Check.OCCUPIED
	for cell: Vector2i in cells:
		if is_reserved(cell):
			return Check.RESERVED
		if belt[index_of(cell)] != 0:
			return Check.BELT
		if pipe[index_of(cell)] >= 0:
			return Check.PIPE
	return Check.OK if is_open(field_with(cells, without)) else Check.BLOCKS_PATH


## Places the cells without checking. stud_index is the cell that carries the stud. id: the number
## of a brick that lay before, 0 for a new one.
func place(
	cells: Array[Vector2i], color: int, stud_index: int, stud_kind: int, id: int = 0
) -> void:
	var number: int = id
	if number == 0:
		for other: int in piece:
			number = maxi(number, other)
		number += 1
	for index: int in cells.size():
		var at: int = index_of(cells[index])
		brick[at] = color + 1
		piece[at] = number
		stud[at] = stud_kind if index == stud_index else BrickCatalog.Stud.NONE
	rebuild()


## Takes bricks away again.
func clear_cells(cells: Array[Vector2i]) -> void:
	for cell: Vector2i in cells:
		brick[index_of(cell)] = 0
		piece[index_of(cell)] = 0
		stud[index_of(cell)] = BrickCatalog.Stud.NONE
	rebuild()


func rebuild() -> void:
	wall = _blocked_with([])
	dist = _flood(wall, goal)
	for index: int in SIZE:
		flow[index] = next_cell(index)
	if plate >= 0 or not stops.is_empty():
		ahead_dist = _by_plate(dist) if plate >= 0 else _flood(wall, next_stop())
		for index: int in SIZE:
			ahead_flow[index] = next_cell(index, ahead_dist)
	slow_zone.fill(0)
	for index: int in SIZE:
		if stud[index] != BrickCatalog.Stud.SLOW or brick[index] == 0:
			continue
		var cell: Vector2i = cell_of(index)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var near: Vector2i = cell + Vector2i(dx, dy)
				if in_bounds(near) and brick[index_of(near)] == 0:
					slow_zone[index_of(near)] = 1


## Steps from the entry to the toy box in the given field (default: the current one).
func path_length(entry: int, field: PackedInt32Array = dist) -> int:
	var at: int = index_of(entries[entry])
	return field[at] if plate < 0 else _by_plate(field)[at]


## The field of who fetches a crumb first, out of one that leads to the box: the steps to the
## biscuit and on from there.
func _by_plate(field: PackedInt32Array) -> PackedInt32Array:
	var blocked: PackedByteArray = PackedByteArray()
	blocked.resize(SIZE)
	for index: int in SIZE:
		blocked[index] = int(field[index] < 0)
	var way: PackedInt32Array = _flood(blocked, cell_of(plate))
	for index: int in SIZE:
		if way[index] >= 0:
			way[index] += field[plate]
	return way


## The shorter of the two entry paths: the weakest side of the maze.
func shortest_path(field: PackedInt32Array = dist) -> int:
	var best: int = path_length(open_entries[0], field)
	for entry: int in open_entries:
		best = mini(best, path_length(entry, field))
	return best


## What the walk costs from an entry, in steps of open floor: a step through water or against a
## belt counts double, a step with it about half. Without both this is the path length.
func walk_cost(entry: int, field: PackedInt32Array = dist) -> int:
	if not has_belts and not has_water:
		return path_length(entry, field)
	var at: int = index_of(entries[entry])
	if field[at] < 0:
		return -1
	var total: float = 0.0
	for next: int in path_cells(entry, field).slice(1):
		var way: Vector2i = cell_of(next) - cell_of(at)
		for cell: int in [at, next]:
			var pace: float = belt_factor(cell, float(way.x), float(way.y))
			total += 0.5 / (pace * (TideCatalog.WADE if water[cell] != 0 else 1.0))
		at = next
	return roundi(total)


## The cheaper of the two entry walks: the weakest side of the maze.
func shortest_walk(field: PackedInt32Array = dist) -> int:
	var best: int = walk_cost(open_entries[0], field)
	for entry: int in open_entries:
		best = mini(best, walk_cost(entry, field))
	return best


## Next cell on the way to the toy box, -1 at the goal or when walled in.
func next_cell(index: int, field: PackedInt32Array = dist) -> int:
	var here: int = field[index]
	if here <= 0:
		return -1
	var cell: Vector2i = cell_of(index)
	for step: Vector2i in NEIGHBOURS:
		var near: Vector2i = cell + step
		if not in_bounds(near):
			continue
		var near_index: int = index_of(near)
		if field[near_index] == here - 1:
			return near_index
	if pipe[index] >= 0 and field[pipe[index]] == here - 1:
		return pipe[index]
	return -1


## Cell indices from the entry to the toy box, both included.
func path_cells(entry: int, field: PackedInt32Array = dist) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	var at: int = index_of(entries[entry])
	if field[at] < 0:
		return result
	if plate >= 0:
		var first: PackedInt32Array = _by_plate(field)
		while at != plate and at >= 0:
			result.append(at)
			at = next_cell(at, first)
	while at >= 0:
		result.append(at)
		at = next_cell(at, field)
	return result


func _blocked_with(extra: Array[Vector2i], without: int = 0) -> PackedByteArray:
	var blocked: PackedByteArray = brick.duplicate()
	if without > 0:
		for index: int in SIZE:
			if piece[index] == without:
				blocked[index] = 0
	for cell: Vector2i in ball:
		blocked[index_of(cell)] = 1
	if shut >= 0:
		blocked[shut] = 1
	for cell: Vector2i in extra:
		if in_bounds(cell):
			blocked[index_of(cell)] = 1
	return blocked


func _flood(blocked: PackedByteArray, to: Vector2i) -> PackedInt32Array:
	var field: PackedInt32Array = PackedInt32Array()
	field.resize(SIZE)
	field.fill(-1)
	var last: int = index_of(to)
	if blocked[last] != 0:
		return field
	field[last] = 0
	_queue[0] = last
	var head: int = 0
	var tail: int = 1
	while head < tail:
		var at: int = _queue[head]
		head += 1
		var next_dist: int = field[at] + 1
		var x: int = at % WIDTH
		if at + WIDTH < SIZE and field[at + WIDTH] < 0 and blocked[at + WIDTH] == 0:
			field[at + WIDTH] = next_dist
			_queue[tail] = at + WIDTH
			tail += 1
		if x > 0 and field[at - 1] < 0 and blocked[at - 1] == 0:
			field[at - 1] = next_dist
			_queue[tail] = at - 1
			tail += 1
		if x < WIDTH - 1 and field[at + 1] < 0 and blocked[at + 1] == 0:
			field[at + 1] = next_dist
			_queue[tail] = at + 1
			tail += 1
		if at >= WIDTH and field[at - WIDTH] < 0 and blocked[at - WIDTH] == 0:
			field[at - WIDTH] = next_dist
			_queue[tail] = at - WIDTH
			tail += 1
		if has_pipe and pipe[at] >= 0 and field[pipe[at]] < 0 and blocked[pipe[at]] == 0:
			field[pipe[at]] = next_dist
			_queue[tail] = pipe[at]
			tail += 1
	return field


## The neighbour of a cell one step farther from the toy box that is closest to a point:
## where a bug at that point came from. The cell itself when there is none (the entry).
func cell_behind(cell: int, x: float, y: float, ahead: bool = false) -> int:
	var at: Vector2i = cell_of(cell)
	var best: int = cell
	var best_gap: float = 1.0e9
	var field: PackedInt32Array = ahead_dist if ahead else dist
	for way: Vector2i in NEIGHBOURS:
		var near: Vector2i = at + way
		if not in_bounds(near):
			continue
		var index: int = index_of(near)
		if field[index] != field[cell] + 1:
			continue
		var gap: float = absf(float(near.x) + 0.5 - x) + absf(float(near.y) + 0.5 - y)
		if gap < best_gap:
			best_gap = gap
			best = index
	if best == cell and pipe[cell] >= 0 and field[pipe[cell]] == field[cell] + 1:
		return pipe[cell]
	return best
