class_name TdBot
extends RefCounted
## Plays a run without a person: for the balance test, the bench and the menu backdrop.
## Four ways to play, so the balance does not follow the habits of one of them:
## MAZER   the longest maze it finds, many different toys, upgrades what sees most.
## FOCUS   winds the path around the middle and puts a few fully upgraded toys there,
##         chosen against the bugs of the next waves.
## NOVICE  a new player: follows the first tips (two tin soldiers), then looks at a handful
##         of spots and buys what it can afford.
## CARELESS drops bricks anywhere and only ever buys tin soldiers.

enum Style { CARELESS, MAZER, FOCUS, NOVICE }

## Looked at spots per offered brick: a smaller offer means a smaller choice.
const CANDIDATES: PackedInt32Array = [4, 30, 30, 6]
const FOCUS_RADIUS: float = 3.2
## Toys the focused bot buys before the first upgrade, and unfinished ones it puts up with.
const FOCUS_BASE: int = 4
const FOCUS_OPEN: int = 4
const NOVICE_UPGRADE_CHANCE: float = 0.4
## The tips of the first run ask for this many tin soldiers.
const NOVICE_TIP_TOYS: int = 2
## What the ways to the later places of the toy box count against the way to it now.
const LATER_SHARE: float = 0.5
## What a point of a flyer lane in front of the toy box counts for a top.
const BOX_GUARD: int = 4
## A person looks for a bug and clicks about twice in a second, on bugs this close to the box.
const FLICK_EVERY: int = 15
const FLICK_CLOSE: float = 5.0
const FLICK_SPARE: float = 9.0
const FLICK_FIRST: Array[int] = [EnemyCatalog.Kind.MOTH]
const NO_CELLS: Array[Vector2i] = []
const HELPERS: Array[int] = [ToyCatalog.Toy.DRUM, ToyCatalog.Toy.PAINT]
const BUILD_ORDER: Array[int] = [
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.DRUM,
	ToyCatalog.Toy.FROG,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.PAINT,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.CLAY,
]
const STICKER_ORDER: Array[int] = [
	StickerCatalog.Sticker.WIND_UP_KEY,
	StickerCatalog.Sticker.DOMINO,
	StickerCatalog.Sticker.GLITTER,
	StickerCatalog.Sticker.RUBBER_BAND,
	StickerCatalog.Sticker.SHARP_PENCIL,
	StickerCatalog.Sticker.CAN_OPENER,
	StickerCatalog.Sticker.FIRECRACKER,
	StickerCatalog.Sticker.GOLD_STAR,
	StickerCatalog.Sticker.WET_PAINT,
	StickerCatalog.Sticker.PRICE_TAG,
	StickerCatalog.Sticker.RED_CRAYON,
	StickerCatalog.Sticker.TREASURE_MAP,
	StickerCatalog.Sticker.JAM_JAR,
	StickerCatalog.Sticker.RULER,
	StickerCatalog.Sticker.COUPON,
	StickerCatalog.Sticker.SNOWBALL,
	StickerCatalog.Sticker.HOURGLASS,
	StickerCatalog.Sticker.PARTY_HAT,
	StickerCatalog.Sticker.ALBUM,
	StickerCatalog.Sticker.SORE_FEET,
]
## The focused bot looks at money and at rules that help a tight group of toys.
const FOCUS_STICKERS: Array[int] = [
	StickerCatalog.Sticker.GOLD_STAR,
	StickerCatalog.Sticker.PIGGY_BANK,
	StickerCatalog.Sticker.WET_PAINT,
	StickerCatalog.Sticker.DOMINO,
	StickerCatalog.Sticker.STICKY_TAPE,
	StickerCatalog.Sticker.CAN_OPENER,
	StickerCatalog.Sticker.BIG_MARBLES,
	StickerCatalog.Sticker.GUARD_DOG,
	StickerCatalog.Sticker.RUBBER_BAND,
	StickerCatalog.Sticker.GLITTER,
	StickerCatalog.Sticker.WIND_UP_KEY,
	StickerCatalog.Sticker.PARTY_HAT,
	StickerCatalog.Sticker.COUPON,
	StickerCatalog.Sticker.TWINS,
	StickerCatalog.Sticker.SNOWBALL,
]

var style: Style = Style.MAZER
## Uses the flicks of the player, on the bug closest to the toy box. Off by default: the balance
## has to hold for somebody who never touches a bug.
var flicks: bool = false
var bought: int = 0
## What it does with bricks that lie, and with the woodworm.
var maze: TdBotMaze = TdBotMaze.new()
## Picks between the two cards on the table and counts what came of it.
var cards: TdBotCards
## The six toys it takes along, and where it puts two that belong together.
var kit: TdBotKit = TdBotKit.new()
## For the balance report: a toy this bot buys every second time (-1 for none; drum and paint
## pot every fourth time, they only help the others), and
## stickers picked at random, so every toy and sticker is measured, not only the favourites.
var favorite: int = -1
var random_stickers: bool = false
## Stickers it took, in order.
var taken: Array[int] = []
## Stickers it was offered and did not take. With random picks, taken against passed is a
## fair test of a sticker: both groups of runs reached the same wave.
var passed: Array[int] = []
## Lives left after each fought wave, for the balance report.
var lives_after_wave: PackedInt32Array = PackedInt32Array()

var rng: SimRng


func _init(seed_value: int = 1, play_style: Style = Style.MAZER) -> void:
	rng = SimRng.new(seed_value)
	style = play_style
	cards = TdBotCards.new(seed_value)
	if style == Style.NOVICE or style == Style.CARELESS:
		maze.hand = TdBotMaze.Hand.NEVER
		maze.answers = false


## A bot that will do the same from here on, for a look at what would be.
func twin() -> TdBot:
	var other: TdBot = TdBot.new(1, style)
	other.rng.set_state(rng.get_state())
	other.flicks = flicks
	other.bought = bought
	other.favorite = favorite
	other.maze.hand = maze.hand
	other.maze.answers = maze.answers
	other.kit = kit
	return other


## Plays until the run ends or the tick budget is used. Returns true when it ended.
func run(sim: TdSim, max_ticks: int = 200000) -> bool:
	while not sim.is_over() and sim.ticks < max_ticks:
		if sim.phase == TdSim.Phase.BUILD:
			play_build(sim)
			sim.start_wave()
		else:
			if flicks:
				play_wave(sim)
			sim.step()
			sim.events.clear()
			if sim.phase != TdSim.Phase.WAVE:
				lives_after_wave.append(sim.lives)
	return sim.is_over()


## Flicks the first bug once it comes close, with a spare one earlier.
func play_wave(sim: TdSim) -> void:
	if sim.ticks % FLICK_EVERY != 0 or not sim.flicks.can_use(sim):
		return
	var enemies: TdEnemies = sim.enemies
	var first: int = -1
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or enemies.push_left[slot] > 0.0:
			continue
		if FLICK_FIRST.has(enemies.kind[slot]) and enemies.pace[slot] == 0.0:
			# A moth on a toy: nothing else can wake it.
			sim.flicks.use(sim, slot)
			return
		if first < 0 or enemies.progress[slot] < enemies.progress[first]:
			first = slot
	var near: float = FLICK_SPARE if sim.flicks.charges == TdFlick.MOST else FLICK_CLOSE
	if first >= 0 and enemies.progress[first] < near:
		sim.flicks.use(sim, first)


## Everything a player does between two waves.
func play_build(sim: TdSim) -> void:
	kit.pack(self, sim, rng)
	while sim.needs_sticker():
		var pick: int = _pick_sticker(sim)
		var offer: Array[int] = sim.sticker_offer.duplicate()
		var sticker: int = offer[pick] if pick < offer.size() else -1
		if sim.choose_sticker(pick):
			taken.append(sticker)
			for other: int in offer:
				if other != sticker:
					passed.append(other)
	cards.pick(self, sim)
	while sim.can_place_bricks():
		if not _place_brick(sim):
			sim.skip_brick()
	maze.lift(self, sim)
	_unpack(sim)
	if style == Style.MAZER or style == Style.FOCUS:
		TdBotLate.join_toys(self, sim)
	match style:
		Style.CARELESS:
			_spend_carelessly(sim)
		Style.MAZER:
			_spend_on_many(sim)
		Style.FOCUS:
			_spend_on_few(sim)
		Style.NOVICE:
			_spend_like_a_novice(sim)


func _pick_sticker(sim: TdSim) -> int:
	if style == Style.NOVICE or random_stickers:
		return rng.pick_index(sim.sticker_offer.size())
	if style == Style.CARELESS:
		return 0
	for wanted: int in FOCUS_STICKERS if style == Style.FOCUS else STICKER_ORDER:
		var at: int = sim.sticker_offer.find(wanted)
		if at >= 0:
			return at
	return 0


func _place_brick(sim: TdSim) -> bool:
	var careless: bool = style == Style.CARELESS
	var best_score: float = -INF
	var best: Vector4i = Vector4i.ZERO
	maze.look_ahead(sim)
	var before: float = maze_score(sim, NO_CELLS)
	for attempt: int in CANDIDATES[style] * sim.brick_offer.size():
		var offer: int = attempt % sim.brick_offer.size()
		var rotation: int = rng.range_int(0, 3)
		var origin: Vector2i = Vector2i(
			rng.range_int(0, TdGrid.WIDTH - 1), rng.range_int(0, TdGrid.HEIGHT - 1)
		)
		if careless:
			offer = rng.pick_index(sim.brick_offer.size())
		else:
			origin = _origin_on_path(sim, offer, rotation)
		var cells: Array[Vector2i] = sim.brick_offer[offer].cells_at(rotation, origin)
		if sim.grid.check(cells) != TdGrid.Check.OK:
			continue
		var score: float = 0.0
		if not careless:
			score = maze_score(sim, cells)
		if score > best_score:
			best_score = score
			best = Vector4i(offer, rotation, origin.x, origin.y)
		if careless:
			break
	if is_inf(best_score) or (not careless and best_score < before):
		return false
	return sim.place_brick(best.x, best.y, Vector2i(best.z, best.w))


## How good a maze is in the eyes of this bot. Where the toy box moves, the ways to its later
## places count half, and so does the way after the room itself has moved. cells: a brick laid
## there, without: a brick that is lifted off for it.
func maze_score(sim: TdSim, cells: Array[Vector2i], without: int = 0) -> float:
	var fields: Array[PackedInt32Array] = sim.grid.fields_with(cells, without)
	var score: float = field_score(sim.grid, fields[0])
	score -= TdBotDeed.cost(sim, cells, without, fields[0])
	if style != Style.NOVICE:
		score += LATER_SHARE * maze.score_ahead(self, cells, without)
	if style == Style.NOVICE or fields.size() == 1:
		return score
	for index: int in range(1, fields.size()):
		score += LATER_SHARE * field_score(sim.grid, fields[index])
	return score


func field_score(grid: TdGrid, field: PackedInt32Array) -> float:
	var walk: float = float(grid.shortest_walk(field))
	if style == Style.NOVICE:
		return walk
	if style != Style.FOCUS:
		return walk + float(grid.walk_cost(0, field)) * 0.25
	var near: int = 0
	var middle: Vector2 = Vector2(TdGrid.WIDTH, TdGrid.HEIGHT) * 0.5
	for entry: int in TdGrid.ENTRY_COUNT:
		for index: int in grid.path_cells(entry, field):
			var at: Vector2 = Vector2(TdGrid.cell_of(index)) + Vector2(0.5, 0.5)
			near += 1 if at.distance_to(middle) <= FOCUS_RADIUS else 0
	return walk + float(near) * 0.5


## An origin that puts one cell of the piece on the current path: only those placements
## can make the path longer.
func _origin_on_path(sim: TdSim, offer: int, rotation: int) -> Vector2i:
	var path: PackedInt32Array = sim.grid.path_cells(rng.range_int(0, 1))
	if path.size() < 3:
		return Vector2i.ZERO
	var on_path: Vector2i = TdGrid.cell_of(path[rng.range_int(1, path.size() - 2)])
	var shape: Array[Vector2i] = BrickCatalog.cells(sim.brick_offer[offer].shape, rotation)
	return on_path - shape[rng.pick_index(shape.size())]


## The toys a long night brought along cost nothing and come first.
func _unpack(sim: TdSim) -> void:
	for tower: TdTower in sim.suitcase.toys.duplicate():
		buy(sim, path_points(sim), tower.toy)


func _spend_on_many(sim: TdSim) -> void:
	var path: Array[Vector2] = path_points(sim)
	for guard: int in 40:
		var wanted: int = 4 + sim.wave
		var toy: int = _next_toy(sim)
		var soldier: int = ToyCatalog.Toy.SOLDIER
		if toy >= 0 and sim.coins < sim.toy_price(toy) and sim.combat.towers.size() < 4:
			toy = soldier
		toy = TdBotDeed.toy_for(sim, toy)
		var did: bool = false
		if sim.combat.towers.size() < wanted and toy >= 0 and sim.coins >= sim.toy_price(toy):
			did = buy(sim, path, toy)
		if not did:
			did = _upgrade_best(sim, path)
		if not did and TdDeed.of(sim) == DeedCatalog.Deed.HALF_WOUND:
			# Coins that may not go into a second upgrade buy one more toy.
			did = buy(sim, path, toy)
		if not did:
			break


## A base of cheap toys, then every toy is finished before the next one is bought.
func _spend_on_few(sim: TdSim) -> void:
	var path: Array[Vector2] = path_points(sim)
	for guard: int in 40:
		var count: int = sim.combat.towers.size()
		var did: bool = false
		@warning_ignore("integer_division")
		var base: int = FOCUS_BASE + sim.wave / 2
		if count >= base:
			did = _upgrade_best(sim, path)
		if not did and (count < base or _unfinished(sim) < FOCUS_OPEN):
			did = buy(sim, path, _answer_to(sim))
		if not did:
			break


func _spend_like_a_novice(sim: TdSim) -> void:
	var path: Array[Vector2] = path_points(sim)
	for guard: int in 30:
		var did: bool = false
		if sim.combat.towers.size() > 2 and rng.chance(NOVICE_UPGRADE_CHANCE):
			var tower: TdTower = sim.combat.towers[rng.pick_index(sim.combat.towers.size())]
			did = sim.upgrade_toy(tower.cell, rng.range_int(1, 2))
		if not did:
			var choice: Array[int] = []
			for toy: int in ToyCatalog.COUNT:
				if sim.setup.allows_toy(toy) and sim.coins >= sim.toy_price(toy):
					choice.append(toy)
			if choice.is_empty():
				break
			var wanted: int = choice[rng.pick_index(choice.size())]
			if sim.combat.towers.size() < NOVICE_TIP_TOYS:
				wanted = choice[0]
			var spots: Array[Vector2i] = []
			for cell: Vector2i in _free_bricks(sim):
				if coverage(cell, path, ToyCatalog.reach(wanted, 0)) >= 3:
					spots.append(cell)
			if spots.is_empty():
				break
			sim.buy_toy(wanted, spots[rng.pick_index(spots.size())])


func _spend_carelessly(sim: TdSim) -> void:
	var price: int = sim.toy_price(ToyCatalog.Toy.SOLDIER)
	for guard: int in 4:
		if sim.coins < price:
			return
		var path: Array[Vector2] = path_points(sim)
		var bricks: Array[Vector2i] = []
		for cell: Vector2i in _free_bricks(sim):
			if coverage(cell, path, 2.0) > 0:
				bricks.append(cell)
		if bricks.is_empty():
			return
		sim.buy_toy(ToyCatalog.Toy.SOLDIER, bricks[rng.pick_index(bricks.size())])


func buy(sim: TdSim, path: Array[Vector2], toy: int) -> bool:
	if toy < 0 or sim.coins < sim.toy_price(toy):
		return false
	var cell: Vector2i = _best_free_brick(sim, path, toy)
	if cell.x < 0 or not sim.buy_toy(toy, cell):
		return false
	bought += 1
	return true


func _next_toy(sim: TdSim) -> int:
	var beat: int = 4 if favorite in HELPERS else 2
	if favorite >= 0 and bought % beat == 1 and sim.setup.allows_toy(favorite):
		return favorite
	var packed: int = kit.next_toy(sim, bought)
	if packed >= 0:
		return packed
	for offset: int in BUILD_ORDER.size():
		var toy: int = BUILD_ORDER[(bought + offset) % BUILD_ORDER.size()]
		if sim.setup.allows_toy(toy):
			return toy
	return -1


## The toy that fits the bugs of this and the next wave best and is not there yet often.
func _answer_to(sim: TdSim) -> int:
	var flying: float = 0.0
	var big: float = 0.0
	var small: float = 0.0
	var armored: float = 0.0
	for wave: int in [sim.wave, sim.wave + 1]:
		for entry: Vector2i in sim.plan.summary(wave):
			var weight: float = EnemyCatalog.HP[entry.x] * float(entry.y)
			if EnemyCatalog.ARMOR[entry.x] > 0.0 and not EnemyCatalog.FLYING[entry.x]:
				armored += weight
			if EnemyCatalog.FLYING[entry.x]:
				flying += maxf(weight, 30.0 * float(entry.y)) * 1.5
			elif EnemyCatalog.HP[entry.x] >= 60.0:
				big += weight
			else:
				small += weight
	var total: float = maxf(flying + big + small, 1.0)
	var wish: Dictionary[int, float] = {
		ToyCatalog.Toy.SOLDIER: 0.9 + flying / total,
		ToyCatalog.Toy.WATER: 0.75,
		ToyCatalog.Toy.PLANE: 0.3 + 1.8 * flying / total,
		ToyCatalog.Toy.MARBLE: 0.5 + small / total,
		ToyCatalog.Toy.ROBOT: 0.5 + 0.7 * big / total,
		ToyCatalog.Toy.TOP:
		0.4 + 0.5 * small / total + 1.2 * armored / total + 0.3 * flying / total,
		ToyCatalog.Toy.JACK: 0.7,
		ToyCatalog.Toy.CLAY: 0.5 + 0.5 * small / total,
		ToyCatalog.Toy.LENS: 0.4 + 0.9 * big / total,
		ToyCatalog.Toy.TRAIN: 0.6 + 0.4 * big / total,
		ToyCatalog.Toy.PAINT: 0.08 * float(mini(sim.combat.towers.size(), 9)),
		ToyCatalog.Toy.DOLL: 0.85 - 0.04 * float(sim.wave) + 0.3 * small / total,
		ToyCatalog.Toy.FROG: 0.35 + 0.6 * big / total + 0.8 * flying / total,
		ToyCatalog.Toy.DRUM: 0.1 * float(mini(sim.combat.towers.size(), 8)) - 0.1,
	}
	if favorite >= 0 and wish.has(favorite):
		wish[favorite] += 0.4 if favorite in HELPERS else 1.0
	for tower: TdTower in sim.combat.towers:
		wish[tower.toy] *= 0.72
	# With few toys on the rug the best one it can pay now beats a dream.
	var hurry: bool = sim.combat.towers.size() < FOCUS_BASE + 2
	var best: int = -1
	var best_wish: float = 0.0
	for toy: int in wish:
		if not sim.setup.allows_toy(toy) or (hurry and sim.coins < sim.toy_price(toy)):
			continue
		if wish[toy] > best_wish:
			best_wish = wish[toy]
			best = toy
	return best


func _unfinished(sim: TdSim) -> int:
	var left: int = 0
	for tower: TdTower in sim.combat.towers:
		left += 1 if tower.level < ToyCatalog.MAX_LEVEL else 0
	return left


func path_points(sim: TdSim) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for entry: int in TdGrid.ENTRY_COUNT:
		# A hole counts when somebody comes out of it in this wave or the next two.
		if sim.wave <= 3 and not sim.plan.uses_entry(sim.wave + 2, entry):
			continue
		var way: PackedInt32Array = sim.grid.path_cells(entry)
		# A tight group on the way nobody takes yet loses the run in its first wave.
		if style == Style.FOCUS and sim.wave <= 3 and sim.plan.uses_entry(sim.wave, entry):
			way += way
		for index: int in way:
			points.append(Vector2(TdGrid.cell_of(index)) + Vector2(0.5, 0.5))
		# Wasps fly straight from the entry to the toy box: watch that lane too.
		var from: Vector2 = Vector2(sim.grid.entries[entry]) + Vector2(0.5, 0.5)
		var to: Vector2 = Vector2(sim.grid.goal) + Vector2(0.5, 0.5)
		for step: int in range(2, 10, 2):
			points.append(from.lerp(to, float(step) / 10.0))
	maze.watch_worms(sim, points)
	return points


func _free_bricks(sim: TdSim) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if sim.grid.brick[index] != 0 and sim.combat.tower_at(cell) == null:
			cells.append(cell)
	return cells


func coverage(cell: Vector2i, path: Array[Vector2], reach: float) -> int:
	var center: Vector2 = Vector2(cell) + Vector2(0.5, 0.5)
	var seen: int = 0
	for point: Vector2 in path:
		if point.distance_squared_to(center) <= reach * reach:
			seen += 1
	return seen


func _best_free_brick(sim: TdSim, path: Array[Vector2], toy: int) -> Vector2i:
	var reach: float = ToyCatalog.reach(toy, 0)
	var support: bool = ToyCatalog.is_support(toy)
	var best: Vector2i = Vector2i(-1, -1)
	var best_seen: int = 2
	# The whirl of a top is short: where the lanes of flyers meet in front of the toy box it
	# catches every one of them.
	var box_lanes: Array[Vector2] = _box_lanes(sim)
	var guards_box: bool = toy == ToyCatalog.Toy.TOP and not box_lanes.is_empty()
	var dark: PackedByteArray = sim.combat.dark
	for cell: Vector2i in _free_bricks(sim):
		var here: float = reach
		if not dark.is_empty() and dark[TdGrid.index_of(cell)] != 0:
			here = minf(reach, TdCombat.DARK_REACH)
		var seen: int = coverage(cell, path, here) * 2
		if sim.grid.stud[TdGrid.index_of(cell)] == BrickCatalog.Stud.BOOST:
			seen += 5
		if support:
			seen = _toys_nearby(sim, cell, reach) * 6
		elif guards_box:
			seen += coverage(cell, box_lanes, reach) * BOX_GUARD
		elif style == Style.FOCUS:
			seen += mini(_toys_nearby(sim, cell, 1.1), 2) * 2
		if style == Style.MAZER or style == Style.FOCUS:
			seen += kit.bonus(sim, cell, toy)
		if seen > best_seen:
			best_seen = seen
			best = cell
	return best


## The last part of the straight lanes from the entries to the toy box, when flyers come in
## this wave or the next two. Empty otherwise.
func _box_lanes(sim: TdSim) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var flyers: bool = false
	for wave: int in [sim.wave, sim.wave + 1, sim.wave + 2]:
		for entry: Vector2i in sim.plan.summary(wave):
			flyers = flyers or EnemyCatalog.FLYING[entry.x]
	if not flyers:
		return points
	var to: Vector2 = Vector2(sim.grid.goal) + Vector2(0.5, 0.5)
	for entry: int in TdGrid.ENTRY_COUNT:
		var from: Vector2 = Vector2(sim.grid.entries[entry]) + Vector2(0.5, 0.5)
		for step: int in range(6, 10):
			points.append(from.lerp(to, float(step) / 10.0))
	return points


func _toys_nearby(sim: TdSim, cell: Vector2i, reach: float) -> int:
	var near: int = 0
	for tower: TdTower in sim.combat.towers:
		if Vector2(tower.cell).distance_to(Vector2(cell)) <= reach:
			near += 0 if ToyCatalog.is_support(tower.toy) else 1
	return near


func _upgrade_best(sim: TdSim, path: Array[Vector2]) -> bool:
	var best: TdTower = null
	var best_seen: int = -10000
	for tower: TdTower in sim.combat.towers:
		var price: int = sim.upgrade_price(tower)
		if price <= 0 or price > sim.coins or not TdBotDeed.may_wind(sim, tower):
			continue
		# A branch that was started is finished before the next one begins.
		var seen: int = coverage(tower.cell, path, sim.combat.reach_of(tower)) + tower.level * 12
		if tower.level >= ToyCatalog.MAX_LEVEL:
			# Winding a finished toy comes after everything else, also after saving for a twin.
			if TdJoin.is_full(sim) and sim.coins < price + TdBotLate.SAVE_FOR_TWIN:
				continue
			seen -= 1000 * (tower.turns + 1)
		if seen > best_seen:
			best_seen = seen
			best = tower
	if best == null:
		return false
	# Every second toy takes the other branch, so both of them get played.
	var branch: int = ToyCatalog.Branch.A if best.row % 2 == 0 else ToyCatalog.Branch.B
	return sim.upgrade_toy(best.cell, branch)
