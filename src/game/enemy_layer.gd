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
## Bugs that are hit all the time would stay white with a full flash.
const FLASH_OF_KIND: PackedFloat32Array = [
	1.0,
	1.0,
	0.35,
	0.45,
	1.0,
	0.2,
	0.8,
	0.8,
	1.0,
	0.45,
	0.2,
	0.8,
	0.45,
	0.2,
	0.4,
	0.6,
	0.6,
	0.2,
	0.8,
	0.4,
	0.8,
	0.2
]
## Bugs show their health only this long after a hit and only once they lost a good part of it:
## a crowd stays a crowd of bugs and not one of bars.
const BAR_TICKS: float = 26.0
const BAR_FROM: float = 0.7
## Champions show it from the first hit on.
const BAR_FROM_CHAMPION: float = 0.97
## Bugs that popped stay this long, pressed flat and white, before they are gone. A boss swells
## and shakes first.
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
## Dark bugs have a light rim around the dark one: they cross dark floors. On pale ones it would
## tie a crowd together like a net.
const DARK: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.ROACH,
	EnemyCatalog.Kind.LONGLEGS,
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
	for cell: int in TdGrid.SIZE:
		_crowd_last[cell] = _crowd[cell]
		_crowd[cell] = 0
	var turn: float = minf(delta * 10.0, 1.0)
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0:
			continue
		var kind: int = enemies.kind[slot]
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
		var x: float = lerpf(enemies.prev_x[slot], enemies.x[slot], alpha)
		var y: float = lerpf(enemies.prev_y[slot], enemies.y[slot], alpha)
		var dx: float = enemies.x[slot] - enemies.prev_x[slot]
		var dy: float = enemies.y[slot] - enemies.prev_y[slot]
		var yaw: float = _yaw[slot]
		if _yaw_born[slot] != enemies.born_tick[slot]:
			_yaw_born[slot] = enemies.born_tick[slot]
			yaw = atan2(dx, dy) if dx != 0.0 or dy != 0.0 else 0.0
			_narrow[slot] = 0.0
			var home: int = TdGrid.index_of(
				Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot])).clamp(
					Vector2i.ZERO, Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1)
				)
			)
			_place[slot] = _next_place[home]
			_next_place[home] = (_next_place[home] + 1) % 4
		elif (dx != 0.0 or dy != 0.0) and enemies.push_left[slot] <= 0.0:
			yaw = lerp_angle(yaw, atan2(dx, dy), turn)
		_yaw[slot] = yaw
		# A small fixed offset per enemy so a line of ants is not one ant wide.
		var wiggle: float = float((slot * 37) % 11) / 11.0 - 0.5
		var wiggle2: float = float((slot * 53) % 7) / 7.0 - 0.5
		var size: float = EnemyModels.DRAW_SCALE[kind]
		var boss: bool = _boss_of_kind[kind] != 0
		var champion: bool = enemies.elite[slot] != 0
		if not boss and kind != EnemyCatalog.Kind.CENTI_PART:
			size *= lerpf(
				1.0, _small_of_kind[kind], _crowding(enemies, slot, minf(delta * 4.0, 1.0))
			)
		if champion:
			size *= CHAMPION_SIZE
		var height: float = EnemyModels.DRAW_HEIGHT[kind]
		if height > 0.0:
			height += sin(float(enemies.tick + slot * 7) * 0.2) * 0.08
		var left: float = enemies.push_left[slot]
		_flight[slot] = maxf(_flight[slot], left) if left > 0.0 else 0.0
		if left > 0.0:
			# Thrown back: in a bow through the air, the farther the higher.
			height += sin(PI * left / _flight[slot]) * minf(_flight[slot] * 0.28, MAX_BOW)
		var file: float = FILE_OFFSET if _place[slot] % 2 == 1 else -FILE_OFFSET
		var loose: float = _loose_of_kind[kind]
		file *= loose + (1.0 - loose) * _narrow[slot]
		var aside: Vector2 = Vector2(wiggle, wiggle2) * lerpf(0.2, 0.08, _narrow[slot])
		aside += Vector2(cos(yaw), -sin(yaw)) * file
		if kind == EnemyCatalog.Kind.CENTI_PART:
			aside = Vector2.ZERO
		if EnemyCatalog.WIDE[kind]:
			# Two lanes: the sim keeps the bugs of one lane apart, the other one fills the gaps.
			var side: float = LANE_OFFSET if enemies.lane[slot] == 0 else -LANE_OFFSET
			aside = Vector2(cos(yaw), -sin(yaw)) * side
		var origin: Vector3 = RoomSpace.world(x + aside.x, y + aside.y, height)
		_seen_at[slot] = origin
		if slot == front and not boss:
			origin += eye * FRONT_LIFT
		var basis: Basis = Basis(Vector3.UP, yaw)
		if rolled:
			# About the middle of the ball, not about the floor.
			basis *= Basis(Vector3.RIGHT, float(enemies.tick + slot) * ROLL_SPEED)
			origin += (Vector3.UP - basis * Vector3.UP) * 0.24 * size
		if boss and not Juice.reduced_motion:
			var age: float = float(enemies.tick - enemies.born_tick[slot]) + alpha
			origin.y += _drop_height(age)
			basis = basis.scaled(_landing(age))
		basis = basis.scaled(Vector3.ONE * size)
		multi.set_instance_transform(used, Transform3D(basis, origin))
		var since_hit: float = float(enemies.tick - enemies.hit_tick[slot])
		var flash: float = clampf(1.0 - since_hit / FLASH_TICKS, 0.0, 1.0)
		flash *= FLASH_OF_KIND[kind] * FramePacing.flash
		var held: bool = enemies.stun_ticks[slot] > 0
		var slowed: bool = enemies.slow_ticks[slot] > 0
		var pace: float = EnemyCatalog.SPEED[kind] * (0.5 if slowed else 1.0)
		if enemies.dash_ticks[slot] > 0:
			pace *= 2.0
		var chill: float = 0.0
		if held:
			pace = 0.0
			chill = 1.6
		elif slowed:
			chill = 0.35 if boss else 0.9
		if champion:
			chill += 2.0
		if enemies.paint.is_wet(enemies, slot):
			chill += 4.0
		multi.set_instance_custom_data(used, Color(_phase(slot), flash, pace, chill))
		_used[mesh_slot] = used + 1
		if boss:
			_bar(
				Vector3(origin.x, EnemyModels.BAR_HEIGHT[kind], origin.z),
				BAR_BOSS_SIZE,
				enemies.hp[slot] / enemies.max_hp[slot]
			)
			continue
		var share: float = enemies.hp[slot] / enemies.max_hp[slot]
		var shown: float = 0.0
		if since_hit < BAR_TICKS and share < (BAR_FROM_CHAMPION if champion else BAR_FROM):
			shown = clampf((BAR_TICKS - since_hit) / 8.0, 0.0, 1.0)
		if shown > 0.0:
			_add_to_cell(enemies, slot, origin, shown)
	_draw_gone(delta)
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]
	_draw_cell_bars()
	_bars.visible_instance_count = _bar_count


## Where in its step a bug is. The fraction says to the shader if it is a light or a dark one.
func _phase(slot: int) -> float:
	var light: bool = _place[slot] == 1 or _place[slot] == 2
	return float(slot % 97) * 2.0 + (0.7 if light else 0.2)


## How full the cell of a bug is, 0 with room around it and 1 in a crowd. It follows slowly, so
## nobody jumps in size at the edge of a cell. The first bug always keeps its full size.
func _crowding(enemies: TdEnemies, slot: int, share: float) -> float:
	var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
	var wanted: float = 0.0
	if TdGrid.in_bounds(cell):
		var index: int = TdGrid.index_of(cell)
		_crowd[index] += 1
		if slot != front:
			wanted = clampf(
				(float(_crowd_last[index]) - CROWD_FROM) / (CROWD_FULL - CROWD_FROM), 0.0, 1.0
			)
	_narrow[slot] = lerpf(_narrow[slot], wanted, share)
	return _narrow[slot]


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
			var swell: float = 1.0 + 0.3 * t * t + 0.05 * sin(t * 60.0) * t
			stretch = Vector3(swell, swell * (1.0 + 0.12 * sin(t * 40.0) * t), swell)
			place.origin.x += sin(t * 90.0) * 0.07 * t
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
