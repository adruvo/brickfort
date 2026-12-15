// A soft darkening toward the corners of the screen: the eye goes to the rug in the middle.
shader_type canvas_item;

uniform float strength = 0.32;
uniform vec4 tint : source_color = vec4(0.10, 0.07, 0.16, 1.0);

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.15);
	float d = smoothstep(0.42, 0.78, length(p));
	COLOR = vec4(tint.rgb, d * strength);
}
