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

## Winning this step turns the window of the room golden, see MetaProgress.golden_rooms.
const GOLD: int = 5
const MAX: int = 10
## The free version stops here.
const FREE_MAX: int = 2
## Health of the bugs per step. The rules alone do not bite equally hard, this evens the
## steps out; the room select screen shows the number.
const HP: PackedFloat32Array = [1.0, 1.08, 1.08, 1.12, 1.12, 1.15, 1.15, 1.18, 1.18, 1.18, 1.18]
## How much of that extra health counts in a room. The rules bite harder in the bathroom,
## where the pipe shortens every maze, than in the bedroom.
const ROOM_SHARE: PackedFloat32Array = [0.9, 0.95, 0.05, 1.3, 1.0]
const FRAGILE_LIVES: int = 12
const OPEN_DOORS_FROM: int = 3
const THRIFT_BONUS: float = 0.7
const CHAMPION_EVERY: int = 10
const CHAMPION_HP: float = 3.0
const HURRY_SPEED: float = 1.08
const SHORT_OFFER_SIZE: int = 2
## With the short offer the last sticker choice is gone too.
const SHORT_OFFER_LAST_STICKER: int = 14
const EARLY_BOSS_WAVE: int = 10
## Share of the normal boss health for the guest in wave 10, per room: the roach king also
## knocks toys over. Below it the share for the twin in wave 20.
const GUEST_BOSS_HP: PackedFloat32Array = [0.5, 0.2, 0.15, 0.22, 0.25]
const TWIN_BOSS_HP: PackedFloat32Array = [0.9, 0.3, 0.5, 0.9, 0.6]
const PRICES_MULT: float = 1.1
## Extra stars for a win per step.
const STARS_PER_STEP: int = 2


static func is_valid(rung: int) -> bool:
	return rung >= 0 and rung <= MAX


static func hp_mult(rung: int, room: int) -> float:
	return 1.0 + (HP[clampi(rung, 0, MAX)] - 1.0) * ROOM_SHARE[room]


static func text_key(rung: int) -> String:
	return "LADDER_%d" % rung if is_valid(rung) else ""


## Highest step a profile may start in a room: one above the best won step.
static func highest_open(best_won: int, full_game: bool) -> int:
	return clampi(best_won + 1, 0, MAX if full_game else FREE_MAX)
