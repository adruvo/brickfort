class_name AchievementBook
extends RefCounted
## Compares the save data with the achievements, remembers which ones were announced and
## tells the platform. The save is the truth: what a platform refused (no connection, the
## test app id) is sent again at the next start.


## Marks everything the profile has earned and returns the ids that are new.
static func collect(data: Dictionary) -> PackedStringArray:
	var known: Array = SimJson.array_of(data.get("achievements")).duplicate()
	var fresh: PackedStringArray = PackedStringArray()
	for id: String in AchievementCatalog.ids():
		if not known.has(id) and AchievementCatalog.is_earned(data, id):
			known.append(id)
			fresh.append(id)
	if not fresh.is_empty():
		data["achievements"] = known
	return fresh


static func has(data: Dictionary, id: String) -> bool:
	return SimJson.array_of(data.get("achievements")).has(id)


static func count(data: Dictionary) -> int:
	var total: int = 0
	for id: String in AchievementCatalog.ids():
		total += 1 if has(data, id) else 0
	return total


## Unlocks on the platform what the profile has and the platform does not know yet.
static func sync(data: Dictionary, backend: PlatformBackend) -> void:
	var changed: bool = false
	for id: String in AchievementCatalog.ids():
		var api_name: String = AchievementCatalog.api_name(id)
		if has(data, id) and not backend.is_achievement_unlocked(api_name):
			changed = backend.unlock_achievement(api_name) or changed
	if changed:
		backend.store_stats()
