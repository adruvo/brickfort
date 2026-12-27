class_name TdPuzzleSim
extends TdSim
## A puzzle box: one wave, a few given bricks and toys, no coins. Every placed brick and toy
## can be taken back, and after a failed try the layout stays for the next one.

var puzzle: PuzzleDef
## Toys still in the box, by ToyCatalog.Toy, and the variant they come in.
var stock: PackedInt32Array = PackedInt32Array()
var tries: int = 0

var _columns: PackedInt32Array = PackedInt32Array()
var _glued: Array[Vector2i] = []
## Pieces on the floor in the order they were placed: piece and its cells.
var _placed: Array[BrickPiece] = []
var _placed_cells: Array[Array] = []


func _init(def: PuzzleDef) -> void:
	puzzle = def
	var box: WavePlan = WavePlan.create(def.room, 0)
	box.puzzle_groups = def.groups
	box.puzzle_hp = def.hp
	var allowed: RunSetup = RunSetup.new()
	allowed.toys.fill(false)
	allowed.stickers.clear()
	super(def.floor_seed, allowed, def.room, 0, box)
	grid.open_entries = def.entries_used()
	lay(def, grid)
	stock.resize(ToyCatalog.COUNT)
	_columns.resize(ToyCatalog.COUNT)
	for entry: Vector2i in def.toys:
		allowed.toys[entry.x] = true
		stock[entry.x] += 1
		_columns[entry.x] = entry.y
	for entry: Vector4i in def.glued:
		var cell: Vector2i = Vector2i(entry.z, entry.w)
		_glued.append(cell)
		combat.add(_make_toy(entry.x, entry.y, cell))
	brick_offer.assign(def.pieces)
	brick_picks = brick_offer.size()
	coins = 0
	lives = def.lives


func can_afford(toy: int) -> bool:
	return stock[toy] > 0


func toys_left(toy: int) -> int:
	return stock[toy]


func can_place_bricks() -> bool:
	return phase == Phase.BUILD and not brick_offer.is_empty()


func place_brick(offer: int, rotation: int, origin: Vector2i) -> bool:
	if not can_place_bricks() or check_brick(offer, rotation, origin) != TdGrid.Check.OK:
		return false
	var piece: BrickPiece = brick_offer[offer]
	var cells: Array[Vector2i] = piece.cells_at(rotation, origin)
	grid.place(cells, piece.color, piece.stud_cell, piece.stud)
	brick_offer.remove_at(offer)
	brick_picks = brick_offer.size()
	_placed.append(piece)
	_placed_cells.append(cells)
	return true


func can_undo_brick() -> bool:
	return phase == Phase.BUILD and not _placed.is_empty()


## Takes the last brick back, together with the toys that stand on it.
func undo_brick() -> bool:
	if not can_undo_brick():
		return false
	var cells: Array[Vector2i] = []
	cells.assign(_placed_cells[-1])
	_placed_cells.pop_back()
	for cell: Vector2i in cells:
		sell_toy(cell)
	grid.clear_cells(cells)
	brick_offer.append(_placed.pop_back())
	brick_picks = brick_offer.size()
	return true


## Everything back into the box.
func clear_all() -> void:
	if phase != Phase.BUILD:
		return
	for tower: TdTower in combat.towers.duplicate():
		sell_toy(tower.cell)
	while undo_brick():
		pass


func skip_brick() -> bool:
	return false


func toy_price(_toy: int) -> int:
	return 0


func upgrade_price(_tower: TdTower) -> int:
	return 0


func sell_value(_tower: TdTower) -> int:
	return 0


func is_glued(cell: Vector2i) -> bool:
	return _glued.has(cell)


func can_buy_toy(toy: int, cell: Vector2i) -> bool:
	if phase != Phase.BUILD or not ToyCatalog.is_valid(toy) or stock[toy] <= 0:
		return false
	return grid.is_brick(cell) and combat.tower_at(cell) == null


func buy_toy(toy: int, cell: Vector2i) -> bool:
	if not can_buy_toy(toy, cell):
		return false
	stock[toy] -= 1
	combat.add(_make_toy(toy, _columns[toy], cell))
	return true


func upgrade_toy(_cell: Vector2i, _branch: int = ToyCatalog.Branch.A) -> bool:
	return false


func sell_toy(cell: Vector2i) -> bool:
	var tower: TdTower = combat.tower_at(cell)
	if tower == null or phase != Phase.BUILD or is_glued(cell):
		return false
	stock[tower.toy] += 1
	combat.remove(tower)
	return true


func start_wave() -> bool:
	if not super.start_wave():
		return false
	tries += 1
	return true


## Back to building with everything where it was.
func retry() -> void:
	enemies.clear()
	combat.clear_shots()
	events.clear()
	lives = puzzle.lives
	phase = Phase.BUILD
	wave = 1
	if not grid.stops.is_empty():
		# The dung beetle may have kicked the wagon away.
		grid.set_stops(grid.stops, 0)


## Puts a layout down: rows like PuzzleDef.solution_bricks and solution_toys. Returns false
## when a part of it is not allowed.
func apply_layout(bricks: Array[Vector4i], toys: Array[Vector4i]) -> bool:
	clear_all()
	for row: Vector4i in bricks:
		var offer: int = brick_offer.find(puzzle.pieces[row.x])
		if offer < 0 or not place_brick(offer, row.y, Vector2i(row.z, row.w)):
			return false
	for row: Vector4i in toys:
		if not buy_toy(row.x, Vector2i(row.z, row.w)):
			return false
	return true


func _make_toy(toy: int, column: int, cell: Vector2i) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.level = ToyCatalog.level_of(column)
	tower.branch = ToyCatalog.branch_of(column)
	tower.cell = cell
	tower.boosted = grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	return tower


func _leave_bricks() -> void:
	pass


func _roll_bricks() -> void:
	pass


func _earn(_amount: int) -> void:
	pass


## Puts the glued bricks of the map on the floor.
static func lay(def: PuzzleDef, on: TdGrid) -> void:
	for y: int in mini(def.map.size(), TdGrid.HEIGHT):
		for x: int in mini(def.map[y].length(), TdGrid.WIDTH):
			var letter: String = def.map[y][x]
			var color: int = PuzzleDef.color_of(letter)
			if color >= 0:
				on.place([Vector2i(x, y)], color, 0, PuzzleDef.stud_of(letter))
