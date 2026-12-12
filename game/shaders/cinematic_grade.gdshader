shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float saturation : hint_range(0.8, 1.25) = 1.07;
uniform float contrast : hint_range(0.9, 1.15) = 1.035;
uniform float vignette_strength : hint_range(0.0, 0.35) = 0.13;
uniform float grain_strength : hint_range(0.0, 0.04) = 0.006;
uniform float chromatic_shift : hint_range(0.0, 0.002) = 0.00025;

float grain_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 centered_uv = SCREEN_UV - vec2(0.5);
	vec2 aberration = centered_uv * chromatic_shift;
	vec3 source;
	source.r = texture(screen_texture, SCREEN_UV + aberration).r;
	source.g = texture(screen_texture, SCREEN_UV).g;
	source.b = texture(screen_texture, SCREEN_UV - aberration).b;

	float luminance = dot(source, vec3(0.2126, 0.7152, 0.0722));
	vec3 color = mix(vec3(luminance), source, saturation);
	color = (color - vec3(0.5)) * contrast + vec3(0.5);
	color += vec3(0.004, 0.007, 0.012) * (1.0 - luminance);
	color += vec3(0.010, 0.004, 0.001) * smoothstep(0.38, 0.92, luminance);

	float vignette = 1.0 - smoothstep(0.22, 0.88, length(centered_uv * vec2(1.0, 1.12)));
	color *= 1.0 - (1.0 - vignette) * vignette_strength;

	float grain = grain_hash(FRAGCOORD.xy) - 0.5;
	color += grain * grain_strength;
	COLOR = vec4(max(color, vec3(0.0)), 1.0);
}
