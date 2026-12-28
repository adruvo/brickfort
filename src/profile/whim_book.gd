class_name WhimBook
extends RefCounted
## Which whims of the house (WhimCatalog) a player has met and won with, and which come next. A set
## of one or two whims is a number, WhimCatalog.mask().

const MET: String = "whims_met"
const WON: String = "whims_won"


## Whims come after the ending, into rooms that were won.
static func is_open(data: Dictionary, room: int, full_game: bool) -> bool:
	return LateBook.is_home(data) and Road.deeds_open(data, room, full_game)


static func met(data: Dictionary) -> Array[int]:
	return SimJson.int_list(data.get(MET), 1, 1 << WhimCatalog.COUNT)


static func won(data: Dictionary) -> Array[int]:
	return SimJson.int_list(data.get(WON), 1, 1 << WhimCatalog.COUNT)


## Was this whim met, alone or beside another one?
static func knows(data: Dictionary, whim: int) -> bool:
	return met(data).any(func(set_of: int) -> bool: return set_of & (1 << whim) != 0)


## The whims on the page of a room: the ones that were met.
static func known(data: Dictionary) -> Array[int]:
	var whims: Array[int] = []
	for whim: int in WhimCatalog.COUNT:
		if knows(data, whim):
			whims.append(whim)
	return whims


## Sets nobody told this player of: the single ones first, then every pair.
static func fresh(data: Dictionary) -> Array[int]:
	var seen: Array[int] = met(data)
	var sets: Array[int] = []
	for whim: int in WhimCatalog.COUNT:
		if not knows(data, whim):
			sets.append(1 << whim)
	if not sets.is_empty():
		return sets
	for pair: Vector2i in WhimCatalog.pairs():
		var both: int = WhimCatalog.mask([pair.x, pair.y])
		if not seen.has(both):
			sets.append(both)
	return sets


## The set for the big card: one that is new, or one that was not won yet and lost the longest ago,
## or in the end any pair. Empty before the ending.
static func next(data: Dictionary) -> Array[int]:
	if not LateBook.is_home(data):
		return []
	var sets: Array[int] = fresh(data)
	if not sets.is_empty():
		return WhimCatalog.of_mask(sets[0])
	var held: Array[int] = won(data)
	for mask: int in met(data):
		if not held.has(mask):
			return WhimCatalog.of_mask(mask)
	var pairs: Array[Vector2i] = WhimCatalog.pairs()
	var pair: Vector2i = pairs[MetaProgress.record(data, "runs") % pairs.size()]
	return [pair.x, pair.y]


## A room for these whims: open, won, and where the player has not just been. -1 without one.
static func room_for(data: Dictionary, whims: Array[int], full_game: bool) -> int:
	var best: int = -1
	var least: int = 1000
	for room: int in RoomCatalog.COUNT:
		if not is_open(data, room, full_game):
			continue
		if not whims.all(func(whim: int) -> bool: return WhimCatalog.fits(room, whim)):
			continue
		var turn: int = posmod(room - WhimCatalog.mask(whims) * 2, RoomCatalog.COUNT)
		var weight: int = turn + 100 * Road.in_a_row(data, RoomCatalog.IDS[room])
		if weight < least:
			least = weight
			best = room
	return best


## The whims of a request that this player can have in this room.
static func allowed(data: Dictionary, wanted: Array[int], room: int, full_game: bool) -> Array[int]:
	var whims: Array[int] = []
	if not is_open(data, room, full_game):
		return whims
	for whim: int in wanted.slice(0, WhimCatalog.TOGETHER):
		if WhimCatalog.is_valid(whim) and WhimCatalog.fits(room, whim) and not whims.has(whim):
			whims.append(whim)
	return whims


## A whim nobody told this player of, and the second of two, wakes in the middle of the run.
static func wakes(data: Dictionary, whims: Array[int]) -> int:
	if whims.size() == 1 and knows(data, whims[0]):
		return 1
	return WhimCatalog.WAKES if not whims.is_empty() else 1


## Books a finished run. The set that was met last stands last. True for the first win with it.
static func book(data: Dictionary, sim: TdSim) -> bool:
	if sim.plan.whims.is_empty() or NightRun.plan_of(sim) != null:
		return false
	if sim.waves_cleared + 1 < sim.plan.wakes:
		# It never woke: the player still has to meet it.
		return false
	var mask: int = WhimCatalog.mask(sim.plan.whims)
	var seen: Array[int] = met(data)
	seen.erase(mask)
	seen.append(mask)
	data[MET] = seen
	var held: Array[int] = won(data)
	if sim.phase != TdSim.Phase.WON or held.has(mask):
		return false
	held.append(mask)
	data[WON] = held
	return true
