class_name LateLayer
extends Node3D
## What the bugs of LateCatalog leave on the rug: the shining trail of the slug and the graves the
## sexton opens. What they do in a moment is said by a few effects.

const GRAVES: int = 48
const TRAIL: Color = Color("9fb0a2")
const LOOK_SECONDS: float = 0.2
const BACK_AGAIN: Color = Color("7fa07a")
const _SOUND: Dictionary[int, StringName] = {
	TdEvents.Kind.SNAP: &"snap",
	TdEvents.Kind.BLAST: &"bang",
	TdEvents.Kind.EATEN: &"gulp",
	TdEvents.Kind.RISEN: &"rise",
	TdEvents.Kind.SPLIT: &"splat",
	TdEvents.Kind.CREAK: &"creak",
	TdEvents.Kind.DUG: &"dig",
	TdEvents.Kind.GATHERS: &"gathers",
	TdEvents.Kind.TURNED: &"turned",
	TdEvents.Kind.DRANK: &"gulp",
	TdEvents.Kind.CRUMB: &"crumb",
}

var _graves: MultiMesh = MultiMesh.new()
var _trail: MultiMesh = MultiMesh.new()
var _wait: float = 0.0


func _ready() -> void:
	_add(_graves, LateModels.grave(), GRAVES, GameMaterials.surface())
	_add(_trail, _patch(), TdGrid.SIZE, GameMaterials.surface())


func update(enemies: TdEnemies, delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = LOOK_SECONDS
	var late: TdLate = enemies.late
	@warning_ignore("integer_division")
	var count: int = mini(late.graves.size() / TdLate.GRAVE, GRAVES)
	for index: int in count:
		var at: int = index * TdLate.GRAVE
		var place: Vector3 = RoomSpace.world(late.graves[at], late.graves[at + 1], 0.012)
		var turn: Basis = Basis(Vector3.UP, float(index) * 1.7)
		_graves.set_instance_transform(index, Transform3D(turn, place))
	_graves.visible_instance_count = count
	var wet: int = 0
	if late.has_trail:
		for cell: int in TdGrid.SIZE:
			if late.trail[cell] > enemies.tick:
				var turn: Basis = Basis(Vector3.UP, float(cell % 4) * PI * 0.5)
				var place: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), 0.022)
				_trail.set_instance_transform(wet, Transform3D(turn, place))
				wet += 1
	_trail.visible_instance_count = wet


## Shows and plays one event of TdLate.
static func show_event(fx: FxLayer, kind: int, at: Vector2, radius: float, full: float) -> void:
	if _SOUND.has(kind):
		GameSfx.play(_SOUND[kind], 0.06)
	var low: Vector3 = RoomSpace.world(at.x, at.y, 0.25)
	match kind:
		TdEvents.Kind.SNAP:
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), 0.8, Color("c9a468"), 0.3)
			fx.burst(low, Color("cdbb94"), 7, 2.6)
		TdEvents.Kind.BLAST:
			fx.ring(RoomSpace.world(at.x, at.y, 0.5), radius, Color("c96a3a"), 0.55)
			fx.hit(RoomSpace.world(at.x, at.y, 0.6), 1.1, Color("b9b2a4"), FxLayer.Hit.CLOUD, 0.7)
		TdEvents.Kind.EATEN:
			fx.burst(low, Color("8a8452"), roundi(8.0 * full), 1.8)
		TdEvents.Kind.RISEN:
			fx.ring(RoomSpace.world(at.x, at.y, 0.06), 0.7, BACK_AGAIN, 0.5)
			fx.burst(low, Color("4d3f33"), 9, 2.2)
		TdEvents.Kind.SPLIT:
			fx.ring(RoomSpace.world(at.x, at.y, 0.1), 1.6, Color("8f3a26"), 0.5)
			fx.burst(low, Color("7a3422"), 16, 3.0)
		TdEvents.Kind.CREAK:
			fx.ring(RoomSpace.world(at.x, at.y, 0.4), 4.0, Color("cfc3a4"), 0.6)
			fx.number(RoomSpace.world(at.x, at.y, 2.4), "!", Color("bd4e42"), true)
		TdEvents.Kind.TURNED:
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), 1.5, Color("e8c777"), 0.6)
			fx.burst(low, Color("dcc292"), 14, 2.8)
			fx.number(RoomSpace.world(at.x, at.y, 2.2), "x3", Color("e8c777"), true)
		TdEvents.Kind.CRUMB:
			fx.burst(low, WhimLayer.CRUMB, roundi(4.0 * full), 1.5)
		TdEvents.Kind.DRANK:
			fx.ring(RoomSpace.world(at.x, at.y, 0.9), 0.8, Color("8f3a26"), 0.6)
			fx.number(RoomSpace.world(at.x, at.y, 1.7), "zzz", Color("c9c2b2"))
		TdEvents.Kind.DUG:
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), 1.3, Color("8d7657"), 0.5)
			fx.burst(low, Color("5b4633"), 18, 3.2)


func _add(many: MultiMesh, mesh: Mesh, count: int, material: Material) -> void:
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = count
	many.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = many
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-8.0, -1.0, -10.0), Vector3(16.0, 3.0, 20.0))
	add_child(instance)


## Slime on one cell: flat drops that run into each other.
static func _patch() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	for drop: int in 6:
		var a: float = float(drop) * 2.4
		var far: float = 0.06 * float(drop)
		var size: float = 0.26 - 0.025 * float(drop)
		var at: Vector3 = Vector3(cos(a) * far, 0.0, sin(a) * far)
		kit.ball(at, Vector3(size, 0.012, size * 0.8), TRAIL.darkened(0.25), 12, 4)
	return kit.commit()
