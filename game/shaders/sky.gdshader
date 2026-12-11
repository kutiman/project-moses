shader_type sky;

// Dusk sky: the sun has just set. Deep blue above, a warm band on the
// horizon that is strongest toward the sunset, stars, and thin clouds
// lit from below.

uniform vec3 sun_dir = vec3(0.55, -0.04, -0.83);
uniform vec3 zenith_color : source_color = vec3(0.012, 0.022, 0.07);
uniform vec3 upper_color : source_color = vec3(0.06, 0.07, 0.19);
uniform vec3 band_color : source_color = vec3(0.55, 0.22, 0.28);
uniform vec3 horizon_color : source_color = vec3(1.0, 0.45, 0.12);
uniform vec3 ground_color : source_color = vec3(0.03, 0.025, 0.03);
uniform sampler2D cloud_noise : repeat_enable, filter_linear_mipmap;
uniform float energy = 1.0;
uniform float star_energy = 1.5;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 s = normalize(sun_dir);
	float h = d.y;
	float t = clamp(h, 0.0, 1.0);

	// 1 when facing the sunset, 0 when facing away.
	float az = max(dot(normalize(vec3(d.x, 0.0, d.z)), normalize(vec3(s.x, 0.0, s.z))), 0.0);
	float sunset = pow(az, 6.0);

	vec3 col = mix(upper_color, zenith_color, smoothstep(0.15, 0.8, t));

	// A violet wash above the afterglow.
	col = mix(col, vec3(0.2, 0.09, 0.2), sunset * exp(-t * 3.5) * 0.8);

	// The warm band hugging the horizon.
	float band = exp(-t * mix(18.0, 9.0, sunset));
	vec3 warm = mix(band_color * 0.35, horizon_color, sunset);
	col = mix(col, warm, band * mix(0.35, 1.0, sunset));

	float sd = max(dot(d, s), 0.0);
	col += vec3(1.0, 0.42, 0.14) * pow(sd, 30.0) * 0.3;
	col += vec3(1.0, 0.7, 0.35) * pow(sd, 260.0) * 0.5;

	// Stars, hidden where the sky is still bright.
	vec3 p = d * 300.0;
	vec3 ip = floor(p);
	vec3 fp = fract(p) - 0.5;
	float r = hash13(ip);
	float star = step(0.991, r) * smoothstep(0.3, 0.0, length(fp));
	float bright = hash13(ip + 7.0);
	float lum = dot(col, vec3(0.3, 0.5, 0.2));
	float vis = smoothstep(0.03, 0.4, t) * (1.0 - clamp(lum * 5.0, 0.0, 1.0));
	col += vec3(0.9, 0.95, 1.0) * star * (0.25 + 2.4 * bright * bright * bright) * vis * star_energy;

	// Thin clouds, lit warm from below on the sunset side.
	if (h > 0.0) {
		vec2 cuv = d.xz / (h + 0.12) * 0.12;
		float c = texture(cloud_noise, cuv * vec2(0.5, 1.4) + vec2(0.13, 0.4)).r;
		c = smoothstep(0.52, 0.8, c) * smoothstep(0.02, 0.2, h) * (1.0 - smoothstep(0.45, 0.8, h));
		vec3 ccol = mix(vec3(0.05, 0.05, 0.1), vec3(1.0, 0.36, 0.16), sunset * exp(-t * 5.0));
		col = mix(col, ccol, c * 0.6);
	}

	col = mix(col, ground_color + warm * 0.05, smoothstep(0.0, -0.08, h));
	COLOR = col * energy;
}
