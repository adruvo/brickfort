class_name TdEvents
extends RefCounted
## What happened during the last steps, for the view (sounds, effects, number pops).
## A flat float buffer so the sim allocates nothing per event. The view reads and clears.

enum Kind {
	FIRE,  ## a = tower index, b c = target position, d = 1 on a glitter hit
	IMPACT,  ## a = projectile kind, b c = position, d = radius
	DIED,  ## a = enemy kind, b c = position, d = coins
	LEAKED,  ## a = enemy kind, b c = position, d = lives lost
	WAVE_STARTED,  ## a = wave
	WAVE_CLEARED,  ## a = wave, d = bonus coins
	STUD_COINS,  ## b c = cell center, d = coins
	WON,
	LOST,
	SHELL_BROKE,  ## a = enemy kind, b c = position
	STOMP,  ## b c = position, d = radius in which toys fell over
	BANG,  ## b c = position, d = radius of a firecracker
	BOING,  ## a = tower index, b c = the surprise box, d = how far around it bugs fly
	PIPE,  ## b c = the end of the pipe where a bug came out
	LUMP,  ## a = branch, b c = position, d = radius of the clay that went off
	GLOW,  ## b c = position of the firefly, d = radius
	CHARGE,  ## b c = position of the stag beetle that starts to run
	CURL,  ## b c = position of a woodlouse that rolled up
	RAM,  ## b c = position of a bug the train hit
	KICK,  ## b c = position of the dung beetle that kicked the wagon
	ROLLED,  ## b c = the cell center the wagon with the toy box rolled to in a wave
	GULP,  ## a = tower index, b c = position of a bug the frog swallowed, d = enemy kind
	SPLAT,  ## a = branch, b c = position, d = radius of the paint
	BOSS_IN,  ## a = enemy kind, b c = the first cell of the rug it walks onto
	UNPACKED,  ## a = LuggageCatalog.Item, b c = position of the bug that lost it, d = coins
	FLICKED,  ## a = enemy kind, b c = position, d = 1 when the bug popped
	DRUM,  ## a = 1 when the drummer beats, 0 when he stops, b c = position
	STUD_TAKEN,  ## a = BrickCatalog.Stud, b c = the thief
	STUD_BACK,  ## a = BrickCatalog.Stud, b c = middle of the brick that has it again
	STUD_GONE,  ## b c = where the thief left the room with it
	TOY_SLEEPS,  ## a = 1 when a night moth sat down, 0 when the toy wakes up, b c = the toy
	TUNNEL,  ## a = 1 open, 0 fallen in, b c = the far end
	LOCK_OPEN,  ## a = entry, b c = the hole
	THREAD_TORN,
	TWIN_BACK,  ## b c = position
	GUEST_IN,  ## a = CardCatalog.Card, b c = where the guest steps in
	LAMP,  ## a = the half that is dark, 0 or 1, -1 when the light is back, b c = the moth
	BRICK_GONE,  ## a brick left the rug: a = TdSim.Gone, b c = cell, d = color
	BRICK_BACK,  ## it is on the rug again: b c = cell, d = color
	GNAW,  ## a woodworm bites: a = share of the brick that is through, b c = the worm
	FLOOR_MOVED,  ## the room moved after a wave: a = TdMoves.stage
	PAIR,  ## a = PairCatalog.Pair, b c = where two toys did something together, d = how strong
	SPARK,  ## a b = from, c d = to: one jump of the spark between two wet bugs
	ROLL,  ## a b = from, c d = to: a whipped marble rolled on by one cell
	POT,  ## b c = a fired pot that burst, d = how far the shards fly
	HURRY,  ## the bugs that are left lose their patience
	SNAP,  ## b c = a click beetle that jumps over the wall
	BLAST,  ## b c = the bombardier, d = radius in which toys are blinded
	EATEN,  ## a = enemy kind, b c = who the mantis ate
	RISEN,  ## a = enemy kind, b c = who the sexton raised
	SPLIT,  ## b c = the bed bug that is two now
	CREAK,  ## b c = the longhorn, everybody runs
	DUG,  ## b c = where the mole cricket went under the ground
	CALLED,  ## a = coins of a call (TdCall), d = how many bugs come back with the next wave
	GATHERS,  ## a = enemy kind, b c = a boss that is about to do its thing, d = seconds
	TURNED,  ## a = enemy kind, b c = a boss on its back, d = seconds
	DRANK,  ## b c = the toy a bed bug or a ball of dung put to sleep
	CRUMB,  ## a = enemy kind, b c = who took a crumb of the biscuit (WhimCatalog)
}

const STRIDE: int = 5

var data: PackedFloat32Array = PackedFloat32Array()


func push(kind: int, a: float = 0.0, b: float = 0.0, c: float = 0.0, d: float = 0.0) -> void:
	data.append(float(kind))
	data.append(a)
	data.append(b)
	data.append(c)
	data.append(d)


func count() -> int:
	@warning_ignore("integer_division")
	return data.size() / STRIDE


func kind_at(index: int) -> int:
	return int(data[index * STRIDE])


## Value 0-3 (a, b, c, d) of an event.
func value(index: int, field: int) -> float:
	return data[index * STRIDE + 1 + field]


func has_kind(kind: int) -> bool:
	for index: int in count():
		if kind_at(index) == kind:
			return true
	return false


func clear() -> void:
	data.clear()
