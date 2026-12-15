class_name TdAreas
extends RefCounted
## What toys do to everybody around a spot, apart from damage (TdEnemies.damage_area).


static func is_within(
	enemies: TdEnemies, slot: int, at: Vector2, radius: float, flying: bool
) -> bool:
	if enemies.alive[slot] == 0 or (enemies.air[slot] != 0 and not flying):
		return false
	var dx: float = enemies.x[slot] - at.x
	var dy: float = enemies.y[slot] - at.y
	return dx * dx + dy * dy <= radius * radius


## Slows everything on the ground within radius, with flying also what is in the air.
static func slow(
	enemies: TdEnemies, at: Vector2, radius: float, factor: float, ticks: int, flying: bool = false
) -> void:
	for slot: int in enemies.count:
		if is_within(enemies, slot, at, radius, flying):
			enemies.slow(slot, factor, ticks)


## Holds everything within radius, with flying also what is in the air.
static func stun(
	enemies: TdEnemies, at: Vector2, radius: float, seconds: float, flying: bool = true
) -> void:
	for slot: int in enemies.count:
		if is_within(enemies, slot, at, radius, flying):
			enemies.stun(slot, seconds)


## The spinning top: hurts everything within radius straight through armor, and it wobbles.
## The whirl of a top. Flyers get a share of the hit unless flying says they are fair game.
static func grind(
	enemies: TdEnemies, at: Vector2, radius: float, amount: float, flying: bool
) -> void:
	for slot: int in enemies.count:
		if not is_within(enemies, slot, at, radius, true):
			continue
		if enemies.air[slot] != 0 and not flying:
			enemies.damage(slot, amount * ToyCatalog.TOP_FLYER_SHARE, ToyCatalog.TOP_PIERCES)
			continue
		enemies.slow(slot, ToyCatalog.TOP_WOBBLE_KEEP, ToyCatalog.TOP_WOBBLE_TICKS)
		enemies.damage(slot, amount, ToyCatalog.TOP_PIERCES)


static func paint(
	enemies: TdEnemies, at: Vector2, radius: float, more: float, rust: bool, pay: int
) -> void:
	for slot: int in enemies.count:
		if is_within(enemies, slot, at, radius, true):
			enemies.paint.cover(enemies, slot, more, ToyCatalog.PAINT_SECONDS, rust, pay)


## Everybody the wagon with the toy box meets where it arrives rolls back.
static func make_room(enemies: TdEnemies, at: Vector2, radius: float, cells: float) -> void:
	for slot: int in enemies.count:
		if is_within(enemies, slot, at, radius, true):
			enemies.push_back(slot, cells, true)


## The bug the frog can swallow that is closest to the toy box: a small flyer, or one with
## less than share of its health. Bosses and whoever sits in a shell do not fit. -1 for none.
static func snack(
	enemies: TdEnemies, at: Vector2, reach: float, share: float, skip: PackedInt32Array
) -> int:
	var best: int = -1
	for slot: int in enemies.count:
		if not is_within(enemies, slot, at, reach, true) or skip.has(slot):
			continue
		if EnemyCatalog.is_boss(enemies.kind[slot]) or enemies.shell[slot] > 0:
			continue
		if enemies.air[slot] == 0 and enemies.hp[slot] > enemies.max_hp[slot] * share:
			continue
		if best < 0 or enemies.progress[slot] < enemies.progress[best]:
			best = slot
	return best


## The boss with the most health left, -1 without one on the floor.
static func boss_of(enemies: TdEnemies) -> int:
	var best: int = -1
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and EnemyCatalog.is_boss(enemies.kind[slot]):
			if best < 0 or enemies.hp[slot] > enemies.hp[best]:
				best = slot
	return best
