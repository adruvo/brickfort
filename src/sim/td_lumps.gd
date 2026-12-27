class_name TdLumps
extends RefCounted
## Lumps of modelling clay on the way of the bugs, at most one per cell. The first bug on
## the ground that walks over a lump sets it off: it splashes, and sticky clay holds.

## Row of the toy in RunStats per cell, -1 where no lump lies.
var row: PackedInt32Array = PackedInt32Array()
var damage: PackedFloat32Array = PackedFloat32Array()
var radius: PackedFloat32Array = PackedFloat32Array()
## Seconds the lump holds who it hits, 0 for cracker clay.
var hold: PackedFloat32Array = PackedFloat32Array()
var branch: PackedByteArray = PackedByteArray()
## Cells with a lump, in the order they were laid.
var cells: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	row.resize(TdGrid.SIZE)
	row.fill(-1)
	damage.resize(TdGrid.SIZE)
	radius.resize(TdGrid.SIZE)
	hold.resize(TdGrid.SIZE)
	branch.resize(TdGrid.SIZE)


func clear() -> void:
	row.fill(-1)
	cells.clear()


func count_of(toy_row: int) -> int:
	var total: int = 0
	for cell: int in cells:
		total += 1 if row[cell] == toy_row else 0
	return total


func lay(cell: int, tower: TdTower, amount: float, splash: float) -> void:
	var column: int = tower.variant()
	var cracker: bool = tower.level > 0 and tower.branch == ToyCatalog.Branch.B
	var size: float = ToyCatalog.special(tower.toy, column)
	row[cell] = tower.row
	damage[cell] = amount
	radius[cell] = (size if cracker else ToyCatalog.LUMP_SPLASH) * splash
	hold[cell] = 0.0 if cracker else size
	branch[cell] = ToyCatalog.Branch.B if cracker else ToyCatalog.Branch.A
	cells.append(cell)


## A magnifier fired it: it is a pot now (TdPots).
func take(cell: int) -> void:
	row[cell] = -1
	cells.remove_at(cells.find(cell))


func step(enemies: TdEnemies, events: TdEvents) -> void:
	if cells.is_empty():
		return
	var alive: PackedByteArray = enemies.alive
	var air: PackedByteArray = enemies.air
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var lumps: PackedInt32Array = row
	var limit: int = enemies.count
	for slot: int in limit:
		if alive[slot] == 0 or air[slot] != 0:
			continue
		var x: float = at_x[slot]
		var y: float = at_y[slot]
		if x < 0.0 or y < 0.0 or x >= float(TdGrid.WIDTH) or y >= float(TdGrid.HEIGHT):
			continue
		var cell: int = int(y) * TdGrid.WIDTH + int(x)
		if lumps[cell] < 0:
			continue
		var gap: float = absf(x - floorf(x) - 0.5) + absf(y - floorf(y) - 0.5)
		if gap <= ToyCatalog.LUMP_STEP:
			_go_off(enemies, events, cell)


func _go_off(enemies: TdEnemies, events: TdEvents, cell: int) -> void:
	var at: Vector2 = Vector2(TdGrid.cell_of(cell)) + Vector2(0.5, 0.5)
	enemies.stats.source = row[cell]
	take(cell)
	enemies.damage_area(at.x, at.y, radius[cell], damage[cell], true, false)
	if hold[cell] > 0.0:
		TdAreas.stun(enemies, at, radius[cell], hold[cell], false)
	events.push(TdEvents.Kind.LUMP, float(branch[cell]), at.x, at.y, radius[cell])
