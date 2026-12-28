class_name Road
extends RefCounted
## The way through the house (docs/road.md). Every win gives a key, whatever it was about, and a
## lost run that got far half a one, so nobody is stuck. The keys open the doors for good.

## Keys for the door of every room, and for the short night.
const DOORS: PackedInt32Array = [0, 1, 3, 5, 8, 10]
const NIGHT_KEYS: int = 4
## A lost run past this many waves is worth half a key.
const HALF_FROM: int = 8
## Wins in any room until more ways to play open.
const KEEPSAKE_WINS: int = 2
const LADDER_WINS: int = 2
const ENDLESS_WINS: int = 3
## Places kept to know where the player has just been, and how often in a row is enough.
const TRAIL: int = 6
const ENOUGH: int = 2
const NIGHT_PLACE: String = "night"
const BOX_PLACE: String = "box"
## So many deeds lie behind the player before one of them is offered again.
const TRIED: int = 4
## The puzzle box that teaches the rule behind a door.
const BOXES: Dictionary[int, String] = {
	RoomCatalog.Room.KITCHEN: "treadmill",
	RoomCatalog.Room.BATHROOM: "pipe_dream",
	RoomCatalog.Room.ATTIC: "round_the_box",
	RoomCatalog.Room.GARDEN: "two_addresses",
}


static func keys(data: Dictionary) -> int:
	var total: int = int(MetaProgress.record(data, NightCatalog.SHORT_RECORD) >= NightCatalog.SHORT)
	for room: int in RoomCatalog.COUNT:
		total += int(MetaProgress.room_wins(data, room) > 0)
		total += MetaProgress.deeds_done(data, room).size()
	@warning_ignore("integer_division")
	return total + halves(data) / 2


static func halves(data: Dictionary) -> int:
	return maxi(SimJson.int_of(data.get("halves")), 0)


## Was this open before the doors had keys? Old saves lose nothing.
static func was_open(data: Dictionary, thing: String) -> bool:
	return SimJson.array_of(data.get("opened")).has(thing)


static func door_open(data: Dictionary, room: int) -> bool:
	if MetaProgress.room_wins(data, room) > 0:
		return true
	if room == RoomCatalog.Room.CELLAR and not LateBook.is_home(data):
		return false
	return keys(data) >= DOORS[room] or was_open(data, "room:%s" % RoomCatalog.IDS[room])


static func keepsakes_open(data: Dictionary) -> bool:
	return MetaProgress.wins(data) >= KEEPSAKE_WINS or was_open(data, "keepsakes")


static func ladder_open(data: Dictionary) -> bool:
	return MetaProgress.wins(data) >= LADDER_WINS or was_open(data, "ladder")


static func endless_open(data: Dictionary) -> bool:
	return MetaProgress.wins(data) >= ENDLESS_WINS or was_open(data, "endless")


## After the bathroom, and with the keys for it.
static func short_night_open(data: Dictionary, full_game: bool) -> bool:
	var seen: bool = MetaProgress.room_best_wave(data, RoomCatalog.Room.BATHROOM) >= HALF_FROM
	return full_game and (keys(data) >= NIGHT_KEYS and seen)


## The next door that is still shut, -1 when all are open. The cellar is spoken of after the ending.
static func next_door(data: Dictionary, full_game: bool) -> int:
	for room: int in RoomCatalog.COUNT if LateBook.is_home(data) else RoomCatalog.HOUSE:
		if RoomCatalog.needs_full_game(room) and not full_game:
			continue
		if not door_open(data, room):
			return room
	return -1


## Keys missing for a door, rounded up.
static func missing(data: Dictionary, room: int) -> int:
	return maxi(DOORS[room] - keys(data), 0)


## Is only half a key missing for the next whole one?
static func has_half(data: Dictionary) -> bool:
	return halves(data) % 2 == 1


## Books where a run was played and what it left. keys_before: what keys() said before the run.
static func walk(
	data: Dictionary, place: String, waves: int, keys_before: int, won: bool = false
) -> void:
	_note(data, "trail", place, TRAIL)
	if keys(data) == keys_before and (won or waves >= HALF_FROM):
		data["halves"] = halves(data) + (2 if won else 1)


## Books the goal of a run. Every lost climb makes the next one offered easier.
static func book(data: Dictionary, sim: TdSim) -> void:
	if DeedCatalog.is_valid(sim.plan.deed):
		_note(data, "tried", DeedCatalog.IDS[sim.plan.deed], TRIED)
	var reached: bool = sim.phase == TdSim.Phase.WON
	if DeedCatalog.is_valid(sim.plan.deed):
		reached = TdDeed.is_done(sim)
	Falls.book(data, Falls.kind_of(sim), reached)


## A solved puzzle box is a stop on the way, too.
static func rest(data: Dictionary) -> void:
	_note(data, "trail", BOX_PLACE, TRAIL)


static func is_rested(data: Dictionary) -> bool:
	var trail: Array = SimJson.array_of(data.get("trail"))
	return not trail.is_empty() and str(trail[-1]) == BOX_PLACE


## Runs in a row that brought nothing new. Then something else comes before the next one.
static func dry(data: Dictionary) -> int:
	return maxi(SimJson.int_of(data.get("dry")), 0)


static func _note(data: Dictionary, list: String, word: String, most: int) -> void:
	var words: Array = SimJson.array_of(data.get(list)).duplicate()
	words.append(word)
	data[list] = words.slice(maxi(words.size() - most, 0))


## How many of the last runs in a row were in this place. A box in between is no run.
static func in_a_row(data: Dictionary, place: String) -> int:
	var trail: Array = SimJson.array_of(data.get("trail"))
	var count: int = 0
	for index: int in range(trail.size() - 1, -1, -1):
		if str(trail[index]) == BOX_PLACE:
			continue
		if str(trail[index]) != place:
			break
		count += 1
	return count


static func is_tired_of(data: Dictionary, room: int) -> bool:
	return in_a_row(data, RoomCatalog.IDS[room]) >= ENOUGH


## Index of the box that belongs to the newest door, -1 when it is solved or no door is open.
static func box_ahead(data: Dictionary, full_game: bool) -> int:
	if not full_game:
		return -1
	var solved: Array = MetaProgress.puzzles_solved(data)
	for room: int in range(RoomCatalog.HOUSE - 1, 0, -1):
		if door_open(data, room):
			var fresh: bool = MetaProgress.room_wins(data, room) == 0
			return (
				PuzzleCatalog.index_of(BOXES[room]) if fresh and not solved.has(BOXES[room]) else -1
			)
	return -1


## Boxes of the road open with their door, the others one after the other.
static func box_open(data: Dictionary, index: int, full_game: bool) -> bool:
	var solved: Array = MetaProgress.puzzles_solved(data)
	if PuzzleCatalog.is_open(index, solved, full_game):
		return true
	if not full_game or index < 0 or index >= PuzzleCatalog.count():
		return false
	var room: Variant = BOXES.find_key(PuzzleCatalog.id_of(index))
	return room != null and door_open(data, int(str(room)))


## The box to offer after a run: the one of the newest door, then the first open one in a room the
## player knows. -1 without one.
static func fitting_box(data: Dictionary, full_game: bool) -> int:
	var ahead: int = box_ahead(data, full_game)
	if ahead >= 0:
		return ahead
	var solved: Array = MetaProgress.puzzles_solved(data)
	for index: int in PuzzleCatalog.count():
		if solved.has(PuzzleCatalog.id_of(index)) or not box_open(data, index, full_game):
			continue
		if MetaCatalog.room_open(data, PuzzleCatalog.puzzle(index).room, full_game):
			return index
	return -1


## The deed to try next, NONE without one: in a room that was won, not where the player has just
## been twice, and the room with the fewest deeds first.
static func next_deed(data: Dictionary, full_game: bool) -> int:
	var best: int = DeedCatalog.NONE
	var least: int = 1000
	var tried: Array = SimJson.array_of(data.get("tried"))
	for room: int in RoomCatalog.COUNT:
		if not deeds_open(data, room, full_game) or is_tired_of(data, room):
			continue
		var done: Array[int] = MetaProgress.deeds_done(data, room)
		# Another room than the last one when there is a choice.
		var weight: int = (
			done.size() * 10 + 5 * int(in_a_row(data, RoomCatalog.IDS[room]) > 0) + room
		)
		for deed: int in DeedCatalog.of_room(room):
			# One that was just broken waits until the others had their turn.
			var here: int = weight + 100 * (tried.rfind(DeedCatalog.IDS[deed]) + 1)
			if not done.has(deed) and here < least:
				least = here
				best = deed
	return best


## Deeds wait in every room that was won.
static func deeds_open(data: Dictionary, room: int, full_game: bool) -> bool:
	return MetaProgress.room_wins(data, room) > 0 and MetaCatalog.room_open(data, room, full_game)


## Did the player find this keepsake, in the room that gives it?
static func has_keepsake(data: Dictionary, keepsake: int) -> bool:
	if not KeepsakeCatalog.is_valid(keepsake) or not keepsakes_open(data):
		return false
	return MetaProgress.room_wins(data, KeepsakeCatalog.room_of(keepsake)) > 0
