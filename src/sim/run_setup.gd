class_name RunSetup
extends RefCounted
## What a run may use: decided by the meta unlocks and the demo limits, then handed to the
## sim so the rules never look at save data or the store.

var toys: Array[bool] = [true, false, true, false, true, false, false, false, false, false, false]
var shapes: Array[int] = BrickCatalog.BASE_SHAPES.duplicate()
var studs: Array[int] = [BrickCatalog.Stud.BOOST]
var stickers: Array[int] = StickerCatalog.BASE.duplicate()


## Everything unlocked: used by tests, the bench and the balance bot.
static func everything() -> RunSetup:
	var setup: RunSetup = RunSetup.new()
	setup.toys.fill(true)
	setup.shapes.append_array(BrickCatalog.FANCY_SHAPES)
	setup.studs = [BrickCatalog.Stud.BOOST, BrickCatalog.Stud.SLOW, BrickCatalog.Stud.COIN]
	setup.stickers.append_array(StickerCatalog.SHEET_A)
	setup.stickers.append_array(StickerCatalog.SHEET_B)
	setup.stickers.append_array(StickerCatalog.SHEET_C)
	setup.stickers.append_array(StickerCatalog.SHEET_D)
	return setup


func allows_toy(toy: int) -> bool:
	return ToyCatalog.is_valid(toy) and toys[toy]


func to_dict() -> Dictionary:
	return {"toys": toys.duplicate(), "shapes": shapes, "studs": studs, "stickers": stickers}


static func from_dict(data: Dictionary) -> RunSetup:
	var setup: RunSetup = RunSetup.new()
	var raw_toys: Array = SimJson.array_of(data.get("toys"))
	for index: int in mini(raw_toys.size(), ToyCatalog.COUNT):
		setup.toys[index] = raw_toys[index] == true
	setup.shapes = SimJson.int_list(data.get("shapes"), 0, BrickCatalog.SHAPE_COUNT - 1)
	setup.studs = SimJson.int_list(data.get("studs"), 1, 3)
	setup.stickers = SimJson.int_list(data.get("stickers"), 0, StickerCatalog.COUNT - 1)
	if setup.shapes.is_empty():
		setup.shapes = BrickCatalog.BASE_SHAPES.duplicate()
	return setup
