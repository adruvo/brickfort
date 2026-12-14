class_name TdTricks
extends RefCounted
## Toys that do not simply shoot: the surprise box swallows big bugs whole, modelling clay
## lies in wait, the magnifying glass heats up and the train rides against the bugs.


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
		if enemies.air[slot] != 0 and not flying:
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
		if enemies.alive[slot] == 0 or (enemies.air[slot] != 0 and not flying):
			continue
		if from.distance_to(Vector2(enemies.x[slot], enemies.y[slot])) <= ToyCatalog.FLING_RADIUS:
			enemies.push_back(slot, size)
	return true


## Clay: a new lump on the way, as long as fewer than its number lie there.
static func lay_clay(combat: TdCombat, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	if combat.lumps.count_of(tower.row) >= ToyCatalog.extra(tower.toy, tower.variant()):
		return false
	var reach: float = combat.reach_of(tower)
	var cell: int = combat.tracks.free_cell(tower.center(), reach, combat.lumps)
	if cell < 0:
		return false
	combat.lumps.lay(cell, tower, combat.damage_of(tower), combat.mods.splash_mult())
	tower.aim = Vector2(TdGrid.cell_of(cell)) + Vector2(0.5, 0.5)
	events.push(TdEvents.Kind.FIRE, float(index), tower.aim.x, tower.aim.y)
	return true


## Lens: the light stays on one bug and gets hotter. Branch A splits it, branch B burns.
static func shine(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var from: Vector2 = tower.center()
	var reach: float = combat.reach_of(tower)
	var first: int = tower.lit[0] if not tower.lit.is_empty() else -1
	var same: bool = enemies.is_alive(first) and enemies.born_tick[first] == tower.lit_born
	if same:
		var gap: float = from.distance_to(Vector2(enemies.x[first], enemies.y[first]))
		same = gap <= reach + 0.3
	if not same:
		tower.heat = 0.0
		first = enemies.first_in_range(from.x, from.y, reach, true, true)
	tower.lit.clear()
	if first < 0:
		tower.lit_born = -1
		return false
	tower.lit.append(first)
	tower.lit_born = enemies.born_tick[first]
	for ray: int in ToyCatalog.extra(tower.toy, tower.variant()) - 1:
		var next: int = enemies.first_in_range(from.x, from.y, reach, true, true, 0, tower.lit)
		if next < 0:
			break
		tower.lit.append(next)
	tower.aim = Vector2(enemies.x[first], enemies.y[first])
	var ray_heat: float = lerpf(1.0, ToyCatalog.HEAT_MAX, tower.heat)
	var amount: float = combat.damage_of(tower) * ray_heat
	var burns: bool = tower.level > 0 and tower.branch == ToyCatalog.Branch.B
	for ray: int in tower.lit.size():
		var bug: int = tower.lit[ray]
		if burns:
			combat.fire.light(enemies, bug, amount * ToyCatalog.BURN_SHARE, tower.row)
		enemies.damage(bug, amount * (1.0 if ray == 0 else ToyCatalog.RAY_SHARE), true)
	var step_heat: float = ToyCatalog.cooldown(tower.toy, tower.variant()) / ToyCatalog.HEAT_SECONDS
	tower.heat = minf(tower.heat + step_heat, 1.0)
	if tower.shots % 5 == 0:
		events.push(TdEvents.Kind.FIRE, float(index), tower.aim.x, tower.aim.y)
	return true


## Train: off it goes when somebody walks on the stretch it can reach.
static func send_train(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var reach: float = combat.reach_of(tower)
	var cell: int = combat.tracks.send(enemies, tower, reach, combat.damage_of(tower))
	if cell < 0:
		return false
	tower.aim = Vector2(TdGrid.cell_of(cell)) + Vector2(0.5, 0.5)
	events.push(TdEvents.Kind.FIRE, float(index), tower.aim.x, tower.aim.y)
	return true
