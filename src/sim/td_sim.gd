class_name TdSim
extends RefCounted
## One run of a room: build the maze between waves, survive twenty waves.
## Pure rules: no nodes, no engine time, randomness only through SimRng.

enum Phase { BUILD, WAVE, WON, LOST }

const TICKS_PER_SECOND: int = 30
const START_COINS: int = 170
const START_LIVES: int = 20
const START_BRICK_PICKS: int = 2
const OFFER_SIZE: int = 3
const SKIP_COINS: int = 12
const STUD_CHANCE: float = 0.35
const COIN_STUD_PAYOUT: int = 6

var grid: TdGrid = TdGrid.new()
var events: TdEvents = TdEvents.new()
var rng: SimRng
var setup: RunSetup
var mods: RunMods = RunMods.new()
var enemies: TdEnemies
var combat: TdCombat

var run_seed: int = 0
var phase: Phase = Phase.BUILD
## The wave being fought, or during the build phase the wave that comes next.
var wave: int = 1
var waves_cleared: int = 0
var coins: int = START_COINS
var lives: int = START_LIVES
var ticks: int = 0
var coins_earned: int = 0
var brick_picks: int = START_BRICK_PICKS
var brick_offer: Array[BrickPiece] = []
var sticker_offer: Array[int] = []
var stickers: PackedInt32Array = PackedInt32Array()

## The last placed brick, its offer and the random state before it, for undo.
var _undo_cells: Array[Vector2i] = []
var _undo_offer: Array[BrickPiece] = []
var _undo_rng: int = 0
var _spawn_keys: Array[int] = []
var _spawn_kind: PackedInt32Array = PackedInt32Array()
var _spawn_entry: PackedInt32Array = PackedInt32Array()
var _spawn_next: int = 0
var _wave_ticks: int = 0
var _coin_fraction: float = 0.0


func _init(seed_value: int, run_setup: RunSetup = null) -> void:
	run_seed = seed_value
	rng = SimRng.new(seed_value)
	setup = run_setup if run_setup != null else RunSetup.new()
	enemies = TdEnemies.new(grid, events)
	combat = TdCombat.new(enemies, events, rng)
	combat.mods = mods
	_roll_bricks()


func is_over() -> bool:
	return phase == Phase.WON or phase == Phase.LOST


func needs_sticker() -> bool:
	return phase == Phase.BUILD and not sticker_offer.is_empty()


func can_place_bricks() -> bool:
	return phase == Phase.BUILD and sticker_offer.is_empty() and brick_picks > 0


func choose_sticker(index: int) -> bool:
	if not needs_sticker() or index < 0 or index >= sticker_offer.size():
		return false
	var sticker: int = sticker_offer[index]
	stickers.append(sticker)
	mods.apply(sticker)
	lives += mods.gift_lives
	brick_picks += mods.gift_brick_picks
	enemies.speed_mult = mods.enemy_speed_mult
	sticker_offer.clear()
	if brick_picks > 0 and brick_offer.is_empty():
		_roll_bricks()
	return true


func check_brick(offer: int, rotation: int, origin: Vector2i) -> TdGrid.Check:
	if offer < 0 or offer >= brick_offer.size():
		return TdGrid.Check.OUT_OF_BOUNDS
	return grid.check(brick_offer[offer].cells_at(rotation, origin))


## Shortest entry path if the piece were placed, -1 when it may not be placed.
func path_after(offer: int, rotation: int, origin: Vector2i) -> int:
	if check_brick(offer, rotation, origin) != TdGrid.Check.OK:
		return -1
	return grid.shortest_path(grid.field_with(brick_offer[offer].cells_at(rotation, origin)))


func place_brick(offer: int, rotation: int, origin: Vector2i) -> bool:
	if not can_place_bricks() or check_brick(offer, rotation, origin) != TdGrid.Check.OK:
		return false
	var piece: BrickPiece = brick_offer[offer]
	var cells: Array[Vector2i] = piece.cells_at(rotation, origin)
	_undo_cells = cells
	_undo_offer = brick_offer.duplicate()
	_undo_rng = rng.get_state()
	grid.place(cells, piece.color, piece.stud_cell, piece.stud)
	_use_pick()
	return true


## The last brick of this build phase can be taken back while no toy stands on it.
func can_undo_brick() -> bool:
	if phase != Phase.BUILD or needs_sticker() or _undo_cells.is_empty():
		return false
	for cell: Vector2i in _undo_cells:
		if combat.tower_at(cell) != null:
			return false
	return true


## Takes the last brick back: the same three pieces are offered again and the random
## state is restored, so undo cannot be used to reroll.
func undo_brick() -> bool:
	if not can_undo_brick():
		return false
	grid.clear_cells(_undo_cells)
	brick_offer = _undo_offer.duplicate()
	brick_picks += 1
	rng.set_state(_undo_rng)
	_undo_cells.clear()
	return true


## Passes on the offered bricks for a few coins.
func skip_brick() -> bool:
	if not can_place_bricks():
		return false
	_undo_cells.clear()
	_earn(SKIP_COINS)
	_use_pick()
	return true


func toy_price(toy: int) -> int:
	return mods.price(ToyCatalog.cost(toy))


func upgrade_price(tower: TdTower) -> int:
	var base: int = ToyCatalog.upgrade_cost(tower.toy, tower.level)
	return mods.price(base) if base > 0 else 0


func sell_value(tower: TdTower) -> int:
	if tower.fresh:
		return tower.spent
	return int(float(tower.spent) * ToyCatalog.SELL_FACTOR)


func can_buy_toy(toy: int, cell: Vector2i) -> bool:
	if is_over() or not setup.allows_toy(toy) or not grid.is_brick(cell):
		return false
	return combat.tower_at(cell) == null and coins >= toy_price(toy)


func buy_toy(toy: int, cell: Vector2i) -> bool:
	if not can_buy_toy(toy, cell):
		return false
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.cell = cell
	tower.spent = toy_price(toy)
	tower.fresh = phase == Phase.BUILD
	tower.boosted = grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	tower.cooldown = TdCombat.RETRY_TICKS
	coins -= tower.spent
	combat.add(tower)
	return true


func upgrade_toy(cell: Vector2i) -> bool:
	var tower: TdTower = combat.tower_at(cell)
	if tower == null or is_over():
		return false
	var price: int = upgrade_price(tower)
	if price <= 0 or coins < price:
		return false
	coins -= price
	tower.spent += price
	tower.level += 1
	return true


func sell_toy(cell: Vector2i) -> bool:
	var tower: TdTower = combat.tower_at(cell)
	if tower == null or is_over():
		return false
	coins += sell_value(tower)
	combat.remove(tower)
	return true


## Is the entry used by the wave that comes next (or is being fought)?
func entry_active(entry: int) -> bool:
	return WaveTable.uses_entry(wave, entry)


func start_wave() -> bool:
	if phase != Phase.BUILD or needs_sticker():
		return false
	while brick_picks > 0:
		skip_brick()
	_undo_cells.clear()
	for tower: TdTower in combat.towers:
		tower.fresh = false
		tower.cooldown = TdCombat.RETRY_TICKS
	_build_spawns()
	enemies.hp_mult = WaveTable.hp_scale(wave)
	enemies.speed_mult = mods.enemy_speed_mult
	phase = Phase.WAVE
	events.push(TdEvents.Kind.WAVE_STARTED, float(wave))
	return true


## Enemies of the current wave that have not entered the rug yet.
func enemies_waiting() -> int:
	return _spawn_keys.size() - _spawn_next


## Bugs of the current wave per EnemyCatalog.Kind that are walking or still to come.
func remaining_by_kind() -> PackedInt32Array:
	var left: PackedInt32Array = PackedInt32Array()
	left.resize(EnemyCatalog.COUNT)
	for index: int in range(_spawn_next, _spawn_keys.size()):
		left[_spawn_kind[_spawn_keys[index] & 4095]] += 1
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0:
			left[enemies.kind[slot]] += 1
	return left


func step() -> void:
	if phase != Phase.WAVE:
		return
	ticks += 1
	_wave_ticks += 1
	while _spawn_next < _spawn_keys.size() and _spawn_keys[_spawn_next] >> 12 <= _wave_ticks:
		var seq: int = _spawn_keys[_spawn_next] & 4095
		enemies.spawn_at_entry(_spawn_kind[seq], _spawn_entry[seq])
		_spawn_next += 1
	combat.step()
	enemies.step()
	if enemies.pending_bounty > 0:
		_earn_scaled(float(enemies.pending_bounty) * mods.coin_mult)
		enemies.pending_bounty = 0
	if enemies.pending_lives > 0:
		lives = maxi(lives - enemies.pending_lives, 0)
		enemies.pending_lives = 0
	if lives <= 0:
		phase = Phase.LOST
		events.push(TdEvents.Kind.LOST)
	elif enemies_waiting() == 0 and enemies.alive_count == 0:
		_clear_wave()


## Points for the leaderboard: progress first, then how cleanly it was done.
func score() -> int:
	var total: int = waves_cleared * 100 + enemies.kills
	if phase == Phase.WON:
		total += 500 + lives * 25
	return total


func to_dict() -> Dictionary:
	var tower_list: Array[Dictionary] = []
	for tower: TdTower in combat.towers:
		tower_list.append(tower.to_dict())
	var offer_list: Array[Dictionary] = []
	for piece: BrickPiece in brick_offer:
		offer_list.append(piece.to_dict())
	return {
		"seed": str(run_seed),
		"rng": str(rng.get_state()),
		"wave": wave,
		"coins": coins,
		"lives": lives,
		"ticks": ticks,
		"kills": enemies.kills,
		"coins_earned": coins_earned,
		"coin_fraction": _coin_fraction,
		"brick_picks": brick_picks,
		"brick_offer": offer_list,
		"sticker_offer": sticker_offer.duplicate(),
		"stickers": Array(stickers),
		"grid": grid.to_dict(),
		"towers": tower_list,
		"setup": setup.to_dict(),
	}


## Restores a run saved in its build phase. Returns null when the data is not usable.
static func from_dict(data: Dictionary) -> TdSim:
	if not data.has("seed") or not data.has("grid") or not data.has("wave"):
		return null
	var setup_data: Dictionary = SimJson.dict_of(data.get("setup"))
	var sim: TdSim = TdSim.new(SimJson.int_of(data.get("seed")), RunSetup.from_dict(setup_data))
	if not sim.grid.load_dict(SimJson.dict_of(data.get("grid"))):
		return null
	sim.wave = SimJson.int_of(data.get("wave"))
	if sim.wave < 1 or sim.wave > WaveTable.COUNT:
		return null
	sim.waves_cleared = sim.wave - 1
	sim.rng.set_state(SimJson.int_of(data.get("rng")))
	sim.coins = maxi(SimJson.int_of(data.get("coins")), 0)
	sim.lives = maxi(SimJson.int_of(data.get("lives")), 1)
	sim.ticks = maxi(SimJson.int_of(data.get("ticks")), 0)
	sim.enemies.kills = maxi(SimJson.int_of(data.get("kills")), 0)
	sim.coins_earned = maxi(SimJson.int_of(data.get("coins_earned")), 0)
	sim._coin_fraction = clampf(SimJson.float_of(data.get("coin_fraction")), 0.0, 1.0)
	sim.brick_picks = clampi(SimJson.int_of(data.get("brick_picks")), 0, 9)
	sim.brick_offer.clear()
	for raw: Variant in SimJson.array_of(data.get("brick_offer")):
		sim.brick_offer.append(BrickPiece.from_dict(SimJson.dict_of(raw)))
	if sim.brick_picks > 0 and sim.brick_offer.is_empty():
		sim._roll_bricks()
	sim.sticker_offer = SimJson.int_list(data.get("sticker_offer"), 0, StickerCatalog.COUNT - 1)
	for sticker: int in SimJson.int_list(data.get("stickers"), 0, StickerCatalog.COUNT - 1):
		sim.stickers.append(sticker)
	sim.mods = RunMods.from_stickers(sim.stickers)
	sim.combat.mods = sim.mods
	sim.enemies.speed_mult = sim.mods.enemy_speed_mult
	for raw: Variant in SimJson.array_of(data.get("towers")):
		var tower: TdTower = TdTower.from_dict(SimJson.dict_of(raw))
		var fits: bool = ToyCatalog.is_valid(tower.toy) and sim.grid.is_brick(tower.cell)
		if not fits or sim.combat.tower_at(tower.cell) != null:
			return null
		var at: int = TdGrid.index_of(tower.cell)
		tower.boosted = sim.grid.stud[at] == BrickCatalog.Stud.BOOST
		sim.combat.add(tower)
	return sim


func _use_pick() -> void:
	brick_picks -= 1
	brick_offer.clear()
	if brick_picks > 0:
		_roll_bricks()


func _roll_bricks() -> void:
	brick_offer.clear()
	for index: int in OFFER_SIZE:
		var shape: int = setup.shapes[rng.pick_index(setup.shapes.size())]
		var color: int = rng.range_int(0, BrickCatalog.COLOR_COUNT - 1)
		var stud: int = BrickCatalog.Stud.NONE
		var stud_cell: int = 0
		if not setup.studs.is_empty() and rng.chance(STUD_CHANCE):
			stud = setup.studs[rng.pick_index(setup.studs.size())]
			stud_cell = rng.pick_index(BrickCatalog.cell_count(shape))
		brick_offer.append(BrickPiece.create(shape, color, stud, stud_cell))


func _roll_stickers() -> void:
	sticker_offer.clear()
	var pool: Array[int] = []
	for sticker: int in setup.stickers:
		if not stickers.has(sticker):
			pool.append(sticker)
	rng.shuffle(pool)
	for index: int in mini(OFFER_SIZE, pool.size()):
		sticker_offer.append(pool[index])


func _build_spawns() -> void:
	_spawn_keys.clear()
	_spawn_kind.clear()
	_spawn_entry.clear()
	_spawn_next = 0
	_wave_ticks = 0
	for group: Array in WaveTable.groups(wave):
		var kind: int = group[0]
		var count: int = group[1]
		var interval: float = group[2]
		var delay: float = group[3]
		var entry: int = group[4]
		for index: int in count:
			var at_tick: int = int((delay + float(index) * interval) * float(TICKS_PER_SECOND)) + 1
			_spawn_keys.append((at_tick << 12) | _spawn_kind.size())
			_spawn_kind.append(kind)
			_spawn_entry.append(entry)
	_spawn_keys.sort()


func _clear_wave() -> void:
	waves_cleared = wave
	combat.clear_shots()
	var bonus: int = WaveTable.clear_bonus(wave) + mods.wave_bonus
	_earn(bonus)
	events.push(TdEvents.Kind.WAVE_CLEARED, float(wave), 0.0, 0.0, float(bonus))
	for index: int in TdGrid.SIZE:
		if grid.brick[index] != 0 and grid.stud[index] == BrickCatalog.Stud.COIN:
			_earn(COIN_STUD_PAYOUT)
			var cell: Vector2i = TdGrid.cell_of(index)
			events.push(
				TdEvents.Kind.STUD_COINS,
				0.0,
				float(cell.x) + 0.5,
				float(cell.y) + 0.5,
				float(COIN_STUD_PAYOUT)
			)
	if wave >= WaveTable.COUNT:
		phase = Phase.WON
		events.push(TdEvents.Kind.WON)
		return
	phase = Phase.BUILD
	if WaveTable.gives_sticker(wave):
		_roll_stickers()
	wave += 1
	brick_picks = 1
	_roll_bricks()


func _earn(amount: int) -> void:
	coins += amount
	coins_earned += amount


func _earn_scaled(amount: float) -> void:
	_coin_fraction += amount
	var whole: int = floori(_coin_fraction)
	_coin_fraction -= float(whole)
	_earn(whole)
