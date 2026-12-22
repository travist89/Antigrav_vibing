extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 7: 7. Infinite Shibuya Escalator
## Out of Order Forever — 540m of neon cyberpunk broken subway escalator,
## guided by Shiba-Senpai through rainy Tokyo megatowers up to Shibuya Sky!


static func get_level_info() -> Dictionary:
	return {
		"id": "tokyo_escalator",
		"name": "7. Infinite Shibuya Escalator",
		"subtitle": "Out of Order Forever — 540m of neon cyberpunk broken subway escalator!",
		"mascot_name": "Shiba-Senpai",
		"length_m": 540,
		"height_m": 180,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 540.0,
		"height": 180.0,
		"half_width": 6.0,
		"friction": 0.86,
		"roughness": 0.38,
		"metallic": 0.45,
		"terrain_pattern": 5,
		"terrain_detail_scale": 0.72,
		"terrain_bump": 1.0,
		"terrain_accent": Color(0.28, 0.34, 0.48),
		"crack_emission_color": Color(0.10, 0.92, 1.0),
		"crack_emission_strength": 1.65,
		"guard_curb_height": 0.44,
		"off_path_margin": 0.75,
		"fall_depth_margin": 2.8,
		"pad_edge_margin": 0.48,
		"off_path_death_reason": "FELL OFF THE SHIBUYA ESCALATOR!",
		"path_color": Color(0.24, 0.27, 0.34),
		"path_stripe_color": Color(0.99, 0.84, 0.14),
		"shoulder_color": Color(0.14, 0.56, 0.72),
		"slope_color": Color(0.09, 0.10, 0.18),
		"cliff_color": Color(0.04, 0.04, 0.10),
		"pad_color": Color(0.20, 0.23, 0.31),
		"summit_accent": Color(0.12, 0.92, 0.98),
		"mascot_accent": Color(1.0, 0.24, 0.68),
		"opening_sign": "OUT OF ORDER FOREVER!\n540m OF BROKEN ESCALATOR AHEAD!",
		"mascot_name": "Shiba-Senpai",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — SUBWAY LEVEL B4",
				"sign_text": "ESCALATOR TEMPORARILY STAIRS.\nSORRY FOR THE CONVENIENCE!",
				"mascot_quote": "GANBATTE! DON'T MISS THE LAST TRAIN TO THE ROOFTOP, SENPAI!",
				"cheer_quotes": [
					"GANBATTE! DON'T MISS THE LAST TRAIN TO THE ROOFTOP, SENPAI!",
					"KEEP MOVING UP 7. INFINITE SHIBUYA ESCALATOR!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"STAND ON THE LEFT, DRAG YOUR GIANT LEG ON THE RIGHT!"
				]
			},
			{
				"t": 0.32,
				"title": "32% — VENDING MACHINE DECK",
				"sign_text": "GRAB A BOSS COFFEE!\nONLY 400 MORE METERS OF STEPS!",
				"mascot_quote": "SUCH CLIMB! VERY LEG! WOW! YOUR CARDIO STATS JUST LEVELED UP!",
				"cheer_quotes": [
					"SUCH CLIMB! VERY LEG! WOW! YOUR CARDIO STATS JUST LEVELED UP!",
					"KEEP MOVING UP 7. INFINITE SHIBUYA ESCALATOR!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ONE HOT CAN OF COFFEE EQUALS PLUS TEN LEG-DRAG POWER!"
				]
			},
			{
				"t": 0.50,
				"title": "50% — NEON RAMEN PLAZA",
				"sign_text": "HALFWAY TO SHIBUYA SKY!\nTHE BROTH SMELLS LIKE VICTORY!",
				"mascot_quote": "HALFWAY UP THE BROKEN ESCALATOR! TAKE A BOW — THEN KEEP GRINDING!",
				"cheer_quotes": [
					"HALFWAY UP THE BROKEN ESCALATOR! TAKE A BOW — THEN KEEP GRINDING!",
					"KEEP MOVING UP 7. INFINITE SHIBUYA ESCALATOR!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"EXTRA TONKOTSU ENERGY FOR THE SECOND HALF, SENPAI!"
				]
			},
			{
				"t": 0.68,
				"title": "68% — ARCADE OVERPASS",
				"sign_text": "INSERT COIN TO CONTINUE?\nNO — YOU'VE GOT INFINITE GRIT!",
				"mascot_quote": "SHIBUYA'S NEON LIGHTS ARE NOTHING COMPARED TO YOUR SHINING RESOLVE!",
				"cheer_quotes": [
					"SHIBUYA'S NEON LIGHTS ARE NOTHING COMPARED TO YOUR SHINING RESOLVE!",
					"KEEP MOVING UP 7. INFINITE SHIBUYA ESCALATOR!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HIGH SCORE ALERT: MOST STUBBORN THIRD LEG IN TOKYO!"
				]
			},
			{
				"t": 0.85,
				"title": "85% — PENTHOUSE SKYBRIDGE",
				"sign_text": "THE ROOFTOP HELIPAD IS IN SIGHT!\nOUT-CLIMB THE SKYLINE!",
				"mascot_quote": "LAST FLOOR, LEGEND! THE WHOLE TOKYO SKYLINE IS CHEERING FOR YOU!",
				"cheer_quotes": [
					"LAST FLOOR, LEGEND! THE WHOLE TOKYO SKYLINE IS CHEERING FOR YOU!",
					"KEEP MOVING UP 7. INFINITE SHIBUYA ESCALATOR!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"EVEN THE SHINKANSEN CAN'T MATCH THAT UPHILL HUSTLE!"
				]
			}
		],
		"summit_title": "SHIBUYA SKY ROOFTOP",
		"summit_sign_text": "TOP FLOOR REACHED!\n180m BROKEN ESCALATOR BEATEN!",
		"summit_mascot_quote": "BORK BORK! YOU BEAT THE INFINITE ESCALATOR — PROMOTION GRANTED!",
		"boulder_ts": [0.18, 0.45, 0.66, 0.93],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.37, "t_end": 0.4006},
			{"t_start": 0.535, "t_end": 0.5637},
			{"t_start": 0.715, "t_end": 0.7456},
			{"t_start": 0.785, "t_end": 0.8156},
		],
		"cliff_steps": [
			{"t": 0.22, "height": 6.5},
			{"t": 0.625, "height": 6.6},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_07_tokyo_escalator",
		"sky_top": Color(0.012, 0.018, 0.042),
		"sky_horizon": Color(0.05, 0.08, 0.16),
		"ground_bottom": Color(0.008, 0.012, 0.024),
		"ground_horizon": Color(0.04, 0.06, 0.12),
		"ground_mist_color": Color(0.06, 0.09, 0.18),
		"sky_energy": 0.32,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.24,
		"cloud_drift_speed": 0.0046,
		"cloud_lit_color": Color(0.24, 0.42, 0.62),
		"cloud_shadow_color": Color(0.03, 0.04, 0.09),
		"cloud_silver_lining": 0.52,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 36.0,
		"sun_disc_color": Color(0.70, 0.84, 1.0),
		"sun_disc_intensity": 0.28,
		"mie_intensity": 0.08,
		"horizon_haze_color": Color(0.07, 0.11, 0.20),
		"horizon_haze_strength": 0.22,
		"ambient_sky_contrib": 0.55,
		"ambient_color": Color(0.10, 0.14, 0.24),
		"ambient_energy": 0.34,
		"tonemap_exposure": 0.88,
		"tonemap_white": 5.5,
		"ssao_enabled": true,
		"ssao_intensity": 2.25,
		"ssao_radius": 1.45,
		"fog_enabled": true,
		"fog_color": Color(0.045, 0.065, 0.13),
		"fog_light_energy": 0.62,
		"fog_density": 0.0021,
		"fog_depth_begin": 65.0,
		"fog_depth_end": 600.0,
		"fog_aerial": 0.40,
		"sun_color": Color(0.68, 0.82, 1.0),
		"sun_energy": 0.52,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-42.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.84,
		"glow_strength": 0.98,
		"glow_bloom": 0.35,
		"glow_hdr_threshold": 0.88,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.22,
		"adjustment_saturation": 1.24,
	})


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.5) * 16.0 + sin(t * TAU * 0.5) * 8.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.15), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ShibaSenpai_%d" % milestone_idx

	var gold_fur := make_mat(Color(0.86, 0.55, 0.22), 0.78)
	var cream_fur := make_mat(Color(0.97, 0.93, 0.82), 0.80)
	var inner_ear := make_mat(Color(0.92, 0.68, 0.64), 0.75)
	var nose_mat := make_mat(Color(0.09, 0.08, 0.10), 0.25, 0.15)
	var collar_white := make_mat(Color(0.96, 0.97, 0.99), 0.50)
	var tie_red := make_mat(Color(0.88, 0.12, 0.18), 0.42, 0.08, Color(0.45, 0.04, 0.08), 0.18)
	var visor_glow := 1.15 + float(milestone_idx) * 0.15
	var visor_cyan := make_mat(Color(0.18, 0.96, 1.0), 0.12, 0.35, Color(0.10, 0.92, 1.0), visor_glow)
	var chrome_mat := make_mat(Color(0.82, 0.86, 0.92), 0.22, 0.85)

	# Hind paws resting cleanly at y = 0, facing +Z
	add_sphere(root, Vector3(-0.22, 0.10, 0.08), 0.14, cream_fur, Vector3(1.0, 0.72, 1.35))
	add_sphere(root, Vector3(0.22, 0.10, 0.08), 0.14, cream_fur, Vector3(1.0, 0.72, 1.35))

	# Stubby golden legs
	add_capsule(root, Vector3(-0.22, 0.34, 0.02), 0.13, 0.44, gold_fur)
	add_capsule(root, Vector3(0.22, 0.34, 0.02), 0.13, 0.44, gold_fur)

	# Plump toasted-golden torso & cream Shiba belly
	add_sphere(root, Vector3(0.0, 0.92, 0.0), 0.52, gold_fur, Vector3(1.05, 1.18, 0.95))
	add_sphere(root, Vector3(0.0, 0.88, 0.22), 0.38, cream_fur, Vector3(0.96, 1.16, 0.82))

	# Cheering arms with cream paws
	add_capsule(root, Vector3(-0.56, 1.08, 0.12), 0.11, 0.52, gold_fur, Vector3(-24.0, 0.0, 46.0))
	add_capsule(root, Vector3(0.56, 1.08, 0.12), 0.11, 0.52, gold_fur, Vector3(-24.0, 0.0, -46.0))
	add_sphere(root, Vector3(-0.74, 1.24, 0.24), 0.11, cream_fur)
	add_sphere(root, Vector3(0.74, 1.24, 0.24), 0.11, cream_fur)

	# Crisp salaryman shirt collar & sculpted red necktie
	add_torus(root, Vector3(0.0, 1.38, 0.02), 0.30, 0.075, collar_white, Vector3.ZERO, "fabric")
	add_torus(root, Vector3(0.0, 1.34, 0.02), 0.32, 0.025, visor_cyan, Vector3.ZERO, "neon")
	add_beveled_box(root, Vector3(0.0, 1.31, 0.34), Vector3(0.15, 0.14, 0.10), tie_red, Vector3.ZERO, 0.025, "fabric")
	add_beveled_box(root, Vector3(0.0, 1.00, 0.44), Vector3(0.16, 0.52, 0.065), tie_red, Vector3(-11.0, 0.0, 0.0), 0.018, "fabric")
	add_horn(root, Vector3(0.0, 0.78, 0.48), 0.08, 0.18, tie_red, 0.06, Vector3(172.0, 0.0, 0.0), "fabric")

	# Plump Shiba head, puffy cream cheeks, snout, and glossy black nose
	add_sphere(root, Vector3(0.0, 1.74, 0.04), 0.45, gold_fur, Vector3(1.08, 0.96, 1.02))
	add_sphere(root, Vector3(-0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.0, 1.64, 0.43), 0.18, cream_fur, Vector3(1.05, 0.80, 1.18))
	add_sphere(root, Vector3(0.0, 1.69, 0.60), 0.065, nose_mat, Vector3(1.15, 0.85, 0.90))

	# Sculpted perky curved Shiba ears (outer golden + inner pink)
	add_horn(root, Vector3(-0.26, 2.02, 0.02), 0.14, 0.36, gold_fur, 0.14, Vector3(10.0, 12.0, 18.0), "organic")
	add_horn(root, Vector3(0.26, 2.02, 0.02), 0.14, 0.36, gold_fur, 0.14, Vector3(10.0, -12.0, -18.0), "organic")
	add_horn(root, Vector3(-0.26, 2.04, 0.08), 0.08, 0.23, inner_ear, 0.12, Vector3(10.0, 12.0, 18.0), "organic")
	add_horn(root, Vector3(0.26, 2.04, 0.08), 0.08, 0.23, inner_ear, 0.12, Vector3(10.0, -12.0, -18.0), "organic")

	# Sleek curved glowing cyan cyberpunk visor shades
	add_beveled_box(root, Vector3(0.0, 1.80, 0.42), Vector3(0.76, 0.18, 0.14), visor_cyan, Vector3.ZERO, 0.035, "neon")
	add_curved_arch(root, Vector3(0.0, 1.85, 0.42), 0.82, 0.09, 0.045, 0.16, chrome_mat, Vector3.ZERO, "metal")
	add_beveled_box(root, Vector3(-0.42, 1.80, 0.20), Vector3(0.055, 0.085, 0.46), chrome_mat, Vector3.ZERO, 0.015, "metal")
	add_beveled_box(root, Vector3(0.42, 1.80, 0.20), Vector3(0.055, 0.085, 0.46), chrome_mat, Vector3.ZERO, 0.015, "metal")

	# Sculpted curled fluffy Shiba tail tucked over lower back
	add_horn(root, Vector3(0.0, 0.82, -0.44), 0.16, 0.56, gold_fur, -0.58, Vector3(24.0, 0.0, 0.0), "organic")
	add_sculpted_canopy(root, Vector3(0.0, 1.24, -0.42), 0.19, cream_fur, milestone_idx + 3, Vector3(1.0, 1.1, 1.0), "organic")

	# Fun per-milestone bonus accessory
	if milestone_idx == 2:
		# Holding a hot canned coffee from the Vending Machine Deck
		var can_mat := make_mat(Color(0.14, 0.42, 0.92), 0.22, 0.72, Color(0.20, 0.56, 1.0), 0.35)
		add_fluted_column(root, Vector3(0.78, 1.38, 0.28), 0.085, 0.24, can_mat, 10, Vector3.ZERO, "metal")
		add_torus(root, Vector3(0.78, 1.49, 0.28), 0.082, 0.018, chrome_mat, Vector3.ZERO, "metal")
	elif milestone_idx == 3:
		# Glowing neon ramen headband
		var band_mat := make_mat(Color(1.0, 0.22, 0.58), 0.4, 0.1, Color(1.0, 0.18, 0.55), 0.9)
		add_torus(root, Vector3(0.0, 1.98, 0.04), 0.43, 0.045, band_mat, Vector3.ZERO, "neon")
	elif milestone_idx == 4:
		# Neon magenta arcade headphones
		var pink_neon := make_mat(Color(1.0, 0.20, 0.74), 0.25, 0.4, Color(1.0, 0.18, 0.72), 1.0)
		add_curved_arch(root, Vector3(0.0, 1.82, 0.04), 0.96, 0.44, 0.055, 0.09, chrome_mat, Vector3.ZERO, "metal")
		add_torus(root, Vector3(-0.49, 1.76, 0.04), 0.12, 0.045, pink_neon, Vector3(0.0, 0.0, 90.0), "neon")
		add_torus(root, Vector3(0.49, 1.76, 0.04), 0.12, 0.045, pink_neon, Vector3(0.0, 0.0, 90.0), "neon")
	elif milestone_idx >= 5:
		# Golden Shibuya Sky VIP ornate crown badge
		var vip_gold := make_mat(Color(1.0, 0.84, 0.18), 0.2, 0.85, Color(1.0, 0.80, 0.12), 0.95)
		add_torus(root, Vector3(0.0, 2.26, 0.04), 0.22, 0.045, vip_gold, Vector3.ZERO, "metal")
		add_ornate_dome(root, Vector3(0.0, 2.28, 0.04), 0.21, 0.22, vip_gold, 8, "metal")
		if milestone_idx >= 6:
			add_torus(root, Vector3(0.0, 2.58, 0.04), 0.18, 0.03, visor_cyan, Vector3(12.0, 0.0, 0.0), "neon")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var group := Node3D.new()
	group.name = "ShibuyaLandmark_%d" % milestone_idx
	group.position = pos
	parent.add_child(group)

	var dark_steel := make_mat(Color(0.12, 0.14, 0.20), 0.42, 0.72)
	var chrome_mat := make_mat(Color(0.72, 0.78, 0.86), 0.22, 0.88)
	var neon_cyan := make_mat(Color(0.14, 0.95, 1.0), 0.18, 0.2, Color(0.10, 0.92, 1.0), 1.8)
	var neon_pink := make_mat(Color(1.0, 0.20, 0.68), 0.18, 0.2, Color(1.0, 0.16, 0.64), 1.8)
	var caution_yellow := make_mat(Color(1.0, 0.82, 0.10), 0.32, 0.2, Color(1.0, 0.78, 0.06), 1.15)
	var neon_amber := make_mat(Color(1.0, 0.56, 0.12), 0.25, 0.15, Color(1.0, 0.48, 0.08), 1.5)
	var holo_cyan := make_mat(Color(0.16, 0.92, 1.0), 0.12, 0.1, Color(0.12, 0.88, 1.0), 1.4, 0.42)
	var holo_pink := make_mat(Color(1.0, 0.24, 0.72), 0.12, 0.1, Color(1.0, 0.20, 0.68), 1.4, 0.42)

	var pillar_x := path_half_width + 2.4 # 8.4m from center — wide open road!

	if milestone_idx == 1:
		# Milestone 1: Yellow "SORRY! BROKEN ESCALATOR" Curved Maintenance Gantry Arch + Sculpted Subway Gate Kiosk
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 8.2
			var col_h := maxf(4.0, col_top - col_bot)
			add_fluted_column(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.58, col_h, dark_steel, 12, Vector3.ZERO, "metal")
			add_beveled_box(group, Vector3(sx, base_y + 0.7, 0.0), Vector3(1.45, 1.6, 1.45), caution_yellow, Vector3.ZERO, 0.14, "metal")
			add_torus(group, Vector3(sx, 3.2, 0.0), 0.72, 0.11, caution_yellow, Vector3.ZERO, "neon")
			add_torus(group, Vector3(sx, 6.2, 0.0), 0.72, 0.11, neon_cyan, Vector3.ZERO, "neon")

		# Curved overhead maintenance arch (springing at y = 7.6m, apex y = 10.6m)
		add_curved_arch(group, Vector3(0.0, 7.6, 0.0), pillar_x * 2.0, 3.0, 1.15, 1.55, dark_steel, Vector3.ZERO, "metal")
		add_curved_arch(group, Vector3(0.0, 7.55, 0.80), pillar_x * 2.0 - 0.3, 2.95, 0.28, 0.16, caution_yellow, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 7.55, -0.80), pillar_x * 2.0 - 0.3, 2.95, 0.28, 0.16, neon_cyan, Vector3.ZERO, "neon")
		# Ornate hazard beacon domes atop gantry arch
		for bx: float in [-5.4, 0.0, 5.4]:
			var by_arch := 10.6 if absf(bx) < 0.5 else 9.75
			add_ornate_dome(group, Vector3(bx, by_arch, 0.0), 0.52, 0.65, neon_amber, 10, "neon")
			add_torus(group, Vector3(bx, by_arch + 0.05, 0.0), 0.56, 0.08, chrome_mat, Vector3.ZERO, "metal")

		# Sculpted subway station ticket kiosk grounded cleanly on left flank
		var kx := -pillar_x - 3.0
		var kz := -1.8
		var ky := sample_surface_y(pos.x + kx, pos.z + kz) - pos.y
		var k_bot := ky - 1.6
		var k_top := ky + 4.4
		add_beveled_box(group, Vector3(kx, (k_bot + k_top) * 0.5, kz), Vector3(3.4, k_top - k_bot, 4.8), dark_steel, Vector3.ZERO, 0.22, "metal")
		add_beveled_box(group, Vector3(kx + 1.72, ky + 2.5, kz), Vector3(0.16, 1.8, 3.4), holo_cyan, Vector3.ZERO, 0.04, "glass")
		add_curved_eave(group, Vector3(kx, k_top, kz), 4.6, 5.8, 1.15, dark_steel, 0.38, Vector3.ZERO, "roof")
		add_torus(group, Vector3(kx, k_top + 1.45, kz), 0.85, 0.10, neon_cyan, Vector3(12.0, 0.0, 0.0), "neon")

	elif milestone_idx == 2:
		# Milestone 2: Glowing Tokyo Vending Machine Deck + Curved Boss Coffee Hologram Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 8.4
			add_fluted_column(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.54, col_top - col_bot, chrome_mat, 14, Vector3.ZERO, "metal")
			add_torus(group, Vector3(sx, 4.0, 0.0), 0.68, 0.10, neon_cyan, Vector3.ZERO, "neon")
			add_torus(group, Vector3(sx, 7.2, 0.0), 0.68, 0.10, neon_pink, Vector3.ZERO, "neon")
			# Side vending machine cluster on grounded beveled steel balcony deck
			var vx := side * (pillar_x + 2.8)
			var vy := sample_surface_y(pos.x + vx, pos.z) - pos.y
			var deck_top := maxf(0.55, vy + 0.55)
			var deck_bot := vy - 2.4
			add_beveled_box(group, Vector3(vx, (deck_top + deck_bot) * 0.5, 0.0), Vector3(4.2, deck_top - deck_bot, 9.0), dark_steel, Vector3.ZERO, 0.24, "metal")
			add_curved_eave(group, Vector3(vx, deck_top + 3.15, 0.0), 4.8, 9.4, 0.95, dark_steel, 0.32, Vector3.ZERO, "roof")
			var vm_colors := [neon_cyan, neon_pink, neon_amber]
			for k in range(3):
				var vz := -2.8 + float(k) * 2.8
				var front_col: Material = vm_colors[k % vm_colors.size()]
				add_beveled_box(group, Vector3(vx, deck_top + 1.5, vz), Vector3(1.5, 3.0, 2.0), dark_steel, Vector3.ZERO, 0.12, "metal")
				add_beveled_box(group, Vector3(vx - side * 0.78, deck_top + 1.85, vz), Vector3(0.14, 1.65, 1.6), front_col, Vector3.ZERO, 0.03, "neon")
				add_beveled_box(group, Vector3(vx - side * 0.78, deck_top + 0.55, vz), Vector3(0.16, 0.45, 1.4), chrome_mat, Vector3.ZERO, 0.03, "metal")

		# Curved overhead neon canopy arch (springing at y = 7.8m) + Giant Hologram Coffee Can with Holo Rings!
		add_curved_arch(group, Vector3(0.0, 7.8, 0.0), pillar_x * 2.0, 2.6, 0.95, 1.6, dark_steel, Vector3.ZERO, "metal")
		add_curved_arch(group, Vector3(0.0, 7.6, 0.84), pillar_x * 2.0 - 0.3, 2.5, 0.24, 0.16, neon_cyan, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 7.6, -0.84), pillar_x * 2.0 - 0.3, 2.5, 0.24, 0.16, neon_pink, Vector3.ZERO, "neon")
		add_fluted_column(group, Vector3(0.0, 12.2, 0.0), 1.15, 3.2, holo_cyan, 16, Vector3.ZERO, "neon")
		add_torus(group, Vector3(0.0, 13.75, 0.0), 1.18, 0.14, chrome_mat, Vector3.ZERO, "metal")
		add_torus(group, Vector3(0.0, 10.65, 0.0), 1.18, 0.14, chrome_mat, Vector3.ZERO, "metal")
		add_torus(group, Vector3(0.0, 12.2, 0.0), 2.15, 0.12, neon_pink, Vector3(24.0, 0.0, 16.0), "neon")
		add_torus(group, Vector3(0.0, 12.2, 0.0), 2.45, 0.09, neon_cyan, Vector3(-22.0, 0.0, -18.0), "neon")

	elif milestone_idx == 3:
		# Milestone 3: Iconic Glowing Neon Ramen Plaza + Curved Cyber-Torii Arch + Hologram Billboard
		var wood_dark := make_mat(Color(0.24, 0.13, 0.09), 0.72)
		var lantern_red := make_mat(Color(1.0, 0.20, 0.14), 0.35, 0.0, Color(1.0, 0.18, 0.10), 1.7)
		var broth_gold := make_mat(Color(1.0, 0.76, 0.22), 0.25, 0.1, Color(1.0, 0.70, 0.14), 1.35)

		# Curved Cyber-Torii Arch (fluted vermilion columns + curved arch tie-beam + sweeping upturned eave!)
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 9.8
			add_fluted_column(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.60, col_top - col_bot, lantern_red, 14, Vector3.ZERO, "wood")
			add_torus(group, Vector3(sx, 3.6, 0.0), 0.72, 0.10, neon_amber, Vector3.ZERO, "neon")
			add_torus(group, Vector3(sx, 7.6, 0.0), 0.74, 0.12, neon_cyan, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 7.9, 0.0), pillar_x * 2.0, 1.85, 0.78, 1.15, lantern_red, Vector3.ZERO, "wood")
		add_curved_eave(group, Vector3(0.0, 9.5, 0.0), pillar_x * 2.0 + 5.2, 2.6, 1.35, dark_steel, 0.85, Vector3.ZERO, "roof")
		add_curved_arch(group, Vector3(0.0, 7.85, 0.64), pillar_x * 2.0 - 0.2, 1.85, 0.22, 0.14, neon_pink, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 7.85, -0.64), pillar_x * 2.0 - 0.2, 1.85, 0.22, 0.14, neon_cyan, Vector3.ZERO, "neon")
		add_torus(group, Vector3(0.0, 11.4, 0.0), 1.65, 0.13, neon_amber, Vector3(90.0, 0.0, 0.0), "neon")

		# Glowing Neon Ramen Kiosk with curved pagoda eave grounded on left platform (x = -11.4m)
		var kx := -pillar_x - 3.0
		var ky := sample_surface_y(pos.x + kx, pos.z) - pos.y
		var plat_top := maxf(0.4, ky + 0.5)
		var plat_bot := ky - 2.4
		add_beveled_box(group, Vector3(kx, (plat_top + plat_bot) * 0.5, 0.0), Vector3(5.6, plat_top - plat_bot, 9.6), dark_steel, Vector3.ZERO, 0.24, "metal")
		add_beveled_box(group, Vector3(kx, plat_top + 1.8, 0.0), Vector3(4.6, 3.6, 7.6), wood_dark, Vector3.ZERO, 0.18, "wood")
		add_beveled_box(group, Vector3(kx + 2.35, plat_top + 1.1, 0.0), Vector3(0.6, 1.3, 6.8), chrome_mat, Vector3.ZERO, 0.08, "metal")
		add_curved_eave(group, Vector3(kx + 0.15, plat_top + 3.6, 0.0), 6.2, 9.4, 1.45, dark_steel, 0.52, Vector3.ZERO, "roof")
		add_beveled_box(group, Vector3(kx + 2.7, plat_top + 3.55, 0.0), Vector3(0.18, 0.26, 8.6), neon_amber, Vector3.ZERO, 0.04, "neon")
		# Ribbed glowing red paper chochin lanterns under eaves
		for lz: float in [-3.0, -1.0, 1.0, 3.0]:
			add_ornate_dome(group, Vector3(kx + 2.55, plat_top + 2.75, lz), 0.38, 0.56, lantern_red, 10, "neon")
			add_torus(group, Vector3(kx + 2.55, plat_top + 2.75, lz), 0.34, 0.05, dark_steel, Vector3.ZERO, "metal")
		# Giant glowing rooftop ramen bowl sign with chopsticks & rising steam wisps
		add_cylinder(group, Vector3(kx, plat_top + 5.7, 0.0), 1.65, 0.95, 1.5, lantern_red)
		add_torus(group, Vector3(kx, plat_top + 6.45, 0.0), 1.62, 0.14, neon_amber, Vector3.ZERO, "neon")
		add_cylinder(group, Vector3(kx, plat_top + 6.4, 0.0), 1.55, 1.55, 0.22, broth_gold)
		add_horn(group, Vector3(kx + 0.25, plat_top + 6.5, -0.35), 0.10, 2.7, chrome_mat, 0.05, Vector3(14.0, 0.0, -24.0), "metal")
		add_horn(group, Vector3(kx + 0.45, plat_top + 6.5, 0.20), 0.10, 2.7, chrome_mat, 0.05, Vector3(-12.0, 0.0, -28.0), "metal")

		# Giant hologram billboard with floating torus rings grounded on right side (x = +11.4m)
		var bx := pillar_x + 3.0
		var by := sample_surface_y(pos.x + bx, pos.z) - pos.y
		var pole_bot := by - 1.8
		var pole_top := 8.0
		add_fluted_column(group, Vector3(bx, (pole_bot + pole_top) * 0.5, 0.0), 0.48, pole_top - pole_bot, dark_steel, 12, Vector3.ZERO, "metal")
		add_beveled_box(group, Vector3(bx, 7.6, 0.0), Vector3(0.48, 5.2, 7.8), dark_steel, Vector3.ZERO, 0.14, "metal")
		add_beveled_box(group, Vector3(bx - 0.30, 7.6, 0.0), Vector3(0.16, 4.6, 7.2), holo_pink, Vector3.ZERO, 0.04, "neon")
		add_torus(group, Vector3(bx - 0.55, 7.6, 0.0), 2.8, 0.12, neon_cyan, Vector3(0.0, 0.0, 90.0), "neon")

	elif milestone_idx == 4:
		# Milestone 4: Arcade Overpass — Twin Beveled Hologram Billboards + Double-Deck Curved Neon Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 10.6
			add_fluted_column(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.68, col_top - col_bot, dark_steel, 14, Vector3.ZERO, "metal")
			add_torus(group, Vector3(sx, 4.4, 0.0), 0.84, 0.12, neon_pink if side < 0.0 else neon_cyan, Vector3.ZERO, "neon")
			add_torus(group, Vector3(sx, 7.8, 0.0), 0.84, 0.12, neon_cyan if side < 0.0 else neon_pink, Vector3.ZERO, "neon")
			add_ornate_dome(group, Vector3(sx, 10.6, 0.0), 0.95, 1.15, dark_steel, 12, "metal")

			# Giant beveled hologram billboard tower grounded outside each pillar
			var bx := side * (pillar_x + 3.4)
			var by := sample_surface_y(pos.x + bx, pos.z - 0.8) - pos.y
			var b_bot := by - 2.0
			var b_top := 9.8
			add_fluted_column(group, Vector3(bx, (b_bot + b_top) * 0.5, -0.8), 0.56, b_top - b_bot, dark_steel, 10, Vector3.ZERO, "metal")
			add_beveled_box(group, Vector3(bx, 8.6, -0.8), Vector3(0.48, 6.2, 8.2), dark_steel, Vector3.ZERO, 0.15, "metal")
			add_beveled_box(group, Vector3(bx - side * 0.32, 8.6, -0.8), Vector3(0.18, 5.5, 7.5), holo_cyan if side < 0.0 else holo_pink, Vector3.ZERO, 0.04, "neon")
			add_torus(group, Vector3(bx - side * 0.52, 8.6, -0.8), 3.1, 0.13, neon_pink if side < 0.0 else neon_cyan, Vector3(0.0, 0.0, 90.0), "neon")

		# Double-deck curved neon arcade overpass arch (springing at y = 8.0m)
		add_curved_arch(group, Vector3(0.0, 8.0, 0.0), pillar_x * 2.0, 2.4, 0.85, 1.8, dark_steel, Vector3.ZERO, "metal")
		add_curved_arch(group, Vector3(0.0, 9.6, 0.0), pillar_x * 2.0 + 0.6, 2.6, 0.78, 1.6, dark_steel, Vector3.ZERO, "metal")
		add_curved_arch(group, Vector3(0.0, 8.8, 0.92), pillar_x * 2.0 - 0.5, 2.45, 0.34, 0.16, holo_pink, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 8.8, -0.92), pillar_x * 2.0 - 0.5, 2.45, 0.34, 0.16, holo_cyan, Vector3.ZERO, "neon")
		add_torus(group, Vector3(0.0, 12.6, 0.0), 1.9, 0.14, caution_yellow, Vector3(90.0, 0.0, 0.0), "neon")

	else:
		# Milestone 5: Penthouse Skybridge — Beveled Glass-and-Chrome Spire Towers & Ornate Comms Domes
		var glass_panel := make_mat(Color(0.32, 0.72, 0.96), 0.12, 0.35, Color(0.12, 0.56, 0.86), 0.45, 0.45)
		for side: float in [-1.0, 1.0]:
			var sx := side * (pillar_x + 0.4)
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 2.0
			var col_top := 12.6
			add_beveled_box(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), Vector3(1.8, col_top - col_bot, 2.3), dark_steel, Vector3.ZERO, 0.26, "metal")
			add_beveled_box(group, Vector3(sx, 6.0, 0.0), Vector3(2.0, 11.0, 1.25), glass_panel, Vector3.ZERO, 0.18, "glass")
			add_torus(group, Vector3(sx, 4.8, 0.0), 1.35, 0.11, neon_cyan, Vector3.ZERO, "neon")
			add_torus(group, Vector3(sx, 9.6, 0.0), 1.35, 0.11, neon_pink, Vector3.ZERO, "neon")
			# Ornate rooftop communications dome + skyscraper antenna spire
			add_ornate_dome(group, Vector3(sx, col_top, 0.0), 1.25, 1.65, chrome_mat, 14, "metal")
			add_cylinder(group, Vector3(sx, col_top + 4.0, 0.0), 0.08, 0.24, 5.2, chrome_mat)
			add_torus(group, Vector3(sx, col_top + 5.2, 0.0), 0.72, 0.09, neon_cyan, Vector3.ZERO, "neon")
			add_sphere(group, Vector3(sx, col_top + 6.7, 0.0), 0.36, neon_pink)

		# Sleek curved skybridge overhead portal (clearance >= 8.4m)
		add_curved_arch(group, Vector3(0.0, 8.4, 0.0), pillar_x * 2.0 + 0.8, 2.8, 1.15, 2.3, dark_steel, Vector3.ZERO, "metal")
		add_curved_arch(group, Vector3(0.0, 8.35, 1.22), pillar_x * 2.0 + 0.4, 2.75, 0.28, 0.16, neon_cyan, Vector3.ZERO, "neon")
		add_curved_arch(group, Vector3(0.0, 8.35, -1.22), pillar_x * 2.0 + 0.4, 2.75, 0.28, 0.16, neon_pink, Vector3.ZERO, "neon")
		add_torus(group, Vector3(0.0, 12.2, 0.0), 2.25, 0.14, holo_cyan, Vector3(90.0, 0.0, 0.0), "neon")
		add_torus(group, Vector3(0.0, 12.2, 0.0), 2.65, 0.09, caution_yellow, Vector3(72.0, 18.0, 0.0), "neon")


func _populate_level_scenery(parent: Node3D) -> void:
	scatter_grounded_details(parent, {
		"seed": 707,
		"rock_count": 120,
		"tuft_count": 170,
		"rock_color": Color(0.22, 0.24, 0.30),
		"tuft_color": Color(1.0, 0.18, 0.72),
		"tuft_emission": Color(1.0, 0.14, 0.68),
		"tuft_emission_energy": 1.8,
	})

	# Shared materials created ONCE for silky-smooth 240 FPS rendering
	var tower_dark := make_mat(Color(0.07, 0.08, 0.14), 0.42, 0.65)
	var tower_mid := make_mat(Color(0.11, 0.13, 0.21), 0.36, 0.72)
	var steel_frame := make_mat(Color(0.18, 0.21, 0.28), 0.38, 0.78)
	var chrome_mat := make_mat(Color(0.76, 0.82, 0.90), 0.20, 0.88)
	var rail_glass := make_mat(Color(0.32, 0.86, 0.98), 0.10, 0.25, Color(0.12, 0.75, 0.95), 0.45, 0.38)
	var neon_cyan := make_mat(Color(0.12, 0.95, 1.0), 0.18, 0.20, Color(0.08, 0.90, 1.0), 1.85)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.66), 0.18, 0.20, Color(1.0, 0.14, 0.62), 1.85)
	var neon_amber := make_mat(Color(1.0, 0.68, 0.12), 0.20, 0.15, Color(1.0, 0.58, 0.06), 1.65)
	var neon_purple := make_mat(Color(0.68, 0.24, 1.0), 0.20, 0.18, Color(0.62, 0.18, 1.0), 1.65)
	var win_cyan := make_mat(Color(0.45, 0.92, 1.0), 0.25, 0.1, Color(0.26, 0.80, 1.0), 1.15)
	var win_amber := make_mat(Color(1.0, 0.82, 0.44), 0.25, 0.1, Color(1.0, 0.72, 0.26), 1.05)
	var win_pink := make_mat(Color(1.0, 0.48, 0.80), 0.25, 0.1, Color(1.0, 0.34, 0.74), 1.10)
	var cone_orange := make_mat(Color(1.0, 0.36, 0.05), 0.45, 0.05, Color(0.65, 0.18, 0.02), 0.35)
	var cone_white := make_mat(Color(0.98, 0.98, 1.0), 0.35, 0.1, Color(0.75, 0.78, 0.85), 0.35)
	var vm_red := make_mat(Color(0.86, 0.14, 0.20), 0.36, 0.45)
	var vm_blue := make_mat(Color(0.14, 0.38, 0.86), 0.36, 0.45)
	var vm_white := make_mat(Color(0.90, 0.94, 0.98), 0.32, 0.35)

	var neon_cycle: Array[StandardMaterial3D] = [neon_cyan, neon_pink, neon_amber, neon_purple]
	var win_cycle: Array[StandardMaterial3D] = [win_cyan, win_amber, win_pink]
	var vm_bodies: Array[StandardMaterial3D] = [vm_red, vm_blue, vm_white]

	# Safe minimum lateral offset so NO ground prop ever encroaches on the playable escalator
	var safe_edge_x := path_half_width + 2.35 # 8.35m from spine center

	var z := -24.0
	var cluster_idx: int = 0
	while z >= -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		# 1. Sleek beveled glass-and-chrome neon handrail balustrades & fluted stanchions grounded outside both edges
		if not in_void_scenery:
			for side: float in [-1.0, 1.0]:
				var rx := cx + side * safe_edge_x
				var ry := sample_surface_y(rx, z)
				var rail_neon: StandardMaterial3D = neon_cyan if side < 0.0 else neon_pink
				var skirt_bot := minf(cy - 1.75, ry - 1.6)
				var skirt_top := cy + 0.55
				add_beveled_box(parent, Vector3(rx, (skirt_bot + skirt_top) * 0.5, z), Vector3(0.48, skirt_top - skirt_bot, 15.5), steel_frame, Vector3(slope_deg, 0.0, 0.0), 0.08, "metal")
				add_beveled_box(parent, Vector3(rx, cy + 1.05, z), Vector3(0.16, 1.15, 15.2), rail_glass, Vector3(slope_deg, 0.0, 0.0), 0.03, "glass")
				add_beveled_box(parent, Vector3(rx, cy + 1.72, z), Vector3(0.34, 0.18, 15.6), chrome_mat, Vector3(slope_deg, 0.0, 0.0), 0.05, "metal")
				add_beveled_box(parent, Vector3(rx - side * 0.22, cy + 0.58, z), Vector3(0.10, 0.14, 15.4), rail_neon, Vector3(slope_deg, 0.0, 0.0), 0.02, "neon")
				add_fluted_column(parent, Vector3(rx, cy + 0.75, z - 7.4), 0.16, 2.3, chrome_mat, 10, Vector3.ZERO, "metal")

		# 2. Towering beveled dark-glass cyberpunk skyscrapers grounded on both sides with comms domes & window bands
		for side_i in range(2):
			var side := -1.0 if side_i == 0 else 1.0
			var h_seed := float((cluster_idx * 7 + side_i * 5) % 11)
			var b_w := 12.0 + float((cluster_idx + side_i * 3) % 4) * 3.2
			var b_d := 13.0 + float((cluster_idx * 2 + side_i) % 3) * 3.0
			var b_h := 56.0 + h_seed * 6.5
			var dist_x := path_half_width + 15.0 + b_w * 0.5 + float((cluster_idx + side_i) % 3) * 4.5
			var bx := cx + side * dist_x
			var b_ground := sample_surface_y(bx, z)
			var b_base := minf(cy - 26.0, b_ground - 14.0)
			var by := b_base + b_h * 0.5
			var roof_y := b_base + b_h
			var body_mat: StandardMaterial3D = tower_dark if ((cluster_idx + side_i) % 2 == 0) else tower_mid
			var trim_mat: StandardMaterial3D = neon_cycle[(cluster_idx + side_i) % neon_cycle.size()]
			var w_mat: StandardMaterial3D = win_cycle[(cluster_idx * 2 + side_i) % win_cycle.size()]

			add_beveled_box(parent, Vector3(bx, by, z), Vector3(b_w, b_h, b_d), body_mat, Vector3.ZERO, 0.95, "metal")
			# Stepped upper penthouse setback
			add_beveled_box(parent, Vector3(bx, roof_y + 2.4, z), Vector3(b_w * 0.72, 4.8, b_d * 0.72), tower_mid, Vector3.ZERO, 0.65, "metal")

			# Glowing vertical neon skyscraper edge strips facing the escalator
			var face_x := bx - side * (b_w * 0.5 + 0.10)
			add_beveled_box(parent, Vector3(face_x, by + 4.0, z - b_d * 0.40), Vector3(0.24, b_h - 10.0, 0.28), trim_mat, Vector3.ZERO, 0.05, "neon")
			add_beveled_box(parent, Vector3(face_x, by + 4.0, z + b_d * 0.40), Vector3(0.24, b_h - 10.0, 0.28), trim_mat, Vector3.ZERO, 0.05, "neon")

			# Glowing horizontal window grid bands along upper facade
			for band in range(4):
				var wy := cy + 3.0 + float(band) * 7.5
				if wy < roof_y - 3.0:
					add_beveled_box(parent, Vector3(face_x, wy, z), Vector3(0.18, 1.35, b_d * 0.74), w_mat, Vector3.ZERO, 0.04, "glass")

			# Ornate rooftop communications dome + glowing neon halo ring
			add_ornate_dome(parent, Vector3(bx, roof_y + 4.8, z), minf(b_w, b_d) * 0.26, 3.6, chrome_mat, 12, "metal")
			add_torus(parent, Vector3(bx, roof_y + 5.1, z), minf(b_w, b_d) * 0.34, 0.28, trim_mat, Vector3.ZERO, "neon")

		# 3. Bright pink/cyan/amber beveled neon signboards on fluted pylons with glowing hologram rings
		var sign_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
		var sign_x := cx + sign_side * (path_half_width + 9.2)
		var sign_g := sample_surface_y(sign_x, z)
		var sign_y := maxf(cy + 6.2, sign_g + 6.8) + float(cluster_idx % 3) * 2.2
		var sign_neon: StandardMaterial3D = neon_cycle[(cluster_idx + 1) % neon_cycle.size()]
		var sign_sub: StandardMaterial3D = neon_cycle[(cluster_idx + 2) % neon_cycle.size()]
		var pylon_bot := sign_g - 1.8
		add_fluted_column(parent, Vector3(sign_x + sign_side * 0.35, (pylon_bot + sign_y) * 0.5, z), 0.30, maxf(2.0, sign_y - pylon_bot), steel_frame, 10, Vector3.ZERO, "metal")
		add_beveled_box(parent, Vector3(sign_x + sign_side * 3.4, sign_y, z), Vector3(6.8, 0.30, 0.30), steel_frame, Vector3.ZERO, 0.06, "metal")
		if cluster_idx % 3 == 0:
			# Tall vertical Tokyo katakana-style beveled neon blade sign + holo ring
			add_beveled_box(parent, Vector3(sign_x, sign_y + 1.4, z), Vector3(0.46, 6.2, 1.85), steel_frame, Vector3.ZERO, 0.10, "metal")
			add_beveled_box(parent, Vector3(sign_x - sign_side * 0.24, sign_y + 1.4, z), Vector3(0.14, 5.5, 1.4), sign_neon, Vector3.ZERO, 0.03, "neon")
			add_torus(parent, Vector3(sign_x - sign_side * 0.35, sign_y + 4.8, z), 1.05, 0.10, sign_sub, Vector3(0.0, 0.0, 90.0), "neon")
		else:
			# Wide glowing beveled cyberpunk shop signboard
			add_beveled_box(parent, Vector3(sign_x, sign_y, z), Vector3(0.46, 2.4, 5.2), steel_frame, Vector3.ZERO, 0.12, "metal")
			add_beveled_box(parent, Vector3(sign_x - sign_side * 0.24, sign_y, z), Vector3(0.14, 1.9, 4.6), sign_neon, Vector3.ZERO, 0.03, "neon")
			add_beveled_box(parent, Vector3(sign_x - sign_side * 0.26, sign_y + 1.18, z), Vector3(0.18, 0.22, 5.1), sign_sub, Vector3.ZERO, 0.04, "neon")

		# 4. Colorful beveled drink vending machines tucked safely on grounded side service platforms
		if not in_void_scenery and cluster_idx % 2 == 1:
			var vm_side := -sign_side
			var vx := cx + vm_side * (path_half_width + 4.1)
			var vy := sample_surface_y(vx, z)
			var vm_body: StandardMaterial3D = vm_bodies[cluster_idx % vm_bodies.size()]
			var vm_glow: StandardMaterial3D = neon_cycle[cluster_idx % neon_cycle.size()]
			var plat_top := maxf(cy - 0.05, vy + 0.15)
			var plat_bot := vy - 2.2
			add_beveled_box(parent, Vector3(vx, (plat_top + plat_bot) * 0.5, z), Vector3(2.8, plat_top - plat_bot, 3.2), steel_frame, Vector3.ZERO, 0.16, "metal")
			add_beveled_box(parent, Vector3(vx, plat_top + 1.4, z), Vector3(1.38, 2.8, 1.92), vm_body, Vector3.ZERO, 0.12, "metal")
			add_beveled_box(parent, Vector3(vx - vm_side * 0.70, plat_top + 1.7, z), Vector3(0.12, 1.45, 1.55), vm_glow, Vector3.ZERO, 0.03, "neon")
			add_beveled_box(parent, Vector3(vx - vm_side * 0.70, plat_top + 0.6, z), Vector3(0.14, 0.38, 1.35), chrome_mat, Vector3.ZERO, 0.03, "metal")
			add_curved_eave(parent, Vector3(vx, plat_top + 2.82, z), 2.1, 2.5, 0.55, steel_frame, 0.18, Vector3.ZERO, "roof")

		# 5. Orange traffic cones grounded via sample_surface_y along outer maintenance ledge
		if not in_void_scenery and cluster_idx % 2 == 0:
			var cone_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			for c_off: float in [-2.6, 2.6]:
				var kz := z + c_off
				var ksp := sample_spine(kz)
				var kx := float(ksp["x"]) + cone_side * (path_half_width + 2.55)
				var ky := sample_surface_y(kx, kz)
				add_beveled_box(parent, Vector3(kx, ky + 0.08, kz), Vector3(0.76, 0.22, 0.76), cone_orange, Vector3.ZERO, 0.06, "metal")
				add_cylinder(parent, Vector3(kx, ky + 0.60, kz), 0.07, 0.28, 1.05, cone_orange)
				add_torus(parent, Vector3(kx, ky + 0.72, kz), 0.19, 0.045, cone_white, Vector3.ZERO, "neon")

		# 6. Sweeping curved overhead neon light arches on fluted brushed-steel columns (clearance >= 8.0m!)
		if not in_void_scenery and cluster_idx % 2 == 0 and cluster_idx > 0:
			var arch_x := path_half_width + 2.8 # 8.8m from center
			var arch_neon: StandardMaterial3D = neon_cycle[(cluster_idx >> 1) % neon_cycle.size()]
			var arch_spring_y := cy + 7.6
			for side: float in [-1.0, 1.0]:
				var leg_x := cx + side * arch_x
				var leg_bot := sample_surface_y(leg_x, z) - 1.6
				var leg_h := maxf(4.0, arch_spring_y - leg_bot)
				add_fluted_column(parent, Vector3(leg_x, (leg_bot + arch_spring_y) * 0.5, z), 0.36, leg_h, steel_frame, 12, Vector3.ZERO, "metal")
				add_torus(parent, Vector3(leg_x, cy + 4.4, z), 0.46, 0.08, arch_neon, Vector3.ZERO, "neon")
			add_curved_arch(parent, Vector3(cx, arch_spring_y, z), arch_x * 2.0, 2.5, 0.62, 0.78, steel_frame, Vector3.ZERO, "metal")
			add_curved_arch(parent, Vector3(cx, arch_spring_y - 0.12, z), arch_x * 2.0 - 0.5, 2.25, 0.20, 0.30, arch_neon, Vector3.ZERO, "neon")
			if cluster_idx % 4 == 0:
				add_torus(parent, Vector3(cx, arch_spring_y + 3.2, z), 1.35, 0.11, arch_neon, Vector3(90.0, 0.0, 0.0), "neon")

		# 7. Grand distant beveled skyline megatowers with ornate comms domes & sky-rings
		if cluster_idx % 5 == 2:
			for d_side: float in [-1.0, 1.0]:
				var dx := cx + d_side * (64.0 + float((cluster_idx * 3) % 18))
				var dh := 115.0 + float((cluster_idx * 9) % 45)
				var d_base := minf(cy - 35.0, sample_surface_y(dx, z - 8.0) - 18.0)
				var dy := d_base + dh * 0.5
				var d_top := d_base + dh
				var d_neon: StandardMaterial3D = neon_cycle[(cluster_idx + (0 if d_side < 0.0 else 2)) % neon_cycle.size()]
				add_beveled_box(parent, Vector3(dx, dy, z - 8.0), Vector3(22.0, dh, 22.0), tower_dark, Vector3.ZERO, 1.8, "metal")
				add_ornate_dome(parent, Vector3(dx, d_top, z - 8.0), 8.2, 7.5, tower_mid, 14, "metal")
				add_torus(parent, Vector3(dx, d_top + 1.2, z - 8.0), 10.6, 0.75, d_neon, Vector3.ZERO, "neon")
				add_fluted_column(parent, Vector3(dx, d_top + 15.0, z - 8.0), 0.55, 18.0, chrome_mat, 10, Vector3.ZERO, "metal")
				add_torus(parent, Vector3(dx, d_top + 21.0, z - 8.0), 2.8, 0.35, neon_pink, Vector3.ZERO, "neon")

		z -= 18.0
		cluster_idx += 1

	# 8. Shibuya Sky Rooftop Helipad Framing around the Summit Pad (grounded outside pad edges!)
	var s_pos := _summit_pos
	var pad_center := s_pos + Vector3(0.0, 0.0, -9.0)
	var heli_ring_x := path_half_width + 4.4 # 10.4m from center, outside summit pad width
	for side: float in [-1.0, 1.0]:
		# Fluted glowing corner aviation beacon towers grounded below Shibuya Sky rooftop
		for bz_off: float in [-7.5, 7.5]:
			var bx := pad_center.x + side * heli_ring_x
			var bz := pad_center.z + bz_off
			var b_bot := minf(pad_center.y - 0.5, sample_surface_y(bx, bz) - 2.2)
			var b_top := pad_center.y + 6.6
			add_fluted_column(parent, Vector3(bx, (b_bot + b_top) * 0.5, bz), 0.42, b_top - b_bot, steel_frame, 12, Vector3.ZERO, "metal")
			add_ornate_dome(parent, Vector3(bx, b_top, bz), 0.58, 0.75, neon_cyan if bz_off < 0.0 else neon_pink, 10, "neon")
			add_torus(parent, Vector3(bx, b_top - 0.6, bz), 0.65, 0.09, neon_amber, Vector3.ZERO, "neon")
	# Glowing helipad ring & beveled "H" decal bars resting flush on the back of the rooftop plaza
	var h_y := pad_center.y + 0.06
	var h_z := pad_center.z - 2.2
	add_torus(parent, Vector3(pad_center.x, h_y + 0.02, h_z), 4.6, 0.16, neon_cyan, Vector3.ZERO, "neon")
	add_beveled_box(parent, Vector3(pad_center.x - 2.4, h_y, h_z), Vector3(0.55, 0.06, 4.8), neon_amber, Vector3.ZERO, 0.02, "neon")
	add_beveled_box(parent, Vector3(pad_center.x + 2.4, h_y, h_z), Vector3(0.55, 0.06, 4.8), neon_amber, Vector3.ZERO, 0.02, "neon")
	add_beveled_box(parent, Vector3(pad_center.x, h_y, h_z), Vector3(4.8, 0.06, 0.55), neon_amber, Vector3.ZERO, 0.02, "neon")
	# Twin glowing beveled skyline backdrop spires with comms domes behind the rooftop summit
	for side: float in [-1.0, 1.0]:
		var sp_x := pad_center.x + side * 14.0
		var sp_z := pad_center.z - 22.0
		add_beveled_box(parent, Vector3(sp_x, pad_center.y - 18.0, sp_z), Vector3(11.0, 74.0, 11.0), tower_mid, Vector3.ZERO, 0.95, "metal")
		add_ornate_dome(parent, Vector3(sp_x, pad_center.y + 19.0, sp_z), 4.8, 5.2, chrome_mat, 14, "metal")
		add_torus(parent, Vector3(sp_x, pad_center.y + 19.8, sp_z), 5.8, 0.45, neon_cyan if side < 0.0 else neon_pink, Vector3.ZERO, "neon")


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Slanted shimmering cyberpunk neon-rain streaks following the player
	ambiance.add_follow_particles({
		"name": "TokyoNeonRain",
		"shape": "streak",
		"mesh_size": Vector3(0.035, 1.1, 0.035),
		"amount": 320,
		"lifetime": 1.6,
		"box_extents": Vector3(24.0, 14.0, 28.0),
		"offset": Vector3(0.0, 12.0, -8.0),
		"direction": Vector3(-0.18, -1.0, 0.14),
		"spread": 6.0,
		"velocity_min": 16.0,
		"velocity_max": 24.0,
		"gravity": Vector3(-1.2, -18.0, 0.8),
		"scale_min": 0.8,
		"scale_max": 1.3,
		"color_start": Color(0.12, 0.94, 1.0, 0.0),
		"color_mid": Color(0.42, 0.88, 1.0, 0.72),
		"color_end": Color(1.0, 0.18, 0.72, 0.0),
		"additive": true,
		"emissive_boost": 1.55,
	})

	# 2. Drifting holographic neon sparks & cherry-neon pixels
	ambiance.add_follow_particles({
		"name": "TokyoHoloSparks",
		"shape": "flake",
		"mesh_size": Vector3(0.14, 0.04, 0.14),
		"amount": 200,
		"lifetime": 5.2,
		"box_extents": Vector3(22.0, 12.0, 28.0),
		"offset": Vector3(0.0, 6.0, -8.0),
		"direction": Vector3(0.12, 0.55, 0.08),
		"spread": 55.0,
		"velocity_min": 0.9,
		"velocity_max": 2.4,
		"gravity": Vector3(0.0, 0.25, 0.0),
		"turbulence": 1.35,
		"turbulence_scale": 3.2,
		"scale_min": 0.6,
		"scale_max": 1.5,
		"color_start": Color(1.0, 0.16, 0.72, 0.0),
		"color_mid": Color(0.20, 0.95, 1.0, 0.92),
		"color_end": Color(1.0, 0.78, 0.14, 0.0),
		"additive": true,
		"emissive_boost": 1.7,
	})

	# 3. Cyber-cyan player rim light so the climber pops sharply against dark Shibuya night
	ambiance.add_player_rim_light(Color(0.25, 0.92, 1.0), 3.0, 16.0, Vector3(-2.4, 3.8, 3.0))

	# 4. 20 vibrant pulsing neon OmniLight3Ds along the escalator climb, milestones & summit helipad
	var palette: Array[Color] = [
		Color(0.08, 0.92, 1.0),  # electric cyan
		Color(1.0, 0.14, 0.68),  # hot magenta
		Color(1.0, 0.78, 0.12),  # cyber gold
	]

	# Entrance welcome neon beacon (1)
	var start_sp := sample_spine(Z_START - 0.02 * total_length)
	ambiance.add_accent_light(
		Vector3(float(start_sp["x"]), float(start_sp["y"]) + 6.4, Z_START - 0.02 * total_length),
		palette[0],
		10.0,
		26.0,
		0.22,
		2.6,
		0.4,
		0.44,
		4.0
	)

	# 12 alternating escalator climb neon beacons
	var climb_ts: Array[float] = [0.07, 0.11, 0.21, 0.27, 0.38, 0.44, 0.56, 0.62, 0.74, 0.79, 0.90, 0.95]
	for i in range(climb_ts.size()):
		var z := Z_START - climb_ts[i] * total_length
		var sp := sample_spine(z)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var lx := float(sp["x"]) + side * (path_half_width + 2.6)
		var ly := float(sp["y"]) + (6.8 if (i % 3 == 0) else 4.8)
		var col: Color = palette[(i + 1) % palette.size()]
		var energy := 8.8 + float(i % 3) * 1.3
		var light_range := 24.0 + float(i % 3) * 2.5
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			energy,
			light_range,
			0.26,
			2.4 + float(i % 4) * 0.35,
			float(i) * 1.15,
			0.40,
			3.8
		)

	# 5 milestone arch centerpiece neon lights
	var milestone_ts: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	for m_idx in range(milestone_ts.size()):
		var mz := Z_START - milestone_ts[m_idx] * total_length
		var msp := sample_spine(mz)
		var mcol: Color = palette[(m_idx * 2) % palette.size()]
		ambiance.add_accent_light(
			Vector3(float(msp["x"]), float(msp["y"]) + 7.4, mz),
			mcol,
			12.5 + float(m_idx % 2) * 1.2,
			30.0,
			0.20,
			2.2 + float(m_idx) * 0.25,
			float(m_idx) * 1.7,
			0.52,
			4.4
		)

	# 2 Shibuya Sky rooftop helipad hero beacons
	var pad_center := _summit_pos + Vector3(0.0, 0.0, -9.0)
	var heli_ring_x := path_half_width + 4.4
	ambiance.add_accent_light(
		Vector3(pad_center.x - heli_ring_x, pad_center.y + 7.2, pad_center.z - 2.0),
		palette[0],
		13.5,
		32.0,
		0.24,
		2.8,
		0.0,
		0.56,
		4.6
	)
	ambiance.add_accent_light(
		Vector3(pad_center.x + heli_ring_x, pad_center.y + 7.2, pad_center.z - 2.0),
		palette[1],
		14.0,
		32.0,
		0.24,
		2.8,
		PI,
		0.56,
		4.6
	)


func _resolve_spaced_z(
	target_z: float,
	placed_zs: Array[float],
	min_gap: float,
	extra_zs: Array[float] = [],
	extra_gap: float = 0.0
) -> float:
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	var cand := _nudge_z_outside_chasms(clampf(target_z, z_min, z_max), 6.0)
	for step in range(36):
		var ok := true
		for ez in placed_zs:
			if absf(cand - ez) < min_gap:
				ok = false
				break
		if ok and extra_gap > 0.0:
			for xz in extra_zs:
				if absf(cand - xz) < extra_gap:
					ok = false
					break
		if ok:
			return cand
		var dir := 1.0 if (step % 2 == 0) else -1.0
		var mag := float((step >> 1) + 1) * 2.4
		cand = _nudge_z_outside_chasms(clampf(target_z + dir * mag, z_min, z_max), 6.0)
	return cand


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
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7007

	var placed_obstacle_zs: Array[float] = []
	var conveyor_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

	# 0A. Cycle 5 Tokyo Set-Pieces: Cracked Neon Security Shutters (breakable walls) + ED Pill pickups!
	var shutter_ts: Array[float] = [0.27, 0.46, 0.87]
	var shutter_steel := Color(0.20, 0.24, 0.36)
	for s_idx in range(shutter_ts.size()):
		var wz: float = _nudge_z_outside_chasms(Z_START - shutter_ts[s_idx] * total_length, 6.0)
		var wsp := sample_spine(wz)
		var whw := float(wsp["half_width"])
		var wx := float(wsp["x"])
		var wy := sample_surface_y(wx, wz)
		var crack_col := Color(1.0, 0.16, 0.72) if (s_idx % 2 == 0) else Color(0.12, 0.96, 1.0)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wx, wy, wz),
			clampf(whw * 1.60, 5.2, 9.6),
			3.6,
			shutter_steel,
			crack_col,
			_player_node
		)
		if is_instance_valid(wall):
			_terrain_toys.append(wall)
		placed_obstacle_zs.append(wz)
		var pill_z := _nudge_z_outside_chasms(wz + 9.0, 6.0)
		spawn_ed_pill(pill_z, 0.0)
		placed_obstacle_zs.append(pill_z)
		if s_idx == 0:
			var ssign_z := _nudge_z_outside_chasms(wz + 12.2, 6.0)
			var ssp := sample_spine(ssign_z)
			var shw := float(ssp["half_width"])
			var ssx := float(ssp["x"]) + shw - 0.85
			spawn_sign(
				_course_root,
				Vector3(ssx, sample_surface_y(ssx, ssign_z), ssign_z),
				"CRACKED SECURITY SHUTTER!\nPOP THE ED PILL & SMASH THE NEON GATE!",
				-18.0
			)

	# 0B. Cycle 5 Tokyo Set-Piece: Tight Neon Vending-Alley Squeeze + Wank It pickup + Punchy Signage!
	var alley_z: float = _nudge_z_outside_chasms(Z_START - 0.43 * total_length, 12.0)
	_build_neon_vending_alley_squeeze(alley_z)
	placed_obstacle_zs.append(alley_z)
	placed_obstacle_zs.append(alley_z - 5.6)
	var wank_z := _nudge_z_outside_chasms(alley_z + 9.0, 6.0)
	spawn_wank_it(wank_z, 0.0)
	placed_obstacle_zs.append(wank_z)
	var alley_sign_z := _nudge_z_outside_chasms(alley_z + 12.2, 6.0)
	var asp := sample_spine(alley_sign_z)
	var ahw := float(asp["half_width"])
	var asx := float(asp["x"]) - ahw + 0.85
	spawn_sign(
		_course_root,
		Vector3(asx, sample_surface_y(asx, alley_sign_z), alley_sign_z),
		"NEON VENDING-ALLEY SQUEEZE!\nGRAB WANK IT TO SHRINK & SLIP THROUGH!",
		18.0
	)
	# Extra upper Shibuya Wank It pickup + SHIFT anchor tip sign before the final arcade blitz
	var upper_wank_z: float = _nudge_z_outside_chasms(Z_START - 0.70 * total_length, 6.0)
	spawn_wank_it(upper_wank_z, 0.0)
	var rush_sign_z := _nudge_z_outside_chasms(upper_wank_z + 4.5, 6.0)
	var rsp := sample_spine(rush_sign_z)
	var rhw := float(rsp["half_width"])
	var rsx := float(rsp["x"]) + rhw - 0.85
	spawn_sign(
		_course_root,
		Vector3(rsx, sample_surface_y(rsx, rush_sign_z), rush_sign_z),
		"SHIBUYA OVERDRIVE!\nHOLD [SHIFT] TO ANCHOR ON REVERSE BELTS!",
		-18.0
	)

	# 0C. Cycle 5 Turbo Up-Escalator Tailwind Lanes (WIND_CONVEYOR kind = 3 pushing uphill -Z!)
	var turbo_ts: Array[float] = [0.12, 0.29, 0.48, 0.66, 0.83]
	for t_idx in range(turbo_ts.size()):
		var tz := _resolve_spaced_z(Z_START - turbo_ts[t_idx] * total_length, placed_obstacle_zs, 6.5, conveyor_zs, 14.0)
		placed_obstacle_zs.append(tz)
		conveyor_zs.append(tz)
		var t_side := 1.0 if (t_idx % 2 == 0) else -1.0
		var tx_off := t_side * rng.randf_range(x_max * 0.12, x_max * 0.42)
		spawn_themed_obstacle(tz, tx_off, _create_turbo_escalator_lane_visual(t_idx), {
			"kind": 3,
			"speed": 2.6,
			"zone_radius": 2.95,
			"push_direction": Vector3(0.0, 0.0, -1.0),
			"push_force": 76.0,
		})
		if t_idx == 0:
			var tsign_z := _nudge_z_outside_chasms(tz + 7.2, 6.0)
			var tsp := sample_spine(tsign_z)
			var thw := float(tsp["half_width"])
			var tsx := float(tsp["x"]) - thw + 0.85
			spawn_sign(
				_course_root,
				Vector3(tsx, sample_surface_y(tsx, tsign_z), tsign_z),
				"TURBO UP-ESCALATOR LANE!\nRIDE THE GREEN NEON CHEVRONS UPHILL!",
				18.0
			)

	# 1. 18 Rogue Cyber-Cats / Glitch Roombas (BITER, progressively denser toward the summit)
	var biter_ts := progressive_ts(18, 0.05, 0.94, 1.65, 7011)
	for i in range(biter_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - biter_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.35, x_max)
		spawn_themed_biter(z, x_off, _create_cyber_cat_visual(i), {
			"name": "Rogue Cyber-Cat" if (i % 2 == 0) else "Glitch Roomba",
			"patrol_radius": 4.2,
			"move_speed": 4.1 + float(i % 3) * 0.16,
			"detect_radius": 8.0,
			"latch_duration": 1.75,
			"tug_force": 38.0,
			"hit_radius": 1.0,
		})

	# 2. 9 Rampaging Vending-Machine Mechs (PATROL_KNOCKBACK)
	var patrol_ts := progressive_ts(9, 0.16, 0.94, 1.85, 7022)
	for i in range(patrol_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - patrol_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_vending_mech_visual(i), {
			"name": "Rampaging Vending-Machine Mech",
			"patrol_radius": 4.5,
			"move_speed": 2.8 + float(i % 3) * 0.16,
			"knockback_impulse": 20.5,
			"hit_radius": 1.55,
		})

	# 3. 12 Sliding Neon Subway Turnstiles (MOVING_CROSSER, kind = 1)
	var crosser_ts := progressive_ts(12, 0.07, 0.93, 1.7, 7033)
	for i in range(crosser_ts.size()):
		var z := _resolve_spaced_z(Z_START - crosser_ts[i] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := 1.0 if (i % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(0.0, x_max * 0.25)
		spawn_themed_obstacle(z, x_off, _create_neon_turnstile_visual(i), {
			"kind": 1,
			"speed": 2.0 + float(i % 3) * 0.20,
			"travel_span": 4.1,
			"knock_impulse": 17.5,
			"zone_radius": 2.15,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 4. 10 Reverse-Escalator Conveyor Belts (WIND_CONVEYOR, kind = 3, well-spaced to stay fair & beatable)
	var conveyor_ts := progressive_ts(10, 0.07, 0.93, 1.7, 7044)
	for i in range(conveyor_ts.size()):
		var z := _resolve_spaced_z(Z_START - conveyor_ts[i] * total_length, placed_obstacle_zs, 6.5, conveyor_zs, 16.0)
		placed_obstacle_zs.append(z)
		conveyor_zs.append(z)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.15, x_max * 0.55)
		spawn_themed_obstacle(z, x_off, _create_reverse_conveyor_visual(i), {
			"kind": 3,
			"speed": 1.8,
			"zone_radius": 2.75,
			"push_direction": Vector3(0.0, 0.0, 1.0),
			"push_force": 56.0,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 5. Pair 4 extra Cyber-Cats / Glitch Roombas guarding upper obstacles (t > 0.6)
	var guard_count := 0
	for idx in range(upper_obstacle_anchors.size()):
		if idx % 3 != 0 or guard_count >= 4:
			continue
		var anchor: Dictionary = upper_obstacle_anchors[idx]
		var gz := _nudge_z_outside_chasms(float(anchor["z"]) + (2.5 if (guard_count % 2 == 0) else -2.5), 6.0)
		var gx := -signf(float(anchor["x"]) if absf(float(anchor["x"])) > 0.1 else 1.0) * rng.randf_range(x_max * 0.55, x_max)
		spawn_themed_biter(gz, gx, _create_cyber_cat_visual(100 + guard_count), {
			"name": "Rogue Cyber-Cat" if (guard_count % 2 == 0) else "Glitch Roomba",
			"patrol_radius": 4.0,
			"move_speed": 4.25,
			"detect_radius": 8.4,
			"latch_duration": 1.8,
			"tug_force": 38.0,
			"hit_radius": 1.0,
		})
		guard_count += 1

	# 6. Adult Late Platformer Set-Pieces built directly into real cliff_steps & carved void_gaps!
	_build_tokyo_platformer_challenges(parent)


func _build_tokyo_platformer_challenges(parent: Node3D) -> void:
	## 6+ Adult Late Tokyo Escalator platformer set-pieces built directly into
	## 2 REAL sheer vertical cliff steps (t=0.22 +6.5m, t=0.625 +6.6m) and 4 TRUE
	## carved void gaps (t=0.37..0.4006, 0.535..0.5637, 0.715..0.7456, 0.785..0.8156),
	## plus an Overhead Neon Wrecking-Ball Pendulum at t=0.895!
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.22, +6.5m) — Neon Capsule Vertical Elevator!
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
	place_plat_sign.call(cs1_bot_z + 4.6, -1.0, "BROKEN ESCALATOR DROP!\nRIDE THE NEON CAPSULE ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("tokyo", elev_deck_size),
		{
			"name": "TokyoNeonCapsuleElevator",
			"speed": 2.1,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.37..0.4006, 16.5m abyss) — 2-Deck Neon Hologram Lateral Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.37 * total_length
	var vg1_z_end := Z_START - 0.4006 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "SUBWAY SHAFT GAP!\nLEAP ACROSS THE NEON HOLOGRAM SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("tokyo", shut_size),
		{
			"name": "TokyoHoloShuttle_1",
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
		PlatformThemeFactory.make_deck_visual("tokyo", shut_size),
		{
			"name": "TokyoHoloShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.535..0.5637, 15.5m abyss) — Horizontal Spinning Neon Carousel Orbiter!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.535 * total_length
	var vg2_z_end := Z_START - 0.5637 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var carousel_deck_size := Vector3(4.6, 0.55, 4.6)
	place_plat_sign.call(vg2_z_start + 5.2, -1.0, "NEON CAROUSEL ABYSS!\nRIDE THE SPINNING ORBITER ACROSS!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), (vg2_y_start + vg2_y_end) * 0.5 + 0.12, vg2_mid_z),
		5.4,
		4,
		carousel_deck_size,
		func(_idx: int) -> Node3D:
			return PlatformThemeFactory.make_deck_visual("tokyo", carousel_deck_size),
		{
			"name": "TokyoNeonCarouselOrbiter",
			"vertical_wheel": false,
			"speed": 0.70,
			"individual_spin_speed": 0.55,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.625, +6.6m) — Twin Cyber-Jump Spring-Pads!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.625 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "SKYLINE EXPRESS WALL!\nSTEP ON A CYBER-JUMP PAD TO ROCKET UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.0, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("tokyo", 2.2),
			{
				"name": "TokyoCyberSpringPad_%d" % (s_i + 1),
				"callout": "CYBER-JUMP LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.715..0.7456, 16.5m abyss) — 4-Block Neon Rhythm Phase-Block Bridge!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.715 * total_length
	var vg3_z_end := Z_START - 0.7456 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var phase_size := Vector3(5.0, 0.55, 4.4)
	var phase_fracs: Array[float] = [0.20, 0.40, 0.60, 0.80]
	var phase_x_offs: Array[float] = [-0.7, 0.7, -0.7, 0.7]
	place_plat_sign.call(vg3_z_start + 5.2, -1.0, "NEON RHYTHM PHASE BRIDGE!\nHOP CYAN -> PINK ON THE BEAT!")

	for p_idx in range(phase_fracs.size()):
		var frac := phase_fracs[p_idx]
		var pz := lerpf(vg3_z_start, vg3_z_end, frac)
		var psp := sample_spine(pz)
		var grp := p_idx % 2
		var accent := Color(0.12, 0.94, 1.0) if grp == 0 else Color(1.0, 0.18, 0.72)
		var py := lerpf(vg3_y_start, vg3_y_end, frac) + 0.12 + (0.02 if grp == 1 else 0.0)
		register_moving_platform(MovingPlatformKit.spawn_phase_block(
			_hazards_root,
			Vector3(float(psp["x"]) + phase_x_offs[p_idx], py, pz),
			phase_size,
			PlatformThemeFactory.make_deck_visual("tokyo", phase_size, accent),
			{
				"name": "TokyoRhythmPhaseBlock_%d" % (p_idx + 1),
				"group_idx": grp,
				"beat_period": 2.6,
				"warn_window": 0.60,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.785..0.8156, 16.5m abyss) — 2 Living Cyber-Shiba / Neon-Drone Carriers!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.785 * total_length
	var vg4_z_end := Z_START - 0.8156 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var carrier_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "PENTHOUSE VOID!\nHOP ABOARD THE CYBER-SHIBA DRONE TAXIS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg4_z_start, vg4_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg4_y_start, vg4_y_end, frac) + 0.12, cz),
			2.8,
			carrier_deck,
			PlatformThemeFactory.make_npc_carrier_visual("tokyo", carrier_deck),
			{
				"name": "TokyoCyberDroneCarrier_%d" % (c_i + 1),
				"speed": 1.48,
				"pause_sec": 0.75,
				"phase": 0.0 if c_i == 0 else 4.53,
				"bob_height": 0.16,
				"bob_freq": 4.5,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID-GROUND FINALE (t = 0.895) — Overhead Neon Wrecking-Ball Pendulum!
	# -------------------------------------------------------------------------
	var pend_z := Z_START - 0.895 * total_length
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 6.2
	var pend_bob_r := 1.2
	var pend_pivot_y := pend_y + pend_arm + 1.25
	place_plat_sign.call(pend_z + 6.5, -1.0, "NEON WRECKING-BALL!\nSLIP PAST THE SWINGING CYBER PENDULUM!")

	# Grounded cyberpunk steel-and-neon overhead gantry supporting the pendulum pivot
	var gantry_steel := make_mat(Color(0.14, 0.16, 0.24), 0.36, 0.80)
	var gantry_neon := make_mat(Color(1.0, 0.18, 0.72), 0.16, 0.20, Color(1.0, 0.14, 0.68), 1.85)
	var gantry_half_x := path_half_width + 2.0
	for g_side: float in [-1.0, 1.0]:
		var gx := pend_x + g_side * gantry_half_x
		var g_bot := sample_surface_y(gx, pend_z) - 1.6
		var g_h := maxf(4.0, (pend_pivot_y + 0.6) - g_bot)
		add_fluted_column(parent, Vector3(gx, g_bot + g_h * 0.5, pend_z), 0.42, g_h, gantry_steel, 10, Vector3.ZERO, "metal")
	add_beveled_box(parent, Vector3(pend_x, pend_pivot_y + 0.35, pend_z), Vector3(gantry_half_x * 2.0 + 1.2, 0.72, 0.95), gantry_steel, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(parent, Vector3(pend_x, pend_pivot_y + 0.35, pend_z + 0.50), Vector3(gantry_half_x * 2.0 + 0.8, 0.22, 0.12), gantry_neon, Vector3.ZERO, 0.03, "neon")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pend_pivot_y, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("tokyo", pend_arm, pend_bob_r),
		{
			"name": "TokyoNeonWreckingPendulum",
			"swing_axis": "z",
			"max_angle_deg": 48.0,
			"speed": 1.85,
			"knock_speed": 14.0,
			"visual_at_pivot": true,
		}
	))


func _create_cyber_cat_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "RogueCyberCat_%d" % idx
	var chrome := make_mat(Color(0.80, 0.85, 0.92), 0.18, 0.90)
	var dark_chassis := make_mat(Color(0.12, 0.14, 0.22), 0.35, 0.78)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.72), 0.16, 0.25, Color(1.0, 0.14, 0.68), 1.9)
	var visor_cyan := make_mat(Color(0.12, 0.96, 1.0), 0.12, 0.30, Color(0.08, 0.94, 1.0), 2.1)

	# Roomba-style hovering chrome disc base + sculpted neon-pink torus bumper ring
	add_cylinder(root, Vector3(0.0, 0.14, 0.0), 0.52, 0.56, 0.18, dark_chassis)
	add_torus(root, Vector3(0.0, 0.16, 0.0), 0.58, 0.055, neon_pink, Vector3.ZERO, "neon")

	# Sleek cyber-cat body & head mounted atop chassis
	add_sphere(root, Vector3(0.0, 0.42, -0.05), 0.34, chrome, Vector3(0.95, 0.80, 1.25))
	add_sphere(root, Vector3(0.0, 0.64, 0.26), 0.25, chrome, Vector3(1.05, 0.92, 0.98))

	# Glowing beveled cyan cyber-visor eyes
	add_beveled_box(root, Vector3(0.0, 0.68, 0.46), Vector3(0.42, 0.12, 0.10), visor_cyan, Vector3.ZERO, 0.025, "neon")

	# Sculpted curved chrome & neon-pink robotic cat ears
	add_horn(root, Vector3(-0.16, 0.82, 0.24), 0.085, 0.24, chrome, 0.15, Vector3(6.0, 10.0, 16.0), "metal")
	add_horn(root, Vector3(0.16, 0.82, 0.24), 0.085, 0.24, chrome, 0.15, Vector3(6.0, -10.0, -16.0), "metal")
	add_horn(root, Vector3(-0.16, 0.83, 0.28), 0.045, 0.15, neon_pink, 0.12, Vector3(6.0, 10.0, 16.0), "neon")
	add_horn(root, Vector3(0.16, 0.83, 0.28), 0.045, 0.15, neon_pink, 0.12, Vector3(6.0, -10.0, -16.0), "neon")

	# Whipping curved neon-pink cyber antenna tail
	add_horn(root, Vector3(0.0, 0.52, -0.38), 0.055, 0.56, chrome, 0.38, Vector3(38.0, 0.0, 0.0), "metal")
	add_sphere(root, Vector3(0.0, 0.92, -0.66), 0.08, neon_pink)
	return root


func _create_vending_mech_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "VendingMech_%d" % idx
	var body_cols: Array[Color] = [
		Color(0.90, 0.14, 0.24),
		Color(0.14, 0.42, 0.92),
		Color(0.86, 0.18, 0.68),
		Color(0.12, 0.72, 0.84),
	]
	var body_mat := make_mat(body_cols[idx % body_cols.size()], 0.30, 0.52)
	var steel := make_mat(Color(0.14, 0.16, 0.22), 0.36, 0.80)
	var chrome := make_mat(Color(0.78, 0.84, 0.92), 0.20, 0.90)
	var neon_cyan := make_mat(Color(0.14, 0.96, 1.0), 0.14, 0.20, Color(0.10, 0.92, 1.0), 1.9)
	var neon_pink := make_mat(Color(1.0, 0.20, 0.68), 0.14, 0.20, Color(1.0, 0.16, 0.64), 1.9)
	var neon_amber := make_mat(Color(1.0, 0.76, 0.14), 0.16, 0.20, Color(1.0, 0.70, 0.08), 1.7)

	# Stubby beveled hydraulic robot feet & fluted legs resting at y = 0
	for side: float in [-1.0, 1.0]:
		add_beveled_box(root, Vector3(side * 0.42, 0.10, 0.06), Vector3(0.38, 0.20, 0.56), steel, Vector3.ZERO, 0.05, "metal")
		add_fluted_column(root, Vector3(side * 0.42, 0.44, 0.0), 0.14, 0.52, chrome, 10, Vector3.ZERO, "metal")
		# Stubby robot arms ready to shove
		add_capsule(root, Vector3(side * 0.84, 1.48, 0.16), 0.11, 0.54, chrome, Vector3(-35.0, 0.0, side * 18.0))
		add_sphere(root, Vector3(side * 0.92, 1.32, 0.42), 0.14, neon_pink)

	# Glowing beveled Japanese vending machine torso
	add_beveled_box(root, Vector3(0.0, 1.66, 0.0), Vector3(1.38, 2.05, 0.96), body_mat, Vector3.ZERO, 0.11, "metal")
	# Illuminated front drink window + colorful drink cans
	add_beveled_box(root, Vector3(0.0, 1.95, 0.50), Vector3(1.10, 0.96, 0.08), neon_cyan, Vector3.ZERO, 0.02, "neon")
	for row_y: float in [1.72, 2.12]:
		for cx_off: float in [-0.34, 0.0, 0.34]:
			var can_mat := neon_pink if (absf(cx_off) > 0.1) else neon_amber
			add_cylinder(root, Vector3(cx_off, row_y, 0.55), 0.07, 0.07, 0.20, can_mat)
	# Dispenser chute & glowing rooftop kanji sign
	add_beveled_box(root, Vector3(0.0, 1.02, 0.50), Vector3(0.92, 0.34, 0.10), steel, Vector3.ZERO, 0.03, "metal")
	add_beveled_box(root, Vector3(0.0, 2.80, 0.0), Vector3(1.26, 0.26, 0.72), neon_pink, Vector3.ZERO, 0.06, "neon")
	# Angry glowing scanner eyes on top visor
	add_beveled_box(root, Vector3(-0.28, 2.54, 0.51), Vector3(0.28, 0.12, 0.08), neon_amber, Vector3.ZERO, 0.02, "neon")
	add_beveled_box(root, Vector3(0.28, 2.54, 0.51), Vector3(0.28, 0.12, 0.08), neon_amber, Vector3.ZERO, 0.02, "neon")
	return root


func _create_neon_turnstile_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "NeonTurnstile_%d" % idx
	var steel := make_mat(Color(0.16, 0.19, 0.26), 0.32, 0.82)
	var chrome := make_mat(Color(0.82, 0.88, 0.95), 0.18, 0.90)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.68), 0.16, 0.20, Color(1.0, 0.14, 0.64), 2.0)
	var neon_cyan := make_mat(Color(0.12, 0.95, 1.0), 0.16, 0.20, Color(0.08, 0.90, 1.0), 2.0)
	var caution := make_mat(Color(1.0, 0.82, 0.10), 0.28, 0.15, Color(1.0, 0.76, 0.06), 1.1)

	# Sleek beveled Tokyo subway IC-card turnstile housing + glowing sliding barrier wings
	add_beveled_box(root, Vector3(0.0, 0.58, 0.0), Vector3(0.55, 1.16, 1.65), steel, Vector3.ZERO, 0.08, "metal")
	add_beveled_box(root, Vector3(0.0, 1.18, 0.0), Vector3(0.60, 0.10, 1.72), chrome, Vector3.ZERO, 0.03, "metal")
	# IC-card glowing cyan tap ring on top
	add_torus(root, Vector3(0.0, 1.25, 0.52), 0.16, 0.03, neon_cyan, Vector3.ZERO, "neon")
	# Wide beveled neon barrier wings projecting left & right
	add_beveled_box(root, Vector3(-1.05, 0.72, 0.0), Vector3(1.55, 0.72, 0.14), neon_pink, Vector3.ZERO, 0.04, "neon")
	add_beveled_box(root, Vector3(1.05, 0.72, 0.0), Vector3(1.55, 0.72, 0.14), neon_pink, Vector3.ZERO, 0.04, "neon")
	add_beveled_box(root, Vector3(0.0, 0.14, 0.0), Vector3(3.4, 0.18, 0.34), caution, Vector3.ZERO, 0.04, "metal")
	return root


func _create_reverse_conveyor_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ReverseEscalatorBelt_%d" % idx
	var dark_belt := make_mat(Color(0.10, 0.12, 0.18), 0.45, 0.72)
	var neon_cyan := make_mat(Color(0.10, 0.94, 1.0), 0.14, 0.20, Color(0.08, 0.92, 1.0), 2.0)
	var neon_amber := make_mat(Color(1.0, 0.66, 0.10), 0.18, 0.20, Color(1.0, 0.58, 0.06), 1.8)

	# Low-profile glowing cyber escalator turbine pad with torus ring & directional downhill chevrons
	add_cylinder(root, Vector3(0.0, 0.06, 0.0), 2.75, 2.85, 0.12, dark_belt)
	add_torus(root, Vector3(0.0, 0.11, 0.0), 2.86, 0.08, neon_amber, Vector3.ZERO, "neon")
	for cz: float in [-1.35, 0.0, 1.35]:
		add_beveled_box(root, Vector3(-0.48, 0.14, cz - 0.22), Vector3(1.15, 0.06, 0.22), neon_cyan, Vector3(0.0, 32.0, 0.0), 0.02, "neon")
		add_beveled_box(root, Vector3(0.48, 0.14, cz - 0.22), Vector3(1.15, 0.06, 0.22), neon_cyan, Vector3(0.0, -32.0, 0.0), 0.02, "neon")
	return root


func _build_neon_vending_alley_squeeze(z_entry: float) -> void:
	## Tight cyberpunk Tokyo vending-machine alley (2.7m center gap) flanking both sides of the
	## escalator, rewarding players who grab the preceding Wank It pickup to shrink their 3rd leg!
	var steel_mat := make_mat(Color(0.14, 0.16, 0.24), 0.36, 0.78)
	var vm_red := make_mat(Color(0.88, 0.14, 0.24), 0.32, 0.48)
	var vm_blue := make_mat(Color(0.14, 0.42, 0.92), 0.32, 0.48)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.70), 0.16, 0.20, Color(1.0, 0.14, 0.66), 2.0)
	var neon_cyan := make_mat(Color(0.12, 0.96, 1.0), 0.16, 0.20, Color(0.08, 0.92, 1.0), 2.0)
	var neon_gold := make_mat(Color(1.0, 0.80, 0.14), 0.18, 0.15, Color(1.0, 0.74, 0.08), 1.75)
	var gap_half := 1.35

	for gate_i in range(2):
		var gz := z_entry - float(gate_i) * 5.6
		var sp := sample_spine(gz)
		var cx := float(sp["x"])
		var hw := float(sp["half_width"])
		var wall_w := maxf(1.4, hw + 0.5 - gap_half)
		var wall_h := 3.4
		var wall_d := 2.1

		for side: float in [-1.0, 1.0]:
			var inner_x := cx + side * gap_half
			var wx := inner_x + side * (wall_w * 0.5)
			var gy := sample_surface_y(wx, gz)
			var body_mat: StandardMaterial3D = vm_red if ((gate_i + (0 if side < 0.0 else 1)) % 2 == 0) else vm_blue
			var trim_mat: StandardMaterial3D = neon_pink if side < 0.0 else neon_cyan

			# Solid Jolt-safe vending-machine bank narrowing the lane
			add_box(
				_hazards_root,
				Vector3(wx, gy + wall_h * 0.5 - 0.30, gz),
				Vector3(wall_w, wall_h, wall_d),
				body_mat,
				Vector3.ZERO,
				true
			)
			# Glowing inner alley display face & cyberpunk neon trim
			add_beveled_box(
				_hazards_root,
				Vector3(inner_x + side * 0.08, gy + 1.85, gz),
				Vector3(0.14, 1.65, 1.65),
				trim_mat,
				Vector3.ZERO,
				0.03,
				"neon"
			)
			add_beveled_box(
				_hazards_root,
				Vector3(inner_x + side * 0.18, gy + wall_h - 0.15, gz),
				Vector3(0.32, 0.24, wall_d + 0.12),
				neon_gold,
				Vector3.ZERO,
				0.04,
				"neon"
			)
			add_beveled_box(
				_hazards_root,
				Vector3(wx, gy + wall_h + 0.22, gz),
				Vector3(wall_w + 0.15, 0.32, wall_d + 0.15),
				steel_mat,
				Vector3.ZERO,
				0.06,
				"metal"
			)


func _create_turbo_escalator_lane_visual(idx: int) -> Node3D:
	## Electric emerald-green & cyan Turbo Up-Escalator Tailwind pad with bold uphill (-Z) chevrons!
	var root := Node3D.new()
	root.name = "TurboUpEscalatorLane_%d" % idx
	var dark_deck := make_mat(Color(0.08, 0.14, 0.18), 0.36, 0.78)
	var turbo_green := make_mat(Color(0.14, 1.0, 0.48), 0.14, 0.20, Color(0.10, 0.98, 0.44), 2.2)
	var neon_cyan := make_mat(Color(0.12, 0.96, 1.0), 0.14, 0.20, Color(0.08, 0.92, 1.0), 1.9)

	add_cylinder(root, Vector3(0.0, 0.06, 0.0), 2.85, 2.95, 0.12, dark_deck)
	add_torus(root, Vector3(0.0, 0.12, 0.0), 2.96, 0.09, turbo_green, Vector3.ZERO, "neon")
	add_torus(root, Vector3(0.0, 0.16, 0.0), 2.35, 0.05, neon_cyan, Vector3.ZERO, "neon")
	# Uphill-pointing (-Z) glowing emerald speed chevrons
	for cz: float in [-1.45, 0.0, 1.45]:
		add_beveled_box(root, Vector3(-0.52, 0.15, cz + 0.22), Vector3(1.22, 0.06, 0.24), turbo_green, Vector3(0.0, -32.0, 0.0), 0.02, "neon")
		add_beveled_box(root, Vector3(0.52, 0.15, cz + 0.22), Vector3(1.22, 0.06, 0.24), turbo_green, Vector3(0.0, 32.0, 0.0), 0.02, "neon")
	return root
