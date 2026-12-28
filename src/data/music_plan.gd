class_name MusicPlan
extends RefCounted
## How much of a theme is heard at which moment. Building is calm: the bed of the room, now and
## then its tune, now and then nothing at all (PLAN), because this is heard for hours. A wave
## grows out of it: first the clockwork, then the march, fuller from wave to wave, then the
## strain of the last ones, and the boss on top while it walks.

## Seconds of one stretch, and what is heard in it while building: bed, tune, answer. Thirteen
## of them fit into no layer of any theme, so a stretch never starts at the same bar.
const STRETCH: float = 37.0
const PLAN: Array[Vector3] = [
	Vector3(1.0, 1.0, 0.0),
	Vector3(0.9, 0.0, 0.0),
	Vector3(0.9, 0.0, 1.0),
	Vector3(0.0, 0.0, 0.0),
	Vector3(1.0, 0.9, 0.6),
	Vector3(0.8, 0.0, 0.0),
	Vector3(0.0, 0.0, 0.8),
	Vector3(1.0, 1.0, 0.0),
	Vector3(0.7, 0.0, 0.0),
	Vector3(1.0, 0.0, 0.9),
	Vector3(0.0, 0.0, 0.0),
	Vector3(1.0, 0.9, 0.0),
	Vector3(0.8, 0.0, 0.7),
]
## The march has its full level from this wave on.
const FULL_WAVE: int = 9
## From this wave on the strain begins to be heard.
const LATE_WAVE: int = 15
const LOW_LIVES: int = 5


## How loud the layers of a room are.
static func levels(
	stretch: int, wave: int, fighting: bool, lives: int, boss: bool
) -> Dictionary[StringName, float]:
	var plan: Vector3 = PLAN[posmod(stretch, PLAN.size())]
	if not fighting:
		return {
			&"bed": plan.x,
			&"voice": 1.0 if plan.x > 0.0 else 0.0,
			&"tune": plan.y,
			&"answer": plan.z,
			&"clock": 0.0,
			&"march": 0.0,
			&"strain": 0.0,
			&"boss": 0.0,
		}
	var late: float = clampf(float(wave - LATE_WAVE + 1) / 5.0, 0.0, 1.0)
	if lives <= LOW_LIVES:
		late = maxf(late, 0.6)
	return {
		&"bed": 0.85,
		&"voice": 1.0,
		# The tune goes on softly now and then, the late waves leave no room for it.
		&"tune": plan.y * 0.6 * (1.0 - late),
		&"answer": 0.0,
		&"clock": 1.0,
		&"march": clampf(0.25 + 0.75 * float(wave - 1) / float(FULL_WAVE - 1), 0.0, 1.0),
		&"strain": late,
		&"boss": 1.0 if boss else 0.0,
	}


## Share of the building time in which a layer is meant to be heard.
static func share_of(layer: int) -> float:
	var heard: int = 0
	for plan: Vector3 in PLAN:
		heard += 1 if plan[layer] > 0.0 else 0
	return float(heard) / float(PLAN.size())
