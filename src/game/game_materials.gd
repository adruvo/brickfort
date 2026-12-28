class_name GameMaterials
extends RefCounted
## Shared shader materials of the 3D view, created once per room: the materials of a room know
## its light and where its bricks stand (night.gdshaderinc). use() says which room is built.

const SURFACE: Shader = preload("res://src/game/shaders/surface.gdshader")
const BRICK: Shader = preload("res://src/game/shaders/brick.gdshader")
const BUG: Shader = preload("res://src/game/shaders/bug.gdshader")
const INK: Shader = preload("res://src/game/shaders/ink.gdshader")
const RUG: Shader = preload("res://src/game/shaders/rug.gdshader")
const GROUND: Shader = preload("res://src/game/shaders/ground.gdshader")
const WALL: Shader = preload("res://src/game/shaders/wall.gdshader")
const SKY: Shader = preload("res://src/game/shaders/sky.gdshader")
const GHOST: Shader = preload("res://src/game/shaders/ghost.gdshader")
const PATH: Shader = preload("res://src/game/shaders/path.gdshader")
const RING: Shader = preload("res://src/game/shaders/ring.gdshader")
const RING_MANY: Shader = preload("res://src/game/shaders/ring_many.gdshader")
const RING_FLOOR: Shader = preload("res://src/game/shaders/ring_floor.gdshader")
const BAR: Shader = preload("res://src/game/shaders/bar.gdshader")
const BELT: Shader = preload("res://src/game/shaders/belt.gdshader")
const GLOW: Shader = preload("res://src/game/shaders/glow.gdshader")
const BLOB: Shader = preload("res://src/game/shaders/blob.gdshader")
const VIGNETTE: Shader = preload("res://src/game/shaders/vignette.gdshader")
const LENS: Shader = preload("res://src/game/shaders/lens.gdshader")
const STREAK: Shader = preload("res://src/game/shaders/streak.gdshader")
const FLASH: Shader = preload("res://src/game/shaders/flash.gdshader")
const XRAY: Shader = preload("res://src/game/shaders/xray.gdshader")
const WATER: Shader = preload("res://src/game/shaders/water.gdshader")
const TIDE_MARK: Shader = preload("res://src/game/shaders/tide_mark.gdshader")
const WAKE: Shader = preload("res://src/game/shaders/wake.gdshader")
const WET_SIGN: Shader = preload("res://src/game/shaders/wet_sign.gdshader")
const MOON_SIGN: Shader = preload("res://src/game/shaders/moon_sign.gdshader")
const TRAY: Shader = preload("res://src/game/shaders/tray.gdshader")
const GRAIN: Texture2D = preload("res://assets/textures/grain.png")
## The even light of icons and of the house at the end.
const NO_ROOM: int = -1
## How much closer toys count when a bug overlaps them (nearer in surface.gdshader).
const TOY_LEAD: float = 0.5
const PALE_LINE: Color = Color("fff4d6")
## The line around the bodies of bugs: on the floor it is hardly there, in a heap it is what parts
## one dark body from the next.
const HEAP_LINE: Color = Color("d8caa8")
## How dark the pale bugs are in every room (RoomCatalog.Room), after how pale its floor is.
const DUSK: PackedFloat32Array = [0.6, 0.6, 1.0, 0.85, 0.4, 0.6]

static var _cache: Dictionary[String, ShaderMaterial] = {}
static var _room: int = NO_ROOM
static var _maps: Dictionary[int, ImageTexture] = {}


## The following materials belong to this room (RoomCatalog.Room or NO_ROOM).
static func use(room: int) -> void:
	_room = room


static func room() -> int:
	return _room


## Tells the floor and the bricks of a room where bricks (red) and toys (green) stand.
static func show_map(room: int, image: Image) -> void:
	_map(room).update(image)


static func empty_map() -> Image:
	return Image.create(TdGrid.WIDTH, TdGrid.HEIGHT, false, Image.FORMAT_RGBA8)


static func _map(room: int) -> ImageTexture:
	if not _maps.has(room):
		_maps[room] = ImageTexture.create_from_image(empty_map())
	return _maps[room]


## Things on the rug and what flies over it: made of whatever their vertex colors say.
static func surface() -> ShaderMaterial:
	return shared("surface", SURFACE, {"wear": 0.9})


## Furniture and what lies around. scale: the grain of a big thing is wider than that of a toy.
static func prop(scale: float, dusty: float) -> ShaderMaterial:
	return shared("prop_%.2f_%.2f" % [scale, dusty], SURFACE, {"scale": scale, "dusty": dusty})


## The bricks of the maze. They step back while a wave runs.
static func brick() -> ShaderMaterial:
	return shared("brick", BRICK, {"polish": 0.16})


## The badges on special bricks.
static func stud() -> ShaderMaterial:
	return shared("stud", SURFACE, {"hush": 0.5})


## Toys stay bright all the time and have a thin dark rim, so they never melt into the bricks.
static func toy() -> ShaderMaterial:
	var look: Dictionary = {
		"ground": 0.0,
		"nearer": TOY_LEAD,
		"dusty": 0.1,
		"reach": 1.5,
		"wrap": 0.35,
		"polish": 0.8,
		"lift": 0.34,
	}
	var material: ShaderMaterial = shared("toy", SURFACE, look)
	if material.next_pass == null:
		var rim: Dictionary = {"width": 0.013, "limb": 1.0, "nearer": TOY_LEAD}
		material.next_pass = shared("toy_ink", INK, rim)
	return material


## Toys as pictures, outside of any room.
static func icon() -> ShaderMaterial:
	return shared("icon", SURFACE, {"ground": 0.0, "lift": 0.75, "dusty": 0.1})


## The bugs with a thin pale line around them. Bosses are built big, so their line is thinner.
## above: who walks over the bricks is seen before dark ones as well as before the pale rug, so it
## is dark with a pale line.
static func bug(boss: bool = false, above: bool = false) -> ShaderMaterial:
	var look: Dictionary = {
		"wrap": 0.3,
		"lift": 0.1,
		"edge_light": 0.62 if boss else 0.1,
		"plain": 0.0 if boss else 1.0,
		"deep": 0.0 if boss else 0.34,
		"polish": 1.0 if boss else 0.85,
		"dusk": DUSK[maxi(_room, 0)],
		"pair": 0.0 if boss else 0.14,
		"reach": 3.0 if boss else 0.95,
	}
	if above:
		look.merge({"dusk": 1.0, "edge_light": 0.2, "deep": 0.0, "plain": 0.65}, true)
	var line: String = "above" if above else "bug"
	var material: ShaderMaterial = shared("boss" if boss else line, BUG, look)
	if material.next_pass == null and above:
		var pale: Dictionary = {
			"width": 0.013, "limb": 0.7, "ink": PALE_LINE, "limb_ink": PALE_LINE
		}
		material.next_pass = shared("above_ink", INK, pale)
	elif material.next_pass == null and boss:
		material.next_pass = shared("boss_ink", INK, {"width": 0.011, "limb": 0.25})
	elif material.next_pass == null:
		var seam: Dictionary = {"width": 0.0095, "limb": 0.2, "ink": HEAP_LINE}
		material.next_pass = shared("bug_ink", INK, seam)
	return material


## A bug as a picture of the shop.
static func bug_picture() -> ShaderMaterial:
	return shared("bug_icon", BUG, {"still": 1.0, "pair": 0.0, "lift": 0.5, "reach": 3.0})


## The bugs that something hides.
static func xray(boss: bool) -> ShaderMaterial:
	return shared("xray_boss" if boss else "xray", XRAY, {"head_from": 0.4 if boss else 0.12})


static func belt() -> ShaderMaterial:
	return shared("belt", BELT, {})


## The rug of the room and the floor around it (RoomKit.floor_of).
static func rug(look: Dictionary) -> ShaderMaterial:
	return shared("rug", RUG, look)


static func ground(look: Dictionary) -> ShaderMaterial:
	return shared("ground", GROUND, look)


static func water() -> ShaderMaterial:
	return shared("water", WATER, {"polish": 0.0})


## What the next tide will cover or lay bare.
static func tide_mark(comes: bool) -> ShaderMaterial:
	return shared("tide_mark_%s" % comes, TIDE_MARK, {"comes": comes})


static func wake() -> ShaderMaterial:
	return shared("wake", WAKE, {})


static func wet_sign() -> ShaderMaterial:
	return shared("wet_sign", WET_SIGN, {})


static func moon_sign() -> ShaderMaterial:
	return shared("moon_sign", MOON_SIGN, {})


static func bar() -> ShaderMaterial:
	return shared("bar", BAR, {})


## A new see-through material (ghost previews change their tint).
static func ghost(tint: Color, alpha: float = 0.6) -> ShaderMaterial:
	var look: Dictionary = {"tint": tint, "alpha": alpha, "glow": 0.35}
	var material: ShaderMaterial = special(GHOST, look)
	material.render_priority = 1
	return material


static func path(color: Color, strength: float, threat: float = 0.0) -> ShaderMaterial:
	return special(PATH, {"color": color, "strength": strength, "threat": threat})


## low: it lies under the bugs, else it is drawn over everything.
static func ring(color: Color, fill: float = 0.12, low: bool = false) -> ShaderMaterial:
	return special(RING_FLOOR if low else RING, {"color": color, "fill": fill})


static func glow(color: Color, round_shape: bool = false) -> ShaderMaterial:
	return special(GLOW, {"color": color, "round_shape": round_shape})


## A material of its own for a big wall, a sky or a lens.
static func special(shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	for name: String in parameters:
		material.set_shader_parameter(name, parameters[name])
	return material


## Like special, but it knows the light of the room.
static func lit(shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = special(shader, parameters)
	material.set_shader_parameter("grain", GRAIN)
	RoomLight.tell(material, _room)
	return material


static func shared(name_key: String, shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	var key: String = "%s@%d" % [name_key, _room]
	if not _cache.has(key):
		_cache[key] = lit(shader, parameters)
		if _room != NO_ROOM:
			_cache[key].set_shader_parameter("brick_map", _map(_room))
	return _cache[key]
