// Conveyor belt of the toy train set: dark rubber ribs that run along -v with worn
// arrows on top and two steel rails at the sides. It runs only while bugs are about (BeltLayer).
shader_type spatial;

uniform vec3 rubber : source_color = vec3(0.13, 0.125, 0.125);
uniform vec3 rail : source_color = vec3(0.42, 0.43, 0.44);
uniform vec3 arrow : source_color = vec3(0.72, 0.5, 0.2);
// How far the belt has run, in cells.
uniform float run = 0.0;

void fragment() {
	vec2 uv = UV - 0.5;
	float side = abs(uv.x);
	float move = uv.y + run;
	float ribs = smoothstep(0.35, 0.5, abs(fract(move * 6.0) - 0.5));
	vec3 color = rubber * (1.0 - 0.28 * ribs);
	float along = fract(move - side * 0.8);
	float chevron = smoothstep(0.0, 0.05, along) * (1.0 - smoothstep(0.26, 0.31, along));
	chevron *= 1.0 - smoothstep(0.24, 0.28, side);
	color = mix(color, arrow, chevron * 0.8);
	float edge = smoothstep(0.4, 0.42, side);
	color = mix(color, rail * (0.85 + 0.3 * smoothstep(0.47, 0.44, side)), edge);
	ALBEDO = color;
	ROUGHNESS = mix(0.75, 0.3, edge);
	SPECULAR = 0.4;
}
