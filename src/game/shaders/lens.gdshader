// The lens over the room: a macro lens close to small things (soft toward both edges), darker
// corners, a cool and warm grade and a grain that stands still. Only on high quality, see
// vignette.gdshader.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float strength = 0.55;
uniform vec4 tint : source_color = vec4(0.02, 0.027, 0.05, 1.0);
// Everything between these two heights is sharp (0 is the top).
uniform float sharp_from = 0.16;
uniform float sharp_to = 0.86;
uniform float blur = 2.6;
uniform vec3 shadows = vec3(0.9, 0.97, 1.12);
uniform vec3 lights = vec3(1.04, 1.0, 0.94);
uniform float contrast = 1.08;
uniform float grain_strength = 0.018;
// 1 when a run is lost: the lamp goes out over the room, only the toy box keeps a pool of light.
uniform float dusk = 0.0;
uniform vec2 box_at = vec2(0.5, 0.8);
uniform float aspect = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float off = max(sharp_from - UV.y, UV.y - sharp_to);
	float level = blur * smoothstep(0.0, 0.2, off);
	vec3 color = textureLod(screen, SCREEN_UV, 0.0).rgb;
	if (level > 0.05) {
		vec2 px = SCREEN_PIXEL_SIZE * exp2(level) * 0.8;
		color = vec3(0.0);
		for (int index = 0; index < 8; index++) {
			float a = float(index) * 0.7854;
			color += textureLod(screen, SCREEN_UV + px * vec2(cos(a), sin(a)), max(level - 0.6, 0.0)).rgb;
		}
		color *= 0.125;
	}
	float light = dot(color, vec3(0.3, 0.59, 0.11));
	color *= mix(shadows, lights, smoothstep(0.0, 0.7, light));
	color = mix(vec3(0.36), color, contrast);
	vec2 p = (UV - 0.5) * vec2(1.0, 1.15);
	color = mix(color, tint.rgb, smoothstep(0.36, 0.8, length(p)) * strength);
	color += (hash(floor(FRAGCOORD.xy)) - 0.5) * grain_strength;
	if (dusk > 0.0) {
		vec2 way = (UV - box_at) * (aspect > 1.0 ? vec2(aspect, 1.0) : vec2(1.0, 1.0 / aspect));
		// Moonlight, not darkness: every brick and bug of the lost board stays readable.
		float far = smoothstep(0.08, 0.5, length(way));
		vec3 cold = mix(color, vec3(light), 0.42) * vec3(0.56, 0.64, 0.92);
		color = mix(color, mix(color, cold, far), dusk);
	}
	COLOR = vec4(max(color, vec3(0.0)), 1.0);
}
