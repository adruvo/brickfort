class_name LampMothAct
extends TdAct
## The lamp moth hangs over one half of the rug and keeps the light away: toys there see only
## TdCombat.DARK_REACH cells. After a while it flies over to the other half. As the last bug it goes
## for the toy box.

const STAY_SECONDS: float = 8.0
const SPEED: float = 2.4
## Where it hangs, over each half.
const PLACES: PackedVector2Array = [Vector2(5.5, 3.9), Vector2(5.5, 11.1)]
const HALF: int = 8

var moth: int = -1
## The dark half: 0 the upper one, 1 the lower one.
var half: int = 0

var _born: int = 0
var _stay: int = 0


func lay(_sim: TdSim) -> void:
	half = card.door


func start(sim: TdSim) -> void:
	lay(sim)
	moth = -1


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] != EnemyCatalog.Kind.LAMP_MOTH:
		return
	moth = slot
	_born = sim.enemies.born_tick[slot]
	sim.enemies.pace[slot] = 0.0
	_stay = int(STAY_SECONDS / DT)


func step(sim: TdSim) -> void:
	if moth < 0:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, moth, _born):
		moth = -1
		_darken(sim, -1)
		return
	if are_last(sim, 1):
		if enemies.pace[moth] == 0.0:
			enemies.pace[moth] = EnemyCatalog.SPEED[EnemyCatalog.Kind.LAMP_MOTH]
			_darken(sim, -1)
		return
	if not go_to(enemies, moth, PLACES[half], stride(enemies, moth, SPEED)):
		return
	if sim.combat.dark.is_empty() or _stay == int(STAY_SECONDS / DT):
		_darken(sim, half)
	_stay -= 1
	if _stay <= 0:
		half = 1 - half
		_stay = int(STAY_SECONDS / DT)


func finish(sim: TdSim) -> void:
	moth = -1
	sim.combat.dark = PackedByteArray()


func _darken(sim: TdSim, side: int) -> void:
	var dark: PackedByteArray = PackedByteArray()
	if side >= 0:
		dark.resize(TdGrid.SIZE)
		for index: int in TdGrid.SIZE:
			@warning_ignore("integer_division")
			dark[index] = 1 if (index / TdGrid.WIDTH < HALF) == (side == 0) else 0
	sim.combat.dark = dark
	sim.events.push(
		TdEvents.Kind.LAMP, float(side), PLACES[maxi(side, 0)].x, PLACES[maxi(side, 0)].y
	)
