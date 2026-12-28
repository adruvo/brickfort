// The sign of a toy that is under water and silent: a drop on a dark disc, struck through. Without the
// stroke it says that the next tide will reach the toy. It
// faces the camera and stands still.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, depth_test_disabled;

varying float silent;

void vertex() {
	silent = INSTANCE_CUSTOM.x;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

float ink(float d) {
	float w = fwidth(d);
	return smoothstep(w, -w, d);
}

void fragment() {
	vec2 q = (UV - 0.5) * vec2(2.0, -2.0);
	float disc = length(q) - 0.94;
	float rim = abs(length(q) - 0.86) - 0.07;
	vec2 b = q + vec2(0.0, 0.16);
	float drop = length(b) - 0.36;
	// The tip: two sides that close above the round belly.
	float tip = max(abs(b.x) * 0.87 + b.y * 0.5 - 0.36, -b.y + 0.12);
	drop = min(drop, tip);
	float along = (q.x + q.y) * 0.7071;
	float across = (q.x - q.y) * 0.7071;
	float strike = max(abs(across) - 0.085, abs(along) - 0.8);
	float gap = max(abs(across) - 0.17, abs(along) - 0.8);
	vec3 color = vec3(0.012, 0.022, 0.028);
	color = mix(color, vec3(0.2, 0.62, 0.68), ink(rim));
	color = mix(color, vec3(0.36, 0.78, 0.84), ink(drop));
	color = mix(color, vec3(0.012, 0.022, 0.028), ink(gap) * silent);
	color = mix(color, vec3(0.93, 0.3, 0.16), ink(strike) * silent);
	ALBEDO = color;
	ALPHA = ink(disc) * 0.96;
}
