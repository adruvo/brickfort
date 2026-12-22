class_name GameMaterials
extends RefCounted
## Shared shader materials of the 3D view, created once per room: the materials of a room know
## its light and where its bricks stand (room.gdshaderinc). use() says which room is built.

const PLASTIC: Shader = preload("res://src/game/shaders/plastic.gdshader")
const GHOST: Shader = preload("res://src/game/shaders/ghost.gdshader")
const ENEMY: Shader = preload("res://src/game/shaders/enemy.gdshader")
const RUG: Shader = preload("res://src/game/shaders/rug.gdshader")
const WOOD: Shader = preload("res://src/game/shaders/wood.gdshader")
const PATH: Shader = preload("res://src/game/shaders/path.gdshader")
const RING: Shader = preload("res://src/game/shaders/ring.gdshader")
const RING_FLOOR: Shader = preload("res://src/game/shaders/ring_floor.gdshader")
const BAR: Shader = preload("res://src/game/shaders/bar.gdshader")
const OUTLINE: Shader = preload("res://src/game/shaders/outline.gdshader")
const BELT: Shader = preload("res://src/game/shaders/belt.gdshader")
const TILES: Shader = preload("res://src/game/shaders/tiles.gdshader")
const PICNIC: Shader = preload("res://src/game/shaders/picnic.gdshader")
const MAT: Shader = preload("res://src/game/shaders/mat.gdshader")
const QUILT: Shader = preload("res://src/game/shaders/quilt.gdshader")
const SAND: Shader = preload("res://src/game/shaders/sand.gdshader")
const LAWN: Shader = preload("res://src/game/shaders/lawn.gdshader")
const GLOW: Shader = preload("res://src/game/shaders/glow.gdshader")
const BLOB: Shader = preload("res://src/game/shaders/blob.gdshader")
const VIGNETTE: Shader = preload("res://src/game/shaders/vignette.gdshader")
const LENS: Shader = preload("res://src/game/shaders/lens.gdshader")
const WALL: Shader = preload("res://src/game/shaders/wall.gdshader")
const SKY: Shader = preload("res://src/game/shaders/sky.gdshader")
const BRICK: Shader = preload("res://src/game/shaders/brick.gdshader")
const STREAK: Shader = preload("res://src/game/shaders/streak.gdshader")
const FLASH: Shader = preload("res://src/game/shaders/flash.gdshader")
const XRAY: Shader = preload("res://src/game/shaders/xray.gdshader")
const TRAY: Shader = preload("res://src/game/shaders/tray.gdshader")
## The even light of icons and of the house at the end.
const NO_ROOM: int = -1
## How much closer toys count when a bug overlaps them (nearer in plastic.gdshader).
const TOY_LEAD: float = 0.5

static var _cache: Dictionary[String, ShaderMaterial] = {}
static var _room: int = NO_ROOM
static var _maps: Dictionary[int, ImageTexture] = {}


## The following materials belong to this room (RoomCatalog.Room or NO_ROOM).
static func use(room: int) -> void:
	_room = room


## Tells the floor and the bricks of a room where bricks (red) and toys (green) stand.
static func show_map(room: int, image: Image) -> void:
	_map(room).update(image)


static func empty_map() -> Image:
	return Image.create(TdGrid.WIDTH, TdGrid.HEIGHT, false, Image.FORMAT_RGBA8)


static func _map(room: int) -> ImageTexture:
	if not _maps.has(room):
		_maps[room] = ImageTexture.create_from_image(empty_map())
	return _maps[room]


static func plastic() -> ShaderMaterial:
	return _shared("plastic", PLASTIC, {})


## The bricks of the maze. They step back while a wave runs.
static func brick() -> ShaderMaterial:
	return _shared("brick", BRICK, {})


## The markers of special studs.
static func stud() -> ShaderMaterial:
	return _shared("stud", PLASTIC, {"hush": 0.6})


## Toys stay bright all the time and have a thin dark rim, so they never melt into the bricks.
static func toy() -> ShaderMaterial:
	var material: ShaderMaterial = _shared(
		"toy", PLASTIC, {"hush": 0.12, "ground": 0.0, "nearer": TOY_LEAD}
	)
	if material.next_pass == null:
		material.next_pass = _shared(
			"toy_outline", OUTLINE, {"width": 0.012, "ink": Color("3a2238"), "nearer": TOY_LEAD}
		)
	return material


## Toys as pictures, outside of any room.
static func icon() -> ShaderMaterial:
	return _shared("icon", PLASTIC, {"ground": 0.0})


## Fabric, wood and paper: the same vertex colors without the gloss.
static func matte() -> ShaderMaterial:
	return _shared("matte", PLASTIC, {"roughness": 0.85, "coat": 0.0, "rim_power": 0.08})


## The bugs with their dark rim. Dark ones have a hint of light around it, so they stand out from
## dark ground, too. Bosses are built big, so their rim is thinner, and it glows red.
static func enemy(boss: bool = false, dark: bool = false) -> ShaderMaterial:
	var name_key: String = "boss" if boss else ("enemy_dark" if dark else "enemy")
	var material: ShaderMaterial = _shared(
		name_key, ENEMY, {"head_from": 0.4 if boss else 0.12, "pair": 0.0 if boss else 0.26}
	)
	if material.next_pass == null:
		var key: String = name_key + "_outline"
		# Thin rims on legs: between the bodies of a crowd they would close to one dark net.
		var look: Dictionary = {"width": 0.014 if boss else 0.026, "limb": 0.4 if boss else 0.2}
		var rim: ShaderMaterial = _shared(key, OUTLINE, look)
		material.next_pass = rim
		if not boss and not dark:
			return material
		var paper: Dictionary = {
			"width": 0.014 if boss else 0.026,
			"spread": 0.026 if boss else 0.013,
			"ink": Color("ff5a3c") if boss else Color("f2dcc0"),
		}
		rim.next_pass = _shared(key + "_paper", OUTLINE, paper)
	return material


## The bugs that something hides.
static func xray(boss: bool) -> ShaderMaterial:
	return _shared("xray_boss" if boss else "xray", XRAY, {"head_from": 0.4 if boss else 0.12})


static func belt() -> ShaderMaterial:
	return _shared("belt", BELT, {})


static func tiles() -> ShaderMaterial:
	return _shared("tiles", TILES, {})


static func picnic() -> ShaderMaterial:
	return _shared("picnic", PICNIC, {})


static func bath_tiles() -> ShaderMaterial:
	var colors: Dictionary = {
		"light_tile": Color("a9c4c0"),
		"dark_tile": Color("d98f86"),
		"grout": Color("8a8580"),
		"size": 1.1,
	}
	return _shared("bath_tiles", TILES, colors)


static func bath_mat() -> ShaderMaterial:
	return _shared("bath_mat", MAT, {})


static func attic_boards() -> ShaderMaterial:
	return _shared("attic_boards", WOOD, {"wood_color": Color("7d5238")})


static func quilt() -> ShaderMaterial:
	return _shared("quilt", QUILT, {})


static func sand() -> ShaderMaterial:
	return _shared("sand", SAND, {})


static func lawn() -> ShaderMaterial:
	return _shared("lawn", LAWN, {})


static func rug() -> ShaderMaterial:
	return _shared("rug", RUG, {})


static func wood() -> ShaderMaterial:
	return _shared("wood", WOOD, {})


static func bar() -> ShaderMaterial:
	return _shared("bar", BAR, {})


## A new see-through plastic material (ghost previews change their tint).
static func ghost(tint: Color, alpha: float = 0.6) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GHOST
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("alpha", alpha)
	material.set_shader_parameter("glow", 0.35)
	material.render_priority = 1
	return material


static func path(color: Color, strength: float, threat: float = 0.0) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = PATH
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("strength", strength)
	material.set_shader_parameter("threat", threat)
	return material


## low: it lies under the bugs, else it is drawn over everything.
static func ring(color: Color, fill: float = 0.12, low: bool = false) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = RING_FLOOR if low else RING
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("fill", fill)
	return material


static func glow(color: Color, round_shape: bool = false) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GLOW
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("round_shape", round_shape)
	return material


## A material of its own for a big wall, a sky or a lens.
static func special(shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	for name: String in parameters:
		material.set_shader_parameter(name, parameters[name])
	return material


## The ribbon of a shot (FxLayer.Shape).
static func streak() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = STREAK
	return material


## The card of a hit (FxLayer.Hit).
static func flash() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = FLASH
	return material


static func _shared(name_key: String, shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	var key: String = "%s@%d" % [name_key, _room]
	if _cache.has(key):
		return _cache[key]
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	for name: String in parameters:
		material.set_shader_parameter(name, parameters[name])
	if _room != NO_ROOM:
		material.set_shader_parameter("brick_map", _map(_room))
		material.set_shader_parameter("sun_patch", RoomLight.PATCH[_room])
		material.set_shader_parameter("sun_tint", RoomLight.sun_tint(_room))
		material.set_shader_parameter("shade_tint", RoomLight.shade_tint(_room))
	_cache[key] = material
	return material
