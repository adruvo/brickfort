// The sign of a toy that works slowly (WhimCatalog): a moon on a dark disc when it drowses, a jagged
// line when it quarrels with the one beside it. It faces the camera and stands still.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, depth_test_disabled;

varying flat float quarrel;

void vertex() {
	quarrel = INSTANCE_CUSTOM.x;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

float ink(float d) {
	float w = fwidth(d);
	return smoothstep(w, -w, d);
}

void fragment() {
	vec2 q = (UV - 0.5) * vec2(2.0, -2.0);
	float disc = length(q) - 0.94;
	float rim = abs(length(q) - 0.86) - 0.06;
	float moon = max(length(q + vec2(0.06, 0.0)) - 0.56, 0.47 - length(q - vec2(0.24, 0.16)));
	float jag = abs(abs(fract(q.x * 1.25 + 0.5) - 0.5) * 1.1 - 0.275 - q.y) * 0.65 - 0.085;
	jag = max(jag, abs(q.x) - 0.6);
	vec3 color = vec3(0.02, 0.022, 0.035);
	color = mix(color, vec3(0.5, 0.46, 0.34), ink(rim));
	color = mix(color, vec3(0.9, 0.78, 0.48), ink(moon) * (1.0 - quarrel));
	color = mix(color, vec3(0.88, 0.38, 0.2), ink(jag) * quarrel);
	ALBEDO = color;
	ALPHA = ink(disc) * 0.96;
}
