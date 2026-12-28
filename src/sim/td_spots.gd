class_name TdSpots
extends RefCounted
## What the place of a toy does for it: studs, the color of the brick, the neighbours and the rules
## that ask for one of them (Rule.When). TdCombat asks again whenever something changed.

## Brick color a rule asks for, an index into GameColors.BRICKS.
const COLORS: Dictionary[int, int] = {
	Rule.When.ON_RED: 0,
	Rule.When.ON_YELLOW: 1,
	Rule.When.ON_BLUE: 2,
	Rule.When.ON_GREEN: 3,
}


static func refresh(combat: TdCombat, grid: TdGrid, enemies: TdEnemies, tower: TdTower) -> void:
	var rules: RunRules = combat.rules
	tower.wet = TdMoves.is_wet(grid, tower.cell) and not TideCatalog.SWIMMERS.has(tower.toy)
	tower.off = combat.moonlight and TdWhims.drowses(grid, tower.cell)
	if rules.on(Rule.Kind.QUARREL):
		tower.off = tower.off or TdWhims.quarrels(combat, tower.cell)
	tower.damage_mult = rules.of(Rule.Kind.DAMAGE)
	if tower.boosted:
		tower.damage_mult *= ToyCatalog.BOOST_DAMAGE
	tower.rate_mult = rules.of(Rule.Kind.RATE)
	var wound: float = EndlessTable.power(tower.turns, tower.joined)
	if ToyCatalog.damage(tower.toy, tower.variant()) > 0.0:
		tower.damage_mult *= wound
	else:
		tower.rate_mult *= wound
	tower.reach_bonus = rules.of(Rule.Kind.REACH)
	tower.reach_bonus += EndlessTable.JOIN_REACH * float(tower.joined)
	tower.hurry = 0.0
	tower.drum_row = -1
	for rule: Array in rules.spots:
		var when: int = rule[2]
		var many: int = times(combat, grid, tower, when)
		if many == 0:
			continue
		var value: float = rule[1]
		match rule[0]:
			Rule.Kind.DAMAGE:
				tower.damage_mult *= 1.0 + (value - 1.0) * float(many)
			Rule.Kind.RATE:
				tower.rate_mult *= 1.0 + (value - 1.0) * float(many)
			Rule.Kind.REACH:
				tower.reach_bonus += value * float(many)
			Rule.Kind.CHILL:
				enemies.chilly[tower.row] = 1


## How often this toy has what the rule asks for: 0 or 1, or a count.
static func times(combat: TdCombat, grid: TdGrid, tower: TdTower, when: int) -> int:
	var most: int = RunRules.MOST.get(when, 0)
	match when:
		Rule.When.PER_LONG_STEP:
			return clampi(grid.shortest_path() - StickerCatalog.RULER_FROM, 0, most)
		Rule.When.PER_LOST_LIFE:
			return clampi(combat.rules.lost_lives, 0, most)
		Rule.When.PER_KIND:
			var kinds: Dictionary[int, bool] = {}
			for other: TdTower in combat.towers:
				kinds[other.toy] = true
			return kinds.size()
	return int(_has(combat, grid, tower, when))


static func _has(combat: TdCombat, grid: TdGrid, tower: TdTower, when: int) -> bool:
	if COLORS.has(when):
		return grid.brick[TdGrid.index_of(tower.cell)] - 1 == COLORS[when]
	match when:
		Rule.When.ON_BRASS:
			return tower.boosted
		Rule.When.FULLY_WOUND:
			return tower.level >= ToyCatalog.MAX_LEVEL
		Rule.When.NEAR_THE_BOX:
			var far: float = Vector2(tower.cell).distance_to(Vector2(grid.goal))
			return far <= StickerCatalog.NIGHT_LIGHT_CELLS
		Rule.When.AT_THE_EDGE:
			var edge: Vector2i = Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1) - tower.cell
			return mini(mini(tower.cell.x, tower.cell.y), mini(edge.x, edge.y)) == 0
		Rule.When.AMONG_COLORS:
			return _colors_around(grid, tower.cell) >= StickerCatalog.RAINBOW_COLORS
		Rule.When.THE_OLDEST:
			return tower == combat.towers[0]
	return _has_neighbours(combat, tower, when)


static func _has_neighbours(combat: TdCombat, tower: TdTower, when: int) -> bool:
	var beside: int = 0
	var twin: bool = false
	for way: Vector2i in TdGrid.NEIGHBOURS:
		var cell: Vector2i = tower.cell + way
		if TdGrid.in_bounds(cell) and combat.tower_at(cell) != null:
			beside += 1
			twin = twin or combat.tower_at(cell).toy == tower.toy
	match when:
		Rule.When.BESIDE_ITS_TWIN:
			return twin
		Rule.When.BESIDE_TWO:
			return beside >= StickerCatalog.DOMINO_NEIGHBOURS
		Rule.When.ALONE:
			return beside == 0
	return when == Rule.When.ALWAYS


## Different colors of the bricks under and around a toy.
static func _colors_around(grid: TdGrid, cell: Vector2i) -> int:
	var colors: Dictionary[int, bool] = {}
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var near: Vector2i = cell + Vector2i(dx, dy)
			if grid.is_brick(near):
				colors[grid.brick[TdGrid.index_of(near)]] = true
	return colors.size()
