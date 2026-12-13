class_name TwistCatalog
extends RefCounted
## The rule twists of the weekly run. Every week brings one that helps and one or two that
## hurt, the same for everybody. WavePlan and TdSim ask has() where a rule acts. The order
## is part of the save format: new twists go to the end.

enum Twist {
	SWARM,
	GIANTS,
	RUSH,
	GLASS,
	THRIFT,
	DRY,
	CHAMPIONS,
	BRICK_RAIN,
	RICH,
	STICKERS,
	SALE,
	LONG_ARMS,
}

const COUNT: int = 12
const IDS: PackedStringArray = [
	"swarm",
	"giants",
	"rush",
	"glass",
	"thrift",
	"dry",
	"champions",
	"brick_rain",
	"rich",
	"stickers",
	"sale",
	"long_arms",
]
const HELPING: Array[int] = [
	Twist.BRICK_RAIN, Twist.RICH, Twist.STICKERS, Twist.SALE, Twist.LONG_ARMS
]
const HURTING: Array[int] = [
	Twist.SWARM,
	Twist.GIANTS,
	Twist.RUSH,
	Twist.GLASS,
	Twist.THRIFT,
	Twist.DRY,
	Twist.CHAMPIONS,
]
## Twists that would cancel each other out are never in the same week.
const _APART: Array[Vector2i] = [
	Vector2i(Twist.SWARM, Twist.GIANTS),
	Vector2i(Twist.RICH, Twist.THRIFT),
	Vector2i(Twist.GIANTS, Twist.CHAMPIONS),
]

# The numbers of the rules.
const SWARM_COUNT: float = 1.6
const SWARM_HP: float = 0.72
const GIANTS_COUNT: float = 0.5
const GIANTS_HP: float = 2.0
const RUSH_SPEED: float = 1.2
const GLASS_LIVES: int = 5
const THRIFT_BONUS: float = 0.5
const CHAMPION_EVERY: int = 8
const BRICK_RAIN_PICKS: int = 2
const RICH_COINS: int = 450
const SALE_MULT: float = 0.7
const LONG_ARMS_CELLS: float = 0.7


static func is_valid(twist: int) -> bool:
	return twist >= 0 and twist < COUNT


static func name_key(twist: int) -> String:
	return "TWIST_%s_NAME" % IDS[twist].to_upper() if is_valid(twist) else ""


static func text_key(twist: int) -> String:
	return "TWIST_%s_TEXT" % IDS[twist].to_upper() if is_valid(twist) else ""


static func helps(twist: int) -> bool:
	return HELPING.has(twist)


## The twists of a week: first the one that helps, then one or two that hurt.
static func for_week(week: String) -> Array[int]:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("twists-%s" % week))
	var result: Array[int] = [HELPING[rng.pick_index(HELPING.size())]]
	var pool: Array[int] = HURTING.duplicate()
	rng.shuffle(pool)
	var wanted: int = rng.range_int(2, 3)
	for twist: int in pool:
		if result.size() < wanted and _fits(twist, result):
			result.append(twist)
	return result


static func _fits(twist: int, others: Array[int]) -> bool:
	for other: int in others:
		if _APART.has(Vector2i(twist, other)) or _APART.has(Vector2i(other, twist)):
			return false
	return true
