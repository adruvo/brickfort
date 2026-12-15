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
## Small bugs show their health only this long after a hit, so a crowd stays readable.
const BAR_TICKS: float = 18.0
## Kinds that take many hits and keep their health bar.
const TOUGH: Array[bool] = [
	false,
	false,
	true,
	true,
	false,
	true,
	false,
	false,
	false,
	true,
	true,
	false,
	true,
	true,
	true,
	true,
	false,
	true,
	false,
	true,
	false,
	true,
]
const MAX_BOW: float = 1.5
const CHAMPION_SIZE: float = 1.35
## Sideways distance of a wide bug from the middle of the path, in cells.
const LANE_OFFSET: float = 0.22
const BAR_SIZE: float = 1.0
const BAR_CROWD_SIZE: float = 1.35
const BAR_BOSS_SIZE: float = 2.4

var _multis: Array[MultiMesh] = []
var _bars: MultiMesh = MultiMesh.new()
var _used: PackedInt32Array = PackedInt32Array()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _yaw_born: PackedInt32Array = PackedInt32Array()
## How many cells a thrown bug had to fly when it took off, 0 for who walks.
var _flight: PackedFloat32Array = PackedFloat32Array()
var _bar_count: int = 0
## Health of the bugs per cell, for the shared bars.
var _cell_hp: PackedFloat32Array = PackedFloat32Array()
var _cell_max: PackedFloat32Array = PackedFloat32Array()
var _cell_x: PackedFloat32Array = PackedFloat32Array()
var _cell_z: PackedFloat32Array = PackedFloat32Array()
var _cell_y: PackedFloat32Array = PackedFloat32Array()
var _cell_bugs: PackedInt32Array = PackedInt32Array()
var _cell_show: PackedByteArray = PackedByteArray()


func _ready() -> void:
	for kind: int in MESH_KINDS:
		_add_model(
			EnemyModels.mesh(kind), BOSS_CAPACITY if EnemyCatalog.is_boss(kind) else CAPACITY
		)
	_add_model(EnemyModels.bare_snail(), CAPACITY)
	_add_model(EnemyModels.rolled_woodlouse(), CAPACITY)
	_used.resize(_multis.size())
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
	quad.size = Vector2(0.56, 0.1)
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
		_flight.resize(enemies.count)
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
		elif (dx != 0.0 or dy != 0.0) and enemies.push_left[slot] <= 0.0:
			yaw = lerp_angle(yaw, atan2(dx, dy), turn)
		_yaw[slot] = yaw
		# A small fixed offset per enemy so a line of ants is not one ant wide.
		var wiggle: float = float((slot * 37) % 11) / 11.0 - 0.5
		var wiggle2: float = float((slot * 53) % 7) / 7.0 - 0.5
		var size: float = EnemyModels.DRAW_SCALE[kind]
		var champion: bool = enemies.elite[slot] != 0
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
		var aside: Vector2 = Vector2(wiggle, wiggle2) * 0.36
		if kind == EnemyCatalog.Kind.CENTI_PART:
			aside = Vector2.ZERO
		if EnemyCatalog.WIDE[kind]:
			# Two lanes: the sim keeps the bugs of one lane apart, the other one fills the gaps.
			var side: float = LANE_OFFSET if enemies.lane[slot] == 0 else -LANE_OFFSET
			aside = Vector2(cos(yaw), -sin(yaw)) * side
		var origin: Vector3 = RoomSpace.world(x + aside.x, y + aside.y, height)
		var basis: Basis = Basis(Vector3.UP, yaw)
		if rolled:
			# About the middle of the ball, not about the floor.
			basis *= Basis(Vector3.RIGHT, float(enemies.tick + slot) * ROLL_SPEED)
			origin += (Vector3.UP - basis * Vector3.UP) * 0.24 * size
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
			chill = 0.35 if EnemyCatalog.is_boss(kind) else 0.9
		if champion:
			chill += 2.0
		if enemies.paint.is_wet(enemies, slot):
			chill += 4.0
		multi.set_instance_custom_data(used, Color(float(slot) * 1.7, flash, pace, chill))
		_used[mesh_slot] = used + 1
		if EnemyCatalog.is_boss(kind):
			_bar(
				Vector3(origin.x, EnemyModels.BAR_HEIGHT[kind], origin.z),
				BAR_BOSS_SIZE,
				enemies.hp[slot] / enemies.max_hp[slot]
			)
			continue
		var fresh_hit: bool = since_hit < BAR_TICKS and enemies.hp[slot] < enemies.max_hp[slot]
		_add_to_cell(enemies, slot, origin, fresh_hit or TOUGH[kind] or champion)
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]
	_draw_cell_bars()
	_bars.visible_instance_count = _bar_count


func _add_model(mesh: ArrayMesh, capacity: int) -> void:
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
	instance.material_override = GameMaterials.enemy(capacity == BOSS_CAPACITY)
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


func _add_to_cell(enemies: TdEnemies, slot: int, origin: Vector3, wants_bar: bool) -> void:
	var cell_x: int = clampi(floori(enemies.x[slot]), 0, TdGrid.WIDTH - 1)
	var cell_y: int = clampi(floori(enemies.y[slot]), 0, TdGrid.HEIGHT - 1)
	var cell: int = cell_y * TdGrid.WIDTH + cell_x
	if _cell_bugs[cell] == 0:
		_cell_hp[cell] = 0.0
		_cell_max[cell] = 0.0
		_cell_x[cell] = 0.0
		_cell_y[cell] = 0.0
		_cell_z[cell] = 0.0
		_cell_show[cell] = 0
	_cell_bugs[cell] += 1
	_cell_hp[cell] += enemies.hp[slot]
	_cell_max[cell] += enemies.max_hp[slot]
	_cell_x[cell] += origin.x
	_cell_z[cell] += origin.z
	_cell_y[cell] = maxf(_cell_y[cell], EnemyModels.BAR_HEIGHT[enemies.kind[slot]])
	if wants_bar:
		_cell_show[cell] = 1


func _draw_cell_bars() -> void:
	for cell: int in TdGrid.SIZE:
		var bugs: int = _cell_bugs[cell]
		if bugs == 0 or _cell_show[cell] == 0:
			continue
		var share: float = _cell_hp[cell] / maxf(_cell_max[cell], 0.001)
		if share >= 0.995:
			continue
		var middle: Vector3 = Vector3(
			_cell_x[cell] / float(bugs), _cell_y[cell], _cell_z[cell] / float(bugs)
		)
		_bar(middle, BAR_SIZE if bugs < 3 else BAR_CROWD_SIZE, share)


func _bar(at: Vector3, size: float, share: float) -> void:
	if _bar_count >= BAR_CAPACITY or share >= 0.995:
		return
	_bars.set_instance_transform(_bar_count, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	_bars.set_instance_custom_data(_bar_count, Color(share, 0.0, 0.0, 0.0))
	_bar_count += 1
