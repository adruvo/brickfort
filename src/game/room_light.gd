class_name RoomLight
extends RefCounted
## The light of every room after dark. One warm lamp is the only light of the engine and throws the
## shadows; how it fades with the distance, the moon and the small lights are worked out by the
## shaders (night.gdshaderinc), so a room costs one pass however many lights it has.

## Where the lamp stands seen from the rug: to the left in landscape and behind the player in
## portrait. The sides it does not reach are filled by the moon, so warm meets cool on every brick.
const LAMP_WAY: Vector3 = Vector3(-0.16, 0.86, 0.48)
## The light of the lamp, its strength, and the light that is everywhere.
const LAMP: Array[Color] = [
	Color("ffc98f"),
	Color("ffd2a0"),
	Color("ffe3c4"),
	Color("ffc183"),
	Color("ffc88c"),
	Color("ffcf9a")
]
const LAMP_ENERGY: PackedFloat32Array = [1.62, 1.5, 1.5, 1.65, 1.6, 1.55]
const AIR: Array[Color] = [
	Color("8b93ad"),
	Color("8f98ac"),
	Color("8fa3b3"),
	Color("9a8f94"),
	Color("8597b8"),
	Color("8a9aa0")
]
const AIR_ENERGY: PackedFloat32Array = [0.42, 0.4, 0.42, 0.42, 0.46, 0.42]
## How dark the shadows are while building and in a wave: those of forty toys would be mistaken for
## bugs (RoomView.hush).
const SHADE: float = 0.86
const SHADE_CALM: float = 0.5
## The dark behind everything.
const DEPTH: Array[Color] = [
	Color("0b0d14"),
	Color("0c0f13"),
	Color("0b1116"),
	Color("100c0b"),
	Color("0a0f18"),
	Color("0a0d0e")
]
## What the shaders have to know. pool: the middle of the light on the floor and its reach.
const ROOMS: Array[Dictionary] = [
	{
		"pool": Vector3(-0.4, 0.4, 12.5),
		"pool_floor": 0.3,
		"moon_tint": Vector3(0.075, 0.11, 0.2),
		"sun_tint": Vector3(0.09, 0.16, 0.32),
		"lamp_tint": Vector3(1.0, 0.68, 0.38),
		"env_high": Vector3(0.12, 0.15, 0.22),
		"env_low": Vector3(0.06, 0.042, 0.03),
		"rim_tint": Vector3(0.18, 0.28, 0.48),
		"glow_a": Vector4(-8.4, 0.5, -3.0, 4.0),
		"glow_a_tint": Vector3(1.1, 0.62, 0.26),
	},
	{
		"pool": Vector3(-0.4, -0.4, 12.5),
		"pool_floor": 0.3,
		"moon_tint": Vector3(0.07, 0.105, 0.17),
		"sun_tint": Vector3(0.08, 0.15, 0.28),
		"lamp_tint": Vector3(1.0, 0.76, 0.5),
		"env_high": Vector3(0.13, 0.16, 0.2),
		"env_low": Vector3(0.05, 0.045, 0.04),
		"rim_tint": Vector3(0.18, 0.26, 0.42),
		"glow_a": Vector4(-8.7, 3.2, 11.4, 5.0),
		"glow_a_tint": Vector3(1.5, 0.75, 0.28),
		"glow_b": Vector4(-8.0, 1.3, -8.6, 3.6),
		"glow_b_tint": Vector3(1.1, 0.3, 0.08),
	},
	{
		"pool": Vector3(-0.8, -0.8, 13.0),
		"pool_floor": 0.32,
		"moon_tint": Vector3(0.075, 0.13, 0.17),
		"sun_tint": Vector3(0.08, 0.17, 0.24),
		"lamp_tint": Vector3(1.0, 0.86, 0.68),
		"env_high": Vector3(0.16, 0.22, 0.25),
		"env_low": Vector3(0.05, 0.06, 0.06),
		"rim_tint": Vector3(0.2, 0.32, 0.42),
		"glow_a": Vector4(-8.6, 4.6, 9.6, 5.0),
		"glow_a_tint": Vector3(1.5, 0.75, 0.28),
	},
	{
		"pool": Vector3(-0.2, 0.4, 12.0),
		"pool_floor": 0.27,
		"moon_tint": Vector3(0.075, 0.095, 0.17),
		"sun_tint": Vector3(0.12, 0.17, 0.3),
		"lamp_tint": Vector3(1.0, 0.64, 0.32),
		"env_high": Vector3(0.13, 0.12, 0.15),
		"env_low": Vector3(0.07, 0.045, 0.03),
		"rim_tint": Vector3(0.24, 0.27, 0.42),
		"glow_a": Vector4(8.8, 1.2, -6.6, 4.4),
		"glow_a_tint": Vector3(1.4, 0.66, 0.24),
		"glow_b": Vector4(-8.4, 2.5, -0.7, 4.6),
		"glow_b_tint": Vector3(1.4, 0.7, 0.28),
	},
	{
		"pool": Vector3(-0.6, -0.4, 12.0),
		"pool_floor": 0.26,
		"moon_tint": Vector3(0.09, 0.14, 0.24),
		"sun_tint": Vector3(0.045, 0.075, 0.13),
		"lamp_tint": Vector3(1.0, 0.7, 0.4),
		"env_high": Vector3(0.12, 0.18, 0.28),
		"env_low": Vector3(0.03, 0.045, 0.03),
		"rim_tint": Vector3(0.2, 0.32, 0.5),
		"glow_a": Vector4(-8.6, 2.9, 6.4, 5.0),
		"glow_a_tint": Vector3(1.6, 0.86, 0.36),
	},
	{
		"pool": Vector3(-0.4, 0.0, 12.0),
		"pool_floor": 0.27,
		"moon_tint": Vector3(0.07, 0.11, 0.14),
		"lamp_tint": Vector3(1.0, 0.72, 0.44),
		"env_high": Vector3(0.12, 0.16, 0.17),
		"env_low": Vector3(0.06, 0.045, 0.035),
		"rim_tint": Vector3(0.2, 0.3, 0.34),
		"glow_a": Vector4(-7.4, 1.3, 5.6, 5.6),
		"glow_a_tint": Vector3(1.9, 0.72, 0.2),
	},
]
## Even light of a picture: the shop, the shelf, the house at the end.
const PICTURE: Dictionary = {
	"pool": Vector3(0.0, 0.0, 1000.0),
	"pool_floor": 1.0,
	"moon_tint": Vector3(0.1, 0.14, 0.24),
	"lamp_tint": Vector3(1.0, 0.74, 0.46),
	"env_high": Vector3(0.24, 0.28, 0.36),
	"env_low": Vector3(0.09, 0.07, 0.06),
	"rim_tint": Vector3(0.3, 0.42, 0.66),
}


## Tells a material the light of the room it belongs to (GameMaterials.NO_ROOM: a picture).
static func tell(material: ShaderMaterial, room: int) -> void:
	var values: Dictionary = PICTURE if room == GameMaterials.NO_ROOM else ROOMS[room]
	for name: String in values:
		material.set_shader_parameter(name, values[name])
	var pool: Vector3 = values["pool"]
	material.set_shader_parameter("pool", Vector3(pool.x, pool.y, 1.0 / (pool.z * pool.z)))
	material.set_shader_parameter("lamp_way", LAMP_WAY.normalized())
	material.set_shader_parameter("sun_patch", room + 1)
	for glow: String in ["glow_a", "glow_b"]:
		var at: Vector4 = values.get(glow, Vector4(0.0, -50.0, 0.0, 1.0))
		at.w = 1.0 / (at.w * at.w)
		material.set_shader_parameter(glow, at)


## Sets up the lamp and the air of a room.
static func shine(lamp: DirectionalLight3D, environment: Environment, room: int) -> void:
	lamp.basis = Basis.looking_at(-LAMP_WAY)
	lamp.light_color = LAMP[room]
	lamp.shadow_enabled = true
	lamp.shadow_opacity = SHADE
	lamp.shadow_blur = 1.7
	lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = DEPTH[room]
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = AIR[room]
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_white = 2.5
	dim(lamp, environment, room, 1.0)


## The whole room at this share of its light.
static func dim(
	lamp: DirectionalLight3D, environment: Environment, room: int, share: float
) -> void:
	lamp.light_energy = LAMP_ENERGY[room] * share
	environment.ambient_light_energy = AIR_ENERGY[room] * share
	RenderingServer.global_shader_parameter_set(&"lit", share)


## The light on a picture of a toy or a bug.
static func picture(lamp: DirectionalLight3D, environment: Environment) -> void:
	lamp.light_color = Color("ffd7a8")
	lamp.light_energy = 2.7
	environment.ambient_light_color = Color("a3b1cc")
	environment.ambient_light_energy = 1.1
