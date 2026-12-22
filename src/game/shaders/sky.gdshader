// What is outside: a sky with slow clouds, a low sun and hills or roofs at the bottom.
shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 high : source_color = vec3(0.42, 0.74, 1.0);
uniform vec3 low : source_color = vec3(0.86, 0.95, 1.0);
uniform vec3 cloud : source_color = vec3(1.0);
uniform vec3 land : source_color = vec3(0.45, 0.7, 0.4);
uniform vec2 sun_at = vec2(0.7, 0.7);
uniform vec3 sun : source_color = vec3(1.0, 0.95, 0.75);
uniform float land_height = 0.24;
uniform vec2 shape = vec2(1.0);
// A round window: nothing outside the circle.
uniform bool disc = false;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float puff(vec2 p) {
	float near = 0.0;
	for (int index = 0; index < 4; index++) {
		float at = float(index);
		near = max(near, 1.0 - length((p - vec2(at * 0.13 - 0.2, 0.05 * sin(at * 2.1))) * vec2(1.0, 1.25)) / (0.1 + 0.045 * sin(at * 1.7 + 0.8)));
	}
	return smoothstep(0.0, 0.12, near) * smoothstep(-0.07, -0.05, p.y);
}

void fragment() {
	if (disc && length(UV - 0.5) > 0.5) {
		discard;
	}
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	vec3 color = mix(low, high, smoothstep(land_height, 1.0, uv.y));
	vec2 p = uv * shape;
	float d = length(p - sun_at * shape);
	color = mix(color, sun, 0.65 * exp(-d * d * 5.0));
	color = mix(color, sun * 1.15, 1.0 - smoothstep(0.1, 0.115, d));
	float drift = TIME * 0.006;
	for (int index = 0; index < 3; index++) {
		float at = float(index);
		vec2 where = vec2(fract(0.2 + at * 0.37 + drift * (1.0 + 0.3 * at)) * (shape.x + 0.8) - 0.4, (0.58 + 0.15 * at) * shape.y);
		color = mix(color, cloud, 0.85 * puff((p - where) * (1.1 - 0.15 * at)));
	}
	float hill = land_height + 0.05 * sin(uv.x * 7.0 + 0.6) + 0.02 * sin(uv.x * 19.0);
	float front = land_height * 0.62 + 0.045 * sin(uv.x * 5.0 + 3.0);
	color = mix(color, mix(land, low, 0.35), step(uv.y, hill));
	color = mix(color, land * 0.85, step(uv.y, front));
	ALBEDO = color * 1.12;
}
