class_name LateCatalog
extends RefCounted
## What comes only after the ending (docs/second-half.md): four bugs and two guests, one after the
## other, and what they and the second bosses do in numbers. The habits are in TdLate and in the
## acts.

## The order they arrive in. The newest one is in every run until the next one comes, from DEBUT on.
const ORDER: Array[int] = [
	EnemyCatalog.Kind.SLUG,
	EnemyCatalog.Kind.MANTIS,
	EnemyCatalog.Kind.CLICK_BEETLE,
	EnemyCatalog.Kind.SEXTON,
	EnemyCatalog.Kind.SHIELDBUG,
	EnemyCatalog.Kind.BOMBARDIER,
]
const COUNT: int = 6
## Runs after the ending from one to the next.
const EVERY: int = 2
## The newest one is never there before this wave.
const DEBUT: int = 8
## Share of a crowd that is one of them, and how often a crowd has any beside the first one.
const SHARE: float = 0.35
const CHANCE: float = 0.55

## The slug leaves a trail: everybody else is so much faster on it, for so long.
const TRAIL_LOOK: float = 0.2
const TRAIL_SECONDS: float = 7.0
const TRAIL_SPEED: float = 1.4
## The click beetle snaps over the walls once, when it is hurt below this: how far, how many steps
## it has to save, and how long it flies.
const SNAP_BELOW: float = 0.5
const SNAP_REACH: float = 2.3
const SNAP_WORTH: int = 3
const SNAP_SECONDS: float = 0.4
## The bombardier fires once, when it is hurt below this: toys so close are blinded for a while.
const BLAST_BELOW: float = 0.5
const BLAST_RADIUS: float = 1.7
const BLAST_SECONDS: float = 2.5
## Whoever walks beside a shield bug takes only this share of a hit.
const COVER_LOOK: float = 0.3
const COVER_RADIUS: float = 1.3
const COVER_SHARE: float = 0.5
## The mantis eats a bug beside her every so often, and its health is hers. Up to so many times her
## own.
const MEAL_SECONDS: float = 1.3
const MEAL_RADIUS: float = 1.3
const FATTEST: float = 4.0
## The sexton raises who fell where he walks by: with this share of their health, each one once, and
## no more graves than this.
const GRAVE_RADIUS: float = 1.0
const RISEN_HP: float = 0.5
const MOST_GRAVES: int = 14

## The bed bug splits in two below this share of its health.
const SPLIT_BELOW: float = 0.5
## The blowfly flies, sits down, and flies again.
const FLY_SECONDS: float = 3.2
const SIT_SECONDS: float = 3.4
## The big pill bug rolls: how often, how long, how fast, and what gets through.
const ROLL_PAUSE: float = 7.0
const ROLL_SECONDS: float = 2.6
const ROLL_SPEED: float = 2.2
const ROLL_DAMAGE: float = 0.15
## The longhorn creaks and everybody else runs.
const CREAK_PAUSE: float = 7.0
const CREAK_SECONDS: float = 2.2
const CREAK_SPEED: float = 1.8
## The mole cricket goes under the ground below each of these shares and comes up so many cells on.
const DIG_BELOW: PackedFloat32Array = [0.75, 0.5, 0.25]
const DIG_CELLS: int = 6
const DIG_SECONDS: float = 1.6
## What gets through to a bug on such a trip.
const AWAY_DAMAGE: float = 0.1
## The diving beetle in the water: what gets through, and how fast it is there.
const DIVE_DAMAGE: float = 0.3


## Has this one arrived when so many of them have?
static func has_come(kind: int, arrived: int) -> bool:
	return ORDER.find(kind) >= 0 and ORDER.find(kind) < arrived


## The newest one, -1 before the first.
static func newest(arrived: int) -> int:
	return ORDER[mini(arrived, COUNT) - 1] if arrived > 0 else -1


## The ones for the crowds, or the guests, that have arrived.
static func come(arrived: int, guests: bool) -> Array[int]:
	var kinds: Array[int] = []
	for kind: int in ORDER.slice(0, clampi(arrived, 0, COUNT)):
		if EnemyCatalog.is_guest(kind) == guests:
			kinds.append(kind)
	return kinds
