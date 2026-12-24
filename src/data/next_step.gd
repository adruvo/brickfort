class_name NextStep
extends RefCounted
## What a player should try next, from the first start to the last step of the ladder. The
## menu and the results screen show it, so nobody has to search for the next goal. Every
## open run mode gets its turn before a goal repeats.

enum Kind {
	FIRST_RUN,
	SHELF,
	REACH_ROOM,
	WIN_ROOM,
	FIRST_PUZZLE,
	CLIMB,
	TRY_ENDLESS,
	PUZZLE,
	BEAT_ENDLESS,
	FULL_GAME,
	TRY_NIGHT,
	BEAT_NIGHT,
}

## Climb this far before the menu points at the endless run.
const ENDLESS_AFTER_RUNG: int = 1

var kind: Kind = Kind.FIRST_RUN
var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0
## Index of the puzzle box, -1 for none.
var puzzle: int = -1
var have: int = 0
var need: int = 0


## won: this very moment a run was won, so an open room without a win goes before a puzzle box.
static func of(data: Dictionary, full_game: bool, won: bool = false) -> NextStep:
	var bedroom: int = RoomCatalog.Room.BEDROOM
	var best: int = MetaProgress.room_best_wave(data, bedroom)
	var solved: Array = MetaProgress.puzzles_solved(data)
	var open_puzzle: int = PuzzleCatalog.next_open(solved, full_game)
	if best == 0:
		return _make(Kind.FIRST_RUN)
	if not affordable(data, full_game).is_empty():
		return _make(Kind.SHELF)
	if full_game and best < RoomCatalog.NEXT_ROOM_WAVE:
		return _make(Kind.REACH_ROOM, bedroom, 0, best, RoomCatalog.NEXT_ROOM_WAVE)
	if MetaProgress.room_wins(data, bedroom) == 0:
		# Between two tries a small win: the first puzzle box.
		if solved.is_empty() and open_puzzle >= 0 and MetaProgress.record(data, "runs") >= 3:
			return _with_puzzle(_make(Kind.FIRST_PUZZLE), open_puzzle)
		return _make(Kind.WIN_ROOM, bedroom, 0, best, WaveTable.COUNT)
	var next_room: NextStep = _next_room(data, full_game)
	var second: bool = next_room != null and next_room.room == RoomCatalog.Room.KITCHEN
	if solved.is_empty() and open_puzzle >= 0 and not second and not (won and next_room != null):
		return _with_puzzle(_make(Kind.FIRST_PUZZLE), open_puzzle)
	if next_room != null:
		return next_room
	var nights: bool = NightCatalog.is_open(data, full_game)
	if nights and MetaProgress.record(data, NightCatalog.RECORD) == 0:
		return _make(Kind.TRY_NIGHT)
	var climb: NextStep = _climb(data, full_game)
	var tried: bool = MetaProgress.endless_best_wave(data) > 0
	if full_game and not tried and (climb == null or climb.rung > ENDLESS_AFTER_RUNG):
		return _make(Kind.TRY_ENDLESS, MetaProgress.last_choice(data).x)
	if climb != null:
		return climb
	if open_puzzle >= 0:
		return _with_puzzle(_make(Kind.PUZZLE), open_puzzle)
	if not full_game:
		return _make(Kind.FULL_GAME)
	# At the end the two goals without an end take turns.
	if nights and MetaProgress.record(data, "runs") % 2 == 0:
		return _make(Kind.BEAT_NIGHT, 0, 0, NightCatalog.held(data), NightCatalog.next(data))
	var goal: int = MetaProgress.endless_best_wave(data) + 1
	return _make(Kind.BEAT_ENDLESS, MetaProgress.last_choice(data).x, 0, 0, goal)


## Things on the shelf this profile can pay for now.
static func affordable(data: Dictionary, full_game: bool) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for id: String in MetaCatalog.ids():
		if MetaProgress.can_buy(data, id, full_game):
			result.append(id)
	return result


## Is this step a normal run in the given room and on the given step of the ladder?
func is_run_in(a_room: int, a_rung: int) -> bool:
	var runs: Array[Kind] = [Kind.FIRST_RUN, Kind.REACH_ROOM, Kind.WIN_ROOM, Kind.CLIMB]
	return runs.has(kind) and room == a_room and rung == a_rung


## Word on the button that starts the step.
func button_key() -> String:
	match kind:
		Kind.SHELF:
			return "MENU_SHELF"
		Kind.FULL_GAME:
			return "UPSELL_SHORT"
		Kind.FIRST_PUZZLE, Kind.PUZZLE:
			return "MENU_PUZZLE"
		Kind.TRY_ENDLESS, Kind.BEAT_ENDLESS:
			return "ROOMS_ENDLESS"
		Kind.TRY_NIGHT, Kind.BEAT_NIGHT:
			return "NIGHT_TITLE"
	return "MENU_PLAY"


func text_key() -> String:
	if kind == Kind.WIN_ROOM and have == 0:
		return "NEXT_WIN_ROOM_NEW"
	if kind == Kind.CLIMB and rung == LadderCatalog.GOLD:
		return "NEXT_CLIMB_GOLD"
	return "NEXT_%s" % str(Kind.keys()[kind])


## Puts the step into RunRequest. Returns false when it is not a run: the shelf or the full
## game.
func request() -> bool:
	if kind == Kind.SHELF or kind == Kind.FULL_GAME:
		return false
	RunRequest.mode = RunRequest.Mode.NEW
	RunRequest.room = room
	RunRequest.rung = rung
	if kind == Kind.TRY_ENDLESS or kind == Kind.BEAT_ENDLESS:
		RunRequest.mode = RunRequest.Mode.ENDLESS
	elif kind == Kind.TRY_NIGHT or kind == Kind.BEAT_NIGHT:
		RunRequest.mode = RunRequest.Mode.NIGHT
	elif puzzle >= 0:
		RunRequest.mode = RunRequest.Mode.PUZZLE
		RunRequest.puzzle = puzzle
	return true


## The sentence for the player. tr is the translate call of a node.
func sentence(translate: Callable) -> String:
	var line: String = translate.call(text_key())
	var room_name: String = translate.call(RoomCatalog.name_key(room))
	var puzzle_name: String = ""
	if puzzle >= 0:
		puzzle_name = translate.call(PuzzleCatalog.puzzle(puzzle).name_key())
	return line.format(
		{"room": room_name, "step": rung, "have": have, "need": need, "puzzle": puzzle_name}
	)


## The first open room without a win.
static func _next_room(data: Dictionary, full_game: bool) -> NextStep:
	for id: int in RoomCatalog.COUNT:
		if not MetaCatalog.room_open(data, id, full_game) or MetaProgress.room_wins(data, id) > 0:
			continue
		var reached: int = MetaProgress.room_best_wave(data, id)
		return _make(Kind.WIN_ROOM, id, 0, reached, WaveTable.COUNT)
	return null


## The lowest open ladder step that was not won yet.
static func _climb(data: Dictionary, full_game: bool) -> NextStep:
	var found: NextStep = null
	for id: int in RoomCatalog.COUNT:
		if not MetaCatalog.room_open(data, id, full_game):
			continue
		var open: int = MetaCatalog.open_rung(data, id, full_game)
		if open > MetaProgress.room_rung(data, id) and (found == null or open < found.rung):
			found = _make(Kind.CLIMB, id, open)
	return found


static func _make(
	step_kind: Kind,
	step_room: int = RoomCatalog.Room.BEDROOM,
	step_rung: int = 0,
	step_have: int = 0,
	step_need: int = 0
) -> NextStep:
	var step: NextStep = NextStep.new()
	step.kind = step_kind
	step.room = step_room
	step.rung = step_rung
	step.have = step_have
	step.need = step_need
	return step


static func _with_puzzle(step: NextStep, index: int) -> NextStep:
	step.puzzle = index
	return step
