class_name RunRequest
extends RefCounted
## What the game scene should start: set by the menu before the scene change.

enum Mode { NEW, CONTINUE, DAILY }

static var mode: Mode = Mode.NEW
## Fixed seed for tests and the scripted playtest, 0 = pick one.
static var forced_seed: int = 0


static func reset() -> void:
	mode = Mode.NEW
	forced_seed = 0
