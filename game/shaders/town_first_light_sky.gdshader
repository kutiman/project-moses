shader_type sky;

// First light over the town below Giza (job 30). A copy of the pyramid
// plain's first_light_sky.gdshader (job 12), which that place still uses.
//
// What changed: the sun is behind the player now. The town lies east of the
// pyramids, so the player looks west, away from the sun, at the paler, pinker
// half of the sky: the pink band and the earth's blue shadow are wider and
// stronger, and the pyramids stand in them. The sun has been up about twenty
// minutes, so fewer stars remain, and only in the west. The painted plate of
// take A is gone: the town has no painting.

uniform vec3 sun_dir = vec3(0.37, 0.03, -0.93);   // towards the sun
uniform vec3 zenith_color : source_color = vec3(0.05, 0.07, 0.15);
uniform vec3 high_color : source_color = vec3(0.12, 0.15, 0.25);
uniform vec3 mid_color : source_color = vec3(0.19, 0.22, 0.31);
uniform vec3 horizon_color : source_color = vec3(0.46, 0.35, 0.35);
uniform vec3 glow_color : source_color = vec3(0.96, 0.72, 0.50);
uniform vec3 sun_color : source_color = vec3(1.0, 0.93, 0.74);
uniform vec3 cloud_lit_color : source_color = vec3(0.95, 0.72, 0.48);
uniform vec3 cloud_far_color : source_color = vec3(0.42, 0.33, 0.36);
uniform vec3 cloud_shade_color : source_color = vec3(0.17, 0.17, 0.24);
uniform vec3 belt_color : source_color = vec3(0.62, 0.45, 0.50);
uniform vec3 earth_shadow_color : source_color = vec3(0.24, 0.26, 0.38);
uniform vec3 ground_color : source_color = vec3(0.30, 0.24, 0.22);
uniform sampler2D cloud_noise : repeat_enable, filter_linear_mipmap;

uniform float energy = 1.0;
uniform float sun_energy = 14.0;
uniform float glow_energy = 1.0;
uniform float cloud_cover = 0.38;
uniform float star_energy = 0.35;
uniform float belt_strength = 0.9;     // the pink band opposite the sun
uniform float belt_top = 0.22;         // how high it climbs, as the sine of its height
uniform float west_lift = 0.35;        // how much paler the west sky is, low down

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 s = normalize(sun_dir);
	float h = d.y;
	float t = max(h, 0.0);

	// How much this way faces the sun: across the whole sky, and close by.
	float az = max(dot(normalize(vec3(d.x, 0.0, d.z) + 1e-5), normalize(vec3(s.x, 0.0, s.z))), 0.0);
	float sd = max(dot(d, s), 0.0);
	float near_sun = pow(sd, 10.0);

	// The sky from the horizon up: mauve, lavender, night blue.
	vec3 col = mix(horizon_color, mid_color, smoothstep(0.0, 0.13, t));
	col = mix(col, high_color, smoothstep(0.1, 0.26, t));
	col = mix(col, zenith_color, smoothstep(0.25, 0.75, t));

	// Towards the sun the low sky warms, and the warmth climbs higher.
	float warm = pow(az, 6.0) * exp(-t * mix(20.0, 11.0, pow(sd, 30.0)));
	col = mix(col, glow_color, clamp(warm, 0.0, 1.0) * 0.85);
	col += glow_color * glow_energy * (pow(sd, 220.0) * 1.4 + pow(sd, 50.0) * 0.3 + pow(sd, 12.0) * 0.04);

	// Opposite the sun, a pink band low over the horizon above the earth's
	// blue shadow: what a clear sky does at sunrise.
	// Over the town the player looks into this half of the sky, so it is wider:
	// the band climbs higher, and the low west is paler.
	float anti = pow(max(-dot(normalize(vec3(d.x, 0.0, d.z) + 1e-5), normalize(vec3(s.x, 0.0, s.z))), 0.0), 1.2);
	col = mix(col, mix(col, belt_color, 0.6) + vec3(0.04, 0.03, 0.04), anti * west_lift * (1.0 - smoothstep(0.0, belt_top * 1.6, t)));
	col = mix(col, belt_color, anti * smoothstep(0.035, 0.07, t) * (1.0 - smoothstep(belt_top * 0.4, belt_top, t)) * belt_strength);
	col = mix(col, earth_shadow_color, anti * (1.0 - smoothstep(0.0, 0.045, t)) * 0.7);

	// The disc, and a tight bloom around it.
	float disc = smoothstep(0.99985, 0.99993, sd);
	col += sun_color * sun_energy * disc;
	col += sun_color * pow(sd, 900.0) * sun_energy * 0.25;

	// The last stars, only high up and away from the sun.
	vec3 p = d * 300.0;
	vec3 ip = floor(p);
	vec3 fp = fract(p) - 0.5;
	float star = step(0.993, hash13(ip)) * smoothstep(0.3, 0.0, length(fp));
	float bright = hash13(ip + 7.0);
	float vis = smoothstep(0.18, 0.5, t) * (1.0 - az * 0.8);
	col += vec3(0.9, 0.95, 1.0) * star * (0.2 + 1.8 * bright * bright * bright) * vis * star_energy;

	// Long low clouds, in streaks: bright gold where the sun is behind them,
	// dusty mauve on the far side, and darker blue-grey higher up.
	if (h > -0.01) {
		vec2 cuv = d.xz / (t + 0.06) * 0.08;
		float n = texture(cloud_noise, cuv * vec2(0.35, 2.2) + vec2(0.31, 0.17)).r;
		float n2 = texture(cloud_noise, cuv * vec2(1.3, 6.0) + vec2(0.7, 0.2)).r;
		float c = smoothstep(1.0 - cloud_cover, 1.0 - cloud_cover + 0.28, n * 0.75 + n2 * 0.35);
		c *= smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.18, 0.4, t));
		vec3 lit = mix(cloud_far_color, cloud_lit_color, pow(az, 4.0) * exp(-t * 9.0));
		lit += cloud_lit_color * pow(sd, 120.0) * 2.5;
		vec3 ccol = mix(lit, cloud_shade_color, smoothstep(0.05, 0.22, t) * (1.0 - pow(sd, 150.0)));
		// The edge of a cloud near the sun burns brighter than its middle.
		float rim = c * (1.0 - c) * 4.0 * near_sun;
		col = mix(col, ccol, c * 0.7) + cloud_lit_color * rim * 1.5;
	}

	// Below the horizon: haze over unseen land.
	col = mix(col, ground_color + glow_color * 0.2 * pow(az, 3.0), smoothstep(0.0, -0.05, h));
	col *= energy;
	COLOR = col;
}
