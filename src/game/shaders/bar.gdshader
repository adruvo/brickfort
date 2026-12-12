// Health bars above damaged enemies, always facing the camera.
// INSTANCE_CUSTOM.x = share of health left.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled;

varying float health;

void vertex() {
	health = INSTANCE_CUSTOM.x;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	float scale = length(MODEL_MATRIX[0].xyz);
	vec3 world = origin + (right * VERTEX.x + up * VERTEX.y) * scale;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	vec2 inner = abs(UV - 0.5) * 2.0;
	float frame = step(0.86, inner.x) + step(0.55, inner.y);
	float filled = step(UV.x, 0.07 + health * 0.86);
	vec3 good = mix(vec3(0.95, 0.25, 0.2), vec3(0.3, 0.85, 0.35), smoothstep(0.25, 0.6, health));
	vec3 color = mix(vec3(0.16, 0.12, 0.2), good, filled);
	ALBEDO = frame > 0.5 ? vec3(0.1, 0.07, 0.14) : color;
}
