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
		"roughness": 0.42,
		"metallic": 0.56,
		"guard_curb_height": 0.44,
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
		"sky_top": Color(0.03, 0.03, 0.12),
		"sky_horizon": Color(0.24, 0.10, 0.36),
		"ground_bottom": Color(0.02, 0.02, 0.06),
		"ground_horizon": Color(0.14, 0.08, 0.26),
		"ground_mist_color": Color(0.28, 0.14, 0.42),
		"sky_energy": 0.95,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.24,
		"cloud_drift_speed": 0.0042,
		"cloud_lit_color": Color(0.72, 0.34, 0.88),
		"cloud_shadow_color": Color(0.08, 0.10, 0.24),
		"cloud_silver_lining": 0.45,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 36.0,
		"sun_disc_color": Color(0.78, 0.88, 1.0),
		"sun_disc_intensity": 0.45,
		"mie_intensity": 0.08,
		"horizon_haze_color": Color(0.32, 0.14, 0.44),
		"horizon_haze_strength": 0.24,
		"ambient_sky_contrib": 0.78,
		"ambient_color": Color(0.42, 0.48, 0.82),
		"ambient_energy": 0.78,
		"fog_enabled": true,
		"fog_color": Color(0.14, 0.10, 0.28),
		"fog_density": 0.0020,
		"fog_depth_begin": 70.0,
		"fog_depth_end": 620.0,
		"fog_aerial": 0.42,
		"sun_color": Color(0.74, 0.86, 1.0),
		"sun_energy": 1.12,
		"sun_rot_deg": Vector3(-42.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.85,
		"glow_bloom": 0.24,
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
			add_box(group, Vector3(sx, 3.6, 0.0), Vector3(1.1, 10.2, 1.1), dark_steel)
			add_box(group, Vector3(sx, 1.2, 0.0), Vector3(1.35, 1.6, 1.35), caution_yellow)
			add_box(group, Vector3(sx, 4.8, 0.62), Vector3(0.28, 6.2, 0.14), caution_yellow)
			add_box(group, Vector3(sx, 4.8, -0.62), Vector3(0.28, 6.2, 0.14), neon_cyan)

		# Overhead maintenance arch (bottom clearance at y = 7.8m)
		add_box(group, Vector3(0.0, 8.6, 0.0), Vector3(pillar_x * 2.0 + 2.2, 1.6, 1.5), dark_steel)
		add_box(group, Vector3(0.0, 8.6, 0.80), Vector3(pillar_x * 2.0 - 0.6, 1.1, 0.12), caution_yellow)
		add_box(group, Vector3(0.0, 8.6, -0.80), Vector3(pillar_x * 2.0 - 0.6, 1.1, 0.12), caution_yellow)
		# Hazard beacon domes atop gantry
		for bx in [-5.8, -2.0, 2.0, 5.8]:
			add_cylinder(group, Vector3(bx, 9.75, 0.0), 0.34, 0.42, 0.70, neon_amber)

		# Subway station ticket kiosk tucked off to left side
		add_box(group, Vector3(-pillar_x - 3.0, 1.8, -1.8), Vector3(3.4, 4.8, 4.8), dark_steel)
		add_box(group, Vector3(-pillar_x - 1.25, 2.5, -1.8), Vector3(0.14, 1.8, 3.4), holo_cyan)
		add_box(group, Vector3(-pillar_x - 3.0, 4.35, -1.8), Vector3(3.8, 0.36, 5.2), neon_cyan)

	elif milestone_idx == 2:
		# Milestone 2: Glowing Tokyo Vending Machine Deck + Overhead Boss Coffee Hologram Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			add_cylinder(group, Vector3(sx, 4.0, 0.0), 0.46, 0.56, 10.6, chrome_mat)
			add_box(group, Vector3(sx, 4.4, 0.52), Vector3(0.18, 7.0, 0.14), neon_cyan)
			# Side vending machine cluster on steel balcony deck
			var vx := side * (pillar_x + 2.8)
			add_box(group, Vector3(vx, -0.6, 0.0), Vector3(4.2, 2.4, 9.0), dark_steel)
			var vm_colors := [neon_cyan, neon_pink, neon_amber]
			for k in range(3):
				var vz := -2.8 + float(k) * 2.8
				var front_col: Material = vm_colors[k % vm_colors.size()]
				add_box(group, Vector3(vx, 2.0, vz), Vector3(1.5, 3.0, 2.0), dark_steel)
				add_box(group, Vector3(vx - side * 0.78, 2.35, vz), Vector3(0.12, 1.65, 1.6), front_col)
				add_box(group, Vector3(vx - side * 0.78, 1.05, vz), Vector3(0.14, 0.45, 1.4), chrome_mat)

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
			add_cylinder(group, Vector3(sx, 4.3, 0.0), 0.52, 0.62, 11.2, lantern_red)
			add_box(group, Vector3(sx, 4.6, 0.58), Vector3(0.20, 7.6, 0.14), neon_amber)
		add_box(group, Vector3(0.0, 8.5, 0.0), Vector3(pillar_x * 2.0 + 2.6, 0.85, 1.1), lantern_red)
		add_box(group, Vector3(0.0, 9.8, 0.0), Vector3(pillar_x * 2.0 + 4.4, 0.95, 1.45), dark_steel)
		add_box(group, Vector3(0.0, 9.8, 0.78), Vector3(pillar_x * 2.0 + 4.0, 0.32, 0.14), neon_pink)
		add_box(group, Vector3(0.0, 9.8, -0.78), Vector3(pillar_x * 2.0 + 4.0, 0.32, 0.14), neon_cyan)

		# Glowing Neon Ramen Kiosk on left platform (x = -11.4m)
		var kx := -pillar_x - 3.0
		add_box(group, Vector3(kx, -0.8, 0.0), Vector3(5.6, 2.8, 9.6), dark_steel)
		add_box(group, Vector3(kx, 2.2, 0.0), Vector3(4.6, 3.6, 7.6), wood_dark)
		add_box(group, Vector3(kx + 2.35, 1.5, 0.0), Vector3(0.6, 1.3, 6.8), chrome_mat)
		add_box(group, Vector3(kx + 0.2, 4.4, 0.0), Vector3(5.6, 0.55, 8.8), dark_steel, Vector3(0.0, 0.0, -8.0))
		add_box(group, Vector3(kx + 2.7, 4.1, 0.0), Vector3(0.18, 0.30, 8.6), neon_amber)
		# Glowing red paper chochin lanterns under eaves
		for lz in [-3.0, -1.0, 1.0, 3.0]:
			add_sphere(group, Vector3(kx + 2.55, 3.35, lz), 0.38, lantern_red, Vector3(0.9, 1.35, 0.9))
		# Giant glowing rooftop ramen bowl sign with chopsticks
		add_cylinder(group, Vector3(kx, 5.8, 0.0), 1.65, 0.95, 1.5, lantern_red)
		add_cylinder(group, Vector3(kx, 6.6, 0.0), 1.55, 1.55, 0.24, broth_gold)
		add_box(group, Vector3(kx + 0.3, 7.6, -0.4), Vector3(0.14, 2.6, 0.14), chrome_mat, Vector3(14.0, 0.0, -24.0))
		add_box(group, Vector3(kx + 0.5, 7.6, 0.2), Vector3(0.14, 2.6, 0.14), chrome_mat, Vector3(-12.0, 0.0, -28.0))

		# Giant hologram billboard on right side (x = +11.4m)
		var bx := pillar_x + 3.0
		add_cylinder(group, Vector3(bx, 3.5, 0.0), 0.42, 0.52, 9.0, dark_steel)
		add_box(group, Vector3(bx, 7.6, 0.0), Vector3(0.45, 5.2, 7.8), dark_steel)
		add_box(group, Vector3(bx - 0.30, 7.6, 0.0), Vector3(0.16, 4.6, 7.2), holo_pink)
		add_box(group, Vector3(bx - 0.34, 10.1, 0.0), Vector3(0.22, 0.26, 7.8), neon_cyan)

	elif milestone_idx == 4:
		# Milestone 4: Arcade Overpass — Twin Giant Hologram Billboards + Double-Deck Neon Arch
		for side: float in [-1.0, 1.0]:
			var sx := side * pillar_x
			add_box(group, Vector3(sx, 4.6, 0.0), Vector3(1.2, 12.0, 1.6), dark_steel)
			add_box(group, Vector3(sx, 5.2, 0.86), Vector3(0.24, 8.6, 0.14), neon_pink if side < 0.0 else neon_cyan)
			add_box(group, Vector3(sx, 5.2, -0.86), Vector3(0.24, 8.6, 0.14), neon_cyan if side < 0.0 else neon_pink)

			# Giant angled hologram billboard tower outside each pillar
			var bx := side * (pillar_x + 3.4)
			add_box(group, Vector3(bx, 4.2, -0.8), Vector3(1.1, 11.4, 1.1), dark_steel)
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
			add_box(group, Vector3(sx, 5.6, 0.0), Vector3(1.6, 14.5, 2.2), dark_steel)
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

		# 1. Sleek glass-and-chrome neon handrail balustrades outside both edges
		for side: float in [-1.0, 1.0]:
			var rx := cx + side * safe_edge_x
			var rail_neon: StandardMaterial3D = neon_cyan if side < 0.0 else neon_pink
			add_box(parent, Vector3(rx, cy - 0.55, z), Vector3(0.45, 2.4, 15.5), steel_frame, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx, cy + 1.05, z), Vector3(0.16, 1.15, 15.2), rail_glass, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx, cy + 1.72, z), Vector3(0.32, 0.18, 15.6), chrome_mat, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(rx - side * 0.22, cy + 0.58, z), Vector3(0.10, 0.14, 15.4), rail_neon, Vector3(slope_deg, 0.0, 0.0))

		# 2. Towering dark-glass cyberpunk skyscrapers on both sides with glowing window grids
		for side_i in range(2):
			var side := -1.0 if side_i == 0 else 1.0
			var h_seed := float((cluster_idx * 7 + side_i * 5) % 11)
			var b_w := 12.0 + float((cluster_idx + side_i * 3) % 4) * 3.2
			var b_d := 13.0 + float((cluster_idx * 2 + side_i) % 3) * 3.0
			var b_h := 56.0 + h_seed * 6.5
			var dist_x := path_half_width + 15.0 + b_w * 0.5 + float((cluster_idx + side_i) % 3) * 4.5
			var bx := cx + side * dist_x
			var by := cy - 26.0 + b_h * 0.5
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

		# 3. Bright pink/cyan/amber glowing neon signboards projecting toward the corridor
		var sign_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
		var sign_x := cx + sign_side * (path_half_width + 9.2)
		var sign_y := cy + 6.2 + float(cluster_idx % 3) * 2.2
		var sign_neon: StandardMaterial3D = neon_cycle[(cluster_idx + 1) % neon_cycle.size()]
		var sign_sub: StandardMaterial3D = neon_cycle[(cluster_idx + 2) % neon_cycle.size()]
		add_box(parent, Vector3(sign_x + sign_side * 2.4, sign_y, z), Vector3(4.8, 0.28, 0.28), steel_frame)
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

		# 4. Colorful drink vending machines tucked safely on side service platforms
		if cluster_idx % 2 == 1:
			var vm_side := -sign_side
			var vx := cx + vm_side * (path_half_width + 4.1)
			var vm_body: StandardMaterial3D = vm_bodies[cluster_idx % vm_bodies.size()]
			var vm_glow: StandardMaterial3D = neon_cycle[cluster_idx % neon_cycle.size()]
			add_box(parent, Vector3(vx, cy - 1.35, z), Vector3(2.8, 2.6, 3.2), steel_frame)
			add_box(parent, Vector3(vx, cy + 1.35, z), Vector3(1.35, 2.8, 1.9), vm_body)
			add_box(parent, Vector3(vx - vm_side * 0.70, cy + 1.65, z), Vector3(0.12, 1.45, 1.55), vm_glow)
			add_box(parent, Vector3(vx - vm_side * 0.70, cy + 0.55, z), Vector3(0.14, 0.38, 1.35), chrome_mat)

		# 5. Orange traffic cones with reflective collars along outer maintenance ledge
		if cluster_idx % 2 == 0:
			var cone_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			for c_off: float in [-2.6, 2.6]:
				var kz := z + c_off
				var ksp := sample_spine(kz)
				var kx := float(ksp["x"]) + cone_side * (path_half_width + 2.55)
				var ky := float(ksp["y"])
				add_box(parent, Vector3(kx, ky - 0.12, kz), Vector3(0.76, 0.24, 0.76), cone_orange)
				add_cylinder(parent, Vector3(kx, ky + 0.48, kz), 0.07, 0.28, 1.05, cone_orange)
				add_cylinder(parent, Vector3(kx, ky + 0.62, kz), 0.15, 0.21, 0.22, cone_white)

		# 6. Glowing overhead neon light arches (clearance >= 7.9m!) every 2nd cluster
		if cluster_idx % 2 == 0 and cluster_idx > 0:
			var arch_x := path_half_width + 2.8 # 8.8m from center
			var arch_neon: StandardMaterial3D = neon_cycle[(cluster_idx >> 1) % neon_cycle.size()]
			var arch_top_y := cy + 8.6
			for side: float in [-1.0, 1.0]:
				add_box(parent, Vector3(cx + side * arch_x, cy + 3.8, z), Vector3(0.55, 9.8, 0.55), steel_frame)
				add_box(parent, Vector3(cx + side * (arch_x - 0.32), cy + 4.4, z), Vector3(0.14, 7.6, 0.22), arch_neon)
			add_box(parent, Vector3(cx, arch_top_y, z), Vector3(arch_x * 2.0 + 0.9, 0.62, 0.75), steel_frame)
			add_box(parent, Vector3(cx, arch_top_y - 0.36, z), Vector3(arch_x * 2.0 - 0.6, 0.18, 0.32), arch_neon)

		# 7. Grand distant skyline megatowers for epic Shibuya night depth
		if cluster_idx % 5 == 2:
			for d_side: float in [-1.0, 1.0]:
				var dx := cx + d_side * (64.0 + float((cluster_idx * 3) % 18))
				var dh := 115.0 + float((cluster_idx * 9) % 45)
				var dy := cy - 35.0 + dh * 0.5
				var d_neon: StandardMaterial3D = neon_cycle[(cluster_idx + (0 if d_side < 0.0 else 2)) % neon_cycle.size()]
				add_box(parent, Vector3(dx, dy, z - 8.0), Vector3(22.0, dh, 22.0), tower_dark)
				add_box(parent, Vector3(dx, dy + dh * 0.5 + 0.9, z - 8.0), Vector3(20.5, 1.4, 20.5), d_neon)
				add_cylinder(parent, Vector3(dx, dy + dh * 0.5 + 11.0, z - 8.0), 0.25, 0.65, 20.0, chrome_mat)
				add_sphere(parent, Vector3(dx, dy + dh * 0.5 + 21.5, z - 8.0), 1.1, neon_pink)

		z -= 18.0
		cluster_idx += 1

	# 8. Shibuya Sky Rooftop Helipad Framing around the Summit Pad (outside pad edges!)
	var s_pos := _summit_pos
	var pad_center := s_pos + Vector3(0.0, 0.0, -9.0)
	var heli_ring_x := path_half_width + 4.4 # 10.4m from center, outside summit pad width
	for side: float in [-1.0, 1.0]:
		# Glowing corner aviation beacon towers flanking Shibuya Sky rooftop
		for bz_off: float in [-7.5, 7.5]:
			var bx := pad_center.x + side * heli_ring_x
			var bz := pad_center.z + bz_off
			add_cylinder(parent, Vector3(bx, pad_center.y + 3.2, bz), 0.32, 0.46, 6.8, steel_frame)
			add_sphere(parent, Vector3(bx, pad_center.y + 6.9, bz), 0.45, neon_cyan if bz_off < 0.0 else neon_pink)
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
