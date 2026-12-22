extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 9 — Mars: Olympus Mons
## Tallest Mountain in the Solar System — 640m of rusty terracotta Martian megaslope,
## geodesic hydroponic biodomes, spinning deep-space radar relays, solar-farm gates,
## floating Phobos & Deimos moons, and ROVR-9 the Googly-Eyed Mars Rover!

var _spinning_dishes: Array[Node3D] = []
var _beacon_orbs: Array[Node3D] = []
var _anim_time: float = 0.0


static func get_level_info() -> Dictionary:
	return {
		"id": "mars_olympus_mons",
		"name": "9. Mars: Olympus Mons",
		"subtitle": "Tallest Mountain in the Solar System — 640m of rusty Martian megaslope!",
		"mascot_name": "ROVR-9",
		"length_m": 640,
		"height_m": 225,
	}


func _build_level() -> void:
	_spinning_dishes.clear()
	_beacon_orbs.clear()

	build_long_hill({
		"length": 640.0,
		"height": 225.0,
		"half_width": 6.4,
		"friction": 0.85,
		"roughness": 0.89,
		"metallic": 0.04,
		"terrain_pattern": 0,
		"terrain_detail_scale": 0.48,
		"terrain_bump": 1.20,
		"terrain_accent": Color(0.46, 0.20, 0.11),
		"path_color": Color(0.44, 0.21, 0.13),
		"path_stripe_color": Color(0.70, 0.50, 0.38),
		"shoulder_color": Color(0.36, 0.15, 0.09),
		"slope_color": Color(0.32, 0.13, 0.08),
		"cliff_color": Color(0.19, 0.08, 0.06),
		"pad_color": Color(0.38, 0.19, 0.12),
		"summit_accent": Color(0.95, 0.74, 0.24),
		"mascot_accent": Color(0.22, 0.92, 1.0),
		"guard_curb_height": 0.38,
		"off_path_margin": 0.90,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "FELL OFF OLYMPUS MONS! LOST IN RED DUST!",
		"opening_sign": "WELCOME TO OLYMPUS MONS!\n640m OF RED DUST & PURE WILLPOWER!",
		"mascot_name": "ROVR-9",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — ARES LANDING ZONE",
				"sign_text": "ONE SMALL DRAG FOR MAN,\nONE GIANT LEG FOR MANKIND!",
				"mascot_quote": "BEEP BOOP! TELEMETRY CONFIRMS: 100% PURE MARTIAN DETERMINATION!",
				"cheer_quotes": [
					"BEEP BOOP! TELEMETRY CONFIRMS: 100% PURE MARTIAN DETERMINATION!",
					"KEEP MOVING UP 9. MARS: OLYMPUS MONS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"MY SIX WHEELS ARE ENVIOUS OF THAT ONE MEGA-LEG!"
				],
			},
			{
				"t": 0.32,
				"title": "32% — BIODOME ALPHA",
				"sign_text": "OLYMPUS MONS IS 3X EVEREST.\nGOOD THING YOU'RE BUILT DIFFERENT!",
				"mascot_quote": "WHIRR-CHIRP! MY SOLAR PANELS ARE CHARGED JUST WATCHING YOU CLIMB!",
				"cheer_quotes": [
					"WHIRR-CHIRP! MY SOLAR PANELS ARE CHARGED JUST WATCHING YOU CLIMB!",
					"KEEP MOVING UP 9. MARS: OLYMPUS MONS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE HYDROPONIC POTATOES INSIDE BIODOME ALPHA ARE ROOTING FOR YOU!"
				],
			},
			{
				"t": 0.5,
				"title": "50% — RED DUST HALFWAY",
				"sign_text": "HALFWAY UP THE SOLAR SYSTEM'S\nTALLEST MOUNTAIN!",
				"mascot_quote": "BEEP-YAY! 320 METERS LOGGED! EARTH MISSION CONTROL IS CHEERING!",
				"cheer_quotes": [
					"BEEP-YAY! 320 METERS LOGGED! EARTH MISSION CONTROL IS CHEERING!",
					"KEEP MOVING UP 9. MARS: OLYMPUS MONS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HOUSTON, WE HAVE A PROBLEM — THIS CLIMBER IS TOO UNSTOPPABLE!"
				],
			},
			{
				"t": 0.68,
				"title": "68% — RADAR RELAY RIDGE",
				"sign_text": "MARS GRAVITY WON'T SAVE YOU.\nPURE WILLPOWER WILL!",
				"mascot_quote": "SIGNAL STRENGTH 10/10! YOU'RE OUT-CLIMBING EVERY ROVER EVER BUILT!",
				"cheer_quotes": [
					"SIGNAL STRENGTH 10/10! YOU'RE OUT-CLIMBING EVERY ROVER EVER BUILT!",
					"KEEP MOVING UP 9. MARS: OLYMPUS MONS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"PINGING EARTH: STILL CLIMBING, STILL DRAGGING, ZERO REGRETS!"
				],
			},
			{
				"t": 0.85,
				"title": "85% — STRATOSPHERE RIM",
				"sign_text": "THE SKY IS TURNING TO STARS!\nFINAL MARTIAN PUSH!",
				"mascot_quote": "BEEP BOOP GO! ONLY ONE MORE RIDGE TO THE HIGHEST PEAK ON MARS!",
				"cheer_quotes": [
					"BEEP BOOP GO! ONLY ONE MORE RIDGE TO THE HIGHEST PEAK ON MARS!",
					"KEEP MOVING UP 9. MARS: OLYMPUS MONS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"PHOBOS AND DEIMOS HAVE FRONT-ROW SEATS FOR THIS SUMMIT!"
				],
			},
		],
		"summit_title": "OLYMPUS MONS APEX",
		"summit_sign_text": "HIGHEST PEAK IN SPACE!\n640m MARTIAN LEGEND!",
		"summit_mascot_quote": "BEEP-BOOP-HOORAY! MISSION ACCOMPLISHED — FIRST THIRD LEG ON MARS!",
		"boulder_ts": [0.27, 0.46, 0.665, 0.925],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.365, "t_end": 0.3908},
			{"t_start": 0.535, "t_end": 0.5561},
			{"t_start": 0.715, "t_end": 0.7408},
			{"t_start": 0.795, "t_end": 0.8208},
		],
		"cliff_steps": [
			{"t": 0.21, "height": 6.6},
			{"t": 0.64, "height": 6.8},
		],
	})


func _process(delta: float) -> void:
	_anim_time += delta
	for i in range(_spinning_dishes.size()):
		var dish := _spinning_dishes[i]
		if is_instance_valid(dish):
			var speed := 0.55 if (i % 2 == 0) else -0.42
			dish.rotate_y(delta * speed)

	for j in range(_beacon_orbs.size()):
		var orb := _beacon_orbs[j]
		if is_instance_valid(orb):
			var pulse := 1.0 + 0.14 * sin(_anim_time * 3.4 + float(j) * 1.1)
			orb.scale = Vector3(pulse, pulse, pulse)


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_09_mars_olympus_mons",
		"ground_mist_color": Color(0.30, 0.16, 0.11),
		"sky_top": Color(0.05, 0.04, 0.06),
		"sky_horizon": Color(0.44, 0.22, 0.14),
		"ground_bottom": Color(0.11, 0.05, 0.04),
		"ground_horizon": Color(0.30, 0.14, 0.09),
		"sky_energy": 0.44,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.22,
		"cloud_drift_speed": 0.0036,
		"cloud_lit_color": Color(0.84, 0.50, 0.34),
		"cloud_shadow_color": Color(0.22, 0.12, 0.10),
		"sun_azimuth_deg": 32.0,
		"sun_elevation_deg": 16.0,
		"sun_disc_color": Color(0.98, 0.72, 0.48),
		"sun_disc_size": 0.92,
		"sun_disc_intensity": 1.8,
		"mie_intensity": 0.24,
		"horizon_haze_color": Color(0.40, 0.20, 0.13),
		"horizon_haze_strength": 0.26,
		"ambient_sky_contrib": 0.50,
		"ambient_color": Color(0.24, 0.16, 0.14),
		"ambient_energy": 0.36,
		"tonemap_exposure": 0.88,
		"tonemap_white": 5.8,
		"ssao_enabled": true,
		"ssao_intensity": 2.15,
		"ssao_radius": 1.45,
		"fog_enabled": true,
		"fog_color": Color(0.34, 0.18, 0.12),
		"fog_light_energy": 0.78,
		"fog_density": 0.0017,
		"fog_depth_begin": 58.0,
		"fog_depth_end": 640.0,
		"fog_aerial": 0.38,
		"sun_color": Color(0.95, 0.62, 0.42),
		"sun_energy": 0.86,
		"sun_shadow_blur": 0.95,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-16.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.78,
		"glow_strength": 0.94,
		"glow_bloom": 0.32,
		"glow_hdr_threshold": 0.98,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.91,
		"adjustment_contrast": 1.20,
		"adjustment_saturation": 1.22,
	})


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.9) * 26.0 - sin(t * TAU * 0.65) * 12.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.16), 0.62)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	# ROVR-9 the Googly-Eyed Mars Rover:
	# Gold-foil rectangular chassis on 6 chunky dark wheels, sleek mast neck,
	# camera head with TWO huge goofy white-and-black googly eyes, waving blue
	# solar-panel arms, and a glowing cyan heart antenna. Feet/wheels at y = 0, facing +Z.
	var root := Node3D.new()
	root.name = "ROVR9Visual"

	var gold_foil_mat := make_mat(Color(0.95, 0.76, 0.24), 0.30, 0.78)
	var dark_wheel_mat := make_mat(Color(0.14, 0.15, 0.18), 0.86, 0.22)
	var strut_mat := make_mat(Color(0.32, 0.35, 0.40), 0.42, 0.68)
	var white_shell_mat := make_mat(Color(0.94, 0.95, 0.97), 0.38, 0.14)
	var solar_blue_mat := make_mat(Color(0.09, 0.26, 0.66), 0.22, 0.58, Color(0.08, 0.24, 0.65), 0.18)
	var eye_white_mat := make_mat(Color(0.99, 0.99, 1.0), 0.18, 0.0)
	var pupil_black_mat := make_mat(Color(0.04, 0.04, 0.06), 0.12, 0.1)
	var heart_glow := 1.65 + float(milestone_idx) * 0.32
	var cyan_heart_mat := make_mat(Color(0.28, 0.96, 1.0), 0.15, 0.1, Color(0.20, 0.94, 1.0), heart_glow)

	# 1-6. Six chunky dark rover wheels with torus treads resting cleanly on y = 0 (radius 0.22 -> center y = 0.22)
	var wheel_zs: Array[float] = [-0.44, 0.0, 0.44]
	for side_sign in [-1.0, 1.0]:
		for wz in wheel_zs:
			add_cylinder(
				root,
				Vector3(side_sign * 0.58, 0.22, wz),
				0.15,
				0.15,
				0.16,
				strut_mat,
				Vector3(0.0, 0.0, 90.0)
			)
			add_torus(
				root,
				Vector3(side_sign * 0.58, 0.22, wz),
				0.16,
				0.065,
				dark_wheel_mat,
				Vector3(0.0, 0.0, 90.0),
				"metal"
			)

	# 7-8. Beveled rocker-bogie suspension rails
	add_beveled_box(root, Vector3(-0.46, 0.36, 0.0), Vector3(0.10, 0.11, 1.02), strut_mat, Vector3.ZERO, 0.025, "metal")
	add_beveled_box(root, Vector3(0.46, 0.36, 0.0), Vector3(0.10, 0.11, 1.02), strut_mat, Vector3.ZERO, 0.025, "metal")

	# 9. Gold-foil beveled rover chassis body
	add_beveled_box(root, Vector3(0.0, 0.67, 0.0), Vector3(0.92, 0.48, 1.08), gold_foil_mat, Vector3.ZERO, 0.07, "metal")

	# 10. White thermal upper deck
	add_beveled_box(root, Vector3(0.0, 0.95, -0.02), Vector3(0.80, 0.09, 0.94), white_shell_mat, Vector3.ZERO, 0.025, "metal")

	# 11-12. Waving blue solar-panel arms (raised even higher at later milestones!)
	var wave_angle := 26.0 + float(milestone_idx % 3) * 8.0
	add_beveled_box(root, Vector3(-0.78, 0.89, 0.04), Vector3(0.66, 0.05, 0.44), solar_blue_mat, Vector3(10.0, 0.0, -wave_angle), 0.015, "metal")
	add_beveled_box(root, Vector3(0.78, 0.89, 0.04), Vector3(0.66, 0.05, 0.44), solar_blue_mat, Vector3(10.0, 0.0, wave_angle), 0.015, "metal")

	# 13. Sleek mast neck with torus collar
	add_cylinder(root, Vector3(0.0, 1.35, 0.22), 0.07, 0.095, 0.78, strut_mat)
	add_torus(root, Vector3(0.0, 1.06, 0.22), 0.12, 0.03, gold_foil_mat, Vector3.ZERO, "metal")

	# 14. White beveled camera head housing (centered at y = 1.82)
	add_beveled_box(root, Vector3(0.0, 1.82, 0.26), Vector3(0.76, 0.38, 0.34), white_shell_mat, Vector3.ZERO, 0.06, "metal")

	# 15-16. TWO huge goofy white googly eyeballs facing +Z
	add_sphere(root, Vector3(-0.19, 1.84, 0.46), 0.175, eye_white_mat, Vector3(1.0, 1.06, 0.60))
	add_sphere(root, Vector3(0.19, 1.84, 0.46), 0.175, eye_white_mat, Vector3(1.0, 1.06, 0.60))

	# 17-18. TWO delightfully mismatched goofy black pupils (slight quirky drift per milestone)
	var flip_gaze := 1.0 if (milestone_idx % 2 == 0) else -1.0
	add_sphere(root, Vector3(-0.16 + 0.03 * flip_gaze, 1.88, 0.56), 0.075, pupil_black_mat)
	add_sphere(root, Vector3(0.22 - 0.02 * flip_gaze, 1.79, 0.56), 0.088, pupil_black_mat)

	# 19. Cyan heart antenna stem
	add_cylinder(root, Vector3(0.0, 2.16, 0.16), 0.024, 0.032, 0.36, strut_mat)

	# 20-22. Glowing cyan heart topper (two lobes + inverted prism point)
	add_sphere(root, Vector3(-0.082, 2.42, 0.16), 0.105, cyan_heart_mat)
	add_sphere(root, Vector3(0.082, 2.42, 0.16), 0.105, cyan_heart_mat)
	add_prism(root, Vector3(0.0, 2.31, 0.16), Vector3(0.25, 0.18, 0.13), cyan_heart_mat, Vector3(0.0, 0.0, 180.0))

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var landmark := Node3D.new()
	landmark.name = "MarsLandmark_%d" % milestone_idx
	landmark.position = pos
	parent.add_child(landmark)

	var white_mat := make_mat(Color(0.93, 0.94, 0.96), 0.38, 0.16)
	var steel_mat := make_mat(Color(0.36, 0.39, 0.44), 0.42, 0.68)
	var orange_mat := make_mat(Color(0.94, 0.40, 0.14), 0.45, 0.12)
	var gold_mat := make_mat(Color(0.96, 0.76, 0.24), 0.26, 0.80)
	var solar_mat := make_mat(Color(0.08, 0.24, 0.62), 0.22, 0.58, Color(0.07, 0.22, 0.60), 0.16)
	var glass_mat := make_mat(Color(0.84, 0.94, 1.0), 0.14, 0.12, Color(0.45, 0.72, 0.92), 0.14, 0.40)
	var hydro_green_mat := make_mat(Color(0.24, 0.84, 0.38), 0.55, 0.0, Color(0.18, 0.90, 0.34), 1.05)
	var cyan_glow_mat := make_mat(Color(0.26, 0.94, 1.0), 0.18, 0.1, Color(0.20, 0.92, 1.0), 1.85)
	var red_beacon_mat := make_mat(Color(1.0, 0.24, 0.18), 0.2, 0.1, Color(1.0, 0.22, 0.14), 1.9)
	var regolith_base_mat := make_mat(Color(0.46, 0.19, 0.12), 0.92, 0.02)

	var pillar_x := path_half_width + 2.0 # 8.4m from center (> path_half_width + 1.0)

	match milestone_idx:
		1:
			# 15% — ARES LANDING ZONE: Twin Fluted Rocket-Thruster Gantry Towers + Curved Pressurized Arch
			for s in [-1.0, 1.0]:
				var px: float = s * pillar_x
				var gy := _local_ground_y(pos, px, 0.0)
				add_sculpted_rock(landmark, Vector3(px, gy + 0.35, 0.0), 1.85, regolith_base_mat, 11 + int(s > 0.0), Vector3(1.25, 0.75, 1.25), Vector3.ZERO, "rock")
				var col_bot := gy - 0.6
				var col_top := 8.5
				var col_h := maxf(4.0, col_top - col_bot)
				add_fluted_column(landmark, Vector3(px, (col_bot + col_top) * 0.5, 0.0), 0.82, col_h, white_mat, 10, Vector3.ZERO, "metal")
				add_torus(landmark, Vector3(px, 6.2, 0.0), 0.92, 0.20, orange_mat, Vector3.ZERO, "metal")
				add_torus(landmark, Vector3(px, 8.2, 0.0), 0.88, 0.16, steel_mat, Vector3.ZERO, "metal")
				add_cylinder(landmark, Vector3(px, 9.3, 0.0), 0.16, 0.68, 1.8, gold_mat)
				var orb := add_sphere(landmark, Vector3(px, 10.4, 0.0), 0.34, cyan_glow_mat)
				_beacon_orbs.append(orb)
			# Curved pressurized gantry arch overhead (springing at y = 7.9m, completely clear!)
			add_curved_arch(landmark, Vector3(0.0, 7.9, 0.0), pillar_x * 2.0, 3.1, 0.92, 1.35, white_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 7.9, 0.0), pillar_x * 2.0, 3.1, 0.36, 1.52, orange_mat, Vector3.ZERO, "metal")
			add_beveled_box(landmark, Vector3(0.0, 11.15, 0.0), Vector3(2.8, 0.95, 1.65), steel_mat, Vector3.ZERO, 0.14, "metal")

			# Mission Flag Monument on right flank (strictly grounded)
			var fx := pillar_x + 3.0
			var f_gy := _local_ground_y(pos, fx, -1.8)
			add_beveled_box(landmark, Vector3(fx, f_gy + 0.35, -1.8), Vector3(2.2, 1.8, 2.2), steel_mat, Vector3.ZERO, 0.18, "metal")
			add_fluted_column(landmark, Vector3(fx, f_gy + 5.2, -1.8), 0.14, 9.2, white_mat, 8, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(fx, f_gy + 1.3, -1.8), 0.42, 0.10, gold_mat, Vector3.ZERO, "metal")
			add_beveled_box(landmark, Vector3(fx + 1.7, f_gy + 8.4, -1.8), Vector3(3.2, 1.8, 0.14), solar_mat, Vector3.ZERO, 0.04, "metal")
			add_beveled_box(landmark, Vector3(fx + 1.7, f_gy + 8.4, -1.71), Vector3(1.1, 1.1, 0.10), orange_mat, Vector3.ZERO, 0.03, "metal")

		2:
			# 32% — BIODOME ALPHA: Ribbed Geodesic Martian Biodomes + Beveled Airlocks + Curved Habitat Arch
			var dome_l_x := -(path_half_width + 7.2)
			var dome_l_y := _local_ground_y(pos, dome_l_x, -1.0)
			add_fluted_column(landmark, Vector3(dome_l_x, dome_l_y - 1.2, -1.0), 5.8, 4.8, white_mat, 16, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(dome_l_x, dome_l_y + 1.15, -1.0), 5.65, 0.34, steel_mat, Vector3.ZERO, "metal")
			add_ornate_dome(landmark, Vector3(dome_l_x, dome_l_y + 1.1, -1.0), 5.35, 4.65, glass_mat, 16, "glass")
			add_torus(landmark, Vector3(dome_l_x, dome_l_y + 3.8, -1.0), 3.65, 0.14, white_mat, Vector3.ZERO, "metal")
			# Glowing hydroponic plant beds inside dome (beveled planters)
			add_beveled_box(landmark, Vector3(dome_l_x - 1.5, dome_l_y + 1.5, -1.0), Vector3(1.6, 0.85, 4.8), hydro_green_mat, Vector3.ZERO, 0.12, "foliage")
			add_beveled_box(landmark, Vector3(dome_l_x + 1.5, dome_l_y + 1.5, -1.0), Vector3(1.6, 0.85, 4.8), hydro_green_mat, Vector3.ZERO, 0.12, "foliage")
			# Pressurized beveled airlock chamber & docking rings stopping well outside the road (ends at x = -8.4)
			var lock_gy := _local_ground_y(pos, -9.6, -1.0)
			var lock_y := maxf(dome_l_y + 1.4, lock_gy + 1.0)
			add_beveled_box(landmark, Vector3(-9.6, lock_y, -1.0), Vector3(2.9, 2.2, 2.3), white_mat, Vector3.ZERO, 0.24, "metal")
			add_torus(landmark, Vector3(-8.2, lock_y, -1.0), 0.96, 0.16, orange_mat, Vector3(0.0, 0.0, 90.0), "metal")
			add_torus(landmark, Vector3(-10.8, lock_y, -1.0), 1.02, 0.18, steel_mat, Vector3(0.0, 0.0, 90.0), "metal")
			add_fluted_column(landmark, Vector3(-9.6, lock_gy + 0.1, -1.0), 0.52, 2.4, steel_mat, 8, Vector3.ZERO, "metal")

			# Sister ribbed mini-dome on right flank (strictly grounded)
			var dome_r_x := path_half_width + 6.4
			var dome_r_y := _local_ground_y(pos, dome_r_x, 0.8)
			add_fluted_column(landmark, Vector3(dome_r_x, dome_r_y - 1.1, 0.8), 3.8, 4.4, white_mat, 12, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(dome_r_x, dome_r_y + 1.05, 0.8), 3.65, 0.24, steel_mat, Vector3.ZERO, "metal")
			add_ornate_dome(landmark, Vector3(dome_r_x, dome_r_y + 1.0, 0.8), 3.45, 3.15, glass_mat, 12, "glass")
			add_sphere(landmark, Vector3(dome_r_x, dome_r_y + 1.5, 0.8), 1.8, hydro_green_mat, Vector3(1.0, 0.55, 1.0))

			# Clean white curved overhead habitat arch (springing at y = 8.0m)
			for s in [-1.0, 1.0]:
				var gy := _local_ground_y(pos, s * pillar_x, 0.0)
				var col_bot := gy - 0.8
				var col_top := 8.4
				add_fluted_column(landmark, Vector3(s * pillar_x, (col_bot + col_top) * 0.5, 0.0), 0.68, maxf(4.0, col_top - col_bot), white_mat, 10, Vector3.ZERO, "metal")
				add_torus(landmark, Vector3(s * pillar_x, 8.0, 0.0), 0.78, 0.14, steel_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 8.0, 0.0), pillar_x * 2.0, 2.9, 0.82, 1.15, white_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 8.15, 0.0), pillar_x * 1.92, 2.75, 0.28, 0.45, cyan_glow_mat, Vector3.ZERO, "metal")

		3:
			# 50% — RED DUST HALFWAY: Solar-Farm Energy Gate with Fluted Pylons & Curved Capacitor Arch
			for s in [-1.0, 1.0]:
				var px: float = s * (pillar_x + 0.4)
				var gy := _local_ground_y(pos, px, 0.0)
				var col_bot := gy - 0.8
				var col_top := 8.6
				add_fluted_column(landmark, Vector3(px, (col_bot + col_top) * 0.5, 0.0), 0.82, maxf(4.0, col_top - col_bot), steel_mat, 12, Vector3.ZERO, "metal")
				add_beveled_box(landmark, Vector3(px, 4.4, 0.0), Vector3(1.75, 2.6, 1.75), gold_mat, Vector3.ZERO, 0.22, "metal")
				add_torus(landmark, Vector3(px, 6.2, 0.0), 1.05, 0.14, cyan_glow_mat, Vector3.ZERO, "metal")
				# Sweeping beveled twin solar wing panels extending outward
				add_beveled_box(
					landmark,
					Vector3(px + s * 4.2, 5.2, 0.0),
					Vector3(7.4, 0.18, 3.8),
					solar_mat,
					Vector3(24.0, 0.0, s * 10.0),
					0.04,
					"metal"
				)
				add_beveled_box(
					landmark,
					Vector3(px + s * 4.2, 2.4, -2.6),
					Vector3(6.4, 0.18, 3.2),
					solar_mat,
					Vector3(28.0, 0.0, s * 6.0),
					0.04,
					"metal"
				)
				var orb := add_sphere(landmark, Vector3(px, 9.1, 0.0), 0.45, cyan_glow_mat)
				_beacon_orbs.append(orb)
			# High curved golden capacitor arch overhead (springing at y = 8.1m)
			add_curved_arch(landmark, Vector3(0.0, 8.1, 0.0), (pillar_x + 0.4) * 2.0, 3.2, 0.92, 1.25, gold_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 8.2, 0.0), (pillar_x + 0.4) * 1.94, 3.05, 0.30, 1.42, cyan_glow_mat, Vector3.ZERO, "metal")

		4:
			# 68% — RADAR RELAY RIDGE: Spinning Deep-Space Radar Dish Relay Station with Torus Dish Rim
			for s in [-1.0, 1.0]:
				var gy := _local_ground_y(pos, s * pillar_x, 0.0)
				var col_bot := gy - 0.8
				var col_top := 8.8
				add_fluted_column(landmark, Vector3(s * pillar_x, (col_bot + col_top) * 0.5, 0.0), 0.62, maxf(4.0, col_top - col_bot), steel_mat, 10, Vector3.ZERO, "metal")
				add_torus(landmark, Vector3(s * pillar_x, 8.2, 0.0), 0.78, 0.14, orange_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 8.2, 0.0), pillar_x * 2.0, 2.8, 0.78, 1.05, white_mat, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(0.0, 11.2, 0.0), 1.35, 0.16, red_beacon_mat, Vector3(90.0, 0.0, 0.0), "metal")

			# Giant spinning radar dish tower on right ridge (strictly grounded)
			var rx := path_half_width + 4.8
			var r_gy := _local_ground_y(pos, rx, -1.2)
			var r_top := maxf(7.6, r_gy + 8.5)
			var r_bot := r_gy - 1.2
			add_fluted_column(landmark, Vector3(rx, (r_bot + r_top) * 0.5, -1.2), 1.75, r_top - r_bot, white_mat, 14, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(rx, r_top - 2.2, -1.2), 1.82, 0.24, orange_mat, Vector3.ZERO, "metal")
			var dish_pivot := Node3D.new()
			dish_pivot.name = "SpinningRadarDish"
			dish_pivot.position = Vector3(rx, r_top, -1.2)
			landmark.add_child(dish_pivot)
			add_beveled_box(dish_pivot, Vector3(0.0, 0.45, 0.0), Vector3(1.3, 1.1, 1.3), steel_mat, Vector3.ZERO, 0.16, "metal")
			add_cylinder(dish_pivot, Vector3(0.0, 1.8, 0.55), 3.8, 1.1, 1.15, white_mat, Vector3(52.0, 0.0, 0.0))
			add_torus(dish_pivot, Vector3(0.0, 2.18, 1.02), 3.85, 0.22, steel_mat, Vector3(52.0, 0.0, 0.0), "metal")
			add_torus(dish_pivot, Vector3(0.0, 2.00, 0.80), 2.15, 0.12, orange_mat, Vector3(52.0, 0.0, 0.0), "metal")
			add_cylinder(dish_pivot, Vector3(0.0, 2.6, 1.75), 0.12, 0.16, 2.2, gold_mat, Vector3(52.0, 0.0, 0.0))
			var feed := add_sphere(dish_pivot, Vector3(0.0, 3.25, 2.6), 0.34, cyan_glow_mat)
			_beacon_orbs.append(feed)
			_spinning_dishes.append(dish_pivot)

			# Secondary fluted relay mast on left flank (strictly grounded)
			var lx := -(path_half_width + 3.8)
			var l_gy := _local_ground_y(pos, lx, 0.8)
			var l_top := maxf(10.2, l_gy + 10.5)
			var l_bot := l_gy - 1.0
			add_fluted_column(landmark, Vector3(lx, (l_bot + l_top) * 0.5, 0.8), 0.44, l_top - l_bot, white_mat, 10, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(lx, l_top - 1.4, 0.8), 0.95, 0.12, orange_mat, Vector3.ZERO, "metal")
			var top_red := add_sphere(landmark, Vector3(lx, l_top + 0.25, 0.8), 0.36, red_beacon_mat)
			_beacon_orbs.append(top_red)

		_:
			# 85% — STRATOSPHERE RIM: Fluted Orbital Beacon Gateway & Ribbed Observation Pod
			for s in [-1.0, 1.0]:
				var px: float = s * (pillar_x + 0.4)
				var gy := _local_ground_y(pos, px, 0.0)
				var col_bot := gy - 0.8
				var col_top := 10.8
				add_fluted_column(landmark, Vector3(px, (col_bot + col_top) * 0.5, 0.0), 0.92, maxf(5.0, col_top - col_bot), white_mat, 12, Vector3.ZERO, "metal")
				add_beveled_box(landmark, Vector3(px, 7.2, 0.0), Vector3(1.85, 1.4, 1.85), gold_mat, Vector3.ZERO, 0.22, "metal")
				add_torus(landmark, Vector3(px, 11.4, 0.0), 1.05, 0.14, cyan_glow_mat, Vector3.ZERO, "metal")
				add_cylinder(landmark, Vector3(px, 12.2, 0.0), 0.14, 0.42, 3.2, steel_mat)
				var spire_orb := add_sphere(landmark, Vector3(px, 14.0, 0.0), 0.42, cyan_glow_mat)
				_beacon_orbs.append(spire_orb)
			# Soaring curved orbital arch overhead (springing at y = 8.4m)
			add_curved_arch(landmark, Vector3(0.0, 8.4, 0.0), (pillar_x + 0.4) * 2.0, 3.6, 1.05, 1.45, white_mat, Vector3.ZERO, "metal")
			add_curved_arch(landmark, Vector3(0.0, 8.55, 0.0), (pillar_x + 0.4) * 1.94, 3.45, 0.34, 1.62, gold_mat, Vector3.ZERO, "metal")
			# Vertical orbital cyan beacon beam rising above the arch center + torus halo
			add_cylinder(landmark, Vector3(0.0, 18.2, 0.0), 0.28, 0.42, 13.0, cyan_glow_mat)
			add_torus(landmark, Vector3(0.0, 13.2, 0.0), 1.85, 0.18, gold_mat, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(0.0, 15.6, 0.0), 1.25, 0.14, cyan_glow_mat, Vector3.ZERO, "metal")

			# Pressurized stratosphere ribbed observation pod on left flank (strictly grounded)
			var pod_x := -(path_half_width + 6.0)
			var pod_gy := _local_ground_y(pos, pod_x, -1.2)
			add_fluted_column(landmark, Vector3(pod_x, pod_gy - 0.3, -1.2), 3.1, 4.2, steel_mat, 12, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(pod_x, pod_gy + 1.85, -1.2), 3.05, 0.22, white_mat, Vector3.ZERO, "metal")
			add_ornate_dome(landmark, Vector3(pod_x, pod_gy + 1.8, -1.2), 2.95, 2.75, glass_mat, 14, "glass")
			add_sphere(landmark, Vector3(pod_x, pod_gy + 2.2, -1.2), 1.4, hydro_green_mat, Vector3(1.0, 0.6, 1.0))


func _populate_level_scenery(parent: Node3D) -> void:
	# Shared StandardMaterial3D instances created ONCE for 240 FPS performance!
	var rust_rock_mat := make_mat(Color(0.56, 0.24, 0.15), 0.93, 0.02)
	var dark_mesa_mat := make_mat(Color(0.39, 0.15, 0.10), 0.95, 0.02)
	var ochre_band_mat := make_mat(Color(0.74, 0.37, 0.23), 0.90, 0.02)
	var white_hab_mat := make_mat(Color(0.93, 0.94, 0.96), 0.38, 0.16)
	var steel_mat := make_mat(Color(0.35, 0.38, 0.43), 0.42, 0.68)
	var gold_foil_mat := make_mat(Color(0.95, 0.74, 0.24), 0.28, 0.78)
	var orange_safety_mat := make_mat(Color(0.95, 0.42, 0.14), 0.42, 0.10)
	var solar_blue_mat := make_mat(Color(0.08, 0.25, 0.64), 0.22, 0.58, Color(0.07, 0.22, 0.60), 0.15)
	var dome_glass_mat := make_mat(Color(0.84, 0.94, 1.0), 0.14, 0.12, Color(0.42, 0.70, 0.90), 0.14, 0.40)
	var hydro_green_mat := make_mat(Color(0.24, 0.85, 0.38), 0.55, 0.0, Color(0.18, 0.90, 0.34), 1.05)
	var cyan_beacon_mat := make_mat(Color(0.24, 0.94, 1.0), 0.16, 0.1, Color(0.20, 0.92, 1.0), 1.8)
	var amber_beacon_mat := make_mat(Color(1.0, 0.64, 0.18), 0.20, 0.1, Color(1.0, 0.56, 0.12), 1.75)
	var moon_phobos_mat := make_mat(Color(0.66, 0.58, 0.54), 0.92, 0.0, Color(0.42, 0.34, 0.32), 0.28)
	var moon_deimos_mat := make_mat(Color(0.76, 0.70, 0.64), 0.88, 0.0, Color(0.46, 0.40, 0.36), 0.30)
	var star_mat := make_mat(Color(0.95, 0.97, 1.0), 0.1, 0.0, Color(0.92, 0.96, 1.0), 2.4)

	var safe_min_ox := path_half_width + 2.4 # 8.8m (safely >= path_half_width + 2.2)

	# Dense grounded Martian regolith rocks & iron-oxide spires via MultiMesh!
	scatter_grounded_details(parent, {
		"seed": 909,
		"rock_count": 220,
		"tuft_count": 140,
		"rock_color": Color(0.54, 0.24, 0.14),
		"tuft_color": Color(0.76, 0.38, 0.20),
	})

	# 1. Loop along the 640m Olympus Mons spine placing ~34 rich Martian scenery clusters
	var cluster_idx := 0
	var z := -24.0
	while z >= -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var prog := float(sp["progress"])

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		var near_milestone := false
		for mt in _milestone_ts:
			if absf(prog - mt) < 0.024:
				near_milestone = true
				break

		var side := 1.0 if (cluster_idx % 2 == 0) else -1.0

		if not in_void_scenery:
			# A. Roadside rover warning beacons safely outside the crater-rim curb (strictly grounded)
			var beacon_ox := safe_min_ox + 0.4
			var beacon_x := cx + side * beacon_ox
			var beacon_y := sample_surface_y(beacon_x, z)
			var beacon_pos := Vector3(beacon_x, beacon_y, z)
			add_fluted_column(parent, beacon_pos + Vector3(0.0, 1.05, 0.0), 0.20, 2.8, orange_safety_mat, 8, Vector3.ZERO, "metal")
			add_torus(parent, beacon_pos + Vector3(0.0, 1.75, 0.0), 0.25, 0.06, white_hab_mat, Vector3.ZERO, "metal")
			var strobe_mat := cyan_beacon_mat if (cluster_idx % 2 == 0) else amber_beacon_mat
			var strobe := add_sphere(parent, beacon_pos + Vector3(0.0, 2.55, 0.0), 0.22, strobe_mat)
			if cluster_idx % 3 == 0:
				_beacon_orbs.append(strobe)

			# B. Craggy sculpted Martian boulder outcrops on the opposite flank (each rock individually grounded!)
			var rock_side := -side
			var rock_ox := safe_min_ox + 2.6 + float(cluster_idx % 4) * 1.4
			var r1_x := cx + rock_side * rock_ox
			var r1_z := z + 2.0
			var r1_y := sample_surface_y(r1_x, r1_z)
			add_sculpted_rock(parent, Vector3(r1_x, r1_y + 0.42, r1_z), 1.65, rust_rock_mat, cluster_idx + 1, Vector3(1.32, 0.78, 1.12), Vector3(0.0, float(cluster_idx * 41 % 360), 0.0), "rock")
			var r2_x := r1_x + rock_side * 1.9
			var r2_z := r1_z - 1.4
			var r2_y := sample_surface_y(r2_x, r2_z)
			add_sculpted_rock(parent, Vector3(r2_x, r2_y + 0.30, r2_z), 1.18, dark_mesa_mat, cluster_idx + 5, Vector3(1.18, 0.88, 1.24), Vector3(0.0, float(cluster_idx * 67 % 360), 0.0), "rock")
			var r3_x := r1_x - rock_side * 1.1
			var r3_z := r1_z + 1.5
			var r3_y := sample_surface_y(r3_x, r3_z)
			add_sculpted_rock(
				parent,
				Vector3(r3_x, r3_y + 0.28, r3_z),
				1.05,
				ochre_band_mat,
				cluster_idx + 9,
				Vector3(1.12, 0.92, 0.96),
				Vector3(8.0, float(cluster_idx * 37 % 180), -10.0),
				"rock"
			)

			# C. Craggy layered Martian mesas rising out of the outer canyon flanks (strictly grounded)
			if cluster_idx % 2 == 0:
				var mesa_side := side if (cluster_idx % 4 == 0) else -side
				var mesa_ox := path_half_width + 18.0 + float(cluster_idx % 3) * 5.5
				var mesa_x := cx + mesa_side * mesa_ox
				var mesa_z := z - 3.0
				var mesa_y := sample_surface_y(mesa_x, mesa_z)
				var mesa_h := 11.0 + float(cluster_idx % 4) * 4.5
				var mesa_w := 10.5 + float(cluster_idx % 3) * 3.8
				var mp := Vector3(mesa_x, mesa_y, mesa_z)
				var mesa_yaw := float(cluster_idx * 53 % 360)
				add_sculpted_rock(parent, mp + Vector3(0.0, mesa_h * 0.22 - 2.5, 0.0), mesa_w, dark_mesa_mat, cluster_idx + 2, Vector3(1.15, (mesa_h * 0.65 + 6.0) / mesa_w, 1.02), Vector3(0.0, mesa_yaw, 0.0), "rock")
				add_sculpted_rock(parent, mp + Vector3(0.0, mesa_h * 0.64, 0.0), mesa_w * 0.72, ochre_band_mat, cluster_idx + 6, Vector3(1.08, (mesa_h * 0.34) / (mesa_w * 0.72), 0.98), Vector3(0.0, mesa_yaw + 35.0, 0.0), "rock")
				add_sculpted_rock(parent, mp + Vector3(0.0, mesa_h * 0.90, 0.0), mesa_w * 0.56, rust_rock_mat, cluster_idx + 10, Vector3(1.05, 0.38, 0.96), Vector3(0.0, mesa_yaw + 70.0, 0.0), "rock")

			# D. Periodic Mars colony props (skipped right on milestone terraces to avoid crowding; all grounded!)
			if not near_milestone:
				var prop_kind := cluster_idx % 4
				if prop_kind == 0:
					# Angled beveled blue solar-panel array
					var sol_ox := safe_min_ox + 3.4
					var sol_x := cx + side * sol_ox
					var sol_z := z - 2.0
					var sol_y := sample_surface_y(sol_x, sol_z)
					var sp_pos := Vector3(sol_x, sol_y, sol_z)
					add_fluted_column(parent, sp_pos + Vector3(0.0, 0.95, 0.0), 0.28, 3.6, steel_mat, 8, Vector3.ZERO, "metal")
					add_beveled_box(parent, sp_pos + Vector3(0.0, 2.75, 0.0), Vector3(4.6, 0.16, 2.8), solar_blue_mat, Vector3(26.0, -side * 18.0, 0.0), 0.04, "metal")
					add_beveled_box(parent, sp_pos + Vector3(0.0, 2.65, 0.0), Vector3(4.8, 0.10, 0.18), white_hab_mat, Vector3(26.0, -side * 18.0, 0.0), 0.025, "metal")
				elif prop_kind == 1:
					# Ribbed geodesic biodome habitat with beveled airlock & glowing hydroponic interior
					var dom_ox := safe_min_ox + 5.8
					var dom_x := cx + side * dom_ox
					var dom_z := z - 1.5
					var dom_y := sample_surface_y(dom_x, dom_z)
					var dp := Vector3(dom_x, dom_y, dom_z)
					add_fluted_column(parent, dp + Vector3(0.0, -1.1, 0.0), 3.85, 4.4, white_hab_mat, 14, Vector3.ZERO, "metal")
					add_torus(parent, dp + Vector3(0.0, 1.05, 0.0), 3.70, 0.22, steel_mat, Vector3.ZERO, "metal")
					add_ornate_dome(parent, dp + Vector3(0.0, 1.0, 0.0), 3.45, 3.05, dome_glass_mat, 12, "glass")
					add_beveled_box(parent, dp + Vector3(0.0, 1.35, 0.0), Vector3(2.8, 0.72, 1.9), hydro_green_mat, Vector3.ZERO, 0.10, "foliage")
					add_beveled_box(parent, dp + Vector3(-side * 3.45, 1.15, 0.0), Vector3(1.5, 1.75, 1.65), white_hab_mat, Vector3.ZERO, 0.18, "metal")
					add_torus(parent, dp + Vector3(-side * 4.2, 1.15, 0.0), 0.65, 0.11, orange_safety_mat, Vector3(0.0, 0.0, 90.0), "metal")
				elif prop_kind == 2:
					# White space-comm radar dish station with torus dish rim
					var com_ox := safe_min_ox + 4.4
					var com_x := cx + side * com_ox
					var com_y := sample_surface_y(com_x, z)
					var cp := Vector3(com_x, com_y, z)
					add_fluted_column(parent, cp + Vector3(0.0, 1.9, 0.0), 0.56, 6.2, white_hab_mat, 10, Vector3.ZERO, "metal")
					var mini_dish := Node3D.new()
					mini_dish.position = cp + Vector3(0.0, 5.0, 0.0)
					parent.add_child(mini_dish)
					add_cylinder(mini_dish, Vector3(0.0, 0.7, 0.35), 2.1, 0.55, 0.68, white_hab_mat, Vector3(48.0, 0.0, 0.0))
					add_torus(mini_dish, Vector3(0.0, 0.94, 0.62), 2.12, 0.14, steel_mat, Vector3(48.0, 0.0, 0.0), "metal")
					add_cylinder(mini_dish, Vector3(0.0, 1.25, 1.05), 0.08, 0.10, 1.3, gold_foil_mat, Vector3(48.0, 0.0, 0.0))
					_spinning_dishes.append(mini_dish)
				else:
					# Beveled gold-foil rover supply crate / weather mast with torus ring
					var sup_ox := safe_min_ox + 3.0
					var sup_x := cx + side * sup_ox
					var sup_z := z - 1.0
					var sup_y := sample_surface_y(sup_x, sup_z)
					var wp := Vector3(sup_x, sup_y, sup_z)
					add_beveled_box(parent, wp + Vector3(0.0, 0.75, 0.0), Vector3(1.8, 2.3, 1.8), gold_foil_mat, Vector3.ZERO, 0.20, "metal")
					add_cylinder(parent, wp + Vector3(0.0, 3.3, 0.0), 0.08, 0.12, 3.4, steel_mat)
					add_torus(parent, wp + Vector3(0.0, 4.35, 0.0), 0.48, 0.07, orange_safety_mat, Vector3.ZERO, "metal")
					add_sphere(parent, wp + Vector3(0.0, 5.1, 0.0), 0.24, cyan_beacon_mat)

		cluster_idx += 1
		z -= 18.5

	# 2. Grand distant sculpted Martian shield-volcano vistas & caldera mesas flanking the upper sky (grounded)
	var vista_zs: Array[float] = [-110.0, -250.0, -395.0, -540.0]
	for v_idx in range(vista_zs.size()):
		var vz := vista_zs[v_idx]
		var vsp := sample_spine(vz)
		var vcx := float(vsp["x"])
		var v_side := 1.0 if (v_idx % 2 == 0) else -1.0
		var vx := vcx + v_side * 68.0
		var vy := sample_surface_y(vx, vz)
		var vp := Vector3(vx, vy, vz)
		add_sculpted_rock(parent, vp + Vector3(0.0, 10.0, 0.0), 30.0, dark_mesa_mat, v_idx * 3 + 1, Vector3(1.18, 0.92, 1.08), Vector3(0.0, float(v_idx * 65), 0.0), "rock")
		add_sculpted_rock(parent, vp + Vector3(0.0, 32.0, 0.0), 21.0, ochre_band_mat, v_idx * 3 + 4, Vector3(1.08, 0.56, 1.02), Vector3(0.0, float(v_idx * 45 + 25), 0.0), "rock")
		add_sculpted_rock(parent, vp + Vector3(0.0, 42.0, 0.0), 15.5, rust_rock_mat, v_idx * 3 + 7, Vector3(1.04, 0.34, 0.96), Vector3(0.0, float(v_idx * 30), 0.0), "rock")

	# 3. Craggy floating Phobos & Deimos asteroid-moons high in the Martian sky!
	var phobos_pos := Vector3(_summit_pos.x - 95.0, _summit_pos.y + 135.0, _summit_pos.z - 120.0)
	add_sculpted_rock(parent, phobos_pos, 18.5, moon_phobos_mat, 7, Vector3(1.26, 0.90, 1.06), Vector3(12.0, 28.0, -8.0), "rock")
	add_torus(parent, phobos_pos + Vector3(8.5, 3.2, 13.5), 4.6, 0.95, dark_mesa_mat, Vector3(68.0, 24.0, 0.0), "rock")

	var deimos_pos := Vector3(_summit_pos.x + 118.0, _summit_pos.y + 165.0, _summit_pos.z - 175.0)
	add_sculpted_rock(parent, deimos_pos, 10.8, moon_deimos_mat, 3, Vector3(1.18, 0.86, 0.95), Vector3(-10.0, 42.0, 14.0), "rock")

	# High-altitude stratosphere stars twinkling above Olympus Mons Apex
	var star_offsets: Array[Vector3] = [
		Vector3(-110.0, 185.0, -90.0),
		Vector3(-55.0, 210.0, -140.0),
		Vector3(18.0, 225.0, -160.0),
		Vector3(78.0, 198.0, -120.0),
		Vector3(135.0, 182.0, -85.0),
		Vector3(-150.0, 170.0, -155.0),
		Vector3(-12.0, 240.0, -210.0),
		Vector3(56.0, 232.0, -195.0),
	]
	for s_off in star_offsets:
		add_sphere(parent, _summit_pos + s_off, 1.35, star_mat)

	# 4. Summit Fluted Orbital Beacon & Grand Mars Flag Enhancements (safely seated ON the summit pad)
	var beacon_base := _summit_pos + Vector3(0.0, 0.0, -15.8)
	add_fluted_column(parent, beacon_base + Vector3(0.0, 1.4, 0.0), 2.8, 3.2, white_hab_mat, 14, Vector3.ZERO, "metal")
	add_fluted_column(parent, beacon_base + Vector3(0.0, 6.4, 0.0), 1.05, 8.2, gold_foil_mat, 12, Vector3.ZERO, "metal")
	add_torus(parent, beacon_base + Vector3(0.0, 3.4, 0.0), 2.55, 0.24, orange_safety_mat, Vector3.ZERO, "metal")
	add_torus(parent, beacon_base + Vector3(0.0, 10.8, 0.0), 2.15, 0.22, cyan_beacon_mat, Vector3(18.0, 0.0, 0.0), "metal")
	add_cylinder(parent, beacon_base + Vector3(0.0, 24.0, 0.0), 0.36, 0.52, 28.0, cyan_beacon_mat)
	var apex_orb := add_sphere(parent, beacon_base + Vector3(0.0, 10.8, 0.0), 1.05, cyan_beacon_mat)
	_beacon_orbs.append(apex_orb)

	# Flanking solar wings seated solidly on the SummitPad (within pad_half_width = 9.4m)
	for s in [-1.0, 1.0]:
		var wing_pos := _summit_pos + Vector3(s * 8.2, 0.0, -14.0)
		add_fluted_column(parent, wing_pos + Vector3(0.0, 1.8, 0.0), 0.44, 4.4, steel_mat, 10, Vector3.ZERO, "metal")
		add_beveled_box(parent, wing_pos + Vector3(s * 2.0, 4.2, 0.0), Vector3(5.6, 0.2, 2.8), solar_blue_mat, Vector3(18.0, 0.0, s * 14.0), 0.05, "metal")


func _resolve_spaced_z(target_z: float, placed_zs: Array[float], min_gap: float) -> float:
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	var cand := _nudge_z_outside_chasms(clampf(target_z, z_min, z_max), 6.0)
	for step in range(28):
		var ok := true
		for ez in placed_zs:
			if absf(cand - ez) < min_gap:
				ok = false
				break
		if ok:
			return cand
		var dir := 1.0 if (step % 2 == 0) else -1.0
		var mag := float((step >> 1) + 1) * 2.4
		cand = _nudge_z_outside_chasms(clampf(target_z + dir * mag, z_min, z_max), 6.0)
	return cand


func _nudge_z_outside_chasms(z: float, margin: float = 6.0) -> float:
	var cand := nudge_z_clear_of_chasms(z, margin)
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	cand = clampf(cand, z_min, z_max)
	# Also keep obstacles/enemies cleanly off sheer cliff faces & elevator/wheel terraces!
	for cs in _cliff_steps:
		var c_z := Z_START - float(cs["t"]) * total_length
		var lo := c_z - 9.0
		var hi := c_z + 9.0
		if cand >= lo and cand <= hi:
			cand = (hi + 1.0) if (absf(hi - cand) <= absf(cand - lo) and hi + 1.0 <= z_max) else maxf(z_min, lo - 1.0)
	return cand


func _populate_level_hazards(parent: Node3D) -> void:
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9009
	var placed_obstacle_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

	# --- Cycle 5 Act III (OLD-AGE) Martian Crater Gauntlet Set-Pieces ---
	# A. 3 Pressurized Airlock Bulkheads (Martian steel/orange) paired with ED Pill sprints
	var bulkhead_specs: Array[Dictionary] = [
		{"t": 0.11, "pill_dz": 11.0, "pill_ox": 0.0, "h": 3.9, "w_mult": 1.84, "sign": "PRESSURIZED AIRLOCK BULKHEAD!\nPOP AN ED PILL & SPRINT-SMASH!"},
		{"t": 0.44, "pill_dz": 12.5, "pill_ox": -1.4, "h": 4.1, "w_mult": 1.86, "sign": "AIRLOCK SECTOR 4!\nED PILL SPRINT TO BREACH!"},
		{"t": 0.775, "pill_dz": 12.5, "pill_ox": 1.4, "h": 4.2, "w_mult": 1.88, "sign": "CALDERA PRESSURE BULKHEAD!\nFULL-SPEED LEG BREACH!"},
	]
	var martian_steel_col := Color(0.32, 0.36, 0.42)
	var martian_orange_crack := Color(1.0, 0.46, 0.12)
	for b_idx in range(bulkhead_specs.size()):
		var spec: Dictionary = bulkhead_specs[b_idx]
		var wz := _nudge_z_outside_chasms(Z_START - float(spec["t"]) * total_length, 6.0)
		var wsp := sample_spine(wz)
		var whw := float(wsp["half_width"])
		var wcx := float(wsp["x"])
		var wcy := sample_surface_y(wcx, wz)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wcx, wcy, wz),
			whw * float(spec["w_mult"]),
			float(spec["h"]),
			martian_steel_col,
			martian_orange_crack,
			_player_node
		)
		if is_instance_valid(wall):
			_terrain_toys.append(wall)
		placed_obstacle_zs.append(wz)
		# ED Pill positioned ahead for a full-momentum low-gravity Martian sprint-smash
		var pill_z := _nudge_z_outside_chasms(wz + float(spec["pill_dz"]), 6.0)
		spawn_ed_pill(pill_z, float(spec["pill_ox"]), 1.80, 18.0)
		placed_obstacle_zs.append(pill_z)
		var sign_z := _nudge_z_outside_chasms(pill_z + 4.5, 6.0)
		var ssp := sample_spine(sign_z)
		var sign_side := 1.0 if (b_idx % 2 == 0) else -1.0
		var sign_x := float(ssp["x"]) + sign_side * (float(ssp["half_width"]) - 0.8)
		spawn_sign(_props_root, Vector3(sign_x, sample_surface_y(sign_x, sign_z), sign_z), str(spec["sign"]), -sign_side * 22.0)

	# B. Dust-Devil Thermal Vault Chain (low-gravity updraft bounce chains!)
	var chain_ts: Array[float] = [0.25, 0.272, 0.294, 0.47, 0.575, 0.665]
	var chain_start_z := _nudge_z_outside_chasms(Z_START - 0.25 * total_length, 6.0)
	var chain_pill_z := _nudge_z_outside_chasms(chain_start_z + 9.5, 6.0)
	spawn_ed_pill(chain_pill_z, 0.0, 1.76, 18.0)
	placed_obstacle_zs.append(chain_pill_z)
	var chain_sign_z := _nudge_z_outside_chasms(chain_start_z + 14.0, 6.0)
	var csp := sample_spine(chain_sign_z)
	var cx_sign := float(csp["x"]) - (float(csp["half_width"]) - 0.8)
	spawn_sign(
		_props_root,
		Vector3(cx_sign, sample_surface_y(cx_sign, chain_sign_z), chain_sign_z),
		"DUST-DEVIL THERMAL VAULT!\nRIDE THE LOW-G UPDRAFT CHAIN!",
		22.0
	)
	for c_idx in range(chain_ts.size()):
		var cz := _nudge_z_outside_chasms(Z_START - chain_ts[c_idx] * total_length, 6.0)
		placed_obstacle_zs.append(cz)
		var c_ox := (-1.1 if (c_idx % 2 == 0) else 1.1) if c_idx < 3 else 0.0
		spawn_themed_obstacle(cz, c_ox, _create_thermal_vault_visual(c_idx), {
			"kind": 2,
			"burst_interval": 2.25,
			"zone_radius": 2.8,
			"knock_impulse": 27.5 + float(c_idx % 3) * 1.5,
			"no_difficulty_scale": true,
		})

	# C. Narrow Canyon Rover Squeeze (t = 0.60) preceded by a Wank It pickup!
	var squeeze_z := _nudge_z_outside_chasms(Z_START - 0.60 * total_length, 12.5)
	var wank_z := _nudge_z_outside_chasms(squeeze_z + 13.5, 6.0)
	spawn_wank_it(wank_z, 0.0, 0.46, 16.0)
	placed_obstacle_zs.append(wank_z)
	var sq_sign_z := _nudge_z_outside_chasms(wank_z + 4.5, 6.0)
	var sq_sp := sample_spine(sq_sign_z)
	var sq_sign_x := float(sq_sp["x"]) + (float(sq_sp["half_width"]) - 0.8)
	spawn_sign(
		_props_root,
		Vector3(sq_sign_x, sample_surface_y(sq_sign_x, sq_sign_z), sq_sign_z),
		"CANYON ROVER SQUEEZE!\nWANK IT TO SHRINK PAST THE WRECKAGE!",
		-22.0
	)
	_build_canyon_rover_squeeze(_hazards_root, squeeze_z, placed_obstacle_zs)

	# 1. 18 Martian Dust-Spiders (skitter, latch & spray red liquid, progressively denser!)
	var spider_ts := progressive_ts(18, 0.05, 0.94, 1.65, 9011)
	for i in range(spider_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - spider_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.35, x_max)
		spawn_themed_biter(z, x_off, _create_martian_spider_visual(), {
			"name": "Martian Dust-Spider",
			"patrol_radius": 3.8,
			"move_speed": 4.1 + float(i % 3) * 0.16,
			"detect_radius": 8.0,
			"latch_duration": 1.85,
			"tug_force": 38.0,
			"hit_radius": 0.95,
		})

	# 2. 9 Rogue NASA Mars Rovers patrolling across the canyon with blinking red laser cameras!
	var rover_ts := progressive_ts(9, 0.16, 0.94, 1.85, 9022)
	for j in range(rover_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - rover_ts[j] * total_length, 6.0)
		var side := 1.0 if (j % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_rogue_rover_visual(), {
			"name": "Rogue NASA Rover",
			"patrol_radius": 4.6,
			"move_speed": 3.0 + float(j % 3) * 0.16,
			"knockback_impulse": 21.0,
			"hit_radius": 1.55,
			"cooldown": 2.4,
		})

	# 3. 12 Swirling Martian Dust Devils launching climbers sky-high (GEYSER_BOUNCE, kind = 2)!
	var devil_ts := progressive_ts(12, 0.07, 0.93, 1.7, 9033)
	for k in range(devil_ts.size()):
		var z := _resolve_spaced_z(Z_START - devil_ts[k] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var push_sign := 1.0 if (k % 2 == 0) else -1.0
		var x_off := -push_sign * rng.randf_range(x_max * 0.20, x_max * 0.80)
		spawn_themed_obstacle(z, x_off, _create_dust_devil_visual(), {
			"kind": 2,
			"burst_interval": 2.2 + float(k % 3) * 0.2,
			"zone_radius": 2.9,
			"knock_impulse": 28.0 + float(k % 4) * 2.0,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 4. 11 Pressurized Martian Steam/CO2 Vents (GEYSER_BOUNCE, kind = 2) erupting periodically!
	var vent_ts := progressive_ts(11, 0.07, 0.93, 1.7, 9044)
	for v in range(vent_ts.size()):
		var z := _resolve_spaced_z(Z_START - vent_ts[v] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := -1.0 if (v % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.20, x_max * 0.85)
		spawn_themed_obstacle(z, x_off, _create_co2_vent_visual(), {
			"kind": 2,
			"burst_interval": 2.9,
			"zone_radius": 2.3,
			"knock_impulse": 17.5,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 5. Pair 4 extra Martian Dust-Spiders guarding upper obstacles (t > 0.6)
	var guard_count := 0
	for idx in range(upper_obstacle_anchors.size()):
		if idx % 3 != 0 or guard_count >= 4:
			continue
		var anchor: Dictionary = upper_obstacle_anchors[idx]
		var gz := _nudge_z_outside_chasms(float(anchor["z"]) + (2.6 if (guard_count % 2 == 0) else -2.6), 6.0)
		var gx := -signf(float(anchor["x"]) if absf(float(anchor["x"])) > 0.1 else 1.0) * rng.randf_range(x_max * 0.55, x_max)
		spawn_themed_biter(gz, gx, _create_martian_spider_visual(), {
			"name": "Martian Dust-Spider",
			"patrol_radius": 3.8,
			"move_speed": 4.3,
			"detect_radius": 8.4,
			"latch_duration": 1.9,
			"tug_force": 39.0,
			"hit_radius": 0.95,
		})
		guard_count += 1

	# 6. Escalating Martian Patrol Pressure near the Caldera Rim (t = 0.86..0.94)
	spawn_ed_pill(_nudge_z_outside_chasms(Z_START - 0.87 * total_length, 6.0), 0.0, 1.82, 18.0)
	var rim_rover_ts: Array[float] = [0.875, 0.915, 0.935]
	for r_idx in range(rim_rover_ts.size()):
		var rz := _nudge_z_outside_chasms(Z_START - rim_rover_ts[r_idx] * total_length, 6.0)
		var r_side := 1.0 if (r_idx % 2 == 0) else -1.0
		spawn_themed_patrol(rz, r_side * x_max * 0.45, _create_rogue_rover_visual(), {
			"name": "Caldera Rim Rover",
			"patrol_radius": 5.0,
			"move_speed": 3.8 + float(r_idx) * 0.32,
			"knockback_impulse": 24.5,
			"hit_radius": 1.6,
			"cooldown": 1.85,
		})
	var rim_spider_ts: Array[float] = [0.905, 0.928]
	for s_idx in range(rim_spider_ts.size()):
		var sz := _nudge_z_outside_chasms(Z_START - rim_spider_ts[s_idx] * total_length, 6.0)
		var s_side := -1.0 if (s_idx % 2 == 0) else 1.0
		spawn_themed_biter(sz, s_side * x_max * 0.65, _create_martian_spider_visual(), {
			"name": "Caldera Dust-Spider",
			"patrol_radius": 4.2,
			"move_speed": 4.6,
			"detect_radius": 8.8,
			"latch_duration": 1.9,
			"tug_force": 40.0,
			"hit_radius": 0.95,
		})

	_build_mars_platformer_challenges(parent)


func _build_mars_platformer_challenges(parent: Node3D) -> void:
	## All 7 Act III (Old-Early) Mars Olympus Mons platformer set-pieces built directly
	## into 2 REAL sheer vertical cliff steps (t=0.21, t=0.64) and 4 TRUE carved void
	## gaps (t=0.365..0.3908, 0.535..0.5561, 0.715..0.7408, 0.795..0.8208) plus an
	## overhead swinging Solar-Array pendulum on a grounded steel gantry (t=0.89).
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.21, +6.6m) — Orbital Cargo Vertical Elevator!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.21 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.2, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.5, -1.0, "SHEER MARTIAN SCARP!\nRIDE THE ORBITAL CARGO ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("mars", elev_deck_size),
		{
			"name": "MarsCargoElevator",
			"speed": 2.0,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.365..0.3908, ~16.5m) — 2-Deck Lateral Hover-Rover Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.365 * total_length
	var vg1_z_end := Z_START - 0.3908 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "VALLES CANYON CHASM!\nHOP THE LATERAL HOVER-ROVER SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("mars", shut_size),
		{
			"name": "MarsHoverShuttle_1",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 0.0,
		}
	))

	var shut2_z := lerpf(vg1_z_start, vg1_z_end, 0.68)
	var shut2_sp := sample_spine(shut2_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut2_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.68) + 0.12, shut2_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("mars", shut_size),
		{
			"name": "MarsHoverShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.535..0.5561, ~13.5m) — Weight-Reactive Martian Truss Seesaw Bridge!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.535 * total_length
	var vg2_z_end := Z_START - 0.5561 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var seesaw_size := Vector3(5.0, 0.55, 13.8)
	place_plat_sign.call(vg2_z_start + 5.0, -1.0, "MARTIAN TRUSS SEESAW!\nBALANCE YOUR WEIGHT ACROSS THE CANYON!")

	register_moving_platform(MovingPlatformKit.spawn_seesaw(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), (vg2_y_start + vg2_y_end) * 0.5 + 0.12, vg2_mid_z),
		seesaw_size,
		PlatformThemeFactory.make_deck_visual("mars", seesaw_size),
		{
			"name": "MarsTrussSeesawBridge",
			"tilt_axis": "x",
			"max_tilt_deg": 14.0,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.64, +6.8m) — Vertical Orbital Ferris-Wheel Orbiter + Backup Spring-Pad!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.64 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	var wheel_deck := Vector3(4.8, 0.55, 4.4)
	place_plat_sign.call(cs2_bot_z + 4.8, 1.0, "ORBITAL FERRIS-WHEEL LIFT!\nRIDE THE WHEEL UP (OR SPRING-PAD RIGHT)!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(cs2_x - 0.8, cs2_bot_y + 4.55, cs2_z + 1.4),
		4.3,
		4,
		wheel_deck,
		func() -> Node3D: return PlatformThemeFactory.make_deck_visual("mars", wheel_deck),
		{
			"name": "MarsOrbitalFerrisWheel",
			"vertical_wheel": true,
			"wheel_plane_yz": true,
			"speed": 0.65,
		}
	))

	register_moving_platform(MovingPlatformKit.spawn_spring_pad(
		_hazards_root,
		Vector3(cs2_x + 3.2, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
		2.2,
		Vector3(0.0, 22.5, -11.5),
		PlatformThemeFactory.make_spring_pad_visual("mars", 2.2),
		{
			"name": "MarsBackupCliffSpringPad",
			"callout": "LOW-G REPULSOR LAUNCH!",
			"cooldown": 0.55,
		}
	))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.715..0.7408, ~16.5m) — 2 Living Mars-Drone NPC-Carried Platforms!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.715 * total_length
	var vg3_z_end := Z_START - 0.7408 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var drone_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg3_z_start + 5.2, -1.0, "ION-DRONE CHASM!\nHOP ABOARD THE PATROLLING MARS DRONES!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg3_z_start, vg3_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg3_y_start, vg3_y_end, frac) + 0.12, cz),
			2.8,
			drone_deck,
			PlatformThemeFactory.make_npc_carrier_visual("mars", drone_deck),
			{
				"name": "MarsDroneCarrier_%d" % (c_i + 1),
				"speed": 1.50,
				"pause_sec": 0.78,
				"phase": 0.0 if c_i == 0 else 4.5,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.795..0.8208, ~16.5m) — 3-Tile Crumbling Red-Basalt Sprint!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.795 * total_length
	var vg4_z_end := Z_START - 0.8208 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var crumble_size := Vector3(5.0, 0.55, 4.6)
	var crumble_fracs: Array[float] = [0.22, 0.50, 0.78]
	var crumble_x_offs: Array[float] = [-0.8, 0.8, -0.3]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "CRUMBLING BASALT CHASM!\nDON'T STOP — SPRINT ACROSS BEFORE THEY DROP!")

	for c_idx in range(crumble_fracs.size()):
		var frac := crumble_fracs[c_idx]
		var cz := lerpf(vg4_z_start, vg4_z_end, frac)
		var csp := sample_spine(cz)
		var cx := float(csp["x"]) + crumble_x_offs[c_idx]
		var cy := lerpf(vg4_y_start, vg4_y_end, frac) + 0.12
		register_moving_platform(MovingPlatformKit.spawn_crumbling_tile(
			_hazards_root,
			Vector3(cx, cy, cz),
			crumble_size,
			PlatformThemeFactory.make_deck_visual("mars", crumble_size),
			{
				"name": "MarsCrumblingBasalt_%d" % (c_idx + 1),
				"crumble_delay": 1.9,
				"reform_delay": 3.4,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID GROUND FINALE (t = 0.89) — Overhead Swinging Solar-Array Pendulum on Grounded Steel Gantry!
	# -------------------------------------------------------------------------
	var pend_z := _nudge_z_outside_chasms(Z_START - 0.89 * total_length, 6.0)
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 6.0
	var pend_bob_r := 1.15
	var pivot_y := pend_y + pend_arm + 1.45
	place_plat_sign.call(pend_z + 5.8, -1.0, "SOLAR-ARRAY PENDULUM!\nTIME YOUR DASH UNDER THE METEOR POD!")

	# Grounded steel gantry framing the overhead pendulum pivot
	var mat_gantry_steel := make_mat(Color(0.35, 0.38, 0.43), 0.40, 0.72)
	var mat_gantry_orange := make_mat(Color(0.95, 0.42, 0.14), 0.42, 0.14)
	var mat_gantry_cyan := make_mat(Color(0.24, 0.94, 1.0), 0.16, 0.10, Color(0.20, 0.92, 1.0), 1.6)
	var gantry_half_x := path_half_width + 1.6
	for side_i in [-1, 1]:
		var gx := pend_x + float(side_i) * gantry_half_x
		var g_bot := sample_surface_y(gx, pend_z) - 1.4
		var g_h := maxf(4.0, (pivot_y + 0.6) - g_bot)
		add_beveled_box(_props_root, Vector3(gx, g_bot + 0.9, pend_z), Vector3(1.9, 1.8, 1.9), mat_gantry_steel, Vector3.ZERO, 0.14, "metal")
		add_fluted_column(_props_root, Vector3(gx, g_bot + g_h * 0.5, pend_z), 0.58, g_h, mat_gantry_steel, 12, Vector3.ZERO, "metal")
		add_torus(_props_root, Vector3(gx, pivot_y + 0.1, pend_z), 0.70, 0.12, mat_gantry_orange, Vector3.ZERO, "metal")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.45, pend_z), Vector3(gantry_half_x * 2.0 + 2.2, 0.84, 1.35), mat_gantry_steel, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.94, pend_z), Vector3(gantry_half_x * 2.0 + 2.4, 0.22, 1.48), mat_gantry_cyan, Vector3.ZERO, 0.05, "energy")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pivot_y, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("mars", pend_arm, pend_bob_r),
		{
			"name": "MarsSolarArrayPendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 48.0,
			"speed": 1.65,
			"knock_speed": 13.5,
		}
	))


func _build_canyon_rover_squeeze(parent: Node3D, center_z: float, placed_zs: Array[float]) -> void:
	var squeeze_root := Node3D.new()
	squeeze_root.name = "CanyonRoverSqueeze"
	parent.add_child(squeeze_root)

	var rust_rock_mat := make_mat(Color(0.50, 0.20, 0.12), 0.92, 0.03)
	var steel_mat := make_mat(Color(0.34, 0.38, 0.44), 0.44, 0.68)
	var orange_mat := make_mat(Color(0.95, 0.42, 0.14), 0.40, 0.12)
	var gold_foil_mat := make_mat(Color(0.92, 0.72, 0.22), 0.30, 0.76)
	var beacon_mat := make_mat(Color(1.0, 0.32, 0.14), 0.16, 0.10, Color(1.0, 0.28, 0.10), 2.4)

	# 3 staggered pinch gates of craggy Martian rock spurs & wrecked rover chassis
	var gate_specs: Array[Dictionary] = [
		{"dz": 6.0, "slot_x": 0.80, "gap_hw": 1.76},
		{"dz": 0.0, "slot_x": -0.85, "gap_hw": 1.68},
		{"dz": -6.0, "slot_x": 0.75, "gap_hw": 1.74},
	]
	var block_hw := 0.95
	for g_idx in range(gate_specs.size()):
		var g: Dictionary = gate_specs[g_idx]
		var gz := center_z + float(g["dz"])
		placed_zs.append(gz)
		var gsp := sample_spine(gz)
		var gcx := float(gsp["x"])
		var ghw := float(gsp["half_width"])
		var slot_x := float(g["slot_x"])
		var gap_hw := float(g["gap_hw"])

		var offsets: Array[float] = [
			clampf(slot_x - gap_hw - block_hw, -ghw + 0.7, ghw - 0.7),
			clampf(slot_x + gap_hw + block_hw, -ghw + 0.7, ghw - 0.7),
		]
		for side_idx in range(offsets.size()):
			var wx := gcx + offsets[side_idx]
			var wy := sample_surface_y(wx, gz) - 0.15
			var pos := Vector3(wx, wy, gz)
			var is_rover_wreck := ((g_idx + side_idx) % 2 == 0)
			if is_rover_wreck:
				# Tilted wrecked Martian rover hull blocking the canyon shoulder
				var yaw := 18.0 if (side_idx == 0) else -22.0
				add_beveled_box(squeeze_root, pos + Vector3(0.0, 1.05, 0.0), Vector3(1.85, 1.8, 2.2), gold_foil_mat, Vector3(6.0, yaw, -8.0 if side_idx == 0 else 8.0), 0.14, "metal")
				add_beveled_box(squeeze_root, pos + Vector3(0.0, 2.05, 0.0), Vector3(1.65, 0.32, 1.9), steel_mat, Vector3(6.0, yaw, -8.0 if side_idx == 0 else 8.0), 0.06, "metal")
				add_torus(squeeze_root, pos + Vector3(0.0, 2.38, 0.0), 0.52, 0.09, orange_mat, Vector3.ZERO, "metal")
				add_sphere(squeeze_root, pos + Vector3(0.0, 2.68, 0.0), 0.22, beacon_mat)
			else:
				# Craggy red-rock Martian canyon pinch spire
				add_sculpted_rock(squeeze_root, pos + Vector3(0.0, 1.55, 0.0), 1.45, rust_rock_mat, 90 + g_idx * 4 + side_idx, Vector3(0.95, 1.55, 1.05), Vector3(0.0, float(g_idx * 47), 0.0), "rock")
				add_torus(squeeze_root, pos + Vector3(0.0, 2.85, 0.0), 0.62, 0.10, orange_mat, Vector3.ZERO, "metal")

			# Solid Jolt-safe StaticBody3D collider enforcing the narrow squeeze!
			var body := StaticBody3D.new()
			body.name = "CanyonSqueezeCollider_%d_%d" % [g_idx, side_idx]
			body.collision_layer = 1
			body.collision_mask = 0
			body.position = pos + Vector3(0.0, 1.6, 0.0)
			var cs := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(block_hw * 2.0, 3.2, 2.1)
			cs.shape = box
			body.add_child(cs)
			squeeze_root.add_child(body)


func _create_thermal_vault_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "DustDevilThermalVault_%d" % idx
	var crater_mat := make_mat(Color(0.42, 0.16, 0.10), 0.92, 0.04)
	var steel_mat := make_mat(Color(0.38, 0.42, 0.48), 0.36, 0.72)
	var thermal_mat := make_mat(Color(1.0, 0.56, 0.18), 0.18, 0.05, Color(1.0, 0.46, 0.10), 2.3, 0.56)
	var core_mat := make_mat(Color(0.40, 0.94, 1.0), 0.14, 0.05, Color(0.28, 0.90, 1.0), 2.6, 0.62)

	# Grounded Martian thermal vent ring + ascending orange-cyan dust-devil updraft rings
	add_sculpted_rock(root, Vector3(0.0, 0.12, 0.0), 1.45, crater_mat, 30 + idx, Vector3(1.18, 0.34, 1.18), Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 0.42, 0.0), 1.12, 0.15, steel_mat, Vector3.ZERO, "metal")
	add_cylinder(root, Vector3(0.0, 1.8, 0.0), 1.12, 0.56, 2.8, thermal_mat)
	add_cylinder(root, Vector3(0.0, 1.7, 0.0), 0.52, 0.32, 2.6, core_mat)
	add_torus(root, Vector3(0.0, 1.15, 0.0), 1.18, 0.10, thermal_mat, Vector3(8.0, 0.0, 0.0), "energy")
	add_torus(root, Vector3(0.0, 2.15, 0.0), 1.42, 0.11, core_mat, Vector3(-7.0, 0.0, 5.0), "energy")
	add_torus(root, Vector3(0.0, 3.05, 0.0), 1.65, 0.09, thermal_mat, Vector3(6.0, 0.0, -6.0), "energy")
	return root


func _create_martian_spider_visual() -> Node3D:
	# 6-legged crimson/chitin Martian Dust-Spider with glowing neon-green eyes & mandibles
	var root := Node3D.new()
	root.name = "MartianDustSpider"
	var chitin_mat := make_mat(Color(0.56, 0.11, 0.09), 0.32, 0.25)
	var dark_leg_mat := make_mat(Color(0.28, 0.07, 0.06), 0.45, 0.18)
	var stripe_mat := make_mat(Color(0.84, 0.26, 0.12), 0.36, 0.15)
	var eye_neon_mat := make_mat(Color(0.32, 1.0, 0.22), 0.12, 0.05, Color(0.26, 1.0, 0.18), 2.3)

	# Segmented carapace + bulbous abdomen
	add_sphere(root, Vector3(0.0, 0.38, 0.08), 0.30, chitin_mat, Vector3(1.15, 0.72, 1.25))
	add_sphere(root, Vector3(0.0, 0.44, -0.34), 0.34, dark_leg_mat, Vector3(1.10, 0.82, 1.25))
	add_beveled_box(root, Vector3(0.0, 0.64, -0.34), Vector3(0.24, 0.10, 0.42), stripe_mat, Vector3.ZERO, 0.03, "organic")

	# 4 glowing neon-green eyes facing +Z + curved horn mandibles
	add_sphere(root, Vector3(-0.13, 0.44, 0.38), 0.085, eye_neon_mat)
	add_sphere(root, Vector3(0.13, 0.44, 0.38), 0.085, eye_neon_mat)
	add_sphere(root, Vector3(-0.24, 0.40, 0.31), 0.055, eye_neon_mat)
	add_sphere(root, Vector3(0.24, 0.40, 0.31), 0.055, eye_neon_mat)
	add_horn(root, Vector3(-0.14, 0.30, 0.38), 0.055, 0.24, dark_leg_mat, 0.38, Vector3(76.0, 22.0, 0.0), "organic")
	add_horn(root, Vector3(0.14, 0.30, 0.38), 0.055, 0.24, dark_leg_mat, 0.38, Vector3(76.0, -22.0, 0.0), "organic")

	# 6 articulated chitin spider legs reaching cleanly to y = 0
	var leg_zs: Array[float] = [0.22, -0.02, -0.26]
	for s: float in [-1.0, 1.0]:
		for li in range(leg_zs.size()):
			var lz := leg_zs[li]
			var yaw := (18.0 - float(li) * 18.0) * s
			add_cylinder(root, Vector3(s * 0.44, 0.42, lz), 0.045, 0.055, 0.48, chitin_mat, Vector3(0.0, yaw, s * 58.0))
			add_cylinder(root, Vector3(s * 0.72, 0.20, lz), 0.032, 0.048, 0.46, dark_leg_mat, Vector3(0.0, yaw, -s * 22.0))
	return root


func _create_rogue_rover_visual() -> Node3D:
	# 6-wheeled Rogue NASA Mars Rover with solar panels & blinking red laser camera!
	var root := Node3D.new()
	root.name = "RogueMarsRover"
	var gold_mat := make_mat(Color(0.92, 0.70, 0.22), 0.30, 0.76)
	var white_mat := make_mat(Color(0.92, 0.93, 0.96), 0.38, 0.16)
	var wheel_mat := make_mat(Color(0.13, 0.14, 0.17), 0.85, 0.22)
	var strut_mat := make_mat(Color(0.34, 0.37, 0.42), 0.42, 0.68)
	var solar_mat := make_mat(Color(0.08, 0.24, 0.62), 0.22, 0.58, Color(0.06, 0.20, 0.55), 0.18)
	var laser_red_mat := make_mat(Color(1.0, 0.14, 0.10), 0.12, 0.08, Color(1.0, 0.12, 0.08), 2.8)

	# 6 chunky torus-tread wheels resting on y = 0
	for s: float in [-1.0, 1.0]:
		for wz: float in [-0.62, 0.0, 0.62]:
			add_cylinder(root, Vector3(s * 0.76, 0.26, wz), 0.18, 0.18, 0.18, strut_mat, Vector3(0.0, 0.0, 90.0))
			add_torus(root, Vector3(s * 0.76, 0.26, wz), 0.19, 0.075, wheel_mat, Vector3(0.0, 0.0, 90.0), "metal")
		add_beveled_box(root, Vector3(s * 0.60, 0.42, 0.0), Vector3(0.12, 0.12, 1.38), strut_mat, Vector3.ZERO, 0.03, "metal")

	# Main beveled rover hull + white thermal top + angled beveled solar panel wings
	add_beveled_box(root, Vector3(0.0, 0.78, 0.0), Vector3(1.16, 0.54, 1.48), gold_mat, Vector3.ZERO, 0.08, "metal")
	add_beveled_box(root, Vector3(0.0, 1.08, -0.04), Vector3(1.02, 0.10, 1.30), white_mat, Vector3.ZERO, 0.03, "metal")
	add_beveled_box(root, Vector3(-0.98, 1.02, -0.05), Vector3(0.84, 0.06, 0.96), solar_mat, Vector3(0.0, 0.0, -14.0), 0.02, "metal")
	add_beveled_box(root, Vector3(0.98, 1.02, -0.05), Vector3(0.84, 0.06, 0.96), solar_mat, Vector3(0.0, 0.0, 14.0), 0.02, "metal")

	# Mast & menacing beveled red laser camera head facing +Z
	add_cylinder(root, Vector3(0.0, 1.54, 0.34), 0.08, 0.11, 0.92, strut_mat)
	add_beveled_box(root, Vector3(0.0, 2.02, 0.40), Vector3(0.74, 0.34, 0.38), white_mat, Vector3.ZERO, 0.06, "metal")
	var laser_eye := add_sphere(root, Vector3(0.0, 2.02, 0.62), 0.14, laser_red_mat)
	_beacon_orbs.append(laser_eye)
	# Red warning laser beam emitter cone
	add_cylinder(root, Vector3(0.0, 1.98, 1.25), 0.02, 0.10, 1.1, laser_red_mat, Vector3(90.0, 0.0, 0.0))
	return root


func _create_dust_devil_visual() -> Node3D:
	# Swirling Martian Dust Devil vortex funnel with orbiting sculpted rusty debris chunks
	var root := Node3D.new()
	root.name = "MartianDustDevil"
	var outer_dust := make_mat(Color(0.86, 0.44, 0.24), 0.85, 0.0, Color(0.75, 0.32, 0.14), 0.32, 0.48)
	var inner_dust := make_mat(Color(0.96, 0.62, 0.38), 0.78, 0.0, Color(0.85, 0.45, 0.22), 0.45, 0.62)
	var grit_mat := make_mat(Color(0.50, 0.20, 0.12), 0.92, 0.02)

	# Stacked tapered swirling vortex funnel (narrow at ground, wide up top)
	add_cylinder(root, Vector3(0.0, 0.8, 0.0), 1.05, 0.42, 1.8, inner_dust, Vector3(4.0, 0.0, 3.0))
	add_cylinder(root, Vector3(0.06, 2.3, -0.04), 1.65, 0.95, 2.0, outer_dust, Vector3(-5.0, 0.0, 4.0))
	add_cylinder(root, Vector3(-0.08, 3.9, 0.06), 2.35, 1.55, 2.1, outer_dust, Vector3(4.0, 0.0, -5.0))

	# Swirling sculpted Martian pebbles caught in the funnel
	for i in range(6):
		var ang := float(i) * TAU / 6.0
		var r := 0.75 + float(i) * 0.24
		var py := 0.6 + float(i) * 0.62
		add_sculpted_rock(root, Vector3(cos(ang) * r, py, sin(ang) * r), 0.18, grit_mat, i + 1, Vector3(1.2, 0.85, 1.05), Vector3(25.0 * i, 40.0 * i, 15.0), "rock")
	return root


func _create_co2_vent_visual() -> Node3D:
	# Pressurized Martian Steam/CO2 Vent crater + torus valve collar + erupting icy-white plume
	var root := Node3D.new()
	root.name = "MartianCO2Vent"
	var crater_mat := make_mat(Color(0.38, 0.16, 0.11), 0.94, 0.04)
	var valve_mat := make_mat(Color(0.45, 0.48, 0.54), 0.38, 0.72)
	var plume_mat := make_mat(Color(0.88, 0.96, 1.0), 0.25, 0.0, Color(0.65, 0.92, 1.0), 1.15, 0.68)

	add_sculpted_rock(root, Vector3(0.0, 0.08, 0.0), 1.35, crater_mat, 4, Vector3(1.15, 0.32, 1.15), Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 0.34, 0.0), 0.68, 0.14, valve_mat, Vector3.ZERO, "metal")
	add_cylinder(root, Vector3(0.0, 1.35, 0.0), 0.56, 0.28, 2.1, plume_mat)
	add_sphere(root, Vector3(0.0, 2.45, 0.0), 0.62, plume_mat, Vector3(1.15, 0.85, 1.15))
	return root


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1a. Fast horizontal blowing Martian red-ochre dust streaks with turbulent gusts
	ambiance.add_follow_particles({
		"name": "MartianDustStreaks",
		"shape": "streak",
		"mesh_size": Vector3(1.15, 0.035, 0.035),
		"additive": false,
		"amount": 240,
		"lifetime": 2.2,
		"box_extents": Vector3(28.0, 12.0, 34.0),
		"offset": Vector3(-8.0, 5.5, -10.0),
		"direction": Vector3(1.0, -0.06, 0.12),
		"spread": 14.0,
		"velocity_min": 11.0,
		"velocity_max": 20.0,
		"gravity": Vector3(2.2, -0.35, 0.0),
		"scale_min": 0.70,
		"scale_max": 1.60,
		"turbulence": 2.4,
		"turbulence_scale": 2.8,
		"color_start": Color(0.64, 0.30, 0.16, 0.0),
		"color_mid": Color(0.72, 0.36, 0.18, 0.38),
		"color_end": Color(0.46, 0.20, 0.11, 0.0),
	})

	# 1b. Shimmering golden-amber solar-wind & static-charge sparks
	ambiance.add_follow_particles({
		"name": "MartianSolarSparks",
		"shape": "sphere",
		"radius": 0.075,
		"additive": true,
		"emissive_boost": 1.5,
		"amount": 160,
		"lifetime": 3.6,
		"box_extents": Vector3(24.0, 13.0, 30.0),
		"offset": Vector3(0.0, 6.5, -8.0),
		"direction": Vector3(0.85, 0.35, 0.15),
		"spread": 55.0,
		"velocity_min": 1.6,
		"velocity_max": 4.5,
		"gravity": Vector3(0.6, 0.18, 0.0),
		"scale_min": 0.55,
		"scale_max": 1.35,
		"turbulence": 1.8,
		"turbulence_scale": 3.2,
		"color_start": Color(1.0, 0.78, 0.32, 0.0),
		"color_mid": Color(1.0, 0.68, 0.20, 0.90),
		"color_end": Color(1.0, 0.46, 0.12, 0.0),
	})

	# 2. 16 contrasting cool cyan habitat-beacon & warm amber rover-floodlight / warning-beacon OmniLight3Ds
	var cyan_beacon := Color(0.22, 0.94, 1.0)
	var amber_flood := Color(1.0, 0.60, 0.16)
	var ox := path_half_width + 2.4

	# Milestone sci-fi beacons & habitat floods (9 lights across the 5 milestones)
	var milestone_specs: Array[Dictionary] = [
		{"t": 0.15, "side": -1.0, "y_off": 8.6, "color": cyan_beacon, "energy": 8.5, "range": 28.0, "amp": 0.45, "speed": 3.8, "orb": 0.38},
		{"t": 0.15, "side": 1.0, "y_off": 5.2, "color": amber_flood, "energy": 7.5, "range": 26.0, "amp": 0.35, "speed": 2.9, "orb": 0.32},
		{"t": 0.32, "side": -1.0, "y_off": 5.8, "color": cyan_beacon, "energy": 9.0, "range": 30.0, "amp": 0.25, "speed": 2.2, "orb": 0.40},
		{"t": 0.32, "side": 1.0, "y_off": 5.4, "color": amber_flood, "energy": 7.2, "range": 24.0, "amp": 0.30, "speed": 3.1, "orb": 0.32},
		{"t": 0.50, "side": 0.0, "y_off": 9.2, "color": cyan_beacon, "energy": 9.5, "range": 30.0, "amp": 0.42, "speed": 4.0, "orb": 0.44},
		{"t": 0.50, "side": -1.0, "y_off": 4.8, "color": amber_flood, "energy": 7.8, "range": 26.0, "amp": 0.32, "speed": 2.8, "orb": 0.34},
		{"t": 0.68, "side": 1.0, "y_off": 9.4, "color": cyan_beacon, "energy": 9.0, "range": 28.0, "amp": 0.48, "speed": 4.4, "orb": 0.40},
		{"t": 0.68, "side": -1.0, "y_off": 8.8, "color": amber_flood, "energy": 8.2, "range": 26.0, "amp": 0.52, "speed": 4.8, "orb": 0.38},
		{"t": 0.85, "side": 0.0, "y_off": 10.2, "color": cyan_beacon, "energy": 10.5, "range": 32.0, "amp": 0.38, "speed": 3.6, "orb": 0.48},
	]
	for idx in range(milestone_specs.size()):
		var spec: Dictionary = milestone_specs[idx]
		var z := Z_START - float(spec["t"]) * total_length
		var sp := sample_spine(z)
		var lx := float(sp["x"]) + float(spec["side"]) * ox
		var ly := sample_surface_y(lx, z) + float(spec["y_off"])
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			spec["color"] as Color,
			float(spec["energy"]),
			float(spec["range"]),
			float(spec["amp"]),
			float(spec["speed"]),
			float(idx) * 1.15,
			float(spec["orb"]),
			3.8
		)

	# 6 roadside rover warning strobes & biodome accents between milestones
	var mid_ts: Array[float] = [0.06, 0.23, 0.41, 0.59, 0.76, 0.92]
	for i in range(mid_ts.size()):
		var z := Z_START - mid_ts[i] * total_length
		var sp := sample_spine(z)
		var side := 1.0 if (i % 2 == 0) else -1.0
		var lx := float(sp["x"]) + side * (ox + 0.6)
		var ly := sample_surface_y(lx, z) + 3.6
		var is_cyan := (i % 2 == 0)
		var col := cyan_beacon if is_cyan else amber_flood
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			7.8 if is_cyan else 7.4,
			25.0,
			0.48 if is_cyan else 0.54,
			4.2 if is_cyan else 4.9,
			float(i) * 1.37 + 0.5,
			0.30,
			3.6
		)

	# 16th light: Grand Mars Summit Orbital Beacon
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 10.8, -15.8),
		cyan_beacon,
		11.5,
		38.0,
		0.32,
		3.0,
		0.0,
		0.65,
		3.8
	)

	# 3. Subtle Martian dusk rim light so the climber stays readable in twilight canyon shadows
	ambiance.add_player_rim_light(Color(0.92, 0.64, 0.42), 1.8, 14.0, Vector3(2.0, 3.6, 2.8))


func _local_ground_y(origin: Vector3, lx: float, lz: float) -> float:
	return sample_surface_y(origin.x + lx, origin.z + lz) - origin.y
