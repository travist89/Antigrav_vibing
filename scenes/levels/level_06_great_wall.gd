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
					"GRAB THAT WHEELBARROW OF DESTINY, YOUNG WARRIOR!"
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
				"mascot_quote": "TRUE MASTERY IS NEVER DROPPING YOUR WHEELBARROW OF DESTINY!",
				"cheer_quotes": [
					"TRUE MASTERY IS NEVER DROPPING YOUR WHEELBARROW OF DESTINY!",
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
		"boulder_ts": [0.23, 0.41, 0.59, 0.76, 0.91],
		"slip_ts": [0.20, 0.38, 0.56, 0.74, 0.89],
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

	# 5-6. Traditional crimson martial-arts belt with jade buckle & hanging sash
	add_cylinder(root, Vector3(0.0, 0.66, 0.0), 0.56, 0.58, 0.18, sash_red)
	add_box(root, Vector3(0.0, 0.66, 0.54), Vector3(0.20, 0.20, 0.09), jade_mat)
	add_box(root, Vector3(-0.14, 0.44, 0.51), Vector3(0.11, 0.36, 0.05), sash_red, Vector3(8.0, 0.0, 10.0))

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

	# 18-19. Wide traditional bamboo conical hat & finial (golden crown on summit!)
	add_cylinder(root, Vector3(0.0, 2.15, 0.02), 0.05, 0.92, 0.36, bamboo_mat)
	var finial_mat := gold_mat if milestone_idx >= 6 else jade_mat
	add_sphere(root, Vector3(0.0, 2.36, 0.02), 0.09, finial_mat)

	# 20-22. Bamboo staff + glowing red paper lantern held aloft on the right
	add_cylinder(root, Vector3(0.68, 1.48, 0.24), 0.035, 0.04, 1.58, bamboo_mat, Vector3(6.0, 0.0, -5.0))
	add_box(root, Vector3(0.80, 2.22, 0.28), Vector3(0.34, 0.04, 0.04), bamboo_mat)
	add_sphere(root, Vector3(0.92, 1.98, 0.28), 0.20, lantern_mat, Vector3(0.92, 1.16, 0.92))
	add_cylinder(root, Vector3(0.92, 2.18, 0.28), 0.10, 0.12, 0.06, gold_mat)
	add_cylinder(root, Vector3(0.92, 1.76, 0.28), 0.11, 0.08, 0.07, gold_mat)

	if milestone_idx >= 6:
		# Grandmaster summit accent: golden trim ring crowning Master Bao's bamboo hat
		add_cylinder(root, Vector3(0.0, 2.02, 0.02), 0.92, 0.94, 0.05, gold_mat)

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

	# Left & right stone fortress watchtower bastions flanking the terrace (grounded via sample_surface_y!)
	for side_i in [-1, 1]:
		var sx := float(side_i) * tower_x
		var px := float(side_i) * inner_pillar_x
		var bastion_dy := sample_surface_y(pos.x + sx, pos.z) - pos.y
		var b_bot := minf(-1.8, bastion_dy - 1.5)
		var b_top := 3.4
		# Deep stone bastion base anchored into mountainside
		add_box(landmark, Vector3(sx, (b_bot + b_top) * 0.5, 0.0), Vector3(3.4, b_top - b_bot, 4.4), stone_mat)
		add_box(landmark, Vector3(sx, 3.5, 0.0), Vector3(3.7, 0.45, 4.7), stone_dark)

		# Crenelations on top of each stone bastion
		for mz in [-1.6, 0.0, 1.6]:
			add_box(landmark, Vector3(sx + float(side_i) * 1.45, 4.1, mz), Vector3(0.55, 0.8, 0.85), stone_mat)

		# Twin crimson lacquered ceremonial paifang pillars rising from each bastion with grounded stone plinths
		add_cylinder(landmark, Vector3(px, 4.2, -0.85), 0.34, 0.40, 8.4, crimson_mat)
		add_cylinder(landmark, Vector3(px, 4.2, 0.85), 0.34, 0.40, 8.4, crimson_mat)
		for pz: float in [-0.85, 0.85]:
			var p_dy := sample_surface_y(pos.x + px, pos.z + pz) - pos.y
			var p_bot := minf(-0.2, p_dy - 1.0)
			var p_top := 0.75
			add_cylinder(landmark, Vector3(px, (p_bot + p_top) * 0.5, pz), 0.54, 0.62, p_top - p_bot, stone_dark)

		# Outer watchtower turret corner posts
		add_cylinder(landmark, Vector3(sx + float(side_i) * 0.8, 5.6, -1.2), 0.24, 0.28, 4.2, crimson_mat)
		add_cylinder(landmark, Vector3(sx + float(side_i) * 0.8, 5.6, 1.2), 0.24, 0.28, 4.2, crimson_mat)

		# Hanging glowing crimson imperial lanterns outside the playable lane
		var lx := float(side_i) * (path_half_width + 1.15)
		add_cylinder(landmark, Vector3(lx, 7.15, 0.0), 0.03, 0.03, 0.75, gold_mat)
		add_sphere(landmark, Vector3(lx, 6.62, 0.0), 0.42, lantern_mat, Vector3(0.9, 1.18, 0.9))
		add_cylinder(landmark, Vector3(lx, 7.04, 0.0), 0.20, 0.24, 0.12, gold_mat)
		add_cylinder(landmark, Vector3(lx, 6.14, 0.0), 0.22, 0.14, 0.14, gold_mat)

	# Overhead crimson & gold paifang arch lintels (clearance y >= 7.5m!)
	var span_w := (inner_pillar_x * 2.0) + 2.6
	add_box(landmark, Vector3(0.0, 7.85, 0.0), Vector3(span_w, 0.72, 2.2), crimson_mat)
	add_box(landmark, Vector3(0.0, 8.42, 0.0), Vector3(span_w + 1.0, 0.36, 2.5), gold_mat)

	# Central glowing jade imperial plaque
	add_box(landmark, Vector3(0.0, 8.15, 1.16), Vector3(3.4, 1.1, 0.24), gold_mat)
	add_box(landmark, Vector3(0.0, 8.15, 1.24), Vector3(2.9, 0.74, 0.18), jade_glow_mat)

	# Two-tier curved-roof imperial watchtower pavilion crowning the arch
	# Tier 1 sweeping eave roof
	add_box(landmark, Vector3(0.0, 9.1, 0.0), Vector3(span_w + 2.2, 0.45, 3.6), roof_jade)
	add_prism(landmark, Vector3(0.0, 9.85, 0.0), Vector3(span_w + 1.4, 1.15, 3.3), roof_jade)
	# Upturned curved eave tips (left & right)
	add_box(landmark, Vector3(-span_w * 0.5 - 1.25, 9.48, 0.0), Vector3(1.8, 0.34, 3.5), roof_jade, Vector3(0.0, 0.0, -20.0))
	add_box(landmark, Vector3(span_w * 0.5 + 1.25, 9.48, 0.0), Vector3(1.8, 0.34, 3.5), roof_jade, Vector3(0.0, 0.0, 20.0))
	add_box(landmark, Vector3(-span_w * 0.5 - 1.9, 9.82, 0.0), Vector3(0.45, 0.35, 3.6), gold_mat, Vector3(0.0, 0.0, -24.0))
	add_box(landmark, Vector3(span_w * 0.5 + 1.9, 9.82, 0.0), Vector3(0.45, 0.35, 3.6), gold_mat, Vector3(0.0, 0.0, 24.0))

	# Tier 2 upper watchtower pavilion chamber & sweeping imperial roof
	var upper_w := 9.2 + (1.4 if milestone_idx == 3 or milestone_idx == 5 else 0.0)
	add_box(landmark, Vector3(0.0, 10.75, 0.0), Vector3(upper_w, 1.65, 2.5), crimson_mat)
	add_box(landmark, Vector3(0.0, 10.8, 1.28), Vector3(upper_w * 0.62, 0.72, 0.14), jade_glow_mat)
	add_box(landmark, Vector3(0.0, 11.78, 0.0), Vector3(upper_w + 2.4, 0.42, 3.5), roof_jade)
	add_prism(landmark, Vector3(0.0, 12.6, 0.0), Vector3(upper_w + 1.8, 1.3, 3.2), roof_jade)
	add_box(landmark, Vector3(-upper_w * 0.5 - 1.35, 12.14, 0.0), Vector3(1.5, 0.3, 3.4), roof_jade, Vector3(0.0, 0.0, -22.0))
	add_box(landmark, Vector3(upper_w * 0.5 + 1.35, 12.14, 0.0), Vector3(1.5, 0.3, 3.4), roof_jade, Vector3(0.0, 0.0, 22.0))
	# Imperial golden ridge beam & jade dragon pearl spire
	add_box(landmark, Vector3(0.0, 13.32, 0.0), Vector3(upper_w * 0.72, 0.32, 0.42), gold_mat)
	add_sphere(landmark, Vector3(0.0, 13.85, 0.0), 0.44, jade_glow_mat)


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
	var z_cur: float = -12.0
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

		# A. Crenelated stone parapet battlements along BOTH road edges (grounded via sample_surface_y!)
		var wall_offset := path_half_width + 2.45
		for side_i in [-1, 1]:
			var wx := cx + float(side_i) * wall_offset
			var wall_gy := sample_surface_y(wx, z_cur)
			var wall_bot := minf(cy - 1.85, wall_gy - 1.5)
			var wall_top := cy + 0.75
			# Sloped stone parapet wall anchored deep into the mountain shoulder
			add_box(parent, Vector3(wx, (wall_bot + wall_top) * 0.5, z_cur), Vector3(1.15, wall_top - wall_bot, 17.6), stone_wall, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, Vector3(wx, cy + 0.80, z_cur), Vector3(1.30, 0.24, 17.7), stone_cap, Vector3(slope_deg, 0.0, 0.0))
			# Crenelated merlons along the battlement top
			for m_off: float in [-6.0, -2.0, 2.0, 6.0]:
				var mz := z_cur + m_off
				var msp := sample_spine(mz)
				var mx := float(msp["x"]) + float(side_i) * wall_offset
				var my := float(msp["y"]) + 1.24
				add_box(parent, Vector3(mx, my, mz), Vector3(1.1, 0.72, 1.85), stone_wall)

		# B. Glowing red hanging lanterns on curved wooden posts (grounded via sample_surface_y!)
		if not near_milestone:
			var lantern_sides: Array = [-1, 1] if (cluster_idx % 2 == 0) else [1 if (cluster_idx % 4 == 1) else -1]
			for side_i in lantern_sides:
				var s_f := float(side_i)
				var post_x := cx + s_f * (path_half_width + 2.85)
				var post_gy := sample_surface_y(post_x, z_cur)
				var post_bot := minf(cy - 0.2, post_gy - 0.8)
				var post_top := cy + 4.6
				add_cylinder(parent, Vector3(post_x, (post_bot + post_top) * 0.5, z_cur), 0.11, 0.15, post_top - post_bot, dark_timber)
				# Curved wooden bracket arm extending slightly toward the wall edge (stays >= path_half_width + 2.23)
				add_box(parent, Vector3(post_x - s_f * 0.45, cy + 4.45, z_cur), Vector3(1.15, 0.12, 0.12), crimson_wood, Vector3(0.0, 0.0, s_f * 14.0))
				var lan_x := post_x - s_f * 0.62
				add_cylinder(parent, Vector3(lan_x, cy + 4.15, z_cur), 0.025, 0.025, 0.55, gold_trim)
				add_sphere(parent, Vector3(lan_x, cy + 3.68, z_cur), 0.34, lantern_glow, Vector3(0.92, 1.18, 0.92))
				add_cylinder(parent, Vector3(lan_x, cy + 4.02, z_cur), 0.16, 0.19, 0.09, gold_trim)
				add_cylinder(parent, Vector3(lan_x, cy + 3.30, z_cur), 0.17, 0.11, 0.10, gold_trim)

		# C. Windswept mountain pines clinging to the jade ridges on both sides (grounded via sample_surface_y!)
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
		if not near_milestone and cluster_idx % 3 == 1:
			var tower_side := 1.0 if (cluster_idx % 6 < 3) else -1.0
			var gt_x := cx + tower_side * (path_half_width + 12.0)
			var gt_y := sample_surface_y(gt_x, z_cur) - 0.5
			_add_flanking_pagoda_tower(parent, Vector3(gt_x, gt_y, z_cur), stone_wall, crimson_wood, roof_jade, gold_trim, lantern_glow)

		# E. Overhead ceremonial crimson paifang arches between milestones (clearance >= 7.8m!)
		if not near_milestone and cluster_idx > 1 and cluster_idx % 6 == 0:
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
		add_box(gate, Vector3(s_f * px, 1.4, 0.0), Vector3(2.2, 3.2, 2.4), stone_mat)
		add_cylinder(gate, Vector3(s_f * px, 4.4, 0.0), 0.34, 0.42, 7.2, crimson_mat)
		add_sphere(gate, Vector3(s_f * (px - 0.9), 6.95, 0.0), 0.38, lantern_mat, Vector3(0.92, 1.18, 0.92))

	var span := px * 2.0 + 2.6
	add_box(gate, Vector3(0.0, 7.85, 0.0), Vector3(span, 0.65, 1.4), crimson_mat)
	add_box(gate, Vector3(0.0, 8.38, 0.0), Vector3(span + 1.2, 0.32, 1.8), gold_mat)
	add_prism(gate, Vector3(0.0, 9.25, 0.0), Vector3(span + 2.2, 1.45, 2.5), roof_mat)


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
		add_box(arch, Vector3(s_f * px, (b_bot + b_top) * 0.5, 0.0), Vector3(1.5, b_top - b_bot, 1.5), stone_mat)
		add_cylinder(arch, Vector3(s_f * px, 4.2, 0.0), 0.32, 0.38, 8.2, crimson_mat)
		# Lanterns suspended high at y = 7.25m (clear of road)
		add_sphere(arch, Vector3(s_f * (px - 1.15), 7.25, 0.0), 0.36, lantern_mat, Vector3(0.92, 1.18, 0.92))

	var span := px * 2.0 + 2.2
	add_box(arch, Vector3(0.0, 8.15, 0.0), Vector3(span, 0.62, 1.15), crimson_mat)
	add_box(arch, Vector3(0.0, 8.68, 0.0), Vector3(span + 0.9, 0.28, 1.45), gold_mat)
	add_prism(arch, Vector3(0.0, 9.48, 0.0), Vector3(span + 1.9, 1.32, 2.2), roof_mat)
	add_box(arch, Vector3(-span * 0.5 - 1.0, 9.18, 0.0), Vector3(1.3, 0.26, 2.1), roof_mat, Vector3(0.0, 0.0, -20.0))
	add_box(arch, Vector3(span * 0.5 + 1.0, 9.18, 0.0), Vector3(1.3, 0.26, 2.1), roof_mat, Vector3(0.0, 0.0, 20.0))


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

	add_cylinder(tree, Vector3(0.0, 2.4 * sc, 0.0), 0.24 * sc, 0.42 * sc, 5.2 * sc, trunk_mat)
	add_sphere(tree, Vector3(0.45 * sc, 4.2 * sc, 0.2 * sc), 1.9 * sc, leaf_a, Vector3(1.25, 0.42, 1.1))
	add_sphere(tree, Vector3(-0.35 * sc, 5.1 * sc, -0.25 * sc), 1.55 * sc, leaf_b, Vector3(1.2, 0.44, 1.05))
	add_sphere(tree, Vector3(0.15 * sc, 5.85 * sc, 0.05 * sc), 1.15 * sc, leaf_a, Vector3(1.15, 0.46, 1.0))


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

	# Terraced stone foundation (extended deeply into hillside so steep lateral slopes never expose a gap)
	add_box(tower, Vector3(0.0, 1.9, 0.0), Vector3(6.6, 9.0, 6.6), stone_mat)
	add_box(tower, Vector3(0.0, 6.6, 0.0), Vector3(7.1, 0.5, 7.1), stone_mat)

	# Tier 1 crimson pavilion
	add_box(tower, Vector3(0.0, 8.6, 0.0), Vector3(5.2, 3.6, 5.2), crimson_mat)
	add_box(tower, Vector3(0.0, 10.65, 0.0), Vector3(7.6, 0.45, 7.6), roof_mat)
	add_cylinder(tower, Vector3(0.0, 11.6, 0.0), 2.4, 5.3, 1.6, roof_mat)

	# Tier 2 upper lookout pavilion
	add_box(tower, Vector3(0.0, 13.1, 0.0), Vector3(3.6, 2.6, 3.6), crimson_mat)
	add_cylinder(tower, Vector3(0.0, 15.1, 0.0), 0.35, 3.8, 1.9, roof_mat)
	add_cylinder(tower, Vector3(0.0, 16.5, 0.0), 0.14, 0.24, 1.4, gold_mat)

	# Glowing corner beacon lanterns
	add_sphere(tower, Vector3(2.9, 10.1, 2.9), 0.38, lantern_mat, Vector3(0.92, 1.15, 0.92))
	add_sphere(tower, Vector3(-2.9, 10.1, 2.9), 0.38, lantern_mat, Vector3(0.92, 1.15, 0.92))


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

	# Tall tapered Guilin-style karst limestone peak with emerald moss cap
	add_cylinder(spire, Vector3(0.0, 0.0, 0.0), base_r * 0.42, base_r, height, rock_mat)
	add_sphere(spire, Vector3(0.0, height * 0.48, 0.0), base_r * 0.48, cap_mat, Vector3(1.0, 1.35, 1.0))
	add_cylinder(spire, Vector3(base_r * 0.58, -height * 0.16, base_r * 0.24), base_r * 0.28, base_r * 0.65, height * 0.68, rock_mat)
	add_sphere(spire, Vector3(base_r * 0.58, height * 0.18, base_r * 0.24), base_r * 0.32, cap_mat, Vector3(1.0, 1.25, 1.0))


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

	# Stepped Imperial Stone Dais (extended deep downward so rear cliffside never floats)
	add_box(temple, Vector3(0.0, -5.5, 0.0), Vector3(22.0, 12.6, 14.0), stone_mat)
	add_box(temple, Vector3(0.0, 1.2, 0.0), Vector3(18.0, 1.2, 11.5), stone_mat)

	# Tier 1 Crimson Sanctuary Hall with glowing jade lattice doors
	add_box(temple, Vector3(0.0, 4.4, 0.0), Vector3(14.0, 5.4, 9.0), crimson_mat)
	add_box(temple, Vector3(0.0, 4.4, 4.58), Vector3(5.6, 3.8, 0.25), jade_glow_mat)
	add_box(temple, Vector3(0.0, 7.35, 0.0), Vector3(18.6, 0.65, 12.6), roof_mat)
	add_prism(temple, Vector3(0.0, 8.75, 0.0), Vector3(17.8, 2.2, 11.8), roof_mat)
	add_box(temple, Vector3(-9.8, 7.9, 0.0), Vector3(2.4, 0.42, 12.2), roof_mat, Vector3(0.0, 0.0, -22.0))
	add_box(temple, Vector3(9.8, 7.9, 0.0), Vector3(2.4, 0.42, 12.2), roof_mat, Vector3(0.0, 0.0, 22.0))

	# Tier 2 Jade Dragon Sanctum
	add_box(temple, Vector3(0.0, 11.0, 0.0), Vector3(10.2, 3.8, 6.8), crimson_mat)
	add_box(temple, Vector3(0.0, 11.0, 3.48), Vector3(4.2, 2.2, 0.24), jade_glow_mat)
	add_box(temple, Vector3(0.0, 13.15, 0.0), Vector3(14.0, 0.55, 9.6), roof_mat)
	add_prism(temple, Vector3(0.0, 14.4, 0.0), Vector3(13.2, 2.0, 9.0), roof_mat)

	# Tier 3 Celestial Spire & Floating Jade Dragon Pearl
	add_box(temple, Vector3(0.0, 16.3, 0.0), Vector3(6.4, 2.8, 4.8), crimson_mat)
	add_prism(temple, Vector3(0.0, 18.8, 0.0), Vector3(9.4, 2.4, 7.2), roof_mat)
	add_box(temple, Vector3(0.0, 20.1, 0.0), Vector3(5.8, 0.45, 0.55), gold_mat)
	add_cylinder(temple, Vector3(0.0, 21.5, 0.0), 0.16, 0.34, 2.6, gold_mat)
	add_sphere(temple, Vector3(0.0, 23.3, 0.0), 1.05, jade_glow_mat)

	# Twin flanking glowing jade dragon guardian pillars along the sides of the SummitPad
	for side_i in [-1, 1]:
		var s_f := float(side_i)
		var gx := s_f * (path_half_width + 3.4)
		add_box(temple, Vector3(gx, -0.9, 12.0), Vector3(2.2, 7.2, 2.2), stone_mat)
		add_cylinder(temple, Vector3(gx, 5.2, 12.0), 0.45, 0.55, 6.0, crimson_mat)
		# Stylized jade dragon orb + golden crest atop each summit guardian pillar
		add_sphere(temple, Vector3(gx, 8.8, 12.0), 0.85, jade_glow_mat)
		add_cylinder(temple, Vector3(gx, 8.0, 12.0), 0.72, 0.58, 0.35, gold_mat)
		# Temple porch hanging lanterns
		add_sphere(temple, Vector3(s_f * 7.8, 6.4, 5.6), 0.52, lantern_mat, Vector3(0.92, 1.18, 0.92))


func _resolve_spaced_z(target_z: float, placed_zs: Array[float], min_gap: float) -> float:
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 0.045 * total_length
	var cand := clampf(target_z, z_min, z_max)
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
		cand = clampf(target_z + dir * mag, z_min, z_max)
	return cand


func _populate_level_hazards(_parent: Node3D) -> void:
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

	# 1. 18 Jade Foo-Pups (biters progressively denser toward the summit)
	var foo_ts := progressive_ts(18, 0.05, 0.94, 1.65, 6011)
	for i in range(foo_ts.size()):
		var tz := Z_START - foo_ts[i] * total_length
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
		var tz := Z_START - warrior_ts[i] * total_length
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
		var gz := float(anchor["z"]) + (2.6 if (guard_count % 2 == 0) else -2.6)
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
	# Stocky guardian lion paws resting on y = 0
	for sx: float in [-0.26, 0.26]:
		for sz: float in [-0.28, 0.28]:
			add_cylinder(root, Vector3(sx, 0.18, sz), 0.10, 0.12, 0.36, jade_mat)
	# Compact emerald-jade lion torso & curled imperial tail
	add_sphere(root, Vector3(0.0, 0.46, 0.0), 0.36, jade_mat, Vector3(0.95, 0.88, 1.25))
	add_sphere(root, Vector3(0.0, 0.72, -0.42), 0.18, gold_mat, Vector3(0.9, 1.2, 0.9))
	# Lion head, curly golden mane ruff & fierce snout facing +Z
	add_sphere(root, Vector3(0.0, 0.64, 0.34), 0.34, gold_mat, Vector3(1.12, 1.05, 0.78))
	add_sphere(root, Vector3(0.0, 0.66, 0.46), 0.26, jade_mat)
	add_box(root, Vector3(0.0, 0.58, 0.68), Vector3(0.28, 0.18, 0.22), jade_mat)
	# Glowing amber eyes & sculpted ears
	add_sphere(root, Vector3(-0.12, 0.72, 0.67), 0.075, amber_eye_mat)
	add_sphere(root, Vector3(0.12, 0.72, 0.67), 0.075, amber_eye_mat)
	add_prism(root, Vector3(-0.20, 0.92, 0.42), Vector3(0.12, 0.18, 0.12), jade_mat)
	add_prism(root, Vector3(0.20, 0.92, 0.42), Vector3(0.12, 0.18, 0.12), jade_mat)
	return root


func _create_terracotta_warrior_visual(
	clay_mat: Material,
	armor_mat: Material,
	crimson_mat: Material,
	bronze_mat: Material,
	wood_dark_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Grounded armored boots & greaves
	add_box(root, Vector3(-0.24, 0.46, 0.0), Vector3(0.28, 0.92, 0.32), clay_mat)
	add_box(root, Vector3(0.24, 0.46, 0.0), Vector3(0.28, 0.92, 0.32), clay_mat)
	# Layered terracotta lamellar armor torso & crimson waist sash
	add_box(root, Vector3(0.0, 1.38, 0.0), Vector3(0.92, 1.02, 0.56), armor_mat)
	add_box(root, Vector3(0.0, 1.02, 0.0), Vector3(0.98, 0.22, 0.62), crimson_mat)
	# Pauldrons & armored arms
	add_sphere(root, Vector3(-0.56, 1.72, 0.0), 0.24, armor_mat, Vector3(1.1, 0.85, 1.0))
	add_sphere(root, Vector3(0.56, 1.72, 0.0), 0.24, armor_mat, Vector3(1.1, 0.85, 1.0))
	add_capsule(root, Vector3(-0.56, 1.30, 0.08), 0.14, 0.68, clay_mat, Vector3(14.0, 0.0, 8.0))
	add_capsule(root, Vector3(0.56, 1.36, 0.22), 0.14, 0.68, clay_mat, Vector3(-38.0, 0.0, -8.0))
	# Sculpted terracotta head, topknot & crimson tassel
	add_sphere(root, Vector3(0.0, 2.16, 0.02), 0.30, clay_mat, Vector3(0.95, 1.08, 0.98))
	add_cylinder(root, Vector3(0.0, 2.52, -0.04), 0.11, 0.13, 0.22, armor_mat)
	add_box(root, Vector3(0.0, 2.22, 0.28), Vector3(0.32, 0.07, 0.06), armor_mat)
	# Imperial bronze spear / halberd held upright & forward
	add_cylinder(root, Vector3(0.68, 1.55, 0.42), 0.04, 0.045, 2.95, wood_dark_mat, Vector3(16.0, 0.0, 0.0))
	add_prism(root, Vector3(0.68, 3.06, 0.84), Vector3(0.22, 0.56, 0.10), bronze_mat, Vector3(16.0, 0.0, 0.0))
	add_box(root, Vector3(0.68, 2.66, 0.72), Vector3(0.28, 0.18, 0.08), crimson_mat, Vector3(16.0, 0.0, 0.0))
	return root


func _create_lacquer_gate_bar_visual(stone_mat: Material, crimson_mat: Material, gold_mat: Material) -> Node3D:
	var root := Node3D.new()
	# Ornate grounded stone & gold pivot pedestal
	add_cylinder(root, Vector3(0.0, 0.48, 0.0), 0.46, 0.62, 1.0, stone_mat)
	add_cylinder(root, Vector3(0.0, 1.12, 0.0), 0.32, 0.36, 0.42, gold_mat)
	add_sphere(root, Vector3(0.0, 1.50, 0.0), 0.28, crimson_mat)
	# Long sweeping crimson-lacquer imperial gate bar with gold bands
	add_cylinder(root, Vector3(0.0, 1.15, 0.0), 0.18, 0.18, 8.6, crimson_mat, Vector3(0.0, 0.0, 90.0))
	for gx: float in [-4.1, -2.1, 2.1, 4.1]:
		add_cylinder(root, Vector3(gx, 1.15, 0.0), 0.23, 0.23, 0.34, gold_mat, Vector3(0.0, 0.0, 90.0))
		add_box(root, Vector3(gx, 0.80, 0.0), Vector3(0.14, 0.42, 0.14), crimson_mat)
	return root


func _create_war_drum_crosser_visual(
	crimson_mat: Material,
	parchment_mat: Material,
	gold_mat: Material,
	wood_dark_mat: Material
) -> Node3D:
	var root := Node3D.new()
	# Rolling wooden carriage wheels grounded at y = 0
	for wx: float in [-0.72, 0.72]:
		for wz: float in [-0.72, 0.72]:
			add_cylinder(root, Vector3(wx, 0.34, wz), 0.34, 0.34, 0.18, wood_dark_mat, Vector3(90.0, 0.0, 0.0))
			add_cylinder(root, Vector3(wx, 0.34, wz), 0.12, 0.12, 0.22, gold_mat, Vector3(90.0, 0.0, 0.0))
	add_box(root, Vector3(0.0, 0.56, 0.0), Vector3(1.75, 0.24, 1.55), wood_dark_mat)
	# Massive imperial crimson war-drum with parchment drumheads & gold rim studs
	add_cylinder(root, Vector3(0.0, 1.55, 0.0), 0.92, 0.92, 1.55, crimson_mat, Vector3(0.0, 0.0, 90.0))
	add_cylinder(root, Vector3(0.0, 1.55, 0.0), 0.84, 0.84, 1.62, parchment_mat, Vector3(0.0, 0.0, 90.0))
	add_cylinder(root, Vector3(-0.74, 1.55, 0.0), 0.96, 0.96, 0.12, gold_mat, Vector3(0.0, 0.0, 90.0))
	add_cylinder(root, Vector3(0.74, 1.55, 0.0), 0.96, 0.96, 0.12, gold_mat, Vector3(0.0, 0.0, 90.0))
	return root
