class_name GroundLayer
extends Node3D
## What toys leave on the way of the bugs: lumps of clay, the trains, the light of the
## magnifying glasses and the flames on burning bugs. One MultiMesh each.

const LUMPS: int = 80
const TRAINS: int = 24
const RAYS: int = 40
const RAY_HEIGHT: float = RoomSpace.BRICK_HEIGHT + 0.85

var _lumps: Array[MultiMesh] = [MultiMesh.new(), MultiMesh.new()]
var _trains: Array[MultiMesh] = [MultiMesh.new(), MultiMesh.new(), MultiMesh.new()]
var _rays: MultiMesh = MultiMesh.new()
var _flames: MultiMesh = MultiMesh.new()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _time: float = 0.0


func _ready() -> void:
	for branch: int in 2:
		_add(_lumps[branch], LateToyModels.lump(branch == 1), LUMPS, GameMaterials.plastic())
	for branch: int in 3:
		_add(_trains[branch], LateToyModels.train(branch), TRAINS, GameMaterials.plastic())
	var light: StandardMaterial3D = StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.vertex_color_use_as_albedo = true
	light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var beam: BoxMesh = BoxMesh.new()
	beam.size = Vector3.ONE
	_add(_rays, beam, RAYS, light)
	_add(_flames, LateToyModels.flame(), TdFire.CAPACITY, light)
	_yaw.resize(TRAINS)


func update(combat: TdCombat, alpha: float) -> void:
	_time = float(combat.wave_ticks) / 30.0
	_draw_lumps(combat.lumps)
	_draw_trains(combat.tracks, alpha)
	_draw_rays(combat)
	_draw_flames(combat.fire)


func lump_count() -> int:
	return _lumps[0].visible_instance_count + _lumps[1].visible_instance_count


func _draw_lumps(lumps: TdLumps) -> void:
	var used: Array[int] = [0, 0]
	for cell: int in lumps.cells:
		var look: int = 1 if lumps.branch[cell] == ToyCatalog.Branch.B else 0
		if used[look] >= LUMPS:
			continue
		var turn: Basis = Basis(Vector3.UP, float(cell) * 1.7)
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), 0.02)
		_lumps[look].set_instance_transform(used[look], Transform3D(turn, at))
		used[look] += 1
	for look: int in 2:
		_lumps[look].visible_instance_count = used[look]


func _draw_trains(tracks: TdTracks, alpha: float) -> void:
	var used: Array[int] = [0, 0, 0]
	for slot: int in mini(tracks.count, TRAINS):
		var look: int = tracks.branch[slot]
		var dx: float = tracks.x[slot] - tracks.prev_x[slot]
		var dy: float = tracks.y[slot] - tracks.prev_y[slot]
		if dx != 0.0 or dy != 0.0:
			_yaw[slot] = atan2(dx, dy)
		var at: Vector3 = RoomSpace.world(
			lerpf(tracks.prev_x[slot], tracks.x[slot], alpha),
			lerpf(tracks.prev_y[slot], tracks.y[slot], alpha),
			0.04 + absf(sin(_time * 20.0)) * 0.03
		)
		var turn: Basis = Basis(Vector3.UP, _yaw[slot])
		_trains[look].set_instance_transform(used[look], Transform3D(turn, at))
		used[look] += 1
	for look: int in 3:
		_trains[look].visible_instance_count = used[look]


## A beam per lit bug, wide and white when it is hot.
func _draw_rays(combat: TdCombat) -> void:
	var used: int = 0
	for tower: TdTower in combat.towers:
		for ray: int in tower.lit.size():
			if used >= RAYS or tower.stunned > 0 or not combat.is_lit(tower, ray):
				continue
			var from: Vector3 = RoomSpace.cell_center(tower.cell, RAY_HEIGHT)
			var bug: Vector3 = combat.bug_at(tower.lit[ray])
			var to: Vector3 = RoomSpace.world(bug.x, bug.y, 0.2 + bug.z)
			var way: Vector3 = to - from
			var wide: float = 0.04 + tower.heat * 0.13
			var turn: Basis = Basis.looking_at(way, Vector3.UP)
			turn = turn.scaled_local(Vector3(wide, wide, way.length()))
			_rays.set_instance_transform(used, Transform3D(turn, (from + to) * 0.5))
			var tone: Color = Color("ffd94a").lerp(Color("fff4d0"), tower.heat)
			_rays.set_instance_color(used, Color(tone, 0.45 + 0.45 * tower.heat))
			used += 1
	_rays.visible_instance_count = used


func _draw_flames(fire: TdFire) -> void:
	for slot: int in fire.count:
		var flicker: float = 0.85 + 0.25 * sin(_time * 17.0 + float(slot) * 2.0)
		var turn: Basis = Basis(Vector3.UP, float(slot)).scaled(Vector3(1.0, flicker, 1.0))
		var at: Vector3 = RoomSpace.world(fire.x[slot], fire.y[slot], 0.25)
		_flames.set_instance_transform(slot, Transform3D(turn, at))
	_flames.visible_instance_count = fire.count


func _add(multi: MultiMesh, mesh: Mesh, capacity: int, material: Material) -> void:
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = capacity
	for index: int in capacity:
		multi.set_instance_color(index, Color.WHITE)
	multi.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
