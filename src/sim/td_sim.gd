class_name TdSim
extends RefCounted
## One run of a room: build the maze between waves, survive twenty waves.
## Pure rules: no nodes, no engine time, randomness only through SimRng.

enum Phase { BUILD, WAVE, WON, LOST }

const TICKS_PER_SECOND: int = 30
const START_COINS: int = 190
const START_LIVES: int = 20
const START_BRICK_PICKS: int = 2
const OFFER_SIZE: int = 3
const SKIP_COINS: int = 12
const STUD_CHANCE: float = 0.35
const COIN_STUD_PAYOUT: int = 6

var grid: TdGrid
var events: TdEvents = TdEvents.new()
var rng: SimRng
var setup: RunSetup
var mods: RunMods = RunMods.new()
var enemies: TdEnemies
var combat: TdCombat
## Which bugs come when: the normal run, the endless one, the weekly twists or a puzzle.
var plan: WavePlan

var run_seed: int = 0
## RoomCatalog.Room and the step of the difficulty ladder (0 is the normal game).
var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0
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

## The price tag sticker was used in this build phase.
var _tag_used: bool = false
var _leaked: bool = false
var _bosses: int = 0
## The last placed brick, its offer and the random state before it, for undo.
var _undo_cells: Array[Vector2i] = []
var _undo_offer: Array[BrickPiece] = []
var _undo_rng: int = 0
var _spawn_keys: Array[int] = []
var _spawn_kind: PackedInt32Array = PackedInt32Array()
var _spawn_entry: PackedInt32Array = PackedInt32Array()
var _spawn_next: int = 0
var _wave_ticks: int = 0


func _init(
	seed_value: int,
	run_setup: RunSetup = null,
	run_room: int = RoomCatalog.Room.BEDROOM,
	run_rung: int = 0,
	run_plan: WavePlan = null
) -> void:
	run_seed = seed_value
	plan = run_plan if run_plan != null else WavePlan.create(run_room, run_rung)
	plan.room = plan.room if RoomCatalog.is_valid(plan.room) else RoomCatalog.Room.BEDROOM
	plan.rung = clampi(plan.rung, 0, LadderCatalog.MAX)
	room = plan.room
	rung = plan.rung
	grid = TdGrid.new(room)
	_lay_belts()
	rng = SimRng.new(seed_value)
	setup = run_setup if run_setup != null else RunSetup.new()
	if plan.has(TwistCatalog.Twist.DRY):
		setup.toys[ToyCatalog.Toy.WATER] = false
	enemies = TdEnemies.new(grid, events)
	combat = TdCombat.new(enemies, events, grid)
	_use_mods(mods)
	lives = plan.start_lives()
	coins = plan.start_coins()
	brick_picks = plan.start_bricks()
	_roll_bricks()
	if plan.starts_with_sticker():
		_roll_stickers()


## Is this rule of the difficulty ladder on?
func has_rule(rule: LadderCatalog.Step) -> bool:
	return rung >= rule


## Did the belts turn around since the wave before this one?
func belts_just_turned() -> bool:
	if not grid.has_belts or wave < 2:
		return false
	return plan.belts_turned(wave) != plan.belts_turned(wave - 1)


## How many of this toy are left in a puzzle box, -1 when coins are the only limit.
func toys_left(_toy: int) -> int:
	return -1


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
	combat.refresh()
	lives += mods.gift_lives
	brick_picks += mods.gift_brick_picks
	sticker_offer.clear()
	if brick_picks > 0 and brick_offer.is_empty():
		_roll_bricks()
	return true


func check_brick(offer: int, rotation: int, origin: Vector2i) -> TdGrid.Check:
	if offer < 0 or offer >= brick_offer.size():
		return TdGrid.Check.OUT_OF_BOUNDS
	return grid.check(brick_offer[offer].cells_at(rotation, origin))


## The walk of the bugs now: the cheaper of the two entries, in steps of open floor.
func path_now() -> int:
	return grid.shortest_walk()


## The same walk if the piece were placed, -1 when it may not be placed.
func path_after(offer: int, rotation: int, origin: Vector2i) -> int:
	if check_brick(offer, rotation, origin) != TdGrid.Check.OK:
		return -1
	return grid.shortest_walk(grid.field_with(brick_offer[offer].cells_at(rotation, origin)))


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
	var base: float = float(ToyCatalog.cost(toy)) * mods.toy_mult
	if has_tag_discount():
		base *= StickerCatalog.PRICE_TAG_MULT
	return mods.price(roundi(base))


func can_afford(toy: int) -> bool:
	return coins >= toy_price(toy)


## The price tag sticker halves the first toy of every build phase.
func has_tag_discount() -> bool:
	return phase == Phase.BUILD and not _tag_used and mods.has(StickerCatalog.Sticker.PRICE_TAG)


func upgrade_price(tower: TdTower) -> int:
	var base: int = ToyCatalog.upgrade_cost(tower.toy, tower.level)
	return mods.price(base) if base > 0 else 0


func sell_value(tower: TdTower) -> int:
	if tower.fresh or mods.has(StickerCatalog.Sticker.MOVING_BOX):
		return tower.spent
	return int(float(tower.spent) * ToyCatalog.SELL_FACTOR)


func can_buy_toy(toy: int, cell: Vector2i) -> bool:
	if is_over() or not setup.allows_toy(toy) or not grid.is_brick(cell):
		return false
	return combat.tower_at(cell) == null and can_afford(toy)


func buy_toy(toy: int, cell: Vector2i) -> bool:
	if not can_buy_toy(toy, cell):
		return false
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.cell = cell
	tower.spent = toy_price(toy)
	tower.fresh = phase == Phase.BUILD
	tower.boosted = grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST
	_tag_used = _tag_used or phase == Phase.BUILD
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	tower.cooldown = TdCombat.RETRY_TICKS
	coins -= tower.spent
	combat.add(tower)
	return true


## The first upgrade picks the branch (ToyCatalog.Branch), the second one keeps it.
func upgrade_toy(cell: Vector2i, branch: int = ToyCatalog.Branch.A) -> bool:
	var tower: TdTower = combat.tower_at(cell)
	if tower == null or is_over():
		return false
	var price: int = upgrade_price(tower)
	if price <= 0 or coins < price:
		return false
	coins -= price
	tower.spent += price
	tower.level += 1
	if tower.level == 1:
		tower.branch = clampi(branch, ToyCatalog.Branch.A, ToyCatalog.Branch.B)
	combat.refresh()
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
	return plan.uses_entry(wave, entry)


func start_wave() -> bool:
	if phase != Phase.BUILD or needs_sticker():
		return false
	_leave_bricks()
	for tower: TdTower in combat.towers:
		tower.fresh = false
	combat.start_wave()
	_build_spawns()
	enemies.hp_mult = plan.hp_scale(wave)
	enemies.speed_mult = plan.speed_scale(wave)
	enemies.grip = plan.grip(wave)
	enemies.bounty_mult = plan.bounty_mult()
	enemies.boss_bounty = plan.boss_bounty(wave)
	enemies.guard_left = 1 if mods.has(StickerCatalog.Sticker.GUARD_DOG) else 0
	_leaked = false
	_bosses = 0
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
		_spawn(_spawn_kind[seq], _spawn_entry[seq], _spawn_next)
		_spawn_next += 1
	combat.step()
	enemies.step()
	if enemies.pending_bounty > 0:
		_earn(enemies.pending_bounty)
		enemies.pending_bounty = 0
	if enemies.pending_lives > 0:
		lives = maxi(lives - enemies.pending_lives, 0)
		_leaked = true
		enemies.pending_lives = 0
	if lives <= 0:
		phase = Phase.LOST
		events.push(TdEvents.Kind.LOST)
	elif enemies_waiting() == 0 and enemies.alive_count == 0:
		_clear_wave()


## Points for the leaderboard: progress first, then how cleanly it was done.
func score() -> int:
	var total: int = waves_cleared * (100 + rung * 10) + enemies.kills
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
		"room": RoomCatalog.IDS[room],
		"rung": rung,
		"plan": plan.to_dict(),
		"tag_used": _tag_used,
		"stats": combat.stats.to_dict(),
		"rng": str(rng.get_state()),
		"wave": wave,
		"coins": coins,
		"lives": lives,
		"ticks": ticks,
		"kills": enemies.kills,
		"boss_kills": enemies.boss_kills,
		"coins_earned": coins_earned,
		"leaked": Array(enemies.leaked),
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
	# Saves from before the second room have no room and no ladder step: the bedroom.
	var saved_room: int = RoomCatalog.room_of(str(data.get("room", RoomCatalog.IDS[0])))
	if saved_room < 0:
		return null
	var saved_plan: WavePlan = WavePlan.create(saved_room, SimJson.int_of(data.get("rung")))
	saved_plan.load_dict(SimJson.dict_of(data.get("plan")))
	var sim: TdSim = TdSim.new(
		SimJson.int_of(data.get("seed")), RunSetup.from_dict(setup_data), 0, 0, saved_plan
	)
	if not sim.grid.load_dict(SimJson.dict_of(data.get("grid"))):
		return null
	sim.wave = SimJson.int_of(data.get("wave"))
	if sim.wave < 1 or (not sim.plan.endless and sim.wave > WaveTable.COUNT):
		return null
	sim.waves_cleared = sim.wave - 1
	sim._lay_belts()
	sim._tag_used = data.get("tag_used") == true
	sim.rng.set_state(SimJson.int_of(data.get("rng")))
	sim.coins = maxi(SimJson.int_of(data.get("coins")), 0)
	sim.lives = maxi(SimJson.int_of(data.get("lives")), 1)
	sim.ticks = maxi(SimJson.int_of(data.get("ticks")), 0)
	sim.enemies.kills = maxi(SimJson.int_of(data.get("kills")), 0)
	sim.enemies.boss_kills = maxi(SimJson.int_of(data.get("boss_kills")), 0)
	var leaks: PackedInt32Array = SimJson.packed_ints(data.get("leaked"))
	for kind: int in mini(leaks.size(), EnemyCatalog.COUNT):
		sim.enemies.leaked[kind] = maxi(leaks[kind], 0)
	sim.coins_earned = maxi(SimJson.int_of(data.get("coins_earned")), 0)
	sim.brick_picks = clampi(SimJson.int_of(data.get("brick_picks")), 0, 9)
	sim.brick_offer.clear()
	for raw: Variant in SimJson.array_of(data.get("brick_offer")):
		sim.brick_offer.append(BrickPiece.from_dict(SimJson.dict_of(raw)))
	if sim.brick_picks > 0 and sim.brick_offer.is_empty():
		sim._roll_bricks()
	sim.sticker_offer = SimJson.int_list(data.get("sticker_offer"), 0, StickerCatalog.COUNT - 1)
	for sticker: int in SimJson.int_list(data.get("stickers"), 0, StickerCatalog.COUNT - 1):
		sim.stickers.append(sticker)
	sim._use_mods(RunMods.from_stickers(sim.stickers))
	sim.combat.adopt(sim.mods, RunStats.from_dict(SimJson.dict_of(data.get("stats"))))
	for raw: Variant in SimJson.array_of(data.get("towers")):
		var tower: TdTower = TdTower.from_dict(SimJson.dict_of(raw))
		var fits: bool = ToyCatalog.is_valid(tower.toy) and sim.grid.is_brick(tower.cell)
		if not fits or sim.combat.tower_at(tower.cell) != null:
			return null
		var at: int = TdGrid.index_of(tower.cell)
		tower.boosted = sim.grid.stud[at] == BrickCatalog.Stud.BOOST
		sim.combat.add(tower)
	return sim


func _use_mods(run_mods: RunMods) -> void:
	mods = run_mods
	if has_rule(LadderCatalog.Step.PRICES):
		mods.cost_mult = LadderCatalog.PRICES_MULT
	if plan.has(TwistCatalog.Twist.SALE):
		mods.toy_mult = TwistCatalog.SALE_MULT
	if plan.has(TwistCatalog.Twist.LONG_ARMS):
		mods.extra_reach = TwistCatalog.LONG_ARMS_CELLS
	combat.adopt(mods, combat.stats)


## Puts one bug of the wave on the rug, with the ladder rules for champions and guests.
func _spawn(kind: int, entry: int, order: int) -> void:
	var slot: int = enemies.spawn_at_entry(kind, entry)
	var every: int = plan.champion_every()
	if EnemyCatalog.is_boss(kind):
		if not plan.endless and wave < WaveTable.COUNT:
			enemies.max_hp[slot] *= LadderCatalog.GUEST_BOSS_HP[room]
		elif _bosses > 0:
			enemies.max_hp[slot] *= LadderCatalog.TWIN_BOSS_HP
		enemies.hp[slot] = enemies.max_hp[slot]
		_bosses += 1
	elif every > 0 and order % every == every - 1:
		enemies.make_champion(slot)


## Bricks that were not placed pay a few coins when the wave starts.
func _leave_bricks() -> void:
	while brick_picks > 0:
		skip_brick()
	_undo_cells.clear()


func _use_pick() -> void:
	brick_picks -= 1
	brick_offer.clear()
	if brick_picks > 0:
		_roll_bricks()


func _roll_bricks() -> void:
	brick_offer.clear()
	for index: int in _offer_size():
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
	for index: int in mini(_offer_size(), pool.size()):
		sticker_offer.append(pool[index])


func _build_spawns() -> void:
	_spawn_keys.clear()
	_spawn_kind.clear()
	_spawn_entry.clear()
	_spawn_next = 0
	_wave_ticks = 0
	for group: Array in plan.groups(wave):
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
	var bonus: int = _wave_bonus()
	_earn(bonus)
	if not _leaked and mods.has(StickerCatalog.Sticker.BAND_AID):
		lives += 1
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
	if wave == plan.last_wave():
		phase = Phase.WON
		events.push(TdEvents.Kind.WON)
		return
	phase = Phase.BUILD
	if plan.gives_sticker(wave):
		_roll_stickers()
	brick_picks = plan.bricks_after(wave)
	wave += 1
	_tag_used = false
	_lay_belts()
	_roll_bricks()


## Coins for a cleared wave, with the stickers that pay per wave.
func _wave_bonus() -> int:
	var bonus: float = plan.clear_bonus(wave)
	if mods.has(StickerCatalog.Sticker.PIGGY_BANK):
		var interest: float = float(coins) * StickerCatalog.PIGGY_BANK_SHARE
		bonus += minf(interest, float(StickerCatalog.PIGGY_BANK_MAX))
	if mods.has(StickerCatalog.Sticker.TREASURE_MAP):
		bonus += float(grid.shortest_path() * StickerCatalog.TREASURE_MAP_COINS)
	return int(bonus)


func _earn(amount: int) -> void:
	coins += amount
	coins_earned += amount


## Lays the belts for the current wave. They turn around a few times per run.
func _lay_belts() -> void:
	grid.set_belts(RoomCatalog.belts(room, run_seed, plan.belts_turned(wave)))


func _offer_size() -> int:
	return (
		LadderCatalog.SHORT_OFFER_SIZE if has_rule(LadderCatalog.Step.SHORT_OFFER) else OFFER_SIZE
	)
