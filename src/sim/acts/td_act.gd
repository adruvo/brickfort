class_name TdAct
extends RefCounted
## What a special card does with its wave (docs/cards.md). One small class for every rule; this one
## has the steps of a wave and the ways of bugs that do not simply walk to the toy box. A bug on an
## errand keeps pace 0, so TdEnemies leaves it where it is, and the act moves it.

const DT: float = 1.0 / 30.0
## The middle of a cell belongs to TdEnemies: a bug that waits stands a hair beside it.
const HAIR: float = 0.01

## The card this is the rule of, null for a wave without one.
var card: WaveCard


static func of(dealt: WaveCard) -> TdAct:
	var act: TdAct
	match dealt.card:
		CardCatalog.Card.PARADE:
			act = ParadeAct.new()
		CardCatalog.Card.THIEF:
			act = ThiefAct.new()
		CardCatalog.Card.MOVING_DAY:
			act = MovingDayAct.new()
		CardCatalog.Card.MOTHS:
			act = MothsAct.new()
		CardCatalog.Card.QUEUE:
			act = QueueAct.new()
		CardCatalog.Card.TUNNEL:
			act = TunnelAct.new()
		CardCatalog.Card.LIGHTS_OUT:
			act = LightsOutAct.new()
		CardCatalog.Card.LOCKSMITH:
			act = LocksmithAct.new()
		CardCatalog.Card.WEAVER:
			act = WeaverAct.new()
		CardCatalog.Card.TWINS:
			act = TwinsAct.new()
		CardCatalog.Card.LAMP_MOTH:
			act = LampMothAct.new()
		CardCatalog.Card.SEXTON:
			act = SextonAct.new()
		_:
			act = TdAct.new()
	act.card = dealt
	return act


## The card is on the rug: once in the build phase and again when the maze changed.
func lay(_sim: TdSim) -> void:
	pass


func start(_sim: TdSim) -> void:
	pass


## A bug of the wave came in.
func spawned(_sim: TdSim, _slot: int) -> void:
	pass


## One tick, after the bugs walked.
func step(_sim: TdSim) -> void:
	pass


## The wave is over: nothing of the card stays.
func finish(_sim: TdSim) -> void:
	pass


## A hole that opened during the wave, -1 for none.
func opened_hole() -> int:
	return -1


## Is this still the bug that got the slot at that moment?
static func is_same_bug(enemies: TdEnemies, slot: int, born: int) -> bool:
	return enemies.is_alive(slot) and enemies.born_tick[slot] == born


## How far a bug on an errand gets in this tick.
static func stride(enemies: TdEnemies, slot: int, speed: float) -> float:
	if enemies.stun_ticks[slot] > 0 or enemies.push_left[slot] > 0.0:
		return 0.0
	var pace: float = speed * enemies.speed_mult
	if enemies.slow_ticks[slot] > 0:
		pace *= enemies.slow_factor[slot]
	return pace * DT


## Moves a bug straight to a point. Returns true when it is there.
static func go_to(enemies: TdEnemies, slot: int, to: Vector2, far: float) -> bool:
	var at: Vector2 = Vector2(enemies.x[slot], enemies.y[slot])
	var next: Vector2 = at.move_toward(to, far)
	enemies.x[slot] = next.x
	enemies.y[slot] = next.y
	return next.is_equal_approx(to)


## Moves a bug along a field of TdGrid.field_to(). Returns true when it stands on its last cell.
static func walk(
	enemies: TdEnemies, grid: TdGrid, slot: int, field: PackedInt32Array, far: float
) -> bool:
	var left: float = far
	for guard: int in 4:
		var target: int = enemies.target_cell[slot]
		var to: Vector2 = Vector2(grid.middle_x[target], grid.middle_y[target])
		var gap: float = to.distance_to(Vector2(enemies.x[slot], enemies.y[slot]))
		if gap > left + HAIR:
			go_to(enemies, slot, to, left)
			break
		left -= gap
		var next: int = grid.next_cell(target, field)
		if next < 0:
			enemies.x[slot] = to.x + HAIR
			enemies.y[slot] = to.y
			return true
		if grid.pipe[target] == next:
			enemies.x[slot] = grid.middle_x[next]
			enemies.y[slot] = grid.middle_y[next]
			enemies.prev_x[slot] = enemies.x[slot]
			enemies.prev_y[slot] = enemies.y[slot]
		else:
			enemies.x[slot] = to.x
			enemies.y[slot] = to.y
		enemies.target_cell[slot] = next
		if left <= 0.0:
			go_to(enemies, slot, Vector2(grid.middle_x[next], grid.middle_y[next]), HAIR)
			break
	enemies.progress[slot] = grid.way_left(
		enemies.target_cell[slot], enemies.x[slot], enemies.y[slot]
	)
	return false


## The errand is over: from here it walks to the toy box like the others.
static func walk_on(enemies: TdEnemies, grid: TdGrid, slot: int) -> void:
	enemies.pace[slot] = EnemyCatalog.SPEED[enemies.kind[slot]]
	if enemies.target_cell[slot] < 0 or grid.dist[enemies.target_cell[slot]] < 0:
		enemies.target_cell[slot] = grid.floor_near(enemies.x[slot], enemies.y[slot])


## It walks out of the room: no coins and no lost toys.
static func leave(enemies: TdEnemies, slot: int) -> void:
	enemies._remove(slot)


## Nobody else is on the rug and nobody comes.
static func are_last(sim: TdSim, many: int) -> bool:
	return sim.enemies.alive_count <= many and sim.enemies_waiting() == 0


## The place outside the rug a hole leads to.
static func outside(grid: TdGrid, hole: int) -> Vector2:
	var cell: Vector2i = grid.entries[hole]
	return Vector2(cell + RoomCatalog.outside(cell)) + Vector2(0.5, 0.5)


static func middle(cell: Vector2i) -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)
