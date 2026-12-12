// Marching chevrons that show where the bugs will walk.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0, 1.0, 1.0);
uniform float strength = 0.6;
uniform float speed = 1.2;

varying float offset;

void vertex() {
	offset = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 uv = UV - 0.5;
	// Chevron pointing to -v (the walking direction of the quad).
	float along = fract(uv.y + abs(uv.x) * 0.9 + TIME * speed - offset);
	float chevron = smoothstep(0.0, 0.08, along) * (1.0 - smoothstep(0.22, 0.3, along));
	float lane = 1.0 - smoothstep(0.2, 0.3, abs(uv.x));
	ALBEDO = color;
	ALPHA = chevron * lane * strength;
}
