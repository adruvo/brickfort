class_name TdLate
extends RefCounted
## What the bugs do that come only after the ending (LateCatalog), the second bosses and the ones in
## the water of the cellar. It keeps what they leave on the rug: a trail, a cover,
## graves, and who is on a trip through the air or under the ground.

const DT: float = 1.0 / 30.0
## One grave: x, y, kind, the cell it walked to, its full health.
const GRAVE: int = 5

## Tick until which a cell is slippery, and whether any of them was made in this wave.
var trail: PackedInt32Array = PackedInt32Array()
var has_trail: bool = false
## Tick until which a bug is covered by a shield bug.
var cover: PackedInt32Array = PackedInt32Array()
## Everybody but the bosses runs until this tick.
var hurry_until: int = 0
## Is somebody here who raises the fallen (SextonAct)?
var digs: bool = false
var graves: PackedFloat32Array = PackedFloat32Array()
## Slot to the trip it is on: from and to in cells, ticks left, ticks of the whole trip, the cell it
## lands on, and 1 for one under the ground.
var trips: Dictionary[int, PackedFloat32Array] = {}
## Slots that were raised, by the tick they came back in.
var risen: Dictionary[int, int] = {}


func _init() -> void:
	trail.resize(TdGrid.SIZE)


func clear() -> void:
	trail.fill(0)
	has_trail = false
	cover.clear()
	hurry_until = 0
	digs = false
	graves.clear()
	trips.clear()
	risen.clear()


func grow() -> void:
	cover.append(0)


func born(slot: int) -> void:
	cover[slot] = 0
	trips.erase(slot)
	risen.erase(slot)


## How much faster everybody but the bosses is now.
func hurry(tick: int) -> float:
	return LateCatalog.CREAK_SPEED if tick < hurry_until else 1.0


## The pace on a cell with water or a trail.
func floor_pace(enemies: TdEnemies, grid: TdGrid, slot: int, cell: int) -> float:
	var kind: int = enemies.kind[slot]
	var pace: float = 1.0
	if grid.water[cell] != 0:
		var at_home: bool = [EnemyCatalog.Kind.STRIDER, EnemyCatalog.Kind.DIVER].has(kind)
		pace = TideCatalog.SKATE if at_home else TideCatalog.WADE
	if trail[cell] > enemies.tick and kind != EnemyCatalog.Kind.SLUG:
		pace *= LateCatalog.TRAIL_SPEED
	if not grid.scent.is_empty() and grid.scent[cell] != 0:
		pace *= WhimCatalog.SCENT_SPEED
	return pace


## Seconds between two turns of a habit of this kind, 0 for none.
static func pause(kind: int) -> float:
	match kind:
		EnemyCatalog.Kind.SLUG, EnemyCatalog.Kind.DIVER:
			return LateCatalog.TRAIL_LOOK
		EnemyCatalog.Kind.SHIELDBUG:
			return LateCatalog.COVER_LOOK
		EnemyCatalog.Kind.MANTIS:
			return LateCatalog.MEAL_SECONDS
		EnemyCatalog.Kind.BLOWFLY:
			return LateCatalog.FLY_SECONDS
		EnemyCatalog.Kind.ISOPOD:
			return LateCatalog.ROLL_PAUSE
		EnemyCatalog.Kind.LONGHORN:
			return LateCatalog.CREAK_PAUSE
		EnemyCatalog.Kind.BEDBUG:
			return TdMoments.DRINK_PAUSE
		EnemyCatalog.Kind.MOLE_CRICKET:
			return EnemyCatalog.KICK_LOOK_SECONDS
	return 0.0


## The diving beetle comes up for air every few seconds: then nothing protects it.
static func wants_air(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> bool:
	if enemies.moments.gathers(enemies, slot):
		return true
	enemies.kicks[slot] += 1
	if float(enemies.kicks[slot]) * LateCatalog.TRAIL_LOOK < TdMoments.BREATH_PAUSE:
		turn(enemies, events, grid, slot)
		return false
	enemies.kicks[slot] = 0
	enemies.guard[slot] = 1.0
	return true


## The clock of a habit ran out (TdHabits).
static func turn(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> void:
	var late: TdLate = enemies.late
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	match enemies.kind[slot]:
		EnemyCatalog.Kind.SLUG:
			var cell: Vector2i = Vector2i(floori(x), floori(y))
			if TdGrid.in_bounds(cell):
				late.trail[TdGrid.index_of(cell)] = (
					enemies.tick + int(LateCatalog.TRAIL_SECONDS / DT)
				)
				late.has_trail = true
		EnemyCatalog.Kind.DIVER:
			var under: bool = _in_water(enemies, grid, slot)
			enemies.guard[slot] = LateCatalog.DIVE_DAMAGE if under else 1.0
		EnemyCatalog.Kind.SHIELDBUG:
			for other: int in _beside(enemies, slot, LateCatalog.COVER_RADIUS):
				if enemies.kind[other] != EnemyCatalog.Kind.SHIELDBUG:
					late.cover[other] = enemies.tick + int(LateCatalog.COVER_LOOK / DT) + 2
		EnemyCatalog.Kind.MANTIS:
			_eat(enemies, events, slot)
		EnemyCatalog.Kind.BLOWFLY:
			var sits: bool = enemies.air[slot] != 0
			if not sits and not enemies.moments.was_open(enemies, slot):
				enemies.moments.missed[EnemyCatalog.Kind.BLOWFLY] += 1
			enemies.air[slot] = 0 if sits else 1
			enemies.pace[slot] = 0.0 if sits else EnemyCatalog.SPEED[EnemyCatalog.Kind.BLOWFLY]
			if sits:
				enemies.brood_ticks[slot] = int(LateCatalog.SIT_SECONDS / DT)
		EnemyCatalog.Kind.ISOPOD:
			enemies.dash_ticks[slot] = int(LateCatalog.ROLL_SECONDS / DT)
			enemies.guard[slot] = LateCatalog.ROLL_DAMAGE
			events.push(TdEvents.Kind.CURL, 0.0, x, y)
		EnemyCatalog.Kind.BEDBUG:
			if enemies.moments.enabled:
				stomp(enemies, slot, -TdMoments.DRINK_RADIUS, TdMoments.DRINK_SLEEP)
		EnemyCatalog.Kind.MOLE_CRICKET:
			var deep: bool = TdHabits.is_wounded(enemies, slot)
			enemies.kicks[slot] += int(deep)
			if enemies.target_cell[slot] >= 0:
				var far: int = LateCatalog.DIG_CELLS if deep else TdMoments.SHORT_DIG
				_dig(enemies, events, grid, slot, far)
		EnemyCatalog.Kind.LONGHORN:
			late.hurry_until = enemies.tick + int(LateCatalog.CREAK_SECONDS / DT)
			events.push(TdEvents.Kind.CREAK, 0.0, x, y)


## A hit that did not pop the bug.
static func hurt(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> void:
	var left: float = enemies.hp[slot] / enemies.max_hp[slot]
	var done: int = enemies.kicks[slot]
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	match enemies.kind[slot]:
		EnemyCatalog.Kind.CLICK_BEETLE:
			if done == 0 and left < LateCatalog.SNAP_BELOW:
				enemies.kicks[slot] = 1
				_snap(enemies, events, grid, slot)
		EnemyCatalog.Kind.BOMBARDIER:
			if done == 0 and left < LateCatalog.BLAST_BELOW:
				enemies.kicks[slot] = 1
				stomp(enemies, slot, LateCatalog.BLAST_RADIUS, LateCatalog.BLAST_SECONDS)
				events.push(TdEvents.Kind.BLAST, 0.0, x, y, LateCatalog.BLAST_RADIUS)
		EnemyCatalog.Kind.BEDBUG:
			if done == 0 and left < LateCatalog.SPLIT_BELOW:
				_split(enemies, events, slot)


## Toys so close to this bug are out for a while (TdCombat). Below 0: only the closest one.
static func stomp(enemies: TdEnemies, slot: int, radius: float, seconds: float) -> void:
	for value: float in [enemies.x[slot], enemies.y[slot], radius, seconds]:
		enemies.stomps.append(value)


## A bug on a trip: moves it on. False when it walks like the others.
func travel(enemies: TdEnemies, grid: TdGrid, slot: int) -> bool:
	if not trips.has(slot):
		return false
	var trip: PackedFloat32Array = trips[slot]
	trip[4] -= 1.0
	var done: float = 1.0 - maxf(trip[4], 0.0) / trip[5]
	enemies.x[slot] = lerpf(trip[0], trip[2], done)
	enemies.y[slot] = lerpf(trip[1], trip[3], done)
	trips[slot] = trip
	if trip[4] > 0.0:
		return true
	trips.erase(slot)
	enemies.guard[slot] = 1.0
	var cell: int = int(trip[6])
	if grid.dist[cell] < 0:
		cell = grid.floor_near(enemies.x[slot], enemies.y[slot])
	enemies.target_cell[slot] = cell
	enemies.progress[slot] = grid.way_left(
		cell, enemies.x[slot], enemies.y[slot], enemies.ahead[slot] != 0
	)
	return true


## How far a bug is through its trip, 0 to 1, below 0 under the ground. 0 for who walks.
func trip_of(slot: int) -> float:
	if not trips.has(slot):
		return 0.0
	var trip: PackedFloat32Array = trips[slot]
	var done: float = clampf(1.0 - trip[4] / trip[5], 0.01, 0.99)
	return -done if trip[7] != 0.0 else done


## A bug fell: a sexton remembers where.
func died(enemies: TdEnemies, slot: int) -> void:
	trips.erase(slot)
	if not digs or risen.has(slot) or graves.size() >= LateCatalog.MOST_GRAVES * GRAVE:
		return
	var kind: int = enemies.kind[slot]
	if enemies.target_cell[slot] < 0 or enemies.leader[slot] >= 0 or EnemyCatalog.is_single(kind):
		return
	for value: float in [
		enemies.x[slot],
		enemies.y[slot],
		float(kind),
		float(enemies.target_cell[slot]),
		enemies.max_hp[slot]
	]:
		graves.append(value)


## Raises who lies beside this point. Returns how many got up.
func raise_near(enemies: TdEnemies, events: TdEvents, x: float, y: float) -> int:
	var up: int = 0
	for at: int in range(graves.size() - GRAVE, -1, -GRAVE):
		var place: Vector2 = Vector2(graves[at], graves[at + 1])
		if place.distance_to(Vector2(x, y)) > LateCatalog.GRAVE_RADIUS:
			continue
		var kind: int = int(graves[at + 2])
		var target: int = int(graves[at + 3])
		var health: float = graves[at + 4]
		for field: int in GRAVE:
			graves.remove_at(at)
		var slot: int = enemies.spawn(kind, place.x, place.y, target)
		enemies.max_hp[slot] = health * LateCatalog.RISEN_HP
		enemies.hp[slot] = enemies.max_hp[slot]
		risen[slot] = enemies.tick
		events.push(TdEvents.Kind.RISEN, float(kind), place.x, place.y)
		up += 1
	return up


## Bosses that split pay their coins only once together.
static func bounty_share(enemies: TdEnemies, slot: int) -> float:
	var split: bool = enemies.kind[slot] == EnemyCatalog.Kind.BEDBUG and enemies.kicks[slot] != 0
	return 0.5 if split else 1.0


## How high a flyer is over the floor, as a share of its usual height: a blowfly that sits is down.
static func height_share(enemies: TdEnemies, slot: int) -> float:
	if enemies.kind[slot] != EnemyCatalog.Kind.BLOWFLY:
		return 1.0
	var sits: bool = enemies.air[slot] == 0
	var whole: float = LateCatalog.SIT_SECONDS if sits else LateCatalog.FLY_SECONDS
	var gone: float = clampf(whole - float(enemies.brood_ticks[slot]) * DT, 0.0, 0.4) / 0.4
	return 1.0 - gone * 0.94 if sits else 0.06 + gone * 0.94


static func _in_water(enemies: TdEnemies, grid: TdGrid, slot: int) -> bool:
	var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
	return TdGrid.in_bounds(cell) and TdMoves.is_wet(grid, cell)


static func _beside(enemies: TdEnemies, slot: int, reach: float) -> Array[int]:
	var found: Array[int] = []
	for other: int in enemies.count:
		if enemies.alive[other] == 0 or other == slot:
			continue
		var dx: float = enemies.x[other] - enemies.x[slot]
		var dy: float = enemies.y[other] - enemies.y[slot]
		if dx * dx + dy * dy <= reach * reach:
			found.append(other)
	return found


static func _eat(enemies: TdEnemies, events: TdEvents, slot: int) -> void:
	var own: float = EnemyCatalog.HP[EnemyCatalog.Kind.MANTIS] * enemies.hp_mult
	if enemies.max_hp[slot] >= own * LateCatalog.FATTEST or enemies.stun_ticks[slot] > 0:
		return
	for other: int in _beside(enemies, slot, LateCatalog.MEAL_RADIUS):
		var kind: int = enemies.kind[other]
		if EnemyCatalog.is_single(kind) or enemies.air[other] != 0 or enemies.leader[other] >= 0:
			continue
		enemies.max_hp[slot] += enemies.hp[other]
		enemies.hp[slot] += enemies.hp[other]
		events.push(TdEvents.Kind.EATEN, float(kind), enemies.x[other], enemies.y[other])
		TdAct.leave(enemies, other)
		return


## Over the wall to the floor cell in reach that is the closest to the toy box.
static func _snap(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int) -> void:
	var from: Vector2 = Vector2(enemies.x[slot], enemies.y[slot])
	if enemies.target_cell[slot] < 0:
		return
	var best: int = -1
	var way: PackedInt32Array = grid.ahead_dist if enemies.ahead[slot] != 0 else grid.dist
	var least: int = way[enemies.target_cell[slot]] - LateCatalog.SNAP_WORTH
	for index: int in TdGrid.SIZE:
		if way[index] < 1 or way[index] > least:
			continue
		var to: Vector2 = Vector2(grid.middle_x[index], grid.middle_y[index])
		if to.distance_to(from) <= LateCatalog.SNAP_REACH:
			least = way[index] - 1
			best = index
	if best >= 0:
		_send(enemies, grid, slot, best, LateCatalog.SNAP_SECONDS, false)
		events.push(TdEvents.Kind.SNAP, 0.0, from.x, from.y)


static func _dig(enemies: TdEnemies, events: TdEvents, grid: TdGrid, slot: int, far: int) -> void:
	var cell: int = enemies.target_cell[slot]
	var way: PackedInt32Array = grid.ahead_dist if enemies.ahead[slot] != 0 else grid.dist
	for step: int in far:
		var next: int = grid.next_cell(cell, way)
		if next < 0 or grid.dist[next] < 2:
			break
		cell = next
	_send(enemies, grid, slot, cell, LateCatalog.DIG_SECONDS, true)
	events.push(TdEvents.Kind.DUG, 0.0, enemies.x[slot], enemies.y[slot])


static func _send(
	enemies: TdEnemies, grid: TdGrid, slot: int, cell: int, seconds: float, under: bool
) -> void:
	var ticks: float = roundf(seconds / DT)
	enemies.guard[slot] = LateCatalog.AWAY_DAMAGE
	enemies.push_left[slot] = 0.0
	enemies.late.trips[slot] = PackedFloat32Array(
		[
			enemies.x[slot],
			enemies.y[slot],
			grid.middle_x[cell],
			grid.middle_y[cell],
			ticks,
			ticks,
			float(cell),
			float(under)
		]
	)


static func _split(enemies: TdEnemies, events: TdEvents, slot: int) -> void:
	enemies.kicks[slot] = 1
	var half: float = enemies.max_hp[slot] * LateCatalog.SPLIT_BELOW
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	var other: int = enemies.spawn(enemies.kind[slot], x + 0.3, y + 0.3, enemies.target_cell[slot])
	enemies.kicks[other] = 1
	for one: int in [slot, other]:
		enemies.max_hp[one] = half
		enemies.hp[one] = minf(enemies.hp[slot], half)
	enemies.stun_ticks[slot] = int(0.5 / DT)
	events.push(TdEvents.Kind.SPLIT, 0.0, x, y)
