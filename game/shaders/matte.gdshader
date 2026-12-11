shader_type spatial;
render_mode fog_disabled;

// The matte: a painting laid onto the land from the point where it was seen.
//
// Every surface asks where it falls in the painting, as seen from the eye of
// the key picture, and shows that pixel. From the eye the world is the
// painting. From elsewhere it is the painting stretched over the true shapes,
// which holds up for far things and breaks down for near ones; so it is used
// only beyond paint_from metres, and nearer things are built properly.
//
// A surface the eye cannot see (the back of a dune, the land behind the
// pyramid) would wrongly receive the colour of whatever hides it. A short march
// through the height map, towards the eye, finds those and gives them the
// plain base colour instead.

#include "res://shaders/painted.gdshaderinc"

uniform sampler2D plate : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec3 eye;
uniform mat3 key_inv;
uniform float focal;
uniform vec2 plate_size;
uniform float heights_half;
uniform float paint_from = 150.0;
uniform float paint_full = 260.0;
uniform vec3 base_color : source_color = vec3(0.5);
uniform float exposure = 1.0;
uniform float white = 6.0;
uniform int debug = 0;
// The pyramid does not look itself up in the height map: its faces are too
// steep for the map's cells. Faces turned away from the eye are caught below.
uniform bool march = true;
// The pyramid, tested as a shape rather than looked up in the map.
uniform vec3 pyr_base;
uniform mat3 pyr_inv;
uniform float pyr_half;
uniform float pyr_h;
// Beyond this, smears cannot be seen from anywhere the player can walk, and
// the tests only add seams along the ridges.
uniform float test_until = 3000.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float land(vec2 xz) {
	return texture(heights, xz / (2.0 * heights_half) + 0.5).r;
}

void fragment() {
	vec3 q = key_inv * (wpos - eye);
	float w = 0.0;
	vec3 dbg = vec3(0.0);
	vec3 painted = vec3(0.0);
	if (q.z < -1.0) {
		vec2 px = vec2(plate_size.x * 0.5 + focal * q.x / -q.z, plate_size.y * 0.5 - focal * q.y / -q.z);
		vec2 uv = px / plate_size;
		float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
		float d = length((wpos - eye).xz);
		w = inside * smoothstep(paint_from, paint_full, d);
		dbg.r = inside;
		dbg.g = smoothstep(paint_from, paint_full, d);
		vec3 nw = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		bool test = d < test_until;
		if (test) {
			w *= step(0.0, dot(nw, eye - wpos));
		}
		if (w > 0.0) {
			vec3 to = eye - wpos;
			float len = length(to);
			vec3 dir = to / len;
			float reach = max(len - 60.0, 0.0);
			float seen = 1.0;
			for (int i = 1; i <= 64 && test; i++) {
				// Steps grow with distance: fine near the surface, coarse near the eye.
				float f = float(i) / 64.0;
				vec3 p = wpos + dir * (12.0 + reach * f * f);
				if (march && land(p.xz) > p.y + 3.0) {
					seen = 0.0;
					break;
				}
				vec3 l = pyr_inv * (p - pyr_base);
				if (l.y > 0.0 && l.y < pyr_h && max(abs(l.x), abs(l.z)) < pyr_half * (1.0 - l.y / pyr_h) - 1.0) {
					seen = 0.0;
					break;
				}
			}
			w *= seen;
			dbg.b = seen;
			painted = untonemap(textureLod(plate, uv, 0.0).rgb, exposure, white);
		}
	}
	ALBEDO = base_color * (1.0 - w);
	EMISSION = painted * w;
	ROUGHNESS = 1.0;
	SPECULAR = 0.5 * (1.0 - w);
	if (debug == 2) {
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		EMISSION = painted * w * 0.25;
	}
	if (debug == 1) {
		ALBEDO = vec3(0.0);
		EMISSION = dbg * 0.5;
		SPECULAR = 0.0;
	}
}
