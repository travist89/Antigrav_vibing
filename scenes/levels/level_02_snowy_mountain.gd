extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 2: Frostbite Peak (Snowy Mountain)
## 600m of sweeping alpine switchbacks, frosted pines, jagged glacier spires,
## Himalayan prayer-flag arches, glowing aurora skies, and Yeti Bro Barnaby!


static func get_level_info() -> Dictionary:
	return {
		"id": "snowy_mountain",
		"name": "2. Frostbite Peak (Snowy Mountain)",
		"subtitle": "Everest Ridge — 600m of alpine snowdrifts, glaciers & aurora skies!",
		"mascot_name": "Yeti Bro Barnaby",
		"length_m": 600,
		"height_m": 210,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 600.0,
		"height": 210.0,
		"half_width": 6.2,
		"friction": 0.76,
		"roughness": 0.72,
		"metallic": 0.06,
		"terrain_pattern": 2,
		"terrain_detail_scale": 0.52,
		"terrain_bump": 0.95,
		"terrain_accent": Color(0.80, 0.90, 0.98),
		"guard_curb_height": 0.42,
		"off_path_margin": 0.95,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "FELL OFF FROSTBITE RIDGE! FROZEN SOLID!",
		"path_color": Color(0.86, 0.92, 0.98),
		"path_stripe_color": Color(0.36, 0.78, 0.96),
		"shoulder_color": Color(0.95, 0.98, 1.0),
		"slope_color": Color(0.24, 0.37, 0.42),
		"cliff_color": Color(0.15, 0.20, 0.28),
		"pad_color": Color(0.76, 0.85, 0.93),
		"summit_accent": Color(0.30, 0.92, 0.86),
		"mascot_accent": Color(1.0, 0.46, 0.12),
		"opening_sign": "FROSTBITE PEAK — 210m UP!\nPACK THERMAL SOCKS FOR THAT THIRD LEG!",
		"mascot_name": "Yeti Bro Barnaby",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — TIMBERLINE CAMP",
				"sign_text": "COLD TOES, WARM HEART!\nKEEP DRAGGING ABOVE THE TREES!",
				"mascot_quote": "YO BRO! GRAB SOME HOT COCOA — YOUR THIRD LEG MAKES A SICK SKI!",
				"cheer_quotes": [
					"YO BRO! GRAB SOME HOT COCOA — YOUR THIRD LEG MAKES A SICK SKI!",
					"KEEP MOVING UP 2. FROSTBITE PEAK (SNOWY MOUNTAIN)!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"WHO NEEDS SNOWSHOES WHEN YOU'VE GOT A BUILT-IN SNOWPLOW?",
				],
			},
			{
				"t": 0.32,
				"title": "32% — SHERPA BASE CAMP",
				"sign_text": "THE AIR GETS THINNER,\nYOUR WILL GETS THICKER!",
				"mascot_quote": "RADICAL CLIMB, DUDE! EVEN THE MOUNTAIN GOATS ARE TAKING NOTES!",
				"cheer_quotes": [
					"RADICAL CLIMB, DUDE! EVEN THE MOUNTAIN GOATS ARE TAKING NOTES!",
					"KEEP MOVING UP 2. FROSTBITE PEAK (SNOWY MOUNTAIN)!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HOT COCOA AT BASE CAMP — KEEP HEAVING THAT FROSTED MONOLITH!",
				],
			},
			{
				"t": 0.5,
				"title": "50% — GLACIER RIDGE",
				"sign_text": "HALFWAY TO THE CLOUDS!\nDON'T SLIP ON THE ICE!",
				"mascot_quote": "HALFWAY UP FROSTBITE PEAK! YOU'RE MELTING THE ICE WITH PURE HUSTLE!",
				"cheer_quotes": [
					"HALFWAY UP FROSTBITE PEAK! YOU'RE MELTING THE ICE WITH PURE HUSTLE!",
					"KEEP MOVING UP 2. FROSTBITE PEAK (SNOWY MOUNTAIN)!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"PRO TIP: DON'T LICK THE GLACIER OBELISKS — LEARNED THAT THE HARD WAY!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — AURORA OVERLOOK",
				"sign_text": "THE NORTHERN LIGHTS\nSHINE ON STUBBORN LEGS!",
				"mascot_quote": "LOOK AT THAT SKY, HOMIE! ONLY LEGENDS DRAG THIS HIGH!",
				"cheer_quotes": [
					"LOOK AT THAT SKY, HOMIE! ONLY LEGENDS DRAG THIS HIGH!",
					"KEEP MOVING UP 2. FROSTBITE PEAK (SNOWY MOUNTAIN)!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE AURORA IS LITERALLY DOING THE WAVE FOR YOU RIGHT NOW!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — THE DEATH ZONE",
				"sign_text": "8,000 METERS OF ATTITUDE!\nTHE SUMMIT IS RIGHT THERE!",
				"mascot_quote": "FINAL PUSH, CHAMPION! THE YETI COUNCIL ALREADY VOTED YOU MVP!",
				"cheer_quotes": [
					"FINAL PUSH, CHAMPION! THE YETI COUNCIL ALREADY VOTED YOU MVP!",
					"KEEP MOVING UP 2. FROSTBITE PEAK (SNOWY MOUNTAIN)!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ONE LAST HEAVE AND WE'RE POPPING MARSHMALLOWS AT THE PEAK!",
				],
			},
		],
		"summit_title": "FROSTBITE PEAK SUMMIT",
		"summit_sign_text": "TOP OF THE WORLD!\n210m ALPINE LEGEND!",
		"summit_mascot_quote": "WHOA BRO! YOU ACTUALLY SUMMITED FROSTBITE PEAK! COCOA ON ME!",
		"boulder_ts": [0.18, 0.43, 0.66, 0.92],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.37, "t_end": 0.3975},
			{"t_start": 0.54, "t_end": 0.5625},
			{"t_start": 0.72, "t_end": 0.7475},
			{"t_start": 0.79, "t_end": 0.8175},
		],
		"cliff_steps": [
			{"t": 0.22, "height": 6.4},
			{"t": 0.62, "height": 6.6},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_02_snowy_mountain",
		"sky_energy": 0.45,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.30,
		"cloud_drift_speed": 0.0046,
		"cloud_lit_color": Color(0.56, 0.76, 0.90),
		"cloud_shadow_color": Color(0.08, 0.16, 0.28),
		"cloud_silver_lining": 1.15,
		"sun_azimuth_deg": 24.0,
		"sun_elevation_deg": 15.0,
		"sun_disc_color": Color(0.84, 0.94, 1.0),
		"sun_disc_intensity": 2.10,
		"mie_intensity": 0.15,
		"horizon_haze_color": Color(0.18, 0.34, 0.50),
		"horizon_haze_strength": 0.26,
		"ground_mist_color": Color(0.14, 0.26, 0.40),
		"sky_top": Color(0.03, 0.09, 0.20),
		"sky_horizon": Color(0.18, 0.36, 0.52),
		"ground_bottom": Color(0.05, 0.11, 0.20),
		"ground_horizon": Color(0.14, 0.26, 0.40),
		"ambient_sky_contrib": 0.46,
		"ambient_color": Color(0.14, 0.24, 0.38),
		"ambient_energy": 0.38,
		"tonemap_exposure": 0.88,
		"tonemap_white": 6.4,
		"ssao_enabled": true,
		"ssao_intensity": 2.1,
		"ssao_radius": 1.40,
		"fog_enabled": true,
		"fog_color": Color(0.12, 0.24, 0.38),
		"fog_light_energy": 0.84,
		"fog_density": 0.0019,
		"fog_depth_begin": 75.0,
		"fog_depth_end": 560.0,
		"fog_aerial": 0.38,
		"sun_color": Color(0.76, 0.90, 1.0),
		"sun_energy": 0.82,
		"sun_shadow_blur": 1.20,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-18.0, 26.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.72,
		"glow_strength": 0.96,
		"glow_bloom": 0.26,
		"glow_hdr_threshold": 1.02,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.91,
		"adjustment_contrast": 1.22,
		"adjustment_saturation": 1.18,
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Layered follow-player GPU particles: crisp arctic snowflakes + glacier-cyan diamond-dust shimmer
	ambiance.add_follow_particles({
		"name": "AlpineBlizzardSnow",
		"amount": 340,
		"lifetime": 4.4,
		"box_extents": Vector3(26.0, 14.0, 30.0),
		"offset": Vector3(-6.0, 9.0, -8.0),
		"direction": Vector3(0.85, -0.52, 0.32),
		"spread": 28.0,
		"velocity_min": 4.2,
		"velocity_max": 7.8,
		"gravity": Vector3(1.6, -1.8, 0.5),
		"scale_min": 0.60,
		"scale_max": 1.50,
		"shape": "flake",
		"mesh_size": Vector3(0.15, 0.04, 0.15),
		"color_start": Color(0.80, 0.90, 0.98, 0.0),
		"color_mid": Color(0.82, 0.92, 0.99, 0.80),
		"color_end": Color(0.58, 0.76, 0.90, 0.0),
		"additive": false,
		"emissive_boost": 1.0,
		"turbulence": 2.1,
		"turbulence_scale": 2.8,
	})
	ambiance.add_follow_particles({
		"name": "AlpineDiamondDust",
		"amount": 175,
		"lifetime": 3.8,
		"box_extents": Vector3(22.0, 12.0, 26.0),
		"offset": Vector3(0.0, 5.5, -6.0),
		"direction": Vector3(0.55, -0.15, 0.18),
		"spread": 45.0,
		"velocity_min": 1.2,
		"velocity_max": 3.2,
		"gravity": Vector3(0.4, -0.25, 0.0),
		"scale_min": 0.45,
		"scale_max": 1.15,
		"shape": "sphere",
		"radius": 0.06,
		"color_start": Color(0.32, 0.88, 0.96, 0.0),
		"color_mid": Color(0.68, 0.96, 1.0, 0.92),
		"color_end": Color(0.18, 0.76, 0.94, 0.0),
		"additive": true,
		"emissive_boost": 1.55,
		"turbulence": 1.1,
		"turbulence_scale": 4.0,
	})

	# 2. Crisp glacier-cyan rim light so the climber cuts cleanly against steel-blue arctic shadows
	ambiance.add_player_rim_light(Color(0.64, 0.88, 1.0), 2.4, 15.0, Vector3(2.4, 3.8, 2.8))

	# 3. 15 contrasting warm amber alpine shelter lanterns vs glacier-cyan & arctic-teal crystal lights
	var camp_amber := Color(1.0, 0.64, 0.22)
	var rescue_amber := Color(1.0, 0.56, 0.16)
	var glacier_cyan := Color(0.22, 0.88, 1.0)
	var aurora_teal := Color(0.18, 0.94, 0.82)

	# StartPad warm expedition camp-lantern beacons (2)
	for side_i in [-1, 1]:
		var sx: float = float(side_i) * (path_half_width + 1.7)
		ambiance.add_accent_light(
			Vector3(sx, 4.4, 1.5),
			camp_amber,
			8.8,
			26.0,
			0.14,
			2.6,
			float(side_i) * 1.2,
			0.28,
			4.4
		)

	# 5 Milestone shelters & glacier shrines: warm shelter lanterns vs arctic-teal & glacier-cyan contrast (5)
	for i in range(mini(5, _milestone_records.size())):
		var rec: Dictionary = _milestone_records[i]
		if float(rec.get("progress", 0.0)) >= 0.99:
			continue
		var mpos: Vector3 = rec["pos"]
		var is_aurora_shrine: bool = (i == 3)
		var is_glacier_arch: bool = (i == 2)
		var col: Color = aurora_teal if is_aurora_shrine else (glacier_cyan if is_glacier_arch else (rescue_amber if i == 4 else camp_amber))
		var energy: float = 11.0 if i == 4 else (9.8 if is_aurora_shrine else (8.4 if is_glacier_arch else 9.2))
		var side_x: float = 0.0 if i >= 2 else ((-1.0 if i == 0 else 1.0) * (path_half_width + 2.4))
		var y_off: float = 7.6 if i >= 2 else 4.6
		ambiance.add_accent_light(
			mpos + Vector3(side_x, y_off, -0.5),
			col,
			energy,
			28.0,
			0.15 if (not is_aurora_shrine and not is_glacier_arch) else 0.12,
			2.7 if (not is_aurora_shrine and not is_glacier_arch) else 1.9,
			float(i) * 1.4,
			0.32,
			4.6
		)

	# 6 Alternating arctic-teal & glacier-cyan ice-crystal accent lights along steep cliffs (6)
	var crystal_ts: Array[float] = [0.08, 0.24, 0.41, 0.59, 0.77, 0.93]
	for idx in range(crystal_ts.size()):
		var cz: float = Z_START - crystal_ts[idx] * total_length
		var sp: Dictionary = sample_spine(cz)
		var side_f: float = -1.0 if (idx % 2 == 0) else 1.0
		var cx_pos: float = float(sp["x"]) + side_f * (path_half_width + 2.2)
		var cy_pos: float = sample_surface_y(cx_pos, cz) + 4.2
		var crystal_col: Color = aurora_teal if (idx % 2 == 0) else glacier_cyan
		ambiance.add_accent_light(
			Vector3(cx_pos, cy_pos, cz),
			crystal_col,
			7.8,
			26.0,
			0.12,
			1.8 + float(idx % 3) * 0.25,
			float(idx) * 1.1,
			0.24,
			4.2
		)

	# SummitPad contrasting warm campfire lantern beacon + crisp arctic-teal crown beacon (2)
	ambiance.add_accent_light(
		Vector3(_summit_pos.x - (path_half_width + 2.1), _summit_pos.y + 4.8, _summit_pos.z - 5.5),
		camp_amber,
		11.4,
		30.0,
		0.15,
		2.8,
		0.4,
		0.32,
		4.8
	)
	ambiance.add_accent_light(
		Vector3(_summit_pos.x + (path_half_width + 2.1), _summit_pos.y + 5.6, _summit_pos.z - 5.5),
		aurora_teal,
		10.6,
		30.0,
		0.12,
		1.9,
		2.2,
		0.34,
		4.8
	)


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.8) * 24.0 - cos(t * TAU * 0.5) * 10.0


func _eval_height_curve(t: float) -> float:
	var tc := clampf(t, 0.0, 1.0)
	return lerpf(tc, pow(tc, 1.15), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "YetiBroBarnaby"

	var fur_mat := make_mat(Color(0.94, 0.97, 1.0), 0.90)
	var face_mat := make_mat(Color(0.68, 0.85, 0.96), 0.65)
	var horn_mat := make_mat(Color(0.76, 0.70, 0.58), 0.55)
	var beanie_mat := make_mat(Color(0.98, 0.42, 0.10), 0.88)
	var beanie_cuff_mat := make_mat(Color(0.86, 0.30, 0.06), 0.90)
	var pom_mat := make_mat(Color(1.0, 0.94, 0.82), 0.92)
	var goggle_frame_mat := make_mat(Color(0.14, 0.16, 0.20), 0.38, 0.25)
	var goggle_lens_mat := make_mat(Color(0.08, 0.16, 0.26), 0.14, 0.65, Color(0.18, 0.88, 0.86), 0.35)
	var smile_mat := make_mat(Color(0.16, 0.24, 0.34), 0.5)
	var thermos_mat := make_mat(Color(0.84, 0.14, 0.16), 0.32, 0.35)
	var metal_mat := make_mat(Color(0.82, 0.86, 0.90), 0.22, 0.80)
	var steam_mat := make_mat(Color(0.94, 0.99, 1.0), 0.9, 0.0, Color(0.65, 0.95, 1.0), 0.35, 0.68)

	# 1-2. Big fluffy Yeti snow feet resting at y = 0
	add_sphere(root, Vector3(-0.26, 0.13, 0.08), 0.18, fur_mat, Vector3(1.0, 0.72, 1.35))
	add_sphere(root, Vector3(0.26, 0.13, 0.08), 0.18, fur_mat, Vector3(1.0, 0.72, 1.35))

	# 3-4. Chunky furry legs
	add_capsule(root, Vector3(-0.25, 0.44, 0.0), 0.17, 0.54, fur_mat)
	add_capsule(root, Vector3(0.25, 0.44, 0.0), 0.17, 0.54, fur_mat)

	# 5-6. Round fluffy torso + shaggy shoulder ruff
	add_sphere(root, Vector3(0.0, 0.98, 0.0), 0.56, fur_mat, Vector3(1.10, 1.02, 0.96))
	add_sphere(root, Vector3(0.0, 1.32, 0.10), 0.40, fur_mat, Vector3(1.18, 0.68, 0.86))

	# 7-8. Expressive cheering left arm + right arm holding cocoa thermos
	add_capsule(root, Vector3(-0.64, 1.24, 0.12), 0.16, 0.68, fur_mat, Vector3(-16.0, 0.0, 38.0))
	add_capsule(root, Vector3(0.58, 1.08, 0.22), 0.16, 0.64, fur_mat, Vector3(-44.0, 0.0, -26.0))

	# 9-11. Fluffy head, pale icy-blue face, sculpted brow & cheerful grin
	add_sphere(root, Vector3(0.0, 1.72, 0.02), 0.40, fur_mat, Vector3(1.04, 0.98, 0.98))
	add_sphere(root, Vector3(0.0, 1.68, 0.25), 0.26, face_mat, Vector3(1.08, 0.85, 0.60))
	add_sphere(root, Vector3(-0.14, 1.63, 0.34), 0.11, fur_mat, Vector3(1.15, 0.82, 0.72))
	add_sphere(root, Vector3(0.14, 1.63, 0.34), 0.11, fur_mat, Vector3(1.15, 0.82, 0.72))
	add_beveled_box(root, Vector3(0.0, 1.54, 0.39), Vector3(0.22, 0.06, 0.055), smile_mat, Vector3.ZERO, 0.018, "organic")

	# 12-13. Cool beveled dark ski goggles with twin aurora-sheen lenses & torus rims
	add_beveled_box(root, Vector3(0.0, 1.77, 0.35), Vector3(0.50, 0.20, 0.085), goggle_frame_mat, Vector3.ZERO, 0.03, "metal")
	for gx in [-0.12, 0.12]:
		add_torus(root, Vector3(gx, 1.77, 0.40), 0.088, 0.020, goggle_frame_mat, Vector3(90.0, 0.0, 0.0), "metal")
		add_sphere(root, Vector3(gx, 1.77, 0.39), 0.082, goggle_lens_mat, Vector3(1.10, 0.88, 0.50))

	# 14-16. Bright orange knitted sherpa beanie with ribbed torus cuff, ornate knitted dome & pom-pom
	add_torus(root, Vector3(0.0, 1.98, 0.02), 0.36, 0.075, beanie_cuff_mat, Vector3.ZERO, "fabric")
	add_ornate_dome(root, Vector3(0.0, 1.98, 0.02), 0.37, 0.38, beanie_mat, 12, "fabric")
	add_sphere(root, Vector3(0.0, 2.40, -0.01), 0.125, pom_mat)

	# 17-18. Sculpted curved ram horns peeking beneath the beanie
	add_horn(root, Vector3(-0.34, 1.88, 0.00), 0.075, 0.44, horn_mat, 0.42, Vector3(-18.0, 18.0, 62.0), "organic")
	add_horn(root, Vector3(0.34, 1.88, 0.00), 0.075, 0.44, horn_mat, 0.42, Vector3(-18.0, -18.0, -62.0), "organic")

	# 19-21. Steaming red cocoa thermos in his right paw
	add_cylinder(root, Vector3(0.68, 1.12, 0.44), 0.095, 0.095, 0.36, thermos_mat, Vector3(10.0, 0.0, -10.0))
	add_cylinder(root, Vector3(0.71, 1.32, 0.47), 0.105, 0.095, 0.10, metal_mat, Vector3(10.0, 0.0, -10.0))
	add_torus(root, Vector3(0.70, 1.28, 0.46), 0.102, 0.018, metal_mat, Vector3(10.0, 0.0, -10.0), "metal")
	add_sphere(root, Vector3(0.73, 1.49, 0.49), 0.09, steam_mat, Vector3(1.0, 1.35, 1.0))

	# 22. Per-milestone fun flair: colored torus alpine scarf + hanging tail + glowing summit crown
	var scarf_palette: Array[Color] = [
		Color(0.20, 0.82, 0.88),
		Color(0.95, 0.78, 0.18),
		Color(0.28, 0.92, 0.62),
		Color(0.68, 0.42, 0.96),
		Color(0.96, 0.32, 0.48),
		Color(0.32, 0.98, 0.88),
	]
	var sc_col: Color = scarf_palette[clampi(milestone_idx - 1, 0, scarf_palette.size() - 1)]
	var sc_emit := sc_col if milestone_idx >= 5 else Color.BLACK
	var sc_emit_e := 0.55 if milestone_idx >= 6 else (0.25 if milestone_idx == 5 else 0.0)
	var scarf_mat := make_mat(sc_col, 0.75, 0.05, sc_emit, sc_emit_e)
	add_torus(root, Vector3(0.0, 1.44, 0.04), 0.35, 0.085, scarf_mat, Vector3.ZERO, "fabric")
	add_beveled_box(root, Vector3(-0.20, 1.18, 0.36), Vector3(0.14, 0.38, 0.06), scarf_mat, Vector3(-10.0, 0.0, 10.0), 0.02, "fabric")

	if milestone_idx >= 6:
		var crown_mat := make_mat(Color(0.50, 0.96, 1.0), 0.15, 0.35, Color(0.28, 0.96, 0.86), 1.0)
		add_torus(root, Vector3(0.0, 2.50, -0.01), 0.16, 0.032, crown_mat, Vector3.ZERO, "ice")
		add_ornate_dome(root, Vector3(0.0, 2.50, -0.01), 0.15, 0.22, crown_mat, 8, "ice")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var landmark := Node3D.new()
	landmark.name = "AlpineLandmark_%d" % milestone_idx
	landmark.position = pos
	parent.add_child(landmark)

	var clear_x := path_half_width + 1.8
	var wood_mat := make_mat(Color(0.42, 0.27, 0.16), 0.88)
	var dark_wood_mat := make_mat(Color(0.28, 0.17, 0.10), 0.90)
	var snow_mat := make_mat(Color(0.94, 0.97, 1.0), 0.82)
	var slate_mat := make_mat(Color(0.24, 0.30, 0.38), 0.80)
	var glacier_mat := make_mat(Color(0.48, 0.88, 0.98), 0.16, 0.12, Color(0.18, 0.78, 0.92), 0.65, 0.92)
	var aurora_mat := make_mat(Color(0.32, 0.98, 0.82), 0.14, 0.18, Color(0.22, 0.96, 0.76), 1.15)
	var lantern_mat := make_mat(Color(1.0, 0.78, 0.32), 0.25, 0.0, Color(1.0, 0.66, 0.18), 1.4)
	var tent_orange_mat := make_mat(Color(0.96, 0.40, 0.08), 0.72)

	var flag_mats: Array[StandardMaterial3D] = [
		make_mat(Color(0.16, 0.44, 0.92), 0.75),
		make_mat(Color(0.95, 0.97, 1.0), 0.78),
		make_mat(Color(0.88, 0.20, 0.18), 0.75),
		make_mat(Color(0.16, 0.74, 0.38), 0.75),
		make_mat(Color(0.96, 0.80, 0.14), 0.75),
	]

	if milestone_idx == 1:
		# TIMBERLINE CAMP: Himalayan prayer-flag curved timber gate arch + cozy alpine lodge hut
		_add_prayer_flag_arch(landmark, pos, clear_x, 8.2, wood_mat, snow_mat, flag_mats)
		var hut_lx: float = -(clear_x + 4.4)
		var hut_gy: float = sample_surface_y(pos.x + hut_lx, pos.z - 1.8) - pos.y - 0.30
		_add_base_camp_hut(landmark, Vector3(hut_lx, hut_gy, -1.8), 16.0, wood_mat, dark_wood_mat, slate_mat, snow_mat, lantern_mat)
		var crate_lx: float = clear_x + 2.4
		var crate_gy: float = sample_surface_y(pos.x + crate_lx, pos.z - 1.5) - pos.y - 0.25
		add_beveled_box(landmark, Vector3(crate_lx, crate_gy + 0.45, -1.5), Vector3(1.6, 1.3, 1.4), wood_mat, Vector3.ZERO, 0.09, "wood")
		add_beveled_box(landmark, Vector3(crate_lx, crate_gy + 1.15, -1.5), Vector3(1.72, 0.18, 1.52), snow_mat, Vector3.ZERO, 0.05, "snow")

	elif milestone_idx == 2:
		# SHERPA BASE CAMP: Curved prayer-flag timber arch + base-camp lodge + bright expedition tent
		_add_prayer_flag_arch(landmark, pos, clear_x, 8.4, wood_mat, snow_mat, flag_mats)
		var hut2_lx: float = clear_x + 4.6
		var hut2_gy: float = sample_surface_y(pos.x + hut2_lx, pos.z - 1.4) - pos.y - 0.30
		_add_base_camp_hut(landmark, Vector3(hut2_lx, hut2_gy, -1.4), -18.0, wood_mat, dark_wood_mat, slate_mat, snow_mat, lantern_mat)
		# Orange A-frame expedition tent on the opposite shoulder (grounded on slope)
		var tent_lx: float = -(clear_x + 3.4)
		var tent_gy: float = sample_surface_y(pos.x + tent_lx, pos.z - 2.0) - pos.y - 0.25
		add_prism(landmark, Vector3(tent_lx, tent_gy + 1.35, -2.0), Vector3(3.4, 2.7, 4.0), tent_orange_mat, Vector3(0.0, 22.0, 0.0))
		add_beveled_box(landmark, Vector3(tent_lx, tent_gy - 0.55, -2.0), Vector3(3.8, 1.4, 4.4), snow_mat, Vector3(0.0, 22.0, 0.0), 0.14, "snow")

	elif milestone_idx == 3:
		# GLACIER RIDGE: Twin fluted glacier crystal obelisks + true curved ice archway
		for side: float in [-1.0, 1.0]:
			var bx: float = side * (clear_x + 1.2)
			var b_gy: float = sample_surface_y(pos.x + bx, pos.z) - pos.y - 0.35
			var b_bot: float = minf(0.0, b_gy - 1.2)
			var b_h: float = 1.3 - b_bot
			add_beveled_box(landmark, Vector3(bx, b_bot + b_h * 0.5, 0.0), Vector3(2.65, b_h, 2.65), slate_mat, Vector3.ZERO, 0.18, "stone")
			add_fluted_column(landmark, Vector3(bx, 4.9, 0.0), 0.92, 7.6, glacier_mat, 10, Vector3.ZERO, "ice")
			add_prism(landmark, Vector3(bx, 9.6, 0.0), Vector3(1.3, 2.2, 1.3), aurora_mat)
			var sh_x: float = bx + side * 1.4
			var sh_gy: float = sample_surface_y(pos.x + sh_x, pos.z - 1.3) - pos.y - 0.35
			add_fluted_column(landmark, Vector3(sh_x, sh_gy + 2.0, -1.3), 0.44, 4.6, glacier_mat, 8, Vector3(8.0, 0.0, -side * 14.0), "ice")
		# True curved glacial ice arch safely above road (springline y = 8.1m)
		add_curved_arch(landmark, Vector3(0.0, 8.1, 0.0), (clear_x + 1.2) * 2.0, 2.5, 0.88, 1.22, glacier_mat, Vector3.ZERO, "ice")
		add_prism(landmark, Vector3(0.0, 11.4, 0.0), Vector3(2.0, 1.7, 1.2), aurora_mat)

	elif milestone_idx == 4:
		# AURORA OVERLOOK: Twin fluted aurora-crystal obelisk gateway + curved aurora arch + sculpted stone cairn
		for side: float in [-1.0, 1.0]:
			var bx: float = side * (clear_x + 1.4)
			var b_gy: float = sample_surface_y(pos.x + bx, pos.z) - pos.y - 0.35
			var b_bot: float = minf(0.0, b_gy - 1.2)
			var b_h: float = 1.2 - b_bot
			add_fluted_column(landmark, Vector3(bx, b_bot + b_h * 0.5, 0.0), 1.45, b_h, slate_mat, 10, Vector3.ZERO, "stone")
			add_fluted_column(landmark, Vector3(bx, 5.1, 0.0), 0.82, 8.2, glacier_mat, 10, Vector3.ZERO, "ice")
			add_torus(landmark, Vector3(bx, 8.95, 0.0), 0.92, 0.14, aurora_mat, Vector3.ZERO, "ice")
			add_ornate_dome(landmark, Vector3(bx, 9.1, 0.0), 0.78, 1.05, aurora_mat, 10, "ice")
		add_curved_arch(landmark, Vector3(0.0, 8.3, 0.0), (clear_x + 1.4) * 2.0, 2.4, 0.68, 1.02, aurora_mat, Vector3.ZERO, "ice")
		_add_prayer_flag_string(landmark, clear_x + 1.2, 7.6, flag_mats)
		# Sculpted stacked stone & glowing crystal cairn on the overlook flank (grounded on slope)
		var cx_cairn := -(clear_x + 4.0)
		var c_gy: float = sample_surface_y(pos.x + cx_cairn, pos.z - 2.2) - pos.y - 0.30
		add_sculpted_rock(landmark, Vector3(cx_cairn, c_gy + 0.62, -2.2), 1.35, slate_mat, 14, Vector3(1.2, 0.72, 1.15), Vector3.ZERO, "rock")
		add_sculpted_rock(landmark, Vector3(cx_cairn, c_gy + 1.65, -2.2), 0.92, slate_mat, 27, Vector3(1.1, 0.70, 1.05), Vector3.ZERO, "rock")
		add_prism(landmark, Vector3(cx_cairn, c_gy + 2.75, -2.2), Vector3(0.95, 1.45, 0.95), aurora_mat)

	else:
		# THE DEATH ZONE (milestone 5): Grand Summit Ice-Crown Shrine Gate with Ornate Shrine Domes!
		for side: float in [-1.0, 1.0]:
			var bx: float = side * (clear_x + 1.4)
			var b_gy: float = sample_surface_y(pos.x + bx, pos.z) - pos.y - 0.35
			var b_bot: float = minf(0.0, b_gy - 1.2)
			var b_h: float = 1.6 - b_bot
			add_beveled_box(landmark, Vector3(bx, b_bot + b_h * 0.5, 0.0), Vector3(3.1, b_h, 3.1), slate_mat, Vector3.ZERO, 0.22, "stone")
			add_fluted_column(landmark, Vector3(bx, 5.6, 0.0), 1.02, 8.6, glacier_mat, 12, Vector3.ZERO, "ice")
			add_torus(landmark, Vector3(bx, 9.7, 0.0), 1.18, 0.18, aurora_mat, Vector3.ZERO, "ice")
			# Ornate crystalline shrine dome & flaring ice crystal spikes atop each tower
			add_ornate_dome(landmark, Vector3(bx, 9.8, 0.0), 1.18, 1.65, aurora_mat, 12, "ice")
			add_prism(landmark, Vector3(bx, 12.1, 0.0), Vector3(0.95, 1.8, 0.95), aurora_mat)
			add_prism(landmark, Vector3(bx + side * 1.15, 9.8, 0.0), Vector3(0.95, 2.1, 0.95), glacier_mat, Vector3(0.0, 0.0, -side * 24.0))
			var sp_x: float = bx + side * 2.2
			var sp_gy: float = sample_surface_y(pos.x + sp_x, pos.z - 1.6) - pos.y - 0.35
			add_fluted_column(landmark, Vector3(sp_x, sp_gy + 2.4, -1.6), 0.72, 5.4, glacier_mat, 8, Vector3(6.0, 0.0, -side * 12.0), "ice")
		# Majestic double-tier curved ice-crown arch above y = 8.4m
		add_curved_arch(landmark, Vector3(0.0, 8.4, 0.0), (clear_x + 1.4) * 2.0, 2.9, 0.92, 1.35, glacier_mat, Vector3.ZERO, "ice")
		add_curved_arch(landmark, Vector3(0.0, 9.2, 0.0), (clear_x + 0.8) * 2.0, 2.7, 0.48, 0.95, aurora_mat, Vector3.ZERO, "ice")
		add_ornate_dome(landmark, Vector3(0.0, 11.45, 0.0), 1.35, 1.75, aurora_mat, 12, "ice")


func _add_prayer_flag_arch(
	parent: Node3D,
	anchor_world: Vector3,
	pillar_x: float,
	arch_y: float,
	wood_mat: Material,
	snow_mat: Material,
	flag_mats: Array[StandardMaterial3D]
) -> void:
	for side in [-1.0, 1.0]:
		var px: float = side * pillar_x
		var p_gy: float = sample_surface_y(anchor_world.x + px, anchor_world.z) - anchor_world.y - 0.35
		var p_bot: float = minf(0.0, p_gy - 0.8)
		var p_h: float = arch_y - p_bot
		add_fluted_column(parent, Vector3(px, p_bot + p_h * 0.5, 0.0), 0.32, p_h, wood_mat, 8, Vector3.ZERO, "wood")
		add_torus(parent, Vector3(px, arch_y - 0.35, 0.0), 0.38, 0.07, snow_mat, Vector3.ZERO, "snow")
		add_ornate_dome(parent, Vector3(px, arch_y + 0.02, 0.0), 0.36, 0.48, snow_mat, 8, "snow")
	# Curved timber & snow-laden overhead arch spanning safely above y >= 7.8m
	add_curved_arch(parent, Vector3(0.0, arch_y - 0.25, 0.0), pillar_x * 2.0, 1.55, 0.44, 0.56, wood_mat, Vector3.ZERO, "wood")
	add_curved_arch(parent, Vector3(0.0, arch_y + 0.02, 0.0), pillar_x * 2.0 + 0.2, 1.58, 0.24, 0.62, snow_mat, Vector3.ZERO, "snow")
	_add_prayer_flag_string(parent, pillar_x - 0.4, arch_y - 0.72, flag_mats)


func _add_prayer_flag_string(
	parent: Node3D,
	span_half_x: float,
	string_y: float,
	flag_mats: Array[StandardMaterial3D]
) -> void:
	var count := 9
	for idx in range(count):
		var frac := float(idx) / float(count - 1)
		var fx := lerpf(-span_half_x, span_half_x, frac)
		# Gentle catenary dip in the middle (stays safely >= 7.2m when string_y >= 7.6m)
		var sag := 0.32 * (1.0 - pow((frac - 0.5) * 2.0, 2.0))
		var fmat: Material = flag_mats[idx % flag_mats.size()]
		add_beveled_box(parent, Vector3(fx, string_y - sag, 0.0), Vector3(0.72, 0.62, 0.06), fmat, Vector3(0.0, 0.0, (idx % 2 * 2 - 1) * 4.0), 0.02, "fabric")


func _add_base_camp_hut(
	parent: Node3D,
	hut_pos: Vector3,
	yaw_deg: float,
	wood_mat: Material,
	dark_wood_mat: Material,
	stone_mat: Material,
	snow_mat: Material,
	lantern_mat: Material
) -> void:
	var hut := Node3D.new()
	hut.position = hut_pos
	hut.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(hut)

	# Deep beveled stone foundation plinth so hut never floats on steep alpine slopes
	add_beveled_box(hut, Vector3(0.0, -1.7, 0.0), Vector3(5.0, 3.6, 4.4), stone_mat, Vector3.ZERO, 0.16, "stone")
	# Beveled alpine timber cabin walls + corner log posts
	add_beveled_box(hut, Vector3(0.0, 1.5, 0.0), Vector3(4.6, 3.0, 4.0), wood_mat, Vector3.ZERO, 0.14, "wood")
	for cx_p in [-2.28, 2.28]:
		for cz_p in [-1.98, 1.98]:
			add_cylinder(hut, Vector3(cx_p, 1.5, cz_p), 0.16, 0.18, 3.1, dark_wood_mat)
	# Steep pitched alpine prism roof + thick snow blanket + ridge beam
	add_prism(hut, Vector3(0.0, 4.05, 0.0), Vector3(5.7, 2.25, 4.9), dark_wood_mat)
	add_prism(hut, Vector3(0.0, 4.32, 0.0), Vector3(5.85, 2.05, 5.05), snow_mat)
	add_beveled_box(hut, Vector3(0.0, 5.36, 0.0), Vector3(0.28, 0.24, 5.15), dark_wood_mat, Vector3.ZERO, 0.05, "wood")
	# Beveled timber doorway + arched snow-dusted porch header
	add_beveled_box(hut, Vector3(0.0, 1.05, 2.04), Vector3(1.16, 2.12, 0.16), dark_wood_mat, Vector3.ZERO, 0.04, "wood")
	add_curved_arch(hut, Vector3(0.0, 2.15, 2.18), 1.55, 0.52, 0.16, 0.34, dark_wood_mat, Vector3.ZERO, "wood")
	# Recessed glowing amber cabin windows with beveled timber frames
	for wx in [-1.38, 1.38]:
		add_beveled_box(hut, Vector3(wx, 1.75, 2.02), Vector3(1.02, 1.02, 0.14), dark_wood_mat, Vector3.ZERO, 0.03, "wood")
		add_beveled_box(hut, Vector3(wx, 1.75, 2.06), Vector3(0.80, 0.80, 0.10), lantern_mat, Vector3.ZERO, 0.02, "glass")
	# Beveled stone chimney + snow-rimmed chimney cap
	add_beveled_box(hut, Vector3(1.4, 4.9, -0.8), Vector3(0.76, 1.75, 0.76), stone_mat, Vector3.ZERO, 0.08, "stone")
	add_beveled_box(hut, Vector3(1.4, 5.82, -0.8), Vector3(0.94, 0.18, 0.94), snow_mat, Vector3.ZERO, 0.04, "snow")


func _populate_level_scenery(parent: Node3D) -> void:
	# Create shared StandardMaterial3D instances ONCE for smooth 240 FPS performance!
	var trunk_mat := make_mat(Color(0.32, 0.21, 0.13), 0.92)
	var spruce_dark_mat := make_mat(Color(0.11, 0.27, 0.22), 0.86)
	var spruce_mid_mat := make_mat(Color(0.16, 0.35, 0.28), 0.84)
	var snow_cap_mat := make_mat(Color(0.93, 0.97, 1.0), 0.80)
	var glacier_ice_mat := make_mat(Color(0.46, 0.84, 0.96), 0.18, 0.12, Color(0.14, 0.62, 0.82), 0.42, 0.92)
	var glacier_deep_mat := make_mat(Color(0.24, 0.56, 0.78), 0.22, 0.14, Color(0.10, 0.48, 0.72), 0.30)
	var aurora_crystal_mat := make_mat(Color(0.30, 0.96, 0.82), 0.15, 0.16, Color(0.20, 0.94, 0.76), 1.05)
	var slate_rock_mat := make_mat(Color(0.22, 0.27, 0.35), 0.84)
	var peak_rock_mat := make_mat(Color(0.16, 0.22, 0.32), 0.88)
	var peak_snow_mat := make_mat(Color(0.86, 0.93, 0.99), 0.78)
	var tent_orange_mat := make_mat(Color(0.96, 0.40, 0.08), 0.72)
	var tent_yellow_mat := make_mat(Color(0.96, 0.76, 0.14), 0.72)
	var pole_mat := make_mat(Color(0.38, 0.26, 0.16), 0.88)
	var rope_mat := make_mat(Color(0.18, 0.18, 0.22), 0.85)
	var aurora_ribbon_teal := make_mat(Color(0.18, 0.94, 0.78), 0.2, 0.0, Color(0.16, 0.96, 0.76), 1.40, 0.28)
	var aurora_ribbon_cyan := make_mat(Color(0.22, 0.84, 1.0), 0.2, 0.0, Color(0.20, 0.88, 1.0), 1.35, 0.26)

	var flag_mats: Array[StandardMaterial3D] = [
		make_mat(Color(0.16, 0.46, 0.94), 0.75),
		make_mat(Color(0.96, 0.98, 1.0), 0.78),
		make_mat(Color(0.90, 0.20, 0.18), 0.75),
		make_mat(Color(0.18, 0.76, 0.40), 0.75),
		make_mat(Color(0.98, 0.82, 0.14), 0.75),
	]

	var safe_edge := path_half_width + 2.6
	var cluster_idx := 0
	var z := -24.0
	var z_end := -total_length + 12.0

	while z >= z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var prog := float(sp["progress"])

		# Skip tight overlap with milestone terraces so landmarks stay crisp & uncluttered
		var near_milestone := false
		for mt in _milestone_ts:
			if absf(prog - mt) < 0.024:
				near_milestone = true
				break

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		if not in_void_scenery:
			for side: float in [-1.0, 1.0]:
				var jitter_x := 1.4 + fmod(absf(sin(float(cluster_idx) * 2.17 + side * 1.3)) * 5.2, 5.2)
				var jitter_z := cos(float(cluster_idx) * 1.63 + side) * 3.0
				var px := cx + side * (safe_edge + jitter_x)
				var pz := z + jitter_z
				var py := sample_surface_y(px, pz) - 0.35

				if prog < 0.54:
					# Lower & mid-lower alpine forest: snow-dusted layered evergreen pine trees
					var tree_scale := 0.82 + 0.45 * absf(sin(float(cluster_idx) * 1.31 + side * 0.9))
					_add_snowy_pine(parent, Vector3(px, py, pz), tree_scale, trunk_mat, spruce_dark_mat, spruce_mid_mat, snow_cap_mat)

					# Secondary outer pine further down the slope for lush timberline depth
					if (cluster_idx + (1 if side > 0.0 else 0)) % 2 == 0:
						var px2 := cx + side * (safe_edge + 8.5 + jitter_x * 0.6)
						var pz2 := pz - 4.5
						var py2 := sample_surface_y(px2, pz2) - 0.40
						_add_snowy_pine(parent, Vector3(px2, py2, pz2), tree_scale * 1.18, trunk_mat, spruce_dark_mat, spruce_mid_mat, snow_cap_mat)

					# Scattered craggy snow-capped alpine boulders near the timberline (grounded via sample_surface_y)
					if cluster_idx % 3 == 0 and side > 0.0:
						var bx := cx + side * (safe_edge + 0.6)
						var bz := pz + 3.2
						var by := sample_surface_y(bx, bz) - 0.25
						add_sculpted_rock(parent, Vector3(bx, by + 0.38, bz), 1.22, slate_rock_mat, cluster_idx + 5, Vector3(1.32, 0.80, 1.12), Vector3(0.0, float(cluster_idx) * 29.0, 0.0), "rock")
						add_sculpted_rock(parent, Vector3(bx, by + 1.04, bz), 0.92, snow_cap_mat, cluster_idx + 9, Vector3(1.22, 0.36, 1.04), Vector3(0.0, float(cluster_idx) * 29.0, 0.0), "snow")
				else:
					# Upper half: fluted crystalline glacier spires & sculpted glacial crags
					var spire_h := snappedf(5.2 + 5.8 * absf(sin(float(cluster_idx) * 1.91 + side * 0.7)), 0.8)
					var tilt_z := -side * (8.0 + 12.0 * absf(cos(float(cluster_idx) * 1.13)))
					var ice_m: Material = glacier_ice_mat if (cluster_idx % 2 == 0) else glacier_deep_mat
					add_fluted_column(parent, Vector3(px, py + spire_h * 0.38, pz), 1.05, spire_h * 0.85, ice_m, 8, Vector3(5.0, float(cluster_idx) * 24.0, tilt_z), "ice")
					add_prism(parent, Vector3(px, py + spire_h * 0.84, pz), Vector3(1.85, spire_h * 0.32, 1.85), ice_m, Vector3(5.0, float(cluster_idx) * 24.0, tilt_z))
					# Flanking crystal shard / fluted ice buttress
					var shard_h := snappedf(spire_h * 0.62, 0.6)
					var shard_x := px + side * 2.0
					var shard_z := pz - 1.8
					var shard_y := sample_surface_y(shard_x, shard_z) - 0.40
					var shard_m: Material = aurora_crystal_mat if (prog > 0.64 and cluster_idx % 3 == 0) else glacier_ice_mat
					add_fluted_column(parent, Vector3(shard_x, shard_y + shard_h * 0.35, shard_z), 0.68, shard_h, shard_m, 6, Vector3(-8.0, float(cluster_idx) * 17.0, -side * 20.0), "ice")

					# Sculpted icy cliff crags further outside the shoulder
					if cluster_idx % 2 == 1:
						var wall_x := cx + side * (safe_edge + 9.2)
						var wall_h := snappedf(9.0 + 4.5 * prog, 1.0)
						var wall_gy := sample_surface_y(wall_x, pz) - 0.50
						add_sculpted_rock(parent, Vector3(wall_x, wall_gy + wall_h * 0.34, pz), 3.6, glacier_deep_mat, cluster_idx * 3 + 2, Vector3(0.85, wall_h / 5.5, 1.55), Vector3(0.0, side * 12.0, -side * 10.0), "ice")
						add_sculpted_rock(parent, Vector3(wall_x, wall_gy + wall_h * 0.82, pz), 2.8, snow_cap_mat, cluster_idx * 3 + 7, Vector3(0.95, 0.42, 1.50), Vector3(0.0, side * 12.0, -side * 10.0), "snow")

			# Occasional bright orange/yellow expedition tents perched on safe scenic ledges (grounded)
			if not near_milestone and cluster_idx % 5 == 2 and prog > 0.08 and prog < 0.88:
				var t_side := 1.0 if (cluster_idx % 10 == 2) else -1.0
				var tx := cx + t_side * (safe_edge + 2.1)
				var ty := sample_surface_y(tx, z) - 0.25
				var tmat: Material = tent_orange_mat if (cluster_idx % 2 == 0) else tent_yellow_mat
				add_prism(parent, Vector3(tx, ty + 1.15, z), Vector3(2.8, 2.3, 3.4), tmat, Vector3(0.0, -t_side * 24.0, 0.0))
				add_beveled_box(parent, Vector3(tx, ty - 0.55, z), Vector3(3.3, 1.4, 3.9), snow_cap_mat, Vector3(0.0, -t_side * 24.0, 0.0), 0.14, "snow")

			# Fluttering colorful Himalayan prayer-flag poles bridging high overhead (clearance >= 7.8m!)
			if not near_milestone and cluster_idx % 4 == 1:
				var arch_node := Node3D.new()
				arch_node.position = Vector3(cx, cy, z)
				parent.add_child(arch_node)
				var span_x := path_half_width + 2.6
				var pole_top := 8.7
				for p_side in [-1.0, 1.0]:
					var pole_gy := sample_surface_y(cx + p_side * span_x, z) - cy - 0.35
					var pole_bot := minf(-0.5, pole_gy - 0.8)
					var pole_h := pole_top - pole_bot
					add_fluted_column(arch_node, Vector3(p_side * span_x, pole_bot + pole_h * 0.5, 0.0), 0.16, pole_h, pole_mat, 6, Vector3(0.0, 0.0, -p_side * 4.0), "wood")
					add_torus(arch_node, Vector3(p_side * span_x, pole_top - 0.18, 0.0), 0.22, 0.04, rope_mat, Vector3.ZERO, "fabric")
					add_sphere(arch_node, Vector3(p_side * span_x, pole_top + 0.05, 0.0), 0.20, aurora_crystal_mat)
				add_curved_arch(arch_node, Vector3(0.0, 8.35, 0.0), span_x * 2.0, 0.65, 0.10, 0.10, rope_mat, Vector3.ZERO, "fabric")
				_add_prayer_flag_string(arch_node, span_x - 0.9, 8.10, flag_mats)

		# Grand distant towering snow-capped Himalayan peaks & floating sky aurora curtains!
		if cluster_idx % 4 == 0:
			for v_side in [-1.0, 1.0]:
				var dist_x := 56.0 + 28.0 * absf(sin(float(cluster_idx) * 0.93 + v_side * 1.7))
				var peak_h := 58.0 + 48.0 * absf(cos(float(cluster_idx) * 0.61 - v_side)) + prog * 28.0
				var peak_w := 38.0 + 18.0 * absf(sin(float(cluster_idx) * 0.47))
				var peak_pos := Vector3(cx + v_side * dist_x, cy - 26.0 + peak_h * 0.42, z - 18.0)
				add_prism(parent, peak_pos, Vector3(peak_w, peak_h, peak_w * 0.92), peak_rock_mat, Vector3(0.0, v_side * 22.0 + float(cluster_idx) * 9.0, 0.0))
				# Snow-capped summit crown on the distant mountain
				var cap_h := peak_h * 0.36
				var cap_w := peak_w * 0.37
				var cap_pos := Vector3(peak_pos.x, peak_pos.y + peak_h * 0.33, peak_pos.z)
				add_prism(parent, cap_pos, Vector3(cap_w, cap_h, cap_w * 0.92), peak_snow_mat, Vector3(0.0, v_side * 22.0 + float(cluster_idx) * 9.0, 0.0))

		if cluster_idx % 5 == 0 and prog >= 0.25:
			var a_side := 1.0 if (cluster_idx % 10 == 0) else -1.0
			var ribbon_m: Material = aurora_ribbon_teal if (cluster_idx % 10 == 0) else aurora_ribbon_cyan
			var ribbon_pos := Vector3(cx + a_side * 26.0, cy + 44.0 + prog * 14.0, z - 28.0)
			add_box(parent, ribbon_pos, Vector3(58.0, 11.0, 0.9), ribbon_m, Vector3(14.0, a_side * 24.0, a_side * 8.0))

		cluster_idx += 1
		z -= 18.0

	# Dense grounded alpine boulders & glowing ice crystals along slopes (zero floating!)
	scatter_grounded_details(parent, {
		"seed": 202,
		"rock_count": 180,
		"tuft_count": 170,
		"rock_color": Color(0.46, 0.52, 0.58),
		"tuft_color": Color(0.78, 0.92, 0.98),
		"tuft_emission": Color(0.25, 0.65, 0.95),
		"tuft_emission_energy": 0.35,
	})

	# Dramatic Ice-Crown Summit Sanctuary Backdrop flanking the Summit Plaza (safely behind/outside the pad)
	var sum_sp := sample_spine(Z_START - total_length)
	var sum_x := float(sum_sp["x"])
	var sum_z := Z_START - total_length - 20.5
	var center_sy := sample_surface_y(sum_x, sum_z) - 0.4
	# Central ornate ice-shrine dome sanctuary + flanking fluted glacial spires & curved ice ribs
	add_beveled_box(parent, Vector3(sum_x, center_sy + 1.2, sum_z - 1.5), Vector3(11.0, 4.2, 8.0), slate_rock_mat, Vector3.ZERO, 0.38, "stone")
	add_fluted_column(parent, Vector3(sum_x, center_sy + 6.2, sum_z - 1.5), 4.2, 6.2, glacier_ice_mat, 16, Vector3.ZERO, "ice")
	add_torus(parent, Vector3(sum_x, center_sy + 9.2, sum_z - 1.5), 4.4, 0.38, aurora_crystal_mat, Vector3.ZERO, "ice")
	add_ornate_dome(parent, Vector3(sum_x, center_sy + 9.3, sum_z - 1.5), 4.35, 5.2, aurora_crystal_mat, 14, "ice")
	add_curved_arch(parent, Vector3(sum_x, center_sy + 7.2, sum_z + 2.2), 14.0, 6.2, 0.95, 1.35, glacier_ice_mat, Vector3.ZERO, "ice")
	for i in range(-3, 4):
		if i == 0:
			continue
		var fi := float(i)
		var sh := snappedf(17.0 - absf(fi) * 2.4, 1.0)
		var sx := sum_x + fi * 4.6
		var sz := sum_z - absf(fi) * 1.4
		var sy := sample_surface_y(sx, sz) - 0.5
		var s_mat: Material = aurora_crystal_mat if (absi(i) == 2) else glacier_ice_mat
		add_fluted_column(parent, Vector3(sx, sy + sh * 0.36, sz), 1.35, sh * 0.82, s_mat, 10, Vector3(-8.0, fi * 12.0, -fi * 5.0), "ice")
		add_prism(parent, Vector3(sx, sy + sh * 0.84, sz), Vector3(2.4, sh * 0.34, 2.2), s_mat, Vector3(-8.0, fi * 12.0, -fi * 5.0))


func _add_snowy_pine(
	parent: Node3D,
	base_pos: Vector3,
	s: float,
	trunk_mat: Material,
	spruce_dark_mat: Material,
	spruce_mid_mat: Material,
	snow_cap_mat: Material
) -> void:
	var tree := Node3D.new()
	tree.position = base_pos
	parent.add_child(tree)

	var qs := snappedf(s, 0.12)
	# Tapered pine trunk with root flare
	add_cylinder(tree, Vector3(0.0, 1.05 * qs, 0.0), 0.20 * qs, 0.42 * qs, 3.0 * qs, trunk_mat)
	# Multi-tiered scalloped snow-laden pine boughs (eliminating smooth cones!)
	add_pine_tier(tree, Vector3(0.0, 2.60 * qs, 0.0), 0.42 * qs, 2.15 * qs, 2.15 * qs, spruce_dark_mat, 9, Vector3(0.0, 0.0, 0.0), "foliage")
	add_pine_tier(tree, Vector3(0.0, 2.88 * qs, 0.0), 0.34 * qs, 1.88 * qs, 0.95 * qs, snow_cap_mat, 9, Vector3(0.0, 0.0, 0.0), "snow")

	add_pine_tier(tree, Vector3(0.0, 4.05 * qs, 0.0), 0.28 * qs, 1.65 * qs, 1.95 * qs, spruce_mid_mat, 8, Vector3(0.0, 22.0, 0.0), "foliage")
	add_pine_tier(tree, Vector3(0.0, 4.30 * qs, 0.0), 0.22 * qs, 1.42 * qs, 0.85 * qs, snow_cap_mat, 8, Vector3(0.0, 22.0, 0.0), "snow")

	add_pine_tier(tree, Vector3(0.0, 5.35 * qs, 0.0), 0.08 * qs, 1.18 * qs, 1.72 * qs, spruce_dark_mat, 7, Vector3(0.0, 48.0, 0.0), "foliage")
	add_pine_tier(tree, Vector3(0.0, 5.66 * qs, 0.0), 0.04 * qs, 0.86 * qs, 1.08 * qs, snow_cap_mat, 7, Vector3(0.0, 48.0, 0.0), "snow")


func _nudge_z_outside_chasms(raw_z: float, pad: float = 6.0) -> float:
	var cand := nudge_z_clear_of_chasms(raw_z, pad)
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	cand = clampf(cand, z_min, z_max)
	# Keep obstacles/enemies cleanly off sheer cliff faces & elevator/spring terraces!
	for cs in _cliff_steps:
		var c_z := Z_START - float(cs["t"]) * total_length
		var lo := c_z - 9.0
		var hi := c_z + 9.0
		if cand >= lo and cand <= hi:
			cand = (hi + 1.0) if (absf(hi - cand) <= absf(cand - lo) and hi + 1.0 <= z_max) else maxf(z_min, lo - 1.0)
	return cand


func _populate_level_hazards(parent: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2501
	var max_x := maxf(1.5, path_half_width - 1.3)
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	var used_obs_zs: Array[float] = []
	var upper_obs_anchors: Array[Vector2] = []

	var place_spaced_obs_z := func(raw_z: float) -> float:
		var candidate := _nudge_z_outside_chasms(clampf(raw_z, z_min, z_max), 6.0)
		for shift in [0.0, -6.8, 6.8, -13.6, 13.6, -20.4, 20.4, -27.2, 27.2]:
			var test_z := _nudge_z_outside_chasms(clampf(candidate + shift, z_min, z_max), 6.0)
			var clear := true
			for prev_z in used_obs_zs:
				if absf(test_z - prev_z) < 6.4:
					clear = false
					break
			if clear:
				used_obs_zs.append(test_z)
				return test_z
		used_obs_zs.append(candidate)
		return candidate

	# 0A. Cycle 5 Adult Technical Set-Pieces: Glacial Ice-Wall Barricades + ED Pill pickups!
	var ice_wall_ts: Array[float] = [0.27, 0.48, 0.87]
	var ice_wall_col := Color(0.76, 0.93, 1.0)
	var ice_crack_col := Color(0.18, 0.94, 1.0)
	for w_idx in range(ice_wall_ts.size()):
		var wz: float = _nudge_z_outside_chasms(Z_START - ice_wall_ts[w_idx] * total_length, 6.0)
		var wsp := sample_spine(wz)
		var whw := float(wsp["half_width"])
		var wx := float(wsp["x"])
		var wy := sample_surface_y(wx, wz)
		var wall_w := clampf(whw * 1.65, 5.2, 9.8)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wx, wy, wz),
			wall_w,
			3.6,
			ice_wall_col,
			ice_crack_col,
			_player_node
		)
		if is_instance_valid(wall):
			_terrain_toys.append(wall)
		used_obs_zs.append(wz)
		# Preceding ED Pill (Size-Up 3rd leg!) downhill (+Z) so the player can smash straight through
		var pill_z := _nudge_z_outside_chasms(wz + 9.2, 6.0)
		spawn_ed_pill(pill_z, 0.0)
		used_obs_zs.append(pill_z)
		if w_idx == 0:
			var sign_z := _nudge_z_outside_chasms(wz + 12.6, 6.0)
			var ssp := sample_spine(sign_z)
			var shw := float(ssp["half_width"])
			var sx := float(ssp["x"]) + shw - 0.9
			spawn_sign(
				_course_root,
				Vector3(sx, sample_surface_y(sx, sign_z), sign_z),
				"GLACIAL ICE-WALL AHEAD!\nPOP THE ED PILL & SMASH THROUGH!",
				-18.0
			)

	# 0B. Cycle 5 Adult Technical Set-Piece: Narrow Ice-Ridge Blizzard Squeeze + Wank It + Cast-Anchor SHIFT Tip!
	var squeeze_z: float = _nudge_z_outside_chasms(Z_START - 0.44 * total_length, 12.0)
	_build_ice_ridge_blizzard_squeeze(squeeze_z)
	used_obs_zs.append(squeeze_z)
	used_obs_zs.append(squeeze_z - 5.8)
	var wank_z := _nudge_z_outside_chasms(squeeze_z + 9.2, 6.0)
	spawn_wank_it(wank_z, 0.0)
	used_obs_zs.append(wank_z)
	var tip_z := _nudge_z_outside_chasms(squeeze_z + 12.6, 6.0)
	var tsp := sample_spine(tip_z)
	var thw := float(tsp["half_width"])
	var tx := float(tsp["x"]) - thw + 0.9
	spawn_sign(
		_course_root,
		Vector3(tx, sample_surface_y(tx, tip_z), tip_z),
		"ICE-RIDGE BLIZZARD SQUEEZE!\nGRAB WANK IT TO SHRINK!\nHOLD [SHIFT] TO ANCHOR IN GUSTS!",
		18.0
	)
	# Extra upper-mountain Wank It pickup before the Death Zone gusts
	var upper_wank_z: float = _nudge_z_outside_chasms(Z_START - 0.70 * total_length, 6.0)
	spawn_wank_it(upper_wank_z, 0.0)

	# 0C. Cycle 5 Exhilarating Avalanche Updraft Geysers (GEYSER_BOUNCE, kind = 2) to vault past icy hazards!
	var geyser_ts: Array[float] = [0.18, 0.34, 0.59, 0.70, 0.91]
	for g_idx in range(geyser_ts.size()):
		var gz_raw := Z_START - geyser_ts[g_idx] * total_length
		var gz: float = float(place_spaced_obs_z.call(gz_raw))
		var g_side: float = -1.0 if (g_idx % 2 == 0) else 1.0
		var gx_off: float = g_side * rng.randf_range(0.15, 0.48) * max_x
		spawn_themed_obstacle(gz, gx_off, _build_avalanche_updraft_visual(), {
			"kind": 2,
			"knock_impulse": 19.5,
			"burst_interval": 2.6,
			"zone_radius": 2.85,
		})
		if g_idx == 0:
			var gsign_z := _nudge_z_outside_chasms(gz + 7.5, 6.0)
			var gsp := sample_spine(gsign_z)
			var ghw := float(gsp["half_width"])
			var gsx := float(gsp["x"]) - ghw + 0.9
			spawn_sign(
				_course_root,
				Vector3(gsx, sample_surface_y(gsx, gsign_z), gsign_z),
				"AVALANCHE UPDRAFT GEYSERS!\nHIT FROM DOWNHILL TO SKY-VAULT!",
				18.0
			)

	# 1. 18 Frost Wolves chasing & latching onto the third leg with icy fangs + red spray!
	var wolf_ts: Array[float] = progressive_ts(18, 0.05, 0.94, 1.65, 2101)
	for idx in range(wolf_ts.size()):
		var wt: float = wolf_ts[idx]
		var wz: float = _nudge_z_outside_chasms(Z_START - wt * total_length, 6.0)
		var side: float = -1.0 if (idx % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.28, 1.0) * max_x
		spawn_themed_biter(wz, x_off, _build_frost_wolf_visual(), {
			"name": "Frost Wolf",
			"patrol_radius": 4.2,
			"move_speed": 4.1,
			"detect_radius": 8.2,
			"latch_duration": 1.85,
			"tug_force": 36.0,
			"hit_radius": 1.05,
		})

	# 2. 9 Abominable Alpine Yetis patrolling across the snowy ridge & knocking player back!
	var yeti_ts: Array[float] = progressive_ts(9, 0.16, 0.94, 1.85, 2201)
	for idx in range(yeti_ts.size()):
		var yt: float = yeti_ts[idx]
		var yz: float = _nudge_z_outside_chasms(Z_START - yt * total_length, 6.0)
		var side: float = 1.0 if (idx % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.20, 0.72) * max_x
		spawn_themed_patrol(yz, x_off, _build_abominable_yeti_visual(), {
			"name": "Abominable Alpine Yeti",
			"patrol_radius": 4.6,
			"move_speed": 2.9,
			"knockback_impulse": 22.0,
			"hit_radius": 1.55,
			"cooldown": 2.4,
		})

	# 3. 12 Alpine Blizzard Vortexes launching climbers sky-high (GEYSER_BOUNCE, kind = 2)
	var wind_ts: Array[float] = progressive_ts(12, 0.07, 0.93, 1.7, 2301)
	for idx in range(wind_ts.size()):
		var gz: float = float(place_spaced_obs_z.call(Z_START - wind_ts[idx] * total_length))
		var dir_sign: float = (1.0 if idx % 2 == 0 else -1.0)
		var x_off: float = -dir_sign * rng.randf_range(0.18, 0.85) * max_x
		spawn_themed_obstacle(gz, x_off, _build_blizzard_vortex_visual(), {
			"kind": 2,
			"burst_interval": 2.25 + float(idx % 3) * 0.2,
			"zone_radius": 3.1,
			"knock_impulse": 28.0 + float(idx % 3) * 2.0,
		})
		if difficulty_at_z(gz) > 0.6:
			upper_obs_anchors.append(Vector2(gz, x_off))

	# 4. 11 Runaway Alpine Snowplows sweeping across the trail (MOVING_CROSSER)
	var plow_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 2401)
	for idx in range(plow_ts.size()):
		var pz: float = float(place_spaced_obs_z.call(Z_START - plow_ts[idx] * total_length))
		var x_off: float = rng.randf_range(-0.22, 0.22) * max_x
		spawn_themed_obstacle(pz, x_off, _build_alpine_snowplow_visual(), {
			"kind": 1,
			"speed": 1.85 + float(idx % 3) * 0.14,
			"travel_span": maxf(3.2, max_x - absf(x_off)),
			"knock_impulse": 19.5,
			"zone_radius": 2.15,
		})
		if difficulty_at_z(pz) > 0.6:
			upper_obs_anchors.append(Vector2(pz, x_off))

	# 5. Pair 4 extra Frost Wolves near upper obstacles (t > 0.6) for an intense summit push
	var pair_count := mini(4, upper_obs_anchors.size())
	for p_idx in range(pair_count):
		var anchor_idx := int((float(p_idx) + 0.5) * float(upper_obs_anchors.size()) / float(pair_count))
		var anchor: Vector2 = upper_obs_anchors[clampi(anchor_idx, 0, upper_obs_anchors.size() - 1)]
		var flank_side: float = (-signf(anchor.y) if absf(anchor.y) > 0.8 else (1.0 if p_idx % 2 == 0 else -1.0))
		var bz: float = _nudge_z_outside_chasms(anchor.x + 3.4, 6.0)
		var bx: float = flank_side * rng.randf_range(0.45, 0.95) * max_x
		spawn_themed_biter(bz, bx, _build_frost_wolf_visual(), {
			"name": "Frost Wolf",
			"patrol_radius": 3.8,
			"move_speed": 4.2,
			"detect_radius": 8.2,
			"latch_duration": 1.85,
			"tug_force": 36.0,
			"hit_radius": 1.05,
		})

	# 6. Adult Late Platformer Set-Pieces built directly into real cliff_steps & carved void_gaps!
	_build_snowy_platformer_challenges(parent)


func _build_snowy_platformer_challenges(parent: Node3D) -> void:
	## 6+ Adult Late Snowy Alps platformer set-pieces built directly into
	## 2 REAL sheer vertical cliff steps (t=0.22 +6.4m, t=0.62 +6.6m) and 4 TRUE
	## carved void gaps (t=0.37..0.3975, 0.54..0.5625, 0.72..0.7475, 0.79..0.8175),
	## plus an Overhead Swinging Avalanche Pendulum at t=0.89!
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.22, +6.4m) — Alpine Gondola Vertical Elevator!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.22 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.2, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.6, -1.0, "SHEER GLACIER WALL!\nRIDE THE ALPINE GONDOLA ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("snowy", elev_deck_size),
		{
			"name": "SnowyGondolaElevator",
			"speed": 2.1,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.37..0.3975, 16.5m crevasse) — 2-Deck Opposite-Phase Glacier Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.37 * total_length
	var vg1_z_end := Z_START - 0.3975 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "GLACIER CREVASSE!\nHOP ACROSS THE DRIFTING ICE SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("snowy", shut_size),
		{
			"name": "SnowyGlacierShuttle_1",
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
		PlatformThemeFactory.make_deck_visual("snowy", shut_size),
		{
			"name": "SnowyGlacierShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.54..0.5625, 13.5m crevasse) — Weight-Reactive Alpine Timber Seesaw Bridge!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.54 * total_length
	var vg2_z_end := Z_START - 0.5625 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var seesaw_size := Vector3(5.0, 0.55, 13.8)
	place_plat_sign.call(vg2_z_start + 5.0, -1.0, "ALPINE SEESAW BRIDGE!\nKEEP MOVING AS THE TIMBER TIPS!")

	register_moving_platform(MovingPlatformKit.spawn_seesaw(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), (vg2_y_start + vg2_y_end) * 0.5 - 0.10, vg2_mid_z),
		seesaw_size,
		PlatformThemeFactory.make_deck_visual("snowy", seesaw_size, Color(0.74, 0.50, 0.24)),
		{
			"name": "SnowyTimberSeesawBridge",
			"tilt_axis": "x",
			"max_tilt_deg": 14.0,
			"stiffness": 4.5,
			"damping": 3.8,
			"torque_gain": 2.8,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.62, +6.6m) — Twin Alpine Spring-Pads!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.62 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "HIGH ICE CLIFF!\nHIT AN ALPINE SPRING-PAD TO LAUNCH UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.0, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("snowy", 2.2),
			{
				"name": "SnowyCliffSpringPad_%d" % (s_i + 1),
				"callout": "ALPINE CLIFF LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.72..0.7475, 16.5m crevasse) — 2 Living Alpine Yeti/St. Bernard Carriers!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.72 * total_length
	var vg3_z_end := Z_START - 0.7475 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var carrier_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg3_z_start + 5.2, -1.0, "DEEP AURORA CHASM!\nRIDE THE ST. BERNARD RESCUE CARRIERS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg3_z_start, vg3_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg3_y_start, vg3_y_end, frac) + 0.12, cz),
			2.8,
			carrier_deck,
			PlatformThemeFactory.make_npc_carrier_visual("snowy", carrier_deck),
			{
				"name": "SnowyRescueCarrier_%d" % (c_i + 1),
				"speed": 1.48,
				"pause_sec": 0.75,
				"phase": 0.0 if c_i == 0 else 4.53,
				"bob_height": 0.16,
				"bob_freq": 4.4,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.79..0.8175, 16.5m crevasse) — 3-Tile Crumbling Ice-Slab Sprint!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.79 * total_length
	var vg4_z_end := Z_START - 0.8175 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var crumble_size := Vector3(5.0, 0.55, 4.6)
	var crumble_fracs: Array[float] = [0.22, 0.50, 0.78]
	var crumble_x_offs: Array[float] = [-0.7, 0.7, -0.3]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "CRACKED ICE-SLAB CHASM!\nSPRINT ACROSS BEFORE THEY SHATTER!")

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
			PlatformThemeFactory.make_deck_visual("snowy", crumble_size),
			{
				"name": "SnowyCrumblingIceSlab_%d" % (c_idx + 1),
				"crumble_delay": 1.9,
				"reform_delay": 3.4,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID-GROUND FINALE (t = 0.89) — Overhead Swinging Avalanche Pendulum!
	# -------------------------------------------------------------------------
	var pend_z := Z_START - 0.89 * total_length
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 6.2
	var pend_bob_r := 1.2
	var pend_pivot_y := pend_y + pend_arm + 1.25
	place_plat_sign.call(pend_z + 6.5, -1.0, "AVALANCHE PENDULUM!\nTIME YOUR DASH UNDER THE ICE BALL!")

	# Grounded timber-and-glacier gantry supporting the overhead pendulum pivot
	var gantry_wood := make_mat(Color(0.36, 0.24, 0.15), 0.86)
	var gantry_ice := make_mat(Color(0.46, 0.88, 0.98), 0.18, 0.14, Color(0.18, 0.78, 0.96), 0.55)
	var gantry_half_x := path_half_width + 2.0
	for g_side: float in [-1.0, 1.0]:
		var gx := pend_x + g_side * gantry_half_x
		var g_bot := sample_surface_y(gx, pend_z) - 1.6
		var g_h := maxf(4.0, (pend_pivot_y + 0.6) - g_bot)
		add_fluted_column(parent, Vector3(gx, g_bot + g_h * 0.5, pend_z), 0.44, g_h, gantry_wood, 8, Vector3.ZERO, "wood")
	add_beveled_box(parent, Vector3(pend_x, pend_pivot_y + 0.35, pend_z), Vector3(gantry_half_x * 2.0 + 1.2, 0.72, 0.95), gantry_ice, Vector3.ZERO, 0.12, "ice")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pend_pivot_y, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("snowy", pend_arm, pend_bob_r),
		{
			"name": "SnowyAvalanchePendulum",
			"swing_axis": "z",
			"max_angle_deg": 48.0,
			"speed": 1.85,
			"knock_speed": 14.0,
			"visual_at_pivot": true,
		}
	))


func _build_frost_wolf_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "FrostWolf"

	var fur_ice := make_mat(Color(0.84, 0.93, 1.0), 0.78)
	var fur_frost := make_mat(Color(0.58, 0.78, 0.94), 0.72)
	var eye_cyan := make_mat(Color(0.24, 0.96, 1.0), 0.14, 0.0, Color(0.20, 0.95, 1.0), 1.8)
	var fang_white := make_mat(Color(0.98, 0.99, 1.0), 0.25)
	var nose_dark := make_mat(Color(0.10, 0.14, 0.20), 0.30)

	# Sleek lupine body & frosted shoulder ruff (facing +Z)
	add_capsule(root, Vector3(0.0, 0.54, -0.04), 0.28, 1.05, fur_ice, Vector3(90.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.62, 0.26), 0.32, fur_frost, Vector3(1.0, 0.95, 0.85))
	# Four agile snow-running legs
	for lx in [-0.20, 0.20]:
		for lz in [-0.34, 0.32]:
			add_cylinder(root, Vector3(lx, 0.24, lz), 0.065, 0.08, 0.48, fur_ice)
	# Bushy frost tail
	add_capsule(root, Vector3(0.0, 0.60, -0.74), 0.11, 0.56, fur_frost, Vector3(48.0, 0.0, 0.0))
	# Head, pointed ears, beveled snapping snout, curved fangs & glowing cyan eyes
	add_sphere(root, Vector3(0.0, 0.76, 0.56), 0.22, fur_ice)
	add_prism(root, Vector3(-0.13, 1.00, 0.52), Vector3(0.10, 0.22, 0.10), fur_frost, Vector3(-8.0, 0.0, 12.0))
	add_prism(root, Vector3(0.13, 1.00, 0.52), Vector3(0.10, 0.22, 0.10), fur_frost, Vector3(-8.0, 0.0, -12.0))
	add_beveled_box(root, Vector3(0.0, 0.70, 0.80), Vector3(0.20, 0.16, 0.28), fur_ice, Vector3.ZERO, 0.04, "organic")
	add_sphere(root, Vector3(0.0, 0.74, 0.95), 0.045, nose_dark)
	add_sphere(root, Vector3(-0.10, 0.82, 0.73), 0.045, eye_cyan)
	add_sphere(root, Vector3(0.10, 0.82, 0.73), 0.045, eye_cyan)
	add_horn(root, Vector3(-0.06, 0.64, 0.88), 0.026, 0.14, fang_white, 0.18, Vector3(180.0, 0.0, 0.0), "organic")
	add_horn(root, Vector3(0.06, 0.64, 0.88), 0.026, 0.14, fang_white, 0.18, Vector3(180.0, 0.0, 0.0), "organic")
	return root


func _build_abominable_yeti_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "AbominableAlpineYeti"

	var fur_white := make_mat(Color(0.92, 0.96, 1.0), 0.88)
	var face_ice := make_mat(Color(0.56, 0.76, 0.90), 0.62)
	var horn_glacier := make_mat(Color(0.36, 0.88, 1.0), 0.18, 0.16, Color(0.20, 0.80, 0.98), 0.85)
	var eye_glow := make_mat(Color(0.26, 0.96, 1.0), 0.12, 0.0, Color(0.20, 0.94, 1.0), 1.9)
	var fang_mat := make_mat(Color(0.98, 0.99, 1.0), 0.28)

	# Massive yeti feet & pillar legs
	add_sphere(root, Vector3(-0.38, 0.18, 0.10), 0.24, fur_white, Vector3(1.0, 0.72, 1.35))
	add_sphere(root, Vector3(0.38, 0.18, 0.10), 0.24, fur_white, Vector3(1.0, 0.72, 1.35))
	add_capsule(root, Vector3(-0.36, 0.58, 0.0), 0.24, 0.72, fur_white)
	add_capsule(root, Vector3(0.36, 0.58, 0.0), 0.24, 0.72, fur_white)
	# Hulking torso & shaggy shoulders
	add_sphere(root, Vector3(0.0, 1.24, 0.0), 0.74, fur_white, Vector3(1.16, 1.05, 0.92))
	add_sphere(root, Vector3(0.0, 1.66, 0.08), 0.54, fur_white, Vector3(1.26, 0.68, 0.88))
	# Huge snow-crushing arms & fists raised forward
	add_capsule(root, Vector3(-0.88, 1.36, 0.28), 0.22, 0.92, fur_white, Vector3(-42.0, 0.0, 26.0))
	add_capsule(root, Vector3(0.88, 1.36, 0.28), 0.22, 0.92, fur_white, Vector3(-42.0, 0.0, -26.0))
	add_sphere(root, Vector3(-1.02, 1.02, 0.68), 0.26, face_ice)
	add_sphere(root, Vector3(1.02, 1.02, 0.68), 0.26, face_ice)
	# Fierce head, sculpted curved icy horns, glowing cyan eyes & curved tusks
	add_sphere(root, Vector3(0.0, 2.08, 0.14), 0.46, fur_white)
	add_sphere(root, Vector3(0.0, 2.02, 0.44), 0.30, face_ice, Vector3(1.08, 0.84, 0.65))
	add_sphere(root, Vector3(-0.15, 2.12, 0.58), 0.068, eye_glow)
	add_sphere(root, Vector3(0.15, 2.12, 0.58), 0.068, eye_glow)
	add_horn(root, Vector3(-0.11, 1.78, 0.60), 0.042, 0.20, fang_mat, 0.24, Vector3(12.0, 0.0, 12.0), "organic")
	add_horn(root, Vector3(0.11, 1.78, 0.60), 0.042, 0.20, fang_mat, 0.24, Vector3(12.0, 0.0, -12.0), "organic")
	add_horn(root, Vector3(-0.36, 2.30, 0.12), 0.11, 0.72, horn_glacier, 0.38, Vector3(-16.0, 14.0, 40.0), "ice")
	add_horn(root, Vector3(0.36, 2.30, 0.12), 0.11, 0.72, horn_glacier, 0.38, Vector3(-16.0, -14.0, -40.0), "ice")
	return root


func _build_blizzard_vortex_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "AlpineBlizzardVortex"

	var swirl_white := make_mat(Color(0.92, 0.97, 1.0), 0.85, 0.0, Color(0.55, 0.88, 1.0), 0.45, 0.48)
	var vortex_cyan := make_mat(Color(0.42, 0.88, 1.0), 0.30, 0.05, Color(0.28, 0.86, 1.0), 0.95, 0.52)
	var ice_shard := make_mat(Color(0.75, 0.95, 1.0), 0.18, 0.15, Color(0.32, 0.90, 1.0), 0.80)

	# Stacked translucent snow-funnel tiers (rotates rapidly around Y in WIND_CONVEYOR)
	add_cylinder(root, Vector3(0.0, 0.55, 0.0), 1.35, 0.65, 1.10, swirl_white)
	add_cylinder(root, Vector3(0.0, 1.65, 0.0), 2.05, 1.25, 1.25, vortex_cyan)
	add_cylinder(root, Vector3(0.0, 2.85, 0.0), 2.75, 1.85, 1.30, swirl_white)
	# Orbiting crystal snow shards for crisp spinning readability
	for i in range(6):
		var ang := float(i) * (TAU / 6.0)
		var r := 1.25 + float(i % 3) * 0.55
		var y := 0.75 + float(i) * 0.45
		add_prism(root, Vector3(cos(ang) * r, y, sin(ang) * r), Vector3(0.34, 0.62, 0.24), ice_shard, Vector3(18.0, rad_to_deg(ang), 24.0))
	return root


func _build_alpine_snowplow_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "RunawayAlpineSnowplow"

	var cab_red := make_mat(Color(0.88, 0.18, 0.14), 0.34, 0.25)
	var blade_yellow := make_mat(Color(0.98, 0.76, 0.12), 0.32, 0.45)
	var steel_mat := make_mat(Color(0.68, 0.74, 0.80), 0.26, 0.82)
	var tread_black := make_mat(Color(0.11, 0.12, 0.14), 0.88)
	var glass_mat := make_mat(Color(0.24, 0.42, 0.56), 0.15, 0.45)
	var beacon_amber := make_mat(Color(1.0, 0.68, 0.10), 0.18, 0.0, Color(1.0, 0.62, 0.08), 2.1)

	# Heavy beveled rubber snow-cat treads + torus drive sprockets along X
	add_beveled_box(root, Vector3(0.0, 0.32, -0.78), Vector3(2.85, 0.62, 0.46), tread_black, Vector3.ZERO, 0.14, "rubber")
	add_beveled_box(root, Vector3(0.0, 0.32, 0.78), Vector3(2.85, 0.62, 0.46), tread_black, Vector3.ZERO, 0.14, "rubber")
	for wx in [-1.05, 0.0, 1.05]:
		for wz in [-0.78, 0.78]:
			add_torus(root, Vector3(wx, 0.32, wz), 0.20, 0.06, steel_mat, Vector3(90.0, 0.0, 0.0), "metal")
	# Beveled red chassis & armored alpine cab
	add_beveled_box(root, Vector3(0.0, 0.82, 0.0), Vector3(2.65, 0.68, 1.52), cab_red, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(root, Vector3(-0.15, 1.48, 0.0), Vector3(1.80, 0.74, 1.44), cab_red, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(root, Vector3(-0.15, 1.50, 0.0), Vector3(1.86, 0.42, 1.24), glass_mat, Vector3.ZERO, 0.06, "glass")
	# Glowing amber hazard beacon on cab roof
	add_cylinder(root, Vector3(-0.15, 2.02, 0.0), 0.18, 0.22, 0.32, beacon_amber)
	# Dual angled beveled yellow/steel snowplow blades on both ends for bidirectional sweeps!
	for sx in [-1.0, 1.0]:
		add_beveled_box(root, Vector3(sx * 1.58, 0.56, 0.0), Vector3(0.24, 0.92, 2.15), blade_yellow, Vector3(0.0, 0.0, sx * 16.0), 0.05, "metal")
		add_beveled_box(root, Vector3(sx * 1.66, 0.16, 0.0), Vector3(0.15, 0.16, 2.18), steel_mat, Vector3.ZERO, 0.03, "metal")
	return root


func _build_ice_ridge_blizzard_squeeze(z_entry: float) -> void:
	## Twin glacial ice-ridge pinch gates forming a tight central squeeze corridor (2.7m gap)
	## so grabbing the preceding Wank It pickup + holding SHIFT in gusts feels rewarding.
	var ice_wall_mat := make_mat(Color(0.54, 0.86, 0.98), 0.22, 0.14, Color(0.16, 0.72, 0.94), 0.45)
	var ice_core_mat := make_mat(Color(0.84, 0.95, 1.0), 0.52, 0.06)
	var aurora_trim_mat := make_mat(Color(0.24, 0.96, 0.88), 0.16, 0.18, Color(0.18, 0.94, 0.86), 1.35)
	var gap_half := 1.35

	for gate_i in range(2):
		var gz := z_entry - float(gate_i) * 5.8
		var sp := sample_spine(gz)
		var cx := float(sp["x"])
		var hw := float(sp["half_width"])
		var wall_w := maxf(1.4, hw + 0.5 - gap_half)
		var wall_h := 3.8
		var wall_d := 1.85

		for side: float in [-1.0, 1.0]:
			var inner_x := cx + side * gap_half
			var wx := inner_x + side * (wall_w * 0.5)
			var gy := sample_surface_y(wx, gz)
			# Solid Jolt-safe glacial ice block narrowing the trail
			add_box(
				_hazards_root,
				Vector3(wx, gy + wall_h * 0.5 - 0.35, gz),
				Vector3(wall_w, wall_h, wall_d),
				ice_wall_mat,
				Vector3.ZERO,
				true
			)
			# High-poly visual glacier crest & aurora crystal edge beacon
			add_fluted_column(
				_hazards_root,
				Vector3(inner_x + side * 0.45, gy + 2.3, gz),
				0.58,
				4.8,
				ice_core_mat,
				8,
				Vector3(0.0, float(gate_i) * 20.0, -side * 6.0),
				"ice"
			)
			add_prism(
				_hazards_root,
				Vector3(inner_x + side * 0.45, gy + 4.95, gz),
				Vector3(0.95, 1.45, 0.95),
				aurora_trim_mat
			)


func _build_avalanche_updraft_visual() -> Node3D:
	## Sculpted glacial snow-vent crater with glowing cyan/aurora updraft rings & rising crystal plume.
	var root := Node3D.new()
	root.name = "AvalancheUpdraftGeyser"

	var vent_stone := make_mat(Color(0.24, 0.32, 0.42), 0.78, 0.12)
	var snow_rim := make_mat(Color(0.92, 0.97, 1.0), 0.80)
	var updraft_cyan := make_mat(Color(0.26, 0.94, 1.0), 0.18, 0.10, Color(0.20, 0.92, 1.0), 1.85, 0.68)
	var updraft_aurora := make_mat(Color(0.28, 0.98, 0.84), 0.16, 0.10, Color(0.22, 0.96, 0.82), 1.65, 0.54)

	# Grounded glacial crater rim
	add_cylinder(root, Vector3(0.0, 0.22, 0.0), 1.35, 1.75, 0.44, vent_stone)
	add_torus(root, Vector3(0.0, 0.40, 0.0), 1.42, 0.22, snow_rim, Vector3.ZERO, "snow")
	# Glowing vertical avalanche updraft plume + rising concentric wind rings
	add_cylinder(root, Vector3(0.0, 1.55, 0.0), 1.15, 0.72, 2.35, updraft_cyan)
	add_torus(root, Vector3(0.0, 0.95, 0.0), 1.25, 0.10, updraft_aurora, Vector3.ZERO, "ice")
	add_torus(root, Vector3(0.0, 1.85, 0.0), 1.55, 0.09, updraft_cyan, Vector3.ZERO, "ice")
	add_torus(root, Vector3(0.0, 2.65, 0.0), 1.85, 0.08, updraft_aurora, Vector3.ZERO, "ice")
	return root
