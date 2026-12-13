class_name GameMaterials
extends RefCounted
## Shared shader materials of the 3D view, created once.

const PLASTIC: Shader = preload("res://src/game/shaders/plastic.gdshader")
const GHOST: Shader = preload("res://src/game/shaders/ghost.gdshader")
const ENEMY: Shader = preload("res://src/game/shaders/enemy.gdshader")
const RUG: Shader = preload("res://src/game/shaders/rug.gdshader")
const WOOD: Shader = preload("res://src/game/shaders/wood.gdshader")
const PATH: Shader = preload("res://src/game/shaders/path.gdshader")
const RING: Shader = preload("res://src/game/shaders/ring.gdshader")
const BAR: Shader = preload("res://src/game/shaders/bar.gdshader")
const GLOW: Shader = preload("res://src/game/shaders/glow.gdshader")

static var _cache: Dictionary[String, ShaderMaterial] = {}


static func plastic() -> ShaderMaterial:
	return _shared("plastic", PLASTIC, {})


## Fabric, wood and paper: the same vertex colors without the gloss.
static func matte() -> ShaderMaterial:
	return _shared("matte", PLASTIC, {"roughness": 0.85, "coat": 0.0, "rim_power": 0.08})


static func enemy() -> ShaderMaterial:
	return _shared("enemy", ENEMY, {})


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


static func path(color: Color, strength: float) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = PATH
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("strength", strength)
	return material


static func ring(color: Color, fill: float = 0.12) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = RING
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("fill", fill)
	return material


static func glow(color: Color, round_shape: bool = false) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GLOW
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("round_shape", round_shape)
	return material


static func _shared(key: String, shader: Shader, parameters: Dictionary) -> ShaderMaterial:
	if _cache.has(key):
		return _cache[key]
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	for name: String in parameters:
		material.set_shader_parameter(name, parameters[name])
	_cache[key] = material
	return material
