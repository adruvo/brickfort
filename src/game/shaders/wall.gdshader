// The big walls of a room: wallpaper with stars, kitchen tiles, bath tiles or roof boards, brighter
// around the window and darker in the corners. Everything is worked out from the world position.
shader_type spatial;

uniform int style = 0;
uniform vec3 base : source_color = vec3(0.6);
uniform vec3 second : source_color = vec3(0.5);
uniform vec3 accent : source_color = vec3(1.0);
uniform vec3 light : source_color = vec3(1.0, 0.9, 0.7);
// Where the window is: along the wall and up.
uniform vec2 window_at = vec2(0.0, 8.0);
// Where the wall ends in a corner.
uniform float corner = -18.0;
uniform float panel_height = 0.0;

varying vec3 world_pos;
varying vec3 way;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	way = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

float star(vec2 p, float size) {
	float a = atan(p.x, p.y);
	float r = length(p) * (1.0 + 0.42 * cos(a * 5.0));
	return 1.0 - smoothstep(size * 0.85, size, r);
}

void fragment() {
	float along = abs(way.x) > 0.5 ? world_pos.z : world_pos.x;
	vec2 p = vec2(along, world_pos.y);
	vec3 color = base;
	float rough = 0.92;
	if (style == 0) {
		float stripe = smoothstep(0.46, 0.5, abs(fract(p.x / 2.4) - 0.5) * 2.0);
		color = mix(base, second, stripe * 0.6);
		vec2 cell = vec2(floor(p.x / 2.4), floor(p.y / 2.0 + 0.5 * mod(floor(p.x / 2.4), 2.0)));
		vec2 local = vec2(fract(p.x / 2.4) - 0.5, fract(p.y / 2.0 + 0.5 * mod(cell.x, 2.0)) - 0.5);
		color = mix(color, accent, 0.6 * star(local * vec2(2.4, 2.0), 0.2 + 0.08 * hash(cell)));
	} else if (style == 1) {
		vec2 q = vec2(p.x / 1.9 + 0.5 * mod(floor(p.y / 0.95), 2.0), p.y / 0.95);
		vec2 local = abs(fract(q) - 0.5);
		float line = max(smoothstep(0.475, 0.49, local.x), smoothstep(0.44, 0.47, local.y));
		color = mix(base * (0.95 + 0.08 * hash(floor(q))), second, line);
		color = mix(color, accent, step(0.86, hash(floor(q) + 4.0)) * (1.0 - line) * 0.55);
		rough = mix(0.25, 0.9, line);
	} else if (style == 2) {
		vec2 q = p / 1.5;
		vec2 local = abs(fract(q) - 0.5);
		float line = smoothstep(0.465, 0.485, max(local.x, local.y));
		float band = step(6.0, floor(q.y)) * step(floor(q.y), 6.0);
		color = mix(base * (0.96 + 0.07 * hash(floor(q))), accent, band * (0.5 + 0.5 * step(0.5, fract((q.x + q.y) * 0.5))));
		color = mix(color, second, line);
		rough = mix(0.2, 0.9, line);
	} else {
		float board = floor(p.y / 1.15);
		float tone = hash(vec2(board, floor(p.x / 9.0 + hash(vec2(board, 1.0)) * 3.0)));
		color = mix(base, second, tone);
		color *= 0.94 + 0.08 * sin(p.x * 1.4 + sin(p.y * 9.0) * 2.0 + tone * 9.0);
		color *= 1.0 - 0.5 * smoothstep(0.95, 1.0, abs(fract(p.y / 1.15) - 0.5) * 2.0);
	}
	if (p.y < panel_height) {
		// White wooden panels below the wallpaper.
		vec2 local = vec2(abs(fract(p.x / 2.4) - 0.5) * 2.4, p.y);
		float inner = smoothstep(0.0, 0.06, min(1.02 - local.x, min(local.y - 0.95, panel_height - 0.45 - local.y)));
		color = accent * mix(1.0, 0.92, inner);
		color *= 1.0 - 0.25 * (1.0 - smoothstep(0.0, 0.09, panel_height - p.y));
		rough = 0.6;
	}
	float far = length((p - window_at) * vec2(0.7, 1.0));
	float shine = exp(-far * far * 0.012);
	float fold = 1.0 - 0.45 * exp(-abs(along - corner) * 0.55);
	float low = 0.72 + 0.28 * smoothstep(0.0, 3.0, p.y);
	ALBEDO = color * mix(vec3(0.86, 0.82, 0.88), vec3(1.08), shine) * fold * low;
	EMISSION = color * light * shine * 0.16;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
}
