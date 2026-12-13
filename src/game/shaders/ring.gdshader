// Flat ring on the floor: range circles and splash rings.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled;

uniform vec4 color : source_color = vec4(1.0);
uniform float fill = 0.12;
uniform float edge = 0.9;
uniform float fade = 1.0;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float ring = smoothstep(0.9, 0.95, d) * (1.0 - smoothstep(0.97, 1.0, d));
	float disc = 1.0 - smoothstep(0.97, 1.0, d);
	ALBEDO = color.rgb;
	ALPHA = (ring * edge + disc * fill) * fade * color.a;
}
