extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 6: 6. Sky Dragon Great Wall
## Imperial Mountain Battlements — 620m of serpentine stone watchtowers, crimson paifang arches,
## windswept mountain pines, soaring misty karst spires, and Master Bao the Jade Kung-Fu Panda!


static func get_level_info() -> Dictionary:
	return {
		"id": "great_wall",
		"name": "6. Sky Dragon Great Wall",
		"subtitle": "Imperial Mountain Battlements — 620m of endless stone watchtowers & jade arches!",
		"mascot_name": "Master Bao",
		"length_m": 620,
		"height_m": 190,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 620.0,
		"height": 190.0,
		"half_width": 6.2,
		"friction": 0.9,
		"guard_curb_height": 0.44,
		"off_path_margin": 0.90,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "TUMBLED OFF THE GREAT WALL! BACK TO THE BASE!",
		"roughness": 0.86,
		"metallic": 0.05,
		"terrain_pattern": 3,
		"terrain_detail_scale": 0.62,
		"terrain_bump": 1.05,
		"terrain_accent": Color(0.62, 0.60, 0.52),
		"path_color": Color(0.56, 0.52, 0.44),
		"path_stripe_color": Color(0.76, 0.16, 0.14),
		"shoulder_color": Color(0.45, 0.43, 0.38),
		"slope_color": Color(0.18, 0.40, 0.30),
		"cliff_color": Color(0.15, 0.27, 0.24),
		"pad_color": Color(0.58, 0.53, 0.45),
		"summit_accent": Color(0.24, 0.78, 0.54),
		"mascot_accent": Color(0.92, 0.22, 0.16),
		"opening_sign": "620m SKY DRAGON GREAT WALL!\nDRAG YOUR LEG TO ENLIGHTENMENT!",
		"mascot_name": "Master Bao",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — FIRST WATCHTOWER",
				"sign_text": "A JOURNEY OF TEN THOUSAND STEPS\nSTARTS WITH ONE GIANT LEG!",
				"mascot_quote": "AH, YOUNG DISCIPLE! BALANCE THE HEAVY LIMB, AND THE WALL BOWS!",
				"cheer_quotes": [
					"AH, YOUNG DISCIPLE! BALANCE THE HEAVY LIMB, AND THE WALL BOWS!",
					"KEEP MOVING UP 6. SKY DRAGON GREAT WALL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"BREATHE IN THE JADE MIST... BREATHE OUT THE LEG CRAMPS!",
					"EVEN A TEN-TON LEG CAN LEARN KUNG-FU GRACE!"
				],
			},
			{
				"t": 0.32,
				"title": "32% — JADE DRAGON PASS",
				"sign_text": "THE MOUNTAIN IS STEEP,\nYET YOUR SPIRIT IS STEEPER!",
				"mascot_quote": "MAGNIFICENT KUNG-FU DRAG! EVEN THE ANCIENT DRAGONS APPLAUD!",
				"cheer_quotes": [
					"MAGNIFICENT KUNG-FU DRAG! EVEN THE ANCIENT DRAGONS APPLAUD!",
					"KEEP MOVING UP 6. SKY DRAGON GREAT WALL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"BE LIKE WATER — EXCEPT MUCH HEAVIER AND SLIGHTLY SQUEAKY!",
					"HEAVE THAT THIRD LEG OF DESTINY, YOUNG WARRIOR!"
				],
			},
			{
				"t": 0.5,
				"title": "50% — LANTERN PAVILION",
				"sign_text": "HALFWAY ALONG THE DRAGON'S BACK!\nBREATHE IN THE MIST!",
				"mascot_quote": "HALFWAY! FIVE THOUSAND STEPS BEHIND YOU — PURE INNER PEACE AND SWEAT!",
				"cheer_quotes": [
					"HALFWAY! FIVE THOUSAND STEPS BEHIND YOU — PURE INNER PEACE AND SWEAT!",
					"KEEP MOVING UP 6. SKY DRAGON GREAT WALL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE RED LANTERNS LIGHT YOUR WAY — DON'T DROP THE LIMB NOW!",
					"MY BAMBOO HAT IS OFF TO YOUR STUBBORN CALVES!"
				],
			},
			{
				"t": 0.68,
				"title": "68% — CLOUD WATCHTOWER",
				"sign_text": "STUMBLE SEVEN TIMES,\nHEAVE UP EIGHT!",
				"mascot_quote": "TRUE MASTERY IS NEVER DROPPING YOUR THIRD LEG OF DESTINY!",
				"cheer_quotes": [
					"TRUE MASTERY IS NEVER DROPPING YOUR THIRD LEG OF DESTINY!",
					"KEEP MOVING UP 6. SKY DRAGON GREAT WALL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"YOU ARE ABOVE THE CLOUDS — WATCH OUT FOR ROLLING BOULDERS OF KARMA!",
					"FOCUS YOUR CHI STRAIGHT INTO THAT ABSURD THIRD LEG!"
				],
			},
			{
				"t": 0.85,
				"title": "85% — EMPEROR'S STAIR",
				"sign_text": "THE FINAL WATCHTOWER CALLS!\nBECOME THE SKY DRAGON!",
				"mascot_quote": "ONE FINAL BREATH, MASTER! THE IMPERIAL SUMMIT PAVILION AWAITS!",
				"cheer_quotes": [
					"ONE FINAL BREATH, MASTER! THE IMPERIAL SUMMIT PAVILION AWAITS!",
					"KEEP MOVING UP 6. SKY DRAGON GREAT WALL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE JADE TEMPLE SHINES JUST AHEAD — DO NOT BLINK!",
					"TEN THOUSAND STEPS OF GLORY FOR ONE LEGENDARY LEG!"
				],
			},
		],
		"summit_title": "SKY DRAGON TEMPLE",
		"summit_sign_text": "GRANDMASTER OF THE WALL!\n620m DRAGON CONQUERED!",
		"summit_mascot_quote": "BOW TO THE NEW GRANDMASTER! EVEN SISYPHUS WOULD STUDY UNDER YOU!",
		"boulder_ts": [0.18, 0.47, 0.70, 0.92],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.365, "t_end": 0.3916},
			{"t_start": 0.540, "t_end": 0.5666},
			{"t_start": 0.635, "t_end": 0.6568},
			{"t_start": 0.785, "t_end": 0.8116},
		],
		"cliff_steps": [
			{"t": 0.21, "height": 6.4},
			{"t": 0.73, "height": 6.6},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_06_great_wall",
		"sky_top": Color(0.08, 0.14, 0.18),
		"sky_horizon": Color(0.68, 0.28, 0.16),
		"ground_bottom": Color(0.06, 0.11, 0.12),
		"ground_horizon": Color(0.40, 0.24, 0.18),
		"sky_energy": 0.44,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.30,
		"cloud_drift_speed": 0.0030,
		"cloud_lit_color": Color(0.94, 0.52, 0.26),
		"cloud_shadow_color": Color(0.12, 0.19, 0.22),
		"cloud_silver_lining": 0.88,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 11.0,
		"sun_disc_color": Color(0.98, 0.54, 0.22),
		"sun_disc_intensity": 1.45,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.60, 0.28, 0.18),
		"horizon_haze_strength": 0.26,
		"ground_mist_color": Color(0.18, 0.28, 0.28),
		"heat_shimmer_strength": 0.0,
		"ambient_sky_contrib": 0.48,
		"ambient_color": Color(0.18, 0.28, 0.30),
		"ambient_energy": 0.36,
		"tonemap_exposure": 0.89,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 2.05,
		"ssao_radius": 1.38,
		"fog_enabled": true,
		"fog_color": Color(0.24, 0.30, 0.29),
		"fog_light_energy": 0.62,
		"fog_density": 0.0023,
		"fog_depth_begin": 110.0,
		"fog_depth_end": 570.0,
		"fog_aerial": 0.46,
		"sun_color": Color(0.98, 0.64, 0.34),
		"sun_energy": 0.84,
		"sun_shadow_blur": 1.30,
		"sun_shadow_bias": 0.028,
		"sun_rot_deg": Vector3(-19.0, 38.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.78,
		"glow_strength": 1.00,
		"glow_bloom": 0.30,
		"glow_hdr_threshold": 0.96,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.18,
		"adjustment_saturation": 1.22,
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1a. Drifting warm amber-rose petals swept by dynasty sunset mountain winds
	ambiance.add_follow_particles({
		"name": "GreatWallBlossomPetals",
		"amount": 220,
		"lifetime": 6.0,
		"shape": "petal",
		"mesh_size": Vector3(0.20, 0.035, 0.14),
		"additive": false,
		"emissive_boost": 1.18,
		"color_start": Color(1.0, 0.68, 0.56, 0.0),
		"color_mid": Color(0.96, 0.38, 0.26, 0.90),
		"color_end": Color(0.96, 0.62, 0.22, 0.0),
		"box_extents": Vector3(28.0, 14.0, 34.0),
		"offset": Vector3(0.0, 8.0, -10.0),
		"direction": Vector3(0.65, -0.45, 0.22),
		"spread": 38.0,
		"velocity_min": 1.4,
		"velocity_max": 3.6,
		"gravity": Vector3(0.35, -0.28, 0.10),
		"turbulence": 1.55,
		"turbulence_scale": 3.2,
		"scale_min": 0.65,
		"scale_max": 1.55,
	})

	# 1b. Rising golden temple incense embers drifting skyward
	ambiance.add_follow_particles({
		"name": "GreatWallIncenseEmbers",
		"amount": 170,
		"lifetime": 4.8,
		"shape": "sphere",
		"radius": 0.075,
		"additive": true,
		"emissive_boost": 1.5,
		"color_start": Color(1.0, 0.90, 0.45, 0.0),
		"color_mid": Color(1.0, 0.70, 0.20, 0.88),
		"color_end": Color(0.95, 0.32, 0.12, 0.0),
		"box_extents": Vector3(24.0, 12.0, 30.0),
		"offset": Vector3(0.0, 3.0, -9.0),
		"direction": Vector3(0.0, 1.0, 0.08),
		"spread": 28.0,
		"velocity_min": 0.9,
		"velocity_max": 2.4,
		"gravity": Vector3(0.0, 0.55, 0.0),
		"turbulence": 1.10,
		"turbulence_scale": 3.4,
		"scale_min": 0.55,
		"scale_max": 1.35,
	})

	# 2. Start Courtyard Gate crimson silk lantern glow (1 light)
	ambiance.add_accent_light(
		Vector3(0.0, 6.8, -4.6),
		Color(1.0, 0.30, 0.14),
		8.5,
		24.0,
		0.18,
		2.4,
		0.2,
		0.36,
		3.6
	)

	# 3. Milestone Watchtower golden beacon-fire lights (5 lights)
	var milestone_ts: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	for m_i in range(milestone_ts.size()):
		var mz := Z_START - milestone_ts[m_i] * total_length
		var msp := sample_spine(mz)
		var mcx := float(msp["x"])
		var mcy := float(msp["y"])
		ambiance.add_accent_light(
			Vector3(mcx, mcy + 6.9, mz),
			Color(1.0, 0.68, 0.24),
			10.2 + float(m_i % 2) * 1.0,
			28.0,
			0.22,
			2.8 + float(m_i) * 0.22,
			float(m_i) * 1.9,
			0.40,
			3.8
		)

	# 4. Crimson-red silk lanterns & arch beacons along the wall climb (9 lights)
	var lantern_ts: Array[float] = [0.08, 0.23, 0.40, 0.45, 0.58, 0.63, 0.76, 0.81, 0.93]
	for i in range(lantern_ts.size()):
		var z := Z_START - lantern_ts[i] * total_length
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var hw := float(sp["half_width"])
		var side := -1.0 if (i % 2 == 0) else 1.0
		var is_arch := (i == 2 or i == 5 or i == 8)
		var lx := cx if is_arch else (cx + side * (hw + 2.4))
		var ly := cy + (7.0 if is_arch else 4.2)
		var col := Color(1.0, 0.60, 0.20) if is_arch else Color(1.0, 0.26, 0.14)
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			8.8 if is_arch else 7.4,
			25.0 if is_arch else 21.0,
			0.20,
			2.3 + float(i % 4) * 0.35,
			float(i) * 1.25,
			0.34 if is_arch else 0.30,
			3.8
		)

	# 5. Summit Sky Dragon Temple beacons (2 lights -> 17 total)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 6.8, -14.5),
		Color(1.0, 0.52, 0.18),
		12.5,
		32.0,
		0.20,
		2.5,
		0.8,
		0.46,
		4.0
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 14.5, -20.5),
		Color(1.0, 0.76, 0.28),
		13.5,
		34.0,
		0.16,
		2.0,
		2.2,
		0.52,
		4.2
	)

	# 6. Warm crimson-gold rim light so the player stands out cleanly against the jade-slate shadows
	ambiance.add_player_rim_light(Color(0.98, 0.62, 0.32), 2.2, 14.0, Vector3(2.2, 3.6, 2.8))


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 2.4) * 23.0 + cos(t * TAU * 0.85) * 12.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.16), 0.68)


func _add_imperial_lantern(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	lantern_mat: Material,
	gold_mat: Material
) -> void:
	# Ornate ribbed imperial silk lantern (upper ribbed dome + lower inverted dome + golden torus rims)
	add_ornate_dome(parent, pos, radius, radius * 1.12, lantern_mat, 10, "emissive")
	var bot_dome := add_ornate_dome(parent, pos, radius, radius * 1.12, lantern_mat, 10, "emissive")
	bot_dome.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	add_torus(parent, pos, radius * 0.98, radius * 0.09, gold_mat, Vector3.ZERO, "metal")
	add_torus(parent, pos + Vector3(0.0, radius * 1.02, 0.0), radius * 0.48, radius * 0.12, gold_mat, Vector3.ZERO, "metal")
	add_torus(parent, pos - Vector3(0.0, radius * 1.02, 0.0), radius * 0.44, radius * 0.12, gold_mat, Vector3.ZERO, "metal")


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "MasterBaoVisual"

	var fur_white := make_mat(Color(0.96, 0.95, 0.91), 0.82, 0.0)
	var fur_black := make_mat(Color(0.11, 0.11, 0.13), 0.78, 0.02)
	var sash_red := make_mat(Color(0.82, 0.14, 0.12), 0.52, 0.05)
	var bamboo_mat := make_mat(Color(0.76, 0.62, 0.34), 0.74, 0.04)
	var gold_mat := make_mat(Color(0.95, 0.76, 0.24), 0.30, 0.68, Color(0.95, 0.72, 0.18), 0.25)
	var jade_glow := 0.55 + 0.18 * float(milestone_idx)
	var jade_mat := make_mat(Color(0.22, 0.82, 0.56), 0.26, 0.18, Color(0.18, 0.88, 0.58), jade_glow)
	var lantern_energy := 1.65 + 0.22 * float(milestone_idx)
	var lantern_mat := make_mat(Color(0.98, 0.22, 0.12), 0.35, 0.0, Color(1.0, 0.36, 0.12), lantern_energy)
	var eye_glint := make_mat(Color(1.0, 0.98, 0.92), 0.18, 0.0, Color(0.95, 0.95, 0.90), 0.45)

	# 1-2. Stubby black panda feet resting cleanly at y = 0
	add_sphere(root, Vector3(-0.24, 0.16, 0.08), 0.20, fur_black, Vector3(0.95, 0.78, 1.25))
	add_sphere(root, Vector3(0.24, 0.16, 0.08), 0.20, fur_black, Vector3(0.95, 0.78, 1.25))

	# 3. Round fluffy white panda belly & torso
	add_sphere(root, Vector3(0.0, 0.78, 0.0), 0.54, fur_white, Vector3(1.06, 1.08, 0.96))

	# 4. Iconic black panda shoulder band
	add_sphere(root, Vector3(0.0, 1.15, 0.0), 0.46, fur_black, Vector3(1.16, 0.44, 0.98))

	# 5-6. Traditional crimson martial-arts torus belt with carved jade buckle & beveled hanging sash
	add_torus(root, Vector3(0.0, 0.66, 0.0), 0.52, 0.095, sash_red, Vector3.ZERO, "fabric")
	add_beveled_box(root, Vector3(0.0, 0.66, 0.55), Vector3(0.22, 0.22, 0.10), jade_mat, Vector3.ZERO, 0.035, "stone")
	add_beveled_box(root, Vector3(-0.14, 0.44, 0.52), Vector3(0.11, 0.36, 0.06), sash_red, Vector3(8.0, 0.0, 10.0), 0.02, "fabric")

	# 7-8. Left kung-fu balance arm & right lantern-bearing arm
	add_capsule(root, Vector3(-0.56, 0.98, 0.12), 0.14, 0.58, fur_black, Vector3(24.0, 0.0, 38.0))
	add_capsule(root, Vector3(0.54, 1.18, 0.18), 0.14, 0.62, fur_black, Vector3(-34.0, 0.0, -32.0))

	# 9-11. Adorable round panda head, snout & button nose facing +Z
	add_sphere(root, Vector3(0.0, 1.66, 0.03), 0.42, fur_white, Vector3(1.04, 0.96, 1.0))
	add_sphere(root, Vector3(0.0, 1.56, 0.38), 0.15, fur_white, Vector3(1.15, 0.85, 0.92))
	add_sphere(root, Vector3(0.0, 1.61, 0.48), 0.065, fur_black, Vector3(1.2, 0.82, 0.85))

	# 12-15. Iconic black panda eye patches & sparkling eyes
	add_sphere(root, Vector3(-0.16, 1.71, 0.34), 0.11, fur_black, Vector3(0.92, 1.15, 0.58))
	add_sphere(root, Vector3(0.16, 1.71, 0.34), 0.11, fur_black, Vector3(0.92, 1.15, 0.58))
	add_sphere(root, Vector3(-0.15, 1.73, 0.40), 0.035, eye_glint)
	add_sphere(root, Vector3(0.15, 1.73, 0.40), 0.035, eye_glint)

	# 16-17. Round black panda ears peeking beneath the bamboo hat
	add_sphere(root, Vector3(-0.33, 1.97, 0.01), 0.13, fur_black)
	add_sphere(root, Vector3(0.33, 1.97, 0.01), 0.13, fur_black)

	# 18-19. Wide ribbed woven bamboo hat (ornate dome + woven rim + jade/gold finial)
	add_ornate_dome(root, Vector3(0.0, 1.98, 0.02), 0.94, 0.38, bamboo_mat, 16, "wood")
	var rim_mat := gold_mat if milestone_idx >= 6 else bamboo_mat
	add_torus(root, Vector3(0.0, 2.00, 0.02), 0.92, 0.045, rim_mat, Vector3.ZERO, "wood")
	var finial_mat := gold_mat if milestone_idx >= 6 else jade_mat
	add_sphere(root, Vector3(0.0, 2.40, 0.02), 0.095, finial_mat)

	# 20-22. Fluted bamboo staff + curved dragon-horn hook + ornate ribbed red lantern
	add_fluted_column(root, Vector3(0.68, 1.48, 0.24), 0.04, 1.58, bamboo_mat, 8, Vector3(6.0, 0.0, -5.0), "wood")
	add_horn(root, Vector3(0.66, 2.20, 0.28), 0.045, 0.36, gold_mat, 0.48, Vector3(0.0, 90.0, -78.0), "metal")
	_add_imperial_lantern(root, Vector3(0.92, 1.96, 0.28), 0.19, lantern_mat, gold_mat)

	if milestone_idx >= 6:
		# Grandmaster summit accent: twin golden dragon-crest horns crowning Master Bao's hat
		add_horn(root, Vector3(-0.22, 2.28, 0.08), 0.055, 0.34, gold_mat, 0.44, Vector3(0.0, 90.0, 24.0), "metal")
		add_horn(root, Vector3(0.22, 2.28, 0.08), 0.055, 0.34, gold_mat, 0.44, Vector3(0.0, -90.0, -24.0), "metal")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var landmark := Node3D.new()
	landmark.name = "GreatWallWatchtower_%d" % milestone_idx
	landmark.position = pos
	parent.add_child(landmark)

	var stone_mat := make_mat(Color(0.52, 0.49, 0.43), 0.90, 0.02)
	var stone_dark := make_mat(Color(0.38, 0.36, 0.32), 0.92, 0.02)
	var crimson_mat := make_mat(Color(0.74, 0.13, 0.11), 0.42, 0.08)
	var roof_jade := make_mat(Color(0.17, 0.46, 0.36), 0.46, 0.14)
	var gold_mat := make_mat(Color(0.94, 0.75, 0.24), 0.28, 0.72, Color(0.94, 0.72, 0.18), 0.22)
	var jade_glow_mat := make_mat(Color(0.24, 0.86, 0.58), 0.24, 0.16, Color(0.20, 0.92, 0.60), 0.95)
	var lantern_mat := make_mat(Color(0.98, 0.24, 0.12), 0.32, 0.0, Color(1.0, 0.36, 0.12), 1.8)

	# Keep playable road center unobstructed (pillars >= path_half_width + 1.65 = 7.85m, beams >= 7.5m high)
	var tower_x := path_half_width + 2.7
	var inner_pillar_x := path_half_width + 1.65

	# Left & right beveled ashlar stone watchtower bastions flanking the terrace (grounded via sample_surface_y!)
	for side_i in [-1, 1]:
		var sx := float(side_i) * tower_x
		var px := float(side_i) * inner_pillar_x
		var bastion_dy := sample_surface_y(pos.x + sx, pos.z) - pos.y
		var b_bot := minf(-1.8, bastion_dy - 1.5)
		var b_top := 3.4
		# Deep beveled ashlar stone bastion base anchored into mountainside
		add_beveled_box(landmark, Vector3(sx, (b_bot + b_top) * 0.5, 0.0), Vector3(3.4, b_top - b_bot, 4.4), stone_mat, Vector3.ZERO, 0.16, "stone")
		add_beveled_box(landmark, Vector3(sx, 3.5, 0.0), Vector3(3.75, 0.48, 4.75), stone_dark, Vector3.ZERO, 0.10, "stone")

		# Beveled ashlar crenelations on top of each stone bastion
		for mz in [-1.6, 0.0, 1.6]:
			add_beveled_box(landmark, Vector3(sx + float(side_i) * 1.45, 4.1, mz), Vector3(0.58, 0.82, 0.88), stone_mat, Vector3.ZERO, 0.08, "stone")

		# Twin fluted crimson lacquered ceremonial paifang pillars with carved stone plinths & gold collars
		add_fluted_column(landmark, Vector3(px, 4.2, -0.85), 0.38, 8.4, crimson_mat, 12, Vector3.ZERO, "wood")
		add_fluted_column(landmark, Vector3(px, 4.2, 0.85), 0.38, 8.4, crimson_mat, 12, Vector3.ZERO, "wood")
		for pz: float in [-0.85, 0.85]:
			var p_dy := sample_surface_y(pos.x + px, pos.z + pz) - pos.y
			var p_bot := minf(-0.2, p_dy - 1.0)
			var p_top := 0.78
			add_beveled_box(landmark, Vector3(px, (p_bot + p_top) * 0.5, pz), Vector3(1.18, p_top - p_bot, 1.18), stone_dark, Vector3.ZERO, 0.12, "stone")
			add_torus(landmark, Vector3(px, 0.86, pz), 0.46, 0.08, gold_mat, Vector3.ZERO, "metal")
			add_torus(landmark, Vector3(px, 7.55, pz), 0.44, 0.075, gold_mat, Vector3.ZERO, "metal")

		# Outer watchtower turret fluted corner posts
		add_fluted_column(landmark, Vector3(sx + float(side_i) * 0.8, 5.6, -1.2), 0.26, 4.2, crimson_mat, 10, Vector3.ZERO, "wood")
		add_fluted_column(landmark, Vector3(sx + float(side_i) * 0.8, 5.6, 1.2), 0.26, 4.2, crimson_mat, 10, Vector3.ZERO, "wood")

		# Hanging ornate ribbed imperial lanterns outside the playable lane
		var lx := float(side_i) * (path_half_width + 1.15)
		add_cylinder(landmark, Vector3(lx, 7.22, 0.0), 0.03, 0.03, 0.72, gold_mat)
		_add_imperial_lantern(landmark, Vector3(lx, 6.58, 0.0), 0.40, lantern_mat, gold_mat)

	# Overhead crimson & gold curved paifang archway + beveled lintels (clearance y >= 7.5m!)
	var span_w := (inner_pillar_x * 2.0) + 2.6
	add_curved_arch(landmark, Vector3(0.0, 6.65, 0.0), inner_pillar_x * 2.0, 1.35, 0.48, 1.75, crimson_mat, Vector3.ZERO, "wood")
	add_beveled_box(landmark, Vector3(0.0, 7.95, 0.0), Vector3(span_w, 0.72, 2.2), crimson_mat, Vector3.ZERO, 0.09, "wood")
	add_beveled_box(landmark, Vector3(0.0, 8.52, 0.0), Vector3(span_w + 1.0, 0.36, 2.5), gold_mat, Vector3.ZERO, 0.06, "metal")

	# Central glowing jade imperial plaque
	add_beveled_box(landmark, Vector3(0.0, 8.22, 1.18), Vector3(3.4, 1.1, 0.24), gold_mat, Vector3.ZERO, 0.05, "metal")
	add_beveled_box(landmark, Vector3(0.0, 8.22, 1.26), Vector3(2.9, 0.74, 0.18), jade_glow_mat, Vector3.ZERO, 0.04, "emissive")

	# Two-tier sweeping curved-eave imperial watchtower pavilion crowning the arch
	add_curved_eave(landmark, Vector3(0.0, 8.75, 0.0), span_w + 4.4, 4.6, 1.85, roof_jade, 0.78, Vector3.ZERO, "roof")
	add_horn(landmark, Vector3(-span_w * 0.5 - 1.85, 9.52, 0.0), 0.20, 1.15, gold_mat, 0.42, Vector3(0.0, 90.0, 32.0), "metal")
	add_horn(landmark, Vector3(span_w * 0.5 + 1.85, 9.52, 0.0), 0.20, 1.15, gold_mat, 0.42, Vector3(0.0, -90.0, -32.0), "metal")

	# Tier 2 upper watchtower pavilion chamber & sweeping upturned imperial roof
	var upper_w := 9.2 + (1.4 if milestone_idx == 3 or milestone_idx == 5 else 0.0)
	add_beveled_box(landmark, Vector3(0.0, 10.95, 0.0), Vector3(upper_w, 1.75, 2.6), crimson_mat, Vector3.ZERO, 0.10, "wood")
	add_beveled_box(landmark, Vector3(0.0, 11.0, 1.32), Vector3(upper_w * 0.62, 0.72, 0.16), jade_glow_mat, Vector3.ZERO, 0.03, "emissive")
	add_curved_eave(landmark, Vector3(0.0, 11.75, 0.0), upper_w + 4.2, 4.4, 1.95, roof_jade, 0.72, Vector3.ZERO, "roof")
	# Imperial golden ridge beam, dragon-tail ridge finials & jade dragon pearl spire
	add_beveled_box(landmark, Vector3(0.0, 13.72, 0.0), Vector3(upper_w * 0.48, 0.32, 0.42), gold_mat, Vector3.ZERO, 0.06, "metal")
	add_horn(landmark, Vector3(-upper_w * 0.26, 13.85, 0.0), 0.18, 1.05, gold_mat, 0.44, Vector3(0.0, 90.0, 22.0), "metal")
	add_horn(landmark, Vector3(upper_w * 0.26, 13.85, 0.0), 0.18, 1.05, gold_mat, 0.44, Vector3(0.0, -90.0, -22.0), "metal")
	add_torus(landmark, Vector3(0.0, 14.25, 0.0), 0.56, 0.085, gold_mat, Vector3(90.0, 0.0, 0.0), "metal")
	add_sphere(landmark, Vector3(0.0, 14.25, 0.0), 0.40, jade_glow_mat)


func _populate_level_scenery(parent: Node3D) -> void:
	# Dense grounded mountain stones & bamboo/pine tufts across the Great Wall ridges!
	scatter_grounded_details(parent, {
		"seed": 606,
		"rock_count": 160,
		"tuft_count": 190,
		"rock_color": Color(0.52, 0.50, 0.46),
		"tuft_color": Color(0.22, 0.44, 0.24),
	})

	# Shared materials created ONCE for crisp 240 FPS performance across the entire 620m climb
	var stone_wall := make_mat(Color(0.53, 0.50, 0.44), 0.90, 0.02)
	var stone_cap := make_mat(Color(0.41, 0.39, 0.34), 0.92, 0.02)
	var crimson_wood := make_mat(Color(0.73, 0.14, 0.12), 0.48, 0.06)
	var dark_timber := make_mat(Color(0.32, 0.21, 0.14), 0.82, 0.02)
	var roof_jade := make_mat(Color(0.17, 0.47, 0.36), 0.46, 0.14)
	var gold_trim := make_mat(Color(0.94, 0.76, 0.25), 0.30, 0.68, Color(0.94, 0.72, 0.20), 0.20)
	var lantern_glow := make_mat(Color(0.98, 0.22, 0.12), 0.32, 0.0, Color(1.0, 0.38, 0.14), 1.85)
	var pine_trunk := make_mat(Color(0.34, 0.24, 0.17), 0.88, 0.0)
	var pine_foliage_a := make_mat(Color(0.13, 0.35, 0.24), 0.85, 0.0)
	var pine_foliage_b := make_mat(Color(0.18, 0.44, 0.29), 0.82, 0.0)
	var karst_rock_near := make_mat(Color(0.24, 0.38, 0.33), 0.90, 0.02)
	var karst_rock_far := make_mat(Color(0.29, 0.45, 0.42), 0.92, 0.0)
	var karst_cap := make_mat(Color(0.18, 0.42, 0.30), 0.88, 0.0)
	var jade_temple_glow := make_mat(Color(0.22, 0.86, 0.58), 0.22, 0.20, Color(0.18, 0.92, 0.62), 1.25)

	# 1. Welcoming Start Courtyard Battlement Gate at StartPad entrance
	_build_start_gate(parent, stone_wall, crimson_wood, roof_jade, gold_trim, lantern_glow)

	# 2. Main 620m scenic climb clusters (~33 evenly spaced clusters)
	var milestone_ts_check: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	var cluster_idx: int = 0
	var z_cur: float = -24.0
	var z_end: float = -total_length + 10.0

	while z_cur >= z_end:
		var sp := sample_spine(z_cur)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))
		var t_prog := float(sp["progress"])

		var near_milestone := false
		for mt in milestone_ts_check:
			if absf(t_prog - mt) < 0.028:
				near_milestone = true
				break

		var in_void_scenery := false
		for vg in _void_gaps:
			if z_cur <= float(vg["z_start"]) + 3.5 and z_cur >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		# A. Beveled ashlar crenelated stone parapet battlements along BOTH road edges (grounded via sample_surface_y!)
		if not in_void_scenery:
			var wall_offset := path_half_width + 2.45
			for side_i in [-1, 1]:
				var wx := cx + float(side_i) * wall_offset
				var wall_gy := sample_surface_y(wx, z_cur)
				var wall_bot := minf(cy - 1.85, wall_gy - 1.5)
				var wall_top := cy + 0.75
				# Sloped beveled ashlar parapet wall anchored deep into the mountain shoulder
				add_beveled_box(parent, Vector3(wx, (wall_bot + wall_top) * 0.5, z_cur), Vector3(1.18, wall_top - wall_bot, 17.6), stone_wall, Vector3(slope_deg, 0.0, 0.0), 0.10, "stone")
				add_beveled_box(parent, Vector3(wx, cy + 0.80, z_cur), Vector3(1.34, 0.26, 17.7), stone_cap, Vector3(slope_deg, 0.0, 0.0), 0.06, "stone")
				# Beveled ashlar merlons along the battlement top
				for m_off: float in [-6.0, -2.0, 2.0, 6.0]:
					var mz := z_cur + m_off
					var msp := sample_spine(mz)
					var mx := float(msp["x"]) + float(side_i) * wall_offset
					var my := float(msp["y"]) + 1.24
					add_beveled_box(parent, Vector3(mx, my, mz), Vector3(1.12, 0.74, 1.85), stone_wall, Vector3.ZERO, 0.09, "stone")

		# B. Ornate ribbed red hanging lanterns on fluted timber posts & curved brackets (grounded via sample_surface_y!)
		if not near_milestone and not in_void_scenery:
			var lantern_sides: Array = [-1, 1] if (cluster_idx % 2 == 0) else [1 if (cluster_idx % 4 == 1) else -1]
			for side_i in lantern_sides:
				var s_f := float(side_i)
				var post_x := cx + s_f * (path_half_width + 2.85)
				var post_gy := sample_surface_y(post_x, z_cur)
				var post_bot := minf(cy - 0.2, post_gy - 0.8)
				var post_top := cy + 4.6
				add_fluted_column(parent, Vector3(post_x, (post_bot + post_top) * 0.5, z_cur), 0.14, post_top - post_bot, dark_timber, 8, Vector3.ZERO, "wood")
				# Curved crimson dragon-horn bracket arm extending slightly toward wall edge (stays >= path_half_width + 2.23)
				add_horn(parent, Vector3(post_x, cy + 4.35, z_cur), 0.085, 0.92, crimson_wood, 0.34, Vector3(0.0, -s_f * 90.0, s_f * 76.0), "wood")
				var lan_x := post_x - s_f * 0.62
				add_cylinder(parent, Vector3(lan_x, cy + 4.18, z_cur), 0.025, 0.025, 0.48, gold_trim)
				_add_imperial_lantern(parent, Vector3(lan_x, cy + 3.66, z_cur), 0.32, lantern_glow, gold_trim)

		# C. Windswept mountain pines clinging to the jade ridges on both sides (grounded via sample_surface_y!)
		if not in_void_scenery:
			for side_i in [-1, 1]:
				var s_f := float(side_i)
				var seed_v := float(cluster_idx * 7 + (11 if side_i > 0 else 3))
				var pine_dist := path_half_width + 6.8 + fmod(absf(sin(seed_v) * 19.0), 10.5)
				var pine_x := cx + s_f * pine_dist
				var pine_z := z_cur + s_f * 3.2
				var pine_y := sample_surface_y(pine_x, pine_z) - 0.35
				var pine_scale := 0.85 + fmod(absf(cos(seed_v * 1.7)), 0.75)
				var lean_deg := s_f * (8.0 + fmod(seed_v * 3.1, 11.0))
				_add_mountain_pine(parent, Vector3(pine_x, pine_y, pine_z), pine_scale, lean_deg, pine_trunk, pine_foliage_a, pine_foliage_b)

		# D. Terraced pagoda guard-towers perched on alternating flanks (grounded via sample_surface_y!)
		if not near_milestone and not in_void_scenery and cluster_idx % 3 == 1:
			var tower_side := 1.0 if (cluster_idx % 6 < 3) else -1.0
			var gt_x := cx + tower_side * (path_half_width + 12.0)
			var gt_y := sample_surface_y(gt_x, z_cur) - 0.5
			_add_flanking_pagoda_tower(parent, Vector3(gt_x, gt_y, z_cur), stone_wall, crimson_wood, roof_jade, gold_trim, lantern_glow)

		# E. Overhead ceremonial crimson paifang arches between milestones (clearance >= 7.8m!)
		if not near_milestone and not in_void_scenery and cluster_idx > 1 and cluster_idx % 6 == 0:
			_add_ceremonial_paifang(parent, Vector3(cx, cy, z_cur), stone_cap, crimson_wood, roof_jade, gold_trim, lantern_glow)

		# F. Soaring misty karst mountain peaks rising dramatically from the valleys
		if cluster_idx % 2 == 0:
			var k_side := 1.0 if (cluster_idx % 4 == 0) else -1.0
			var k_dist := path_half_width + 38.0 + fmod(float(cluster_idx) * 17.3, 42.0)
			var k_h := 58.0 + fmod(float(cluster_idx) * 23.7, 74.0)
			var k_r := 10.5 + fmod(float(cluster_idx) * 6.9, 11.0)
			var k_pos := Vector3(cx + k_side * k_dist, cy - 34.0 + k_h * 0.28, z_cur - 10.0)
			_add_karst_spire(parent, k_pos, k_r, k_h, karst_rock_near if k_dist < 60.0 else karst_rock_far, karst_cap)

		cluster_idx += 1
		z_cur -= 18.0

	# 3. Grand distant karst mountain horizon ring behind the summit
	var summit_anchor := _summit_pos
	for v_idx in range(8):
		var angle := lerpf(-1.15, 1.15, float(v_idx) / 7.0)
		var dist := 78.0 + (24.0 if v_idx % 2 == 0 else 0.0)
		var vx := summit_anchor.x + sin(angle) * dist
		var vz := summit_anchor.z - cos(angle) * dist - 14.0
		var vh := 88.0 + float((v_idx * 19) % 52)
		var vr := 15.0 + float((v_idx * 7) % 10)
		_add_karst_spire(parent, Vector3(vx, summit_anchor.y - 24.0 + vh * 0.25, vz), vr, vh, karst_rock_far, karst_cap)

	# 4. Glowing Jade Dragon Summit Temple framing the SummitPad
	_build_summit_jade_temple(parent, summit_anchor, stone_wall, crimson_wood, roof_jade, gold_trim, jade_temple_glow, lantern_glow)


func _build_start_gate(
	parent: Node3D,
	stone_mat: Material,
	crimson_mat: Material,
	roof_mat: Material,
	gold_mat: Material,
	lantern_mat: Material
) -> void:
	var gate := Node3D.new()
	gate.name = "StartGreatWallGate"
	gate.position = Vector3(0.0, 0.0, -4.6)
	parent.add_child(gate)

	var px := path_half_width + 2.4
	for side_i in [-1, 1]:
		var s_f := float(side_i)
		var base_gy := sample_surface_y(s_f * px, -4.6)
		var p_bot := minf(-0.2, base_gy - 1.2)
		var p_top := 3.0
		add_beveled_box(gate, Vector3(s_f * px, (p_bot + p_top) * 0.5, 0.0), Vector3(2.3, p_top - p_bot, 2.5), stone_mat, Vector3.ZERO, 0.14, "stone")
		add_fluted_column(gate, Vector3(s_f * px, 4.4, 0.0), 0.38, 7.2, crimson_mat, 12, Vector3.ZERO, "wood")
		add_torus(gate, Vector3(s_f * px, 3.05, 0.0), 0.48, 0.08, gold_mat, Vector3.ZERO, "metal")
		_add_imperial_lantern(gate, Vector3(s_f * (px - 0.95), 6.85, 0.0), 0.36, lantern_mat, gold_mat)

	var span := px * 2.0 + 2.6
	add_curved_arch(gate, Vector3(0.0, 6.75, 0.0), px * 2.0, 1.3, 0.45, 1.25, crimson_mat, Vector3.ZERO, "wood")
	add_beveled_box(gate, Vector3(0.0, 7.95, 0.0), Vector3(span, 0.65, 1.4), crimson_mat, Vector3.ZERO, 0.08, "wood")
	add_beveled_box(gate, Vector3(0.0, 8.48, 0.0), Vector3(span + 1.2, 0.32, 1.8), gold_mat, Vector3.ZERO, 0.05, "metal")
	add_curved_eave(gate, Vector3(0.0, 8.65, 0.0), span + 3.6, 3.6, 1.75, roof_mat, 0.72, Vector3.ZERO, "roof")
	add_horn(gate, Vector3(-span * 0.5 - 1.4, 9.35, 0.0), 0.16, 0.95, gold_mat, 0.42, Vector3(0.0, 90.0, 30.0), "metal")
	add_horn(gate, Vector3(span * 0.5 + 1.4, 9.35, 0.0), 0.16, 0.95, gold_mat, 0.42, Vector3(0.0, -90.0, -30.0), "metal")


func _add_ceremonial_paifang(
	parent: Node3D,
	pos: Vector3,
	stone_mat: Material,
	crimson_mat: Material,
	roof_mat: Material,
	gold_mat: Material,
	lantern_mat: Material
) -> void:
	var arch := Node3D.new()
	arch.position = pos
	parent.add_child(arch)

	var px := path_half_width + 2.75
	for side_i in [-1, 1]:
		var s_f := float(side_i)
		var p_dy := sample_surface_y(pos.x + s_f * px, pos.z) - pos.y
		var b_bot := minf(-0.35, p_dy - 1.2)
		var b_top := 1.25
		add_beveled_box(arch, Vector3(s_f * px, (b_bot + b_top) * 0.5, 0.0), Vector3(1.55, b_top - b_bot, 1.55), stone_mat, Vector3.ZERO, 0.12, "stone")
		add_fluted_column(arch, Vector3(s_f * px, 4.2, 0.0), 0.36, 8.2, crimson_mat, 12, Vector3.ZERO, "wood")
		add_torus(arch, Vector3(s_f * px, 1.32, 0.0), 0.45, 0.08, gold_mat, Vector3.ZERO, "metal")
		# Ornate ribbed lanterns suspended high at y = 7.20m (clear of road)
		_add_imperial_lantern(arch, Vector3(s_f * (px - 1.15), 7.20, 0.0), 0.34, lantern_mat, gold_mat)

	var span := px * 2.0 + 2.2
	add_curved_arch(arch, Vector3(0.0, 6.95, 0.0), px * 2.0, 1.35, 0.42, 1.05, crimson_mat, Vector3.ZERO, "wood")
	add_beveled_box(arch, Vector3(0.0, 8.22, 0.0), Vector3(span, 0.62, 1.15), crimson_mat, Vector3.ZERO, 0.08, "wood")
	add_beveled_box(arch, Vector3(0.0, 8.72, 0.0), Vector3(span + 0.9, 0.28, 1.45), gold_mat, Vector3.ZERO, 0.05, "metal")
	add_curved_eave(arch, Vector3(0.0, 8.85, 0.0), span + 3.4, 3.2, 1.65, roof_mat, 0.70, Vector3.ZERO, "roof")
	add_horn(arch, Vector3(-span * 0.5 - 1.35, 9.52, 0.0), 0.15, 0.90, gold_mat, 0.40, Vector3(0.0, 90.0, 28.0), "metal")
	add_horn(arch, Vector3(span * 0.5 + 1.35, 9.52, 0.0), 0.15, 0.90, gold_mat, 0.40, Vector3(0.0, -90.0, -28.0), "metal")


func _add_mountain_pine(
	parent: Node3D,
	pos: Vector3,
	sc: float,
	lean_deg: float,
	trunk_mat: Material,
	leaf_a: Material,
	leaf_b: Material
) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.rotation_degrees = Vector3(0.0, lean_deg * 4.0, lean_deg)
	parent.add_child(tree)

	var seed_v := int(absf(pos.x * 3.1 + pos.z * 1.7)) % 9
	add_fluted_column(tree, Vector3(0.0, 2.4 * sc, 0.0), 0.34 * sc, 5.2 * sc, trunk_mat, 8, Vector3.ZERO, "wood")
	add_sculpted_canopy(tree, Vector3(0.45 * sc, 4.15 * sc, 0.2 * sc), 1.95 * sc, leaf_a, seed_v + 1, Vector3(1.28, 0.42, 1.12), "foliage")
	add_sculpted_canopy(tree, Vector3(-0.35 * sc, 5.05 * sc, -0.25 * sc), 1.58 * sc, leaf_b, seed_v + 3, Vector3(1.22, 0.44, 1.06), "foliage")
	add_sculpted_canopy(tree, Vector3(0.15 * sc, 5.82 * sc, 0.05 * sc), 1.18 * sc, leaf_a, seed_v + 5, Vector3(1.16, 0.46, 1.02), "foliage")


func _add_flanking_pagoda_tower(
	parent: Node3D,
	pos: Vector3,
	stone_mat: Material,
	crimson_mat: Material,
	roof_mat: Material,
	gold_mat: Material,
	lantern_mat: Material
) -> void:
	var tower := Node3D.new()
	tower.position = pos
	parent.add_child(tower)

	# Beveled ashlar stone foundation (extended deeply into hillside so steep lateral slopes never expose a gap)
	add_beveled_box(tower, Vector3(0.0, 1.9, 0.0), Vector3(6.6, 9.0, 6.6), stone_mat, Vector3.ZERO, 0.22, "stone")
	add_beveled_box(tower, Vector3(0.0, 6.6, 0.0), Vector3(7.2, 0.55, 7.2), stone_mat, Vector3.ZERO, 0.12, "stone")

	# Tier 1 crimson pavilion with fluted corner columns & sweeping curved-eave pagoda roof
	add_beveled_box(tower, Vector3(0.0, 8.6, 0.0), Vector3(5.0, 3.6, 5.0), crimson_mat, Vector3.ZERO, 0.12, "wood")
	for cx_off: float in [-2.4, 2.4]:
		for cz_off: float in [-2.4, 2.4]:
			add_fluted_column(tower, Vector3(cx_off, 8.6, cz_off), 0.24, 3.8, crimson_mat, 10, Vector3.ZERO, "wood")
	add_curved_eave(tower, Vector3(0.0, 10.45, 0.0), 8.8, 8.8, 2.05, roof_mat, 0.78, Vector3.ZERO, "roof")

	# Tier 2 upper lookout pavilion & sweeping curved-eave roof + ornate golden finial dome
	add_beveled_box(tower, Vector3(0.0, 13.1, 0.0), Vector3(3.5, 2.5, 3.5), crimson_mat, Vector3.ZERO, 0.10, "wood")
	add_curved_eave(tower, Vector3(0.0, 14.3, 0.0), 6.6, 6.6, 2.15, roof_mat, 0.72, Vector3.ZERO, "roof")
	add_ornate_dome(tower, Vector3(0.0, 16.35, 0.0), 0.55, 0.68, gold_mat, 10, "metal")
	add_horn(tower, Vector3(0.0, 16.95, 0.0), 0.14, 1.1, gold_mat, 0.06, Vector3.ZERO, "metal")

	# Ornate ribbed corner beacon lanterns
	_add_imperial_lantern(tower, Vector3(3.1, 10.1, 3.1), 0.36, lantern_mat, gold_mat)
	_add_imperial_lantern(tower, Vector3(-3.1, 10.1, 3.1), 0.36, lantern_mat, gold_mat)


func _add_karst_spire(
	parent: Node3D,
	pos: Vector3,
	base_r: float,
	height: float,
	rock_mat: Material,
	cap_mat: Material
) -> void:
	var spire := Node3D.new()
	spire.position = pos
	parent.add_child(spire)

	# Sculpted towering Guilin-style karst limestone peak with organic emerald moss canopy cap
	var seed_v := int(absf(pos.x * 0.7 + pos.z * 0.5)) % 11
	add_sculpted_rock(spire, Vector3(0.0, 0.0, 0.0), base_r, rock_mat, seed_v + 1, Vector3(0.88, height / maxf(1.0, base_r * 2.0), 0.88), Vector3.ZERO, "rock")
	add_sculpted_canopy(spire, Vector3(0.0, height * 0.44, 0.0), base_r * 0.52, cap_mat, seed_v + 2, Vector3(1.08, 1.18, 1.08), "foliage")
	add_sculpted_rock(spire, Vector3(base_r * 0.58, -height * 0.16, base_r * 0.24), base_r * 0.62, rock_mat, seed_v + 4, Vector3(0.85, (height * 0.68) / maxf(1.0, base_r * 1.24), 0.85), Vector3.ZERO, "rock")
	add_sculpted_canopy(spire, Vector3(base_r * 0.58, height * 0.16, base_r * 0.24), base_r * 0.36, cap_mat, seed_v + 5, Vector3(1.05, 1.15, 1.05), "foliage")


func _build_summit_jade_temple(
	parent: Node3D,
	summit_pos: Vector3,
	stone_mat: Material,
	crimson_mat: Material,
	roof_mat: Material,
	gold_mat: Material,
	jade_glow_mat: Material,
	lantern_mat: Material
) -> void:
	# Grand 3-tier Glowing Jade Dragon Temple standing majestically just behind the SummitPad
	var temple := Node3D.new()
	temple.name = "SkyDragonJadeTemple"
	temple.position = summit_pos + Vector3(0.0, 0.0, -21.0)
	parent.add_child(temple)

	# Stepped beveled ashlar Imperial Stone Dais (extended deep downward so rear cliffside never floats)
	add_beveled_box(temple, Vector3(0.0, -5.5, 0.0), Vector3(22.4, 12.6, 14.4), stone_mat, Vector3.ZERO, 0.28, "stone")
	add_beveled_box(temple, Vector3(0.0, 1.2, 0.0), Vector3(18.4, 1.25, 11.8), stone_mat, Vector3.ZERO, 0.18, "stone")

	# Tier 1 Crimson Sanctuary Hall with fluted colonnade, curved entrance arch & sweeping curved-eave roof
	add_beveled_box(temple, Vector3(0.0, 4.4, 0.0), Vector3(13.6, 5.4, 8.8), crimson_mat, Vector3.ZERO, 0.16, "wood")
	add_curved_arch(temple, Vector3(0.0, 1.8, 4.65), 6.2, 4.2, 0.62, 0.72, gold_mat, Vector3.ZERO, "metal")
	add_beveled_box(temple, Vector3(0.0, 4.2, 4.52), Vector3(5.2, 3.6, 0.24), jade_glow_mat, Vector3.ZERO, 0.06, "emissive")
	for px_off: float in [-6.4, -3.4, 3.4, 6.4]:
		add_fluted_column(temple, Vector3(px_off, 4.5, 4.9), 0.36, 5.6, crimson_mat, 12, Vector3.ZERO, "wood")
		add_torus(temple, Vector3(px_off, 1.9, 4.9), 0.44, 0.08, gold_mat, Vector3.ZERO, "metal")
	add_curved_eave(temple, Vector3(0.0, 7.15, 0.0), 21.8, 14.8, 2.75, roof_mat, 1.10, Vector3.ZERO, "roof")
	add_horn(temple, Vector3(-9.8, 8.2, 6.4), 0.24, 1.5, gold_mat, 0.44, Vector3(0.0, 90.0, 32.0), "metal")
	add_horn(temple, Vector3(9.8, 8.2, 6.4), 0.24, 1.5, gold_mat, 0.44, Vector3(0.0, -90.0, -32.0), "metal")

	# Tier 2 Jade Dragon Sanctum & sweeping curved-eave roof
	add_beveled_box(temple, Vector3(0.0, 11.1, 0.0), Vector3(10.0, 3.8, 6.6), crimson_mat, Vector3.ZERO, 0.14, "wood")
	add_beveled_box(temple, Vector3(0.0, 11.1, 3.42), Vector3(4.2, 2.2, 0.22), jade_glow_mat, Vector3.ZERO, 0.05, "emissive")
	add_curved_eave(temple, Vector3(0.0, 12.95, 0.0), 16.4, 11.4, 2.45, roof_mat, 0.92, Vector3.ZERO, "roof")

	# Tier 3 Celestial Spire, sweeping curved-eave roof, ornate golden dome & Floating Jade Dragon Pearl
	add_beveled_box(temple, Vector3(0.0, 16.4, 0.0), Vector3(6.2, 2.8, 4.6), crimson_mat, Vector3.ZERO, 0.12, "wood")
	add_curved_eave(temple, Vector3(0.0, 17.7, 0.0), 11.4, 8.8, 2.45, roof_mat, 0.85, Vector3.ZERO, "roof")
	add_beveled_box(temple, Vector3(0.0, 20.15, 0.0), Vector3(4.4, 0.42, 0.52), gold_mat, Vector3.ZERO, 0.07, "metal")
	add_horn(temple, Vector3(-2.3, 20.3, 0.0), 0.20, 1.35, gold_mat, 0.46, Vector3(0.0, 90.0, 24.0), "metal")
	add_horn(temple, Vector3(2.3, 20.3, 0.0), 0.20, 1.35, gold_mat, 0.46, Vector3(0.0, -90.0, -24.0), "metal")
	add_ornate_dome(temple, Vector3(0.0, 20.35, 0.0), 1.15, 1.35, gold_mat, 12, "metal")
	add_torus(temple, Vector3(0.0, 23.3, 0.0), 1.55, 0.14, gold_mat, Vector3(25.0, 0.0, 18.0), "metal")
	add_sphere(temple, Vector3(0.0, 23.3, 0.0), 1.05, jade_glow_mat)

	# Twin flanking glowing jade dragon guardian pillars along the sides of the SummitPad
	for side_i in [-1, 1]:
		var s_f := float(side_i)
		var gx := s_f * (path_half_width + 3.4)
		var g_dy := sample_surface_y(summit_pos.x + gx, summit_pos.z - 9.0) - summit_pos.y
		var g_bot := minf(-4.5, g_dy - 1.5)
		var g_top := 2.7
		add_beveled_box(temple, Vector3(gx, (g_bot + g_top) * 0.5, 12.0), Vector3(2.3, g_top - g_bot, 2.3), stone_mat, Vector3.ZERO, 0.15, "stone")
		add_fluted_column(temple, Vector3(gx, 5.2, 12.0), 0.50, 6.0, crimson_mat, 12, Vector3.ZERO, "wood")
		# Stylized jade dragon orb + golden torus crest & dragon horns atop each summit guardian pillar
		add_torus(temple, Vector3(gx, 8.05, 12.0), 0.68, 0.14, gold_mat, Vector3.ZERO, "metal")
		add_horn(temple, Vector3(gx - 0.52, 8.15, 12.0), 0.16, 1.35, gold_mat, 0.45, Vector3(0.0, 90.0, 22.0), "metal")
		add_horn(temple, Vector3(gx + 0.52, 8.15, 12.0), 0.16, 1.35, gold_mat, 0.45, Vector3(0.0, -90.0, -22.0), "metal")
		add_sphere(temple, Vector3(gx, 8.85, 12.0), 0.85, jade_glow_mat)
		# Temple porch ornate hanging lanterns
		_add_imperial_lantern(temple, Vector3(s_f * 7.8, 6.4, 5.6), 0.50, lantern_mat, gold_mat)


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
		var mag := float((step >> 1) + 1) * 2.2
		cand = _nudge_z_outside_chasms(clampf(target_z + dir * mag, z_min, z_max), 6.0)
	return cand


func _populate_level_hazards(parent: Node3D) -> void:
	# Shared materials for Great Wall monsters & imperial obstacles
	var jade_mat := make_mat(Color(0.14, 0.62, 0.40), 0.34, 0.16, Color(0.10, 0.45, 0.28), 0.25)
	var amber_eye_mat := make_mat(Color(1.0, 0.72, 0.12), 0.20, 0.0, Color(1.0, 0.66, 0.08), 2.4)
	var gold_mat := make_mat(Color(0.94, 0.76, 0.24), 0.28, 0.74, Color(0.94, 0.70, 0.18), 0.22)
	var clay_mat := make_mat(Color(0.64, 0.43, 0.30), 0.86, 0.04)
	var armor_mat := make_mat(Color(0.36, 0.30, 0.26), 0.68, 0.22)
	var crimson_mat := make_mat(Color(0.78, 0.12, 0.10), 0.38, 0.08)
	var bronze_mat := make_mat(Color(0.72, 0.56, 0.26), 0.34, 0.72)
	var stone_mat := make_mat(Color(0.48, 0.46, 0.42), 0.90, 0.02)
	var parchment_mat := make_mat(Color(0.90, 0.84, 0.68), 0.76, 0.02)
	var wood_dark_mat := make_mat(Color(0.30, 0.18, 0.11), 0.80, 0.04)

	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6006

	# 0. Fortress rampart set pieces + Adult-Early carved void/cliff platformer challenges!
	_build_fortress_set_pieces(stone_mat, crimson_mat, gold_mat, jade_mat, clay_mat, armor_mat, bronze_mat, wood_dark_mat)
	_build_great_wall_platformer_challenges(parent)

	# 1. 18 Jade Foo-Pups (biters progressively denser toward the summit)
	var foo_ts := progressive_ts(18, 0.05, 0.94, 1.65, 6011)
	for i in range(foo_ts.size()):
		var tz := _nudge_z_outside_chasms(Z_START - foo_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.35, x_max)
		spawn_themed_biter(tz, x_off, _create_jade_foo_pup_visual(jade_mat, gold_mat, amber_eye_mat), {
			"name": "Jade Foo-Pup",
			"patrol_radius": 4.0,
			"move_speed": 4.0 + float(i % 3) * 0.18,
			"detect_radius": 8.0,
			"latch_duration": 1.8,
			"cooldown": 2.5,
			"tug_force": 36.0,
			"hit_radius": 0.95,
		})

	# 2. 9 Terracotta Warrior Guards (patrols progressively denser toward the summit)
	var warrior_ts := progressive_ts(9, 0.16, 0.94, 1.85, 6022)
	for i in range(warrior_ts.size()):
		var tz := _nudge_z_outside_chasms(Z_START - warrior_ts[i] * total_length, 6.0)
		var side := 1.0 if (i % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(tz, x_off, _create_terracotta_warrior_visual(clay_mat, armor_mat, crimson_mat, bronze_mat, wood_dark_mat), {
			"name": "Terracotta Warrior",
			"patrol_radius": 4.3,
			"move_speed": 2.7 + float(i % 3) * 0.15,
			"knockback_impulse": 20.0,
			"hit_radius": 1.45,
			"cooldown": 2.3,
		})

	var placed_obstacle_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

	# 3. 11 Sweeping Red-Lacquer Gate Bars (SWEEPER_BAR, kind = 0)
	var gate_ts := progressive_ts(11, 0.07, 0.93, 1.7, 6033)
	for i in range(gate_ts.size()):
		var tz := _resolve_spaced_z(Z_START - gate_ts[i] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(tz)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(0.2, x_max * 0.42)
		spawn_themed_obstacle(tz, x_off, _create_lacquer_gate_bar_visual(stone_mat, crimson_mat, gold_mat), {
			"kind": 0,
			"speed": 1.55 + float(i % 3) * 0.18,
			"knock_impulse": 17.5,
			"zone_radius": 3.0,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obstacle_anchors.append({"z": tz, "x": x_off})

	# 4. 11 Rolling War-Drum Crossers (MOVING_CROSSER, kind = 1)
	var drum_ts := progressive_ts(11, 0.07, 0.93, 1.7, 6044)
	for i in range(drum_ts.size()):
		var tz := _resolve_spaced_z(Z_START - drum_ts[i] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(tz)
		var side := 1.0 if (i % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(0.0, x_max * 0.25)
		spawn_themed_obstacle(tz, x_off, _create_war_drum_crosser_visual(crimson_mat, parchment_mat, gold_mat, wood_dark_mat), {
			"kind": 1,
			"speed": 1.75 + float(i % 3) * 0.18,
			"travel_span": 4.2,
			"knock_impulse": 19.0,
			"zone_radius": 2.3,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obstacle_anchors.append({"z": tz, "x": x_off})

	# 5. Pair 4 extra Jade Foo-Pups guarding upper obstacles (t > 0.6)
	var guard_count := 0
	for idx in range(upper_obstacle_anchors.size()):
		if idx % 3 != 0 or guard_count >= 4:
			continue
		var anchor: Dictionary = upper_obstacle_anchors[idx]
		var gz := _nudge_z_outside_chasms(float(anchor["z"]) + (2.6 if (guard_count % 2 == 0) else -2.6), 6.0)
		var gx := -signf(float(anchor["x"]) if absf(float(anchor["x"])) > 0.1 else 1.0) * rng.randf_range(x_max * 0.55, x_max)
		spawn_themed_biter(gz, gx, _create_jade_foo_pup_visual(jade_mat, gold_mat, amber_eye_mat), {
			"name": "Jade Foo-Pup",
			"patrol_radius": 3.8,
			"move_speed": 4.2,
			"detect_radius": 8.4,
			"latch_duration": 1.85,
			"cooldown": 2.3,
			"tug_force": 37.0,
			"hit_radius": 0.95,
		})
		guard_count += 1


func _create_jade_foo_pup_visual(jade_mat: Material, gold_mat: Material, amber_eye_mat: Material) -> Node3D:
	var root := Node3D.new()
	# Stocky sculpted guardian lion paws resting on y = 0
	for sx: float in [-0.26, 0.26]:
		for sz: float in [-0.28, 0.28]:
			add_fluted_column(root, Vector3(sx, 0.18, sz), 0.11, 0.36, jade_mat, 8, Vector3.ZERO, "stone")
	# Compact emerald-jade lion torso & curved golden imperial tail
	add_sphere(root, Vector3(0.0, 0.46, 0.0), 0.36, jade_mat, Vector3(0.95, 0.88, 1.25))
	add_horn(root, Vector3(0.0, 0.46, -0.34), 0.11, 0.48, gold_mat, 0.52, Vector3(-28.0, 0.0, 0.0), "metal")
	# Lion head, sculpted curly golden mane ruff & beveled fierce snout facing +Z
	add_sculpted_canopy(root, Vector3(0.0, 0.64, 0.32), 0.36, gold_mat, 6, Vector3(1.12, 1.05, 0.78), "metal")
	add_sphere(root, Vector3(0.0, 0.66, 0.46), 0.26, jade_mat)
	add_beveled_box(root, Vector3(0.0, 0.58, 0.68), Vector3(0.28, 0.18, 0.22), jade_mat, Vector3.ZERO, 0.04, "stone")
	# Glowing amber eyes & curved sculpted ears
	add_sphere(root, Vector3(-0.12, 0.72, 0.67), 0.075, amber_eye_mat)
	add_sphere(root, Vector3(0.12, 0.72, 0.67), 0.075, amber_eye_mat)
	add_horn(root, Vector3(-0.20, 0.84, 0.42), 0.065, 0.22, jade_mat, 0.28, Vector3(0.0, 0.0, 16.0), "stone")
	add_horn(root, Vector3(0.20, 0.84, 0.42), 0.065, 0.22, jade_mat, 0.28, Vector3(0.0, 0.0, -16.0), "stone")
	return root


func _create_terracotta_warrior_visual(
	clay_mat: Material,
	armor_mat: Material,
	crimson_mat: Material,
	bronze_mat: Material,
	wood_dark_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Grounded beveled armored boots & greaves
	add_beveled_box(root, Vector3(-0.24, 0.46, 0.0), Vector3(0.29, 0.92, 0.33), clay_mat, Vector3.ZERO, 0.05, "stone")
	add_beveled_box(root, Vector3(0.24, 0.46, 0.0), Vector3(0.29, 0.92, 0.33), clay_mat, Vector3.ZERO, 0.05, "stone")
	# Layered beveled terracotta lamellar armor torso & crimson torus waist belt
	add_beveled_box(root, Vector3(0.0, 1.38, 0.0), Vector3(0.92, 1.02, 0.56), armor_mat, Vector3.ZERO, 0.08, "stone")
	add_torus(root, Vector3(0.0, 1.02, 0.0), 0.46, 0.095, crimson_mat, Vector3.ZERO, "fabric")
	# Pauldrons & armored arms
	add_ornate_dome(root, Vector3(-0.56, 1.62, 0.0), 0.25, 0.22, armor_mat, 8, "stone")
	add_ornate_dome(root, Vector3(0.56, 1.62, 0.0), 0.25, 0.22, armor_mat, 8, "stone")
	add_capsule(root, Vector3(-0.56, 1.30, 0.08), 0.14, 0.68, clay_mat, Vector3(14.0, 0.0, 8.0))
	add_capsule(root, Vector3(0.56, 1.36, 0.22), 0.14, 0.68, clay_mat, Vector3(-38.0, 0.0, -8.0))
	# Sculpted terracotta head, ribbed helmet cap & brow ridge
	add_sphere(root, Vector3(0.0, 2.16, 0.02), 0.30, clay_mat, Vector3(0.95, 1.08, 0.98))
	add_ornate_dome(root, Vector3(0.0, 2.34, -0.02), 0.24, 0.24, armor_mat, 8, "stone")
	add_beveled_box(root, Vector3(0.0, 2.22, 0.28), Vector3(0.32, 0.07, 0.06), armor_mat, Vector3.ZERO, 0.015, "stone")
	# Imperial bronze spear / curved halberd held upright & forward
	add_fluted_column(root, Vector3(0.68, 1.55, 0.42), 0.044, 2.95, wood_dark_mat, 8, Vector3(16.0, 0.0, 0.0), "wood")
	add_horn(root, Vector3(0.68, 2.78, 0.76), 0.09, 0.68, bronze_mat, 0.24, Vector3(16.0, 0.0, 0.0), "metal")
	add_torus(root, Vector3(0.68, 2.66, 0.72), 0.12, 0.045, crimson_mat, Vector3(16.0, 0.0, 0.0), "fabric")
	return root


func _create_lacquer_gate_bar_visual(stone_mat: Material, crimson_mat: Material, gold_mat: Material) -> Node3D:
	var root := Node3D.new()
	# Ornate grounded fluted stone & gold pivot pedestal
	add_fluted_column(root, Vector3(0.0, 0.48, 0.0), 0.56, 1.0, stone_mat, 10, Vector3.ZERO, "stone")
	add_torus(root, Vector3(0.0, 0.96, 0.0), 0.52, 0.10, gold_mat, Vector3.ZERO, "metal")
	add_fluted_column(root, Vector3(0.0, 1.12, 0.0), 0.34, 0.42, gold_mat, 10, Vector3.ZERO, "metal")
	add_ornate_dome(root, Vector3(0.0, 1.32, 0.0), 0.30, 0.34, crimson_mat, 10, "wood")
	# Long sweeping fluted crimson-lacquer imperial gate bar with gold torus bands
	add_fluted_column(root, Vector3(0.0, 1.15, 0.0), 0.18, 8.6, crimson_mat, 10, Vector3(0.0, 0.0, 90.0), "wood")
	for gx: float in [-4.1, -2.1, 2.1, 4.1]:
		add_torus(root, Vector3(gx, 1.15, 0.0), 0.22, 0.065, gold_mat, Vector3(0.0, 0.0, 90.0), "metal")
		add_beveled_box(root, Vector3(gx, 0.80, 0.0), Vector3(0.14, 0.42, 0.14), crimson_mat, Vector3.ZERO, 0.03, "wood")
	return root


func _create_war_drum_crosser_visual(
	crimson_mat: Material,
	parchment_mat: Material,
	gold_mat: Material,
	wood_dark_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Rolling wooden carriage wheels with gold hub rims grounded at y = 0
	for wx: float in [-0.72, 0.72]:
		for wz: float in [-0.72, 0.72]:
			add_torus(root, Vector3(wx, 0.34, wz), 0.28, 0.085, wood_dark_mat, Vector3(90.0, 0.0, 0.0), "wood")
			add_cylinder(root, Vector3(wx, 0.34, wz), 0.14, 0.14, 0.22, gold_mat, Vector3(90.0, 0.0, 0.0))
	add_beveled_box(root, Vector3(0.0, 0.56, 0.0), Vector3(1.78, 0.26, 1.58), wood_dark_mat, Vector3.ZERO, 0.05, "wood")
	# Massive imperial fluted crimson war-drum with parchment drumheads & gold torus rim hoops
	add_fluted_column(root, Vector3(0.0, 1.55, 0.0), 0.92, 1.55, crimson_mat, 16, Vector3(0.0, 0.0, 90.0), "wood")
	add_cylinder(root, Vector3(0.0, 1.55, 0.0), 0.84, 0.84, 1.62, parchment_mat, Vector3(0.0, 0.0, 90.0))
	add_torus(root, Vector3(-0.74, 1.55, 0.0), 0.93, 0.08, gold_mat, Vector3(0.0, 0.0, 90.0), "metal")
	add_torus(root, Vector3(0.74, 1.55, 0.0), 0.93, 0.08, gold_mat, Vector3(0.0, 0.0, 90.0), "metal")
	return root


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


func _build_great_wall_platformer_challenges(parent: Node3D) -> void:
	## All 7 Adult-Early Great Wall platformer set-pieces are built directly into
	## the 2 REAL sheer vertical cliff steps (t=0.21, t=0.73) and 4 TRUE carved void
	## gaps (t=0.365..0.3916, 0.540..0.5666, 0.635..0.6568, 0.785..0.8116) plus an
	## overhead swinging temple pendulum on solid ground (t=0.895).
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.21, +6.4m) — Jade-Banner Vertical Elevator!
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
	place_plat_sign.call(cs1_bot_z + 4.5, -1.0, "SHEER FORTRESS WALL!\nRIDE THE JADE-BANNER ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("great_wall", elev_deck_size),
		{
			"name": "GreatWallJadeElevator",
			"speed": 2.0,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.365..0.3916, ~16.5m) — 2-Deck Lateral Stone-Battlement Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.365 * total_length
	var vg1_z_end := Z_START - 0.3916 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "BROKEN BATTLEMENT CHASM!\nLEAP ACROSS THE STONE SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("great_wall", shut_size),
		{
			"name": "GreatWallBattlementShuttle_1",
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
		PlatformThemeFactory.make_deck_visual("great_wall", shut_size),
		{
			"name": "GreatWallBattlementShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.540..0.5666, ~16.5m) — 2 Living Imperial Dragon NPC Carriers!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.540 * total_length
	var vg2_z_end := Z_START - 0.5666 * total_length
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var carrier_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg2_z_start + 5.2, -1.0, "DRAGON GORGE ABYSS!\nRIDE THE IMPERIAL CARRIER DECKS ACROSS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg2_z_start, vg2_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg2_y_start, vg2_y_end, frac) + 0.12, cz),
			2.8,
			carrier_deck,
			PlatformThemeFactory.make_npc_carrier_visual("great_wall", carrier_deck),
			{
				"name": "GreatWallDragonCarrier_%d" % (c_i + 1),
				"speed": 1.50,
				"pause_sec": 0.78,
				"phase": 0.0 if c_i == 0 else 4.5,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 4. VOID GAP 3 (t = 0.635..0.6568, ~13.5m) — Spinning Lacquer-Log Roller!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.635 * total_length
	var vg3_z_end := Z_START - 0.6568 * total_length
	var vg3_mid_z := (vg3_z_start + vg3_z_end) * 0.5
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var vg3_mid_sp := sample_spine(vg3_mid_z)
	var rol_r := 1.40
	var rol_len := maxf(13.8, (vg3_z_start - vg3_z_end) + 0.8)
	var rol_y := (vg3_y_start + vg3_y_end) * 0.5 - rol_r * 0.45
	place_plat_sign.call(vg3_z_start + 5.0, 1.0, "SPINNING LACQUER-LOG BRIDGE!\nCOUNTER-STEER THE SPIN OVER THE CHASM!")

	register_moving_platform(MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(float(vg3_mid_sp["x"]), rol_y, vg3_mid_z),
		rol_r,
		rol_len,
		PlatformThemeFactory.make_roller_visual("great_wall", rol_r, rol_len, true),
		{
			"name": "GreatWallLacquerLogRoller",
			"spin_speed": 1.25,
			"along_z": true,
			"push_strength": 0.64,
		}
	))

	# -------------------------------------------------------------------------
	# 5. SHEER CLIFF STEP 2 (t = 0.73, +6.6m) — Vertical Ferris-Wheel Orbiter + Backup Spring-Pad!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.73 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_top_z := cs2_z - 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_top_sp := sample_spine(cs2_top_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	var cs2_top_y := float(cs2_top_sp["y"])
	var wheel_deck := Vector3(4.8, 0.55, 4.4)
	var wheel_center_y := (cs2_bot_y + cs2_top_y) * 0.5 + 0.35
	place_plat_sign.call(cs2_bot_z + 4.8, -1.0, "TOWERING CLOUD WALL!\nRIDE THE FERRIS WHEEL UP (OR SPRING RIGHT)!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(cs2_x - 1.1, wheel_center_y, cs2_z + 1.2),
		4.2,
		4,
		wheel_deck,
		func() -> Node3D: return PlatformThemeFactory.make_deck_visual("great_wall", wheel_deck),
		{
			"name": "GreatWallFerrisWheel",
			"vertical_wheel": true,
			"wheel_plane_yz": true,
			"speed": 0.62,
		}
	))

	register_moving_platform(MovingPlatformKit.spawn_spring_pad(
		_hazards_root,
		Vector3(cs2_x + 3.4, cs2_bot_y + 0.24, cs2_bot_z - 0.4),
		2.1,
		Vector3(0.0, 22.0, -11.5),
		PlatformThemeFactory.make_spring_pad_visual("great_wall", 2.1),
		{
			"name": "GreatWallBackupSpringPad",
			"callout": "DRAGON SPRING LAUNCH!",
			"cooldown": 0.55,
		}
	))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.785..0.8116, ~16.5m) — 3-Tile Crumbling Battlement Sprint!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.785 * total_length
	var vg4_z_end := Z_START - 0.8116 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var crumble_size := Vector3(5.0, 0.55, 4.6)
	var crumble_fracs: Array[float] = [0.22, 0.50, 0.78]
	var crumble_x_offs: Array[float] = [-0.8, 0.8, -0.3]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "CRUMBLING BATTLEMENT CHASM!\nSPRINT ACROSS BEFORE THE STONES DROP!")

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
			PlatformThemeFactory.make_deck_visual("great_wall", crumble_size),
			{
				"name": "GreatWallCrumblingTile_%d" % (c_idx + 1),
				"crumble_delay": 2.0,
				"reform_delay": 3.5,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID GROUND PENDULUM (t = 0.895) — Overhead Swinging Temple Pendulum!
	# -------------------------------------------------------------------------
	var pend_z := _nudge_z_outside_chasms(Z_START - 0.895 * total_length, 6.0)
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 4.9
	var pend_bob_r := 1.05
	place_plat_sign.call(pend_z + 5.8, -1.0, "IMPERIAL TEMPLE PENDULUM!\nTIME YOUR DASH PAST THE SWINGING CENSER!")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pend_y + pend_arm + 1.45, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("great_wall", pend_arm, pend_bob_r),
		{
			"name": "GreatWallTemplePendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 48.0,
			"speed": 1.65,
			"knock_speed": 13.5,
		}
	))


func _build_fortress_set_pieces(
	stone_mat: Material,
	crimson_mat: Material,
	gold_mat: Material,
	jade_mat: Material,
	clay_mat: Material,
	armor_mat: Material,
	bronze_mat: Material,
	wood_dark_mat: Material
) -> void:
	# 1. Two Themed Cracked Fortress Gates preceded by glowing ED Pill pickups + signs
	var fortress_gates: Array[Dictionary] = [
		{
			"pill_t": 0.255,
			"wall_t": 0.276,
			"sign_side": 1.0,
			"sign_text": "CRACKED FORTRESS GATE AHEAD!\nPOP THE ED PILL & SMASH THE WALL!",
			"wall_col": Color(0.50, 0.47, 0.42),
			"crack_col": Color(0.24, 0.90, 0.58),
			"height": 4.1,
		},
		{
			"pill_t": 0.586,
			"wall_t": 0.605,
			"sign_side": -1.0,
			"sign_text": "IMPERIAL GATE ROADBLOCK!\nPOP THE ED PILL & BREACH THE RAMPART!",
			"wall_col": Color(0.68, 0.20, 0.16),
			"crack_col": Color(1.0, 0.78, 0.22),
			"height": 4.2,
		},
	]
	for gate_cfg in fortress_gates:
		var wall_z: float = _nudge_z_outside_chasms(Z_START - float(gate_cfg["wall_t"]) * total_length, 6.0)
		var pill_z: float = _nudge_z_outside_chasms(wall_z + 12.0, 6.0)
		if pill_z <= wall_z + 4.0:
			pill_z = _nudge_z_outside_chasms(wall_z + 24.0, 6.0)
		spawn_ed_pill(pill_z, 0.0)
		var pill_sp: Dictionary = sample_spine(pill_z)
		var sign_side: float = float(gate_cfg["sign_side"])
		var sx: float = float(pill_sp["x"]) + sign_side * (float(pill_sp["half_width"]) - 1.15)
		var sign_z: float = _nudge_z_outside_chasms(pill_z + 1.5, 6.0)
		spawn_sign(
			_course_root,
			Vector3(sx, sample_surface_y(sx, sign_z), sign_z),
			str(gate_cfg["sign_text"]),
			-sign_side * 18.0
		)

		var wall_sp: Dictionary = sample_spine(wall_z)
		var wall_x: float = float(wall_sp["x"])
		var wall_y: float = sample_surface_y(wall_x, wall_z)
		var wall_w: float = float(wall_sp["half_width"]) * 1.85
		var gate_wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wall_x, wall_y, wall_z),
			wall_w,
			float(gate_cfg["height"]),
			gate_cfg["wall_col"] as Color,
			gate_cfg["crack_col"] as Color,
			_player_node
		)
		if is_instance_valid(gate_wall):
			_terrain_toys.append(gate_wall)

	# 2. Tight Battlement Squeeze (t = 0.452, cleanly after Void Gap 1) preceded by glowing Wank It pickup + funny sign
	var squeeze_z: float = _nudge_z_outside_chasms(Z_START - 0.452 * total_length, 6.0)
	var wank_z: float = _nudge_z_outside_chasms(squeeze_z + 14.0, 6.0)
	if wank_z <= squeeze_z + 4.0:
		wank_z = _nudge_z_outside_chasms(squeeze_z + 25.0, 6.0)
	spawn_wank_it(wank_z, 0.0)
	var wank_sp: Dictionary = sample_spine(wank_z)
	var wank_sign_x: float = float(wank_sp["x"]) + (float(wank_sp["half_width"]) - 1.15)
	var wank_sign_z: float = _nudge_z_outside_chasms(wank_z + 1.5, 6.0)
	spawn_sign(
		_course_root,
		Vector3(wank_sign_x, sample_surface_y(wank_sign_x, wank_sign_z), wank_sign_z),
		"NARROW BATTLEMENT SQUEEZE!\nGRAB 'WANK IT' TO SHRINK & SLIP THROUGH!",
		-18.0
	)
	_build_battlement_squeeze(squeeze_z, stone_mat, crimson_mat, gold_mat, jade_mat)

	# 3. Escalating Upper Watchtower Sweeper + Terracotta Patrol Gauntlets (routed cleanly outside voids & cliffs)
	var g_sign_z: float = _nudge_z_outside_chasms(Z_START - 0.695 * total_length, 6.0)
	var g_sign_sp: Dictionary = sample_spine(g_sign_z)
	var g_sign_x: float = float(g_sign_sp["x"]) - (float(g_sign_sp["half_width"]) - 1.15)
	spawn_sign(
		_course_root,
		Vector3(g_sign_x, sample_surface_y(g_sign_x, g_sign_z), g_sign_z),
		"UPPER WATCHTOWER GAUNTLET!\nDODGE SWEEPERS & TERRACOTTA GUARDS!",
		18.0
	)

	var gauntlet_tiers: Array[Dictionary] = [
		{"t": 0.705, "side": 1.0, "sweeper_spd": 1.75, "patrol_spd": 2.85, "knock": 19.0},
		{"t": 0.872, "side": -1.0, "sweeper_spd": 1.95, "patrol_spd": 3.05, "knock": 20.5},
		{"t": 0.928, "side": 1.0, "sweeper_spd": 2.15, "patrol_spd": 3.25, "knock": 22.0},
	]
	for tier in gauntlet_tiers:
		var gz: float = _nudge_z_outside_chasms(Z_START - float(tier["t"]) * total_length, 6.0)
		var s_f: float = float(tier["side"])
		spawn_themed_obstacle(gz, s_f * 0.65, _create_lacquer_gate_bar_visual(stone_mat, crimson_mat, gold_mat), {
			"kind": 0,
			"speed": float(tier["sweeper_spd"]),
			"knock_impulse": float(tier["knock"]),
			"zone_radius": 3.1,
		})
		var pz: float = _nudge_z_outside_chasms(gz - 5.2, 6.0)
		spawn_themed_patrol(pz, -s_f * 2.1, _create_terracotta_warrior_visual(clay_mat, armor_mat, crimson_mat, bronze_mat, wood_dark_mat), {
			"name": "Watchtower Guard",
			"patrol_radius": 4.2,
			"move_speed": float(tier["patrol_spd"]),
			"knockback_impulse": float(tier["knock"]) + 1.5,
			"hit_radius": 1.45,
			"cooldown": 2.1,
		})


func _build_battlement_squeeze(
	squeeze_z: float,
	stone_mat: Material,
	crimson_mat: Material,
	gold_mat: Material,
	jade_mat: Material
) -> void:
	var sp: Dictionary = sample_spine(squeeze_z)
	var cx: float = float(sp["x"])
	var hw: float = float(sp["half_width"])
	var slope_deg: float = rad_to_deg(float(sp["slope_rad"]))
	var fwd: Vector3 = sp["forward"] as Vector3
	var yaw_deg: float = rad_to_deg(atan2(-fwd.x, -fwd.z))

	# Narrow fortress rampart cheek walls leaving a tight 3.15m central gap (half_gap = 1.575m)
	var half_gap: float = 1.575
	var cheek_w: float = maxf(2.1, hw - half_gap + 0.70)
	var cheek_h: float = 3.25
	var cheek_len: float = 5.80
	var rot_v := Vector3(slope_deg, yaw_deg, 0.0)

	for side_i in [-1, 1]:
		var s_f: float = float(side_i)
		var bx: float = cx + s_f * (half_gap + cheek_w * 0.5)
		var by: float = sample_surface_y(bx, squeeze_z)
		# Solid stone bastion cheek collider
		add_box(_course_root, Vector3(bx, by + cheek_h * 0.5 - 0.15, squeeze_z), Vector3(cheek_w, cheek_h, cheek_len), stone_mat, rot_v, true)
		# Crimson cornice cap & gold trim (visual polish)
		add_box(_course_root, Vector3(bx, by + cheek_h + 0.05, squeeze_z), Vector3(cheek_w + 0.24, 0.28, cheek_len + 0.24), crimson_mat, rot_v, false)
		add_box(_course_root, Vector3(bx, by + cheek_h - 0.35, squeeze_z), Vector3(cheek_w + 0.14, 0.16, cheek_len + 0.14), gold_mat, rot_v, false)
		# Stone merlons along the top of each bastion cheek
		for mz_off: float in [-1.8, 0.0, 1.8]:
			var mz: float = squeeze_z + mz_off
			var my: float = sample_surface_y(bx, mz) + cheek_h + 0.55
			add_box(_course_root, Vector3(bx, my, mz), Vector3(cheek_w * 0.72, 0.78, 1.05), stone_mat, rot_v, false)
		# Glowing jade clearance orb on the downhill entry face
		var orb_x: float = cx + s_f * (half_gap + 0.28)
		var orb_z: float = squeeze_z + cheek_len * 0.5 + 0.10
		var orb_y: float = sample_surface_y(orb_x, orb_z) + 1.65
		add_sphere(_course_root, Vector3(orb_x, orb_y, orb_z), 0.24, jade_mat)
