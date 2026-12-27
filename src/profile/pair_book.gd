class_name PairBook
extends RefCounted
## What a profile keeps about toys that act together: the pairs it found and the last kit.
## Everything is static and works on the save dictionary.


static func is_found(data: Dictionary, pair: int) -> bool:
	return PairCatalog.is_valid(pair) and _ids(data, "pairs").has(PairCatalog.IDS[pair])


static func found(data: Dictionary) -> Array[int]:
	var pairs: Array[int] = []
	for pair: int in PairCatalog.COUNT:
		if is_found(data, pair):
			pairs.append(pair)
	return pairs


## Notes a pair. Returns true the first time.
static func find(data: Dictionary, pair: int) -> bool:
	if not PairCatalog.is_valid(pair) or is_found(data, pair):
		return false
	var ids: Array = _ids(data, "pairs")
	ids.append(PairCatalog.IDS[pair])
	data["pairs"] = ids
	return true


static func last_kit(data: Dictionary) -> Array[int]:
	var kit: Array[int] = []
	for id: Variant in _ids(data, "kit"):
		var toy: int = ToyCatalog.IDS.find(str(id))
		if toy >= 0 and not kit.has(toy):
			kit.append(toy)
	return kit


static func keep_kit(data: Dictionary, kit: Array[int]) -> void:
	var ids: Array[String] = []
	for toy: int in kit:
		ids.append(ToyCatalog.IDS[toy])
	data["kit"] = ids


static func _ids(data: Dictionary, key: String) -> Array:
	return SimJson.array_of(data.get(key))
