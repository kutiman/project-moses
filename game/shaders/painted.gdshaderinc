// Shared by the shaders that show a painting in the world (the matte).
//
// The engine tone-maps everything it draws (ACES, as set on the Environment),
// which would change a painting's colours. untonemap() runs that mapping
// backwards, so a painted pixel drawn unshaded comes out on screen as the
// colour it is in the painting. Keep exposure and white equal to the
// Environment's tonemap_exposure and tonemap_white.

// target: the colour wanted on screen, in linear terms (a texture or uniform
// with the source_color hint already arrives linear).
vec3 untonemap(vec3 target, float exposure, float white) {
	const float TA = 0.0245786;
	const float TB = 0.000090537;
	const float TC = 0.983729;
	const float TD = 0.432951;
	const float TE = 0.238081;
	const float bias = 1.8;
	const mat3 rgb_to_rrt = mat3(
			vec3(0.59719 * bias, 0.35458 * bias, 0.04823 * bias),
			vec3(0.07600 * bias, 0.90834 * bias, 0.01566 * bias),
			vec3(0.02840 * bias, 0.13383 * bias, 0.83777 * bias));
	const mat3 odt_to_rgb = mat3(
			vec3(1.60475, -0.53108, -0.07367),
			vec3(-0.10208, 1.10813, -0.00605),
			vec3(-0.00327, -0.07276, 1.07602));
	vec3 u_y = clamp(target, vec3(0.0), vec3(0.93));
	float u_w = white * bias;
	float u_wt = (u_w * (u_w + TA) - TB) / (u_w * (TC * u_w + TD) + TE);
	// The engine does colour *= matrix, which is transpose(matrix) * colour.
	vec3 u_c = inverse(transpose(odt_to_rgb)) * (u_y * u_wt);
	u_c = clamp(u_c, vec3(0.0), vec3(0.999));
	vec3 u_a = u_c * TC - 1.0;
	vec3 u_b = u_c * TD - TA;
	vec3 u_k = u_c * TE + TB;
	vec3 u_x = (-u_b - sqrt(max(u_b * u_b - 4.0 * u_a * u_k, vec3(0.0)))) / (2.0 * u_a);
	vec3 u_col = inverse(transpose(rgb_to_rrt)) * u_x;
	return max(u_col, vec3(0.0)) / exposure;
}
