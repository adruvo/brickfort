class_name MetaCatalog
extends RefCounted
## What stands on the toy shelf, and what a profile may use in a run. Stars buy studs, bricks and
## sticker sheets; the toys come one after the other as gifts (ToyGifts).
## Items marked full belong to the full game: the free version shows them locked.

## The cost of a toy: none, it is given.
const GIFT: int = 0
const ITEMS: Array[Dictionary] = [
	{"id": "stud_coin", "cost": 3, "full": false},
	{"id": "toy_robot", "cost": GIFT, "full": false},
	{"id": "stud_slow", "cost": 8, "full": false},
	{"id": "stickers_a", "cost": 14, "full": false},
	{"id": "toy_top", "cost": GIFT, "full": true},
	{"id": "toy_plane", "cost": GIFT, "full": true},
	{"id": "bricks_fancy", "cost": 20, "full": true},
	{"id": "toy_drum", "cost": GIFT, "full": true},
	{"id": "toy_jack", "cost": GIFT, "full": true},
	{"id": "stickers_b", "cost": 32, "full": true},
	{"id": "toy_clay", "cost": GIFT, "full": true},
	{"id": "toy_lens", "cost": GIFT, "full": true},
	{"id": "stickers_c", "cost": 48, "full": true},
	{"id": "toy_train", "cost": GIFT, "full": true},
	{"id": "stickers_d", "cost": 64, "full": true},
	{"id": "toy_frog", "cost": GIFT, "full": true},
	{"id": "toy_doll", "cost": GIFT, "full": true},
	{"id": "toy_paint", "cost": GIFT, "full": true},
	{"id": "stickers_e", "cost": 80, "full": true},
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
	ToyCatalog.Toy.PAINT: "toy_paint",
	ToyCatalog.Toy.DOLL: "toy_doll",
	ToyCatalog.Toy.FROG: "toy_frog",
}
const _STUD_UNLOCKS: Dictionary[String, int] = {
	"stud_coin": BrickCatalog.Stud.COIN,
	"stud_slow": BrickCatalog.Stud.SLOW,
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


## Does it come as a gift after a run?
static func is_gift(id: String) -> bool:
	return has_item(id) and cost(id) == GIFT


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
	for id: String in _STUD_UNLOCKS:
		if _has(unlocked, id, full_game):
			setup.studs.append(_STUD_UNLOCKS[id])
	if _has(unlocked, "bricks_fancy", full_game):
		setup.shapes.append_array(BrickCatalog.FANCY_SHAPES)
	for id: String in ids():
		if _has(unlocked, id, full_game):
			setup.stickers.append_array(stickers_of(id))
	return setup


## The unlock that gives a toy, "" for the toys every profile has.
static func unlock_of_toy(toy: int) -> String:
	return _TOY_UNLOCKS.get(toy, "")


## The toy an unlock gives, -1 when it gives something else.
static func toy_of(id: String) -> int:
	var toy: Variant = _TOY_UNLOCKS.find_key(id)
	return -1 if toy == null else int(str(toy))


## The special stud an unlock gives, NONE when it gives something else.
static func stud_of(id: String) -> int:
	return _STUD_UNLOCKS.get(id, BrickCatalog.Stud.NONE)


## The stickers an unlock gives.
static func stickers_of(id: String) -> Array[int]:
	match id:
		"stickers_a":
			return StickerCatalog.SHEET_A
		"stickers_b":
			return StickerCatalog.SHEET_B
		"stickers_c":
			return StickerCatalog.SHEET_C
		"stickers_d":
			return StickerCatalog.SHEET_D
		"stickers_e":
			return StickerCatalog.SHEET_E
	return []


## May this profile start a run in the room? Every room but the first belongs to the full game and
## has a door with keys (Road).
static func room_open(data: Dictionary, room: int, full_game: bool) -> bool:
	if not RoomCatalog.is_valid(room):
		return false
	if RoomCatalog.needs_full_game(room) and not full_game:
		return false
	return Road.door_open(data, room)


## The endless run of a room needs a win there, and some wins at all. Part of the full game.
static func endless_open(data: Dictionary, room: int, full_game: bool) -> bool:
	if not full_game or not room_open(data, room, full_game):
		return false
	return Road.endless_open(data) and MetaProgress.room_wins(data, room) > 0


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
	var plan_data: Dictionary = SimJson.dict_of(sim_data.get("plan"))
	plan.load_dict(plan_data)
	if plan.endless or not plan.twists.is_empty() or plan_data.has("night"):
		return false
	return not RoomCatalog.needs_full_game(room) and rung <= LadderCatalog.FREE_MAX


## Highest ladder step this profile may start in the room: one above the best step won in the whole
## house, so nobody climbs the same step five times. A room that was never won has none.
static func open_rung(data: Dictionary, room: int, full_game: bool) -> int:
	if not Road.ladder_open(data):
		return 0
	if MetaProgress.room_rung(data, room) < 0:
		return 0
	return LadderCatalog.highest_open(MetaProgress.best_rung(data), full_game)


static func _has(unlocked: Array, id: String, full_game: bool) -> bool:
	if needs_full_game(id) and not full_game:
		return false
	return unlocked.has(id)


static func _item(id: String) -> Dictionary:
	for item: Dictionary in ITEMS:
		if item["id"] == id:
			return item
	return {}
