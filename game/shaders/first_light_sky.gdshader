shader_type sky;

#include "res://shaders/painted.gdshaderinc"

// First light: the sun a hand's breadth above the horizon, as in take A.
// A night-blue sky still overhead with its last stars, lavender lower down,
// a band of dusty mauve along the horizon, and around the sun a cream and gold
// glow that lights the undersides of long low clouds.
//
// Written for the pyramid plain (job 12). It is a sibling of sky.gdshader, the
// first slice's dusk, not a change to it. The colours were read off the key
// picture's pixels.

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

// The painted sky: within the key picture's frame, the picture itself
// (see matte.gdshader), fading into this sky at the frame's edges.
uniform sampler2D plate : source_color, filter_linear_mipmap, repeat_disable;
uniform float plate_on = 0.0;
uniform mat3 key_inv;
uniform float focal = 2221.0;
uniform vec2 plate_size = vec2(2565.0, 1439.0);
uniform float plate_exposure = 1.0;
uniform float plate_white = 6.0;
uniform float plate_fade = 0.012;
uniform float energy = 1.0;
uniform float sun_energy = 14.0;
uniform float glow_energy = 1.0;
uniform float cloud_cover = 0.38;
uniform float star_energy = 1.2;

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
	float anti = pow(max(-dot(normalize(vec3(d.x, 0.0, d.z) + 1e-5), normalize(vec3(s.x, 0.0, s.z))), 0.0), 1.5);
	col = mix(col, belt_color, anti * smoothstep(0.0, 0.05, t) * exp(-t * 9.0) * 0.7);
	col = mix(col, earth_shadow_color, anti * (1.0 - smoothstep(0.0, 0.035, t)) * 0.6);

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
	if (plate_on > 0.0) {
		vec3 q = key_inv * d;
		if (q.z < 0.0) {
			vec2 uv = vec2(0.5 + focal * q.x / -q.z / plate_size.x, 0.5 - focal * q.y / -q.z / plate_size.y);
			vec2 edge = min(uv, 1.0 - uv) / plate_fade;
			float in_frame = clamp(min(edge.x, edge.y), 0.0, 1.0);
			if (in_frame > 0.0) {
				vec3 pc = untonemap(textureLod(plate, clamp(uv, 0.0, 1.0), 0.0).rgb, plate_exposure, plate_white);
				col = mix(col, pc, in_frame * plate_on);
			}
		}
	}
	COLOR = col;
}
