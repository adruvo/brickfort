class_name BuildTips
extends RefCounted
## The onboarding tips of a run and the sentences for a spot where a brick cannot lie.
## Every tip is shown until the player did the thing once (MetaProgress.mark_hint).

## Tips that say "tap" or "drag": with a pad in the hand they name its buttons instead.
const PAD_WORDED: Array[String] = [
	"TIP_BRICK", "TIP_PLACE", "TIP_TOY_PLACE", "TIP_UPGRADE", "HUD_NEEDS_BRICK", "HUD_PUT_TOY"
]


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


## The tip as the player should read it: the key itself, or for a pad the version with its
## buttons ("X turns it, A places it").
static func worded(key: String, pad: bool) -> String:
	if not pad or not key in PAD_WORDED:
		return key
	var buttons: Dictionary[String, String] = {
		"accept": InputHints.glyph(&"ui_accept"),
		"turn": InputHints.glyph(&"action_secondary"),
	}
	return _tr(key + "_PAD").format(buttons)


## The status line of the tray when nothing is held: what the armed toy does, or what to do now.
static func status(sim: TdSim, hud: GameHud, armed_toy: int, selected: TdTower) -> String:
	if armed_toy >= 0:
		var text: String = _tr("TOY_%s_TEXT" % ToyCatalog.IDS[armed_toy].to_upper())
		return text + "\n" + hud.toy_stats(sim, armed_toy)
	if selected != null or sim.is_over() or sim.needs_sticker():
		return ""
	if sim.phase == TdSim.Phase.WAVE:
		if sim.plan.is_puzzle():
			return _tr("PUZZLE_DEFEND")
		return _tr("HUD_DEFEND") if sim.coins >= sim.toy_price(ToyCatalog.Toy.SOLDIER) else ""
	if sim.plan.is_puzzle():
		return _tr("PUZZLE_BUILD").format({"steps": sim.path_now()})
	if sim.can_place_bricks():
		if sim.brick_picks > 1:
			return _tr("HUD_PICK_BRICKS").format({"count": sim.brick_picks})
		return _tr("HUD_PICK_BRICK").format({"steps": sim.path_now()})
	return _tr("HUD_READY")


## The button hints under the room for what the player holds (keyboard and pad).
static func button_hints(hud: GameHud, mode: BuildInput.Mode, toy_open: bool) -> void:
	match mode:
		BuildInput.Mode.PIECE:
			hud.hints.set_hints(
				[InputGlyphs.MOVE, &"action_secondary", &"ui_accept", &"ui_cancel"],
				["HINT_MOVE", "HINT_ROTATE", "HINT_PLACE", "HINT_BACK"]
			)
		BuildInput.Mode.TOY, BuildInput.Mode.CURSOR:
			var act: String = "HINT_PLACE" if mode == BuildInput.Mode.TOY else "HINT_SELECT"
			hud.hints.set_hints(
				[InputGlyphs.MOVE, &"ui_accept", &"ui_cancel"], ["HINT_MOVE", act, "HINT_BACK"]
			)
		_:
			if toy_open:
				# Not the pause: on a keyboard it is Escape too, one key with two meanings.
				hud.hints.set_hints(
					[&"ui_accept", &"ui_cancel", &"game_speed"],
					["HINT_SELECT", "HINT_BACK", "HINT_SPEED"]
				)
			else:
				hud.hints.set_hints(
					[&"ui_accept", &"action_secondary", &"game_speed", &"pause"],
					["HINT_SELECT", "HINT_CURSOR", "HINT_SPEED", "HINT_PAUSE"]
				)


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)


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
