// Flat ring on the floor: range circles and splash rings. A range circle (outline > 0) gets a
// dark rim outside the bright edge, so it reads on a light rug, and dashes that turn slowly.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled;

uniform vec4 color : source_color = vec4(1.0);
uniform float fill = 0.12;
uniform float edge = 0.9;
uniform float fade = 1.0;
uniform float outline = 0.0;

void fragment() {
	vec2 p = UV - 0.5;
	float d = length(p) * 2.0;
	float ring = smoothstep(0.9, 0.95, d) * (1.0 - smoothstep(0.97, 1.0, d));
	float disc = 1.0 - smoothstep(0.97, 1.0, d);
	vec3 albedo = color.rgb;
	float alpha = ring * edge + disc * fill;
	if (outline > 0.0) {
		// The fill grows toward the edge, so the middle of the circle stays clear.
		float inner = disc * fill * (0.45 + 0.9 * smoothstep(0.35, 0.95, d));
		float dashes = step(0.5, fract(atan(p.y, p.x) * 7.6394 + TIME * 0.35));
		float band = smoothstep(0.87, 0.9, d) * (1.0 - smoothstep(0.96, 0.975, d));
		float rim = smoothstep(0.955, 0.975, d) * (1.0 - smoothstep(0.995, 1.0, d));
		float lit = band * mix(0.55, 1.0, dashes);
		albedo = mix(color.rgb, vec3(0.16, 0.12, 0.22), rim * (1.0 - lit));
		alpha = max(max(inner, lit * edge), rim * 0.7 * outline);
	}
	ALBEDO = albedo;
	ALPHA = alpha * fade * color.a;
}
