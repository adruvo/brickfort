// Behind a window: a night with a moon behind thin clouds, stars, roofs and bare trees. As a disc
// it fills a round window.
shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec3 high : source_color = vec3(0.02, 0.04, 0.09);
uniform vec3 low : source_color = vec3(0.08, 0.13, 0.22);
uniform vec3 land : source_color = vec3(0.01, 0.014, 0.022);
uniform vec3 disc_tint : source_color = vec3(0.9, 0.93, 1.0);
uniform vec2 disc_at = vec2(0.64, 0.72);
uniform float disc_size = 0.075;
// Width of the window for its height.
uniform vec2 shape = vec2(1.0);
uniform bool disc = false;
// How far up the roofs go, 0 for none.
uniform float roofs = 1.0;
// Cells with a star or none over the height of the picture: more are smaller.
uniform float stars = 26.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	if (disc && length(UV - 0.5) > 0.5) {
		discard;
	}
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	vec2 p = uv * shape;
	vec3 color = mix(low, high, smoothstep(0.15, 0.95, uv.y));
	float d = length(p - disc_at * shape);
	float cloud = texture(grain, vec2(p.x * 0.3 + TIME * 0.0012, p.y * 0.9)).r;
	vec2 cell = floor(p * stars);
	float star = step(0.965, hash(cell)) * smoothstep(0.14, 0.03, length(fract(p * stars) - 0.5));
	color += star * 0.5 * smoothstep(0.55, 0.4, cloud);
	color += disc_tint * (0.3 * exp(-d * 7.0) + 0.12 * exp(-d * 2.4));
	float body = smoothstep(disc_size, disc_size - 0.008, d);
	color = mix(color, disc_tint * (0.72 + 0.4 * texture(grain, p * 1.7).r), body);
	color = mix(color, mix(low, disc_tint, 0.35 * exp(-d * 4.0)), 0.6 * smoothstep(0.5, 0.75, cloud));
	float roof = 0.13 + 0.09 * abs(fract(uv.x * 2.3 + 0.2) - 0.5) * 2.0;
	roof = max(roof, 0.26 * step(abs(fract(uv.x * 2.3) - 0.62), 0.035));
	color = mix(color, land, step(uv.y, roof * roofs));
	ALBEDO = color;
}
