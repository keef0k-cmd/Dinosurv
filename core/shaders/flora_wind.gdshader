shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 albedo_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float alpha_scissor = 0.0;
uniform float use_vcolor = 0.0;
uniform mat4 mesh_to_model;
uniform mat4 model_to_mesh;
uniform float y_base = 0.0;
uniform float amp = 0.015;
uniform float freq = 1.1;
uniform float height = 5.0;
uniform float bend_y = 0.75;
uniform float weight_start = 0.2;
uniform float fade_start = 58.0;
uniform float fade_end = 80.0;
uniform float aa_dist = 25.0;
uniform float fade_collapse = 0.0;

varying float v_fade;
varying float v_dist;

void vertex() {
	vec3 mp = (mesh_to_model * vec4(VERTEX, 1.0)).xyz;
	float t = clamp((mp.y - y_base) / max(height, 0.00001), 0.0, 1.0);
	float u = clamp((t - weight_start) / max(1.0 - weight_start, 0.00001), 0.0, 1.0);
	float w = smoothstep(0.0, 1.0, u);
	w = w * w;
	vec2 wp = MODEL_MATRIX[3].xz;
	float ph = wp.x * 0.37 + wp.y * 0.53;
	float s1 = sin(TIME * freq + ph);
	float s2 = sin(TIME * freq * 0.83 + ph * 1.7);
	float h = height * amp * w;
	vec3 disp = vec3(s1 * h, -abs(s1) * h * bend_y * 0.25, s2 * h * 0.7);
	vec3 mpos = mp + disp;
	float d = distance((MODEL_MATRIX * vec4(mpos, 1.0)).xyz, INV_VIEW_MATRIX[3].xyz);
	v_dist = d;
	v_fade = clamp((d - fade_start) / max(fade_end - fade_start, 0.00001), 0.0, 1.0);
	vec3 center = (mesh_to_model * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	mpos = mix(mpos, center, smoothstep(0.0, 1.0, v_fade) * fade_collapse);
	VERTEX = (model_to_mesh * vec4(mpos, 1.0)).xyz;
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	float va = use_vcolor > 0.5 ? COLOR.a : 1.0;
	float a = tex.a * albedo_col.a * va;
	float w = fwidth(a) * 0.5;
	float th = alpha_scissor * (1.0 - v_fade);
	if (th > 0.0) {
		if (v_dist < aa_dist) {
			th = max(th - w, 0.0);
		}
		if (a < th) {
			discard;
		}
	}
	vec3 c = tex.rgb * albedo_col.rgb;
	if (use_vcolor > 0.5) {
		c *= COLOR.rgb;
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
