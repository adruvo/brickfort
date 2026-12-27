class_name RunRules
extends RefCounted
## All rules of one run put together (Rule): what stands before the first wave is brought by
## WavePlan (ladder, twists, parcel, keepsake), the stickers come on top while it is played. The sim
## asks for a kind of rule and never where it came from.

## The most a counted condition gives: long steps, lost lives.
const MOST: Dictionary[int, int] = {
	Rule.When.PER_LONG_STEP: 40,
	Rule.When.PER_LOST_LIFE: 15,
}

## Lives lost so far, set by the sim before every wave.
var lost_lives: int = 0
## Rules that ask for something: about a toy and about who is hit. TdSpots and TdHurt judge them.
var spots: Array[Array] = []
var hits: Array[Array] = []

var _totals: PackedFloat64Array = PackedFloat64Array()


func _init() -> void:
	_totals.resize(Rule.COUNT)
	for kind: int in Rule.COUNT:
		_totals[kind] = Rule.neutral(kind)


static func of_list(rules: Array) -> RunRules:
	var result: RunRules = RunRules.new()
	result.add(rules)
	return result


func add(rules: Array) -> void:
	for rule: Array in rules:
		var kind: int = rule[0]
		if kind == Rule.Kind.HIT:
			hits.append(rule)
		elif rule.size() > 2:
			spots.append(rule)
		else:
			var value: float = rule[1]
			_totals[kind] = Rule.joined(kind, _totals[kind], value)


func add_sticker(sticker: int) -> void:
	add(StickerCatalog.rules(sticker))


func of(kind: Rule.Kind) -> float:
	return _totals[kind]


func number(kind: Rule.Kind) -> int:
	return roundi(_totals[kind])


func on(kind: Rule.Kind) -> bool:
	return _totals[kind] != 0.0


## Does it happen now, when a rule says "every so many"?
func every(kind: Rule.Kind, count: int) -> bool:
	var many: int = roundi(_totals[kind])
	return many > 0 and count % many == 0


## A number that some rules hold down.
func at_most(kind: Rule.Kind, usual: int) -> int:
	return mini(usual, number(kind)) if on(kind) else usual


## Coins for a brick that is passed on.
func skip_coins() -> int:
	return TdSim.SKIP_COINS + number(Rule.Kind.SKIP_COINS)
