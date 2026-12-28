class_name WhimCatalog
extends RefCounted
## The whims of the house after the ending (docs/late-game.md): each takes away one thing a good
## floor was always built on. They bend a normal run of a room that was won, one or two together,
## and rooms of the long nights. The order is part of the save format.

enum Whim { BISCUIT, QUARREL, MOONLIGHT, SCENT }

const COUNT: int = 4
const NONE: int = -1
const IDS: PackedStringArray = ["biscuit", "quarrel", "moonlight", "scent"]
## So many at most in one run.
const TOGETHER: int = 2
## A whim that is new to the player, and the second one of a pair, wakes before this wave: the floor
## that was right until then has to be turned over. The house stirs so many waves before.
const WAKES: int = 11
const NOTICE: int = 2

## What each of them does (Rule). The health evens them out.
const _RULES: Array[Array] = [
	[[Rule.Kind.BISCUIT, 1.0], [Rule.Kind.BUG_HP, 0.75]],
	[[Rule.Kind.QUARREL, 1.0], [Rule.Kind.BUG_HP, 0.75]],
	[[Rule.Kind.MOONLIGHT, 1.0], [Rule.Kind.BUG_HP, 0.8]],
	[[Rule.Kind.SCENT, 1.0], [Rule.Kind.BUG_HP, 0.9]],
]

## The biscuit: whoever had its crumb is well again, so much faster, and feels this share of a hit.
const FED_SPEED: float = 1.4
const FED_SHARE: float = 0.2
## So many steps from the nearest hole it lies: the front of the floor has to kill.
const FROM_HOLE: Vector2i = Vector2i(3, 5)
## Toys that drowse in the moonlight or quarrel with one beside them work on at this share of the
## pace.
const SLOW_PACE: float = 0.35
## The moonlight: on these brick colors (GameColors.BRICKS) toys drowse, on the dark ones they are
## awake.
const PALE_BRICKS: Array[int] = [0, 1, 4]
## The scent: so many cells where most bugs fell, at least so many on each, how fast the next ones
## are there and what they feel of a hit.
const SCENT_CELLS: int = 9
const SCENT_LEAST: int = 2
const SCENT_SPEED: float = 1.5
const SCENT_SHARE: float = 0.15
## The biscuit lies on one of these cells.
const _MIDDLE: Rect2i = Rect2i(3, 5, 5, 5)


static func is_valid(whim: int) -> bool:
	return whim >= 0 and whim < COUNT


static func whim_of(id: String) -> int:
	return IDS.find(id)


## The rules of all whims of a run.
static func rules(whims: Array[int]) -> Array:
	var all: Array = []
	for whim: int in whims:
		all.append_array(_RULES[whim])
	return all


## Can this whim come to this room? In the garden the box itself moves on.
static func fits(room: int, whim: int) -> bool:
	return whim != Whim.BISCUIT or room != RoomCatalog.Room.GARDEN


## Every pair of them, for the evenings with two.
static func pairs() -> Array[Vector2i]:
	var all: Array[Vector2i] = []
	for one: int in COUNT:
		for two: int in range(one + 1, COUNT):
			all.append(Vector2i(one, two))
	return all


## The number of a set of whims, whatever their order: 1 for the first one alone.
static func mask(whims: Array[int]) -> int:
	var bits: int = 0
	for whim: int in whims:
		bits |= 1 << whim
	return bits


static func of_mask(bits: int) -> Array[int]:
	var whims: Array[int] = []
	for whim: int in COUNT:
		if bits & (1 << whim) != 0:
			whims.append(whim)
	return whims


## The whim that bends every room of a long night, -1 for none: from the second night on one room of
## those without another rule, then one more every night.
static func of_night(
	night_seed: int, night: int, known: Array[int], bent: Array[int]
) -> Array[int]:
	var found: Array[int] = []
	found.resize(bent.size())
	found.fill(NONE)
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("night-whims-%d" % night_seed))
	var rooms: Array[int] = []
	for room: int in bent.size():
		if bent[room] < 0:
			rooms.append(room)
	rng.shuffle(rooms)
	for room: int in rooms.slice(0, clampi(night - 1, 0, rooms.size())):
		var fitting: Array[int] = known.filter(func(whim: int) -> bool: return fits(room, whim))
		if not fitting.is_empty():
			found[room] = fitting[rng.pick_index(fitting.size())]
	return found


## Are toys awake on a brick of this color in the moonlight?
static func is_awake(color: int) -> bool:
	return not PALE_BRICKS.has(color)


## Where the biscuit may lie, the best place first: near the middle, then anywhere, and never where
## the room itself puts something.
static func biscuits(room: int, run_seed: int) -> Array[Vector2i]:
	var taken: Dictionary[Vector2i, bool] = {}
	for turned: bool in [false, true]:
		for cell: Vector2i in RoomCatalog.belts(room, run_seed, turned):
			taken[cell] = true
	for cell: Vector2i in RoomCatalog.pipe(room, run_seed):
		taken[cell] = true
	for stage: int in MoveCatalog.DRAINS if MoveCatalog.moves(room) else 0:
		for cell: Vector2i in MoveCatalog.ball(room, run_seed, stage):
			taken[cell] = true
		for cell: Vector2i in MoveCatalog.pipe(room, run_seed, stage, MoveCatalog.DRAINS):
			taken[cell] = true
	taken[RoomCatalog.goal(room)] = true
	var middle: Array[Vector2i] = []
	var beside: Array[Vector2i] = []
	for y: int in range(1, RugSize.HEIGHT - 1):
		for x: int in range(1, RugSize.WIDTH - 1):
			var cell: Vector2i = Vector2i(x, y)
			if not taken.has(cell):
				(middle if _MIDDLE.has_point(cell) else beside).append(cell)
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("biscuit-%d" % run_seed))
	rng.shuffle(middle)
	rng.shuffle(beside)
	return middle + beside


static func name_key(whim: int) -> String:
	return "WHIM_%s" % IDS[whim].to_upper() if is_valid(whim) else ""


static func text_key(whim: int) -> String:
	return name_key(whim) + "_TEXT"
