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
## Stickers up to 0.24.0 that only made everything stronger and asked for nothing. Nobody gets them
## any more. Their places stay, because a saved run names its stickers by number.
const RETIRED: Array[int] = [
	Sticker.GOLD_STAR,
	Sticker.SHARP_PENCIL,
	Sticker.RUBBER_BAND,
	Sticker.WIND_UP_KEY,
	Sticker.STICKY_TAPE,
	Sticker.BAND_AID,
	Sticker.BIG_MARBLES,
	Sticker.BUBBLE_GUM,
	Sticker.GLITTER,
	Sticker.PRICE_TAG,
	Sticker.GUARD_DOG,
	Sticker.BLANKET,
	Sticker.COUPON,
	Sticker.HOURGLASS,
	Sticker.SNOWBALL,
]
## What a saved run gets for each of them.
const RETIRED_COINS: int = 60
## Stickers every profile starts with. The rest come from the five sticker sheets.
const BASE: Array[int] = [
	Sticker.SPARE_BRICKS,
	Sticker.RED_CRAYON,
	Sticker.BLUE_CRAYON,
	Sticker.YELLOW_CRAYON,
	Sticker.DOMINO,
	Sticker.LONE_KNIGHT,
	Sticker.JAM_JAR,
	Sticker.TWINS,
]
const SHEET_A: Array[int] = [
	Sticker.PIGGY_BANK,
	Sticker.NIGHT_LIGHT,
	Sticker.TREASURE_MAP,
	Sticker.PARTY_HAT,
]
const SHEET_B: Array[int] = [
	Sticker.WET_PAINT,
	Sticker.SKIRTING,
	Sticker.FAVOURITE,
	Sticker.SWAP_BOX,
]
const SHEET_C: Array[int] = [
	Sticker.FIRECRACKER,
	Sticker.FLY_PAPER,
	Sticker.CAN_OPENER,
	Sticker.MOVING_BOX,
]
const SHEET_D: Array[int] = [
	Sticker.RULER,
	Sticker.SHINY_STUD,
	Sticker.YARN,
	Sticker.GREEN_CRAYON,
]
const SHEET_E: Array[int] = [
	Sticker.RAINBOW,
	Sticker.BROOM,
	Sticker.SCRAPED_KNEE,
	Sticker.SLINGSHOT,
	Sticker.ALBUM,
	Sticker.SORE_FEET,
]

# What the conditions of the rules mean (Rule.When).
const DOMINO_NEIGHBOURS: int = 2
const NIGHT_LIGHT_CELLS: float = 4.0
## Every step of the shortest way beyond this one counts.
const RULER_FROM: int = 25
const RAINBOW_COLORS: int = 4
const SORE_FEET_SECONDS: float = 20.0
## The broom: this many bugs left in a wave are the last ones.
const BROOM_BUGS: int = 6
const PIGGY_BANK_MAX: int = 40
const FIRECRACKER_RADIUS: float = 1.3
const FIRECRACKER_SHARE: float = 0.8
const GREEN_CRAYON_KEEP: float = 0.65
const GREEN_CRAYON_TICKS: int = 30
## What each of them does (Rule).
const _RULES: Dictionary[int, Array] = {
	Sticker.SPARE_BRICKS: [[Rule.Kind.BRICKS, 2.0]],
	Sticker.RED_CRAYON: [[Rule.Kind.DAMAGE, 1.5, Rule.When.ON_RED]],
	Sticker.BLUE_CRAYON: [[Rule.Kind.REACH, 1.0, Rule.When.ON_BLUE]],
	Sticker.YELLOW_CRAYON: [[Rule.Kind.RATE, 1.4, Rule.When.ON_YELLOW]],
	Sticker.GREEN_CRAYON: [[Rule.Kind.CHILL, 1.0, Rule.When.ON_GREEN]],
	Sticker.DOMINO: [[Rule.Kind.DAMAGE, 1.25, Rule.When.BESIDE_TWO]],
	Sticker.LONE_KNIGHT: [[Rule.Kind.DAMAGE, 1.6, Rule.When.ALONE]],
	Sticker.TWINS: [[Rule.Kind.RATE, 1.35, Rule.When.BESIDE_ITS_TWIN]],
	Sticker.NIGHT_LIGHT: [[Rule.Kind.RATE, 1.6, Rule.When.NEAR_THE_BOX]],
	Sticker.PARTY_HAT: [[Rule.Kind.RATE, 1.25, Rule.When.FULLY_WOUND]],
	Sticker.SKIRTING: [[Rule.Kind.DAMAGE, 1.6, Rule.When.AT_THE_EDGE]],
	Sticker.FAVOURITE: [[Rule.Kind.RATE, 2.0, Rule.When.THE_OLDEST]],
	Sticker.RAINBOW: [[Rule.Kind.DAMAGE, 1.4, Rule.When.AMONG_COLORS]],
	Sticker.SHINY_STUD: [[Rule.Kind.DAMAGE, 1.63, Rule.When.ON_BRASS]],
	Sticker.RULER: [[Rule.Kind.DAMAGE, 1.01, Rule.When.PER_LONG_STEP]],
	Sticker.SCRAPED_KNEE: [[Rule.Kind.DAMAGE, 1.03, Rule.When.PER_LOST_LIFE]],
	Sticker.ALBUM: [[Rule.Kind.RATE, 1.05, Rule.When.PER_KIND]],
	Sticker.WET_PAINT: [[Rule.Kind.HIT, 1.3, Rule.When.SLOWED]],
	Sticker.YARN: [[Rule.Kind.HIT, 2.0, Rule.When.STUNNED]],
	Sticker.SORE_FEET: [[Rule.Kind.HIT, 1.4, Rule.When.TIRED]],
	Sticker.SLINGSHOT: [[Rule.Kind.HIT, 2.0, Rule.When.BIG], [Rule.Kind.HIT, 1.5, Rule.When.WIDE]],
	Sticker.JAM_JAR: [[Rule.Kind.JAM_EVERY, 3.0]],
	Sticker.FIRECRACKER: [[Rule.Kind.BANG_EVERY, 8.0]],
	Sticker.PIGGY_BANK: [[Rule.Kind.INTEREST, 0.1]],
	Sticker.TREASURE_MAP: [[Rule.Kind.STEP_COINS, 1.0]],
	Sticker.SWAP_BOX: [[Rule.Kind.SKIP_COINS, 33.0]],
	Sticker.MOVING_BOX: [[Rule.Kind.FULL_REFUND, 1.0]],
	Sticker.CAN_OPENER: [[Rule.Kind.OPEN_SHELLS, 1.0]],
	Sticker.FLY_PAPER: [[Rule.Kind.HIT_FLYERS, 1.0], [Rule.Kind.FLYER_SPEED, 0.85]],
	Sticker.BROOM: [[Rule.Kind.LAST_SPEED, 0.5]],
}


static func rules(sticker: int) -> Array:
	return _RULES.get(sticker, [])


## All stickers a run can give, in the order of the sheets.
static func all() -> Array[int]:
	var result: Array[int] = []
	for sheet: Array[int] in [BASE, SHEET_A, SHEET_B, SHEET_C, SHEET_D, SHEET_E]:
		result.append_array(sheet)
	return result


static func is_valid(sticker: int) -> bool:
	return sticker >= 0 and sticker < COUNT


static func name_key(sticker: int) -> String:
	return "STICKER_%s_NAME" % IDS[sticker].to_upper() if is_valid(sticker) else ""


static func text_key(sticker: int) -> String:
	return "STICKER_%s_TEXT" % IDS[sticker].to_upper() if is_valid(sticker) else ""
