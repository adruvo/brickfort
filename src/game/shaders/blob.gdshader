// A soft round shadow on the floor, hidden behind bricks: under marbles and planes in flight.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec4 color : source_color = vec4(0.1, 0.06, 0.14, 0.32);

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = color.rgb;
	ALPHA = (1.0 - smoothstep(0.35, 1.0, d)) * color.a;
}
