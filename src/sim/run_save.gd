class_name RunSave
extends RefCounted
## A run of TdSim as a dictionary for the save file. Runs are saved in the build phase only.


static func to_dict(sim: TdSim) -> Dictionary:
	var tower_list: Array[Dictionary] = []
	for tower: TdTower in sim.combat.towers:
		tower_list.append(tower.to_dict())
	var offer_list: Array[Dictionary] = []
	for piece: BrickPiece in sim.brick_offer:
		offer_list.append(piece.to_dict())
	var loose_list: Array[Dictionary] = []
	for loose: LooseBrick in sim.loose:
		loose_list.append(loose.to_dict())
	return {
		"seed": str(sim.run_seed),
		"room": RoomCatalog.IDS[sim.room],
		"rung": sim.rung,
		"plan": sim.plan.to_dict(),
		"picked_one": sim._picked_one,
		"cards": sim.cards.to_dict(sim),
		"stats": sim.combat.stats.to_dict(),
		"rng": str(sim.rng.get_state()),
		"wave": sim.wave,
		"coins": sim.coins,
		"lives": sim.lives,
		"ticks": sim.ticks,
		"kills": sim.enemies.kills,
		"boss_kills": sim.enemies.boss_kills,
		"coins_earned": sim.coins_earned,
		"leaked": Array(sim.enemies.leaked),
		"brick_picks": sim.brick_picks,
		"lifts": sim.lift.used,
		"loose": loose_list,
		"brick_offer": offer_list,
		"sticker_offer": sim.sticker_offer.duplicate(),
		"stickers": Array(sim.stickers),
		"grid": TdRug.to_dict(sim.grid),
		"towers": tower_list,
		"suitcase": sim.suitcase.to_list(),
		"late": sim.calls.to_list(),
		"setup": sim.setup.to_dict(),
	}


## Restores a run saved in its build phase. Returns null when the data is not usable.
static func load(data: Dictionary) -> TdSim:
	if not data.has("seed") or not data.has("grid") or not data.has("wave"):
		return null
	var setup_data: Dictionary = SimJson.dict_of(data.get("setup"))
	# Saves from before the second room have no room and no ladder step: the bedroom.
	var saved_room: int = RoomCatalog.room_of(str(data.get("room", RoomCatalog.IDS[0])))
	if saved_room < 0:
		return null
	var saved_plan: WavePlan = WavePlan.restore(
		saved_room, SimJson.int_of(data.get("rung")), SimJson.dict_of(data.get("plan"))
	)
	var sim: TdSim = TdSim.new(
		SimJson.int_of(data.get("seed")), RunSetup.from_dict(setup_data), 0, 0, saved_plan
	)
	sim.wave = SimJson.int_of(data.get("wave"))
	if sim.wave < 1 or (not sim.plan.endless and sim.wave > sim.plan.last_wave()):
		return null
	sim.waves_cleared = sim.wave - 1
	sim._lay_floor()
	if not TdRug.load_dict(sim.grid, SimJson.dict_of(data.get("grid"))):
		return null
	sim._picked_one = is_same(data.get("picked_one"), true)
	sim.rng.set_state(SimJson.int_of(data.get("rng")))
	sim.coins = maxi(SimJson.int_of(data.get("coins")), 0)
	sim.lives = maxi(SimJson.int_of(data.get("lives")), 1)
	sim.ticks = maxi(SimJson.int_of(data.get("ticks")), 0)
	sim.enemies.kills = maxi(SimJson.int_of(data.get("kills")), 0)
	sim.enemies.boss_kills = maxi(SimJson.int_of(data.get("boss_kills")), 0)
	var leaks: PackedInt32Array = SimJson.packed_ints(data.get("leaked"))
	for kind: int in mini(leaks.size(), EnemyCatalog.COUNT):
		sim.enemies.leaked[kind] = maxi(leaks[kind], 0)
	sim.coins_earned = maxi(SimJson.int_of(data.get("coins_earned")), 0)
	sim.brick_picks = clampi(SimJson.int_of(data.get("brick_picks")), 0, 9)
	sim.lift.used = maxi(SimJson.int_of(data.get("lifts")), 0)
	for raw: Variant in SimJson.array_of(data.get("loose")):
		sim.loose.append(LooseBrick.from_dict(SimJson.dict_of(raw)))
	sim.brick_offer.clear()
	for raw: Variant in SimJson.array_of(data.get("brick_offer")):
		sim.brick_offer.append(BrickPiece.from_dict(SimJson.dict_of(raw)))
	if sim.brick_picks > 0 and (sim.brick_offer.is_empty() or not sim.loose.is_empty()):
		sim._roll_bricks()
	for sticker: int in SimJson.int_list(data.get("sticker_offer"), 0, StickerCatalog.COUNT - 1):
		if not StickerCatalog.RETIRED.has(sticker):
			sim.sticker_offer.append(sticker)
	for sticker: int in SimJson.int_list(data.get("stickers"), 0, StickerCatalog.COUNT - 1):
		if StickerCatalog.RETIRED.has(sticker):
			sim.coins += StickerCatalog.RETIRED_COINS
		else:
			sim.stickers.append(sticker)
	sim._use_rules()
	sim.combat.adopt(sim.rules, RunStats.from_dict(SimJson.dict_of(data.get("stats"))))
	for raw: Variant in SimJson.array_of(data.get("towers")):
		var tower: TdTower = TdTower.from_dict(SimJson.dict_of(raw))
		var fits: bool = ToyCatalog.is_valid(tower.toy) and sim.grid.is_brick(tower.cell)
		if not fits or sim.combat.tower_at(tower.cell) != null:
			return null
		var at: int = TdGrid.index_of(tower.cell)
		tower.boosted = sim.grid.stud[at] == BrickCatalog.Stud.BOOST
		sim.combat.add(tower)
	sim.suitcase.load_list(SimJson.array_of(data.get("suitcase")))
	sim.calls.load_list(SimJson.array_of(data.get("late")))
	sim.cards.load_dict(sim, SimJson.dict_of(data.get("cards")))
	return sim
