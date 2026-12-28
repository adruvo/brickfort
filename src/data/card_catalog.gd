class_name CardCatalog
extends RefCounted
## The cards an evening is dealt from (Evening): what each one is called, how hard it is and what it
## gives. The rules of the special ones are in src/sim/acts. The order is part of the save format:
## new cards go to the end.

enum Card {
	CROWD,
	PARADE,
	THIEF,
	MOVING_DAY,
	MOTHS,
	QUEUE,
	TWO_DOORS,
	TUNNEL,
	LIGHTS_OUT,
	LOCKSMITH,
	WEAVER,
	TWINS,
	LAMP_MOTH,
	MANTIS,
	SEXTON,
}
enum Gift { NONE, COINS, BRICKS, LIVES }

const COUNT: int = 15
const IDS: PackedStringArray = [
	"crowd",
	"parade",
	"thief",
	"moving_day",
	"moths",
	"queue",
	"two_doors",
	"tunnel",
	"lights_out",
	"locksmith",
	"weaver",
	"twins",
	"lamp_moth",
	"mantis",
	"sexton",
]
const GIFT_IDS: PackedStringArray = ["none", "coins", "bricks", "lives"]
const SPECIALS: Array[int] = [
	Card.PARADE,
	Card.THIEF,
	Card.MOVING_DAY,
	Card.MOTHS,
	Card.QUEUE,
	Card.TWO_DOORS,
	Card.TUNNEL,
	Card.LIGHTS_OUT,
]
const GUESTS: Array[int] = [Card.LOCKSMITH, Card.WEAVER, Card.TWINS, Card.LAMP_MOTH]
## The guests that come only after the ending (LateCatalog).
const LATE_GUESTS: Array[int] = [Card.MANTIS, Card.SEXTON]
## The bug a card is about, -1 for the ones that are about how the others come.
const STAR: PackedInt32Array = [
	-1,
	EnemyCatalog.Kind.DRUMMER,
	EnemyCatalog.Kind.THIEF,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.MOTH,
	EnemyCatalog.Kind.SNAIL,
	-1,
	EnemyCatalog.Kind.MOLE,
	-1,
	EnemyCatalog.Kind.LOCKSMITH,
	EnemyCatalog.Kind.WEAVER,
	EnemyCatalog.Kind.TWIN,
	EnemyCatalog.Kind.LAMP_MOTH,
	EnemyCatalog.Kind.MANTIS,
	EnemyCatalog.Kind.SEXTON,
]

# The numbers of the rules, tuned with tools\balance.cmd cards.
## Health of the bugs that come with a card.
const HEALTH: PackedFloat32Array = [
	1.15, 1.85, 1.15, 1.6, 1.0, 1.9, 1.25, 0.95, 0.92, 1.2, 0.75, 1.5, 1.0, 1.0, 1.0
]
## Share of the budget of a wave that is spent on the crowd beside the bugs a card is about.
const CROWD: PackedFloat32Array = [
	1.0, 0.0, 0.9, 0.0, 0.9, 0.0, 1.0, 0.9, 0.75, 0.65, 0.65, 0.65, 0.65, 0.8, 0.75
]
## The hard card of a choice: this much more health and this many times the gift.
const HARD: Array = [[Rule.Kind.BUG_HP, 2.0]]
const HARD_GIFT: int = 3
## What each card gives. A crowd gives what the other card does not.
const GIFTS: PackedInt32Array = [
	Gift.NONE,
	Gift.COINS,
	Gift.COINS,
	Gift.BRICKS,
	Gift.LIVES,
	Gift.COINS,
	Gift.LIVES,
	Gift.BRICKS,
	Gift.COINS,
	Gift.NONE,
	Gift.NONE,
	Gift.NONE,
	Gift.NONE,
	Gift.NONE,
	Gift.NONE,
]
const COINS: float = 30.0
const COINS_PER_WAVE: float = 5.0
const LIVES: int = 2
const BRICKS: int = 1


static func is_valid(card: int) -> bool:
	return card >= 0 and card < COUNT


## What a card changes in its wave (Rule).
static func rules(card: int) -> Array:
	return [[Rule.Kind.BUG_HP, HEALTH[card]]]


static func is_guest(card: int) -> bool:
	return GUESTS.has(card) or LATE_GUESTS.has(card)


## How much of its gift a card gives in this wave.
static func amount(gift: int, wave: int, hard: bool) -> int:
	var times: int = HARD_GIFT if hard else 1
	match gift:
		Gift.COINS:
			return roundi(COINS + COINS_PER_WAVE * float(mini(wave, WaveTable.COUNT))) * times
		Gift.BRICKS:
			return BRICKS * times
		Gift.LIVES:
			return LIVES * times
	return 0


static func name_key(card: int) -> String:
	return "CARD_%s" % IDS[card].to_upper()


static func text_key(card: int) -> String:
	return name_key(card) + "_TEXT"


static func gift_key(gift: int) -> String:
	return "CARD_GIFT_%s" % GIFT_IDS[gift].to_upper()
