class_name KitCatalog
extends RefCounted
## The kit of six: four suggestions, one for each way to win, and what makes a kit whole
## (docs/together.md).

enum Build { LONG_WAY, CORNER, WALL, HUNTERS }
enum Flaw { NONE, SIZE, FLYERS, HURT, CHEAP }

const SIZE: int = 6
const COUNT: int = 4
const IDS: PackedStringArray = ["long_way", "corner", "wall", "hunters"]
const LEAST_HURT: int = 3
## Half of the coins of the first wave: two of them can stand before anybody comes.
const CHEAP: int = 95


static func name_key(build: int) -> String:
	return "KIT_%s" % IDS[build].to_upper()


static func text_key(build: int) -> String:
	return name_key(build) + "_TEXT"


## What is missing in a kit out of these toys, Flaw.NONE when it is whole.
static func flaw(kit: Array[int], owned: Array[int]) -> Flaw:
	if kit.size() != mini(SIZE, owned.size()):
		return Flaw.SIZE
	var up: int = 0
	var hurt: int = 0
	var cheap: int = 0
	for toy: int in kit:
		up += int(ToyFacts.REACH_UP.has(toy))
		if not ToyFacts.HARMLESS.has(toy):
			hurt += 1
			cheap += int(ToyCatalog.cost(toy) <= CHEAP)
	if up == 0:
		return Flaw.FLYERS
	if hurt < LEAST_HURT:
		return Flaw.HURT
	return Flaw.NONE if cheap > 0 else Flaw.CHEAP


static func flaw_key(what: Flaw) -> String:
	return "KIT_FLAW_%s" % str(Flaw.keys()[what])


## The kit of a build out of the toys that are owned. Always whole when they allow it.
static func suggest(build: int, owned: Array[int]) -> Array[int]:
	var kit: Array[int] = []
	for toy: int in ToyFacts.KITS[build] + ToyFacts.KIT_FILL:
		if kit.size() < SIZE and owned.has(toy) and not kit.has(toy):
			kit.append(toy)
	# Out of few toys a build may have become all help and no teeth: teeth take the last places.
	for toy: int in ToyFacts.KIT_FILL:
		var soft: int = kit.rfind_custom(ToyFacts.HARMLESS.has)
		if flaw(kit, owned) != Flaw.HURT or soft < 0:
			break
		if owned.has(toy) and not kit.has(toy) and not ToyFacts.HARMLESS.has(toy):
			kit[soft] = toy
	return kit


## The last kit as far as its toys are still owned, else the first suggestion.
static func first(last: Array[int], owned: Array[int]) -> Array[int]:
	var kit: Array[int] = []
	for toy: int in last:
		if owned.has(toy) and not kit.has(toy):
			kit.append(toy)
	return kit if flaw(kit, owned) == Flaw.NONE else suggest(Build.LONG_WAY, owned)
