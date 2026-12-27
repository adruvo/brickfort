// The soft light on the floor under a heap of bugs (HeapLight). COLOR is its tint and strength.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ALPHA = (1.0 - smoothstep(0.3, 1.0, d)) * COLOR.a;
}
