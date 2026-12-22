// Bugs and dust bunnies in one MultiMesh. Legs and wings move in the vertex shader.
// INSTANCE_CUSTOM: x = phase, y = hit flash, z = walk speed, w = slowed, plus 2 for a champion and 4 for wet paint.
shader_type spatial;

varying float flash;
varying float chilled;
varying float champion;
varying float painted;
varying vec3 spot;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	flash = INSTANCE_CUSTOM.y;
	chilled = mod(INSTANCE_CUSTOM.w, 2.0);
	champion = step(1.9, mod(INSTANCE_CUSTOM.w, 4.0));
	painted = step(3.9, INSTANCE_CUSTOM.w);
	spot = VERTEX;
	float t = TIME * pace * 9.0 + phase;
	float weight = UV.x;
	if (abs(weight) > 1.5) {
		// Wings: fast flap around the body axis.
		VERTEX.y += sin(TIME * 70.0 + phase) * 0.07 * abs(VERTEX.x) * 4.0;
	} else if (abs(weight) > 0.5) {
		// Legs: the two groups swing against each other.
		float swing = sin(t + (weight > 0.0 ? 0.0 : PI));
		VERTEX.z += swing * 0.07;
		VERTEX.y += max(swing, 0.0) * 0.03;
	} else {
		VERTEX.y += abs(sin(t)) * 0.02;
		VERTEX.x += sin(t * 0.5) * 0.008;
	}
	// A hit presses the bug flat for a moment (the outline does the same).
	VERTEX.y *= 1.0 - 0.2 * flash;
	VERTEX.xz *= 1.0 + 0.12 * flash;
}

void fragment() {
	vec3 base = mix(COLOR.rgb, vec3(0.45, 0.75, 1.0), chilled * 0.45);
	base = mix(base, base * vec3(1.35, 1.15, 0.7), champion);
	// Splashes of paint from above.
	float splash = sin(spot.x * 21.0 + 1.0) * sin(spot.z * 17.0) + spot.y * 2.2;
	base = mix(base, vec3(1.0, 0.16, 0.58), painted * smoothstep(0.1, 0.2, splash));
	ALBEDO = mix(base, vec3(1.0), flash);
	ROUGHNESS = 0.4;
	SPECULAR = 0.5;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = ALBEDO * (fresnel * 0.3 + flash * 0.8);
}
