class_name StickerCatalog
extends RefCounted
## Stickers are the run upgrades (relics). Each can be taken once per run. Most of them add
## a rule instead of a percentage. The order is part of the save format: new stickers go to
## the end.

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
	JAM_JAR,
	FIRECRACKER,
	DOMINO,
	LONE_KNIGHT,
	WET_PAINT,
	NIGHT_LIGHT,
	GUARD_DOG,
	FLY_PAPER,
	CAN_OPENER,
	MOVING_BOX,
	TREASURE_MAP,
	RED_CRAYON,
	BLUE_CRAYON,
	YELLOW_CRAYON,
	BLANKET,
	COUPON,
	RULER,
	HOURGLASS,
	TWINS,
	SNOWBALL,
	SHINY_STUD,
	YARN,
	PARTY_HAT,
	GREEN_CRAYON,
	SKIRTING,
	RAINBOW,
	BROOM,
	SCRAPED_KNEE,
	SLINGSHOT,
	ALBUM,
	FAVOURITE,
	SORE_FEET,
	SWAP_BOX,
}

const COUNT: int = 45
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
	"jam_jar",
	"firecracker",
	"domino",
	"lone_knight",
	"wet_paint",
	"night_light",
	"guard_dog",
	"fly_paper",
	"can_opener",
	"moving_box",
	"treasure_map",
	"red_crayon",
	"blue_crayon",
	"yellow_crayon",
	"blanket",
	"coupon",
	"ruler",
	"hourglass",
	"twins",
	"snowball",
	"shiny_stud",
	"yarn",
	"party_hat",
	"green_crayon",
	"skirting",
	"rainbow",
	"broom",
	"scraped_knee",
	"slingshot",
	"album",
	"favourite",
	"sore_feet",
	"swap_box",
]
## Stickers every profile starts with. The rest come from the five sticker sheets.
const BASE: Array[int] = [
	Sticker.GOLD_STAR,
	Sticker.SHARP_PENCIL,
	Sticker.RUBBER_BAND,
	Sticker.WIND_UP_KEY,
	Sticker.BAND_AID,
	Sticker.SPARE_BRICKS,
	Sticker.RED_CRAYON,
	Sticker.BLUE_CRAYON,
	Sticker.YELLOW_CRAYON,
]
const SHEET_A: Array[int] = [
	Sticker.STICKY_TAPE,
	Sticker.PIGGY_BANK,
	Sticker.BIG_MARBLES,
	Sticker.DOMINO,
	Sticker.LONE_KNIGHT,
	Sticker.BLANKET,
	Sticker.COUPON,
]
const SHEET_B: Array[int] = [
	Sticker.BUBBLE_GUM,
	Sticker.GLITTER,
	Sticker.PRICE_TAG,
	Sticker.WET_PAINT,
	Sticker.JAM_JAR,
	Sticker.GUARD_DOG,
	Sticker.TWINS,
]
const SHEET_C: Array[int] = [
	Sticker.FIRECRACKER,
	Sticker.NIGHT_LIGHT,
	Sticker.FLY_PAPER,
	Sticker.CAN_OPENER,
	Sticker.MOVING_BOX,
	Sticker.TREASURE_MAP,
	Sticker.PARTY_HAT,
]
const SHEET_D: Array[int] = [
	Sticker.RULER,
	Sticker.HOURGLASS,
	Sticker.SNOWBALL,
	Sticker.SHINY_STUD,
	Sticker.YARN,
	Sticker.GREEN_CRAYON,
]

const SHEET_E: Array[int] = [
	Sticker.SKIRTING,
	Sticker.RAINBOW,
	Sticker.BROOM,
	Sticker.SCRAPED_KNEE,
	Sticker.SLINGSHOT,
	Sticker.ALBUM,
	Sticker.FAVOURITE,
	Sticker.SORE_FEET,
	Sticker.SWAP_BOX,
]

# The numbers of the rules.
const GOLD_STAR_EVERY: int = 10
const GOLD_STAR_COINS: int = 10
const SHARP_PENCIL_MULT: float = 2.0
const RUBBER_BAND_CELLS: float = 0.5
const WIND_UP_SECONDS: float = 8.0
const WIND_UP_RATE: float = 2.0
const STICKY_TAPE_MULT: float = 3.0
const PIGGY_BANK_SHARE: float = 0.1
const PIGGY_BANK_MAX: int = 40
const BAND_AID_LIVES: int = 2
const BIG_MARBLES_MULT: float = 1.6
const BUBBLE_GUM_EVERY: int = 5
const BUBBLE_GUM_KEEP: float = 0.5
const GLITTER_EVERY: int = 6
const GLITTER_MULT: float = 3.0
const PRICE_TAG_MULT: float = 0.5
const SPARE_BRICKS_PICKS: int = 2
const JAM_JAR_EVERY: int = 3
const FIRECRACKER_EVERY: int = 8
const FIRECRACKER_RADIUS: float = 1.3
const FIRECRACKER_SHARE: float = 0.8
const DOMINO_NEIGHBOURS: int = 2
const DOMINO_MULT: float = 1.25
const LONE_KNIGHT_MULT: float = 1.6
const WET_PAINT_MULT: float = 1.3
const NIGHT_LIGHT_CELLS: float = 4.0
const NIGHT_LIGHT_RATE: float = 1.6
const FLY_PAPER_KEEP: float = 0.85
const TREASURE_MAP_COINS: int = 1
const RED_CRAYON_MULT: float = 1.5
const BLUE_CRAYON_CELLS: float = 1.0
const YELLOW_CRAYON_RATE: float = 1.4
const GREEN_CRAYON_KEEP: float = 0.65
const GREEN_CRAYON_TICKS: int = 30
const BLANKET_LIVES: int = 5
const COUPON_MULT: float = 0.8
## Every step of the shortest way beyond RULER_FROM adds this much damage.
const RULER_FROM: int = 25
const RULER_STEP: float = 0.01
const RULER_MAX: float = 0.4
const HOURGLASS_EVERY: float = 15.0
const HOURGLASS_SECONDS: float = 1.5
const TWINS_RATE: float = 1.35
## The snowball is the sticker for crowds: it fills up in a wave of many small bugs.
const SNOWBALL_STEP: float = 0.01
const SNOWBALL_MAX: float = 0.35
const SHINY_STUD_DAMAGE: float = 2.2
const YARN_MULT: float = 2.0
const PARTY_HAT_RATE: float = 1.25
const SKIRTING_MULT: float = 1.6
const RAINBOW_COLORS: int = 4
const RAINBOW_MULT: float = 1.4
## The broom: this many bugs left in a wave walk at this share of their speed.
const BROOM_BUGS: int = 6
const BROOM_KEEP: float = 0.5
const KNEE_STEP: float = 0.03
const KNEE_MAX: float = 0.45
## The slingshot is the sticker for big bugs: bosses and champions, and the wide ones.
const SLINGSHOT_MULT: float = 2.0
const SLINGSHOT_WIDE_MULT: float = 1.5
const ALBUM_STEP: float = 0.05
const FAVOURITE_RATE: float = 2.0
const SORE_FEET_SECONDS: float = 20.0
const SORE_FEET_MULT: float = 1.4
const SWAP_BOX_COINS: int = 45
## Brick color of each crayon, an index into GameColors.BRICKS.
const RED_BRICK: int = 0
const YELLOW_BRICK: int = 1
const BLUE_BRICK: int = 2
const GREEN_BRICK: int = 3


static func is_valid(sticker: int) -> bool:
	return sticker >= 0 and sticker < COUNT


static func name_key(sticker: int) -> String:
	return "STICKER_%s_NAME" % IDS[sticker].to_upper() if is_valid(sticker) else ""


static func text_key(sticker: int) -> String:
	return "STICKER_%s_TEXT" % IDS[sticker].to_upper() if is_valid(sticker) else ""
