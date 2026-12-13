class_name RunRequest
extends RefCounted
## What the game scene should start: set by the menu before the scene change.

enum Mode { NEW, CONTINUE, DAILY, ENDLESS, WEEKLY, PUZZLE }

static var mode: Mode = Mode.NEW
## Room and ladder step of a new run. An endless run uses the room only.
static var room: int = RoomCatalog.Room.BEDROOM
static var rung: int = 0
## Index of the puzzle box in PuzzleCatalog.
static var puzzle: int = 0
## Fixed seed for tests and the scripted playtest, 0 = pick one.
static var forced_seed: int = 0


static func reset() -> void:
	mode = Mode.NEW
	room = RoomCatalog.Room.BEDROOM
	rung = 0
	puzzle = 0
	forced_seed = 0
