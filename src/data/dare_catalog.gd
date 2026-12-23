class_name DareCatalog
extends RefCounted
## The dares: before a wave the player may agree to make it harder for a gift, or leave it. The
## gift is only there when no bug of the wave gets in. Which dare lies on the table follows from the
## seed of the run and the wave alone, so everybody who plays the same run gets the same ones and a
## run without dares is not changed by them. The order is part of the save format.

enum Dare { HURRY, CROWD, SHELLS, SHORT_ARMS, CHAMPIONS, HANDS_OFF }
enum Gift { COINS, BRICK, LIVES, STICKER }

const COUNT: int = 6
const NONE: int = -1
const IDS: PackedStringArray = ["hurry", "crowd", "shells", "short_arms", "champions", "hands_off"]
const GIFT_IDS: PackedStringArray = ["coins", "brick", "lives", "sticker"]

## The first wave with a dare: before it the player learns the game or has nothing to bet.
const FIRST_WAVE: int = 3
const FIRST_ENDLESS_WAVE: int = 2

# The numbers of the rules.
const HURRY_SPEED: float = 1.45
const CROWD_COUNT: float = 2.0
const SHELLS_HP: float = 1.7
const SHORT_ARMS_CELLS: float = -1.0
const CHAMPION_EVERY: int = 3
## Coins for a kept dare: this and so much more per wave.
const COINS: int = 16
const COINS_PER_WAVE: float = 2.4
const EASY_COINS: float = 0.6
const LIVES: int = 2
## A sticker is the great prize: this rare, and never beside the sticker of the wave itself.
const STICKER_CHANCE: float = 0.14
const STICKER_FROM: int = 5


static func is_valid(dare: int) -> bool:
	return dare >= 0 and dare < COUNT


## The dare (x) and its gift (y) before this wave, NONE as x when there is none.
static func of_wave(plan: WavePlan, run_seed: int, wave: int) -> Vector2i:
	var nothing: Vector2i = Vector2i(NONE, 0)
	var first: int = FIRST_ENDLESS_WAVE if plan.endless else FIRST_WAVE
	if plan.is_puzzle() or wave < first or _has_boss(plan, wave):
		return nothing
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("dare-%d-%d" % [run_seed, wave]))
	var dare: int = rng.range_int(0, COUNT - 1)
	if dare == Dare.HANDS_OFF:
		# The flicks are a help, not a rule: leaving them out is worth a few coins.
		return Vector2i(dare, Gift.COINS)
	var gift: int = [Gift.COINS, Gift.BRICK, Gift.COINS, Gift.LIVES][rng.range_int(0, 3)]
	var prize: bool = rng.chance(STICKER_CHANCE)
	if prize and wave >= STICKER_FROM and not plan.gives_sticker(wave):
		gift = Gift.STICKER
	return Vector2i(dare, gift)


## The number in the words of a dare: how many percent more.
static func percent(dare: int) -> int:
	match dare:
		Dare.HURRY:
			return roundi((HURRY_SPEED - 1.0) * 100.0)
		Dare.SHELLS:
			return roundi((SHELLS_HP - 1.0) * 100.0)
	return 0


## How much of the gift there is.
static func amount(dare: int, gift: int, wave: int) -> int:
	match gift:
		Gift.COINS:
			var coins: float = float(COINS) + COINS_PER_WAVE * float(mini(wave, 25))
			return roundi(coins * (EASY_COINS if dare == Dare.HANDS_OFF else 1.0))
		Gift.LIVES:
			return LIVES
	return 1


static func text_key(dare: int) -> String:
	return "DARE_%s_TEXT" % IDS[dare].to_upper()


static func gift_key(gift: int) -> String:
	return "DARE_GIFT_%s" % GIFT_IDS[gift].to_upper()


static func _has_boss(plan: WavePlan, wave: int) -> bool:
	for entry: Vector2i in plan.summary(wave):
		if EnemyCatalog.is_boss(entry.x):
			return true
	return false
