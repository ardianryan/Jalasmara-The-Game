shader_type spatial;
render_mode diffuse_lambert, cull_disabled;
uniform sampler2D shoreline : filter_linear, repeat_disable;
uniform vec2 map_extent = vec2(2400.0, 1600.0);
uniform float clock = 0.0;
uniform float rain = 0.0;
uniform float wind = 0.2;
uniform float motion = 1.0;
uniform bool river = false;
varying vec2 water_uv;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 blend = fract(p);
	blend = blend * blend * (3.0 - 2.0 * blend);
	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), blend.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), blend.x),
		blend.y
	);
}

void vertex() {
	water_uv = UV;
	vec2 p = UV * map_extent;
	float t = clock * motion;
	float w_scale = 0.65 + wind * 0.35;
	float p1 = p.x * 0.028 + p.y * 0.016 + t * 1.40;
	float p2 = p.y * 0.041 - p.x * 0.014 - t * 1.05;
	float p3 = p.x * 0.055 + p.y * 0.052 + t * 1.85;
	float a = sin(p1) * 1.55;
	float b = sin(p2) * 1.05;
	float c = sin(p3) * 0.45;
	VERTEX.z += (a + b + c) * motion * w_scale;
	float dx = (cos(p1) * 0.043 + cos(p3) * 0.025 - cos(p2) * 0.015) * w_scale;
	float dy = (cos(p2) * 0.043 + cos(p1) * 0.025 + cos(p3) * 0.023) * w_scale;
	NORMAL = normalize(vec3(-dx * motion, -dy * motion, 1.0));
}

void fragment() {
	vec2 q = floor(water_uv * map_extent / 2.0) * 2.0;
	vec2 clamped_uv = clamp(water_uv, vec2(0.002), vec2(0.998));
	vec4 edge = texture(shoreline, clamped_uv);
	vec2 outside_px = max(vec2(0.0), max(-water_uv, water_uv - vec2(1.0))) * map_extent;
	float outside_dist = length(outside_px) / 110.0;
	float shore_dist = clamp(edge.g + outside_dist, 0.0, 1.0);
	float land_mask = outside_dist > 0.01 ? 0.0 : edge.r;
	vec2 outward = normalize(edge.ba * 2.0 - 1.0 + vec2(0.0001, 0.0001));
	float phase = clock * motion;

	// Local flow direction: river follows channel & bends around banks/piles; coast combines primary + cross swell
	vec2 river_tangent = vec2(-outward.y, outward.x);
	if (river_tangent.y < 0.0) {
		river_tangent = -river_tangent;
	}
	vec2 river_flow = normalize(mix(vec2(0.08, 0.996), river_tangent, (1.0 - smoothstep(0.0, 0.75, shore_dist)) * 0.65));
	vec2 coast_flow = normalize(mix(vec2(0.45, -0.89), -outward, (1.0 - smoothstep(0.0, 0.60, shore_dist)) * 0.55));
	vec2 flow = river ? river_flow : coast_flow;

	float flow_speed = river ? (14.5 + wind * 4.5) : (10.5 + wind * 5.0);
	vec2 advected = q - flow * phase * flow_speed;
	vec2 cross_dir = vec2(-flow.y, flow.x);
	vec2 advected_secondary = q - normalize(flow * 0.65 + cross_dir * 0.55) * phase * (flow_speed * 0.68);

	// 2 noise samples total + analytical swells for crisp, lightweight coastal waves
	float broad_n = noise(advected / 68.0);
	float detail_n = noise(q / 28.0 + flow * phase * 0.16);

	float primary_swell = sin(dot(advected, flow) * (river ? 0.058 : 0.068) + broad_n * 3.0) * 0.5 + 0.5;
	float secondary_swell = sin(dot(advected_secondary, cross_dir) * (river ? 0.095 : 0.054) + detail_n * 2.2) * 0.5 + 0.5;
	float cross_wave = sin(dot(advected, vec2(0.28, 0.96)) * (river ? 0.11 : 0.085) - phase * 0.9 + broad_n * 2.1) * 0.5 + 0.5;
	float eddy = river ? sin(shore_dist * 26.0 - phase * 2.4 + detail_n * 3.8) * (1.0 - smoothstep(0.02, 0.42, shore_dist)) * 0.18 : 0.0;
	float combined_wave = clamp(primary_swell * 0.46 + secondary_swell * 0.28 + cross_wave * 0.26 + eddy, 0.0, 1.0);
	float pattern = floor(combined_wave * 7.0) / 6.0;

	// Shallow -> mid -> deep tropical Nusantara palette with subtle seabed caustic dappling
	vec3 deep = river ? vec3(0.068, 0.248, 0.275) : vec3(0.062, 0.250, 0.312);
	vec3 mid_water = river ? vec3(0.116, 0.345, 0.348) : vec3(0.112, 0.365, 0.388);
	vec3 shallow = river ? vec3(0.195, 0.435, 0.382) : vec3(0.228, 0.478, 0.428);
	float shallow_zone = 1.0 - smoothstep(0.02, 0.38, shore_dist);
	float bed_caustic = smoothstep(0.62, 0.95, sin(q.x * 0.09 + detail_n * 4.2 + phase * 0.75) * sin(q.y * 0.09 - detail_n * 3.4 - phase * 0.60));
	vec3 shallow_tinted = shallow * (0.94 + detail_n * 0.12) + vec3(0.055, 0.095, 0.080) * bed_caustic * shallow_zone;
	vec3 water = mix(shallow_tinted, mid_water, smoothstep(0.02, 0.36, shore_dist));
	water = mix(water, deep, smoothstep(0.30, 0.86, shore_dist));
	water *= 0.92 + pattern * 0.16;

	// Asymmetric shore wash & recede cycle (advance -> crest hold -> recede with crisp surf lace)
	float along_shore = dot(q, vec2(-outward.y, outward.x)) * 0.022;
	float raw_cycle = fract(phase * (river ? 0.34 : 0.27) + along_shore + broad_n * 0.24);
	float surge = smoothstep(0.0, 0.38, raw_cycle) * (1.0 - smoothstep(0.46, 0.96, raw_cycle));
	float wash_reach = (river ? 0.045 : 0.035) + (1.0 - surge) * (river ? 0.055 : 0.098 + wind * 0.028);
	float primary_foam = (1.0 - smoothstep(0.008, 0.044, abs(shore_dist - wash_reach))) * (1.0 - smoothstep(0.14, 0.35, shore_dist));

	// Trailing recede foam & broken shoreline lace
	float recede_phase = smoothstep(0.40, 0.92, raw_cycle);
	float recede_band = (1.0 - smoothstep(0.006, 0.038, abs(shore_dist - (wash_reach * 0.56)))) * recede_phase * (1.0 - smoothstep(0.08, 0.23, shore_dist));
	float shore_fleck_mask = step(0.50, hash(floor((q + outward * phase * 6.0) / 6.0)));
	float foam = clamp(primary_foam + recede_band * shore_fleck_mask * 0.80, 0.0, 1.0);
	foam *= smoothstep(0.18, 0.65, detail_n);
	foam *= 1.0 - land_mask * 0.85;

	// Open-water crest highlights & crisp sun glints
	float fleck = hash(floor(advected / vec2(12.0, 26.0)));
	float crest = smoothstep(0.84, 0.98, primary_swell) * smoothstep(0.55, 0.90, secondary_swell);
	float glint = crest * (0.045 + step(0.72, fleck) * 0.075);

	// Rain ripples
	vec2 rain_cell = floor(q / 43.0);
	float seed = hash(rain_cell);
	vec2 center = vec2(0.4 + seed * 0.2, 0.4 + hash(rain_cell + 7.0) * 0.2);
	float ring_age = fract(phase * (0.60 + seed * 0.45) + seed);
	float ring_dist = length(fract(q / 43.0) - center);
	float ring = (1.0 - smoothstep(0.014, 0.035, abs(ring_dist - ring_age * 0.33))) * (1.0 - ring_age) * rain * 0.22;

	vec3 foam_color = river ? vec3(0.52, 0.66, 0.59) : vec3(0.58, 0.72, 0.66);
	ALBEDO = mix(water, foam_color, foam * (river ? 0.42 : 0.52)) + vec3(glint + ring);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(
		0.036 * sin(q.x * 0.045 + phase) + 0.018 * cos(q.y * 0.065 - phase * 1.3),
		0.042 * cos(q.y * 0.040 - phase) + 0.016 * sin(q.x * 0.055 + phase * 1.1),
		1.0,
		0.0
	)).xyz);
	ROUGHNESS = 0.44;
	SPECULAR = 0.36;
}
