// Glossy toy plastic: vertex color, tight highlight, clearcoat and a soft rim.
// Opaque on purpose: writing ALPHA would move every brick and toy to the transparent pass
// without depth, and toys would vanish behind the bricks they stand on. The see-through
// version for placement ghosts is ghost.gdshader.
shader_type spatial;

uniform float roughness : hint_range(0.0, 1.0) = 0.22;
uniform float coat : hint_range(0.0, 1.0) = 0.7;
uniform float rim_power : hint_range(0.0, 1.0) = 0.35;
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
}
