class_name AchievementSync
extends RefCounted
## Unlocks on the platform what the profile has and the platform does not know yet.


static func send(data: Dictionary, backend: PlatformBackend) -> void:
	var changed: bool = false
	for id: String in AchievementCatalog.ids():
		var api_name: String = AchievementCatalog.api_name(id)
		if AchievementBook.has(data, id) and not backend.is_achievement_unlocked(api_name):
			changed = backend.unlock_achievement(api_name) or changed
	if changed:
		backend.store_stats()
