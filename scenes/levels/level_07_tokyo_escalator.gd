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
		"boulder_ts": [0.24, 0.41, 0.59, 0.77, 0.92],
		"slip_ts": [0.21, 0.39, 0.57, 0.75, 0.90],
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

	# Crisp salaryman shirt collar & neat red necktie
	add_cylinder(root, Vector3(0.0, 1.38, 0.02), 0.29, 0.34, 0.13, collar_white)
	add_box(root, Vector3(0.0, 1.31, 0.34), Vector3(0.14, 0.13, 0.10), tie_red)
	add_box(root, Vector3(0.0, 1.00, 0.44), Vector3(0.15, 0.52, 0.06), tie_red, Vector3(-11.0, 0.0, 0.0))
	add_prism(root, Vector3(0.0, 0.70, 0.48), Vector3(0.15, 0.14, 0.06), tie_red, Vector3(169.0, 0.0, 0.0))

	# Plump Shiba head, puffy cream cheeks, snout, and glossy black nose
	add_sphere(root, Vector3(0.0, 1.74, 0.04), 0.45, gold_fur, Vector3(1.08, 0.96, 1.02))
	add_sphere(root, Vector3(-0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.0, 1.64, 0.43), 0.18, cream_fur, Vector3(1.05, 0.80, 1.18))
	add_sphere(root, Vector3(0.0, 1.69, 0.60), 0.065, nose_mat, Vector3(1.15, 0.85, 0.90))

	# Perky triangular Shiba ears (outer golden + inner cream/pink)
	add_prism(root, Vector3(-0.28, 2.18, 0.02), Vector3(0.24, 0.34, 0.16), gold_fur, Vector3(8.0, 0.0, 18.0))
	add_prism(root, Vector3(0.28, 2.18, 0.02), Vector3(0.24, 0.34, 0.16), gold_fur, Vector3(8.0, 0.0, -18.0))
	add_prism(root, Vector3(-0.28, 2.15, 0.08), Vector3(0.13, 0.21, 0.06), inner_ear, Vector3(8.0, 0.0, 18.0))
	add_prism(root, Vector3(0.28, 2.15, 0.08), Vector3(0.13, 0.21, 0.06), inner_ear, Vector3(8.0, 0.0, -18.0))

	# Sleek glowing cyan cyberpunk visor shades
	add_box(root, Vector3(0.0, 1.80, 0.42), Vector3(0.76, 0.18, 0.14), visor_cyan)
	add_box(root, Vector3(0.0, 1.89, 0.42), Vector3(0.80, 0.04, 0.16), chrome_mat)
	add_box(root, Vector3(-0.42, 1.80, 0.20), Vector3(0.05, 0.08, 0.46), chrome_mat)
	add_box(root, Vector3(0.42, 1.80, 0.20), Vector3(0.05, 0.08, 0.46), chrome_mat)

	# Curled fluffy Shiba tail tucked over lower back
	add_capsule(root, Vector3(0.0, 0.98, -0.48), 0.14, 0.44, gold_fur, Vector3(48.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 1.24, -0.44), 0.18, cream_fur, Vector3(1.0, 1.1, 1.0))

	# Fun per-milestone bonus accessory
	if milestone_idx == 2:
		# Holding a hot canned coffee from the Vending Machine Deck
		var can_mat := make_mat(Color(0.14, 0.42, 0.92), 0.22, 0.72, Color(0.20, 0.56, 1.0), 0.35)
		add_cylinder(root, Vector3(0.78, 1.38, 0.28), 0.08, 0.08, 0.24, can_mat)
	elif milestone_idx == 3:
		# Glowing neon ramen headband
		var band_mat := make_mat(Color(1.0, 0.22, 0.58), 0.4, 0.1, Color(1.0, 0.18, 0.55), 0.9)
		add_cylinder(root, Vector3(0.0, 1.98, 0.04), 0.43, 0.44, 0.07, band_mat)
	elif milestone_idx == 4:
		# Neon magenta arcade headphones
		var pink_neon := make_mat(Color(1.0, 0.20, 0.74), 0.25, 0.4, Color(1.0, 0.18, 0.72), 1.0)
		add_cylinder(root, Vector3(-0.49, 1.76, 0.04), 0.13, 0.13, 0.09, pink_neon, Vector3(0.0, 0.0, 90.0))
		add_cylinder(root, Vector3(0.49, 1.76, 0.04), 0.13, 0.13, 0.09, pink_neon, Vector3(0.0, 0.0, 90.0))
	elif milestone_idx >= 5:
		# Golden Shibuya Sky VIP star/crown badge
		var vip_gold := make_mat(Color(1.0, 0.84, 0.18), 0.2, 0.85, Color(1.0, 0.80, 0.12), 0.95)
		add_cylinder(root, Vector3(0.0, 2.34, 0.04), 0.24, 0.18, 0.16, vip_gold)
		if milestone_idx >= 6:
			add_sphere(root, Vector3(0.0, 2.58, 0.04), 0.11, visor_cyan)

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
		# Milestone 1: Yellow "SORRY! BROKEN ESCALATOR" Maintenance Gantry Arch + Subway Gate Kiosk
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 8.8
			var col_h := maxf(4.0, col_top - col_bot)
			add_box(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), Vector3(1.1, col_h, 1.1), dark_steel)
			add_box(group, Vector3(sx, base_y + 0.7, 0.0), Vector3(1.35, 1.6, 1.35), caution_yellow)
			add_box(group, Vector3(sx, 4.8, 0.62), Vector3(0.28, 6.2, 0.14), caution_yellow)
			add_box(group, Vector3(sx, 4.8, -0.62), Vector3(0.28, 6.2, 0.14), neon_cyan)

		# Overhead maintenance arch (bottom clearance at y = 7.8m)
		add_box(group, Vector3(0.0, 8.6, 0.0), Vector3(pillar_x * 2.0 + 2.2, 1.6, 1.5), dark_steel)
		add_box(group, Vector3(0.0, 8.6, 0.80), Vector3(pillar_x * 2.0 - 0.6, 1.1, 0.12), caution_yellow)
		add_box(group, Vector3(0.0, 8.6, -0.80), Vector3(pillar_x * 2.0 - 0.6, 1.1, 0.12), caution_yellow)
		# Hazard beacon domes atop gantry
		for bx in [-5.8, -2.0, 2.0, 5.8]:
			add_cylinder(group, Vector3(bx, 9.75, 0.0), 0.34, 0.42, 0.70, neon_amber)

		# Subway station ticket kiosk grounded cleanly on left flank
		var kx := -pillar_x - 3.0
		var kz := -1.8
		var ky := sample_surface_y(pos.x + kx, pos.z + kz) - pos.y
		var k_bot := ky - 1.6
		var k_top := ky + 4.4
		add_box(group, Vector3(kx, (k_bot + k_top) * 0.5, kz), Vector3(3.4, k_top - k_bot, 4.8), dark_steel)
		add_box(group, Vector3(kx + 1.75, ky + 2.5, kz), Vector3(0.14, 1.8, 3.4), holo_cyan)
		add_box(group, Vector3(kx, k_top + 0.18, kz), Vector3(3.8, 0.36, 5.2), neon_cyan)

	elif milestone_idx == 2:
		# Milestone 2: Glowing Tokyo Vending Machine Deck + Overhead Boss Coffee Hologram Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 9.2
			add_cylinder(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.46, 0.56, col_top - col_bot, chrome_mat)
			add_box(group, Vector3(sx, 4.4, 0.52), Vector3(0.18, 7.0, 0.14), neon_cyan)
			# Side vending machine cluster on grounded steel balcony deck
			var vx := side * (pillar_x + 2.8)
			var vy := sample_surface_y(pos.x + vx, pos.z) - pos.y
			var deck_top := maxf(0.55, vy + 0.55)
			var deck_bot := vy - 2.4
			add_box(group, Vector3(vx, (deck_top + deck_bot) * 0.5, 0.0), Vector3(4.2, deck_top - deck_bot, 9.0), dark_steel)
			var vm_colors := [neon_cyan, neon_pink, neon_amber]
			for k in range(3):
				var vz := -2.8 + float(k) * 2.8
				var front_col: Material = vm_colors[k % vm_colors.size()]
				add_box(group, Vector3(vx, deck_top + 1.5, vz), Vector3(1.5, 3.0, 2.0), dark_steel)
				add_box(group, Vector3(vx - side * 0.78, deck_top + 1.85, vz), Vector3(0.12, 1.65, 1.6), front_col)
				add_box(group, Vector3(vx - side * 0.78, deck_top + 0.55, vz), Vector3(0.14, 0.45, 1.4), chrome_mat)

		# Overhead neon canopy arch (clearance y >= 8.0m) + Giant Hologram Coffee Can!
		add_box(group, Vector3(0.0, 8.9, 0.0), Vector3(pillar_x * 2.0 + 2.4, 1.1, 1.6), dark_steel)
		add_box(group, Vector3(0.0, 8.35, 0.0), Vector3(pillar_x * 2.0 + 1.8, 0.22, 1.7), neon_cyan)
		add_box(group, Vector3(0.0, 9.50, 0.0), Vector3(pillar_x * 2.0 + 1.8, 0.22, 1.7), neon_pink)
		add_cylinder(group, Vector3(0.0, 11.4, 0.0), 1.15, 1.15, 3.2, holo_cyan)
		add_cylinder(group, Vector3(0.0, 13.05, 0.0), 1.18, 1.18, 0.22, chrome_mat)
		add_cylinder(group, Vector3(0.0, 9.85, 0.0), 1.18, 1.18, 0.22, chrome_mat)

	elif milestone_idx == 3:
		# Milestone 3: Iconic Glowing Neon Ramen Plaza + Cyberpunk Torii Arch + Hologram Billboard
		var wood_dark := make_mat(Color(0.24, 0.13, 0.09), 0.72)
		var lantern_red := make_mat(Color(1.0, 0.20, 0.14), 0.35, 0.0, Color(1.0, 0.18, 0.10), 1.7)
		var broth_gold := make_mat(Color(1.0, 0.76, 0.22), 0.25, 0.1, Color(1.0, 0.70, 0.14), 1.35)

		# Cyberpunk Torii-inspired Neon Arch (pillars at ±8.4m, clearance >= 8.0m)
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 9.9
			add_cylinder(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 0.52, 0.62, col_top - col_bot, lantern_red)
			add_box(group, Vector3(sx, 4.6, 0.58), Vector3(0.20, 7.6, 0.14), neon_amber)
		add_box(group, Vector3(0.0, 8.5, 0.0), Vector3(pillar_x * 2.0 + 2.6, 0.85, 1.1), lantern_red)
		add_box(group, Vector3(0.0, 9.8, 0.0), Vector3(pillar_x * 2.0 + 4.4, 0.95, 1.45), dark_steel)
		add_box(group, Vector3(0.0, 9.8, 0.78), Vector3(pillar_x * 2.0 + 4.0, 0.32, 0.14), neon_pink)
		add_box(group, Vector3(0.0, 9.8, -0.78), Vector3(pillar_x * 2.0 + 4.0, 0.32, 0.14), neon_cyan)

		# Glowing Neon Ramen Kiosk grounded on left platform (x = -11.4m)
		var kx := -pillar_x - 3.0
		var ky := sample_surface_y(pos.x + kx, pos.z) - pos.y
		var plat_top := maxf(0.4, ky + 0.5)
		var plat_bot := ky - 2.4
		add_box(group, Vector3(kx, (plat_top + plat_bot) * 0.5, 0.0), Vector3(5.6, plat_top - plat_bot, 9.6), dark_steel)
		add_box(group, Vector3(kx, plat_top + 1.8, 0.0), Vector3(4.6, 3.6, 7.6), wood_dark)
		add_box(group, Vector3(kx + 2.35, plat_top + 1.1, 0.0), Vector3(0.6, 1.3, 6.8), chrome_mat)
		add_box(group, Vector3(kx + 0.2, plat_top + 4.0, 0.0), Vector3(5.6, 0.55, 8.8), dark_steel, Vector3(0.0, 0.0, -8.0))
		add_box(group, Vector3(kx + 2.7, plat_top + 3.7, 0.0), Vector3(0.18, 0.30, 8.6), neon_amber)
		# Glowing red paper chochin lanterns under eaves
		for lz in [-3.0, -1.0, 1.0, 3.0]:
			add_sphere(group, Vector3(kx + 2.55, plat_top + 2.95, lz), 0.38, lantern_red, Vector3(0.9, 1.35, 0.9))
		# Giant glowing rooftop ramen bowl sign with chopsticks
		add_cylinder(group, Vector3(kx, plat_top + 5.4, 0.0), 1.65, 0.95, 1.5, lantern_red)
		add_cylinder(group, Vector3(kx, plat_top + 6.2, 0.0), 1.55, 1.55, 0.24, broth_gold)
		add_box(group, Vector3(kx + 0.3, plat_top + 7.2, -0.4), Vector3(0.14, 2.6, 0.14), chrome_mat, Vector3(14.0, 0.0, -24.0))
		add_box(group, Vector3(kx + 0.5, plat_top + 7.2, 0.2), Vector3(0.14, 2.6, 0.14), chrome_mat, Vector3(-12.0, 0.0, -28.0))

		# Giant hologram billboard grounded on right side (x = +11.4m)
		var bx := pillar_x + 3.0
		var by := sample_surface_y(pos.x + bx, pos.z) - pos.y
		var pole_bot := by - 1.8
		var pole_top := 8.0
		add_cylinder(group, Vector3(bx, (pole_bot + pole_top) * 0.5, 0.0), 0.42, 0.52, pole_top - pole_bot, dark_steel)
		add_box(group, Vector3(bx, 7.6, 0.0), Vector3(0.45, 5.2, 7.8), dark_steel)
		add_box(group, Vector3(bx - 0.30, 7.6, 0.0), Vector3(0.16, 4.6, 7.2), holo_pink)
		add_box(group, Vector3(bx - 0.34, 10.1, 0.0), Vector3(0.22, 0.26, 7.8), neon_cyan)

	elif milestone_idx == 4:
		# Milestone 4: Arcade Overpass — Twin Giant Hologram Billboards + Double-Deck Neon Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 1.4
			var col_top := 10.8
			add_box(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), Vector3(1.2, col_top - col_bot, 1.6), dark_steel)
			add_box(group, Vector3(sx, 5.2, 0.86), Vector3(0.24, 8.6, 0.14), neon_pink if side < 0.0 else neon_cyan)
			add_box(group, Vector3(sx, 5.2, -0.86), Vector3(0.24, 8.6, 0.14), neon_cyan if side < 0.0 else neon_pink)

			# Giant angled hologram billboard tower grounded outside each pillar
			var bx := side * (pillar_x + 3.4)
			var by := sample_surface_y(pos.x + bx, pos.z - 0.8) - pos.y
			var b_bot := by - 2.0
			var b_top := 9.8
			add_box(group, Vector3(bx, (b_bot + b_top) * 0.5, -0.8), Vector3(1.1, b_top - b_bot, 1.1), dark_steel)
			add_box(group, Vector3(bx, 8.6, -0.8), Vector3(0.45, 6.2, 8.2), dark_steel)
			add_box(group, Vector3(bx - side * 0.32, 8.6, -0.8), Vector3(0.18, 5.5, 7.5), holo_cyan if side < 0.0 else holo_pink)
			add_box(group, Vector3(bx - side * 0.36, 11.6, -0.8), Vector3(0.24, 0.30, 8.2), neon_pink if side < 0.0 else neon_cyan)
			add_box(group, Vector3(bx - side * 0.36, 5.6, -0.8), Vector3(0.24, 0.30, 8.2), caution_yellow)

		# Double-deck neon arcade overpass arch (bottom beam at y = 8.4m)
		add_box(group, Vector3(0.0, 8.8, 0.0), Vector3(pillar_x * 2.0 + 2.4, 0.85, 1.8), dark_steel)
		add_box(group, Vector3(0.0, 10.5, 0.0), Vector3(pillar_x * 2.0 + 3.0, 0.85, 1.8), dark_steel)
		add_box(group, Vector3(0.0, 9.65, 0.92), Vector3(pillar_x * 2.0 - 1.2, 1.25, 0.14), holo_pink)
		add_box(group, Vector3(0.0, 9.65, -0.92), Vector3(pillar_x * 2.0 - 1.2, 1.25, 0.14), holo_cyan)
		for cx_off in [-6.0, -3.0, 0.0, 3.0, 6.0]:
			add_box(group, Vector3(cx_off, 11.4, 0.0), Vector3(0.35, 1.2, 0.35), neon_cyan if int(absf(cx_off)) % 2 == 0 else neon_pink)

	else:
		# Milestone 5: Penthouse Skybridge — Glass-and-Chrome Spire Towers & Rooftop Approach Portal
		var glass_panel := make_mat(Color(0.32, 0.72, 0.96), 0.12, 0.35, Color(0.12, 0.56, 0.86), 0.45, 0.45)
		for side: float in [-1.0, 1.0]:
			var sx := side * (pillar_x + 0.4)
			var base_y := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := base_y - 2.0
			var col_top := 12.85
			add_box(group, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), Vector3(1.6, col_top - col_bot, 2.2), dark_steel)
			add_box(group, Vector3(sx, 6.0, 0.0), Vector3(1.85, 11.2, 1.2), glass_panel)
			add_box(group, Vector3(sx, 6.4, 1.18), Vector3(0.28, 12.0, 0.16), neon_cyan)
			add_box(group, Vector3(sx, 6.4, -1.18), Vector3(0.28, 12.0, 0.16), neon_pink)
			# Skyscraper antenna spire
			add_cylinder(group, Vector3(sx, 15.2, 0.0), 0.08, 0.28, 5.4, chrome_mat)
			add_sphere(group, Vector3(sx, 18.0, 0.0), 0.34, neon_pink)

		# Sleek skybridge overhead deck (clearance >= 8.5m)
		add_box(group, Vector3(0.0, 9.2, 0.0), Vector3(pillar_x * 2.0 + 3.2, 1.3, 2.4), dark_steel)
		add_box(group, Vector3(0.0, 9.2, 1.26), Vector3(pillar_x * 2.0 + 2.6, 0.34, 0.16), neon_cyan)
		add_box(group, Vector3(0.0, 9.2, -1.26), Vector3(pillar_x * 2.0 + 2.6, 0.34, 0.16), neon_cyan)
		add_box(group, Vector3(0.0, 10.6, 0.0), Vector3(pillar_x * 2.0 + 0.8, 1.35, 0.22), holo_cyan)
		add_box(group, Vector3(0.0, 11.45, 0.0), Vector3(pillar_x * 2.0 + 1.4, 0.26, 0.34), caution_yellow)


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

	var z := -12.0
	var cluster_idx: int = 0
	while z >= -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))

		# 1. Sleek glass-and-chrome neon handrail balustrades grounded outside both edges
		for side: float in [-1.0, 1.0]:
			var rx := cx + side * safe_edge_x
			var ry := sample_surface_y(rx, z)
			var rail_neon: StandardMaterial3D = neon_cyan if side < 0.0 else neon_pink
			var skirt_bot := minf(cy - 1.75, ry - 1.6)
			var skirt_top := cy + 0.55
			add_box(parent, Vector3(rx, (skirt_bot + skirt_top) * 0.5, z), Vector3(0.45, skirt_top - skirt_bot, 15.5), steel_frame, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx, cy + 1.05, z), Vector3(0.16, 1.15, 15.2), rail_glass, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx, cy + 1.72, z), Vector3(0.32, 0.18, 15.6), chrome_mat, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx - side * 0.22, cy + 0.58, z), Vector3(0.10, 0.14, 15.4), rail_neon, Vector3(slope_deg, 0.0, 0.0))

		# 2. Towering dark-glass cyberpunk skyscrapers grounded on both sides with glowing window grids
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
			var body_mat: StandardMaterial3D = tower_dark if ((cluster_idx + side_i) % 2 == 0) else tower_mid
			var trim_mat: StandardMaterial3D = neon_cycle[(cluster_idx + side_i) % neon_cycle.size()]
			var w_mat: StandardMaterial3D = win_cycle[(cluster_idx * 2 + side_i) % win_cycle.size()]

			add_box(parent, Vector3(bx, by, z), Vector3(b_w, b_h, b_d), body_mat)

			# Glowing vertical neon skyscraper edge strips facing the escalator
			var face_x := bx - side * (b_w * 0.5 + 0.14)
			add_box(parent, Vector3(face_x, by + 4.0, z - b_d * 0.44), Vector3(0.22, b_h - 10.0, 0.26), trim_mat)
			add_box(parent, Vector3(face_x, by + 4.0, z + b_d * 0.44), Vector3(0.22, b_h - 10.0, 0.26), trim_mat)

			# Glowing horizontal window grid bands along upper facade
			for band in range(4):
				var wy := cy + 3.0 + float(band) * 7.5
				if wy < by + b_h * 0.46:
					add_box(parent, Vector3(face_x, wy, z), Vector3(0.18, 1.35, b_d * 0.78), w_mat)

			# Rooftop neon crown frame
			add_box(parent, Vector3(bx, by + b_h * 0.5 + 0.45, z), Vector3(b_w * 0.92, 0.7, b_d * 0.92), trim_mat)

		# 3. Bright pink/cyan/amber glowing neon signboards on grounded pylons projecting toward the corridor
		var sign_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
		var sign_x := cx + sign_side * (path_half_width + 9.2)
		var sign_g := sample_surface_y(sign_x, z)
		var sign_y := maxf(cy + 6.2, sign_g + 6.8) + float(cluster_idx % 3) * 2.2
		var sign_neon: StandardMaterial3D = neon_cycle[(cluster_idx + 1) % neon_cycle.size()]
		var sign_sub: StandardMaterial3D = neon_cycle[(cluster_idx + 2) % neon_cycle.size()]
		var pylon_bot := sign_g - 1.8
		add_cylinder(parent, Vector3(sign_x + sign_side * 0.35, (pylon_bot + sign_y) * 0.5, z), 0.24, 0.32, maxf(2.0, sign_y - pylon_bot), steel_frame)
		add_box(parent, Vector3(sign_x + sign_side * 3.4, sign_y, z), Vector3(6.8, 0.28, 0.28), steel_frame)
		if cluster_idx % 3 == 0:
			# Tall vertical Tokyo katakana-style neon blade sign
			add_box(parent, Vector3(sign_x, sign_y + 1.4, z), Vector3(0.42, 6.2, 1.85), steel_frame)
			add_box(parent, Vector3(sign_x - sign_side * 0.24, sign_y + 1.4, z), Vector3(0.14, 5.5, 1.4), sign_neon)
			add_box(parent, Vector3(sign_x, sign_y + 4.65, z), Vector3(0.50, 0.30, 2.0), sign_sub)
		else:
			# Wide glowing cyberpunk shop signboard
			add_box(parent, Vector3(sign_x, sign_y, z), Vector3(0.42, 2.4, 5.2), steel_frame)
			add_box(parent, Vector3(sign_x - sign_side * 0.24, sign_y, z), Vector3(0.14, 1.9, 4.6), sign_neon)
			add_box(parent, Vector3(sign_x - sign_side * 0.26, sign_y + 1.18, z), Vector3(0.18, 0.22, 5.1), sign_sub)

		# 4. Colorful drink vending machines tucked safely on grounded side service platforms
		if cluster_idx % 2 == 1:
			var vm_side := -sign_side
			var vx := cx + vm_side * (path_half_width + 4.1)
			var vy := sample_surface_y(vx, z)
			var vm_body: StandardMaterial3D = vm_bodies[cluster_idx % vm_bodies.size()]
			var vm_glow: StandardMaterial3D = neon_cycle[cluster_idx % neon_cycle.size()]
			var plat_top := maxf(cy - 0.05, vy + 0.15)
			var plat_bot := vy - 2.2
			add_box(parent, Vector3(vx, (plat_top + plat_bot) * 0.5, z), Vector3(2.8, plat_top - plat_bot, 3.2), steel_frame)
			add_box(parent, Vector3(vx, plat_top + 1.4, z), Vector3(1.35, 2.8, 1.9), vm_body)
			add_box(parent, Vector3(vx - vm_side * 0.70, plat_top + 1.7, z), Vector3(0.12, 1.45, 1.55), vm_glow)
			add_box(parent, Vector3(vx - vm_side * 0.70, plat_top + 0.6, z), Vector3(0.14, 0.38, 1.35), chrome_mat)

		# 5. Orange traffic cones grounded via sample_surface_y along outer maintenance ledge
		if cluster_idx % 2 == 0:
			var cone_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			for c_off: float in [-2.6, 2.6]:
				var kz := z + c_off
				var ksp := sample_spine(kz)
				var kx := float(ksp["x"]) + cone_side * (path_half_width + 2.55)
				var ky := sample_surface_y(kx, kz)
				add_box(parent, Vector3(kx, ky + 0.06, kz), Vector3(0.76, 0.24, 0.76), cone_orange)
				add_cylinder(parent, Vector3(kx, ky + 0.60, kz), 0.07, 0.28, 1.05, cone_orange)
				add_cylinder(parent, Vector3(kx, ky + 0.74, kz), 0.15, 0.21, 0.22, cone_white)

		# 6. Glowing overhead neon light arches (clearance >= 7.9m!) grounded every 2nd cluster
		if cluster_idx % 2 == 0 and cluster_idx > 0:
			var arch_x := path_half_width + 2.8 # 8.8m from center
			var arch_neon: StandardMaterial3D = neon_cycle[(cluster_idx >> 1) % neon_cycle.size()]
			var arch_top_y := cy + 8.6
			for side: float in [-1.0, 1.0]:
				var leg_x := cx + side * arch_x
				var leg_bot := sample_surface_y(leg_x, z) - 1.6
				var leg_h := maxf(4.0, arch_top_y - leg_bot)
				add_box(parent, Vector3(leg_x, (leg_bot + arch_top_y) * 0.5, z), Vector3(0.55, leg_h, 0.55), steel_frame)
				add_box(parent, Vector3(cx + side * (arch_x - 0.32), cy + 4.4, z), Vector3(0.14, 7.6, 0.22), arch_neon)
			add_box(parent, Vector3(cx, arch_top_y, z), Vector3(arch_x * 2.0 + 0.9, 0.62, 0.75), steel_frame)
			add_box(parent, Vector3(cx, arch_top_y - 0.36, z), Vector3(arch_x * 2.0 - 0.6, 0.18, 0.32), arch_neon)

		# 7. Grand distant skyline megatowers grounded for epic Shibuya night depth
		if cluster_idx % 5 == 2:
			for d_side: float in [-1.0, 1.0]:
				var dx := cx + d_side * (64.0 + float((cluster_idx * 3) % 18))
				var dh := 115.0 + float((cluster_idx * 9) % 45)
				var d_base := minf(cy - 35.0, sample_surface_y(dx, z - 8.0) - 18.0)
				var dy := d_base + dh * 0.5
				var d_neon: StandardMaterial3D = neon_cycle[(cluster_idx + (0 if d_side < 0.0 else 2)) % neon_cycle.size()]
				add_box(parent, Vector3(dx, dy, z - 8.0), Vector3(22.0, dh, 22.0), tower_dark)
				add_box(parent, Vector3(dx, dy + dh * 0.5 + 0.9, z - 8.0), Vector3(20.5, 1.4, 20.5), d_neon)
				add_cylinder(parent, Vector3(dx, dy + dh * 0.5 + 11.0, z - 8.0), 0.25, 0.65, 20.0, chrome_mat)
				add_sphere(parent, Vector3(dx, dy + dh * 0.5 + 21.5, z - 8.0), 1.1, neon_pink)

		z -= 18.0
		cluster_idx += 1

	# 8. Shibuya Sky Rooftop Helipad Framing around the Summit Pad (grounded outside pad edges!)
	var s_pos := _summit_pos
	var pad_center := s_pos + Vector3(0.0, 0.0, -9.0)
	var heli_ring_x := path_half_width + 4.4 # 10.4m from center, outside summit pad width
	for side: float in [-1.0, 1.0]:
		# Glowing corner aviation beacon towers grounded below Shibuya Sky rooftop
		for bz_off: float in [-7.5, 7.5]:
			var bx := pad_center.x + side * heli_ring_x
			var bz := pad_center.z + bz_off
			var b_bot := minf(pad_center.y - 0.5, sample_surface_y(bx, bz) - 2.2)
			var b_top := pad_center.y + 6.6
			add_cylinder(parent, Vector3(bx, (b_bot + b_top) * 0.5, bz), 0.32, 0.46, b_top - b_bot, steel_frame)
			add_sphere(parent, Vector3(bx, b_top + 0.3, bz), 0.45, neon_cyan if bz_off < 0.0 else neon_pink)
	# Glowing helipad "H" decal bars resting flush on the back of the rooftop plaza
	var h_y := pad_center.y + 0.06
	var h_z := pad_center.z - 2.2
	add_box(parent, Vector3(pad_center.x - 2.6, h_y, h_z), Vector3(0.55, 0.06, 5.2), neon_amber)
	add_box(parent, Vector3(pad_center.x + 2.6, h_y, h_z), Vector3(0.55, 0.06, 5.2), neon_amber)
	add_box(parent, Vector3(pad_center.x, h_y, h_z), Vector3(5.2, 0.06, 0.55), neon_amber)
	# Twin glowing skyline backdrop spires behind the rooftop summit
	for side: float in [-1.0, 1.0]:
		add_box(parent, Vector3(pad_center.x + side * 14.0, pad_center.y - 18.0, pad_center.z - 22.0), Vector3(11.0, 74.0, 11.0), tower_mid)
		add_box(parent, Vector3(pad_center.x + side * 14.0, pad_center.y + 19.6, pad_center.z - 22.0), Vector3(10.2, 0.9, 10.2), neon_cyan if side < 0.0 else neon_pink)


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
	var z_max := Z_START - 0.045 * total_length
	var cand := clampf(target_z, z_min, z_max)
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
		cand = clampf(target_z + dir * mag, z_min, z_max)
	return cand


func _populate_level_hazards(_parent: Node3D) -> void:
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7007

	# 1. 18 Rogue Cyber-Cats / Glitch Roombas (BITER, progressively denser toward the summit)
	var biter_ts := progressive_ts(18, 0.05, 0.94, 1.65, 7011)
	for i in range(biter_ts.size()):
		var z := Z_START - biter_ts[i] * total_length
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
		var z := Z_START - patrol_ts[i] * total_length
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_vending_mech_visual(i), {
			"name": "Rampaging Vending-Machine Mech",
			"patrol_radius": 4.5,
			"move_speed": 2.8 + float(i % 3) * 0.16,
			"knockback_impulse": 20.5,
			"hit_radius": 1.55,
		})

	var placed_obstacle_zs: Array[float] = []
	var conveyor_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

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
		var gz := float(anchor["z"]) + (2.5 if (guard_count % 2 == 0) else -2.5)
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


func _create_cyber_cat_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "RogueCyberCat_%d" % idx
	var chrome := make_mat(Color(0.80, 0.85, 0.92), 0.18, 0.90)
	var dark_chassis := make_mat(Color(0.12, 0.14, 0.22), 0.35, 0.78)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.72), 0.16, 0.25, Color(1.0, 0.14, 0.68), 1.9)
	var visor_cyan := make_mat(Color(0.12, 0.96, 1.0), 0.12, 0.30, Color(0.08, 0.94, 1.0), 2.1)

	# Roomba-style hovering chrome disc base + neon-pink bumper ring
	add_cylinder(root, Vector3(0.0, 0.14, 0.0), 0.52, 0.56, 0.18, dark_chassis)
	add_cylinder(root, Vector3(0.0, 0.16, 0.0), 0.58, 0.58, 0.07, neon_pink)

	# Sleek cyber-cat body & head mounted atop chassis
	add_sphere(root, Vector3(0.0, 0.42, -0.05), 0.34, chrome, Vector3(0.95, 0.80, 1.25))
	add_sphere(root, Vector3(0.0, 0.64, 0.26), 0.25, chrome, Vector3(1.05, 0.92, 0.98))

	# Glowing cyan cyber-visor eyes
	add_box(root, Vector3(0.0, 0.68, 0.46), Vector3(0.42, 0.12, 0.10), visor_cyan)

	# Perky chrome & neon-pink triangular robotic cat ears
	add_prism(root, Vector3(-0.17, 0.92, 0.24), Vector3(0.14, 0.22, 0.10), chrome, Vector3(6.0, 0.0, 16.0))
	add_prism(root, Vector3(0.17, 0.92, 0.24), Vector3(0.14, 0.22, 0.10), chrome, Vector3(6.0, 0.0, -16.0))
	add_prism(root, Vector3(-0.17, 0.91, 0.28), Vector3(0.07, 0.13, 0.05), neon_pink, Vector3(6.0, 0.0, 16.0))
	add_prism(root, Vector3(0.17, 0.91, 0.28), Vector3(0.07, 0.13, 0.05), neon_pink, Vector3(6.0, 0.0, -16.0))

	# Whipping neon-pink cyber antenna tail
	add_capsule(root, Vector3(0.0, 0.66, -0.46), 0.045, 0.48, chrome, Vector3(42.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.90, -0.62), 0.08, neon_pink)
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

	# Stubby hydraulic robot feet & legs resting at y = 0
	for side: float in [-1.0, 1.0]:
		add_box(root, Vector3(side * 0.42, 0.10, 0.06), Vector3(0.38, 0.20, 0.56), steel)
		add_cylinder(root, Vector3(side * 0.42, 0.44, 0.0), 0.13, 0.15, 0.52, chrome)
		# Stubby robot arms ready to shove
		add_capsule(root, Vector3(side * 0.84, 1.48, 0.16), 0.11, 0.54, chrome, Vector3(-35.0, 0.0, side * 18.0))
		add_sphere(root, Vector3(side * 0.92, 1.32, 0.42), 0.14, neon_pink)

	# Glowing Japanese vending machine torso
	add_box(root, Vector3(0.0, 1.66, 0.0), Vector3(1.38, 2.05, 0.96), body_mat)
	# Illuminated front drink window + colorful drink cans
	add_box(root, Vector3(0.0, 1.95, 0.50), Vector3(1.10, 0.96, 0.08), neon_cyan)
	for row_y: float in [1.72, 2.12]:
		for cx_off: float in [-0.34, 0.0, 0.34]:
			var can_mat := neon_pink if (absf(cx_off) > 0.1) else neon_amber
			add_cylinder(root, Vector3(cx_off, row_y, 0.55), 0.07, 0.07, 0.20, can_mat)
	# Dispenser chute & glowing rooftop kanji sign
	add_box(root, Vector3(0.0, 1.02, 0.50), Vector3(0.92, 0.34, 0.10), steel)
	add_box(root, Vector3(0.0, 2.80, 0.0), Vector3(1.26, 0.26, 0.72), neon_pink)
	# Angry glowing scanner eyes on top visor
	add_box(root, Vector3(-0.28, 2.54, 0.51), Vector3(0.28, 0.12, 0.08), neon_amber)
	add_box(root, Vector3(0.28, 2.54, 0.51), Vector3(0.28, 0.12, 0.08), neon_amber)
	return root


func _create_neon_turnstile_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "NeonTurnstile_%d" % idx
	var steel := make_mat(Color(0.16, 0.19, 0.26), 0.32, 0.82)
	var chrome := make_mat(Color(0.82, 0.88, 0.95), 0.18, 0.90)
	var neon_pink := make_mat(Color(1.0, 0.18, 0.68), 0.16, 0.20, Color(1.0, 0.14, 0.64), 2.0)
	var neon_cyan := make_mat(Color(0.12, 0.95, 1.0), 0.16, 0.20, Color(0.08, 0.90, 1.0), 2.0)
	var caution := make_mat(Color(1.0, 0.82, 0.10), 0.28, 0.15, Color(1.0, 0.76, 0.06), 1.1)

	# Sleek Tokyo subway IC-card turnstile housing + glowing sliding barrier wings
	add_box(root, Vector3(0.0, 0.58, 0.0), Vector3(0.55, 1.16, 1.65), steel)
	add_box(root, Vector3(0.0, 1.18, 0.0), Vector3(0.60, 0.10, 1.72), chrome)
	# IC-card glowing cyan tap pad on top
	add_box(root, Vector3(0.0, 1.25, 0.52), Vector3(0.32, 0.05, 0.36), neon_cyan)
	# Wide neon barrier wings projecting left & right
	add_box(root, Vector3(-1.05, 0.72, 0.0), Vector3(1.55, 0.72, 0.14), neon_pink)
	add_box(root, Vector3(1.05, 0.72, 0.0), Vector3(1.55, 0.72, 0.14), neon_pink)
	add_box(root, Vector3(0.0, 0.14, 0.0), Vector3(3.4, 0.18, 0.34), caution)
	return root


func _create_reverse_conveyor_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ReverseEscalatorBelt_%d" % idx
	var dark_belt := make_mat(Color(0.10, 0.12, 0.18), 0.45, 0.72)
	var neon_cyan := make_mat(Color(0.10, 0.94, 1.0), 0.14, 0.20, Color(0.08, 0.92, 1.0), 2.0)
	var neon_amber := make_mat(Color(1.0, 0.66, 0.10), 0.18, 0.20, Color(1.0, 0.58, 0.06), 1.8)

	# Low-profile glowing cyber escalator turbine pad with directional downhill chevrons
	add_cylinder(root, Vector3(0.0, 0.06, 0.0), 2.75, 2.85, 0.12, dark_belt)
	add_cylinder(root, Vector3(0.0, 0.11, 0.0), 2.90, 2.90, 0.06, neon_amber)
	for cz: float in [-1.35, 0.0, 1.35]:
		add_box(root, Vector3(-0.48, 0.14, cz - 0.22), Vector3(1.15, 0.06, 0.22), neon_cyan, Vector3(0.0, 32.0, 0.0))
		add_box(root, Vector3(0.48, 0.14, cz - 0.22), Vector3(1.15, 0.06, 0.22), neon_cyan, Vector3(0.0, -32.0, 0.0))
	return root
