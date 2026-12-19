shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// AAA Parallax Volumetric Sea of Mist Shader (zero JPEG cutouts, pure continuous 3D-like FBM volume).
// Marches 4 depth slices along the camera view ray with domain-warped curl flow,
// self-shadowed cloud tops, and soft DEPTH_TEXTURE proximity fade around cliffs/mesas.

uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform vec3 mist_color_lit : source_color = vec3(0.95, 0.91, 0.85);
uniform vec3 mist_color_shadow : source_color = vec3(0.48, 0.52, 0.60);
uniform float mist_opacity : hint_range(0.0, 1.0) = 0.88;
uniform float mist_scale : hint_range(0.002, 0.06) = 0.011;
uniform float mist_speed : hint_range(-0.15, 0.15) = 0.016;
uniform float wave_height : hint_range(0.0, 3.0) = 1.25;
uniform float parallax_depth : hint_range(0.5, 16.0) = 6.5;
uniform float proximity_fade_distance : hint_range(1.0, 40.0) = 20.0;
uniform float start_clear_radius : hint_range(0.0, 80.0) = 14.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); // quintic C2 smooth interpolation (zero grid artifacts!)
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm5(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 r = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int i = 0; i < 5; i++) {
		v += a * vnoise(p);
		p = r * p * 2.02 + vec2(13.7, 29.3);
		a *= 0.5;
	}
	return v;
}

float eval_cloud_density(vec2 p, float t, float layer_seed) {
	// Curl-like swirling domain warp for organic living fog motion.
	vec2 drift = vec2(t * mist_speed, t * mist_speed * 0.32);
	vec2 w1 = vec2(
		fbm5(p * 0.65 + drift + vec2(layer_seed, 1.7)),
		fbm5(p * 0.65 - drift * 0.7 + vec2(5.2, layer_seed + 3.1))
	);
	float n = fbm5(p * 1.15 + (w1 - 0.5) * 1.65 + drift * 1.35);
	float detail = fbm5(p * 2.65 - (w1 - 0.5) * 0.9 - drift * 0.85);
	return smoothstep(0.28, 0.86, n * 0.72 + detail * 0.34);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float swell = sin(wp.x * 0.022 + TIME * 0.38) * cos(wp.z * 0.019 - TIME * 0.31) * wave_height;
	VERTEX.y += swell;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// World-space view ray for true 3D volumetric parallax across 4 depth slices.
	vec3 ray_world = normalize(v_world_pos - CAMERA_POSITION_WORLD);
	vec2 parallax_step = (ray_world.xz / max(abs(ray_world.y), 0.22)) * (parallax_depth * mist_scale * 0.25);

	vec2 base_uv = v_world_pos.xz * mist_scale;
	vec3 accum_col = vec3(0.0);
	float accum_alpha = 0.0;

	// 4 volumetric depth slices from top (brightest sunlit crests) to deep interior (shaded troughs).
	for (int s = 0; s < 4; s++) {
		float fi = float(s);
		float depth_frac = fi / 3.0;
		vec2 sample_uv = base_uv + parallax_step * fi;
		float d = eval_cloud_density(sample_uv, TIME, fi * 2.13);

		// Approximate self-shadowing by sampling slightly toward the sun/uphill direction.
		float shadow_sample = eval_cloud_density(sample_uv + vec2(0.14, 0.10), TIME, fi * 2.13);
		float lit_factor = clamp(0.68 + (d - shadow_sample) * 1.65 - depth_frac * 0.42, 0.0, 1.0);

		vec3 slice_col = mix(mist_color_shadow, mist_color_lit, lit_factor);
		float slice_a = d * (0.42 + depth_frac * 0.18) * (1.0 - accum_alpha);
		accum_col += slice_col * slice_a;
		accum_alpha += slice_a;
	}

	vec3 final_col = accum_alpha > 0.001 ? (accum_col / accum_alpha) : mist_color_lit;

	// Soft-depth proximity fade so mist feathers invisibly around every rock, mesa, and cliff!
	float raw_depth = texture(depth_texture, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_depth, 1.0);
	vec4 view_pos = INV_PROJECTION_MATRIX * ndc;
	view_pos.xyz /= max(view_pos.w, 0.0001);
	float depth_diff = max(0.0, (-view_pos.z) - (-VERTEX.z));
	float prox_fade = smoothstep(0.0, proximity_fade_distance, depth_diff);

	float dist_start = length(v_world_pos.xz);
	float start_fade = smoothstep(start_clear_radius * 0.35, start_clear_radius, dist_start);
	float far_fade = 1.0 - smoothstep(340.0, 580.0, length(v_world_pos.xz - vec2(0.0, -220.0)));

	ALBEDO = final_col;
	ALPHA = clamp(accum_alpha * mist_opacity * prox_fade * mix(0.55, 1.0, start_fade) * far_fade, 0.0, 0.94);
}
