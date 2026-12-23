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


## A puzzle box is solved by bricks and toys alone, and one of the dares is to keep still.
static func allowed(plan: WavePlan) -> bool:
	return not plan.is_puzzle() and plan.dare != DareCatalog.Dare.HANDS_OFF


func can_use(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.WAVE and charges > 0 and allowed(sim.plan)


## Flicks this bug back. False when no flick is left or nobody is there.
func use(sim: TdSim, slot: int) -> bool:
	var enemies: TdEnemies = sim.enemies
	var events: TdEvents = sim.events
	if not can_use(sim) or not enemies.is_alive(slot):
		return false
	charges -= 1
	enemies.stats.source = -1
	var kind: int = enemies.kind[slot]
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	var floats: bool = enemies.loads.carry[slot] == LuggageCatalog.Item.BALLOON
	var popped: bool = enemies.damage(slot, DAMAGE, true)
	if not popped and not floats and enemies.push_back(slot, CELLS):
		enemies.stun(slot, DIZZY)
	events.push(TdEvents.Kind.FLICKED, float(kind), x, y, 1.0 if popped else 0.0)
	return true


static func _needed() -> int:
	return int(SECONDS / TdEnemies.DT)
