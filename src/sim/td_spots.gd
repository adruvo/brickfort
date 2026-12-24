class_name TdSpots
extends RefCounted
## What the place of a toy does for it: studs, the color of the brick, the neighbours and the
## stickers that look at them. TdCombat asks again whenever something changed.


static func refresh(combat: TdCombat, grid: TdGrid, enemies: TdEnemies, tower: TdTower) -> void:
	var mods: RunMods = combat.mods
	tower.damage_mult = ToyCatalog.BOOST_DAMAGE if tower.boosted else 1.0
	if tower.boosted and mods.has(StickerCatalog.Sticker.SHINY_STUD):
		tower.damage_mult = StickerCatalog.SHINY_STUD_DAMAGE
	tower.rate_mult = 1.0
	var wound: float = EndlessTable.power(tower.turns, tower.joined)
	if ToyCatalog.damage(tower.toy, tower.variant()) > 0.0:
		tower.damage_mult *= wound
	else:
		tower.rate_mult = wound
	tower.reach_bonus = mods.extra_reach + mods.dared_reach
	tower.reach_bonus += EndlessTable.JOIN_REACH * float(tower.joined)
	tower.hurry = 0.0
	tower.drum_row = -1
	if mods.has(StickerCatalog.Sticker.RUBBER_BAND):
		tower.reach_bonus += StickerCatalog.RUBBER_BAND_CELLS
	var color: int = grid.brick[TdGrid.index_of(tower.cell)] - 1
	if color == StickerCatalog.RED_BRICK and mods.has(StickerCatalog.Sticker.RED_CRAYON):
		tower.damage_mult *= StickerCatalog.RED_CRAYON_MULT
	if color == StickerCatalog.BLUE_BRICK and mods.has(StickerCatalog.Sticker.BLUE_CRAYON):
		tower.reach_bonus += StickerCatalog.BLUE_CRAYON_CELLS
	if color == StickerCatalog.YELLOW_BRICK and mods.has(StickerCatalog.Sticker.YELLOW_CRAYON):
		tower.rate_mult *= StickerCatalog.YELLOW_CRAYON_RATE
	if color == StickerCatalog.GREEN_BRICK and mods.has(StickerCatalog.Sticker.GREEN_CRAYON):
		enemies.chilly[tower.row] = 1
	if mods.has(StickerCatalog.Sticker.RULER):
		var longer: int = grid.shortest_path() - StickerCatalog.RULER_FROM
		var more: float = float(maxi(longer, 0)) * StickerCatalog.RULER_STEP
		tower.damage_mult *= 1.0 + minf(more, StickerCatalog.RULER_MAX)
	if tower.level >= ToyCatalog.MAX_LEVEL and mods.has(StickerCatalog.Sticker.PARTY_HAT):
		tower.rate_mult *= StickerCatalog.PARTY_HAT_RATE
	if mods.has(StickerCatalog.Sticker.NIGHT_LIGHT):
		if Vector2(tower.cell).distance_to(Vector2(grid.goal)) <= StickerCatalog.NIGHT_LIGHT_CELLS:
			tower.rate_mult *= StickerCatalog.NIGHT_LIGHT_RATE
	var neighbours: int = 0
	var twin: bool = false
	for way: Vector2i in TdGrid.NEIGHBOURS:
		var cell: Vector2i = tower.cell + way
		if TdGrid.in_bounds(cell) and combat.tower_at(cell) != null:
			neighbours += 1
			twin = twin or combat.tower_at(cell).toy == tower.toy
	if twin and mods.has(StickerCatalog.Sticker.TWINS):
		tower.rate_mult *= StickerCatalog.TWINS_RATE
	if neighbours >= StickerCatalog.DOMINO_NEIGHBOURS and mods.has(StickerCatalog.Sticker.DOMINO):
		tower.damage_mult *= StickerCatalog.DOMINO_MULT
	if neighbours == 0 and mods.has(StickerCatalog.Sticker.LONE_KNIGHT):
		tower.damage_mult *= StickerCatalog.LONE_KNIGHT_MULT
	_late_stickers(combat, grid, tower)


## The stickers of sheet E.
static func _late_stickers(combat: TdCombat, grid: TdGrid, tower: TdTower) -> void:
	var mods: RunMods = combat.mods
	tower.damage_mult *= 1.0 + mods.courage + mods.steady
	var edge: Vector2i = Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1) - tower.cell
	if mini(mini(tower.cell.x, tower.cell.y), mini(edge.x, edge.y)) == 0:
		if mods.has(StickerCatalog.Sticker.SKIRTING):
			tower.damage_mult *= StickerCatalog.SKIRTING_MULT
	if mods.has(StickerCatalog.Sticker.RAINBOW):
		if _colors_around(grid, tower.cell) >= StickerCatalog.RAINBOW_COLORS:
			tower.damage_mult *= StickerCatalog.RAINBOW_MULT
	if mods.has(StickerCatalog.Sticker.ALBUM):
		var kinds: Dictionary[int, bool] = {}
		for other: TdTower in combat.towers:
			kinds[other.toy] = true
		tower.rate_mult *= 1.0 + StickerCatalog.ALBUM_STEP * float(kinds.size())
	if tower == combat.towers[0] and mods.has(StickerCatalog.Sticker.FAVOURITE):
		tower.rate_mult *= StickerCatalog.FAVOURITE_RATE


## Different colors of the bricks under and around a toy.
static func _colors_around(grid: TdGrid, cell: Vector2i) -> int:
	var colors: Dictionary[int, bool] = {}
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var near: Vector2i = cell + Vector2i(dx, dy)
			if grid.is_brick(near):
				colors[grid.brick[TdGrid.index_of(near)]] = true
	return colors.size()
