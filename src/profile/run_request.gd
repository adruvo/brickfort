class_name RunRequest
extends RefCounted
## What the game scene should start: set by the menu before the scene change.

enum Mode { NEW, CONTINUE, DAILY, ENDLESS, WEEKLY, PUZZLE, NIGHT, SHORT_NIGHT }

static var mode: Mode = Mode.NEW
## Room and ladder step of a new run. An endless run uses the room only.
static var room: int = RoomCatalog.Room.BEDROOM
static var rung: int = 0
## KeepsakeCatalog.Keepsake of a normal run, NONE for none.
static var keepsake: int = KeepsakeCatalog.NONE
## DeedCatalog.Deed of a normal run, NONE for none.
static var deed: int = DeedCatalog.NONE
## WhimCatalog.Whim of a normal run after the ending, up to two.
static var whims: Array[int] = []
## How soft the goal of the menu comes (SoftCatalog). Who picks a run alone gets the usual one.
static var soft: int = 0
## Index of the puzzle box in PuzzleCatalog.
static var puzzle: int = 0
## Fixed seed for tests and the scripted playtest, 0 = pick one.
static var forced_seed: int = 0
## For tests and scripted walks about something else: no kit is chosen, the run has every toy the
## profile owns. Stays until it is taken back.
static var all_toys: bool = false


static func reset() -> void:
	mode = Mode.NEW
	room = RoomCatalog.Room.BEDROOM
	rung = 0
	keepsake = KeepsakeCatalog.NONE
	deed = DeedCatalog.NONE
	whims = []
	soft = 0
	puzzle = 0
	forced_seed = 0
