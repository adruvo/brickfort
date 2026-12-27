class_name NightCatalog
extends RefCounted
## The long night: all five rooms in one go, for the player who has won them all. Every room is held
## for six waves; then the bricks stay behind and only a few toys fit into the suitcase for the next
## one. Hearts and stickers go along. The next night is harder, and there is always a next one.
## The short night is the same for beginners: three rooms, two toys, before the ending (Road).

const ROOMS: int = 5
## The number of the short night, before the first long one, and its rooms, always in this order.
const SHORT_NIGHT: int = 0
const SHORT: int = 3
## Waves in every room.
const WAVES: int = 6
## Toys that fit into the suitcase.
const PACK: int = 4
const SHORT_PACK: int = 2
## Hearts for a room that was held.
const LIVES: int = 3

# The numbers of the rules, by the place of the room in the night.
## The first wave of a room is this one of a normal run; the last room ends with its boss.
const FROM_WAVE: PackedInt32Array = [4, 7, 10, 12, 15]
const START_COINS: PackedInt32Array = [260, 360, 460, 560, 700]
const START_BRICKS: PackedInt32Array = [5, 6, 7, 8, 8]
## The same for the short night. The last room ends with its boss as well.
const SHORT_FROM_WAVE: PackedInt32Array = [5, 10, 15]
const SHORT_COINS: PackedInt32Array = [280, 420, 620]
const SHORT_BRICKS: PackedInt32Array = [5, 7, 9]
const SHORT_HEALTH: PackedFloat32Array = [0.9, 0.8, 0.7]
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
## Rooms held in the best short night.
const SHORT_RECORD: String = "short_night"


static func rooms_of(night: int) -> int:
	return SHORT if night == SHORT_NIGHT else ROOMS


static func pack_of(night: int) -> int:
	return SHORT_PACK if night == SHORT_NIGHT else PACK


## The rooms in the order of this night.
static func route(night_seed: int, night: int = 1) -> Array[int]:
	var rooms: Array[int] = []
	rooms.assign(range(rooms_of(night)))
	if night == SHORT_NIGHT:
		return rooms
	SimRng.new(SimRng.seed_from_string("night-route-%d" % night_seed)).shuffle(rooms)
	return rooms


## The rule that bends every room (RoomCatalog.Room), -1 for none.
static func twists(night_seed: int, night: int) -> Array[int]:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("night-rules-%d" % night_seed))
	var rules: Array[int] = TWISTS.duplicate()
	var rooms: Array[int] = []
	rooms.assign(range(ROOMS))
	rng.shuffle(rules)
	rng.shuffle(rooms)
	var found: Array[int] = []
	found.resize(ROOMS)
	found.fill(-1)
	for index: int in clampi(night - 1, 0, ROOMS):
		found[rooms[index]] = rules[index]
	return found


static func health(night: int, leg: int) -> float:
	if night == SHORT_NIGHT:
		return SHORT_HEALTH[leg]
	return HEALTH[leg] * (1.0 + NIGHT_HEALTH * float(night - 1))


static func from_wave(night: int, leg: int) -> int:
	return SHORT_FROM_WAVE[leg] if night == SHORT_NIGHT else FROM_WAVE[leg]


static func coins(night: int, leg: int) -> int:
	return SHORT_COINS[leg] if night == SHORT_NIGHT else START_COINS[leg]


static func bricks(night: int, leg: int) -> int:
	return SHORT_BRICKS[leg] if night == SHORT_NIGHT else START_BRICKS[leg]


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
