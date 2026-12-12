class_name StickerCatalog
extends RefCounted
## Stickers are the run upgrades (relics). Each can be taken once per run.

enum Sticker {
	GOLD_STAR,
	SHARP_PENCIL,
	RUBBER_BAND,
	WIND_UP_KEY,
	STICKY_TAPE,
	PIGGY_BANK,
	BAND_AID,
	BIG_MARBLES,
	BUBBLE_GUM,
	GLITTER,
	PRICE_TAG,
	SPARE_BRICKS,
}

const COUNT: int = 12
const IDS: PackedStringArray = [
	"gold_star",
	"sharp_pencil",
	"rubber_band",
	"wind_up_key",
	"sticky_tape",
	"piggy_bank",
	"band_aid",
	"big_marbles",
	"bubble_gum",
	"glitter",
	"price_tag",
	"spare_bricks",
]
## Stickers every profile starts with. The rest come from the two sticker sheets.
const BASE: Array[int] = [
	Sticker.GOLD_STAR,
	Sticker.SHARP_PENCIL,
	Sticker.RUBBER_BAND,
	Sticker.WIND_UP_KEY,
	Sticker.BAND_AID,
	Sticker.SPARE_BRICKS,
]
const SHEET_A: Array[int] = [Sticker.STICKY_TAPE, Sticker.PIGGY_BANK, Sticker.BIG_MARBLES]
const SHEET_B: Array[int] = [Sticker.BUBBLE_GUM, Sticker.GLITTER, Sticker.PRICE_TAG]


static func is_valid(sticker: int) -> bool:
	return sticker >= 0 and sticker < COUNT


static func name_key(sticker: int) -> String:
	return "STICKER_%s_NAME" % IDS[sticker].to_upper() if is_valid(sticker) else ""


static func text_key(sticker: int) -> String:
	return "STICKER_%s_TEXT" % IDS[sticker].to_upper() if is_valid(sticker) else ""
