// The lawn around the sandbox: mown stripes, blades and a few daisies, from the world
// position.
shader_type spatial;

#include "room.gdshaderinc"

uniform vec3 light_color : source_color = vec3(0.33, 0.46, 0.25);
uniform vec3 dark_color : source_color = vec3(0.25, 0.38, 0.21);

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float stripe = smoothstep(-0.12, 0.12, sin((p.x + p.y * 0.35) * 1.15));
	vec3 color = mix(light_color, dark_color, stripe * 0.7);
	float blade = hash(floor(vec2(p.x * 22.0, p.y * 9.0 + hash(vec2(floor(p.x * 22.0), 1.0)) * 4.0)));
	color *= 0.86 + 0.2 * blade;
	vec2 cell = floor(p * 0.8);
	vec2 local = fract(p * 0.8) - 0.5 - (vec2(hash(cell + 2.0), hash(cell + 5.0)) - 0.5) * 0.6;
	float petal = 1.0 - smoothstep(0.07, 0.085, length(local) * (1.0 + 0.25 * sin(atan(local.y, local.x) * 7.0)));
	float daisy = step(0.8, hash(cell));
	color = mix(color, vec3(0.95, 0.95, 0.9), petal * daisy);
	color = mix(color, vec3(0.95, 0.75, 0.2), (1.0 - smoothstep(0.025, 0.035, length(local))) * daisy);
	ALBEDO = color * room_light(world_pos);
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
}
