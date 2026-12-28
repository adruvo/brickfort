// What the maze stands on, in the measure of the grid, worked out from the world position: 0 an
// old carpet, 1 a linen cloth, 2 a woven bath mat, 3 a faded quilt, 4 a woollen plaid, 5
// the flagstones of the cellar with a gutter around them. Every cell
// can be counted, and while a wave runs the print fades to one quiet tone under the bugs.
shader_type spatial;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform int style = 0;
uniform vec2 half_size = vec2(6.4, 8.4);
uniform vec2 grid_half = vec2(5.5, 7.5);
uniform vec3 field : source_color = vec3(0.5);
uniform vec3 field_b : source_color = vec3(0.45);
uniform vec3 trim : source_color = vec3(0.3);
uniform vec3 trim_b : source_color = vec3(0.2);

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float line(float at, float where, float wide) {
	return smoothstep(wide, wide * 0.55, abs(at - where));
}

// Distance along the border: an ornament repeats along the longer way of each side.
vec2 border_at(vec2 p, vec2 edge) {
	return edge.x < edge.y ? vec2(p.y, edge.x) : vec2(p.x, edge.y);
}

// A woven ornament in the middle of an old carpet and a quarter of it in every corner: x how much
// of the first color, y of the second. It keeps out of the way of the cells and stays faint.
vec2 medallion(vec2 p) {
	vec2 m = p / vec2(3.7, 5.1);
	float r = length(m) * (1.0 + 0.06 * cos(atan(m.y, m.x) * 10.0));
	vec2 ink = vec2(smoothstep(1.02, 0.98, r) * smoothstep(0.7, 0.74, r), line(r, 1.06, 0.03) + line(r, 0.66, 0.025));
	float star = length(m) * (1.0 + 0.24 * cos(atan(m.y, m.x) * 8.0));
	ink += vec2(smoothstep(0.42, 0.39, star), line(star, 0.47, 0.03) + smoothstep(0.17, 0.14, star));
	vec2 c = (grid_half - abs(p)) / vec2(2.5, 3.1);
	float k = length(c) * (1.0 + 0.07 * cos(atan(c.y, c.x) * 12.0));
	ink += vec2(smoothstep(1.0, 0.96, k) * smoothstep(0.62, 0.66, k), line(k, 1.05, 0.035) + smoothstep(0.36, 0.33, k));
	return min(ink, vec2(1.0));
}

// The ring a wet cup left, brown where it dried.
float cup(vec2 p, vec2 at, float wide) {
	vec2 q = p - at;
	return line(length(q) + 0.012 * sin(atan(q.y, q.x) * 5.0), wide, 0.045) * (0.65 + 0.35 * sin(atan(q.y, q.x) + 1.0));
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 edge = half_size - abs(p);
	float border = min(edge.x, edge.y);
	vec2 in_grid = step(abs(p), grid_half);
	float inside = in_grid.x * in_grid.y;
	vec2 cell = floor(p + grid_half);
	vec2 local = fract(p + grid_half) - 0.5;
	float checker = mod(cell.x + cell.y, 2.0);
	float seam = max(abs(local.x), abs(local.y));
	vec2 b = border_at(p, edge);
	float big = texture(grain, p * 0.055 + 0.3).r;
	vec4 near = texture(grain, p * 0.31);
	float mid = near.r;
	float fine = near.g;
	vec3 color;
	vec2 slope = vec2(0.0);
	float puddle = 0.0;
	if (style == 0) {
		color = mix(field, field_b, 0.42 * checker + 0.35 * big);
		float knot = 1.0 - smoothstep(0.1, 0.13, abs(local.x) + abs(local.y));
		float ring = line(abs(local.x) + abs(local.y), 0.24, 0.03);
		color = mix(color, trim, (knot + ring) * checker * 0.4 * (1.0 - 0.6 * calm));
		vec2 ink = medallion(p) * (1.0 - 0.55 * calm);
		color = mix(color, trim, 0.36 * ink.x);
		color = mix(color, trim_b, 0.4 * ink.y);
		vec3 band = trim;
		float n = b.x * 1.25;
		vec2 q = vec2(fract(n) - 0.5, (b.y - 0.52) * 1.6);
		float flower = length(q) * (1.0 + 0.35 * cos(atan(q.y, q.x) * 6.0));
		band = mix(band, field, smoothstep(0.3, 0.26, flower));
		band = mix(band, trim_b, smoothstep(0.17, 0.13, flower));
		band = mix(band, field, smoothstep(0.07, 0.05, flower));
		float vine = line(q.y, 0.33 * sin(n * 6.2831), 0.05);
		band = mix(band, field_b * 0.8, vine * 0.7 * step(0.26, flower));
		band = mix(band, field, line(border, 0.86, 0.035) + line(border, 0.18, 0.03));
		band = mix(band, trim_b, step(border, 0.13) + line(border, 0.78, 0.03));
		color = mix(band, color, inside);
		// Worn down to the warp in places.
		color = mix(color, vec3(0.3, 0.25, 0.19), 0.4 * smoothstep(0.52, 0.72, mid * 0.6 + big * 0.5));
		float pile = sin(p.x * 62.0) * sin(p.y * 80.0);
		color *= 0.76 + 0.13 * pile + 0.28 * fine;
		slope = vec2(cos(p.x * 62.0), cos(p.y * 80.0)) * 0.18;
	} else if (style == 1) {
		color = mix(field, field_b, 0.5 * checker + 0.4 * big);
		// Broad threads of the second color cross in the cloth, two thin ones beside each.
		vec2 far = abs(abs(p) - vec2(2.5, 4.5));
		vec2 thread = smoothstep(vec2(0.56), vec2(0.44), far) * 0.5;
		thread += (smoothstep(vec2(0.05), vec2(0.02), abs(far - 0.78)) + smoothstep(vec2(0.05), vec2(0.02), abs(far - 0.98))) * 0.6;
		color = mix(color, trim, 0.34 * (thread.x + thread.y) * (1.0 - 0.6 * calm));
		color = mix(color, vec3(0.2, 0.13, 0.07), 0.34 * (cup(p, vec2(-3.6, 5.6), 0.62) + cup(p, vec2(-2.9, 6.2), 0.62)));
		// Woven stripes near the hem, three on every side.
		vec3 hem = field * 1.02;
		hem = mix(hem, trim, line(border, 0.62, 0.17));
		hem = mix(hem, trim, line(border, 0.33, 0.05));
		hem = mix(hem, trim_b, line(border, 0.2, 0.03));
		color = mix(hem, color, inside);
		float weave = sin(p.x * 95.0) * sin(p.y * 95.0);
		color *= 0.76 + 0.12 * weave + 0.22 * fine + 0.1 * mid;
		// Soft creases from the drawer.
		float fold = exp(-abs(p.x - 0.4) * 9.0) + exp(-abs(p.y + 3.1) * 9.0) + exp(-abs(p.y - 3.9) * 9.0);
		color *= 1.0 + 0.1 * fold;
		slope = vec2(cos(p.x * 95.0), cos(p.y * 95.0)) * 0.16;
	} else if (style == 2) {
		// Terry cotton: every cell a low cushion between flat woven lines.
		color = mix(field, field_b, 0.55 * checker + 0.3 * big);
		float groove = smoothstep(0.42, 0.49, seam);
		color = mix(color, trim * 1.1, groove * 0.5 * inside);
		// A wave woven into the pile, one line for every second cell.
		float wave = abs(fract(p.y * 0.5 + 0.16 * sin(p.x * 3.1416)) - 0.5);
		color = mix(color, trim, 0.4 * smoothstep(0.1, 0.05, wave) * (1.0 - 0.6 * calm));
		vec3 band = mix(field, trim, line(border, 0.5, 0.3));
		float tooth = abs(fract(b.x * 1.5) - 0.5) * 0.34;
		band = mix(band, field, line(border, 0.4 + tooth, 0.045));
		band = mix(band, trim_b, line(border, 0.14, 0.05));
		color = mix(band, color, inside);
		float loops = sin(p.x * 48.0 + sin(p.y * 23.0)) * sin(p.y * 51.0);
		color *= 0.76 + 0.14 * loops + 0.26 * fine;
		// It never dried in one corner.
		color *= 1.0 - 0.24 * smoothstep(0.45, 0.7, mid * 0.5 + big * 0.6);
		slope = local * groove * 0.7 * inside + vec2(cos(p.x * 48.0), cos(p.y * 51.0)) * 0.14;
	} else if (style == 3) {
		// One patch per cell out of four old fabrics, sewn by hand.
		float pick = hash2(cell + 3.0);
		vec3 cloth = pick < 0.34 ? field : (pick < 0.66 ? field_b : (pick < 0.84 ? mix(field, trim, 0.4) : mix(field_b, trim_b, 0.42)));
		float print = pick < 0.34 ? line(fract(local.x * 7.0), 0.5, 0.22) : (pick < 0.66 ? smoothstep(0.28, 0.2, length(fract(local * 5.0) - 0.5)) : line(fract((local.x + local.y) * 5.0), 0.5, 0.2));
		cloth = mix(cloth, cloth * 0.72, print * 0.55 * (1.0 - 0.7 * calm));
		cloth *= 0.9 + 0.16 * checker;
		float stitch = line(seam, 0.44, 0.016) * step(0.5, fract((abs(local.x) > abs(local.y) ? local.y : local.x) * 11.0));
		cloth = mix(cloth, vec3(0.62, 0.56, 0.44), stitch * 0.6);
		cloth *= 1.0 - 0.4 * smoothstep(0.47, 0.5, seam);
		vec3 band = mix(trim, trim_b, line(border, 0.47, 0.2));
		band = mix(band, field, line(border, 0.84, 0.03) + line(border, 0.1, 0.05));
		color = mix(band, cloth, inside);
		color *= 0.72 + 0.26 * fine + 0.26 * big;
		slope = local * smoothstep(0.3, 0.5, seam) * 0.8 * inside + (near.rg - 0.5) * 0.5;
	} else if (style == 5) {
		// One worn stone for every cell, laid by hand, with moss and lime in the joints.
		float own = hash2(cell + 7.0);
		vec2 shift = (vec2(hash2(cell + 1.0), hash2(cell + 2.0)) - 0.5) * 0.05;
		vec2 off = abs(local + shift + (near.rg - 0.5) * 0.035);
		float joint = smoothstep(0.445, 0.475, max(off.x, off.y) + 0.12 * max(off.x + off.y - 0.86, 0.0));
		color = mix(field, field_b, own) * (0.86 + 0.16 * checker);
		color *= 0.7 + 0.34 * mid + 0.24 * fine;
		// Lime where the water stood for years, dark where it still does.
		color = mix(color, field * 1.35, 0.35 * smoothstep(0.03, 0.0, abs(big - 0.55)) * (1.0 - calm));
		color = mix(color, trim * 0.6, joint * 0.8);
		slope = local * smoothstep(0.38, 0.47, max(off.x, off.y)) * 0.9;
		// Four grates drain the floor, each as large as its stone.
		vec2 grate = abs(abs(p) - vec2(3.0, 4.0));
		float g = max(grate.x, grate.y);
		if (g < 0.4) {
			float slot = smoothstep(0.32, 0.5, abs(fract((p.x - 0.5) * 6.0) - 0.5) * 2.0);
			vec3 iron = trim_b * (0.8 + 0.5 * fine);
			color = mix(vec3(0.004), iron, max(slot, step(0.33, g)));
		}
		puddle = smoothstep(0.6, 0.66, big * 0.7 + mid * 0.3 + 0.05 * own) * (1.0 - joint * 0.4);
		// The gutter: a channel under iron bars all around.
		vec3 band = vec3(0.006, 0.01, 0.012);
		float bars = smoothstep(0.55, 0.75, abs(fract(b.x * 3.0) - 0.5) * 2.0);
		band = mix(band, trim_b * (0.75 + 0.5 * fine), bars * step(abs(border - 0.45), 0.26));
		band = mix(field * 0.62 * (0.7 + 0.5 * mid), band, smoothstep(0.36, 0.33, abs(border - 0.45)));
		color = mix(band, color, inside);
		puddle *= inside;
		color *= 1.0 - 0.55 * puddle;
	} else {
		// Wool: broad and thin stripes that cross, in step with the cells.
		vec2 two = mod(cell, 2.0);
		float across = two.x;
		float down = two.y;
		color = mix(field, field_b, 0.5 * across + 0.5 * down);
		color = mix(color, trim, 0.32 * across * down);
		color = mix(color, trim_b, 0.42 * max(line(local.x, 0.0, 0.03), line(local.y, 0.0, 0.03)) * (1.0 - 0.6 * calm));
		float twill = sin((p.x + p.y) * 70.0);
		vec3 band = mix(trim, field_b, step(0.5, fract(b.x * 0.5)) * 0.4);
		band = mix(band, trim_b, line(border, 0.62, 0.1));
		// The fringe.
		band *= 1.0 - 0.6 * step(border, 0.26) * step(0.55, fract(b.x * 5.0));
		color = mix(band, color, inside);
		color *= 0.76 + 0.08 * twill + 0.26 * fine + 0.12 * big;
		slope = vec2(cos((p.x + p.y) * 70.0)) * 0.1;
	}
	// Where people walked for years it is thin and pale, along a way that has nothing to do with
	// the maze, and it does not lie flat.
	float way = abs(p.x + 1.4 * sin(p.y * 0.42 + 0.8) + 0.6);
	float worn = smoothstep(1.5, 0.3, way + (big - 0.5) * 2.4) * inside * step(float(style), 4.5);
	color = mix(color, vec3(dot(color, vec3(0.34, 0.5, 0.16))) * vec3(1.12, 1.06, 0.94), 0.34 * worn);
	color *= 0.93 + 0.16 * noise2(p * 0.42 + 5.0);
	// The lamp hangs over the middle, the corners lie in the evening.
	vec2 off = p / half_size;
	color *= 1.1 - 0.34 * smoothstep(0.25, 1.5, dot(off, off));
	// Under the bugs the print fades to one quiet tone.
	color = mix(color, mix(field, field_b, 0.4) * (0.8 + 0.25 * mid), calm * 0.45 * inside);
	float creased = floor_contact(p);
	ALBEDO = color * creased;
	ROUGHNESS = 0.95;
	SPECULAR = 0.12;
	EMISSION = color * creased * night_light(world_pos, vec3(0.0, 1.0, 0.0));
	if (puddle > 0.0) {
		// Left behind by the last tide: the fire and the lamp lie in it.
		vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz), 0.0)).xyz;
		float fire = clamp(dot(ray, normalize(glow_a.xyz - world_pos)), 0.0, 1.0);
		EMISSION += puddle * (min(mirrored(ray, 0.2), vec3(0.8)) * 0.16 + glow_a_tint * pow(fire, 14.0) * 0.2 * lit) * (1.0 - 0.5 * calm);
	}
	NORMAL_MAP = vec3(0.5 + slope.x, 0.5 + slope.y, 1.0);
	NORMAL_MAP_DEPTH = 0.6;
}
