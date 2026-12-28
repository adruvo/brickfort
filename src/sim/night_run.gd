class_name NightRun
extends RefCounted
## The way through a long night: the first room, what the stairs offer after it, and the next room
## with what goes along (docs/night.md).


static func start(night_seed: int, night: int, setup: RunSetup, soft: int = 0) -> TdSim:
	return TdSim.new(night_seed, setup, 0, 0, NightPlan.of(night_seed, night, 0, soft))


static func plan_of(sim: TdSim) -> NightPlan:
	return sim.plan as NightPlan


## Was a room held, with another one to come?
static func goes_on(sim: TdSim) -> bool:
	var plan: NightPlan = plan_of(sim)
	return plan != null and sim.phase == TdSim.Phase.WON and not plan.is_last_room()


## Rooms held so far in this night.
static func rooms_held(sim: TdSim) -> int:
	var plan: NightPlan = plan_of(sim)
	return plan.leg + int(sim.phase == TdSim.Phase.WON)


## The rooms behind the doors on the stairs: two, or the last one that is left.
static func doors(sim: TdSim) -> Array[int]:
	var plan: NightPlan = plan_of(sim)
	return plan.route.slice(plan.leg + 1, plan.leg + (2 if plan.is_short() else 3))


## The room behind a door, as it will be when it is taken. The other one comes after it.
static func behind(sim: TdSim, door: int = 0) -> NightPlan:
	var plan: NightPlan = plan_of(sim)
	var onward: NightPlan = NightPlan.of(plan.night_seed, plan.night, plan.leg + 1, plan.soft)
	onward.whims_known = plan.whims_known
	var way: Array[int] = plan.route.duplicate()
	way.insert(onward.leg, way.pop_at(onward.leg + clampi(door, 0, doors(sim).size() - 1)))
	onward.take(way)
	return onward


## The toys the bugs of the next room know: the ones that did the most in the last rooms.
static func known_next(sim: TdSim) -> Array[int]:
	var plan: NightPlan = plan_of(sim)
	var known: Array[int] = plan.known.duplicate()
	var stats: RunStats = sim.combat.stats
	var dealt: PackedFloat64Array = PackedFloat64Array()
	dealt.resize(ToyCatalog.COUNT)
	var best: int = 0
	for row: int in range(plan.first_row, stats.toy.size()):
		dealt[stats.toy[row]] += stats.damage[row]
	for toy: int in ToyCatalog.COUNT:
		best = toy if dealt[toy] > dealt[best] else best
	if dealt[best] > 0.0:
		known.erase(best)
		known.append(best)
	return known.slice(-StairsCatalog.known(plan.leg + 1))


## The toy from the shelf that lies on these stairs, -1 when all that are owned came along.
static func shelf_toy(sim: TdSim) -> int:
	var shelf: Array[int] = sim.setup.shelf
	return shelf[_dice(sim).pick_index(shelf.size())] if not shelf.is_empty() else -1


## The two things on the stairs (StairsCatalog.Thing).
static func things(sim: TdSim) -> Array[int]:
	var pool: Array[int] = [
		StairsCatalog.Thing.CRACKERS, StairsCatalog.Thing.JAM, StairsCatalog.Thing.MUSIC
	]
	if not known_next(sim).is_empty():
		pool.append(StairsCatalog.Thing.DOOR)
	if best_brick(sim) != null:
		pool.append(StairsCatalog.Thing.TOWER)
	if shelf_toy(sim) >= 0:
		pool.append(StairsCatalog.Thing.SHELF)
	# Not the thing that just helped, and one that goes to the bugs beside one for the hand.
	pool.erase(plan_of(sim).thing)
	_dice(sim).shuffle(pool)
	var loads: Array[int] = pool.filter(_is_luggage)
	var hand: Array[int] = pool.filter(func(thing: int) -> bool: return not _is_luggage(thing))
	return hand.slice(0, 1) + loads.slice(0, StairsCatalog.OFFER - mini(hand.size(), 1))


## The brick whose toys are worth the most, null when no toy stands on a brick out of the box.
static func best_brick(sim: TdSim) -> LyingBrick:
	var best: LyingBrick = null
	var most: int = 0
	var seen: Array[int] = []
	for tower: TdTower in sim.combat.towers:
		var lying: LyingBrick = LyingBrick.at(sim.grid, tower.cell)
		if lying == null or seen.has(lying.id):
			continue
		seen.append(lying.id)
		var worth: int = 0
		for toy: TdTower in riders(sim, lying):
			worth += ToyCatalog.cost(toy.toy) * (toy.level + 1)
		if worth > most:
			most = worth
			best = lying
	return best


## The toys that stand on a brick.
static func riders(sim: TdSim, lying: LyingBrick) -> Array[TdTower]:
	var toys: Array[TdTower] = []
	for cell: Vector2i in lying.cells:
		if sim.combat.tower_at(cell) != null:
			toys.append(sim.combat.tower_at(cell))
	return toys


## The next room. packed: the toys of this one that fit into the suitcase, door: which of doors(),
## thing: the StairsCatalog.Thing that goes along.
static func next(
	sim: TdSim, packed: Array[TdTower], door: int = 0, thing: int = StairsCatalog.Thing.NONE
) -> TdSim:
	var plan: NightPlan = plan_of(sim)
	var onward: NightPlan = behind(sim, door)
	onward.thing = thing
	onward.known = known_next(sim)
	onward.stranger = plan.stranger
	onward.first_row = sim.combat.stats.toy.size()
	var setup: RunSetup = RunSetup.from_dict(sim.setup.to_dict())
	if thing == StairsCatalog.Thing.DOOR:
		onward.known.clear()
	if thing == StairsCatalog.Thing.SHELF:
		var toy: int = shelf_toy(sim)
		setup.toys[toy] = true
		setup.shelf.erase(toy)
	var after: TdSim = TdSim.new(plan.night_seed + onward.leg * 7919, setup, 0, 0, onward)
	_hand_on(sim, after)
	var going: Array[TdTower] = packed.duplicate()
	if thing == StairsCatalog.Thing.TOWER:
		for rider: TdTower in _carry_brick(sim, after):
			going.erase(rider)
	for tower: TdTower in going.slice(0, plan.pack()):
		after.suitcase.pack(tower)
	return after


## The toys on the rug, the ones that are worth the most first.
static func by_worth(sim: TdSim) -> Array[TdTower]:
	var order: Array[TdTower] = sim.combat.towers.duplicate()
	order.sort_custom(
		func(a: TdTower, b: TdTower) -> bool:
			var more: int = a.level * 1000 + a.age - b.level * 1000 - b.age
			more = more if more != 0 else ToyCatalog.cost(a.toy) - ToyCatalog.cost(b.toy)
			return more > 0 or (more == 0 and a.row < b.row)
	)
	return order


static func _is_luggage(thing: int) -> bool:
	return StairsCatalog.luggage(thing).y > 0


static func _dice(sim: TdSim) -> SimRng:
	var plan: NightPlan = plan_of(sim)
	return SimRng.new(SimRng.seed_from_string("stairs-%d-%d" % [plan.night_seed, plan.leg]))


## Puts the best brick with its toys in front of the first build phase. Returns the toys on it.
static func _carry_brick(sim: TdSim, after: TdSim) -> Array[TdTower]:
	var lying: LyingBrick = best_brick(sim)
	var toys: Array[TdTower] = riders(sim, lying)
	var loose: LooseBrick = LooseBrick.new()
	loose.piece = lying.piece
	for tower: TdTower in toys:
		loose.toys.append(TdSuitcase.copy_of(tower, tower.level))
		loose.seats.append(lying.cells.find(tower.cell))
	after.loose.append(loose)
	after.brick_picks += 1
	after._roll_bricks()
	return toys


## Hearts, stickers and what was counted go along; coins and bricks stay behind.
static func _hand_on(sim: TdSim, after: TdSim) -> void:
	after.lives = sim.lives + NightCatalog.LIVES
	after.stickers = sim.stickers.duplicate()
	after._use_rules()
	after.combat.adopt(after.rules, sim.combat.stats)
	after.enemies.kills = sim.enemies.kills
	after.enemies.boss_kills = sim.enemies.boss_kills
	after.coins_earned = sim.coins_earned
	after.ticks = sim.ticks
	after.cards.kept = sim.cards.kept
	after._roll_stickers()
