class_name KeepsakeCatalog
extends RefCounted
## The keepsakes: one old thing out of a room that the player may take along into the next run. Each
## gives something and takes something, so the same room asks for another way to play. A win in a
## room gives the keepsake of that room, from the second win of the profile on. The order is part
## of the save format.

enum Keepsake { KEY, LIST, BUCKET, PHOTO, MARBLE }

const COUNT: int = 5
const NONE: int = -1
const IDS: PackedStringArray = ["key", "list", "bucket", "photo", "marble"]

# The numbers of the rules.
## The skeleton key: a kept dare pays double, one that is left costs coins.
const KEY_GIFTS: int = 2
const KEY_FEE: int = 12
## The shopping list: many cheap toys, dear upgrades.
const LIST_TOYS: float = 0.7
const LIST_UPGRADES: float = 1.35
## The bucket: one more brick after every wave, less money.
const BUCKET_BRICKS: int = 1
const BUCKET_BONUS: float = 0.5
## The photograph: two stickers instead of one, few lives.
const PHOTO_LIVES: int = 6
## The glass marble: few toys of a kind, and all of them stronger.
const MARBLE_LIMIT: int = 2
const MARBLE_DAMAGE: float = 0.3


static func is_valid(keepsake: int) -> bool:
	return keepsake >= 0 and keepsake < COUNT


static func index_of(id: String) -> int:
	return IDS.find(id)


## The room whose first win gives it.
static func room_of(keepsake: int) -> int:
	return keepsake


static func is_open(data: Dictionary, keepsake: int) -> bool:
	if not is_valid(keepsake) or not Road.keepsakes_open(data):
		return false
	return MetaProgress.room_wins(data, room_of(keepsake)) > 0


## The lives a run with this keepsake starts with.
static func lives(keepsake: int, usual: int) -> int:
	return mini(usual, PHOTO_LIVES) if keepsake == Keepsake.PHOTO else usual


static func name_key(keepsake: int) -> String:
	return "KEEPSAKE_%s" % IDS[keepsake].to_upper() if is_valid(keepsake) else "KEEPSAKE_NONE"


static func text_key(keepsake: int) -> String:
	return name_key(keepsake) + "_TEXT"
