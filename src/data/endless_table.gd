class_name EndlessTable
extends RefCounted
## The endless run of a room. It opens with a head start instead of twenty known waves and
## climbs much faster than a normal run: wave 10 brings the boss, from then on the waves
## repeat in a new order with more bugs, health and pace grow, and the bugs get used to
## being slowed, held and punched, so no trick holds forever.

const START_COINS: int = 420
const START_BRICK_PICKS: int = 6
const STICKER_EVERY: int = 2
const BRICKS_PER_WAVE: int = 2
## From this wave on there is one brick per wave: the rug is getting full.
const ONE_BRICK_FROM: int = 9
const BOSS_EVERY: int = 5
const FIRST_BOSS: int = 10
const MORE_BOSSES_EVERY: int = 10
const BELTS_TURN_EVERY: int = 3
const MORE_BUGS: float = 0.09
## No wave has more than this many times the bugs of the wave it is made of: more of them are only
## a heap nobody can read. What is missing in number comes back as health.
const MOST_BUGS: float = 1.7
const FASTER: float = 0.02
const FASTEST: float = 1.8
## An endless wave counts for this many normal ones.
const WAVE_STEP: float = 1.6
## Extra health per wave after the first boss, compounding.
const TOUGHER: float = 1.08
## What slows, stuns, pushes and the surprise box lose per wave after the first boss.
const GRIP_LOSS: float = 0.04
## No more toys than this stand on the rug: late play is about which ones, not about how many, and
## thirty of them on top of each other cannot be read.
const MOST_TOYS: int = 12
## Two finished toys of a kind can be joined into one (TdJoin): it gets this much of a toy stronger
## for every toy in it and reaches further.
const JOIN_POWER: float = 0.8
const JOIN_REACH: float = 0.2
const MAX_JOINED: int = 3
## A finished toy can be wound tighter with the coins that would lie idle: every turn makes it
## this much stronger and the next one dearer.
const TURN_POWER: float = 0.1
const TURN_COST: int = 150
const TURN_DEARER: int = 75
const MAX_TURNS: int = 10
## Waves of the normal run that come back after the first boss.
const _LATE: PackedInt32Array = [17, 14, 19, 15, 18, 16]


## The normal wave an endless wave is made of.
static func source_wave(wave: int) -> int:
	if wave < FIRST_BOSS:
		return roundi(1.4 + WAVE_STEP * float(wave))
	return _LATE[(wave - FIRST_BOSS) % _LATE.size()]


static func groups(wave: int, room: int) -> Array:
	if wave < 1:
		return []
	var base: Array = WaveTable.plain(source_wave(wave), room)
	if wave < FIRST_BOSS:
		return base
	var result: Array = WaveTable.scaled(base, minf(_bug_share(wave), MOST_BUGS))
	if wave % BOSS_EVERY == 0:
		@warning_ignore("integer_division")
		var bosses: int = 1 + (wave - FIRST_BOSS) / MORE_BOSSES_EVERY
		result.push_front([WaveTable.boss_of(room), bosses, 6.0, 2.0, 0])
	return result


## The curve of the normal run in longer steps and without an end.
static func hp_scale(wave: int, room: int) -> float:
	var extra: float = pow(TOUGHER, float(maxi(wave - FIRST_BOSS, 0)))
	return (
		WaveTable.hp_at(1.0 + WAVE_STEP * float(wave), room)
		* extra
		* maxf(_bug_share(wave) / MOST_BUGS, 1.0)
	)


## What a finished toy does with these turns and the toys that were joined to it, 1 for none.
static func power(turns: int, joined: int) -> float:
	return 1.0 + TURN_POWER * float(turns) + JOIN_POWER * float(joined)


## Price of the next turn of a finished toy, 0 when it has them all.
static func turn_cost(turns: int) -> int:
	return TURN_COST + TURN_DEARER * turns if turns < MAX_TURNS else 0


static func _bug_share(wave: int) -> float:
	return 1.0 + MORE_BUGS * float(maxi(wave - FIRST_BOSS, 0))


static func grip(wave: int) -> float:
	return clampf(1.0 - GRIP_LOSS * float(wave - FIRST_BOSS), 0.0, 1.0)


static func speed_scale(wave: int) -> float:
	return minf(1.0 + FASTER * float(maxi(wave - FIRST_BOSS, 0)), FASTEST)


static func clear_bonus(wave: int) -> int:
	return WaveTable.clear_bonus(mini(wave * 2, 30))


static func bricks_after(wave: int) -> int:
	return BRICKS_PER_WAVE if wave + 1 < ONE_BRICK_FROM else 1


static func belts_turned(wave: int) -> bool:
	@warning_ignore("integer_division")
	return ((maxi(wave, 1) - 1) / BELTS_TURN_EVERY) % 2 == 1
