// What a toy shoots, drawn on a flat ribbon that faces the camera. Every toy has a shape and
// a color of its own, with a dark edge so it reads on a light rug:
// 0 dart that flies, 1 laser, 2 water drops, 3 paint and clay in blobs, 4 lightning, 5 tongue.
// UV.y runs along the way, 0 at the target. All shots are one MultiMesh (FxCards): the color of the
// instance and INSTANCE_CUSTOM: x = fade, runs from 1 to 0, y = style, z = length in widths, w = alpha.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

varying flat vec4 look;

void vertex() {
	look = INSTANCE_CUSTOM;
}

void fragment() {
	vec3 color = COLOR.rgb;
	float fade = look.x;
	int style = int(look.y + 0.5);
	float span = look.z;
	float alpha = look.w;
	float side = abs(UV.x - 0.5) * 2.0;
	float along = 1.0 - UV.y;
	float t = 1.0 - fade;
	vec3 ink = color * 0.32;
	vec3 hot = mix(color, vec3(1.0), 0.75);
	float body = 0.0;
	float core = 0.0;
	float gone = 1.0;
	if (style == 0) {
		float head = t * 1.25;
		float tail = head - along;
		float dart = step(0.0, tail) * smoothstep(0.5, 0.0, tail);
		float wide = mix(0.95, 0.15, clamp(tail * 2.4, 0.0, 1.0));
		body = step(side, wide) * step(0.04, dart);
		core = step(side, wide * 0.5) * step(0.25, dart);
	} else if (style == 1) {
		float wide = 0.3 + 0.7 * fade * fade;
		body = 1.0 - smoothstep(wide - 0.12, wide, side);
		core = 1.0 - smoothstep(wide * 0.3, wide * 0.42, side);
		gone = smoothstep(0.0, 0.25, fade);
	} else if (style == 2) {
		float run = fract(along * span * 1.5 - t * 2.2);
		float drop = length(vec2(side * 0.75, (run - 0.5) * 1.7));
		float reach = step(along, t * 2.4) * step(t * 1.6 - 0.75, along);
		body = step(drop, 0.62) * reach;
		core = step(length(vec2(side * 0.75 + 0.05, (run - 0.62) * 1.7)), 0.26) * reach;
	} else if (style == 3) {
		float head = t * 1.15;
		float blob = length(vec2(side, (along - head) * span * 1.7));
		float drip = length(vec2(side * 1.7, (along - head + 0.55 / span) * span * 1.9));
		body = max(step(blob, 0.95), step(drip, 0.7));
		core = step(length(vec2(side + 0.25, (along - head) * span * 1.7 - 0.25)), 0.3);
	} else if (style == 4) {
		body = 1.0 - smoothstep(0.8, 0.95, side);
		core = 1.0 - smoothstep(0.3, 0.42, side);
		gone = step(0.3, fract(fade * 3.0 + 0.2)) * step(0.05, fade);
	} else {
		float out_to = sin(clamp(t, 0.0, 1.0) * PI);
		float tip = length(vec2(side, (along - out_to) * span * 1.3));
		body = max(step(side, 0.45) * step(along, out_to), step(tip, 1.0));
		core = step(side, 0.16) * step(along, out_to);
	}
	float rim = body * (1.0 - smoothstep(0.55, 0.75, side)) ;
	vec3 shade = mix(ink, color, style == 1 || style == 4 ? 1.0 : clamp(rim + 0.35, 0.0, 1.0));
	ALBEDO = mix(shade, hot, core);
	ALPHA = body * gone * alpha;
}
