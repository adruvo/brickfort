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
	elif NightRun.plan_of(sim) != null:
		parts.insert(0, night_line(sim.plan.to_dict(), translate))
	elif sim.plan.endless:
		parts.append(_say(translate, "ROOMS_ENDLESS"))
	elif sim.rung > 0:
		parts.append(_say(translate, "PAUSE_STEP").format({"step": sim.rung}))
	if KeepsakeCatalog.is_valid(sim.setup.keepsake):
		parts.append(_say(translate, KeepsakeCatalog.name_key(sim.setup.keepsake)))
	if sim.plan.is_puzzle():
		return "  -  ".join(parts)
	var values: Dictionary[String, int] = {"wave": sim.wave, "count": sim.plan.last_wave()}
	var key: String = "HUD_WAVE_ENDLESS" if sim.plan.endless else "HUD_WAVE"
	parts.append(_say(translate, key).format(values))
	return "  -  ".join(parts)


## "Long night 2, room 3/5" out of the plan of a run or of a save, "" for every other run.
static func night_line(plan: Dictionary, translate: Callable) -> String:
	var night: Dictionary = SimJson.dict_of(plan.get("night"))
	if night.is_empty():
		return ""
	var number: int = SimJson.int_of(night.get("number"))
	var values: Dictionary[String, int] = {
		"night": number,
		"room": SimJson.int_of(night.get("leg")) + 1,
		"rooms":
		(
			SoftCatalog.NIGHT_ROOMS
			if SimJson.int_of(plan.get("soft")) > 0
			else NightCatalog.rooms_of(number)
		),
	}
	var key: String = "NIGHT_WHERE"
	if number == NightCatalog.SHORT_NIGHT:
		key = "NIGHT_SHORT_WHERE"
	return _say(translate, key).format(values)


## What bends this run, one rule per line, with the place in a long night above.
static func twists(sim: TdSim, translate: Callable) -> String:
	var lines: PackedStringArray = PackedStringArray()
	if NightRun.plan_of(sim) != null:
		lines.append(night_line(sim.plan.to_dict(), translate))
	lines.append_array(rules(sim.plan.twists, translate))
	lines.append_array(whims(sim.plan, sim.wave, translate))
	return "\n".join(lines)


static func rules(bent: Array[int], translate: Callable) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for twist: int in bent:
		var title: String = _say(translate, TwistCatalog.name_key(twist))
		lines.append("%s: %s" % [title, _say(translate, TwistCatalog.text_key(twist))])
	return lines


## One that sleeps still is told by its name when the house stirs, before that only its wave.
static func whims(plan: WavePlan, wave: int, translate: Callable) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for whim: int in plan.whims:
		if whim == plan.whims[-1] and wave < plan.wakes - WhimCatalog.NOTICE:
			lines.append(_say(translate, "RUN_WHIM_LATER").format({"wave": plan.wakes}))
			continue
		var title: String = _say(translate, WhimCatalog.name_key(whim))
		lines.append("%s: %s" % [title, _say(translate, WhimCatalog.text_key(whim))])
	return lines


## Number and name of the puzzle box, "" in any other run.
static func puzzle_title(sim: TdSim, number: int, translate: Callable) -> String:
	if not sim is TdPuzzleSim:
		return ""
	var box: TdPuzzleSim = sim
	return "%d. %s" % [number, _say(translate, box.puzzle.name_key())]


static func _say(translate: Callable, key: String) -> String:
	var text: String = translate.call(key)
	return text


## How the card of the last wave ended, on a line of its own. "" when it had no gift.
static func card(sim: TdSim, translate: Callable) -> String:
	var paid: Vector3i = sim.cards.paid
	if paid.y == CardCatalog.Gift.NONE:
		return ""
	if paid.z <= 0:
		return "\n" + _say(translate, "CARD_LOST")
	var words: String = gift(paid.y, paid.z, translate)
	return "\n" + _say(translate, "CARD_KEPT").format({"gift": words})


## "+140 coins"
static func gift(kind: int, many: int, translate: Callable) -> String:
	return _say(translate, CardCatalog.gift_key(kind)).format({"count": many})
