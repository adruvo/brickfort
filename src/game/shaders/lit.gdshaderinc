// How the lamp falls on things. As in the engine, with a softer turn into the shade for small
// figures (wrap), fading away from the pool of the lamp, and safe against triangles thinner than
// a pixel, on which the light would become a white spark. Needs night.gdshaderinc.
uniform float wrap = 0.0;
// How much of the lamp shines back from it.
uniform float polish = 1.0;

void light() {
	float facing = clamp((dot(NORMAL, LIGHT) + wrap) / (1.0 + wrap), 0.0, 1.0);
	vec3 got = LIGHT_COLOR * ATTENUATION * facing * lamp_share(world_pos) / PI;
	if (!(got.r + got.g + got.b < 12.0)) {
		got = vec3(0.0);
	}
	vec3 middle = normalize(LIGHT + VIEW);
	float smooth_one = 1.0 - ROUGHNESS;
	float hard = mix(6.0, 140.0, smooth_one * smooth_one);
	float shine = pow(clamp(dot(NORMAL, middle), 0.0, 1.0), hard) * SPECULAR_AMOUNT * smooth_one * 2.2 * polish;
	DIFFUSE_LIGHT += got;
	SPECULAR_LIGHT += got * (shine < 4.0 ? shine : 0.0);
}
