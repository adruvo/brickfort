class_name RoomMusic
extends RefCounted
## Plays the music of MusicBook for a run, the menu and the pages between: which theme, and which
## of its layers after MusicPlan. Watches the run, decides nothing in it.

const CHANGE: float = 2.5
## Seconds after the end of a run until the box says how it went, and until the menu is heard
## under the results.
const STING_AFTER: float = 0.8
const REST: float = 8.0
## Seconds between two looks at the run.
const LOOK: float = 0.25

var _clock: float = 0.0
var _look: float = 0.0
## Seconds since the end of the run, below 0 while it goes on.
var _over: float = -1.0
var _won: bool = false


static func theme_of(room: int) -> StringName:
	return StringName(RoomCatalog.IDS[room])


## Every frame of a run.
func listen(delta: float, sim: TdSim) -> void:
	_clock += delta
	if _over >= 0.0:
		_after(delta)
		return
	_look -= delta
	if _look > 0.0:
		return
	_look = LOOK
	Audio.music.play(theme_of(sim.room), CHANGE)
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var boss: bool = fighting and _boss_walks(sim.enemies)
	Audio.music.set_levels(
		MusicPlan.levels(int(_clock / MusicPlan.STRETCH), sim.wave, fighting, sim.lives, boss)
	)


## In the menu, every frame. The first thing somebody hears who opens the game is the tune.
func idle(delta: float) -> void:
	rest(int(_clock / MusicPlan.STRETCH))
	_clock += delta


## The run is over: the room falls silent.
func end(won: bool) -> void:
	_over = 0.0
	_won = won
	Audio.music.stop(STING_AFTER)


## The box says how it went, then the house is quiet. The ending asks for its own theme.
func _after(delta: float) -> void:
	var before: float = _over
	_over += delta
	if before < STING_AFTER and _over >= STING_AFTER:
		Audio.music.sting(MusicBook.VICTORY if _won else MusicBook.DEFEAT, 0.0)
	if before < REST and _over >= REST and Audio.music.current() == &"":
		rest(1, 6.0)


## A boss or a guest: both have the last layer of the room.
static func _boss_walks(bugs: TdEnemies) -> bool:
	for index: int in bugs.count:
		var kind: int = bugs.kind[index]
		if bugs.alive[index] == 1 and (EnemyCatalog.is_boss(kind) or EnemyCatalog.is_guest(kind)):
			return true
	return false


## In the menu and on the pages after a run.
static func rest(stretch: int, fade: float = 2.5) -> void:
	Audio.music.play(MusicBook.MENU, fade)
	Audio.music.set_levels(MusicPlan.levels(stretch, 1, false, TdSim.START_LIVES, false))


static func ending() -> void:
	Audio.music.play(MusicBook.ENDING, 1.5)
	Audio.music.set_levels({&"bed": 1.0, &"tune": 1.0, &"strings": 1.0})
