class_name TdHurt
extends RefCounted
## What is left of a hit when armor, paint, the rules of the run and the habits of the bug count.


## pierce goes through armor.
static func dealt(enemies: TdEnemies, slot: int, amount: float, pierce: bool) -> float:
	var kind: int = enemies.kind[slot]
	var result: float = amount
	if not pierce:
		var armor: float = EnemyCatalog.ARMOR[kind]
		result = maxf(result - armor, result * EnemyCatalog.MIN_ARMOR_DAMAGE)
	if enemies.paint.is_wet(enemies, slot):
		result *= 1.0 + enemies.paint.more[slot]
	for rule: Array in enemies.rules.hits:
		var when: int = rule[2]
		if _is(enemies, slot, when):
			var value: float = rule[1]
			result *= value
	if enemies.late.cover[slot] > enemies.tick:
		result *= LateCatalog.COVER_SHARE
	if enemies.whims.shield:
		result *= TdWhims.share(enemies, slot)
	return result * enemies.guard[slot] * enemies.moments.more(enemies, slot)


## Is the bug what a rule about hits asks for (Rule.When)?
static func _is(enemies: TdEnemies, slot: int, when: int) -> bool:
	var kind: int = enemies.kind[slot]
	var big: bool = enemies.elite[slot] != 0 or EnemyCatalog.is_boss(kind)
	match when:
		Rule.When.SLOWED:
			return enemies.slow_ticks[slot] > 0
		Rule.When.STUNNED:
			return enemies.stun_ticks[slot] > 0
		Rule.When.BIG:
			return big
		Rule.When.WIDE:
			return EnemyCatalog.WIDE[kind] and not big
		Rule.When.TIRED:
			var walked: float = float(enemies.tick - enemies.born_tick[slot]) * TdEnemies.DT
			return walked >= StickerCatalog.SORE_FEET_SECONDS
	return when == Rule.When.ALWAYS
