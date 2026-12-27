// A thin line around a bug or a toy, only where it stands before something else: no sticker edge.
// Moves like bug.gdshader.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
stencil_mode write, 1;

uniform float width = 0.012;
uniform vec3 ink : source_color = vec3(0.02, 0.018, 0.02);
// Share of the width on legs and feelers: full lines there close a crowd to one dark net.
uniform float limb = 0.3;
uniform float nearer = 0.0;
// The line of legs and feelers.
uniform vec3 limb_ink : source_color = vec3(0.02, 0.018, 0.02);

varying float champion;
varying float thin;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float pace = INSTANCE_CUSTOM.z;
	champion = step(1.9, mod(INSTANCE_CUSTOM.w, 4.0));
	float t = TIME * pace * 9.0 + phase;
	float weight = UV.x;
	thin = step(0.05, abs(weight));
	float grow = width * (1.0 + champion);
	if (abs(weight) > 1.5) {
		VERTEX.y += sin(TIME * 70.0 + phase) * 0.07 * abs(VERTEX.x) * 4.0;
		grow = 0.0;
	} else if (abs(weight) > 0.4) {
		float swing = sin(t + (weight > 0.0 ? 0.0 : PI)) * (abs(weight) - 0.3) * 1.4;
		VERTEX.z += swing * 0.075;
		VERTEX.y += max(swing, 0.0) * 0.035;
		grow *= limb;
	} else {
		VERTEX.y += sin(t * 2.0) * 0.008;
		VERTEX.x += sin(t) * 0.008;
	}
	VERTEX.y *= 1.0 - 0.12 * INSTANCE_CUSTOM.y;
	VERTEX.xz *= 1.0 + 0.07 * INSTANCE_CUSTOM.y;
	VERTEX += NORMAL * grow;
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	vec4 close = PROJECTION_MATRIX * (seen + vec4(0.0, 0.0, nearer, 0.0));
	POSITION.z = close.z / close.w * POSITION.w;
}

void fragment() {
	ALBEDO = mix(mix(ink, limb_ink, thin), vec3(0.75, 0.5, 0.12), champion);
}
