class_name LightsOutAct
extends TdAct
## Lights out: toys see only TdCombat.DARK_REACH cells, but for those in the light of a torch.

const TORCHES: int = 3
const RADIUS: float = 2.4
const _COLUMNS: PackedInt32Array = [2, 5, 8]
## One torch in every third of the rug.
const _ROWS: PackedInt32Array = [3, 7, 11]

## Middles of the lit circles in cells, from the seed of the run and the wave alone.
var torches: PackedVector2Array = PackedVector2Array()


func lay(sim: TdSim) -> void:
	if torches.is_empty():
		var text: String = "torches-%d-%d" % [sim.run_seed, sim.wave]
		var rng: SimRng = SimRng.new(SimRng.seed_from_string(text))
		for index: int in TORCHES:
			var column: int = _COLUMNS[rng.pick_index(_COLUMNS.size())]
			torches.append(middle(Vector2i(column, _ROWS[index] + rng.range_int(-1, 1))))
	var dark: PackedByteArray = PackedByteArray()
	dark.resize(TdGrid.SIZE)
	for index: int in TdGrid.SIZE:
		dark[index] = 0 if _is_lit(middle(TdGrid.cell_of(index))) else 1
	sim.combat.dark = dark


func finish(sim: TdSim) -> void:
	sim.combat.dark = PackedByteArray()


func _is_lit(at: Vector2) -> bool:
	for torch: Vector2 in torches:
		if torch.distance_to(at) <= RADIUS:
			return true
	return false
