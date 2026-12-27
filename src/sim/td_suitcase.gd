class_name TdSuitcase
extends RefCounted
## The toys a long night brought along from the room before, with everything they learned there.
## They are put on the bricks like bought ones and cost nothing.

var toys: Array[TdTower] = []


## How many of this toy are in it.
func count(toy: int) -> int:
	var found: int = 0
	for packed: TdTower in toys:
		found += int(packed.toy == toy)
	return found


## Takes the best one of this toy out, null without one.
func take(toy: int) -> TdTower:
	var best: TdTower = null
	for packed: TdTower in toys:
		if packed.toy == toy and (best == null or packed.level > best.level):
			best = packed
	toys.erase(best)
	return best


## Puts a toy in as it is.
func pack(tower: TdTower) -> void:
	_put_in(tower, tower.level)


## A toy out of the suitcase that is picked up before the wave goes back in there. What was paid for
## it since then is paid back in coins, so it is again what it was.
func take_back(tower: TdTower) -> void:
	if tower.packed >= 0 and tower.fresh:
		_put_in(tower, tower.packed)


func to_list() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for tower: TdTower in toys:
		list.append(tower.to_dict())
	return list


func load_list(list: Array) -> void:
	toys.clear()
	for raw: Variant in list:
		var tower: TdTower = TdTower.from_dict(SimJson.dict_of(raw))
		if ToyCatalog.is_valid(tower.toy) and toys.size() < NightCatalog.PACK:
			pack(tower)


func _put_in(tower: TdTower, level: int) -> void:
	toys.append(copy_of(tower, level))


## The toy as it comes along: everything it learned, and nothing that was paid for it.
static func copy_of(tower: TdTower, level: int) -> TdTower:
	var packed: TdTower = TdTower.new()
	packed.toy = tower.toy
	packed.level = level
	packed.packed = level
	packed.branch = tower.branch
	packed.age = tower.age
	return packed
