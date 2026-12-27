class_name ToyGifts
extends RefCounted
## A new toy after a run (docs/road.md): the player picks one of two, the other one waits and comes
## back two gifts later. The last two come together, and the ending brings two gifts, so whoever has
## seen the ending has all toys. A gift that was not picked yet waits in the save.

## A run has to get past this many waves.
const FROM_WAVES: int = 5
## What comes when nothing was refused: first the answers to the rooms ahead and the partners of
## the toys everybody has, then whole pairs.
const ORDER: Array[int] = [
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.FROG,
	ToyCatalog.Toy.DRUM,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.PAINT,
]
## A refused toy lets so many others go first.
const BACK: int = 2


## The toys that are still missing, the next ones first.
static func line(data: Dictionary, full_game: bool) -> Array[int]:
	var order: Array[int] = []
	for raw: Variant in SimJson.array_of(_state(data).get("line")):
		var toy: int = ToyCatalog.IDS.find(str(raw))
		if ORDER.has(toy) and not order.has(toy):
			order.append(toy)
	for toy: int in ORDER:
		if not order.has(toy):
			order.append(toy)
	return order.filter(func(toy: int) -> bool: return _is_missing(data, toy, full_game))


## Gifts that wait to be picked.
static func waiting(data: Dictionary, full_game: bool) -> int:
	return clampi(SimJson.int_of(_state(data).get("waiting")), 0, line(data, full_game).size())


## The toys on the table now: two, one when it is the last, none without a gift.
static func offer(data: Dictionary, full_game: bool) -> Array[int]:
	return line(data, full_game).slice(0, 2 if waiting(data, full_game) > 0 else 0)


## A run is over. gifts: how many it is worth. Returns true when it brought a toy.
static func earn(data: Dictionary, waves: int, full_game: bool, gifts: int = 1) -> bool:
	var before: int = waiting(data, full_game)
	if waves < FROM_WAVES or before >= line(data, full_game).size():
		return false
	_keep(data, before + gifts, line(data, true))
	return true


## Nothing comes after the toys on the table: both go home with the player.
static func are_last(data: Dictionary, full_game: bool) -> bool:
	return line(data, full_game).size() <= 2


static func take(data: Dictionary, toy: int, full_game: bool) -> bool:
	var table: Array[int] = offer(data, full_game)
	if not table.has(toy):
		return false
	var rest: Array[int] = line(data, true)
	var left: int = waiting(data, full_game) - 1
	if are_last(data, full_game):
		for other: int in table:
			MetaProgress.unlock(data, MetaCatalog.unlock_of_toy(other))
			rest.erase(other)
		_keep(data, 0, rest)
		return true
	rest.erase(toy)
	table.erase(toy)
	for refused: int in table:
		rest.erase(refused)
		rest.insert(mini(BACK, rest.size()), refused)
	MetaProgress.unlock(data, MetaCatalog.unlock_of_toy(toy))
	_keep(data, left, rest)
	return true


static func _is_missing(data: Dictionary, toy: int, full_game: bool) -> bool:
	var id: String = MetaCatalog.unlock_of_toy(toy)
	return (
		not MetaProgress.is_unlocked(data, id)
		and (full_game or not MetaCatalog.needs_full_game(id))
	)


static func _state(data: Dictionary) -> Dictionary:
	return SimJson.dict_of(data.get("gifts"))


static func _keep(data: Dictionary, count: int, order: Array[int]) -> void:
	var names: Array = []
	for toy: int in order:
		names.append(ToyCatalog.IDS[toy])
	data["gifts"] = {"waiting": count, "line": names}
