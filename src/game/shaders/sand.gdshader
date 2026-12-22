// The sandbox in the garden: pale raked sand with faint cells. Everything is computed from
// the world position.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 sand_color : source_color = vec3(0.74, 0.62, 0.45);
uniform vec3 dark_color : source_color = vec3(0.64, 0.51, 0.35);

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 in_grid = step(abs(p), grid_half);
	float inside = in_grid.x * in_grid.y;
	vec2 cell = floor(p + grid_half);
	float checker = mod(cell.x + cell.y, 2.0);
	vec3 color = mix(sand_color, dark_color, checker * 0.42 * inside);
	// Rake lines outside of the cells, a pebble here and there inside.
	float rake = sin(p.y * 16.0 + sin(p.x * 1.7) * 2.2);
	color = mix(color, dark_color, (1.0 - inside) * 0.5 * smoothstep(0.2, 0.9, rake));
	vec2 local = fract(p + grid_half) - 0.5;
	vec2 off = vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5;
	float pebble = 1.0 - smoothstep(0.05, 0.07, length(local - off * 0.7));
	color = mix(color, vec3(0.5, 0.47, 0.47), pebble * step(0.7, hash(cell)) * 0.5);
	color = mix(hushed(color, 0.8), quiet_floor(color, vec3(0.58, 0.53, 0.43)), inside);
	color *= 0.95 + 0.09 * hash(floor(p * 46.0));
	ALBEDO = color * room_light(world_pos) * floor_contact(p);
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
}
