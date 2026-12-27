class_name ToyCatalog
extends RefCounted
## Toys are the towers. The first upgrade picks one of two branches for good, the second
## one makes the branch stronger. Every table row has five columns, one per variant:
## [bought, A one, A two, B one, B two]. Ranges are in cells, cooldowns in seconds.

enum Toy {
	SOLDIER,
	ROBOT,
	WATER,
	PLANE,
	MARBLE,
	TOP,
	DRUM,
	JACK,
	CLAY,
	LENS,
	TRAIN,
	PAINT,
	DOLL,
	FROG,
}
enum Branch { NONE, A, B }

const COUNT: int = 14
const VARIANTS: int = 5
const MAX_LEVEL: int = 2
const SELL_FACTOR: float = 0.6
const BOOST_DAMAGE: float = 1.35
const BEAM_WIDTH: float = 0.42
const BULLET_WIDTH: float = 0.3
const PLANE_SPEED: float = 7.0
const MARBLE_FLIGHT: float = 0.55
const SLOW_SECONDS: float = 1.6
## Water A: every sixth jet freezes the bug solid.
const FREEZE_EVERY: int = 6
const FREEZE_SECONDS: float = 1.0
## Marble A: how far the next hop looks for a bug, and what is left of the damage.
const BOUNCE_NEAR: float = 0.7
const BOUNCE_FAR: float = 2.6
const BOUNCE_KEEP: float = 0.8
## Marble B: the jam puddle.
const JAM_SECONDS: float = 3.0
const JAM_KEEP_SPEED: float = 0.5
const JAM_DAMAGE_SHARE: float = 0.22
## Top B: every pop adds this much speed until the wave ends.
const FRENZY_STEP: float = 0.04
const FRENZY_MAX: float = 1.5
## Drum A: how long the beat holds the bugs.
const BEAT_STUN_SECONDS: float = 0.5

## The lid of the surprise box opens when a bug is this close, as a share of its reach.
const LID_SHARE: float = 0.7
## Cells a boss stumbles back when the box opens.
const BOSS_STUMBLE: float = 1.2
## Every further throw carries the same bug only this share as far.
const BRACED: float = 0.75
## Clay: how long a lump lies, how close a bug steps into it, and how far it splashes.
const LUMP_STEP: float = 0.36
const LUMP_SPLASH: float = 0.75
## Lens: the light gets hotter on the same bug, up to this much, over this many seconds.
const HEAT_MAX: float = 7.0
const HEAT_SECONDS: float = 3.5
## Lens A: side rays keep this share of the light. Lens B: how long a bug burns, the share of
## the ray that burns per half second, and how far a popped one passes the fire on.
const RAY_SHARE: float = 0.6
const BURN_SECONDS: float = 3.0
const BURN_SHARE: float = 1.5
const BURN_JUMP: float = 1.3
## Train: cells per second and how close it has to pass.
const TRAIN_SPEED: float = 5.5
const TRAIN_WIDTH: float = 0.62
## Paint: how long it stays wet and how far a pot splashes.
const PAINT_SECONDS: float = 4.0
const PAINT_RADIUS: float = 1.05
## Nesting doll B: the sisters it starts with and the most there can be. One more joins after
## every second wave.
const SISTERS: int = 2
const SISTERS_MAX: int = 5
## Waves after which a nesting doll is drawn as big as it gets.
const DOLL_LOOK_MAX: int = 12

## The spinning top grinds and whirls: its hits go through armor (beetles, roaches, the
## bosses), which costs a fast, light hitter the most, and bugs next to it wobble slower.
const TOP_PIERCES: bool = true
## Bugs in the whirl of a top wobble: they keep this share of their speed for a moment.
const TOP_WOBBLE_KEEP: float = 0.75
const TOP_WOBBLE_TICKS: int = 18
## Its whirl also catches low flyers, at this share of the damage and without the wobble.
const TOP_FLYER_SHARE: float = 0.75
const IDS: PackedStringArray = [
	"soldier",
	"robot",
	"water",
	"plane",
	"marble",
	"top",
	"drum",
	"jack",
	"clay",
	"lens",
	"train",
	"paint",
	"doll",
	"frog",
]
const _GROUND: Array[int] = [Toy.MARBLE, Toy.TOP, Toy.JACK, Toy.CLAY, Toy.TRAIN, Toy.DOLL]
const COST: PackedInt32Array = [50, 120, 70, 95, 90, 80, 90, 100, 70, 90, 115, 85, 70, 90]
const _UPGRADE: Array[Array] = [
	[45, 95],
	[95, 180],
	[60, 110],
	[80, 150],
	[85, 155],
	[70, 130],
	[80, 140],
	[85, 160],
	[60, 110],
	[80, 160],
	[95, 170],
	[75, 140],
	[60, 115],
	[80, 150],
]
const _DAMAGE: Array[Array] = [
	[8.0, 16.0, 30.0, 10.0, 17.0],
	[46.0, 64.0, 114.0, 61.0, 100.0],
	[2.0, 4.0, 8.0, 3.0, 6.0],
	[22.0, 12.0, 14.0, 40.0, 60.0],
	[26.0, 36.0, 56.0, 30.0, 52.0],
	[11.0, 14.0, 26.0, 14.0, 25.0],
	[0.0, 14.0, 30.0, 0.0, 0.0],
	[52.0, 70.0, 112.0, 98.0, 165.0],
	[44.0, 56.0, 92.0, 82.0, 138.0],
	[2.6, 3.0, 4.8, 3.2, 5.2],
	[60.0, 84.0, 140.0, 78.0, 112.0],
	[8.0, 12.0, 20.0, 10.0, 17.0],
	[20.0, 30.0, 48.0, 22.0, 34.0],
	[0.0, 0.0, 0.0, 0.0, 0.0],
]
const _COOLDOWN: Array[Array] = [
	[0.6, 0.85, 0.75, 0.55, 0.45],
	[2.2, 2.2, 1.9, 2.1, 1.8],
	[0.3, 0.3, 0.25, 0.8, 0.65],
	[1.8, 1.7, 1.45, 2.3, 2.0],
	[1.9, 1.8, 1.55, 1.9, 1.6],
	[0.5, 0.5, 0.45, 0.5, 0.42],
	[0.0, 3.2, 2.5, 0.0, 0.0],
	[4.5, 4.2, 3.6, 4.0, 3.2],
	[2.3, 2.1, 1.8, 2.1, 1.7],
	[0.2, 0.2, 0.2, 0.2, 0.2],
	[6.0, 5.6, 4.8, 4.2, 3.4],
	[1.8, 1.7, 1.4, 1.6, 1.3],
	[0.9, 0.9, 0.8, 0.9, 0.8],
	[2.0, 2.2, 1.8, 1.6, 1.3],
]
const _RANGE: Array[Array] = [
	[2.6, 4.2, 5.0, 2.8, 3.1],
	[3.0, 3.2, 3.5, 3.4, 3.8],
	[2.2, 2.5, 2.8, 2.4, 2.9],
	[5.5, 5.8, 6.4, 6.0, 6.8],
	[3.0, 3.2, 3.5, 3.2, 3.6],
	[1.8, 2.3, 2.8, 1.8, 2.0],
	[1.6, 2.2, 2.6, 2.2, 2.8],
	[1.9, 2.1, 2.4, 2.1, 2.4],
	[2.2, 2.4, 2.7, 2.4, 2.7],
	[2.8, 3.0, 3.4, 3.2, 3.7],
	[1.6, 1.6, 1.8, 1.6, 1.8],
	[2.6, 2.8, 3.1, 2.8, 3.3],
	[2.5, 2.7, 3.0, 2.5, 2.8],
	[2.3, 2.4, 2.7, 3.2, 4.2],
]
## What the number means depends on the toy: soldier targets per shot (B), robot seconds of
## shock (B), water share of speed removed, plane and marble splash radius, drum share of
## extra fire rate, jack cells it throws a bug back, clay seconds it holds (bought,
## A) or blast radius (B), train cells it pushes a bug back, paint share of extra damage,
## nesting doll growth per wave, frog share of health under which a bug fits into its mouth.
const _SPECIAL: Array[Array] = [
	[1.0, 1.0, 1.0, 3.0, 4.0],
	[0.0, 0.0, 0.0, 0.8, 1.2],
	[0.33, 0.47, 0.57, 0.42, 0.56],
	[0.7, 0.6, 0.7, 1.3, 1.7],
	[1.1, 1.15, 1.3, 1.2, 1.45],
	[0.0, 0.0, 0.0, 0.0, 0.0],
	[0.28, 0.34, 0.45, 0.34, 0.45],
	[5.0, 7.0, 9.0, 5.0, 6.0],
	[0.9, 1.5, 2.1, 1.3, 1.6],
	[0.0, 0.0, 0.0, 0.0, 0.0],
	[1.0, 2.0, 3.0, 1.0, 1.0],
	[0.3, 0.42, 0.62, 0.3, 0.42],
	[0.08, 0.1, 0.12, 0.06, 0.08],
	[0.3, 0.5, 0.65, 0.3, 0.35],
]
## Second number: planes per launch (plane A), hops of the marble (marble A), coins per pop
## nearby (drum B), seconds a thrown bug stays dizzy (jack B), lumps that lie
## ready (clay), rays (lens), cells the train goes, coins a painted bug pays on top (paint B),
## waves a nesting doll grows, bugs a frog swallows at once.
const _EXTRA: Array[Array] = [
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[1, 3, 4, 1, 1],
	[0, 2, 4, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 0, 0, 1, 2],
	[0, 0, 0, 1, 2],
	[3, 4, 5, 3, 4],
	[1, 2, 3, 1, 1],
	[9, 11, 14, 14, 20],
	[0, 0, 0, 1, 2],
	[5, 14, 14, 8, 8],
	[1, 1, 1, 2, 3],
]


static func is_valid(toy: int) -> bool:
	return toy >= 0 and toy < COUNT


## Column of the tables for a level (0 to 2) and a branch (Branch.A or Branch.B).
static func variant(level: int, branch: int) -> int:
	if level <= 0:
		return 0
	var first: int = 3 if branch == Branch.B else 1
	return first + mini(level, MAX_LEVEL) - 1


## Upgrade level and branch of a table column.
static func level_of(column: int) -> int:
	return 0 if column == 0 else 1 + (column - 1) % MAX_LEVEL


static func branch_of(column: int) -> int:
	if column == 0:
		return Branch.NONE
	return Branch.B if column > MAX_LEVEL else Branch.A


static func cost(toy: int) -> int:
	return COST[toy] if is_valid(toy) else 0


## Price of the step from level to level + 1, 0 when there is none.
static func upgrade_cost(toy: int, level: int) -> int:
	if not is_valid(toy) or level < 0 or level >= MAX_LEVEL:
		return 0
	var value: int = _UPGRADE[toy][level]
	return value


static func damage(toy: int, column: int) -> float:
	return _value(_DAMAGE, toy, column)


static func cooldown(toy: int, column: int) -> float:
	return _value(_COOLDOWN, toy, column)


static func reach(toy: int, column: int) -> float:
	return _value(_RANGE, toy, column)


static func special(toy: int, column: int) -> float:
	return _value(_SPECIAL, toy, column)


static func extra(toy: int, column: int) -> int:
	if not is_valid(toy):
		return 0
	var value: int = _EXTRA[toy][clampi(column, 0, VARIANTS - 1)]
	return value


## Damage factor of a nesting doll that stood on the rug for so many waves.
static func grown(column: int, age: int) -> float:
	return 1.0 + special(Toy.DOLL, column) * float(clampi(age, 0, extra(Toy.DOLL, column)))


## Marbles, the top, the surprise box, clay, the train and the dolls stay near the floor.
static func hits_flying(toy: int) -> bool:
	return not _GROUND.has(toy)


## Toys that help other toys instead of shooting by themselves.
static func is_support(toy: int) -> bool:
	return toy == Toy.DRUM


static func name_key(toy: int) -> String:
	return "TOY_%s" % IDS[toy].to_upper() if is_valid(toy) else ""


## A name that fits into a narrow niche of the shop: a word out of the long one.
static func short_key(toy: int) -> String:
	return name_key(toy) + "_SHORT" if is_valid(toy) else ""


static func branch_name_key(toy: int, branch: int) -> String:
	return "BRANCH_%s_%s" % [IDS[toy].to_upper(), "B" if branch == Branch.B else "A"]


static func branch_text_key(toy: int, branch: int) -> String:
	return branch_name_key(toy, branch) + "_TEXT"


static func _value(table: Array[Array], toy: int, column: int) -> float:
	if not is_valid(toy):
		return 0.0
	var row: Array = table[toy]
	var value: float = row[clampi(column, 0, VARIANTS - 1)]
	return value
