class_name HelpParcel
extends RefCounted
## Teddy's parcel: an open helping hand for a room that was not won yet. Every lost run adds
## one gift to the next try there, the first win ends it. The results and the room select
## screen name the gifts, and the player can leave the parcel closed. For the two hardest rooms
## something is packed before the first try.

enum Gift { BRICK, COINS, STICKER, LIVES }

## One gift per lost run, in this order.
const ORDER: Array[int] = [Gift.BRICK, Gift.COINS, Gift.STICKER, Gift.LIVES]
const MAX: int = 4
## Gifts that lie ready before anything was lost, by room.
const PACKED: Dictionary[int, int] = {RoomCatalog.Room.ATTIC: 2, RoomCatalog.Room.CELLAR: 2}
const BRICKS: int = 2
const COINS: int = 60
const LIVES: int = 5
const _IDS: PackedStringArray = ["BRICK", "COINS", "STICKER", "LIVES"]


## The rules of the first count gifts (Rule).
static func rules(count: int) -> Array:
	var result: Array = []
	for index: int in clampi(count, 0, MAX):
		match ORDER[index]:
			Gift.BRICK:
				result.append([Rule.Kind.BRICKS, BRICKS])
			Gift.COINS:
				result.append([Rule.Kind.COINS, COINS])
			Gift.STICKER:
				result.append([Rule.Kind.STICKER_FIRST, 1.0])
			Gift.LIVES:
				result.append([Rule.Kind.LIVES, LIVES])
	return result


## Key of the short name of a gift, for example "+2 bricks".
static func name_key(index: int) -> String:
	return "GIFT_%s" % _IDS[ORDER[index]] if index >= 0 and index < MAX else ""


## The first count gifts in one line. translate is the tr call of a node.
static func line(count: int, translate: Callable) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for index: int in clampi(count, 0, MAX):
		var text: String = translate.call(name_key(index))
		parts.append(text.format({"bricks": BRICKS, "coins": COINS, "lives": LIVES}))
	return ", ".join(parts)
