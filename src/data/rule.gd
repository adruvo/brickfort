class_name Rule
extends RefCounted
## The one language of everything that bends a run: a step of the ladder, a twist of the week, a
## card, a keepsake, a sticker and a gift of the parcel are all lists of the same rules,
## [kind, value] or [kind, value, when]. RunRules puts the lists of a run together, and nobody else
## asks where a rule came from.

enum Kind {
	# The bugs.
	BUG_HP,
	BUG_COUNT,
	BUG_SPEED,
	BUG_COINS,
	CHAMPION_EVERY,
	NO_WARM_UP,
	OPEN_DOORS_FROM,
	BOSS_IN_WAVE,
	TWO_BOSSES,
	# What the player starts with.
	COINS,
	LIVES,
	MOST_LIVES,
	BRICKS,
	STICKER_FIRST,
	NO_WATER,
	# What comes after a wave.
	WAVE_COINS,
	WAVE_BRICKS,
	STICKER_EVERY,
	LAST_STICKER,
	OFFER,
	STICKERS_TAKEN,
	# Money.
	TOY_PRICE,
	UPGRADE_PRICE,
	SKIP_COINS,
	FULL_REFUND,
	# The toys. These may ask for something (When).
	DAMAGE,
	RATE,
	REACH,
	CHILL,
	SAME_TOYS,
	HIT_FLYERS,
	OPEN_SHELLS,
	# What a bug leaves behind, and what the maze pays.
	JAM_EVERY,
	BANG_EVERY,
	INTEREST,
	STEP_COINS,
	FLYER_SPEED,
	LAST_SPEED,
	# The hits. These ask for something as well.
	HIT,
	# The evening.
	ONLY_SPECIAL_CARDS,
	PLAIN_CARDS_GIVE_NOTHING,
	SECOND_GUEST,
	CARD_GIFTS,
	EMPTY_WAVE_FEE,
	# The whims of the house after the ending (WhimCatalog).
	BISCUIT,
	QUARREL,
	MOONLIGHT,
	SCENT,
}

## What has to be true for a rule about a toy (DAMAGE, RATE, REACH, CHILL) or a hit (HIT).
enum When {
	ALWAYS,
	# Where a toy stands and what is around it.
	ON_RED,
	ON_YELLOW,
	ON_BLUE,
	ON_GREEN,
	ON_BRASS,
	FULLY_WOUND,
	NEAR_THE_BOX,
	BESIDE_ITS_TWIN,
	BESIDE_TWO,
	ALONE,
	AT_THE_EDGE,
	AMONG_COLORS,
	THE_OLDEST,
	# Counted: the value is for every one of them, up to a most (RunRules.MOST).
	PER_LONG_STEP,
	PER_KIND,
	PER_LOST_LIFE,
	# Who is hit.
	SLOWED,
	STUNNED,
	BIG,
	WIDE,
	TIRED,
}

## How two values of the same kind come together.
enum Join { TIMES, PLUS, LEAST, ON }

const COUNT: int = 48

const _TIMES: Array[int] = [
	Kind.BUG_HP,
	Kind.BUG_COUNT,
	Kind.BUG_SPEED,
	Kind.BUG_COINS,
	Kind.WAVE_COINS,
	Kind.TOY_PRICE,
	Kind.UPGRADE_PRICE,
	Kind.CARD_GIFTS,
	Kind.FLYER_SPEED,
	Kind.LAST_SPEED,
	Kind.DAMAGE,
	Kind.RATE,
	Kind.HIT,
]
const _PLUS: Array[int] = [
	Kind.COINS,
	Kind.LIVES,
	Kind.BRICKS,
	Kind.WAVE_BRICKS,
	Kind.STICKERS_TAKEN,
	Kind.SKIP_COINS,
	Kind.INTEREST,
	Kind.STEP_COINS,
	Kind.REACH,
	Kind.EMPTY_WAVE_FEE,
]
const _LEAST: Array[int] = [
	Kind.CHAMPION_EVERY,
	Kind.JAM_EVERY,
	Kind.BANG_EVERY,
	Kind.OPEN_DOORS_FROM,
	Kind.BOSS_IN_WAVE,
	Kind.MOST_LIVES,
	Kind.STICKER_EVERY,
	Kind.LAST_STICKER,
	Kind.OFFER,
	Kind.SAME_TOYS,
]


static func join_of(kind: int) -> Join:
	if _TIMES.has(kind):
		return Join.TIMES
	if _PLUS.has(kind):
		return Join.PLUS
	return Join.LEAST if _LEAST.has(kind) else Join.ON


## The value of a rule that nobody made: nothing changes. 0 is "no limit" for the least of values.
static func neutral(kind: int) -> float:
	return 1.0 if join_of(kind) == Join.TIMES else 0.0


static func joined(kind: int, first: float, second: float) -> float:
	match join_of(kind):
		Join.TIMES:
			return first * second
		Join.PLUS:
			return first + second
		Join.LEAST:
			return second if first == 0.0 else minf(first, second)
	return 1.0
