class_name MetaCatalog
extends RefCounted
## What stars can unlock on the toy shelf, and what a profile may use in a run.
## Items marked full belong to the full game: the free version shows them locked.

const ITEMS: Array[Dictionary] = [
	{"id": "stud_coin", "cost": 3, "full": false},
	{"id": "toy_robot", "cost": 6, "full": false},
	{"id": "stud_slow", "cost": 8, "full": false},
	{"id": "stickers_a", "cost": 10, "full": false},
	{"id": "toy_top", "cost": 9, "full": true},
	{"id": "toy_plane", "cost": 12, "full": true},
	{"id": "bricks_fancy", "cost": 12, "full": true},
	{"id": "toy_drum", "cost": 12, "full": true},
	{"id": "toy_jack", "cost": 14, "full": true},
	{"id": "stickers_b", "cost": 15, "full": true},
	{"id": "toy_clay", "cost": 14, "full": true},
	{"id": "toy_lens", "cost": 16, "full": true},
	{"id": "stickers_c", "cost": 18, "full": true},
	{"id": "toy_train", "cost": 18, "full": true},
	{"id": "stickers_d", "cost": 20, "full": true},
]
const _TOY_UNLOCKS: Dictionary[int, String] = {
	ToyCatalog.Toy.ROBOT: "toy_robot",
	ToyCatalog.Toy.PLANE: "toy_plane",
	ToyCatalog.Toy.TOP: "toy_top",
	ToyCatalog.Toy.DRUM: "toy_drum",
	ToyCatalog.Toy.JACK: "toy_jack",
	ToyCatalog.Toy.CLAY: "toy_clay",
	ToyCatalog.Toy.LENS: "toy_lens",
	ToyCatalog.Toy.TRAIN: "toy_train",
}


static func ids() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for item: Dictionary in ITEMS:
		result.append(str(item["id"]))
	return result


static func has_item(id: String) -> bool:
	return not _item(id).is_empty()


static func cost(id: String) -> int:
	var item: Dictionary = _item(id)
	var value: int = item.get("cost", 0)
	return value


static func needs_full_game(id: String) -> bool:
	return _item(id).get("full", false) == true


static func name_key(id: String) -> String:
	return "UNLOCK_%s_NAME" % id.to_upper()


static func text_key(id: String) -> String:
	return "UNLOCK_%s_TEXT" % id.to_upper()


## The run setup for a profile. Full game items count only when the game is owned.
static func setup_for(unlocked: Array, full_game: bool) -> RunSetup:
	var setup: RunSetup = RunSetup.new()
	for toy: int in _TOY_UNLOCKS:
		if _has(unlocked, _TOY_UNLOCKS[toy], full_game):
			setup.toys[toy] = true
	if _has(unlocked, "stud_coin", full_game):
		setup.studs.append(BrickCatalog.Stud.COIN)
	if _has(unlocked, "stud_slow", full_game):
		setup.studs.append(BrickCatalog.Stud.SLOW)
	if _has(unlocked, "bricks_fancy", full_game):
		setup.shapes.append_array(BrickCatalog.FANCY_SHAPES)
	if _has(unlocked, "stickers_a", full_game):
		setup.stickers.append_array(StickerCatalog.SHEET_A)
	if _has(unlocked, "stickers_b", full_game):
		setup.stickers.append_array(StickerCatalog.SHEET_B)
	if _has(unlocked, "stickers_c", full_game):
		setup.stickers.append_array(StickerCatalog.SHEET_C)
	if _has(unlocked, "stickers_d", full_game):
		setup.stickers.append_array(StickerCatalog.SHEET_D)
	return setup


## The unlock that gives a toy, "" for the toys every profile has.
static func unlock_of_toy(toy: int) -> String:
	return _TOY_UNLOCKS.get(toy, "")


## May this profile start a run in the room? Every room but the first belongs to the full
## game and opens once the room before it was played far enough (or was won before).
static func room_open(data: Dictionary, room: int, full_game: bool) -> bool:
	if not RoomCatalog.is_valid(room):
		return false
	if room == RoomCatalog.Room.BEDROOM:
		return true
	if RoomCatalog.needs_full_game(room) and not full_game:
		return false
	var first: int = RoomCatalog.before(room)
	if not room_open(data, first, full_game):
		return false
	return MetaProgress.room_best_wave(data, first) >= RoomCatalog.NEXT_ROOM_WAVE


## The endless run of a room opens with the first win there. Part of the full game.
static func endless_open(data: Dictionary, room: int, full_game: bool) -> bool:
	if not full_game or not room_open(data, room, full_game):
		return false
	return MetaProgress.room_wins(data, room) > 0


## May the saved run go on? A run in a room of the full game waits until it is back.
static func can_continue(data: Dictionary, full_game: bool) -> bool:
	if not MetaProgress.has_saved_run(data):
		return false
	var sim_data: Dictionary = SimJson.dict_of(MetaProgress.saved_run(data).get("sim"))
	var room: int = RoomCatalog.room_of(str(sim_data.get("room", RoomCatalog.IDS[0])))
	var rung: int = SimJson.int_of(sim_data.get("rung"))
	if not RoomCatalog.is_valid(room):
		return false
	if full_game:
		return true
	var plan: WavePlan = WavePlan.new()
	plan.load_dict(SimJson.dict_of(sim_data.get("plan")))
	if plan.endless or not plan.twists.is_empty():
		return false
	return not RoomCatalog.needs_full_game(room) and rung <= LadderCatalog.FREE_MAX


## Highest ladder step this profile may start in the room.
static func open_rung(data: Dictionary, room: int, full_game: bool) -> int:
	return LadderCatalog.highest_open(MetaProgress.room_rung(data, room), full_game)


static func _has(unlocked: Array, id: String, full_game: bool) -> bool:
	if needs_full_game(id) and not full_game:
		return false
	return unlocked.has(id)


static func _item(id: String) -> Dictionary:
	for item: Dictionary in ITEMS:
		if item["id"] == id:
			return item
	return {}
