class_name TdHurt
extends RefCounted
## What is left of a hit when armor, paint, stickers and the habits of the bug are counted.


## pierce goes through armor.
static func dealt(enemies: TdEnemies, slot: int, amount: float, pierce: bool) -> float:
	var mods: RunMods = enemies.mods
	var kind: int = enemies.kind[slot]
	var result: float = amount
	if enemies.hp[slot] >= enemies.max_hp[slot] and mods.has(StickerCatalog.Sticker.SHARP_PENCIL):
		result *= StickerCatalog.SHARP_PENCIL_MULT
	if enemies.slow_ticks[slot] > 0 and mods.has(StickerCatalog.Sticker.WET_PAINT):
		result *= StickerCatalog.WET_PAINT_MULT
	if not pierce:
		var armor: float = EnemyCatalog.ARMOR[kind]
		result = maxf(result - armor, result * EnemyCatalog.MIN_ARMOR_DAMAGE)
	if enemies.stun_ticks[slot] > 0 and mods.has(StickerCatalog.Sticker.YARN):
		result *= StickerCatalog.YARN_MULT
	if enemies.paint.is_wet(enemies, slot):
		result *= 1.0 + enemies.paint.more[slot]
	if mods.has(StickerCatalog.Sticker.SLINGSHOT):
		if enemies.elite[slot] != 0 or EnemyCatalog.is_boss(kind):
			result *= StickerCatalog.SLINGSHOT_MULT
		elif EnemyCatalog.WIDE[kind]:
			result *= StickerCatalog.SLINGSHOT_WIDE_MULT
	if mods.has(StickerCatalog.Sticker.SORE_FEET):
		var walked: float = float(enemies.tick - enemies.born_tick[slot]) * TdEnemies.DT
		if walked >= StickerCatalog.SORE_FEET_SECONDS:
			result *= StickerCatalog.SORE_FEET_MULT
	return result * enemies.guard[slot]
