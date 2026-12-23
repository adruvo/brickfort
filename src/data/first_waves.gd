class_name FirstWaves
extends RefCounted
## The first waves of the normal game and of the first two steps of the ladder: more bugs that come
## faster and are weaker, so the first minutes have a crowd to shoot at and not six ants in a row.
## From the third step on, in the endless run and in all later waves WaveTable alone counts, so the
## upper ladder and the records of the endless run stay what they were.
## The seventeenth wave of the kitchen is here too: with few toys its fruit flies were a wall.
## Rows as in WaveTable: [kind, count, seconds between two, delay, entry].

const _A: int = EnemyCatalog.Kind.ANT
const _B: int = EnemyCatalog.Kind.BUNNY
const _E: int = EnemyCatalog.Kind.EARWIG
const _F: int = EnemyCatalog.Kind.FRUIT_FLY
const _G: int = EnemyCatalog.Kind.FIREFLY
const _L: int = EnemyCatalog.Kind.LONGLEGS
const _N: int = EnemyCatalog.Kind.SNAIL
const _O: int = EnemyCatalog.Kind.WOODLOUSE
const _P: int = EnemyCatalog.Kind.CATERPILLAR
const _R: int = EnemyCatalog.Kind.ROACH
const _S: int = EnemyCatalog.Kind.SPIDER
const _T: int = EnemyCatalog.Kind.BEETLE
const _V: int = EnemyCatalog.Kind.SILVERFISH

const _BEDROOM: Array[Array] = [
	[[_A, 10, 0.75, 0.0, 0]],
	[[_A, 14, 0.6, 0.0, 0]],
	[[_A, 14, 0.55, 0.0, 0], [_S, 3, 1.4, 5.0, 0]],
	[[_A, 17, 0.45, 0.0, 0], [_S, 5, 1.1, 4.0, 0]],
	[[_B, 3, 2.6, 0.0, 0], [_A, 17, 0.5, 1.5, 0]],
	[[_S, 14, 0.5, 0.0, 0], [_B, 4, 2.3, 2.5, 0]],
	[[_T, 4, 2.3, 0.0, 0], [_A, 22, 0.4, 1.5, 0]],
]
const _KITCHEN: Array[Array] = [
	[[_R, 3, 2.0, 0.0, 0], [_A, 5, 0.8, 1.5, 0]],
	[[_R, 5, 1.5, 0.0, 0], [_A, 9, 0.6, 2.0, 0]],
	[[_F, 9, 0.42, 0.0, 0], [_R, 4, 1.6, 2.5, 0]],
	[[_R, 8, 1.0, 0.0, 0], [_A, 15, 0.42, 2.5, 0]],
	[[_N, 2, 3.5, 0.0, 0], [_F, 12, 0.36, 3.0, 0]],
]
const _BATHROOM: Array[Array] = [
	[[_V, 7, 1.1, 0.0, 0]],
	[[_V, 5, 1.4, 0.0, 0], [_A, 7, 0.7, 2.5, 0]],
	[[_O, 2, 3.5, 0.0, 0], [_V, 5, 1.2, 2.5, 0]],
	[[_V, 8, 0.95, 0.0, 0], [_A, 11, 0.55, 3.0, 0]],
	[[_O, 3, 3.0, 0.0, 0], [_F, 10, 0.42, 4.0, 0]],
]
const _ATTIC: Array[Array] = [
	[[_S, 7, 1.0, 0.0, 0]],
	[[_S, 8, 0.9, 0.0, 0], [_L, 1, 1.0, 4.0, 0]],
	[[_L, 2, 2.6, 0.0, 0], [_A, 10, 0.7, 1.5, 0]],
	[[_A, 13, 0.6, 0.0, 0], [_G, 1, 3.0, 3.0, 0]],
	[[_B, 3, 2.8, 0.0, 0], [_G, 2, 3.0, 2.5, 0], [_S, 7, 0.95, 4.0, 0]],
]
const _GARDEN: Array[Array] = [
	[[_A, 10, 0.75, 0.0, 0]],
	[[_A, 10, 0.7, 0.0, 0], [_P, 1, 1.0, 3.5, 0]],
	[[_P, 3, 2.8, 0.0, 0], [_A, 9, 0.65, 2.0, 0]],
	[[_A, 13, 0.55, 0.0, 0], [_E, 2, 2.2, 3.5, 0]],
	[[_E, 6, 1.35, 0.0, 0], [_P, 2, 2.8, 3.5, 0]],
]
## Fewer bugs than in WaveTable, and the fruit flies come slower and in two groups.
const _KITCHEN_17: Array = [
	[_A, 50, 0.26, 0.0, 1], [_T, 10, 1.6, 4.0, 0], [_F, 12, 0.34, 9.0, 1], [_F, 14, 0.34, 18.0, 1]
]
const _ROOMS: Array[Array] = [_BEDROOM, _KITCHEN, _BATHROOM, _ATTIC, _GARDEN]


## The groups of an early wave (or the eased one of the kitchen), empty when WaveTable has the word.
static func groups(wave: int, room: int) -> Array:
	if room == RoomCatalog.Room.KITCHEN and wave == 17:
		return _KITCHEN_17
	var waves: Array = _ROOMS[room]
	return waves[wave - 1] if wave >= 1 and wave <= waves.size() else []
