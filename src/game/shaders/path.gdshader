// Marching chevrons that show where the bugs will walk, with a soft dark edge so they read on
// light and on dark floors.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0, 1.0, 1.0);
uniform float strength = 0.6;
uniform float speed = 1.2;

float chevron(vec2 uv, float grow) {
	float along = fract(uv.y - abs(uv.x) * 0.9 + TIME * speed);
	float body = smoothstep(0.0 - grow, 0.07 - grow, along) * (1.0 - smoothstep(0.24 + grow, 0.31 + grow, along));
	float lane = 1.0 - smoothstep(0.24 + grow, 0.33 + grow, abs(uv.x));
	return body * lane;
}

void fragment() {
	vec2 uv = UV - 0.5;
	float core = chevron(uv, 0.0);
	float halo = chevron(uv, 0.05);
	ALBEDO = mix(color * 0.35, color, core);
	ALPHA = max(core, halo * 0.45) * strength;
}
