class_name TdBotCards
extends RefCounted
## How a bot picks one of the two cards before a wave (TdCards), and what came of it, for the
## balance report. Four tastes, so that no card is only good for one of them:
## JUDGE   plays the wave with either card on a copy of the run and takes the one that ends better.
##         Nobody judges that well, but a careful player comes close to it.
## BLIND   flips a coin. GREEDY takes the greater gift, TIMID the easier card.
## With two doors the judge tries it with both open and with either one shut, the coin decides, the
## timid one shuts the hole with the shorter way and the greedy one none.

enum Taste { JUDGE, BLIND, GREEDY, TIMID }

# What the judge thinks a gift or a lost toy is worth, in coins.
const BRICK_WORTH: float = 75.0
const LIFE_WORTH: float = 26.0
## A life is worth more the fewer are left: twice as much at so many.
const FEW_LIVES: float = 8.0
const DEAD: float = -100000.0
const MOST_TICKS: int = 9000

var taste: Taste = Taste.BLIND
## The holes are somebody else's choice: the bot that plays a copy for the judge leaves them.
var leaves_holes: bool = false
## By CardCatalog.Card and by side (hard first): [offered, taken].
var offered: Array[Vector2i] = []
## The same for the hard (0) and the easy (1) card of a table.
var sides: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
## What the judge saw, one entry for every card it tried: [card, hard, lives lost, gift kept, died].
var tried: Array[PackedInt32Array] = []
## Waves with two doors, and in how many of them a hole was shut.
var doors: Vector2i = Vector2i.ZERO
## Cards of the run in the order they were played, guests and crowds too: [wave, card].
var played: Array[Vector2i] = []

var _rng: SimRng


func _init(seed_value: int = 1, of_taste: Taste = Taste.BLIND) -> void:
	_rng = SimRng.new(seed_value * 31 + 7)
	taste = of_taste
	offered.resize(CardCatalog.COUNT)


func pick(bot: TdBot, sim: TdSim) -> void:
	if sim.cards.is_open(sim):
		var table: Array[WaveCard] = sim.cards.table(sim)
		var side: int = _choose(bot, sim, table)
		for index: int in table.size():
			var one: Vector2i = Vector2i(1, int(index == side))
			offered[table[index].card] += one
			sides[0 if table[index].hard else 1] += one
		sim.cards.pick(sim, side)
	if sim.cards.can_shut(sim) and not leaves_holes:
		sim.cards.shut(sim, _hole(bot, sim))
		doors += Vector2i(1, int(sim.cards.shut_hole() >= 0))
	var card: WaveCard = sim.plan.evening.card(sim.wave)
	if card != null:
		played.append(Vector2i(sim.wave, card.card))


func _choose(bot: TdBot, sim: TdSim, table: Array[WaveCard]) -> int:
	match taste:
		Taste.GREEDY:
			return 0 if table[0].hard else 1
		Taste.TIMID:
			return 1 if table[0].hard else 0
		Taste.JUDGE:
			var first: float = _best_worth(bot, sim, 0, table[0])
			var second: float = _best_worth(bot, sim, 1, table[1])
			if is_equal_approx(first, second):
				return _rng.range_int(0, 1)
			return 0 if first > second else 1
	return _rng.range_int(0, 1)


## The hole to shut, -1 for none.
func _hole(bot: TdBot, sim: TdSim) -> int:
	match taste:
		Taste.GREEDY:
			return -1
		Taste.TIMID:
			return 0 if sim.grid.path_length(0) < sim.grid.path_length(1) else 1
		Taste.JUDGE:
			var best: int = -1
			var most: float = _worth(bot, sim, -1)
			for hole: int in TdGrid.ENTRY_COUNT:
				var worth: float = _worth(bot, sim, -1, hole)
				if worth > most:
					most = worth
					best = hole
			return best
	return _rng.range_int(0, TdGrid.ENTRY_COUNT) - 1


## A card with two doors is worth what its best way is worth.
func _best_worth(bot: TdBot, sim: TdSim, side: int, card: WaveCard) -> float:
	var most: float = _worth(bot, sim, side)
	if card.card == CardCatalog.Card.TWO_DOORS:
		for hole: int in TdGrid.ENTRY_COUNT:
			most = maxf(most, _worth(bot, sim, side, hole))
	return most


## How the wave ends with this card, in coins. side -1: the card is picked already. hole: this one
## is shut.
func _worth(bot: TdBot, sim: TdSim, side: int, hole: int = -1) -> float:
	var copy: TdSim = TdSim.from_dict(sim.to_dict())
	if copy == null or (side >= 0 and not copy.cards.pick(copy, side)):
		return DEAD
	copy.cards.shut(copy, hole)
	var card: WaveCard = copy.plan.evening.card(copy.wave)
	var hand: TdBot = bot.twin()
	hand.cards.leaves_holes = true
	hand.play_build(copy)
	var lives: int = copy.lives
	var coins: int = copy.coins_earned
	copy.start_wave()
	var end: int = copy.ticks + MOST_TICKS
	while copy.phase == TdSim.Phase.WAVE and copy.ticks < end:
		if hand.flicks:
			hand.play_wave(copy)
		copy.step()
		copy.events.clear()
	var died: bool = copy.phase != TdSim.Phase.BUILD
	var kept: bool = copy.cards.paid.z > 0
	var gained: int = copy.lives - lives
	if card.gift == CardCatalog.Gift.LIVES and kept:
		gained -= copy.cards.paid.z
	if side >= 0 and hole < 0:
		tried.append(PackedInt32Array([card.card, int(card.hard), -gained, int(kept), int(died)]))
	if died:
		return DEAD
	var worth: float = float(copy.coins_earned - coins)
	worth += float(copy.brick_picks) * BRICK_WORTH
	return worth + float(copy.lives - lives) * LIFE_WORTH * (1.0 + FEW_LIVES / float(copy.lives))
