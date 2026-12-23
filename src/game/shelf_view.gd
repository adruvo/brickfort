class_name ShelfView
extends Node3D
## The toy shelf as a piece of furniture on a dark wall: everything the stars can buy has its own
## place and stands there from the first evening on. What the player owns stands in the light of the
## lamp, the rest waits in the shade. ShelfScreen puts the buttons over it.

## The width and height of a place, and how deep the boards are.
const SLOT: Vector2 = Vector2(1.36, 1.86)
const DEEP: float = 1.3
const BOARD: float = 0.13
const SIDE: float = 0.16
## Air around the shelf that belongs to the picture of it.
const CROWN: float = 0.42
const FIELD: float = 24.0
## The lamp reaches things on the first layer, the second lies in the shade.
const LIT: int = 1
const SHADE: int = 2
const WOOD: Color = Color("49301f")
const WOOD_DARK: Color = Color("33231a")
## The most a toy may fill of its place, across and up.
const FILL: Vector2 = Vector2(1.16, 1.42)
const PAPER: Color = Color("cfc3a4")
const SHEET: Vector2i = Vector2i(230, 290)
const TURN_SECONDS: float = 9.0

var camera: Camera3D = Camera3D.new()
var columns: int = 0

var _ids: PackedStringArray = MetaCatalog.ids()
var _things: Array[Node3D] = []
var _looks: Array[ShaderMaterial] = []
var _furniture: Node3D = Node3D.new()
var _chosen: int = -1
var _angle: float = 0.0


func _ready() -> void:
	GameMaterials.use(GameMaterials.NO_ROOM)
	add_child(_furniture)
	for id: String in _ids:
		var thing: Node3D = _thing(id)
		_things.append(thing)
		add_child(thing)
	var world: WorldEnvironment = WorldEnvironment.new()
	var night: Environment = Environment.new()
	night.background_mode = Environment.BG_COLOR
	night.background_color = Color("0a0d13")
	night.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	night.ambient_light_color = Color("7d8cab")
	night.ambient_light_energy = 0.62
	night.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	night.tonemap_white = 2.5
	world.environment = night
	add_child(world)
	var lamp: DirectionalLight3D = DirectionalLight3D.new()
	lamp.basis = Basis.looking_at(Vector3(0.3, -0.26, -0.92))
	lamp.light_color = Color("ffcf9a")
	lamp.light_energy = 0.5
	lamp.shadow_opacity = 0.72
	lamp.light_cull_mask = LIT
	lamp.shadow_enabled = true
	lamp.shadow_blur = 1.6
	lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	lamp.directional_shadow_max_distance = 60.0
	add_child(lamp)
	camera.fov = FIELD
	add_child(camera)
	camera.make_current()


## Builds the boards for so many places beside each other.
func arrange(wide: int) -> void:
	if wide == columns:
		return
	columns = wide
	for child: Node in _furniture.get_children():
		_furniture.remove_child(child)
		child.queue_free()
	_build_furniture()
	for index: int in _things.size():
		_things[index].position = _foot(index)
	var flame: Vector3 = _foot(columns * rows() - 1) + Vector3(0.0, 0.8, 0.5)
	for look: ShaderMaterial in _looks:
		look.set_shader_parameter("glow_a", Vector4(flame.x, flame.y, flame.z, 1.0 / 5.0))
		look.set_shader_parameter("glow_a_tint", Vector3(1.4, 0.72, 0.3))


func rows() -> int:
	return ceili(float(_ids.size() + 1) / float(maxi(columns, 1)))


## Puts the thing into the light or into the shade.
func light(index: int, lit: bool) -> void:
	for mesh: Node in _things[index].find_children("*", "MeshInstance3D", true, false):
		var part: MeshInstance3D = mesh
		part.layers = LIT if lit else SHADE


## The chosen thing turns slowly so that it is seen from all sides.
func choose(index: int) -> void:
	if index == _chosen:
		return
	if _chosen >= 0:
		_things[_chosen].rotation.y = _rest(_chosen)
	_chosen = index
	_angle = 0.0


## A thing that was just bought grows into its place.
func welcome(index: int) -> void:
	if Juice.reduced_motion:
		return
	var tween: Tween = create_tween()
	tween.tween_property(_things[index], ^"scale", Vector3.ONE, 0.5).from(Vector3.ONE * 0.82)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func update(delta: float) -> void:
	if _chosen < 0 or Juice.reduced_motion or not _turns(_ids[_chosen]):
		return
	_angle = fmod(_angle + delta * TAU / TURN_SECONDS, TAU)
	_things[_chosen].rotation.y = _rest(_chosen) + _angle


## Frames the shelf so that it fills this part of a screen of this size.
func fit(free: Rect2, full: Vector2) -> void:
	var size: Vector2 = Vector2(
		SLOT.x * float(columns) + SIDE * 2.0 + 0.3, SLOT.y * float(rows()) + CROWN + 0.3
	)
	var unit: float = maxf(size.x / free.size.x, size.y / free.size.y)
	var away: float = unit * full.y * 0.5 / tan(deg_to_rad(FIELD * 0.5))
	var off: Vector2 = (full * 0.5 - free.get_center()) * unit
	# Measured at the front of the boards, the things stand a little behind it.
	camera.position = Vector3(off.x, (CROWN - 0.1) * 0.5 - off.y, away + DEEP * 0.5)


## The part of the screen a place takes.
func spot(index: int) -> Rect2:
	# As wide as the thing stands in the middle of the board; the tag hangs over its edge.
	var foot: Vector3 = _foot(index)
	var front: Vector3 = Vector3(0.0, 0.0, DEEP * 0.5)
	var low: Vector2 = camera.unproject_position(foot + Vector3(-SLOT.x * 0.47, -0.3, 0.0) + front)
	var high: Vector2 = camera.unproject_position(foot + Vector3(SLOT.x * 0.47, SLOT.y - 0.3, 0.0))
	low.x = camera.unproject_position(foot + Vector3(-SLOT.x * 0.47, 0.0, 0.0)).x
	return Rect2(low.x, high.y, high.x - low.x, low.y - high.y)


func _foot(index: int) -> Vector3:
	var column: int = index % columns
	var row: int = index / columns
	return Vector3(
		(float(column) - float(columns - 1) * 0.5) * SLOT.x,
		(float(rows()) * 0.5 - float(row + 1)) * SLOT.y + BOARD * 0.5,
		0.0
	)


## Toys stand a little turned, sheets and bricks face the room.
func _rest(index: int) -> float:
	return 0.55 if MetaCatalog.toy_of(_ids[index]) >= 0 else 0.0


func _turns(id: String) -> bool:
	return MetaCatalog.toy_of(id) >= 0


func _build_furniture() -> void:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WOOD)
	var wide: float = SLOT.x * float(columns)
	var high: float = SLOT.y * float(rows())
	var back: float = -DEEP * 0.5
	var planks: int = columns * 2
	for plank: int in planks:
		var broad: float = wide / float(planks)
		var x: float = (float(plank) + 0.5) * broad - wide * 0.5
		var tone: Color = WOOD_DARK.lightened(0.04 * float((plank * 7) % 4))
		kit.box(Vector3(x, 0.0, back), Vector3(broad - 0.018, high, 0.05), tone)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (wide + SIDE) * 0.5
		kit.box(Vector3(x, 0.06, 0.0), Vector3(SIDE, high + 0.32, DEEP + 0.08), WOOD)
	for row: int in rows() + 1:
		var y: float = high * 0.5 - float(row) * SLOT.y
		kit.box(Vector3(0.0, y, 0.0), Vector3(wide, BOARD, DEEP), WOOD.lightened(0.05))
		# A rounded lip in front that keeps marbles from rolling off.
		var lip: float = DEEP * 0.5 + 0.015
		kit.rod(Vector3(-wide * 0.5, y, lip), Vector3(wide * 0.5, y, lip), 0.07, 0.07, WOOD, 8)
	var crown: float = high * 0.5 + 0.2
	kit.box(Vector3(0.0, crown, 0.03), Vector3(wide + SIDE * 2.0 + 0.16, 0.12, DEEP + 0.2), WOOD)
	kit.box(
		Vector3(0.0, crown + 0.1, 0.06), Vector3(wide + SIDE * 2.0 + 0.3, 0.07, DEEP + 0.32), WOOD
	)
	var free: int = columns * rows()
	RoomProps.candle(kit, _foot(free - 1), 0.62, 0.17)
	for place: int in range(_ids.size(), free - 1):
		_add_books(kit, _foot(place))
	var look: Dictionary = {"wear": 0.9, "scale": 0.8, "dusty": 0.35, "ground": 0.0}
	RoomDecor.add(_furniture, kit.commit(), _surface(look))
	var paper: WallKit = WallKit.create(false, Vector3(0.0, -WallKit.HIGH * 0.5, back - 0.08))
	(
		paper
		. paper(
			_furniture,
			{
				"style": 0,
				"base": Color("222e34"),
				"second": Color("1b262c"),
				"panel": Color("2a2119"),
				"panel_height": 0.5,
			}
		)
	)


## Old books that lean on each other.
static func _add_books(kit: MeshKit, foot: Vector3) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var spines: Array[Color] = [
		Color("6a3a30"), Color("3c4a58"), Color("5d5a3c"), Color("4a3448"), Color("6e5636")
	]
	var x: float = foot.x - 0.5
	for index: int in spines.size():
		var thick: float = 0.13 + 0.03 * float((index * 5) % 3)
		var tall: float = 0.95 + 0.1 * float((index * 7) % 4)
		var lean: float = 0.2 if index == spines.size() - 1 else 0.0
		var turn: Basis = Basis(Vector3.BACK, lean)
		var middle: Vector3 = Vector3(
			x + thick * 0.5 + lean * tall * -0.5, foot.y + tall * 0.5, -0.1
		)
		if lean > 0.0:
			middle.x += 0.24
		kit.box(middle, Vector3(thick, tall, 0.8), spines[index], turn)
		x += thick + 0.015
	kit.finish(MeshKit.Finish.WOOD)


func _thing(id: String) -> Node3D:
	var toy: int = MetaCatalog.toy_of(id)
	if toy >= 0:
		var look: Dictionary = {"wear": 0.9, "ground": 0.0, "dusty": 0.12, "reach": 3.0}
		var model: Node3D = ToyLayer.build(toy, 0, _surface(look))
		model.rotation.y = 0.55
		var box: AABB = ToyLayer.head_mesh(toy, 0).get_aabb()
		var fill: float = minf(FILL.x / maxf(box.size.x, box.size.z), FILL.y / box.end.y)
		for part: Node3D in model.get_children():
			part.scale = Vector3.ONE * clampf(fill, 0.8, 1.35)
		return model
	var sheet: Array[int] = MetaCatalog.stickers_of(id)
	if not sheet.is_empty():
		return _sheet(sheet)
	return _brick(MetaCatalog.stud_of(id))


## A sheet of stickers that leans against the back.
func _sheet(stickers: Array[int]) -> Node3D:
	var picture: SubViewport = SubViewport.new()
	picture.size = SHEET
	picture.render_target_update_mode = SubViewport.UPDATE_ONCE
	var ground: ColorRect = ColorRect.new()
	ground.color = PAPER
	ground.size = Vector2(SHEET)
	picture.add_child(ground)
	var edge: Panel = Panel.new()
	var line: StyleBoxFlat = StyleBoxFlat.new()
	line.draw_center = false
	line.border_color = Color("7d6a4a")
	line.set_border_width_all(3)
	edge.add_theme_stylebox_override("panel", line)
	edge.position = Vector2(9.0, 9.0)
	edge.size = Vector2(SHEET) - edge.position * 2.0
	picture.add_child(edge)
	for index: int in mini(stickers.size(), 6):
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = stickers[index]
		badge.custom_minimum_size = Vector2.ZERO
		badge.size = Vector2(82.0, 82.0)
		badge.position = Vector2(25.0 + float(index % 2) * 98.0, 18.0 + float(index / 2) * 86.0)
		picture.add_child(badge)
	add_child(picture)
	var print_on: StandardMaterial3D = StandardMaterial3D.new()
	print_on.albedo_texture = picture.get_texture()
	print_on.roughness = 0.95
	print_on.cull_mode = BaseMaterial3D.CULL_DISABLED
	var card: QuadMesh = QuadMesh.new()
	card.size = Vector2(1.06, 1.06 * float(SHEET.y) / float(SHEET.x))
	var holder: Node3D = Node3D.new()
	var paper: MeshInstance3D = RoomDecor.add(holder, card, print_on)
	paper.rotation.x = -0.2
	paper.position = Vector3(0.0, card.size.y * 0.49 + 0.02, -0.28)
	return holder


## A brick shape that stands on its side with the studs to the room.
func _brick(stud: int) -> Node3D:
	var plain: bool = stud == BrickCatalog.Stud.NONE
	var shape: int = BrickCatalog.Shape.PLUS if plain else BrickCatalog.Shape.CORNER
	var color: Color = GameColors.brick(3 if stud == BrickCatalog.Stud.COIN else 1)
	var cells: Array[Vector2i] = BrickCatalog.cells(shape, 0)
	var low: Vector2i = cells[0]
	var high: Vector2i = cells[0]
	for cell: Vector2i in cells:
		low = low.min(cell)
		high = high.max(cell)
	var middle: Vector2 = Vector2(low + high) * 0.5
	var holder: Node3D = Node3D.new()
	var turned: Node3D = Node3D.new()
	turned.rotation.x = PI * 0.5
	turned.scale = Vector3.ONE * (0.4 if plain else 0.54)
	turned.position = Vector3(0.0, float(high.y - low.y + 1) * 0.5 * turned.scale.x + 0.01, -0.3)
	holder.add_child(turned)
	var look: Dictionary = {"wear": 0.9, "ground": 0.0, "dusty": 0.1, "reach": 4.0}
	var material: ShaderMaterial = _surface(look)
	for index: int in cells.size():
		var at: Vector2 = Vector2(cells[index]) - middle
		var parts: Array[ArrayMesh] = [_cell(color)]
		if index == 0 and not plain:
			parts.append(BrickModels.stud(stud))
		for mesh: ArrayMesh in parts:
			var part: MeshInstance3D = RoomDecor.add(turned, mesh, material)
			part.position = Vector3(at.x, 0.0, at.y)
	return holder


static func _cell(color: Color) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var high: float = RoomSpace.BRICK_HEIGHT
	kit.bevel_box(Vector3(0.0, high * 0.5, 0.0), Vector3(1.0, high, 1.0), BrickModels.BEVEL, color)
	for x: float in [-0.24, 0.24]:
		for z: float in [-0.24, 0.24]:
			kit.cylinder(Vector3(x, high + 0.05, z), 0.15, 0.1, color, 14)
	return kit.commit()


## The candle on the last board is a small light of the shader.
func _surface(look: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = GameMaterials.lit(GameMaterials.SURFACE, look)
	material.set_shader_parameter("moon_tint", Vector3(0.05, 0.07, 0.12))
	_looks.append(material)
	return material
