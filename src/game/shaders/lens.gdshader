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

// 1 when a run is lost: night falls over the room, only the toy box keeps a pool of light.
uniform float dusk = 0.0;
uniform vec2 box_at = vec2(0.5, 0.8);
uniform float aspect = 1.0;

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
	color = mix(color, tint.rgb, d * strength);
	if (dusk > 0.0) {
		vec2 way = (UV - box_at) * (aspect > 1.0 ? vec2(aspect, 1.0) : vec2(1.0, 1.0 / aspect));
		float far = smoothstep(0.08, 0.5, length(way));
		// Moonlight, not darkness: every brick and bug of the lost board stays readable.
		vec3 night = mix(color, vec3(dot(color, vec3(0.3, 0.59, 0.11))), 0.42) * vec3(0.46, 0.52, 0.84);
		vec3 pool = color * vec3(1.12, 0.98, 0.86);
		color = mix(color, mix(pool, night, far), dusk);
	}
	COLOR = vec4(color, 1.0);
}
