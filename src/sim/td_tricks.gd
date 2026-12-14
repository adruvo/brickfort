class_name TdTricks
extends RefCounted
## Toys that do not simply shoot: the surprise box swallows big bugs whole.


## Can the box swallow this bug, or at least bite it?
static func is_big(enemies: TdEnemies, slot: int) -> bool:
	return enemies.elite[slot] != 0 or EnemyCatalog.HP[enemies.kind[slot]] >= ToyCatalog.GULP_HP


## The bug with the most health left near the box, -1 when there is only small fry.
static func biggest(enemies: TdEnemies, from: Vector2, reach: float, flying: bool) -> int:
	var best: int = -1
	var most: float = 0.0
	var closest: float = 1.0e9
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or not is_big(enemies, slot):
			continue
		if enemies.target_cell[slot] < 0 and not flying:
			continue
		var gap: float = from.distance_squared_to(Vector2(enemies.x[slot], enemies.y[slot]))
		if gap > reach * reach:
			closest = minf(closest, gap)
		elif enemies.hp[slot] > most:
			most = enemies.hp[slot]
			best = slot
	enemies.nearest = sqrt(closest)
	return best


## The surprise box: gulp. Branch A throws everybody around it back, branch B spits confetti
## worth a share of the swallowed bug.
static func spring_box(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var from: Vector2 = tower.center()
	var flying: bool = combat.hits_flying(tower.toy)
	var target: int = biggest(enemies, from, combat.reach_of(tower), flying)
	if target < 0:
		return false
	var at: Vector2 = Vector2(enemies.x[target], enemies.y[target])
	var column: int = tower.variant()
	var kind: int = enemies.kind[target]
	var meal: float = enemies.max_hp[target]
	tower.aim = at
	events.push(TdEvents.Kind.FIRE, float(index), at.x, at.y)
	if EnemyCatalog.is_boss(kind):
		meal = combat.damage_of(tower)
		enemies.damage(target, meal, true)
	else:
		enemies.swallow(target)
		events.push(TdEvents.Kind.GULP, float(index), at.x, at.y, float(kind))
	var size: float = ToyCatalog.special(tower.toy, column)
	if tower.level == 0:
		return true
	if tower.branch == ToyCatalog.Branch.B:
		var wide: float = size * combat.mods.splash_mult()
		var bits: float = meal * ToyCatalog.CONFETTI_SHARE[column]
		enemies.damage_area(at.x, at.y, wide, bits, true, flying)
		events.push(TdEvents.Kind.BANG, 1.0, at.x, at.y, wide)
		return true
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or (enemies.target_cell[slot] < 0 and not flying):
			continue
		if from.distance_to(Vector2(enemies.x[slot], enemies.y[slot])) <= ToyCatalog.FLING_RADIUS:
			enemies.push_back(slot, size)
	return true
