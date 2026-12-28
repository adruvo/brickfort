// The water in the cellar: dark, clear at the edge and hardly moving. The mesh slopes up from the
// shore line; UV.x is the way from it in cells. It mirrors the lamp and the glow of the boiler.
shader_type spatial;
render_mode depth_draw_never, shadows_disabled;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.012, 0.07, 0.085);
uniform vec3 shallow : source_color = vec3(0.05, 0.17, 0.18);

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float slow = TIME * 0.012;
	vec2 wave = texture(grain, p * 0.05 + slow).rg + texture(grain, p * 0.083 - slow * 0.7).gr - 1.0;
	vec3 way = normalize(vec3(wave.x * 0.16, 1.0, wave.y * 0.16));
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, (VIEW_MATRIX * vec4(way, 0.0)).xyz), 0.0)).xyz;
	float e = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float in_it = smoothstep(0.0, 1.6, UV.x);
	vec3 color = mix(shallow, deep, in_it);
	// Long slow waves, and a pale line where it ends.
	color *= 0.8 + 0.9 * smoothstep(-0.1, 0.35, wave.x + wave.y);
	float rim = smoothstep(0.16, 0.05, abs(UV.x - 0.12 - 0.12 * wave.x));
	ALBEDO = color * 0.4;
	ROUGHNESS = 0.45;
	SPECULAR = 0.0;
	EMISSION = color * (night_light(world_pos, way) + small_lights(world_pos, way)) * 1.4;
	EMISSION += min(mirrored(ray, 0.18), vec3(0.6)) * (0.01 + 0.14 * e * e) * (0.3 + 0.7 * lamp_share(world_pos));
	EMISSION += vec3(0.42, 0.5, 0.46) * rim * 0.6 * (0.3 + 0.7 * lamp_share(world_pos));
	// Thin crests that catch the lamp: without them dark water is only a shadow.
	float crest = 1.0 - smoothstep(0.0, 0.07, abs(wave.x - wave.y * 0.6 + 0.03));
	crest *= smoothstep(-0.1, 0.25, wave.y) * in_it;
	EMISSION += (vec3(0.09, 0.17, 0.16) * crest + vec3(0.003, 0.013, 0.015) * in_it) * (0.25 + 0.75 * lamp_share(world_pos));
	ALPHA = clamp(mix(0.5, 0.78, in_it) + 0.3 * rim, 0.0, 0.9) * smoothstep(0.0, 0.05, UV.x);
}
