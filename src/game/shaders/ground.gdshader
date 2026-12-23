// The floor around the rug: 0 glazed tiles, 1 old boards, 2 small hexagons of a bathroom, 3 a
// lawn at night with a trodden path. It falls into the dark away from the light.
shader_type spatial;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform int style = 1;
uniform vec3 tone_a : source_color = vec3(0.3);
uniform vec3 tone_b : source_color = vec3(0.2);
uniform vec3 joint : source_color = vec3(0.05);
uniform float size = 1.7;
uniform float gloss = 0.3;
uniform vec3 dust : source_color = vec3(0.45, 0.43, 0.41);
uniform float dusty = 0.2;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Middle of the hexagon (xy) and how far its edge is (z).
vec3 hexagon(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 h = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 q = vec4(p - h.xy * s, p - (h.zw + 0.5) * s);
	vec4 near = dot(q.xy, q.xy) < dot(q.zw, q.zw) ? vec4(q.xy, h.xy) : vec4(q.zw, h.zw + 0.5);
	vec2 a = abs(near.xy);
	return vec3(near.zw, 0.5 - max(dot(a, vec2(0.5, 0.8660254)), a.x));
}

void fragment() {
	vec2 p = world_pos.xz;
	float big = texture(grain, p * 0.04 + 0.11).r;
	vec4 near = texture(grain, p * 0.17);
	vec3 color;
	float rough;
	float gap = 0.0;
	float shiny;
	if (style == 0) {
		vec2 q = p / size + 0.5;
		vec2 tile = floor(q);
		vec2 local = abs(fract(q) - 0.5);
		gap = smoothstep(0.482, 0.492, max(local.x, local.y));
		color = mix(tone_a, tone_b, mod(tile.x + tile.y, 2.0));
		color *= 0.74 + 0.3 * hash2(tile) + 0.3 * near.r;
		// Crackle in the glaze and chipped corners.
		float crack = smoothstep(0.012, 0.0, abs(near.r - 0.5)) * step(0.55, hash2(tile + 2.0));
		color *= 1.0 - 0.4 * crack;
		gap = max(gap, step(0.93, local.x + local.y + 0.09 * near.g) * step(0.7, hash2(tile + 8.0)));
		rough = 0.22 + 0.3 * big;
		shiny = gloss * (1.0 - gap);
	} else if (style == 1) {
		vec3 wood = boards(p.x, p.y, size, 8.0);
		color = mix(tone_a, tone_b, wood.z) * (0.42 + 0.72 * wood.x);
		gap = wood.y;
		color = mix(color, color * 1.6 + 0.01, 0.5 * near.b);
		rough = 0.42 + 0.3 * (1.0 - wood.x) + 0.2 * big;
		shiny = gloss * (1.0 - gap) * (0.4 + 0.6 * wood.x);
	} else if (style == 2) {
		vec3 hex = hexagon(p / size);
		gap = smoothstep(0.05, 0.03, hex.z);
		float pick = hash2(hex.xy * 2.0);
		// Dark stones form a loose flower every few tiles.
		vec2 flower = mod(hex.xy * 2.0 + 0.5, vec2(8.0, 4.0));
		float dark = step(length(flower - vec2(4.0, 2.0)), 0.8);
		color = mix(tone_a, tone_b, dark) * (0.8 + 0.28 * pick + 0.16 * near.g);
		color *= 1.0 - 0.35 * smoothstep(0.012, 0.0, abs(near.r - 0.52)) * step(0.6, pick);
		rough = 0.2 + 0.3 * near.r;
		shiny = gloss * (1.0 - gap);
	} else {
		// Blades that lie this way and that.
		vec2 bent = p + (near.rg - 0.5) * 0.7;
		float blades = max(texture(grain, vec2(bent.x * 0.9 + bent.y * 0.5, bent.y * 0.8)).g, texture(grain, vec2(bent.y * 1.3 - bent.x * 0.6, bent.x * 0.45)).a) * 1.1 - 0.12;
		float path = smoothstep(1.7, 0.9, abs(p.x + p.y * 0.14 - 9.6 + 1.2 * sin(p.y * 0.23)));
		vec3 grass = mix(tone_a, tone_b, near.r) * (0.5 + 0.9 * blades);
		color = mix(grass, joint * (0.7 + 0.6 * near.g), max(path, 0.75 * smoothstep(0.62, 0.78, big)));
		rough = 0.95;
		shiny = 0.0;
	}
	if (style != 3) {
		color = mix(color, joint, gap);
		color = mix(color, dust * 0.4, dusty * smoothstep(0.35, 0.75, big));
	}
	// The rug throws a soft dark edge.
	vec2 off = max(abs(p) - vec2(6.45, 8.45), vec2(0.0));
	float shade = 1.0 - 0.5 * exp(-length(off) * 3.4);
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float e = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 way = vec3(0.0, 1.0, 0.0);
	ALBEDO = color * shade;
	ROUGHNESS = mix(rough, 0.95, gap);
	SPECULAR = 0.4 * (1.0 - gap) * step(0.01, shiny);
	EMISSION = mirrored(ray, 0.35 + rough * 0.6) * shiny * (0.05 + 0.6 * e * e) * (0.3 + 0.7 * lamp_share(world_pos)) * shade;
	EMISSION += color * shade * (night_light(world_pos, way) + small_lights(world_pos, way));
}
