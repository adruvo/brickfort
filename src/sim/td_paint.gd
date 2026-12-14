class_name TdPaint
extends RefCounted
## Wet paint on the bugs: while it lasts, every hit of every toy hurts them more. One entry
## per slot of TdEnemies.

## The tick the paint dries at.
var until: PackedInt32Array = PackedInt32Array()
## Share of extra damage.
var more: PackedFloat32Array = PackedFloat32Array()
## 1 when it eats through armor and shells.
var rust: PackedByteArray = PackedByteArray()
## Coins a bug pays on top when it pops with wet paint.
var pay: PackedByteArray = PackedByteArray()


func clear() -> void:
	until.clear()
	more.clear()
	rust.clear()
	pay.clear()


func grow() -> void:
	until.append(0)
	more.append(0.0)
	rust.append(0)
	pay.append(0)


func is_wet(enemies: TdEnemies, slot: int) -> bool:
	return until[slot] > enemies.tick


func eats_armor(enemies: TdEnemies, slot: int) -> bool:
	return until[slot] > enemies.tick and rust[slot] != 0


## Paints one bug. Two colors mix: the better half of each counts.
func cover(
	enemies: TdEnemies, slot: int, share: float, seconds: float, eats: bool, coins: int
) -> void:
	if not enemies.is_alive(slot):
		return
	if not is_wet(enemies, slot):
		enemies.stats.count_help(enemies.stats.source)
		more[slot] = 0.0
		rust[slot] = 0
		pay[slot] = 0
	until[slot] = enemies.tick + int(seconds / TdEnemies.DT)
	more[slot] = maxf(more[slot], share)
	rust[slot] = maxi(rust[slot], 1 if eats else 0)
	pay[slot] = maxi(pay[slot], coins)
