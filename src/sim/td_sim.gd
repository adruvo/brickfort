class_name TdSim
extends RefCounted
## One run of a room: build the maze between waves, survive twenty waves.
## Pure rules: no nodes, no engine time, randomness only through SimRng.

enum Phase { BUILD, WAVE, WON, LOST }
## Why a brick left the rug: the player lifted it, a woodworm gnawed it out, the room pushed it out.
enum Gone { LIFTED, GNAWED, PUSHED }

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
## The bugs of the wave under way that still have to come.
var queue: SpawnQueue = SpawnQueue.new()
## The cards of the evening: two on the table, one that is played.
var cards: TdCards = TdCards.new()
## The finger of the player.
var flicks: TdFlick = TdFlick.new()
var rng: SimRng
var setup: RunSetup
var mods: RunMods = RunMods.new()
var enemies: TdEnemies
var combat: TdCombat
## The toys a long night brought along.
var suitcase: TdSuitcase = TdSuitcase.new()
## The maze that moves: the hand on a brick that lies, the woodworms, and the bricks that came off
## the rug with their toys (the first ones of the next build phase).
var lift: TdLift = TdLift.new()
var worms: TdWorm = TdWorm.new()
var loose: Array[LooseBrick] = []
var undo: TdUndo = TdUndo.new()
## Which bugs come when: the normal run, the endless one, the weekly twists, a night or a puzzle.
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
## The first of the two stickers the photograph gives was picked.
var _picked_one: bool = false
var _leaked: bool = false
## The blanket sticker saved the toy box once.
var _blanket_used: bool = false
var _bosses: int = 0
var _wave_ticks: int = 0
## Ticks until a kicked wagon arrives at its next stop, 0 when it stands.
var _wagon_ticks: int = 0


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
	grid.set_pipe(RoomCatalog.pipe(room, run_seed))
	_lay_floor()
	rng = SimRng.new(seed_value)
	setup = run_setup if run_setup != null else RunSetup.new()
	if plan.has(TwistCatalog.Twist.DRY):
		setup.toys[ToyCatalog.Toy.WATER] = false
	if setup.cards:
		plan.evening = Evening.deal(plan, run_seed, setup.knows_room)
	enemies = TdEnemies.new(grid, events)
	combat = TdCombat.new(enemies, events, grid)
	_use_mods(mods)
	lives = KeepsakeCatalog.lives(setup.keepsake, plan.start_lives())
	coins = plan.start_coins()
	brick_picks = plan.start_bricks()
	_roll_bricks()
	if plan.starts_with_sticker():
		_roll_stickers()
	cards.lay(self)


## Is this rule of the difficulty ladder on?
func has_rule(rule: LadderCatalog.Step) -> bool:
	return rung >= rule


## Did the belts turn around since the wave before this one?
func belts_just_turned() -> bool:
	if not grid.has_belts or wave < 2:
		return false
	return plan.belts_turned(wave) != plan.belts_turned(wave - 1)


## How many of this toy are left in a puzzle box or a suitcase, -1 when only coins count.
func toys_left(toy: int) -> int:
	var packed: int = suitcase.count(toy)
	return packed if packed > 0 else -1


func is_over() -> bool:
	return phase == Phase.WON or phase == Phase.LOST


func needs_sticker() -> bool:
	return phase == Phase.BUILD and not sticker_offer.is_empty()


func can_place_bricks() -> bool:
	return phase == Phase.BUILD and not cards.is_choosing(self) and brick_picks > 0


func choose_sticker(index: int) -> bool:
	if not needs_sticker() or index < 0 or index >= sticker_offer.size():
		return false
	var sticker: int = sticker_offer[index]
	stickers.append(sticker)
	mods.apply(sticker)
	combat.refresh()
	lives += mods.gift_lives
	brick_picks += mods.gift_brick_picks
	sticker_offer.remove_at(index)
	_picked_one = setup.keepsake == KeepsakeCatalog.Keepsake.PHOTO and not _picked_one
	if not _picked_one:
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
	var back: LooseBrick = loose.pop_front()
	undo.placed(self, cells, back)
	grid.place(cells, piece.color, piece.stud_cell, piece.stud)
	if back != null:
		back.seat(self, cells)
	_use_pick()
	cards.act.lay(self)
	return true


## The last act of this build phase can be taken back (TdUndo).
func can_undo_brick() -> bool:
	return undo.is_open(self)


func undo_brick() -> bool:
	return undo.back(self)


## Passes on the offered bricks for a few coins.
func skip_brick() -> bool:
	if not can_place_bricks():
		return false
	undo.forget()
	_earn(mods.skip_coins())
	if not loose.is_empty():
		var left: LooseBrick = loose.pop_front()
		coins += left.worth()
	_use_pick()
	return true


func toy_price(toy: int) -> int:
	if suitcase.count(toy) > 0:
		return 0
	var base: float = float(ToyCatalog.cost(toy)) * mods.toy_mult
	if has_tag_discount():
		base *= StickerCatalog.PRICE_TAG_MULT
	return mods.price(roundi(base))


## Can one more of this toy be had now? With the glass marble only two of a kind may stand, in an
## endless run only so many toys.
func can_afford(toy: int) -> bool:
	return coins >= toy_price(toy) and not combat.kind_is_full(toy) and not TdJoin.is_full(self)


## The price tag sticker halves the first toy of every build phase.
func has_tag_discount() -> bool:
	return phase == Phase.BUILD and not _tag_used and mods.has(StickerCatalog.Sticker.PRICE_TAG)


func upgrade_price(tower: TdTower) -> int:
	var base: float = float(ToyCatalog.upgrade_cost(tower.toy, tower.level))
	if plan.endless and tower.level >= ToyCatalog.MAX_LEVEL:
		# A drum only sets the pace of others, there is nothing in it to wind.
		base = 0.0 if ToyCatalog.is_support(tower.toy) else EndlessTable.turn_cost(tower.turns)
	base *= mods.upgrade_mult
	if mods.has(StickerCatalog.Sticker.COUPON):
		base *= StickerCatalog.COUPON_MULT
	return mods.price(roundi(base)) if base > 0.0 else 0


func sell_value(tower: TdTower) -> int:
	if tower.fresh or mods.has(StickerCatalog.Sticker.MOVING_BOX):
		return tower.spent
	return int(float(tower.spent) * ToyCatalog.SELL_FACTOR)


func can_buy_toy(toy: int, cell: Vector2i) -> bool:
	if is_over() or not setup.allows_toy(toy) or not grid.is_brick(cell):
		return false
	return combat.tower_at(cell) == null and can_afford(toy) and not TdKit.is_open(self)


func buy_toy(toy: int, cell: Vector2i) -> bool:
	if not can_buy_toy(toy, cell):
		return false
	var tower: TdTower = suitcase.take(toy)
	if tower == null:
		tower = TdTower.new()
		tower.spent = toy_price(toy)
		_tag_used = _tag_used or phase == Phase.BUILD
	tower.toy = toy
	tower.cell = cell
	tower.fresh = phase == Phase.BUILD
	tower.boosted = grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	tower.cooldown = TdCombat.RETRY_TICKS
	coins -= tower.spent
	combat.add(tower)
	return true


## The first upgrade picks the branch (ToyCatalog.Branch), the second one keeps it. In an endless
## run a finished toy is wound tighter instead, or joined with another one (TdJoin.WAY).
func upgrade_toy(cell: Vector2i, branch: int = ToyCatalog.Branch.A) -> bool:
	var tower: TdTower = combat.tower_at(cell)
	if tower == null or is_over():
		return false
	if branch == TdJoin.WAY:
		return TdJoin.join(self, tower)
	var price: int = upgrade_price(tower)
	if price <= 0 or coins < price:
		return false
	coins -= price
	tower.spent += price
	if tower.level >= ToyCatalog.MAX_LEVEL:
		tower.turns += 1
		combat.refresh()
		return true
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
	suitcase.take_back(tower)
	combat.remove(tower)
	return true


## Is the entry used by the wave that comes next (or is being fought)?
func entry_active(entry: int) -> bool:
	return cards.act.opened_hole() == entry or plan.uses_entry(wave, entry)


## The floor is not what it was a moment ago, or a hole opened: trains, toys and bugs whose next
## cell is a brick now have to know. Call it after every change of the grid in a wave.
func floor_changed() -> void:
	combat.pairs.pots.ask_again(enemies)
	for slot: int in enemies.count:
		var target: int = enemies.target_cell[slot]
		if enemies.alive[slot] != 0 and target >= 0 and grid.dist[target] < 0:
			enemies.target_cell[slot] = grid.floor_near(enemies.x[slot], enemies.y[slot])
	combat.tracks.reroute(grid, _holes(), plan.somebody_walks_ahead(wave))
	combat.refresh()


func start_wave() -> bool:
	if phase != Phase.BUILD or cards.is_choosing(self) or TdKit.is_open(self):
		return false
	TdDeed.judge(self)
	_leave_bricks()
	coins = maxi(coins - TdCards.fee(self), 0)
	for tower: TdTower in combat.towers:
		tower.fresh = false
	if mods.has(StickerCatalog.Sticker.SCRAPED_KNEE):
		var first: int = KeepsakeCatalog.lives(setup.keepsake, plan.start_lives())
		var lost: float = float(maxi(first - lives, 0)) * StickerCatalog.KNEE_STEP
		mods.courage = minf(lost, StickerCatalog.KNEE_MAX)
	_wagon_ticks = 0
	enemies.wagon_kicks = 0
	combat.start_wave(_holes(), plan.somebody_walks_ahead(wave))
	queue.fill(plan.groups(wave), TICKS_PER_SECOND)
	enemies.loads.known = plan.known
	enemies.loads.pack(plan.luggage(wave), queue.waiting())
	flicks.start_wave()
	_wave_ticks = 0
	enemies.hp_mult = plan.hp_scale(wave) * plan.evening.health(wave)
	enemies.speed_mult = plan.speed_scale(wave)
	enemies.grip = plan.grip(wave)
	enemies.bounty_mult = plan.bounty_mult()
	enemies.boss_bounty = plan.boss_bounty(wave)
	enemies.guard_left = 1 if mods.has(StickerCatalog.Sticker.GUARD_DOG) else 0
	_leaked = false
	_bosses = 0
	cards.failed = false
	cards.act.start(self)
	worms.start(self)
	phase = Phase.WAVE
	events.push(TdEvents.Kind.WAVE_STARTED, float(wave))
	return true


## Enemies of the current wave that have not entered the rug yet.
func enemies_waiting() -> int:
	return queue.waiting()


func step() -> void:
	if phase != Phase.WAVE:
		return
	ticks += 1
	_wave_ticks += 1
	while queue.is_due(_wave_ticks):
		var order: int = queue.next
		var bug: Vector2i = queue.take()
		_spawn(bug.x, bug.y, order)
	enemies.last_few = enemies_waiting() == 0 and enemies.alive_count <= StickerCatalog.BROOM_BUGS
	flicks.step()
	combat.step()
	if combat.pairs.pots.floor_moved:
		combat.pairs.pots.floor_moved = false
		floor_changed()
	enemies.step()
	cards.act.step(self)
	worms.step(self)
	if enemies.wagon_kicks > 0:
		_roll_wagon()
	if enemies.pending_bounty > 0:
		_earn(enemies.pending_bounty)
		enemies.pending_bounty = 0
	if enemies.pending_lives > 0:
		lives = maxi(lives - enemies.pending_lives, 0)
		_leaked = true
		cards.failed = true
		enemies.pending_lives = 0
		if lives <= 0 and not _blanket_used and mods.has(StickerCatalog.Sticker.BLANKET):
			_blanket_used = true
			lives = StickerCatalog.BLANKET_LIVES
			events.push(TdEvents.Kind.RESCUE, float(lives))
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
	return RunSave.to_dict(self)


## Restores a run saved in its build phase. Returns null when the data is not usable.
static func from_dict(data: Dictionary) -> TdSim:
	return RunSave.load(data)


func _use_mods(run_mods: RunMods) -> void:
	mods = run_mods
	if has_rule(LadderCatalog.Step.PRICES):
		mods.cost_mult = LadderCatalog.PRICES_MULT
	if plan.has(TwistCatalog.Twist.SALE):
		mods.toy_mult = TwistCatalog.SALE_MULT
	if plan.has(TwistCatalog.Twist.LONG_ARMS):
		mods.extra_reach = TwistCatalog.LONG_ARMS_CELLS
	mods.carry(setup.keepsake)
	combat.adopt(mods, combat.stats)


## Holes the bugs of this wave come out of.
func _holes() -> Array[int]:
	var holes: Array[int] = []
	for entry: int in grid.open_entries:
		if entry_active(entry):
			holes.append(entry)
	return holes


## The dung beetle kicked the wagon: a moment later the toy box stands on its next stop, and
## who was there rolls back. The next build phase puts it where it belongs.
func _roll_wagon() -> void:
	if grid.stops.is_empty():
		enemies.wagon_kicks = 0
		return
	_wagon_ticks += 1
	if _wagon_ticks < int(EnemyCatalog.WAGON_SECONDS * float(TICKS_PER_SECOND)):
		return
	_wagon_ticks = 0
	enemies.wagon_kicks -= 1
	grid.set_stops(grid.stops, grid.stop + 1)
	floor_changed()
	var at: Vector2 = Vector2(grid.goal) + Vector2(0.5, 0.5)
	TdAreas.make_room(enemies, at, EnemyCatalog.WAGON_RADIUS, EnemyCatalog.WAGON_PUSH)
	events.push(TdEvents.Kind.ROLLED, 0.0, at.x, at.y)


## Puts one bug of the wave on the rug, with the ladder rules for champions and guests.
func _spawn(kind: int, entry: int, order: int) -> void:
	var slot: int = enemies.spawn_at_entry(kind, entry)
	enemies.loads.give(enemies, grid, slot, order)
	cards.spawned(self, slot)
	worms.spawned(self, slot, entry)
	var every: int = plan.champion_every()
	if EnemyCatalog.is_boss(kind):
		if plan.boss_is_guest(wave):
			enemies.max_hp[slot] *= LadderCatalog.GUEST_BOSS_HP[room]
		elif _bosses > 0:
			enemies.max_hp[slot] *= LadderCatalog.TWIN_BOSS_HP[room]
		enemies.hp[slot] = enemies.max_hp[slot]
		_bosses += 1
		var door: Vector2i = grid.entries[entry]
		events.push(TdEvents.Kind.BOSS_IN, float(kind), float(door.x) + 0.5, float(door.y) + 0.5)
	elif every > 0 and order % every == every - 1 and not EnemyCatalog.is_single(kind):
		TdHabits.make_champion(enemies, slot)


## Bricks that were not placed pay a few coins when the wave starts.
func _leave_bricks() -> void:
	while brick_picks > 0:
		skip_brick()
	undo.forget()


func _use_pick() -> void:
	brick_picks -= 1
	brick_offer.clear()
	if brick_picks > 0:
		_roll_bricks()


func _roll_bricks() -> void:
	brick_offer.clear()
	if not loose.is_empty():
		brick_offer.append(loose[0].piece)
		return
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
	_picked_one = false
	var pool: Array[int] = []
	for sticker: int in setup.stickers:
		if not stickers.has(sticker):
			pool.append(sticker)
	rng.shuffle(pool)
	for index: int in mini(_offer_size(), pool.size()):
		sticker_offer.append(pool[index])


func _clear_wave() -> void:
	waves_cleared = wave
	cards.act.finish(self)
	combat.clear_shots()
	combat.grow_up()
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
	brick_picks = plan.bricks_after(wave) + enemies.loads.bricks
	if setup.keepsake == KeepsakeCatalog.Keepsake.BUCKET:
		brick_picks += KeepsakeCatalog.BUCKET_BRICKS
	enemies.loads.bricks = 0
	cards.pay(self)
	wave += 1
	_tag_used = false
	lift.used = 0
	TdMoves.move(self)
	brick_picks += loose.size()
	_lay_floor()
	cards.lay(self)
	_roll_bricks()


## Coins for a cleared wave, with the stickers that pay per wave.
func _wave_bonus() -> int:
	var bonus: float = plan.clear_bonus(wave)
	if setup.keepsake == KeepsakeCatalog.Keepsake.BUCKET:
		bonus *= KeepsakeCatalog.BUCKET_BONUS
	if mods.has(StickerCatalog.Sticker.PIGGY_BANK):
		var interest: float = float(coins) * StickerCatalog.PIGGY_BANK_SHARE
		bonus += minf(interest, float(StickerCatalog.PIGGY_BANK_MAX))
	if mods.has(StickerCatalog.Sticker.TREASURE_MAP):
		bonus += float(grid.shortest_path() * StickerCatalog.TREASURE_MAP_COINS)
	return int(bonus)


func _earn(amount: int) -> void:
	coins += amount
	coins_earned += amount


## Lays the belts and puts the toy box where it stands in the current wave.
func _lay_floor() -> void:
	grid.set_belts(RoomCatalog.belts(room, run_seed, plan.belts_turned(wave)))
	grid.set_stops(RoomCatalog.stops(room, run_seed), plan.box_moves(wave))
	TdMoves.lay(grid, plan, run_seed, wave)


func _offer_size() -> int:
	return (
		LadderCatalog.SHORT_OFFER_SIZE if has_rule(LadderCatalog.Step.SHORT_OFFER) else OFFER_SIZE
	)
