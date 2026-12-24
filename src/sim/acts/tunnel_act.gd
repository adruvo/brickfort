class_name TunnelAct
extends TdAct
## The tunnel: the mole cricket walks to a marked cell of the way and digs. While it lives there, a
## short cut leads from that cell to a second one much closer to the toy box. Popped, the tunnel
## falls in. As the last bug it comes out and walks on.

## Where on the way the two ends are, as shares of its length.
const FROM: float = 0.22
const TO: float = 0.62
const DIG_SECONDS: float = 3.0
## Shorter ways are not worth a tunnel.
const LEAST: int = 10

## The two ends, (-1, -1) when the way is too short. They follow the way while the player builds.
var from: Vector2i = Vector2i(-1, -1)
var to: Vector2i = Vector2i(-1, -1)
var mole: int = -1

var _born: int = 0
var _dig: int = 0
var _arrived: bool = false


func lay(sim: TdSim) -> void:
	from = Vector2i(-1, -1)
	to = from
	var path: PackedInt32Array = sim.grid.path_cells(card.door)
	if path.size() < LEAST:
		return
	var steps: float = float(path.size() - 1)
	from = _open_cell(sim.grid, path, roundi(steps * FROM))
	to = _open_cell(sim.grid, path, roundi(steps * TO))


func start(sim: TdSim) -> void:
	lay(sim)
	mole = -1
	_arrived = false


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] == EnemyCatalog.Kind.MOLE:
		mole = slot
		_born = sim.enemies.born_tick[slot]


func step(sim: TdSim) -> void:
	if mole < 0 or from.x < 0:
		return
	var enemies: TdEnemies = sim.enemies
	if not is_same_bug(enemies, mole, _born):
		mole = -1
		_shut(sim)
		return
	if not _arrived:
		if Vector2(enemies.x[mole], enemies.y[mole]).distance_to(middle(from)) > 0.35:
			return
		_arrived = true
		_dig = int(DIG_SECONDS / DT)
		enemies.pace[mole] = 0.0
		return
	if are_last(sim, 1) and enemies.pace[mole] == 0.0:
		_shut(sim)
		walk_on(enemies, sim.grid, mole)
		return
	if _dig <= 0 or enemies.pace[mole] != 0.0 or stride(enemies, mole, 1.0) <= 0.0:
		return
	_dig -= 1
	if _dig == 0 and sim.grid.tunnel_open(from, to):
		sim.floor_changed()
		var out: Vector2 = middle(to)
		sim.events.push(TdEvents.Kind.TUNNEL, 1.0, out.x, out.y)


func finish(sim: TdSim) -> void:
	mole = -1
	_shut(sim)


## How far the digging is, 0 to 1.
func dug() -> float:
	if not _arrived:
		return 0.0
	return 1.0 - float(_dig) / (DIG_SECONDS / DT)


func _shut(sim: TdSim) -> void:
	if sim.grid.tunnel.x < 0:
		return
	sim.grid.tunnel_shut()
	sim.floor_changed()
	var at: Vector2 = middle(to)
	sim.events.push(TdEvents.Kind.TUNNEL, 0.0, at.x, at.y)


## The cell of the way at this step, or the next one that is not the end of a pipe.
static func _open_cell(grid: TdGrid, path: PackedInt32Array, step: int) -> Vector2i:
	for at: int in range(maxi(step, 1), path.size() - 1):
		if grid.pipe[path[at]] < 0:
			return TdGrid.cell_of(path[at])
	return Vector2i(-1, -1)
