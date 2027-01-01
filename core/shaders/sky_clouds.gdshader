shader_type sky;

uniform vec3 sky_top_color : source_color = vec3(0.36078432, 0.5921569, 0.8392157);
uniform vec3 sky_horizon_color : source_color = vec3(0.84705883, 0.9254902, 1.0);
uniform vec3 ground_bottom_color : source_color = vec3(0.43137255, 0.54509807, 0.30588236);
uniform vec3 ground_horizon_color : source_color = vec3(0.6627451, 0.77254903, 0.6039216);
uniform vec3 cloud_color : source_color = vec3(0.96, 0.97, 1.0);
uniform vec3 cloud_shade_color : source_color = vec3(0.66, 0.72, 0.82);
uniform float cloud_coverage = 0.48;
uniform float cloud_scale = 1.6;
uniform float cloud_speed = 0.006;
uniform float cloud_softness = 0.18;
uniform float cloud_opacity = 0.85;
uniform float sun_tint = 0.35;

float cloud_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float cloud_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = cloud_hash(i);
	float b = cloud_hash(i + vec2(1.0, 0.0));
	float c = cloud_hash(i + vec2(0.0, 1.0));
	float d = cloud_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float cloud_fbm(vec2 p) {
	float v = 0.0;
	v += cloud_noise(p) * 0.55;
	p = p * 2.03 + vec2(11.3, 7.1);
	v += cloud_noise(p) * 0.28;
	p = p * 2.01 + vec2(3.7, 19.3);
	v += cloud_noise(p) * 0.17;
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float y = dir.y;
	vec3 col;
	if (y >= 0.0) {
		col = mix(sky_horizon_color, sky_top_color, pow(max(clamp(y, 0.0, 1.0), 0.0001), 0.45));
	} else {
		col = mix(ground_horizon_color, ground_bottom_color, pow(max(clamp(-y, 0.0, 1.0), 0.0001), 0.35));
	}
	if (y > 0.001) {
		float horiz = clamp(1.0 - y * 2.2, 0.0, 1.0);
		vec2 sp = dir.xz / max(y, 0.08) * cloud_scale;
		vec2 drift = vec2(TIME * cloud_speed, TIME * cloud_speed * 0.35);
		float n = cloud_fbm(sp + drift);
		float mask = smoothstep(1.0 - cloud_coverage - cloud_softness, 1.0 - cloud_coverage + cloud_softness, n);
		mask *= mix(0.72, 1.0, horiz);
		float shade = smoothstep(1.0 - cloud_coverage, 1.0 - cloud_coverage + 0.35, n);
		vec3 ccol = mix(cloud_color, cloud_shade_color, shade * 0.35);
		if (LIGHT0_ENABLED) {
			float sd = clamp(dot(dir, LIGHT0_DIRECTION), 0.0, 1.0);
			ccol = mix(ccol, cloud_color * (1.0 + sun_tint), pow(max(sd, 0.0001), 4.0) * 0.5);
			col += LIGHT0_COLOR * pow(max(sd, 0.0001), 220.0) * 0.7;
		}
		col = mix(col, ccol, mask * cloud_opacity);
	}
	COLOR = col;
}
