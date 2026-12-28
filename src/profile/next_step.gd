class_name NextStep
extends RefCounted
## What a player should try next, from the first start to the last step of the ladder. The
## menu and the results screen show it, so nobody has to search for the next goal. Every
## open run mode gets its turn before a goal repeats.

enum Kind {
	FIRST_RUN,
	WIN_ROOM,
	FIRST_PUZZLE,
	CLIMB,
	TRY_ENDLESS,
	PUZZLE,
	BEAT_ENDLESS,
	FULL_GAME,
	TRY_NIGHT,
	BEAT_NIGHT,
	DEED,
	SHORT_NIGHT,
	GIFT,
	WHIM,
}

## Climb this far before the menu points at the endless run.
const ENDLESS_AFTER_RUNG: int = 1
## After the ending a puzzle box comes between so many runs or after one that brought nothing, and
## a long night after so many.
const BOX_EVERY: int = 2
const NIGHT_EVERY: int = 7
## A whim of the house comes in every second run, in turn with somebody new (LateCatalog.EVERY).
const WHIM_EVERY: int = 2
## Every so many goals beside the new rooms are a promise, the others are steps.
const PROMISE_EVERY: int = 3
## The kind of goal behind a step (Falls).
const GOALS: Dictionary[Kind, String] = {
	Kind.FIRST_RUN: Falls.ROOM,
	Kind.WIN_ROOM: Falls.ROOM,
	Kind.CLIMB: Falls.STEP,
	Kind.DEED: Falls.PROMISE,
	Kind.WHIM: Falls.WHIM,
	Kind.TRY_NIGHT: Falls.NIGHT,
	Kind.BEAT_NIGHT: Falls.NIGHT,
	Kind.SHORT_NIGHT: Falls.SHORT_NIGHT,
}

var kind: Kind = Kind.FIRST_RUN
var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0
## DeedCatalog.Deed, NONE for none.
var deed: int = DeedCatalog.NONE
## WhimCatalog.Whim, one or two.
var whims: Array[int] = []
## One of them is new to the player and wakes half way.
var stirs: bool = false
## Index of the puzzle box, -1 for none.
var puzzle: int = -1
## How soft it comes after losses of its kind (SoftCatalog).
var soft: int = 0
var have: int = 0
var need: int = 0


static func of(data: Dictionary, full_game: bool) -> NextStep:
	if MetaProgress.best_wave(data) == 0:
		return _make(Kind.FIRST_RUN)
	if ToyGifts.waiting(data, full_game) > 0:
		return _make(Kind.GIFT)
	var step: NextStep = _on_the_road(data, full_game)
	step = step if step != null else _after_the_road(data, full_game)
	if GOALS.has(step.kind):
		step.soft = Falls.soft(data, GOALS[step.kind])
	return step


## The way to the ending: the newest room, the short night, and a step or a promise for the next
## key. A kind of goal that was lost twice in a row waits. Nobody is sent into the same room a
## third time in a row, and after a run that brought nothing a puzzle box
## comes first: nobody waits longer than a run for something new.
static func _on_the_road(data: Dictionary, full_game: bool) -> NextStep:
	var room: int = _new_room(data, full_game, true)
	var tired: int = _new_room(data, full_game, false)
	var home: bool = full_game and LateBook.is_home(data)
	if tired < 0 and (home or Road.next_door(data, full_game) < 0):
		return null
	var small: int = Road.fitting_box(data, full_game)
	if Road.dry(data) > 0 and small >= 0 and not Road.is_rested(data):
		var first: bool = MetaProgress.puzzles_solved(data).is_empty()
		return _with_puzzle(_make(Kind.FIRST_PUZZLE if first else Kind.PUZZLE), small)
	if room >= 0 and not Falls.is_worn(data, Falls.ROOM):
		return _win(data, room)
	var nights: int = MetaProgress.record(data, NightCatalog.SHORT_RECORD)
	var short: bool = Road.short_night_open(data, full_game) and nights < NightCatalog.SHORT
	if short and Road.in_a_row(data, Road.NIGHT_PLACE) == 0:
		return _make(Kind.SHORT_NIGHT, 0, 0, nights, NightCatalog.SHORT)
	var between: NextStep = _step_or_promise(data, full_game)
	if between != null:
		return between
	# Only one room is open and it was lost twice: something small in between.
	var box: int = Road.fitting_box(data, full_game)
	if tired >= 0 and box >= 0 and MetaProgress.puzzles_solved(data).is_empty():
		return _with_puzzle(_make(Kind.FIRST_PUZZLE), box)
	return _win(data, tired) if tired >= 0 else null


## Every door is open and every room was won, or the free part ends here: nights, steps, deeds, the
## endless run and the boxes take turns.
static func _after_the_road(data: Dictionary, full_game: bool) -> NextStep:
	var box: int = Road.fitting_box(data, full_game)
	if MetaProgress.puzzles_solved(data).is_empty() and box >= 0:
		return _with_puzzle(_make(Kind.FIRST_PUZZLE), box)
	var below: int = RoomCatalog.Room.CELLAR
	if MetaCatalog.room_open(data, below, full_game) and MetaProgress.room_wins(data, below) == 0:
		var again: bool = Road.in_a_row(data, RoomCatalog.IDS[below]) > 0
		if not again and not Falls.is_worn(data, Falls.ROOM):
			return _win(data, below)
	var nights: bool = NightBook.is_open(data, full_game)
	if nights and MetaProgress.record(data, NightCatalog.RECORD) == 0:
		return _make(Kind.TRY_NIGHT)
	var climb: NextStep = _climb(data, full_game)
	var tried: bool = MetaProgress.endless_best_wave(data) > 0
	if full_game and not tried and (climb == null or climb.rung > ENDLESS_AFTER_RUNG):
		return _make(Kind.TRY_ENDLESS, MetaProgress.last_choice(data).x)
	var runs: int = MetaProgress.record(data, "runs")
	var pause: bool = runs % BOX_EVERY == 0 or Road.dry(data) > 0
	if box >= 0 and pause and not Road.is_rested(data):
		return _with_puzzle(_make(Kind.PUZZLE), box)
	if nights and runs % NIGHT_EVERY == 0 and Road.in_a_row(data, Road.NIGHT_PLACE) == 0:
		return _make(Kind.BEAT_NIGHT, 0, 0, NightBook.held(data), NightBook.next(data))
	var whim: NextStep = _whim(data, full_game)
	if whim != null:
		return whim
	var between: NextStep = _step_or_promise(data, full_game)
	if between != null:
		return between
	if box >= 0:
		return _with_puzzle(_make(Kind.PUZZLE), box)
	if not full_game:
		return _make(Kind.FULL_GAME)
	# At the end the two goals without an end take turns.
	if nights and runs % 2 == 0:
		return _make(Kind.BEAT_NIGHT, 0, 0, NightBook.held(data), NightBook.next(data))
	var goal: int = MetaProgress.endless_best_wave(data) + 1
	return _make(Kind.BEAT_ENDLESS, MetaProgress.last_choice(data).x, 0, 0, goal)


## The whims whose turn it is, null when it is not theirs: in the runs in which no late bug has its
## first evening. A new one is never put off, one that was lost twice in a row is.
static func _whim(data: Dictionary, full_game: bool) -> NextStep:
	var next: Array[int] = WhimBook.next(data)
	var place: int = WhimBook.room_for(data, next, full_game)
	if next.is_empty() or place < 0:
		return null
	var fresh: bool = not WhimBook.fresh(data).is_empty()
	var turn: bool = MetaProgress.record(data, LateBook.RUNS) % WHIM_EVERY == WHIM_EVERY - 1
	if not turn or (not fresh and Falls.is_worn(data, Falls.WHIM)):
		return null
	var step: NextStep = _make(Kind.WHIM, place)
	step.whims = next
	step.stirs = fresh
	return step


## A step of the ladder, or a promise every so often: an offer beside the way and not the way.
static func _step_or_promise(data: Dictionary, full_game: bool) -> NextStep:
	var climb: NextStep = _climb(data, full_game) if Road.ladder_open(data) else null
	var deed: int = Road.next_deed(data, full_game)
	if not DeedCatalog.is_valid(deed):
		return climb
	var turn: bool = MetaProgress.record(data, "runs") % PROMISE_EVERY == PROMISE_EVERY - 1
	if Falls.is_worn(data, Falls.STEP) or Falls.in_a_row(data, Falls.PROMISE) > 0:
		turn = Falls.is_worn(data, Falls.STEP)
	return _with_deed(deed) if climb == null or turn else climb


## The step into a puzzle box.
static func box(index: int) -> NextStep:
	return _with_puzzle(_make(Kind.PUZZLE), index)


## Things on the shelf this profile can pay for now.
static func affordable(data: Dictionary, full_game: bool) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for id: String in MetaCatalog.ids():
		if MetaProgress.can_buy(data, id, full_game):
			result.append(id)
	return result


## Is this step a normal run in the given room and on the given step of the ladder?
func is_run_in(a_room: int, a_rung: int) -> bool:
	var runs: Array[Kind] = [Kind.FIRST_RUN, Kind.WIN_ROOM, Kind.CLIMB]
	return runs.has(kind) and room == a_room and rung == a_rung


## Word on the button that starts the step.
func button_key() -> String:
	match kind:
		Kind.FULL_GAME:
			return "UPSELL_SHORT"
		Kind.FIRST_PUZZLE, Kind.PUZZLE:
			return "MENU_PUZZLE"
		Kind.TRY_ENDLESS, Kind.BEAT_ENDLESS:
			return "ROOMS_ENDLESS"
		Kind.TRY_NIGHT, Kind.BEAT_NIGHT:
			return "NIGHT_TITLE"
		Kind.SHORT_NIGHT:
			return "NIGHT_SHORT"
		Kind.GIFT:
			return "GIFT_TITLE"
	return "MENU_PLAY"


func text_key() -> String:
	if kind == Kind.WIN_ROOM and have == 0:
		return "NEXT_WIN_ROOM_NEW"
	if kind == Kind.CLIMB and rung == LadderCatalog.GOLD:
		return "NEXT_CLIMB_GOLD"
	if kind == Kind.WHIM and whims.size() > 1:
		return "NEXT_WHIMS"
	if kind == Kind.WHIM and stirs:
		return "NEXT_WHIM_NEW"
	return "NEXT_%s" % str(Kind.keys()[kind])


## Puts the step into RunRequest. Returns false when it is not a run: a toy that waits or the full
## game.
func request() -> bool:
	if [Kind.FULL_GAME, Kind.GIFT].has(kind):
		return false
	RunRequest.mode = RunRequest.Mode.NEW
	RunRequest.room = room
	RunRequest.rung = rung
	RunRequest.deed = deed
	RunRequest.whims = whims
	RunRequest.soft = soft
	if kind == Kind.TRY_ENDLESS or kind == Kind.BEAT_ENDLESS:
		RunRequest.mode = RunRequest.Mode.ENDLESS
	elif kind == Kind.TRY_NIGHT or kind == Kind.BEAT_NIGHT:
		RunRequest.mode = RunRequest.Mode.NIGHT
	elif kind == Kind.SHORT_NIGHT:
		RunRequest.mode = RunRequest.Mode.SHORT_NIGHT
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
	var values: Dictionary = {
		"room": room_name, "step": rung, "have": have, "need": need, "puzzle": puzzle_name
	}
	if DeedCatalog.is_valid(deed):
		values["deed"] = translate.call(DeedCatalog.name_key(deed))
		values["rule"] = translate.call(DeedCatalog.text_key(deed))
	for index: int in whims.size():
		values["whim%d" % index] = translate.call(WhimCatalog.name_key(whims[index]))
		values["rule"] = translate.call(WhimCatalog.text_key(whims[0]))
	line = line.format(values)
	if soft == 0:
		return line
	var night: bool = [Kind.TRY_NIGHT, Kind.BEAT_NIGHT, Kind.SHORT_NIGHT].has(kind)
	var easier: String = translate.call("NEXT_SOFT_NIGHT" if night else "NEXT_SOFT")
	return "%s %s" % [line, easier.format({"hearts": SoftCatalog.hearts(soft)})]


## The newest open room without a win, -1 without one. fresh: not one the player was just in twice.
static func _new_room(data: Dictionary, full_game: bool, fresh: bool) -> int:
	for id: int in range(RoomCatalog.HOUSE - 1, -1, -1):
		if not MetaCatalog.room_open(data, id, full_game) or MetaProgress.room_wins(data, id) > 0:
			continue
		if not fresh or not Road.is_tired_of(data, id):
			return id
	return -1


static func _win(data: Dictionary, id: int) -> NextStep:
	return _make(Kind.WIN_ROOM, id, 0, MetaProgress.room_best_wave(data, id), WaveTable.COUNT)


static func _with_deed(which: int) -> NextStep:
	var step: NextStep = _make(Kind.DEED, DeedCatalog.room_of(which))
	step.deed = which
	return step


## The next step of the ladder, one that was not won in any room yet, in the room that is the
## farthest behind. After a lost climb it is a lower one that this room still misses.
static func _climb(data: Dictionary, full_game: bool) -> NextStep:
	var found: int = -1
	var least: int = 1000
	for id: int in RoomCatalog.COUNT:
		var won: int = MetaProgress.room_rung(data, id)
		var open: bool = MetaCatalog.room_open(data, id, full_game)
		if not open or won < 0 or won >= MetaCatalog.open_rung(data, id, full_game):
			continue
		var place: String = RoomCatalog.IDS[id]
		var weight: int = won * 10 + id + 200 * mini(Road.in_a_row(data, place), 1)
		if weight < least:
			least = weight
			found = id
	if found < 0:
		return null
	var top: int = MetaCatalog.open_rung(data, found, full_game)
	var step: int = maxi(
		top - Falls.count(data, Falls.STEP), MetaProgress.room_rung(data, found) + 1
	)
	return _make(Kind.CLIMB, found, step)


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
