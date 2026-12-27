class_name TdLuggage
extends RefCounted
## Hands the luggage of a wave (LuggageCatalog) to its bugs as they come in, and says what each
## thing does when its bug pops or its balloon is hit.

## The LuggageCatalog.Item of every slot of TdEnemies.
var carry: PackedByteArray = PackedByteArray()
## Bricks the bugs dropped in this wave.
var bricks: int = 0
## Moving day: where a brick counts (middles of the rings) and how many may still be won.
var rings: PackedVector2Array = PackedVector2Array()
var ring_bricks: int = 0
## Toys (ToyCatalog.Toy) that bounce off a bottle cap.
var known: Array[int] = []
## Until this tick the bugs on the rug dance to a music box.
var dance_until: int = 0

## Order of the bug in the wave and the item, one after the other, the next one first.
var _orders: PackedInt32Array = PackedInt32Array()
var _items: PackedInt32Array = PackedInt32Array()


func clear() -> void:
	carry.clear()
	bricks = 0
	dance_until = 0


## Spreads the things over the wave: never the first bug, the last one well before the end.
func pack(things: Array[Vector2i], bugs: int) -> void:
	_orders.clear()
	_items.clear()
	var all: Array[int] = []
	var left: Array[Vector2i] = things.duplicate()
	while true:
		# In turns, so two of a kind do not walk one after the other.
		var took: bool = false
		for index: int in left.size():
			if left[index].y > 0:
				left[index].y -= 1
				all.append(left[index].x)
				took = true
		if not took:
			break
	for index: int in all.size():
		var share: float = (float(index) + 0.5) / float(all.size())
		_orders.append(maxi(int(share * float(bugs)), mini(1, bugs - 1)))
		_items.append(all[index])


## How many things still wait for a bug.
func waiting() -> int:
	return _items.size()


## Gives the next thing that is due to this bug, if the bug can carry it. Else a later one gets it.
func give(enemies: TdEnemies, grid: TdGrid, slot: int, order: int) -> void:
	for index: int in _items.size():
		if _orders[index] > order:
			return
		if not LuggageCatalog.fits(_items[index], enemies.kind[slot]):
			continue
		carry[slot] = _items[index]
		_items.remove_at(index)
		_orders.remove_at(index)
		if carry[slot] == LuggageCatalog.Item.BALLOON:
			enemies.air[slot] = 1
			enemies.target_cell[slot] = -1
			enemies.pace[slot] *= LuggageCatalog.BALLOON_SPEED
			enemies.progress[slot] = grid.way_left(-1, enemies.x[slot], enemies.y[slot])
		return


## Does the thing on its back take this hit? A balloon always does, and bursts. A bottle cap only
## holds against the toys the bugs know: any other hit knocks it off and goes through.
func stops(enemies: TdEnemies, grid: TdGrid, events: TdEvents, slot: int) -> bool:
	if carry[slot] == LuggageCatalog.Item.BALLOON:
		burst(enemies, grid, events, slot)
		return true
	if carry[slot] != LuggageCatalog.Item.CAP:
		return false
	var row: int = enemies.stats.source
	if row >= 0 and known.has(enemies.stats.toy[row]):
		return true
	carry[slot] = LuggageCatalog.Item.NONE
	events.push(
		TdEvents.Kind.UNPACKED, float(LuggageCatalog.Item.CAP), enemies.x[slot], enemies.y[slot]
	)
	return false


## The balloon bursts: the bug falls onto the closest open floor and is dizzy for a moment.
func burst(enemies: TdEnemies, grid: TdGrid, events: TdEvents, slot: int) -> void:
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	carry[slot] = LuggageCatalog.Item.NONE
	enemies.air[slot] = 0
	enemies.pace[slot] = EnemyCatalog.SPEED[enemies.kind[slot]]
	var best: int = TdGrid.index_of(grid.goal)
	var least: float = INF
	for index: int in TdGrid.SIZE:
		if grid.dist[index] < 0 or grid.brick[index] != 0:
			continue
		var away: Vector2 = Vector2(TdGrid.cell_of(index)) + Vector2(0.5, 0.5) - Vector2(x, y)
		if away.length_squared() < least:
			least = away.length_squared()
			best = index
	var spot: Vector2 = Vector2(TdGrid.cell_of(best)) + Vector2(0.5, 0.5)
	enemies.target_cell[slot] = best
	# It slides there like a bug that was pushed (TdPush), the picture draws the fall.
	enemies.push_left[slot] = maxf(absf(spot.x - x) + absf(spot.y - y) - 0.02, 0.0)
	enemies.stun_ticks[slot] = int(LuggageCatalog.BALLOON_DIZZY / TdEnemies.DT)
	enemies.stun_rest[slot] = enemies.stun_ticks[slot]
	events.push(TdEvents.Kind.UNPACKED, float(LuggageCatalog.Item.BALLOON), x, y)


## The bug popped and drops what it carried, if anything. Returns the extra coins.
func drop(enemies: TdEnemies, events: TdEvents, slot: int) -> int:
	var item: int = carry[slot]
	if item == LuggageCatalog.Item.NONE:
		return 0
	var x: float = enemies.x[slot]
	var y: float = enemies.y[slot]
	carry[slot] = LuggageCatalog.Item.NONE
	var coins: int = 0
	match item:
		LuggageCatalog.Item.BISCUIT:
			coins = LuggageCatalog.BISCUIT_COINS
		LuggageCatalog.Item.FIRECRACKER:
			enemies.pops.bang(x, y, LuggageCatalog.BANG_DAMAGE * enemies.hp_mult)
		LuggageCatalog.Item.JAM:
			enemies.puddles.add(
				x, y, LuggageCatalog.JAM_RADIUS, LuggageCatalog.JAM_SECONDS, 0.0, -1
			)
		LuggageCatalog.Item.BRICK:
			bricks += 1
		LuggageCatalog.Item.MOVED_BRICK:
			if not _in_ring(x, y) or ring_bricks <= 0:
				return 0
			ring_bricks -= 1
			bricks += 1
			item = LuggageCatalog.Item.BRICK
		LuggageCatalog.Item.STUD:
			return 0
		LuggageCatalog.Item.MUSIC_BOX:
			enemies.stats.source = -1
			dance_until = (
				enemies.tick + int(LuggageCatalog.DANCE_SECONDS * enemies.grip / TdEnemies.DT)
			)
			for other: int in enemies.count:
				if other != slot:
					enemies.stun(other, LuggageCatalog.DANCE_SECONDS)
	events.push(TdEvents.Kind.UNPACKED, float(item), x, y, float(coins))
	return coins


func _in_ring(x: float, y: float) -> bool:
	for ring: Vector2 in rings:
		if ring.distance_to(Vector2(x, y)) <= MovingDayAct.RADIUS:
			return true
	return false
