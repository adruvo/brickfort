class_name TwistCatalog
extends RefCounted
## The rule twists of the weekly run. Every week brings one that helps and one or two that
## hurt, the same for everybody. The order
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

## What each of them does (Rule).
const _RULES: Dictionary[int, Array] = {
	Twist.SWARM: [[Rule.Kind.BUG_COUNT, 1.6], [Rule.Kind.BUG_HP, 0.72]],
	# Half as many giants pay the same together.
	Twist.GIANTS: [[Rule.Kind.BUG_COUNT, 0.5], [Rule.Kind.BUG_HP, 2.0], [Rule.Kind.BUG_COINS, 2.0]],
	Twist.RUSH: [[Rule.Kind.BUG_SPEED, 1.2]],
	Twist.GLASS: [[Rule.Kind.MOST_LIVES, 5.0]],
	Twist.THRIFT: [[Rule.Kind.WAVE_COINS, 0.5]],
	Twist.DRY: [[Rule.Kind.NO_WATER, 1.0]],
	Twist.CHAMPIONS: [[Rule.Kind.CHAMPION_EVERY, 8.0]],
	Twist.BRICK_RAIN: [[Rule.Kind.WAVE_BRICKS, 1.0]],
	Twist.RICH: [[Rule.Kind.COINS, 260.0]],
	Twist.STICKERS: [[Rule.Kind.STICKER_EVERY, 2.0]],
	Twist.SALE: [[Rule.Kind.TOY_PRICE, 0.7]],
	Twist.LONG_ARMS: [[Rule.Kind.REACH, 0.7]],
}


static func rules(twist: int) -> Array:
	return _RULES.get(twist, [])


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
