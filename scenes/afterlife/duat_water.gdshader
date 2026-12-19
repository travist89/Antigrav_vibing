shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Mystical glowing Duat underworld Nile river shader.
// Scrolls toward +Z at scroll_speed (4.8 m/s) synchronized with AfterlifeGhosts
// and ScrollingRiverWorld so the stationary-XZ AfterlifeBoat feels like it
// sails rapidly toward -Z toward the Underworld Gate.

uniform float scroll_speed : hint_range(0.0, 16.0) = 4.8;
uniform float wave_amplitude : hint_range(0.0, 0.25) = 0.065;
uniform float ripple_scale : hint_range(0.05, 2.0) = 0.28;
uniform float glow_intensity : hint_range(0.2, 4.0) = 1.65;
uniform float soul_current_strength : hint_range(0.0, 3.0) = 1.35;

uniform vec3 deep_color : source_color = vec3(0.014, 0.022, 0.068);
uniform vec3 mid_color : source_color = vec3(0.025, 0.26, 0.34);
uniform vec3 crest_color : source_color = vec3(0.10, 0.84, 0.74);
uniform vec3 soul_gold_color : source_color = vec3(1.0, 0.80, 0.25);
uniform vec3 fresnel_color : source_color = vec3(0.24, 0.96, 0.88);

varying vec3 v_world_pos;
varying float v_wave_height;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += amp * value_noise(p);
		p = rot * p * 2.03 + vec2(17.1, 31.7);
		amp *= 0.5;
	}
	return v;
}

float eval_wave(vec2 xz, float t) {
	// Subtract t * scroll_speed from z so wave features travel toward +Z.
	float zf = xz.y - t * scroll_speed;
	float w1 = sin(xz.x * 0.42 + zf * 0.34 + t * 0.9) * 0.48;
	float w2 = cos(xz.x * 0.78 - zf * 0.52 - t * 1.15) * 0.30;
	float w3 = sin((xz.x * 0.55 + zf * 0.85) * 1.25 + t * 1.7) * 0.22;
	return (w1 + w2 + w3) * wave_amplitude;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = eval_wave(wp.xz, TIME);

	// Finite-difference slope for smooth surface normals.
	float eps = 0.35;
	float hx = eval_wave(wp.xz + vec2(eps, 0.0), TIME);
	float hz = eval_wave(wp.xz + vec2(0.0, eps), TIME);
	vec3 local_norm = normalize(vec3(h - hx, eps, h - hz));

	VERTEX.y += h;
	NORMAL = local_norm;

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wave_height = h;
}

void fragment() {
	// Flow coordinate traveling toward +Z at exact scroll_speed.
	float flow_z = v_world_pos.z - TIME * scroll_speed;
	vec2 flow_uv = vec2(v_world_pos.x, flow_z) * ripple_scale;

	// Domain-warped swirling Duat currents.
	vec2 warp = vec2(
		fbm(flow_uv * 0.85 + vec2(0.0, -TIME * 0.22)),
		fbm(flow_uv * 0.85 + vec2(5.2, 1.3 + TIME * 0.18))
	);
	float swirl_a = fbm(flow_uv * 1.45 + warp * 1.65);
	float swirl_b = fbm(flow_uv * 2.85 - warp * 1.25 + vec2(3.7, -TIME * 0.35));

	// Micro-ripple normal perturbation in world space.
	float n_eps = 0.12;
	float n_c = swirl_a * 0.65 + swirl_b * 0.35;
	float n_x = fbm(flow_uv * 1.45 + warp * 1.65 + vec2(n_eps, 0.0)) * 0.65
			  + fbm(flow_uv * 2.85 - warp * 1.25 + vec2(3.7 + n_eps, -TIME * 0.35)) * 0.35;
	float n_z = fbm(flow_uv * 1.45 + warp * 1.65 + vec2(0.0, n_eps)) * 0.65
			  + fbm(flow_uv * 2.85 - warp * 1.25 + vec2(3.7, -TIME * 0.35 + n_eps)) * 0.35;

	vec3 base_world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 ripple_world_n = normalize(base_world_n + vec3((n_c - n_x) * 2.1, 0.0, (n_c - n_z) * 2.1));
	NORMAL = normalize((VIEW_MATRIX * vec4(ripple_world_n, 0.0)).xyz);

	// Deep obsidian-indigo base -> bioluminescent teal & emerald eddies.
	float teal_mask = smoothstep(0.32, 0.72, swirl_a);
	float crest_mask = smoothstep(0.60, 0.88, swirl_b) * smoothstep(-0.02, 0.055, v_wave_height);
	vec3 water_col = mix(deep_color, mid_color, teal_mask);
	water_col = mix(water_col, crest_color, crest_mask * 0.62);

	// Swirling golden soul-currents meandering along the channel.
	float ribbon_wave = sin(v_world_pos.x * 0.22 + warp.x * 4.4 + flow_z * 0.14);
	float soul_ribbon = pow(max(0.0, 1.0 - abs(ribbon_wave) * 3.6), 2.4);
	float soul_filaments = smoothstep(0.62, 0.86, fbm(flow_uv * 2.1 + warp * 2.2));
	float soul_mask = clamp((soul_ribbon * 0.75 + soul_filaments * 0.55) * smoothstep(0.35, 0.75, swirl_a), 0.0, 1.0);

	// Luminous stern wake & bow-wave foam/glow around the stationary-XZ boat.
	float abs_x = abs(v_world_pos.x);
	float bow_dist = length(vec2(v_world_pos.x * 0.85, (v_world_pos.z + 7.2) * 0.55));
	float bow_ring = exp(-abs(bow_dist - 2.6) * 1.45) * step(-11.0, v_world_pos.z) * step(v_world_pos.z, 2.0);
	float stern_wake_x = abs_x - (2.4 + max(0.0, v_world_pos.z - 5.0) * 0.26);
	float stern_wake = exp(-abs(stern_wake_x) * 1.35) * smoothstep(4.5, 9.5, v_world_pos.z) * exp(-max(0.0, v_world_pos.z - 8.0) * 0.045);
	float wake_ripple = 0.55 + 0.45 * sin(flow_z * 1.8 - abs_x * 1.2);
	float boat_wake = clamp((bow_ring * 0.7 + stern_wake * 0.95) * wake_ripple, 0.0, 1.0);

	// Fresnel rim glow.
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 3.2);

	// Subtle distance horizon mist fade near +/- 125m.
	float edge_dist = length(v_world_pos.xz) / 128.0;
	float abyss_fade = clamp(1.0 - smoothstep(0.68, 1.0, edge_dist), 0.15, 1.0);

	vec3 final_albedo = mix(water_col, soul_gold_color * 0.85, soul_mask * 0.48);
	final_albedo = mix(final_albedo, crest_color, boat_wake * 0.55);

	vec3 emission_col = mid_color * teal_mask * 0.55
		+ crest_color * (crest_mask * 0.85 + boat_wake * 0.95)
		+ soul_gold_color * (soul_mask * soul_current_strength)
		+ fresnel_color * (fresnel * 0.78);

	ALBEDO = final_albedo;
	ROUGHNESS = mix(0.22, 0.08, clamp(crest_mask + fresnel * 0.6 + soul_mask * 0.3, 0.0, 1.0));
	METALLIC = 0.14;
	SPECULAR = 0.76;
	if (FRONT_FACING) {
		ALPHA = clamp(mix(0.72, 0.94, fresnel + boat_wake * 0.35), 0.68, 0.96);
		EMISSION = emission_col * glow_intensity * abyss_fade;
	} else {
		// Looking UP from underwater: shimmering translucent Snell's-window caustics.
		ALPHA = clamp(mix(0.54, 0.82, fresnel + crest_mask * 0.3), 0.48, 0.85);
		EMISSION = (emission_col * 0.85 + crest_color * (0.35 + crest_mask * 0.6)) * glow_intensity * abyss_fade;
	}
}
