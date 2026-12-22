// The way the bugs walk: a soft lane with chevrons that have a dark edge, so they read
// on light and on dark floors. INSTANCE_CUSTOM.x runs from 0 at the entry to 1 at the toy box:
// the closer to the box, the hotter the color while a wave runs. The chevrons drift slowly while the
// maze is built and stand still under the bugs: they show the way themselves (PathLayer.drift).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

global uniform float calm;
uniform vec3 color : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 danger : source_color = vec3(0.9, 0.16, 0.1);
uniform float strength = 0.6;
uniform float drift = 0.0;
// How much of the danger color this lane takes on.
uniform float threat = 0.0;

// 1 after a loss: the whole way they came burns red.
uniform float alarm = 0.0;

varying float near_box;

void vertex() {
	near_box = INSTANCE_CUSTOM.x;
}

float chevron(vec2 uv, float grow) {
	float along = fract(uv.y - abs(uv.x) * 0.9 + drift);
	float body = smoothstep(0.0 - grow, 0.07 - grow, along) * (1.0 - smoothstep(0.24 + grow, 0.31 + grow, along));
	float lane = 1.0 - smoothstep(0.24 + grow, 0.33 + grow, abs(uv.x));
	return body * lane;
}

void fragment() {
	vec2 uv = UV - 0.5;
	float core = chevron(uv, 0.0);
	float halo = chevron(uv, 0.05);
	float heat = threat * near_box * near_box * (0.35 + 0.65 * calm);
	vec3 tone = mix(mix(color, danger, heat), vec3(1.0, 0.22, 0.12), alarm);
	float lane = (1.0 - smoothstep(0.3, 0.46, abs(uv.x))) * threat * (0.08 + 0.2 * heat);
	ALBEDO = mix(tone * 0.4, tone, max(core, step(halo, 0.01)));
	lane = max(lane, (1.0 - smoothstep(0.3, 0.46, abs(uv.x))) * 0.3 * alarm);
	ALPHA = max(max(core, halo * 0.45) * mix(strength, 1.0, alarm) * (1.0 + 0.35 * heat), lane);
}
