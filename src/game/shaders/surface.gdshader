// What toys, furniture and props are made of. MeshKit writes the material into the alpha of the
// vertex color (its Finish): 1.0 old plastic, 0.9 brass, 0.8 painted tin, 0.7 steel, 0.6 wood,
// 0.5 stone, 0.4 cloth, leather and paper, 0.3 wax, 0.2 something that shines by itself. UV2 is
// the measure of the surface in meters, v along the grain.
shader_type spatial;
// What is drawn here is no bug: xray.gdshader may shine through it.
stencil_mode write, 0;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

// Grain and scratches of big furniture are wider than those of a toy.
uniform float scale = 1.0;
uniform float hush : hint_range(0.0, 1.0) = 0.0;
// 1 for what stands on the floor and gets darker toward it.
uniform float ground = 1.0;
// How much closer it counts when a bug overlaps it.
uniform float nearer = 0.0;
uniform float wear = 1.0;
uniform vec3 dust : source_color = vec3(0.45, 0.43, 0.41);
uniform float dusty = 0.25;
// Light everything gets, for pictures outside of a room.
uniform float lift = 0.0;
// How far the thing goes from its middle.
uniform float reach = 60.0;

varying flat float core;

void vertex() {
	core = MODELVIEW_MATRIX[3].z;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	if (nearer > 0.0 && PROJECTION_MATRIX[3][3] == 0.0) {
		vec4 close = PROJECTION_MATRIX * (seen + vec4(0.0, 0.0, nearer, 0.0));
		POSITION.z = close.z / close.w * POSITION.w;
	}
}

void fragment() {
	if (broken(NORMAL, VERTEX, VIEW, core, reach)) {
		discard;
	}
	vec3 base = lin(COLOR.rgb);
	int kind = int(COLOR.a * 10.0 + 0.5);
	vec2 at = UV2 * scale;
	// Wood and brushed steel are drawn out along the grain.
	bool drawn = kind == 6 || kind == 7;
	vec4 worn = texture(grain, drawn ? vec2(at.x * 1.7, at.y * 0.35) : at * 1.1);
	float big = worn.r;
	float fine = worn.g;
	float rough = 0.6;
	float metal = 0.0;
	float gloss = 0.0;
	float fuzz = 0.0;
	float shine = 0.0;
	float dirt = dusty;
	if (kind >= 10) {
		// Old plastic: matt from many hands, scratched, faded in blotches.
		base = mix(base, vec3(dot(base, vec3(0.33))), 0.14 * big);
		base *= 0.78 + 0.38 * big;
		base = mix(base, base * 1.6 + 0.04, 0.55 * wear * worn.b);
		rough = 0.4 + 0.32 * big;
		gloss = 0.2 * (1.0 - big);
	} else if (kind == 9) {
		// Brass with dark patina in blotches.
		float patina = smoothstep(0.42, 0.72, big * 0.75 + fine * 0.3);
		base = mix(base, base * vec3(0.34, 0.36, 0.3), patina * wear * 0.8);
		base = mix(base, base * 1.5, worn.b * 0.4);
		rough = 0.34 + 0.3 * patina;
		metal = 1.0;
	} else if (kind == 8) {
		// Litho tin: the print is chipped, bare metal and a line of rust show.
		float mark = big * 0.72 + fine * 0.28;
		float chip = smoothstep(0.66, 0.69, mark);
		float rust = smoothstep(0.58, 0.67, mark) - chip;
		base *= 0.84 + 0.26 * fine;
		base = mix(base, base * vec3(0.5, 0.32, 0.2), rust * wear);
		base = mix(base, vec3(0.24, 0.235, 0.22), max(chip, worn.b * 0.7) * wear);
		rough = 0.38 + 0.2 * fine;
		metal = 0.3 + 0.6 * chip * wear;
		gloss = 0.2;
	} else if (kind == 7) {
		base *= 0.58 + 0.55 * worn.a;
		base = mix(base, vec3(0.1, 0.05, 0.025), 0.55 * wear * smoothstep(0.58, 0.8, big));
		rough = 0.36 + 0.2 * worn.a;
		metal = 1.0;
	} else if (kind == 6) {
		float ring = abs(fract(big * 5.0) - 0.5) * 2.0;
		base *= 0.5 + 0.28 * ring + 0.55 * worn.a;
		base = mix(base, base * 1.5 + 0.02, 0.4 * wear * worn.b);
		rough = 0.55;
		gloss = 0.1;
	} else if (kind == 5) {
		float crack = smoothstep(0.03, 0.0, abs(big - 0.5));
		base *= 0.6 + 0.42 * big + 0.26 * fine;
		base *= 1.0 - 0.3 * crack;
		rough = 0.92;
	} else if (kind == 4) {
		base *= 0.74 + 0.24 * big + 0.16 * fine;
		rough = 0.96;
		fuzz = 0.35;
	} else if (kind == 3) {
		base *= 0.88 + 0.16 * big;
		// No dust stays on wax, soap and jam. Matt for the lamp, whose shine would turn a whole
		// puddle pale.
		rough = 0.96;
		gloss = 0.12;
		shine = 0.12;
		dirt *= 0.12;
	} else {
		shine = 1.0;
		dirt = 0.0;
	}
	vec3 way = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float lying = smoothstep(0.55, 0.95, way.y) * dirt * (0.25 + 0.85 * fine);
	base = mix(base, dust * 0.55, lying);
	metal *= 1.0 - lying;
	float dark = step(0.9, shine);
	float foot = mix(1.0, smoothstep(-0.1, 0.5, world_pos.y) * 0.55 + 0.45, ground * (1.0 - dark));
	base = hushed(base, hush) * foot;
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = edge * edge * edge;
	vec3 glimpse = mirrored(ray, rough) * lamp_share(world_pos);
	ALBEDO = base * (1.0 - 0.55 * metal) * (1.0 - dark);
	ROUGHNESS = calmer(rough, NORMAL);
	SPECULAR = mix(0.3, 0.22, metal) * (1.0 - lying);
	EMISSION = glimpse * (base * metal * 1.1 + gloss * (0.25 + fresnel)) * foot;
	EMISSION += base * (shine * 1.7 + fuzz * edge * edge * 0.3 + lift);
	EMISSION += rim_tint * fresnel * (0.35 + 0.65 * max(way.y, 0.0)) * foot;
	EMISSION += base * (1.0 - dark) * (night_light(world_pos, way) + small_lights(world_pos, way));
}
