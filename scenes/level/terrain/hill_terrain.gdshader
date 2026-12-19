shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Triplanar procedural Egyptian sandstone, desert cliff rock & Sahara sand shader.
// Vertex COLOR channels (supplied by HillTerrainBuilder):
//   COLOR.r = path_mask (1.0 walkable main corridor, 0.0 steep flanks)
//   COLOR.g = crevice_ao (1.0 exposed ridge, 0.0 recessed crevice)
//   COLOR.b = elevation_norm (0.0 base -> 1.0 summit)
//   COLOR.a = grit_noise (procedural vertex variation)

uniform sampler2D sandstone_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D sandstone_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D cliff_rock_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cliff_rock_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap, repeat_enable;

uniform float triplanar_scale : hint_range(0.02, 2.0) = 0.22;
uniform float triplanar_sharpness : hint_range(1.0, 12.0) = 4.0;
uniform float normal_strength : hint_range(0.0, 2.5) = 1.05;
uniform float roughness_min : hint_range(0.1, 1.0) = 0.72;
uniform float roughness_max : hint_range(0.1, 1.0) = 0.96;
uniform float crevice_ao_strength : hint_range(0.0, 1.0) = 0.55;
uniform vec3 summit_gilded_tint : source_color = vec3(1.0, 0.84, 0.40);
uniform float summit_gilded_strength : hint_range(0.0, 1.0) = 0.58;
uniform float macro_variation_strength : hint_range(0.0, 0.5) = 0.14;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

vec3 sample_triplanar_albedo(sampler2D tex, vec3 pos, vec3 w, float scale) {
	vec3 cx = texture(tex, pos.zy * scale).rgb;
	vec3 cy = texture(tex, pos.xz * scale).rgb;
	vec3 cz = texture(tex, pos.xy * scale).rgb;
	return cx * w.x + cy * w.y + cz * w.z;
}

vec3 decode_normal_sample(sampler2D tex, vec2 uv, float strength) {
	vec3 n = texture(tex, uv).xyz * 2.0 - 1.0;
	n.xy *= strength;
	return normalize(n);
}

vec3 sample_triplanar_world_normal(sampler2D tex, vec3 pos, vec3 wn, vec3 w, float scale, float strength) {
	vec3 tx = decode_normal_sample(tex, pos.zy * scale, strength);
	vec3 ty = decode_normal_sample(tex, pos.xz * scale, strength);
	vec3 tz = decode_normal_sample(tex, pos.xy * scale, strength);

	float sx = wn.x >= 0.0 ? 1.0 : -1.0;
	float sy = wn.y >= 0.0 ? 1.0 : -1.0;
	float sz = wn.z >= 0.0 ? 1.0 : -1.0;

	// Whiteout-style triplanar normal perturbation in world space.
	vec3 wx = vec3(abs(wn.x) * tx.z * sx, tx.y + wn.y, tx.x + wn.z);
	vec3 wy = vec3(ty.x + wn.x, abs(wn.y) * ty.z * sy, ty.y + wn.z);
	vec3 wz = vec3(tz.x + wn.x, tz.y + wn.y, abs(wn.z) * tz.z * sz);

	return normalize(wx * w.x + wy * w.y + wz * w.z);
}

void fragment() {
	vec3 wn = normalize(v_world_normal);
	vec3 blend_weights = pow(abs(wn), vec3(triplanar_sharpness));
	blend_weights /= max(blend_weights.x + blend_weights.y + blend_weights.z, 0.0001);

	float path_mask = clamp(COLOR.r, 0.0, 1.0);
	float crevice_ao = clamp(COLOR.g, 0.0, 1.0);
	float elevation_norm = clamp(COLOR.b, 0.0, 1.0);
	float grit_noise = clamp(COLOR.a, 0.0, 1.0);

	float slope_up = clamp(wn.y, 0.0, 1.0);

	// Sample triplanar albedos.
	vec3 col_sandstone = sample_triplanar_albedo(sandstone_albedo, v_world_pos, blend_weights, triplanar_scale);
	vec3 col_cliff = sample_triplanar_albedo(cliff_rock_albedo, v_world_pos, blend_weights, triplanar_scale * 0.85);
	vec3 col_sand = sample_triplanar_albedo(sand_albedo, v_world_pos, blend_weights, triplanar_scale * 1.35);

	// Sample triplanar perturbed world normals.
	vec3 norm_sandstone = sample_triplanar_world_normal(sandstone_normal, v_world_pos, wn, blend_weights, triplanar_scale, normal_strength);
	vec3 norm_cliff = sample_triplanar_world_normal(cliff_rock_normal, v_world_pos, wn, blend_weights, triplanar_scale * 0.85, normal_strength * 1.15);
	vec3 norm_sand = sample_triplanar_world_normal(sand_normal, v_world_pos, wn, blend_weights, triplanar_scale * 1.35, normal_strength * 0.8);

	// Blend factors:
	// 1. Wind-rippled sand settles in flatter pockets on the walkable corridor (slope_up > 0.88).
	float macro_drift = 0.5 + 0.5 * sin(v_world_pos.x * 0.24 + v_world_pos.z * 0.16 + grit_noise * 3.2);
	float sand_weight = smoothstep(0.84, 0.94, slope_up) * smoothstep(0.32, 0.72, path_mask);
	sand_weight = clamp(sand_weight * (0.55 + 0.45 * macro_drift), 0.0, 1.0);

	// 2. Worn rock grit on steeper walkable ramps (40-48 deg pitches).
	float steep_ramp_grit = smoothstep(0.87, 0.72, slope_up) * smoothstep(0.35, 0.75, path_mask) * (0.28 + 0.34 * grit_noise);

	// 3. Craggy cliff walls where slope is steep (slope_up < 0.72) or outside the path mask.
	float cliff_from_slope = 1.0 - smoothstep(0.62, 0.78, slope_up);
	float cliff_from_flank = 1.0 - smoothstep(0.15, 0.58, path_mask);
	float cliff_weight = clamp(max(cliff_from_slope, max(cliff_from_flank * 0.95, steep_ramp_grit * 0.52)), 0.0, 1.0);

	// Compose base surface albedo and world normal.
	vec3 path_albedo = mix(col_sandstone, col_sand, sand_weight);
	vec3 blended_albedo = mix(path_albedo, col_cliff, cliff_weight);

	vec3 path_normal = normalize(mix(norm_sandstone, norm_sand, sand_weight));
	vec3 world_perturbed = normalize(mix(path_normal, norm_cliff, cliff_weight));

	// Subtle geological strata banding & macro color breakup across the climb.
	float strata_wave = sin(v_world_pos.y * 1.45 + v_world_pos.x * 0.18 + v_world_pos.z * 0.11);
	float macro_tint = 1.0 + strata_wave * macro_variation_strength * 0.55 + (grit_noise - 0.5) * macro_variation_strength;
	blended_albedo *= macro_tint;

	// Summit approach warm gilded sandstone sheen (COLOR.b > 0.85).
	float summit_mask = smoothstep(0.82, 0.97, elevation_norm);
	float gilded_surface = summit_mask * (1.0 - cliff_weight * 0.65);
	blended_albedo = mix(blended_albedo, blended_albedo * summit_gilded_tint * 1.18, gilded_surface * summit_gilded_strength);

	// Crevice AO darkening from COLOR.g.
	float ao_factor = mix(1.0 - crevice_ao_strength, 1.0, crevice_ao);
	blended_albedo *= mix(0.66, 1.0, crevice_ao);

	// Roughness modulation (0.72..0.96).
	float path_rough = mix(0.82, 0.86, sand_weight);
	float raw_rough = mix(path_rough, 0.95, cliff_weight);
	raw_rough = mix(raw_rough, 0.72, gilded_surface * 0.65);
	raw_rough += (grit_noise - 0.5) * 0.05;

	ALBEDO = clamp(blended_albedo, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(raw_rough, roughness_min, roughness_max);
	METALLIC = gilded_surface * 0.24;
	SPECULAR = 0.36;
	AO = clamp(ao_factor, 0.0, 1.0);

	// Convert world-space perturbed normal cleanly into tangent-space NORMAL_MAP.
	vec3 view_perturbed = normalize(mat3(VIEW_MATRIX) * world_perturbed);
	if (dot(TANGENT, TANGENT) > 0.01 && dot(BINORMAL, BINORMAL) > 0.01) {
		vec3 ts_norm = normalize(vec3(
			dot(view_perturbed, normalize(TANGENT)),
			dot(view_perturbed, normalize(BINORMAL)),
			dot(view_perturbed, normalize(NORMAL))
		));
		NORMAL_MAP = ts_norm * 0.5 + 0.5;
	} else {
		NORMAL_MAP = vec3(0.5, 0.5, 1.0);
		NORMAL = view_perturbed;
	}
}
