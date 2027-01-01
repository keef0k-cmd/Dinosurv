shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx;

uniform sampler2D grass_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_ao : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_ao : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_ao : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_ao : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_ao : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float uv_scale = 102.0;
uniform float normal_strength = 0.8;
uniform vec3 forest_tint : source_color = vec3(0.72, 0.86, 0.66);
uniform float wet_tint = 0.62;
uniform float sea_level = 0.0;
uniform float pbr_strength = 0.85;
uniform float ao_strength = 0.75;
uniform float wetness = 0.0;
uniform float damp_tint = 0.82;
uniform float uv_macro_scale = 0.13;
uniform float macro_mix = 0.35;
uniform float macro_noise_amp = 0.04;
uniform float macro_noise_tile = 23.0;
uniform float normal_macro_mix = 0.5;

varying vec3 world_pos;

float macro_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float macro_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = macro_hash(i);
	float b = macro_hash(i + vec2(1.0, 0.0));
	float c = macro_hash(i + vec2(0.0, 1.0));
	float d = macro_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = UV * uv_scale;
	float w_grass = COLOR.r;
	float w_forest = COLOR.g;
	float w_dirt = COLOR.b;
	float w_sand = COLOR.a;
	float w_stone = UV2.x;
	float w_snow = UV2.y;
	float total = max(w_grass + w_forest + w_dirt + w_sand + w_stone + w_snow, 0.0001);
	float macro_w = clamp((w_grass + w_forest + w_dirt) / total, 0.0, 1.0);
	float wet = 1.0 - smoothstep(-0.35, 0.35, world_pos.y - sea_level);
	vec3 grass_tex = texture(grass_albedo, uv).rgb;
	vec3 albedo = grass_tex * w_grass;
	albedo += grass_tex * forest_tint * w_forest;
	albedo += texture(dirt_albedo, uv).rgb * w_dirt;
	albedo += texture(sand_albedo, uv).rgb * mix(1.0, wet_tint, wet) * w_sand;
	albedo += texture(stone_albedo, uv).rgb * w_stone;
	albedo += texture(snow_albedo, uv).rgb * w_snow;
	albedo *= mix(1.0, damp_tint, wetness);
	albedo /= total;
	vec2 uv_macro = uv * uv_macro_scale;
	float macro_src = dot(texture(grass_albedo, uv_macro).rgb, vec3(0.299, 0.587, 0.114));
	float macro_base = dot(grass_tex, vec3(0.299, 0.587, 0.114));
	albedo *= mix(1.0, clamp(macro_src / max(macro_base, 0.05), 0.7, 1.35), macro_mix * macro_w);
	float macro_hash_v = macro_noise(world_pos.xz / macro_noise_tile) * 0.65;
	macro_hash_v += macro_noise(world_pos.xz / (macro_noise_tile * 0.37) + vec2(19.7, 7.3)) * 0.35;
	albedo *= 1.0 + (macro_hash_v - 0.5) * 2.0 * macro_noise_amp * macro_w;
	ALBEDO = albedo;
	float rough_avg = (texture(grass_rough, uv).r * (w_grass + w_forest) + texture(dirt_rough, uv).r * w_dirt + texture(sand_rough, uv).r * w_sand + texture(stone_rough, uv).r * w_stone + texture(snow_rough, uv).r * w_snow) / total;
	float ao_avg = (texture(grass_ao, uv).r * (w_grass + w_forest) + texture(dirt_ao, uv).r * w_dirt + texture(sand_ao, uv).r * w_sand + texture(stone_ao, uv).r * w_stone + texture(snow_ao, uv).r * w_snow) / total;
	ALBEDO *= mix(1.0, ao_avg, ao_strength);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 nt = (texture(grass_normal, uv).rgb * 2.0 - 1.0) * (w_grass + w_forest);
	nt += (texture(dirt_normal, uv).rgb * 2.0 - 1.0) * w_dirt;
	nt += (texture(sand_normal, uv).rgb * 2.0 - 1.0) * w_sand;
	nt += (texture(stone_normal, uv).rgb * 2.0 - 1.0) * w_stone;
	nt += (texture(snow_normal, uv).rgb * 2.0 - 1.0) * w_snow;
	nt /= total;
	vec3 nt_macro = (texture(grass_normal, uv_macro).rgb * 2.0 - 1.0);
	nt = mix(nt, (nt + nt_macro) * 0.7071, normal_macro_mix * macro_w);
	vec3 wn2 = normalize(wn + vec3(nt.x, 0.0, nt.y) * normal_strength);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn2, 0.0)).xyz);
	ROUGHNESS = mix(1.0, clamp(mix(rough_avg, rough_avg * 0.55, wetness), 0.15, 1.0), pbr_strength);
	SPECULAR = mix(0.0, mix(0.18, 0.65, wetness), pbr_strength);
	METALLIC = 0.0;
}
