// Bugs and dust bunnies in one MultiMesh. Legs and wings move in the vertex shader.
// INSTANCE_CUSTOM: x = phase (its fraction says light or dark), y = hit flash, z = walk speed, w = slowed, plus 2 for a champion and 4 for wet paint.
shader_type spatial;

// From here on (model z) it is the head: lighter than the body, so a row of bugs is a row of
// heads. Bosses are built bigger.
uniform float head_from = 0.12;
// How different neighbours in a crowd are.
uniform float pair = 0.2;

varying float flash;
varying float chilled;
varying float champion;
varying float painted;
varying vec3 spot;
varying float tone;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	flash = INSTANCE_CUSTOM.y;
	chilled = mod(INSTANCE_CUSTOM.w, 2.0);
	champion = step(1.9, mod(INSTANCE_CUSTOM.w, 4.0));
	painted = step(3.9, INSTANCE_CUSTOM.w);
	spot = VERTEX;
	// In a crowd light and dark bugs take turns (EnemyLayer._phase).
	tone = fract(phase) > 0.5 ? 1.0 + pair : 1.0 - pair;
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
		VERTEX.y += abs(sin(t)) * 0.045;
		VERTEX.x += sin(t * 0.5) * 0.016;
	}
	// A hit presses the bug flat for a moment (the outline does the same).
	VERTEX.y *= 1.0 - 0.2 * flash;
	VERTEX.xz *= 1.0 + 0.12 * flash;
}

void fragment() {
	float head = smoothstep(head_from, head_from + 0.1, spot.z);
	vec3 base = COLOR.rgb * tone * mix(0.92, 1.3, head) + vec3(0.07, 0.055, 0.05) * head;
	base = mix(base, vec3(0.45, 0.75, 1.0), chilled * 0.45);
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
