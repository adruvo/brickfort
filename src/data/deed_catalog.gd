class_name DeedCatalog
extends RefCounted
## The deeds: three promises for every room, about its maze or its toys, chosen before a run in a
## room that was won (docs/road.md). Each asks for another way of playing. The ids are save format.

enum Deed {
	SHORT_WAY,
	HANDFUL,
	ISLANDS,
	DRY_FEET,
	PANTRY,
	CLEAN_EDGE,
	HALF_WOUND,
	TWO_EACH,
	TUB,
	OFF_DUTY,
	FOUR_KINDS,
	HALF,
	PARKING,
	TERRACE,
	PATCH,
	DRY_GUNS,
	WADERS,
	HANDS_OFF,
}

const COUNT: int = 18
const NONE: int = -1
const PER_ROOM: int = 3
const IDS: PackedStringArray = [
	"short_way",
	"handful",
	"islands",
	"dry_feet",
	"pantry",
	"clean_edge",
	"half_wound",
	"two_each",
	"tub",
	"off_duty",
	"four_kinds",
	"half",
	"parking",
	"terrace",
	"patch",
	"dry_guns",
	"waders",
	"hands_off",
]
## The most that keeps the promise.
const LIMIT: PackedInt32Array = [30, 12, 0, 0, 0, 0, 0, 2, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0]
## The first wave it counts in: before it nobody has the bricks for it.
const FROM_WAVE: PackedInt32Array = [1, 1, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 7, 1]
## Promises about the toys, whatever the maze looks like.
const ABOUT_TOYS: Array[int] = [
	Deed.HANDFUL,
	Deed.HALF_WOUND,
	Deed.TWO_EACH,
	Deed.OFF_DUTY,
	Deed.FOUR_KINDS,
	Deed.DRY_GUNS,
	Deed.HANDS_OFF,
]
## Steps through the water that the way has to have.
const WET_STEPS: int = 9
## Deeds up to 0.25.0 whose place another one took. Who did the old one has done the new one.
const _BEFORE: Dictionary[String, int] = {
	"open_middle": Deed.HANDFUL,
	"all_pipe": Deed.HALF_WOUND,
	"wet_strip": Deed.TWO_EACH,
	"beam": Deed.FOUR_KINDS,
	"scales": Deed.OFF_DUTY,
}
## Cells that stay free of bricks.
const _AREAS: Dictionary[int, Array] = {
	Deed.PANTRY: [Rect2i(7, 0, 4, 15)],
	Deed.CLEAN_EDGE:
	[Rect2i(0, 0, 1, 15), Rect2i(10, 0, 1, 15), Rect2i(0, 0, 11, 1), Rect2i(0, 14, 11, 1)],
	Deed.TUB: [Rect2i(0, 0, 4, 12)],
	Deed.HALF: [Rect2i(0, 11, 11, 4)],
	Deed.TERRACE: [Rect2i(0, 10, 11, 5)],
	Deed.PATCH: [Rect2i(8, 4, 3, 7)],
}
## No brick lies so many cells or less beside a place of the wagon.
const PARKING_FAR: int = 2
## A word given is paid in advance: the first gifts of a parcel (HelpParcel) at the start.
const GIFTS: int = 3


static func is_valid(deed: int) -> bool:
	return deed >= 0 and deed < COUNT


static func deed_of(id: String) -> int:
	return IDS.find(id)


## The rules a promise brings along (Rule).
static func rules(deed: int) -> Array:
	return HelpParcel.rules(GIFTS) if is_valid(deed) else []


## A deed out of the list of the ones that are done, which may be from before 0.24.0.
static func done_of(id: String) -> int:
	return _BEFORE.get(id, deed_of(id))


static func room_of(deed: int) -> int:
	@warning_ignore("integer_division")
	return deed / PER_ROOM


static func of_room(room: int) -> Array[int]:
	var deeds: Array[int] = []
	deeds.assign(range(room * PER_ROOM, (room + 1) * PER_ROOM))
	return deeds


## Does the promise hold with this count?
static func holds(deed: int, count: int) -> bool:
	return count <= LIMIT[deed]


## How far a count is away from the promise, 0 when it holds.
static func miss(deed: int, count: int) -> int:
	return maxi(count - LIMIT[deed], 0)


## Is the promise that some cells stay free of bricks?
static func has_area(deed: int) -> bool:
	return _AREAS.has(deed) or deed == Deed.PARKING


## Is a brick on this cell against the promise, whatever else lies there? stops: the places of the
## wagon.
static func bars_brick(deed: int, cell: Vector2i, stops: Array[Vector2i]) -> bool:
	for area: Rect2i in _AREAS.get(deed, []):
		if area.has_point(cell):
			return true
	if deed != Deed.PARKING:
		return false
	for stop: Vector2i in stops:
		var off: Vector2i = (stop - cell).abs()
		if maxi(off.x, off.y) <= PARKING_FAR:
			return true
	return false


## The cells to mark with chalk, empty for a promise about the way.
static func marks(deed: int, stops: Array[Vector2i]) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not is_valid(deed):
		return cells
	for index: int in RugSize.SIZE:
		var cell: Vector2i = RugSize.cell_of(index)
		if bars_brick(deed, cell, stops):
			cells.append(cell)
	return cells


static func name_key(deed: int) -> String:
	return "DEED_%s" % IDS[deed].to_upper() if is_valid(deed) else "DEED_NONE"


static func text_key(deed: int) -> String:
	return name_key(deed) + "_TEXT"
