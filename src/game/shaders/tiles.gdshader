// Kitchen floor: big glazed tiles in two tones with grout lines and a few speckles.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec3 light_tile : source_color = vec3(0.64, 0.63, 0.57);
uniform vec3 dark_tile : source_color = vec3(0.2, 0.38, 0.42);
uniform vec3 grout : source_color = vec3(0.4, 0.4, 0.38);
uniform float size = 2.2;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz / size + 0.5;
	vec2 tile = floor(p);
	vec2 local = abs(fract(p) - 0.5);
	float line = smoothstep(0.478, 0.49, max(local.x, local.y));
	float checker = mod(tile.x + tile.y, 2.0);
	vec3 color = mix(light_tile, dark_tile, checker);
	color *= 0.95 + 0.09 * hash(tile);
	color *= 0.97 + 0.05 * hash(floor(world_pos.xz * 14.0));
	float far = smoothstep(9.0, 24.0, length(world_pos.xz));
	ALBEDO = mix(color, grout, line) * room_light(world_pos) * mix(vec3(1.0), vec3(0.5, 0.5, 0.62), far);
	ROUGHNESS = mix(0.28, 0.9, line);
	SPECULAR = 0.45;
}
