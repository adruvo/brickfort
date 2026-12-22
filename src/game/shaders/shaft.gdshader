// A beam of light from a window: soft at the sides and at the floor, with slow bands of dust.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;

#include "calm.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.9, 0.7);
uniform float strength = 0.075;

void fragment() {
	float side = smoothstep(0.0, 0.3, UV.x) * smoothstep(1.0, 0.7, UV.x);
	float down = smoothstep(1.0, 0.35, UV.y) * smoothstep(0.0, 0.08, UV.y);
	float band = 0.75 + 0.25 * sin(UV.x * 17.0 + sin(TIME * 0.21) * 1.4) * sin(UV.x * 7.0 - TIME * 0.13);
	ALBEDO = color;
	// The beam steps back while bugs are on the rug.
	ALPHA = strength * side * down * band * (1.0 - 0.5 * calm);
}
