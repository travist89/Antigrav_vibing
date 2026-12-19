shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float wind_speed : hint_range(0.1, 8.0) = 2.1;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.13;
uniform float gust_scale : hint_range(0.05, 2.0) = 0.34;

uniform vec3 color_root : source_color = vec3(0.24, 0.21, 0.11);
uniform vec3 color_mid : source_color = vec3(0.46, 0.42, 0.19);
uniform vec3 color_tip : source_color = vec3(0.79, 0.64, 0.27);
uniform vec3 color_dry_tip : source_color = vec3(0.86, 0.72, 0.40);

uniform float roughness_base : hint_range(0.2, 1.0) = 0.88;
uniform float fade_start : hint_range(20.0, 200.0) = 85.0;
uniform float fade_end : hint_range(30.0, 240.0) = 115.0;

varying float v_height_t;
varying float v_dist;
varying vec4 v_custom;

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	float h = clamp(UV.y, 0.0, 1.0);
	v_height_t = h;

	vec3 world_root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 cam_pos = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_dist = length(cam_pos - world_root);

	// Distance scale-down beyond fade_start so grass settles cleanly into terrain before scissor culling.
	float dist_keep = 1.0 - smoothstep(fade_start, fade_end, v_dist);
	VERTEX.y *= mix(0.05, 1.0, dist_keep);
	VERTEX.xz *= mix(0.25, 1.0, dist_keep);

	// Keep roots firmly planted (UV.y == 0) while upper blades sway in desert gusts.
	float sway_mask = pow(h, 1.45);
	float custom_phase = v_custom.x * 6.2831853;
	float custom_amp = mix(0.75, 1.25, clamp(v_custom.w, 0.0, 1.0));
	float world_phase = world_root.x * gust_scale + world_root.z * (gust_scale * 0.82) + custom_phase;

	float primary_wave = sin(TIME * wind_speed + world_phase);
	float secondary_gust = sin(TIME * (wind_speed * 1.67) + world_root.z * 0.21 - world_root.x * 0.16 + custom_phase * 0.5) * 0.45;
	float sway = (primary_wave + secondary_gust) * wind_strength * sway_mask * custom_amp * dist_keep;

	VERTEX.x += sway * 0.86;
	VERTEX.z += sway * 0.51;
	VERTEX.y -= abs(sway) * 0.18;

	// Softly blend normals upward for cohesive sunlit shading across crossed blades.
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.45));
}

void fragment() {
	float fade = 1.0 - smoothstep(fade_start, fade_end, v_dist);
	if (fade <= 0.001) {
		discard;
	}

	float h = clamp(v_height_t, 0.0, 1.0);
	vec3 tip_col = mix(color_tip, color_dry_tip, clamp(v_custom.y, 0.0, 1.0));
	vec3 base_blend = mix(color_root, color_mid, smoothstep(0.0, 0.48, h));
	vec3 grass_col = mix(base_blend, tip_col, smoothstep(0.35, 1.0, h));

	float tone_var = mix(0.84, 1.16, clamp(v_custom.z, 0.0, 1.0));
	grass_col *= tone_var;

	ALBEDO = grass_col;
	ROUGHNESS = clamp(mix(roughness_base, roughness_base - 0.14, h), 0.2, 1.0);
	SPECULAR = 0.16;
	BACKLIGHT = grass_col * 0.34;

	// Interleaved gradient noise dither with alpha scissor keeps grass in fast opaque render queue.
	if (fade < 0.999) {
		float dither = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		ALPHA = clamp(fade + 0.5 - dither, 0.0, 1.0);
	} else {
		ALPHA = 1.0;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
