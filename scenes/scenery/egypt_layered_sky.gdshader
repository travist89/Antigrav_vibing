shader_type sky;

// Ultra-HD 3-Layer Golden-Hour Egypt Sky Shader (Godot 4.6.1 Forward+ & OpenGL3 Compatible)
// - Layer 1: 6-face 4K Cubemap (canonical OpenGL/Vulkan v(a,b) orientation, zero flips)
// - Layer 2: 4K seamless tileable curved-dome cloud layer with dual-octave drift & Mie rim light
// - Layer 3: Procedural HDR solar disc + corona, Henyey-Greenstein Mie glow, horizon haze & heat shimmer
// Note: Intentionally omits `use_half_res_pass` so the 6x4K cubemap renders at full native resolution.

// --- Layer 1: 6-Face 4K Base Cubemap ---
uniform samplerCube base_cubemap : source_color, filter_linear_mipmap;
uniform float sky_energy : hint_range(0.1, 4.0) = 0.95;

// --- Layer 2: 4K Seamless Curved-Dome Cloud Layer ---
uniform sampler2D cloud_layer : source_color, filter_linear_mipmap, repeat_enable;
uniform bool enable_cloud_layer = true;
uniform float cloud_opacity : hint_range(0.0, 1.0) = 0.58;
uniform float cloud_uv_scale : hint_range(0.05, 4.0) = 0.42;
uniform float cloud_dome_curvature : hint_range(0.05, 1.5) = 0.32;
uniform float cloud_drift_speed : hint_range(-0.1, 0.1) = 0.0035;
uniform vec3 cloud_lit_color : source_color = vec3(1.0, 0.86, 0.64);
uniform vec3 cloud_shadow_color : source_color = vec3(0.46, 0.34, 0.32);
uniform float cloud_silver_lining : hint_range(0.0, 3.0) = 0.85;
uniform float cloud_horizon_fade_min : hint_range(0.0, 0.5) = 0.05;
uniform float cloud_horizon_fade_max : hint_range(0.05, 0.8) = 0.26;

// --- Layer 3: Procedural Sun, Mie Scattering, Horizon Haze & Heat Shimmer ---
uniform bool use_scene_sun_direction = false;
uniform float sun_azimuth_deg : hint_range(-180.0, 180.0) = -12.0;
uniform float sun_elevation_deg : hint_range(-5.0, 85.0) = 11.5;
uniform vec3 sun_disc_color : source_color = vec3(1.0, 0.84, 0.56);
uniform float sun_disc_size : hint_range(0.2, 6.0) = 1.15;
uniform float sun_disc_intensity : hint_range(0.0, 12.0) = 2.6;
uniform float mie_g : hint_range(0.1, 0.96) = 0.82;
uniform float mie_intensity : hint_range(0.0, 2.0) = 0.16;
uniform vec3 horizon_haze_color : source_color = vec3(0.92, 0.72, 0.48);
uniform float horizon_haze_strength : hint_range(0.0, 1.0) = 0.24;
uniform float horizon_haze_falloff : hint_range(1.0, 30.0) = 11.0;
uniform float heat_shimmer_strength : hint_range(0.0, 0.005) = 0.00045;
uniform float heat_shimmer_speed : hint_range(0.0, 10.0) = 2.2;

vec3 get_sun_direction() {
	if (use_scene_sun_direction) {
		return normalize(LIGHT0_DIRECTION);
	}
	float az = radians(sun_azimuth_deg);
	float el = radians(sun_elevation_deg);
	return normalize(vec3(sin(az) * cos(el), sin(el), -cos(az) * cos(el)));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	vec3 sun_dir = get_sun_direction();

	// Subtle desert horizon heat shimmer (strictly gated out of IBL cubemap pass)
	vec3 sample_dir = dir;
	if (!AT_CUBEMAP_PASS && heat_shimmer_strength > 0.00001) {
		float shimmer_band = smoothstep(-0.02, 0.03, dir.y) * (1.0 - smoothstep(0.05, 0.14, dir.y));
		if (shimmer_band > 0.001) {
			float wave_x = sin(dir.y * 140.0 - TIME * heat_shimmer_speed * 2.1 + dir.x * 24.0);
			float wave_y = cos(dir.z * 95.0 - TIME * heat_shimmer_speed * 1.6 + dir.y * 110.0);
			sample_dir = normalize(dir + vec3(wave_x, wave_y * 0.65, -wave_x * 0.5) * heat_shimmer_strength * shimmer_band);
		}
	}

	// --- Layer 1: 6-Face 4K Cubemap (zero flips, canonical EYEDIR) ---
	vec3 sky_col = texture(base_cubemap, sample_dir).rgb * sky_energy;

	float cos_theta = dot(dir, sun_dir);
	float sun_cos = max(cos_theta, 0.0);
	float above_horizon = smoothstep(-0.04, 0.03, dir.y);

	// --- Layer 2: 4K Seamless Curved-Dome Cloud Layer ---
	float cloud_occlude = 0.0;
	if (enable_cloud_layer && cloud_opacity > 0.001 && dir.y > cloud_horizon_fade_min) {
		float horizon_mask = smoothstep(cloud_horizon_fade_min, cloud_horizon_fade_max, dir.y);
		vec2 dome_uv = dir.xz / (max(dir.y, 0.001) + cloud_dome_curvature) * cloud_uv_scale;

		vec2 uv1 = dome_uv + vec2(TIME * cloud_drift_speed, TIME * cloud_drift_speed * 0.35);
		vec2 uv2 = dome_uv * 1.68 + vec2(-TIME * cloud_drift_speed * 0.42 + 0.37, TIME * cloud_drift_speed * 0.58 + 0.19);

		vec4 c1 = texture(cloud_layer, uv1);
		vec4 c2 = texture(cloud_layer, uv2);

		float raw_alpha = clamp(c1.a * 0.72 + c2.a * 0.40, 0.0, 1.0);
		float c_alpha = raw_alpha * horizon_mask * cloud_opacity;
		cloud_occlude = c_alpha;

		if (c_alpha > 0.001) {
			float c_lum = clamp(mix(c1.r, c2.r, 0.35), 0.0, 1.0);
			float forward_scatter = pow(sun_cos, 6.0);
			float silver_rim = pow(sun_cos, 16.0) * (1.0 - raw_alpha * 0.55);

			vec3 base_cloud = mix(cloud_shadow_color, cloud_lit_color, clamp(c_lum * 0.78 + forward_scatter * 0.38, 0.0, 1.0));
			vec3 rim_glow = sun_disc_color * silver_rim * cloud_silver_lining;
			vec3 cloud_col = (base_cloud + rim_glow) * sky_energy;

			sky_col = mix(sky_col, cloud_col, c_alpha);
		}
	}

	// --- Layer 3A: Henyey-Greenstein Mie Forward-Scattering Halo ---
	if (mie_intensity > 0.0001) {
		float g = clamp(mie_g, 0.0, 0.96);
		float g2 = g * g;
		float denom = max(1.0 + g2 - 2.0 * g * cos_theta, 0.001);
		float hg = (1.0 - g2) / (4.0 * 3.14159265 * pow(denom, 1.5));
		// Softly compress peak so Mie glow wraps the sun warmly without blowing out exposure
		float mie_glow = min(hg * 0.12, 1.4) * mie_intensity * above_horizon;
		sky_col += sun_disc_color * mie_glow * (1.0 - cloud_occlude * 0.45);
	}

	// --- Layer 3B: Procedural HDR Solar Disc & Corona (screen pass only) ---
	if (!AT_CUBEMAP_PASS && sun_disc_intensity > 0.0001) {
		float sun_angle = acos(clamp(cos_theta, -1.0, 1.0));
		float disc_rad = max(radians(sun_disc_size), 0.002);
		float sun_disc = smoothstep(disc_rad * 1.18, disc_rad * 0.72, sun_angle);
		float sun_corona = exp(-sun_angle / (disc_rad * 4.5)) * 0.32;
		float disc_vis = smoothstep(-0.015, 0.015, dir.y) * (1.0 - cloud_occlude * 0.65);
		sky_col += sun_disc_color * (sun_disc * sun_disc_intensity + sun_corona * sun_disc_intensity * 0.35) * disc_vis;
	}

	// --- Layer 3C: Exponential Atmospheric Horizon Haze Band ---
	if (horizon_haze_strength > 0.0001) {
		float haze_band = exp(-abs(dir.y) * horizon_haze_falloff);
		float haze_warmth = 1.0 + pow(sun_cos, 3.0) * 0.28;
		float haze_mix = clamp(haze_band * horizon_haze_strength, 0.0, 0.82);
		sky_col = mix(sky_col, horizon_haze_color * haze_warmth * sky_energy, haze_mix);
	}

	COLOR = max(sky_col, vec3(0.0));
}
