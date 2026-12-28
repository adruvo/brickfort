class_name RoomDecor
extends RefCounted
## Builds the scenery of a room: every room has a file of its own, this one holds what they share.
## The rug, the entries and the box stand where the rules put them, everything else is scenery off
## the rug. In landscape -x is the top of the screen and +z the left, in portrait -z is the top.

const RUG_HALF: Vector2 = Vector2(6.45, 8.45)
const DOOR_Z: float = -3.0
## Names of the gap under the bedroom door and of the shut door that fills it.
const DOOR_GAP: StringName = &"DoorGap"
const DOOR_SHUT: StringName = &"DoorShut"
## The entry of the bedroom that comes through the door.
const DOOR_ENTRY: int = 1
## The big walls hang under this node. During a run in landscape the camera stands higher, so they
## go down by SINK of the room: windows and shelves then stand right behind the rug.
const WALLS: NodePath = ^"Backdrop"
const SINK: PackedFloat32Array = [2.6, 1.7, 2.3, 0.0, 0.0, 0.0]
## Things only portrait sees: it has room above the rug and two narrow strips beside it.
const TALL: NodePath = ^"DressingTall"
const DARK: Color = Color("06060a")


static func build(parent: Node3D, room: int = RoomCatalog.Room.BEDROOM) -> void:
	var walls: Node3D = Node3D.new()
	walls.name = String(WALLS)
	parent.add_child(walls)
	var tall: Node3D = Node3D.new()
	tall.name = String(TALL)
	parent.add_child(tall)
	match room:
		RoomCatalog.Room.KITCHEN:
			KitchenDecor.build(parent, walls, tall)
		RoomCatalog.Room.BATHROOM:
			BathroomDecor.build(parent, walls, tall)
		RoomCatalog.Room.ATTIC:
			AtticDecor.build(parent, walls, tall)
		RoomCatalog.Room.GARDEN:
			GardenDecor.build(parent, walls, tall)
		RoomCatalog.Room.CELLAR:
			CellarDecor.build(parent, walls, tall)
		_:
			BedroomDecor.build(parent, walls, tall)


## Fits walls and things to the view: a run in landscape, a run in portrait, or the menu.
static func suit(parent: Node3D, room: int, portrait: bool, low: bool) -> void:
	var walls: Node3D = parent.get_node_or_null(WALLS)
	if walls != null:
		walls.position.y = -SINK[room] if low else 0.0
	var tall: Node3D = parent.get_node_or_null(TALL)
	if tall != null:
		tall.visible = portrait


static func add(
	parent: Node3D, mesh: Mesh, material: Material, shadow: bool = true
) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	if not shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


## The floor of the room and the rug on it (ground.gdshader, rug.gdshader).
static func floors(parent: Node3D, ground: Dictionary, rug: Dictionary) -> void:
	add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.ground(ground))
	add_plane(parent, RUG_HALF * 2.0, 0.012, GameMaterials.rug(rug))


static func add_plane(parent: Node3D, size: Vector2, height: float, material: Material) -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = size
	var instance: MeshInstance3D = add(parent, plane, material, false)
	instance.position.y = height


## The holes the bugs come out of.
static func add_dark(parent: Node3D, kit: MeshKit) -> MeshInstance3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = DARK
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return add(parent, kit.commit(), material, false)


## Where the box stands.
static func goal(room: int) -> Vector3:
	return RoomSpace.cell_center(RoomCatalog.goal(room)) + Vector3(0.0, 0.0, 0.42)


static func entry(room: int, index: int) -> Vector3:
	return RoomSpace.cell_center(RoomCatalog.entries(room)[index])
