// Dark rim around the bugs: the same mesh turned inside out and blown up a little, so a
// crowd stays a crowd of single bugs on a small screen. Moves exactly like enemy.gdshader.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform float width = 0.028;
uniform vec3 ink : source_color = vec3(0.09, 0.06, 0.14);
// The outer rim is wider and light, like the paper edge of a sticker.
uniform float spread = 0.0;
uniform vec3 gold : source_color = vec3(1.0, 0.78, 0.12);

varying float champion;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	champion = step(1.5, INSTANCE_CUSTOM.w);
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
		grow *= 0.4;
	} else {
		VERTEX.y += abs(sin(t)) * 0.02;
		VERTEX.x += sin(t * 0.5) * 0.008;
	}
	VERTEX.y *= 1.0 - 0.2 * INSTANCE_CUSTOM.y;
	VERTEX.xz *= 1.0 + 0.12 * INSTANCE_CUSTOM.y;
	VERTEX += NORMAL * grow;
	// No paper edge around thin legs: a crowd would turn into white scribble.
	if (spread > 0.0 && abs(weight) > 0.5 && abs(weight) < 1.5) {
		VERTEX = vec3(0.0, 0.1, 0.0);
	}
}

void fragment() {
	ALBEDO = mix(ink, gold, champion * step(spread, 0.0));
}
