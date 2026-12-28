class_name TdWalk
extends RefCounted
## The steps of a bug from cell to cell, and the straight way of a flyer. TdEnemies.step() does the
## steps in between by itself, because they are nearly all of them.


## Along the way to the toy box, or first to where this one is going (TdEnemies.ahead).
static func walk(
	enemies: TdEnemies, grid: TdGrid, events: TdEvents, slot: int, distance: float
) -> void:
	var left: float = distance
	var target: int = enemies.target_cell[slot]
	# The same arrays, not copies: fetching them once is a good part of the price of a step.
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var on: bool = enemies.ahead[slot] != 0
	var plate: int = grid.plate
	var goal: int = TdGrid.index_of(grid.next_stop() if on else grid.goal)
	var flow: PackedInt32Array = grid.ahead_flow if on else grid.flow
	for guard: int in 4:
		var to_x: float = float(target % TdGrid.WIDTH) + 0.5
		@warning_ignore("integer_division")
		var to_y: float = float(target / TdGrid.WIDTH) + 0.5
		var dx: float = to_x - at_x[slot]
		var dy: float = to_y - at_y[slot]
		var gap: float = sqrt(dx * dx + dy * dy)
		if gap > left:
			at_x[slot] += dx / gap * left
			at_y[slot] += dy / gap * left
			break
		at_x[slot] = to_x
		at_y[slot] = to_y
		left -= gap
		if on and target == plate:
			# It has its crumb: from here on to the box, like everybody.
			TdWhims.feed(enemies, slot)
			on = false
			goal = TdGrid.index_of(grid.goal)
			flow = grid.flow
			events.push(TdEvents.Kind.CRUMB, float(enemies.kind[slot]), to_x, to_y)
		if target == goal:
			enemies.leak(slot)
			return
		var next: int = flow[target]
		if next < 0:
			break
		if grid.has_pipe and grid.pipe[target] == next:
			# Gone in here, out at the other end.
			at_x[slot] = float(next % TdGrid.WIDTH) + 0.5
			@warning_ignore("integer_division")
			at_y[slot] = float(next / TdGrid.WIDTH) + 0.5
			enemies.prev_x[slot] = at_x[slot]
			enemies.prev_y[slot] = at_y[slot]
			events.push(TdEvents.Kind.PIPE, 0.0, at_x[slot], at_y[slot])
		target = next
	enemies.target_cell[slot] = target
	enemies.progress[slot] = grid.way_left(target, at_x[slot], at_y[slot], on)


static func fly(enemies: TdEnemies, slot: int, distance: float, to_x: float, to_y: float) -> void:
	var dx: float = to_x - enemies.x[slot]
	var dy: float = to_y - enemies.y[slot]
	var gap: float = sqrt(dx * dx + dy * dy)
	if gap <= distance:
		enemies.x[slot] = to_x
		enemies.y[slot] = to_y
		enemies.leak(slot)
		return
	enemies.x[slot] += dx / gap * distance
	enemies.y[slot] += dy / gap * distance
	enemies.progress[slot] = gap - distance
