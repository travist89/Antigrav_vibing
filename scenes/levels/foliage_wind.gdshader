shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Living foreground foliage wind & subsurface shader (Godot 4.6 Forward+).
// Designed for GPU-instanced MultiMeshInstance3D grass tufts, wildflowers, and ferns.
// UV.y = 1.0 at rooted soil base, UV.y = 0.0 at sunlit tip.
// Optional petal_tint_mode uses UV.x >= 0.5 to isolate wildflower petals for per-instance
// blossom colors while keeping stems/leaves in the theme's green gradient.

uniform vec3 base_color : source_color = vec3(0.14, 0.28, 0.11);
uniform vec3 tip_color : source_color = vec3(0.42, 0.66, 0.24);
uniform vec3 backlight_color : source_color = vec3(0.48, 0.62, 0.20);
uniform float backlight_strength : hint_range(0.0, 1.0) = 0.42;

uniform float wind_speed : hint_range(0.0, 5.0) = 1.65;
uniform float wind_strength : hint_range(0.0, 0.6) = 0.14;
uniform float wind_gust_strength : hint_range(0.0, 0.4) = 0.07;
uniform float wind_scale : hint_range(0.02, 1.0) = 0.14;
uniform vec2 wind_direction = vec2(0.86, 0.51);

uniform float roughness_base : hint_range(0.0, 1.0) = 0.84;
uniform float roughness_tip : hint_range(0.0, 1.0) = 0.54;
uniform float root_ao : hint_range(0.0, 1.0) = 0.54;
uniform float normal_up_blend : hint_range(0.0, 1.0) = 0.55;
uniform float petal_tint_mode : hint_range(0.0, 1.0) = 0.0;

varying float v_tip;
varying vec2 v_uv;
varying vec3 v_col;
varying vec4 v_custom;

void vertex() {
	float tip_factor = clamp(1.0 - UV.y, 0.0, 1.0);
	float sway_w = tip_factor * tip_factor;

	// Per-instance world origin from MultiMesh MODEL_MATRIX.
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	float wind_phase = INSTANCE_CUSTOM.r;
	float wind_flex = (INSTANCE_CUSTOM.g > 0.001) ? INSTANCE_CUSTOM.g : 1.0;

	vec2 w_dir = normalize(wind_direction + vec2(0.0001, 0.0));
	float wave_pos = dot(world_origin.xz, w_dir) * wind_scale + wind_phase * 0.22;

	// Dual-frequency organic world-space breeze: rolling gust wave + fine tip flutter.
	float primary_wave = sin(TIME * wind_speed - wave_pos) * 0.65
		+ sin(TIME * (wind_speed * 0.43) - wave_pos * 0.48 + 1.37) * 0.35;
	float flutter_wave = sin(
		TIME * (wind_speed * 2.35)
		+ world_origin.x * 0.71
		- world_origin.z * 0.59
		+ wind_phase
	);

	// Map world-space wind axes into local tuft space so randomly rotated instances sway in unison.
	mat3 inv_rot = transpose(mat3(MODEL_MATRIX));
	vec3 local_main = inv_rot * vec3(w_dir.x, 0.0, w_dir.y);
	float main_len = length(local_main);
	if (main_len > 0.0001) {
		local_main /= main_len;
	}
	vec3 local_cross = inv_rot * vec3(-w_dir.y, 0.0, w_dir.x);
	float cross_len = length(local_cross);
	if (cross_len > 0.0001) {
		local_cross /= cross_len;
	}

	float disp_main = primary_wave * wind_strength * wind_flex * sway_w;
	float disp_cross = flutter_wave * wind_gust_strength * wind_flex * sway_w;
	VERTEX += local_main * disp_main + local_cross * disp_cross;
	// Subtle vertical arc compression when bending so blades stay grounded and natural.
	VERTEX.y -= (abs(disp_main) + abs(disp_cross)) * 0.16 * tip_factor;

	v_tip = tip_factor;
	v_uv = UV;
	v_col = COLOR.rgb;
	v_custom = INSTANCE_CUSTOM;
}

void fragment() {
	// Smoothly blend crossed card normals toward world-up (in view space) to eliminate dark seams.
	vec3 view_up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	NORMAL = normalize(mix(NORMAL, view_up, normal_up_blend));

	// Base-to-tip color gradient + subtle per-instance sunlit warmth variation.
	vec3 grad_col = mix(base_color, tip_color, pow(v_tip, 0.85));
	float warmth = clamp(v_custom.a, 0.0, 1.0);
	grad_col = mix(grad_col, grad_col * vec3(1.10, 1.04, 0.86), warmth * 0.28 * v_tip);

	vec3 surface_col;
	vec3 bl_col = backlight_color;
	if (petal_tint_mode > 0.5 && v_uv.x >= 0.5) {
		// Wildflower blossom petals: vibrant per-instance flower hue with subtle cup depth.
		float petal_t = clamp((v_uv.x - 0.5) * 2.0, 0.0, 1.0);
		surface_col = v_col * mix(0.76, 1.12, petal_t);
		bl_col = mix(backlight_color, v_col, 0.72);
	} else if (petal_tint_mode > 0.5) {
		// Wildflower stem & basal leaves stay lush theme-matched green.
		surface_col = grad_col;
	} else {
		// Grass tufts & ferns: gradient modulated by per-instance tint color.
		surface_col = grad_col * v_col;
	}

	// Grounded root ambient occlusion fading cleanly into sunlit tips.
	float ao = mix(1.0 - root_ao, 1.0, smoothstep(0.0, 0.62, v_tip));
	ALBEDO = surface_col * ao;
	ROUGHNESS = mix(roughness_base, roughness_tip, v_tip);
	SPECULAR = 0.22;
	BACKLIGHT = bl_col * backlight_strength * mix(0.22, 1.0, v_tip);
}
