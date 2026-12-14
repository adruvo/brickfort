extends SceneTree
## Renders a room with a bot-built maze to out/probe_*.png. A quick look at the 3D art
## without the game around it:
##   godot --path . --resolution 1280x800 -s res://tools/room_probe.gd -- [room] [wave] [ticks]
##   godot --path . --resolution 1280x800 -s res://tools/room_probe.gd -- house [golden]

var _room: RoomView
var _house: HouseView
var _sim: TdSim
var _label: String = "bedroom_12"
var _frame: int = 0


func _initialize() -> void:
	var words: PackedStringArray = OS.get_cmdline_user_args()
	if words.has("house"):
		_house = HouseView.new()
		_label = "house"
		if words.has("golden"):
			_house.golden.fill(true)
		root.add_child(_house)
		return
	var room: int = RoomCatalog.Room.BEDROOM
	var numbers: Array[int] = []
	for word: String in words:
		if RoomCatalog.room_of(word) >= 0:
			room = RoomCatalog.room_of(word)
		elif word.is_valid_int():
			numbers.append(word.to_int())
	var last: int = numbers[0] if not numbers.is_empty() else 12
	var ticks: int = numbers[1] if numbers.size() > 1 else 420
	_label = "%s_%d" % [RoomCatalog.IDS[room], last]
	_sim = TdSim.new(1003, RunSetup.everything(), room)
	var bot: TdBot = TdBot.new(80, TdBot.Style.MAZER)
	for wave: int in last - 1:
		bot.play_build(_sim)
		_sim.start_wave()
		while _sim.phase == TdSim.Phase.WAVE:
			_sim.step()
			_sim.events.clear()
	bot.play_build(_sim)
	_room = RoomView.new()
	_room.room = room
	root.add_child(_room)
	_sim.start_wave()
	for tick: int in ticks:
		_sim.step()
	_sim.events.clear()


func _process(delta: float) -> bool:
	_frame += 1
	var size: Vector2 = Vector2(root.size)
	if _house != null:
		_house.update(0.25)
		_house.fit(size.x / size.y)
		return _finish(size)
	if _frame == 1:
		_room.bind(_sim)
	var portrait: bool = size.y > size.x
	var free: Rect2 = Rect2(0.02, 0.07, 0.96, 0.68) if portrait else Rect2(0.01, 0.1, 0.76, 0.88)
	_room.fit(free, size.x / size.y, not portrait)
	_sim.step()
	for index: int in _sim.events.count():
		_room.play_event(_sim.events, index)
	_sim.events.clear()
	_room.frame(1.0, delta)
	return _finish(size)


func _finish(size: Vector2) -> bool:
	if _frame < 40:
		return false
	var image: Image = root.get_texture().get_image()
	image.save_png("res://out/probe_%s_%dx%d.png" % [_label, int(size.x), int(size.y)])
	return true
