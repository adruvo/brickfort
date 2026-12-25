class_name ThiefAct
extends TdAct
## The thieves: each one walks to a brick with a stud, pulls the stud out and carries it back to the
## hole it came from. Popped on the way, the stud is back in its brick. Without a stud to take a
## thief goes for the toy box.

enum Doing { GOING, PULLING, LEAVING }

const PULL_SECONDS: float = 1.0


class Job:
	extends RefCounted
	var slot: int = 0
	var born: int = 0
	var hole: int = 0
	var doing: Doing = Doing.GOING
	var brick: int = 0
	var stud: int = 0
	var field: PackedInt32Array = PackedInt32Array()
	var ticks: int = 0
	var at: Vector2 = Vector2.ZERO


var _jobs: Array[Job] = []


func start(_sim: TdSim) -> void:
	_jobs.clear()


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] != EnemyCatalog.Kind.THIEF:
		return
	var job: Job = Job.new()
	job.slot = slot
	job.born = sim.enemies.born_tick[slot]
	job.hole = maxi(sim.grid.entries.find(TdGrid.cell_of(sim.enemies.target_cell[slot])), 0)
	if _look_for_stud(sim, job):
		sim.enemies.pace[slot] = 0.0
		_jobs.append(job)


func step(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	for index: int in range(_jobs.size() - 1, -1, -1):
		var job: Job = _jobs[index]
		if not is_same_bug(enemies, job.slot, job.born):
			_jobs.remove_at(index)
			_give_back(sim, job)
		elif not _act(sim, job):
			_jobs.remove_at(index)


## Studs that are under way out of the room.
func stolen() -> int:
	var many: int = 0
	for job: Job in _jobs:
		many += 1 if job.doing == Doing.LEAVING else 0
	return many


## One tick of a thief. Returns false when its errand is over.
func _act(sim: TdSim, job: Job) -> bool:
	var enemies: TdEnemies = sim.enemies
	var grid: TdGrid = sim.grid
	var slot: int = job.slot
	job.at = Vector2(enemies.x[slot], enemies.y[slot])
	var far: float = stride(enemies, slot, EnemyCatalog.SPEED[EnemyCatalog.Kind.THIEF])
	match job.doing:
		Doing.GOING:
			if grid.stud[job.brick] == BrickCatalog.Stud.NONE and not _look_for_stud(sim, job):
				walk_on(enemies, grid, slot)
				return false
			if walk(enemies, grid, slot, job.field, far):
				job.doing = Doing.PULLING
				job.ticks = int(PULL_SECONDS / DT)
		Doing.PULLING:
			job.ticks -= 1 if far > 0.0 else 0
			if grid.stud[job.brick] == BrickCatalog.Stud.NONE:
				# A woodworm was faster: the brick is out of the wall.
				job.doing = Doing.GOING
			elif job.ticks <= 0:
				_take(sim, job)
		Doing.LEAVING:
			if enemies.target_cell[slot] < 0:
				if go_to(enemies, slot, outside(grid, job.hole), far):
					sim.events.push(TdEvents.Kind.STUD_GONE, 0.0, job.at.x, job.at.y)
					leave(enemies, slot)
					return false
			elif walk(enemies, grid, slot, job.field, far):
				enemies.target_cell[slot] = -1
	return true


## The best stud nobody else is after: under a toy first, then the closest to the hole.
func _look_for_stud(sim: TdSim, job: Job) -> bool:
	var grid: TdGrid = sim.grid
	var here: PackedInt32Array = grid.field_to(
		TdGrid.cell_of(maxi(sim.enemies.target_cell[job.slot], 0))
	)
	var best: int = -1
	var best_score: int = 1 << 20
	for index: int in TdGrid.SIZE:
		if grid.stud[index] == BrickCatalog.Stud.NONE or grid.brick[index] == 0 or _wanted(index):
			continue
		var cell: Vector2i = TdGrid.cell_of(index)
		var score: int = 0 if sim.combat.tower_at(cell) != null else 1000
		for way: Vector2i in TdGrid.NEIGHBOURS:
			var beside: Vector2i = cell + way
			if not grid.is_floor(beside) or beside == grid.goal:
				continue
			var steps: int = here[TdGrid.index_of(beside)]
			if steps >= 0 and score + steps < best_score:
				best_score = score + steps
				best = TdGrid.index_of(beside)
				job.brick = index
	if best < 0:
		return false
	job.field = grid.field_to(TdGrid.cell_of(best))
	return true


func _wanted(brick: int) -> bool:
	for job: Job in _jobs:
		if job.brick == brick:
			return true
	return false


func _take(sim: TdSim, job: Job) -> void:
	var grid: TdGrid = sim.grid
	job.doing = Doing.LEAVING
	job.stud = grid.stud[job.brick]
	_set_stud(sim, job.brick, BrickCatalog.Stud.NONE)
	sim.enemies.loads.carry[job.slot] = LuggageCatalog.Item.STUD
	job.field = grid.field_to(grid.entries[job.hole])
	sim.events.push(TdEvents.Kind.STUD_TAKEN, float(job.stud), job.at.x, job.at.y)


func _give_back(sim: TdSim, job: Job) -> void:
	if job.doing != Doing.LEAVING or sim.grid.brick[job.brick] == 0:
		return
	_set_stud(sim, job.brick, job.stud)
	var home: Vector2 = middle(TdGrid.cell_of(job.brick))
	sim.events.push(TdEvents.Kind.STUD_BACK, float(job.stud), home.x, home.y)


static func _set_stud(sim: TdSim, brick: int, stud: int) -> void:
	sim.grid.stud[brick] = stud
	var tower: TdTower = sim.combat.tower_at(TdGrid.cell_of(brick))
	if tower != null:
		tower.boosted = stud == BrickCatalog.Stud.BOOST
	sim.grid.rebuild()
	sim.combat.refresh()
