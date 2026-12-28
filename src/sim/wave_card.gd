class_name WaveCard
extends RefCounted
## One dealt card: what comes in a wave instead of the row of the table. The crowd is a row of the
## table too, made as heavy as the wave it stands for.

const ANT: int = EnemyCatalog.Kind.ANT
const BEETLE: int = EnemyCatalog.Kind.BEETLE
const SNAIL: int = EnemyCatalog.Kind.SNAIL
const ROACH: int = EnemyCatalog.Kind.ROACH
## No card has more bugs than this, whatever the budget says: more are only a heap.
const MOST_BUGS: int = 110

## CardCatalog.Card.
var card: int = CardCatalog.Card.CROWD
## The row of WaveTable its crowd is made of. Row 0: the wave as it would come without a card.
var room: int = RoomCatalog.Room.BEDROOM
var row: int = 0
## The hole the bugs of a card come from that is about one way.
var door: int = 0
## The hard one of a choice.
var hard: bool = false
## CardCatalog.Gift and how much of it.
var gift: int = CardCatalog.Gift.NONE
var many: int = 0
## A bug from after the ending that takes a part of the crowd (LateCatalog), -1 for none.
var late: int = -1
## The hole the player shut for this wave (CardCatalog.Card.TWO_DOORS), -1 for none. Set it with
## shut_hole().
var shut: int = -1

## The rows once they are made: the HUD asks for them in every frame.
var _rows: Array = []
## 1 with full first waves, 0 without, -1 when they have to be made.
var _rows_full: int = -1


static func crowd(from_room: int, from_row: int) -> WaveCard:
	var dealt: WaveCard = WaveCard.new()
	dealt.room = from_room
	dealt.row = from_row
	return dealt


static func special(of: int, base: WaveCard, from_door: int) -> WaveCard:
	var dealt: WaveCard = crowd(base.room, base.row)
	dealt.card = of
	dealt.door = from_door
	return dealt


## Everybody comes out of the other hole then. -1 opens both again.
func shut_hole(hole: int) -> void:
	shut = hole
	_rows_full = -1


## What the card changes in its wave (Rule).
func rules() -> Array:
	var result: Array = CardCatalog.rules(card)
	return result + CardCatalog.HARD if hard else result


## Does the ladder open the second hole for this card too (Rule.Kind.OPEN_DOORS_FROM)?
func may_split() -> bool:
	return (
		shut < 0
		and not (
			[
				CardCatalog.Card.PARADE,
				CardCatalog.Card.QUEUE,
				CardCatalog.Card.LOCKSMITH,
				CardCatalog.Card.WEAVER,
				CardCatalog.Card.SEXTON,
			]
			. has(card)
		)
	)


## Who comes, as rows of WaveTable. base: the row this card stands for, its weight is the budget.
## full: see WaveTable.row().
func groups(base: Array, full: bool = false) -> Array:
	if _rows_full != int(full):
		_rows = _made(base, full)
		_rows_full = int(full)
	return _rows


func _made(base: Array, full: bool) -> Array:
	var budget: float = WaveTable.weight(base)
	var others: Array = base if row == 0 else WaveTable.row(row, room, full)
	var share: float = budget * CardCatalog.CROWD[card] / maxf(WaveTable.weight(others), 1.0)
	others = WaveTable.scaled(others, share)
	if late >= 0:
		var part: float = budget * CardCatalog.CROWD[card] * LateCatalog.SHARE
		others = WaveTable.scaled(others, 1.0 - LateCatalog.SHARE)
		others += [_line(late, part, 12.0, 2.5, door)]
	var rows: Array = others
	match card:
		CardCatalog.Card.PARADE:
			rows = [
				_line(ANT, budget * 0.85, 14.0, 0.0, door),
				_line(BEETLE, budget * 0.15, 10.0, 9.0, 1 - door),
				[EnemyCatalog.Kind.DRUMMER, 1, 1.0, 4.0, door],
			]
		CardCatalog.Card.THIEF:
			rows += [[EnemyCatalog.Kind.THIEF, 3, 5.0, 3.0, door]]
		CardCatalog.Card.MOVING_DAY:
			rows = [
				_line(BEETLE, budget * 0.75, 18.0, 0.0, door),
				_line(ANT, budget * 0.25, 12.0, 5.0, 1 - door),
			]
		CardCatalog.Card.MOTHS:
			rows += [[EnemyCatalog.Kind.MOTH, 4, 2.5, 1.5, door]]
		CardCatalog.Card.QUEUE:
			rows = [
				_line(SNAIL, budget * 0.4, 9.0, 0.0, door),
				_line(ROACH, budget * 0.6, 12.0, 6.0, door),
			]
		CardCatalog.Card.TWO_DOORS:
			rows = _halves(others) if shut < 0 else _through(others, 1 - shut)
		CardCatalog.Card.TUNNEL:
			rows += [[EnemyCatalog.Kind.MOLE, 1, 1.0, 0.0, door]]
		CardCatalog.Card.LOCKSMITH:
			rows = _through(others, door) + [[EnemyCatalog.Kind.LOCKSMITH, 1, 1.0, 1.0, door]]
		CardCatalog.Card.WEAVER:
			rows = [[EnemyCatalog.Kind.WEAVER, 1, 1.0, 0.0, door]] + _through(others, door)
		CardCatalog.Card.TWINS:
			var twin: int = EnemyCatalog.Kind.TWIN
			rows += [[twin, 1, 1.0, 2.0, 0], [twin, 1, 1.0, 2.0, 1]]
		CardCatalog.Card.LAMP_MOTH:
			rows += [[EnemyCatalog.Kind.LAMP_MOTH, 1, 1.0, 1.0, door]]
		CardCatalog.Card.MANTIS:
			rows += [[EnemyCatalog.Kind.MANTIS, 1, 1.0, 3.0, door]]
		CardCatalog.Card.SEXTON:
			rows = _through(others, door) + [[EnemyCatalog.Kind.SEXTON, 1, 1.0, 9.0, door]]
	return rows


## As many bugs of a kind as this much of the budget pays for, spread over so many seconds.
static func _line(kind: int, budget: float, seconds: float, delay: float, from: int) -> Array:
	var count: int = clampi(roundi(budget / EnemyCatalog.threat(kind)), 1, MOST_BUGS)
	return [kind, count, seconds / float(count), delay, from]


## Every group out of both holes at the same moment.
static func _halves(rows: Array) -> Array:
	var result: Array = []
	for group: Array in rows:
		var count: int = group[1]
		var interval: float = group[2]
		@warning_ignore("integer_division")
		var half: int = count / 2
		result.append([group[0], count - half, interval * 2.0, group[3], 0])
		if half > 0:
			result.append([group[0], half, interval * 2.0, group[3], 1])
	return result


static func _through(rows: Array, from: int) -> Array:
	var result: Array = []
	for group: Array in rows:
		result.append([group[0], group[1], group[2], group[3], from])
	return result
