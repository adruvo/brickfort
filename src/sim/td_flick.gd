class_name TdFlick
extends RefCounted
## The hand of the player in a fight: a flick with the finger throws one bug back along its way and
## bruises it. A small bug of the first waves pops from it, and a balloon always does. There are
## only a few flicks and they come back slowly, so the question is always which bug is worth one.

const MOST: int = 3
const SECONDS: float = 7.0
const CELLS: float = 2.6
const DAMAGE: float = 12.0
## Seconds a thrown bug sits where it landed.
const DIZZY: float = 0.4

var charges: int = MOST

var _ticks: int = 0


func start_wave() -> void:
	charges = MOST
	_ticks = 0


func step() -> void:
	if charges >= MOST:
		return
	_ticks += 1
	if _ticks >= _needed():
		_ticks = 0
		charges += 1


## How far the next flick has come back, 0 to 1.
func share() -> float:
	return float(_ticks) / float(_needed()) if charges < MOST else 0.0


## A puzzle box is solved by bricks and toys alone.
static func allowed(plan: WavePlan) -> bool:
	return not plan.is_puzzle()


func can_use(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.WAVE and charges > 0 and allowed(sim.plan)


## The right answer to a boss costs nothing and needs no flick in the hand: nobody stands before a
## boss without one because of an ant. A piece of a tail costs a flick like any bug.
func is_free(sim: TdSim, slot: int) -> bool:
	if sim.phase != TdSim.Phase.WAVE or not allowed(sim.plan) or not sim.enemies.is_alive(slot):
		return false
	var boss: bool = EnemyCatalog.is_boss(sim.enemies.kind[slot])
	return boss and sim.enemies.moments.asks(sim.enemies, slot)


## Flicks this bug back. False when no flick is left or nobody is there.
func use(sim: TdSim, slot: int) -> bool:
	var enemies: TdEnemies = sim.enemies
	var events: TdEvents = sim.events
	var free: bool = is_free(sim, slot)
	if not (free or can_use(sim)) or not enemies.is_alive(slot):
		return false
	if not free:
		charges -= 1
	enemies.stats.source = -1
	var kind: int = enemies.kind[slot]
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	var floats: bool = enemies.loads.carry[slot] == LuggageCatalog.Item.BALLOON
	enemies.moments.flicked(enemies, events, slot)
	var popped: bool = enemies.damage(slot, DAMAGE, true)
	if not popped and not floats and enemies.push_back(slot, CELLS):
		enemies.stun(slot, DIZZY)
	events.push(TdEvents.Kind.FLICKED, float(kind), x, y, 1.0 if popped else 0.0)
	return true


static func _needed() -> int:
	return int(SECONDS / TdEnemies.DT)
