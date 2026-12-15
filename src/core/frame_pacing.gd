class_name FramePacing
extends RefCounted
## How many frames a second the game asks for, and how strong a hit flash is. A phone that
## draws at the full rate of a 120 Hz screen empties its battery for nothing: the game
## steps its rules at 30 ticks a second anyway.

## Phones: smooth enough for dragging bricks.
const PHONE_FPS: int = 60
## Battery saver on phones, and every device while the pause menu is open.
const SAVER_FPS: int = 30
## Strength of the white hit flash when flashing effects are off.
const QUIET_FLASH: float = 0.25

## Multiplies the hit flash of the bugs. Settings writes it.
static var flash: float = 1.0


## 0 means no cap (vsync decides on desktops).
static func target_fps(phone: bool, battery_saver: bool, paused: bool) -> int:
	if paused or (phone and battery_saver):
		return SAVER_FPS
	return PHONE_FPS if phone else 0
