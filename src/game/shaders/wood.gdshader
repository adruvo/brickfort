// Wooden floor boards around the rug.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec3 wood_color : source_color = vec3(0.50, 0.33, 0.21);
uniform float fade_start = 9.0;
uniform float fade_end = 22.0;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float board = floor(p.x / 1.7);
	float along = p.y + hash(vec2(board, 3.0)) * 7.0;
	float plank = floor(along / 6.0);
	float tone = hash(vec2(board, plank));
	vec3 color = wood_color * (0.82 + 0.3 * tone);
	float grain = sin(p.y * 9.0 + sin(p.x * 14.0 + tone * 20.0) * 1.6);
	color *= 0.96 + 0.04 * grain;
	float gap_x = smoothstep(0.0, 0.035, abs(fract(p.x / 1.7) - 0.5) * 2.0 - 0.96 + 0.035);
	float gap_y = smoothstep(0.0, 0.01, abs(fract(along / 6.0) - 0.5) * 2.0 - 0.99 + 0.01);
	color *= 1.0 - 0.45 * max(gap_x, gap_y);
	// The room falls into soft shade away from the rug.
	float far = smoothstep(fade_start, fade_end, length(p));
	ALBEDO = mix(color * room_light(world_pos), color * vec3(0.42, 0.4, 0.5), far);
	ROUGHNESS = 0.55;
	SPECULAR = 0.35;
}
