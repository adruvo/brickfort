// The patchwork quilt in the attic: one faded patch per cell with a small print, stitches
// along the seams and a wide border. Everything is computed from the world position.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec2 half_size = vec2(6.4, 8.4);
uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 border_color : source_color = vec3(0.42, 0.2, 0.28);
uniform vec3 thread : source_color = vec3(0.92, 0.85, 0.7);

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec3 patch_color(float pick) {
	if (pick < 0.22) {
		return vec3(0.6, 0.5, 0.36);
	}
	if (pick < 0.44) {
		return vec3(0.53, 0.43, 0.39);
	}
	if (pick < 0.64) {
		return vec3(0.45, 0.5, 0.46);
	}
	if (pick < 0.84) {
		return vec3(0.63, 0.54, 0.43);
	}
	return vec3(0.47, 0.44, 0.5);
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
	vec2 local = fract(p + grid_half) - 0.5;
	float pick = hash(cell);
	vec3 color = patch_color(pick);
	// Prints: dots, stripes or nothing.
	float print = hash(cell + 17.0);
	vec2 grain = fract(local * 4.0) - 0.5;
	float dots = 1.0 - smoothstep(0.12, 0.18, length(grain));
	float stripes = smoothstep(0.3, 0.36, abs(fract(local.x * 5.0) - 0.5));
	float mark = print < 0.3 ? dots : (print < 0.55 ? stripes : 0.0);
	color *= 1.0 + 0.11 * mark;
	// Seams with dashed stitches next to them.
	float seam = max(abs(local.x), abs(local.y));
	color *= 1.0 - 0.28 * smoothstep(0.478, 0.5, seam);
	float line = smoothstep(0.42, 0.43, seam) * (1.0 - smoothstep(0.445, 0.455, seam));
	float run = abs(local.x) > abs(local.y) ? local.y : local.x;
	float dash = step(0.4, fract(run * 9.0));
	color = mix(color, thread, line * dash * 0.4);
	// The border.
	vec3 edge_color = border_color;
	float square = step(0.5, fract((p.x + p.y) * 0.5));
	edge_color = mix(edge_color, vec3(0.75, 0.55, 0.25), square * smoothstep(0.3, 0.33, border) * (1.0 - smoothstep(0.62, 0.65, border)));
	edge_color = mix(edge_color, thread, 0.6 * (1.0 - smoothstep(0.08, 0.1, border)));
	color = mix(hushed(edge_color, 0.8), quiet_floor(color, vec3(0.62, 0.54, 0.43)), inside);
	// Soft padding: patches are puffed up in the middle.
	color *= 0.94 + 0.09 * (1.0 - seam * 2.0) + 0.05 * hash(floor(p * 80.0));
	ALBEDO = color * room_light(world_pos) * floor_contact(p);
	ROUGHNESS = 0.95;
	SPECULAR = 0.08;
	NORMAL_MAP = vec3(0.5 + local * 0.45 * smoothstep(0.3, 0.5, seam) * inside, 1.0);
	NORMAL_MAP_DEPTH = 0.8;
}
