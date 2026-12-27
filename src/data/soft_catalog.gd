class_name SoftCatalog
extends RefCounted
## A goal that was lost twice comes back in a softer form (docs/road.md): more hearts, a head start
## and weaker bugs, a night with two rooms. The menu says so before the run, and it counts in full.

const MOST: int = 3
const HEARTS: int = 2
## Health of the bugs by how soft it is.
const HEALTH: PackedFloat32Array = [1.0, 0.55, 0.42, 0.34]
const NIGHT_ROOMS: int = 2
## The first gifts of a parcel (HelpParcel) as a head start.
const GIFTS: int = 3


static func hearts(soft: int) -> int:
	return HEARTS * clampi(soft, 0, MOST)


## The rules of a run that is so soft (Rule). The hearts come on top of any limit of the ladder.
static func rules(soft: int) -> Array:
	if soft <= 0:
		return []
	return HelpParcel.rules(GIFTS) + [[Rule.Kind.BUG_HP, HEALTH[clampi(soft, 0, MOST)]]]
