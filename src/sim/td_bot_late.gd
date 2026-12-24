class_name TdBotLate
extends RefCounted
## What the careful bots (TdBot) do in a long endless run: twelve toys, joined and exchanged.

## Coins kept for the twin of a toy before one is wound tighter.
const SAVE_FOR_TWIN: int = 350


## In an endless run with a full rug: what fits together is joined, and the toy that popped the
## fewest bugs makes room for a twin of the best one, which goes into it.
static func join_toys(bot: TdBot, sim: TdSim) -> void:
	if not sim.plan.endless:
		return
	for guard: int in EndlessTable.MOST_TOYS:
		var order: Array[TdTower] = _by_pops(sim)
		var best: TdTower = null
		for tower: TdTower in order:
			if TdJoin.partner(sim, tower) != null:
				sim.upgrade_toy(tower.cell, TdJoin.WAY)
				break
			if best == null and TdJoin.is_open(sim, tower):
				best = tower
		if best == null and order.size() == sim.combat.towers.size():
			return
		if order.size() > sim.combat.towers.size():
			continue
		var last: TdTower = order[-1]
		if (
			not TdJoin.is_full(sim)
			or last == best
			or last.joined > 0
			or not _can_pay(sim, best.toy)
		):
			return
		sim.sell_toy(last.cell)
		if not bot.buy(sim, bot.path_points(sim), best.toy):
			return
		var twin: TdTower = sim.combat.towers[-1]
		for level: int in ToyCatalog.MAX_LEVEL:
			sim.upgrade_toy(twin.cell, best.branch)


## Do the coins reach for a finished toy of this kind?
static func _can_pay(sim: TdSim, toy: int) -> bool:
	var price: int = sim.toy_price(toy)
	for level: int in ToyCatalog.MAX_LEVEL:
		price += sim.mods.price(ToyCatalog.upgrade_cost(toy, level))
	return sim.coins >= price


static func _by_pops(sim: TdSim) -> Array[TdTower]:
	var order: Array[TdTower] = sim.combat.towers.duplicate()
	var pops: PackedInt32Array = sim.combat.stats.pops
	order.sort_custom(
		func(a: TdTower, b: TdTower) -> bool:
			return pops[a.row] > pops[b.row] or (pops[a.row] == pops[b.row] and a.row < b.row)
	)
	return order
