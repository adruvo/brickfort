// The bath mat: soft tufted rows in two pale tones, a scalloped wave around the edge and
// faint cell tiles. Everything is computed from the world position.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec2 half_size = vec2(6.4, 8.4);
uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 base_color : source_color = vec3(0.42, 0.68, 0.7);
uniform vec3 row_color : source_color = vec3(0.26, 0.54, 0.62);
uniform vec3 wave_color : source_color = vec3(0.15, 0.47, 0.68);
uniform vec3 foam_color : source_color = vec3(0.86, 0.9, 0.88);

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 edge = half_size - abs(p);
	float border = min(edge.x, edge.y);
	vec2 in_grid = step(abs(p), grid_half);
	float inside = in_grid.x * in_grid.y;
	vec2 cell = floor(p + grid_half);
	float checker = mod(cell.x + cell.y, 2.0);
	vec3 color = mix(base_color, row_color, checker * 0.55 * inside);
	// A bubble in every fourth cell.
	vec2 local = fract(p + grid_half) - 0.5;
	float pick = step(0.72, hash(cell));
	float rim = smoothstep(0.17, 0.2, length(local)) * (1.0 - smoothstep(0.23, 0.26, length(local)));
	color = mix(color, foam_color, rim * pick * inside * 0.75);
	// The wave: blue water with a scalloped edge and a line of foam.
	float along = edge.x < edge.y ? p.y : p.x;
	float scallop = 0.62 + 0.1 * sin(along * 6.2832);
	float water = 1.0 - smoothstep(scallop - 0.02, scallop + 0.02, border);
	float foam = smoothstep(scallop - 0.14, scallop - 0.1, border) * water;
	color = mix(color, wave_color, water);
	color = mix(color, foam_color, foam);
	color = mix(color, foam_color, 1.0 - smoothstep(0.1, 0.13, border));
	color = mix(hushed(color, 0.8), quiet_floor(color, vec3(0.3, 0.55, 0.62)), inside);
	// Tufts.
	float tuft = sin(p.x * 42.0) * sin(p.y * 42.0);
	color *= 0.93 + 0.06 * tuft + 0.05 * hash(floor(p * 60.0));
	ALBEDO = color * room_light(world_pos) * floor_contact(p);
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
	NORMAL_MAP = vec3(0.5 + 0.16 * cos(p.x * 42.0), 0.5 + 0.16 * cos(p.y * 42.0), 1.0);
	NORMAL_MAP_DEPTH = 0.7;
}
