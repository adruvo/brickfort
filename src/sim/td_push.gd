class_name TdPush
extends RefCounted
## Bugs that slide back the way they came after a punch, a ram or a fling.

const DT: float = 1.0 / 30.0
const SPEED: float = 9.0


## Sends a bug back. Bosses are too heavy for everything but the surprise box (heavy),
## silverfish too slippery, and the parts of a centipede hold on to each other.
static func start(
	enemies: TdEnemies, grid: TdGrid, slot: int, cells: float, heavy: bool = false
) -> bool:
	if not enemies.is_alive(slot) or enemies.push_left[slot] > 0.0 or enemies.leader[slot] >= 0:
		return false
	var kind: int = enemies.kind[slot]
	if EnemyCatalog.SLIPPERY.has(kind) or kind == EnemyCatalog.Kind.CENTIPEDE:
		return false
	if EnemyCatalog.is_boss(kind) and not heavy:
		return false
	enemies.push_left[slot] = cells * enemies.grip
	if heavy:
		# Bugs brace themselves, or one box would hold a slow one for good.
		enemies.push_left[slot] *= enemies.hold_off[slot]
		enemies.hold_off[slot] *= ToyCatalog.BRACED
	var target: int = enemies.target_cell[slot]
	if target >= 0:
		enemies.target_cell[slot] = grid.cell_behind(
			target, enemies.x[slot], enemies.y[slot], enemies.ahead[slot] != 0
		)
	enemies.stats.count_help(enemies.stats.source)
	return true


## One tick of the slide, cell by cell along the way the bug came.
static func slide(enemies: TdEnemies, grid: TdGrid, slot: int) -> void:
	var move: float = minf(SPEED * DT, enemies.push_left[slot])
	enemies.push_left[slot] -= move
	var target: int = enemies.target_cell[slot]
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	if target < 0:
		var goal: Vector2 = Vector2(grid.goal) + Vector2(0.5, 0.5)
		var away: Vector2 = (Vector2(x, y) - goal).normalized()
		enemies.x[slot] = clampf(x + away.x * move, -0.5, float(TdGrid.WIDTH) + 0.5)
		enemies.y[slot] = clampf(y + away.y * move, -0.5, float(TdGrid.HEIGHT) + 0.5)
		return
	while move > 0.0:
		var to_x: float = float(target % TdGrid.WIDTH) + 0.5
		@warning_ignore("integer_division")
		var to_y: float = float(target / TdGrid.WIDTH) + 0.5
		var gap: float = absf(to_x - x) + absf(to_y - y)
		if gap > move:
			x = move_toward(x, to_x, move)
			if x == to_x:
				y = move_toward(y, to_y, move)
			break
		x = to_x
		y = to_y
		move -= gap
		var back: int = grid.cell_behind(target, x, y, enemies.ahead[slot] != 0)
		if back == target or grid.pipe[target] == back:
			# The hole it came from, or the mouth of the pipe: no farther.
			enemies.push_left[slot] = 0.0
			break
		target = back
	enemies.x[slot] = x
	enemies.y[slot] = y
	enemies.target_cell[slot] = target
