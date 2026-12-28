class_name TdRug
extends RefCounted
## A TdGrid as a whole: once more to try something on it, for the save file, and brick by brick.


## The same rug once more, to try something on it.
static func copy(grid: TdGrid) -> TdGrid:
	var other: TdGrid = TdGrid.new()
	other.goal = grid.goal
	other.entries = grid.entries.duplicate()
	other.stops = grid.stops
	other.stop = grid.stop
	other.open_entries = grid.open_entries
	other.brick = grid.brick.duplicate()
	other.piece = grid.piece.duplicate()
	other.stud = grid.stud.duplicate()
	other.belt = grid.belt
	other.water = grid.water.duplicate()
	other.has_water = grid.has_water
	other.has_belts = grid.has_belts
	other.pipe = grid.pipe.duplicate()
	other.has_pipe = grid.has_pipe
	other.ball = grid.ball.duplicate()
	other.plate = grid.plate
	other.scent = grid.scent.duplicate()
	other.rebuild()
	return other


## The cells of a brick, in the order of the rug.
static func cells_of(grid: TdGrid, id: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for index: int in TdGrid.SIZE:
		if id > 0 and grid.piece[index] == id:
			cells.append(TdGrid.cell_of(index))
	return cells


static func to_dict(grid: TdGrid) -> Dictionary:
	var smells: Array[int] = []
	for index: int in grid.scent.size():
		if grid.scent[index] != 0:
			smells.append(index)
	return {
		"brick": Array(grid.brick),
		"stud": Array(grid.stud),
		"piece": Array(grid.piece),
		"scent": smells,
		"plate": grid.plate,
	}


## Restores the bricks. Returns false when the data does not describe a valid rug.
static func load_dict(grid: TdGrid, data: Dictionary) -> bool:
	var bricks: PackedInt32Array = SimJson.packed_ints(data.get("brick"))
	var studs: PackedInt32Array = SimJson.packed_ints(data.get("stud"))
	if bricks.size() != TdGrid.SIZE or studs.size() != TdGrid.SIZE:
		return false
	var pieces: PackedInt32Array = SimJson.packed_ints(data.get("piece"))
	pieces.resize(TdGrid.SIZE)
	for index: int in TdGrid.SIZE:
		grid.brick[index] = clampi(bricks[index], 0, BrickCatalog.COLOR_COUNT)
		grid.piece[index] = clampi(pieces[index], 0, 1 << 20) if grid.brick[index] != 0 else 0
		grid.stud[index] = clampi(studs[index], 0, 3) if grid.brick[index] != 0 else 0
	for reserved: Vector2i in [grid.goal] + grid.entries + grid.stops + grid.ball:
		if grid.brick[TdGrid.index_of(reserved)] != 0:
			return false
	if grid.plate >= 0:
		grid.plate = clampi(SimJson.int_of(data.get("plate")), 0, TdGrid.SIZE - 1)
	if grid.plate >= 0 and grid.brick[grid.plate] != 0:
		return false
	TdWhims.put_scent(grid, SimJson.int_list(data.get("scent"), 0, TdGrid.SIZE - 1))
	for index: int in TdGrid.SIZE:
		if grid.pipe[index] >= 0 and grid.brick[index] != 0:
			return false
	grid.rebuild()
	for place_of_box: Vector2i in grid.stops:
		if grid.dist[TdGrid.index_of(place_of_box)] < 0:
			return false
	return grid.path_length(0) >= 0 and grid.path_length(1) >= 0
