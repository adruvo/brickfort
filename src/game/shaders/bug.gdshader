// The bugs, one MultiMesh per kind: chitin that mirrors the room, legs that walk from the hip and
// an edge of light, so that dark ones stand out from dark ground.
// INSTANCE_CUSTOM: x = phase (its fraction says light or dark), y = hit flash, z = walk speed,
// w = slowed, plus 2 for a champion and 4 for wet paint.
shader_type spatial;
// What is drawn here is a bug in plain sight: xray.gdshader leaves it alone.
stencil_mode write, 1;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

// How different neighbours in a crowd are.
uniform float pair = 0.12;
// A second color that shows at the edge of hard shells.
uniform vec3 sheen = vec3(0.03, 0.2, 0.2);
uniform float lift = 0.0;
// 1 for a picture: nothing moves.
uniform float still = 0.0;
// The edge of light: strong enough that every bug of a crowd is a shape of its own.
uniform vec3 edge_tint = vec3(0.62, 0.68, 0.74);
uniform float edge_light = 0.0;
// How dark pale and colorless bugs get, so that they stand out from a pale floor.
uniform float dusk = 0.0;
// How much of stains and mirror is left out: in a crowd a body has to be one calm shape.
uniform float plain = 0.0;
// How far the thing goes from its middle.
uniform float reach = 0.85;


// How much of the light a body swallows: dark all over it stands out from the floor of every room.
uniform float deep = 0.0;

varying float flash;
varying float chilled;
varying float champion;
varying float painted;
varying flat float core;
varying vec3 spot;
varying float tone;
varying float limb;

void vertex() {
	core = MODELVIEW_MATRIX[3].z;
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	float alive = 1.0 - still;
	flash = INSTANCE_CUSTOM.y * alive;
	chilled = mod(INSTANCE_CUSTOM.w, 2.0) * alive;
	champion = step(1.9, mod(INSTANCE_CUSTOM.w, 4.0)) * alive;
	painted = step(3.9, INSTANCE_CUSTOM.w) * alive;
	spot = VERTEX;
	// In a crowd light and dark bugs take turns (EnemyLayer._phase).
	tone = fract(phase) > 0.5 ? 1.0 + pair : 1.0 - pair;
	float t = (TIME * pace * 9.0 + phase) * alive;
	float weight = UV.x;
	limb = step(0.4, abs(weight));
	if (abs(weight) > 1.5) {
		VERTEX.y += sin(TIME * 70.0 + phase) * 0.07 * abs(VERTEX.x) * 4.0 * alive;
	} else if (abs(weight) > 0.4) {
		float swing = sin(t + (weight > 0.0 ? 0.0 : PI)) * (abs(weight) - 0.3) * 1.4;
		VERTEX.z += swing * 0.075;
		VERTEX.y += max(swing, 0.0) * 0.035;
	} else {
		VERTEX.y += sin(t * 2.0) * 0.008;
		VERTEX.x += sin(t) * 0.008;
	}
	VERTEX.y *= 1.0 - 0.12 * flash;
	VERTEX.xz *= 1.0 + 0.07 * flash;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (broken(NORMAL, VERTEX, VIEW, core, reach)) {
		discard;
	}
	vec3 base = lin(COLOR.rgb) * tone;
	int kind = int(COLOR.a * 10.0 + 0.5);
	float high = max(base.r, max(base.g, base.b));
	float grey = 1.0 - (high - min(base.r, min(base.g, base.b))) / max(high, 0.001);
	base *= 1.0 - 0.72 * dusk * smoothstep(0.03, 0.2, high) * smoothstep(0.3, 0.75, grey);
	// Legs step back behind the bodies.
	base = mix(base, vec3(0.16, 0.12, 0.09), 0.4 * plain * limb);
	vec4 worn = mix(texture(grain, UV2 * 3.1), vec4(0.6), plain);
	float big = worn.r;
	float fine = worn.g;
	float rough = 0.3 + 0.3 * big;
	float gloss = 0.75;
	float fuzz = 0.0;
	if (kind >= 10) {
		base *= 0.7 + 0.5 * big;
	} else if (kind == 4) {
		// Hair, skin and dust.
		base *= 0.56 + 0.55 * big + 0.4 * fine;
		rough = 0.95;
		gloss = 0.0;
		fuzz = 1.0;
	} else if (kind == 3) {
		// Wet skin of a snail.
		base *= 0.65 + 0.5 * big + 0.24 * fine;
		rough = 0.25;
		gloss = 0.45;
	} else if (kind == 2) {
		gloss = 1.0;
		rough = 0.1;
	} else if (kind == 9) {
		// The lantern of a firefly.
		gloss = 0.0;
	} else {
		// Grown shell: rings and stains.
		base *= 0.66 + 0.5 * fine + 0.2 * big;
		rough = 0.34;
		gloss = 0.4;
	}
	// Hoarfrost lies in patches, so a cold beetle is still a dark beetle.
	base = mix(base, vec3(0.27, 0.37, 0.46), chilled * (0.15 + 0.42 * smoothstep(0.35, 0.65, fine)));
	base = mix(base, base * vec3(2.0, 1.5, 0.7) + vec3(0.06, 0.04, 0.0), champion);
	float blot = spot.y * 3.4 + 0.12 * sin(spot.x * 21.0 + 1.0) * sin(spot.z * 17.0) - length(spot.xz) * 0.8;
	base = mix(base, vec3(0.03, 0.15, 0.125), painted * smoothstep(0.42, 0.5, blot));
	gloss *= 1.0 - 0.7 * plain;
	vec3 way = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float e = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = e * e * e;
	ALBEDO = mix(base, vec3(0.85, 0.8, 0.7), flash * 0.7);
	ROUGHNESS = calmer(rough, NORMAL);
	SPECULAR = 0.25 * gloss;
	EMISSION = mirrored(ray, rough) * gloss * (0.1 + 0.75 * fresnel) * (0.4 + 0.6 * big);
	EMISSION += sheen * gloss * e * e * 0.5 * step(9.5, COLOR.a * 10.0);
	EMISSION += rim_tint * (fresnel * 0.55 + fuzz * e * e * 0.12) * (0.45 + 0.55 * max(way.y, 0.0));
	EMISSION += edge_tint * edge_light * smoothstep(0.42, 0.78, e) * (1.0 - 0.6 * limb) * (0.35 + 0.65 * max(way.y, 0.0)) * lit;
	EMISSION += base * (lift + (kind == 9 ? 2.2 : 0.0)) + ALBEDO * flash * 0.15;
	EMISSION += base * night_light(world_pos, way);
	ALBEDO *= 1.0 - deep;
	EMISSION *= 1.0 - deep;
	SPECULAR *= 1.0 - deep;
}
