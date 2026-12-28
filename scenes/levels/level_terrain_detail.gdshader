shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// High-Fidelity Dual-Scale 3-Layer Height-Blended Triplanar PBR Terrain Shader (Godot 4.6.1).
// Backward-compatible with all legacy ribbon/terrace maps AND tuned for the
// Continuous Entire-Mountain 3D Heightfield Engine:
//   - Tight 1024x1024 Micro-Detail Triplanar layer (razor-sharp tactile grain 1m from camera)
//   - Broad Macro Anti-Tiling Variation layer (zero repeating grid patterns on huge slopes)
//   - Organic noise-modulated & height-blended transitions between Trail, Slope, and Cliff
//   - Punchy tangent-space Normal Map relief + Crevice Ambient Occlusion
//   - Optional glowing cracks (magma, neon, Bifrost runes)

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
uniform vec3 cliff_rock_tint : source_color = vec3(0.46, 0.44, 0.42);
uniform float cliff_triplanar_strength : hint_range(0.0, 1.0) = 0.74;
uniform float macro_variation_strength : hint_range(0.0, 0.5) = 0.24;

// Baked 1024x1024 Seamless PBR Ground Texture Maps (enabled by world_terrain_builder.gd)
uniform bool use_pbr_maps = false;
uniform sampler2D trail_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trail_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trail_rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slope_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slope_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slope_rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cliff_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cliff_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cliff_rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float pbr_uv_scale = 0.42;
uniform float pbr_normal_depth = 1.60;
uniform float pbr_macro_scale = 0.045;
uniform float pbr_crevice_ao : hint_range(0.0, 1.0) = 0.42;
uniform float pbr_albedo_influence : hint_range(0.0, 1.0) = 0.54;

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
		float grid = smoothstep(0.92, 0.98, abs(sin(p.x * 1.4))) + smoothstep(0.94, 0.99, abs(sin(p.y * 0.7)));
		return micro * 0.55 + macro * 0.35 - grid * 0.18;
	} else if (pattern_mode == 2) {
		float ripple = 0.5 + 0.5 * sin(p.y * 1.8 + macro * 4.5);
		return ripple * 0.45 + micro * 0.35 + macro * 0.25;
	} else if (pattern_mode == 3) {
		vec2 cell = fract(p * 0.45);
		float seam = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
		float block = smoothstep(0.03, 0.08, seam);
		return block * (0.65 + macro * 0.35) + micro * 0.18;
	} else if (pattern_mode == 4) {
		float ridge = abs(fbm3(p * 0.52) * 2.0 - 1.0);
		float crack = smoothstep(0.04, 0.16, ridge);
		return crack * (0.65 + micro * 0.45);
	} else if (pattern_mode == 5) {
		float ribs = 0.5 + 0.5 * sin(p.x * 14.0);
		float step_line = smoothstep(0.90, 0.98, abs(sin(p.y * 2.8)));
		return ribs * 0.45 - step_line * 0.35 + micro * 0.15;
	} else if (pattern_mode == 6) {
		float fiber = fbm3(vec2(p.x * 1.8, p.y * 0.32));
		return fiber * 0.72 + micro * 0.28;
	} else if (pattern_mode == 7) {
		float hex_wave = abs(sin(p.x * 0.8 + p.y * 0.45) * cos(p.x * 0.8 - p.y * 0.45));
		float rune = smoothstep(0.04, 0.14, hex_wave);
		return rune * 0.65 + macro * 0.35 + micro * 0.2;
	}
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

float eval_cliff_rock_2d(vec2 p) {
	float warp = fbm3(p * 0.16) * 2.8;
	float strata_band = 0.5 + 0.5 * sin(p.y * 1.65 + warp);
	float strata_fine = 0.5 + 0.5 * sin(p.y * 5.2 + warp * 1.4);
	float fracture = abs(fbm3(vec2(p.x * 0.55, p.y * 0.22)) * 2.0 - 1.0);
	float crack = smoothstep(0.05, 0.18, fracture);
	float grit = vnoise(p * 3.6) * 0.30 + vnoise(p * 8.2) * 0.15;
	return clamp((strata_band * 0.42 + strata_fine * 0.18 + grit * 0.40) * (0.62 + 0.38 * crack), 0.0, 1.0);
}

float sample_cliff_triplanar(vec3 wp, vec3 wn) {
	vec3 w = abs(wn);
	w = pow(w, vec3(4.0));
	w /= max(w.x + w.y + w.z, 0.0001);
	vec3 p = wp * max(detail_scale, 0.28);
	float rx = eval_cliff_rock_2d(vec2(p.z, p.y));
	float ry = eval_cliff_rock_2d(p.xz);
	float rz = eval_cliff_rock_2d(vec2(p.x, p.y));
	return rx * w.x + ry * w.y + rz * w.z;
}

vec3 triplanar_weights(vec3 wn) {
	vec3 w = pow(abs(wn), vec3(5.0));
	return w / max(w.x + w.y + w.z, 0.0001);
}

vec3 sample_triplanar_rgb(sampler2D tex, vec3 wp, vec3 w, float scale) {
	vec3 cx = texture(tex, wp.zy * scale).rgb;
	vec3 cy = texture(tex, wp.xz * scale).rgb;
	vec3 cz = texture(tex, wp.xy * scale).rgb;
	return cx * w.x + cy * w.y + cz * w.z;
}

float sample_triplanar_r(sampler2D tex, vec3 wp, vec3 w, float scale) {
	float rx = texture(tex, wp.zy * scale).r;
	float ry = texture(tex, wp.xz * scale).r;
	float rz = texture(tex, wp.xy * scale).r;
	return rx * w.x + ry * w.y + rz * w.z;
}

vec3 sample_triplanar_normal_ts(sampler2D tex, vec3 wp, vec3 w, float scale) {
	vec3 nx = texture(tex, wp.zy * scale).rgb * 2.0 - 1.0;
	vec3 ny = texture(tex, wp.xz * scale).rgb * 2.0 - 1.0;
	vec3 nz = texture(tex, wp.xy * scale).rgb * 2.0 - 1.0;
	return normalize(nx * w.x + ny * w.y + nz * w.z);
}

// Blend a full-color baked PBR albedo with the level's vertex tint so both the
// biome palette/stripes AND rich baked chromatic micro-detail shine through.
vec3 compose_pbr_albedo(vec3 vertex_tint, vec3 pbr_rgb, float influence) {
	float pbr_luma = dot(pbr_rgb, vec3(0.299, 0.587, 0.114));
	float detail_gain = clamp(mix(0.62, 1.34, clamp(pbr_luma * 1.45, 0.0, 1.0)), 0.52, 1.38);
	vec3 tinted_detail = vertex_tint * detail_gain;
	// Preserve subtle biome tinting on top of the direct baked albedo
	float v_luma = max(dot(vertex_tint, vec3(0.299, 0.587, 0.114)), 0.08);
	vec3 chroma_tint = mix(vec3(1.0), vertex_tint / v_luma, 0.35);
	vec3 direct_pbr = pbr_rgb * chroma_tint * clamp(v_luma * 1.65, 0.48, 1.28);
	return mix(tinted_detail, direct_pbr, influence);
}

// Organic height-based transition helper: sharpens straight vertex/slope masks
// using surface relief so stones/bricks/rock ledges interlock naturally with grass/earth.
float height_blend_mask(float base_mask, float h_a, float h_b, float edge_noise, float sharpness) {
	float perturbed = clamp(base_mask + (edge_noise - 0.5) * 0.24 + (h_a - h_b) * 0.22, 0.0, 1.0);
	float lo = clamp(0.5 - sharpness, 0.02, 0.48);
	float hi = clamp(0.5 + sharpness, 0.52, 0.98);
	float hard = smoothstep(lo, hi, perturbed);
	// Keep 0 and 1 endpoints pure so pure trail or pure cliff never bleeds unexpectedly
	float endpoint = smoothstep(0.02, 0.14, base_mask) * (1.0 - smoothstep(0.86, 0.98, base_mask));
	return mix(base_mask, hard, endpoint);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_norm);
	float slope_amount = 1.0 - abs(wn.y);

	// 3-layer slope masks:
	//   flat trail/plateau (slope_blend ~ 0) -> rolling mountain slope -> sheer cliff rock (cliff_blend ~ 1)
	float slope_blend = smoothstep(0.16, 0.56, slope_amount);
	float cliff_blend = smoothstep(0.52, 0.80, slope_amount);
	float rock_blend = clamp(cliff_blend * 0.88 + smoothstep(0.30, 0.64, slope_amount) * 0.34, 0.0, 1.0);

	// Multi-scale macro + mid-scale organic variation (eliminates flat plastic & grid tiling).
	float macro_patch = fbm3(v_world_pos.xz * 0.032 + vec2(3.7, -5.1));
	float mid_patch = fbm3(v_world_pos.xz * 0.13);
	float edge_noise = fbm3(v_world_pos.xz * 0.42 + vec2(-7.3, 4.1));
	float macro_mod = mix(1.0 - macro_variation_strength, 1.0 + macro_variation_strength, macro_patch * 0.65 + mid_patch * 0.35);

	vec3 base_col;
	float final_roughness;
	float final_ao = 1.0;
	float h_c = 0.5;

	if (use_pbr_maps) {
		vec3 tw = triplanar_weights(wn);
		// Dual-Scale Triplanar:
		//   s_micro (~0.42) = razor-sharp tactile micro-detail 1m from camera
		//   s_macro (~0.045) = broad organic macro variation eliminating repeating grid tiling
		float s_micro = pbr_uv_scale;
		float s_macro = pbr_macro_scale;
		vec3 macro_wp = v_world_pos + vec3(13.7, 5.3, -19.1);

		// Sample tight Micro-Detail + broad Macro Variation layers
		vec3 trail_micro = sample_triplanar_rgb(trail_albedo_tex, v_world_pos, tw, s_micro);
		vec3 trail_macro = sample_triplanar_rgb(trail_albedo_tex, macro_wp, tw, s_macro);
		vec3 trail_pbr = trail_micro * mix(vec3(0.84), vec3(1.16), trail_macro);

		vec3 slope_micro = sample_triplanar_rgb(slope_albedo_tex, v_world_pos, tw, s_micro * 0.92);
		vec3 slope_macro = sample_triplanar_rgb(slope_albedo_tex, macro_wp, tw, s_macro);
		vec3 slope_pbr = slope_micro * mix(vec3(0.78), vec3(1.22), slope_macro);

		vec3 cliff_micro = sample_triplanar_rgb(cliff_albedo_tex, v_world_pos, tw, s_micro * 0.78);
		vec3 cliff_macro = sample_triplanar_rgb(cliff_albedo_tex, macro_wp, tw, s_macro * 0.95);
		vec3 cliff_pbr = cliff_micro * mix(vec3(0.76), vec3(1.24), cliff_macro);

		// Derive per-layer surface height proxies for organic height-blended transitions
		float h_trail = dot(trail_micro, vec3(0.333));
		float h_slope = dot(slope_micro, vec3(0.333));
		float h_cliff = dot(cliff_micro, vec3(0.333));

		// Raw vertex/slope masks modulated with organic height-blending
		float raw_trail_mask = clamp(COLOR.a * (1.0 - slope_blend * 0.65), 0.0, 1.0);
		float trail_mask = height_blend_mask(raw_trail_mask, h_trail, h_slope, edge_noise, 0.22);

		float raw_cliff_w = clamp(cliff_blend * 0.92 + rock_blend * cliff_triplanar_strength * 0.45, 0.0, 0.96);
		float h_surf = mix(h_slope, h_trail, trail_mask);
		float cliff_w = height_blend_mask(raw_cliff_w, h_cliff, h_surf, edge_noise, 0.24);

		// Dual-scale tangent-space normals (crisp micro + broad macro undulations)
		vec3 n_trail = normalize(mix(
			sample_triplanar_normal_ts(trail_normal_tex, v_world_pos, tw, s_micro),
			sample_triplanar_normal_ts(trail_normal_tex, macro_wp, tw, s_macro * 1.4),
			0.18
		));
		vec3 n_slope = normalize(mix(
			sample_triplanar_normal_ts(slope_normal_tex, v_world_pos, tw, s_micro * 0.92),
			sample_triplanar_normal_ts(slope_normal_tex, macro_wp, tw, s_macro * 1.4),
			0.24
		));
		vec3 n_cliff = normalize(mix(
			sample_triplanar_normal_ts(cliff_normal_tex, v_world_pos, tw, s_micro * 0.78),
			sample_triplanar_normal_ts(cliff_normal_tex, macro_wp, tw, s_macro * 1.3),
			0.24
		));

		// Dual-scale roughness maps (crisp grit + broad moisture/wear variation)
		float r_trail = mix(
			sample_triplanar_r(trail_rough_tex, v_world_pos, tw, s_micro),
			sample_triplanar_r(trail_rough_tex, macro_wp, tw, s_macro),
			0.22
		);
		float r_slope = mix(
			sample_triplanar_r(slope_rough_tex, v_world_pos, tw, s_micro * 0.92),
			sample_triplanar_r(slope_rough_tex, macro_wp, tw, s_macro),
			0.28
		);
		float r_cliff = mix(
			sample_triplanar_r(cliff_rough_tex, v_world_pos, tw, s_micro * 0.78),
			sample_triplanar_r(cliff_rough_tex, macro_wp, tw, s_macro),
			0.26
		);

		// Compose Layer 1 (Walkable Trail) -> Layer 2 (Mountain Slopes) -> Layer 3 (Steep Cliff Rock)
		vec3 trail_col = compose_pbr_albedo(COLOR.rgb, trail_pbr, pbr_albedo_influence);
		vec3 slope_col = compose_pbr_albedo(COLOR.rgb, slope_pbr, pbr_albedo_influence * 0.92)
			* macro_mod
			* mix(vec3(1.0), accent_tint * 1.08, (mid_patch - 0.35) * 0.45);
		vec3 surf_col = mix(slope_col, trail_col, trail_mask);

		float strata = 0.5 + 0.5 * sin(v_world_pos.y * 1.35 + macro_patch * 3.0);
		vec3 rock_base = mix(COLOR.rgb * 0.84, cliff_rock_tint * accent_tint * 1.20, 0.45);
		vec3 rock_col = compose_pbr_albedo(rock_base, cliff_pbr, clamp(pbr_albedo_influence + 0.14, 0.0, 0.85))
			* (0.82 + strata * 0.28);
		base_col = mix(surf_col, rock_col, cliff_w);

		vec3 n_surf = normalize(mix(n_slope, n_trail, trail_mask));
		vec3 n_final = normalize(mix(n_surf, n_cliff, cliff_w));
		NORMAL_MAP = n_final * 0.5 + 0.5;
		NORMAL_MAP_DEPTH = pbr_normal_depth;

		float r_surf = mix(r_slope, r_trail, trail_mask);
		float r_pbr = mix(r_surf, r_cliff, cliff_w);
		final_roughness = clamp(mix(base_roughness, r_pbr, 0.76) + (0.5 - macro_patch) * 0.07, 0.08, 0.98);
		h_c = clamp(mix(h_surf, h_cliff, cliff_w), 0.0, 1.0);

		// Crevice Ambient Occlusion: darken recessed mortar grooves, cobble gaps, and deep cliff cracks
		float steep_normal = clamp(length(n_final.xy) * 1.25, 0.0, 1.0);
		float crevice_mask = clamp((1.0 - smoothstep(0.08, 0.44, h_c)) * 0.72 + steep_normal * 0.28, 0.0, 1.0);
		final_ao = clamp(1.0 - crevice_mask * pbr_crevice_ao * mix(0.82, 1.18, cliff_w), 0.35, 1.0);
		base_col *= mix(1.0, final_ao, 0.45);
	} else {
		float h_surf = sample_triplanar(v_world_pos, wn);
		float h_cliff = sample_cliff_triplanar(v_world_pos, wn);
		h_c = mix(h_surf, h_cliff, rock_blend);

		float eps = 0.08;
		float h_x = mix(
			sample_triplanar(v_world_pos + vec3(eps, 0.0, 0.0), wn),
			sample_cliff_triplanar(v_world_pos + vec3(eps, 0.0, 0.0), wn),
			rock_blend
		);
		float h_y = mix(
			sample_triplanar(v_world_pos + vec3(0.0, eps, 0.0), wn),
			sample_cliff_triplanar(v_world_pos + vec3(0.0, eps, 0.0), wn),
			rock_blend
		);
		float h_z = mix(
			sample_triplanar(v_world_pos + vec3(0.0, 0.0, eps), wn),
			sample_cliff_triplanar(v_world_pos + vec3(0.0, 0.0, eps), wn),
			rock_blend
		);
		vec3 grad = vec3(h_c - h_x, h_c - h_y, h_c - h_z) / eps;
		float eff_bump = bump_strength * mix(0.22, 0.34, rock_blend);
		vec3 bumped_world_n = normalize(wn + grad * eff_bump);
		NORMAL = normalize((VIEW_MATRIX * vec4(bumped_world_n, 0.0)).xyz);

		float micro_grain = vnoise(v_world_pos.xz * 3.9);
		float micro_mod = mix(0.93, 1.07, micro_grain);

		float relief_shade = mix(0.76, 1.18, clamp(h_c, 0.0, 1.0));
		vec3 trail_col = COLOR.rgb * relief_shade * micro_mod;

		vec3 slope_col = COLOR.rgb * relief_shade * macro_mod * mix(vec3(1.0), accent_tint * 1.12, (mid_patch - 0.35) * 0.55);
		base_col = mix(trail_col, slope_col, slope_blend * 0.85);

		float strata = 0.5 + 0.5 * sin(v_world_pos.y * 1.45 + fbm3(v_world_pos.xz * 0.12) * 3.2);
		float ledge_ao = mix(0.72, 1.14, h_cliff);
		vec3 rock_base = mix(COLOR.rgb * 0.82, cliff_rock_tint * accent_tint * 1.25, 0.45);
		vec3 rock_col = rock_base * ledge_ao * (0.78 + strata * 0.34);
		base_col = mix(base_col, rock_col, clamp(rock_blend * cliff_triplanar_strength + cliff_blend * 0.25, 0.0, 0.94));

		final_roughness = clamp(base_roughness + (0.5 - h_c) * 0.22 + rock_blend * 0.10 + (0.5 - macro_patch) * 0.08, 0.08, 0.98);
	}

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
			crack_mask = edge_strip * (1.0 - cliff_blend);
		} else if (pattern_mode == 7) {
			float rw = abs(sin(v_world_pos.x * detail_scale * 0.8 + v_world_pos.z * detail_scale * 0.45));
			crack_mask = (1.0 - smoothstep(0.01, 0.08, rw)) * (0.7 + 0.3 * sin(TIME * 2.0 + v_world_pos.z * 0.15));
		} else {
			crack_mask = (1.0 - smoothstep(0.0, 0.22, h_c)) * 0.45;
		}
		emissive = crack_emission_color * crack_mask * crack_emission_strength;
	}

	ALBEDO = base_col;
	ROUGHNESS = final_roughness;
	AO = final_ao;
	AO_LIGHT_AFFECT = 0.55;
	METALLIC = clamp(base_metallic * (1.0 - rock_blend * 0.65) + (pattern_mode == 5 ? (h_c * 0.25 * (1.0 - cliff_blend)) : 0.0), 0.0, 0.95);
	EMISSION = emissive;
}
