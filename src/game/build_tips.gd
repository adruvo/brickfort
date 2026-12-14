class_name BuildTips
extends RefCounted
## The onboarding tips of a run and the sentences for a spot where a brick cannot lie.
## Every tip is shown until the player did the thing once (MetaProgress.mark_hint).


## The tip that fits the moment, "" when none.
static func tip(sim: TdSim, holds_piece: bool, holds_toy: bool) -> String:
	if sim.phase != TdSim.Phase.BUILD or sim.needs_sticker() or sim.plan.is_puzzle():
		return ""
	if not seen("brick"):
		return "TIP_PLACE" if holds_piece else "TIP_BRICK"
	if not seen("toy"):
		return "TIP_TOY_PLACE" if holds_toy else "TIP_TOY"
	if not seen("start"):
		return "TIP_START"
	if not seen("belt") and sim.grid.has_belts:
		return "TIP_BELT"
	if not seen("pipe") and sim.grid.has_pipe:
		return "TIP_PIPE"
	if not seen("middle") and sim.room == RoomCatalog.Room.ATTIC:
		return "TIP_MIDDLE"
	if not seen("wagon") and sim.room == RoomCatalog.Room.GARDEN:
		return "TIP_WAGON"
	if not seen("maze") and sim.wave == 2:
		return "TIP_MAZE"
	if not seen("flyers") and _flyers_come(sim):
		return "TIP_FLYERS"
	if not seen("upgrade") and sim.wave >= 3 and not sim.combat.towers.is_empty():
		return "TIP_UPGRADE"
	if not seen("door") and sim.entry_active(1):
		return "TIP_DOOR" if sim.room == RoomCatalog.Room.BEDROOM else "TIP_HOLE"
	return ""


## Is this the first wave of the run that can fly?
static func _flyers_come(sim: TdSim) -> bool:
	var kind: int = sim.plan.new_kind(sim.wave)
	return kind >= 0 and EnemyCatalog.FLYING[kind]


static func seen(id: String) -> bool:
	return MetaProgress.hint_seen(Save.data, id)


static func mark(id: String) -> void:
	MetaProgress.mark_hint(Save.data, id)


static func check_key(check: TdGrid.Check) -> String:
	match check:
		TdGrid.Check.BLOCKS_PATH:
			return "HUD_BLOCKS_PATH"
		TdGrid.Check.OCCUPIED:
			return "HUD_OCCUPIED"
		TdGrid.Check.RESERVED:
			return "HUD_RESERVED"
		TdGrid.Check.BELT:
			return "HUD_ON_BELT"
		TdGrid.Check.PIPE:
			return "HUD_ON_PIPE"
	return "HUD_OUTSIDE"
