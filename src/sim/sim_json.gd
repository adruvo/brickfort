class_name SimJson
extends RefCounted
## Reads values back from saved JSON, where every number is a float and anything may be
## missing or of the wrong type.


static func int_of(value: Variant, fallback: int = 0) -> int:
	if value is int or value is float:
		var number: float = value
		return int(number)
	if value is String:
		var text: String = value
		return text.to_int() if text.is_valid_int() else fallback
	return fallback


static func float_of(value: Variant, fallback: float = 0.0) -> float:
	if value is int or value is float:
		var number: float = value
		return number
	return fallback


static func array_of(value: Variant) -> Array:
	if value is Array:
		var list: Array = value
		return list
	return []


static func dict_of(value: Variant) -> Dictionary:
	if value is Dictionary:
		var dict: Dictionary = value
		return dict
	return {}


## Whole numbers inside [low, high]; everything else is dropped.
static func int_list(value: Variant, low: int, high: int) -> Array[int]:
	var result: Array[int] = []
	for item: Variant in array_of(value):
		if not (item is int or item is float):
			continue
		var number: int = int_of(item)
		if number >= low and number <= high:
			result.append(number)
	return result


static func packed_ints(value: Variant) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	for item: Variant in array_of(value):
		result.append(int_of(item))
	return result
