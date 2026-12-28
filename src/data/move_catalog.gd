class_name MoveCatalog
extends RefCounted
## What moves in the quiet rooms (docs/moving-maze.md): the beach ball of the bedroom, the plug of
## the bathroom and the trapdoor of the attic. Stage 0 is the room as it begins, every move is one
## stage more. The floor of a run follows from its seed, like the belts and the pipe.

## A brick can be lifted from this wave on; every next one in a build phase costs so much more.
const LIFT_FROM: int = 4
const LIFT_STEP: int = 25
## Bricks lifted for free in the build phase after the room moved, instead of one.
const FREE_AFTER_MOVE: int = 3
## The woodworm: the wave it comes in first and every how many waves again. From WORMS_TWO
## on there are two of them.
const WORM_FROM: int = 12
## In an endless run: its wave 12 is the heaviest of the first ones already.
const WORM_FROM_ENDLESS: int = 13
const WORM_EVERY: int = 3
const WORMS_TWO: int = 17
const WORM_DELAY: float = 2.0
## The room moves after these waves, and in an endless run so often after the last of them.
const _AFTER: Array[Array] = [[6, 11, 15], [], [5, 11, 15, 18], [9, 15], [], TideCatalog.AFTER]
## The last of them that counts there: the fourth move of the bathroom is for a run with an end.
const _ENDLESS_LAST: int = 15
const _EVERY: PackedInt32Array = [5, 0, 5, 7, 0, TideCatalog.EVERY]
## In a long night it moves once in every room, after this wave.
const NIGHT_AFTER: int = 3
## Drains of the bathroom that take turns. Runs saved before 0.22.0 are played to their end with
## the three of their time.
const DRAINS: int = 4
const DRAINS_BEFORE: int = 3
const BALL_SIZE: int = 2
## The top left cells of the places of the ball, one line per floor.
const _BALLS: Array[Array] = [
	[Vector2i(5, 5), Vector2i(2, 9), Vector2i(7, 9), Vector2i(3, 3)],
	[Vector2i(3, 6), Vector2i(7, 4), Vector2i(4, 10), Vector2i(7, 8)],
	[Vector2i(6, 8), Vector2i(3, 4), Vector2i(6, 11), Vector2i(2, 7)],
]
## Where the pipe ends one after the other, one line per floor. The first is the end in
## RoomCatalog.pipe().
const _DRAINS: Array[Array] = [
	[Vector2i(2, 10), Vector2i(8, 11), Vector2i(4, 6), Vector2i(9, 8)],
	[Vector2i(8, 11), Vector2i(2, 9), Vector2i(7, 6), Vector2i(9, 9)],
	[Vector2i(5, 11), Vector2i(9, 9), Vector2i(1, 7), Vector2i(8, 12)],
]
## The two holes of the attic, one line per floor.
const _HOLES: Array[Array] = [
	[
		[Vector2i(5, 0), Vector2i(5, 14)],
		[Vector2i(5, 0), Vector2i(10, 11)],
		[Vector2i(0, 3), Vector2i(10, 11)],
		[Vector2i(0, 3), Vector2i(5, 14)],
	],
	[
		[Vector2i(5, 0), Vector2i(5, 14)],
		[Vector2i(10, 3), Vector2i(5, 14)],
		[Vector2i(10, 3), Vector2i(0, 11)],
		[Vector2i(5, 0), Vector2i(0, 11)],
	],
	[
		[Vector2i(5, 0), Vector2i(5, 14)],
		[Vector2i(5, 0), Vector2i(0, 11)],
		[Vector2i(10, 3), Vector2i(0, 11)],
		[Vector2i(10, 3), Vector2i(5, 14)],
	],
]


## Does something move in this room that stands still in the others?
static func moves(room: int) -> bool:
	return not _AFTER[room].is_empty()


## How many times the room has moved before this wave.
static func stage(room: int, wave: int, endless: bool) -> int:
	var count: int = 0
	var last: int = 0
	for after: int in _AFTER[room]:
		if endless and after > _ENDLESS_LAST and room != RoomCatalog.Room.CELLAR:
			break
		last = after
		count += int(wave > after)
	if endless and last > 0 and wave > last:
		@warning_ignore("integer_division")
		count += (wave - last - 1) / _EVERY[room]
	return count


## The cells under the ball, empty while it lies beside the rug.
static func ball(room: int, run_seed: int, at_stage: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if room != RoomCatalog.Room.BEDROOM or at_stage <= 0:
		return cells
	var line: Array = _BALLS[posmod(run_seed, _BALLS.size())]
	var corner: Vector2i = line[(at_stage - 1) % line.size()]
	for y: int in BALL_SIZE:
		for x: int in BALL_SIZE:
			cells.append(corner + Vector2i(x, y))
	return cells


## The two ends of the pipe. count: how many drains take turns.
static func pipe(room: int, run_seed: int, at_stage: int, count: int = DRAINS) -> Array[Vector2i]:
	var ends: Array[Vector2i] = RoomCatalog.pipe(room, run_seed)
	if ends.size() == 2:
		ends[1] = drains(room, run_seed)[at_stage % count]
	return ends


## All places the pipe can end at, empty in the other rooms.
static func drains(room: int, run_seed: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if room == RoomCatalog.Room.BATHROOM:
		var line: Array = _DRAINS[posmod(run_seed, _DRAINS.size())]
		cells.assign(line)
	return cells


static func entries(room: int, run_seed: int, at_stage: int) -> Array[Vector2i]:
	if room != RoomCatalog.Room.ATTIC:
		return RoomCatalog.entries(room)
	var cells: Array[Vector2i] = []
	var line: Array = _HOLES[posmod(run_seed, _HOLES.size())]
	var holes: Array = line[at_stage % line.size()]
	cells.assign(holes)
	return cells
