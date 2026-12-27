class_name SpawnQueue
extends RefCounted
## The bugs of a wave that have not walked onto the rug yet, in the order they come: when, which
## kind and through which door.

## How many have come in.
var next: int = 0

## Tick and place in the lists below, in one number so that they sort.
var _keys: Array[int] = []
var _tps: int = 30
var _kind: PackedInt32Array = PackedInt32Array()
var _entry: PackedInt32Array = PackedInt32Array()


## groups: rows of WavePlan.groups(): kind, count, seconds between two, seconds before, door.
func fill(groups: Array, ticks_per_second: int) -> void:
	_keys.clear()
	_kind.clear()
	_entry.clear()
	next = 0
	_tps = ticks_per_second
	for group: Array in groups:
		var kind: int = group[0]
		var count: int = group[1]
		var interval: float = group[2]
		var delay: float = group[3]
		var entry: int = group[4]
		for index: int in count:
			var at_tick: int = int((delay + float(index) * interval) * float(ticks_per_second)) + 1
			_keys.append((at_tick << 12) | _kind.size())
			_kind.append(kind)
			_entry.append(entry)
	_keys.sort()


func waiting() -> int:
	return _keys.size() - next


func is_due(tick: int) -> bool:
	return next < _keys.size() and _keys[next] >> 12 <= tick


## How many seconds sooner the last one comes when the rest hurries.
func seconds_to_save(now: float) -> float:
	if waiting() == 0:
		return 0.0
	var first: int = _keys[next] >> 12
	var last: int = _keys[_keys.size() - 1] >> 12
	@warning_ignore("integer_division")
	var sooner: int = last - (int(now * float(_tps)) + 1 + (last - first) / 2)
	return maxf(float(sooner) / float(_tps), 0.0)


## The rest comes at once, twice as close behind each other.
func hurry(now: float) -> void:
	if waiting() == 0:
		return
	var first: int = _keys[next] >> 12
	var start: int = int(now * float(_tps)) + 1
	for index: int in range(next, _keys.size()):
		@warning_ignore("integer_division")
		var at: int = start + ((_keys[index] >> 12) - first) / 2
		_keys[index] = (at << 12) | (_keys[index] & 4095)


## These come before everybody else, so many seconds apart. For a wave that did not start yet.
func put_first(kinds: PackedInt32Array, door: int, apart: float) -> void:
	for index: int in kinds.size():
		var at: int = 1 + int(float(index) * apart * float(_tps))
		_keys.append((at << 12) | _kind.size())
		_kind.append(kinds[index])
		_entry.append(door)
	_keys.sort()


## The next bug, as kind and door.
func take() -> Vector2i:
	var place: int = _keys[next] & 4095
	next += 1
	return Vector2i(_kind[place], _entry[place])


## Every second bug that still waits comes through this door from now on.
func share(entry: int) -> void:
	for index: int in range(next, _keys.size(), 2):
		_entry[_keys[index] & 4095] = entry


## The waiting bugs per EnemyCatalog.Kind.
func by_kind() -> PackedInt32Array:
	return _count(_kind, EnemyCatalog.COUNT)


## The waiting bugs per door.
func by_entry() -> PackedInt32Array:
	return _count(_entry, TdGrid.ENTRY_COUNT)


## How many bugs of these groups come through each door.
static func doors_of(groups: Array) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	result.resize(TdGrid.ENTRY_COUNT)
	for group: Array in groups:
		var entry: int = group[4]
		var count: int = group[1]
		result[entry] += count
	return result


func _count(what: PackedInt32Array, size: int) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	result.resize(size)
	for index: int in range(next, _keys.size()):
		result[what[_keys[index] & 4095]] += 1
	return result


## Bugs of the wave per EnemyCatalog.Kind that are walking or still to come.
func left_by_kind(enemies: TdEnemies) -> PackedInt32Array:
	var left: PackedInt32Array = by_kind()
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0:
			left[enemies.kind[slot]] += 1
	return left
