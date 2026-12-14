shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float depth_m : hint_range(0.0, 300.0) = 0.0;
uniform float refraction_strength : hint_range(0.0, 0.005) = 0.0015;
uniform float daylight : hint_range(0.0, 1.0) = 0.9;

void fragment() {
	vec2 wave = vec2(
		sin(SCREEN_UV.y * 34.0 + TIME * 0.82) + sin(SCREEN_UV.y * 19.0 - TIME * 0.41) * 0.4,
		sin(SCREEN_UV.x * 24.0 - TIME * 0.58) * 0.45
	);
	vec2 sample_uv = clamp(SCREEN_UV + wave * refraction_strength, SCREEN_PIXEL_SIZE, vec2(1.0) - SCREEN_PIXEL_SIZE);
	vec4 water = texture(screen_texture, sample_uv);
	vec2 pattern = SCREEN_UV * vec2(34.0, 24.0);
	float web_a = abs(sin(pattern.x + sin(pattern.y + TIME * 0.27)) + sin(pattern.y - TIME * 0.33));
	float web_b = abs(sin(pattern.x * 0.72 - TIME * 0.19) + cos(pattern.y * 0.85 + sin(pattern.x * 0.45 + TIME * 0.21)));
	float caustic = pow(1.0 - smoothstep(0.0, 0.16, min(web_a, web_b * 1.1)), 2.0);
	float shallow_light = (1.0 - smoothstep(18.0, 118.0, depth_m)) * daylight;
	water.rgb += vec3(0.52, 0.94, 0.82) * caustic * shallow_light * 0.032;
	COLOR = vec4(water.rgb, 1.0);
}
