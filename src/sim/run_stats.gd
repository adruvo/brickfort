class_name RunStats
extends RefCounted
## Who did what in a run: one row per toy that was ever bought, kept when it is sold. The
## damage code writes to the row in `source`, the statistics screen reads the sums by toy.

## Row that gets the damage dealt right now, -1 for none (a firecracker, for example).
var source: int = -1
var toy: PackedInt32Array = PackedInt32Array()
var damage: PackedFloat64Array = PackedFloat64Array()
var pops: PackedInt32Array = PackedInt32Array()
## Bugs slowed, shocked or pushed, and shots hurried by a drum.
var helps: PackedInt32Array = PackedInt32Array()


func add_row(toy_id: int) -> int:
	toy.append(toy_id)
	damage.append(0.0)
	pops.append(0)
	helps.append(0)
	return toy.size() - 1


func count_damage(amount: float) -> void:
	if source >= 0:
		damage[source] += amount


func count_pop() -> void:
	if source >= 0:
		pops[source] += 1


func count_help(row: int) -> void:
	if row >= 0:
		helps[row] += 1


func row_damage(row: int) -> int:
	return roundi(damage[row]) if row >= 0 and row < damage.size() else 0


## One entry per toy that was used: toy, bought, damage, pops, helps and share of all the
## damage (0 to 1). The strongest comes first.
func by_toy() -> Array[Dictionary]:
	var sums: Array[Dictionary] = []
	var total: float = 0.0
	for id: int in ToyCatalog.COUNT:
		var entry: Dictionary = {
			"toy": id, "bought": 0, "damage": 0.0, "pops": 0, "helps": 0, "share": 0.0
		}
		var bought: int = 0
		var dealt: float = 0.0
		var popped: int = 0
		var helped: int = 0
		for row: int in toy.size():
			if toy[row] != id:
				continue
			bought += 1
			dealt += damage[row]
			popped += pops[row]
			helped += helps[row]
		if bought == 0:
			continue
		entry["bought"] = bought
		entry["damage"] = dealt
		entry["pops"] = popped
		entry["helps"] = helped
		total += dealt
		sums.append(entry)
	for entry: Dictionary in sums:
		var dealt: float = entry["damage"]
		entry["share"] = dealt / maxf(total, 1.0)
	sums.sort_custom(_stronger)
	return sums


func total_damage() -> int:
	var total: float = 0.0
	for value: float in damage:
		total += value
	return roundi(total)


## Bugs popped by every toy of one kind.
func pops_of(toy_id: int) -> int:
	var total: int = 0
	for row: int in toy.size():
		total += pops[row] if toy[row] == toy_id else 0
	return total


func to_dict() -> Dictionary:
	var rounded: Array[int] = []
	for value: float in damage:
		rounded.append(roundi(value))
	return {"toy": Array(toy), "damage": rounded, "pops": Array(pops), "helps": Array(helps)}


## Rows that do not fit together are dropped: statistics never make a save unusable.
static func from_dict(data: Dictionary) -> RunStats:
	var stats: RunStats = RunStats.new()
	var toys: PackedInt32Array = SimJson.packed_ints(data.get("toy"))
	var dealt: PackedInt32Array = SimJson.packed_ints(data.get("damage"))
	var popped: PackedInt32Array = SimJson.packed_ints(data.get("pops"))
	var helped: PackedInt32Array = SimJson.packed_ints(data.get("helps"))
	var rows: int = mini(mini(toys.size(), dealt.size()), mini(popped.size(), helped.size()))
	for index: int in rows:
		var row: int = stats.add_row(toys[index])
		stats.damage[row] = float(dealt[index])
		stats.pops[row] = popped[index]
		stats.helps[row] = helped[index]
	return stats


static func _stronger(a: Dictionary, b: Dictionary) -> bool:
	var first: float = a["damage"]
	var second: float = b["damage"]
	if first == second:
		var first_toy: int = a["toy"]
		var second_toy: int = b["toy"]
		return first_toy < second_toy
	return first > second
