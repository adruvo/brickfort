class_name RunMods
extends RefCounted
## Sum of the sticker effects of one run. Rebuilt from the list of taken stickers.

var damage_mult: float = 1.0
var range_mult: float = 1.0
var rate_mult: float = 1.0
var coin_mult: float = 1.0
var slow_time_mult: float = 1.0
var wave_bonus: int = 0
var splash_mult: float = 1.0
var enemy_speed_mult: float = 1.0
var crit_chance: float = 0.0
var cost_mult: float = 1.0
## One time gifts, handed out by the sim when the sticker is taken.
var gift_lives: int = 0
var gift_brick_picks: int = 0


func apply(sticker: int) -> void:
	gift_lives = 0
	gift_brick_picks = 0
	match sticker:
		StickerCatalog.Sticker.GOLD_STAR:
			coin_mult += 0.25
		StickerCatalog.Sticker.SHARP_PENCIL:
			damage_mult += 0.15
		StickerCatalog.Sticker.RUBBER_BAND:
			range_mult += 0.12
		StickerCatalog.Sticker.WIND_UP_KEY:
			rate_mult += 0.15
		StickerCatalog.Sticker.STICKY_TAPE:
			slow_time_mult += 0.6
		StickerCatalog.Sticker.PIGGY_BANK:
			wave_bonus += 20
		StickerCatalog.Sticker.BAND_AID:
			gift_lives = 5
		StickerCatalog.Sticker.BIG_MARBLES:
			splash_mult += 0.3
		StickerCatalog.Sticker.BUBBLE_GUM:
			enemy_speed_mult -= 0.1
		StickerCatalog.Sticker.GLITTER:
			crit_chance += 0.12
		StickerCatalog.Sticker.PRICE_TAG:
			cost_mult -= 0.15
		StickerCatalog.Sticker.SPARE_BRICKS:
			gift_brick_picks = 2


static func from_stickers(stickers: PackedInt32Array) -> RunMods:
	var mods: RunMods = RunMods.new()
	for sticker: int in stickers:
		mods.apply(sticker)
	mods.gift_lives = 0
	mods.gift_brick_picks = 0
	return mods


func price(base: int) -> int:
	return maxi(roundi(float(base) * cost_mult), 1)
