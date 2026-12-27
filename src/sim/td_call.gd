class_name TdCall
extends RefCounted
## "Next wave now": what a player can do in the quiet stretches of a wave, for a few coins. While
## others still wait behind the door, all of them come at once (REST). When only the last few are
## left and far from the toy box, the wave is over at once and they come back, healthy, as the first
## ones of the next wave (NEXT). Else everybody can be driven on, three times in a wave with a rest
## between (DRIVE): that is a boss alone on the rug, or a crowd in the middle of the toys.

enum Offer { NONE, REST, NEXT, DRIVE }

## So much time a call has to save, and so long after the start of the wave it is on offer.
const LEAST_SECONDS: float = 3.0
const FROM_SECONDS: float = 3.0
const COINS_PER_SECOND: float = 0.5
const MOST_COINS: int = 12
const FEW: int = 8
const COINS_BASE: int = 3
## How much faster driven bugs walk.
const DRIVEN: float = 1.35
const MOST_DRIVES: int = 3
const DRIVE_REST: float = 9.0
## Bugs closer to the toy box than this many cells do not turn around any more: nobody saves a life
## with it. More than a few only turn around on the first half of the way.
const NEAR: float = 12.0
const HALF: float = 0.5
## Seconds between two of the bugs that come back.
const APART: float = 0.5

## The bugs that come back, by EnemyCatalog.Kind.
var late: PackedInt32Array = PackedInt32Array()

var _drives: int = 0
## Second of the wave in which they were driven on last.
var _drove_at: float = 0.0


func offer(sim: TdSim) -> Offer:
	if sim.phase != TdSim.Phase.WAVE or sim.plan.is_puzzle():
		return Offer.NONE
	if sim.wave_seconds() < FROM_SECONDS:
		return Offer.NONE
	if sim.enemies_waiting() > 0:
		var saved: float = sim.queue.seconds_to_save(sim.wave_seconds())
		return Offer.REST if saved >= LEAST_SECONDS else Offer.NONE
	if sim.enemies.alive_count == 0:
		return Offer.NONE
	if sim.wave != sim.plan.last_wave() and _all_turn_around(sim):
		return Offer.NEXT
	if _drives == 0:
		return Offer.DRIVE
	var rested: bool = sim.wave_seconds() - _drove_at >= DRIVE_REST
	return Offer.DRIVE if rested and _drives < MOST_DRIVES else Offer.NONE


## How much faster the bugs walk for it.
func pace() -> float:
	return pow(DRIVEN, float(_drives))


## What a call pays now.
func coins(sim: TdSim) -> int:
	match offer(sim):
		Offer.REST:
			var saved: float = sim.queue.seconds_to_save(sim.wave_seconds())
			return clampi(int(saved * COINS_PER_SECOND), 1, MOST_COINS)
		Offer.NEXT, Offer.DRIVE:
			return mini(COINS_BASE + sim.enemies.alive_count, MOST_COINS)
	return 0


## Returns the coins that were paid, 0 when there was nothing to call.
func take(sim: TdSim) -> int:
	var paid: int = coins(sim)
	match offer(sim):
		Offer.REST:
			sim.queue.hurry(sim.wave_seconds())
		Offer.NEXT:
			for slot: int in sim.enemies.count:
				if sim.enemies.alive[slot] != 0:
					late.append(sim.enemies.kind[slot])
					TdAct.leave(sim.enemies, slot)
		Offer.DRIVE:
			_drives += 1
			_drove_at = sim.wave_seconds()
			sim.enemies.speed_mult *= DRIVEN
	return paid


## The bugs of the call before come first.
func bring_back(sim: TdSim, door: int) -> void:
	_drives = 0
	if not late.is_empty():
		sim.queue.put_first(late, door, APART)
		late = PackedInt32Array()


## Only common bugs that are far away, and none that belongs to a card or carries something.
func _all_turn_around(sim: TdSim) -> bool:
	var bugs: TdEnemies = sim.enemies
	if sim.plan.evening.card(sim.wave) != null:
		return false
	var least: float = NEAR
	if bugs.alive_count > FEW:
		least = maxf(NEAR, float(sim.grid.shortest_path()) * HALF)
	for slot: int in bugs.count:
		if bugs.alive[slot] == 0:
			continue
		var kind: int = bugs.kind[slot]
		if EnemyCatalog.is_single(kind) or kind == EnemyCatalog.Kind.CENTI_PART:
			return false
		if bugs.elite[slot] != 0 or bugs.loads.carry[slot] != 0 or bugs.progress[slot] < least:
			return false
	return true


func to_list() -> Array:
	return Array(late)


func load_list(data: Array) -> void:
	late.clear()
	for kind: int in SimJson.int_list(data, 0, EnemyCatalog.COUNT - 1):
		if not EnemyCatalog.is_single(kind) and kind != EnemyCatalog.Kind.CENTI_PART:
			late.append(kind)
