class_name StairsCatalog
extends RefCounted
## What lies on the stairs between two rooms of a long night. Two things are offered, one goes along
## into the next room. None of them is a number: each one asks for another way of building.

## TOWER: a brick with its toys. DOOR: nobody heard anything, so nobody brings a cap. The next three
## are luggage for the bugs. SHELF: a toy that was not in the kit, for the rest of the night.
enum Thing { NONE, TOWER, DOOR, CRACKERS, JAM, MUSIC, SHELF }

const COUNT: int = 7
const IDS: PackedStringArray = ["none", "tower", "door", "crackers", "jam", "music", "shelf"]
const OFFER: int = 2
## The first room from which on the bugs know two toys.
const TWO_KNOWN: int = 3
## Every so many bugs one brings a cap against the toys they know.
const CAP_EVERY: int = 4
const CAPS_MAX: int = 12


## What the bugs of every wave carry with this thing: Vector2i(LuggageCatalog.Item, how many).
static func luggage(thing: int) -> Vector2i:
	match thing:
		Thing.CRACKERS:
			return Vector2i(LuggageCatalog.Item.FIRECRACKER, 4)
		Thing.JAM:
			return Vector2i(LuggageCatalog.Item.JAM, 3)
		Thing.MUSIC:
			return Vector2i(LuggageCatalog.Item.MUSIC_BOX, 2)
	return Vector2i.ZERO


static func known(leg: int) -> int:
	return 2 if leg >= TWO_KNOWN else 1


static func caps(bugs: int) -> int:
	@warning_ignore("integer_division")
	return mini(bugs / CAP_EVERY, CAPS_MAX)


static func thing_of(id: String) -> int:
	return maxi(IDS.find(id), Thing.NONE)


static func name_key(thing: int) -> String:
	return "STAIRS_%s" % IDS[thing].to_upper()


static func text_key(thing: int) -> String:
	return name_key(thing) + "_TEXT"
