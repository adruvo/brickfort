class_name KitchenDecor
extends RefCounted
## Builds the kitchen around the picnic blanket: the tiled floor, the fridge the bugs come
## out from under, the cupboards with the hole in the skirting board, the oven, a picnic
## basket as the toy box and the breakfast that fell on the floor.

const HALF: Vector2 = RoomDecor.RUG_HALF
const CUPBOARD: Color = Color("f3ead6")
const DOOR: Color = Color("8fc1b5")
const COUNTER: Color = Color("b97a48")
const FRIDGE: Color = Color("f25f4c")
const STEEL: Color = Color("cfd6df")
const WALL: Color = Color("f7dfa8")


static func build(parent: Node3D) -> void:
	RoomDecor.add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.tiles())
	RoomDecor.add_plane(parent, HALF * 2.0, 0.006, GameMaterials.picnic())
	# Furniture at the edges casts no shadow: it would lie as a dark band over the blanket.
	for mesh: Mesh in [_fridge(), _back_row(), _side_row()]:
		var big: MeshInstance3D = RoomDecor.add(parent, mesh, GameMaterials.matte())
		big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RoomDecor.add(parent, _basket(), GameMaterials.matte())
	RoomDecor.add(parent, _breakfast(), GameMaterials.plastic())
	var dark: MeshInstance3D = RoomDecor.add(parent, _darkness(), RoomDecor.dark_material())
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Middle of the entry cell at the top edge, in world x.
static func _door_x() -> float:
	return RoomSpace.cell_center(RoomCatalog.entries(RoomCatalog.Room.KITCHEN)[0]).x


## Middle of the entry cell at the left edge, in world z.
static func _hole_z() -> float:
	return RoomSpace.cell_center(RoomCatalog.entries(RoomCatalog.Room.KITCHEN)[1]).z


static func _darkness() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 0.95
	kit.box(Vector3(_door_x(), 0.5, front - 2.0), Vector3(4.6, 1.0, 4.0), Color.WHITE)
	kit.box(Vector3(-HALF.x - 1.2, 0.42, _hole_z()), Vector3(0.5, 0.84, 1.5), Color.WHITE)
	return kit.commit()


static func _fridge() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 0.75
	var x: float = _door_x()
	for side: float in [-2.3, 2.3]:
		kit.box(Vector3(x + side, 0.5, front - 0.4), Vector3(0.34, 1.0, 0.5), GameColors.INK)
	kit.bevel_box(Vector3(x, 1.95, front - 2.3), Vector3(5.3, 2.1, 4.4), 0.2, FRIDGE)
	# The steel strip with the handle, then magnets and a drawing.
	kit.box(Vector3(x, 1.28, front - 0.06), Vector3(5.1, 0.12, 0.08), STEEL)
	kit.box(Vector3(x + 1.9, 2.1, front + 0.02), Vector3(0.18, 1.3, 0.2), STEEL)
	kit.box(Vector3(x - 0.4, 2.1, front - 0.06), Vector3(1.3, 1.0, 0.04), Color.WHITE)
	kit.cylinder(
		Vector3(x - 0.55, 2.2, front - 0.02),
		0.24,
		0.04,
		GameColors.GOLD,
		12,
		-1.0,
		ToyModels.FORWARD
	)
	kit.box(Vector3(x - 0.2, 1.8, front - 0.02), Vector3(0.8, 0.12, 0.04), Color("3dba5c"))
	var magnets: Array[Color] = [Color("2f7fe6"), Color("ffc61a"), Color("3dba5c"), Color("9d5bd6")]
	for index: int in magnets.size():
		var at: Vector3 = Vector3(
			x - 2.1 + float(index % 2) * 0.5, 2.5 - float(index) * 0.28, front - 0.03
		)
		var turn: Basis = Basis(Vector3.BACK, float(index) * 0.7)
		kit.box(at, Vector3(0.26, 0.26, 0.08), magnets[index], turn)
	return kit.commit()


## Cupboards and the oven to both sides of the fridge, and the wall behind.
static func _back_row() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 0.75
	var left: float = _door_x() - 2.7
	var right: float = _door_x() + 2.7
	_cupboard(kit, Vector3(left - 3.0, 0.0, front), 6.0, 3)
	# The oven with its warm window and a row of knobs.
	var oven: float = right + 1.7
	kit.box(Vector3(oven, 1.1, front - 2.0), Vector3(3.2, 2.2, 4.0), STEEL)
	kit.box(Vector3(oven, 0.95, front + 0.02), Vector3(2.5, 1.1, 0.08), Color("3a3444"))
	kit.box(Vector3(oven, 0.95, front + 0.06), Vector3(2.0, 0.7, 0.06), Color("ff9a3c"))
	kit.box(Vector3(oven, 1.62, front + 0.12), Vector3(2.4, 0.1, 0.12), Color.WHITE)
	for knob: int in 5:
		var at: Vector3 = Vector3(oven - 1.1 + float(knob) * 0.55, 1.95, front + 0.06)
		kit.cylinder(at, 0.14, 0.12, GameColors.INK, 10, -1.0, ToyModels.FORWARD)
	kit.box(Vector3(oven, 2.24, front - 2.0), Vector3(3.2, 0.08, 4.0), Color("3a3444"))
	# A pot on the stove.
	kit.cylinder(Vector3(oven, 2.6, front - 1.2), 0.75, 0.7, Color("2f7fe6"), 16)
	kit.cylinder(Vector3(oven, 2.98, front - 1.2), 0.78, 0.08, STEEL, 16, 0.5)
	_cupboard(kit, Vector3(oven + 6.1, 0.0, front), 9.0, 4)
	kit.box(Vector3(0.0, 2.2, front - 4.3), Vector3(46.0, 4.4, 0.3), WALL)
	return kit.commit()


## The cupboards along the left wall. The skirting board has a hole: entry two.
static func _side_row() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var x: float = -HALF.x - 1.3
	var hole: float = _hole_z()
	var depth: float = 4.0
	for part: int in 2:
		var length: float = 9.4 if part == 0 else 14.0
		var way: float = -1.0 if part == 0 else 1.0
		var mid: float = hole + way * (0.8 + length * 0.5)
		kit.box(
			Vector3(x - 0.25 - depth * 0.5, 0.45, mid), Vector3(depth, 0.9, length), Color("5d7f78")
		)
	var start: float = hole - 10.2
	var total: float = 25.0
	var middle: float = start + total * 0.5
	kit.box(Vector3(x - depth * 0.5, 1.5, middle), Vector3(depth, 1.25, total), CUPBOARD)
	kit.box(Vector3(x - depth * 0.5 + 0.1, 2.2, middle), Vector3(depth + 0.3, 0.16, total), COUNTER)
	for door: int in 10:
		var z: float = start + 1.25 + float(door) * 2.5
		kit.box(Vector3(x + 0.04, 1.5, z), Vector3(0.08, 1.0, 2.2), DOOR)
		kit.box(Vector3(x + 0.1, 1.5, z), Vector3(0.04, 0.7, 1.8), DOOR.lightened(0.18))
		kit.box(Vector3(x + 0.16, 1.82, z), Vector3(0.1, 0.1, 0.5), STEEL)
	# Frame of the hole.
	for side: float in [-0.82, 0.82]:
		kit.box(Vector3(x - 0.1, 0.45, hole + side), Vector3(0.36, 0.9, 0.16), COUNTER)
	# Things on the counter.
	var jars: Array[Color] = [Color("d9342b"), Color("ffc61a"), Color("3dba5c")]
	for index: int in jars.size():
		var at: Vector3 = Vector3(x - 1.2, 2.65, hole - 5.0 + float(index) * 1.1)
		kit.cylinder(at, 0.4, 0.75, jars[index], 12)
		kit.cylinder(at + Vector3(0.0, 0.44, 0.0), 0.42, 0.14, COUNTER.lightened(0.2), 12)
	kit.cylinder(Vector3(x - 1.3, 2.5, hole + 4.0), 0.55, 0.44, Color.WHITE, 16, 1.0)
	var fruits: Array[Color] = [Color("e5383b"), Color("ff8a1f"), Color("7ac74f")]
	for fruit: int in 3:
		var angle: float = TAU * float(fruit) / 3.0
		kit.ball(
			Vector3(x - 1.3 + cos(angle) * 0.4, 2.85, hole + 4.0 + sin(angle) * 0.4),
			Vector3.ONE * 0.36,
			fruits[fruit],
			12,
			7
		)
	kit.box(Vector3(x - depth - 0.1, 2.2, middle), Vector3(0.3, 4.4, total + 12.0), WALL)
	return kit.commit()


static func _cupboard(kit: MeshKit, at: Vector3, length: float, doors: int) -> void:
	kit.box(at + Vector3(0.0, 0.25, -2.2), Vector3(length, 0.5, 3.8), Color("5d7f78"))
	kit.box(at + Vector3(0.0, 1.3, -2.0), Vector3(length, 1.65, 4.0), CUPBOARD)
	kit.box(at + Vector3(0.0, 2.2, -1.9), Vector3(length, 0.16, 4.3), COUNTER)
	var wide: float = length / float(doors)
	for door: int in doors:
		var x: float = -length * 0.5 + (float(door) + 0.5) * wide
		kit.box(at + Vector3(x, 1.3, 0.04), Vector3(wide - 0.25, 1.4, 0.08), DOOR)
		kit.box(at + Vector3(x, 1.3, 0.1), Vector3(wide - 0.7, 1.0, 0.04), DOOR.lightened(0.18))
		kit.box(at + Vector3(x, 1.8, 0.16), Vector3(0.5, 0.1, 0.1), STEEL)


## The toy box of this room: a picnic basket with the toys in it.
static func _basket() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var goal: Vector2i = RoomCatalog.goal(RoomCatalog.Room.KITCHEN)
	var center: Vector3 = RoomSpace.cell_center(goal) + Vector3(0.0, 0.0, 0.42)
	var wicker: Color = Color("c98f4a")
	var wide: float = 1.9
	var deep: float = 1.25
	for row: int in 5:
		var tone: Color = wicker if row % 2 == 0 else wicker.darkened(0.18)
		var y: float = 0.07 + float(row) * 0.13
		var out: float = float(row) * 0.02
		kit.box(
			center + Vector3(0.0, y, deep * 0.5 + out), Vector3(wide + out * 2.0, 0.12, 0.12), tone
		)
		for side: float in [-1.0, 1.0]:
			kit.box(
				center + Vector3(side * (wide * 0.5 + out), y, 0.0),
				Vector3(0.12, 0.12, deep + out),
				tone
			)
			# The front is open in the middle: that is where the bugs climb in.
			if row < 3:
				kit.box(
					center + Vector3(side * 0.66, y, -deep * 0.5), Vector3(0.56, 0.12, 0.12), tone
				)
	kit.box(center + Vector3(0.0, 0.03, 0.0), Vector3(wide, 0.06, deep), wicker.darkened(0.35))
	# A red cloth over the back edge and the handle.
	for fold: int in 6:
		var red: Color = Color("e5383b") if fold % 2 == 0 else Color.WHITE
		kit.box(
			center + Vector3(-0.8 + float(fold) * 0.32, 0.62, deep * 0.5 + 0.1),
			Vector3(0.32, 0.22, 0.2),
			red
		)
	for piece: int in 9:
		var angle: float = PI * float(piece) / 8.0
		var at: Vector3 = center + Vector3(cos(angle) * 1.0, 0.6 + sin(angle) * 0.75, 0.0)
		kit.box(at, Vector3(0.12, 0.42, 0.14), wicker, Basis(Vector3.BACK, angle))
	kit.ball(center + Vector3(-0.5, 0.5, 0.15), Vector3.ONE * 0.3, Color("2f7fe6"), 12, 7)
	kit.ball(center + Vector3(0.42, 0.5, 0.2), Vector3.ONE * 0.27, Color("ffc61a"), 10, 6)
	kit.box(center + Vector3(0.0, 0.5, 0.3), Vector3(0.36, 0.36, 0.36), Color("3dba5c"))
	return kit.commit()


## Breakfast things left lying around the blanket.
static func _breakfast() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	# Cereal box on its side with the loops that rolled out.
	var lie: Basis = Basis(Vector3.UP, 0.35)
	kit.box(Vector3(8.4, 0.3, -5.2), Vector3(1.5, 0.6, 2.2), Color("ffb01f"), lie)
	kit.box(Vector3(8.4, 0.61, -5.2), Vector3(1.1, 0.02, 1.2), Color("e5383b"), lie)
	kit.cylinder(Vector3(8.4, 0.63, -5.2), 0.36, 0.03, Color("fff3c4"), 14)
	var loops: Array[Color] = [Color("e5383b"), Color("3dba5c"), Color("9d5bd6"), Color("ff8a1f")]
	for index: int in 9:
		var at: Vector3 = Vector3(
			7.15 + sin(float(index) * 2.1) * 0.35, 0.08, -3.7 + float(index) * 0.34
		)
		kit.cylinder(at, 0.16, 0.12, loops[index % 4], 10)
		kit.cylinder(at + Vector3(0.0, 0.065, 0.0), 0.07, 0.01, GameColors.INK, 8)
	# A mug on its side, a spoon and an apple with a bite.
	var roll: Basis = Basis(Vector3.UP, 0.8) * Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(Vector3(8.3, 0.5, 3.4), 0.5, 1.1, Color("2f7fe6"), 16, -1.0, roll)
	kit.cylinder(
		Vector3(8.3, 0.5, 3.4) + roll * Vector3(0.0, 0.56, 0.0),
		0.42,
		0.02,
		GameColors.INK,
		16,
		-1.0,
		roll
	)
	kit.box(Vector3(7.6, 0.06, 6.0), Vector3(0.16, 0.06, 1.5), STEEL, Basis(Vector3.UP, -0.4))
	kit.ball(Vector3(7.25, 0.1, 6.85), Vector3(0.26, 0.08, 0.36), STEEL, 10, 5)
	kit.ball(Vector3(8.8, 0.42, 7.6), Vector3(0.46, 0.42, 0.46), Color("e5383b"), 14, 8)
	kit.ball(Vector3(8.42, 0.5, 7.75), Vector3(0.24, 0.26, 0.24), Color("fff3c4"), 10, 6)
	kit.cylinder(Vector3(8.8, 0.9, 7.6), 0.03, 0.22, GameColors.WOOD, 6)
	kit.ball(Vector3(8.95, 0.95, 7.6), Vector3(0.16, 0.03, 0.08), Color("3dba5c"), 8, 4)
	# Grapes and a milk carton in the near corners.
	for grape: int in 7:
		var off: Vector3 = Vector3(float(grape % 3) * 0.3, 0.17, float(grape / 3.0) * 0.28)
		kit.ball(Vector3(-7.0, 0.0, 9.4) + off, Vector3.ONE * 0.18, Color("7a3fd0"), 8, 5)
	kit.box(Vector3(2.4, 0.35, 10.3), Vector3(1.8, 0.7, 0.75), Color.WHITE, Basis(Vector3.UP, 0.2))
	kit.box(
		Vector3(2.4, 0.35, 10.3), Vector3(1.0, 0.72, 0.77), Color("53b9ff"), Basis(Vector3.UP, 0.2)
	)
	return kit.commit()
