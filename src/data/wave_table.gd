class_name WaveTable
extends RefCounted
## The twenty waves of the bedroom. A group is
## [kind, count, seconds between spawns, start delay in seconds, entry index].
## Entry 0 is under the bed, entry 1 is the door gap (used from wave 8).

const COUNT: int = 20
## A sticker choice is offered after clearing these waves.
const STICKER_WAVES: PackedInt32Array = [2, 5, 8, 11, 14, 17]
const A: int = EnemyCatalog.Kind.ANT
const S: int = EnemyCatalog.Kind.SPIDER
const B: int = EnemyCatalog.Kind.BUNNY
const T: int = EnemyCatalog.Kind.BEETLE
const W: int = EnemyCatalog.Kind.WASP
const Q: int = EnemyCatalog.Kind.QUEEN

const _WAVES: Array[Array] = [
	[[A, 6, 1.2, 0.0, 0]],
	[[A, 10, 0.9, 0.0, 0]],
	[[A, 10, 0.8, 0.0, 0], [S, 3, 1.5, 7.0, 0]],
	[[A, 16, 0.5, 0.0, 0], [S, 6, 1.0, 5.0, 0]],
	[[B, 3, 3.0, 0.0, 0], [A, 14, 0.6, 2.0, 0]],
	[[S, 12, 0.6, 0.0, 0], [B, 4, 2.5, 3.0, 0]],
	[[T, 4, 2.5, 0.0, 0], [A, 20, 0.45, 2.0, 0]],
	[[A, 16, 0.5, 0.0, 0], [A, 12, 0.6, 2.0, 1], [S, 8, 0.8, 8.0, 1]],
	[[W, 6, 1.6, 0.0, 0], [T, 5, 2.2, 2.0, 0], [A, 16, 0.5, 4.0, 1]],
	[[B, 8, 1.8, 0.0, 0], [S, 16, 0.5, 4.0, 1], [W, 5, 1.5, 10.0, 0]],
	[[T, 8, 1.6, 0.0, 0], [A, 30, 0.35, 3.0, 1]],
	[[W, 12, 1.0, 0.0, 0], [S, 20, 0.45, 2.0, 0], [B, 5, 2.0, 6.0, 1]],
	[[A, 40, 0.3, 0.0, 0], [T, 8, 1.6, 4.0, 1], [W, 6, 1.2, 12.0, 1]],
	[[B, 12, 1.4, 0.0, 0], [T, 8, 1.6, 3.0, 1], [S, 16, 0.5, 10.0, 0]],
	[[W, 16, 0.8, 0.0, 0], [A, 40, 0.3, 2.0, 1], [T, 6, 1.8, 8.0, 0]],
	[[T, 14, 1.2, 0.0, 0], [B, 10, 1.5, 2.0, 1], [S, 24, 0.4, 10.0, 0]],
	[[A, 50, 0.25, 0.0, 0], [W, 14, 0.9, 4.0, 1], [B, 10, 1.4, 8.0, 0]],
	[[T, 16, 1.0, 0.0, 0], [S, 30, 0.35, 3.0, 1], [W, 12, 0.9, 10.0, 0]],
	[[B, 16, 1.1, 0.0, 0], [T, 14, 1.1, 2.0, 1], [A, 50, 0.25, 8.0, 0], [W, 12, 0.8, 14.0, 1]],
	[[Q, 1, 1.0, 2.0, 0], [A, 30, 0.5, 0.0, 1], [T, 10, 1.6, 8.0, 0], [W, 10, 1.2, 16.0, 1]],
]


static func groups(wave: int) -> Array:
	if wave < 1 or wave > COUNT:
		return []
	return _WAVES[wave - 1]


## Enemy health grows with the wave number.
static func hp_scale(wave: int) -> float:
	var step: float = float(maxi(wave, 1) - 1)
	return 1.0 + 0.1 * step + 0.012 * step * step + 0.003 * step * step * step


static func clear_bonus(wave: int) -> int:
	return 30 + wave * 4


static func enemy_count(wave: int) -> int:
	var total: int = 0
	for group: Array in groups(wave):
		var count: int = group[1]
		total += count
	return total


## What comes in a wave for the preview: one Vector2i(kind, count) per kind, in order of
## appearance in the table, the boss first.
static func summary(wave: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for group: Array in groups(wave):
		var kind: int = group[0]
		var count: int = group[1]
		var found: bool = false
		for index: int in result.size():
			if result[index].x == kind:
				result[index].y += count
				found = true
		if not found:
			result.append(Vector2i(kind, count))
	return result


## The kind of bug that is met for the first time in this wave, -1 when there is none.
static func new_kind(wave: int) -> int:
	for entry: Vector2i in summary(wave):
		var known: bool = false
		for earlier: int in range(1, wave):
			for old: Vector2i in summary(earlier):
				known = known or old.x == entry.x
		if not known:
			return entry.x
	return -1


## True when a group of this wave comes through the given entry.
static func uses_entry(wave: int, entry: int) -> bool:
	for group: Array in groups(wave):
		var group_entry: int = group[4]
		if group_entry == entry:
			return true
	return false


static func gives_sticker(wave: int) -> bool:
	return STICKER_WAVES.has(wave)
