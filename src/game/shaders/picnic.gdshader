// The picnic blanket on the kitchen floor: calm woven checks inside the play area, a
// bold gingham border around it.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec2 half_size = vec2(6.4, 8.4);
uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 base_color : source_color = vec3(0.72, 0.68, 0.55);
uniform vec3 check_color : source_color = vec3(0.38, 0.55, 0.52);
uniform vec3 border_color : source_color = vec3(0.75, 0.16, 0.16);

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 cell = floor(p + grid_half);
	float inside = step(abs(p.x), grid_half.x) * step(abs(p.y), grid_half.y);
	// One tone per cell row plus one per cell column gives gingham on the sim grid.
	float tone = mod(cell.x, 2.0) + mod(cell.y, 2.0);
	vec3 field = mix(base_color, check_color, tone * 0.24);
	vec2 fine = step(0.5, fract(p * 1.6));
	vec3 band = mix(vec3(0.78, 0.75, 0.69), border_color, (fine.x + fine.y) * 0.5);
	vec2 edge = half_size - abs(p);
	float rim = min(edge.x, edge.y);
	vec3 color = mix(hushed(band, 0.8), quiet_floor(field, vec3(0.7, 0.66, 0.54)), inside);
	color = mix(color, border_color * 0.8, 1.0 - smoothstep(0.08, 0.12, rim));
	float weave = sin(p.x * 70.0) * sin(p.y * 70.0);
	color *= 0.94 + 0.05 * weave + 0.05 * hash(floor(p * 90.0));
	ALBEDO = color * room_light(world_pos) * floor_contact(p);
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
	NORMAL_MAP = vec3(0.5 + 0.1 * cos(p.x * 70.0), 0.5 + 0.1 * cos(p.y * 70.0), 1.0);
	NORMAL_MAP_DEPTH = 0.5;
}
