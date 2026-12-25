class_name LooseBrick
extends RefCounted
## A brick that lay on the rug and was taken off it in a wave: gnawed out by the woodworm or pushed
## out by the room. It waits in TdSim.loose with the toys that stood on it and is the first brick of
## the next build phase.

var piece: BrickPiece
var toys: Array[TdTower] = []
## The place of every toy on the brick, as an index into its cells.
var seats: Array[int] = []
## TdSim.Gone
var why: int = 0


## Takes a brick off the rug. In a wave call TdSim.floor_changed() after it.
static func take(sim: TdSim, id: int, reason: int) -> LooseBrick:
	var lying: LyingBrick = LyingBrick.of(sim.grid, id)
	if lying == null:
		return null
	var loose: LooseBrick = LooseBrick.new()
	loose.piece = lying.piece
	loose.why = reason
	for index: int in lying.cells.size():
		var cell: Vector2i = lying.cells[index]
		var color: float = float(lying.piece.color)
		sim.events.push(TdEvents.Kind.BRICK_GONE, float(reason), cell.x, cell.y, color)
		var tower: TdTower = sim.combat.tower_at(cell)
		if tower != null:
			loose.toys.append(tower)
			loose.seats.append(index)
			sim.combat.remove(tower)
	sim.grid.clear_cells(lying.cells)
	sim.loose.append(loose)
	return loose


## The toys stand on their studs again.
func seat(sim: TdSim, cells: Array[Vector2i]) -> void:
	for index: int in toys.size():
		toys[index].cell = cells[seats[index]]
		toys[index].aim = toys[index].center() + Vector2(0.0, -1.0)
		sim.combat.add(toys[index])


func unseat(sim: TdSim) -> void:
	for tower: TdTower in toys:
		sim.combat.remove(tower)


## What the toys on it cost: paid back when the brick is not laid again.
func worth() -> int:
	var coins: int = 0
	for tower: TdTower in toys:
		coins += tower.spent
	return coins


func to_dict() -> Dictionary:
	var riders: Array[Dictionary] = []
	for index: int in toys.size():
		var data: Dictionary = toys[index].to_dict()
		data["seat"] = seats[index]
		riders.append(data)
	return {"piece": piece.to_dict(), "why": why, "toys": riders}


static func from_dict(data: Dictionary) -> LooseBrick:
	var loose: LooseBrick = LooseBrick.new()
	loose.piece = BrickPiece.from_dict(SimJson.dict_of(data.get("piece")))
	loose.why = SimJson.int_of(data.get("why"))
	var cells: int = BrickCatalog.cell_count(loose.piece.shape)
	for raw: Variant in SimJson.array_of(data.get("toys")):
		var rider: Dictionary = SimJson.dict_of(raw)
		var tower: TdTower = TdTower.from_dict(rider)
		var place: int = SimJson.int_of(rider.get("seat"), -1)
		if ToyCatalog.is_valid(tower.toy) and place >= 0 and place < cells:
			if not loose.seats.has(place):
				loose.toys.append(tower)
				loose.seats.append(place)
	return loose
