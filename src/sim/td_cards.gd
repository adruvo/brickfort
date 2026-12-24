class_name TdCards
extends RefCounted
## The cards of a run while it is played (docs/cards.md): the table with two of them, the rule of
## the one that is played, and its gift when nobody got into the toy box. Who comes is said by
## Evening.

const NOTHING_PAID: Vector3i = Vector3i(-1, 0, 0)

## The rule of the card of the wave that comes or runs. One that does nothing without a card.
var act: TdAct = TdAct.new()
## A bug of the wave got in: the gift is gone.
var failed: bool = false
## Gifts the player got in this run.
var kept: int = 0
## What the last wave paid: the card, the gift and how much of it, nothing (0) when it was lost.
var paid: Vector3i = NOTHING_PAID

var _guest_came: bool = false


## Puts the card of the wave that comes on the rug, if there is one and it is picked.
func lay(sim: TdSim) -> void:
	sim.combat.dark = PackedByteArray()
	act = TdAct.new()
	_guest_came = false
	failed = false
	var played: WaveCard = sim.plan.evening.card(sim.wave)
	if played != null:
		act = TdAct.of(played)
		act.lay(sim)


## Do two cards wait for the player?
func is_open(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.BUILD and sim.plan.evening.is_open(sim.wave)


## Does a sticker or a card wait to be picked? Nothing can be built before that.
func is_choosing(sim: TdSim) -> bool:
	return sim.needs_sticker() or is_open(sim)


## The two cards before the wave that comes, empty without a choice.
func table(sim: TdSim) -> Array[WaveCard]:
	return sim.plan.evening.table(sim.wave)


## Who comes when the card of this side is taken, with the rules of the step.
func preview(sim: TdSim, side: int) -> Array[Vector2i]:
	var evening: Evening = sim.plan.evening
	var before: Dictionary[int, int] = evening.picks.duplicate()
	evening.picks[sim.wave] = side
	var bugs: Array[Vector2i] = sim.plan.summary(sim.wave)
	evening.picks = before
	return bugs


## A bug of the wave came in. The first one of a guest is told.
func spawned(sim: TdSim, slot: int) -> void:
	act.spawned(sim, slot)
	var enemies: TdEnemies = sim.enemies
	if _guest_came or not EnemyCatalog.is_guest(enemies.kind[slot]):
		return
	_guest_came = true
	var who: float = float(act.card.card)
	sim.events.push(TdEvents.Kind.GUEST_IN, who, enemies.x[slot], enemies.y[slot])


## Takes the card of this side (0 or 1). There is no way back: the next wave is known now.
func pick(sim: TdSim, side: int) -> bool:
	if not is_open(sim) or not sim.plan.evening.pick(sim.wave, side):
		return false
	lay(sim)
	return true


## May the player shut one of the two holes now? Only the card with two doors allows it, for half of
## its gift.
func can_shut(sim: TdSim) -> bool:
	if sim.phase != TdSim.Phase.BUILD or act.card == null:
		return false
	return act.card.card == CardCatalog.Card.TWO_DOORS


## The hole that is shut in the wave that comes or runs, -1 for none.
func shut_hole() -> int:
	return act.card.shut if act.card != null else -1


## Shuts a hole, or opens both with -1. As often as the player likes until the wave starts.
func shut(sim: TdSim, hole: int) -> bool:
	if not can_shut(sim) or hole < -1 or hole >= TdGrid.ENTRY_COUNT:
		return false
	act.card.shut_hole(hole)
	return true


## How much of its gift a card gives in this run.
static func amount(sim: TdSim, card: WaveCard) -> int:
	@warning_ignore("integer_division")
	var many: int = card.many if card.shut < 0 else maxi(card.many / 2, mini(card.many, 1))
	if sim.setup.keepsake == KeepsakeCatalog.Keepsake.KEY:
		return many * KeepsakeCatalog.KEY_GIFTS
	return many


## What a wave without a gift costs: only the skeleton key asks for it.
static func fee(sim: TdSim) -> int:
	if sim.setup.keepsake != KeepsakeCatalog.Keepsake.KEY:
		return 0
	var played: WaveCard = sim.plan.evening.card(sim.wave)
	return KeepsakeCatalog.KEY_FEE if played == null or played.many == 0 else 0


## Pays the gift of the wave that was cleared, or says that it was lost.
func pay(sim: TdSim) -> void:
	paid = NOTHING_PAID
	var played: WaveCard = sim.plan.evening.card(sim.wave)
	if played == null or played.many == 0:
		return
	var many: int = 0 if failed else amount(sim, played)
	paid = Vector3i(played.card, played.gift, many)
	if many == 0:
		return
	kept += 1
	match played.gift:
		CardCatalog.Gift.COINS:
			sim._earn(many)
		CardCatalog.Gift.BRICKS:
			sim.brick_picks += many
		CardCatalog.Gift.LIVES:
			sim.lives += many


func to_dict(sim: TdSim) -> Dictionary:
	return {"picks": sim.plan.evening.to_list(), "kept": kept, "shut": shut_hole()}


func load_dict(sim: TdSim, data: Dictionary) -> void:
	kept = maxi(SimJson.int_of(data.get("kept")), 0)
	sim.plan.evening.load_list(SimJson.array_of(data.get("picks")))
	lay(sim)
	var hole: int = SimJson.int_of(data.get("shut", -1))
	if act.card != null and act.card.card == CardCatalog.Card.TWO_DOORS:
		act.card.shut_hole(clampi(hole, -1, TdGrid.ENTRY_COUNT - 1))
