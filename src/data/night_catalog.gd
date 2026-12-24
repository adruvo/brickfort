class_name NightCatalog
extends RefCounted
## The long night: all five rooms in one go, for the player who has won them all. Every room is held
## for six waves; then the bricks stay behind and only a few toys fit into the suitcase for the next
## one. Hearts and stickers go along. The next night is harder, and there is always a next one.

const ROOMS: int = 5
## Waves in every room.
const WAVES: int = 6
## Toys that fit into the suitcase.
const PACK: int = 4
## Hearts for a room that was held.
const LIVES: int = 3

# The numbers of the rules, by the place of the room in the night.
## The first wave of a room is this one of a normal run; the last room ends with its boss.
const FROM_WAVE: PackedInt32Array = [4, 7, 10, 12, 15]
const START_COINS: PackedInt32Array = [260, 360, 460, 560, 700]
const START_BRICKS: PackedInt32Array = [5, 6, 7, 8, 8]
const BRICKS_AFTER: int = 2
const STICKER_AFTER: int = 3
const HEALTH: PackedFloat32Array = [1.0, 0.95, 0.85, 0.8, 0.75]
## More health for every night after the first.
const NIGHT_HEALTH: float = 0.15
## Rules that make a room harder: from the second night on one room, then one more every night.
const TWISTS: Array[int] = [
	TwistCatalog.Twist.SWARM,
	TwistCatalog.Twist.GIANTS,
	TwistCatalog.Twist.RUSH,
	TwistCatalog.Twist.THRIFT,
	TwistCatalog.Twist.CHAMPIONS,
]
const STARS_ROOM: int = 4
const STARS_NIGHT: int = 10
## Rooms held in the deepest night, counted through all nights (MetaProgress.record).
const RECORD: String = "night_rooms"


## The five rooms in the order of this night.
static func route(night_seed: int) -> Array[int]:
	var rooms: Array[int] = []
	rooms.assign(range(ROOMS))
	SimRng.new(SimRng.seed_from_string("night-route-%d" % night_seed)).shuffle(rooms)
	return rooms


## The rule that bends every room of the route, -1 for none.
static func twists(night_seed: int, night: int) -> Array[int]:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("night-rules-%d" % night_seed))
	var rules: Array[int] = TWISTS.duplicate()
	var places: Array[int] = []
	places.assign(range(ROOMS))
	rng.shuffle(rules)
	rng.shuffle(places)
	var found: Array[int] = []
	found.resize(ROOMS)
	found.fill(-1)
	for index: int in clampi(night - 1, 0, ROOMS):
		found[places[index]] = rules[index]
	return found


static func health(night: int, leg: int) -> float:
	return HEALTH[leg] * (1.0 + NIGHT_HEALTH * float(night - 1))


static func is_open(data: Dictionary, full_game: bool) -> bool:
	return full_game and MetaProgress.room_wins(data, RoomCatalog.Room.GARDEN) > 0


## Nights held from the first room to the last.
static func held(data: Dictionary) -> int:
	@warning_ignore("integer_division")
	return MetaProgress.record(data, RECORD) / ROOMS


## The night to play next.
static func next(data: Dictionary) -> int:
	return held(data) + 1


## Rooms held in the next night so far.
static func rooms_in_next(data: Dictionary) -> int:
	return MetaProgress.record(data, RECORD) % ROOMS
