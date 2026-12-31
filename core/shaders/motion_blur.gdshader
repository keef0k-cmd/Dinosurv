shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 blur_vec = vec2(0.0);

void fragment() {
	vec2 step_uv = blur_vec * clamp(strength, 0.0, 1.0);
	vec3 acc = vec3(0.0);
	float total = 0.0;
	for (int i = 0; i < 10; i++) {
		float t = (float(i) / 9.0) * 2.0 - 1.0;
		float w = 1.0 - abs(t) * 0.8;
		vec2 uv = clamp(SCREEN_UV + step_uv * t, vec2(0.001), vec2(0.999));
		acc += texture(screen_tex, uv).rgb * w;
		total += w;
	}
	vec3 col = acc / max(total, 0.0001);
	COLOR = vec4(col, 1.0);
}
