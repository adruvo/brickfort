class_name LadderCatalog
extends RefCounted
## The difficulty ladder: ten steps, each adds one rule on top of all the steps below it.
## Step 0 is the normal game. Winning a step opens the next one in that room.

enum Step {
	NORMAL,
	TOUGH,
	FRAGILE,
	OPEN_DOORS,
	THRIFT,
	CHAMPIONS,
	HURRY,
	SHORT_OFFER,
	EARLY_BOSS,
	PRICES,
	TWO_BOSSES,
}

const MAX: int = 10
## The free version stops here.
const FREE_MAX: int = 2
const TOUGH_HP: float = 1.1
const FRAGILE_LIVES: int = 10
const OPEN_DOORS_FROM: int = 3
const THRIFT_BONUS: float = 0.7
const CHAMPION_EVERY: int = 12
const CHAMPION_HP: float = 2.5
const HURRY_SPEED: float = 1.08
const SHORT_OFFER_SIZE: int = 2
const EARLY_BOSS_WAVE: int = 10
## Share of the normal boss health for the guest in wave 10 and the twin in wave 20.
const GUEST_BOSS_HP: float = 0.35
const TWIN_BOSS_HP: float = 0.8
const PRICES_MULT: float = 1.1
## Extra stars for a win per step.
const STARS_PER_STEP: int = 2


static func is_valid(rung: int) -> bool:
	return rung >= 0 and rung <= MAX


static func text_key(rung: int) -> String:
	return "LADDER_%d" % rung if is_valid(rung) else ""


## Highest step a profile may start in a room: one above the best won step.
static func highest_open(best_won: int, full_game: bool) -> int:
	return clampi(best_won + 1, 0, MAX if full_game else FREE_MAX)
