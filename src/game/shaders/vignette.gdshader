// A soft darkening toward the corners of the screen: the eye goes to the rug in the middle.
shader_type canvas_item;

uniform float strength = 0.32;
uniform vec4 tint : source_color = vec4(0.10, 0.07, 0.16, 1.0);

// 1 when a run is lost: night falls over the room, only the toy box keeps a pool of light.
uniform float dusk = 0.0;
uniform vec2 box_at = vec2(0.5, 0.8);
uniform float aspect = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.15);
	float d = smoothstep(0.42, 0.78, length(p));
	vec2 way = (UV - box_at) * (aspect > 1.0 ? vec2(aspect, 1.0) : vec2(1.0, 1.0 / aspect));
	// Moonlight, not darkness: every brick and bug of the lost board stays readable.
	float night = dusk * mix(0.0, 0.5, smoothstep(0.08, 0.5, length(way)));
	COLOR = vec4(mix(tint.rgb, vec3(0.04, 0.06, 0.24), dusk), max(d * strength, night));
}
