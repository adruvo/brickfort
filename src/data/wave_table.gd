class_name WaveTable
extends RefCounted
## The twenty waves of every room, the one place where they are written down: the table as it stands
## and the crowds the cards of an evening are made of (Evening). A group is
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
const E: int = EnemyCatalog.Kind.EARWIG
const P: int = EnemyCatalog.Kind.CATERPILLAR
const D: int = EnemyCatalog.Kind.DUNG_BEETLE
const Z: int = EnemyCatalog.Kind.STRIDER
const BEDROOM: int = RoomCatalog.Room.BEDROOM
const _BOSSES: Array[int] = [Q, K, C, X, D, EnemyCatalog.Kind.DIVER]
## Who closes a room after the ending, in turns with the first one.
const _SECOND_BOSSES: Array[int] = [
	EnemyCatalog.Kind.BEDBUG,
	EnemyCatalog.Kind.BLOWFLY,
	EnemyCatalog.Kind.ISOPOD,
	EnemyCatalog.Kind.LONGHORN,
	EnemyCatalog.Kind.MOLE_CRICKET,
	EnemyCatalog.Kind.DIVER,
]

## The first waves are for learning: their bugs have less health, all of it from this wave on.
## From step 3 of the ladder they start stronger, but still below the late waves: the top of
## the ladder is decided by the maze and not by the first coins.
const WARM_UP_WAVES: float = 9.0
const WARM_UP_HP: float = 0.4
const WARM_UP_HP_LADDER: float = 0.65

## Health factor of a room over the bedroom.
const ROOM_HP: PackedFloat32Array = [1.06, 1.03, 1.16, 0.88, 1.02, 1.0]

const _BEDROOM: Array[Array] = [
	[[A, 6, 1.1, 0.0, 0]],
	[[A, 10, 0.85, 0.0, 0]],
	[[A, 10, 0.75, 0.0, 0], [S, 2, 1.65, 6.5, 0]],
	[[A, 14, 0.5, 0.0, 0], [S, 4, 1.2, 5.5, 0]],
	[[B, 3, 2.8, 0.0, 0], [A, 14, 0.55, 2.0, 0]],
	[[S, 12, 0.55, 0.0, 0], [B, 4, 2.3, 3.0, 0]],
	[[T, 4, 2.3, 0.0, 0], [A, 20, 0.42, 2.0, 0]],
	[[A, 16, 0.45, 0.0, 0], [A, 12, 0.55, 2.0, 1], [S, 8, 0.75, 7.5, 1]],
	[[W, 6, 1.5, 0.0, 0], [T, 5, 2.05, 2.0, 0], [A, 16, 0.45, 3.5, 1]],
	[[B, 8, 1.65, 0.0, 0], [S, 16, 0.45, 3.5, 1], [W, 5, 1.4, 9.5, 0]],
	[[T, 8, 1.5, 0.0, 0], [A, 30, 0.33, 3.0, 1]],
	[[W, 10, 1.1, 0.0, 0], [S, 20, 0.42, 2.0, 0], [B, 5, 1.85, 5.5, 1]],
	[[A, 40, 0.28, 0.0, 0], [T, 8, 1.5, 3.5, 1], [W, 6, 1.1, 11.0, 1]],
	[[B, 12, 1.3, 0.0, 0], [T, 8, 1.5, 3.0, 1], [S, 16, 0.45, 9.5, 0]],
	[[W, 10, 1.2, 0.0, 0], [A, 40, 0.28, 2.0, 1], [T, 6, 1.65, 7.5, 0]],
	[[T, 14, 1.1, 0.0, 0], [B, 10, 1.4, 2.0, 1], [S, 24, 0.37, 9.5, 0]],
	[[A, 50, 0.23, 0.0, 0], [W, 6, 1.85, 3.5, 1], [B, 10, 1.3, 7.5, 0]],
	[[T, 14, 1.0, 0.0, 0], [S, 30, 0.33, 3.0, 1], [W, 9, 1.0, 9.5, 0]],
	[[B, 14, 1.1, 0.0, 0], [T, 12, 1.1, 2.0, 1], [A, 50, 0.23, 7.5, 0], [W, 5, 1.85, 13.0, 1]],
	[[Q, 1, 0.95, 2.0, 0], [A, 26, 0.55, 0.0, 1], [T, 6, 2.25, 9.5, 0], [W, 4, 2.8, 16.5, 1]],
]

const _KITCHEN: Array[Array] = [
	[[R, 3, 2.2, 0.0, 0]],
	[[R, 5, 1.6, 0.0, 0], [A, 6, 0.8, 4.0, 0]],
	[[F, 7, 0.5, 0.0, 0], [R, 4, 1.8, 3.0, 0]],
	[[R, 8, 1.1, 0.0, 0], [A, 12, 0.5, 3.0, 0]],
	[[N, 2, 4.0, 0.0, 0], [F, 10, 0.4, 4.0, 0]],
	[[R, 10, 0.9, 0.0, 1], [S, 8, 0.8, 4.0, 0]],
	[[N, 3, 3.2, 0.0, 0], [A, 18, 0.45, 2.0, 1]],
	[[F, 15, 0.36, 0.0, 1], [R, 10, 1.0, 2.0, 0]],
	[[T, 5, 2.4, 0.0, 0], [N, 3, 3.2, 2.0, 1], [A, 14, 0.5, 6.0, 0]],
	[[R, 17, 0.7, 0.0, 0], [S, 11, 0.6, 5.0, 1]],
	[[N, 6, 2.2, 0.0, 1], [F, 18, 0.3, 4.0, 0], [T, 5, 2.0, 6.0, 0]],
	[[R, 18, 0.7, 0.0, 1], [A, 34, 0.3, 3.0, 0], [N, 4, 2.4, 8.0, 0]],
	[[T, 10, 1.5, 0.0, 0], [F, 36, 0.2, 5.0, 1]],
	[[N, 10, 1.6, 0.0, 0], [R, 18, 0.7, 3.0, 1]],
	[[S, 30, 0.35, 0.0, 0], [T, 10, 1.4, 3.0, 1], [F, 30, 0.2, 10.0, 0]],
	[[R, 34, 0.4, 0.0, 0], [N, 10, 1.5, 4.0, 1]],
	[[A, 56, 0.22, 0.0, 1], [T, 12, 1.3, 3.0, 0], [F, 36, 0.18, 9.0, 1]],
	[[N, 16, 1.1, 0.0, 0], [S, 30, 0.35, 5.0, 1], [R, 16, 0.7, 10.0, 0]],
	[[R, 40, 0.35, 0.0, 1], [T, 14, 1.1, 2.0, 0], [F, 50, 0.14, 12.0, 0], [N, 8, 1.4, 8.0, 1]],
	[[K, 1, 1.0, 2.0, 0], [R, 20, 0.8, 0.0, 1], [F, 32, 0.36, 12.0, 0], [N, 5, 2.8, 8.0, 1]],
]

const _BATHROOM: Array[Array] = [
	[[V, 5, 1.6, 0.0, 0]],
	[[V, 5, 1.5, 0.0, 0], [A, 4, 1.0, 4.0, 0]],
	[[O, 2, 4.0, 0.0, 0], [V, 3, 1.8, 4.0, 0]],
	[[V, 7, 1.1, 0.0, 0], [A, 8, 0.7, 4.0, 0]],
	[[O, 3, 3.2, 0.0, 0], [F, 8, 0.5, 5.0, 0]],
	[[V, 10, 0.8, 0.0, 1], [A, 14, 0.5, 2.0, 0]],
	[[O, 4, 2.8, 0.0, 0], [V, 10, 0.8, 3.0, 1]],
	[[A, 26, 0.4, 0.0, 0], [F, 12, 0.4, 5.0, 1]],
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
	[[S, 4, 2.95, 0.0, 0]],
	[[S, 6, 1.95, 0.0, 0], [L, 1, 1.7, 8.0, 0]],
	[[L, 2, 4.95, 0.0, 0], [A, 7, 1.5, 2.0, 0]],
	[[A, 10, 1.15, 0.0, 0], [G, 1, 4.95, 5.5, 0]],
	[[B, 3, 4.95, 0.0, 0], [G, 2, 4.95, 5.5, 0], [S, 5, 1.95, 8.0, 0]],
	[[S, 8, 1.5, 0.0, 0], [A, 9, 1.1, 2.0, 1]],
	[[L, 7, 2.5, 0.0, 0], [B, 4, 3.95, 2.0, 1]],
	[[A, 20, 0.65, 0.0, 0], [A, 14, 0.8, 2.0, 1], [G, 4, 3.25, 7.0, 0]],
	[[T, 6, 3.25, 0.0, 0], [S, 14, 0.95, 5.5, 1], [L, 5, 2.6, 9.5, 1]],
	[[B, 8, 2.75, 0.0, 1], [G, 5, 3.25, 5.5, 0], [A, 20, 0.65, 8.0, 0]],
	[[L, 12, 1.8, 0.0, 0], [T, 7, 2.95, 5.5, 1]],
	[[S, 28, 0.65, 0.0, 0], [B, 6, 3.15, 5.5, 1], [G, 5, 3.25, 8.0, 1]],
	[[A, 44, 0.45, 0.0, 1], [T, 8, 2.6, 5.5, 0], [W, 6, 2.3, 14.5, 0]],
	[[B, 12, 2.3, 0.0, 0], [L, 12, 1.8, 7.0, 1], [G, 6, 2.95, 8.0, 0]],
	[[T, 12, 2.1, 0.0, 1], [S, 24, 0.7, 7.0, 0], [G, 6, 2.95, 8.0, 1]],
	[[L, 18, 1.3, 0.0, 0], [B, 10, 2.5, 2.0, 1], [W, 8, 1.95, 13.0, 1]],
	[[A, 54, 0.37, 0.0, 0], [T, 10, 2.3, 5.5, 1], [G, 8, 2.5, 8.0, 0]],
	[[S, 34, 0.52, 0.0, 1], [B, 12, 2.1, 2.0, 0], [L, 12, 1.8, 13.0, 0]],
	[[T, 14, 1.8, 0.0, 0], [A, 50, 0.41, 2.0, 1], [L, 14, 1.7, 13.0, 1], [G, 9, 2.5, 9.5, 0]],
	[[X, 1, 1.7, 2.0, 0], [S, 22, 1.1, 0.0, 1], [L, 8, 2.95, 17.0, 1], [G, 7, 3.6, 7.0, 0]],
]
const _GARDEN: Array[Array] = [
	[[A, 6, 2.0, 0.0, 0]],
	[[A, 7, 1.65, 0.0, 0], [P, 1, 1.65, 7.0, 0]],
	[[P, 3, 5.05, 0.0, 0], [A, 6, 1.5, 5.5, 0]],
	[[A, 10, 1.2, 0.0, 0], [E, 2, 4.05, 7.0, 0]],
	[[E, 5, 2.7, 0.0, 0], [P, 2, 5.05, 7.0, 0]],
	[[S, 8, 1.4, 0.0, 1], [A, 14, 0.8, 3.0, 0]],
	[[P, 6, 3.25, 0.0, 0], [E, 5, 2.7, 5.5, 1]],
	[[A, 22, 0.7, 0.0, 1], [E, 8, 2.0, 5.5, 0]],
	[[T, 5, 3.9, 0.0, 0], [P, 5, 3.35, 5.5, 1], [S, 10, 1.2, 10.0, 0]],
	[[E, 16, 1.3, 0.0, 0], [N, 3, 5.05, 5.5, 1]],
	[[P, 10, 2.35, 0.0, 1], [A, 26, 0.6, 7.0, 0]],
	[[S, 22, 0.75, 0.0, 0], [E, 12, 1.65, 5.5, 1], [W, 5, 2.7, 14.0, 0]],
	[[N, 7, 3.25, 0.0, 0], [P, 9, 2.55, 5.5, 1], [A, 20, 0.75, 10.0, 1]],
	[[E, 24, 0.95, 0.0, 1], [T, 8, 2.7, 5.5, 0]],
	[[P, 15, 1.85, 0.0, 0], [S, 20, 0.8, 8.0, 1]],
	[[A, 48, 0.43, 0.0, 0], [E, 16, 1.4, 7.0, 1], [W, 7, 2.2, 15.0, 1]],
	[[T, 12, 2.2, 0.0, 1], [P, 12, 2.2, 3.0, 0], [E, 12, 1.65, 14.0, 0]],
	[[N, 12, 2.35, 0.0, 0], [E, 26, 0.8, 5.5, 1], [S, 16, 1.0, 15.0, 0]],
	[[P, 18, 1.65, 0.0, 0], [T, 12, 2.0, 3.0, 1], [E, 24, 0.95, 14.0, 0], [A, 30, 0.6, 20.0, 1]],
	[[D, 1, 1.65, 3.0, 0], [A, 20, 1.4, 0.0, 1], [E, 12, 2.7, 14.0, 1], [P, 6, 4.05, 20.0, 0]],
]
## The cellar: what lives in the damp, and striders that skate over the water while the others wade.
const _CELLAR: Array[Array] = [
	[[V, 8, 0.95, 0.0, 0]],
	[[V, 8, 0.9, 0.0, 0], [Z, 3, 1.2, 4.0, 0]],
	[[O, 2, 3.0, 0.0, 0], [Z, 4, 1.2, 3.0, 0]],
	[[V, 12, 0.65, 0.0, 0], [S, 6, 0.9, 3.0, 0]],
	[[N, 2, 3.5, 0.0, 0], [Z, 6, 1.0, 3.0, 0]],
	[[R, 7, 1.1, 0.0, 0], [V, 8, 0.8, 3.0, 0]],
	[[O, 4, 2.4, 0.0, 0], [Z, 8, 0.8, 3.0, 0]],
	[[S, 16, 0.55, 0.0, 0], [R, 8, 1.0, 4.0, 1]],
	[[Z, 14, 0.6, 0.0, 1], [N, 5, 2.4, 2.0, 0], [V, 12, 0.6, 6.0, 0]],
	[[L, 8, 1.6, 0.0, 0], [O, 9, 1.6, 3.0, 1]],
	[[R, 20, 0.65, 0.0, 0], [Z, 16, 0.55, 5.0, 1]],
	[[V, 30, 0.38, 0.0, 1], [N, 7, 1.9, 3.0, 0], [T, 5, 2.0, 7.0, 0]],
	[[O, 14, 1.2, 0.0, 0], [Z, 20, 0.5, 4.0, 1]],
	[[S, 30, 0.35, 0.0, 1], [L, 10, 1.5, 4.0, 0], [T, 6, 1.8, 8.0, 0]],
	[[N, 12, 1.5, 0.0, 0], [V, 32, 0.36, 3.0, 1]],
	[[Z, 34, 0.35, 0.0, 0], [R, 22, 0.6, 5.0, 1]],
	[[O, 20, 1.0, 0.0, 1], [L, 12, 1.3, 4.0, 0], [S, 20, 0.45, 9.0, 0]],
	[[T, 14, 1.2, 0.0, 0], [Z, 34, 0.33, 4.0, 1], [V, 24, 0.4, 10.0, 0]],
	[[N, 14, 1.3, 0.0, 0], [R, 30, 0.45, 3.0, 1], [Z, 20, 0.4, 10.0, 0], [O, 6, 1.6, 14.0, 1]],
	[[EnemyCatalog.Kind.DIVER, 1, 1.0, 2.0, 0], [Z, 20, 0.9, 0.0, 1], [O, 8, 2.2, 8.0, 1]],
]
const _TABLES: Array[Array] = [_BEDROOM, _KITCHEN, _BATHROOM, _ATTIC, _GARDEN, _CELLAR]
## The first waves of the normal game and of the first two steps of the ladder: more bugs that come
## faster, so the first minutes have a crowd to shoot at and not six ants in a row. From the third
## step on and in the endless run the rows above alone count.
const _FIRST_BEDROOM: Array[Array] = [
	[[A, 10, 0.75, 0.0, 0]],
	[[A, 14, 0.6, 0.0, 0]],
	[[A, 14, 0.55, 0.0, 0], [S, 3, 1.4, 5.0, 0]],
	[[A, 17, 0.45, 0.0, 0], [S, 5, 1.1, 4.0, 0]],
	[[B, 3, 2.6, 0.0, 0], [A, 17, 0.5, 1.5, 0]],
	[[S, 14, 0.5, 0.0, 0], [B, 4, 2.3, 2.5, 0]],
	[[T, 4, 2.3, 0.0, 0], [A, 22, 0.4, 1.5, 0]],
]
const _FIRST_KITCHEN: Array[Array] = [
	[[R, 3, 2.0, 0.0, 0], [A, 5, 0.8, 1.5, 0]],
	[[R, 5, 1.5, 0.0, 0], [A, 9, 0.6, 2.0, 0]],
	[[F, 9, 0.42, 0.0, 0], [R, 4, 1.6, 2.5, 0]],
	[[R, 8, 1.0, 0.0, 0], [A, 15, 0.42, 2.5, 0]],
	[[N, 2, 3.5, 0.0, 0], [F, 12, 0.36, 3.0, 0]],
]
const _FIRST_BATHROOM: Array[Array] = [
	[[V, 7, 1.1, 0.0, 0]],
	[[V, 5, 1.4, 0.0, 0], [A, 7, 0.7, 2.5, 0]],
	[[O, 2, 3.5, 0.0, 0], [V, 5, 1.2, 2.5, 0]],
	[[V, 8, 0.95, 0.0, 0], [A, 11, 0.55, 3.0, 0]],
	[[O, 3, 3.0, 0.0, 0], [F, 10, 0.42, 4.0, 0]],
]
const _FIRST_ATTIC: Array[Array] = [
	[[S, 7, 1.0, 0.0, 0]],
	[[S, 8, 0.9, 0.0, 0], [L, 1, 1.0, 4.0, 0]],
	[[L, 2, 2.6, 0.0, 0], [A, 10, 0.7, 1.5, 0]],
	[[A, 13, 0.6, 0.0, 0], [G, 1, 3.0, 3.0, 0]],
	[[B, 3, 2.8, 0.0, 0], [G, 2, 3.0, 2.5, 0], [S, 7, 0.95, 4.0, 0]],
]
const _FIRST_GARDEN: Array[Array] = [
	[[A, 10, 0.75, 0.0, 0]],
	[[A, 10, 0.7, 0.0, 0], [P, 1, 1.0, 3.5, 0]],
	[[P, 3, 2.8, 0.0, 0], [A, 9, 0.65, 2.0, 0]],
	[[A, 13, 0.55, 0.0, 0], [E, 2, 2.2, 3.5, 0]],
	[[E, 6, 1.35, 0.0, 0], [P, 2, 2.8, 3.5, 0]],
]
const _FIRST_CELLAR: Array[Array] = [
	[[V, 9, 0.85, 0.0, 0]],
	[[V, 10, 0.75, 0.0, 0], [Z, 3, 1.2, 4.0, 0]],
	[[O, 2, 3.0, 0.0, 0], [Z, 5, 1.0, 3.0, 0]],
	[[V, 14, 0.55, 0.0, 0], [S, 7, 0.8, 3.0, 0]],
	[[N, 2, 3.5, 0.0, 0], [Z, 8, 0.8, 3.0, 0]],
]
const _FIRST: Array[Array] = [
	_FIRST_BEDROOM, _FIRST_KITCHEN, _FIRST_BATHROOM, _FIRST_ATTIC, _FIRST_GARDEN, _FIRST_CELLAR
]
## The seventeenth wave of the kitchen for the same steps: with few toys its fruit flies were a
## wall.
const _EASY_KITCHEN_17: Array = [
	[A, 50, 0.26, 0.0, 1], [T, 10, 1.6, 4.0, 0], [F, 12, 0.34, 9.0, 1], [F, 14, 0.34, 18.0, 1]
]


## The groups of a wave as the table has them, for the endless run.
static func plain(wave: int, room: int = BEDROOM) -> Array:
	return _TABLES[room][wave - 1] if wave >= 1 and wave <= COUNT else []


## The row of a wave. full: without the gentle first waves (Rule.Kind.NO_WARM_UP).
static func row(wave: int, room: int = BEDROOM, full: bool = false) -> Array:
	if not full:
		var first: Array = _FIRST[room]
		if wave >= 1 and wave <= first.size():
			return first[wave - 1]
		if room == RoomCatalog.Room.KITCHEN and wave == 17:
			return _EASY_KITCHEN_17
	return plain(wave, room)


## Splits the groups of a wave that only uses one hole between both of them.
static func through_both_doors(base: Array) -> Array:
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
static func hp_scale(wave: int, room: int = BEDROOM, full: bool = false) -> float:
	return hp_at(float(maxi(wave, 1)), room) * warm_up(wave, full)


static func warm_up(wave: int, full: bool = false) -> float:
	var first: float = WARM_UP_HP_LADDER if full else WARM_UP_HP
	var grown: float = float(wave - 1) / (WARM_UP_WAVES - 1.0)
	return lerpf(first, 1.0, clampf(grown, 0.0, 1.0))


static func hp_at(wave: float, room: int) -> float:
	var step: float = wave - 1.0
	var square: float = step * step
	var scale: float = 1.0 + 0.05 * step + 0.006 * square
	scale += 0.0022 * square * step + 0.00012 * square * square
	return scale * ROOM_HP[room]


static func clear_bonus(wave: int) -> int:
	return 30 + wave * 4


## What comes in a wave for the preview: one Vector2i(kind, count) per kind, in order of
## appearance in the table, the boss first.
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


## How heavy the bugs of a wave are together: the budget a card may spend instead of it.
static func weight(wave_groups: Array) -> float:
	var total: float = 0.0
	for group: Array in wave_groups:
		var kind: int = group[0]
		var count: int = group[1]
		total += EnemyCatalog.threat(kind) * float(count)
	return total


## The groups with share times as many bugs in the same time. Bosses are not multiplied, nor are
## the bugs a card is about.
static func scaled(wave_groups: Array, share: float) -> Array:
	var result: Array = []
	for group: Array in wave_groups:
		var kind: int = group[0]
		var count: int = group[1]
		if EnemyCatalog.is_single(kind) or is_equal_approx(share, 1.0):
			result.append(group)
			continue
		var more: int = maxi(roundi(float(count) * share), 1)
		var interval: float = group[2]
		result.append([kind, more, interval * float(count) / float(more), group[3], group[4]])
	return result


## The boss that closes a room, the first one or the second.
static func boss_of(room: int, second: bool = false) -> int:
	return _SECOND_BOSSES[room] if second else _BOSSES[room]


## The groups with the second boss of the room in the place of the first.
static func with_second_boss(wave_groups: Array, room: int) -> Array:
	var result: Array = []
	for group: Array in wave_groups:
		var fresh: Array = group.duplicate()
		if group[0] == _BOSSES[room]:
			fresh[0] = _SECOND_BOSSES[room]
		result.append(fresh)
	return result


static func gives_sticker(wave: int) -> bool:
	return STICKER_WAVES.has(wave)
