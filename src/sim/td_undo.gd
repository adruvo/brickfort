class_name TdUndo
extends RefCounted
## Takes the last act of a build phase back: a brick that was laid or one that was lifted.

var _cells: Array[Vector2i] = []
## A new brick: the offer and the random state before it, so undo cannot be used to reroll.
var _offer: Array[BrickPiece] = []
var _rng: int = 0
## It was one that came back off the rug.
var _loose: LooseBrick
## A lifted brick: its number, where it was, and what was paid.
var _brick: int = 0
var _from: Array[Vector2i] = []
var _to: Array[Vector2i] = []
var _paid: int = 0


func forget() -> void:
	_cells.clear()
	_loose = null
	_brick = 0


## A new brick is about to be laid on these cells.
func placed(sim: TdSim, cells: Array[Vector2i], loose: LooseBrick) -> void:
	forget()
	_cells = cells
	_offer = sim.brick_offer.duplicate()
	_rng = sim.rng.get_state()
	_loose = loose


func lifted(brick: int, from: Array[Vector2i], to: Array[Vector2i], paid: int) -> void:
	forget()
	_brick = brick
	_from = from
	_to = to
	_paid = paid


## A new brick can be taken back while no toy was bought for it.
func is_open(sim: TdSim) -> bool:
	if sim.phase != TdSim.Phase.BUILD or sim.cards.is_choosing(sim):
		return false
	if _brick > 0:
		return true
	for cell: Vector2i in _cells:
		var tower: TdTower = sim.combat.tower_at(cell)
		if tower != null and (_loose == null or not _loose.toys.has(tower)):
			return false
	return not _cells.is_empty()


func back(sim: TdSim) -> bool:
	if not is_open(sim):
		return false
	if _brick > 0:
		sim.lift.used -= 1
		sim.coins += _paid
		TdLift.carry(sim, _brick, _to, _from)
	else:
		if _loose != null:
			_loose.unseat(sim)
			sim.loose.push_front(_loose)
		sim.grid.clear_cells(_cells)
		sim.brick_offer = _offer.duplicate()
		sim.brick_picks += 1
		sim.rng.set_state(_rng)
		sim.cards.act.lay(sim)
	forget()
	return true
