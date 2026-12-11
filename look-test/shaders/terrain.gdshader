shader_type spatial;

// Desert rock and sand. Works in world space, so the ground and the loose
// rocks share one continuous surface: steep faces are layered rock, flat
// faces gather sand.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 rock_color : source_color = vec3(0.34, 0.235, 0.17);
uniform vec3 rock_dark : source_color = vec3(0.15, 0.105, 0.085);
uniform vec3 sand_color : source_color = vec3(0.47, 0.355, 0.24);
uniform float normal_depth = 0.6;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float tri(vec3 p, vec3 w) {
	return texture(noise_tex, p.zy).r * w.x + texture(noise_tex, p.xz).r * w.y + texture(noise_tex, p.xy).r * w.z;
}

void fragment() {
	vec3 w = pow(abs(world_normal), vec3(4.0));
	w /= (w.x + w.y + w.z);

	float n_big = tri(world_pos * 0.035, w);
	float n_mid = tri(world_pos * 0.31, w);
	float n_fine = tri(world_pos * 1.9, w);

	float slope = 1.0 - world_normal.y;
	float sand = smoothstep(0.34, 0.1, slope + (n_mid - 0.5) * 0.25);

	float strata = sin(world_pos.y * 2.4 + n_big * 9.0) * 0.5 + 0.5;
	vec3 rock = mix(rock_dark, rock_color, n_big * 0.6 + n_mid * 0.4);
	rock *= mix(0.8, 1.12, strata) * mix(0.8, 1.15, n_fine);

	vec3 sand_col = sand_color * mix(0.86, 1.08, n_fine) * mix(0.9, 1.05, n_big);

	ALBEDO = mix(rock, sand_col, sand);
	ROUGHNESS = mix(0.88, 0.97, sand);
	NORMAL_MAP = texture(normal_tex, world_pos.xz * 0.37).rgb;
	NORMAL_MAP_DEPTH = normal_depth * mix(1.0, 0.45, sand);
}
