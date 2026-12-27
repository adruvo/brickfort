class_name TdTricks
extends RefCounted
## Toys that do not simply shoot: the surprise box throws bugs back, modelling clay lies
## in wait, the magnifying glass heats up, the train rides against the bugs, paint makes every
## hit count more, the nesting doll grows with the waves and the frog swallows who is weak.

## The toys that do one of these tricks.
const KNOWN: Array[int] = [
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.PAINT,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.FROG,
]


## The trick of the toy. Returns false when there was nobody to play it on.
static func play(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	match combat.towers[index].toy:
		ToyCatalog.Toy.JACK:
			return spring_box(combat, enemies, events, index)
		ToyCatalog.Toy.CLAY:
			return lay_clay(combat, events, index)
		ToyCatalog.Toy.LENS:
			return shine(combat, enemies, events, index)
		ToyCatalog.Toy.TRAIN:
			return send_train(combat, enemies, events, index)
		ToyCatalog.Toy.PAINT:
			return splash_paint(combat, enemies, events, index)
		ToyCatalog.Toy.DOLL:
			return send_dolls(combat, enemies, events, index)
	return swallow(combat, enemies, events, index)


## The surprise box: boing! The lid waits until a bug stands right at the box, then it throws
## everybody around it back the way they came, and they land hard. Not even a boss stays on
## its feet, but it only stumbles a step. Branch B leaves who it threw dizzy with confetti.
static func spring_box(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var from: Vector2 = tower.center()
	var flying: bool = combat.hits_flying(tower.toy)
	var reach: float = combat.reach_of(tower)
	var trigger: float = reach * ToyCatalog.LID_SHARE
	var first: int = enemies.first_in_range(from.x, from.y, trigger, true, flying)
	if first < 0:
		enemies.nearest += reach - trigger
		return false
	var column: int = tower.variant()
	var amount: float = combat.damage_of(tower)
	tower.aim = Vector2(enemies.x[first], enemies.y[first])
	events.push(TdEvents.Kind.FIRE, float(index), tower.aim.x, tower.aim.y)
	events.push(TdEvents.Kind.BOING, float(index), from.x, from.y, reach)
	combat.pairs.new_throw()
	# Who falls apart from the hit leaves its pieces where it stood.
	for slot: int in enemies.count:
		if not enemies.is_alive(slot) or (enemies.air[slot] != 0 and not flying):
			continue
		if from.distance_to(Vector2(enemies.x[slot], enemies.y[slot])) > reach:
			continue
		if enemies.damage(slot, amount, true):
			continue
		var boss: bool = EnemyCatalog.is_boss(enemies.kind[slot])
		var cells: float = ToyCatalog.special(tower.toy, column)
		if enemies.push_back(slot, ToyCatalog.BOSS_STUMBLE if boss else cells, true):
			combat.pairs.throw(enemies, slot)
		if tower.branch == ToyCatalog.Branch.B and tower.level > 0:
			enemies.stun(slot, float(ToyCatalog.extra(tower.toy, column)))
	return true


## Clay: a new lump on the way, as long as fewer than its number lie there.
static func lay_clay(combat: TdCombat, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var lying: int = combat.lumps.count_of(tower.row) + combat.pairs.pots.count_of(tower.row)
	if lying >= ToyCatalog.extra(tower.toy, tower.variant()):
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
	combat.pairs.heat(combat, enemies, tower, step_heat * ToyCatalog.HEAT_SECONDS)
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


## Paint pot: a splash on the first bug without paint, for everybody around it.
static func splash_paint(
	combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int
) -> bool:
	var tower: TdTower = combat.towers[index]
	var from: Vector2 = tower.center()
	var reach: float = combat.reach_of(tower)
	var first: int = enemies.first_in_range(from.x, from.y, reach, true, true, 3)
	if first < 0:
		return false
	var column: int = tower.variant()
	var branch: int = tower.branch if tower.level > 0 else ToyCatalog.Branch.NONE
	var at: Vector2 = Vector2(enemies.x[first], enemies.y[first])
	var radius: float = ToyCatalog.PAINT_RADIUS * combat.mods.splash_mult()
	var more: float = ToyCatalog.special(tower.toy, column)
	var pay: int = ToyCatalog.extra(tower.toy, column)
	tower.aim = at
	events.push(TdEvents.Kind.FIRE, float(index), at.x, at.y)
	events.push(TdEvents.Kind.SPLAT, float(branch), at.x, at.y, radius)
	TdAreas.paint(enemies, at, radius, more, branch == ToyCatalog.Branch.A, pay)
	enemies.damage_area(at.x, at.y, radius, combat.damage_of(tower), true, true)
	return true


## Nesting doll: one doll per bug. In branch B a sister joins after every second wave.
static func send_dolls(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var from: Vector2 = tower.center()
	var reach: float = combat.reach_of(tower)
	var amount: float = combat.damage_of(tower)
	var hit: PackedInt32Array = PackedInt32Array()
	for doll: int in dolls_of(tower):
		var next: int = enemies.first_in_range(from.x, from.y, reach, true, false, 0, hit)
		if next < 0:
			break
		hit.append(next)
		events.push(TdEvents.Kind.FIRE, float(index), enemies.x[next], enemies.y[next])
	if hit.is_empty():
		return false
	tower.aim = Vector2(enemies.x[hit[0]], enemies.y[hit[0]])
	for bug: int in hit:
		enemies.damage(bug, amount)
	return true


## Dolls a nesting doll sends at the same time.
static func dolls_of(tower: TdTower) -> int:
	if tower.level == 0 or tower.branch != ToyCatalog.Branch.B:
		return 1
	@warning_ignore("integer_division")
	return mini(ToyCatalog.SISTERS + tower.age / 2, ToyCatalog.SISTERS_MAX)


## Frog: swallows small flyers and whoever is weak enough, then it has to chew.
static func swallow(combat: TdCombat, enemies: TdEnemies, events: TdEvents, index: int) -> bool:
	var tower: TdTower = combat.towers[index]
	var column: int = tower.variant()
	var share: float = ToyCatalog.special(tower.toy, column)
	var reach: float = combat.reach_of(tower)
	var eaten: PackedInt32Array = PackedInt32Array()
	for bite: int in ToyCatalog.extra(tower.toy, column):
		var bug: int = TdAreas.snack(enemies, tower.center(), reach, share, eaten)
		if bug < 0:
			break
		eaten.append(bug)
		tower.aim = Vector2(enemies.x[bug], enemies.y[bug])
		events.push(TdEvents.Kind.FIRE, float(index), tower.aim.x, tower.aim.y)
		events.push(
			TdEvents.Kind.GULP, float(index), tower.aim.x, tower.aim.y, float(enemies.kind[bug])
		)
		enemies.swallow(bug)
	enemies.nearest = reach
	return not eaten.is_empty()
