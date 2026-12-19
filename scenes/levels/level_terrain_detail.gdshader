shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// High-Detail Triplanar PBR Level Terrain Shader for Sisyphus Levels 1–10.
// Preserves ribbon vertex colors while adding crisp procedural macro/micro relief,
// slope-based cliff strata, surface pattern modes, roughness/metallic contrast,
// and optional glowing cracks (magma, neon, Bifrost runes).

uniform int pattern_mode : hint_range(0, 7) = 0;
// 0 = natural earth/grass/rock, 1 = urban asphalt/cobble, 2 = alpine snow/ice,
// 3 = marble/temple flagstones, 4 = volcanic basalt/lava cracks, 5 = metallic escalator treads,
// 6 = organic beanstalk bark, 7 = cosmic starstone/Bifrost runes

uniform float base_roughness : hint_range(0.05, 1.0) = 0.84;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.05;
uniform float detail_scale : hint_range(0.05, 4.0) = 0.55;
uniform float bump_strength : hint_range(0.0, 2.5) = 0.85;
uniform vec3 accent_tint : source_color = vec3(0.85, 0.82, 0.76);
uniform vec3 crack_emission_color : source_color = vec3(0.0, 0.0, 0.0);
uniform float crack_emission_strength : hint_range(0.0, 6.0) = 0.0;

varying vec3 v_world_pos;
varying vec3 v_world_norm;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm3(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 r = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int i = 0; i < 3; i++) {
		v += a * vnoise(p);
		p = r * p * 2.03 + vec2(11.7, 23.1);
		a *= 0.5;
	}
	return v;
}

float eval_height_2d(vec2 p) {
	float macro = fbm3(p * 0.35);
	float micro = vnoise(p * 2.4) * 0.5 + vnoise(p * 5.6) * 0.25;

	if (pattern_mode == 1) {
		// Urban asphalt grit + subtle cobble/curb joint lines
		float grid = smoothstep(0.92, 0.98, abs(sin(p.x * 1.4))) + smoothstep(0.94, 0.99, abs(sin(p.y * 0.7)));
		return micro * 0.55 + macro * 0.35 - grid * 0.18;
	} else if (pattern_mode == 2) {
		// Wind-sculpted alpine snow ripples + sparkling ice crusts
		float ripple = 0.5 + 0.5 * sin(p.y * 1.8 + macro * 4.5);
		return ripple * 0.45 + micro * 0.35 + macro * 0.25;
	} else if (pattern_mode == 3) {
		// Carved marble / Great Wall stone flagstones with mortar seams
		vec2 cell = fract(p * 0.45);
		float seam = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
		float block = smoothstep(0.03, 0.08, seam);
		return block * (0.65 + macro * 0.35) + micro * 0.18;
	} else if (pattern_mode == 4) {
		// Cracked volcanic basalt plates with deep magma fissures
		float ridge = abs(fbm3(p * 0.52) * 2.0 - 1.0);
		float crack = smoothstep(0.04, 0.16, ridge);
		return crack * (0.65 + micro * 0.45);
	} else if (pattern_mode == 5) {
		// Brushed metallic Tokyo escalator treads & grooved step ribs
		float ribs = 0.5 + 0.5 * sin(p.x * 14.0);
		float step_line = smoothstep(0.90, 0.98, abs(sin(p.y * 2.8)));
		return ribs * 0.45 - step_line * 0.35 + micro * 0.15;
	} else if (pattern_mode == 6) {
		// Fibrous organic giant beanstalk bark & vine ridges
		float fiber = fbm3(vec2(p.x * 1.8, p.y * 0.32));
		return fiber * 0.72 + micro * 0.28;
	} else if (pattern_mode == 7) {
		// Cosmic Valhalla carved starstone & glowing Bifrost geometry
		float hex_wave = abs(sin(p.x * 0.8 + p.y * 0.45) * cos(p.x * 0.8 - p.y * 0.45));
		float rune = smoothstep(0.04, 0.14, hex_wave);
		return rune * 0.65 + macro * 0.35 + micro * 0.2;
	}
	// Mode 0: Rich natural earth / grassy meadow / desert regolith
	return macro * 0.60 + micro * 0.45;
}

float sample_triplanar(vec3 wp, vec3 wn) {
	vec3 w = abs(wn);
	w = pow(w, vec3(4.0));
	w /= max(w.x + w.y + w.z, 0.0001);
	vec3 p = wp * detail_scale;
	float hx = eval_height_2d(p.zy);
	float hy = eval_height_2d(p.xz);
	float hz = eval_height_2d(p.xy);
	return hx * w.x + hy * w.y + hz * w.z;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_norm);
	float h_c = sample_triplanar(v_world_pos, wn);

	// Finite-difference world-space bump normal for crisp tactile relief.
	float eps = 0.08;
	float h_x = sample_triplanar(v_world_pos + vec3(eps, 0.0, 0.0), wn);
	float h_y = sample_triplanar(v_world_pos + vec3(0.0, eps, 0.0), wn);
	float h_z = sample_triplanar(v_world_pos + vec3(0.0, 0.0, eps), wn);
	vec3 grad = vec3(h_c - h_x, h_c - h_y, h_c - h_z) / eps;
	vec3 bumped_world_n = normalize(wn + grad * (bump_strength * 0.22));
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_world_n, 0.0)).xyz);

	// Slope-based cliff strata & weathered contrast.
	float cliff_mask = 1.0 - smoothstep(0.45, 0.85, wn.y);
	float strata = 0.5 + 0.5 * sin(v_world_pos.y * 1.45 + fbm3(v_world_pos.xz * 0.12) * 3.2);
	float relief_shade = mix(0.76, 1.18, clamp(h_c, 0.0, 1.0));

	vec3 base_col = COLOR.rgb * relief_shade;
	base_col = mix(base_col, base_col * accent_tint * (0.78 + strata * 0.34), cliff_mask * 0.55);

	// Optional glowing cracks / veins (Volcano lava, Tokyo neon strips, Cosmic Bifrost).
	vec3 emissive = vec3(0.0);
	if (crack_emission_strength > 0.001) {
		float crack_mask = 0.0;
		if (pattern_mode == 4) {
			float r = abs(fbm3(v_world_pos.xz * detail_scale * 0.52) * 2.0 - 1.0);
			crack_mask = 1.0 - smoothstep(0.02, 0.11, r);
			crack_mask *= 0.78 + 0.22 * sin(TIME * 2.6 + v_world_pos.z * 0.25);
		} else if (pattern_mode == 5) {
			float edge_strip = smoothstep(0.92, 0.98, abs(sin(v_world_pos.z * 0.85 - TIME * 2.2)));
			crack_mask = edge_strip * (1.0 - cliff_mask);
		} else if (pattern_mode == 7) {
			float rw = abs(sin(v_world_pos.x * detail_scale * 0.8 + v_world_pos.z * detail_scale * 0.45));
			crack_mask = (1.0 - smoothstep(0.01, 0.08, rw)) * (0.7 + 0.3 * sin(TIME * 2.0 + v_world_pos.z * 0.15));
		} else {
			crack_mask = (1.0 - smoothstep(0.0, 0.22, h_c)) * 0.45;
		}
		emissive = crack_emission_color * crack_mask * crack_emission_strength;
	}

	ALBEDO = base_col;
	ROUGHNESS = clamp(base_roughness + (0.5 - h_c) * 0.22 + cliff_mask * 0.08, 0.08, 0.98);
	METALLIC = clamp(base_metallic + (pattern_mode == 5 ? (h_c * 0.25) : 0.0), 0.0, 0.95);
	EMISSION = emissive;
}
