class_name TdHabits
extends RefCounted
## What some bugs do by themselves: bosses lay ants, stamp or charge, fireflies heal, roaches
## run when they are hit, woodlice roll up, and a centipede pulls a tail.

const DT: float = 1.0 / 30.0
## dash_ticks of a bug that dashes only once.
const NEVER_AGAIN: int = -(1 << 24)


## Seconds between two turns of a habit of this kind, 0 for none.
static func pause(kind: int) -> float:
	match kind:
		EnemyCatalog.Kind.QUEEN:
			return EnemyCatalog.QUEEN_BROOD_SECONDS
		EnemyCatalog.Kind.ROACH_KING:
			return EnemyCatalog.STOMP_SECONDS
		EnemyCatalog.Kind.FIREFLY:
			return EnemyCatalog.GLOW_SECONDS
		EnemyCatalog.Kind.STAG:
			return EnemyCatalog.CHARGE_PAUSE
		EnemyCatalog.Kind.DUNG_BEETLE:
			return EnemyCatalog.KICK_LOOK_SECONDS
		EnemyCatalog.Kind.CENTIPEDE:
			return TdMoments.RUN_PAUSE
	return TdLate.pause(kind)


## One tick of a bug with a habit. Its clock is brood_ticks.
static func turn(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> void:
	enemies.brood_ticks[slot] -= 1
	enemies.moments.walk_on(enemies, slot)
	if enemies.brood_ticks[slot] > 0:
		return
	var kind: int = enemies.kind[slot]
	enemies.brood_ticks[slot] = int(pause(kind) / DT)
	if not _is_due(enemies, events, grid, slot) or enemies.moments.hold_on(enemies, events, slot):
		return
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	match kind:
		EnemyCatalog.Kind.QUEEN:
			for index: int in EnemyCatalog.QUEEN_BROOD_SIZE:
				var side: float = 0.22 if index % 2 == 0 else -0.22
				var target: int = enemies.target_cell[slot]
				enemies.spawn(EnemyCatalog.Kind.ANT, x + side, y - side, target)
		EnemyCatalog.Kind.ROACH_KING:
			TdLate.stomp(enemies, slot, EnemyCatalog.STOMP_RADIUS, EnemyCatalog.STOMP_STUN_SECONDS)
			events.push(TdEvents.Kind.STOMP, 0.0, x, y, EnemyCatalog.STOMP_RADIUS)
		EnemyCatalog.Kind.FIREFLY:
			if _heal_around(enemies, slot):
				events.push(TdEvents.Kind.GLOW, 0.0, x, y, EnemyCatalog.GLOW_RADIUS)
		EnemyCatalog.Kind.STAG:
			enemies.dash_ticks[slot] = int(EnemyCatalog.CHARGE_SECONDS / DT)
			events.push(TdEvents.Kind.CHARGE, 0.0, x, y)
		EnemyCatalog.Kind.DUNG_BEETLE:
			if not is_wounded(enemies, slot):
				TdLate.stomp(enemies, slot, -TdMoments.THROW_RADIUS, TdMoments.THROW_SLEEP)
				return
			enemies.kicks[slot] += 1
			enemies.wagon_kicks += 1
			events.push(TdEvents.Kind.KICK, 0.0, x, y)
		EnemyCatalog.Kind.CENTIPEDE:
			enemies.dash_ticks[slot] = int(TdMoments.RUN_SECONDS / DT)
		_:
			TdLate.turn(enemies, events, grid, slot)


## Is it time for the thing of this boss? Some wait for a wound, the diving beetle for its breath.
static func _is_due(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> bool:
	var moments: TdMoments = enemies.moments
	match enemies.kind[slot]:
		EnemyCatalog.Kind.DUNG_BEETLE:
			var throws: bool = moments.is_time(enemies, slot, TdMoments.THROW_PAUSE)
			return throws or is_wounded(enemies, slot)
		EnemyCatalog.Kind.MOLE_CRICKET:
			var digs: bool = moments.is_time(enemies, slot, TdMoments.SHORT_DIG_PAUSE)
			return digs or is_wounded(enemies, slot)
		EnemyCatalog.Kind.DIVER:
			return TdLate.wants_air(enemies, events, grid, slot)
		EnemyCatalog.Kind.CENTIPEDE, EnemyCatalog.Kind.BEDBUG:
			return moments.enabled
	return true


## Has the boss lost so much health that it kicks the wagon or digs deep, and not yet done it?
static func is_wounded(enemies: TdEnemies, slot: int) -> bool:
	var below: PackedFloat32Array
	match enemies.kind[slot]:
		EnemyCatalog.Kind.DUNG_BEETLE:
			below = EnemyCatalog.KICK_BELOW
		EnemyCatalog.Kind.MOLE_CRICKET:
			below = LateCatalog.DIG_BELOW
	var done: int = enemies.kicks[slot]
	return done < below.size() and enemies.hp[slot] <= enemies.max_hp[slot] * below[done]


## The pace of a bug that runs, rests or rolls, as a factor. Counts its dash_ticks.
static func dash(enemies: TdEnemies, slot: int) -> float:
	if enemies.dash_ticks[slot] < 0:
		enemies.dash_ticks[slot] += 1
		return 1.0
	enemies.dash_ticks[slot] -= 1
	var done: bool = enemies.dash_ticks[slot] == 0
	match enemies.kind[slot]:
		EnemyCatalog.Kind.WOODLOUSE:
			if done:
				enemies.dash_ticks[slot] = NEVER_AGAIN
				enemies.guard[slot] = 1.0
			return EnemyCatalog.CURL_SPEED
		EnemyCatalog.Kind.STAG:
			return EnemyCatalog.CHARGE_SPEED
		EnemyCatalog.Kind.CENTIPEDE:
			return TdMoments.RUN_SPEED
		EnemyCatalog.Kind.ISOPOD:
			if done:
				enemies.guard[slot] = 1.0
				enemies.moments.missed[EnemyCatalog.Kind.ISOPOD] += 1
			return LateCatalog.ROLL_SPEED
	if done:
		enemies.dash_ticks[slot] = -int(EnemyCatalog.ROACH_REST_SECONDS / DT)
	return EnemyCatalog.ROACH_DASH_SPEED


## A hit that did not pop a rested bug: a roach runs, a woodlouse may roll up.
static func hurt(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> void:
	match enemies.kind[slot]:
		EnemyCatalog.Kind.ROACH:
			enemies.dash_ticks[slot] = int(EnemyCatalog.ROACH_DASH_SECONDS / DT)
		EnemyCatalog.Kind.WOODLOUSE:
			if enemies.hp[slot] > enemies.max_hp[slot] * EnemyCatalog.CURL_BELOW:
				return
			enemies.dash_ticks[slot] = int(EnemyCatalog.CURL_SECONDS / DT)
			enemies.guard[slot] = EnemyCatalog.CURL_DAMAGE
			events.push(TdEvents.Kind.CURL, 0.0, enemies.x[slot], enemies.y[slot])
		_:
			TdLate.hurt(enemies, events, grid, slot)


## The parts of a centipede wait in the hole behind its head and follow it out.
static func grow_tail(enemies: TdEnemies, head: int) -> void:
	for index: int in EnemyCatalog.TAIL_PARTS:
		var part: int = enemies.spawn(
			EnemyCatalog.Kind.CENTI_PART,
			enemies.x[head],
			enemies.y[head],
			enemies.target_cell[head]
		)
		enemies.leader[part] = head
		enemies.moved[part] = -EnemyCatalog.TAIL_GAP * float(index + 1)
	enemies.guard[head] = EnemyCatalog.HEAD_SHARE


## The head or a part is gone. Without parts the head is bare, without the head they run.
static func tail_broke(enemies: TdEnemies, slot: int) -> void:
	var head: int = enemies.leader[slot]
	if head < 0:
		for part: int in enemies.count:
			if enemies.alive[part] != 0 and enemies.leader[part] == slot:
				enemies.leader[part] = -1
				enemies.pace[part] *= EnemyCatalog.LOST_TAIL_SPEED
		return
	enemies.leader[slot] = -1
	if tail_parts(enemies, head) == 0:
		enemies.guard[head] = 1.0


static func tail_parts(enemies: TdEnemies, head: int) -> int:
	var left: int = 0
	for part: int in enemies.count:
		if enemies.alive[part] != 0 and enemies.leader[part] == head:
			left += 1
	return left


## A firefly mends everybody around it, but no other firefly.
static func _heal_around(enemies: TdEnemies, slot: int) -> bool:
	var healed: bool = false
	var reach: float = EnemyCatalog.GLOW_RADIUS * EnemyCatalog.GLOW_RADIUS
	for other: int in enemies.count:
		if enemies.alive[other] == 0 or enemies.hp[other] >= enemies.max_hp[other]:
			continue
		if enemies.kind[other] == EnemyCatalog.Kind.FIREFLY:
			continue
		var dx: float = enemies.x[other] - enemies.x[slot]
		var dy: float = enemies.y[other] - enemies.y[slot]
		if dx * dx + dy * dy > reach:
			continue
		var share: float = EnemyCatalog.GLOW_SHARE
		if EnemyCatalog.is_boss(enemies.kind[other]):
			share *= EnemyCatalog.GLOW_BOSS
		var full: float = enemies.max_hp[other]
		enemies.hp[other] = minf(enemies.hp[other] + full * share, full)
		healed = true
	return healed


## A champion of the difficulty ladder: bigger, with several times the health.
static func make_champion(enemies: TdEnemies, slot: int) -> void:
	enemies.elite[slot] = 1
	enemies.max_hp[slot] *= LadderCatalog.CHAMPION_HP
	enemies.hp[slot] = enemies.max_hp[slot]
