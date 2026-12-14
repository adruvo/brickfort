extends SceneTree
## Works on the puzzle boxes: tries thousands of random layouts per box, raises the health
## of the bugs until only a few layouts still win and prints the strongest one as a picture
## and as rows for PuzzleCatalog.
##   godot --headless --path . -s res://tools/puzzle_lab.gd -- [layouts] [find|check] [id...]
## hp-2.5 (any number of them) checks the box with that health instead of the stored one.
## Every second layout is a clever one: each brick and toy is the best of several tries.
## find: search the health and a solution. check: how many of both kinds win as stored.

const THREADS: int = 12
const GROWTH: float = 1.15
## The search ends when this many steps of health took no layout away.
const FLAT_STEPS: int = 5
## How many of a hundred random layouts may win, in the first boxes and in the others.
const EASY_SHARE: float = 8.0
const SHARE: float = 3.0
## The same for the clever layouts, which build the longest way they find and put the toys
## where they see most of it: a box has to need more than that.
const EASY_CLEVER: float = 30.0
const CLEVER: float = 18.0

var _layouts: int = 1500
var _def: PuzzleDef
var _hp: float = 1.0
var _try_hp: PackedFloat32Array = PackedFloat32Array()
var _seeds: PackedInt32Array = PackedInt32Array()
## The layouts by seed, made once: [bricks, toys] rows of a PuzzleDef solution.
var _rows: Array[Array] = []
var _won: PackedByteArray = PackedByteArray()


func _init() -> void:
	var find: bool = false
	var ids: PackedStringArray = PackedStringArray()
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_layouts = argument.to_int()
		elif argument == "find":
			find = true
		elif argument.begins_with("hp-"):
			_try_hp.append(argument.trim_prefix("hp-").to_float())
		elif argument != "check":
			ids.append(argument)
	for index: int in PuzzleCatalog.count():
		_def = PuzzleCatalog.puzzle(index)
		if not ids.is_empty() and not ids.has(_def.id):
			continue
		if find:
			_find(index)
		elif _try_hp.is_empty():
			_check(_def.hp)
		else:
			for health: float in _try_hp:
				_check(health)
	quit(0)


func _check(health: float) -> void:
	_hp = health
	_def.hp = health
	_make_layouts()
	_seeds = PackedInt32Array(range(_layouts))
	var wins: int = _play_all()
	var clever: int = 0
	for slot: int in range(1, _layouts, 2):
		clever += 1 if _won[slot] != 0 else 0
	var half: float = float(_layouts) * 0.5
	var solved: String = _outcome(_def.solution_bricks, _def.solution_toys)
	var naive: String = _outcome(_def.naive_bricks, _def.naive_toys)
	var none: Array[Vector4i] = []
	print(
		(
			"%-12s hp %.2f  random %.1f%%  clever %.1f%%  solution %s  naive %s  nothing %s"
			% [
				_def.id,
				_hp,
				100.0 * float(wins - clever) / half,
				100.0 * float(clever) / half,
				solved,
				naive,
				_outcome(none, none),
			]
		)
	)


func _find(index: int) -> void:
	_hp = 1.0
	_make_layouts()
	_seeds = PackedInt32Array(range(_layouts))
	var steps: PackedStringArray = PackedStringArray()
	var winners: Array[PackedInt32Array] = []
	var chosen: int = -1
	var half: float = float(_layouts) * 0.5
	var easy: bool = index < PuzzleCatalog.FREE
	var flat: int = 0
	while flat < FLAT_STEPS and _play_all() > 0:
		var kept: PackedInt32Array = PackedInt32Array()
		var dumb: int = 0
		for slot: int in _seeds.size():
			if _won[slot] != 0:
				kept.append(_seeds[slot])
				dumb += 1 - _seeds[slot] % 2
		var share: float = 100.0 * float(dumb) / half
		var clever: float = 100.0 * float(kept.size() - dumb) / half
		steps.append("%.2f:%.1f/%.1f" % [_hp, share, clever])
		winners.append(kept)
		# Who throws the bugs back again and again hardly cares about their health.
		flat = flat + 1 if kept.size() == _seeds.size() and _hp > 4.0 else 0
		var rare: bool = share <= (EASY_SHARE if easy else SHARE)
		if chosen < 0 and rare and clever <= (EASY_CLEVER if easy else CLEVER):
			chosen = winners.size() - 1
		_seeds = kept
		_hp *= GROWTH
	print("== %s  health:random%%/clever%%  %s" % [_def.id, "  ".join(steps.slice(-9))])
	if chosen < 0:
		chosen = winners.size() - 1
	_hp = pow(GROWTH, chosen)
	print('"hp": %.2f,' % _hp)
	_print_rows("solution", winners[-1][0])
	var naive: int = _naive_seed(winners[chosen])
	if naive >= 0:
		_print_rows("naive", naive)


## A layout without much thought that uses everything, makes the longest way among its kind
## and still loses.
func _naive_seed(winning: PackedInt32Array) -> int:
	var best: int = -1
	var best_walk: int = 0
	for seed_value: int in range(0, _layouts, 2):
		var bricks: Array = _rows[seed_value][0]
		var toys: Array = _rows[seed_value][1]
		var full: bool = bricks.size() == _def.pieces.size() and toys.size() == _def.toys.size()
		if not full or winning.has(seed_value):
			continue
		var sim: TdPuzzleSim = TdPuzzleSim.new(_def)
		_put(sim, _rows[seed_value])
		if sim.path_now() > best_walk:
			best_walk = sim.path_now()
			best = seed_value
	return best


func _print_rows(label: String, seed_value: int) -> void:
	var sim: TdPuzzleSim = TdPuzzleSim.new(_def)
	_put(sim, _rows[seed_value])
	for part: int in 2:
		var rows: PackedStringArray = PackedStringArray()
		for row: Vector4i in _rows[seed_value][part]:
			rows.append("[%d, %d, %d, %d]" % [row.x, row.y, row.z, row.w])
		print('"%s_%s": [%s],' % [label, ["bricks", "toys"][part], ", ".join(rows)])
	print("    walk %d" % sim.path_now())
	_draw(sim)


func _play_all() -> int:
	_won.resize(_seeds.size())
	_won.fill(0)
	var group: int = WorkerThreadPool.add_group_task(_try, _seeds.size(), THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	return _won.count(1)


func _try(index: int) -> void:
	var sim: TdPuzzleSim = TdPuzzleSim.new(_def)
	sim.plan.puzzle_hp = _hp
	_put(sim, _rows[_seeds[index]])
	if _run(sim):
		_won[index] = 1


func _make_layouts() -> void:
	_rows.clear()
	for index: int in _layouts:
		_rows.append([])
	var group: int = WorkerThreadPool.add_group_task(_make, _layouts, THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)


func _make(index: int) -> void:
	_rows[index] = _random_layout(TdPuzzleSim.new(_def), index)


func _put(sim: TdPuzzleSim, rows: Array) -> void:
	var bricks: Array[Vector4i] = rows[0]
	var toys: Array[Vector4i] = rows[1]
	sim.apply_layout(bricks, toys)


func _run(sim: TdPuzzleSim) -> bool:
	sim.start_wave()
	while sim.phase == TdSim.Phase.WAVE and sim.ticks < 9000:
		sim.step()
		sim.events.clear()
	return sim.phase == TdSim.Phase.WON


func _outcome(bricks: Array[Vector4i], toys: Array[Vector4i]) -> String:
	var sim: TdPuzzleSim = TdPuzzleSim.new(_def)
	if not sim.apply_layout(bricks, toys):
		return "INVALID"
	return "wins" if _run(sim) else "loses"


## A random legal layout: bricks mostly on the path, toys where they see it. For odd seeds
## each step is the best of several tries.
func _random_layout(sim: TdPuzzleSim, seed_value: int) -> Array:
	var rng: SimRng = SimRng.new(seed_value * 7919 + 13)
	var clever: bool = seed_value % 2 == 1
	var bricks: Array[Vector4i] = []
	var toys: Array[Vector4i] = []
	var looks: int = rng.range_int(4, 40) if clever else 1
	while not sim.brick_offer.is_empty():
		var best: Vector4i = Vector4i(-1, 0, 0, 0)
		var best_walk: int = -1
		for look: int in looks * 10:
			var spot: Vector4i = _brick_spot(sim, rng)
			var walk: int = sim.path_after(spot.x, spot.y, Vector2i(spot.z, spot.w))
			if walk > best_walk:
				best_walk = walk
				best = spot
			if not clever and walk >= 0:
				break
		if best.x < 0:
			break
		var piece: int = _def.pieces.find(sim.brick_offer[best.x])
		sim.place_brick(best.x, best.y, Vector2i(best.z, best.w))
		bricks.append(Vector4i(piece, best.y, best.z, best.w))
	var free: Array[Vector2i] = []
	for index: int in TdGrid.SIZE:
		if sim.grid.brick[index] != 0:
			free.append(TdGrid.cell_of(index))
	looks = rng.range_int(2, 12) if clever else 1
	for entry: Vector2i in _def.toys:
		var best: Vector2i = Vector2i(-1, -1)
		var best_seen: int = 0
		for look: int in looks * 8:
			var cell: Vector2i = free[rng.pick_index(free.size())]
			var seen: int = _seen_path(sim, cell, ToyCatalog.reach(entry.x, entry.y))
			if seen > best_seen and sim.can_buy_toy(entry.x, cell):
				best_seen = seen
				best = cell
				if not clever:
					break
		if best_seen > 0 and sim.buy_toy(entry.x, best):
			toys.append(Vector4i(entry.x, entry.y, best.x, best.y))
	return [bricks, toys]


func _brick_spot(sim: TdPuzzleSim, rng: SimRng) -> Vector4i:
	var offer: int = rng.pick_index(sim.brick_offer.size())
	var rotation: int = rng.range_int(0, 3)
	var shape: Array[Vector2i] = BrickCatalog.cells(sim.brick_offer[offer].shape, rotation)
	var on: Vector2i = Vector2i(rng.range_int(0, 10), rng.range_int(0, 14))
	if rng.chance(0.75):
		var entry: int = sim.grid.open_entries[rng.pick_index(sim.grid.open_entries.size())]
		var path: PackedInt32Array = sim.grid.path_cells(entry)
		on = TdGrid.cell_of(path[rng.pick_index(path.size())])
	var origin: Vector2i = on - shape[rng.pick_index(shape.size())]
	return Vector4i(offer, rotation, origin.x, origin.y)


func _seen_path(sim: TdPuzzleSim, cell: Vector2i, reach: float) -> int:
	var seen: int = 0
	for entry: int in sim.grid.open_entries:
		for index: int in sim.grid.path_cells(entry):
			if Vector2(TdGrid.cell_of(index)).distance_to(Vector2(cell)) <= reach:
				seen += 1
	return seen


func _draw(sim: TdPuzzleSim) -> void:
	var path: Dictionary[int, bool] = {}
	for entry: int in sim.grid.open_entries:
		for index: int in sim.grid.path_cells(entry):
			path[index] = true
	for y: int in TdGrid.HEIGHT:
		var line: String = "    "
		for x: int in TdGrid.WIDTH:
			var cell: Vector2i = Vector2i(x, y)
			var index: int = TdGrid.index_of(cell)
			var tower: TdTower = sim.combat.tower_at(cell)
			if tower != null:
				line += ToyCatalog.IDS[tower.toy][0].to_upper()
			elif sim.grid.brick[index] != 0:
				line += "#" if _def.map[y][x] != "." else "%d" % sim.grid.brick[index]
			elif path.has(index):
				line += "*"
			else:
				line += "." if sim.grid.belt[index] == 0 else "="
		print(line)
