// Everything toys and furniture are made of: glossy plastic, tin, wood, cloth and paper
// (surface.gdshaderinc), in the light of the room.
// Opaque on purpose: writing ALPHA would move every brick and toy to the transparent pass
// without depth, and toys would vanish behind the bricks they stand on. The see-through
// version for placement ghosts is ghost.gdshader.
shader_type spatial;
// Hides a bug: xray.gdshader may draw it here.
stencil_mode write, 0;

#include "room.gdshaderinc"
#include "surface.gdshaderinc"

uniform float roughness : hint_range(0.0, 1.0) = 0.22;
uniform float coat : hint_range(0.0, 1.0) = 0.7;
uniform float rim_power : hint_range(0.0, 1.0) = 0.35;
uniform vec3 tint : source_color = vec3(1.0);
uniform float glow : hint_range(0.0, 2.0) = 0.0;
// How much this thing steps back while a wave runs.
uniform float hush : hint_range(0.0, 1.0) = 0.0;
// 0 turns the dark foot of things on the floor off (icons, the house).
uniform float ground = 1.0;
// Toys win against bugs that overlap them: they are drawn as if they stood this much closer.
uniform float nearer = 0.0;

varying vec3 spot;
varying vec3 world_pos;

void vertex() {
	spot = VERTEX;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	// The shadow pass looks straight (no perspective) and keeps the true depth.
	if (nearer > 0.0 && PROJECTION_MATRIX[3][3] == 0.0) {
		vec4 close = PROJECTION_MATRIX * (seen + vec4(0.0, 0.0, nearer, 0.0));
		POSITION.z = close.z / close.w * POSITION.w;
	}
}

void fragment() {
	vec3 base = COLOR.rgb * tint;
	float kind = COLOR.a;
	float rough = roughness;
	float shine = coat;
	float mirror = 0.55 * coat;
	float fuzz = 0.0;
	float lamp = 0.0;
	if (kind > 0.9) {
		// Plastic: mottled gloss, as if small hands had held it.
		float worn = noise3(spot * 9.0);
		rough += 0.16 * worn;
		base *= 0.97 + 0.05 * worn;
	} else if (kind > 0.7) {
		// Tin: brushed, with a hard bright edge.
		base *= 0.9 + 0.14 * noise3(spot * vec3(60.0, 7.0, 60.0));
		rough = 0.3;
		mirror = 0.9;
	} else if (kind > 0.5) {
		// Wood: rings along the longest way of the board.
		float grain = noise3(spot * vec3(3.0, 11.0, 3.0) + 3.0) * 7.0 + spot.y * 6.0;
		base *= 0.86 + 0.2 * abs(fract(grain) - 0.5) * 2.0;
		rough = 0.62;
		shine = 0.12;
		mirror = 0.0;
	} else if (kind > 0.3) {
		// Cloth and paper: a soft light edge instead of gloss.
		base *= 0.93 + 0.1 * noise3(spot * 34.0);
		rough = 0.95;
		shine = 0.0;
		mirror = 0.0;
		fuzz = 0.22;
	} else {
		lamp = 1.0;
		mirror = 0.0;
	}
	float foot = mix(1.0, smoothstep(-0.12, 0.42, world_pos.y) * 0.4 + 0.6, ground * (1.0 - lamp));
	vec3 light = mix(room_light(world_pos), vec3(1.0), lamp);
	ALBEDO = hushed(base, hush) * light * foot;
	float back = hush * calm;
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	SPECULAR = 0.5 * (1.0 - 0.6 * back);
	CLEARCOAT = shine * (1.0 - 0.8 * back);
	CLEARCOAT_ROUGHNESS = 0.12;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = edge * edge * edge;
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	vec3 glint = vec3(1.0, 0.96, 0.88) * window_glint(ray) * mirror * (0.4 + fresnel) * (1.0 - 0.7 * back);
	EMISSION = ALBEDO * (fresnel * rim_power + fuzz * edge * edge + glow + lamp * 1.1) + glint;
}
