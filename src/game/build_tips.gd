class_name BuildTips
extends RefCounted
## The onboarding tips of a run and the sentences for a spot where a brick cannot lie.
## Every tip is shown until the player did the thing once (MetaProgress.mark_hint).

## Tips that say "tap" or "drag": with a pad in the hand they name its buttons instead.
const PAD_WORDED: Array[String] = [
	"TIP_BRICK",
	"TIP_PLACE",
	"TIP_TOY_PLACE",
	"TIP_UPGRADE",
	"HUD_NEEDS_BRICK",
	"HUD_PUT_TOY",
	"TIP_FLICK",
	"TIP_LIFT"
]


## The tip that fits the moment, "" when none.
static func tip(sim: TdSim, holds_piece: bool, holds_toy: bool) -> String:
	if sim.phase != TdSim.Phase.BUILD or sim.needs_sticker() or sim.plan.is_puzzle():
		return ""
	if sim.cards.is_open(sim):
		return "CARDS_HINT"
	# An undone first brick asks for a brick again, a toy would have nothing to stand on.
	var bare: bool = sim.can_place_bricks() and sim.grid.brick_count() == 0
	if not seen("brick") or (bare and not seen("toy")):
		return "TIP_PLACE" if holds_piece else "TIP_BRICK"
	if not seen("toy"):
		return "TIP_TOY_PLACE" if holds_toy else "TIP_TOY"
	if not seen("start"):
		var rich: bool = sim.can_afford(ToyCatalog.Toy.SOLDIER)
		return "TIP_START" if rich else "HUD_READY_POOR"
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
	var moves: String = MoveNews.soon_tip(sim)
	if not moves.is_empty():
		return moves
	if not seen("flyers") and _flyers_come(sim):
		return "TIP_FLYERS"
	if not seen("upgrade") and sim.wave >= 3 and not sim.combat.towers.is_empty():
		return "TIP_UPGRADE"
	if not seen("wanted") and sim.wave >= 4 and TdCounsel.missing(sim) >= 0:
		return "TIP_WANTED"
	if not seen("door") and sim.entry_active(1):
		return "TIP_DOOR" if sim.room == RoomCatalog.Room.BEDROOM else "TIP_HOLE"
	var news: String = MoveNews.tip(sim)
	return news if not news.is_empty() else _card_rule(sim)


## The rule of the card that is played next, for as long as the player builds for it.
static func _card_rule(sim: TdSim) -> String:
	var played: WaveCard = sim.plan.evening.card(sim.wave)
	if played == null or played.card == CardCatalog.Card.CROWD:
		return ""
	return CardCatalog.text_key(played.card)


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


## Why this toy cannot be put on a free brick.
static func refusal(sim: TdSim, toy: int) -> String:
	if sim.plan.is_puzzle():
		return "HUD_NONE_LEFT"
	if TdJoin.is_full(sim):
		return "HUD_RUG_FULL"
	return "HUD_KIND_FULL" if sim.combat.kind_is_full(toy) else "HUD_NO_COINS"


## The status line of the tray when nothing is held: what the armed toy does, or what to do now.
static func status(sim: TdSim, hud: GameHud, armed_toy: int, selected: TdTower) -> String:
	if armed_toy >= 0:
		var text: String = _tr("TOY_%s_TEXT" % ToyCatalog.IDS[armed_toy].to_upper())
		return text + "\n" + hud.toy_stats(sim, armed_toy)
	if selected != null or sim.is_over() or sim.cards.is_choosing(sim):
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
	if not sim.suitcase.toys.is_empty():
		return _tr("HUD_SUITCASE").format({"count": sim.suitcase.toys.size()})
	if TdJoin.is_full(sim):
		return _tr("HUD_RUG_FULL")
	if TdJoin.most(sim) > 0:
		var words: Dictionary[String, int] = {
			"count": sim.combat.towers.size(), "most": TdJoin.most(sim)
		}
		return _tr("HUD_READY_COUNT").format(words)
	# Nobody is told to buy what the coins do not reach.
	for toy: int in ToyCatalog.COUNT:
		if sim.setup.allows_toy(toy) and sim.can_afford(toy):
			return _tr("HUD_READY")
	return _tr("HUD_READY_POOR")


## How the walk of the bugs changes with the piece in hand, and what its stud does.
static func walk_line(
	sim: TdSim, piece: BrickPiece, cells: Array[Vector2i], after: int, without: int = 0
) -> String:
	var line: String = _tr("HUD_PATH").format({"from": sim.path_now(), "to": after})
	if sim.grid.walk_ahead() >= 0:
		var later: int = sim.grid.shortest_walk(sim.grid.fields_with(cells, without)[1])
		var words: Dictionary[String, int] = {"from": sim.grid.walk_ahead(), "to": later}
		line += "\n" + _tr("HUD_PATH_LATER").format(words)
	if piece.stud != BrickCatalog.Stud.NONE:
		line += "\n" + _tr(BrickCatalog.stud_key(piece.stud))
	return line


## The outline of the brick a puzzle hint asks for, or nothing. hint: BuildInput.hint_brick.
static func outline(sim: TdSim, room: RoomView, piece: BrickPiece, hint: Vector4i) -> void:
	var cells: Array[Vector2i] = []
	if piece == null or sim.phase != TdSim.Phase.BUILD:
		room.bricks.set_ghost(cells, Color.WHITE, true, -1, 0)
	else:
		cells = piece.cells_at(hint.y, Vector2i(hint.z, hint.w))
		room.bricks.set_ghost(
			cells, GameColors.brick(piece.color), true, piece.stud_cell, piece.stud
		)
		cells = []
	room.show_preview_path(cells)


## The button hints under the room for what the player holds (keyboard and pad).
static func button_hints(
	hud: GameHud, mode: BuildInput.Mode, toy_open: bool, lifts: bool = false
) -> void:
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
					[&"ui_accept", &"ui_cancel", &"action_secondary" if lifts else &"game_speed"],
					["HINT_SELECT", "HINT_BACK", "HINT_LIFT" if lifts else "HINT_SPEED"]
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


## What a player who starts this wave has seen and needs no word about any more.
static func mark_wave(sim: TdSim) -> void:
	mark("start")
	if sim.wave >= 2:
		mark("maze")
	if sim.wave >= 4 and TdCounsel.missing(sim) >= 0:
		mark("wanted")
	for kind: Vector2i in sim.plan.summary(sim.wave):
		if EnemyCatalog.FLYING[kind.x]:
			mark("flyers")
	if sim.entry_active(1):
		mark("door")
	if sim.grid.has_belts:
		mark("belt")
	if sim.grid.has_pipe:
		mark("pipe")
	if sim.room == RoomCatalog.Room.ATTIC:
		mark("middle")
	if sim.room == RoomCatalog.Room.GARDEN:
		mark("wagon")
	MoveNews.mark_wave(sim)
