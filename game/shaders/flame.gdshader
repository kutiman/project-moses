shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// One tongue of flame on a quad that turns to face the camera.
// Each instance gets its own phase and speed through INSTANCE_CUSTOM.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float intensity = 1.0;
uniform vec3 core_color : source_color = vec3(1.0, 0.93, 0.7);
uniform vec3 mid_color : source_color = vec3(1.0, 0.5, 0.08);
uniform vec3 edge_color : source_color = vec3(0.75, 0.1, 0.01);

varying float phase;
varying float speed;

void vertex() {
	phase = INSTANCE_CUSTOM.x;
	speed = INSTANCE_CUSTOM.y;

	// The quad's base sits at y = 0 and its tip at y = 1. Sway the tip.
	float sway = sin(TIME * 1.7 * speed + phase * 40.0) * 0.07 + sin(TIME * 3.1 * speed + phase * 17.0) * 0.035;
	VERTEX.x += sway * VERTEX.y * VERTEX.y;

	// Turn around the vertical axis to face the camera, keeping scale.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
		MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float y = 1.0 - UV.y; // 0 at the base, 1 at the tip
	float x = (UV.x - 0.5) * 2.0;
	float t = TIME * speed;

	// Two layers of noise scrolling upward at different speeds.
	float n1 = texture(noise_tex, vec2(UV.x * 0.55 + phase * 3.7, UV.y * 0.45 + t * 0.55 + phase)).r;
	float n2 = texture(noise_tex, vec2(UV.x * 1.2 - phase * 1.3, UV.y * 0.9 + t * 1.0)).r;
	float n = n1 * 0.65 + n2 * 0.35;

	x += (n2 - 0.5) * 0.9 * y;

	// A teardrop: closed at the base, widest a third of the way up, pointed at the tip.
	float prof = max(pow(y, 0.22) * pow(1.0 - y, 0.9) * 1.55, 0.001);
	float body = 1.0 - abs(x) / (0.75 * prof);

	// Noise eats into the body, more so higher up, which breaks it into tongues.
	float v = body + (n - 0.5) * 1.3 * (0.45 + y) - y * 0.35;

	float a = smoothstep(0.0, 0.35, v) * 0.75 * smoothstep(0.0, 0.3, y);
	float heat = clamp(v, 0.0, 1.0) * (1.0 - y * 0.7);
	vec3 col = mix(edge_color, mid_color, smoothstep(0.0, 0.35, heat));
	col = mix(col, core_color, smoothstep(0.5, 0.95, heat));

	ALBEDO = col * intensity;
	ALPHA = a;
}
