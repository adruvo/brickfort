class_name TdEnemies
extends RefCounted
## All enemies of a run as parallel packed arrays (no object per enemy). Positions are
## in cells; the center of cell (x, y) is (x + 0.5, y + 0.5).

const DT: float = 1.0 / 30.0
## After a stun a bug cannot be stunned for this many times its length.
const STUN_REST: int = 2
const BOSS_STUN_SHARE: float = 0.35
## Ticks of a slow that never ends (bubble gum).
const FOREVER: int = 1 << 24

var mods: RunMods = RunMods.new()
var stats: RunStats = RunStats.new()
var puddles: TdPuddles = TdPuddles.new()
var pops: TdPopRules = TdPopRules.new()
## Bugs the guard dog still throws out in this wave.
var guard_left: int = 0
## Where a boss stamped in the last step: x and y per stamp. TdCombat reads and clears it.
var stomps: PackedFloat32Array = PackedFloat32Array()

var count: int = 0
var alive_count: int = 0
var tick: int = 0
var hp_mult: float = 1.0
var speed_mult: float = 1.0
## How well slows, stuns and pushes work, see WavePlan.grip.
var grip: float = 1.0
var bounty_mult: int = 1
## Coins for a boss of this wave.
var boss_bounty: int = EnemyCatalog.BOUNTY[EnemyCatalog.Kind.QUEEN]
var kills: int = 0
var boss_kills: int = 0
## Bugs that reached the toy box in this run, by EnemyCatalog.Kind.
var leaked: PackedInt32Array = PackedInt32Array()
## Coins and lost lives since the sim last collected them.
var pending_bounty: int = 0
var pending_lives: int = 0

var kind: PackedInt32Array = PackedInt32Array()
var alive: PackedByteArray = PackedByteArray()
var hp: PackedFloat32Array = PackedFloat32Array()
var max_hp: PackedFloat32Array = PackedFloat32Array()
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var prev_x: PackedFloat32Array = PackedFloat32Array()
var prev_y: PackedFloat32Array = PackedFloat32Array()
## Cell the enemy walks to, -1 for flyers and for who steps over the bricks.
var target_cell: PackedInt32Array = PackedInt32Array()
## Distance left to the toy box in cells: the smallest is the "first" enemy.
var progress: PackedFloat32Array = PackedFloat32Array()
var slow_ticks: PackedInt32Array = PackedInt32Array()
var slow_factor: PackedFloat32Array = PackedFloat32Array()
var hit_tick: PackedInt32Array = PackedInt32Array()
var born_tick: PackedInt32Array = PackedInt32Array()
var brood_ticks: PackedInt32Array = PackedInt32Array()
## Hits the shell still swallows.
var shell: PackedInt32Array = PackedInt32Array()
## 1 for a champion of the difficulty ladder.
var elite: PackedByteArray = PackedByteArray()
var stun_ticks: PackedInt32Array = PackedInt32Array()
var stun_rest: PackedInt32Array = PackedInt32Array()
## Above zero while a roach runs, below zero while it rests.
var dash_ticks: PackedInt32Array = PackedInt32Array()
## Cells the bug still slides back after a punch.
var push_left: PackedFloat32Array = PackedFloat32Array()
## How far the next throw of a surprise box still carries this bug, 1.0 at first.
var hold_off: PackedFloat32Array = PackedFloat32Array()
## Side of the path a wide bug walks on, 0 or 1 (see EnemyCatalog.WIDE).
var lane: PackedByteArray = PackedByteArray()
## Cells per second of the kind, and 1 for a wide one: copied here once, the tables are slow.
var pace: PackedFloat32Array = PackedFloat32Array()
var wide: PackedByteArray = PackedByteArray()
## 1 for a bug with a habit, see TdHabits.
var busy: PackedByteArray = PackedByteArray()
## 1 for a bug in the air.
var air: PackedByteArray = PackedByteArray()
## Share of the damage that gets through: curled up or covered by its tail.
var guard: PackedFloat32Array = PackedFloat32Array()
## Head of the centipede a part follows, -1 for everybody else.
var leader: PackedInt32Array = PackedInt32Array()
## How far a head walked in this tick. A part that still waits in the hole has less than 0.
var moved: PackedFloat32Array = PackedFloat32Array()
## 1 for the RunStats rows of toys that slow what they hit (green crayon).
var chilly: PackedByteArray = PackedByteArray()
## 1 for a bug that walks to the next stop of the toy box (EnemyCatalog.AHEAD).
var ahead: PackedByteArray = PackedByteArray()
## Kicks a dung beetle already gave the wagon, and those the sim still has to answer.
var kicks: PackedByteArray = PackedByteArray()
var wagon_kicks: int = 0
## The paint on the bugs, and what they carry.
var paint: TdPaint = TdPaint.new()
var loads: TdLuggage = TdLuggage.new()
## True when the last few bugs of a wave are on the rug and nobody else comes (the broom).
var last_few: bool = false
## Gap between the last search of first_in_range and the closest bug of all, in cells.
var nearest: float = 0.0

var _grid: TdGrid
var _events: TdEvents
var _free: PackedInt32Array = PackedInt32Array()
var _spawned: int = 0
var _wide_spawned: int = 0
var _queue: TdQueue = TdQueue.new()


func _init(grid: TdGrid, events: TdEvents) -> void:
	_grid = grid
	_events = events
	leaked.resize(EnemyCatalog.COUNT)


func clear() -> void:
	count = 0
	alive_count = 0
	_spawned = 0
	_wide_spawned = 0
	_free.clear()
	kind.clear()
	target_cell.clear()
	slow_ticks.clear()
	hit_tick.clear()
	born_tick.clear()
	brood_ticks.clear()
	alive.clear()
	hp.clear()
	max_hp.clear()
	x.clear()
	y.clear()
	prev_x.clear()
	prev_y.clear()
	progress.clear()
	slow_factor.clear()
	shell.clear()
	elite.clear()
	stun_ticks.clear()
	stun_rest.clear()
	dash_ticks.clear()
	push_left.clear()
	hold_off.clear()
	lane.clear()
	pace.clear()
	wide.clear()
	busy.clear()
	air.clear()
	guard.clear()
	leader.clear()
	moved.clear()
	ahead.clear()
	kicks.clear()
	paint.clear()
	loads.clear()
	wagon_kicks = 0
	stomps.clear()
	pops.clear()


## Spawns just outside the rug at an entry. Returns the slot.
func spawn_at_entry(enemy_kind: int, entry: int) -> int:
	var cell: Vector2i = _grid.entries[entry]
	var outside: Vector2i = RoomCatalog.outside(cell)
	var start_x: float = float(cell.x) + 0.5 + float(outside.x)
	var start_y: float = float(cell.y) + 0.5 + float(outside.y)
	var straight: bool = EnemyCatalog.FLYING[enemy_kind] or EnemyCatalog.STRAIGHT.has(enemy_kind)
	var target: int = -1 if straight else TdGrid.index_of(cell)
	var slot: int = spawn(enemy_kind, start_x, start_y, target)
	if enemy_kind == EnemyCatalog.Kind.CENTIPEDE:
		TdHabits.grow_tail(self, slot)
	return slot


func spawn(enemy_kind: int, at_x: float, at_y: float, target: int) -> int:
	var slot: int = _take_slot()
	kind[slot] = enemy_kind
	alive[slot] = 1
	max_hp[slot] = EnemyCatalog.HP[enemy_kind] * hp_mult
	hp[slot] = max_hp[slot]
	x[slot] = at_x
	y[slot] = at_y
	prev_x[slot] = at_x
	prev_y[slot] = at_y
	target_cell[slot] = target
	slow_ticks[slot] = 0
	slow_factor[slot] = 1.0
	hit_tick[slot] = -1000
	born_tick[slot] = tick
	brood_ticks[slot] = int(TdHabits.pause(enemy_kind) / DT)
	busy[slot] = 1 if brood_ticks[slot] > 0 else 0
	shell[slot] = EnemyCatalog.SHELL[enemy_kind]
	air[slot] = 1 if EnemyCatalog.FLYING[enemy_kind] else 0
	guard[slot] = 1.0
	leader[slot] = -1
	moved[slot] = 0.0
	ahead[slot] = 1 if EnemyCatalog.AHEAD.has(enemy_kind) and not _grid.stops.is_empty() else 0
	kicks[slot] = 0
	loads.carry[slot] = 0
	paint.until[slot] = 0
	elite[slot] = 0
	stun_ticks[slot] = 0
	stun_rest[slot] = 0
	dash_ticks[slot] = 0
	push_left[slot] = 0.0
	hold_off[slot] = 1.0
	pace[slot] = EnemyCatalog.SPEED[enemy_kind]
	wide[slot] = 1 if EnemyCatalog.WIDE[enemy_kind] else 0
	if wide[slot] != 0:
		_wide_spawned += 1
		lane[slot] = _wide_spawned % 2
	_spawned += 1
	if mods.has(StickerCatalog.Sticker.BUBBLE_GUM) and not EnemyCatalog.is_boss(enemy_kind):
		if _spawned % StickerCatalog.BUBBLE_GUM_EVERY == 0:
			slow_factor[slot] = StickerCatalog.BUBBLE_GUM_KEEP
			slow_ticks[slot] = FOREVER
	progress[slot] = _grid.way_left(target_cell[slot], x[slot], y[slot], ahead[slot] != 0)
	alive_count += 1
	return slot


## Moves every enemy by one tick. Lost lives land in pending_lives.
func step() -> void:
	tick += 1
	var goal: int = TdGrid.index_of(_grid.goal)
	var next_goal: int = TdGrid.index_of(_grid.next_stop())
	var goal_x: float = float(_grid.goal.x) + 0.5
	var goal_y: float = float(_grid.goal.y) + 0.5
	var sticky: bool = mods.has(StickerCatalog.Sticker.FLY_PAPER)
	var belts: bool = _grid.has_belts
	var broom: bool = last_few and mods.has(StickerCatalog.Sticker.BROOM)
	pops.explode(self, _events)
	_queue.line_up(self)
	# The same arrays under local names: this loop runs for every bug, and members are slow.
	var living: PackedByteArray = alive
	var at_x: PackedFloat32Array = x
	var at_y: PackedFloat32Array = y
	var last_x: PackedFloat32Array = prev_x
	var last_y: PackedFloat32Array = prev_y
	var steps_done: PackedFloat32Array = moved
	var targets: PackedInt32Array = target_cell
	var pushed: PackedFloat32Array = push_left
	var heads: PackedInt32Array = leader
	var stunned: PackedInt32Array = stun_ticks
	var rests: PackedInt32Array = stun_rest
	var slowed: PackedInt32Array = slow_ticks
	var paces: PackedFloat32Array = pace
	var dashes: PackedInt32Array = dash_ticks
	var habits: PackedByteArray = busy
	var broad: PackedByteArray = wide
	var to_stop: PackedByteArray = ahead
	var left_of: PackedFloat32Array = progress
	var middle_x: PackedFloat32Array = _grid.middle_x
	var middle_y: PackedFloat32Array = _grid.middle_y
	var slow_zone: PackedByteArray = _grid.slow_zone
	# Most rugs have neither a slow stud nor a belt: then nobody asks which cell a bug is in.
	var floors: bool = belts or slow_zone.has(1)
	var flow: PackedInt32Array = _grid.flow
	var way: PackedInt32Array = _grid.dist
	var way_ahead: PackedInt32Array = _grid.ahead_dist
	for slot: int in count:
		if living[slot] == 0:
			continue
		var from_x: float = at_x[slot]
		var from_y: float = at_y[slot]
		last_x[slot] = from_x
		last_y[slot] = from_y
		if pushed[slot] > 0.0:
			TdPush.slide(self, _grid, slot)
			progress[slot] = _grid.way_left(target_cell[slot], x[slot], y[slot], ahead[slot] != 0)
			continue
		if heads[slot] >= 0:
			steps_done[slot] += steps_done[heads[slot]]
			if steps_done[slot] > 0.0:
				_walk(slot, steps_done[slot], goal)
				steps_done[slot] = 0.0
			continue
		steps_done[slot] = 0.0
		if stunned[slot] > 0:
			stunned[slot] -= 1
			continue
		if rests[slot] > 0:
			rests[slot] -= 1
		var speed: float = paces[slot] * speed_mult
		if slowed[slot] > 0:
			slowed[slot] -= 1
			speed *= slow_factor[slot]
		if broom and not EnemyCatalog.is_boss(kind[slot]):
			speed *= StickerCatalog.BROOM_KEEP
		if dashes[slot] != 0:
			speed *= TdHabits.dash(self, slot)
		if habits[slot] != 0:
			TdHabits.turn(self, _events, slot)
		var target: int = targets[slot]
		if target < 0:
			speed *= StickerCatalog.FLY_PAPER_KEEP if sticky and air[slot] != 0 else 1.0
			_fly(slot, speed * DT, goal_x, goal_y)
			continue
		var target_x: float = middle_x[target]
		var target_y: float = middle_y[target]
		var dx: float = target_x - from_x
		var dy: float = target_y - from_y
		if floors:
			var here: int = clampi(floori(from_y), 0, TdGrid.HEIGHT - 1) * TdGrid.WIDTH
			here += clampi(floori(from_x), 0, TdGrid.WIDTH - 1)
			if slow_zone[here] != 0:
				speed *= TdGrid.SLOW_ZONE_FACTOR
			if belts and _grid.belt[here] != 0:
				speed *= _grid.belt_factor(here, dx, dy)
		var stride: float = speed * DT
		if broad[slot] != 0:
			stride = _queue.stride(self, slot, flow[target], stride)
		steps_done[slot] = stride
		var gap: float = sqrt(dx * dx + dy * dy)
		if gap <= stride:
			_walk(slot, stride, next_goal if to_stop[slot] != 0 else goal)
			continue
		# Between two cells, as nearly always: what _walk() does, without the calls.
		at_x[slot] += dx / gap * stride
		at_y[slot] += dy / gap * stride
		var left: int = way_ahead[target] if to_stop[slot] != 0 else way[target]
		left_of[slot] = (
			float(maxi(left, 0)) + absf(target_x - at_x[slot]) + absf(target_y - at_y[slot])
		)


## Returns true when the hit killed the enemy. pierce ignores armor.
func damage(slot: int, amount: float, pierce: bool = false) -> bool:
	if slot < 0 or slot >= count or alive[slot] == 0:
		return false
	var open: bool = mods.has(StickerCatalog.Sticker.CAN_OPENER) or paint.eats_armor(self, slot)
	hit_tick[slot] = tick
	if loads.carry[slot] != 0 and loads.stops(self, _grid, _events, slot):
		return false
	if shell[slot] > 0 and not open:
		shell[slot] -= 1
		if shell[slot] == 0:
			_events.push(TdEvents.Kind.SHELL_BROKE, float(kind[slot]), x[slot], y[slot])
		return false
	var dealt: float = TdHurt.dealt(self, slot, amount, pierce or open)
	stats.count_damage(minf(dealt, hp[slot]))
	hp[slot] -= dealt
	if hp[slot] > 0.0:
		if dash_ticks[slot] == 0:
			TdHabits.hurt(self, _events, slot)
		if stats.source >= 0 and stats.source < chilly.size() and chilly[stats.source] != 0:
			slow(slot, StickerCatalog.GREEN_CRAYON_KEEP, StickerCatalog.GREEN_CRAYON_TICKS)
		return false
	stats.count_pop()
	_die(slot)
	return true


## The frog: gone in one gulp, whatever health is left.
func swallow(slot: int) -> void:
	if not is_alive(slot) or loads.stops(self, _grid, _events, slot):
		return
	hit_tick[slot] = tick
	stats.count_damage(hp[slot])
	stats.count_pop()
	_die(slot)


## factor is the share of speed kept. A stronger slow replaces a weaker one.
func slow(slot: int, factor: float, ticks: int) -> void:
	if slot < 0 or slot >= count or alive[slot] == 0 or EnemyCatalog.SLIPPERY.has(kind[slot]):
		return
	if leader[slot] >= 0:
		slot = leader[slot]
	if slow_ticks[slot] <= 0:
		stats.count_help(stats.source)
	var pace: float = lerpf(1.0, factor, grip)
	if slow_ticks[slot] <= 0 or pace <= slow_factor[slot]:
		slow_factor[slot] = pace
	slow_ticks[slot] = maxi(slow_ticks[slot], ticks)


## Stops the bug for a moment. Bosses shrug most of it off, and nobody can be held twice
## in a row.
func stun(slot: int, seconds: float) -> bool:
	if slot < 0 or slot >= count or alive[slot] == 0 or EnemyCatalog.SLIPPERY.has(kind[slot]):
		return false
	if leader[slot] >= 0:
		slot = leader[slot]
	if stun_ticks[slot] > 0 or stun_rest[slot] > 0:
		return false
	var share: float = grip * (BOSS_STUN_SHARE if EnemyCatalog.is_boss(kind[slot]) else 1.0)
	stun_ticks[slot] = maxi(int(seconds * share / DT), 1)
	stun_rest[slot] = stun_ticks[slot] * STUN_REST
	if kind[slot] == EnemyCatalog.Kind.STAG:
		dash_ticks[slot] = 0
	stats.count_help(stats.source)
	return true


## Sends a bug back the way it came. Bosses are too heavy.
func push_back(slot: int, cells: float, heavy: bool = false) -> bool:
	return TdPush.start(self, _grid, slot, cells, heavy)


## The enemy inside the range that is closest to the toy box, -1 when none.
## prefer: 0 nothing, 1 enemies that are not slowed, 2 flyers, 3 enemies without paint.
## Slots in skip and bugs closer than beyond are passed over.
func first_in_range(
	from_x: float,
	from_y: float,
	reach: float,
	ground: bool,
	flying: bool,
	prefer: int = 0,
	skip: PackedInt32Array = PackedInt32Array(),
	beyond: float = 0.0
) -> int:
	var best: int = -1
	var best_score: float = 1.0e9
	var reach_sq: float = reach * reach
	var beyond_sq: float = beyond * beyond
	var closest: float = 1.0e9
	var living: PackedByteArray = alive
	var at_x: PackedFloat32Array = x
	var at_y: PackedFloat32Array = y
	for slot: int in count:
		if living[slot] == 0:
			continue
		var dx: float = at_x[slot] - from_x
		var dy: float = at_y[slot] - from_y
		var gap_sq: float = dx * dx + dy * dy
		if gap_sq > reach_sq:
			closest = minf(closest, gap_sq)
			continue
		if gap_sq < beyond_sq:
			continue
		var flies: bool = air[slot] != 0
		if (flies and not flying) or (not flies and not ground):
			continue
		var score: float = progress[slot]
		if prefer == 1 and slow_ticks[slot] <= 0:
			score -= 1000.0
		elif prefer == 2 and flies:
			score -= 1000.0
		elif prefer == 3 and paint.until[slot] <= tick:
			score -= 1000.0
		if score < best_score and not skip.has(slot):
			best_score = score
			best = slot
	nearest = sqrt(closest)
	return best


## Damages everything within radius. Returns how many enemies were hit.
func damage_area(
	at_x: float, at_y: float, radius: float, amount: float, ground: bool, flying: bool
) -> int:
	return TdAreas.burst(self, at_x, at_y, radius, amount, ground, flying)


func is_alive(slot: int) -> bool:
	return slot >= 0 and slot < count and alive[slot] != 0


func _take_slot() -> int:
	if not _free.is_empty():
		var reused: int = _free[_free.size() - 1]
		_free.remove_at(_free.size() - 1)
		return reused
	count += 1
	kind.append(0)
	alive.append(0)
	hp.append(0.0)
	max_hp.append(0.0)
	x.append(0.0)
	y.append(0.0)
	prev_x.append(0.0)
	prev_y.append(0.0)
	target_cell.append(-1)
	progress.append(0.0)
	slow_ticks.append(0)
	slow_factor.append(1.0)
	hit_tick.append(0)
	born_tick.append(0)
	brood_ticks.append(0)
	shell.append(0)
	elite.append(0)
	stun_ticks.append(0)
	stun_rest.append(0)
	dash_ticks.append(0)
	push_left.append(0.0)
	hold_off.append(1.0)
	lane.append(0)
	pace.append(1.0)
	wide.append(0)
	busy.append(0)
	air.append(0)
	guard.append(1.0)
	leader.append(-1)
	moved.append(0.0)
	ahead.append(0)
	kicks.append(0)
	paint.grow()
	loads.carry.append(0)
	return count - 1


func _walk(slot: int, distance: float, goal: int) -> void:
	var left: float = distance
	var target: int = target_cell[slot]
	var flow: PackedInt32Array = _grid.ahead_flow if ahead[slot] != 0 else _grid.flow
	for guard: int in 4:
		var target_x: float = float(target % TdGrid.WIDTH) + 0.5
		@warning_ignore("integer_division")
		var target_y: float = float(target / TdGrid.WIDTH) + 0.5
		var dx: float = target_x - x[slot]
		var dy: float = target_y - y[slot]
		var gap: float = sqrt(dx * dx + dy * dy)
		if gap > left:
			x[slot] += dx / gap * left
			y[slot] += dy / gap * left
			break
		x[slot] = target_x
		y[slot] = target_y
		left -= gap
		if target == goal:
			_leak(slot)
			return
		var next: int = flow[target]
		if next < 0:
			break
		if _grid.has_pipe and _grid.pipe[target] == next:
			# Gone in here, out at the other end.
			x[slot] = float(next % TdGrid.WIDTH) + 0.5
			@warning_ignore("integer_division")
			y[slot] = float(next / TdGrid.WIDTH) + 0.5
			prev_x[slot] = x[slot]
			prev_y[slot] = y[slot]
			_events.push(TdEvents.Kind.PIPE, 0.0, x[slot], y[slot])
		target = next
	target_cell[slot] = target
	progress[slot] = _grid.way_left(target_cell[slot], x[slot], y[slot], ahead[slot] != 0)


func _fly(slot: int, distance: float, goal_x: float, goal_y: float) -> void:
	var dx: float = goal_x - x[slot]
	var dy: float = goal_y - y[slot]
	var gap: float = sqrt(dx * dx + dy * dy)
	if gap <= distance:
		x[slot] = goal_x
		y[slot] = goal_y
		_leak(slot)
		return
	x[slot] += dx / gap * distance
	y[slot] += dy / gap * distance
	progress[slot] = gap - distance


func _remove(slot: int) -> void:
	alive[slot] = 0
	alive_count -= 1
	if leader[slot] >= 0 or kind[slot] == EnemyCatalog.Kind.CENTIPEDE:
		TdHabits.tail_broke(self, slot)
	_free.append(slot)


func _leak(slot: int) -> void:
	if guard_left > 0 and not EnemyCatalog.is_boss(kind[slot]):
		guard_left -= 1
		_events.push(TdEvents.Kind.GUARDED, float(kind[slot]), x[slot], y[slot])
		_remove(slot)
		return
	var lives: int = EnemyCatalog.LIVES[kind[slot]]
	pending_lives += lives
	leaked[kind[slot]] += 1
	_events.push(TdEvents.Kind.LEAKED, float(kind[slot]), x[slot], y[slot], float(lives))
	_remove(slot)


func _die(slot: int) -> void:
	var enemy_kind: int = kind[slot]
	var bounty: int = EnemyCatalog.BOUNTY[enemy_kind] * bounty_mult
	if EnemyCatalog.is_boss(enemy_kind):
		bounty = boss_bounty
		boss_kills += 1
	kills += 1
	bounty += pops.popped(self, slot) + loads.drop(self, _events, slot)
	if paint.is_wet(self, slot):
		bounty += paint.pay[slot]
	pending_bounty += bounty
	_events.push(TdEvents.Kind.DIED, float(enemy_kind), x[slot], y[slot], float(bounty))
	var at_x: float = x[slot]
	var at_y: float = y[slot]
	var target: int = target_cell[slot]
	_remove(slot)
	if enemy_kind == EnemyCatalog.Kind.BUNNY:
		for index: int in EnemyCatalog.SPLIT_COUNT:
			var side: float = 0.18 if index % 2 == 0 else -0.18
			spawn(EnemyCatalog.Kind.DUSTLING, at_x + side, at_y + side * 0.5, target)
	elif enemy_kind == EnemyCatalog.Kind.CATERPILLAR:
		# It spreads its wings where it was popped and flies straight to the box.
		spawn(EnemyCatalog.Kind.BUTTERFLY, at_x, at_y, -1)
