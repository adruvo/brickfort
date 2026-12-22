// A building brick, one cell each. Cells of one color that touch grow together into one long
// brick (INSTANCE_CUSTOM: 1 where the neighbour at +x, -x, +z, -z is the same), so a maze reads as
// a few big shapes. Studs and the feet of toys throw a small dark ring.
shader_type spatial;
// Hides a bug: xray.gdshader may draw it here.
stencil_mode write, 0;

#include "room.gdshaderinc"
#include "surface.gdshaderinc"

uniform float height = 0.55;
// Where the vertices of the outer edge start.
uniform float shoulder = 0.38;

varying vec3 spot;
varying vec3 world_pos;

void vertex() {
	vec4 joined = INSTANCE_CUSTOM;
	if (VERTEX.y < height + 0.001) {
		if (VERTEX.x > shoulder && joined.x > 0.5) {
			VERTEX.x = 0.5;
		} else if (VERTEX.x < -shoulder && joined.y > 0.5) {
			VERTEX.x = -0.5;
		}
		if (VERTEX.z > shoulder && joined.z > 0.5) {
			VERTEX.z = 0.5;
		} else if (VERTEX.z < -shoulder && joined.w > 0.5) {
			VERTEX.z = -0.5;
		}
	}
	spot = VERTEX;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// While a wave runs every brick falls to one middle tone: darker than the floor, quieter than
// the toys. Its hue stays, so the maze is still the one the player built.
vec3 resting(vec3 color) {
	float light = dot(color, vec3(0.3, 0.55, 0.15));
	vec3 even = color * mix(1.0, 0.36 / max(light, 0.05), 0.62);
	return mix(color, mix(even, vec3(0.36, 0.34, 0.37), 0.36), calm);
}

void fragment() {
	vec3 base = resting(COLOR.rgb);
	float worn = noise3(world_pos * 5.0);
	base *= 0.95 + 0.08 * worn;
	float flat_top = step(0.9, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
	float shade = 1.0;
	if (spot.y < height + 0.004) {
		vec2 near = abs(abs(spot.xz) - 0.24);
		shade -= 0.3 * flat_top * smoothstep(0.24, 0.145, length(near));
		vec2 uv = (world_pos.xz + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
		vec2 cell = (floor(uv * vec2(11.0, 15.0)) + 0.5) / vec2(11.0, 15.0);
		float toy = texture(brick_map, cell).g;
		shade -= 0.5 * toy * flat_top * smoothstep(0.56, 0.3, length(spot.xz));
	}
	// The foot of the brick lies in the shadow of the one next to it.
	shade *= 0.55 + 0.45 * smoothstep(-0.05, 0.4, world_pos.y);
	ALBEDO = base * room_light(world_pos) * shade;
	ROUGHNESS = 0.3 + 0.16 * worn;
	SPECULAR = 0.5 * (1.0 - 0.6 * calm);
	CLEARCOAT = 0.6 * (1.0 - 0.8 * calm);
	CLEARCOAT_ROUGHNESS = 0.15;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	EMISSION = ALBEDO * edge * edge * edge * 0.3 + vec3(1.0, 0.96, 0.88) * window_glint(ray) * 0.22 * (1.0 - calm);
}
