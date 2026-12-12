class_name MetaCatalog
extends RefCounted
## What stars can unlock on the toy shelf, and what a profile may use in a run.
## Items marked full belong to the full game: the free version shows them locked.

const ITEMS: Array[Dictionary] = [
	{"id": "stud_coin", "cost": 3, "full": false},
	{"id": "toy_robot", "cost": 6, "full": false},
	{"id": "stud_slow", "cost": 8, "full": false},
	{"id": "stickers_a", "cost": 10, "full": false},
	{"id": "toy_plane", "cost": 12, "full": true},
	{"id": "bricks_fancy", "cost": 12, "full": true},
	{"id": "stickers_b", "cost": 15, "full": true},
]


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
	if _has(unlocked, "toy_robot", full_game):
		setup.toys[ToyCatalog.Toy.ROBOT] = true
	if _has(unlocked, "toy_plane", full_game):
		setup.toys[ToyCatalog.Toy.PLANE] = true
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
	return setup


## The unlock that gives a toy, "" for the toys every profile has.
static func unlock_of_toy(toy: int) -> String:
	if toy == ToyCatalog.Toy.ROBOT:
		return "toy_robot"
	if toy == ToyCatalog.Toy.PLANE:
		return "toy_plane"
	return ""


static func _has(unlocked: Array, id: String, full_game: bool) -> bool:
	if needs_full_game(id) and not full_game:
		return false
	return unlocked.has(id)


static func _item(id: String) -> Dictionary:
	for item: Dictionary in ITEMS:
		if item["id"] == id:
			return item
	return {}
