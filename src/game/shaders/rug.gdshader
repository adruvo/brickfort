// The bedroom rug: woven fibers, a border pattern and faint cell tiles. Everything is computed from the world position.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec2 half_size = vec2(6.4, 8.4);
uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 base_color : source_color = vec3(0.42, 0.61, 0.47);
uniform vec3 band_color : source_color = vec3(0.95, 0.87, 0.68);
uniform vec3 accent_color : source_color = vec3(0.85, 0.36, 0.26);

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
	vec3 color = base_color;
	// Checker of cells inside the play area, so the grid reads without lines.
	vec2 cell = floor(p + grid_half);
	float checker = mod(cell.x + cell.y, 2.0);
	vec2 in_grid = step(abs(p), grid_half);
	color *= 1.0 - 0.055 * checker * in_grid.x * in_grid.y;
	// Small diamonds in the middle of every second cell.
	vec2 local = fract(p + grid_half) - 0.5;
	float diamond = 1.0 - smoothstep(0.09, 0.11, abs(local.x) + abs(local.y));
	color = mix(color, band_color, diamond * checker * in_grid.x * in_grid.y * 0.35);
	// Border bands outside the play area.
	float band = smoothstep(0.52, 0.56, border) * (1.0 - smoothstep(0.78, 0.82, border));
	float thin = smoothstep(0.2, 0.23, border) * (1.0 - smoothstep(0.33, 0.36, border));
	float zig = step(0.5, fract((p.x + p.y) * 1.5)) * step(0.5, fract((p.x - p.y) * 1.5));
	color = mix(color, band_color, band);
	color = mix(color, accent_color, band * zig);
	color = mix(color, accent_color, thin);
	color = mix(hushed(color, 0.8), quiet_floor(color, base_color), in_grid.x * in_grid.y);
	// Woven fibers.
	float weave = sin(p.x * 60.0) * sin(p.y * 60.0);
	float fuzz = hash(floor(p * 90.0));
	color *= 0.93 + 0.05 * weave + 0.07 * fuzz;
	vec3 lit = color * room_light(world_pos);
	// Warm sun on a green rug turned acid yellow. Real wool bleaches in the sun: it goes toward cream.
	float sun = sun_mask(world_pos) * (1.0 - calm * 0.45);
	vec3 bleached = vec3(1.0, 0.93, 0.78) * dot(lit, vec3(0.3, 0.59, 0.11)) * 1.12;
	ALBEDO = mix(lit, bleached, 0.5 * sun) * floor_contact(p);
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
	NORMAL_MAP = vec3(0.5 + 0.12 * cos(p.x * 60.0), 0.5 + 0.12 * cos(p.y * 60.0), 1.0);
	NORMAL_MAP_DEPTH = 0.6;
}
