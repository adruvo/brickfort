// The light of a room at night, shared by everything in it: one warm lamp whose light fades with
// the distance (the only light that throws shadows), the moon as a cool fill from the side of the
// player, the patch the window throws on the floor, and up to two small lights such as a candle
// or embers. RoomLight.tell() sets all of it. Only the lamp is a light of the engine: one pass.
#include "calm.gdshaderinc"

// Wear: R blotches, G fine grain, B scratches, A fibres along v (tools/build_grain.gd).
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
// One pixel per cell. R: a brick stands here, G: a toy stands here, B: it lies in the dark.
uniform sampler2D brick_map : filter_linear, repeat_disable, hint_default_black;
// Middle of the pool of the lamp on the floor, and one over its reach squared.
uniform vec3 pool = vec3(0.0, 0.0, 0.0);
// What is left of the lamp far away from it.
uniform float pool_floor = 0.2;
uniform vec3 moon_way = vec3(0.62, 0.66, 0.42);
uniform vec3 moon_tint = vec3(0.05, 0.08, 0.16);
// 0 none, 1 window with panes, 2 two tall windows, 3 frosted glass, 4 round window, 5 leaves.
uniform int sun_patch = 0;
uniform vec3 sun_tint = vec3(0.0);
// What shiny things mirror.
uniform vec3 lamp_way = vec3(-0.6, 0.75, 0.1);
uniform vec3 lamp_tint = vec3(1.0, 0.66, 0.34);
uniform vec3 env_high = vec3(0.09, 0.14, 0.25);
uniform vec3 env_low = vec3(0.05, 0.035, 0.025);
uniform vec3 rim_tint = vec3(0.2, 0.34, 0.62);
// Small lights: place, and one over their reach squared.
uniform vec4 glow_a = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec3 glow_a_tint = vec3(0.0);
uniform vec4 glow_b = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec3 glow_b_tint = vec3(0.0);
// 1 while everything is lit as always; the end of a run turns it down (RoomView.frame).
global uniform float lit;

// Over 0 while a part of the rug is dark (CardLayer); as much as it says, the room around it is too.
global uniform float gloom;

varying vec3 world_pos;

// From the paint of a model to light.
vec3 lin(vec3 c) {
	return pow(c, vec3(1.8)) * 1.35;
}

float lamp_share(vec3 at) {
	vec2 off = at.xz - pool.xy;
	float near = 1.0 / (1.0 + dot(off, off) * pool.z);
	float share = pool_floor + (1.0 - pool_floor) * near * near;
	if (gloom > 0.0) {
		vec2 uv = (at.xz + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
		vec2 inside = step(abs(uv - 0.5), vec2(0.5));
		share *= 1.0 - mix(gloom * 0.7, 0.88 * texture(brick_map, uv).b, inside.x * inside.y);
	}
	return share;
}

// Thin curved things would sparkle: where the normal turns fast, the surface gets rougher.
float calmer(float rough, vec3 normal) {
	vec3 x = dFdx(normal);
	vec3 y = dFdy(normal);
	float turn = dot(x, x) + dot(y, y);
	// A broken neighbour makes this no number at all.
	return turn < 0.6 ? min(sqrt(rough * rough + turn), 1.0) : 1.0;
}

// On a triangle thinner than a pixel seen from its edge the values between the corners run away
// to nothing at all, and light would make a white spark of it. core is the depth of the middle of
// the thing, reach how far it goes from there.
bool broken(vec3 normal, vec3 vertex, vec3 view, float core, float reach) {
	float n = dot(normal, normal);
	return !(n > 0.5 && n < 1.5) || !(abs(vertex.z - core) < reach) || !(dot(normal, view) > -0.35);
}

float soft_box(vec2 p, vec2 half_box, float soft) {
	vec2 d = smoothstep(half_box + soft, half_box - soft, abs(p));
	return d.x * d.y;
}

float window_mask(vec3 at) {
	vec2 p = at.xz + vec2(0.7, -0.5) * at.y;
	if (sun_patch == 1) {
		vec2 q = vec2(p.x + p.y * 0.34 + 1.6, p.y + 0.8);
		return soft_box(q, vec2(5.0, 4.6), 0.35) * smoothstep(0.1, 0.42, abs(q.x)) * smoothstep(0.1, 0.42, abs(q.y));
	}
	if (sun_patch == 2) {
		vec2 q = vec2(p.x - p.y * 0.22, p.y);
		float one = soft_box(q - vec2(-1.5, -5.4), vec2(5.6, 2.2), 0.35);
		float two = soft_box(q - vec2(-1.5, 3.2), vec2(5.6, 2.2), 0.35);
		return max(one, two) * smoothstep(0.08, 0.36, abs(q.x + 1.5));
	}
	if (sun_patch == 3) {
		vec2 q = vec2(p.x + p.y * 0.2 + 1.0, p.y - 1.5);
		return soft_box(q, vec2(4.4, 5.2), 1.8) * 0.8;
	}
	if (sun_patch == 4) {
		vec2 q = vec2(p.x * 0.92 + p.y * 0.1, (p.y + 0.6) * 0.72);
		float bars = smoothstep(0.07, 0.3, abs(q.x)) * smoothstep(0.07, 0.26, abs(q.y));
		return smoothstep(4.8, 4.0, length(q)) * bars;
	}
	if (sun_patch == 5) {
		float a = sin(p.x * 1.1 + 1.3) * sin(p.y * 0.9 + 0.4);
		float b = sin(p.x * 2.7 + p.y * 1.1) * sin(p.y * 2.3 - p.x * 0.6 + 2.0);
		return smoothstep(-0.35, 0.5, a + b * 0.45);
	}
	return 0.0;
}

// The moon and the small lights, to be multiplied with the color of the surface and added to
// EMISSION. way is the normal in the world.
vec3 night_light(vec3 at, vec3 way) {
	float turned = clamp(dot(way, moon_way) * 0.75 + 0.25, 0.0, 1.0);
	vec3 got = moon_tint * turned;
	if (sun_patch > 0) {
		got += sun_tint * window_mask(at) * smoothstep(3.0, 1.2, at.y) * max(way.y, 0.0) * (1.0 - 0.45 * calm);
	}
	return got * lit;
}

vec3 small_lights(vec3 at, vec3 way) {
	vec3 off = glow_a.xyz - at;
	float far = dot(off, off);
	float facing = clamp(dot(way, off) / sqrt(far + 0.01) * 0.6 + 0.4, 0.0, 1.0);
	vec3 got = glow_a_tint * facing / (1.0 + far * glow_a.w * 4.0) * smoothstep(1.0, 0.0, far * glow_a.w * 0.25);
	off = glow_b.xyz - at;
	far = dot(off, off);
	facing = clamp(dot(way, off) / sqrt(far + 0.01) * 0.6 + 0.4, 0.0, 1.0);
	got += glow_b_tint * facing / (1.0 + far * glow_b.w * 4.0) * smoothstep(1.0, 0.0, far * glow_b.w * 0.25);
	return got * lit;
}

// What a shiny thing mirrors: the lamp, the dark room and a paler ceiling.
vec3 mirrored(vec3 ray, float rough) {
	// Between the corners of a thin triangle the normal is longer than one: a power of that explodes.
	ray /= max(length(ray), 0.001);
	float l = clamp(dot(ray, lamp_way), 0.0, 1.0);
	float hard = mix(90.0, 7.0, rough);
	vec3 room = mix(env_low, env_high, smoothstep(-0.2, 0.9, ray.y));
	float band = smoothstep(0.12, 0.0, abs(ray.y - 0.28)) * 0.35;
	return (room * (1.0 + band) + lamp_tint * (pow(l, hard) * mix(2.4, 0.7, rough) + 0.22 * l * l * l)) * lit;
}

// The dark crease where the floor meets a brick.
float floor_contact(vec2 p) {
	vec2 uv = (p + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
	vec2 inside = step(abs(uv - 0.5), vec2(0.5));
	float near = texture(brick_map, uv).r * inside.x * inside.y;
	return 1.0 - 0.62 * smoothstep(0.02, 0.62, near);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0)), f.x), f.y);
}

// Boards seen from above: along is the way of the grain. Returns shade (x), gap (y), tone (z).
vec3 boards(float across, float along, float wide, float long_board) {
	float board = floor(across / wide);
	float shifted = along + hash2(vec2(board, 3.0)) * long_board;
	float t = hash2(vec2(board, floor(shifted / long_board) + 5.0));
	vec4 wood = texture(grain, vec2(across * 0.26 + t * 7.0, shifted * 0.045 + t * 3.0));
	float ring = abs(fract(wood.r * 5.0) - 0.5) * 2.0;
	float gap = max(smoothstep(0.955, 0.985, abs(fract(across / wide) - 0.5) * 2.0), smoothstep(0.992, 0.998, abs(fract(shifted / long_board) - 0.5) * 2.0));
	return vec3(0.6 + 0.2 * ring + 0.42 * wood.a, gap, t);
}
