class_name TdDares
extends RefCounted
## The dare before the wave that comes next (DareCatalog): what is on the table, whether the player
## took it, and what is paid when the wave is over. A dare that was taken acts through WavePlan and
## RunMods, where the other rules of a wave are.

## DareCatalog.Dare and Gift on the table, NONE when there is nothing.
var offer: int = DareCatalog.NONE
var gift: int = DareCatalog.Gift.COINS
var taken: bool = false
## A bug of the wave got in: the gift is gone.
var failed: bool = false
## Dares of this run that were taken and kept.
var kept: int = 0
## What the last wave paid: the dare, its gift and how much of it. No dare (NONE) when none was
## taken, nothing (0) when it was lost.
var paid: Vector3i = Vector3i(DareCatalog.NONE, 0, 0)


## What is on the table before the wave of the sim. Nothing in a run without dares.
func deal(sim: TdSim) -> void:
	_let_go(sim)
	offer = DareCatalog.NONE
	taken = false
	failed = false
	if sim.setup.dares:
		var dealt: Vector2i = DareCatalog.of_wave(sim.plan, sim.run_seed, sim.wave)
		offer = dealt.x
		gift = dealt.y


func is_open(sim: TdSim) -> bool:
	return sim.phase == TdSim.Phase.BUILD and offer != DareCatalog.NONE


## Takes the dare or puts it back. Free until the wave starts.
func take(sim: TdSim, on: bool) -> bool:
	if not is_open(sim) or on == taken:
		return false
	taken = on
	if on:
		sim.plan.dare = offer
		if offer == DareCatalog.Dare.SHORT_ARMS:
			sim.mods.dared_reach = DareCatalog.SHORT_ARMS_CELLS
			sim.combat.refresh()
		_send_to_rest(sim)
	else:
		_let_go(sim)
	return true


## The wave starts: toys may have been bought or sold since the dare was taken.
func begin(sim: TdSim) -> void:
	if taken:
		_send_to_rest(sim)


## The number in the words of the dare on the table.
func number(sim: TdSim) -> int:
	if offer == DareCatalog.Dare.HANDS_OFF:
		return DareCatalog.resting(sim.combat.towers.size())
	return DareCatalog.percent(offer)


## The coins of the wave are lost with a dare that was not kept.
func costs_the_wave() -> bool:
	return taken and failed


## How much the gift is worth in this run.
func amount(sim: TdSim) -> int:
	var one: int = DareCatalog.amount(offer, gift, sim.wave)
	if sim.setup.keepsake == KeepsakeCatalog.Keepsake.KEY and gift != DareCatalog.Gift.STICKER:
		return one * KeepsakeCatalog.KEY_GIFTS
	return one


## What the wave costs when it starts without the dare: only the skeleton key asks for it.
func fee(sim: TdSim) -> int:
	if offer == DareCatalog.NONE or taken:
		return 0
	return KeepsakeCatalog.KEY_FEE if sim.setup.keepsake == KeepsakeCatalog.Keepsake.KEY else 0


## Counts a wave that was cleared and says what it pays. Call before the sim goes on to the next.
func settle(sim: TdSim) -> void:
	paid = Vector3i(DareCatalog.NONE, 0, 0)
	if not taken:
		return
	paid = Vector3i(offer, gift, 0 if failed else amount(sim))
	kept += 0 if failed else 1


## The gift of a dare that was kept.
func pay(sim: TdSim) -> void:
	settle(sim)
	var many: int = paid.z
	if many <= 0:
		return
	match paid.y:
		DareCatalog.Gift.COINS:
			sim._earn(many)
		DareCatalog.Gift.BRICK:
			sim.brick_picks += many
		DareCatalog.Gift.LIVES:
			sim.lives += many
		DareCatalog.Gift.STICKER:
			if sim.sticker_offer.is_empty():
				sim._roll_stickers()


func to_dict() -> Dictionary:
	return {"taken": taken, "kept": kept}


func load_dict(sim: TdSim, data: Dictionary) -> void:
	kept = maxi(SimJson.int_of(data.get("kept")), 0)
	deal(sim)
	if is_same(data.get("taken"), true):
		take(sim, true)


func _send_to_rest(sim: TdSim) -> void:
	if offer == DareCatalog.Dare.HANDS_OFF:
		sim.combat.rest(DareCatalog.resting(sim.combat.towers.size()))


func _let_go(sim: TdSim) -> void:
	sim.plan.dare = DareCatalog.NONE
	sim.combat.rest(0)
	if sim.mods.dared_reach != 0.0:
		sim.mods.dared_reach = 0.0
		sim.combat.refresh()
