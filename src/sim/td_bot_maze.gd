class_name TdBotMaze
extends RefCounted
## What a bot does with bricks that lie: nothing, the best lift it finds, or any lift at all. And
## whether it answers the woodworm: toys that look at the marked place.

enum Hand { NEVER, WELL, RANDOM }

## Bricks looked at for a lift, the most idle ones, and places tried for each.
const IDLE: int = 4
const BLIND: int = 3
const TRIES: int = 36
## Points a lift has to bring when it is free, and when it costs coins.
const GAIN_FREE: float = 1.0
const GAIN_PAID: float = 5.0
## It pays only out of a purse so many times as big.
const PURSE: int = 4
const MOST_LIFTS: int = 4
## Before a wave with worms: so many of the best places are tried with a hole gnawed into them,
## the ones that cost no more than this for now.
const SECOND_LOOKS: int = 40
const WORM_COSTS: float = 12.0
## Toys with so many levels together at the marked place get the worm before it is through.
const GUARDED: int = 16
## What a cell of the way that the toys on a brick see less or more is worth.
const SIGHT: float = 0.12
## And what a step of the way is worth beside it.
const WALK: float = 0.4
const SIGHT_REACH: float = 2.3
## How often the place a worm gnaws at counts among the points toys want to see.
const WORM_POINTS: int = 7

var hand: Hand = Hand.WELL
var answers: bool = true
## Lifts so far, and coins paid for them, for the balance report.
var lifts: int = 0
var paid: int = 0
## The cells of the way in every wave.
var ways: Dictionary[int, PackedInt32Array] = {}

var _ahead: TdMoves


## Looks once at the rug after the next move of the room, for score_ahead().
func look_ahead(sim: TdSim) -> void:
	_ahead = TdMoves.ahead(sim)


func score_ahead(bot: TdBot, cells: Array[Vector2i], without: int) -> float:
	if _ahead == null:
		return 0.0
	var laid: Array[Vector2i] = cells
	for cell: Vector2i in cells:
		# It would fall out again.
		if TdMoves.places(_ahead.grid).has(cell):
			laid = TdBot.NO_CELLS
	var field: PackedInt32Array = _ahead.grid.field_with(laid, without)
	return bot.field_score(_ahead.grid, field) if _ahead.grid.is_open(field) else 0.0


## After the new bricks lie and before the toys are bought.
func lift(bot: TdBot, sim: TdSim) -> void:
	if hand != Hand.NEVER and TdDeed.of(sim) != DeedCatalog.Deed.HANDS_OFF:
		_lift(bot, sim)
	var way: PackedInt32Array = PackedInt32Array()
	for entry: int in sim.grid.open_entries:
		way.append_array(sim.grid.path_cells(entry))
	ways[sim.wave] = way


## How much of the way in one wave was no way in another one, 0 to 1.
func moved(before: int, after: int) -> float:
	if not ways.has(before) or not ways.has(after) or ways[after].is_empty():
		return 0.0
	var fresh: int = 0
	for cell: int in ways[after]:
		fresh += int(not ways[before].has(cell))
	return float(fresh) / float(ways[after].size())


func _lift(bot: TdBot, sim: TdSim) -> void:
	for turn: int in MOST_LIFTS:
		if not sim.lift.is_open(sim):
			return
		var price: int = sim.lift.price(sim)
		if price > 0 and (hand == Hand.RANDOM or sim.coins < price * PURSE):
			return
		look_ahead(sim)
		if not (_any(bot, sim) if hand == Hand.RANDOM else _best(bot, sim, price)):
			return
		lifts += 1
		paid += price


## The marked places draw the eyes of the toys, with the lane in front of them.
func watch_worms(sim: TdSim, points: Array[Vector2]) -> void:
	if not answers:
		return
	for mark: Vector3i in TdWorm.marks_of(sim):
		if mark.x > 0:
			for time: int in WORM_POINTS:
				points.append(Vector2(TdGrid.cell_of(mark.y)) + Vector2(0.5, 0.5))


func _any(bot: TdBot, sim: TdSim) -> bool:
	var bricks: Array[int] = _bricks(sim)
	for attempt: int in 60:
		if bricks.is_empty():
			return false
		var brick: LyingBrick = LyingBrick.of(sim.grid, bricks[bot.rng.pick_index(bricks.size())])
		var corner: Vector2i = Vector2i(
			bot.rng.range_int(0, TdGrid.WIDTH - 1), bot.rng.range_int(0, TdGrid.HEIGHT - 1)
		)
		if brick != null and sim.lift.move(sim, brick, bot.rng.range_int(0, 3), corner):
			return true
	return false


func _best(bot: TdBot, sim: TdSim, price: int) -> bool:
	var least: float = GAIN_PAID if price > 0 else GAIN_FREE
	var now: Array[Vector2] = _points(sim.grid, sim.grid.dist)
	var here: float = WALK * bot.maze_score(sim, TdBot.NO_CELLS)
	here += _fire(bot, sim, now, null, TdBot.NO_CELLS)
	var worms: bool = answers and not TdMoves.worms(sim.plan, sim.wave).is_empty()
	# Before the worms come a place may cost something now, if the hole they gnaw hurts less then.
	var floor_score: float = here - WORM_COSTS if worms else here + least
	# The best places found: points, number of the brick, turn and corner in one.
	var finds: Array[Vector4] = []
	for id: int in _worth_a_try(bot, sim, now):
		var brick: LyingBrick = LyingBrick.of(sim.grid, id)
		var bare: PackedInt32Array = sim.grid.field_with(TdBot.NO_CELLS, id)
		for attempt: int in TRIES:
			var way: PackedInt32Array = sim.grid.path_cells(attempt % 2, bare)
			if way.size() < 3:
				continue
			var turn: int = bot.rng.range_int(0, 3)
			var shape: Array[Vector2i] = BrickCatalog.cells(brick.piece.shape, turn)
			var on_way: Vector2i = TdGrid.cell_of(way[bot.rng.range_int(1, way.size() - 2)])
			if attempt % 3 == 0:
				# Beside the way, for the toys on it.
				on_way += TdGrid.NEIGHBOURS[bot.rng.range_int(0, 3)]
			var origin: Vector2i = on_way - shape[bot.rng.pick_index(shape.size())]
			var cells: Array[Vector2i] = brick.piece.cells_at(turn, origin)
			if brick.covers(cells) or sim.grid.check(cells, id) != TdGrid.Check.OK:
				continue
			var field: PackedInt32Array = sim.grid.field_with(cells, id)
			var score: float = WALK * bot.maze_score(sim, cells, id)
			score += _fire(bot, sim, _points(sim.grid, field), brick, cells)
			if score > floor_score:
				finds.append(Vector4(score, float(id), float(turn), float(TdGrid.index_of(origin))))
	finds.sort()
	finds.reverse()
	var best_score: float = here + least
	if worms:
		best_score += _after_worms(bot, sim, null, TdBot.NO_CELLS)
	var best: LyingBrick = null
	var where: Vector4 = Vector4.ZERO
	for find: Vector4 in finds.slice(0, SECOND_LOOKS if worms else 1):
		var brick: LyingBrick = LyingBrick.of(sim.grid, int(find.y))
		var cells: Array[Vector2i] = brick.piece.cells_at(int(find.z), TdGrid.cell_of(int(find.w)))
		var score: float = find.x + (_after_worms(bot, sim, brick, cells) if worms else 0.0)
		if score > best_score:
			best_score = score
			best = brick
			where = find
	if best == null:
		return false
	return sim.lift.move(sim, best, int(where.z), TdGrid.cell_of(int(where.w)))


## The same rug once the worms of this wave are through: how good is it then?
func _after_worms(bot: TdBot, sim: TdSim, brick: LyingBrick, cells: Array[Vector2i]) -> float:
	var rug: TdGrid = TdRug.copy(sim.grid)
	if brick != null:
		rug.clear_cells(brick.cells)
		rug.place(cells, 0, -1, 0, brick.id)
	# The toys on a brick that falls are out for the rest of the wave.
	var out: Array[Vector2i] = []
	for mark: Vector3i in TdWorm.marks_of(sim, rug):
		if mark.x > 0 and _guard(sim, mark.y, brick, cells) < GUARDED:
			out.append_array(TdRug.cells_of(rug, mark.x))
	rug.clear_cells(out)
	return (
		WALK * bot.field_score(rug, rug.dist)
		+ _fire(bot, sim, _points(rug, rug.dist), brick, cells, out)
	)


## The levels of all toys that reach the place a worm gnaws from.
func _guard(sim: TdSim, stand: int, brick: LyingBrick, cells: Array[Vector2i]) -> int:
	var sum: int = 0
	var at: Vector2 = Vector2(TdGrid.cell_of(stand))
	for tower: TdTower in sim.combat.towers:
		var on: int = brick.cells.find(tower.cell) if brick != null else -1
		var place: Vector2i = cells[on] if on >= 0 else tower.cell
		if at.distance_to(Vector2(place)) <= sim.combat.reach_of(tower):
			sum += 1 + tower.level
	return sum


## How much of the way all toys see together, the strong ones more. brick: one that would lie on
## these cells, with its toys. out: cells whose toys do not count.
func _fire(
	bot: TdBot,
	sim: TdSim,
	points: Array[Vector2],
	brick: LyingBrick,
	cells: Array[Vector2i],
	out: Array[Vector2i] = TdBot.NO_CELLS
) -> float:
	var sum: float = 0.0
	for tower: TdTower in sim.combat.towers:
		var at: int = brick.cells.find(tower.cell) if brick != null else -1
		var place: Vector2i = cells[at] if at >= 0 else tower.cell
		if out.has(place):
			continue
		var seen: float = float(bot.coverage(place, points, sim.combat.reach_of(tower)))
		seen *= TdBotTide.share(sim, place, tower.toy)
		sum += SIGHT * seen * float(1 + tower.level)
	return sum


## How much of the way the toys on a brick see when it lies on these cells, -1 without toys.
func _sight(
	bot: TdBot, sim: TdSim, brick: LyingBrick, cells: Array[Vector2i], points: Array[Vector2]
) -> float:
	var sum: float = -1.0
	for index: int in cells.size():
		var tower: TdTower = sim.combat.tower_at(brick.cells[index])
		if tower != null:
			var seen: int = bot.coverage(cells[index], points, SIGHT_REACH)
			sum = maxf(sum, 0.0) + SIGHT * float(seen) * float(1 + tower.level)
	return sum


## The bricks the way needs the least, and the ones whose toys see the least of it.
func _worth_a_try(bot: TdBot, sim: TdSim, points: Array[Vector2]) -> Array[int]:
	var idle: Array[Vector2i] = []
	var blind: Array[Vector2i] = []
	for id: int in _bricks(sim):
		var brick: LyingBrick = LyingBrick.of(sim.grid, id)
		if brick == null:
			continue
		var field: PackedInt32Array = sim.grid.field_with(TdBot.NO_CELLS, id)
		idle.append(Vector2i(-sim.grid.shortest_walk(field), id))
		var seen: float = _sight(bot, sim, brick, brick.cells, points)
		if seen >= 0.0:
			blind.append(Vector2i(int(seen * 100.0), id))
	idle.sort()
	blind.sort()
	var ids: Array[int] = []
	for entry: Vector2i in idle.slice(0, IDLE) + blind.slice(0, BLIND):
		if not ids.has(entry.y):
			ids.append(entry.y)
	return ids


## The middle of every cell of the ways, and of the straight lines the flyers take.
static func _points(grid: TdGrid, field: PackedInt32Array) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var box: Vector2 = Vector2(grid.goal) + Vector2(0.5, 0.5)
	for entry: int in grid.open_entries:
		for index: int in grid.path_cells(entry, field):
			points.append(Vector2(TdGrid.cell_of(index)) + Vector2(0.5, 0.5))
		var from: Vector2 = Vector2(grid.entries[entry]) + Vector2(0.5, 0.5)
		for step: int in int(from.distance_to(box)):
			points.append(box.move_toward(from, float(step)))
	return points


static func _bricks(sim: TdSim) -> Array[int]:
	var ids: Array[int] = []
	for id: int in sim.grid.piece:
		if id > 0 and not ids.has(id):
			ids.append(id)
	return ids
