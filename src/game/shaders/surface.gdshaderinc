// What a thing is made of. MeshKit writes it into the alpha of the vertex color (its Finish):
// 1.0 plastic, 0.8 tin, 0.6 wood, 0.4 cloth and paper, 0.2 something that shines by itself.
// Textures (grain, weave, scratches) are worked out from the position on the object.

float hash3(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), f.x);
	float b = mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), f.x);
	float c = mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), f.x);
	float d = mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), f.x);
	return mix(mix(a, b, f.y), mix(c, d, f.y), f.z);
}

// The window mirrored in something glossy: four small bright panes. ray is the mirrored view.
float window_glint(vec3 ray) {
	const vec3 ahead = vec3(-0.44, 0.72, 0.54);
	const vec3 right = vec3(0.775, 0.0, 0.632);
	const vec3 up = vec3(-0.455, -0.694, 0.558);
	float depth = dot(ray, ahead);
	vec2 q = vec2(dot(ray, right), dot(ray, up)) / max(depth, 0.05);
	vec2 pane = smoothstep(vec2(0.3), vec2(0.24), abs(q)) * smoothstep(vec2(0.015), vec2(0.05), abs(q));
	return pane.x * pane.y * step(0.05, depth);
}
