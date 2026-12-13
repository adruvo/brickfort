class_name TdGrid
extends RefCounted
## The rug: a grid of floor cells where bricks become walls. Enemies walk the shortest
## floor path from an entry to the toy box; the distance field is rebuilt on placement.

enum Check { OK, OUT_OF_BOUNDS, OCCUPIED, RESERVED, BLOCKS_PATH }

const WIDTH: int = 11
const HEIGHT: int = 15
const SIZE: int = WIDTH * HEIGHT
const GOAL: Vector2i = Vector2i(5, 14)
## Entry 0: under the bed (top edge). Entry 1: the door gap (left edge).
const ENTRIES: Array[Vector2i] = [Vector2i(5, 0), Vector2i(0, 4)]
## Direction the enemies come from, used to start them just outside the rug.
const ENTRY_OUTSIDE: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0)]
## Neighbour order decides ties, so it is part of the rules: down, left, right, up.
const NEIGHBOURS: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)
]
const SLOW_ZONE_FACTOR: float = 0.7

## 0 = floor, otherwise brick color + 1.
var brick: PackedByteArray = PackedByteArray()
## BrickCatalog.Stud of a brick cell.
var stud: PackedByteArray = PackedByteArray()
## Steps to the toy box for every floor cell, -1 when walled in or a brick.
var dist: PackedInt32Array = PackedInt32Array()
## 1 on floor cells next to a slow carpet stud.
var slow_zone: PackedByteArray = PackedByteArray()

var _queue: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	brick.resize(SIZE)
	stud.resize(SIZE)
	slow_zone.resize(SIZE)
	_queue.resize(SIZE)
	rebuild()


static func index_of(cell: Vector2i) -> int:
	return cell.y * WIDTH + cell.x


static func cell_of(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % WIDTH, index / WIDTH)


static func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < WIDTH and cell.y >= 0 and cell.y < HEIGHT


static func is_reserved(cell: Vector2i) -> bool:
	return cell == GOAL or ENTRIES.has(cell)


func is_brick(cell: Vector2i) -> bool:
	return in_bounds(cell) and brick[index_of(cell)] != 0


func brick_count() -> int:
	var total: int = 0
	for value: int in brick:
		if value != 0:
			total += 1
	return total


## Distance field with the given extra cells treated as bricks.
func field_with(extra: Array[Vector2i]) -> PackedInt32Array:
	var blocked: PackedByteArray = brick.duplicate()
	for cell: Vector2i in extra:
		if in_bounds(cell):
			blocked[index_of(cell)] = 1
	return _flood(blocked)


## May a piece with these cells be placed?
func check(cells: Array[Vector2i]) -> Check:
	for cell: Vector2i in cells:
		if not in_bounds(cell):
			return Check.OUT_OF_BOUNDS
	for cell: Vector2i in cells:
		if brick[index_of(cell)] != 0:
			return Check.OCCUPIED
	for cell: Vector2i in cells:
		if is_reserved(cell):
			return Check.RESERVED
	var field: PackedInt32Array = field_with(cells)
	for entry: Vector2i in ENTRIES:
		if field[index_of(entry)] < 0:
			return Check.BLOCKS_PATH
	return Check.OK


## Places the cells without checking. stud_index is the cell that carries the stud.
func place(cells: Array[Vector2i], color: int, stud_index: int, stud_kind: int) -> void:
	for index: int in cells.size():
		var at: int = index_of(cells[index])
		brick[at] = color + 1
		stud[at] = stud_kind if index == stud_index else BrickCatalog.Stud.NONE
	rebuild()


## Takes bricks away again (undo).
func clear_cells(cells: Array[Vector2i]) -> void:
	for cell: Vector2i in cells:
		brick[index_of(cell)] = 0
		stud[index_of(cell)] = BrickCatalog.Stud.NONE
	rebuild()


func rebuild() -> void:
	dist = _flood(brick)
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
	return field[index_of(ENTRIES[entry])]


## The shorter of the two entry paths: the weakest side of the maze.
func shortest_path(field: PackedInt32Array = dist) -> int:
	return mini(path_length(0, field), path_length(1, field))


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
	return -1


## Cell indices from the entry to the toy box, both included.
func path_cells(entry: int, field: PackedInt32Array = dist) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	var at: int = index_of(ENTRIES[entry])
	if field[at] < 0:
		return result
	while at >= 0:
		result.append(at)
		at = next_cell(at, field)
	return result


func _flood(blocked: PackedByteArray) -> PackedInt32Array:
	var field: PackedInt32Array = PackedInt32Array()
	field.resize(SIZE)
	field.fill(-1)
	var goal: int = index_of(GOAL)
	if blocked[goal] != 0:
		return field
	field[goal] = 0
	_queue[0] = goal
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
	return field


func to_dict() -> Dictionary:
	return {"brick": Array(brick), "stud": Array(stud)}


## Restores the bricks. Returns false when the data does not describe a valid rug.
func load_dict(data: Dictionary) -> bool:
	var bricks: PackedInt32Array = SimJson.packed_ints(data.get("brick"))
	var studs: PackedInt32Array = SimJson.packed_ints(data.get("stud"))
	if bricks.size() != SIZE or studs.size() != SIZE:
		return false
	for index: int in SIZE:
		brick[index] = clampi(bricks[index], 0, BrickCatalog.COLOR_COUNT)
		stud[index] = clampi(studs[index], 0, 3) if brick[index] != 0 else 0
	for reserved: Vector2i in [GOAL, ENTRIES[0], ENTRIES[1]]:
		if brick[index_of(reserved)] != 0:
			return false
	rebuild()
	return path_length(0) >= 0 and path_length(1) >= 0
