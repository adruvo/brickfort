class_name GameConfig
extends RefCounted
## The one place for ids a forked game must change. See docs/new-game.md.

## Used for file names and logs. Lower snake case.
const GAME_ID: String = "brickfort"

## Steam app id of the full game. 480 is Valve's public test app (Spacewar).
const STEAM_APP_ID: int = 480

## Steam app id of the full game as the demo knows it: the demo is its own app, so its
## "get the full game" button opens this store page. 0 until the app exists in Steamworks.
const FULL_GAME_APP_ID: int = 0

## Web address of the store page for builds without Steam (a phone or a DRM free build).
## Empty until the page is public: the button then tells the player it comes soon.
const STORE_URL: String = ""

## Steam DLC app ids by the id used in game code.
const DLC_APP_IDS: Dictionary[String, int] = {
	"supporter_pack": 0,
}

## Mobile: the single non-consumable product that unlocks the full game.
const FULL_UNLOCK_PRODUCT: String = "full_game_unlock"

## Store items sold through the IapBackend. Value is the Steam Inventory item definition id.
## Every item has fixed, known content. No paid random rewards.
const STORE_ITEMS: Dictionary[String, int] = {
	"cosmetic_pack_1": 100,
}

## Daily leaderboards: one board per UTC date, named daily_seed_2026-12-31.
const LEADERBOARD_DAILY: String = "daily_seed"

const LEADERBOARD_WEEKLY: String = "weekly"
const LEADERBOARD_ENDLESS: String = "endless"

## Stat api names exactly as created in Steamworks. Achievements: see AchievementCatalog.
const STAT_WAVES: String = "stat_waves"
const STAT_RUNS: String = "stat_runs"

const SUPPORTED_LOCALES: PackedStringArray = ["en", "sk"]


## One board per week and one per room for the endless run.
static func weekly_board(week: String) -> String:
	return "%s_%s" % [LEADERBOARD_WEEKLY, week]


static func endless_board(room: int) -> String:
	return "%s_%s" % [LEADERBOARD_ENDLESS, RoomCatalog.IDS[room]]


static func daily_board(date_key: String) -> String:
	return "%s_%s" % [LEADERBOARD_DAILY, date_key]
