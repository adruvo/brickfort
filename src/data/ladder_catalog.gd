class_name LadderCatalog
extends RefCounted
## The difficulty ladder: ten steps, each adds one rule on top of all the steps below it.
## Step 0 is the normal game. Winning a step opens the next one in that room.

enum Step {
	NORMAL,
	NO_PLAIN_CARDS,
	FRAGILE,
	OPEN_DOORS,
	THRIFT,
	CHAMPIONS,
	BOLD_GIFTS,
	SHORT_OFFER,
	EARLY_BOSS,
	TWO_GUESTS,
	TWO_BOSSES,
}

## Winning this step turns the window of the room golden, see MetaProgress.golden_rooms.
const GOLD: int = 5
const MAX: int = 10
## The free version stops here.
const FREE_MAX: int = 2
## Health of the bugs per step. The rules alone do not bite equally hard, this evens the
## steps out; the room select screen shows the number.
const HP: PackedFloat32Array = [1.0, 1.08, 1.08, 1.18, 1.18, 1.22, 1.3, 1.38, 1.38, 1.48, 1.48]
## How much of that extra health counts in a room. The rules bite harder in the bathroom,
## where the pipe shortens every maze, than in the bedroom.
const ROOM_SHARE: PackedFloat32Array = [1.0, 0.95, 0.25, 0.2, 0.9, 0.7]
const FRAGILE_LIVES: int = 12
const OPEN_DOORS_FROM: int = 3
const THRIFT_BONUS: float = 0.7
const CHAMPION_EVERY: int = 10
const CHAMPION_HP: float = 3.0
const SHORT_OFFER_SIZE: int = 2
## With the short offer the last sticker choice is gone too.
const SHORT_OFFER_LAST_STICKER: int = 14
const EARLY_BOSS_WAVE: int = 10
## Share of the normal boss health for the guest in wave 10, per room: the roach king also
## knocks toys over. Below it the share for the twin in wave 20.
const GUEST_BOSS_HP: PackedFloat32Array = [0.5, 0.2, 0.22, 0.26, 0.25, 0.25]
const TWIN_BOSS_HP: PackedFloat32Array = [0.9, 0.3, 0.65, 0.9, 0.6, 0.6]
## Extra stars for a win per step.
const STARS_PER_STEP: int = 2
## What every step adds (Rule).
const _RULES: Array[Array] = [
	[],
	[[Rule.Kind.ONLY_SPECIAL_CARDS, 1.0]],
	[[Rule.Kind.MOST_LIVES, FRAGILE_LIVES]],
	[[Rule.Kind.OPEN_DOORS_FROM, OPEN_DOORS_FROM], [Rule.Kind.NO_WARM_UP, 1.0]],
	[[Rule.Kind.WAVE_COINS, THRIFT_BONUS]],
	[[Rule.Kind.CHAMPION_EVERY, CHAMPION_EVERY]],
	[[Rule.Kind.PLAIN_CARDS_GIVE_NOTHING, 1.0]],
	[[Rule.Kind.OFFER, SHORT_OFFER_SIZE], [Rule.Kind.LAST_STICKER, SHORT_OFFER_LAST_STICKER]],
	[[Rule.Kind.BOSS_IN_WAVE, EARLY_BOSS_WAVE]],
	[[Rule.Kind.SECOND_GUEST, 1.0]],
	[[Rule.Kind.TWO_BOSSES, 1.0]],
]


static func is_valid(rung: int) -> bool:
	return rung >= 0 and rung <= MAX


## The rules of a step and of all the steps below it.
static func rules(rung: int, room: int) -> Array:
	var result: Array = [[Rule.Kind.BUG_HP, hp_mult(rung, room)]]
	for step: int in range(1, clampi(rung, 0, MAX) + 1):
		result.append_array(_RULES[step])
	return result


static func hp_mult(rung: int, room: int) -> float:
	return 1.0 + (HP[clampi(rung, 0, MAX)] - 1.0) * ROOM_SHARE[room]


static func text_key(rung: int) -> String:
	return "LADDER_%d" % rung if is_valid(rung) else ""


## Highest step a profile may start in a room: one above the best won step.
static func highest_open(best_won: int, full_game: bool) -> int:
	return clampi(best_won + 1, 0, MAX if full_game else FREE_MAX)
