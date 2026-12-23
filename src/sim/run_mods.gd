class_name RunMods
extends RefCounted
## The stickers of one run and the price rule of the ladder. Rebuilt from the list of taken
## stickers. The rules themselves are where they act: TdCombat, TdEnemies and TdSim ask has().

## Price factor of every toy and upgrade (difficulty ladder).
var cost_mult: float = 1.0
## Price factor of new toys and more reach for all of them (weekly twists).
var toy_mult: float = 1.0
var extra_reach: float = 0.0
## Reach a dare takes away for one wave.
var dared_reach: float = 0.0
## Price factor of upgrades, extra damage of all toys and how many of a kind may stand (0: any
## number), from the keepsake of the run.
var upgrade_mult: float = 1.0
var steady: float = 0.0
var kind_limit: int = 0
## One time gifts, handed out by the sim when the sticker is taken.
var gift_lives: int = 0
var gift_brick_picks: int = 0
## Extra damage from a scraped knee, set by the sim before every wave.
var courage: float = 0.0

var _owned: PackedByteArray = PackedByteArray()


func _init() -> void:
	_owned.resize(StickerCatalog.COUNT)


func has(sticker: int) -> bool:
	return _owned[sticker] != 0


func apply(sticker: int) -> void:
	gift_lives = 0
	gift_brick_picks = 0
	if not StickerCatalog.is_valid(sticker):
		return
	_owned[sticker] = 1
	if sticker == StickerCatalog.Sticker.BAND_AID:
		gift_lives = StickerCatalog.BAND_AID_LIVES
	elif sticker == StickerCatalog.Sticker.SPARE_BRICKS:
		gift_brick_picks = StickerCatalog.SPARE_BRICKS_PICKS


## What the keepsake of the run changes for good.
func carry(keepsake: int) -> void:
	if keepsake == KeepsakeCatalog.Keepsake.LIST:
		toy_mult *= KeepsakeCatalog.LIST_TOYS
		upgrade_mult = KeepsakeCatalog.LIST_UPGRADES
	elif keepsake == KeepsakeCatalog.Keepsake.MARBLE:
		steady = KeepsakeCatalog.MARBLE_DAMAGE
		kind_limit = KeepsakeCatalog.MARBLE_LIMIT


static func from_stickers(stickers: PackedInt32Array) -> RunMods:
	var mods: RunMods = RunMods.new()
	for sticker: int in stickers:
		mods.apply(sticker)
	mods.gift_lives = 0
	mods.gift_brick_picks = 0
	return mods


func price(base: int) -> int:
	return maxi(roundi(float(base) * cost_mult), 1)


func splash_mult() -> float:
	return StickerCatalog.BIG_MARBLES_MULT if has(StickerCatalog.Sticker.BIG_MARBLES) else 1.0


func slow_time_mult() -> float:
	return StickerCatalog.STICKY_TAPE_MULT if has(StickerCatalog.Sticker.STICKY_TAPE) else 1.0


## Coins for a brick that is passed on.
func skip_coins() -> int:
	return (
		StickerCatalog.SWAP_BOX_COINS if has(StickerCatalog.Sticker.SWAP_BOX) else TdSim.SKIP_COINS
	)
