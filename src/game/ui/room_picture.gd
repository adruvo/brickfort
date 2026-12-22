class_name RoomPicture
extends SubViewport
## A picture of a room for the room select screen: the real 3D room with a maze a bot
## built, rendered once.

const SIZE: Vector2i = Vector2i(900, 560)
const WAVES: int = 5
const SEED: int = 2031

var room: int = RoomCatalog.Room.BEDROOM

var _view: RoomView = RoomView.new()


static func create(room_id: int) -> RoomPicture:
	var picture: RoomPicture = RoomPicture.new()
	picture.room = room_id
	return picture


func _ready() -> void:
	size = SIZE
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ONCE
	_view.room = room
	_view.doors.numbered = false
	add_child(_view)
	var sim: TdSim = TdSim.new(SEED, RunSetup.everything(), room)
	var bot: TdBot = TdBot.new(5, TdBot.Style.MAZER)
	for wave: int in WAVES:
		bot.play_build(sim)
		sim.start_wave()
		var guard: int = 0
		while sim.phase == TdSim.Phase.WAVE and (wave < WAVES - 1 or guard < 240):
			sim.step()
			sim.events.clear()
			guard += 1
	_view.bind(sim)
	_view.path.visible = false
	_view.frame(1.0, 0.016)
	_view.fit(Rect2(0.02, 0.02, 0.96, 0.96), float(SIZE.x) / float(SIZE.y), true, 1.12)
