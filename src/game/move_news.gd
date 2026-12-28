class_name MoveNews
extends RefCounted
## What the game says about the maze that moves: tips the first time, one line after a wave, and the
## way after the next move while a brick is in the hand.

## Words and sounds of the rooms that move, by RoomCatalog.Room.
const _ID: Dictionary[int, String] = {
	RoomCatalog.Room.BEDROOM: "BALL",
	RoomCatalog.Room.BATHROOM: "PLUG",
	RoomCatalog.Room.ATTIC: "HATCH",
	RoomCatalog.Room.CELLAR: "TIDE",
}
const _SOUND: Dictionary[int, StringName] = {
	RoomCatalog.Room.BEDROOM: &"ball_roll",
	RoomCatalog.Room.BATHROOM: &"plug",
	RoomCatalog.Room.ATTIC: &"hatch",
	RoomCatalog.Room.CELLAR: &"tide",
}


## The tip that fits the build phase, "" when none.
static func tip(sim: TdSim) -> String:
	if not sim.loose.is_empty() and not BuildTips.seen("loose"):
		return "TIP_LOOSE"
	if not BuildTips.seen("worm") and not TdMoves.worms(sim.plan, sim.wave).is_empty():
		return "TIP_WORM"
	if sim.lift.is_open(sim) and sim.grid.brick_count() > 0 and not BuildTips.seen("lift"):
		return "TIP_LIFT"
	return ""


## The room moves after this wave: said before all other tips, there is no second chance to see it.
static func soon_tip(sim: TdSim) -> String:
	if TdMoves.soon(sim.plan, sim.wave) and not BuildTips.seen("move_%d" % sim.room):
		return "TIP_%s" % _ID[sim.room]
	return ""


## The wave begins: what the player saw in this build phase needs no word about any more.
static func mark_wave(sim: TdSim) -> void:
	if not TdMoves.worms(sim.plan, sim.wave).is_empty():
		BuildTips.mark("worm")
	if TdMoves.soon(sim.plan, sim.wave):
		BuildTips.mark("move_%d" % sim.room)
	if sim.wave > MoveCatalog.LIFT_FROM + 1 and TdMoves.lifts(sim.plan, sim.wave):
		BuildTips.mark("lift")


## A line for the brick in the hand: the way after the next move of the room, "" without one.
static func later_line(ahead: TdMoves, cells: Array[Vector2i], without: int) -> String:
	if ahead == null:
		return ""
	for cell: Vector2i in TdMoves.places(ahead.grid):
		if cells.has(cell):
			return "\n" + _tr("HUD_WILL_FALL")
	var field: PackedInt32Array = ahead.grid.field_with(cells, without)
	var to: int = ahead.grid.shortest_walk(field)
	if not ahead.grid.is_open(field):
		return "\n" + _tr("HUD_WILL_FALL")
	var words: Dictionary[String, int] = {"from": ahead.grid.shortest_walk(), "to": to}
	return "\n" + _tr("HUD_PATH_SOON").format(words)


## After a wave: what moved, or what will. again: once more in words, after the choice of a sticker
## that covered them, and with them the guest of the next wave. False when nothing moved.
static func after_wave(game: Game, again: bool = false) -> bool:
	var sim: TdSim = game.sim
	var lines: PackedStringArray = PackedStringArray()
	var gnawed: int = 0
	var pushed: int = 0
	for loose: LooseBrick in sim.loose:
		gnawed += int(loose.why == TdSim.Gone.GNAWED)
		pushed += int(loose.why == TdSim.Gone.PUSHED)
	if TdMoves.stage(sim.plan, sim.wave) != TdMoves.stage(sim.plan, sim.wave - 1):
		if not again:
			GameSfx.play(_SOUND[sim.room], 0.0)
		lines.append(_tr("TOAST_%s" % _ID[sim.room]))
	elif TdMoves.wagon_rolled(sim.plan, sim.wave):
		if not again:
			GameSfx.play(&"wagon", 0.0)
		lines.append(_tr("TOAST_WAGON"))
	elif TdMoves.soon(sim.plan, sim.wave) and MetaProgress.room_best_wave(Save.data, sim.room) == 0:
		# In the first run of a room only: later the chalk on the rug says enough.
		lines.append(_tr("TOAST_%s_SOON" % _ID[sim.room]))
	if TdLift.gifts(sim) > 1:
		lines.append(_tr("TOAST_FREE_LIFTS").format({"count": TdLift.gifts(sim)}))
	var silent: int = 0
	for tower: TdTower in sim.combat.towers:
		silent += int(tower.wet)
	if silent > 0:
		lines.append(_tr("TOAST_UNDER_WATER").format({"count": silent}))
	if gnawed > 0:
		lines.append(_tr("TOAST_GNAWED").format({"count": gnawed}))
	if pushed > 0:
		lines.append(_tr("TOAST_PUSHED").format({"count": pushed}))
	var moved: bool = not lines.is_empty()
	lines.append(game.evening.guest_line())
	if not "".join(lines).is_empty():
		game.hud.banner("\n".join(lines).strip_edges(), 5.0)
	return moved


## The sound of a sim event that belongs to the maze.
static func play(events: TdEvents, index: int) -> void:
	match events.kind_at(index):
		TdEvents.Kind.GNAW:
			GameSfx.play(&"gnaw", 0.12)
		TdEvents.Kind.BRICK_GONE:
			GameSfx.play(&"brick_out", 0.05)


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
