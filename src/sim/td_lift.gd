class_name TdLift
extends RefCounted
## The hand of the player on a brick that lies: picked up, turned and laid somewhere else, with the
## toys on it. Until it lies in a new place nothing has happened. The first one of a build phase is
## free, and the first three when the room moved or a whim woke.

## Bricks lifted in this build phase.
var used: int = 0


## What the next one costs.
func price(sim: TdSim) -> int:
	var beyond: int = used + 1 - gifts(sim)
	return beyond * MoveCatalog.LIFT_STEP if beyond > 0 else 0


## How many of this build phase cost nothing: more when the room moved just now.
static func gifts(sim: TdSim) -> int:
	var turned: bool = TdMoves.just_moved(sim.plan, sim.wave) or TdWhims.woke(sim.plan, sim.wave)
	return MoveCatalog.FREE_AFTER_MOVE if turned else 1


func is_open(sim: TdSim) -> bool:
	return (
		sim.phase == TdSim.Phase.BUILD
		and not sim.cards.is_choosing(sim)
		and TdMoves.lifts(sim.plan, sim.wave)
	)


## The brick on this cell when it can be picked up now, null otherwise.
func brick_at(sim: TdSim, cell: Vector2i) -> LyingBrick:
	if not is_open(sim) or sim.coins < price(sim) or not TdGrid.in_bounds(cell):
		return null
	return LyingBrick.at(sim.grid, cell)


func check(sim: TdSim, brick: LyingBrick, rotation: int, origin: Vector2i) -> TdGrid.Check:
	return sim.grid.check(brick.piece.cells_at(rotation, origin), brick.id)


## Lays it down. False when it cannot lie there, and when that is where it came from.
func move(sim: TdSim, brick: LyingBrick, rotation: int, origin: Vector2i) -> bool:
	var cells: Array[Vector2i] = brick.piece.cells_at(rotation, origin)
	var here: LyingBrick = LyingBrick.of(sim.grid, brick.id)
	if here == null or not is_open(sim) or sim.coins < price(sim) or here.covers(cells):
		return false
	if check(sim, brick, rotation, origin) != TdGrid.Check.OK:
		return false
	var paid: int = price(sim)
	sim.coins -= paid
	used += 1
	sim.undo.lifted(brick.id, here.cells, cells, paid)
	carry(sim, brick.id, here.cells, cells)
	return true


## From some cells to others, in the order of the piece. The toys go along.
static func carry(sim: TdSim, id: int, from: Array[Vector2i], to: Array[Vector2i]) -> void:
	var color: int = sim.grid.brick[TdGrid.index_of(from[0])] - 1
	var stud: int = BrickCatalog.Stud.NONE
	var stud_cell: int = -1
	var riders: Dictionary[TdTower, Vector2i] = {}
	for index: int in from.size():
		var at: int = TdGrid.index_of(from[index])
		if sim.grid.stud[at] != BrickCatalog.Stud.NONE:
			stud = sim.grid.stud[at]
			stud_cell = index
		var tower: TdTower = sim.combat.tower_at(from[index])
		if tower != null:
			riders[tower] = to[index]
	sim.grid.clear_cells(from)
	sim.grid.place(to, color, stud_cell, stud, id)
	sim.combat.carry(riders)
	sim.cards.act.lay(sim)
