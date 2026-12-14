class_name WaveTable
extends RefCounted
## The twenty waves of every room. A group is
## [kind, count, seconds between spawns, start delay in seconds, entry index].
## Entry 0 is the hole at the top edge, entry 1 the second one of the room.

const COUNT: int = 20
## A sticker choice is offered after clearing these waves.
const STICKER_WAVES: PackedInt32Array = [2, 5, 8, 11, 14, 17]
const A: int = EnemyCatalog.Kind.ANT
const S: int = EnemyCatalog.Kind.SPIDER
const B: int = EnemyCatalog.Kind.BUNNY
const T: int = EnemyCatalog.Kind.BEETLE
const W: int = EnemyCatalog.Kind.WASP
const Q: int = EnemyCatalog.Kind.QUEEN

const R: int = EnemyCatalog.Kind.ROACH
const F: int = EnemyCatalog.Kind.FRUIT_FLY
const N: int = EnemyCatalog.Kind.SNAIL
const K: int = EnemyCatalog.Kind.ROACH_KING
const V: int = EnemyCatalog.Kind.SILVERFISH
const O: int = EnemyCatalog.Kind.WOODLOUSE
const C: int = EnemyCatalog.Kind.CENTIPEDE
const G: int = EnemyCatalog.Kind.FIREFLY
const L: int = EnemyCatalog.Kind.LONGLEGS
const X: int = EnemyCatalog.Kind.STAG
const BEDROOM: int = RoomCatalog.Room.BEDROOM
const _BOSSES: Array[int] = [Q, K, C, X]

## The first waves are for learning: their bugs have less health, all of it from this wave on.
## From step 3 of the ladder the bugs are grown up from the start.
const WARM_UP_MAX_RUNG: int = 2
const WARM_UP_WAVES: float = 9.0
const WARM_UP_HP: float = 0.55

## Health factor of a room over the bedroom.
const ROOM_HP: PackedFloat32Array = [1.0, 1.05, 1.1, 0.9]

const _BEDROOM: Array[Array] = [
	[[A, 6, 1.2, 0.0, 0]],
	[[A, 10, 0.9, 0.0, 0]],
	[[A, 10, 0.8, 0.0, 0], [S, 2, 1.8, 7.0, 0]],
	[[A, 14, 0.55, 0.0, 0], [S, 4, 1.3, 6.0, 0]],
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
	[[T, 14, 1.1, 0.0, 0], [S, 30, 0.35, 3.0, 1], [W, 9, 1.1, 10.0, 0]],
	[[B, 14, 1.2, 0.0, 0], [T, 12, 1.2, 2.0, 1], [A, 50, 0.25, 8.0, 0], [W, 9, 1.1, 14.0, 1]],
	[[Q, 1, 1.0, 2.0, 0], [A, 26, 0.6, 0.0, 1], [T, 6, 2.4, 10.0, 0], [W, 6, 2.0, 18.0, 1]],
]

const _KITCHEN: Array[Array] = [
	[[R, 3, 2.2, 0.0, 0]],
	[[R, 5, 1.6, 0.0, 0], [A, 6, 0.8, 4.0, 0]],
	[[F, 7, 0.5, 0.0, 0], [R, 4, 1.8, 3.0, 0]],
	[[R, 8, 1.1, 0.0, 0], [A, 12, 0.5, 3.0, 0]],
	[[N, 3, 3.2, 0.0, 0], [F, 10, 0.4, 4.0, 0]],
	[[R, 10, 0.9, 0.0, 1], [S, 8, 0.8, 4.0, 0]],
	[[N, 5, 2.4, 0.0, 0], [A, 18, 0.45, 2.0, 1]],
	[[F, 20, 0.28, 0.0, 1], [R, 10, 1.0, 2.0, 0]],
	[[T, 6, 2.0, 0.0, 0], [N, 4, 2.6, 2.0, 1], [A, 14, 0.5, 6.0, 0]],
	[[R, 20, 0.6, 0.0, 0], [S, 14, 0.5, 5.0, 1]],
	[[N, 8, 1.8, 0.0, 1], [F, 22, 0.26, 4.0, 0], [T, 5, 2.0, 6.0, 0]],
	[[R, 18, 0.7, 0.0, 1], [A, 34, 0.3, 3.0, 0], [N, 4, 2.4, 8.0, 0]],
	[[T, 10, 1.5, 0.0, 0], [F, 36, 0.2, 5.0, 1]],
	[[N, 12, 1.4, 0.0, 0], [R, 18, 0.7, 3.0, 1]],
	[[S, 30, 0.35, 0.0, 0], [T, 10, 1.4, 3.0, 1], [F, 30, 0.2, 10.0, 0]],
	[[R, 34, 0.4, 0.0, 0], [N, 10, 1.5, 4.0, 1]],
	[[A, 56, 0.22, 0.0, 1], [T, 12, 1.3, 3.0, 0], [F, 36, 0.18, 9.0, 1]],
	[[N, 16, 1.1, 0.0, 0], [S, 30, 0.35, 5.0, 1], [R, 16, 0.7, 10.0, 0]],
	[[R, 40, 0.35, 0.0, 1], [T, 14, 1.1, 2.0, 0], [F, 50, 0.14, 12.0, 0], [N, 8, 1.4, 8.0, 1]],
	[[K, 1, 1.0, 2.0, 0], [R, 20, 0.8, 0.0, 1], [F, 40, 0.3, 12.0, 0], [N, 6, 2.4, 8.0, 1]],
]

const _BATHROOM: Array[Array] = [
	[[V, 5, 1.6, 0.0, 0]],
	[[V, 6, 1.4, 0.0, 0], [A, 4, 1.0, 4.0, 0]],
	[[O, 2, 4.0, 0.0, 0], [V, 5, 1.3, 4.0, 0]],
	[[V, 9, 0.9, 0.0, 0], [A, 8, 0.7, 4.0, 0]],
	[[O, 4, 2.8, 0.0, 0], [F, 9, 0.45, 5.0, 0]],
	[[V, 10, 0.8, 0.0, 1], [A, 14, 0.5, 2.0, 0]],
	[[O, 5, 2.4, 0.0, 0], [V, 11, 0.75, 3.0, 1]],
	[[A, 30, 0.35, 0.0, 0], [F, 16, 0.3, 5.0, 1]],
	[[O, 8, 1.8, 0.0, 1], [N, 4, 2.6, 2.0, 0], [V, 12, 0.6, 6.0, 0]],
	[[V, 30, 0.38, 0.0, 0], [O, 7, 1.9, 4.0, 1]],
	[[N, 7, 1.9, 0.0, 0], [A, 34, 0.3, 3.0, 1], [F, 18, 0.3, 8.0, 0]],
	[[O, 13, 1.3, 0.0, 0], [V, 24, 0.45, 3.0, 1]],
	[[V, 30, 0.35, 0.0, 1], [F, 30, 0.22, 4.0, 0], [T, 7, 1.8, 6.0, 0]],
	[[O, 14, 1.2, 0.0, 1], [N, 8, 1.8, 3.0, 0], [V, 18, 0.5, 9.0, 0]],
	[[A, 50, 0.24, 0.0, 0], [O, 12, 1.3, 3.0, 1], [F, 24, 0.25, 10.0, 1]],
	[[V, 46, 0.26, 0.0, 0], [T, 12, 1.3, 4.0, 1]],
	[[O, 20, 1.0, 0.0, 0], [F, 40, 0.18, 6.0, 1], [A, 30, 0.35, 9.0, 1]],
	[[N, 13, 1.3, 0.0, 1], [V, 44, 0.28, 3.0, 0], [O, 10, 1.4, 8.0, 0]],
	[[V, 50, 0.25, 0.0, 1], [O, 20, 1.0, 2.0, 0], [F, 44, 0.16, 12.0, 0], [T, 9, 1.6, 8.0, 1]],
	[[C, 1, 1.0, 3.0, 0], [V, 24, 0.7, 0.0, 1], [O, 9, 2.0, 8.0, 1], [F, 30, 0.3, 14.0, 0]],
]

const _ATTIC: Array[Array] = [
	[[S, 4, 1.8, 0.0, 0]],
	[[S, 6, 1.2, 0.0, 0], [L, 1, 1.0, 5.0, 0]],
	[[L, 2, 3.0, 0.0, 0], [A, 7, 0.9, 2.0, 0]],
	[[A, 10, 0.75, 0.0, 0], [G, 1, 3.0, 3.0, 0]],
	[[B, 3, 3.0, 0.0, 0], [G, 2, 3.0, 3.0, 0], [S, 5, 1.2, 5.0, 0]],
	[[S, 8, 0.9, 0.0, 0], [A, 9, 0.7, 2.0, 1]],
	[[L, 7, 1.5, 0.0, 0], [B, 4, 2.4, 2.0, 1]],
	[[A, 20, 0.4, 0.0, 0], [A, 14, 0.5, 2.0, 1], [G, 4, 2.0, 4.0, 0]],
	[[T, 6, 2.0, 0.0, 0], [S, 14, 0.6, 3.0, 1], [L, 5, 1.6, 6.0, 1]],
	[[B, 8, 1.7, 0.0, 1], [G, 5, 2.0, 3.0, 0], [A, 20, 0.4, 5.0, 0]],
	[[L, 12, 1.1, 0.0, 0], [T, 7, 1.8, 3.0, 1]],
	[[S, 28, 0.4, 0.0, 0], [B, 6, 1.9, 3.0, 1], [G, 5, 2.0, 5.0, 1]],
	[[A, 44, 0.27, 0.0, 1], [T, 8, 1.6, 3.0, 0], [W, 6, 1.4, 9.0, 0]],
	[[B, 12, 1.4, 0.0, 0], [L, 12, 1.1, 4.0, 1], [G, 6, 1.8, 5.0, 0]],
	[[T, 12, 1.3, 0.0, 1], [S, 24, 0.42, 4.0, 0], [G, 6, 1.8, 5.0, 1]],
	[[L, 18, 0.8, 0.0, 0], [B, 10, 1.5, 2.0, 1], [W, 8, 1.2, 8.0, 1]],
	[[A, 54, 0.23, 0.0, 0], [T, 10, 1.4, 3.0, 1], [G, 8, 1.5, 5.0, 0]],
	[[S, 34, 0.32, 0.0, 1], [B, 12, 1.3, 2.0, 0], [L, 12, 1.1, 8.0, 0]],
	[[T, 14, 1.1, 0.0, 0], [A, 50, 0.25, 2.0, 1], [L, 14, 1.0, 8.0, 1], [G, 9, 1.5, 6.0, 0]],
	[[X, 1, 1.0, 2.0, 0], [S, 22, 0.7, 0.0, 1], [L, 8, 1.8, 10.0, 1], [G, 7, 2.2, 4.0, 0]],
]
const _TABLES: Array[Array] = [_BEDROOM, _KITCHEN, _BATHROOM, _ATTIC]


## The groups of a wave, with the ladder rules that change who comes and from where.
static func groups(wave: int, room: int = BEDROOM, rung: int = 0) -> Array:
	if wave < 1 or wave > COUNT:
		return []
	var base: Array = _TABLES[room][wave - 1]
	if rung < LadderCatalog.Step.OPEN_DOORS:
		return base
	var result: Array = _through_both_doors(base) if wave >= LadderCatalog.OPEN_DOORS_FROM else base
	if rung >= LadderCatalog.Step.EARLY_BOSS and wave == LadderCatalog.EARLY_BOSS_WAVE:
		result = result + [[boss_of(room), 1, 1.0, 5.0, 0]]
	if rung >= LadderCatalog.Step.TWO_BOSSES and wave == COUNT:
		result = result + [[boss_of(room), 1, 1.0, 8.0, 1]]
	return result


## Splits the groups of a wave that only uses one hole between both of them.
static func _through_both_doors(base: Array) -> Array:
	var result: Array = []
	for group: Array in base:
		var entry: int = group[4]
		var count: int = group[1]
		if entry == 1:
			return base
		if count < 2:
			result.append(group)
			continue
		var interval: float = group[2]
		var delay: float = group[3]
		@warning_ignore("integer_division")
		var half: int = count / 2
		result.append([group[0], count - half, interval * 2.0, delay, 0])
		result.append([group[0], half, interval * 2.0, delay + interval, 1])
	return result


## Enemy health grows with the wave number.
static func hp_scale(wave: int, room: int = BEDROOM, rung: int = 0) -> float:
	return hp_at(float(maxi(wave, 1)), room) * warm_up(wave, rung)


static func warm_up(wave: int, rung: int = 0) -> float:
	if rung > WARM_UP_MAX_RUNG:
		return 1.0
	var grown: float = float(wave - 1) / (WARM_UP_WAVES - 1.0)
	return lerpf(WARM_UP_HP, 1.0, clampf(grown, 0.0, 1.0))


static func hp_at(wave: float, room: int) -> float:
	var step: float = wave - 1.0
	var square: float = step * step
	var scale: float = 1.0 + 0.05 * step + 0.006 * square
	scale += 0.0022 * square * step + 0.00012 * square * square
	return scale * ROOM_HP[room]


static func clear_bonus(wave: int) -> int:
	return 30 + wave * 4


static func enemy_count(wave: int, room: int = BEDROOM, rung: int = 0) -> int:
	var total: int = 0
	for group: Array in groups(wave, room, rung):
		var count: int = group[1]
		total += count
	return total


## What comes in a wave for the preview: one Vector2i(kind, count) per kind, in order of
## appearance in the table, the boss first.
static func summary(wave: int, room: int = BEDROOM, rung: int = 0) -> Array[Vector2i]:
	return summary_of(groups(wave, room, rung))


static func summary_of(wave_groups: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for group: Array in wave_groups:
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


## The groups with share times as many bugs in the same time. Bosses are not multiplied.
static func scaled(wave_groups: Array, share: float) -> Array:
	var result: Array = []
	for group: Array in wave_groups:
		var kind: int = group[0]
		var count: int = group[1]
		if EnemyCatalog.is_boss(kind) or is_equal_approx(share, 1.0):
			result.append(group)
			continue
		var more: int = maxi(roundi(float(count) * share), 1)
		var interval: float = group[2]
		result.append([kind, more, interval * float(count) / float(more), group[3], group[4]])
	return result


## The kind of bug that is met for the first time in this wave, -1 when there is none.
static func new_kind(wave: int, room: int = BEDROOM, rung: int = 0) -> int:
	for entry: Vector2i in summary(wave, room, rung):
		var known: bool = false
		for earlier: int in range(1, wave):
			for old: Vector2i in summary(earlier, room, rung):
				known = known or old.x == entry.x
		if not known:
			return entry.x
	return -1


## True when a group of this wave comes through the given entry.
static func uses_entry(wave: int, entry: int, room: int = BEDROOM, rung: int = 0) -> bool:
	for group: Array in groups(wave, room, rung):
		var group_entry: int = group[4]
		if group_entry == entry:
			return true
	return false


## The boss that closes a room.
static func boss_of(room: int) -> int:
	return _BOSSES[room]


static func gives_sticker(wave: int) -> bool:
	return STICKER_WAVES.has(wave)
