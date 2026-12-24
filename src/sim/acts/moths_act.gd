class_name MothsAct
extends TdAct
## Night moths: each one flies to the strongest toy that is still awake and sits down on it. The toy
## sleeps until the moth is popped or thrown off. They do no harm to the toy box: when only moths
## are left, they fly away.

const SPEED: float = 1.9
## At least one toy, and no more than one of so many, sleeps at a time. The other moths share.
const TOYS_A_MOTH: int = 3

var _slots: Dictionary[int, int] = {}
## Slot of a moth to the cell of its toy.
var _seats: Dictionary[int, int] = {}


func start(_sim: TdSim) -> void:
	_slots.clear()
	_seats.clear()


func spawned(sim: TdSim, slot: int) -> void:
	if sim.enemies.kind[slot] == EnemyCatalog.Kind.MOTH:
		sim.enemies.pace[slot] = 0.0
		_slots[slot] = sim.enemies.born_tick[slot]


func step(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	for slot: int in _slots.keys():
		if not is_same_bug(enemies, slot, _slots[slot]):
			_slots.erase(slot)
			_seats.erase(slot)
	if not _slots.is_empty() and are_last(sim, _slots.size()):
		for slot: int in _slots:
			leave(enemies, slot)
		_slots.clear()
		_seats.clear()
	for slot: int in _slots:
		_fly(sim, slot)
	_put_to_sleep(sim)


func finish(sim: TdSim) -> void:
	_slots.clear()
	_put_to_sleep(sim)


func _fly(sim: TdSim, slot: int) -> void:
	var enemies: TdEnemies = sim.enemies
	if enemies.push_left[slot] > 0.0:
		_seats.erase(slot)
		return
	var cell: int = _seats.get(slot, -1)
	if cell < 0 or sim.combat.tower_at(TdGrid.cell_of(cell)) == null:
		cell = _strongest(sim)
		if cell < 0:
			return
		_seats[slot] = cell
	go_to(enemies, slot, middle(TdGrid.cell_of(cell)), stride(enemies, slot, SPEED))


## The cell of the toy that is worth the most and has no moth yet. With enough toys asleep it is one
## of those.
func _strongest(sim: TdSim) -> int:
	var towers: Array[TdTower] = sim.combat.towers
	@warning_ignore("integer_division")
	var most: int = maxi(towers.size() / TOYS_A_MOTH, 1)
	var taken: Array[int] = []
	for cell: int in _seats.values():
		if not taken.has(cell):
			taken.append(cell)
	if taken.size() >= most:
		return taken[0]
	var best: TdTower = null
	for tower: TdTower in towers:
		if taken.has(TdGrid.index_of(tower.cell)):
			continue
		if best == null or tower.spent > best.spent:
			best = tower
	return TdGrid.index_of(best.cell) if best != null else -1


func _put_to_sleep(sim: TdSim) -> void:
	var enemies: TdEnemies = sim.enemies
	var asleep: Array[int] = []
	for slot: int in _slots:
		var cell: int = _seats.get(slot, -1)
		if cell < 0:
			continue
		var seat: Vector2 = middle(TdGrid.cell_of(cell))
		if seat.distance_to(Vector2(enemies.x[slot], enemies.y[slot])) < 0.1:
			asleep.append(cell)
	var changed: bool = false
	for tower: TdTower in sim.combat.towers:
		var sleeps: bool = asleep.has(TdGrid.index_of(tower.cell))
		if tower.resting == sleeps:
			continue
		tower.resting = sleeps
		changed = true
		var at: Vector2 = tower.center()
		sim.events.push(TdEvents.Kind.TOY_SLEEPS, 1.0 if sleeps else 0.0, at.x, at.y)
	if changed:
		sim.combat.refresh()
