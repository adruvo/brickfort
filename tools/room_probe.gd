extends SceneTree
## Renders the room with a bot-built maze to out/probe_*.png. A quick look at the 3D art
## without the game around it:  godot --path . --resolution 1280x800 -s res://tools/room_probe.gd

var _room: RoomView
var _sim: TdSim
var _frame: int = 0


func _initialize() -> void:
	_sim = TdSim.new(1003, RunSetup.everything())
	var bot: TdBot = TdBot.new(80, TdBot.Style.MAZER)
	for wave: int in 11:
		bot.play_build(_sim)
		_sim.start_wave()
		while _sim.phase == TdSim.Phase.WAVE:
			_sim.step()
			_sim.events.clear()
	bot.play_build(_sim)
	_sim.start_wave()
	for tick: int in 420:
		_sim.step()
	_sim.events.clear()
	_room = RoomView.new()
	root.add_child(_room)


func _process(delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_room.bind(_sim)
	var size: Vector2 = Vector2(root.size)
	var portrait: bool = size.y > size.x
	var free: Rect2 = Rect2(0.02, 0.07, 0.96, 0.68) if portrait else Rect2(0.01, 0.1, 0.76, 0.88)
	_room.fit(free, size.x / size.y, not portrait)
	_sim.step()
	for index: int in _sim.events.count():
		_room.play_event(_sim.events, index)
	_sim.events.clear()
	_room.frame(1.0, delta)
	if _frame == 40:
		var image: Image = root.get_texture().get_image()
		image.save_png("res://out/probe_%dx%d.png" % [int(size.x), int(size.y)])
		return true
	return false
