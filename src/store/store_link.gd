class_name StoreLink
extends RefCounted
## Where the "get the full game" button of the demo leads: the Steam store page in the
## overlay when the full game has an app id, else a web page, else nowhere yet.

enum Target { NONE, STEAM, WEB }


static func target(full_game_app_id: int, url: String, steam_running: bool) -> Target:
	if full_game_app_id > 0 and steam_running:
		return Target.STEAM
	if url.begins_with("https://"):
		return Target.WEB
	return Target.NONE


## Opens the page. False means there is none yet and the caller says so.
static func open(backend: PlatformBackend) -> bool:
	var steam: bool = backend.backend_name() == "steam"
	match target(GameConfig.FULL_GAME_APP_ID, GameConfig.STORE_URL, steam):
		Target.STEAM:
			return backend.open_store_page(GameConfig.FULL_GAME_APP_ID)
		Target.WEB:
			return OS.shell_open(GameConfig.STORE_URL) == OK
	return false
