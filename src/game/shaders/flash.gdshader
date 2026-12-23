// Where a shot lands, on a small card that faces the camera. One shape per kind of hit:
// 0 star of four thin rays, 1 splash with drops, 2 splat, 3 spark ring, 4 cloud of a pop.
// All hits are one MultiMesh (FxCards): the color of the instance and INSTANCE_CUSTOM: x = fade, runs
// from 1 to 0, y = style, z = turn, differs from hit to hit, w = alpha.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

varying flat vec4 look;

void vertex() {
	look = INSTANCE_CUSTOM;
	vec3 middle = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 at = middle + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * size;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
	// Drawn a little in front, so half of it does not sink into the bug.
	POSITION.z += 0.0008 * POSITION.w;
}

void fragment() {
	vec4 color = vec4(COLOR.rgb, look.w);
	float fade = look.x;
	int style = int(look.y + 0.5);
	float turn = look.z;
	vec2 p = (UV - 0.5) * 2.0;
	float t = 1.0 - fade;
	float grow = 1.0 - (1.0 - t) * (1.0 - t);
	float r = length(p);
	float a = atan(p.y, p.x) + turn;
	float body = 0.0;
	float core = 0.0;
	if (style == 0) {
		float ray = pow(abs(cos(a * 2.0)), 5.0);
		float size = (0.25 + 0.7 * ray) * (0.45 + 0.6 * grow) * smoothstep(0.0, 0.35, fade);
		body = step(r, size);
		core = step(r, size * 0.55);
	} else if (style == 1) {
		float lobe = 0.5 + 0.5 * cos(a * 6.0);
		float outer = (0.3 + 0.6 * grow) * (0.72 + 0.28 * lobe);
		float inner = outer * (0.25 + 0.72 * grow);
		body = step(r, outer) * step(inner, r);
		core = body * step(outer * 0.88, r);
	} else if (style == 2) {
		float lobe = 0.62 + 0.2 * cos(a * 3.0) + 0.18 * cos(a * 5.0 + 1.3);
		float size = lobe * (0.4 + 0.6 * grow) * smoothstep(0.0, 0.4, fade);
		body = step(r, size);
		core = step(length(p + vec2(0.12, -0.14)), size * 0.3);
	} else if (style == 3) {
		float size = 0.25 + 0.7 * grow;
		float cut = step(0.35, fract(a * 1.2732));
		body = step(r, size) * step(size - 0.2 * fade - 0.03, r) * cut;
		core = body * step(size - 0.08, r);
	} else {
		float out_to = 0.2 + 0.42 * grow;
		float puff = 0.5 * (1.0 - grow * 0.75);
		float near = 9.0;
		for (int index = 0; index < 6; index++) {
			float way = float(index) * 1.0472 + turn;
			float big = puff * (0.8 + 0.35 * fract(float(index) * 0.618 + turn));
			near = min(near, length(p - vec2(cos(way), sin(way)) * out_to) - big);
		}
		near = min(near, r - puff * 0.9);
		body = step(near, 0.0);
		core = step(near, -0.09);
	}
	vec3 rim = color.rgb * (style == 4 ? 0.72 : 0.5);
	vec3 hot = style == 4 ? color.rgb : mix(color.rgb, vec3(1.0), 0.6);
	ALBEDO = mix(rim, hot, core);
	ALPHA = body * color.a;
}
