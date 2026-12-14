shader_type canvas_item;

uniform float elapsed = 0.0;
uniform int plate = 0;
uniform float motion_strength = 1.0;
uniform vec3 ambient_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float ambient_strength = 0.0;
uniform float lantern_strength = 1.0;

void fragment() {
	vec2 uv = UV;
	float water_mask = 0.0;
	float soft_mask = 0.0;
	float glow = 0.0;
	vec3 tint = vec3(0.37, 0.86, 0.82);
	if (plate == 1) {
		water_mask = smoothstep(0.47, 0.60, uv.y) * smoothstep(0.18, 0.34, uv.x);
		water_mask *= 1.0 - smoothstep(0.84, 0.94, uv.x);
		// The distant factory plume has its own slow plane of motion.
		soft_mask = smoothstep(0.68, 0.80, uv.x) * (1.0 - smoothstep(0.20, 0.31, uv.y));
		glow = exp(-distance(uv, vec2(0.17, 0.34)) * 62.0) * 0.12;
	} else if (plate == 2) {
		water_mask = smoothstep(0.30, 0.59, uv.y);
		soft_mask = smoothstep(0.76, 0.92, uv.x) * smoothstep(0.60, 0.81, uv.y);
		soft_mask += (1.0 - smoothstep(0.09, 0.19, uv.x)) * smoothstep(0.66, 0.85, uv.y);
		tint = vec3(0.35, 0.89, 0.91);
	} else if (plate == 3) {
		water_mask = smoothstep(0.43, 0.58, uv.x) * smoothstep(0.25, 0.34, uv.y);
		water_mask *= 1.0 - smoothstep(0.62, 0.75, uv.y);
		soft_mask = (1.0 - smoothstep(0.32, 0.43, uv.x)) * (1.0 - smoothstep(0.24, 0.38, uv.y));
		soft_mask += smoothstep(0.70, 0.87, uv.x) * smoothstep(0.53, 0.72, uv.y);
		glow = exp(-distance(uv, vec2(0.21, 0.10)) * 51.0) * 0.12;
		glow += exp(-distance(uv, vec2(0.47, 0.29)) * 56.0) * 0.10;
	} else if (plate == 4) {
		// Kedai: still timber, slow rain beyond the window and warm lantern breathing.
		water_mask = smoothstep(0.67, 0.82, uv.x) * smoothstep(0.18, 0.32, uv.y);
		water_mask *= 1.0 - smoothstep(0.70, 0.85, uv.y);
		glow = exp(-distance(uv, vec2(0.22, 0.23)) * 47.0) * 0.14;
		glow += exp(-distance(uv, vec2(0.74, 0.22)) * 47.0) * 0.10;
	} else if (plate == 5) {
		// Garden: foliage sways in its own plane while the raft water keeps its edge.
		soft_mask = (1.0 - smoothstep(0.31, 0.45, uv.y)) * smoothstep(0.06, 0.17, uv.x);
		water_mask = smoothstep(0.72, 0.87, uv.x) * smoothstep(0.53, 0.67, uv.y);
		tint = vec3(0.49, 0.83, 0.69);
	} else if (plate == 6) {
		// Balai: the map table remains readable; only the open-water edge and lamps move.
		water_mask = smoothstep(0.76, 0.90, uv.y);
		glow = exp(-distance(uv, vec2(0.22, 0.20)) * 45.0) * 0.10;
		glow += exp(-distance(uv, vec2(0.78, 0.20)) * 45.0) * 0.10;
	} else if (plate == 7) {
		// Jalatunda: discharge is attached to the wall at x=.72, y=.45.
		water_mask = smoothstep(0.30, 0.62, uv.y);
		soft_mask = exp(-distance(uv, vec2(0.72, 0.45)) * 12.0) * 0.8;
		tint = vec3(0.55, 0.65, 0.88);
		glow = exp(-distance(uv, vec2(0.72, 0.45)) * 40.0) * 0.08;
	} else if (plate == 8) {
		// The UV-lit projection is centered above the map table.
		soft_mask = exp(-distance(uv, vec2(0.50, 0.38)) * 9.0) * 0.65;
		tint = vec3(0.48, 0.91, 0.96);
		glow = exp(-distance(uv, vec2(0.50, 0.38)) * 38.0) * 0.10;
	} else if (plate == 9) {
		// The boat stays still while surface ripples move in the open water.
		water_mask = smoothstep(0.50, 0.67, uv.x) * smoothstep(0.48, 0.67, uv.y);
		soft_mask = smoothstep(0.67, 0.86, uv.x) * (1.0 - smoothstep(0.24, 0.38, uv.y));
		tint = vec3(0.43, 0.88, 0.85);
	} else if (plate == 10) {
		// Broad caustics and near coral sway on separate slow planes.
		water_mask = smoothstep(0.05, 0.34, uv.y);
		soft_mask = smoothstep(0.53, 0.78, uv.y) * smoothstep(0.64, 0.85, uv.x);
		tint = vec3(0.45, 0.88, 0.86);
	} else if (plate == 11) {
		// Griya dock: keep the planks fixed while the open water and leaves move.
		water_mask = smoothstep(0.61, 0.76, uv.x) * smoothstep(0.36, 0.53, uv.y);
		soft_mask = (1.0 - smoothstep(0.09, 0.20, uv.y)) * (1.0 - smoothstep(0.23, 0.37, uv.x));
		tint = vec3(0.43, 0.87, 0.82);
		glow = exp(-distance(uv, vec2(0.18, 0.25)) * 48.0) * 0.07;
	} else if (plate == 12) {
		// Moonlit Griya: the veranda remains solid beside the tidal reflection.
		water_mask = smoothstep(0.54, 0.70, uv.x) * smoothstep(0.36, 0.50, uv.y);
		water_mask *= 1.0 - smoothstep(0.76, 0.93, uv.y);
		glow = exp(-distance(uv, vec2(0.14, 0.25)) * 43.0) * 0.10;
		tint = vec3(0.49, 0.83, 0.93);
	}
	float wave = (sin(uv.y * 124.0 + elapsed * 1.9) * 0.65 + cos(uv.x * 78.0 - uv.y * 52.0 - elapsed * 1.35) * 0.35) * 0.0018 * water_mask;
	float wave_y = sin(uv.x * 94.0 + elapsed * 1.45) * 0.0009 * water_mask;
	float sway = sin(uv.y * 21.0 + elapsed * 0.85 + uv.x * 9.0) * 0.0018 * soft_mask;
	vec2 shifted = clamp(uv + vec2((wave + sway) * motion_strength, wave_y * motion_strength), vec2(0.0), vec2(1.0));
	vec3 shifted_color = texture(TEXTURE, shifted).rgb;
	float bands_a = sin(uv.y * 165.0 + uv.x * 26.0 - elapsed * 2.1);
	float bands_b = sin(uv.y * 112.0 - uv.x * 42.0 + elapsed * 1.4);
	float caustic = smoothstep(0.68, 0.94, bands_a * 0.65 + bands_b * 0.35) * 0.115 * water_mask * motion_strength;
	float lantern = glow * (0.74 + 0.26 * sin(elapsed * 2.3)) * motion_strength;
	vec3 color = mix(shifted_color, mix(tint, ambient_tint, ambient_strength), caustic);
	color += vec3(1.0, 0.65, 0.24) * lantern * lantern_strength;
	COLOR = vec4(color, clamp(max(water_mask, soft_mask) * 0.74 + glow, 0.0, 0.82) * motion_strength);
}
