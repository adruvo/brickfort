// The water in the cellar: a dark teal sheet that mirrors the boiler and the lamp in long slow
// ripples, bright where it ends, with rings around everything that stands in it. The mesh slopes up
// from the shore line; UV.x is the way from it in cells, below zero the floor it left behind.
shader_type spatial;
render_mode depth_draw_never, shadows_disabled;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.03, 0.27, 0.31);
uniform vec3 shallow : source_color = vec3(0.16, 0.48, 0.48);
// Cells before the shore line that are still wet.
uniform float wet = 0.0;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Slope (xy) and height (z) of slow ripples that come from three sides.
vec3 ripples(vec2 p, float t) {
	vec2 bend = texture(grain, p * 0.045 + t * 0.004).rg * 5.0;
	vec3 sum = vec3(0.0);
	vec2 a = vec2(1.9, 0.8);
	vec2 b = vec2(-1.1, 2.6);
	vec2 c = vec2(3.4, -2.9);
	vec3 phase = vec3(dot(a, p) + bend.x + t * 0.55, dot(b, p) + bend.y - t * 0.65, dot(c, p) + bend.x + bend.y + t * 0.8);
	vec3 up = cos(phase) * vec3(0.05, 0.045, 0.03);
	sum.xy = a * up.x + b * up.y + c * up.z;
	sum.z = dot(sin(phase), vec3(0.4, 0.35, 0.25));
	return sum;
}

void fragment() {
	vec2 p = world_pos.xz;
	float lamp = 0.3 + 0.7 * lamp_share(world_pos);
	float x = UV.x;
	vec3 rip = ripples(p, TIME);
	vec3 way = normalize(vec3(-rip.x, 1.0, -rip.y));
	bool dry = x < 0.0;
	if (dry) {
		way = vec3(0.0, 1.0, 0.0);
	}
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, normalize((VIEW_MATRIX * vec4(way, 0.0)).xyz)), 0.0)).xyz;
	// Flattened, so the fire draws a long streak towards the viewer as it does on real water.
	vec3 to_fire = normalize((glow_a.xyz - world_pos) * vec3(1.0, 0.3, 1.0));
	float fire = clamp(dot(normalize(ray * vec3(1.0, 0.3, 1.0)), to_fire), 0.0, 1.0);
	float close = 1.0 / (1.0 + 0.02 * dot(glow_a.xz - p, glow_a.xz - p));
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	ALBEDO = vec3(0.0);
	if (dry) {
		// Where it was the floor is dark and shines a little until it has dried.
		float ragged = texture(grain, p * 0.21).r * 0.7;
		float left = smoothstep(-wet, -wet + 0.5, x - ragged + 0.35) * step(0.05, wet);
		ALPHA = 0.46 * left;
		EMISSION = (glow_a_tint * pow(fire, 9.0) * 0.1 * close + env_high * 0.12) * left * lit;
	} else {
		vec2 uv = (p + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
		vec2 on_rug = step(abs(uv - 0.5), vec2(0.5));
		vec2 stands = texture(brick_map, uv).rg * on_rug.x * on_rug.y;
		float depth = smoothstep(0.0, 1.5, x) * (1.0 - 0.55 * stands.r);
		vec3 body = mix(shallow, deep, depth) * (0.75 + 0.3 * rip.z);
		vec3 got = body * (lamp * lamp_tint * 0.3 + vec3(0.36 + 0.48 * lamp));
		float e = 1.0 - clamp(dot(way, normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz)), 0.0, 1.0);
		got += min(mirrored(ray, 0.1), vec3(1.2)) * (0.05 + 0.5 * e * e);
		// The fire of the boiler lies on it as a long broken streak.
		got += glow_a_tint * (pow(fire, 90.0) * 0.75 + pow(fire, 12.0) * 0.14) * close;
		// Crests catch the lamp.
		float crest = smoothstep(0.62, 0.95, rip.z);
		got += vec3(0.16, 0.3, 0.28) * crest * lamp * 0.7;
		// It ends in a bright wet line, and a second faint one runs up to it.
		float edge = x + 0.05 * rip.z;
		float shore = smoothstep(0.2, 0.06, edge) + 0.4 * smoothstep(0.07, 0.0, abs(edge - 0.42 - 0.12 * sin(TIME * 0.5)));
		// A waterline around every brick, and slow rings around the toys that rise out of it.
		float line = smoothstep(0.2, 0.34, stands.r) * smoothstep(0.52, 0.42, stands.r);
		float rings = smoothstep(0.75, 1.0, sin(stands.g * 16.0 + TIME * 1.1)) * smoothstep(0.02, 0.2, stands.g) * smoothstep(0.85, 0.6, stands.g);
		float pale = shore + 0.6 * line + 0.45 * rings;
		got += vec3(0.4, 0.58, 0.54) * pale * lamp;
		float hides = mix(0.42, 0.82, depth);
		// Light falls through and moves on the floor where it is not deep.
		float net = pow(1.0 - abs(rip.z), 9.0) * (1.0 - 0.6 * depth);
		got += vec3(0.2, 0.36, 0.3) * net * lamp * 0.5;
		EMISSION = got * mix(1.0, lit, 0.7);
		ALPHA = clamp(hides + 0.5 * pale, 0.0, 0.95) * smoothstep(0.0, 0.03, x);
	}
}
