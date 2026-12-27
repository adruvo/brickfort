class_name LuggageCatalog
extends RefCounted
## What some bugs of the first ten waves carry to the toy box, and in which wave. Every thing does
## something when its bug pops, so where and when a carrier is caught is worth a thought:
## the wave note shows the luggage before the wave starts. The same in every run of a room, no
## dice: old seeds and saved runs stay what they were.

## Two belong to cards: a brick that is only won inside a chalk ring (MovingDayAct) and the stud
## of a thief (ThiefAct). The bottle cap belongs to the long night: the toys the bugs know
## bounce off it.
enum Item { NONE, BISCUIT, BALLOON, FIRECRACKER, JAM, BRICK, MUSIC_BOX, MOVED_BRICK, STUD, CAP }

const COUNT: int = 10
const IDS: PackedStringArray = [
	"none",
	"biscuit",
	"balloon",
	"firecracker",
	"jam",
	"brick",
	"music_box",
	"moved_brick",
	"stud",
	"cap"
]
## Waves with luggage. The later ones have crowds and stickers to think about.
const LAST_WAVE: int = 10

const BISCUIT_COINS: int = 6
## A bug on a balloon flies straight over the bricks, slower than it walks, until the first hit:
## the balloon takes it, the bug drops to the floor and sits there dizzy.
const BALLOON_SPEED: float = 0.8
const BALLOON_DIZZY: float = 1.2
## The firecracker does this much damage around it, times the health of the wave: enough for ants.
const BANG_DAMAGE: float = 20.0
const JAM_RADIUS: float = 0.9
const JAM_SECONDS: float = 7.0
## The music box makes every bug on the rug dance on the spot.
const DANCE_SECONDS: float = 2.4

const _B: int = Item.BISCUIT
const _O: int = Item.BALLOON
const _F: int = Item.FIRECRACKER
const _J: int = Item.JAM
const _R: int = Item.BRICK
const _M: int = Item.MUSIC_BOX
## By wave: rows of [item, how many bugs carry one]. Every room starts at another row.
const _WAVES: Array[Array] = [
	[[_B, 2]],
	[[_O, 2]],
	[[_F, 2], [_R, 1]],
	[[_M, 1], [_B, 2]],
	[[_J, 2], [_O, 2]],
	[[_F, 3], [_B, 2]],
	[[_R, 1], [_O, 3]],
	[[_M, 2], [_F, 2]],
	[[_B, 3], [_J, 2]],
	[[_R, 1], [_F, 3]],
]
const _ROOM_SHIFT: PackedInt32Array = [0, 3, 1, 9, 2]


## What the bugs of a wave carry: Vector2i(item, how many), empty after the first waves.
static func of(room: int, wave: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if wave < 1 or wave > LAST_WAVE:
		return result
	var row: Array = _WAVES[(wave - 1 + _ROOM_SHIFT[room]) % _WAVES.size()]
	for entry: Array in row:
		var item: int = entry[0]
		var count: int = entry[1]
		result.append(Vector2i(item, count))
	return result


## The same for a run: a puzzle box, the endless run and the ladder from its third step on have no
## luggage. Extra coins and bricks would make the steps easier that others already climbed.
static func of_plan(plan: WavePlan, wave: int) -> Array[Vector2i]:
	if plan.is_puzzle() or plan.endless or plan.rung > WaveTable.WARM_UP_MAX_RUNG:
		return []
	return of(plan.room, wave)


## Can this kind of bug carry the thing? Bosses carry nothing, and only a bug that walks the maze
## gets something from a balloon.
static func fits(item: int, kind: int) -> bool:
	if EnemyCatalog.is_single(kind) or kind == EnemyCatalog.Kind.CENTI_PART:
		return false
	if item != Item.BALLOON:
		return true
	return not (
		EnemyCatalog.FLYING[kind] or EnemyCatalog.WIDE[kind] or EnemyCatalog.STRAIGHT.has(kind)
	)


static func name_key(item: int) -> String:
	return "LOAD_%s" % IDS[item].to_upper()


static func text_key(item: int) -> String:
	return name_key(item) + "_TEXT"
