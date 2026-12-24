class_name NightRun
extends RefCounted
## The way through a long night: the first room, and the next one with what goes along.


static func start(night_seed: int, night: int, setup: RunSetup) -> TdSim:
	return TdSim.new(night_seed, setup, 0, 0, NightPlan.of(night_seed, night, 0))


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


## The next room. packed: the toys of this one that fit into the suitcase.
static func next(sim: TdSim, packed: Array[TdTower]) -> TdSim:
	var plan: NightPlan = plan_of(sim)
	var leg: int = plan.leg + 1
	var onward: NightPlan = NightPlan.of(plan.night_seed, plan.night, leg)
	var after: TdSim = TdSim.new(plan.night_seed + leg * 7919, sim.setup, 0, 0, onward)
	_hand_on(sim, after)
	for tower: TdTower in packed.slice(0, NightCatalog.PACK):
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


## Hearts, stickers and what was counted go along; coins and bricks stay behind.
static func _hand_on(sim: TdSim, after: TdSim) -> void:
	after.lives = sim.lives + NightCatalog.LIVES
	after.stickers = sim.stickers.duplicate()
	after._blanket_used = sim._blanket_used
	after._use_mods(RunMods.from_stickers(after.stickers))
	after.combat.adopt(after.mods, sim.combat.stats)
	after.enemies.kills = sim.enemies.kills
	after.enemies.boss_kills = sim.enemies.boss_kills
	after.coins_earned = sim.coins_earned
	after.ticks = sim.ticks
	after.dares.kept = sim.dares.kept
	after._roll_stickers()
