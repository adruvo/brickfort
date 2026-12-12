// Unshaded soft additive shape: beams, tracers, water, sparkles, dust motes.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0);
uniform float fade = 1.0;
uniform bool round_shape = false;

void fragment() {
	vec2 uv = abs(UV - 0.5) * 2.0;
	float soft = round_shape ? 1.0 - smoothstep(0.0, 1.0, length(uv)) : 1.0 - smoothstep(0.2, 1.0, uv.x);
	ALBEDO = color * COLOR.rgb;
	ALPHA = soft * fade * COLOR.a;
}
