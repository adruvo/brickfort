class_name RoomCatalog
extends RefCounted
## The rooms a run can take place in: where the bugs come in, where the toy box stands,
## the mazing rule of the room and what a profile needs to play it.

enum Room { BEDROOM, KITCHEN, BATHROOM, ATTIC, GARDEN, CELLAR }
## Direction a belt tile moves what stands on it.
enum Belt { NONE, RIGHT, LEFT, UP, DOWN }

const COUNT: int = 6
## The rooms of the house that lead to the ending. The cellar lies behind it.
const HOUSE: int = 5
const IDS: PackedStringArray = ["bedroom", "kitchen", "bathroom", "attic", "garden", "cellar"]
## The belts of the kitchen turn around after these waves.
const BELT_TURN_WAVES: PackedInt32Array = [4, 8, 12, 16]
## Speed on a belt: carried along, or walking against it.
const BELT_WITH: float = 1.8
const BELT_AGAINST: float = 0.5
const BELT_LAYOUTS: int = 3
## In the garden the toy box rolls on after this many waves.
const BOX_STAYS: int = 3

## How long a good walk is here, against the bedroom (RunReview).
const WALK: PackedFloat32Array = [1.0, 1.1, 0.9, 0.75, 0.8, 1.1]

const _GOALS: Array[Vector2i] = [
	Vector2i(5, 14),
	Vector2i(7, 14),
	Vector2i(2, 14),
	Vector2i(5, 7),
	Vector2i(1, 13),
	Vector2i(8, 13),
]
const _ENTRIES: Array[Array] = [
	[Vector2i(5, 0), Vector2i(0, 4)],
	[Vector2i(2, 0), Vector2i(0, 8)],
	[Vector2i(8, 0), Vector2i(10, 5)],
	[Vector2i(5, 0), Vector2i(5, 14)],
	[Vector2i(3, 0), Vector2i(8, 0)],
	[Vector2i(2, 0), Vector2i(0, 9)],
]
## The two ends of the pipe in the bathroom, one line per floor.
const _PIPES: Array[Array] = [
	[Vector2i(8, 4), Vector2i(2, 10)],
	[Vector2i(3, 3), Vector2i(8, 11)],
	[Vector2i(5, 3), Vector2i(5, 11)],
]
## The three places of the wagon with the toy box in the garden, one line per floor.
const _STOPS: Array[Array] = [
	[Vector2i(1, 13), Vector2i(9, 11), Vector2i(4, 8)],
	[Vector2i(5, 13), Vector2i(9, 7), Vector2i(1, 9)],
	[Vector2i(9, 13), Vector2i(1, 11), Vector2i(6, 8)],
]
## Straight belts per kitchen layout: [first cell, last cell]. The direction runs from the
## first cell to the last one until the belts turn around.
const _BELTS: Array[Array] = [
	[[Vector2i(2, 4), Vector2i(9, 4)], [Vector2i(8, 10), Vector2i(1, 10)]],
	[[Vector2i(3, 2), Vector2i(3, 8)], [Vector2i(8, 11), Vector2i(8, 4)]],
	[
		[Vector2i(3, 4), Vector2i(7, 4)],
		[Vector2i(8, 4), Vector2i(8, 8)],
		[Vector2i(8, 9), Vector2i(4, 9)],
		[Vector2i(3, 9), Vector2i(3, 5)],
	],
]


static func is_valid(room: int) -> bool:
	return room >= 0 and room < COUNT


static func room_of(id: String) -> int:
	return IDS.find(id)


static func goal(room: int) -> Vector2i:
	return _GOALS[room]


## Entry 0 is at the top edge, entry 1 at another edge of the play area.
static func entries(room: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for cell: Vector2i in _ENTRIES[room]:
		result.append(cell)
	return result


## The step from an entry to the place just outside the rug where its bugs start.
static func outside(entry: Vector2i) -> Vector2i:
	if entry.y == 0:
		return Vector2i.UP
	if entry.y == RugSize.HEIGHT - 1:
		return Vector2i.DOWN
	return Vector2i.LEFT if entry.x == 0 else Vector2i.RIGHT


## The two ends of the pipe of a room, empty without one. The seed picks the floor.
static func pipe(room: int, run_seed: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if room == Room.BATHROOM:
		for cell: Vector2i in _PIPES[posmod(run_seed, _PIPES.size())]:
			result.append(cell)
	return result


## The places the wagon with the toy box rolls to one after the other, empty in the rooms
## where the box stands still. The seed picks the floor.
static func stops(room: int, run_seed: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if room == Room.GARDEN:
		for cell: Vector2i in _STOPS[posmod(run_seed, _STOPS.size())]:
			result.append(cell)
	return result


## How many times the wagon rolled on before this wave.
static func box_moves(wave: int) -> int:
	@warning_ignore("integer_division")
	return (maxi(wave, 1) - 1) / BOX_STAYS


## Belt tiles of a room as cell -> Belt. The layout follows from the seed, so every run in
## the kitchen starts with one of three floors.
static func belts(room: int, run_seed: int, turned: bool) -> Dictionary[Vector2i, int]:
	var result: Dictionary[Vector2i, int] = {}
	if room != Room.KITCHEN:
		return result
	for line: Array in _BELTS[posmod(run_seed, BELT_LAYOUTS)]:
		var from: Vector2i = line[0]
		var to: Vector2i = line[1]
		var way: Vector2i = (to - from).sign()
		var cell: Vector2i = from
		while true:
			result[cell] = belt_of(-way if turned else way)
			if cell == to:
				break
			cell += way
	return result


static func belt_of(way: Vector2i) -> int:
	match way:
		Vector2i.RIGHT:
			return Belt.RIGHT
		Vector2i.LEFT:
			return Belt.LEFT
		Vector2i.UP:
			return Belt.UP
		Vector2i.DOWN:
			return Belt.DOWN
	return Belt.NONE


static func belt_way(belt: int) -> Vector2i:
	match belt:
		Belt.RIGHT:
			return Vector2i.RIGHT
		Belt.LEFT:
			return Vector2i.LEFT
		Belt.UP:
			return Vector2i.UP
		Belt.DOWN:
			return Vector2i.DOWN
	return Vector2i.ZERO


## Do the belts run backwards in this wave?
static func belts_turned(wave: int) -> bool:
	var turns: int = 0
	for after: int in BELT_TURN_WAVES:
		if wave > after:
			turns += 1
	return turns % 2 == 1


## The room that has to be played first, -1 for the first one.
static func before(room: int) -> int:
	return room - 1


static func needs_full_game(room: int) -> bool:
	return room != Room.BEDROOM


static func name_key(room: int) -> String:
	return "ROOM_%s_NAME" % IDS[room].to_upper() if is_valid(room) else ""


static func text_key(room: int) -> String:
	return "ROOM_%s_TEXT" % IDS[room].to_upper() if is_valid(room) else ""
