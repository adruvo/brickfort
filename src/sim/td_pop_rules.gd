class_name TdPopRules
extends RefCounted
## What happens around a bug that pops: the jam jar and firecracker stickers and the extra
## coins of a treasurer drum.

const JAM_RADIUS: float = 0.75
const MAX_BANG: float = 400.0

## Pops near a treasurer drum pay more: x, y, reach squared and coins per drum.
var coin_spots: PackedFloat32Array = PackedFloat32Array()
## Firecracker pops of this tick: x, y and damage each.
var _bangs: PackedFloat32Array = PackedFloat32Array()


func clear() -> void:
	_bangs.clear()


## Books a pop of the enemy in the slot. Returns the extra coins it pays.
func popped(enemies: TdEnemies, slot: int) -> int:
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	var mods: RunMods = enemies.mods
	var kills: int = enemies.kills
	if mods.has(StickerCatalog.Sticker.JAM_JAR) and kills % StickerCatalog.JAM_JAR_EVERY == 0:
		if enemies.air[slot] == 0:
			enemies.puddles.add(x, y, JAM_RADIUS, ToyCatalog.JAM_SECONDS, 0.0, -1)
	if mods.has(StickerCatalog.Sticker.FIRECRACKER):
		if kills % StickerCatalog.FIRECRACKER_EVERY == 0:
			var power: float = minf(enemies.max_hp[slot], MAX_BANG)
			bang(x, y, power * StickerCatalog.FIRECRACKER_SHARE)
	var coins: int = _coins_nearby(x, y)
	if mods.has(StickerCatalog.Sticker.GOLD_STAR) and kills % StickerCatalog.GOLD_STAR_EVERY == 0:
		coins += StickerCatalog.GOLD_STAR_COINS
	return coins


## A firecracker goes off here in the next tick.
func bang(x: float, y: float, damage: float) -> void:
	_bangs.append(x)
	_bangs.append(y)
	_bangs.append(damage)


## The bangs of the last tick hurt everything around them.
func explode(enemies: TdEnemies, events: TdEvents) -> void:
	if _bangs.is_empty():
		return
	var data: PackedFloat32Array = _bangs.duplicate()
	_bangs.clear()
	enemies.stats.source = -1
	var radius: float = StickerCatalog.FIRECRACKER_RADIUS
	for at: int in range(0, data.size(), 3):
		enemies.damage_area(data[at], data[at + 1], radius, data[at + 2], true, true)
		events.push(TdEvents.Kind.BANG, 0.0, data[at], data[at + 1], radius)


## Coins of the best drum that reaches the spot.
func _coins_nearby(x: float, y: float) -> int:
	var best: float = 0.0
	for index: int in range(0, coin_spots.size(), 4):
		var dx: float = coin_spots[index] - x
		var dy: float = coin_spots[index + 1] - y
		if dx * dx + dy * dy <= coin_spots[index + 2]:
			best = maxf(best, coin_spots[index + 3])
	return int(best)
