shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;

uniform vec3 shallow_color : source_color = vec3(0.16, 0.44, 0.62);
uniform vec3 deep_color : source_color = vec3(0.03, 0.12, 0.26);
uniform vec3 foam_color : source_color = vec3(0.86, 0.92, 0.96);
uniform float wave_scale = 0.045;
uniform float wave_speed = 0.7;
uniform float wave_height = 0.35;
uniform float alpha_shallow = 0.45;
uniform float alpha_deep = 0.88;
uniform float foam_depth = 0.5;
uniform float water_roughness = 1.0;
uniform float water_specular = 0.0;
uniform float reflection_strength = 0.0;

varying vec3 world_pos;

float wave(vec2 p, float t) {
	float h = sin(p.x * 1.7 + t * 1.3) * 0.5;
	h += sin(p.y * 2.3 - t * 1.1) * 0.35;
	h += sin((p.x + p.y) * 3.1 + t * 1.9) * 0.15;
	return h * wave_height;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz * wave_scale;
	float t = TIME * wave_speed;
	float e = 0.35;
	float h0 = wave(p, t);
	float hx = wave(p + vec2(e, 0.0), t);
	float hz = wave(p + vec2(0.0, e), t);
	vec3 wn = normalize(vec3((h0 - hx) / e * 1.2, 1.0, (h0 - hz) / e * 1.2));
	vec3 wn_view = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	vec3 up_view = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	float dist_fade = 1.0 - smoothstep(40.0, 220.0, -VERTEX.z);
	NORMAL = normalize(mix(up_view, wn_view, dist_fade));

	float raw_depth = texture(depth_texture, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_depth, 1.0);
	vec4 vpos = INV_PROJECTION_MATRIX * ndc;
	vpos.xyz /= vpos.w;
	float line_depth = max(-vpos.z + VERTEX.z, 0.0);
	float d = clamp(line_depth, 0.0, 24.0);

	float mix_k = smoothstep(0.0, 6.0, d);
	ALBEDO = mix(shallow_color, deep_color, mix_k);
	ALPHA = mix(alpha_shallow, alpha_deep, mix_k);
	float foam = 1.0 - smoothstep(0.0, foam_depth, d);
	ALBEDO = mix(ALBEDO, foam_color, foam);
	ALPHA = clamp(ALPHA + foam * 0.25, 0.0, 1.0);
	float gloss = clamp(reflection_strength, 0.0, 1.0) * 0.35;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0) * gloss * dist_fade;
	float spec_mul = clamp(water_specular, 0.0, 1.0);
	float rough_base = clamp(water_roughness, 0.0, 1.0);
	SPECULAR = fres * spec_mul;
	ROUGHNESS = mix(rough_base, min(rough_base, 0.35), fres);
	METALLIC = 0.0;
}
