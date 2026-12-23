// The wall behind a room: 0 striped wallpaper with a damask print over dark panels, 1 small
// glazed tiles under plaster, 2 rough boards of a roof, 3 bathroom tiles with a dark line, 4 the
// hedge and the sky behind the garden. A lamp lights a pool on it.
shader_type spatial;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform int style = 0;
uniform vec3 base : source_color = vec3(0.2);
uniform vec3 second : source_color = vec3(0.15);
uniform vec3 panel : source_color = vec3(0.1);
uniform float panel_height = 3.4;
// Where a lamp lights the wall, along it and up, how strong and how wide.
uniform vec2 shine_at = vec2(0.0, 6.0);
uniform vec3 shine = vec3(0.0);
uniform float shine_size = 0.05;
uniform float corner = -18.0;

varying vec3 way;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	way = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	float along = abs(way.x) > 0.5 ? world_pos.z : world_pos.x;
	vec2 p = vec2(along, world_pos.y);
	vec4 worn = texture(grain, p * 0.05 + 0.2);
	vec4 near = texture(grain, p * 0.23);
	float big = worn.r;
	vec3 color = base;
	float rough = 0.95;
	if (style == 0) {
		float stripe = smoothstep(0.47, 0.5, abs(fract(p.x / 1.5) - 0.5) * 2.0);
		color = mix(base, second, stripe);
		vec2 q = vec2(p.x / 1.5, p.y / 2.2 + 0.5 * mod(floor(p.x / 1.5), 2.0));
		vec2 local = (fract(q) - 0.5) * vec2(1.5, 2.2);
		float r = length(local * vec2(1.25, 0.75));
		float a = atan(local.x, local.y);
		float leaf = r * (1.0 + 0.4 * cos(a * 4.0) + 0.16 * cos(a * 10.0));
		float ornament = smoothstep(0.03, 0.012, abs(leaf - 0.34)) + smoothstep(0.17, 0.14, leaf);
		color = mix(color, second * 1.6, 0.55 * ornament);
		// Damp and lighter squares where pictures hung.
		color *= 0.62 + 0.66 * big;
	} else if (style == 1 || style == 3) {
		color = base * (0.66 + 0.6 * big) * (0.9 + 0.2 * near.g);
		float rim = style == 1 ? 7.6 : 8.4;
		if (p.y < rim) {
			vec2 tile = style == 1 ? vec2(1.3, 0.65) : vec2(1.05, 1.05);
			vec2 q = vec2(p.x / tile.x + 0.5 * mod(floor(p.y / tile.y), 2.0) * float(style == 1), p.y / tile.y);
			vec2 local = abs(fract(q) - 0.5);
			float gap = max(smoothstep(0.478, 0.49, local.x), smoothstep(0.455, 0.475, local.y));
			vec3 glaze = second;
			if (style == 3 && floor(q.y) == 6.0) {
				glaze = panel;
			}
			color = mix(glaze * (0.76 + 0.3 * hash2(floor(q)) + 0.14 * near.r), second * 0.35, gap);
			rough = mix(0.3, 0.95, gap);
		}
	} else if (style == 2) {
		vec3 wood = boards(p.y, p.x, 1.15, 13.0);
		color = mix(base, second, wood.z) * (0.42 + 0.78 * wood.x) * (1.0 - 0.8 * wood.y);
	} else {
		// Leaves in three depths, the sky above them.
		float edge = 6.4 + 1.6 * worn.r + 0.9 * near.r;
		float leaves = near.r * 0.6 + near.g * 0.5;
		vec3 hedge = mix(second, base, smoothstep(0.35, 0.8, leaves)) * (0.45 + 0.55 * smoothstep(0.0, edge, p.y));
		color = p.y < edge ? hedge : panel;
	}
	if ((style == 0 || style == 1) && p.y < panel_height) {
		vec2 local = vec2(abs(fract(p.x / 2.6) - 0.5) * 2.6, p.y);
		float inner = min(1.0 - local.x, min(local.y - 0.9, panel_height - 0.55 - local.y));
		float fibre = texture(grain, vec2(p.x * 0.4, p.y * 0.07)).a;
		color = panel * (0.5 + 0.7 * fibre);
		color *= 1.0 - 0.55 * smoothstep(0.06, 0.0, abs(inner)) + 0.35 * smoothstep(0.05, 0.0, abs(inner - 0.09));
		color *= 1.0 + 0.6 * smoothstep(0.12, 0.03, abs(panel_height - 0.1 - p.y));
		rough = 0.5;
	}
	float far = length((p - shine_at) * vec2(0.8, 1.0));
	float pooled = exp(-far * far * shine_size);
	float fold = 1.0 - 0.55 * exp(-abs(along - corner) * 0.5);
	color *= fold * (0.7 + 0.3 * smoothstep(0.0, 3.0, p.y));
	ALBEDO = color;
	EMISSION = color * (shine * pooled * lit + moon_tint * 0.6 * lit + small_lights(world_pos, way));
	ROUGHNESS = rough;
	SPECULAR = 0.2;
}
