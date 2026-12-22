class_name TdQueue
extends RefCounted
## Keeps the wide bugs (dust bunnies, beetles, snails) apart: they walk in two lanes and
## queue up behind each other instead of melting into one ball where a slow holds them.

## Below this gap two bugs were pushed together: the one behind waits longer.
const TIGHT_GAP: float = 0.42

## Wide bugs per target cell as linked lists, rebuilt every tick.
var _head: PackedInt32Array = PackedInt32Array()
var _next: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	_head.resize(TdGrid.SIZE)


## Sorts the wide bugs by the cell they walk to, so stride() looks at a few only.
func line_up(enemies: TdEnemies) -> void:
	_head.fill(-1)
	if _next.size() < enemies.count:
		_next.resize(enemies.count)
	var alive: PackedByteArray = enemies.alive
	var wide: PackedByteArray = enemies.wide
	var targets: PackedInt32Array = enemies.target_cell
	for slot: int in enemies.count:
		if wide[slot] == 0 or alive[slot] == 0:
			continue
		var target: int = targets[slot]
		if target >= 0:
			_next[slot] = _head[target]
			_head[target] = slot


## How far a wide bug may walk in this tick: never closer to the one in front of it in its
## lane than WIDE_GAP. beyond is the cell after its target cell, -1 for none.
func stride(enemies: TdEnemies, slot: int, beyond: int, wanted: float) -> float:
	var progress: PackedFloat32Array = enemies.progress
	var mine: float = progress[slot]
	var allowed: float = wanted
	var cell: int = enemies.target_cell[slot]
	for turn: int in 2:
		var other: int = _head[cell] if cell >= 0 else -1
		while other >= 0:
			var gap: float = mine - progress[other]
			var ahead: bool = gap > 0.0 or (gap == 0.0 and other < slot)
			if ahead and gap < EnemyCatalog.WIDE_GAP and other != slot:
				if enemies.lane[other] == enemies.lane[slot] and enemies.alive[other] != 0:
					var moved: float = absf(enemies.x[other] - enemies.prev_x[other])
					moved += absf(enemies.y[other] - enemies.prev_y[other])
					allowed = minf(allowed, moved if gap > TIGHT_GAP else moved * 0.5)
			other = _next[other]
		cell = beyond
	return allowed
