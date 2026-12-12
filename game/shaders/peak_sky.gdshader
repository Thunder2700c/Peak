shader_type sky;
render_mode use_half_res_pass;

uniform vec3 zenith_color : source_color = vec3(0.16, 0.36, 0.62);
uniform vec3 horizon_color : source_color = vec3(0.78, 0.83, 0.86);
uniform vec3 lower_horizon_color : source_color = vec3(0.44, 0.54, 0.59);
uniform vec3 cloud_color : source_color = vec3(0.94, 0.96, 0.98);
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.42;
uniform float cloud_opacity : hint_range(0.0, 1.0) = 0.42;
uniform float sun_glow : hint_range(0.0, 2.0) = 0.55;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += noise2d(p) * amplitude;
		p = p * 2.03 + vec2(17.1, 9.2);
		amplitude *= 0.5;
	}
	return value;
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	float height = direction.y;

	if (AT_HALF_RES_PASS) {
		vec2 cloud_uv = vec2(atan(direction.x, direction.z) * 0.15915494 + 0.5, height * 1.9 + 0.22);
		float cloud_noise = fbm(cloud_uv * vec2(5.5, 3.0));
		float cloud_mask = smoothstep(0.68 - cloud_coverage * 0.32, 0.86 - cloud_coverage * 0.22, cloud_noise);
		cloud_mask *= smoothstep(0.02, 0.18, height);
		COLOR = cloud_color;
		ALPHA = cloud_mask * cloud_opacity;
	} else {
		float sky_blend = smoothstep(-0.08, 0.72, height);
		vec3 color = mix(lower_horizon_color, horizon_color, smoothstep(-0.18, 0.08, height));
		color = mix(color, zenith_color, sky_blend);

		float sun_amount = max(dot(direction, normalize(LIGHT0_DIRECTION)), 0.0);
		float broad_glow = pow(sun_amount, 12.0) * sun_glow;
		float sun_disc = smoothstep(0.99935, 0.99982, sun_amount);
		color += vec3(1.0, 0.73, 0.48) * (broad_glow + sun_disc * 1.6);

		float horizon_haze = exp(-abs(height) * 9.0);
		color = mix(color, horizon_color, horizon_haze * 0.12);
		color = mix(color, HALF_RES_COLOR.rgb, HALF_RES_COLOR.a);
		COLOR = color;
	}
}
