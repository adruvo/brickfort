// The number over a gang of bugs, always facing the camera: a bone plate with a dark rim and one
// or two digits out of a strip of ten. INSTANCE_CUSTOM.x: the number.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled;

uniform sampler2D digits : source_color, filter_linear_mipmap;
uniform vec3 plate : source_color = vec3(0.8, 0.74, 0.6);
uniform vec3 ink : source_color = vec3(0.05, 0.045, 0.05);

varying float number;

void vertex() {
	number = INSTANCE_CUSTOM.x;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float scale = length(MODEL_MATRIX[0].xyz);
	vec3 world = origin + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * scale;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

float digit(vec2 at, float value) {
	vec2 inside = step(vec2(0.0), at) * step(at, vec2(1.0));
	return texture(digits, vec2((clamp(at.x, 0.02, 0.98) + value) / 10.0, clamp(at.y, 0.0, 1.0))).a * inside.x * inside.y;
}

void fragment() {
	vec2 p = UV - 0.5;
	float d = length(p);
	float tens = floor(number / 10.0);
	float ones = mod(number, 10.0);
	float letter;
	if (tens < 0.5) {
		letter = digit((p + vec2(0.26, 0.36)) / vec2(0.52, 0.72), ones);
	} else {
		letter = digit((p + vec2(0.4, 0.3)) / vec2(0.42, 0.6), tens)
			+ digit((p + vec2(0.02, 0.3)) / vec2(0.42, 0.6), ones);
	}
	float soft = fwidth(d);
	vec3 color = mix(plate, ink, smoothstep(0.42 - soft, 0.42, d));
	ALBEDO = mix(color, ink, clamp(letter, 0.0, 1.0));
	ALPHA = 1.0 - smoothstep(0.5 - soft, 0.5, d);
}
