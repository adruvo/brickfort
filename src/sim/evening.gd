class_name Evening
extends RefCounted
## The cards of one run (docs/cards.md): which wave of the table is replaced by what, the tables
## with two cards, and what the player picked. Everything but the picks follows from the seed, the
## room and the step, with a random stream of its own: everybody who plays the same run has the
## same cards, and a run without an evening is not changed by them.

enum Mode { RUN, NIGHT, ENDLESS }

const FIRST_WAVE: int = 7
const LAST_WAVE: int = 19
## Before these waves two cards lie on the table.
const CHOICES: PackedInt32Array = [8, 11, 14, 17]
const GUEST_WAVES: PackedInt32Array = [10, 13]
## Where a second one comes on the high steps of the ladder.
const SECOND_GUEST_WAVE: int = 16
## Rows of the room next door among the crowds of a run.
const FROM_NEXT_DOOR: int = 4
## A crowd is played at most this many waves before or after its own place: early rows have one or
## two kinds of bugs, late ones four.
const FAR: int = 7
## In a long night there is one choice in every room, before this wave.
const NIGHT_CHOICE: int = 5
## In an endless run there is one before every so many waves, but never before a boss.
const ENDLESS_EVERY: int = 4
## Early waves of a room that was won come from next door this often.
const CHANGED_LESSON: float = 0.5
## In a room that was begun but never won so many of them do, and never the same ones as before.
const SECOND_START: int = 3
## In a room that was never won a run has one hard card, before one of these waves. All other tables
## have two plain ones.
const FIRST_HARD: PackedInt32Array = [14, 17]
## Health of the dealt waves in a room that was never won: somebody who still learns the toys has
## enough to do with bugs that come in another order every time. By room: the pipe of the bathroom
## takes away the detour that a new player relies on.
const NEW_ROOM: PackedFloat32Array = [0.75, 0.75, 0.65, 0.75, 0.65, 0.75]

var mode: Mode = Mode.RUN
## Wave to the side (0 or 1) the player took.
var picks: Dictionary[int, int] = {}

var _seed: int = 0
var _leg: int = 0
var _night: int = 1
var _eases: bool = false
var _ease: float = 1.0
var _dealt: Dictionary[int, WaveCard] = {}
var _tables: Dictionary[int, Array] = {}


## knows_room: the lessons of the room were learned, so the first waves may change too. saw_room:
## they were at least seen once.
static func deal(
	plan: WavePlan, run_seed: int, knows_room: bool, saw_room: bool = false
) -> Evening:
	var evening: Evening = Evening.new()
	if plan.is_puzzle():
		return evening
	evening._seed = run_seed
	var night: NightPlan = plan as NightPlan
	if night != null:
		evening.mode = Mode.NIGHT
		evening._seed = night.night_seed
		evening._leg = night.step()
		evening._night = night.night
		evening._seat(night)
	elif plan.endless:
		evening.mode = Mode.ENDLESS
	else:
		evening._eases = not knows_room
		evening._ease = 1.0 if knows_room else NEW_ROOM[plan.room]
		evening._deal_run(plan, knows_room)
		if saw_room and not knows_room:
			evening._second_start(plan.room)
	return evening


## A guest nobody has met comes into a long night with its card, for its rule and its words.
func _seat(night: NightPlan) -> void:
	if EnemyCatalog.is_guest(night.stranger) and night.leg == night.stranger_leg():
		var theirs: int = CardCatalog.STAR.find(night.stranger)
		var crowd: WaveCard = WaveCard.crowd(night.room, 0)
		_dealt[NightCatalog.STRANGER_WAVE] = WaveCard.special(theirs, crowd, 0)


## Is this a room that was never won? Then it is dealt more gently, and it moves only once.
func eases() -> bool:
	return _eases


## The two cards before this wave, empty when there is no choice.
func table(wave: int) -> Array[WaveCard]:
	if not _tables.has(wave):
		var cards: Array[WaveCard] = []
		if mode == Mode.NIGHT and wave == NIGHT_CHOICE:
			cards = _night_table()
		elif mode == Mode.ENDLESS and _is_endless_choice(wave):
			cards = _endless_table(wave)
		_tables[wave] = cards
	var found: Array[WaveCard] = []
	found.assign(_tables[wave])
	return found


## Does the player still have to pick a card for this wave?
func is_open(wave: int) -> bool:
	return not picks.has(wave) and not table(wave).is_empty()


## What comes in this wave, null for the row of the table: always so while the choice is open.
func card(wave: int) -> WaveCard:
	if picks.has(wave):
		return table(wave)[picks[wave]]
	return _dealt.get(wave)


## More or less health of the bugs of a wave because of its card.
func health(wave: int) -> float:
	var played: WaveCard = card(wave)
	if played == null:
		return 1.0
	return RunRules.of_list(played.rules()).of(Rule.Kind.BUG_HP) * _ease


## A number that changes when another card is played in this wave, 0 without one: for views that
## keep what they showed.
func mark(wave: int) -> int:
	var played: WaveCard = card(wave)
	if played == null:
		return 0
	return ((played.shut + 1) * 100 + played.card) * 1000 + played.room * 100 + played.row + 1


func pick(wave: int, side: int) -> bool:
	if not is_open(wave) or side < 0 or side > 1:
		return false
	picks[wave] = side
	return true


## The guest of the run and its wave, (-1, 0) without one.
func guest() -> Vector2i:
	for wave: int in _dealt:
		if CardCatalog.is_guest(_dealt[wave].card):
			return Vector2i(_dealt[wave].card, wave)
	return Vector2i(-1, 0)


func _deal_run(plan: WavePlan, knows_room: bool) -> void:
	var room: int = plan.room
	var rules: RunRules = plan.rules()
	var text: String = "evening-%d-%s-%d" % [_seed, RoomCatalog.IDS[room], plan.rung]
	var rng: SimRng = SimRng.new(SimRng.seed_from_string(text))
	var guests: Array[int] = _guests(plan.late)
	var guest_card: int = guests[rng.pick_index(guests.size())]
	if EnemyCatalog.is_guest(LateCatalog.newest(plan.late)):
		guest_card = guests[-1]
	var guest_wave: int = GUEST_WAVES[rng.pick_index(GUEST_WAVES.size())]
	if rules.on(Rule.Kind.BOSS_IN_WAVE):
		guest_wave = GUEST_WAVES[-1]
	var crowds: Array[WaveCard] = _crowds(room, rng)
	var specials: Array[int] = CardCatalog.SPECIALS.duplicate()
	var second: int = SECOND_GUEST_WAVE if rules.on(Rule.Kind.SECOND_GUEST) else 0
	var other: int = guests[(guests.find(guest_card) + 1) % guests.size()]
	var moth: int = CardCatalog.Card.LAMP_MOTH
	if guest_card == moth or (second > 0 and other == moth):
		specials.erase(CardCatalog.Card.LIGHTS_OUT)
	rng.shuffle(specials)
	# Two tables with two special cards, two where one of them is only a crowd.
	var plain: Array[int] = [0, 0, 1, 1]
	rng.shuffle(plain)
	if rules.on(Rule.Kind.ONLY_SPECIAL_CARDS):
		plain.fill(0)
		# One short without the lights: the first one comes back on the last table.
		if specials.size() < 2 * CHOICES.size():
			specials.append(specials[0])
	var only_hard: int = 0 if knows_room else FIRST_HARD[rng.pick_index(FIRST_HARD.size())]
	for index: int in CHOICES.size():
		var wave: int = CHOICES[index]
		var cards: Array[WaveCard] = _lay(specials, plain[index] != 0, crowds, wave, room, rng)
		var hard: int = rng.range_int(0, 1)
		_give_gifts(cards, wave, hard if only_hard in [0, wave] else -1, rng)
		if rules.on(Rule.Kind.PLAIN_CARDS_GIVE_NOTHING):
			cards[1 - hard].many = 0
		_tables[wave] = _in_order(cards)
	for wave: int in range(FIRST_WAVE, LAST_WAVE + 1):
		if CHOICES.has(wave):
			continue
		var crowd: WaveCard = _take(crowds, wave, room)
		if wave == guest_wave:
			crowd = WaveCard.special(guest_card, crowd, rng.range_int(0, 1))
		elif wave == second:
			crowd = WaveCard.special(other, crowd, rng.range_int(0, 1))
		_dealt[wave] = crowd
	_let_late_in(plan.late, rng.range_int(0, 1) if plan.late > 0 else 0)
	if not knows_room:
		return
	for wave: int in range(2, FIRST_WAVE):
		if rng.chance(CHANGED_LESSON):
			_dealt[wave] = WaveCard.crowd(next_door(room), wave)


## The guests of a run: after the ending the late ones too, the newest last.
static func _guests(late: int) -> Array[int]:
	var cards: Array[int] = CardCatalog.GUESTS.duplicate()
	for kind: int in LateCatalog.come(late, true):
		cards.append(CardCatalog.STAR.find(kind))
	return cards


## After the ending some crowds have a late bug among them. The newest comes half way through the
## night: that is when a run needs somebody new.
func _let_late_in(late: int, from_door: int) -> void:
	var bugs: Array[int] = LateCatalog.come(late, false)
	if bugs.is_empty():
		return
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("late-%d" % _seed))
	var first: bool = true
	for wave: int in range(FIRST_WAVE, LAST_WAVE + 1):
		var crowd: WaveCard = _dealt.get(wave)
		if crowd == null or crowd.card != CardCatalog.Card.CROWD:
			continue
		var debut: bool = first and wave >= LateCatalog.DEBUT
		if debut or rng.chance(LateCatalog.CHANCE):
			var pool: int = bugs.size() - int(first and not debut)
			if pool == 0:
				continue
			crowd.late = bugs[-1] if debut else bugs[rng.pick_index(pool)]
			crowd.door = from_door
			first = first and not debut


## Whoever lost a room does not sit through the same six waves again: bugs from next door come.
func _second_start(room: int) -> void:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("second-%d" % _seed))
	var waves: Array[int] = []
	waves.assign(range(2, FIRST_WAVE))
	rng.shuffle(waves)
	for wave: int in waves.slice(0, SECOND_START):
		_dealt[wave] = WaveCard.crowd(next_door(room), wave)


## Two cards with different gifts for a wave.
func _lay(
	specials: Array[int],
	with_crowd: bool,
	crowds: Array[WaveCard],
	wave: int,
	room: int,
	rng: SimRng
) -> Array[WaveCard]:
	var first: int = specials.pop_front()
	var cards: Array[WaveCard] = [
		WaveCard.special(first, _take(crowds, wave, room), rng.range_int(0, 1))
	]
	var second: int = CardCatalog.Card.CROWD
	if not with_crowd:
		second = specials[0]
		for special: int in specials:
			if CardCatalog.GIFTS[special] != CardCatalog.GIFTS[first]:
				second = special
				break
		specials.erase(second)
	cards.append(WaveCard.special(second, _take(crowds, wave, room), rng.range_int(0, 1)))
	return cards


## The plainer card lies first, where the focus is: nobody gets the hard one by pressing the button
## once too often.
static func _in_order(cards: Array[WaveCard]) -> Array[WaveCard]:
	var crowd_last: bool = cards[1].card == CardCatalog.Card.CROWD and not cards[1].hard
	if cards[0].hard or crowd_last:
		cards.reverse()
	return cards


## hard: the side of the hard card, -1 for none.
func _give_gifts(cards: Array[WaveCard], wave: int, hard: int, rng: SimRng) -> void:
	for index: int in cards.size():
		var dealt: WaveCard = cards[index]
		dealt.hard = index == hard
		dealt.gift = CardCatalog.GIFTS[dealt.card]
		if dealt.gift == CardCatalog.Gift.NONE or (index == 1 and dealt.gift == cards[0].gift):
			var others: Array[int] = [
				CardCatalog.Gift.COINS, CardCatalog.Gift.BRICKS, CardCatalog.Gift.LIVES
			]
			others.erase(CardCatalog.GIFTS[cards[1 - index].card])
			dealt.gift = others[rng.pick_index(others.size())]
		dealt.many = CardCatalog.amount(dealt.gift, wave, dealt.hard)


## The crowds of a run in the order they are looked at: the rows of the room and some of the room
## next door.
func _crowds(room: int, rng: SimRng) -> Array[WaveCard]:
	var result: Array[WaveCard] = []
	var visitors: Array[int] = []
	visitors.assign(range(FIRST_WAVE, LAST_WAVE + 1))
	rng.shuffle(visitors)
	for wave: int in range(FIRST_WAVE, LAST_WAVE + 1):
		result.append(WaveCard.crowd(room, wave))
	for index: int in FROM_NEXT_DOOR:
		result.append(WaveCard.crowd(next_door(room), visitors[index]))
	rng.shuffle(result)
	return result


## The next crowd that fits this wave and is not the one the table has there.
func _take(crowds: Array[WaveCard], wave: int, room: int) -> WaveCard:
	for crowd: WaveCard in crowds:
		if absi(crowd.row - wave) <= FAR and not (crowd.room == room and crowd.row == wave):
			crowds.erase(crowd)
			return crowd
	return crowds.pop_front()


func _night_table() -> Array[WaveCard]:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("night-cards-%d" % _seed))
	var specials: Array[int] = CardCatalog.SPECIALS.duplicate()
	rng.shuffle(specials)
	var as_it_is: WaveCard = WaveCard.new()
	var first: int = specials[_leg]
	var cards: Array[WaveCard] = [WaveCard.special(first, as_it_is, rng.range_int(0, 1))]
	var second: int = CardCatalog.Card.CROWD
	for special: int in specials.slice(NightCatalog.ROOMS):
		if CardCatalog.GIFTS[special] != CardCatalog.GIFTS[first]:
			second = special
	cards.append(WaveCard.special(second, as_it_is, rng.range_int(0, 1)))
	_give_gifts(cards, NightCatalog.from_wave(_night, _leg) + NIGHT_CHOICE - 1, _leg % 2, rng)
	return _in_order(cards)


static func _is_endless_choice(wave: int) -> bool:
	if wave < ENDLESS_EVERY or wave % ENDLESS_EVERY != 0:
		return false
	return wave < EndlessTable.FIRST_BOSS or wave % EndlessTable.BOSS_EVERY != 0


## The wave as it is without a gift, and a special card.
func _endless_table(wave: int) -> Array[WaveCard]:
	var rng: SimRng = SimRng.new(SimRng.seed_from_string("endless-cards-%d" % _seed))
	var specials: Array[int] = CardCatalog.SPECIALS.duplicate()
	@warning_ignore("integer_division")
	var turn: int = wave / ENDLESS_EVERY - 1
	@warning_ignore("integer_division")
	for round_of_all: int in turn / specials.size() + 1:
		rng.shuffle(specials)
	var as_it_is: WaveCard = WaveCard.new()
	var dared: WaveCard = WaveCard.special(
		specials[turn % specials.size()], as_it_is, rng.range_int(0, 1)
	)
	dared.gift = CardCatalog.GIFTS[dared.card]
	dared.many = CardCatalog.amount(dared.gift, wave, true)
	return [as_it_is, dared]


## The room whose bugs come over: the one before this, and the kitchen for the bedroom.
static func next_door(room: int) -> int:
	return room - 1 if room > 0 else RoomCatalog.Room.KITCHEN


## The picks as a list of [wave, side], for the save file.
func to_list() -> Array:
	var result: Array = []
	for wave: int in picks:
		result.append([wave, picks[wave]])
	return result


func load_list(data: Array) -> void:
	for raw: Variant in data:
		var pair: PackedInt32Array = SimJson.packed_ints(raw)
		if pair.size() == 2:
			pick(pair[0], pair[1])
