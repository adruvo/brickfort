// The bugs behind a toy or a brick: their bodies shine through as flat stickers with a dark edge, so
// nobody walks unseen. Drawn only where something hides them (the inverted depth test) and never over
// a bug in plain sight or over another one of these (the stencil, see enemy.gdshader). Moves like
// enemy.gdshader, without legs and wings.
shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_inverted, shadows_disabled;
stencil_mode read, write, compare_not_equal, 1;

uniform float head_from = 0.12;
uniform float strength : hint_range(0.0, 1.0) = 0.5;
uniform vec3 paper : source_color = vec3(1.0, 0.93, 0.78);
uniform vec3 ink : source_color = vec3(0.12, 0.07, 0.16);

varying vec3 spot;
varying float tone;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float t = TIME * INSTANCE_CUSTOM.z * 9.0 + phase;
	spot = VERTEX;
	tone = fract(phase) > 0.5 ? 1.12 : 0.88;
	if (abs(UV.x) > 0.5) {
		VERTEX = vec3(0.0, 0.1, 0.0);
	} else {
		VERTEX.y += abs(sin(t)) * 0.045;
		VERTEX.x += sin(t * 0.5) * 0.016;
	}
}

void fragment() {
	float head = smoothstep(head_from, head_from + 0.1, spot.z);
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 base = mix(COLOR.rgb * tone, paper, 0.2 + 0.3 * head);
	float rim = smoothstep(0.5, 0.66, edge);
	ALBEDO = mix(base, ink, rim);
	ALPHA = mix(strength, 0.85, rim);
}
