// Flat ring on the floor: range circles and splash rings. A range circle (outline > 0, one divided
// by its radius in cells) is a thin line between two dark ones, as wide for a long reach as for a
// short one, so it reads on a light rug and on dark bricks and covers no toy.

#ifdef MANY
// One MultiMesh for all of them (FxCards): INSTANCE_CUSTOM: x = fade, w = alpha.
varying flat vec4 look;
const float fill = 0.07;
const float outline = 0.0;

void vertex() {
	look = INSTANCE_CUSTOM;
}
#else
uniform vec4 color : source_color = vec4(1.0);
uniform float fill = 0.12;
uniform float fade = 1.0;
uniform float outline = 0.0;
#endif
uniform float edge = 0.9;

void fragment() {
#ifdef MANY
	vec4 color = vec4(COLOR.rgb, look.w);
	float fade = look.x;
#endif
	vec2 p = UV - 0.5;
	float d = length(p) * 2.0;
	float ring = smoothstep(0.9, 0.95, d) * (1.0 - smoothstep(0.97, 1.0, d));
	float disc = 1.0 - smoothstep(0.97, 1.0, d);
	vec3 albedo = color.rgb;
	float alpha = ring * edge + disc * fill;
	if (outline > 0.0) {
		// Cells from the outer edge.
		float in_from = (1.0 - d) / outline;
		float dark = smoothstep(0.0, 0.03, in_from) * (1.0 - smoothstep(0.2, 0.26, in_from));
		float lit = smoothstep(0.05, 0.08, in_from) * (1.0 - smoothstep(0.15, 0.18, in_from));
		// The fill grows toward the edge, so the middle of the circle stays clear.
		float inner = disc * fill * smoothstep(0.3, 1.0, d);
		albedo = mix(color.rgb, vec3(0.05, 0.045, 0.045), dark * (1.0 - lit));
		alpha = max(max(inner, lit), dark * 0.65);
	}
	ALBEDO = albedo;
	ALPHA = alpha * fade * color.a;
}
