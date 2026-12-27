class_name DailyRules
extends RefCounted
## What makes one day's run different from the next, the same for everybody: the room, a
## toy box of the day (six toys in the full game) and one rule twist. A different box every
## day asks for a different maze, so the daily run does not become the same build.

## Toys in the box of the day in the full game. The tin soldier is always one of them, so
## flyers can be fought from the first wave.
const BOX_SIZE: int = 6
## Toys that hit nothing alone; at most one in a box.
const SUPPORT_LIMIT: int = 1
## Toys in a box that can hit flyers, the soldier included.
const FLYER_TOYS: int = 2

## Index of the twist, -1 for none.
var twist: int = -1
## The toys of the run. Empty means every toy of the setup.
var toys: Array[int] = []


static func for_date(date_key: String, full_game: bool) -> DailyRules:
	var rules: DailyRules = DailyRules.new()
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("daily-rules-%s" % date_key))
	if full_game:
		rules.toys = _box(rng)
	var pool: Array[int] = []
	for candidate: int in TwistCatalog.COUNT:
		# "No water" means nothing on a day without the water pistol.
		# Nor may it take the only pair of the box apart.
		var dry: bool = candidate == TwistCatalog.Twist.DRY
		var spark: Array[int] = [PairCatalog.Pair.SPARK]
		var no_water: bool = not rules.toys.has(ToyCatalog.Toy.WATER)
		if not (dry and full_game and (no_water or PairCatalog.within(rules.toys) == spark)):
			pool.append(candidate)
	rules.twist = pool[rng.pick_index(pool.size())]
	return rules


## The setup of the run: the edition's toys, cut down to the box of the day.
func setup(full_game: bool) -> RunSetup:
	var fair: RunSetup = RunSetup.everything() if full_game else RunSetup.new()
	if toys.is_empty():
		return fair
	for toy: int in ToyCatalog.COUNT:
		fair.toys[toy] = toys.has(toy)
	return fair


func twists() -> Array[int]:
	var result: Array[int] = []
	if TwistCatalog.is_valid(twist):
		result.append(twist)
	return result


static func _box(rng: SimRng) -> Array[int]:
	var others: Array[int] = []
	for toy: int in ToyCatalog.COUNT:
		if toy != ToyCatalog.Toy.SOLDIER:
			others.append(toy)
	rng.shuffle(others)
	# Two toys that do something together come first (docs/together.md).
	var pair: Vector2i = PairCatalog.TOYS[rng.pick_index(PairCatalog.COUNT)]
	for toy: int in [pair.x, pair.y]:
		others.erase(toy)
		others.push_front(toy)
	var box: Array[int] = [ToyCatalog.Toy.SOLDIER]
	var support: int = 0
	var flyers: int = 1
	for toy: int in others:
		if box.size() >= BOX_SIZE:
			break
		if ToyCatalog.is_support(toy):
			if support >= SUPPORT_LIMIT:
				continue
			support += 1
		var left: int = BOX_SIZE - box.size()
		var hits: bool = ToyCatalog.hits_flying(toy)
		# The last places go to toys that hit flyers until there are enough of them.
		if not hits and flyers < FLYER_TOYS and left <= FLYER_TOYS - flyers:
			continue
		flyers += 1 if hits else 0
		box.append(toy)
	box.sort()
	return box
