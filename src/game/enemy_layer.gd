class_name EnemyLayer
extends Node3D
## Draws every enemy from the sim arrays with one MultiMesh per model and one for the
## health bars. No node per enemy. A bug in a crowd has no health bar, so a crowd does not disappear
## behind its own bars, and one behind a toy or a brick shines through it (xray.gdshader).

const ROLL_SPEED: float = 0.35
const POSED: int = -1
const HIDDEN: int = -2
const POSES_A_SECOND: float = 30.0
const MOST_PARTS: int = 8
## A hit makes a bug a little lighter and lets it fade back. Bugs under constant fire stay light:
## a crowd that blinked white with every hit was the wildest flicker of the whole picture.
const FLASH_TICKS: float = 8.0
const FLASH: float = 0.34
const MAX_BOW: float = 1.5
const CHAMPION_SIZE: float = 1.35
## Sideways distance of a wide bug from the middle of the path, in cells.
const LANE_OFFSET: float = 0.22
## A crowd is drawn as single bugs: in a full cell each one is this much smaller, and they walk
## in two files, light and dark ones in turns like the fields of a chess board, so no bug has the
## tone of the one beside it or before it. Only the picture changes,
## the sim keeps its own distances.
const CROWD_SIZE: float = 0.76
## The ones in the thickest rows (BugLooks.THICK).
const CROWD_SMALL: float = 0.6
const FILE_OFFSET: float = 0.23
## Share of the offset without a crowd, and for BugLooks.SWARM.
const FILE_LOOSE: float = 0.45
const FILE_SWARM: float = 0.95
## Long-legs step over the bricks, so they have the room beside the way too: four files instead of
## two, the far ones this many times farther out.
const STRIDE_FILES: Array[float] = [1.9, 1.9, 0.65, 0.65]
## The bug closest to the toy box stands before the others: this much nearer to the camera.
const FRONT_LIFT: float = 0.45
## A bug on a balloon hangs this high, and falls this fast once it burst.
const BALLOON_HIGH: float = 1.0
const FALL_SPEED: float = 3.4
## Bugs dance on the spot: how far they turn and how high they hop.
const DANCE_TURN: float = 0.7
const DANCE_HOP: float = 0.16
## A click beetle over a wall, and how deep a mole cricket goes.
const SNAP_HIGH: float = 1.5
const DIG_DEEP: float = 1.9

## The same by kind: read for every bug in every frame.
static var _loose_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _small_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _boss_of_kind: PackedByteArray = PackedByteArray()
static var _scale_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.DRAW_SCALE)
static var _height_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.DRAW_HEIGHT)
static var _flash_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.FLASH_OF_KIND)
static var _speed_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyCatalog.SPEED)

## The balls of the bugs that roll up.
static var _ball_of: Dictionary[int, int] = {
	EnemyCatalog.Kind.WOODLOUSE: BugMeshes.ROLLED,
	EnemyCatalog.Kind.ISOPOD: BugMeshes.ROLLED_BIG,
}

## Slot of the bug closest to the toy box, -1 without one, and the way to the camera (RoomView).
var front: int = -1
var eye: Vector3 = Vector3.UP
## Heaps of one kind as one big bug, and the numbers over them.
var gangs: BugGangs = BugGangs.new()
var badges: GangBadges = GangBadges.new()
var light: HeapLight
## Bugs that popped a moment ago.
var last_moments: GoneBugs = GoneBugs.new()
## Slots of the bugs that walk on the thread of the weaver, high over the bricks (CardLayer).
var on_thread: Dictionary[int, bool] = {}
## Where the water stands, for the ones that wade.
var grid: TdGrid

var _meshes: BugMeshes
var _bars: BugBars
var _tilt: BossTilt = BossTilt.new()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _yaw_born: PackedInt32Array = PackedInt32Array()
## The place in the chess board every slot walks on, 0 to 3, and the one the next bug born in a
## cell gets. Even ones walk on the left.
var _place: PackedInt32Array = PackedInt32Array()
## Where in its step a slot is (_phase), and its small offset: a line of ants is not one ant wide.
var _step: PackedFloat32Array = PackedFloat32Array()
var _wiggle: PackedVector2Array = PackedVector2Array()
## The direction to its right.
var _across: PackedVector2Array = PackedVector2Array()
var _next_place: PackedInt32Array = PackedInt32Array()
## How many cells a thrown bug had to fly when it took off, 0 for who walks.
var _flight: PackedFloat32Array = PackedFloat32Array()
## Who stands with whom, and how small each slot got by it.
var _crowd: BugCrowd = BugCrowd.new()
var _narrow: PackedFloat32Array = PackedFloat32Array()
## Every bug is posed anew about thirty times a second, in a round of two frames at 60 frames a
## second and of more on a faster screen. In between it only walks on with the pose, the look and
## the offset from its place in the sim it had: nobody sees it, and it saves most of the layer.
## Crowds and gangs are counted over a whole round.
var _parts: int = 2
var _part: int = 0
var _rate: float = 60.0
## The model of a bug that may walk on like that, HIDDEN for one inside its gang, POSED for who
## needs a new pose in every frame.
var _model: PackedInt32Array = PackedInt32Array()
var _pose: Array[Transform3D] = []
var _look: PackedColorArray = PackedColorArray()
var _offset: PackedVector3Array = PackedVector3Array()
var _lift: PackedFloat32Array = PackedFloat32Array()
## Where every slot was drawn last, to find the turn of a bug that popped.
var _seen_at: PackedVector3Array = PackedVector3Array()

## The frame that is drawn, and what every bug reads of the sim: hundreds of them do it in every
## frame, and going through the object each time cost a third of the layer. Only lent (_borrow).
var _bugs: TdEnemies
var _tick: int = 0
var _alpha: float = 0.0
var _delta: float = 0.0
var _dancing: bool = false
var _x: PackedFloat32Array
var _y: PackedFloat32Array
var _last_x: PackedFloat32Array
var _last_y: PackedFloat32Array
var _kinds: PackedInt32Array
var _pushed: PackedFloat32Array
var _hit: PackedInt32Array
var _elite: PackedByteArray
var _stun: PackedInt32Array
var _carry: PackedByteArray


func _ready() -> void:
	if _loose_of_kind.is_empty():
		for kind: int in EnemyCatalog.COUNT:
			_loose_of_kind.append(FILE_SWARM if BugLooks.SWARM.has(kind) else FILE_LOOSE)
			var small: float = CROWD_SMALL if BugLooks.THICK.has(kind) else CROWD_SIZE
			_small_of_kind.append(1.0 if EnemyCatalog.is_single(kind) else small)
			_boss_of_kind.append(int(EnemyCatalog.is_boss(kind)))
	_meshes = BugMeshes.new(self)
	_next_place.resize(TdGrid.SIZE)
	_bars = BugBars.new()
	add_child(_bars)
	add_child(badges)
	light = HeapLight.new(GameMaterials.room())
	add_child(light)


## alpha is the share of the current tick that has passed (render interpolation).
func update(enemies: TdEnemies, alpha: float, delta: float) -> void:
	_meshes.start()
	_bars.start()
	badges.start()
	_make_room(enemies.count)
	_part += 1
	if _part >= _parts:
		_start_round(delta)
	_alpha = alpha
	_delta = delta
	_borrow(enemies)
	_draw_all(enemies)
	_give_back()
	last_moments.draw(self, delta)
	badges.finish()
	_bars.finish()
	_meshes.finish()


func _borrow(enemies: TdEnemies) -> void:
	_bugs = enemies
	_tick = enemies.tick
	_dancing = enemies.loads.dance_until > _tick and not Juice.reduced_motion
	_x = enemies.x
	_y = enemies.y
	_last_x = enemies.prev_x
	_last_y = enemies.prev_y
	_kinds = enemies.kind
	_pushed = enemies.push_left
	_hit = enemies.hit_tick
	_elite = enemies.elite
	_stun = enemies.stun_ticks
	_carry = enemies.loads.carry


## An array that two hold is copied as soon as one of them writes: the sim would do it every tick.
func _give_back() -> void:
	_bugs = null
	_x = PackedFloat32Array()
	_y = _x
	_last_x = _x
	_last_y = _x
	_pushed = _x
	_kinds = PackedInt32Array()
	_hit = _kinds
	_stun = _kinds
	_elite = PackedByteArray()
	_carry = _elite


## Who is between two poses only walks on, the others get a new one. In the order of the slots: the
## place in a MultiMesh says how light a bug is (BugMeshes), and nobody may change it on the way.
func _draw_all(enemies: TdEnemies) -> void:
	var alive: PackedByteArray = enemies.alive
	var born: PackedInt32Array = enemies.born_tick
	for slot: int in enemies.count:
		if alive[slot] == 0:
			continue
		var known: int = _model[slot]
		if (
			slot % _parts == _part
			or known == POSED
			or _yaw_born[slot] != born[slot]
			or slot == front
			or _pushed[slot] > 0.0
			or _dancing
		):
			_pose_anew(slot)
			continue
		if known == HIDDEN:
			continue
		var was_x: float = _last_x[slot]
		var was_y: float = _last_y[slot]
		var there: Vector3 = _offset[slot]
		there.x += was_x + (_x[slot] - was_x) * _alpha
		there.z += was_y + (_y[slot] - was_y) * _alpha
		_seen_at[slot] = there
		var pose: Transform3D = _pose[slot]
		pose.origin = there
		_meshes.put(known, pose, _look[slot])
		if gangs.many[slot] > 1:
			_badge(_kinds[slot], slot, there)
		if _tick - _hit[slot] < BugBars.TICKS:
			_bars.hurt(enemies, slot, there, _narrow[slot])


## A new pose for a bug, from the way it walks, its crowd, its gang and what happens to it.
func _pose_anew(slot: int) -> void:
	var kind: int = _kinds[slot]
	var known: int = _model[slot]
	var own: bool = slot % _parts == _part
	var fresh: bool = _yaw_born[slot] != _bugs.born_tick[slot]
	var alone: bool = fresh or slot == front or _pushed[slot] > 0.0
	if fresh:
		gangs.born(slot)
		_lift[slot] = 0.0
	if known == HIDDEN and not own and not alone:
		return
	# Who is posed in every frame eases a little in each, the others in one go for their round.
	var passed: float = _delta * float(_parts if own and known != POSED else 2)
	if (own or alone) and (gangs.ahead[slot] >= 0 or gangs.shown[slot] < 1.0):
		if _is_inside_of_gang(slot, own, alone, passed):
			return
	var model: int = _model_of(slot, kind)
	if not _meshes.has_room(model):
		return
	_turn_to_way(slot, fresh, passed)
	var size: float = _size_of(slot, kind, own, passed)
	var height: float = _height_of(slot, kind, 0.0 if fresh else _delta)
	var across: Vector2 = _across[slot]
	if _dancing and _stun[slot] > 0:
		var beat: float = (float(_tick) + _alpha) * 0.42 + float(slot % 3)
		var yaw: float = _yaw[slot] + sin(beat) * DANCE_TURN
		height += absf(sin(beat)) * DANCE_HOP
		across = Vector2(cos(yaw), -sin(yaw))
	var aside: Vector2 = _aside_of(slot, kind, own, across, passed)
	var x: float = lerpf(_last_x[slot], _x[slot], _alpha)
	var y: float = lerpf(_last_y[slot], _y[slot], _alpha)
	var origin: Vector3 = Vector3(
		x + aside.x - RoomSpace.HALF.x, height, y + aside.y - RoomSpace.HALF.y
	)
	_seen_at[slot] = origin
	_offset[slot] = origin - Vector3(x, 0.0, y)
	var restless: bool = model >= BugMeshes.ROLLED or _carry[slot] != 0 or _lift[slot] > 0.0
	restless = restless or _bugs.late.trip_of(slot) != 0.0
	restless = restless or _boss_of_kind[kind] != 0 or on_thread.has(slot)
	_model[slot] = POSED if restless else model
	var stand: Transform3D = _stand(slot, model, across, size, origin)
	_pose[slot] = stand
	_look[slot] = _look_of(slot, kind)
	_meshes.put(model, stand, _look[slot])
	_tell_about(slot, kind, stand.origin)


## Gone into the leader of its gang: only counted, for the crowd and for the badge.
func _is_inside_of_gang(slot: int, own: bool, alone: bool, passed: float) -> bool:
	var leader: int = gangs.walk(_bugs, slot, alone, passed)
	if leader < 0:
		return false
	if own:
		_crowd.stand(BugCrowd.cell_index(_x[slot], _y[slot]), slot)
	_seen_at[slot] = _seen_at[leader]
	_model[slot] = HIDDEN
	return true


func _model_of(slot: int, kind: int) -> int:
	if kind == EnemyCatalog.Kind.SNAIL and _bugs.shell[slot] <= 0:
		return BugMeshes.BARE_SNAIL
	if _bugs.guard[slot] < 1.0 and _ball_of.has(kind):
		return _ball_of[kind]
	return BugMeshes.of_kind[kind]


## Turns a bug to where it walks. A new one gets its place in the files of the crowd.
func _turn_to_way(slot: int, fresh: bool, passed: float) -> void:
	var dx: float = _x[slot] - _last_x[slot]
	var dy: float = _y[slot] - _last_y[slot]
	var walks: bool = dx != 0.0 or dy != 0.0
	var yaw: float = _yaw[slot]
	if fresh:
		_yaw_born[slot] = _bugs.born_tick[slot]
		yaw = atan2(dx, dy) if walks else 0.0
		_narrow[slot] = 0.0
		_crowd.born(slot)
		var home: int = BugCrowd.cell_index(_x[slot], _y[slot])
		_place[slot] = _next_place[home]
		_next_place[home] = (_next_place[home] + 1) % 4
		_step[slot] = _phase(slot)
	elif walks and _pushed[slot] <= 0.0:
		yaw = lerp_angle(yaw, atan2(dx, dy), minf(passed * 10.0, 1.0))
	if fresh or yaw != _yaw[slot]:
		_yaw[slot] = yaw
		_across[slot] = Vector2(cos(yaw), -sin(yaw))


## How big a bug is drawn: smaller in a crowd, bigger as the leader of a gang.
func _size_of(slot: int, kind: int, own: bool, passed: float) -> float:
	var size: float = _scale_of_kind[kind]
	if _boss_of_kind[kind] == 0 and kind != EnemyCatalog.Kind.CENTI_PART:
		var narrow: float = _narrowed(slot, own, passed)
		if gangs.many[slot] == 0 and gangs.grown[slot] == 0.0:
			size *= (1.0 + (_small_of_kind[kind] - 1.0) * narrow) * gangs.shown[slot]
		else:
			size *= gangs.size(slot, _small_of_kind[kind], narrow, passed)
	return size * CHAMPION_SIZE if _elite[slot] != 0 else size


## How full its cell is, 0 with room around it and 1 in a crowd. It follows slowly, so nobody jumps
## in size at the edge of a cell. The first bug always keeps its full size.
func _narrowed(slot: int, own: bool, passed: float) -> float:
	var x: float = lerpf(_last_x[slot], _x[slot], _alpha)
	var y: float = lerpf(_last_y[slot], _y[slot], _alpha)
	var wanted: float = 0.0
	if x >= 0.0 and y >= 0.0 and x < float(TdGrid.WIDTH) and y < float(TdGrid.HEIGHT):
		var cell: int = int(y) * TdGrid.WIDTH + int(x)
		if own:
			_crowd.stand(cell, slot)
		var full: int = _crowd.many[cell]
		if slot != front and full > 1:
			wanted = BugCrowd.fullness(full)
	var narrow: float = _narrow[slot]
	narrow += (wanted - narrow) * minf(passed * 4.0, 1.0)
	_narrow[slot] = narrow
	return narrow


## How high it is over the floor: wings, a balloon, or a throw in a bow, the farther the higher.
func _height_of(slot: int, kind: int, delta: float) -> float:
	var height: float = _height_of_kind[kind]
	if height > 0.0:
		height += sin(float(_tick + slot * 7) * 0.2) * 0.08
		if _boss_of_kind[kind] != 0:
			height *= TdLate.height_share(_bugs, slot)
	elif grid != null and grid.has_water:
		height += WaterLayer.lift(grid, _x[slot], _y[slot])
	var trip: float = _bugs.late.trip_of(slot)
	if trip > 0.0:
		height += sin(PI * trip) * SNAP_HIGH
	elif trip < 0.0:
		height -= clampf(sin(-PI * trip) * 3.0, 0.0, 1.0) * DIG_DEEP
	var hangs: bool = on_thread.has(slot)
	if hangs or _carry[slot] != 0 or _lift[slot] > 0.0:
		var item: int = LuggageCatalog.Item.BALLOON if hangs else int(_carry[slot])
		height += _hang(slot, item, _tick, delta)
	var left: float = _pushed[slot]
	if left > 0.0:
		_flight[slot] = maxf(_flight[slot], left)
		height += sin(PI * left / _flight[slot]) * minf(_flight[slot] * 0.28, MAX_BOW)
	else:
		_flight[slot] = 0.0
	return height


## How far a bug walks beside the middle of the way: in its lane or its file, and where the others
## in its cell push it.
func _aside_of(slot: int, kind: int, own: bool, across: Vector2, passed: float) -> Vector2:
	var aside: Vector2 = Vector2.ZERO
	var narrow: float = _narrow[slot]
	if _bugs.wide[slot] != 0:
		# Two lanes: the sim keeps the bugs of one lane apart, the other one fills the gaps.
		aside = across * (LANE_OFFSET if _bugs.lane[slot] == 0 else -LANE_OFFSET)
	elif kind != EnemyCatalog.Kind.CENTI_PART:
		var file: float = FILE_OFFSET if _place[slot] & 1 == 1 else -FILE_OFFSET
		var loose: float = _loose_of_kind[kind]
		file *= loose + (1.0 - loose) * narrow
		if kind == EnemyCatalog.Kind.LONGLEGS:
			file *= STRIDE_FILES[_place[slot]]
		aside = _wiggle[slot] * (0.2 - 0.12 * narrow) + across * file
	if narrow <= 0.0 or _boss_of_kind[kind] != 0:
		return aside
	if own and _crowd.is_turn_of(slot):
		var x: float = _x[slot]
		var y: float = _y[slot]
		_crowd.push_apart(slot, _seen_at, x, y, across, aside)
		var bound: bool = _carry[slot] != 0 or on_thread.has(slot)
		if _elite[slot] == 0 and slot != front and not bound:
			var cell: int = BugCrowd.cell_index(x, y)
			gangs.join(_bugs, slot, _crowd.many[cell], _crowd.first[cell], _crowd.next)
	return aside + _crowd.eased(slot, minf(passed * 4.0, 1.0))


## Turned about the vertical axis and scaled, written out. A rolled one turns about the middle of
## the ball, a boss drops onto the rug.
func _stand(slot: int, model: int, across: Vector2, size: float, at: Vector3) -> Transform3D:
	var origin: Vector3 = at
	var basis: Basis = Basis(
		Vector3(across.x, 0.0, across.y) * size,
		Vector3(0.0, size, 0.0),
		Vector3(-across.y, 0.0, across.x) * size
	)
	var boss: bool = _boss_of_kind[_kinds[slot]] != 0
	if slot == front and not boss:
		origin += eye * FRONT_LIFT
	if model >= BugMeshes.ROLLED:
		basis *= Basis(Vector3.RIGHT, float(_tick + slot) * ROLL_SPEED)
		origin += (Vector3.UP * size - basis * Vector3.UP) * 0.24
	if boss:
		origin.y += _tilt.lie(_bugs, slot, _delta) * BossTilt.THICK * size
		basis *= _tilt.turn(slot)
	if boss and not Juice.reduced_motion:
		var age: float = float(_tick - _bugs.born_tick[slot]) + _alpha
		origin.y += EnemyModels.drop_height(age)
		basis = basis.scaled(EnemyModels.landing(age))
	return Transform3D(basis, origin)


## What the shader has to know (INSTANCE_CUSTOM of bug.gdshader).
func _look_of(slot: int, kind: int) -> Color:
	var since_hit: float = float(_tick - _hit[slot])
	var flash: float = 0.0
	if since_hit < FLASH_TICKS:
		flash = minf(1.0 - since_hit / FLASH_TICKS, 1.0) * FLASH
		flash *= _flash_of_kind[kind] * FramePacing.flash
	var slowed: bool = _bugs.slow_ticks[slot] > 0
	var pace: float = _speed_of_kind[kind] * (0.5 if slowed else 1.0)
	if _bugs.dash_ticks[slot] > 0:
		pace *= 2.0
	var chill: float = 0.0
	if _boss_of_kind[kind] != 0 and _bugs.moments.is_open(_bugs, slot):
		# On its back it kicks with all its legs.
		pace *= 2.5
	elif _stun[slot] > 0:
		pace = 0.0
		chill = 1.6
	elif slowed:
		chill = 0.35 if _boss_of_kind[kind] != 0 else 0.9
	if _elite[slot] != 0:
		chill += 2.0
	if _bugs.paint.until[slot] > _tick:
		chill += 4.0
	return Color(_step[slot], flash, pace, chill)


## The bar and the number over a bug.
func _tell_about(slot: int, kind: int, at: Vector3) -> void:
	if _boss_of_kind[kind] != 0:
		_bars.boss(_bugs, slot, at)
		return
	if gangs.many[slot] > 1:
		_badge(kind, slot, at)
	if _tick - _hit[slot] < BugBars.TICKS:
		_bars.hurt(_bugs, slot, at, _narrow[slot])


## The arrays grow with the bugs of the biggest wave.
func _make_room(slots: int) -> void:
	gangs.make_room(slots)
	_crowd.make_room(slots)
	if _yaw.size() >= slots:
		return
	for list: PackedInt32Array in [_place, _model]:
		list.resize(slots)
	for list: PackedFloat32Array in [_yaw, _flight, _narrow, _lift, _step]:
		list.resize(slots)
	for list: PackedVector3Array in [_seen_at, _offset]:
		list.resize(slots)
	_across.resize(slots)
	while _yaw_born.size() < slots:
		var slot: int = _yaw_born.size()
		_yaw_born.append(-1)
		var x: float = float((slot * 37) % 11) / 11.0 - 0.5
		_wiggle.append(Vector2(x, float((slot * 53) % 7) / 7.0 - 0.5))
	_pose.resize(slots)
	_look.resize(slots)


## Every bug was posed: the crowds are known, and as many frames as the screen shows in the time of
## a pose make the next round.
func _start_round(delta: float) -> void:
	_part = 0
	_rate = lerpf(_rate, 1.0 / maxf(delta, 0.001), 0.2)
	_parts = clampi(roundi(_rate / POSES_A_SECOND), 2, MOST_PARTS)
	gangs.start()
	_crowd.start_round()
	light.show_heaps(_crowd.many, float(_parts) / _rate, grid)


## How high a bug hangs under its balloon, or is still in the air once that burst.
func _hang(slot: int, item: int, tick: int, delta: float) -> float:
	if item == LuggageCatalog.Item.BALLOON:
		_lift[slot] = minf(_lift[slot] + delta * 1.2, 1.0)
		return _lift[slot] * BALLOON_HIGH + sin(float(tick + slot * 7) * 0.1) * 0.06
	_lift[slot] = maxf(_lift[slot] - delta * FALL_SPEED, 0.0)
	return _lift[slot] * _lift[slot] * BALLOON_HIGH


## Where in its step a bug is. The fraction says to the shader if it is a light or a dark one.
func _phase(slot: int) -> float:
	var light: bool = _place[slot] == 1 or _place[slot] == 2
	return float(slot % 97) * 2.0 + (0.7 if light else 0.2)


## A bug popped here (GoneBugs).
func gone(kind: int, at: Vector3) -> void:
	var yaw: float = 0.0
	var best: float = 1.0
	for slot: int in _seen_at.size():
		var away: float = Vector2(_seen_at[slot].x - at.x, _seen_at[slot].z - at.z).length()
		if away < best:
			best = away
			yaw = _yaw[slot]
	last_moments.pop(kind, at, yaw)


## Draws one more bug of a kind in this frame.
func put(kind: int, place: Transform3D, white: float) -> void:
	_meshes.put(BugMeshes.of_kind[kind], place, Color(0.0, white, 0.0, 0.0))


func _badge(kind: int, slot: int, at: Vector3) -> void:
	var high: float = EnemyModels.BAR_HEIGHT[kind] + 0.22 + gangs.grown[slot] * 0.05
	badges.put(Vector3(at.x, high, at.z), gangs.many[slot] + 1)


## Is this bug drawn, or is it a part of a gang?
func is_shown(slot: int) -> bool:
	return slot < gangs.shown.size() and gangs.shown[slot] > 0.5


## Where a bug was drawn last, and which way it looked.
func spot(slot: int) -> Vector3:
	return _seen_at[slot] if slot < _seen_at.size() else Vector3.ZERO


## Turns a bug that stands still.
func face(slot: int, yaw: float) -> void:
	if slot < _yaw.size():
		_yaw[slot] = lerp_angle(_yaw[slot], yaw, 0.15)
		_across[slot] = Vector2(cos(_yaw[slot]), -sin(_yaw[slot]))


func turn(slot: int) -> float:
	return _yaw[slot] if slot < _yaw.size() else 0.0
