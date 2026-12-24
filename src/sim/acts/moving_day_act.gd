class_name MovingDayAct
extends TdAct
## Moving day: every beetle carries a brick. Popped inside one of the chalk rings the brick is the
## player's in the next build phase (TdLuggage counts them), anywhere else it breaks.

const RINGS: int = 2
const RADIUS: float = 1.7
const MOST: int = 3
## Where a ring may lie: well inside the rug.
const _PLACES: Array[Vector2i] = [
	Vector2i(2, 3),
	Vector2i(8, 3),
	Vector2i(5, 5),
	Vector2i(2, 8),
	Vector2i(8, 8),
	Vector2i(5, 10),
	Vector2i(3, 12),
	Vector2i(8, 12),
]

## Middles of the rings in cells, from the seed of the run and the wave alone.
var rings: PackedVector2Array = PackedVector2Array()


func lay(sim: TdSim) -> void:
	if not rings.is_empty():
		return
	var text: String = "rings-%d-%d" % [sim.run_seed, sim.wave]
	var rng: SimRng = SimRng.new(SimRng.seed_from_string(text))
	var places: Array[Vector2i] = _PLACES.duplicate()
	rng.shuffle(places)
	for place: Vector2i in places:
		if rings.size() < RINGS and not sim.grid.is_reserved(place):
			rings.append(middle(place))


func start(sim: TdSim) -> void:
	sim.enemies.loads.rings = rings
	sim.enemies.loads.ring_bricks = MOST


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] == EnemyCatalog.Kind.BEETLE:
		sim.enemies.loads.carry[slot] = LuggageCatalog.Item.MOVED_BRICK


func finish(sim: TdSim) -> void:
	sim.enemies.loads.rings = PackedVector2Array()
