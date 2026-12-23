// Health bars above bugs that are hurt, always facing the camera: a rounded dark pill with
// the health in it. INSTANCE_CUSTOM: x share of health left, y how solid it is.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled;

global uniform float color_safe;
varying float health;
varying float solid;

void vertex() {
	health = INSTANCE_CUSTOM.x;
	solid = INSTANCE_CUSTOM.y;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	float scale = length(MODEL_MATRIX[0].xyz);
	vec3 world = origin + (right * VERTEX.x + up * VERTEX.y) * scale;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	// The card is five times as wide as it is high.
	vec2 p = (UV - 0.5) * vec2(5.0, 1.0);
	float d = length(vec2(max(abs(p.x) - 2.0, 0.0), p.y));
	float inner = length(vec2(max(abs(p.x) - 2.0, 0.0), p.y)) + 0.17;
	float filled = step(p.x, -2.36 + health * 4.72);
	// Red to green, or orange to blue for players who tell red and green apart badly.
	vec3 low = mix(vec3(0.78, 0.2, 0.13), vec3(0.92, 0.5, 0.08), color_safe);
	vec3 high = mix(vec3(0.52, 0.72, 0.36), vec3(0.3, 0.56, 0.9), color_safe);
	vec3 good = mix(low, high, smoothstep(0.25, 0.6, health));
	good = mix(good, vec3(1.0), 0.25 * step(p.y, -0.08));
	vec3 empty = vec3(0.12, 0.11, 0.12);
	ALBEDO = mix(vec3(0.02, 0.018, 0.02), mix(empty, good, filled), step(inner, 0.5));
	ALPHA = step(d, 0.5) * solid;
}
