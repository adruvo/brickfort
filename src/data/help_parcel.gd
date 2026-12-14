class_name HelpParcel
extends RefCounted
## Teddy's parcel: an open helping hand for a room that was not won yet. Every lost run adds
## one gift to the next try there, the first win ends it. The results and the room select
## screen name the gifts, and the player can leave the parcel closed.

enum Gift { BRICK, COINS, STICKER, LIVES }

## One gift per lost run, in this order.
const ORDER: Array[int] = [Gift.BRICK, Gift.COINS, Gift.STICKER, Gift.LIVES]
const MAX: int = 4
const BRICKS: int = 2
const COINS: int = 60
const LIVES: int = 5
const _IDS: PackedStringArray = ["BRICK", "COINS", "STICKER", "LIVES"]


## Gifts of the next normal run in the room on step 0 of the ladder.
static func size(data: Dictionary, room: int) -> int:
	if MetaProgress.help_off(data):
		return 0
	return waiting(data, room)


## Gifts that lie ready for the room, also while the player wants none.
static func waiting(data: Dictionary, room: int) -> int:
	if MetaProgress.room_wins(data, room) > 0:
		return 0
	return clampi(MetaProgress.room_losses(data, room), 0, MAX)


static func has(count: int, gift: Gift) -> bool:
	return ORDER.find(gift) < count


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
