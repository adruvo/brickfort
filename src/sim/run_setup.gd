class_name RunSetup
extends RefCounted
## What a run may use: decided by the meta unlocks and the demo limits, then handed to the
## sim so the rules never look at save data or the store.

## Every profile has the tin soldier, the water pistol and the marble cannon.
var toys: Array[bool] = []
var shapes: Array[int] = BrickCatalog.BASE_SHAPES.duplicate()
var studs: Array[int] = [BrickCatalog.Stud.BOOST]
var stickers: Array[int] = StickerCatalog.BASE.duplicate()
## Is the evening dealt from cards (Evening)? Not in runs saved before there were any.
var cards: bool = false
## The room was won once, so its first waves need not be the lessons any more.
var knows_room: bool = false
## It was at least begun before: the first waves are not the same ones again.
var saw_room: bool = false
## Six toys have to be chosen before the first wave (TdKit).
var picks_kit: bool = false
## Owned toys that stayed on the shelf when the kit was chosen.
var shelf: Array[int] = []
## KeepsakeCatalog.Keepsake taken along, NONE for none.
var keepsake: int = KeepsakeCatalog.NONE


func _init() -> void:
	toys.resize(ToyCatalog.COUNT)
	for toy: int in [ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER, ToyCatalog.Toy.MARBLE]:
		toys[toy] = true


## Everything unlocked: used by tests, the bench and the balance bot.
static func everything() -> RunSetup:
	var setup: RunSetup = RunSetup.new()
	setup.toys.fill(true)
	setup.shapes.append_array(BrickCatalog.FANCY_SHAPES)
	setup.studs = [BrickCatalog.Stud.BOOST, BrickCatalog.Stud.SLOW, BrickCatalog.Stud.COIN]
	setup.stickers = StickerCatalog.all()
	return setup


func allows_toy(toy: int) -> bool:
	return ToyCatalog.is_valid(toy) and toys[toy]


func to_dict() -> Dictionary:
	return {
		"toys": toys.duplicate(),
		"shapes": shapes,
		"studs": studs,
		"stickers": stickers,
		"cards": cards,
		"knows_room": knows_room,
		"saw_room": saw_room,
		"picks_kit": picks_kit,
		"shelf": shelf,
		"keepsake": KeepsakeCatalog.IDS[keepsake] if KeepsakeCatalog.is_valid(keepsake) else "",
	}


static func from_dict(data: Dictionary) -> RunSetup:
	var setup: RunSetup = RunSetup.new()
	var raw_toys: Array = SimJson.array_of(data.get("toys"))
	for index: int in mini(raw_toys.size(), ToyCatalog.COUNT):
		setup.toys[index] = is_same(raw_toys[index], true)
	setup.shapes = SimJson.int_list(data.get("shapes"), 0, BrickCatalog.SHAPE_COUNT - 1)
	setup.studs = SimJson.int_list(data.get("studs"), 1, 3)
	setup.stickers.assign(
		SimJson.int_list(data.get("stickers"), 0, StickerCatalog.COUNT - 1).filter(
			func(sticker: int) -> bool: return not StickerCatalog.RETIRED.has(sticker)
		)
	)
	setup.cards = is_same(data.get("cards"), true)
	setup.picks_kit = is_same(data.get("picks_kit"), true)
	setup.shelf = SimJson.int_list(data.get("shelf"), 0, ToyCatalog.COUNT - 1)
	setup.knows_room = is_same(data.get("knows_room"), true)
	setup.saw_room = is_same(data.get("saw_room"), true)
	setup.keepsake = KeepsakeCatalog.index_of(str(data.get("keepsake", "")))
	if setup.shapes.is_empty():
		setup.shapes = BrickCatalog.BASE_SHAPES.duplicate()
	return setup
