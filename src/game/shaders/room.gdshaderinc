// The light of a room, shared by the floor, the bricks, the toys and the furniture: one patch of
// sun falls through the window over all of them, the rest lies in a soft tinted shade. Bricks
// and toys darken the ground next to them (brick_map, one pixel per cell).

#include "calm.gdshaderinc"

// R: a brick stands here, G: a toy stands here.
uniform sampler2D brick_map : filter_linear, repeat_disable, hint_default_black;
// 0 even light, 1 window with four panes, 2 two tall kitchen windows, 3 water ripples,
// 4 round attic window, 5 sun through leaves.
uniform int sun_patch = 0;
uniform vec3 sun_tint = vec3(1.0);
uniform vec3 shade_tint = vec3(1.0);

float soft_box(vec2 p, vec2 half_box, float soft) {
	vec2 d = smoothstep(half_box + soft, half_box - soft, abs(p));
	return d.x * d.y;
}

float leaves(vec2 p) {
	float t = TIME * 0.35;
	vec2 q = p + 0.12 * vec2(sin(t + p.y), cos(t * 0.8 + p.x));
	float a = sin(q.x * 1.1 + 1.3) * sin(q.y * 0.9 + 0.4);
	float b = sin(q.x * 2.7 + q.y * 1.1) * sin(q.y * 2.3 - q.x * 0.6 + 2.0);
	return smoothstep(-0.5, 0.45, a + b * 0.45 - 0.05 + 0.25 * smoothstep(7.0, 0.0, length(p)));
}

float ripples(vec2 p) {
	float t = TIME * 0.5;
	vec2 q = p * 0.8;
	float v = sin(q.x + 1.4 * sin(q.y * 1.3 + t)) + sin(q.y * 1.2 + 1.4 * sin(q.x * 1.1 - t * 0.8));
	return pow(1.0 - abs(v) * 0.5, 5.0);
}

// 0 in the shade, 1 in the sun. Higher things catch the light a little earlier.
float sun_mask(vec3 at) {
	vec2 p = at.xz + vec2(0.7, -0.5) * at.y;
	if (sun_patch == 0) {
		return 1.0;
	}
	if (sun_patch == 1) {
		vec2 q = vec2(p.x + p.y * 0.34 + 0.6, p.y + 0.8);
		float frame = soft_box(q, vec2(4.1, 5.4), 0.3);
		float bars = smoothstep(0.08, 0.34, abs(q.x)) * smoothstep(0.08, 0.34, abs(q.y));
		return frame * bars;
	}
	if (sun_patch == 2) {
		vec2 q = vec2(p.x - p.y * 0.22, p.y);
		float one = soft_box(q - vec2(-0.5, -4.4), vec2(5.6, 2.5), 0.3);
		float two = soft_box(q - vec2(-0.5, 3.0), vec2(5.6, 2.5), 0.3);
		return max(one, two) * smoothstep(0.06, 0.3, abs(q.x + 0.5));
	}
	if (sun_patch == 3) {
		vec2 q = vec2(p.x + p.y * 0.2, p.y - 0.5);
		return soft_box(q, vec2(4.4, 6.2), 1.4) * (0.72 + 0.5 * ripples(p));
	}
	if (sun_patch == 4) {
		vec2 q = vec2(p.x * 0.92 + p.y * 0.1, (p.y + 0.6) * 0.72);
		float d = length(q);
		float bars = smoothstep(0.07, 0.28, abs(q.x)) * smoothstep(0.07, 0.24, abs(q.y));
		return smoothstep(4.6, 4.0, d) * bars;
	}
	return leaves(p);
}

// While a wave runs the patch gets fainter: its edges must not compete with the bugs.
vec3 room_light(vec3 at) {
	// What hangs high on the walls gets the even light of the window.
	float mask = mix(sun_mask(at), 0.8, smoothstep(1.6, 4.5, at.y));
	return mix(shade_tint, sun_tint, mix(mask, 0.62, calm * 0.45));
}

// Dark creases where the floor meets a brick.
float floor_contact(vec2 p) {
	vec2 uv = (p + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
	vec2 inside = step(abs(uv - 0.5), vec2(0.5));
	float near = texture(brick_map, uv).r * inside.x * inside.y;
	return 1.0 - 0.5 * smoothstep(0.02, 0.62, near);
}
