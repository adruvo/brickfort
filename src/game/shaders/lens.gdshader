// The lens over the room: darker corners and, on high quality, a soft blur toward the near and
// the far edge, as if a tiny camera stood on the floor. The rug in the middle stays sharp.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float strength = 0.3;
uniform vec4 tint : source_color = vec4(0.10, 0.07, 0.16, 1.0);
// Everything between these two heights is sharp (0 is the top).
uniform float sharp_from = 0.16;
uniform float sharp_to = 0.86;
uniform float blur = 2.4;

void fragment() {
	float off = max(sharp_from - UV.y, UV.y - sharp_to);
	float level = blur * smoothstep(0.0, 0.16, off);
	vec2 px = SCREEN_PIXEL_SIZE * exp2(level) * 0.55;
	vec3 color = textureLod(screen, SCREEN_UV, 0.0).rgb;
	if (level > 0.05) {
		color = textureLod(screen, SCREEN_UV + px * vec2(0.7, 0.3), level).rgb;
		color += textureLod(screen, SCREEN_UV + px * vec2(-0.3, 0.7), level).rgb;
		color += textureLod(screen, SCREEN_UV + px * vec2(-0.7, -0.3), level).rgb;
		color += textureLod(screen, SCREEN_UV + px * vec2(0.3, -0.7), level).rgb;
		color *= 0.25;
	}
	vec2 p = (UV - 0.5) * vec2(1.0, 1.15);
	float d = smoothstep(0.42, 0.78, length(p));
	COLOR = vec4(mix(color, tint.rgb, d * strength), 1.0);
}
