shader_type spatial;
// Анимация кавмена без костей: вершины меша делятся на зоны по положению
// (ноги, руки, голова) и поворачиваются вокруг «суставов» кодом шейдера.
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float walk_phase = 0.0;
uniform float walk_amount = 0.0;
uniform float attack = 0.0;
uniform float head_yaw = 0.0;
uniform float head_pitch = 0.0;
uniform float flash = 0.0;
// Перекраска рас: R канала маски — кожа, G — одежда, 0 — не трогать (глаза, краска, аксессуары).
uniform sampler2D tint_mask : filter_linear_mipmap, repeat_disable;
uniform float use_tint = 0.0;
uniform vec3 skin_tint = vec3(1.0, 1.0, 1.0);
uniform vec3 clothes_tint = vec3(1.0, 1.0, 1.0);

vec3 cav_rot_x(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x, p.y * c - p.z * s, p.y * s + p.z * c);
}

vec3 cav_rot_y(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
}

void vertex() {
	vec3 o = VERTEX;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	float w = walk_amount;
	float sw = sin(walk_phase);

	// Ноги: шаг вокруг бедра (высота 0.64). Левая и правая в противофазе.
	float leg_w = clamp((0.66 - o.y) / 0.14, 0.0, 1.0);
	float side = clamp(o.x / 0.08, -1.0, 1.0);
	float leg_ang = sw * 0.55 * w * side * leg_w;
	if (abs(leg_ang) > 0.0001) {
		vec3 piv = vec3(0.0, 0.64, 0.0);
		v = cav_rot_x(v - piv, leg_ang) + piv;
		n = cav_rot_x(n, leg_ang);
	}

	// Руки: качаются вокруг плеч (высота 1.0, x = ±0.27).
	float arm_w = smoothstep(0.22, 0.30, abs(o.x)) * (1.0 - smoothstep(0.98, 1.10, o.y));
	float arm_side = step(0.0, o.x) * 2.0 - 1.0;
	float arm_ang = -sw * 0.45 * w * arm_side;
	// Замах дубиной (рука с дубиной — при x < 0).
	float hit = sin(attack * 3.14159265);
	float atk_w = clamp(-o.x / 0.05, 0.0, 1.0);
	arm_ang += -hit * 1.9 * atk_w;
	arm_ang *= arm_w;
	if (abs(arm_ang) > 0.0001) {
		vec3 sp = vec3(o.x < 0.0 ? -0.27 : 0.27, 1.0, 0.0);
		v = cav_rot_x(v - sp, arm_ang) + sp;
		n = cav_rot_x(n, arm_ang);
	}

	// Голова (волосы, борода, глаза — всё выше шеи): поворот вокруг шеи.
	float head_w = smoothstep(1.03, 1.15, o.y);
	if (head_w > 0.001) {
		vec3 hp = vec3(0.0, 1.08, 0.03);
		vec3 p = v - hp;
		p = cav_rot_y(p, head_yaw * head_w);
		p = cav_rot_x(p, head_pitch * head_w);
		v = p + hp;
		n = cav_rot_y(n, head_yaw * head_w);
	}

	// Лёгкое покачивание тела при ходьбе.
	v.y += sin(walk_phase * 2.0) * 0.025 * w;

	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	vec3 tex = texture(albedo_tex, UV).rgb;
	if (use_tint > 0.5) {
		vec4 m = texture(tint_mask, UV);
		tex = mix(tex, tex * skin_tint, m.r);
		tex = mix(tex, tex * clothes_tint, m.g);
	}
	ALBEDO = mix(tex, vec3(1.0, 0.3, 0.25), flash);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
