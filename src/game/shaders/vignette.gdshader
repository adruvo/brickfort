// The lens of a phone: only the darker corners, laid over the picture without reading it back.
shader_type canvas_item;

uniform float strength = 0.55;
uniform vec4 tint : source_color = vec4(0.02, 0.027, 0.05, 1.0);
// 1 when a run is lost: the lamp goes out over the room, only the toy box keeps a pool of light.
uniform float dusk = 0.0;
uniform vec2 box_at = vec2(0.5, 0.8);
uniform float aspect = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.15);
	float d = smoothstep(0.36, 0.8, length(p));
	vec2 way = (UV - box_at) * (aspect > 1.0 ? vec2(aspect, 1.0) : vec2(1.0, 1.0 / aspect));
	// Moonlight, not darkness: every brick and bug of the lost board stays readable.
	float night = dusk * mix(0.0, 0.42, smoothstep(0.08, 0.5, length(way)));
	COLOR = vec4(mix(tint.rgb, vec3(0.03, 0.05, 0.14), dusk), max(d * strength, night));
}
