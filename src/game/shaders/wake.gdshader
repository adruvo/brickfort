// Rings on the water around a bug that wades, all bugs in one draw call.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

global uniform float lit;
varying float turn;

void vertex() {
	turn = INSTANCE_CUSTOM.x;
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float t = fract(TIME * 0.35 + turn);
	float far = mix(0.45, 0.95, t);
	float ring = smoothstep(0.07, 0.0, abs(d - far)) * (1.0 - t);
	float near = smoothstep(0.08, 0.0, abs(d - 0.42)) * 0.8;
	ALBEDO = vec3(0.6, 0.82, 0.76) * lit;
	ALPHA = clamp(ring + near, 0.0, 1.0) * 0.62;
}
