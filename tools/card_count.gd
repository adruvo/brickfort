class_name CardCount
extends RefCounted
## What became of the cards in the bot runs of tools/balance.gd: how often each one was taken, what
## it did to the runs that had it, and how alike the evenings of two seeds are.

## Runs with the card and of them won.
var _with: Dictionary[int, Vector2i] = {}
## Won runs that were offered a card and did not take it.
var _passed: Dictionary[int, Vector2i] = {}
var _offered: Array[Vector2i] = []
var _sides: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
## By card and hardness: tried, lives lost, gifts kept, died.
var _tried: Dictionary[Vector2i, Vector4i] = {}
## By card: waves it was played in the runs themselves, lives lost there.
var _lost: Dictionary[int, Vector2i] = {}
var _runs: Vector2i = Vector2i.ZERO
var _doors: Vector2i = Vector2i.ZERO


func count(results: Array[Dictionary]) -> void:
	_offered.resize(CardCatalog.COUNT)
	for result: Dictionary in results:
		var bot: TdBotCards = result["cards"]
		var won: int = int(is_same(result["won"], true))
		_runs += Vector2i(1, won)
		_doors += bot.doors
		var seen: Dictionary[int, bool] = {}
		var after: PackedInt32Array = result["after"]
		for one: Vector2i in bot.played:
			seen[one.y] = true
			if one.x >= 2 and one.x <= after.size():
				var gone: int = clampi(after[one.x - 2] - after[one.x - 1], 0, 20)
				_lost[one.y] = _lost.get(one.y, Vector2i.ZERO) + Vector2i(1, gone)
		for card: int in seen:
			_with[card] = _with.get(card, Vector2i.ZERO) + Vector2i(1, won)
		for card: int in CardCatalog.COUNT:
			_offered[card] += bot.offered[card]
			if bot.offered[card].x > bot.offered[card].y and not seen.has(card):
				_passed[card] = _passed.get(card, Vector2i.ZERO) + Vector2i(1, won)
		for side: int in 2:
			_sides[side] += bot.sides[side]
		for one: PackedInt32Array in bot.tried:
			var key: Vector2i = Vector2i(one[0], one[1])
			_tried[key] = (
				_tried.get(key, Vector4i.ZERO) + Vector4i(1, clampi(one[2], 0, 20), one[3], one[4])
			)


func print_all() -> void:
	print("-- cards: runs %d, won %d%%" % [_runs.x, _share(_runs)])
	print("   hard card taken %d%%, easy card %d%%" % [_turned(_sides[0]), _turned(_sides[1])])
	print("   two doors: a hole shut in %d%% of %d waves" % [_share(_doors), _doors.x])
	for card: int in CardCatalog.COUNT:
		var line: String = "   %-11s" % CardCatalog.IDS[card]
		var had: Vector2i = _with.get(card, Vector2i.ZERO)
		var passed: Vector2i = _passed.get(card, Vector2i.ZERO)
		line += " taken %3d%% of %4d" % [_turned(_offered[card]), _offered[card].x]
		line += (
			"  won with %3d%% of %4d, passed %3d%% of %4d"
			% [_share(had), had.x, _share(passed), passed.x]
		)
		var lost: Vector2i = _lost.get(card, Vector2i.ZERO)
		line += "  | in play lost %.2f" % (float(lost.y) / float(maxi(lost.x, 1)))
		for hard: int in 2:
			var tried: Vector4i = _tried.get(Vector2i(card, hard), Vector4i.ZERO)
			var times: float = float(maxi(tried.x, 1))
			line += (
				"  | %s lost %.1f kept %d%% died %d%%"
				% [
					"hard" if hard == 1 else "easy",
					float(tried.y) / times,
					roundi(100.0 * float(tried.z) / times),
					roundi(100.0 * float(tried.w) / times)
				]
			)
		print(line)
	_print_likeness()


## How much two evenings have in common: the same crowd or card in the same wave, and anywhere.
func _print_likeness() -> void:
	for room: int in RoomCatalog.COUNT:
		var same_place: float = 0.0
		var anywhere: float = 0.0
		var worst: int = 0
		var pairs: int = 0
		var hands: Array[Array] = []
		for run_seed: int in range(1000, 1024):
			hands.append(hand_of(room, run_seed))
		for a: int in hands.size():
			for b: int in a:
				var here: int = 0
				var there: int = 0
				for wave: int in hands[a].size():
					here += 1 if hands[a][wave] == hands[b][wave] else 0
					there += int(hands[b].has(hands[a][wave]))
				same_place += float(here)
				anywhere += float(there)
				worst = maxi(worst, there)
				pairs += 1
		var waves: float = float(pairs * hands[0].size())
		print(
			(
				"   %-8s two runs share %d%% of the late waves in place, %d%% anywhere, %d of 13 at most"
				% [
					RoomCatalog.IDS[room],
					roundi(100.0 * same_place / waves),
					roundi(100.0 * anywhere / waves),
					worst,
				]
			)
		)


## What comes in waves 7 to 19 of a won room, as words, with the picks of a coin.
static func hand_of(room: int, run_seed: int) -> Array[String]:
	var plan: WavePlan = WavePlan.create(room, 0)
	var evening: Evening = Evening.deal(plan, run_seed, true)
	var rng: SimRng = SimRng.new(run_seed)
	var hand: Array[String] = []
	for wave: int in range(Evening.FIRST_WAVE, Evening.LAST_WAVE + 1):
		if evening.is_open(wave):
			evening.pick(wave, rng.range_int(0, 1))
		var card: WaveCard = evening.card(wave)
		if card.card == CardCatalog.Card.CROWD:
			hand.append("%d %d" % [card.room, card.row])
		else:
			hand.append(CardCatalog.IDS[card.card])
	return hand


## The cards of a run by wave, the hard ones with a mark: " 8:queue! 10:weaver".
static func words(sim: TdSim, bot: TdBotCards) -> String:
	var line: String = ""
	for one: Vector2i in bot.played:
		var played: WaveCard = sim.plan.evening.card(one.x)
		var who: String = CardCatalog.IDS[one.y]
		if one.y == CardCatalog.Card.CROWD:
			who = "%s%d" % [RoomCatalog.IDS[played.room].left(2), played.row]
		line += " %d:%s%s" % [one.x, who, "!" if played.hard else ""]
	return line


static func _share(runs: Vector2i) -> int:
	return roundi(100.0 * float(runs.y) / float(maxi(runs.x, 1)))


static func _turned(taken: Vector2i) -> int:
	return _share(taken)
