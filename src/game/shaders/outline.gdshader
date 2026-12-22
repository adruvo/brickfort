// Dark rim around the bugs: the same mesh turned inside out and blown up a little, so a
// crowd stays a crowd of single bugs on a small screen. Moves exactly like enemy.gdshader.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
stencil_mode write, 1;

uniform float width = 0.028;
uniform vec3 ink : source_color = vec3(0.09, 0.06, 0.14);
// The outer rim is wider and light, like the paper edge of a sticker.
uniform float spread = 0.0;
// Drawn as if it stood this much closer to the camera, see plastic.gdshader.
uniform float nearer = 0.0;
// How much of the rim the legs get.
uniform float limb = 0.4;
uniform vec3 gold : source_color = vec3(1.0, 0.78, 0.12);

varying float champion;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	// 2 says champion; 1.6 is a held bug and 4 one with wet paint, they keep the dark rim.
	champion = step(1.9, mod(INSTANCE_CUSTOM.w, 4.0));
	float t = TIME * pace * 9.0 + phase;
	float weight = UV.x;
	float grow = width * (1.0 + champion * 1.1) + spread;
	if (abs(weight) > 1.5) {
		VERTEX.y += sin(TIME * 70.0 + phase) * 0.07 * abs(VERTEX.x) * 4.0;
		grow *= 0.5;
	} else if (abs(weight) > 0.5) {
		float swing = sin(t + (weight > 0.0 ? 0.0 : PI));
		VERTEX.z += swing * 0.07;
		VERTEX.y += max(swing, 0.0) * 0.03;
		// Legs stay thin: in a crowd their rims would close the gaps between the bugs.
		grow *= limb;
	} else {
		VERTEX.y += abs(sin(t)) * 0.045;
		VERTEX.x += sin(t * 0.5) * 0.016;
	}
	VERTEX.y *= 1.0 - 0.12 * INSTANCE_CUSTOM.y;
	VERTEX.xz *= 1.0 + 0.07 * INSTANCE_CUSTOM.y;
	VERTEX += NORMAL * grow;
	// No paper edge around thin legs: a crowd would turn into white scribble.
	if (spread > 0.0 && abs(weight) > 0.5 && abs(weight) < 1.5) {
		VERTEX = vec3(0.0, 0.1, 0.0);
	}
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	vec4 close = PROJECTION_MATRIX * (seen + vec4(0.0, 0.0, nearer, 0.0));
	POSITION.z = close.z / close.w * POSITION.w;
}

void fragment() {
	ALBEDO = mix(ink, gold, champion * step(spread, 0.0));
}
