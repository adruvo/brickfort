class_name MenuRoom
extends Node
## The living backdrop of the main menu: the real room with a bot building a maze and
## fighting waves, so the menu shows the game itself.

const LAST_WAVE: int = 12

var room: RoomView = RoomView.new()

var _sim: TdSim
var _bot: TdBot
var _ticker: FixedTick = FixedTick.new(TdSim.TICKS_PER_SECOND, 8)
var _round: int = 0
var _rest: float = 0.0


func _ready() -> void:
	room.doors.numbered = false
	add_child(room)
	_restart()


func _process(delta: float) -> void:
	if _sim.phase == TdSim.Phase.BUILD:
		_rest -= delta
		if _rest <= 0.0:
			_bot.play_build(_sim)
			_sim.start_wave()
			_sim.events.clear()
			room.refresh()
			_ticker.reset()
	elif _sim.phase == TdSim.Phase.WAVE:
		for tick: int in _ticker.advance(delta * 1.5):
			_sim.step()
			for index: int in _sim.events.count():
				room.play_event(_sim.events, index)
			_sim.events.clear()
			if _sim.phase != TdSim.Phase.WAVE:
				_rest = 1.2
				break
	if _sim.is_over() or _sim.wave > LAST_WAVE:
		_restart()
	room.frame(_ticker.alpha() if _sim.phase == TdSim.Phase.WAVE else 1.0, delta)


func _restart() -> void:
	_round += 1
	_sim = TdSim.new(2026 + _round * 17, RunSetup.everything(), room.room)
	_bot = TdBot.new(40 + _round, TdBot.Style.MAZER)
	# Skip the empty first waves: the menu should show a maze right away.
	for wave: int in 4:
		_bot.play_build(_sim)
		_sim.start_wave()
		while _sim.phase == TdSim.Phase.WAVE:
			_sim.step()
			_sim.events.clear()
	room.bind(_sim)
	room.bricks.sync(_sim.grid, false)
	_rest = 0.3
