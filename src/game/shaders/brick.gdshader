// The worn building bricks of the maze, one MultiMesh with one block per cell. Cells of the same
// piece grow together: INSTANCE_CUSTOM says on which sides (+x, -x, +z, -z) a cell of the same
// color stands, and the edges there are pulled over. The color of the instance is the plastic, its
// alpha the number of the color: every color has a mark of its own pressed into its studs, so the
// pieces can be told apart without seeing the color.
shader_type spatial;
stencil_mode write, 0;

#include "night.gdshaderinc"
#include "lit.gdshaderinc"

uniform float height = 0.55;
uniform float shoulder = 0.41;
uniform vec3 dust : source_color = vec3(0.45, 0.43, 0.41);

varying vec3 spot;
varying vec4 joined_sides;
varying vec3 face;

void vertex() {
	vec4 joined = INSTANCE_CUSTOM;
	joined_sides = joined;
	if (VERTEX.y < height + 0.001) {
		if (VERTEX.x > shoulder && joined.x > 0.5) {
			VERTEX.x = 0.5;
		} else if (VERTEX.x < -shoulder && joined.y > 0.5) {
			VERTEX.x = -0.5;
		}
		if (VERTEX.z > shoulder && joined.z > 0.5) {
			VERTEX.z = 0.5;
		} else if (VERTEX.z < -shoulder && joined.w > 0.5) {
			VERTEX.z = -0.5;
		}
	}
	spot = VERTEX;
	face = NORMAL;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// How far from the outer edge of the whole piece, seen from above.
float to_edge(vec2 p) {
	vec4 far = vec4(0.48 - p.x, 0.48 + p.x, 0.48 - p.y, 0.48 + p.y) + joined_sides * 2.0;
	return min(min(far.x, far.y), min(far.z, far.w));
}

// The mark in the middle of a stud: plain, ring, slot, cross, hole, triangle.
float pressed(vec2 p, int number) {
	float r = length(p);
	if (number == 1) {
		return smoothstep(0.026, 0.012, abs(r - 0.075));
	}
	if (number == 2) {
		return smoothstep(0.03, 0.018, abs(p.x)) * smoothstep(0.115, 0.1, abs(p.y));
	}
	if (number == 3) {
		float a = smoothstep(0.03, 0.018, abs(p.x)) * smoothstep(0.1, 0.088, abs(p.y));
		float b = smoothstep(0.03, 0.018, abs(p.y)) * smoothstep(0.1, 0.088, abs(p.x));
		return max(a, b);
	}
	if (number == 4) {
		return smoothstep(0.07, 0.055, r);
	}
	if (number == 5) {
		float side = max(abs(p.x) * 0.866 + p.y * 0.5, -p.y);
		return smoothstep(0.062, 0.05, side);
	}
	return 0.0;
}

void fragment() {
	vec3 base = lin(COLOR.rgb);
	float light = dot(base, vec3(0.3, 0.55, 0.15));
	// While a wave runs the pieces step back: darker and a little less apart in brightness, but with
	// all of their color, or six kinds of brick are one brown wall. What is brighter than all of
	// them is a toy.
	vec3 back = max(mix(vec3(light), base, 1.2), vec3(0.0));
	back *= 0.74 * pow(0.13 / max(light, 0.02), 0.18);
	base = mix(base, back, calm);
	light = mix(light, dot(back, vec3(0.3, 0.55, 0.15)), calm);
	float loud = 1.0 - 0.6 * calm;
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	float top = step(0.9, up);
	float edge_at = to_edge(spot.xz);
	vec2 at = top > 0.5 ? world_pos.xz : (abs(face.x) > abs(face.z) ? world_pos.zy : world_pos.xy);
	vec4 worn = texture(grain, at * 0.43);
	float big = worn.r;
	float fine = worn.g;
	float shade = 1.0;
	// Where hands and falls have worn it: along the upper edge.
	float rim = max(top * smoothstep(0.075, 0.0, edge_at), (1.0 - top) * smoothstep(height - 0.1, height, spot.y) * step(spot.y, height + 0.01));
	base = mix(base, vec3(light), (0.26 + 0.2 * big) * (1.0 - 0.55 * calm));
	base *= 0.72 + 0.42 * big + 0.14 * fine;
	base = mix(base, base * 1.7 + 0.05, 0.9 * worn.b * loud);
	base = mix(base, base * 1.5 + 0.04, 0.7 * loud * texture(grain, at.yx * 0.21 + 0.4).b);
	base = mix(base, base * 1.5 + 0.07, 0.85 * loud * rim * smoothstep(0.3, 0.58, fine));
	float rough = 0.36 + 0.36 * big;
	float gloss = 0.3 * (1.0 - big);
	vec2 stud = abs(spot.xz) - 0.24;
	if (spot.y < height + 0.004) {
		float ring = top * smoothstep(0.25, 0.145, length(stud));
		shade -= 0.42 * ring;
		base = mix(base, dust * 0.4, 0.6 * ring * smoothstep(0.35, 0.7, big));
	} else {
		vec2 p = vec2(stud.x * sign(spot.x), stud.y * sign(spot.z));
		shade -= 0.6 * top * pressed(p, int(COLOR.a * 10.0 + 0.5));
	}
	vec2 uv = (world_pos.xz + vec2(5.5, 7.5)) / vec2(11.0, 15.0);
	vec2 cell = (floor(uv * vec2(11.0, 15.0)) + 0.5) / vec2(11.0, 15.0);
	float toy = texture(brick_map, cell).g;
	shade -= 0.55 * toy * top * step(spot.y, height + 0.004) * smoothstep(0.58, 0.32, length(spot.xz));
	base = mix(base, dust * 0.5, 0.34 * top * smoothstep(0.4, 0.72, big));
	shade *= 0.5 + 0.5 * smoothstep(-0.05, 0.45, world_pos.y);
	vec3 way = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float e = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float share = lamp_share(world_pos);
	ALBEDO = base * shade;
	ROUGHNESS = calmer(rough, NORMAL);
	SPECULAR = 0.35 * (1.0 - 0.5 * calm);
	EMISSION = mirrored(ray, rough) * gloss * share * (0.2 + e * e * e) * shade * (1.0 - 0.6 * calm);
	EMISSION += rim_tint * e * e * e * 0.4 * max(up, 0.0);
	EMISSION += base * shade * night_light(world_pos, way);
}
