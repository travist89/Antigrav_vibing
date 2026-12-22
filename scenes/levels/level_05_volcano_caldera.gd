extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 5: 5. Mount Doom Caldera
## Obsidian Volcano — 570m above glowing magma rivers & fiery ash vents!
## Mascot: Ignis the Magma Gecko


static func get_level_info() -> Dictionary:
	return {
		"id": "volcano_caldera",
		"name": "5. Mount Doom Caldera",
		"subtitle": "Obsidian Volcano — 570m above glowing magma rivers & fiery ash vents!",
		"mascot_name": "Ignis the Magma Gecko",
		"length_m": 570,
		"height_m": 195,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 570.0,
		"height": 195.0,
		"half_width": 6.0,
		"friction": 0.87,
		"roughness": 0.84,
		"metallic": 0.08,
		"terrain_pattern": 4,
		"terrain_detail_scale": 0.50,
		"terrain_bump": 1.25,
		"terrain_accent": Color(0.28, 0.14, 0.12),
		"crack_emission_color": Color(1.0, 0.34, 0.04),
		"crack_emission_strength": 2.4,
		"guard_curb_height": 0.42,
		"off_path_margin": 0.80,
		"fall_depth_margin": 2.8,
		"pad_edge_margin": 0.48,
		"off_path_death_reason": "FELL INTO THE CALDERA LAVA! BACK TO THE BASE!",
		"path_color": Color(0.18, 0.16, 0.17),
		"path_stripe_color": Color(1.0, 0.48, 0.10),
		"shoulder_color": Color(0.08, 0.07, 0.10),
		"slope_color": Color(0.21, 0.16, 0.15),
		"cliff_color": Color(0.42, 0.14, 0.07),
		"pad_color": Color(0.19, 0.16, 0.17),
		"summit_accent": Color(1.0, 0.44, 0.10),
		"mascot_accent": Color(1.0, 0.54, 0.12),
		"opening_sign": "WELCOME TO MOUNT DOOM!\nDON'T DROP THAT LEG IN THE LAVA!",
		"mascot_name": "Ignis the Magma Gecko",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — ASH FOOTHILLS",
				"sign_text": "FEEL THE HEAT?\nTHAT'S YOUR LEG BUILDING MOMENTUM!",
				"mascot_quote": "SIZZLE YEAH! NOTHING LIKE A LITTLE LAVA TO WARM UP THOSE JOINTS!",
				"cheer_quotes": [
					"SIZZLE YEAH! NOTHING LIKE A LITTLE LAVA TO WARM UP THOSE JOINTS!",
					"KEEP MOVING UP 5. MOUNT DOOM CALDERA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THAT THIRD LEG IS SMOKIN' — LITERALLY, CHECK YOUR SHOELACE!",
				],
			},
			{
				"t": 0.32,
				"title": "32% — BASALT FORGE",
				"sign_text": "FORGED IN FIRE,\nTEMPERED BY GRAVITY!",
				"mascot_quote": "TOASTY WORK, CHAMP! YOU'RE HOTTER THAN A FRESH MAGMA FLOW!",
				"cheer_quotes": [
					"TOASTY WORK, CHAMP! YOU'RE HOTTER THAN A FRESH MAGMA FLOW!",
					"KEEP MOVING UP 5. MOUNT DOOM CALDERA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HAMMER THAT HILL LIKE A MASTER VOLCANO SMITH!",
				],
			},
			{
				"t": 0.5,
				"title": "50% — MAGMA CROSSING",
				"sign_text": "HALFWAY UP THE CALDERA!\nDON'T LOOK DOWN AT THE LAVA!",
				"mascot_quote": "HALFWAY TO THE CRATER RIM! EVEN THE VOLCANO RESPECTS THAT HUSTLE!",
				"cheer_quotes": [
					"HALFWAY TO THE CRATER RIM! EVEN THE VOLCANO RESPECTS THAT HUSTLE!",
					"KEEP MOVING UP 5. MOUNT DOOM CALDERA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HALFWAY DONE AND STILL CRISPY ON THE OUTSIDE!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — OBSIDIAN SPIRES",
				"sign_text": "PRESSURE MAKES DIAMONDS.\nTHIS HILL MAKES LEGENDS!",
				"mascot_quote": "KEEP THAT FIRE BURNING! NOT EVEN A PYROCLASTIC FLOW CAN STOP YOU!",
				"cheer_quotes": [
					"KEEP THAT FIRE BURNING! NOT EVEN A PYROCLASTIC FLOW CAN STOP YOU!",
					"KEEP MOVING UP 5. MOUNT DOOM CALDERA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"SHARPER THAN OBSIDIAN, STUBBORNER THAN BASALT!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — CRATER RIM APPROACH",
				"sign_text": "ONE HUNDRED DEGREES OF GRIT!\nTHE RIM IS RIGHT ABOVE!",
				"mascot_quote": "ALMOST AT THE CALDERA CROWN! BRING THE THUNDER, FIRE-WALKER!",
				"cheer_quotes": [
					"ALMOST AT THE CALDERA CROWN! BRING THE THUNDER, FIRE-WALKER!",
					"KEEP MOVING UP 5. MOUNT DOOM CALDERA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ONE FINAL HEAVE AND THIS VOLCANO IS ALL YOURS!",
				],
			},
		],
		"summit_title": "CALDERA CROWN SUMMIT",
		"summit_sign_text": "MASTER OF THE VOLCANO!\n195m OVER THE MAGMA!",
		"summit_mascot_quote": "BOOYAH! YOU CONQUERED MOUNT DOOM WITHOUT SINGEING A SINGLE TOE!",
		"boulder_ts": [0.16, 0.46, 0.68, 0.93],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.370, "t_end": 0.399},
			{"t_start": 0.540, "t_end": 0.5637},
			{"t_start": 0.715, "t_end": 0.744},
			{"t_start": 0.785, "t_end": 0.814},
		],
		"cliff_steps": [
			{"t": 0.22, "height": 6.6},
			{"t": 0.625, "height": 6.8},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_05_volcano_caldera",
		"sky_top": Color(0.05, 0.03, 0.03),
		"sky_horizon": Color(0.46, 0.14, 0.06),
		"ground_bottom": Color(0.09, 0.04, 0.03),
		"ground_horizon": Color(0.34, 0.11, 0.05),
		"sky_energy": 0.34,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.34,
		"cloud_drift_speed": 0.0048,
		"cloud_lit_color": Color(0.88, 0.36, 0.12),
		"cloud_shadow_color": Color(0.08, 0.06, 0.06),
		"cloud_silver_lining": 0.85,
		"sun_azimuth_deg": -22.0,
		"sun_elevation_deg": 10.5,
		"sun_disc_color": Color(0.96, 0.38, 0.10),
		"sun_disc_intensity": 1.35,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.44, 0.15, 0.06),
		"horizon_haze_strength": 0.26,
		"ground_mist_color": Color(0.38, 0.13, 0.06),
		"heat_shimmer_strength": 0.0016,
		"heat_shimmer_speed": 3.0,
		"sun_angle_max": 26.0,
		"ambient_sky_contrib": 0.42,
		"ambient_color": Color(0.20, 0.12, 0.09),
		"ambient_energy": 0.34,
		"tonemap_exposure": 0.88,
		"tonemap_white": 5.6,
		"ssao_enabled": true,
		"ssao_intensity": 2.3,
		"ssao_radius": 1.45,
		"fog_enabled": true,
		"fog_color": Color(0.18, 0.10, 0.07),
		"fog_light_energy": 0.52,
		"fog_density": 0.0028,
		"fog_depth_begin": 90.0,
		"fog_depth_end": 530.0,
		"fog_aerial": 0.44,
		"sun_color": Color(0.96, 0.46, 0.18),
		"sun_energy": 0.65,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.028,
		"sun_rot_deg": Vector3(-22.0, 34.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.82,
		"glow_strength": 1.00,
		"glow_bloom": 0.34,
		"glow_hdr_threshold": 0.90,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.20,
		"adjustment_saturation": 1.22,
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1a. Rising blazing magma embers & forge sparks with turbulent thermal updrafts
	ambiance.add_follow_particles({
		"name": "VolcanoMagmaEmbers",
		"amount": 240,
		"lifetime": 4.2,
		"shape": "sphere",
		"radius": 0.085,
		"additive": true,
		"emissive_boost": 1.8,
		"color_start": Color(1.0, 0.88, 0.30, 0.0),
		"color_mid": Color(1.0, 0.46, 0.08, 0.95),
		"color_end": Color(0.74, 0.08, 0.02, 0.0),
		"box_extents": Vector3(26.0, 12.0, 32.0),
		"offset": Vector3(0.0, 2.5, -10.0),
		"direction": Vector3(0.0, 1.0, 0.12),
		"spread": 34.0,
		"velocity_min": 2.2,
		"velocity_max": 5.4,
		"gravity": Vector3(0.0, 1.15, 0.0),
		"turbulence": 1.65,
		"turbulence_scale": 2.8,
		"scale_min": 0.55,
		"scale_max": 1.45,
	})

	# 1b. Drifting dark volcanic ash flakes contrasting against the molten glow
	ambiance.add_follow_particles({
		"name": "VolcanoAshFlakes",
		"amount": 200,
		"lifetime": 5.8,
		"shape": "ash",
		"mesh_size": Vector3(0.18, 0.04, 0.14),
		"additive": false,
		"emissive_boost": 1.0,
		"color_start": Color(0.14, 0.11, 0.10, 0.0),
		"color_mid": Color(0.18, 0.15, 0.14, 0.72),
		"color_end": Color(0.08, 0.06, 0.06, 0.0),
		"box_extents": Vector3(28.0, 15.0, 34.0),
		"offset": Vector3(0.0, 8.5, -8.0),
		"direction": Vector3(0.35, -0.75, 0.25),
		"spread": 42.0,
		"velocity_min": 0.9,
		"velocity_max": 2.4,
		"gravity": Vector3(0.15, -0.35, 0.08),
		"turbulence": 1.25,
		"turbulence_scale": 3.8,
		"scale_min": 0.65,
		"scale_max": 1.65,
	})

	# 2. Pulsing molten lava-pool & forge-brazier OmniLight3Ds along BOTH sides of the climb (12 lights)
	var flank_ts: Array[float] = [0.06, 0.13, 0.22, 0.29, 0.39, 0.46, 0.57, 0.64, 0.74, 0.81, 0.90, 0.96]
	for i in range(flank_ts.size()):
		var z := Z_START - flank_ts[i] * total_length
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var hw := float(sp["half_width"])
		var side := -1.0 if (i % 2 == 0) else 1.0
		var lx := cx + side * (hw + 6.8 + float(i % 3) * 1.4)
		var ly := maxf(sample_surface_y(lx, z) + 2.8, cy + 2.2)
		var is_sulfur := (i % 3 == 1)
		var col := Color(1.0, 0.64, 0.12) if is_sulfur else Color(1.0, 0.32, 0.05)
		var energy := 10.5 + float(i % 4) * 1.1
		var light_range := 25.0 + float(i % 3) * 3.0
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			energy,
			light_range,
			0.26,
			3.0 + float(i % 4) * 0.42,
			float(i) * 1.37,
			0.38 if is_sulfur else 0.44,
			4.0
		)

	# 3. Milestone forge-brazier & obsidian gate accent lights (5 lights)
	var milestone_ts: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	for m_i in range(milestone_ts.size()):
		var mz := Z_START - milestone_ts[m_i] * total_length
		var msp := sample_spine(mz)
		var mcx := float(msp["x"])
		var mcy := float(msp["y"])
		var col := Color(1.0, 0.58, 0.12) if (m_i % 2 == 0) else Color(1.0, 0.34, 0.06)
		ambiance.add_accent_light(
			Vector3(mcx, mcy + 7.2, mz),
			col,
			12.8 + float(m_i % 2) * 1.2,
			30.0,
			0.24,
			3.4 + float(m_i) * 0.25,
			float(m_i) * 2.1,
			0.42,
			4.2
		)

	# 4. Summit Caldera Crown fiery beacons (2 lights -> 19 total)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 12.5, -13.5),
		Color(1.0, 0.66, 0.14),
		15.0,
		34.0,
		0.22,
		2.8,
		0.6,
		0.65,
		4.6
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 4.6, -4.5),
		Color(1.0, 0.36, 0.06),
		12.0,
		28.0,
		0.28,
		3.8,
		2.4,
		0.0,
		0.0
	)

	# 5. Dramatic molten rim light so the player pops against the dark charcoal-obsidian basalt
	ambiance.add_player_rim_light(Color(1.0, 0.46, 0.14), 2.6, 16.0, Vector3(2.2, 3.8, 2.8))


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 2.1) * 21.0 + sin(t * TAU * 0.75) * 11.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.15), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	var glow_boost := 1.4 + float(clampi(milestone_idx, 0, 6)) * 0.14

	var scale_mat := make_mat(Color(0.12, 0.11, 0.13), 0.62, 0.12)
	var lava_mat := make_mat(Color(1.0, 0.44, 0.08), 0.35, 0.05, Color(1.0, 0.38, 0.05), glow_boost)
	var flame_tip_mat := make_mat(Color(1.0, 0.78, 0.18), 0.28, 0.0, Color(1.0, 0.68, 0.12), glow_boost * 1.15)
	var eye_mat := make_mat(Color(1.0, 0.94, 0.20), 0.2, 0.0, Color(1.0, 0.85, 0.12), 0.9)
	var pupil_mat := make_mat(Color(0.06, 0.04, 0.05), 0.15, 0.0)
	var brass_mat := make_mat(Color(0.78, 0.56, 0.20), 0.30, 0.78)
	var cape_mat := make_mat(Color(0.76, 0.14, 0.10), 0.70, 0.05, Color(0.55, 0.08, 0.04), 0.25)

	# Chunky feet resting on y = 0 and stubby legs
	add_sphere(root, Vector3(-0.33, 0.10, 0.10), 0.18, scale_mat, Vector3(1.15, 0.56, 1.35))
	add_sphere(root, Vector3(0.33, 0.10, 0.10), 0.18, scale_mat, Vector3(1.15, 0.56, 1.35))
	add_capsule(root, Vector3(-0.31, 0.38, 0.02), 0.15, 0.50, scale_mat, Vector3(0.0, 0.0, 8.0))
	add_capsule(root, Vector3(0.31, 0.38, 0.02), 0.15, 0.50, scale_mat, Vector3(0.0, 0.0, -8.0))

	# Chunky charcoal-black gecko body + bright glowing lava-orange belly + forged shoulder plates
	add_sphere(root, Vector3(0.0, 0.92, 0.0), 0.54, scale_mat, Vector3(0.96, 1.10, 0.88))
	add_sphere(root, Vector3(0.0, 0.88, 0.24), 0.39, lava_mat, Vector3(0.86, 1.02, 0.62))
	add_sculpted_rock(root, Vector3(-0.46, 1.24, 0.04), 0.18, scale_mat, 51, Vector3(1.1, 0.75, 1.0), Vector3(0.0, 0.0, 18.0), "rock")
	add_sculpted_rock(root, Vector3(0.46, 1.24, 0.04), 0.18, scale_mat, 52, Vector3(1.1, 0.75, 1.0), Vector3(0.0, 0.0, -18.0), "rock")
	add_torus(root, Vector3(0.0, 0.64, 0.02), 0.48, 0.055, brass_mat, Vector3.ZERO, "metal")

	# Cheerful stubby arms
	add_capsule(root, Vector3(-0.56, 1.02, 0.16), 0.12, 0.48, scale_mat, Vector3(-18.0, 0.0, 42.0))
	add_capsule(root, Vector3(0.56, 1.12, 0.18), 0.12, 0.50, scale_mat, Vector3(-28.0, 0.0, -54.0))

	# Curling volcanic lizard tail behind (-Z) with curved fiery horn tip
	add_horn(root, Vector3(0.0, 0.42, -0.34), 0.18, 0.96, scale_mat, 0.48, Vector3(-42.0, 0.0, -14.0), "organic")
	add_horn(root, Vector3(0.18, 0.92, -0.84), 0.14, 0.44, flame_tip_mat, 0.35, Vector3(-12.0, 0.0, -16.0), "organic")

	# Beveled fireproof hero cape + curved dorsal flame ridge horns
	add_beveled_box(root, Vector3(0.0, 0.96, -0.46), Vector3(0.84, 0.84, 0.09), cape_mat, Vector3(16.0, 0.0, 0.0), 0.03, "fabric")
	add_horn(root, Vector3(0.0, 1.12, -0.38), 0.12, 0.38, lava_mat, 0.34, Vector3(-42.0, 0.0, 0.0), "organic")
	add_horn(root, Vector3(0.0, 1.44, -0.28), 0.12, 0.40, flame_tip_mat, 0.32, Vector3(-28.0, 0.0, 0.0), "organic")

	# Big expressive gecko head, wide goofy snout facing +Z & curved flame head-crest
	add_sphere(root, Vector3(0.0, 1.72, 0.08), 0.45, scale_mat, Vector3(1.12, 0.92, 1.06))
	add_sphere(root, Vector3(0.0, 1.63, 0.44), 0.28, scale_mat, Vector3(1.18, 0.66, 0.96))
	add_horn(root, Vector3(0.0, 2.02, -0.02), 0.15, 0.46, flame_tip_mat, 0.38, Vector3(-12.0, 0.0, 0.0), "organic")
	add_horn(root, Vector3(-0.22, 1.98, -0.06), 0.09, 0.32, lava_mat, 0.36, Vector3(-18.0, 0.0, 24.0), "organic")
	add_horn(root, Vector3(0.22, 1.98, -0.06), 0.09, 0.32, lava_mat, 0.36, Vector3(-18.0, 0.0, -24.0), "organic")

	# Ornate brass heat-goggles (torus rims + beveled bridge) + big goofy yellow eyes
	add_beveled_box(root, Vector3(0.0, 1.85, 0.36), Vector3(0.76, 0.11, 0.16), brass_mat, Vector3.ZERO, 0.03, "metal")
	add_torus(root, Vector3(-0.23, 1.86, 0.44), 0.15, 0.042, brass_mat, Vector3(90.0, 0.0, 0.0), "metal")
	add_torus(root, Vector3(0.23, 1.86, 0.44), 0.15, 0.042, brass_mat, Vector3(90.0, 0.0, 0.0), "metal")
	add_sphere(root, Vector3(-0.23, 1.86, 0.49), 0.135, eye_mat, Vector3(1.0, 1.0, 0.72))
	add_sphere(root, Vector3(0.23, 1.86, 0.49), 0.135, eye_mat, Vector3(1.0, 1.0, 0.72))
	# Slightly asymmetric goofy pupils
	add_sphere(root, Vector3(-0.20, 1.88, 0.58), 0.055, pupil_mat)
	add_sphere(root, Vector3(0.25, 1.84, 0.58), 0.055, pupil_mat)

	# Fun per-milestone bonus prop
	if milestone_idx == 2 or milestone_idx == 4:
		# Sculpted glowing forge hammer in raised right hand
		add_fluted_column(root, Vector3(0.76, 1.38, 0.28), 0.042, 0.56, brass_mat, 8, Vector3(0.0, 0.0, -24.0), "metal")
		add_beveled_box(root, Vector3(0.86, 1.62, 0.28), Vector3(0.30, 0.19, 0.19), lava_mat, Vector3(0.0, 0.0, -24.0), 0.04, "metal")
		add_torus(root, Vector3(0.84, 1.54, 0.28), 0.08, 0.025, brass_mat, Vector3(0.0, 0.0, -24.0), "metal")
	elif milestone_idx >= 6:
		# Summit victory golden caldera crown with curved flame horns
		add_torus(root, Vector3(0.0, 2.20, 0.06), 0.27, 0.055, brass_mat, Vector3.ZERO, "metal")
		add_horn(root, Vector3(-0.20, 2.24, 0.16), 0.07, 0.30, flame_tip_mat, 0.32, Vector3(10.0, 0.0, 18.0), "metal")
		add_horn(root, Vector3(0.20, 2.24, 0.16), 0.07, 0.30, flame_tip_mat, 0.32, Vector3(10.0, 0.0, -18.0), "metal")
		add_horn(root, Vector3(0.0, 2.26, 0.22), 0.08, 0.36, flame_tip_mat, 0.26, Vector3(12.0, 0.0, 0.0), "metal")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var lm := Node3D.new()
	lm.name = "VolcanoLandmark_%d" % milestone_idx
	lm.position = pos
	parent.add_child(lm)

	var obsidian_mat := make_mat(Color(0.09, 0.08, 0.11), 0.36, 0.28)
	var basalt_mat := make_mat(Color(0.19, 0.16, 0.17), 0.85, 0.06)
	var iron_mat := make_mat(Color(0.24, 0.21, 0.22), 0.42, 0.78)
	var magma_mat := make_mat(Color(1.0, 0.42, 0.08), 0.30, 0.05, Color(1.0, 0.36, 0.04), 2.1)
	var ember_mat := make_mat(Color(1.0, 0.72, 0.16), 0.25, 0.0, Color(1.0, 0.62, 0.10), 2.5)

	var px := path_half_width + 2.0 # 8.0m from centerline -> completely clears playable road

	if milestone_idx == 1 or milestone_idx == 4:
		# Obsidian Skull / Fang Gate (pillars at +-8.0m, overhead curved arch >= 7.7m, fangs >= 7.3m)
		for side: float in [-1.0, 1.0]:
			var sx := side * px
			var dy := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var base_bot := minf(-0.4, dy - 1.2)
			var base_top := 2.0
			var base_h := base_top - base_bot
			# Heavy beveled basalt pedestal + forged iron collar grounded into mountainside
			add_beveled_box(lm, Vector3(sx, (base_bot + base_top) * 0.5, 0.0), Vector3(2.9, base_h, 2.9), basalt_mat, Vector3.ZERO, 0.16, "rock")
			add_torus(lm, Vector3(sx, 2.05, 0.0), 1.38, 0.18, iron_mat, Vector3.ZERO, "metal")
			# Fluted basalt core column + towering curved obsidian fang horn
			add_fluted_column(lm, Vector3(sx, 5.1, 0.0), 1.05, 6.4, basalt_mat, 8, Vector3.ZERO, "rock")
			add_horn(lm, Vector3(sx + side * 0.25, 1.9, 0.0), 1.15, 7.8, obsidian_mat, 0.34, Vector3(0.0, -side * 90.0, side * 6.0), "rock")
			# Inner molten magma vein inlay & sculpted crag shoulder
			add_beveled_box(lm, Vector3(sx - side * 0.88, 4.7, 0.0), Vector3(0.24, 5.4, 0.54), magma_mat, Vector3.ZERO, 0.05, "emissive")
			add_sculpted_rock(lm, Vector3(sx + side * 1.1, 1.6, 0.4), 1.35, obsidian_mat, 10 + milestone_idx + (1 if side > 0.0 else 0), Vector3(1.0, 0.85, 1.1), Vector3.ZERO, "rock")
			# Outward curving demonic jaw-fangs
			add_horn(lm, Vector3(sx + side * 1.15, 2.6, 0.0), 0.56, 3.6, obsidian_mat, 0.42, Vector3(0.0, side * 90.0, -side * 28.0), "rock")

		# High overhead forged-iron & obsidian curved arch (springline at y = 7.7m, completely clears road)
		add_curved_arch(lm, Vector3(0.0, 7.65, 0.0), px * 2.04, 2.6, 1.25, 2.0, obsidian_mat, Vector3.ZERO, "rock")
		add_curved_arch(lm, Vector3(0.0, 7.55, 0.0), px * 1.96, 2.25, 0.38, 1.2, iron_mat, Vector3.ZERO, "metal")
		# Sculpted obsidian skull-crest crowning the arch apex
		add_sculpted_rock(lm, Vector3(0.0, 10.65, 0.0), 2.15, obsidian_mat, 54 + milestone_idx, Vector3(1.18, 0.92, 0.85), Vector3.ZERO, "rock")
		add_horn(lm, Vector3(-1.85, 10.7, -0.1), 0.48, 3.2, obsidian_mat, 0.46, Vector3(0.0, 90.0, 26.0), "rock")
		add_horn(lm, Vector3(1.85, 10.7, -0.1), 0.48, 3.2, obsidian_mat, 0.46, Vector3(0.0, -90.0, -26.0), "rock")
		# Glowing magma skull eyes & nasal vent
		add_sphere(lm, Vector3(-0.98, 10.75, 1.55), 0.46, ember_mat, Vector3(1.2, 0.82, 0.48))
		add_sphere(lm, Vector3(0.98, 10.75, 1.55), 0.46, ember_mat, Vector3(1.2, 0.82, 0.48))
		add_horn(lm, Vector3(0.0, 9.75, 1.62), 0.28, 0.82, magma_mat, 0.15, Vector3.ZERO, "emissive")
		# Hanging curved obsidian fangs along arch underside (lowest tips >= 7.3m)
		for fx: float in [-4.4, -2.2, 0.0, 2.2, 4.4]:
			var arch_y := 7.65 + sqrt(maxf(0.05, 1.0 - pow(fx / (px * 1.02), 2.0))) * 2.15
			add_horn(lm, Vector3(fx, arch_y, 0.45), 0.30, 1.15, obsidian_mat, 0.22, Vector3(180.0, 0.0, 0.0), "rock")

	elif milestone_idx == 2:
		# Glowing Forge Anvil Shrine (flanking sculpted forge anvils + curved iron gantry arch >= 8.2m)
		for side: float in [-1.0, 1.0]:
			var sx := side * (px + 0.4)
			var dy := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var altar_bot := minf(-0.4, dy - 1.2)
			var altar_top := 1.8
			var altar_h := altar_top - altar_bot
			# Beveled basalt forge altar grounded into hillside
			add_beveled_box(lm, Vector3(sx, (altar_bot + altar_top) * 0.5, 0.0), Vector3(3.5, altar_h, 3.7), basalt_mat, Vector3.ZERO, 0.18, "rock")
			add_beveled_box(lm, Vector3(sx, 1.95, 0.0), Vector3(2.9, 0.35, 3.1), magma_mat, Vector3.ZERO, 0.08, "emissive")
			# Sculpted giant blacksmith anvil with curved glowing horn
			add_beveled_box(lm, Vector3(sx, 2.75, 0.0), Vector3(1.35, 1.25, 1.65), iron_mat, Vector3.ZERO, 0.12, "metal")
			add_beveled_box(lm, Vector3(sx, 3.65, 0.0), Vector3(1.95, 0.80, 3.1), iron_mat, Vector3.ZERO, 0.12, "metal")
			add_horn(lm, Vector3(sx, 3.65, 1.45), 0.56, 1.75, ember_mat, 0.20, Vector3(90.0, 0.0, 0.0), "metal")
			# Fluted iron gantry column behind anvil grounded to surface
			var col_x := sx + side * 0.4
			var col_dy := sample_surface_y(pos.x + col_x, pos.z - 1.3) - pos.y
			var col_bot := minf(1.2, col_dy - 1.0)
			var col_top := 9.0
			add_beveled_box(lm, Vector3(col_x, col_bot + 0.65, -1.3), Vector3(1.7, 1.3, 1.7), iron_mat, Vector3.ZERO, 0.12, "metal")
			add_fluted_column(lm, Vector3(col_x, (col_bot + col_top) * 0.5, -1.3), 0.62, col_top - col_bot, iron_mat, 10, Vector3.ZERO, "metal")
			# Ornate forge brazier bowl atop column (torus rim + ribbed dome bowl + curved flame horns)
			add_ornate_dome(lm, Vector3(col_x, 9.65, -1.3), 1.15, 0.78, iron_mat, 10, "metal")
			add_torus(lm, Vector3(col_x, 9.65, -1.3), 1.12, 0.16, iron_mat, Vector3.ZERO, "metal")
			add_sphere(lm, Vector3(col_x, 10.05, -1.3), 0.72, ember_mat, Vector3(1.0, 1.28, 1.0))
			add_horn(lm, Vector3(col_x - 0.35, 10.1, -1.3), 0.22, 1.15, ember_mat, 0.35, Vector3(0.0, 90.0, 18.0), "emissive")
			add_horn(lm, Vector3(col_x + 0.35, 10.1, -1.3), 0.22, 1.15, ember_mat, 0.35, Vector3(0.0, -90.0, -18.0), "emissive")

		# High curved forged-iron gantry arch connecting columns (clearance >= 8.2m)
		add_curved_arch(lm, Vector3(0.0, 8.25, -1.3), (px + 0.8) * 2.0, 2.4, 1.05, 1.25, iron_mat, Vector3.ZERO, "metal")
		add_curved_arch(lm, Vector3(0.0, 8.15, -0.78), (px + 0.6) * 2.0, 2.2, 0.32, 0.28, magma_mat, Vector3.ZERO, "emissive")
		# Ornate hammered forge emblem at arch crown
		add_torus(lm, Vector3(0.0, 10.85, -1.3), 1.25, 0.22, iron_mat, Vector3(90.0, 0.0, 0.0), "metal")
		add_horn(lm, Vector3(-0.9, 10.95, -1.3), 0.28, 1.7, magma_mat, 0.42, Vector3(0.0, 90.0, 24.0), "emissive")
		add_horn(lm, Vector3(0.9, 10.95, -1.3), 0.28, 1.7, magma_mat, 0.42, Vector3(0.0, -90.0, -24.0), "emissive")

	elif milestone_idx == 3 or milestone_idx == 5:
		# Basalt Iron-Chain Arch (fluted basalt monoliths + true curved iron arch & torus chain links)
		for side: float in [-1.0, 1.0]:
			var sx := side * px
			var dy := sample_surface_y(pos.x + sx, pos.z) - pos.y
			var col_bot := minf(-0.4, dy - 1.2)
			var col_top := 9.4
			add_beveled_box(lm, Vector3(sx, col_bot + 0.85, 0.0), Vector3(3.0, 1.7, 3.0), basalt_mat, Vector3.ZERO, 0.16, "rock")
			add_fluted_column(lm, Vector3(sx, (col_bot + col_top) * 0.5, 0.0), 1.18, col_top - col_bot, basalt_mat, 8, Vector3.ZERO, "rock")
			# Flanking curved obsidian horn spire grounded into hillside
			var sub_x := sx + side * 1.65
			var sub_dy := sample_surface_y(pos.x + sub_x, pos.z - 0.8) - pos.y
			add_horn(lm, Vector3(sub_x, minf(-0.2, sub_dy - 0.8), -0.8), 0.92, 7.0, obsidian_mat, 0.36, Vector3(0.0, side * 90.0, -side * 12.0), "rock")
			# Glowing torus magma rune bands around monoliths
			add_torus(lm, Vector3(sx, 3.2, 0.0), 1.26, 0.16, magma_mat, Vector3.ZERO, "emissive")
			add_torus(lm, Vector3(sx, 6.2, 0.0), 1.18, 0.16, magma_mat, Vector3.ZERO, "emissive")
			# Outer dark-iron chain anchor plinth + fluted bollard + torus chain links rising to pillar crown
			var anc_x := sx + side * 2.8
			var anc_dy := sample_surface_y(pos.x + anc_x, pos.z + 2.2) - pos.y
			add_beveled_box(lm, Vector3(anc_x, anc_dy + 0.45, 2.2), Vector3(1.25, 1.1, 1.25), iron_mat, Vector3.ZERO, 0.10, "metal")
			add_fluted_column(lm, Vector3(anc_x, anc_dy + 1.65, 2.2), 0.38, 2.4, iron_mat, 8, Vector3.ZERO, "metal")
			add_torus(lm, Vector3(anc_x, anc_dy + 2.55, 2.2), 0.42, 0.11, iron_mat, Vector3(90.0, 0.0, 0.0), "metal")
			var p_from := Vector3(anc_x, anc_dy + 2.55, 2.2)
			var p_to := Vector3(sx, 7.8, 0.0)
			var c_diff := p_to - p_from
			var c_len := c_diff.length()
			if c_len > 0.5:
				var c_yaw := rad_to_deg(atan2(c_diff.x, c_diff.z))
				var c_pitch := rad_to_deg(asin(clampf(-c_diff.y / c_len, -0.95, 0.95)))
				var link_count := clampi(int(c_len / 0.85), 4, 9)
				for li in range(link_count):
					var lf := (float(li) + 0.5) / float(link_count)
					var lpos := p_from.lerp(p_to, lf)
					var twist := 0.0 if (li % 2 == 0) else 90.0
					add_torus(lm, lpos, 0.28, 0.085, iron_mat, Vector3(c_pitch, c_yaw, twist), "metal")

		# High overhead forged-iron curved arch (clearance >= 8.1m)
		add_curved_arch(lm, Vector3(0.0, 8.15, 0.0), px * 2.02, 2.75, 1.05, 1.25, iron_mat, Vector3.ZERO, "metal")
		add_curved_arch(lm, Vector3(0.0, 8.0, 0.0), px * 1.94, 2.45, 0.30, 0.72, magma_mat, Vector3.ZERO, "emissive")
		# Crown magma keystone + twin demonic iron horns
		add_sculpted_rock(lm, Vector3(0.0, 11.2, 0.0), 1.15, ember_mat, 33 + milestone_idx, Vector3(0.95, 1.35, 0.85), Vector3.ZERO, "emissive")
		add_horn(lm, Vector3(-1.35, 10.65, 0.0), 0.36, 2.2, iron_mat, 0.42, Vector3(0.0, 90.0, 22.0), "metal")
		add_horn(lm, Vector3(1.35, 10.65, 0.0), 0.36, 2.2, iron_mat, 0.42, Vector3(0.0, -90.0, -22.0), "metal")

	else:
		_build_caldera_crown_monument(lm, obsidian_mat, basalt_mat, magma_mat, ember_mat)


func _build_caldera_crown_monument(
	parent: Node3D,
	obsidian_mat: StandardMaterial3D,
	basalt_mat: StandardMaterial3D,
	magma_mat: StandardMaterial3D,
	ember_mat: StandardMaterial3D
) -> void:
	# Grand semicircular Caldera Magma-Crown Monument framing the rear of the summit plaza
	var iron_mat := make_mat(Color(0.24, 0.21, 0.22), 0.42, 0.78)
	var spire_count := 7
	var arc_radius := 11.2
	for i in range(spire_count):
		var frac := float(i) / float(spire_count - 1)
		var angle := lerpf(-0.72 * PI, -0.28 * PI, frac)
		var dist_from_center := absf(frac - 0.5) * 2.0
		var spire_h := lerpf(16.0, 8.0, dist_from_center)
		var sx := cos(angle) * arc_radius
		var sz := sin(angle) * arc_radius - 6.5
		var lean_z := (frac - 0.5) * 18.0

		# Beveled dark-iron plinth + curved obsidian caldera horn + glowing inner magma vein
		add_beveled_box(parent, Vector3(sx, 0.8, sz), Vector3(2.8, 2.4, 2.8), iron_mat, Vector3.ZERO, 0.14, "metal")
		add_horn(parent, Vector3(sx, 1.4, sz), 1.35, spire_h, obsidian_mat, 0.32, Vector3(-12.0, 0.0, lean_z), "rock")
		add_horn(parent, Vector3(sx, 2.0, sz + 0.72), 0.36, spire_h * 0.72, magma_mat, 0.30, Vector3(-12.0, 0.0, lean_z), "emissive")
		add_torus(parent, Vector3(sx, spire_h * 0.45, sz), 1.15 - dist_from_center * 0.25, 0.14, iron_mat, Vector3(-12.0, 0.0, lean_z), "metal")

	# Beveled basalt caldera throne rim linking the crown base (anchored deep into summit cliff)
	add_beveled_box(parent, Vector3(0.0, -0.6, -17.2), Vector3(19.6, 4.8, 4.0), basalt_mat, Vector3.ZERO, 0.22, "rock")
	add_beveled_box(parent, Vector3(0.0, 1.85, -16.8), Vector3(16.4, 0.48, 1.8), magma_mat, Vector3.ZERO, 0.10, "emissive")
	# Grand forged-iron curved arch framing the caldera throne
	add_curved_arch(parent, Vector3(0.0, 2.0, -16.6), 14.8, 9.2, 1.15, 1.5, iron_mat, Vector3.ZERO, "metal")
	# Flanking summit forge braziers with ornate torus rims & demonic horn accents
	for side: float in [-1.0, 1.0]:
		var bx := side * 8.4
		add_beveled_box(parent, Vector3(bx, 1.4, -15.4), Vector3(2.2, 2.8, 2.2), iron_mat, Vector3.ZERO, 0.12, "metal")
		add_torus(parent, Vector3(bx, 3.05, -15.4), 1.18, 0.20, iron_mat, Vector3.ZERO, "metal")
		add_sphere(parent, Vector3(bx, 3.55, -15.4), 0.82, ember_mat, Vector3(1.0, 1.3, 1.0))
		add_horn(parent, Vector3(bx + side * 0.9, 2.6, -15.4), 0.30, 1.8, iron_mat, 0.42, Vector3(0.0, side * 90.0, -side * 28.0), "metal")
	# Radiant caldera orb cradled in ornate forged-iron torus rings atop the central spire
	add_sphere(parent, Vector3(0.0, 17.6, -17.8), 1.95, ember_mat)
	add_torus(parent, Vector3(0.0, 17.6, -17.8), 2.75, 0.22, iron_mat, Vector3(24.0, 0.0, 18.0), "metal")
	add_torus(parent, Vector3(0.0, 17.6, -17.8), 2.55, 0.16, magma_mat, Vector3(-28.0, 0.0, -22.0), "emissive")


func _populate_level_scenery(parent: Node3D) -> void:
	# Dense grounded obsidian shards & glowing magma crystals across the caldera slopes!
	scatter_grounded_details(parent, {
		"seed": 505,
		"rock_count": 200,
		"tuft_count": 160,
		"rock_color": Color(0.18, 0.15, 0.16),
		"tuft_color": Color(1.0, 0.38, 0.06),
		"tuft_emission": Color(1.0, 0.32, 0.04),
		"tuft_emission_energy": 1.6,
	})

	# Shared materials created ONCE for 240 FPS performance across the 570m climb!
	var basalt_mat := make_mat(Color(0.17, 0.15, 0.16), 0.86, 0.06)
	var obsidian_mat := make_mat(Color(0.08, 0.07, 0.11), 0.34, 0.28)
	var crag_mat := make_mat(Color(0.24, 0.15, 0.13), 0.90, 0.04)
	var iron_mat := make_mat(Color(0.22, 0.20, 0.22), 0.44, 0.76)
	var lava_river_mat := make_mat(Color(1.0, 0.34, 0.05), 0.24, 0.0, Color(1.0, 0.32, 0.04), 2.4)
	var lava_core_mat := make_mat(Color(1.0, 0.72, 0.16), 0.20, 0.0, Color(1.0, 0.64, 0.10), 3.0)
	var crystal_mat := make_mat(Color(1.0, 0.56, 0.10), 0.22, 0.12, Color(1.0, 0.46, 0.06), 2.2)
	var steam_mat := make_mat(Color(0.46, 0.32, 0.28), 0.96, 0.0, Color(0.35, 0.14, 0.08), 0.22, 0.38)
	var vista_mat := make_mat(Color(0.14, 0.09, 0.10), 0.92, 0.04)

	var step_z := 18.0
	var z := -24.0
	var cluster_idx := 0

	while z >= -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))
		var hw := float(sp["half_width"])
		var h_seed := sin(float(cluster_idx) * 2.37 + 0.5)
		var h_seed2 := cos(float(cluster_idx) * 1.71 + 1.1)

		var in_void_scenery := false
		var prev_in_void := false
		for vg in _void_gaps:
			var vg_hi := float(vg["z_start"]) + 3.5
			var vg_lo := float(vg["z_end"]) - 3.5
			if z <= vg_hi and z >= vg_lo:
				in_void_scenery = true
			if (z + step_z) <= vg_hi and (z + step_z) >= vg_lo:
				prev_in_void = true

		# 1. Glowing emissive molten lava rivers flowing down BOTH flanking gullies (grounded to terrain!)
		for side: float in [-1.0, 1.0]:
			var river_x := cx + side * (hw + 11.4 + h_seed * 0.9 * side)
			var river_y := sample_surface_y(river_x, z) - 0.15
			add_box(
				parent,
				Vector3(river_x, river_y, z),
				Vector3(5.2, 1.4, step_z + 3.2),
				lava_river_mat,
				Vector3(slope_deg, 0.0, 0.0)
			)
			# Brighter molten-gold central current ribbon
			add_box(
				parent,
				Vector3(river_x - side * 0.35, river_y + 0.72, z),
				Vector3(1.85, 0.18, step_z + 2.8),
				lava_core_mat,
				Vector3(slope_deg, 0.0, 0.0)
			)

		# 2. Forged iron chain posts safely outside playable curb, grounded via sample_surface_y()
		if not in_void_scenery:
			for side: float in [-1.0, 1.0]:
				var post_x := cx + side * (hw + 2.45)
				var post_gy := sample_surface_y(post_x, z)
				add_beveled_box(parent, Vector3(post_x, post_gy + 0.12, z), Vector3(0.76, 0.76, 0.76), iron_mat, Vector3.ZERO, 0.09, "metal")
				add_fluted_column(parent, Vector3(post_x, post_gy + 1.25, z), 0.24, 2.2, iron_mat, 8, Vector3.ZERO, "metal")
				add_torus(parent, Vector3(post_x, post_gy + 2.32, z), 0.34, 0.075, iron_mat, Vector3.ZERO, "metal")
				# Forge-brazier ember finial on alternating posts
				if (cluster_idx + (0 if side < 0.0 else 1)) % 2 == 0:
					add_sphere(parent, Vector3(post_x, post_gy + 2.52, z), 0.25, lava_core_mat)
				# Sloped iron chain rail with torus chain links linking backward along the outer ridge
				if cluster_idx > 0 and not prev_in_void:
					var prev_sp := sample_spine(z + step_z)
					var prev_x := float(prev_sp["x"]) + side * (hw + 2.45)
					var prev_gy := sample_surface_y(prev_x, z + step_z)
					var prev_pos := Vector3(prev_x, prev_gy + 1.75, z + step_z)
					var curr_pos := Vector3(post_x, post_gy + 1.75, z)
					var mid := (prev_pos + curr_pos) * 0.5
					var diff := curr_pos - prev_pos
					var seg_len := diff.length()
					if seg_len > 1.0 and seg_len < 30.0:
						var yaw_deg := rad_to_deg(atan2(diff.x, diff.z))
						var pitch_deg := rad_to_deg(asin(clampf(-diff.y / seg_len, -0.95, 0.95)))
						add_beveled_box(
							parent,
							mid,
							Vector3(0.14, 0.14, seg_len),
							iron_mat,
							Vector3(pitch_deg, yaw_deg, 0.0),
							0.04,
							"metal"
						)
						# Accent forged chain rings at quarter points
						for frac_c: float in [0.25, 0.5, 0.75]:
							add_torus(parent, prev_pos.lerp(curr_pos, frac_c), 0.22, 0.06, iron_mat, Vector3(pitch_deg, yaw_deg, 90.0), "metal")

			# 3. Sharp tilted fluted basalt columns grounded individually via sample_surface_y()
			var basalt_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
			var col_base_x := cx + basalt_side * (hw + 4.4 + absf(h_seed) * 2.2)
			for k in range(3):
				var col_h := 4.8 + float(k) * 2.1 + absf(h_seed2) * 2.4
				var col_r := 0.72 + float(2 - k) * 0.18
				var wx := col_base_x + basalt_side * float(k) * 1.15
				var wz := z + (float(k) - 1.0) * 1.45
				var col_gy := sample_surface_y(wx, wz)
				var lean := Vector3(h_seed * 8.0, float(k) * 28.0, -basalt_side * (10.0 + float(k) * 5.0))
				add_fluted_column(
					parent,
					Vector3(wx, col_gy + col_h * 0.36 - 0.65, wz),
					col_r,
					col_h,
					obsidian_mat if k == 1 else basalt_mat,
					6,
					lean,
					"rock"
				)

			# 4. Steaming magma vents with sculpted crag rims & curved crystal plumes grounded via sample_surface_y()
			var vent_side := -basalt_side
			var vent_x := cx + vent_side * (hw + 5.2 + absf(h_seed2) * 2.6)
			var vent_y := sample_surface_y(vent_x, z) - 0.45
			add_sculpted_rock(parent, Vector3(vent_x, vent_y + 1.05, z), 1.85, crag_mat, 40 + cluster_idx, Vector3(1.1, 0.72, 1.1), Vector3.ZERO, "rock")
			add_torus(parent, Vector3(vent_x, vent_y + 2.15, z), 0.78, 0.22, lava_core_mat, Vector3.ZERO, "emissive")
			# Curved glowing orange crystal plume horns bursting from vent
			add_horn(parent, Vector3(vent_x, vent_y + 2.25, z), 0.42, 2.5, crystal_mat, 0.26, Vector3(6.0, float(cluster_idx) * 25.0, vent_side * 10.0), "emissive")
			add_horn(parent, Vector3(vent_x + vent_side * 0.48, vent_y + 2.15, z + 0.32), 0.30, 1.85, lava_core_mat, 0.32, Vector3(-14.0, 35.0, -vent_side * 24.0), "emissive")
			# Rising translucent ember-steam puffs
			add_sphere(parent, Vector3(vent_x, vent_y + 5.3, z), 1.05, steam_mat, Vector3(1.1, 0.85, 1.1))
			add_sphere(parent, Vector3(vent_x + vent_side * 0.6, vent_y + 7.1, z - 0.5), 1.45, steam_mat, Vector3(1.25, 0.9, 1.2))

		# 5. Jagged sculpted volcanic crags & curved obsidian horns jutting out of outer chasm walls
		for side: float in [-1.0, 1.0]:
			if (cluster_idx + (1 if side > 0.0 else 0)) % 2 == 0:
				var crag_x := cx + side * (hw + 17.5 + absf(h_seed) * 6.5)
				var crag_z := z + h_seed * 4.0
				var crag_gy := sample_surface_y(crag_x, crag_z)
				var crag_h := 9.5 + absf(h_seed2) * 8.5
				var crag_r := 3.4 + absf(h_seed) * 1.4
				add_sculpted_rock(
					parent,
					Vector3(crag_x, crag_gy + crag_h * 0.24 - 1.4, crag_z),
					crag_r,
					obsidian_mat if cluster_idx % 3 == 0 else crag_mat,
					70 + cluster_idx * 3 + (1 if side > 0.0 else 0),
					Vector3(1.05, crag_h / (crag_r * 2.0), 0.95),
					Vector3(h_seed * 10.0, float(cluster_idx) * 19.0, -side * 14.0),
					"rock"
				)
				if cluster_idx % 3 == 0:
					add_horn(
						parent,
						Vector3(crag_x - side * 1.2, crag_gy + crag_h * 0.38, crag_z),
						1.25,
						crag_h * 0.62,
						obsidian_mat,
						0.38,
						Vector3(0.0, -side * 90.0, side * 18.0),
						"rock"
					)

		# 6. Occasional dramatic high curved obsidian lava-arch spanning far overhead (clearance >= 9.0m)
		if not in_void_scenery and (cluster_idx == 7 or cluster_idx == 16 or cluster_idx == 24):
			var arch_x := hw + 3.6
			var left_gy := sample_surface_y(cx - arch_x, z)
			var right_gy := sample_surface_y(cx + arch_x, z)
			var arch_spring := cy + 9.2
			var lh := arch_spring - (left_gy - 1.5)
			var rh := arch_spring - (right_gy - 1.5)
			add_fluted_column(parent, Vector3(cx - arch_x, (left_gy - 1.5 + arch_spring) * 0.5, z), 1.35, lh, obsidian_mat, 8, Vector3.ZERO, "rock")
			add_fluted_column(parent, Vector3(cx + arch_x, (right_gy - 1.5 + arch_spring) * 0.5, z), 1.35, rh, obsidian_mat, 8, Vector3.ZERO, "rock")
			add_horn(parent, Vector3(cx - arch_x - 1.2, left_gy + 1.0, z), 0.95, 7.5, obsidian_mat, 0.38, Vector3(0.0, -90.0, 18.0), "rock")
			add_horn(parent, Vector3(cx + arch_x + 1.2, right_gy + 1.0, z), 0.95, 7.5, obsidian_mat, 0.38, Vector3(0.0, 90.0, -18.0), "rock")
			add_curved_arch(parent, Vector3(cx, arch_spring, z), arch_x * 2.04, 3.6, 1.65, 2.2, basalt_mat, Vector3.ZERO, "rock")
			add_curved_arch(parent, Vector3(cx, arch_spring - 0.15, z), arch_x * 1.94, 3.25, 0.42, 0.95, lava_river_mat, Vector3.ZERO, "emissive")

		z -= step_z
		cluster_idx += 1

	# 7. Grand distant sculpted volcanic caldera vistas & magma falls flanking the horizon
	var vista_ts: Array[float] = [0.10, 0.28, 0.48, 0.68, 0.86, 1.02]
	for i in range(vista_ts.size()):
		var vt := vista_ts[i]
		var vz := Z_START - vt * total_length
		var vsp := sample_spine(clampf(vz, Z_START - total_length, Z_START))
		var vcx := float(vsp["x"])
		var vcy := float(vsp["y"])
		for side: float in [-1.0, 1.0]:
			var dist_x := 46.0 + float((i * 11) % 22)
			var peak_h := 56.0 + float((i * 17) % 34)
			var peak_pos := Vector3(vcx + side * dist_x, vcy + peak_h * 0.16 - 18.0, vz - 12.0)
			add_sculpted_rock(parent, peak_pos, 16.0, vista_mat, 90 + i * 2 + (1 if side > 0.0 else 0), Vector3(1.15, peak_h / 28.0, 1.05), Vector3(0.0, side * 18.0, -side * 6.0), "rock")
			add_horn(parent, peak_pos + Vector3(0.0, peak_h * 0.22, 0.0), 5.5, peak_h * 0.46, vista_mat, 0.28, Vector3(0.0, side * 60.0, -side * 8.0), "rock")
			# Glowing caldera magma-fall streak down the distant volcano face
			add_beveled_box(
				parent,
				peak_pos + Vector3(-side * 7.2, -3.0, 6.2),
				Vector3(1.8, peak_h * 0.62, 1.2),
				lava_river_mat,
				Vector3(-12.0, side * 18.0, side * 14.0),
				0.22,
				"emissive"
			)

	# 8. Caldera Magma-Crown Monument crowning the rear of the Summit Plaza
	var crown_root := Node3D.new()
	crown_root.name = "SummitCalderaCrownMonument"
	crown_root.position = _summit_pos
	parent.add_child(crown_root)
	_build_caldera_crown_monument(crown_root, obsidian_mat, basalt_mat, lava_river_mat, lava_core_mat)


func _nudge_z_outside_chasms(z: float, margin: float = 6.0) -> float:
	var cand := nudge_z_clear_of_chasms(z, margin)
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	cand = clampf(cand, z_min, z_max)
	# Also keep obstacles/enemies cleanly off sheer cliff faces & elevator/spring terraces!
	for cs in _cliff_steps:
		var c_z := Z_START - float(cs["t"]) * total_length
		var lo := c_z - 9.0
		var hi := c_z + 9.0
		if cand >= lo and cand <= hi:
			cand = (hi + 1.0) if (absf(hi - cand) <= absf(cand - lo) and hi + 1.0 <= z_max) else maxf(z_min, lo - 1.0)
	return cand


func _populate_level_hazards(parent: Node3D) -> void:
	# Shared hazard materials
	var obsidian_mat := make_mat(Color(0.09, 0.08, 0.11), 0.38, 0.25)
	var basalt_mat := make_mat(Color(0.20, 0.16, 0.17), 0.86, 0.06)
	var iron_mat := make_mat(Color(0.24, 0.21, 0.22), 0.40, 0.80)
	var magma_mat := make_mat(Color(1.0, 0.36, 0.05), 0.26, 0.05, Color(1.0, 0.34, 0.04), 2.2)
	var ember_mat := make_mat(Color(1.0, 0.78, 0.16), 0.20, 0.0, Color(1.0, 0.68, 0.10), 2.8)

	_build_volcano_platformer_challenges(parent, basalt_mat, iron_mat, magma_mat)

	var rng := RandomNumberGenerator.new()
	rng.seed = 5501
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

	# 1. 18 Magma Imps / Fire Crabs (biters that chase, latch & spray red liquid)
	var imp_ts: Array[float] = progressive_ts(18, 0.05, 0.94, 1.65, 5101)
	for i in range(imp_ts.size()):
		var tz := _nudge_z_outside_chasms(Z_START - imp_ts[i] * total_length, 6.0)
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.28, 1.0) * max_x
		spawn_themed_biter(tz, x_off, _create_magma_imp_visual(obsidian_mat, magma_mat, ember_mat), {
			"name": "Magma Imp",
			"patrol_radius": 3.8,
			"move_speed": 4.0 + float(i % 2) * 0.25,
			"detect_radius": 8.0,
			"latch_duration": 1.85,
			"cooldown": 2.5,
			"tug_force": 38.0,
			"hit_radius": 0.95,
		})

	# 2. 9 Obsidian Lava Golems (heavy glowing-cracked rock golems stomping across the bridge)
	var golem_ts: Array[float] = progressive_ts(9, 0.16, 0.94, 1.85, 5201)
	for i in range(golem_ts.size()):
		var tz := _nudge_z_outside_chasms(Z_START - golem_ts[i] * total_length, 6.0)
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.18, 0.68) * max_x
		spawn_themed_patrol(tz, x_off, _create_lava_golem_visual(obsidian_mat, basalt_mat, magma_mat, ember_mat), {
			"name": "Obsidian Lava Golem",
			"patrol_radius": 4.2,
			"move_speed": 2.6 + float(i % 2) * 0.25,
			"knockback_impulse": 22.0,
			"hit_radius": 1.55,
			"cooldown": 2.4,
		})

	# 3. 12 Erupting Lava Geysers (GEYSER_BOUNCE, kind = 2) blasting glowing magma columns upward
	var geyser_ts: Array[float] = progressive_ts(12, 0.07, 0.93, 1.7, 5301)
	for i in range(geyser_ts.size()):
		var tz := float(place_spaced_obs_z.call(Z_START - geyser_ts[i] * total_length))
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.20, 0.95) * max_x
		spawn_themed_obstacle(tz, x_off, _create_lava_geyser_visual(basalt_mat, magma_mat, ember_mat), {
			"kind": 2,
			"burst_interval": 2.8 + float(i % 3) * 0.30,
			"knock_impulse": 20.0,
			"zone_radius": 2.4,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obs_anchors.append(Vector2(tz, x_off))

	# 4. 11 Swinging Forged Iron Chains / Basalt Sweepers (SWEEPER_BAR, kind = 0)
	var sweeper_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 5401)
	for i in range(sweeper_ts.size()):
		var tz := float(place_spaced_obs_z.call(Z_START - sweeper_ts[i] * total_length))
		var x_off: float = rng.randf_range(-0.28, 0.28) * max_x
		spawn_themed_obstacle(tz, x_off, _create_iron_sweeper_visual(iron_mat, basalt_mat, magma_mat, ember_mat), {
			"kind": 0,
			"speed": 1.65 + float(i % 3) * 0.14,
			"knock_impulse": 18.0,
			"zone_radius": 3.0,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obs_anchors.append(Vector2(tz, x_off))

	# 5. Pair 4 extra Magma Imps near upper obstacles (t > 0.6)
	var pair_count := mini(4, upper_obs_anchors.size())
	for p_idx in range(pair_count):
		var anchor_idx := int((float(p_idx) + 0.5) * float(upper_obs_anchors.size()) / float(pair_count))
		var anchor: Vector2 = upper_obs_anchors[clampi(anchor_idx, 0, upper_obs_anchors.size() - 1)]
		var flank_side: float = (-signf(anchor.y) if absf(anchor.y) > 0.8 else (1.0 if p_idx % 2 == 0 else -1.0))
		var bz := _nudge_z_outside_chasms(anchor.x + 3.4, 6.0)
		var bx := flank_side * rng.randf_range(0.45, 0.95) * max_x
		spawn_themed_biter(bz, bx, _create_magma_imp_visual(obsidian_mat, magma_mat, ember_mat), {
			"name": "Magma Imp",
			"patrol_radius": 3.5,
			"move_speed": 4.2,
			"detect_radius": 8.0,
			"latch_duration": 1.85,
			"cooldown": 2.5,
			"tug_force": 38.0,
			"hit_radius": 0.95,
		})

	# 6. Cycle 5 Act III Endgame Mastery Set-Pieces (Magma-Fissure Walls, Basalt Squeezes & Thermal Updrafts!)
	_build_volcano_endgame_trials(obsidian_mat, basalt_mat, magma_mat, ember_mat, upper_obs_anchors, z_min, z_max)


func _build_volcano_platformer_challenges(
	parent: Node3D,
	basalt_mat: Material,
	iron_mat: Material,
	magma_mat: Material
) -> void:
	## All 7 Act III (Old Endgame) Volcano Caldera platformer set-pieces are built
	## directly into the 2 REAL sheer vertical cliff steps (t=0.22, t=0.625) and
	## 4 TRUE carved void gaps (t=0.370..0.399, 0.540..0.5637, 0.715..0.744,
	## 0.785..0.814) plus the grounded forged-iron caldera pendulum at t=0.89!
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sz := _nudge_z_outside_chasms(z_pos, 6.0)
		var sp := sample_spine(sz)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, sz), sz), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.22, +6.6m) — Obsidian Magma Vertical Elevator!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.22 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.4, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.8, -1.0, "SHEER OBSIDIAN CLIFF!\nRIDE THE MAGMA ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("volcano", elev_deck_size),
		{
			"name": "VolcanoObsidianElevator",
			"speed": 2.05,
			"pause_sec": 0.95,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.370..0.399, ~16.5m) — 2-Deck Opposite-Phase Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.370 * total_length
	var vg1_z_end := Z_START - 0.399 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.6, 1.0, "MOLTEN CALDERA CHASM!\nTIME THE OPPOSITE-PHASE OBSIDIAN SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("volcano", shut_size),
		{
			"name": "VolcanoObsidianShuttle_1",
			"speed": 1.60,
			"pause_sec": 0.78,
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
		PlatformThemeFactory.make_deck_visual("volcano", shut_size),
		{
			"name": "VolcanoObsidianShuttle_2",
			"speed": 1.60,
			"pause_sec": 0.78,
			"phase": 4.28,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.540..0.5637, ~13.5m) — Spinning Magma-Basalt Log Roller!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.540 * total_length
	var vg2_z_end := Z_START - 0.5637 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var rol_r := 1.40
	var rol_len := (vg2_z_start - vg2_z_end) + 0.8
	var rol_y := (vg2_y_start + vg2_y_end) * 0.5 - rol_r * 0.45
	place_plat_sign.call(vg2_z_start + 5.6, -1.0, "SPINNING MAGMA-BASALT LOG!\nCOUNTER-STEER ACROSS THE LAVA CHASM!")

	register_moving_platform(MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), rol_y, vg2_mid_z),
		rol_r,
		rol_len,
		PlatformThemeFactory.make_roller_visual("volcano", rol_r, rol_len, true),
		{
			"name": "VolcanoMagmaBasaltRoller",
			"spin_speed": 1.35,
			"along_z": true,
			"push_strength": 0.72,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.625, +6.8m) — Twin Lava-Vent Spring-Pads!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.625 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 5.0, 1.0, "SHEER BASALT WALL!\nSTEP ON A LAVA-VENT SPRING-PAD TO LAUNCH UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.5, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("volcano", 2.2),
			{
				"name": "VolcanoLavaVentSpringPad_%d" % (s_i + 1),
				"callout": "MAGMA VENT LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.715..0.744, ~16.5m) — 2 Living Lava-Golem NPC Carriers!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.715 * total_length
	var vg3_z_end := Z_START - 0.744 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var carrier_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg3_z_start + 5.6, -1.0, "CALDERA ABYSS!\nRIDE THE LIVING MAGMA-IMP CARRIERS ACROSS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg3_z_start, vg3_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg3_y_start, vg3_y_end, frac) + 0.12, cz),
			2.8,
			carrier_deck,
			PlatformThemeFactory.make_npc_carrier_visual("volcano", carrier_deck),
			{
				"name": "VolcanoLavaGolemCarrier_%d" % (c_i + 1),
				"speed": 1.55,
				"pause_sec": 0.75,
				"phase": 0.0 if c_i == 0 else 4.36,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.785..0.814, ~16.5m) — 3-Tile Crumbling Obsidian Sprint!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.785 * total_length
	var vg4_z_end := Z_START - 0.814 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var crumble_size := Vector3(5.0, 0.55, 4.6)
	var crumble_fracs: Array[float] = [0.22, 0.50, 0.78]
	var crumble_x_offs: Array[float] = [-0.75, 0.75, -0.35]
	place_plat_sign.call(vg4_z_start + 5.6, 1.0, "SCORCHED OBSIDIAN BRIDGE!\nSPRINT — TILES CRUMBLE UNDERFOOT!")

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
			PlatformThemeFactory.make_deck_visual("volcano", crumble_size),
			{
				"name": "VolcanoCrumblingObsidian_%d" % (c_idx + 1),
				"crumble_delay": 1.75,
				"reform_delay": 3.2,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID GROUND FINALE (t = 0.89) — Overhead Swinging Caldera Pendulum!
	# -------------------------------------------------------------------------
	var pend_z := _nudge_z_outside_chasms(Z_START - 0.89 * total_length, 6.0)
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_hw := float(pend_sp["half_width"])
	var pend_arm := 6.0
	var pend_bob_r := 1.2
	var pivot_y := pend_y + pend_arm + 1.50
	place_plat_sign.call(pend_z + 6.2, -1.0, "CALDERA PENDULUM GANTRY!\nTIME YOUR DASH UNDER THE FLAMING WRECKING BALL!")

	# Grounded basalt & forged-iron overhead gantry supporting the pendulum pivot
	var gantry_half := pend_hw + 2.2
	for side: float in [-1.0, 1.0]:
		var gx := pend_x + side * gantry_half
		var g_bot := sample_surface_y(gx, pend_z) - 1.4
		var g_top := pivot_y + 0.65
		var g_h := maxf(4.0, g_top - g_bot)
		add_beveled_box(_props_root, Vector3(gx, g_bot + 0.8, pend_z), Vector3(2.0, 1.6, 2.0), basalt_mat, Vector3.ZERO, 0.14, "rock")
		add_fluted_column(_props_root, Vector3(gx, (g_bot + g_top) * 0.5, pend_z), 0.72, g_h, basalt_mat, 8, Vector3.ZERO, "rock")
		add_torus(_props_root, Vector3(gx, g_top - 0.35, pend_z), 0.88, 0.16, iron_mat, Vector3.ZERO, "metal")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.42, pend_z), Vector3(gantry_half * 2.0 + 1.8, 0.85, 1.15), iron_mat, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.42, pend_z + 0.58), Vector3(gantry_half * 1.85, 0.24, 0.16), magma_mat, Vector3.ZERO, 0.04, "emissive")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pivot_y, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("volcano", pend_arm, pend_bob_r),
		{
			"name": "VolcanoCalderaPendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 48.0,
			"speed": 1.80,
			"knock_speed": 14.5,
		}
	))


func _nudge_volcano_z_clear_of_chasms(raw_z: float, approach_span: float, z_min: float, z_max: float) -> float:
	var z := _nudge_z_outside_chasms(clampf(raw_z, z_min, z_max), 6.0)
	for _attempt in range(10):
		var blocked := false
		for ch in _planned_chasms:
			var z0 := float(ch.get("z_start", 0.0))
			var z1 := float(ch.get("z_end", 0.0))
			var ch_hi := maxf(z0, z1) + 6.0
			var ch_lo := minf(z0, z1) - 6.0
			var z_approach := z + approach_span
			if z <= ch_hi and z_approach >= ch_lo:
				blocked = true
				var cand_up := ch_lo - approach_span - 2.0
				if cand_up >= z_min:
					z = _nudge_z_outside_chasms(cand_up, 6.0)
				else:
					z = _nudge_z_outside_chasms(clampf(ch_hi + 2.0, z_min, z_max), 6.0)
				break
		if not blocked:
			break
	return _nudge_z_outside_chasms(z, 6.0)


func _build_volcano_endgame_trials(
	obsidian_mat: Material,
	basalt_mat: Material,
	magma_mat: Material,
	ember_mat: Material,
	upper_obs_anchors: Array[Vector2],
	z_min: float,
	z_max: float
) -> void:
	# 6a. 3 Obsidian Magma-Fissure Walls paired with ED Pill pickups on timed sprint chains!
	var wall_ts: Array[float] = [0.24, 0.58, 0.80]
	var obsidian_wall_col := Color(0.10, 0.08, 0.12)
	var lava_crack_col := Color(1.0, 0.36, 0.05)
	for wi in range(wall_ts.size()):
		var wz := _nudge_volcano_z_clear_of_chasms(Z_START - wall_ts[wi] * total_length, 11.5, z_min, z_max)
		var wsp := sample_spine(wz)
		var wcx := float(wsp["x"])
		var whw := float(wsp["half_width"])
		var wy := sample_surface_y(wcx, wz)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wcx, wy, wz),
			maxf(3.8, whw * 1.92),
			3.9,
			obsidian_wall_col,
			lava_crack_col,
			_player_node
		)
		if is_instance_valid(wall):
			wall.name = "ObsidianMagmaFissureWall_%d" % (wi + 1)
			_terrain_toys.append(wall)
		# Timed sprint-chain ED Pill pickup downhill (+Z) of the fissure wall
		var pill_z := _nudge_volcano_z_clear_of_chasms(wz + 11.5, 0.0, z_min, z_max)
		var pill_x := -1.2 if (wi % 2 == 0) else 1.2
		spawn_ed_pill(pill_z, pill_x, 1.78, 16.0)

	# 6b. 2 Narrow Basalt Ridge Squeezes preceded by Wank It Size-Down pickups!
	var squeeze_ts: Array[float] = [0.41, 0.74]
	for si in range(squeeze_ts.size()):
		var sz := _nudge_volcano_z_clear_of_chasms(Z_START - squeeze_ts[si] * total_length, 10.5, z_min, z_max)
		var ssp := sample_spine(sz)
		var scx := float(ssp["x"])
		var shw := float(ssp["half_width"])
		var gap_half := 1.55  # 3.1m tight basalt ridge squeeze — ideal after Wank It shrink!
		var block_w := maxf(1.4, (shw + 1.3) - gap_half)
		var block_off := gap_half + block_w * 0.5
		for side: float in [-1.0, 1.0]:
			var bx := scx + side * block_off
			var bgy := sample_surface_y(bx, sz)
			var wall_h := 3.6
			add_box(
				_hazards_root,
				Vector3(bx, bgy + wall_h * 0.5 - 0.5, sz),
				Vector3(block_w, wall_h, 3.8),
				basalt_mat,
				Vector3.ZERO,
				true
			)
			# Sculpted obsidian ridge fangs & glowing magma warning edge facing the corridor
			var edge_x := scx + side * (gap_half + 0.35)
			var edge_gy := sample_surface_y(edge_x, sz)
			add_sculpted_rock(
				_hazards_root,
				Vector3(edge_x, edge_gy + 2.4, sz),
				1.05,
				obsidian_mat,
				610 + si * 2 + (1 if side > 0.0 else 0),
				Vector3(0.75, 1.55, 1.25),
				Vector3.ZERO,
				"rock"
			)
			add_beveled_box(
				_hazards_root,
				Vector3(scx + side * (gap_half + 0.06), edge_gy + 1.55, sz),
				Vector3(0.18, 2.5, 3.6),
				magma_mat,
				Vector3.ZERO,
				0.04,
				"emissive"
			)
		# Wank It pickup right before the narrow basalt squeeze
		var wank_z := _nudge_volcano_z_clear_of_chasms(sz + 10.5, 0.0, z_min, z_max)
		spawn_wank_it(wank_z, 0.0, 0.48, 15.0)

	# 6c. 4 Dramatic Thermal Vent Updrafts (GEYSER_BOUNCE) — punishing sky-high caldera launchers!
	var vent_targets: Array[float] = [0.29, 0.47, 0.65, 0.87]
	for vi in range(vent_targets.size()):
		var raw_vz := Z_START - vent_targets[vi] * total_length
		if vi < upper_obs_anchors.size() and vi >= 2:
			raw_vz = upper_obs_anchors[vi].x + 4.8
		var vz := _nudge_volcano_z_clear_of_chasms(raw_vz, 0.0, z_min, z_max)
		var v_side := -1.0 if (vi % 2 == 0) else 1.0
		spawn_themed_obstacle(vz, v_side * 0.9, _create_thermal_updraft_visual(basalt_mat, magma_mat, ember_mat), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.45,
			"knock_impulse": 32.0,
			"zone_radius": 2.9,
		})


func _create_thermal_updraft_visual(basalt_mat: Material, magma_mat: Material, ember_mat: Material) -> Node3D:
	var root := Node3D.new()
	root.name = "ThermalVentUpdraft"
	add_torus(root, Vector3(0.0, 0.24, 0.0), 1.35, 0.34, basalt_mat, Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 0.48, 0.0), 1.02, 0.16, magma_mat, Vector3.ZERO, "emissive")
	add_torus(root, Vector3(0.0, 1.12, 0.0), 0.84, 0.12, ember_mat, Vector3.ZERO, "emissive")
	add_fluted_column(root, Vector3(0.0, 1.15, 0.0), 0.56, 2.2, magma_mat, 10, Vector3.ZERO, "emissive")
	add_horn(root, Vector3(0.0, 2.05, 0.0), 0.42, 1.45, ember_mat, 0.18, Vector3.ZERO, "emissive")
	return root


func _create_magma_imp_visual(obsidian_mat: Material, magma_mat: Material, ember_mat: Material) -> Node3D:
	var root := Node3D.new()
	# Sculpted charred-obsidian crab/imp carapace with glowing magma belt
	add_sculpted_rock(root, Vector3(0.0, 0.44, 0.0), 0.44, obsidian_mat, 17, Vector3(1.15, 0.78, 1.05), Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 0.46, 0.0), 0.36, 0.065, magma_mat, Vector3.ZERO, "emissive")
	# Stubby obsidian legs resting on y = 0
	for sx: float in [-0.34, 0.34]:
		for sz: float in [-0.22, 0.22]:
			add_capsule(root, Vector3(sx, 0.18, sz), 0.08, 0.32, obsidian_mat, Vector3(sz * 40.0, 0.0, -sx * 65.0))
	# Curved fiery front claws facing +Z
	add_horn(root, Vector3(-0.38, 0.40, 0.24), 0.12, 0.46, magma_mat, 0.44, Vector3(72.0, 20.0, 0.0), "organic")
	add_horn(root, Vector3(0.38, 0.40, 0.24), 0.12, 0.46, magma_mat, 0.44, Vector3(72.0, -20.0, 0.0), "organic")
	# Glowing molten eyes & curved fiery demonic horns
	add_sphere(root, Vector3(-0.16, 0.56, 0.36), 0.09, ember_mat)
	add_sphere(root, Vector3(0.16, 0.56, 0.36), 0.09, ember_mat)
	add_horn(root, Vector3(-0.22, 0.68, 0.05), 0.09, 0.48, ember_mat, 0.40, Vector3(-18.0, 0.0, 24.0), "organic")
	add_horn(root, Vector3(0.22, 0.68, 0.05), 0.09, 0.48, ember_mat, 0.40, Vector3(-18.0, 0.0, -24.0), "organic")
	add_horn(root, Vector3(0.0, 0.66, -0.20), 0.10, 0.42, magma_mat, 0.36, Vector3(-30.0, 0.0, 0.0), "organic")
	return root


func _create_lava_golem_visual(
	obsidian_mat: Material,
	basalt_mat: Material,
	magma_mat: Material,
	ember_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Heavy beveled stomping obsidian legs grounded at y = 0
	add_beveled_box(root, Vector3(-0.46, 0.48, 0.0), Vector3(0.54, 0.96, 0.58), basalt_mat, Vector3.ZERO, 0.08, "rock")
	add_beveled_box(root, Vector3(0.46, 0.48, 0.0), Vector3(0.54, 0.96, 0.58), basalt_mat, Vector3.ZERO, 0.08, "rock")
	add_beveled_box(root, Vector3(-0.46, 0.52, 0.29), Vector3(0.22, 0.45, 0.08), magma_mat, Vector3.ZERO, 0.02, "emissive")
	add_beveled_box(root, Vector3(0.46, 0.52, 0.29), Vector3(0.22, 0.45, 0.08), magma_mat, Vector3.ZERO, 0.02, "emissive")
	# Massive sculpted boulder torso with glowing molten core & torus fissure ring
	add_sculpted_rock(root, Vector3(0.0, 1.56, 0.0), 0.92, obsidian_mat, 23, Vector3(1.06, 0.88, 0.78), Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 1.54, 0.0), 0.84, 0.11, magma_mat, Vector3.ZERO, "emissive")
	add_sphere(root, Vector3(0.0, 1.58, 0.56), 0.32, ember_mat)
	# Hulking sculpted basalt boulder arms & molten fists
	add_sculpted_rock(root, Vector3(-1.12, 1.56, 0.10), 0.46, basalt_mat, 24, Vector3(0.75, 1.45, 0.78), Vector3(12.0, 0.0, 10.0), "rock")
	add_sculpted_rock(root, Vector3(1.12, 1.56, 0.10), 0.46, basalt_mat, 25, Vector3(0.75, 1.45, 0.78), Vector3(12.0, 0.0, -10.0), "rock")
	add_sculpted_rock(root, Vector3(-1.24, 0.86, 0.28), 0.34, magma_mat, 26, Vector3.ONE, Vector3.ZERO, "emissive")
	add_sculpted_rock(root, Vector3(1.24, 0.86, 0.28), 0.34, magma_mat, 27, Vector3.ONE, Vector3.ZERO, "emissive")
	# Craggy sculpted obsidian head with glowing visor & curved demonic crown horns
	add_sculpted_rock(root, Vector3(0.0, 2.52, 0.06), 0.48, obsidian_mat, 28, Vector3(1.05, 0.86, 0.94), Vector3.ZERO, "rock")
	add_beveled_box(root, Vector3(0.0, 2.56, 0.46), Vector3(0.62, 0.16, 0.09), ember_mat, Vector3.ZERO, 0.03, "emissive")
	add_horn(root, Vector3(-0.30, 2.78, 0.0), 0.14, 0.64, magma_mat, 0.42, Vector3(0.0, 90.0, 22.0), "organic")
	add_horn(root, Vector3(0.30, 2.78, 0.0), 0.14, 0.64, magma_mat, 0.42, Vector3(0.0, -90.0, -22.0), "organic")
	return root


func _create_lava_geyser_visual(basalt_mat: Material, magma_mat: Material, ember_mat: Material) -> Node3D:
	var root := Node3D.new()
	# Grounded sculpted basalt crater ring
	add_torus(root, Vector3(0.0, 0.22, 0.0), 1.05, 0.32, basalt_mat, Vector3.ZERO, "rock")
	add_sculpted_rock(root, Vector3(0.0, 0.18, 0.0), 1.25, basalt_mat, 37, Vector3(1.1, 0.32, 1.1), Vector3.ZERO, "rock")
	# Glowing fluted magma core & erupting flame crown (scales on Y during eruption!)
	add_fluted_column(root, Vector3(0.0, 0.95, 0.0), 0.62, 1.75, magma_mat, 8, Vector3.ZERO, "emissive")
	add_horn(root, Vector3(0.0, 1.55, 0.0), 0.46, 1.25, ember_mat, 0.16, Vector3.ZERO, "emissive")
	return root


func _create_iron_sweeper_visual(
	iron_mat: Material,
	basalt_mat: Material,
	magma_mat: Material,
	ember_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Heavy forged-iron capstan base grounded at y = 0
	add_fluted_column(root, Vector3(0.0, 0.58, 0.0), 0.62, 1.2, basalt_mat, 8, Vector3.ZERO, "rock")
	add_torus(root, Vector3(0.0, 1.18, 0.0), 0.56, 0.12, iron_mat, Vector3.ZERO, "metal")
	add_fluted_column(root, Vector3(0.0, 1.32, 0.0), 0.36, 0.55, iron_mat, 8, Vector3.ZERO, "metal")
	add_sphere(root, Vector3(0.0, 1.68, 0.0), 0.32, ember_mat)
	# Sweeping beveled forged-iron beam with torus collars & curved molten horn spikes
	add_beveled_box(root, Vector3(0.0, 1.18, 0.0), Vector3(8.4, 0.38, 0.38), iron_mat, Vector3.ZERO, 0.07, "metal")
	add_beveled_box(root, Vector3(0.0, 1.18, 0.0), Vector3(7.6, 0.14, 0.46), magma_mat, Vector3.ZERO, 0.03, "emissive")
	for sx: float in [-3.9, -2.2, 2.2, 3.9]:
		add_torus(root, Vector3(sx, 1.18, 0.0), 0.34, 0.10, basalt_mat, Vector3(0.0, 0.0, 90.0), "rock")
		add_horn(root, Vector3(sx, 1.36, 0.0), 0.16, 0.56, ember_mat, 0.30, Vector3.ZERO, "emissive")
	return root
