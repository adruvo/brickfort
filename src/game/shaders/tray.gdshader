// The shop of a run as a piece of furniture: a frame of painted or plain boards with a deep back.
// size is in canvas units, the grain runs along every board.
shader_type canvas_item;

uniform vec2 size = vec2(600.0, 1080.0);
uniform vec3 body : source_color = vec3(0.7, 0.45, 0.24);
uniform vec3 back : source_color = vec3(0.4, 0.25, 0.16);
// Width of the frame: left, top, right, bottom.
uniform vec4 frame = vec4(20.0, 20.0, 20.0, 20.0);
uniform vec2 corner = vec2(26.0, 0.0);
// 0 smooth paint, 1 rough old wood.
uniform float grain = 0.6;
uniform vec3 metal : source_color = vec3(0.85, 0.7, 0.4);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float low = mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x);
	return mix(low, mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

// along runs with the board, across over it, both in canvas units.
float fibers(float along, float across, float board) {
	float wave = noise(vec2(along * 0.006 + board * 7.3, across * 0.05 + board));
	float rings = abs(fract(wave * 5.0 + across * 0.02) - 0.5) * 2.0;
	float fine = noise(vec2(along * 0.03, across * 0.7 + board * 31.0));
	return 1.0 - grain * (0.16 * (1.0 - rings) + 0.14 * fine);
}

void fragment() {
	vec2 p = UV * size;
	vec2 far = size - p;
	// Which board of the frame is this, and how far from its inner edge.
	float left = frame.x - p.x;
	float top = frame.y - p.y;
	float right = frame.z - far.x;
	float bottom = frame.w - far.y;
	float side = max(left, right);
	float level = max(top, bottom);
	float inside = max(side, level);
	vec3 color;
	if (inside > 0.0) {
		bool lying = level > 0.0 && level >= side - 4000.0 && (top > 0.0 || bottom > 0.0);
		float grown = lying ? fibers(p.x, p.y, 1.0 + step(0.0, bottom)) : fibers(p.y, p.x, 4.0);
		color = body * grown * (lying ? 1.06 : 0.98);
		// Rounded edges catch the light above and lie in the shade below.
		float outer = lying ? (top > 0.0 ? p.y : far.y) : (left > 0.0 ? p.x : far.x);
		bool lit = top > 0.0 || (left > 0.0 && !lying);
		color += (lit ? 0.16 : -0.06) * smoothstep(7.0, 1.0, outer);
		color *= 1.0 - 0.28 * smoothstep(5.0, 0.0, inside);
		// Screws where the boards meet.
		vec2 near = min(p, far);
		float screw = length(near - vec2(max(frame.x, 18.0) * 0.5 + 1.0, frame.y * 0.5 + 1.0));
		float slot = step(abs(dot(near - vec2(max(frame.x, 18.0) * 0.5 + 1.0, frame.y * 0.5 + 1.0), vec2(0.7, 0.7))), 0.9);
		color = mix(color, metal * (1.0 - 0.45 * slot), smoothstep(6.0, 5.0, screw));
	} else {
		// The back: upright boards, dark under the top and beside the left wall.
		float x = p.x - frame.x;
		float board = floor(x / 96.0);
		float seam = min(fract(x / 96.0), 1.0 - fract(x / 96.0)) * 96.0;
		color = back * fibers(p.y, p.x, board) * (0.94 + 0.12 * hash(vec2(board, 3.0)));
		color *= 0.66 + 0.34 * smoothstep(0.0, 2.6, seam);
		color *= 0.62 + 0.38 * smoothstep(0.0, 34.0, -top);
		color *= 0.76 + 0.24 * smoothstep(0.0, 22.0, -left);
		color *= 0.86 + 0.14 * smoothstep(0.0, 12.0, -right);
	}
	// Rounded corners: x for the left ones, y for the right ones.
	float radius = p.x < size.x * 0.5 ? corner.x : corner.y;
	vec2 q = max(vec2(radius) - vec2(min(p.x, far.x), p.y), vec2(0.0));
	float away = length(q);
	COLOR = vec4(color, 1.0 - smoothstep(radius - 1.0, radius + 0.5, away));
}
