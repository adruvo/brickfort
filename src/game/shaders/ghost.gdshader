// See-through plastic for the brick or toy that is being placed (see plastic.gdshader).
shader_type spatial;

uniform float roughness : hint_range(0.0, 1.0) = 0.22;
uniform float coat : hint_range(0.0, 1.0) = 0.7;
uniform float rim_power : hint_range(0.0, 1.0) = 0.35;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float glow : hint_range(0.0, 2.0) = 0.0;

void fragment() {
	ALBEDO = COLOR.rgb * tint;
	ROUGHNESS = roughness;
	SPECULAR = 0.55;
	CLEARCOAT = coat;
	CLEARCOAT_ROUGHNESS = 0.08;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = ALBEDO * (fresnel * rim_power + glow);
	ALPHA = alpha;
}
