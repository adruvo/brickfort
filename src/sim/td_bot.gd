class_name TdBot
extends RefCounted
## Plays a run without a person: for the balance test, the bench and the menu backdrop.
## The careful bot lengthens the maze greedily and puts toys where they see the most
## path. The careless bot drops bricks anywhere and only ever buys tin soldiers.

const CANDIDATES: int = 90
const BUILD_ORDER: Array[int] = [
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.DRUM,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.TOP,
]
const STICKER_ORDER: Array[int] = [
	StickerCatalog.Sticker.WIND_UP_KEY,
	StickerCatalog.Sticker.DOMINO,
	StickerCatalog.Sticker.GLITTER,
	StickerCatalog.Sticker.RUBBER_BAND,
	StickerCatalog.Sticker.SHARP_PENCIL,
	StickerCatalog.Sticker.CAN_OPENER,
	StickerCatalog.Sticker.FIRECRACKER,
	StickerCatalog.Sticker.GOLD_STAR,
	StickerCatalog.Sticker.WET_PAINT,
	StickerCatalog.Sticker.PRICE_TAG,
	StickerCatalog.Sticker.RED_CRAYON,
	StickerCatalog.Sticker.TREASURE_MAP,
	StickerCatalog.Sticker.JAM_JAR,
]

var careful: bool = true
var bought: int = 0
## Lives left after each fought wave, for the balance report.
var lives_after_wave: PackedInt32Array = PackedInt32Array()

var _rng: SimRng


func _init(seed_value: int = 1, is_careful: bool = true) -> void:
	_rng = SimRng.new(seed_value)
	careful = is_careful


## Plays until the run ends or the tick budget is used. Returns true when it ended.
func run(sim: TdSim, max_ticks: int = 200000) -> bool:
	while not sim.is_over() and sim.ticks < max_ticks:
		if sim.phase == TdSim.Phase.BUILD:
			play_build(sim)
			sim.start_wave()
		else:
			sim.step()
			sim.events.clear()
			if sim.phase != TdSim.Phase.WAVE:
				lives_after_wave.append(sim.lives)
	return sim.is_over()


## Everything a player does between two waves.
func play_build(sim: TdSim) -> void:
	if sim.needs_sticker():
		sim.choose_sticker(_pick_sticker(sim))
	while sim.can_place_bricks():
		if not _place_brick(sim):
			sim.skip_brick()
	if careful:
		_spend_carefully(sim)
	else:
		_spend_carelessly(sim)


func _pick_sticker(sim: TdSim) -> int:
	if careful:
		for wanted: int in STICKER_ORDER:
			var at: int = sim.sticker_offer.find(wanted)
			if at >= 0:
				return at
	return 0


func _place_brick(sim: TdSim) -> bool:
	var best_score: int = -1
	var best: Vector4i = Vector4i.ZERO
	var before: int = sim.path_now()
	for attempt: int in CANDIDATES if careful else 12:
		var offer: int = _rng.pick_index(sim.brick_offer.size())
		var rotation: int = _rng.range_int(0, 3)
		var origin: Vector2i = Vector2i(
			_rng.range_int(0, TdGrid.WIDTH - 1), _rng.range_int(0, TdGrid.HEIGHT - 1)
		)
		if careful:
			origin = _origin_on_path(sim, offer, rotation)
		var cells: Array[Vector2i] = sim.brick_offer[offer].cells_at(rotation, origin)
		if sim.grid.check(cells) != TdGrid.Check.OK:
			continue
		var score: int = 0
		if careful:
			var field: PackedInt32Array = sim.grid.field_with(cells)
			score = sim.grid.shortest_walk(field) * 4 + sim.grid.walk_cost(0, field)
		if score > best_score:
			best_score = score
			best = Vector4i(offer, rotation, origin.x, origin.y)
		if not careful:
			break
	if best_score < 0:
		return false
	if careful and best_score < before * 4:
		return false
	return sim.place_brick(best.x, best.y, Vector2i(best.z, best.w))


## An origin that puts one cell of the piece on the current path: only those placements
## can make the path longer.
func _origin_on_path(sim: TdSim, offer: int, rotation: int) -> Vector2i:
	var path: PackedInt32Array = sim.grid.path_cells(_rng.range_int(0, 1))
	if path.size() < 3:
		return Vector2i.ZERO
	var on_path: Vector2i = TdGrid.cell_of(path[_rng.range_int(1, path.size() - 2)])
	var shape: Array[Vector2i] = BrickCatalog.cells(sim.brick_offer[offer].shape, rotation)
	return on_path - shape[_rng.pick_index(shape.size())]


func _spend_carefully(sim: TdSim) -> void:
	var path: Array[Vector2] = _path_points(sim)
	for guard: int in 40:
		var wanted: int = 4 + sim.wave
		var toy: int = _next_toy(sim)
		var soldier: int = ToyCatalog.Toy.SOLDIER
		if toy >= 0 and sim.coins < sim.toy_price(toy) and sim.combat.towers.size() < 4:
			toy = soldier
		var did: bool = false
		if sim.combat.towers.size() < wanted and toy >= 0 and sim.coins >= sim.toy_price(toy):
			var cell: Vector2i = _best_free_brick(sim, path, toy)
			if cell.x >= 0 and sim.buy_toy(toy, cell):
				bought += 1
				did = true
		if not did:
			did = _upgrade_best(sim, path)
		if not did:
			break


func _spend_carelessly(sim: TdSim) -> void:
	var price: int = sim.toy_price(ToyCatalog.Toy.SOLDIER)
	for guard: int in 4:
		if sim.coins < price:
			return
		var path: Array[Vector2] = _path_points(sim)
		var bricks: Array[Vector2i] = []
		for cell: Vector2i in _free_bricks(sim):
			if _coverage(cell, path, 2.0) > 0:
				bricks.append(cell)
		if bricks.is_empty():
			return
		sim.buy_toy(ToyCatalog.Toy.SOLDIER, bricks[_rng.pick_index(bricks.size())])


func _next_toy(sim: TdSim) -> int:
	for offset: int in BUILD_ORDER.size():
		var toy: int = BUILD_ORDER[(bought + offset) % BUILD_ORDER.size()]
		if sim.setup.allows_toy(toy):
			return toy
	return -1


func _path_points(sim: TdSim) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for entry: int in TdGrid.ENTRY_COUNT:
		for index: int in sim.grid.path_cells(entry):
			points.append(Vector2(TdGrid.cell_of(index)) + Vector2(0.5, 0.5))
		# Wasps fly straight from the entry to the toy box: watch that lane too.
		var from: Vector2 = Vector2(sim.grid.entries[entry]) + Vector2(0.5, 0.5)
		var to: Vector2 = Vector2(sim.grid.goal) + Vector2(0.5, 0.5)
		for step: int in range(2, 10, 2):
			points.append(from.lerp(to, float(step) / 10.0))
	return points


func _free_bricks(sim: TdSim) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if sim.grid.brick[index] != 0 and sim.combat.tower_at(cell) == null:
			cells.append(cell)
	return cells


func _coverage(cell: Vector2i, path: Array[Vector2], reach: float) -> int:
	var center: Vector2 = Vector2(cell) + Vector2(0.5, 0.5)
	var seen: int = 0
	for point: Vector2 in path:
		if point.distance_squared_to(center) <= reach * reach:
			seen += 1
	return seen


func _best_free_brick(sim: TdSim, path: Array[Vector2], toy: int) -> Vector2i:
	var reach: float = ToyCatalog.reach(toy, 0)
	var support: bool = ToyCatalog.is_support(toy)
	var best: Vector2i = Vector2i(-1, -1)
	var best_seen: int = 2
	for cell: Vector2i in _free_bricks(sim):
		var seen: int = _coverage(cell, path, reach) * 2
		if sim.grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST:
			seen += 5
		if support:
			seen = _toys_nearby(sim, cell, reach) * 6
		if seen > best_seen:
			best_seen = seen
			best = cell
	return best


func _toys_nearby(sim: TdSim, cell: Vector2i, reach: float) -> int:
	var near: int = 0
	for tower: TdTower in sim.combat.towers:
		if Vector2(tower.cell).distance_to(Vector2(cell)) <= reach:
			near += 0 if ToyCatalog.is_support(tower.toy) else 1
	return near


func _upgrade_best(sim: TdSim, path: Array[Vector2]) -> bool:
	var best: TdTower = null
	var best_seen: int = -1
	for tower: TdTower in sim.combat.towers:
		var price: int = sim.upgrade_price(tower)
		if price <= 0 or price > sim.coins:
			continue
		# A branch that was started is finished before the next one begins.
		var seen: int = _coverage(tower.cell, path, sim.combat.reach_of(tower)) + tower.level * 12
		if seen > best_seen:
			best_seen = seen
			best = tower
	if best == null:
		return false
	# Every second toy takes the other branch, so both of them get played.
	var branch: int = ToyCatalog.Branch.A if best.row % 2 == 0 else ToyCatalog.Branch.B
	return sim.upgrade_toy(best.cell, branch)
