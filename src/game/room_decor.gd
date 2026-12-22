class_name RoomDecor
extends RefCounted
## Builds the scenery of a room (the kitchen is in KitchenDecor). The bedroom has floor
## boards, the rug, the bed the bugs come from under, the wall with the door gap, the toy
## box they are after and loose toys.

const RUG_HALF: Vector2 = Vector2(6.45, 8.45)
const TRIM: Color = Color("f6f1e7")
const BLANKET: Color = Color("5b7fd6")
const BLANKET_STRIPE: Color = Color("f4d35e")
const CHEST: Color = Color("d9342b")
const DOOR: Color = Color("f2e3c6")
const DOOR_Z: float = -3.0
## Names of the gap under the bedroom door and of the shut door that fills it.
const DOOR_GAP: StringName = &"DoorGap"
const DOOR_SHUT: StringName = &"DoorShut"
## The entry of the bedroom that comes through the door.
const DOOR_ENTRY: int = 1


static func build(parent: Node3D, room: int = RoomCatalog.Room.BEDROOM) -> void:
	RoomDressing.add(parent, room)
	RoomBackdrop.build(parent, room)
	match room:
		RoomCatalog.Room.KITCHEN:
			KitchenDecor.build(parent)
			return
		RoomCatalog.Room.BATHROOM:
			BathroomDecor.build(parent)
			return
		RoomCatalog.Room.ATTIC:
			AtticDecor.build(parent)
			return
		RoomCatalog.Room.GARDEN:
			GardenDecor.build(parent)
			return
	add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.wood())
	add_plane(parent, RUG_HALF * 2.0, 0.006, GameMaterials.rug())
	add(parent, _fringe(), GameMaterials.matte())
	# The bed and the wall cast no shadow: it would lie as a dark band over the rug.
	for mesh: Mesh in [_bed(), _wall()]:
		var big: MeshInstance3D = add(parent, mesh, GameMaterials.matte())
		big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(parent, _toy_box(), GameMaterials.plastic())
	add(parent, _loose_toys(), GameMaterials.plastic())
	var dark: MeshInstance3D = add(parent, _darkness(), dark_material())
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The door stays shut until bugs come through it: a black slot under the top bar read as
	# an entry before there was one. RoomView opens it with the entry.
	var gap: MeshInstance3D = add(parent, _door_gap(Color.WHITE), dark_material())
	gap.name = DOOR_GAP
	gap.visible = false
	gap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shut: MeshInstance3D = add(parent, _door_gap(DOOR.darkened(0.12)), GameMaterials.matte())
	shut.name = DOOR_SHUT
	shut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func add(parent: Node3D, mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func add_plane(parent: Node3D, size: Vector2, height: float, material: Material) -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = size
	var instance: MeshInstance3D = add(parent, plane, material)
	instance.position.y = height
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func dark_material() -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color("140f1f")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material


## Tassels on the two short ends of the rug.
static func _fringe() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var cream: Color = Color("efe2c4")
	kit.finish(MeshKit.Finish.CLOTH)
	var count: int = 44
	for index: int in count:
		var x: float = lerpf(-RUG_HALF.x + 0.1, RUG_HALF.x - 0.1, float(index) / float(count - 1))
		var sway: float = sin(float(index) * 2.3) * 0.05
		for side: float in [-1.0, 1.0]:
			kit.box(
				Vector3(x + sway, 0.012, side * (RUG_HALF.y + 0.2)),
				Vector3(0.07, 0.02, 0.42),
				cream.darkened(0.08 if index % 2 == 0 else 0.0)
			)
	return kit.commit()


static func _bed() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var wood: Color = Color("94603a")
	var front: float = -RUG_HALF.y - 0.75
	var depth: float = 9.0
	var mid_z: float = front - depth * 0.5
	kit.finish(MeshKit.Finish.WOOD)
	for x: float in [-9.6, 5.6]:
		kit.cylinder(Vector3(x, 0.65, front - 0.25), 0.34, 1.3, wood, 14, 0.42)
	kit.box(Vector3(-2.0, 1.45, mid_z), Vector3(16.2, 0.4, depth), wood)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(Vector3(-2.0, 2.0, mid_z), Vector3(15.8, 0.8, depth - 0.2), Color("fdf6ea"))
	# The blanket lies in soft hills and falls over the edge in folds. In the middle it is
	# pulled up: there the ants march out of the dark.
	var shape: Callable = func(u: float, v: float) -> Vector3:
		var x: float = lerpf(-10.2, 6.3, u)
		var lifted: float = smoothstep(2.6, 1.5, absf(x + 0.5))
		var low: float = lerpf(0.72 + 0.09 * sin(x * 1.7), 1.86, lifted)
		var fold: float = 0.14 * sin(x * 2.9) + 0.06 * sin(x * 6.1 + 1.0)
		if v < 0.6:
			var way: float = v / 0.6
			var hill: float = 0.16 * sin(x * 0.8 + way * 5.0) * sin(way * 7.0 + x * 0.3)
			return Vector3(x, 2.68 + hill * (1.0 - way * way), lerpf(front - 6.4, front - 0.3, way))
		var fall: float = (v - 0.6) / 0.4
		var bend: float = minf(fall * 3.0, 1.0)
		var out: float = front - 0.3 + 0.5 * sin(bend * PI * 0.5) + fold * fall
		return Vector3(
			x, 2.68 - 0.4 * bend * bend - (2.28 - low) * maxf(fall - 0.12, 0.0) / 0.88, out
		)
	var paint: Callable = func(u: float, v: float) -> Color:
		if v > 0.955:
			return BLANKET_STRIPE
		var patch: int = int(floorf(u * 11.0)) + int(floorf(v * 6.0))
		var tone: Color = BLANKET if patch % 2 == 0 else BLANKET.lightened(0.16)
		return tone.lerp(Color("e8735a"), 0.75) if patch % 5 == 3 else tone
	kit.sheet(99, 44, Vector3(0.0, 0.7, 0.7), shape, paint)
	kit.box(Vector3(-2.0, 2.74, front - 6.7), Vector3(16.3, 0.34, 1.3), Color("fdf6ea"))
	return kit.commit()


## Shadow under the bed.
static func _darkness() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -RUG_HALF.y - 0.95
	kit.box(Vector3(-2.0, 0.62, front - 4.0), Vector3(15.6, 1.24, 8.0), Color.WHITE)
	return kit.commit()


## The gap under the door: dark while it is open, the color of the door while it is shut.
static func _door_gap(color: Color) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.box(Vector3(-RUG_HALF.x - 1.36, 0.14, DOOR_Z), Vector3(0.3, 0.28, 2.3), color)
	return kit.commit()


## The foot of the wall and the door, as high as a house for a toy. The gap under it is where
## bugs come in. The wall itself is in RoomBackdrop.
static func _wall() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var x: float = -RUG_HALF.x - 1.35
	var door_z: float = DOOR_Z
	kit.box(Vector3(x - 0.02, 0.35, door_z - 9.1), Vector3(0.16, 0.7, 15.4), TRIM)
	kit.box(Vector3(x - 0.02, 0.35, door_z + 13.1), Vector3(0.16, 0.7, 23.4), TRIM)
	kit.box(Vector3(x - 0.15, 4.0, door_z), Vector3(0.16, 7.4, 2.4), DOOR)
	for row: int in 2:
		for side: float in [-0.52, 0.52]:
			var high: float = 2.2 if row == 0 else 2.9
			var y: float = 1.75 if row == 0 else 4.75
			var middle: Vector3 = Vector3(x - 0.06, y, door_z + side)
			kit.box(middle, Vector3(0.06, high, 0.8), Color("e4d2b0"))
			kit.box(middle + Vector3(0.03, 0.0, 0.0), Vector3(0.05, high - 0.3, 0.52), DOOR)
	for side: float in [-1.36, 1.36]:
		kit.box(Vector3(x - 0.05, 3.95, door_z + side), Vector3(0.26, 7.9, 0.32), TRIM)
	kit.box(Vector3(x - 0.05, 7.9, door_z), Vector3(0.3, 0.4, 3.3), TRIM)
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(Vector3(x + 0.12, 3.55, door_z + 0.95), Vector3.ONE * 0.2, GameColors.GOLD, 12, 8)
	return kit.commit()


static func _toy_box() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var center: Vector3 = (
		RoomSpace.cell_center(RoomCatalog.goal(RoomCatalog.Room.BEDROOM)) + Vector3(0.0, 0.0, 0.42)
	)
	var wide: float = 1.9
	var deep: float = 1.25
	var high: float = 0.62
	var yellow: Color = GameColors.GOLD
	kit.box(center + Vector3(0.0, 0.04, 0.0), Vector3(wide, 0.08, deep), CHEST.darkened(0.3))
	kit.box(center + Vector3(0.0, high * 0.5, deep * 0.5), Vector3(wide, high, 0.1), CHEST)
	kit.box(center + Vector3(-wide * 0.5, high * 0.5, 0.0), Vector3(0.1, high, deep), CHEST)
	kit.box(center + Vector3(wide * 0.5, high * 0.5, 0.0), Vector3(0.1, high, deep), CHEST)
	kit.box(center + Vector3(-0.62, 0.2, -deep * 0.5), Vector3(0.66, 0.4, 0.1), CHEST)
	kit.box(center + Vector3(0.62, 0.2, -deep * 0.5), Vector3(0.66, 0.4, 0.1), CHEST)
	for x: float in [-wide * 0.5, wide * 0.5]:
		for z: float in [-deep * 0.5, deep * 0.5]:
			kit.box(center + Vector3(x, high * 0.5, z), Vector3(0.16, high + 0.06, 0.16), yellow)
	# The open lid leans back, with a star on it.
	var lean: Basis = Basis(Vector3.RIGHT, 1.15)
	var hinge: Vector3 = center + Vector3(0.0, high, deep * 0.5 + 0.05)
	kit.box(hinge + lean * Vector3(0.0, 0.0, 0.6), Vector3(wide + 0.1, 0.1, 1.2), CHEST, lean)
	kit.cylinder(hinge + lean * Vector3(0.0, -0.07, 0.6), 0.34, 0.04, yellow, 5, -1.0, lean)
	# Toys peeking out.
	kit.ball(center + Vector3(-0.5, 0.5, 0.2), Vector3.ONE * 0.3, Color("2f7fe6"), 12, 7)
	kit.ball(center + Vector3(0.45, 0.52, 0.25), Vector3.ONE * 0.26, Color("c98f5a"), 10, 6)
	kit.ball(center + Vector3(0.28, 0.76, 0.25), Vector3.ONE * 0.1, Color("c98f5a"), 8, 5)
	kit.ball(center + Vector3(0.62, 0.76, 0.25), Vector3.ONE * 0.1, Color("c98f5a"), 8, 5)
	kit.box(center + Vector3(0.0, 0.5, 0.35), Vector3(0.34, 0.34, 0.34), Color("3dba5c"))
	return kit.commit()


## Things left lying around the rug.
static func _loose_toys() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var spots: Array[Vector3] = [
		Vector3(7.7, 0.0, 2.4),
		Vector3(8.6, 0.0, -4.6),
		Vector3(7.5, 0.0, -6.3),
		Vector3(-7.1, 0.0, 5.6),
		Vector3(8.9, 0.0, 6.2),
		Vector3(-7.0, 0.0, 9.6),
		Vector3(4.6, 0.0, 10.2),
	]
	for index: int in spots.size():
		var at: Vector3 = spots[index]
		var color: Color = GameColors.brick(index)
		var spin: Basis = Basis(Vector3.UP, float(index) * 1.3)
		match index % 3:
			0:
				kit.box(at + Vector3(0.0, 0.28, 0.0), Vector3(1.0, 0.56, 0.5), color, spin)
				for stud: float in [-0.25, 0.25]:
					kit.cylinder(at + spin * Vector3(stud, 0.6, 0.0), 0.15, 0.1, color, 10)
			1:
				kit.ball(at + Vector3(0.0, 0.45, 0.0), Vector3.ONE * 0.45, color, 14, 8)
				kit.ball(
					at + Vector3(0.0, 0.45, 0.0), Vector3(0.46, 0.14, 0.46), Color.WHITE, 14, 4
				)
			_:
				kit.box(at + Vector3(0.0, 0.3, 0.0), Vector3(0.6, 0.6, 0.6), TRIM, spin)
				kit.box(at + Vector3(0.0, 0.3, 0.0), Vector3(0.62, 0.4, 0.4), color, spin)
				kit.box(at + Vector3(0.0, 0.3, 0.0), Vector3(0.4, 0.62, 0.4), color, spin)
	# Crayons.
	var crayons: Array[Color] = [Color("e5383b"), Color("2f7fe6"), Color("3dba5c")]
	for index: int in crayons.size():
		var lay: Basis = (
			Basis(Vector3.UP, 0.5 + float(index) * 0.5) * Basis(Vector3.RIGHT, PI * 0.5)
		)
		var at: Vector3 = Vector3(7.4 + float(index) * 0.5, 0.07, 8.0 + float(index) * 0.45)
		kit.cylinder(at, 0.07, 0.9, crayons[index], 8, -1.0, lay)
		kit.cylinder(at + lay * Vector3(0.0, 0.53, 0.0), 0.07, 0.16, crayons[index], 8, 0.0, lay)
	return kit.commit()
