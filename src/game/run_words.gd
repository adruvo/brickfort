class_name RunWords
extends RefCounted
## A run in words, for the pause and the ribbons: where it stands and which rules bend it.


## The room, the kind of run and the wave.
static func where(sim: TdSim, start: RunStart, translate: Callable) -> String:
	var parts: PackedStringArray = [_say(translate, RoomCatalog.name_key(sim.room))]
	if not start.daily_key.is_empty():
		parts.append(_say(translate, "CHALLENGE_DAILY"))
	elif not start.week.is_empty():
		parts.append(_say(translate, "CHALLENGE_WEEKLY"))
	elif sim.plan.endless:
		parts.append(_say(translate, "ROOMS_ENDLESS"))
	elif sim.rung > 0:
		parts.append(_say(translate, "PAUSE_STEP").format({"step": sim.rung}))
	if sim.plan.is_puzzle():
		return "  -  ".join(parts)
	var values: Dictionary[String, int] = {"wave": sim.wave, "count": WaveTable.COUNT}
	var key: String = "HUD_WAVE_ENDLESS" if sim.plan.endless else "HUD_WAVE"
	parts.append(_say(translate, key).format(values))
	return "  -  ".join(parts)


## The rules of this week, one per line.
static func twists(sim: TdSim, translate: Callable) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for twist: int in sim.plan.twists:
		var title: String = _say(translate, TwistCatalog.name_key(twist))
		lines.append("%s: %s" % [title, _say(translate, TwistCatalog.text_key(twist))])
	return "\n".join(lines)


## Number and name of the puzzle box, "" in any other run.
static func puzzle_title(sim: TdSim, number: int, translate: Callable) -> String:
	if not sim is TdPuzzleSim:
		return ""
	var box: TdPuzzleSim = sim
	return "%d. %s" % [number, _say(translate, box.puzzle.name_key())]


static func _say(translate: Callable, key: String) -> String:
	var text: String = translate.call(key)
	return text
