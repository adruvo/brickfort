class_name EnemyLayer
extends Node3D
## Draws every enemy from the sim arrays with one MultiMesh per model and one for the
## health bars. No node per enemy. Bugs close together share one health bar, so a crowd
## does not disappear behind its own bars.

const CAPACITY: int = 420
const BOSS_CAPACITY: int = 6
const BAR_CAPACITY: int = 190
## Model used by each enemy kind (dustlings are small dust bunnies).
const MESH_OF_KIND: PackedInt32Array = [
	0, 1, 2, 3, 4, 5, 2, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20
]
const MESH_KINDS: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BUNNY,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.WASP,
	EnemyCatalog.Kind.QUEEN,
	EnemyCatalog.Kind.ROACH,
	EnemyCatalog.Kind.FRUIT_FLY,
	EnemyCatalog.Kind.SNAIL,
	EnemyCatalog.Kind.ROACH_KING,
	EnemyCatalog.Kind.SILVERFISH,
	EnemyCatalog.Kind.WOODLOUSE,
	EnemyCatalog.Kind.CENTIPEDE,
	EnemyCatalog.Kind.CENTI_PART,
	EnemyCatalog.Kind.FIREFLY,
	EnemyCatalog.Kind.LONGLEGS,
	EnemyCatalog.Kind.STAG,
	EnemyCatalog.Kind.EARWIG,
	EnemyCatalog.Kind.CATERPILLAR,
	EnemyCatalog.Kind.BUTTERFLY,
	EnemyCatalog.Kind.DUNG_BEETLE,
]
## The models after the last of MESH_KINDS: a snail whose shell broke, a rolled woodlouse.
const BARE_SNAIL: int = 21
const ROLLED: int = 22
const ROLL_SPEED: float = 0.35
const FLASH_TICKS: float = 3.0
## Bugs show their health only this long after a hit and only once they lost a good part of it:
## a crowd stays a crowd of bugs and not one of bars.
const BAR_TICKS: float = 26.0
const BAR_FROM: float = 0.7
## Champions show it from the first hit on.
const BAR_FROM_CHAMPION: float = 0.97
## Bugs that popped stay this long, pressed flat and white, before they are gone. A boss swells
## first.
const GONE_SECONDS: float = 0.16
const BOSS_GONE_SECONDS: float = 0.75
const GONE_CAPACITY: int = 24
## A boss drops in: ticks until it lands (the second drum of its call), and from how high.
const BOSS_DROP_TICKS: float = 13.0
const BOSS_DROP: float = 3.2
const MAX_BOW: float = 1.5
const CHAMPION_SIZE: float = 1.35
## Sideways distance of a wide bug from the middle of the path, in cells.
const LANE_OFFSET: float = 0.22
## A crowd is drawn as single bugs: in a full cell each one is this much smaller, and they walk
## in two files, light and dark ones in turns like the fields of a chess board, so no bug has the
## tone of the one beside it or before it. Only the picture changes,
## the sim keeps its own distances.
const CROWD_SIZE: float = 0.76
## Ants and roaches come in the thickest rows and get smaller, or their bodies would touch.
const CROWD_SMALL: float = 0.6
const THICK: Array[int] = [EnemyCatalog.Kind.ANT, EnemyCatalog.Kind.ROACH]
const CROWD_FROM: float = 1.0
const CROWD_FULL: float = 4.0
const FILE_OFFSET: float = 0.23
## Share of the offset without a crowd. Bugs that come in long rows keep their files always, or
## one would hide the next.
const FILE_LOOSE: float = 0.45
const FILE_SWARM: float = 0.95
const SWARM: Array[int] = [
	EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.SILVERFISH, EnemyCatalog.Kind.EARWIG
]
## Long-legs step over the bricks, so they have the room beside the way too: four files instead of
## two, the far ones this many times farther out.
const STRIDE_FILES: Array[float] = [1.9, 1.9, 0.65, 0.65]
## Bugs that would stand in each other push each other aside in the picture: to this distance, a
## few of them in every frame, but never onto the bricks beside the way.
const APART: float = 0.44
const APART_SHARE: int = 4
const APART_SIDE: float = 0.4
const APART_ALONG: float = 0.55
const APART_MOST: int = 8
## Dark bugs have a light rim around the dark one: they cross dark floors. On pale ones it would
## tie a crowd together like a net.
const DARK: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.ROACH,
]
## The bug closest to the toy box stands before the others: this much nearer to the camera.
const FRONT_LIFT: float = 0.45
const BAR_SIZE: float = 0.95
const BAR_CROWD_SIZE: float = 1.15
const BAR_BOSS_SIZE: float = 2.4

## The same by kind, and who is a boss: read for every bug in every frame.
static var _loose_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _small_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _boss_of_kind: PackedByteArray = PackedByteArray()

## Slot of the bug closest to the toy box, -1 without one, and the way to the camera (RoomView).
var front: int = -1
var eye: Vector3 = Vector3.UP

var _multis: Array[MultiMesh] = []
var _bars: MultiMesh = MultiMesh.new()
var _used: PackedInt32Array = PackedInt32Array()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _yaw_born: PackedInt32Array = PackedInt32Array()
## The place in the chess board every slot walks on, 0 to 3, and the one the next bug born in a
## cell gets. Even ones walk on the left.
var _place: PackedInt32Array = PackedInt32Array()
var _next_place: PackedInt32Array = PackedInt32Array()
## How many cells a thrown bug had to fly when it took off, 0 for who walks.
var _flight: PackedFloat32Array = PackedFloat32Array()
var _bar_count: int = 0
## How many bugs stood in each cell in the last frame, and how small each slot got by it.
var _crowd: PackedInt32Array = PackedInt32Array()
var _crowd_last: PackedInt32Array = PackedInt32Array()
var _narrow: PackedFloat32Array = PackedFloat32Array()
## The bugs of a cell in the last frame as chains: the first slot, and for every slot the next.
var _first: PackedInt32Array = PackedInt32Array()
var _first_last: PackedInt32Array = PackedInt32Array()
var _next: PackedInt32Array = PackedInt32Array()
var _next_last: PackedInt32Array = PackedInt32Array()
## How far a slot is pushed aside, and where it is pushed to.
var _apart: PackedVector2Array = PackedVector2Array()
var _apart_to: PackedVector2Array = PackedVector2Array()
var _turn_of: int = 0
## Every second bug is posed anew in a frame, the others only walk on with the pose, the look and
## the offset from their place in the sim they had: nobody sees it, and it saves a third of the
## layer. Crowds are counted over both halves.
var _half: int = 0
var _pose: Array[Transform3D] = []
var _look: PackedColorArray = PackedColorArray()
var _offset: PackedVector3Array = PackedVector3Array()
## Where every slot was drawn last, to find the turn of a bug that popped.
var _seen_at: PackedVector3Array = PackedVector3Array()
## Health of the bugs per cell, for the shared bars.
var _cell_hp: PackedFloat32Array = PackedFloat32Array()
var _cell_max: PackedFloat32Array = PackedFloat32Array()
var _cell_x: PackedFloat32Array = PackedFloat32Array()
var _cell_z: PackedFloat32Array = PackedFloat32Array()
var _cell_y: PackedFloat32Array = PackedFloat32Array()
var _cell_bugs: PackedInt32Array = PackedInt32Array()
var _cell_show: PackedFloat32Array = PackedFloat32Array()
## Bugs that just popped: kind, seconds left, where and how big they were.
var _gone_kind: PackedInt32Array = PackedInt32Array()
var _gone_left: PackedFloat32Array = PackedFloat32Array()
var _gone_at: Array[Transform3D] = []


func _ready() -> void:
	if _loose_of_kind.is_empty():
		for kind: int in EnemyCatalog.COUNT:
			_loose_of_kind.append(FILE_SWARM if SWARM.has(kind) else FILE_LOOSE)
			_small_of_kind.append(CROWD_SMALL if THICK.has(kind) else CROWD_SIZE)
			_boss_of_kind.append(int(EnemyCatalog.is_boss(kind)))
	for kind: int in MESH_KINDS:
		var boss: bool = EnemyCatalog.is_boss(kind)
		_add_model(EnemyModels.mesh(kind), BOSS_CAPACITY if boss else CAPACITY, DARK.has(kind))
	_add_model(EnemyModels.bare_snail(), CAPACITY)
	_add_model(EnemyModels.rolled_woodlouse(), CAPACITY)
	_used.resize(_multis.size())
	_next_place.resize(TdGrid.SIZE)
	_crowd.resize(TdGrid.SIZE)
	_crowd_last.resize(TdGrid.SIZE)
	_first.resize(TdGrid.SIZE)
	_first.fill(-1)
	_first_last.resize(TdGrid.SIZE)
	_cell_hp.resize(TdGrid.SIZE)
	_cell_max.resize(TdGrid.SIZE)
	_cell_x.resize(TdGrid.SIZE)
	_cell_y.resize(TdGrid.SIZE)
	_cell_z.resize(TdGrid.SIZE)
	_cell_bugs.resize(TdGrid.SIZE)
	_cell_show.resize(TdGrid.SIZE)
	_bars.transform_format = MultiMesh.TRANSFORM_3D
	_bars.use_custom_data = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.62, 0.124)
	_bars.mesh = quad
	_bars.instance_count = BAR_CAPACITY
	_bars.visible_instance_count = 0
	var bar_instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bar_instance.multimesh = _bars
	bar_instance.material_override = GameMaterials.bar()
	bar_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bar_instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(bar_instance)


## alpha is the share of the current tick that has passed (render interpolation).
func update(enemies: TdEnemies, alpha: float, delta: float) -> void:
	_used.fill(0)
	_bar_count = 0
	_cell_bugs.fill(0)
	if _yaw.size() < enemies.count:
		_yaw.resize(enemies.count)
		_yaw_born.resize(enemies.count)
		_place.resize(enemies.count)
		_flight.resize(enemies.count)
		_seen_at.resize(enemies.count)
		_narrow.resize(enemies.count)
		_next.resize(enemies.count)
		_apart.resize(enemies.count)
		_apart_to.resize(enemies.count)
		_pose.resize(enemies.count)
		_look.resize(enemies.count)
		_offset.resize(enemies.count)
	_half = 1 - _half
	if _half == 0:
		_crowd_last = _crowd.duplicate()
		_crowd.fill(0)
		_first_last = _first.duplicate()
		_first.fill(-1)
		_next_last = _next.duplicate()
		_turn_of = (_turn_of + 1) % APART_SHARE
	var turn: float = minf(delta * 20.0, 1.0)
	var settle: float = minf(delta * 8.0, 1.0)
	var flashes: float = FramePacing.flash
	var tick: int = enemies.tick
	# Local names for what every bug reads: hundreds of them do it in every frame, and going
	# through the object each time cost a third of the layer.
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var last_x: PackedFloat32Array = enemies.prev_x
	var last_y: PackedFloat32Array = enemies.prev_y
	var kinds: PackedInt32Array = enemies.kind
	var alive: PackedByteArray = enemies.alive
	var pushed: PackedFloat32Array = enemies.push_left
	var born: PackedInt32Array = enemies.born_tick
	var hit: PackedInt32Array = enemies.hit_tick
	var hp: PackedFloat32Array = enemies.hp
	var max_hp: PackedFloat32Array = enemies.max_hp
	var elite: PackedByteArray = enemies.elite
	var stun: PackedInt32Array = enemies.stun_ticks
	var slow: PackedInt32Array = enemies.slow_ticks
	var dash: PackedInt32Array = enemies.dash_ticks
	var wet_until: PackedInt32Array = enemies.paint.until
	for slot: int in enemies.count:
		if alive[slot] == 0:
			continue
		var kind: int = kinds[slot]
		var mesh_slot: int = MESH_OF_KIND[kind]
		if kind == EnemyCatalog.Kind.SNAIL and enemies.shell[slot] <= 0:
			mesh_slot = BARE_SNAIL
		var rolled: bool = kind == EnemyCatalog.Kind.WOODLOUSE and enemies.guard[slot] < 1.0
		if rolled:
			mesh_slot = ROLLED
		var used: int = _used[mesh_slot]
		var multi: MultiMesh = _multis[mesh_slot]
		if used >= multi.instance_count:
			continue
		var x: float = last_x[slot]
		var y: float = last_y[slot]
		var dx: float = at_x[slot] - x
		var dy: float = at_y[slot] - y
		x += dx * alpha
		y += dy * alpha
		var boss: bool = _boss_of_kind[kind] != 0
		var fresh: bool = _yaw_born[slot] != born[slot]
		if (
			(slot & 1) != _half
			and not (fresh or boss or rolled or slot == front or pushed[slot] > 0.0)
		):
			var there: Vector3 = _offset[slot] + Vector3(x, 0.0, y)
			var pose: Transform3D = _pose[slot]
			pose.origin = there
			_seen_at[slot] = there
			multi.set_instance_transform(used, pose)
			multi.set_instance_custom_data(used, _look[slot])
			_used[mesh_slot] = used + 1
			if tick - hit[slot] < BAR_TICKS:
				_hurt(enemies, slot, there)
			continue
		var yaw: float = _yaw[slot]
		if fresh:
			_yaw_born[slot] = born[slot]
			yaw = atan2(dx, dy) if dx != 0.0 or dy != 0.0 else 0.0
			_narrow[slot] = 0.0
			_apart[slot] = Vector2.ZERO
			_apart_to[slot] = Vector2.ZERO
			var home: int = TdGrid.index_of(
				Vector2i(floori(at_x[slot]), floori(at_y[slot])).clamp(
					Vector2i.ZERO, Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1)
				)
			)
			_place[slot] = _next_place[home]
			_next_place[home] = (_next_place[home] + 1) % 4
		elif (dx != 0.0 or dy != 0.0) and pushed[slot] <= 0.0:
			yaw = lerp_angle(yaw, atan2(dx, dy), turn)
		_yaw[slot] = yaw
		# A small fixed offset per enemy so a line of ants is not one ant wide.
		var wiggle: float = float((slot * 37) % 11) / 11.0 - 0.5
		var wiggle2: float = float((slot * 53) % 7) / 7.0 - 0.5
		var size: float = EnemyModels.DRAW_SCALE[kind]
		var champion: bool = elite[slot] != 0
		var narrow: float = 0.0
		if not boss and kind != EnemyCatalog.Kind.CENTI_PART:
			narrow = _crowding(floori(at_x[slot]), floori(at_y[slot]), slot, settle)
			size *= 1.0 + (_small_of_kind[kind] - 1.0) * narrow
		if champion:
			size *= CHAMPION_SIZE
		var height: float = EnemyModels.DRAW_HEIGHT[kind]
		if height > 0.0:
			height += sin(float(tick + slot * 7) * 0.2) * 0.08
		var left: float = pushed[slot]
		_flight[slot] = maxf(_flight[slot], left) if left > 0.0 else 0.0
		if left > 0.0:
			# Thrown back: in a bow through the air, the farther the higher.
			height += sin(PI * left / _flight[slot]) * minf(_flight[slot] * 0.28, MAX_BOW)
		var file: float = FILE_OFFSET if _place[slot] % 2 == 1 else -FILE_OFFSET
		var loose: float = _loose_of_kind[kind]
		file *= loose + (1.0 - loose) * narrow
		if kind == EnemyCatalog.Kind.LONGLEGS:
			file *= STRIDE_FILES[_place[slot]]
		var across: Vector2 = Vector2(cos(yaw), -sin(yaw))
		var aside: Vector2 = Vector2(wiggle, wiggle2) * (0.2 - 0.12 * narrow) + across * file
		if kind == EnemyCatalog.Kind.CENTI_PART:
			aside = Vector2.ZERO
		if EnemyCatalog.WIDE[kind]:
			# Two lanes: the sim keeps the bugs of one lane apart, the other one fills the gaps.
			var side: float = LANE_OFFSET if enemies.lane[slot] == 0 else -LANE_OFFSET
			aside = across * side
		if narrow > 0.0:
			if (slot >> 1) % APART_SHARE == _turn_of:
				_push_apart(slot, at_x[slot], at_y[slot], across, aside)
			var apart: Vector2 = _apart[slot]
			apart += (_apart_to[slot] - apart) * settle
			_apart[slot] = apart
			aside += apart
		var origin: Vector3 = Vector3(
			x + aside.x - RoomSpace.HALF.x, height, y + aside.y - RoomSpace.HALF.y
		)
		_seen_at[slot] = origin
		_offset[slot] = origin - Vector3(x, 0.0, y)
		if slot == front and not boss:
			origin += eye * FRONT_LIFT
		# Turned about the vertical axis and scaled, written out.
		var basis: Basis = Basis(
			Vector3(across.x, 0.0, across.y) * size,
			Vector3(0.0, size, 0.0),
			Vector3(-across.y, 0.0, across.x) * size
		)
		if rolled:
			# About the middle of the ball, not about the floor.
			basis *= Basis(Vector3.RIGHT, float(tick + slot) * ROLL_SPEED)
			origin += (Vector3.UP * size - basis * Vector3.UP) * 0.24
		if boss and not Juice.reduced_motion:
			var age: float = float(tick - born[slot]) + alpha
			origin.y += _drop_height(age)
			basis = basis.scaled(_landing(age))
		var stand: Transform3D = Transform3D(basis, origin)
		_pose[slot] = stand
		multi.set_instance_transform(used, stand)
		var since_hit: float = float(tick - hit[slot])
		var flash: float = clampf(1.0 - since_hit / FLASH_TICKS, 0.0, 1.0)
		flash *= EnemyModels.FLASH_OF_KIND[kind] * flashes
		var held: bool = stun[slot] > 0
		var slowed: bool = slow[slot] > 0
		var pace: float = EnemyCatalog.SPEED[kind] * (0.5 if slowed else 1.0)
		if dash[slot] > 0:
			pace *= 2.0
		var chill: float = 0.0
		if held:
			pace = 0.0
			chill = 1.6
		elif slowed:
			chill = 0.35 if boss else 0.9
		if champion:
			chill += 2.0
		if wet_until[slot] > tick:
			chill += 4.0
		var look: Color = Color(_phase(slot), flash, pace, chill)
		_look[slot] = look
		multi.set_instance_custom_data(used, look)
		_used[mesh_slot] = used + 1
		if boss:
			_bar(
				Vector3(origin.x, EnemyModels.BAR_HEIGHT[kind], origin.z),
				BAR_BOSS_SIZE,
				hp[slot] / max_hp[slot]
			)
			continue
		if since_hit < BAR_TICKS:
			_hurt(enemies, slot, origin)
	_draw_gone(delta)
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]
	_draw_cell_bars()
	_bars.visible_instance_count = _bar_count


## A bug that was hit a moment ago shows its health once it lost a good part of it.
func _hurt(enemies: TdEnemies, slot: int, at: Vector3) -> void:
	var share: float = enemies.hp[slot] / enemies.max_hp[slot]
	if share >= (BAR_FROM_CHAMPION if enemies.elite[slot] != 0 else BAR_FROM):
		return
	var left: float = BAR_TICKS - float(enemies.tick - enemies.hit_tick[slot])
	_add_to_cell(enemies, slot, at, clampf(left / 8.0, 0.0, 1.0))


## Where in its step a bug is. The fraction says to the shader if it is a light or a dark one.
func _phase(slot: int) -> float:
	var light: bool = _place[slot] == 1 or _place[slot] == 2
	return float(slot % 97) * 2.0 + (0.7 if light else 0.2)


## How full the cell of a bug is, 0 with room around it and 1 in a crowd. It follows slowly, so
## nobody jumps in size at the edge of a cell. The first bug always keeps its full size.
func _crowding(cell_x: int, cell_y: int, slot: int, share: float) -> float:
	var wanted: float = 0.0
	if cell_x >= 0 and cell_y >= 0 and cell_x < TdGrid.WIDTH and cell_y < TdGrid.HEIGHT:
		var index: int = cell_y * TdGrid.WIDTH + cell_x
		if (slot & 1) == _half:
			_crowd[index] += 1
			_next[slot] = _first[index]
			_first[index] = slot
		if slot != front:
			wanted = clampf(
				(float(_crowd_last[index]) - CROWD_FROM) / (CROWD_FULL - CROWD_FROM), 0.0, 1.0
			)
	var now: float = _narrow[slot]
	now += (wanted - now) * share
	_narrow[slot] = now
	return now


## Where a bug has to stand so that the others in its cell do not hide it. The chains and the places
## are those of the last frame: a slot that is gone since does no harm for one step.
func _push_apart(slot: int, x: float, y: float, across: Vector2, aside: Vector2) -> void:
	var here: Vector3 = _seen_at[slot]
	var push: Vector2 = _apart_to[slot] * 0.9
	var cell: Vector2i = Vector2i(floori(x), floori(y))
	if not TdGrid.in_bounds(cell):
		return
	var other: int = _first_last[TdGrid.index_of(cell)]
	var met: int = 0
	while other >= 0 and met < APART_MOST:
		met += 1
		if other != slot:
			var there: Vector3 = _seen_at[other]
			var away: Vector2 = Vector2(here.x - there.x, here.z - there.z)
			var far: float = away.length()
			if far < 0.01:
				# Two in one place: the slot decides who goes ahead.
				away = Vector2(-across.y, across.x) * (0.01 if slot > other else -0.01)
				far = 0.01
			if far < APART:
				push += away * ((APART - far) / far * 0.5)
		other = _next_last[other]
	# Kept on the way: aside is where it walks without the push.
	var side: float = across.dot(aside)
	var along: Vector2 = Vector2(-across.y, across.x)
	var sideways: float = clampf(across.dot(push) + side, -APART_SIDE, APART_SIDE) - side
	var ahead: float = clampf(along.dot(push), -APART_ALONG, APART_ALONG)
	_apart_to[slot] = across * sideways + along * ahead


## A bug popped here. It stays for a blink, pressed flat; a boss swells up first.
func gone(kind: int, at: Vector3) -> void:
	if Juice.reduced_motion or _gone_kind.size() >= GONE_CAPACITY:
		return
	var yaw: float = 0.0
	var best: float = 1.0
	for slot: int in _seen_at.size():
		var away: float = Vector2(_seen_at[slot].x - at.x, _seen_at[slot].z - at.z).length()
		if away < best and slot < _yaw.size():
			best = away
			yaw = _yaw[slot]
	_gone_kind.append(kind)
	_gone_left.append(BOSS_GONE_SECONDS if EnemyCatalog.is_boss(kind) else GONE_SECONDS)
	var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3.ONE * EnemyModels.DRAW_SCALE[kind])
	_gone_at.append(Transform3D(basis, Vector3(at.x, EnemyModels.DRAW_HEIGHT[kind], at.z)))


func _draw_gone(delta: float) -> void:
	for index: int in range(_gone_kind.size() - 1, -1, -1):
		_gone_left[index] -= delta
		if _gone_left[index] <= 0.0:
			_gone_kind.remove_at(index)
			_gone_left.remove_at(index)
			_gone_at.remove_at(index)
			continue
		var kind: int = _gone_kind[index]
		var mesh_slot: int = MESH_OF_KIND[kind]
		var used: int = _used[mesh_slot]
		if used >= _multis[mesh_slot].instance_count:
			continue
		var place: Transform3D = _gone_at[index]
		var stretch: Vector3
		if EnemyCatalog.is_boss(kind):
			var t: float = 1.0 - _gone_left[index] / BOSS_GONE_SECONDS
			var swell: float = 1.0 + 0.34 * t * t
			stretch = Vector3(swell, swell * (1.0 + 0.06 * sin(t * 20.0) * t), swell)
		else:
			var t: float = 1.0 - _gone_left[index] / GONE_SECONDS
			stretch = Vector3(1.0 + 0.4 * t, 1.0 - 0.72 * t, 1.0 + 0.4 * t)
		place.basis = place.basis * Basis.from_scale(stretch)
		_multis[mesh_slot].set_instance_transform(used, place)
		var white: float = 0.85 * FramePacing.flash
		_multis[mesh_slot].set_instance_custom_data(used, Color(0.0, white, 0.0, 0.0))
		_used[mesh_slot] = used + 1


## A boss falls onto the rug and presses itself flat as it lands.
static func _drop_height(age: float) -> float:
	var left: float = clampf(1.0 - age / BOSS_DROP_TICKS, 0.0, 1.0)
	return BOSS_DROP * (1.0 - (1.0 - left) * (1.0 - left)) * left


static func _landing(age: float) -> Vector3:
	var after: float = age - BOSS_DROP_TICKS
	if after < 0.0:
		return Vector3(0.92, 1.12, 0.92)
	var ring: float = exp(-after * 0.16) * cos(after * 0.55) * 0.34
	return Vector3(1.0 + ring * 0.6, 1.0 - ring, 1.0 + ring * 0.6)


func _add_model(mesh: ArrayMesh, capacity: int, dark: bool = false) -> void:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = capacity
	for index: int in multi.instance_count:
		# Neighbours in a crowd differ a little in tone.
		var tone: float = 0.9 + float((index * 7) % 5) * 0.06
		multi.set_instance_color(index, Color(tone, tone, tone))
	multi.visible_instance_count = 0
	_multis.append(multi)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = GameMaterials.enemy(capacity == BOSS_CAPACITY, dark)
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


func _add_to_cell(enemies: TdEnemies, slot: int, origin: Vector3, shown: float) -> void:
	var cell_x: int = clampi(floori(enemies.x[slot]), 0, TdGrid.WIDTH - 1)
	var cell_y: int = clampi(floori(enemies.y[slot]), 0, TdGrid.HEIGHT - 1)
	var cell: int = cell_y * TdGrid.WIDTH + cell_x
	if _cell_bugs[cell] == 0:
		_cell_hp[cell] = 0.0
		_cell_max[cell] = 0.0
		_cell_x[cell] = 0.0
		_cell_y[cell] = 0.0
		_cell_z[cell] = 0.0
		_cell_show[cell] = 0.0
	_cell_bugs[cell] += 1
	_cell_hp[cell] += enemies.hp[slot]
	_cell_max[cell] += enemies.max_hp[slot]
	_cell_x[cell] += origin.x
	_cell_z[cell] += origin.z
	_cell_y[cell] = maxf(_cell_y[cell], EnemyModels.BAR_HEIGHT[enemies.kind[slot]])
	_cell_show[cell] = maxf(_cell_show[cell], shown)


func _draw_cell_bars() -> void:
	for cell: int in TdGrid.SIZE:
		var bugs: int = _cell_bugs[cell]
		if bugs == 0 or _cell_show[cell] <= 0.0:
			continue
		var share: float = _cell_hp[cell] / maxf(_cell_max[cell], 0.001)
		if share >= 0.995:
			continue
		var middle: Vector3 = Vector3(
			_cell_x[cell] / float(bugs), _cell_y[cell], _cell_z[cell] / float(bugs)
		)
		_bar(middle, BAR_SIZE if bugs < 3 else BAR_CROWD_SIZE, share, _cell_show[cell])


func _bar(at: Vector3, size: float, share: float, solid: float = 1.0) -> void:
	if _bar_count >= BAR_CAPACITY or share >= 0.995:
		return
	_bars.set_instance_transform(_bar_count, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	_bars.set_instance_custom_data(_bar_count, Color(share, solid, 0.0, 0.0))
	_bar_count += 1
