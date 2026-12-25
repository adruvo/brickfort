class_name BugCounsel
extends RefCounted
## What helps against a bug, as the player reads it on the note of the wave: one short line about
## its trick and the toys that answer it. Follows from the rules (who flies, who is armored, who
## cannot be slowed), it is advice and changes nothing.

## Toys shown for one bug at most.
const SHOWN: int = 3

## Best answer first. Later ones step in for toys the player does not own yet.
const _ANSWERS: Dictionary[int, Array] = {
	EnemyCatalog.Kind.ANT:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN],
	EnemyCatalog.Kind.SPIDER:
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP],
	EnemyCatalog.Kind.BUNNY:
	[ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.BEETLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TOP, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TRAIN],
	EnemyCatalog.Kind.WASP:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.FROG, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.QUEEN:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.DUSTLING: [ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TOP, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.ROACH:
	[ToyCatalog.Toy.CLAY, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.FRUIT_FLY:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.SNAIL:
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.ROACH_KING:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.SILVERFISH:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.DOLL],
	EnemyCatalog.Kind.WOODLOUSE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.FROG, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.CENTIPEDE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TOP],
	EnemyCatalog.Kind.FIREFLY:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.LONGLEGS:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.STAG:
	[ToyCatalog.Toy.CLAY, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.EARWIG:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.DOLL],
	EnemyCatalog.Kind.CATERPILLAR:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.BUTTERFLY:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.DUNG_BEETLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.DRUMMER:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.FROG, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.PLANE],
	EnemyCatalog.Kind.THIEF:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.MOTH:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.MOLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.LENS, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.LOCKSMITH:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.WEAVER:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.TWIN:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.LAMP_MOTH:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.WOODWORM:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.JACK, ToyCatalog.Toy.TOP, ToyCatalog.Toy.MARBLE],
}


## The toys that answer this bug, only from those the run may use.
static func toys(kind: int, setup: RunSetup) -> Array[int]:
	var result: Array[int] = []
	for toy: int in _ANSWERS.get(kind, []):
		if setup.allows_toy(toy) and result.size() < SHOWN:
			result.append(toy)
	return result


## A few words about the trick of the bug.
static func trait_key(kind: int) -> String:
	return "BUG_%s_SHORT" % EnemyCatalog.IDS[kind].to_upper()
