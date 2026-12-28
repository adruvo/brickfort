class_name KeepsakeCatalog
extends RefCounted
## The keepsakes: one old thing out of a room that the player may take along into the next run. Each
## gives something and takes something, so the same room asks for another way to play. A win in a
## room gives the keepsake of that room, from the second win of the profile on. The order is part
## of the save format.

enum Keepsake { KEY, LIST, BUCKET, PHOTO, MARBLE, CANDLE }

const COUNT: int = 6
const NONE: int = -1
const IDS: PackedStringArray = ["key", "list", "bucket", "photo", "marble", "candle"]

## What each of them does (Rule).
const _RULES: Array[Array] = [
	# The skeleton key: a gift of a card pays double, a wave without one costs coins.
	[[Rule.Kind.CARD_GIFTS, 2.0], [Rule.Kind.EMPTY_WAVE_FEE, 12.0]],
	# The shopping list: many cheap toys, dear upgrades.
	[[Rule.Kind.TOY_PRICE, 0.7], [Rule.Kind.UPGRADE_PRICE, 1.35]],
	# The bucket: one more brick after every wave, less money.
	[[Rule.Kind.WAVE_BRICKS, 1.0], [Rule.Kind.WAVE_COINS, 0.5]],
	# The photograph: two stickers instead of one, few lives.
	[[Rule.Kind.STICKERS_TAKEN, 1.0], [Rule.Kind.MOST_LIVES, 6.0]],
	# The glass marble: few toys of a kind, and all of them stronger.
	[[Rule.Kind.SAME_TOYS, 2.0], [Rule.Kind.DAMAGE, 1.3]],
	# The candle end: every toy sees farther and takes its time.
	[[Rule.Kind.REACH, 0.5], [Rule.Kind.RATE, 0.85]],
]


static func rules(keepsake: int) -> Array:
	return _RULES[keepsake] if is_valid(keepsake) else []


static func is_valid(keepsake: int) -> bool:
	return keepsake >= 0 and keepsake < COUNT


static func index_of(id: String) -> int:
	return IDS.find(id)


## The room whose first win gives it.
static func room_of(keepsake: int) -> int:
	return keepsake


static func name_key(keepsake: int) -> String:
	return "KEEPSAKE_%s" % IDS[keepsake].to_upper() if is_valid(keepsake) else "KEEPSAKE_NONE"


static func text_key(keepsake: int) -> String:
	return name_key(keepsake) + "_TEXT"
