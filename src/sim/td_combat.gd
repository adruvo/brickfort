class_name TdCombat
extends RefCounted
## Toys choosing targets and shooting, and the projectiles in the air. What a toy does
## depends on its variant (bought, branch A or B, see ToyCatalog).

enum Shot { PLANE, MARBLE, BOMBER, JAM }

const DT: float = 1.0 / 30.0
const RETRY_TICKS: int = 3
## With no bug near, a toy looks again when the closest one could have come: ticks per cell
## and the longest nap.
const TICKS_PER_CELL: float = 5.0
const NAP_TICKS: int = 12
## How often a toy that never fires is looked at again.
const TICKS_IDLE: int = 30
## Cells a toy sees in the dark.
const DARK_REACH: float = 2.0
const STRIDE: int = 13
const F_X: int = 0
const F_Y: int = 1
const F_PREV_X: int = 2
const F_PREV_Y: int = 3
const F_FROM_X: int = 4
const F_FROM_Y: int = 5
const F_TO_X: int = 6
const F_TO_Y: int = 7
const F_PROGRESS: int = 8
const F_DAMAGE: int = 9
const F_RADIUS: int = 10
const F_ROW: int = 11
const F_HOPS: int = 12

var towers: Array[TdTower] = []
var mods: RunMods = RunMods.new()
var stats: RunStats = RunStats.new()
var puddles: TdPuddles = TdPuddles.new()
var lumps: TdLumps = TdLumps.new()
var tracks: TdTracks
var fire: TdFire = TdFire.new()
## What two toys do together.
var pairs: TdPairs
## 1 for every cell without light, empty while the whole rug is lit (LightsOutAct, LampMothAct).
var dark: PackedByteArray = PackedByteArray()
## Ticks since the wave began (the wind-up key looks at it).
var wave_ticks: int = 0

## Projectiles: shot_count in flight, STRIDE floats each in shot_data (see the F_ consts).
var shot_count: int = 0
var shot_kind: PackedInt32Array = PackedInt32Array()
var shot_data: PackedFloat32Array = PackedFloat32Array()
var shot_target: PackedInt32Array = PackedInt32Array()
var shot_target_born: PackedInt32Array = PackedInt32Array()

## enemies.kills when the wave began, for the snowball.
var _kills_before: int = 0
var _enemies: TdEnemies
var _events: TdEvents
var _grid: TdGrid
var _by_cell: Dictionary[int, TdTower] = {}
var _picked: PackedInt32Array = PackedInt32Array()


func _init(enemies: TdEnemies, events: TdEvents, grid: TdGrid) -> void:
	_enemies = enemies
	_events = events
	_grid = grid
	pairs = TdPairs.new(grid, events)
	tracks = TdTracks.new(pairs)
	_enemies.stats = stats
	_enemies.puddles = puddles


## Replaces the sticker rules and the statistics (a loaded run).
func adopt(run_mods: RunMods, run_stats: RunStats) -> void:
	mods = run_mods
	stats = run_stats
	_enemies.mods = run_mods
	_enemies.stats = run_stats
	refresh()


## Do as many of this toy stand as the glass marble allows?
func kind_is_full(toy: int) -> bool:
	if mods.kind_limit <= 0:
		return false
	var standing: int = 0
	for tower: TdTower in towers:
		standing += 1 if tower.toy == toy else 0
	return standing >= mods.kind_limit


func tower_at(cell: Vector2i) -> TdTower:
	return _by_cell.get(TdGrid.index_of(cell))


## The brick without a toy that lies closest to a cell (steps along the grid), or the cell
## itself when there is none. Where a keyboard or pad cursor starts with a toy in hand.
func free_brick_near(from: Vector2i) -> Vector2i:
	var best: Vector2i = from
	var best_distance: int = 9999
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if _grid.brick[index] == 0 or tower_at(cell) != null:
			continue
		var distance: int = absi(cell.x - from.x) + absi(cell.y - from.y)
		if distance < best_distance:
			best_distance = distance
			best = cell
	return best


func add(tower: TdTower) -> void:
	if tower.row < 0 or tower.row >= stats.toy.size():
		tower.row = stats.add_row(tower.toy)
	towers.append(tower)
	_by_cell[TdGrid.index_of(tower.cell)] = tower
	refresh()


## Toys that ride on a lifted brick: where each of them stands now.
func carry(riders: Dictionary[TdTower, Vector2i]) -> void:
	for tower: TdTower in riders:
		_by_cell.erase(TdGrid.index_of(tower.cell))
	for tower: TdTower in riders:
		tower.cell = riders[tower]
		tower.aim = tower.center() + Vector2(0.0, -1.0)
		_by_cell[TdGrid.index_of(tower.cell)] = tower
	refresh()


func remove(tower: TdTower) -> void:
	towers.erase(tower)
	_by_cell.erase(TdGrid.index_of(tower.cell))
	refresh()


## Works out what studs, stickers, drums and neighbours do for every toy. Call it after a
## toy was added, removed or upgraded and after a sticker was taken.
func refresh() -> void:
	_enemies.pops.coin_spots.clear()
	_enemies.chilly.resize(stats.toy.size())
	_enemies.chilly.fill(0)
	for tower: TdTower in towers:
		TdSpots.refresh(self, _grid, _enemies, tower)
	for drum: TdTower in towers:
		if drum.toy != ToyCatalog.Toy.DRUM or drum.resting:
			continue
		var reach: float = reach_of(drum)
		var share: float = ToyCatalog.special(drum.toy, drum.variant())
		for tower: TdTower in towers:
			if tower.toy == ToyCatalog.Toy.DRUM:
				continue
			if tower.center().distance_to(drum.center()) <= reach:
				tower.hurry = maxf(tower.hurry, share)
				tower.drum_row = drum.row
		var pay: int = ToyCatalog.extra(drum.toy, drum.variant())
		if pay > 0:
			_enemies.pops.coin_spots.append(drum.center().x)
			_enemies.pops.coin_spots.append(drum.center().y)
			_enemies.pops.coin_spots.append(reach * reach)
			_enemies.pops.coin_spots.append(float(pay))


## How far a toy sees. In the dark no farther than DARK_REACH.
func reach_of(tower: TdTower) -> float:
	var reach: float = ToyCatalog.reach(tower.toy, tower.variant()) + tower.reach_bonus
	if not dark.is_empty() and dark[TdGrid.index_of(tower.cell)] != 0:
		return minf(reach, DARK_REACH)
	return reach


func damage_of(tower: TdTower) -> float:
	var amount: float = ToyCatalog.damage(tower.toy, tower.variant()) * tower.damage_mult
	if mods.has(StickerCatalog.Sticker.SNOWBALL):
		var grown: float = float(_enemies.kills - _kills_before) * StickerCatalog.SNOWBALL_STEP
		amount *= 1.0 + minf(grown, StickerCatalog.SNOWBALL_MAX)
	if tower.toy == ToyCatalog.Toy.DOLL:
		amount *= ToyCatalog.grown(tower.variant(), tower.age)
	return amount


func rate_of(tower: TdTower) -> float:
	var rate: float = tower.rate_mult * (1.0 + tower.hurry) * (1.0 + tower.frenzy)
	if mods.has(StickerCatalog.Sticker.WIND_UP_KEY):
		if float(wave_ticks) * DT < StickerCatalog.WIND_UP_SECONDS:
			rate *= StickerCatalog.WIND_UP_RATE
	return rate


func cooldown_ticks(tower: TdTower) -> int:
	var seconds: float = ToyCatalog.cooldown(tower.toy, tower.variant()) / rate_of(tower)
	if tower.toy == ToyCatalog.Toy.JACK:
		# In a long endless run the lid takes longer and longer to wind up.
		seconds /= _enemies.grip
	return maxi(roundi(seconds / DT), 1)


func hits_flying(toy: int) -> bool:
	return ToyCatalog.hits_flying(toy) or mods.has(StickerCatalog.Sticker.FLY_PAPER)


## Does this ray of a magnifying glass still rest on a bug? For the view.
func is_lit(tower: TdTower, ray: int) -> bool:
	return _enemies.is_alive(tower.lit[ray])


## Where a bug is, for the view: x, y in cells and the height it flies at.
func bug_at(bug: int) -> Vector3:
	var high: bool = EnemyCatalog.FLYING[_enemies.kind[bug]]
	return Vector3(_enemies.x[bug], _enemies.y[bug], 1.1 if high else 0.0)


## A new wave through these holes: every toy stands, is loaded and calm.
## ahead: somebody in it walks to the next stop of the toy box.
func start_wave(entries: Array[int] = [0], ahead: bool = false) -> void:
	wave_ticks = 0
	_kills_before = _enemies.kills
	pairs.clear()
	tracks.start_wave(_grid, entries, ahead)
	lumps.clear()
	fire.clear()
	refresh()
	for tower: TdTower in towers:
		tower.cooldown = RETRY_TICKS
		tower.shots = 0
		tower.stunned = 0
		tower.frenzy = 0.0
		tower.heat = 0.0
		tower.lit.clear()


## A wave is over: the nesting dolls got a bit bigger.
func grow_up() -> void:
	for tower: TdTower in towers:
		tower.age += 1


func clear_shots() -> void:
	shot_count = 0
	puddles.clear()
	lumps.clear()
	tracks.clear()
	fire.clear()
	pairs.clear()
	for tower: TdTower in towers:
		tower.stunned = 0
		tower.frenzy = 0.0
		tower.heat = 0.0
		tower.lit.clear()


func step() -> void:
	wave_ticks += 1
	if mods.has(StickerCatalog.Sticker.HOURGLASS):
		if wave_ticks % int(StickerCatalog.HOURGLASS_EVERY / DT) == 0:
			_freeze_all()
	_take_stomps()
	for index: int in towers.size():
		var tower: TdTower = towers[index]
		if tower.stunned > 0 or tower.resting:
			tower.stunned = maxi(tower.stunned - 1, 0)
			continue
		tower.cooldown -= 1
		if tower.cooldown > 0:
			continue
		if ToyCatalog.cooldown(tower.toy, tower.variant()) <= 0.0:
			tower.cooldown = TICKS_IDLE
			continue
		stats.source = tower.row
		if _fire(index, tower):
			tower.cooldown = cooldown_ticks(tower)
			tower.shots += 1
			if tower.hurry > 0.0:
				stats.count_help(tower.drum_row)
		else:
			var far: float = (_enemies.nearest - reach_of(tower)) * TICKS_PER_CELL
			tower.cooldown = clampi(int(far), RETRY_TICKS, NAP_TICKS)
	_step_shots()
	puddles.step(_enemies)
	lumps.step(_enemies, _events)
	tracks.step(_enemies, _events)
	fire.step(_enemies)
	pairs.step(self, _enemies)
	stats.source = -1


## The hourglass sticker: everybody stops for a moment.
func _freeze_all() -> void:
	stats.source = -1
	for slot: int in _enemies.count:
		_enemies.stun(slot, StickerCatalog.HOURGLASS_SECONDS)


## The roach king stamped: toys nearby fall over.
func _take_stomps() -> void:
	var data: PackedFloat32Array = _enemies.stomps
	if data.is_empty():
		return
	for at: int in range(0, data.size(), 2):
		var from: Vector2 = Vector2(data[at], data[at + 1])
		for tower: TdTower in towers:
			if tower.center().distance_to(from) <= EnemyCatalog.STOMP_RADIUS:
				tower.stunned = int(EnemyCatalog.STOMP_STUN_SECONDS / DT)
	_enemies.stomps.clear()


func _fire(index: int, tower: TdTower) -> bool:
	if TdTricks.KNOWN.has(tower.toy):
		return TdTricks.play(self, _enemies, _events, index)
	var from: Vector2 = tower.center()
	var reach: float = reach_of(tower)
	var column: int = tower.variant()
	var branch: int = tower.branch if tower.level > 0 else ToyCatalog.Branch.NONE
	var prefer: int = 0
	if tower.toy == ToyCatalog.Toy.WATER:
		prefer = 1
	elif tower.toy == ToyCatalog.Toy.PLANE:
		prefer = 2
	var flying: bool = hits_flying(tower.toy) or tower.toy == ToyCatalog.Toy.TOP
	var target: int = _enemies.first_in_range(from.x, from.y, reach, true, flying, prefer)
	if target < 0:
		return false
	var at: Vector2 = Vector2(_enemies.x[target], _enemies.y[target])
	var amount: float = damage_of(tower)
	var glitter: bool = mods.has(StickerCatalog.Sticker.GLITTER)
	var special: bool = (
		glitter and tower.shots % StickerCatalog.GLITTER_EVERY == (StickerCatalog.GLITTER_EVERY - 1)
	)
	if special:
		amount *= StickerCatalog.GLITTER_MULT
	tower.aim = at
	_events.push(TdEvents.Kind.FIRE, float(index), at.x, at.y, 1.0 if special else 0.0)
	match tower.toy:
		ToyCatalog.Toy.SOLDIER:
			_fire_soldier(index, tower, target, amount, special)
		ToyCatalog.Toy.ROBOT:
			_fire_robot(from, at, reach, amount, tower, branch)
		ToyCatalog.Toy.WATER:
			_fire_water(tower, target, reach, amount, branch)
		ToyCatalog.Toy.PLANE:
			_fire_plane(tower, target, reach, amount, branch)
		ToyCatalog.Toy.MARBLE:
			_fire_marble(tower, target, amount, branch)
		ToyCatalog.Toy.TOP:
			var before: int = stats.pops[tower.row]
			TdAreas.grind(_enemies, from, reach, amount, hits_flying(tower.toy))
			if branch == ToyCatalog.Branch.B:
				var popped: int = stats.pops[tower.row] - before
				var speed_up: float = float(popped) * ToyCatalog.FRENZY_STEP
				tower.frenzy = minf(tower.frenzy + speed_up, ToyCatalog.FRENZY_MAX)
		ToyCatalog.Toy.DRUM:
			_enemies.damage_area(from.x, from.y, reach, amount, true, true)
			TdAreas.stun(_enemies, from, reach, ToyCatalog.BEAT_STUN_SECONDS)
	return true


## Branch A shoots through everything in a line, branch B at several bugs at once.
func _fire_soldier(index: int, tower: TdTower, target: int, amount: float, special: bool) -> void:
	var column: int = tower.variant()
	if tower.level > 0 and tower.branch == ToyCatalog.Branch.A:
		var from: Vector2 = tower.center()
		var at: Vector2 = Vector2(_enemies.x[target], _enemies.y[target])
		var end: Vector2 = from + (at - from).normalized() * reach_of(tower)
		TdAreas.line(_enemies, from, end, ToyCatalog.BULLET_WIDTH, amount)
		return
	_enemies.damage(target, amount)
	var more: int = int(ToyCatalog.special(tower.toy, column)) - 1
	if more <= 0:
		return
	_picked.clear()
	_picked.append(target)
	var center: Vector2 = tower.center()
	var reach: float = reach_of(tower)
	for shot: int in more:
		var next: int = _enemies.first_in_range(center.x, center.y, reach, true, true, 0, _picked)
		if next < 0:
			return
		_picked.append(next)
		_events.push(
			TdEvents.Kind.FIRE,
			float(index),
			_enemies.x[next],
			_enemies.y[next],
			1.0 if special else 0.0
		)
		_enemies.damage(next, amount)


## Branch A burns in four directions, branch B shocks what it hits.
func _fire_robot(
	from: Vector2, at: Vector2, reach: float, amount: float, tower: TdTower, branch: int
) -> void:
	var way: Vector2 = (at - from).normalized()
	if way == Vector2.ZERO:
		way = Vector2.DOWN
	var stun: float = 0.0
	if branch == ToyCatalog.Branch.B:
		stun = ToyCatalog.special(tower.toy, tower.variant())
	var wet: int = pairs.wet_in_beam(_enemies, from, from + way * reach)
	var spot: Vector2 = Vector2.ZERO
	if wet >= 0:
		spot = Vector2(_enemies.x[wet], _enemies.y[wet])
	TdAreas.line(_enemies, from, from + way * reach, ToyCatalog.BEAM_WIDTH, amount, stun)
	if wet >= 0:
		pairs.spark(_enemies, wet, spot, amount)
	if branch != ToyCatalog.Branch.A:
		return
	for turn: int in range(1, 4):
		var side: Vector2 = way.rotated(float(turn) * PI * 0.5)
		# The beams share their first part, so bugs next to the robot are not hit four times.
		var start: Vector2 = from + side * (ToyCatalog.BEAM_WIDTH * 1.5)
		TdAreas.line(_enemies, start, from + side * reach, ToyCatalog.BEAM_WIDTH, amount)


## Branch A freezes with every sixth jet, branch B wets everything in reach.
func _fire_water(tower: TdTower, target: int, reach: float, amount: float, branch: int) -> void:
	var keep: float = 1.0 - ToyCatalog.special(tower.toy, tower.variant())
	var ticks: int = int(ToyCatalog.SLOW_SECONDS * mods.slow_time_mult() / DT)
	if branch == ToyCatalog.Branch.B:
		var from: Vector2 = tower.center()
		TdAreas.slow(_enemies, from, reach, keep, ticks, true)
		for bug: int in TdAreas.near(_enemies, from, reach, true):
			pairs.soak(_enemies, bug)
		_enemies.damage_area(from.x, from.y, reach, amount, true, true)
		return
	_enemies.slow(target, keep, ticks)
	pairs.soak(_enemies, target)
	if branch == ToyCatalog.Branch.A:
		if tower.shots % ToyCatalog.FREEZE_EVERY == ToyCatalog.FREEZE_EVERY - 1:
			_enemies.stun(target, ToyCatalog.FREEZE_SECONDS)
	_enemies.damage(target, amount)


## Branch A launches a squadron at different bugs, branch B one heavy bomber.
func _fire_plane(tower: TdTower, target: int, reach: float, amount: float, branch: int) -> void:
	var column: int = tower.variant()
	var from: Vector2 = tower.center()
	var radius: float = ToyCatalog.special(tower.toy, column) * mods.splash_mult()
	var kind: int = Shot.BOMBER if branch == ToyCatalog.Branch.B else Shot.PLANE
	_launch(kind, from, target, amount, radius, tower.row)
	var planes: int = ToyCatalog.extra(tower.toy, column)
	_picked.clear()
	_picked.append(target)
	for plane: int in range(1, planes):
		var next: int = _enemies.first_in_range(from.x, from.y, reach, true, true, 2, _picked)
		if next < 0:
			next = target
		else:
			_picked.append(next)
		# The squadron fans out before it turns to its targets.
		var fan: float = (float(plane) - float(planes - 1) * 0.5) * 0.5
		_launch(kind, from + Vector2(fan, 0.0), next, amount, radius, tower.row)


## Branch A hops on to the next bugs, branch B leaves a puddle of jam.
func _fire_marble(tower: TdTower, target: int, amount: float, branch: int) -> void:
	var column: int = tower.variant()
	var radius: float = ToyCatalog.special(tower.toy, column) * mods.splash_mult()
	var kind: int = Shot.JAM if branch == ToyCatalog.Branch.B else Shot.MARBLE
	_launch(kind, tower.center(), target, amount, radius, tower.row)
	var at: int = (shot_count - 1) * STRIDE
	shot_data[at + F_HOPS] = float(ToyCatalog.extra(tower.toy, column))


func _launch(kind: int, from: Vector2, target: int, amount: float, radius: float, row: int) -> void:
	var to: Vector2 = Vector2(_enemies.x[target], _enemies.y[target])
	if kind == Shot.MARBLE or kind == Shot.JAM:
		# Marbles do not home in: they land where the bug will be.
		var lead: Vector2 = to - Vector2(_enemies.prev_x[target], _enemies.prev_y[target])
		to += lead * (ToyCatalog.MARBLE_FLIGHT / DT) * 0.8
	var slot: int = shot_count
	shot_count += 1
	if shot_kind.size() < shot_count:
		shot_kind.append(0)
		shot_target.append(-1)
		shot_target_born.append(0)
		shot_data.resize(shot_count * STRIDE)
	var at: int = slot * STRIDE
	shot_kind[slot] = kind
	shot_data[at + F_X] = from.x
	shot_data[at + F_Y] = from.y
	shot_data[at + F_PREV_X] = from.x
	shot_data[at + F_PREV_Y] = from.y
	shot_data[at + F_FROM_X] = from.x
	shot_data[at + F_FROM_Y] = from.y
	shot_data[at + F_TO_X] = to.x
	shot_data[at + F_TO_Y] = to.y
	shot_data[at + F_PROGRESS] = 0.0
	shot_data[at + F_DAMAGE] = amount
	shot_data[at + F_RADIUS] = radius
	shot_data[at + F_ROW] = float(row)
	shot_data[at + F_HOPS] = 0.0
	shot_target[slot] = target
	shot_target_born[slot] = _enemies.born_tick[target]


func _step_shots() -> void:
	var slot: int = 0
	var marble_step: float = DT / ToyCatalog.MARBLE_FLIGHT
	while slot < shot_count:
		var at: int = slot * STRIDE
		shot_data[at + F_PREV_X] = shot_data[at + F_X]
		shot_data[at + F_PREV_Y] = shot_data[at + F_Y]
		var landed: bool = false
		if shot_kind[slot] == Shot.MARBLE or shot_kind[slot] == Shot.JAM:
			var t: float = minf(shot_data[at + F_PROGRESS] + marble_step, 1.0)
			shot_data[at + F_PROGRESS] = t
			shot_data[at + F_X] = lerpf(shot_data[at + F_FROM_X], shot_data[at + F_TO_X], t)
			shot_data[at + F_Y] = lerpf(shot_data[at + F_FROM_Y], shot_data[at + F_TO_Y], t)
			landed = t >= 1.0
		else:
			landed = _step_plane(slot, at)
		if landed and not _land(slot, at):
			_drop_shot(slot)
		else:
			slot += 1


## Planes home in on their target while it lives, then finish on its last position.
func _step_plane(slot: int, at: int) -> bool:
	var target: int = shot_target[slot]
	if _enemies.is_alive(target) and _enemies.born_tick[target] == shot_target_born[slot]:
		shot_data[at + F_TO_X] = _enemies.x[target]
		shot_data[at + F_TO_Y] = _enemies.y[target]
	var dx: float = shot_data[at + F_TO_X] - shot_data[at + F_X]
	var dy: float = shot_data[at + F_TO_Y] - shot_data[at + F_Y]
	var gap: float = sqrt(dx * dx + dy * dy)
	var move: float = ToyCatalog.PLANE_SPEED * DT
	if gap <= move:
		shot_data[at + F_X] = shot_data[at + F_TO_X]
		shot_data[at + F_Y] = shot_data[at + F_TO_Y]
		return true
	shot_data[at + F_X] += dx / gap * move
	shot_data[at + F_Y] += dy / gap * move
	return false


## Returns true when the marble hops on and stays in the air.
func _land(slot: int, at: int) -> bool:
	var kind: int = shot_kind[slot]
	var plane: bool = kind == Shot.PLANE or kind == Shot.BOMBER
	var flying: bool = plane or mods.has(StickerCatalog.Sticker.FLY_PAPER)
	var x: float = shot_data[at + F_X]
	var y: float = shot_data[at + F_Y]
	var radius: float = shot_data[at + F_RADIUS]
	var amount: float = shot_data[at + F_DAMAGE]
	stats.source = int(shot_data[at + F_ROW])
	_enemies.damage_area(x, y, radius, amount, true, flying)
	_events.push(TdEvents.Kind.IMPACT, float(kind), x, y, radius)
	if kind == Shot.JAM:
		var hurt: float = amount * ToyCatalog.JAM_DAMAGE_SHARE
		puddles.add(x, y, radius, ToyCatalog.JAM_SECONDS, hurt, stats.source)
	elif kind == Shot.MARBLE:
		if pairs.whip(self, _enemies, Vector2(x, y), amount, stats.source):
			return false
	if shot_data[at + F_HOPS] < 1.0:
		return false
	var next: int = _enemies.first_in_range(
		x, y, ToyCatalog.BOUNCE_FAR, true, flying, 0, PackedInt32Array(), ToyCatalog.BOUNCE_NEAR
	)
	if next < 0:
		return false
	shot_data[at + F_HOPS] -= 1.0
	shot_data[at + F_DAMAGE] = amount * ToyCatalog.BOUNCE_KEEP
	shot_data[at + F_PROGRESS] = 0.0
	shot_data[at + F_FROM_X] = x
	shot_data[at + F_FROM_Y] = y
	shot_data[at + F_TO_X] = _enemies.x[next]
	shot_data[at + F_TO_Y] = _enemies.y[next]
	return true


func _drop_shot(slot: int) -> void:
	var last: int = shot_count - 1
	if slot != last:
		shot_kind[slot] = shot_kind[last]
		shot_target[slot] = shot_target[last]
		shot_target_born[slot] = shot_target_born[last]
		for field: int in STRIDE:
			shot_data[slot * STRIDE + field] = shot_data[last * STRIDE + field]
	shot_count = last
