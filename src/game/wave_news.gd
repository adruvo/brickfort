class_name WaveNews
extends RefCounted
## What the lane of the tray tells as a wave begins, one thing after the other: a new bug, what
## somebody carries for the first time, and the finger of the player until it was used once.

## How long a short piece of news stays, longer ones as long as they take to read.
const SECONDS: float = 4.5
const PAUSE: float = 0.3
## The flick is told in the first waves of a run, twice in all: who does not want it has peace then.
const FLICK_WAVES: int = 3
const FLICK_TOLD: Array[String] = ["flick_told_1", "flick_told_2"]


## Collects the news of the wave that begins and remembers what was told.
static func of(sim: TdSim) -> PackedStringArray:
	var news: PackedStringArray = PackedStringArray()
	var bug: String = _bug(sim)
	if not bug.is_empty():
		news.append(bug)
	for thing: Vector2i in sim.plan.luggage(sim.wave):
		var id: String = "load_%s" % LuggageCatalog.IDS[thing.x]
		if not BuildTips.seen(id):
			BuildTips.mark(id)
			news.append(_tr(LuggageCatalog.text_key(thing.x)))
	var next: int = FLICK_TOLD.find_custom(func(id: String) -> bool: return not BuildTips.seen(id))
	var untold: bool = sim.wave <= FLICK_WAVES and not BuildTips.seen("flick") and next >= 0
	if TdFlick.allowed(sim.plan) and untold:
		BuildTips.mark(FLICK_TOLD[next])
		var pad: bool = InputHints.device == InputGlyphs.Device.GAMEPAD
		news.insert(mini(1, news.size()), _tr(BuildTips.worded("TIP_FLICK", pad)))
	return news


## Tells them. A boss on the rug or the end of the wave cuts the rest short.
static func tell(game: Game) -> void:
	var sim: TdSim = game.sim
	var news: PackedStringArray = of(sim)
	var wave: int = sim.wave
	var wait: float = 0.0
	for index: int in news.size():
		var from: float = wait
		wait += maxf(SECONDS, Letters.reading(news[index])) + PAUSE
		if index == 0:
			game.hud.banner(news[index], SECONDS)
			continue
		var later: Callable = func() -> void:
			var same: bool = sim.phase == TdSim.Phase.WAVE and sim.wave == wave
			if same and TdAreas.boss_of(sim.enemies) < 0:
				game.hud.banner(news[index], SECONDS)
		game.create_tween().tween_callback(later).set_delay(from)


## The words for a bug the first time a run meets it, "" for old friends.
static func _bug(sim: TdSim) -> String:
	var kind: int = sim.plan.new_kind(sim.wave)
	# The bugs of the bedroom are old friends in the rooms behind it.
	var later: bool = sim.room != RoomCatalog.Room.BEDROOM
	if kind <= EnemyCatalog.Kind.ANT or (later and kind < EnemyCatalog.Kind.ROACH):
		return ""
	return _tr("BUG_%s_TEXT" % EnemyCatalog.IDS[kind].to_upper())


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
