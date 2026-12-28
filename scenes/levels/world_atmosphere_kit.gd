extends RefCounted

## Reusable Godot 4.6 Forward+ Lighting, Atmosphere & Post-Processing Kit.
## Upgrades any level's WorldEnvironment and DirectionalLight3D to true Forward+
## cinematic quality: ACES Filmic tonemapping, SSAO contact shadows, SSIL subtle
## indirect sky/sun bounce, soft filmic glow, depth-based aerial perspective haze,
## color adjustments, crisp 4-split cascaded sun shadows, and a shadowless
## opposite-azimuth SkyBounceFill light so shadow sides show PBR normal detail.

const BOUNCE_LIGHT_NAME := "SkyBounceFill"

const PRESET_ALIASES := {
	"san_francisco": "daytime_sf",
	"sf": "daytime_sf",
	"beanstalk": "fairytale_beanstalk",
	"giant_beanstalk": "fairytale_beanstalk",
	"grassy_knoll": "grassy",
	"greatwall": "great_wall",
	"snowy_peak": "snowy",
	"tokyo_escalator": "tokyo",
	"mount_olympus": "olympus",
	"caldera": "volcano",
	"cosmic": "valhalla",
	"heaven": "mustard",
	"mustard_heaven": "mustard",
	"inside_the_internet": "internet",
	"motherboard": "internet",
	"mt_motherboard": "internet",
}


static func get_preset_names() -> PackedStringArray:
	return PackedStringArray([
		"daytime_sf",
		"fairytale_beanstalk",
		"grassy",
		"great_wall",
		"snowy",
		"tokyo",
		"olympus",
		"mars",
		"volcano",
		"valhalla",
		"mustard",
		"internet",
	])


static func get_preset(preset_name: String) -> Dictionary:
	var key := preset_name.strip_edges().to_lower()
	if PRESET_ALIASES.has(key):
		key = str(PRESET_ALIASES[key])

	match key:
		"daytime_sf":
			return {
				# Bright, crisp California coastal afternoon sun + warm golden horizon
				"sky_top": Color(0.14, 0.44, 0.88),
				"sky_horizon": Color(0.76, 0.86, 0.94),
				"sky_curve": 0.14,
				"ground_bottom": Color(0.11, 0.28, 0.46),
				"ground_horizon": Color(0.64, 0.78, 0.88),
				"ground_curve": 0.04,
				"sun_angle_max": 24.0,
				"sun_curve": 0.14,
				"sky_energy": 1.12,
				"ambient_sky_contrib": 0.78,
				"ambient_color": Color(0.56, 0.70, 0.88),
				"ambient_energy": 0.52,
				"tonemap_exposure": 1.02,
				"tonemap_white": 6.0,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.65,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.45,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.35,
				"glow_strength": 0.82,
				"glow_bloom": 0.08,
				"glow_hdr_threshold": 1.15,
				"fog_color": Color(0.72, 0.83, 0.92),
				"fog_light_energy": 1.02,
				"fog_sun_scatter": 0.22,
				"fog_depth_density": 0.52,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.10,
				"sun_color": Color(1.0, 0.95, 0.84),
				"sun_energy": 1.42,
				"sun_rot_deg": Vector3(-38.0, 32.0, 0.0),
				"bounce_color": Color(0.62, 0.80, 1.0),
				"bounce_energy": 0.22,
			}

		"fairytale_beanstalk":
			return {
				# Lush golden-morning emerald valley sun + turquoise-mint valley depth haze
				"sky_top": Color(0.15, 0.54, 0.84),
				"sky_horizon": Color(0.74, 0.92, 0.86),
				"sky_curve": 0.16,
				"ground_bottom": Color(0.12, 0.32, 0.24),
				"ground_horizon": Color(0.54, 0.82, 0.72),
				"ground_curve": 0.05,
				"sun_angle_max": 28.0,
				"sun_curve": 0.16,
				"sky_energy": 1.15,
				"ambient_sky_contrib": 0.80,
				"ambient_color": Color(0.56, 0.78, 0.72),
				"ambient_energy": 0.56,
				"tonemap_exposure": 1.04,
				"tonemap_white": 5.8,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.65,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.48,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.38,
				"glow_strength": 0.86,
				"glow_bloom": 0.09,
				"glow_hdr_threshold": 1.12,
				"fog_color": Color(0.64, 0.88, 0.82),
				"fog_light_energy": 1.04,
				"fog_sun_scatter": 0.28,
				"fog_depth_density": 0.54,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.56,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.01,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.14,
				"sun_color": Color(1.0, 0.93, 0.76),
				"sun_energy": 1.48,
				"sun_rot_deg": Vector3(-34.0, 26.0, 0.0),
				"bounce_color": Color(0.58, 0.88, 0.84),
				"bounce_energy": 0.24,
			}

		"grassy":
			return {
				# Fresh sunlit spring meadow, crisp cerulean sky, warm golden horizon
				"sky_top": Color(0.18, 0.48, 0.88),
				"sky_horizon": Color(0.78, 0.89, 0.94),
				"sky_curve": 0.15,
				"ground_bottom": Color(0.16, 0.30, 0.16),
				"ground_horizon": Color(0.58, 0.74, 0.56),
				"ground_curve": 0.05,
				"sun_angle_max": 24.0,
				"sun_curve": 0.14,
				"sky_energy": 1.10,
				"ambient_sky_contrib": 0.78,
				"ambient_color": Color(0.58, 0.72, 0.82),
				"ambient_energy": 0.54,
				"tonemap_exposure": 1.02,
				"tonemap_white": 6.0,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.60,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.45,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.34,
				"glow_strength": 0.80,
				"glow_bloom": 0.08,
				"glow_hdr_threshold": 1.15,
				"fog_color": Color(0.74, 0.85, 0.90),
				"fog_light_energy": 1.00,
				"fog_sun_scatter": 0.22,
				"fog_depth_density": 0.48,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.10,
				"sun_color": Color(1.0, 0.96, 0.86),
				"sun_energy": 1.40,
				"sun_rot_deg": Vector3(-40.0, 28.0, 0.0),
				"bounce_color": Color(0.64, 0.82, 0.96),
				"bounce_energy": 0.22,
			}

		"great_wall":
			return {
				# Golden-hour imperial mountain ridges with warm amber horizon & slate mountain mist
				"sky_top": Color(0.18, 0.36, 0.68),
				"sky_horizon": Color(0.88, 0.76, 0.60),
				"sky_curve": 0.16,
				"ground_bottom": Color(0.20, 0.22, 0.20),
				"ground_horizon": Color(0.62, 0.58, 0.50),
				"ground_curve": 0.05,
				"sun_angle_max": 26.0,
				"sun_curve": 0.15,
				"sky_energy": 1.08,
				"ambient_sky_contrib": 0.76,
				"ambient_color": Color(0.66, 0.64, 0.68),
				"ambient_energy": 0.50,
				"tonemap_exposure": 1.03,
				"tonemap_white": 5.8,
				"ssao_radius": 1.40,
				"ssao_intensity": 1.70,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.45,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.36,
				"glow_strength": 0.84,
				"glow_bloom": 0.08,
				"glow_hdr_threshold": 1.15,
				"fog_color": Color(0.74, 0.72, 0.68),
				"fog_light_energy": 1.00,
				"fog_sun_scatter": 0.26,
				"fog_depth_density": 0.56,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.58,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.07,
				"adjustment_saturation": 1.09,
				"sun_color": Color(1.0, 0.88, 0.70),
				"sun_energy": 1.45,
				"sun_rot_deg": Vector3(-30.0, 38.0, 0.0),
				"bounce_color": Color(0.58, 0.72, 0.94),
				"bounce_energy": 0.22,
			}

		"snowy":
			return {
				# High-altitude crisp alpine sun, deep cobalt zenith, icy cyan-white horizon
				"sky_top": Color(0.10, 0.32, 0.76),
				"sky_horizon": Color(0.76, 0.88, 0.98),
				"sky_curve": 0.13,
				"ground_bottom": Color(0.32, 0.44, 0.58),
				"ground_horizon": Color(0.78, 0.88, 0.96),
				"ground_curve": 0.05,
				"sun_angle_max": 20.0,
				"sun_curve": 0.12,
				"sky_energy": 1.10,
				"ambient_sky_contrib": 0.82,
				"ambient_color": Color(0.64, 0.78, 0.96),
				"ambient_energy": 0.58,
				"tonemap_exposure": 0.98,
				"tonemap_white": 6.5,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.75,
				"ssao_power": 1.45,
				"ssao_detail": 0.65,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.42,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.32,
				"glow_strength": 0.78,
				"glow_bloom": 0.07,
				"glow_hdr_threshold": 1.22,
				"fog_color": Color(0.78, 0.88, 0.98),
				"fog_light_energy": 1.02,
				"fog_sun_scatter": 0.20,
				"fog_depth_density": 0.58,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 400.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.28,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.08,
				"sun_color": Color(1.0, 0.98, 0.94),
				"sun_energy": 1.36,
				"sun_rot_deg": Vector3(-36.0, -28.0, 0.0),
				"bounce_color": Color(0.64, 0.84, 1.0),
				"bounce_energy": 0.26,
			}

		"tokyo":
			return {
				# Electric neon twilight metropolis: deep indigo zenith + magenta-amber skyline haze
				"sky_top": Color(0.06, 0.09, 0.24),
				"sky_horizon": Color(0.46, 0.24, 0.48),
				"sky_curve": 0.18,
				"ground_bottom": Color(0.05, 0.06, 0.12),
				"ground_horizon": Color(0.28, 0.18, 0.36),
				"ground_curve": 0.05,
				"sun_angle_max": 18.0,
				"sun_curve": 0.18,
				"sky_energy": 0.95,
				"ambient_sky_contrib": 0.74,
				"ambient_color": Color(0.36, 0.42, 0.68),
				"ambient_energy": 0.52,
				"tonemap_exposure": 1.06,
				"tonemap_white": 5.4,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.65,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.50,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.44,
				"glow_strength": 0.92,
				"glow_bloom": 0.10,
				"glow_hdr_threshold": 1.08,
				"fog_color": Color(0.28, 0.22, 0.42),
				"fog_light_energy": 0.96,
				"fog_sun_scatter": 0.16,
				"fog_depth_density": 0.60,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.52,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.01,
				"adjustment_contrast": 1.08,
				"adjustment_saturation": 1.14,
				"sun_color": Color(0.86, 0.84, 1.0),
				"sun_energy": 1.18,
				"sun_rot_deg": Vector3(-32.0, -40.0, 0.0),
				"bounce_color": Color(0.34, 0.78, 1.0),
				"bounce_energy": 0.24,
			}

		"olympus":
			return {
				# Radiant mythic Aegean afternoon: luminous golden-marble sun + Mediterranean azure sky
				"sky_top": Color(0.14, 0.42, 0.86),
				"sky_horizon": Color(0.86, 0.88, 0.90),
				"sky_curve": 0.15,
				"ground_bottom": Color(0.22, 0.30, 0.38),
				"ground_horizon": Color(0.76, 0.80, 0.82),
				"ground_curve": 0.05,
				"sun_angle_max": 26.0,
				"sun_curve": 0.15,
				"sky_energy": 1.16,
				"ambient_sky_contrib": 0.80,
				"ambient_color": Color(0.68, 0.76, 0.88),
				"ambient_energy": 0.56,
				"tonemap_exposure": 1.02,
				"tonemap_white": 6.2,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.65,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.48,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.38,
				"glow_strength": 0.85,
				"glow_bloom": 0.09,
				"glow_hdr_threshold": 1.15,
				"fog_color": Color(0.80, 0.84, 0.88),
				"fog_light_energy": 1.05,
				"fog_sun_scatter": 0.26,
				"fog_depth_density": 0.50,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.10,
				"sun_color": Color(1.0, 0.94, 0.80),
				"sun_energy": 1.46,
				"sun_rot_deg": Vector3(-36.0, 24.0, 0.0),
				"bounce_color": Color(0.68, 0.82, 0.98),
				"bounce_energy": 0.24,
			}

		"mars":
			return {
				# High-contrast dusty Martian afternoon: butterscotch zenith + rust-ochre horizon
				"sky_top": Color(0.46, 0.24, 0.16),
				"sky_horizon": Color(0.86, 0.54, 0.36),
				"sky_curve": 0.16,
				"ground_bottom": Color(0.28, 0.12, 0.08),
				"ground_horizon": Color(0.68, 0.38, 0.24),
				"ground_curve": 0.05,
				"sun_angle_max": 22.0,
				"sun_curve": 0.14,
				"sky_energy": 1.04,
				"ambient_sky_contrib": 0.76,
				"ambient_color": Color(0.74, 0.48, 0.36),
				"ambient_energy": 0.50,
				"tonemap_exposure": 1.04,
				"tonemap_white": 5.6,
				"ssao_radius": 1.40,
				"ssao_intensity": 1.70,
				"ssao_power": 1.45,
				"ssao_detail": 0.65,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.45,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.34,
				"glow_strength": 0.82,
				"glow_bloom": 0.08,
				"glow_hdr_threshold": 1.15,
				"fog_color": Color(0.78, 0.48, 0.32),
				"fog_light_energy": 0.98,
				"fog_sun_scatter": 0.26,
				"fog_depth_density": 0.60,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 400.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.28,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.07,
				"adjustment_saturation": 1.10,
				"sun_color": Color(1.0, 0.88, 0.74),
				"sun_energy": 1.44,
				"sun_rot_deg": Vector3(-34.0, 34.0, 0.0),
				"bounce_color": Color(0.86, 0.56, 0.42),
				"bounce_energy": 0.22,
			}

		"volcano":
			return {
				# Dramatic volcanic caldera: smoky crimson-charcoal sky + glowing magma horizon
				"sky_top": Color(0.14, 0.08, 0.10),
				"sky_horizon": Color(0.68, 0.26, 0.12),
				"sky_curve": 0.18,
				"ground_bottom": Color(0.12, 0.05, 0.04),
				"ground_horizon": Color(0.54, 0.20, 0.08),
				"ground_curve": 0.05,
				"sun_angle_max": 24.0,
				"sun_curve": 0.18,
				"sky_energy": 0.96,
				"ambient_sky_contrib": 0.72,
				"ambient_color": Color(0.56, 0.28, 0.20),
				"ambient_energy": 0.48,
				"tonemap_exposure": 1.06,
				"tonemap_white": 5.2,
				"ssao_radius": 1.40,
				"ssao_intensity": 1.75,
				"ssao_power": 1.45,
				"ssao_detail": 0.65,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.48,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.42,
				"glow_strength": 0.90,
				"glow_bloom": 0.10,
				"glow_hdr_threshold": 1.10,
				"fog_color": Color(0.42, 0.20, 0.14),
				"fog_light_energy": 0.95,
				"fog_sun_scatter": 0.24,
				"fog_depth_density": 0.64,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 390.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.50,
				"fog_sky_affect": 0.28,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.08,
				"adjustment_saturation": 1.12,
				"sun_color": Color(1.0, 0.74, 0.46),
				"sun_energy": 1.42,
				"sun_rot_deg": Vector3(-32.0, -30.0, 0.0),
				"bounce_color": Color(1.0, 0.44, 0.18),
				"bounce_energy": 0.24,
			}

		"valhalla":
			return {
				# Ethereal aurora-lit Asgardian twilight: Nordic sapphire + emerald-gold aurora horizon
				"sky_top": Color(0.08, 0.14, 0.34),
				"sky_horizon": Color(0.38, 0.66, 0.62),
				"sky_curve": 0.16,
				"ground_bottom": Color(0.08, 0.12, 0.22),
				"ground_horizon": Color(0.32, 0.48, 0.54),
				"ground_curve": 0.05,
				"sun_angle_max": 24.0,
				"sun_curve": 0.16,
				"sky_energy": 1.04,
				"ambient_sky_contrib": 0.78,
				"ambient_color": Color(0.46, 0.66, 0.76),
				"ambient_energy": 0.54,
				"tonemap_exposure": 1.05,
				"tonemap_white": 5.5,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.65,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.48,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.42,
				"glow_strength": 0.88,
				"glow_bloom": 0.09,
				"glow_hdr_threshold": 1.10,
				"fog_color": Color(0.42, 0.62, 0.68),
				"fog_light_energy": 1.00,
				"fog_sun_scatter": 0.22,
				"fog_depth_density": 0.56,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.01,
				"adjustment_contrast": 1.07,
				"adjustment_saturation": 1.12,
				"sun_color": Color(1.0, 0.92, 0.76),
				"sun_energy": 1.32,
				"sun_rot_deg": Vector3(-34.0, 42.0, 0.0),
				"bounce_color": Color(0.44, 0.86, 0.82),
				"bounce_energy": 0.24,
			}

		"mustard":
			return {
				# Radiant golden-cloud paradise: warm saffron-butter sunbeams + creamy azure sky
				"sky_top": Color(0.24, 0.54, 0.86),
				"sky_horizon": Color(0.98, 0.88, 0.58),
				"sky_curve": 0.16,
				"ground_bottom": Color(0.48, 0.36, 0.14),
				"ground_horizon": Color(0.94, 0.82, 0.48),
				"ground_curve": 0.05,
				"sun_angle_max": 28.0,
				"sun_curve": 0.16,
				"sky_energy": 1.16,
				"ambient_sky_contrib": 0.80,
				"ambient_color": Color(0.84, 0.76, 0.54),
				"ambient_energy": 0.56,
				"tonemap_exposure": 1.02,
				"tonemap_white": 6.0,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.60,
				"ssao_power": 1.4,
				"ssao_detail": 0.6,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.48,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.38,
				"glow_strength": 0.86,
				"glow_bloom": 0.09,
				"glow_hdr_threshold": 1.14,
				"fog_color": Color(0.94, 0.85, 0.62),
				"fog_light_energy": 1.04,
				"fog_sun_scatter": 0.28,
				"fog_depth_density": 0.50,
				"fog_depth_begin": 65.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.55,
				"fog_sky_affect": 0.25,
				"adjustment_brightness": 1.00,
				"adjustment_contrast": 1.06,
				"adjustment_saturation": 1.12,
				"sun_color": Color(1.0, 0.94, 0.74),
				"sun_energy": 1.44,
				"sun_rot_deg": Vector3(-36.0, 22.0, 0.0),
				"bounce_color": Color(0.96, 0.86, 0.58),
				"bounce_energy": 0.22,
			}

		"internet":
			return {
				# Deep synth-tech midnight-indigo sky + electric cyan-white sun + magenta-violet bounce
				"sky_top": Color(0.03, 0.04, 0.14),
				"sky_horizon": Color(0.08, 0.24, 0.42),
				"sky_curve": 0.17,
				"ground_bottom": Color(0.02, 0.04, 0.10),
				"ground_horizon": Color(0.06, 0.18, 0.34),
				"ground_curve": 0.05,
				"sun_angle_max": 20.0,
				"sun_curve": 0.16,
				"sky_energy": 0.98,
				"ambient_sky_contrib": 0.74,
				"ambient_color": Color(0.24, 0.48, 0.72),
				"ambient_energy": 0.52,
				"tonemap_exposure": 1.06,
				"tonemap_white": 5.4,
				"ssao_radius": 1.35,
				"ssao_intensity": 1.70,
				"ssao_power": 1.42,
				"ssao_detail": 0.62,
				"ssao_horizon": 0.08,
				"ssil_radius": 4.5,
				"ssil_intensity": 0.55,
				"ssil_normal_rejection": 1.0,
				"glow_intensity": 0.48,
				"glow_strength": 0.94,
				"glow_bloom": 0.12,
				"glow_hdr_threshold": 1.05,
				"fog_color": Color(0.08, 0.38, 0.56),
				"fog_light_energy": 1.04,
				"fog_sun_scatter": 0.20,
				"fog_depth_density": 0.58,
				"fog_depth_begin": 70.0,
				"fog_depth_end": 420.0,
				"fog_depth_curve": 0.85,
				"fog_aerial_perspective": 0.56,
				"fog_sky_affect": 0.26,
				"adjustment_brightness": 1.02,
				"adjustment_contrast": 1.08,
				"adjustment_saturation": 1.16,
				"sun_color": Color(0.76, 0.96, 1.0),
				"sun_energy": 1.15,
				"sun_rot_deg": Vector3(-34.0, -36.0, 0.0),
				"bounce_color": Color(0.86, 0.28, 0.96),
				"bounce_energy": 0.28,
			}

		_:
			return get_preset("daytime_sf")


## Finds or creates WorldEnvironment & primary DirectionalLight3D cleanly without
## duplicating suns/environments, and applies the full Godot 4.6 Forward+ lighting,
## SSAO, SSIL, soft filmic glow, depth aerial perspective, 4-split shadows, and
## opposite-azimuth SkyBounceFill light for `preset_name`.
static func apply_high_fidelity_atmosphere(
	level_root: Node3D,
	preset_name: String,
	world_env: WorldEnvironment = null,
	sun: DirectionalLight3D = null
) -> void:
	if level_root == null:
		return

	var preset := get_preset(preset_name)

	# 1. Locate existing WorldEnvironment (inside level_root, or sibling on Main), or create if absent.
	var target_world_env := world_env
	if target_world_env == null:
		target_world_env = _find_world_environment(level_root)
	if target_world_env == null:
		target_world_env = WorldEnvironment.new()
		target_world_env.name = "WorldEnvironment"
		level_root.add_child(target_world_env)

	# 2. Locate primary DirectionalLight3D (excluding SkyBounceFill), or create if absent.
	var target_sun := sun
	if target_sun == null:
		target_sun = _find_primary_sun(level_root)
	if target_sun == null:
		target_sun = DirectionalLight3D.new()
		target_sun.name = "DirectionalLight3D"
		level_root.add_child(target_sun)

	# 3. Upgrade or create Environment resource on WorldEnvironment.
	var env := target_world_env.environment
	if env == null:
		env = Environment.new()
		target_world_env.environment = env

	# Configure ProceduralSkyMaterial unless a custom ShaderMaterial cubemap sky is already active.
	var has_custom_shader_sky := env.sky != null and env.sky.sky_material is ShaderMaterial
	if not has_custom_shader_sky:
		var sky := env.sky
		if sky == null:
			sky = Sky.new()
			env.sky = sky
		var sky_mat := sky.sky_material as ProceduralSkyMaterial
		if sky_mat == null:
			sky_mat = ProceduralSkyMaterial.new()
			sky.sky_material = sky_mat
		sky_mat.sky_top_color = preset["sky_top"]
		sky_mat.sky_horizon_color = preset["sky_horizon"]
		sky_mat.sky_curve = float(preset["sky_curve"])
		sky_mat.ground_bottom_color = preset["ground_bottom"]
		sky_mat.ground_horizon_color = preset["ground_horizon"]
		sky_mat.ground_curve = float(preset["ground_curve"])
		sky_mat.sun_angle_max = float(preset["sun_angle_max"])
		sky_mat.sun_curve = float(preset["sun_curve"])
		sky_mat.energy_multiplier = float(preset["sky_energy"])

	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = float(preset["ambient_sky_contrib"])
	env.ambient_light_color = preset["ambient_color"]
	env.ambient_light_energy = float(preset["ambient_energy"])
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	# ACES Filmic Tonemapping
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = float(preset["tonemap_exposure"])
	env.tonemap_white = float(preset["tonemap_white"])

	# SSAO (Crisp Contact Shadows)
	env.ssao_enabled = true
	env.ssao_radius = float(preset["ssao_radius"])
	env.ssao_intensity = float(preset["ssao_intensity"])
	env.ssao_power = float(preset["ssao_power"])
	env.ssao_detail = float(preset["ssao_detail"])
	env.ssao_horizon = float(preset["ssao_horizon"])

	# SSIL (Subtle Indirect Sky/Sun Bounce)
	env.ssil_enabled = true
	env.ssil_radius = float(preset["ssil_radius"])
	env.ssil_intensity = float(preset["ssil_intensity"])
	env.ssil_normal_rejection = float(preset["ssil_normal_rejection"])

	# Subtle Filmic Glow (Softlight)
	env.glow_enabled = true
	env.glow_intensity = float(preset["glow_intensity"])
	env.glow_strength = float(preset["glow_strength"])
	env.glow_bloom = float(preset["glow_bloom"])
	env.glow_hdr_threshold = float(preset["glow_hdr_threshold"])
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT

	# Atmospheric Depth Haze / Aerial Perspective
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = preset["fog_color"]
	env.fog_light_energy = float(preset["fog_light_energy"])
	env.fog_sun_scatter = float(preset["fog_sun_scatter"])
	env.fog_density = float(preset["fog_depth_density"])
	env.fog_depth_begin = float(preset["fog_depth_begin"])
	env.fog_depth_end = float(preset["fog_depth_end"])
	env.fog_depth_curve = float(preset["fog_depth_curve"])
	env.fog_aerial_perspective = float(preset["fog_aerial_perspective"])
	env.fog_sky_affect = float(preset["fog_sky_affect"])

	# Cinematic Color Adjustments
	env.adjustment_enabled = true
	env.adjustment_brightness = float(preset["adjustment_brightness"])
	env.adjustment_contrast = float(preset["adjustment_contrast"])
	env.adjustment_saturation = float(preset["adjustment_saturation"])

	# Keep SculptedLevelBase's cached _level_env in sync if present.
	if "_level_env" in level_root:
		level_root.set("_level_env", env)

	# 4. Crisp 4-Split Cascaded Sun Shadows on primary DirectionalLight3D
	var sun_rot: Vector3 = preset["sun_rot_deg"]
	target_sun.light_color = preset["sun_color"]
	target_sun.light_energy = float(preset["sun_energy"])
	target_sun.rotation_degrees = sun_rot
	target_sun.shadow_enabled = true
	target_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	target_sun.directional_shadow_max_distance = 180.0
	target_sun.directional_shadow_split_1 = 0.08
	target_sun.directional_shadow_split_2 = 0.22
	target_sun.directional_shadow_split_3 = 0.50
	target_sun.directional_shadow_blend_splits = true
	target_sun.shadow_bias = 0.04
	target_sun.shadow_normal_bias = 1.4
	target_sun.shadow_blur = 1.15

	# 5. Soft Shadowless Opposite-Azimuth Sky Bounce Fill Light (scoped to level_root)
	var bounce_light := level_root.get_node_or_null(BOUNCE_LIGHT_NAME) as DirectionalLight3D
	if bounce_light == null:
		bounce_light = DirectionalLight3D.new()
		bounce_light.name = BOUNCE_LIGHT_NAME
		level_root.add_child(bounce_light)
	bounce_light.shadow_enabled = false
	bounce_light.light_color = preset["bounce_color"]
	bounce_light.light_energy = float(preset["bounce_energy"])
	bounce_light.rotation_degrees = Vector3(
		clampf(-absf(sun_rot.x) * 0.65, -45.0, -18.0),
		wrapf(sun_rot.y + 180.0, -180.0, 180.0),
		0.0
	)


static func _find_world_environment(level_root: Node3D) -> WorldEnvironment:
	var direct := level_root.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if direct != null:
		return direct
	for child in level_root.get_children():
		if child is WorldEnvironment:
			return child as WorldEnvironment
	var parent := level_root.get_parent()
	if parent != null:
		var sibling := parent.get_node_or_null("WorldEnvironment") as WorldEnvironment
		if sibling != null:
			return sibling
		for child in parent.get_children():
			if child is WorldEnvironment:
				return child as WorldEnvironment
	return null


static func _find_primary_sun(level_root: Node3D) -> DirectionalLight3D:
	var direct := level_root.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if direct != null and direct.name != BOUNCE_LIGHT_NAME:
		return direct
	for child in level_root.get_children():
		if child is DirectionalLight3D and child.name != BOUNCE_LIGHT_NAME:
			return child as DirectionalLight3D
	var parent := level_root.get_parent()
	if parent != null:
		var sibling := parent.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
		if sibling != null and sibling.name != BOUNCE_LIGHT_NAME:
			return sibling
		for child in parent.get_children():
			if child is DirectionalLight3D and child.name != BOUNCE_LIGHT_NAME:
				return child as DirectionalLight3D
	return null
