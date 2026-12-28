// What the next tide changes, drawn on the floor in chalk: slanted strokes in the blue of water
// where it will come, short dashes in the color of sand where it will leave. It stands still.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

#include "calm.gdshaderinc"

uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform bool comes = true;
global uniform float lit;
varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float across = fract((at.x + at.z) * 1.0);
	float along = fract((at.x - at.z) * (comes ? 0.5 : 1.5));
	float w = fwidth((at.x + at.z) * 1.0);
	float stroke = smoothstep(0.11 + w, 0.11, abs(across - 0.5));
	stroke *= comes ? 1.0 : smoothstep(0.32, 0.26, abs(along - 0.5));
	float chalk = 0.45 + 0.75 * smoothstep(0.25, 0.6, texture(grain, at.xz * 0.9).r);
	ALBEDO = (comes ? vec3(0.16, 0.5, 0.56) : vec3(0.55, 0.42, 0.24)) * lit;
	ALPHA = clamp(stroke * chalk * 0.75 + (comes ? 0.13 : 0.0), 0.0, 0.8) * (1.0 - 0.45 * calm);
}
