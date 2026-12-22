extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 4: 4. Tartarus to Mount Olympus
## 580m mythic ascent from Hades' obsidian depths up the veined Greek marble Sacred Way
## to Zeus's golden cloud-crowned summit, cheered on by Athenios the Hype Owl.


static func get_level_info() -> Dictionary:
	return {
		"id": "mount_olympus",
		"name": "4. Tartarus to Mount Olympus",
		"subtitle": "The Original Myth — 580m from Hades' obsidian depths to Zeus's golden clouds!",
		"mascot_name": "Athenios the Hype Owl",
		"length_m": 580,
		"height_m": 200,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 580.0,
		"height": 200.0,
		"half_width": 6.2,
		"friction": 0.89,
		"roughness": 0.74,
		"metallic": 0.08,
		"terrain_pattern": 3,
		"terrain_detail_scale": 0.58,
		"terrain_bump": 0.85,
		"terrain_accent": Color(0.95, 0.86, 0.62),
		"crack_emission_color": Color(1.0, 0.84, 0.35),
		"crack_emission_strength": 0.35,
		"guard_curb_height": 0.38,
		"off_path_margin": 0.85,
		"fall_depth_margin": 2.9,
		"pad_edge_margin": 0.48,
		"off_path_death_reason": "CAST OFF THE SACRED WAY! BACK TO TARTARUS!",
		# White-and-gold veined Greek marble road, gilded bronze centerline, fluted curbs,
		# terraced olive-stone slopes & dramatic Aegean cliff edges.
		"path_color": Color(0.92, 0.89, 0.83),
		"path_stripe_color": Color(0.87, 0.67, 0.25),
		"shoulder_color": Color(0.81, 0.77, 0.69),
		"slope_color": Color(0.41, 0.46, 0.31),
		"cliff_color": Color(0.24, 0.23, 0.27),
		"pad_color": Color(0.90, 0.86, 0.78),
		"summit_accent": Color(0.98, 0.82, 0.28),
		"mascot_accent": Color(0.96, 0.76, 0.24),
		"opening_sign": "TARTARUS TO OLYMPUS!\n580m — HEAVE THAT MYTHIC LEG!",
		"mascot_name": "Athenios the Hype Owl",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — GATES OF TARTARUS",
				"sign_text": "ZEUS GAVE YOU A BOULDER.\nYOU BROUGHT SOMETHING BIGGER!",
				"mascot_quote": "HOO-HOO! EVEN HADES IS ROOTING FOR YOU DOWN HERE! ASCEND!",
				"cheer_quotes": [
					"HOO-HOO! EVEN HADES IS ROOTING FOR YOU DOWN HERE! ASCEND!",
					"KEEP MOVING UP 4. TARTARUS TO MOUNT OLYMPUS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"CERBERUS GIVES YOUR LEG DRAG THREE PAWS UP!",
					"OUT OF THE UNDERWORLD AND INTO THE LIMELIGHT, MORTAL!",
				],
			},
			{
				"t": 0.32,
				"title": "32% — TEMPLE OF GRIT",
				"sign_text": "ONE MUST IMAGINE\nSISYPHUS ABSOLUTELY THRIVING!",
				"mascot_quote": "BY ATHENA'S WISDOM, YOUR FORM IS GLORIOUSLY ABSURD! KEEP CLIMBING!",
				"cheer_quotes": [
					"BY ATHENA'S WISDOM, YOUR FORM IS GLORIOUSLY ABSURD! KEEP CLIMBING!",
					"KEEP MOVING UP 4. TARTARUS TO MOUNT OLYMPUS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE ORACLE PROPHESIED MAXIMUM CALF GAINS TODAY!",
					"ALBERT CAMUS WOULD WEEP TEARS OF PURE JOY!",
				],
			},
			{
				"t": 0.5,
				"title": "50% — CLOUD AQUEDUCT",
				"sign_text": "HALFWAY TO OLYMPUS!\nTHE GODS ARE WATCHING!",
				"mascot_quote": "HOO-RAH! HALFWAY UP THE SACRED WAY — ZEUS JUST DROPPED HIS AMBROSIA!",
				"cheer_quotes": [
					"HOO-RAH! HALFWAY UP THE SACRED WAY — ZEUS JUST DROPPED HIS AMBROSIA!",
					"KEEP MOVING UP 4. TARTARUS TO MOUNT OLYMPUS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"POSEIDON CALLED — HE SAYS YOUR DRAG IS MAKING WAVES!",
					"HALFWAY TO IMMORTALITY! DO NOT LET GRAVITY WIN!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — HALL OF HEROES",
				"sign_text": "HERCULES HAD TWELVE LABORS.\nTHIS LEG COUNTS AS THIRTEEN!",
				"mascot_quote": "WINGED SANDALS HAVE NOTHING ON YOUR PURE STUBBY DETERMINATION!",
				"cheer_quotes": [
					"WINGED SANDALS HAVE NOTHING ON YOUR PURE STUBBY DETERMINATION!",
					"KEEP MOVING UP 4. TARTARUS TO MOUNT OLYMPUS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ACHILLES WISHES HIS HEEL HAD HALF THIS DURABILITY!",
					"THE MARBLE STATUES ARE TAKING NOTES ON YOUR TECHNIQUE!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — ZEUS'S STEPS",
				"sign_text": "ABOVE THE CLOUDS NOW!\nCLAIM YOUR IMMORTAL SEAT!",
				"mascot_quote": "ONE FINAL HEAVE, MORTAL! THE GOLDEN GATES OF OLYMPUS AWAIT!",
				"cheer_quotes": [
					"ONE FINAL HEAVE, MORTAL! THE GOLDEN GATES OF OLYMPUS AWAIT!",
					"KEEP MOVING UP 4. TARTARUS TO MOUNT OLYMPUS!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HERMES ALREADY HAS THE LAUREL WREATH READY FOR YOU!",
					"SMELL THAT NECTAR AND AMBROSIA? YOU ARE ALMOST THERE!",
				],
			},
		],
		"summit_title": "THRONE OF OLYMPUS",
		"summit_sign_text": "IMMORTAL SISYPHUS!\n200m TO MOUNT OLYMPUS!",
		"summit_mascot_quote": "HOO-HOO-HOORAY! THE CURSE IS BROKEN — OLYMPUS IS YOURS!",
		"boulder_ts": [0.27, 0.46, 0.66, 0.925],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.365, "t_end": 0.3935},
			{"t_start": 0.530, "t_end": 0.5567},
			{"t_start": 0.710, "t_end": 0.7385},
			{"t_start": 0.795, "t_end": 0.8235},
		],
		"cliff_steps": [
			{"t": 0.22, "height": 6.5},
			{"t": 0.63, "height": 6.6},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_04_mount_olympus",
		"sky_top": Color(0.09, 0.05, 0.26),
		"sky_horizon": Color(0.66, 0.38, 0.54),
		"ground_bottom": Color(0.07, 0.05, 0.14),
		"ground_horizon": Color(0.36, 0.24, 0.42),
		"sun_angle_max": 24.0,
		"sky_energy": 0.46,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.32,
		"cloud_drift_speed": 0.0032,
		"cloud_lit_color": Color(0.94, 0.72, 0.58),
		"cloud_shadow_color": Color(0.16, 0.09, 0.32),
		"cloud_silver_lining": 0.90,
		"sun_azimuth_deg": -34.0,
		"sun_elevation_deg": 13.0,
		"sun_disc_color": Color(1.0, 0.82, 0.54),
		"sun_disc_intensity": 2.2,
		"mie_intensity": 0.25,
		"horizon_haze_color": Color(0.62, 0.38, 0.52),
		"horizon_haze_strength": 0.28,
		"ground_mist_color": Color(0.42, 0.28, 0.52),
		"ambient_sky_contrib": 0.36,
		"ambient_color": Color(0.24, 0.14, 0.46),
		"ambient_energy": 0.36,
		"tonemap_exposure": 0.88,
		"tonemap_white": 6.6,
		"ssao_enabled": true,
		"ssao_intensity": 2.2,
		"ssao_radius": 1.45,
		"fog_enabled": true,
		"fog_color": Color(0.40, 0.27, 0.48),
		"fog_light_energy": 0.76,
		"fog_density": 0.0018,
		"fog_depth_begin": 54.0,
		"fog_depth_end": 580.0,
		"fog_aerial": 0.44,
		"glow_enabled": true,
		"glow_intensity": 0.76,
		"glow_strength": 1.00,
		"glow_bloom": 0.30,
		"glow_hdr_threshold": 1.02,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.91,
		"adjustment_contrast": 1.20,
		"adjustment_saturation": 1.20,
		"sun_color": Color(0.98, 0.78, 0.56),
		"sun_energy": 0.92,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-13.0, 34.0, 0.0),
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Mythic twilight Olympus atmosphere: ascending golden-violet celestial dust & electric violet-blue Zeus sparks
	ambiance.add_follow_particles({
		"name": "CelestialDivineMotes",
		"shape": "sphere",
		"radius": 0.095,
		"amount": 190,
		"lifetime": 5.4,
		"box_extents": Vector3(24.0, 12.0, 28.0),
		"offset": Vector3(0.0, 5.5, -8.0),
		"direction": Vector3(0.0, 1.0, -0.15),
		"spread": 34.0,
		"velocity_min": 0.75,
		"velocity_max": 2.1,
		"gravity": Vector3(0.0, 0.24, 0.0),
		"scale_min": 0.55,
		"scale_max": 1.45,
		"turbulence": 0.80,
		"turbulence_scale": 3.0,
		"additive": true,
		"emissive_boost": 1.9,
		"color_start": Color(0.76, 0.46, 1.0, 0.0),
		"color_mid": Color(1.0, 0.82, 0.38, 0.94),
		"color_end": Color(0.84, 0.44, 0.98, 0.0),
	})
	ambiance.add_follow_particles({
		"name": "ZeusStormSparks",
		"shape": "streak",
		"mesh_size": Vector3(0.045, 1.15, 0.045),
		"amount": 115,
		"lifetime": 1.6,
		"box_extents": Vector3(24.0, 14.0, 30.0),
		"offset": Vector3(0.0, 10.5, -10.0),
		"direction": Vector3(0.15, -0.85, 0.1),
		"spread": 48.0,
		"velocity_min": 3.2,
		"velocity_max": 7.4,
		"gravity": Vector3(0.0, -1.8, 0.0),
		"scale_min": 0.65,
		"scale_max": 1.5,
		"turbulence": 1.4,
		"turbulence_scale": 2.0,
		"additive": true,
		"emissive_boost": 2.0,
		"color_start": Color(0.62, 0.48, 1.0, 0.0),
		"color_mid": Color(0.52, 0.62, 1.0, 0.95),
		"color_end": Color(0.82, 0.68, 1.0, 0.0),
	})

	# Warm celestial-gold hero rim light so the climber gleams against deep royal-amethyst marble shadows
	ambiance.add_player_rim_light(Color(1.0, 0.80, 0.46), 1.65, 16.0, Vector3(-2.6, 4.4, 3.0))

	# 2. Alternating Sacred Way temple-brazier fire & electric violet-blue Zeus lightning accent lights (4 roadside anchors)
	var road_ts: Array[float] = [0.08, 0.24, 0.59, 0.77]
	for idx in range(road_ts.size()):
		var rz := Z_START - road_ts[idx] * total_length
		var sp := sample_spine(rz)
		var side := 1.0 if (idx % 2 == 0) else -1.0
		var rx := float(sp["x"]) + side * (path_half_width + 2.65)
		var ry := sample_surface_y(rx, rz) + 2.4
		if idx % 2 == 0:
			# Pulsing Olympic temple-brazier flame
			ambiance.add_accent_light(
				Vector3(rx, ry, rz),
				Color(1.0, 0.48, 0.10),
				8.6,
				28.0,
				0.26,
				5.4,
				float(idx) * 1.3,
				0.25,
				4.2
			)
		else:
			# Crackling electric violet-blue Zeus lightning-pillar shimmer
			ambiance.add_accent_light(
				Vector3(rx, ry + 1.4, rz),
				Color(0.48, 0.56, 1.0),
				8.4,
				28.0,
				0.32,
				7.8,
				float(idx) * 1.7,
				0.24,
				4.6
			)

	# 3. Dramatic paired milestone lights: warm Olympic brazier fire + opposing electric violet-blue Zeus lightning (10 lights)
	var milestone_count := mini(5, _milestone_records.size())
	for i in range(milestone_count):
		var rec: Dictionary = _milestone_records[i]
		var m_pos: Vector3 = rec["pos"]
		var fire_side := 1.0 if (i % 2 == 0) else -1.0
		var fx := m_pos.x + fire_side * (path_half_width + 2.2)
		var fy := sample_surface_y(fx, m_pos.z + 2.4) + 2.3
		ambiance.add_accent_light(
			Vector3(fx, fy, m_pos.z + 2.4),
			Color(1.0, 0.50, 0.12),
			9.2,
			30.0,
			0.26,
			5.6,
			float(i) * 1.25,
			0.26,
			4.2
		)
		var bolt_side := -fire_side
		var bx := m_pos.x + bolt_side * (path_half_width + 2.1)
		var by := m_pos.y + 7.2
		ambiance.add_accent_light(
			Vector3(bx, by, m_pos.z),
			Color(0.50, 0.54, 1.0),
			8.8,
			30.0,
			0.32,
			7.6,
			float(i) * 1.65 + 0.6,
			0.24,
			4.6
		)

	# 4. Summit Zeus Thunderbolt Triumphal Arch: electric violet-blue thunderbolt crown + twin roaring Olympic cauldrons (3 lights)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 15.2, -1.0),
		Color(0.58, 0.62, 1.0),
		12.0,
		44.0,
		0.30,
		6.8,
		0.5,
		0.48,
		5.0
	)
	for side_i in [-1, 1]:
		var sx := float(side_i) * (path_half_width + 4.4)
		var sz := _summit_pos.z + 1.0
		var sy := sample_surface_y(_summit_pos.x + sx, sz) + 3.2
		ambiance.add_accent_light(
			Vector3(_summit_pos.x + sx, sy, sz),
			Color(1.0, 0.52, 0.12),
			9.8,
			32.0,
			0.26,
			5.2,
			float(side_i + 2) * 1.2,
			0.34,
			4.4
		)


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.6) * 19.0 + cos(t * TAU * 0.9) * 9.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.15), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "AtheniosHypeOwl_%d" % milestone_idx

	var glow_boost := 0.25 + float(clampi(milestone_idx, 1, 6)) * 0.12
	var mat_marble := make_mat(Color(0.95, 0.92, 0.86), 0.38, 0.08)
	var mat_bronze := make_mat(Color(0.74, 0.50, 0.20), 0.28, 0.78)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.26), 0.22, 0.88, Color(0.98, 0.78, 0.20), glow_boost)
	var mat_eye_glow := make_mat(Color(1.0, 0.94, 0.65), 0.15, 0.1, Color(1.0, 0.86, 0.35), 0.85 + glow_boost)
	var mat_pupil := make_mat(Color(0.08, 0.06, 0.05), 0.12, 0.2)
	var mat_laurel := make_mat(Color(0.24, 0.58, 0.26), 0.55, 0.08)

	# 1-4. Sculpted golden winged sandals resting cleanly at y = 0 + bronze legs
	for side_i in [-1, 1]:
		var sx := float(side_i) * 0.23
		# Beveled sandal sole at y = 0.0..0.08
		add_beveled_box(root, Vector3(sx, 0.04, 0.05), Vector3(0.22, 0.08, 0.34), mat_gold, Vector3.ZERO, 0.025, "metal")
		# Curved golden ankle wing flaring outward from each sandal
		add_horn(
			root,
			Vector3(sx + float(side_i) * 0.12, 0.10, -0.02),
			0.055,
			0.24,
			mat_gold,
			0.45,
			Vector3(-12.0, float(side_i) * -20.0, float(side_i) * -58.0),
			"metal"
		)
		# Sturdy bronze owl leg + ankle ring
		add_cylinder(root, Vector3(sx, 0.22, 0.0), 0.055, 0.065, 0.30, mat_bronze)
		add_torus(root, Vector3(sx, 0.11, 0.0), 0.072, 0.022, mat_gold, Vector3.ZERO, "metal")

	# 5. Sculpted marble owl belly/torso
	add_sphere(root, Vector3(0.0, 0.84, 0.0), 0.52, mat_marble, Vector3(0.96, 1.18, 0.88))

	# 6. Gleaming bronze feathered back mantle & layered plumage
	add_sculpted_canopy(root, Vector3(0.0, 0.90, -0.14), 0.48, mat_bronze, 41 + milestone_idx, Vector3(0.95, 1.08, 0.72), "metal")

	# 7. Tail feathers tucked behind (-Z)
	add_prism(root, Vector3(0.0, 0.44, -0.44), Vector3(0.46, 0.38, 0.18), mat_bronze, Vector3(-35.0, 0.0, 0.0))

	# 8. Draped emerald-olive laurel sash & collar across the chest
	add_beveled_box(root, Vector3(0.0, 0.88, 0.40), Vector3(0.76, 0.12, 0.10), mat_laurel, Vector3(0.0, 0.0, -30.0), 0.03, "foliage")
	add_torus(root, Vector3(0.0, 1.32, 0.02), 0.34, 0.055, mat_gold, Vector3(8.0, 0.0, 0.0), "metal")

	# 9-10. Spread gleaming bronze wings angled heroically outward
	add_capsule(root, Vector3(-0.62, 0.98, -0.04), 0.16, 0.86, mat_bronze, Vector3(8.0, 0.0, 52.0))
	add_capsule(root, Vector3(0.62, 0.98, -0.04), 0.16, 0.86, mat_bronze, Vector3(8.0, 0.0, -52.0))

	# 11. Sculpted marble owl head centered at y = 1.66 facing +Z
	add_sphere(root, Vector3(0.0, 1.66, 0.04), 0.40, mat_marble, Vector3(1.06, 0.96, 0.96))

	# 12-13. Curved bronze feathered ear tufts perched atop the head
	add_horn(root, Vector3(-0.24, 1.94, 0.02), 0.085, 0.36, mat_bronze, 0.40, Vector3(-8.0, 0.0, 32.0), "metal")
	add_horn(root, Vector3(0.24, 1.94, 0.02), 0.085, 0.36, mat_bronze, 0.40, Vector3(-8.0, 0.0, -32.0), "metal")

	# 14-19. Big expressive golden-torus-rimmed owl eyes facing +Z
	for side_i in [-1, 1]:
		var ex := float(side_i) * 0.17
		# Golden torus outer eye rim
		add_torus(root, Vector3(ex, 1.70, 0.38), 0.135, 0.035, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
		# Luminous eye disc
		add_sphere(root, Vector3(ex, 1.70, 0.39), 0.115, mat_eye_glow, Vector3(1.0, 1.0, 0.55))
		# Expressive dark pupil
		add_sphere(root, Vector3(ex, 1.70, 0.44), 0.058, mat_pupil, Vector3(1.0, 1.0, 0.55))

	# 20. Curved golden owl beak pointing forward (+Z)
	add_horn(root, Vector3(0.0, 1.58, 0.40), 0.085, 0.24, mat_gold, 0.52, Vector3(108.0, 0.0, 0.0), "metal")

	# 21. Milestone-evolving mythic flair!
	if milestone_idx >= 5:
		# Radiant Olympian crown dome + golden torus halo at Zeus's Steps & Summit
		add_torus(root, Vector3(0.0, 2.18, 0.0), 0.34, 0.048, mat_gold, Vector3(10.0, 0.0, 0.0), "metal")
		add_ornate_dome(root, Vector3(0.0, 2.02, 0.04), 0.20, 0.18, mat_gold, 8, "metal")
		add_prism(root, Vector3(0.0, 2.34, 0.06), Vector3(0.14, 0.32, 0.08), mat_eye_glow, Vector3(0.0, 0.0, -18.0))
	elif milestone_idx >= 3:
		# Gilded victory laurel brow circlet on middle milestones
		add_torus(root, Vector3(0.0, 1.94, 0.06), 0.34, 0.052, mat_laurel, Vector3(6.0, 0.0, 0.0), "foliage")
	else:
		# Golden bronze chest medallion in the early climb
		add_torus(root, Vector3(0.0, 0.88, 0.45), 0.10, 0.028, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var landmark := Node3D.new()
	landmark.name = "OlympusLandmark_%d" % milestone_idx
	landmark.position = pos
	parent.add_child(landmark)

	var mat_marble := make_mat(Color(0.94, 0.91, 0.85), 0.62, 0.06)
	var mat_marble_trim := make_mat(Color(0.84, 0.80, 0.72), 0.68, 0.06)
	var mat_obsidian := make_mat(Color(0.15, 0.13, 0.19), 0.42, 0.25)
	var mat_bronze := make_mat(Color(0.68, 0.46, 0.20), 0.32, 0.78)
	var mat_gold := make_mat(Color(0.96, 0.78, 0.24), 0.24, 0.86, Color(0.96, 0.74, 0.18), 0.32)
	var mat_flame := make_mat(Color(1.0, 0.52, 0.10), 0.25, 0.0, Color(1.0, 0.46, 0.06), 2.4)
	var mat_water := make_mat(Color(0.32, 0.74, 0.96), 0.15, 0.2, Color(0.28, 0.68, 0.95), 0.65)

	# Keep road center unobstructed below y = 6.5m; place all pillars/structures at abs(x) >= path_half_width + 1.5
	var col_x := path_half_width + 1.75

	match milestone_idx:
		1:
			# 15% — GATES OF TARTARUS: Fluted Obsidian & Bronze Underworld Portal with Curved Arch & Pediment
			for side_i in [-1, 1]:
				var sx := float(side_i) * col_x
				var base_dy := sample_surface_y(pos.x + sx, pos.z) - pos.y - 1.4
				var plinth_h := maxf(1.2, 1.2 - base_dy)
				add_beveled_box(landmark, Vector3(sx, base_dy + plinth_h * 0.5, 0.0), Vector3(2.5, plinth_h, 2.5), mat_obsidian, Vector3.ZERO, 0.14, "stone")
				add_torus(landmark, Vector3(sx, 1.30, 0.0), 0.84, 0.16, mat_bronze, Vector3.ZERO, "metal")
				add_fluted_column(landmark, Vector3(sx, 4.75, 0.0), 0.72, 7.1, mat_obsidian, 16, Vector3.ZERO, "stone")
				add_torus(landmark, Vector3(sx, 8.20, 0.0), 0.78, 0.14, mat_gold, Vector3.ZERO, "metal")
				add_beveled_box(landmark, Vector3(sx, 8.55, 0.0), Vector3(2.05, 0.52, 2.05), mat_bronze, Vector3.ZERO, 0.10, "metal")
				# Flaming Olympic brazier flanking forward edge (grounded on exact terrain height)
				var bx := sx + float(side_i) * 1.4
				var by := sample_surface_y(pos.x + bx, pos.z + 2.4) - pos.y - 0.12
				_add_olympic_brazier(landmark, Vector3(bx, by, 2.4), mat_bronze, mat_gold, mat_flame, 1.15)
			# Curved obsidian & bronze temple portal arch + entablature & triangular pediment (clearance >= 8.4m)
			add_curved_arch(landmark, Vector3(0.0, 8.35, 0.0), col_x * 2.0, 2.15, 0.85, 1.65, mat_obsidian, Vector3.ZERO, "stone")
			add_curved_arch(landmark, Vector3(0.0, 8.35, 0.0), col_x * 2.0 + 0.35, 2.45, 0.28, 1.85, mat_gold, Vector3.ZERO, "metal")
			add_beveled_box(landmark, Vector3(0.0, 10.65, 0.0), Vector3(col_x * 2.0 + 3.2, 0.88, 1.85), mat_obsidian, Vector3.ZERO, 0.10, "stone")
			add_beveled_box(landmark, Vector3(0.0, 11.18, 0.0), Vector3(col_x * 2.0 + 2.6, 0.26, 1.98), mat_gold, Vector3.ZERO, 0.05, "metal")
			add_prism(landmark, Vector3(0.0, 12.35, 0.0), Vector3(col_x * 2.0 + 3.5, 2.25, 1.75), mat_marble_trim)

		2:
			# 32% — TEMPLE OF GRIT: Flanking Fluted Marble Doric Temple Porticoes
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.5)
				var outer_dy := minf(
					sample_surface_y(pos.x + sx + float(side_i) * 1.6, pos.z - 4.8) - pos.y,
					sample_surface_y(pos.x + sx + float(side_i) * 1.6, pos.z + 4.8) - pos.y
				) - 1.6
				var stylo_h := maxf(1.4, 0.7 - outer_dy)
				# Deeply anchored stepped beveled stylobate terrace
				add_beveled_box(landmark, Vector3(sx, outer_dy + stylo_h * 0.5, 0.0), Vector3(3.3, stylo_h, 10.4), mat_marble_trim, Vector3.ZERO, 0.14, "marble")
				add_beveled_box(landmark, Vector3(sx, 0.82, 0.0), Vector3(2.7, 0.38, 9.6), mat_marble, Vector3.ZERO, 0.08, "marble")
				# Row of 3 genuine fluted Doric columns with torus base rings & beveled abacus capitals
				for dz in [-3.4, 0.0, 3.4]:
					add_torus(landmark, Vector3(sx, 1.05, dz), 0.56, 0.11, mat_marble_trim, Vector3.ZERO, "marble")
					add_fluted_column(landmark, Vector3(sx, 3.95, dz), 0.48, 5.9, mat_marble, 14, Vector3.ZERO, "marble")
					add_torus(landmark, Vector3(sx, 6.85, dz), 0.52, 0.09, mat_gold, Vector3.ZERO, "metal")
					add_beveled_box(landmark, Vector3(sx, 7.10, dz), Vector3(1.32, 0.36, 1.32), mat_marble_trim, Vector3.ZERO, 0.07, "marble")
				# Portico beveled entablature + gold frieze + triangular pitched pediment
				add_beveled_box(landmark, Vector3(sx, 7.60, 0.0), Vector3(2.65, 0.72, 9.7), mat_marble, Vector3.ZERO, 0.09, "marble")
				add_beveled_box(landmark, Vector3(sx, 8.02, 0.0), Vector3(2.78, 0.24, 9.85), mat_gold, Vector3.ZERO, 0.05, "metal")
				add_prism(landmark, Vector3(sx, 8.95, 0.0), Vector3(3.0, 1.7, 9.7), mat_marble_trim)
				var bx2 := sx - float(side_i) * 0.4
				var by2 := sample_surface_y(pos.x + bx2, pos.z + 5.6) - pos.y - 0.12
				_add_olympic_brazier(landmark, Vector3(bx2, by2, 5.6), mat_bronze, mat_gold, mat_flame, 1.0)

		3:
			# 50% — CLOUD AQUEDUCT: Monumental Sky-High Curved Greek Aqueduct Archway
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.3)
				var pier_base := sample_surface_y(pos.x + sx, pos.z) - pos.y - 1.6
				var pier_h := 8.5 - pier_base
				add_beveled_box(landmark, Vector3(sx, pier_base + pier_h * 0.5, 0.0), Vector3(2.3, pier_h, 2.7), mat_marble, Vector3.ZERO, 0.14, "marble")
				add_fluted_column(landmark, Vector3(sx, 4.4, 1.35), 0.42, 7.6, mat_marble_trim, 12, Vector3.ZERO, "marble")
				add_beveled_box(landmark, Vector3(sx, 8.55, 0.0), Vector3(2.75, 0.52, 3.1), mat_gold, Vector3.ZERO, 0.09, "metal")
				# Outer aqueduct buttress pillars anchored deep into the cliffside + side curved arch span
				var out_x := sx + float(side_i) * 5.8
				var out_base := sample_surface_y(pos.x + out_x, pos.z) - pos.y - 2.4
				var out_h := 8.5 - out_base
				add_beveled_box(landmark, Vector3(out_x, out_base + out_h * 0.5, 0.0), Vector3(1.95, out_h, 2.3), mat_marble_trim, Vector3.ZERO, 0.12, "marble")
				add_curved_arch(landmark, Vector3((sx + out_x) * 0.5, 7.4, 0.0), 5.6, 2.6, 0.85, 2.1, mat_marble_trim, Vector3.ZERO, "marble")
				var by3 := sample_surface_y(pos.x + sx, pos.z + 2.6) - pos.y - 0.12
				_add_olympic_brazier(landmark, Vector3(sx, by3, 2.6), mat_bronze, mat_gold, mat_flame, 1.1)
			# Monumental central curved aqueduct arch spanning the Sacred Way (clearance >= 8.3m)
			add_curved_arch(landmark, Vector3(0.0, 8.15, 0.0), (col_x + 0.3) * 2.0, 2.55, 1.10, 2.45, mat_marble, Vector3.ZERO, "marble")
			add_curved_arch(landmark, Vector3(0.0, 8.15, 0.0), (col_x + 0.3) * 2.0 + 0.35, 2.85, 0.32, 2.62, mat_gold, Vector3.ZERO, "metal")
			# High beveled aqueduct deck & glowing celestial water channel overhead
			add_beveled_box(landmark, Vector3(0.0, 10.95, 0.0), Vector3(col_x * 2.0 + 16.4, 1.15, 2.5), mat_marble, Vector3.ZERO, 0.12, "marble")
			add_beveled_box(landmark, Vector3(0.0, 11.70, -0.98), Vector3(col_x * 2.0 + 16.4, 0.58, 0.38), mat_marble_trim, Vector3.ZERO, 0.06, "marble")
			add_beveled_box(landmark, Vector3(0.0, 11.70, 0.98), Vector3(col_x * 2.0 + 16.4, 0.58, 0.38), mat_marble_trim, Vector3.ZERO, 0.06, "marble")
			add_beveled_box(landmark, Vector3(0.0, 11.62, 0.0), Vector3(col_x * 2.0 + 15.8, 0.25, 1.48), mat_water, Vector3.ZERO, 0.04, "water")

		4:
			# 68% — HALL OF HEROES: Beveled Amphitheater Terrace, Fluted Colonnade & Domed Sanctuaries
			for side_i in [-1, 1]:
				var base_x := float(side_i) * (col_x + 0.6)
				# 4 rising beveled amphitheater marble seating tiers deeply anchored into the cliff
				for tier in range(4):
					var tx := base_x + float(side_i) * (float(tier) * 1.45)
					var top_y := 0.8 + float(tier) * 1.02
					var t_base := minf(
						sample_surface_y(pos.x + tx, pos.z - 5.5) - pos.y,
						sample_surface_y(pos.x + tx, pos.z + 5.5) - pos.y
					) - 1.8
					var th := maxf(1.2, top_y - t_base)
					add_beveled_box(landmark, Vector3(tx, t_base + th * 0.5, 0.0), Vector3(1.52, th, 12.6 - float(tier) * 0.6), mat_marble, Vector3.ZERO, 0.10, "marble")
				# Upper hero fluted colonnade with curved bay arches & gilded sanctuary domes
				var back_x := base_x + float(side_i) * 5.6
				var back_base := minf(
					sample_surface_y(pos.x + back_x, pos.z - 4.5) - pos.y,
					sample_surface_y(pos.x + back_x, pos.z + 4.5) - pos.y
				) - 2.0
				var wall_h := maxf(2.0, 2.8 - back_base)
				add_beveled_box(landmark, Vector3(back_x, back_base + wall_h * 0.5, 0.0), Vector3(1.65, wall_h, 10.4), mat_marble_trim, Vector3.ZERO, 0.12, "marble")
				for dz in [-4.0, 0.0, 4.0]:
					add_torus(landmark, Vector3(back_x, 2.85, dz), 0.50, 0.10, mat_gold, Vector3.ZERO, "metal")
					add_fluted_column(landmark, Vector3(back_x, 5.45, dz), 0.44, 5.3, mat_marble_trim, 14, Vector3.ZERO, "marble")
					add_torus(landmark, Vector3(back_x, 8.05, dz), 0.48, 0.09, mat_gold, Vector3.ZERO, "metal")
				# Curved colonnade arches spanning between columns along Z
				add_curved_arch(landmark, Vector3(back_x, 7.6, -2.0), 3.8, 1.35, 0.45, 1.05, mat_marble, Vector3(0.0, 90.0, 0.0), "marble")
				add_curved_arch(landmark, Vector3(back_x, 7.6, 2.0), 3.8, 1.35, 0.45, 1.05, mat_marble, Vector3(0.0, 90.0, 0.0), "marble")
				add_beveled_box(landmark, Vector3(back_x, 9.15, 0.0), Vector3(1.35, 0.55, 9.8), mat_marble, Vector3.ZERO, 0.08, "marble")
				add_ornate_dome(landmark, Vector3(back_x, 9.40, 0.0), 1.35, 1.55, mat_gold, 12, "metal")
				# Ceremonial flaming braziers at front corners (grounded at their exact Z)
				var bx4 := base_x - float(side_i) * 0.4
				var by4_f := sample_surface_y(pos.x + bx4, pos.z + 4.8) - pos.y - 0.12
				var by4_b := sample_surface_y(pos.x + bx4, pos.z - 4.8) - pos.y - 0.12
				_add_olympic_brazier(landmark, Vector3(bx4, by4_f, 4.8), mat_bronze, mat_gold, mat_flame, 1.15)
				_add_olympic_brazier(landmark, Vector3(bx4, by4_b, -4.8), mat_bronze, mat_gold, mat_flame, 1.15)

		_:
			# 85% — ZEUS'S STEPS: Golden Corinthian Propylaea, Curved Portal Arch & Sunburst Pediment
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.2)
				var base_dy5 := sample_surface_y(pos.x + sx, pos.z) - pos.y - 1.5
				var plinth_h5 := maxf(1.2, 1.2 - base_dy5)
				add_beveled_box(landmark, Vector3(sx, base_dy5 + plinth_h5 * 0.5, 0.0), Vector3(2.5, plinth_h5, 3.1), mat_marble, Vector3.ZERO, 0.14, "marble")
				for dz_c in [-0.72, 0.72]:
					add_torus(landmark, Vector3(sx, 1.30, dz_c), 0.62, 0.12, mat_gold, Vector3.ZERO, "metal")
					add_fluted_column(landmark, Vector3(sx, 4.90, dz_c), 0.54, 7.3, mat_marble, 16, Vector3.ZERO, "marble")
					add_torus(landmark, Vector3(sx, 8.48, dz_c), 0.60, 0.12, mat_gold, Vector3.ZERO, "metal")
				add_beveled_box(landmark, Vector3(sx, 8.85, 0.0), Vector3(2.35, 0.58, 2.95), mat_gold, Vector3.ZERO, 0.10, "metal")
				var bx5 := sx + float(side_i) * 1.5
				var by5 := sample_surface_y(pos.x + bx5, pos.z + 2.2) - pos.y - 0.12
				_add_olympic_brazier(landmark, Vector3(bx5, by5, 2.2), mat_bronze, mat_gold, mat_flame, 1.3)
			# Golden curved triumphal portal arch + beveled entablature + triangular pediment (clearance >= 8.5m)
			add_curved_arch(landmark, Vector3(0.0, 8.45, 0.0), (col_x + 0.2) * 2.0, 2.35, 0.95, 2.15, mat_marble, Vector3.ZERO, "marble")
			add_curved_arch(landmark, Vector3(0.0, 8.45, 0.0), (col_x + 0.2) * 2.0 + 0.35, 2.65, 0.32, 2.35, mat_gold, Vector3.ZERO, "metal")
			add_beveled_box(landmark, Vector3(0.0, 11.05, 0.0), Vector3(col_x * 2.0 + 3.6, 0.95, 2.45), mat_marble, Vector3.ZERO, 0.11, "marble")
			add_beveled_box(landmark, Vector3(0.0, 11.62, 0.0), Vector3(col_x * 2.0 + 3.8, 0.32, 2.65), mat_gold, Vector3.ZERO, 0.06, "metal")
			add_prism(landmark, Vector3(0.0, 12.90, 0.0), Vector3(col_x * 2.0 + 3.8, 2.35, 2.10), mat_marble_trim)
			add_torus(landmark, Vector3(0.0, 12.75, 1.08), 0.78, 0.14, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
			add_sphere(landmark, Vector3(0.0, 12.75, 1.04), 0.56, mat_gold, Vector3(1.0, 1.0, 0.45))


func _populate_level_scenery(parent: Node3D) -> void:
	# Create shared materials ONCE for 240 FPS performance across the entire 580m climb
	var mat_marble := make_mat(Color(0.94, 0.91, 0.85), 0.62, 0.06)
	var mat_marble_warm := make_mat(Color(0.86, 0.81, 0.72), 0.70, 0.05)
	var mat_obsidian := make_mat(Color(0.16, 0.14, 0.20), 0.48, 0.22)
	var mat_gold := make_mat(Color(0.97, 0.80, 0.25), 0.22, 0.88, Color(0.98, 0.76, 0.20), 0.35)
	var mat_bronze := make_mat(Color(0.68, 0.45, 0.19), 0.34, 0.76)
	var mat_fire_core := make_mat(Color(1.0, 0.78, 0.25), 0.2, 0.0, Color(1.0, 0.72, 0.18), 2.8)
	var mat_fire_outer := make_mat(Color(0.98, 0.38, 0.06), 0.3, 0.0, Color(1.0, 0.36, 0.04), 2.0)
	var mat_terracotta := make_mat(Color(0.76, 0.39, 0.22), 0.78, 0.04)
	var mat_cypress_dark := make_mat(Color(0.16, 0.31, 0.16), 0.86, 0.0)
	var mat_cypress_mid := make_mat(Color(0.22, 0.39, 0.20), 0.84, 0.0)
	var mat_olive_leaf := make_mat(Color(0.42, 0.52, 0.34), 0.84, 0.0)
	var mat_olive_silver := make_mat(Color(0.54, 0.62, 0.46), 0.82, 0.0)
	var mat_trunk := make_mat(Color(0.32, 0.22, 0.14), 0.90, 0.0)
	var mat_cloud := make_mat(Color(0.98, 0.96, 0.93), 0.92, 0.0, Color(0.98, 0.92, 0.82), 0.14)
	var mat_cloud_gold := make_mat(Color(0.99, 0.91, 0.76), 0.90, 0.0, Color(1.0, 0.84, 0.56), 0.22)
	var mat_lightning := make_mat(Color(1.0, 0.95, 0.55), 0.12, 0.3, Color(1.0, 0.88, 0.32), 2.6)

	var safe_margin := path_half_width + 2.5
	var z_end := Z_START - total_length + 10.0
	var z := -24.0
	var cluster_idx := 0

	while z >= z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var prog := float(sp["progress"])

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		if not in_void_scenery:
			# 1. Genuine fluted marble/obsidian Doric columns with torus base rings & beveled capitals
			var col_mat := mat_obsidian if prog < 0.16 else mat_marble
			var cap_mat := mat_bronze if prog < 0.16 else mat_marble_warm
			var ring_mat := mat_bronze if prog < 0.16 else (mat_gold if prog > 0.55 else mat_marble_warm)
			var col_h := lerpf(5.4, 7.2, prog)
			for side_i in [-1, 1]:
				var offset_x := float(side_i) * (safe_margin + 0.6 + float(absi(cluster_idx + side_i) % 2) * 0.5)
				var col_wx := cx + offset_x
				var col_wy := sample_surface_y(col_wx, z) - 0.35
				var col_base := Vector3(col_wx, col_wy, z)
				add_beveled_box(parent, col_base + Vector3(0.0, 0.05, 0.0), Vector3(1.50, 1.4, 1.50), cap_mat, Vector3.ZERO, 0.10, "marble")
				add_torus(parent, col_base + Vector3(0.0, 0.78, 0.0), 0.52, 0.11, ring_mat, Vector3.ZERO, "metal" if prog > 0.55 else "marble")
				add_fluted_column(parent, col_base + Vector3(0.0, 0.75 + col_h * 0.5, 0.0), 0.44, col_h, col_mat, 14, Vector3.ZERO, "marble")
				add_torus(parent, col_base + Vector3(0.0, 0.68 + col_h, 0.0), 0.48, 0.09, mat_gold if prog > 0.55 else cap_mat, Vector3.ZERO, "metal" if prog > 0.55 else "marble")
				add_beveled_box(parent, col_base + Vector3(0.0, 0.90 + col_h, 0.0), Vector3(1.30, 0.36, 1.30), mat_gold if prog > 0.65 else cap_mat, Vector3.ZERO, 0.07, "marble")

			# 2. Glowing bronze fire braziers with fiery orange crystals every 2 clusters (grounded at exact Z)
			if cluster_idx % 2 == 0:
				var b_side := 1.0 if (cluster_idx % 4 == 0) else -1.0
				var bx := cx + b_side * (safe_margin + 0.1)
				var bz := z + 5.5
				var by := sample_surface_y(bx, bz) - 0.14
				_add_olympic_brazier(parent, Vector3(bx, by, bz), mat_bronze, mat_gold, mat_fire_outer, 0.92, mat_fire_core)

			# 3. Sculpted terracotta amphora urn clusters tucked outside the curbs (each grounded individually)
			if prog < 0.78 and cluster_idx % 2 == 1:
				var a_side := -1.0 if (cluster_idx % 4 == 1) else 1.0
				var ax1 := cx + a_side * (safe_margin + 0.4)
				var az1 := z - 2.6
				var ax2 := ax1 + a_side * 0.95
				var az2 := z - 3.6
				_add_amphora(parent, Vector3(ax1, sample_surface_y(ax1, az1) - 0.08, az1), mat_terracotta, mat_bronze, 1.0)
				_add_amphora(parent, Vector3(ax2, sample_surface_y(ax2, az2) - 0.08, az2), mat_terracotta, mat_bronze, 0.78)

			# 4. Mediterranean scalloped cypress & sculpted olive trees flanking the olive-stone slopes (0.14..0.76)
			if prog >= 0.14 and prog <= 0.76:
				for side_i in [-1, 1]:
					if absi(cluster_idx + side_i) % 2 == 0:
						var tree_x := cx + float(side_i) * (safe_margin + 4.8 + float(cluster_idx % 3) * 2.2)
						var tree_z := z + float(side_i) * 3.5
						var tree_y := sample_surface_y(tree_x, tree_z) - 0.45
						if (cluster_idx + (1 if side_i > 0 else 0)) % 3 == 0:
							_add_olive_tree(parent, Vector3(tree_x, tree_y, tree_z), 0.95 + float(cluster_idx % 3) * 0.15, mat_trunk, mat_olive_leaf, mat_olive_silver, cluster_idx)
						else:
							var tree_h := 7.2 + float(absi(cluster_idx * 3 + side_i) % 4) * 1.4
							_add_cypress_tree(parent, Vector3(tree_x, tree_y, tree_z), tree_h, mat_trunk, mat_cypress_dark, mat_cypress_mid)

		# 5. Floating white & golden-hour cumulus cloud banks flanking the upper half of the climb
		if prog >= 0.46:
			for side_i in [-1, 1]:
				var cloud_dist := safe_margin + 9.5 + float(absi(cluster_idx + side_i) % 3) * 5.2
				var cloud_y := cy + lerpf(-4.0, 2.5, (prog - 0.46) / 0.54) + sin(float(cluster_idx) * 1.3) * 2.2
				var c_mat := mat_cloud_gold if (cluster_idx % 2 == 0) else mat_cloud
				_add_cloud_bank(parent, Vector3(cx + float(side_i) * cloud_dist, cloud_y, z), c_mat, 1.0 + prog * 0.45)

		# 6. Distant mythic fluted marble temples & domed sanctuaries anchored on dramatic Aegean cliffs
		if cluster_idx > 1 and cluster_idx % 6 == 0:
			var t_side := 1.0 if (cluster_idx % 12 == 0) else -1.0
			var tx := cx + t_side * (safe_margin + 21.0)
			var tz := z - 4.0
			var ty := sample_surface_y(tx, tz) + 2.5
			_add_distant_temple(parent, Vector3(tx, ty, tz), mat_marble_warm, mat_marble, mat_gold, (cluster_idx % 12 == 0))

		z -= 19.0
		cluster_idx += 1

	# Dense grounded white-marble rubble & shimmering golden laurel tufts across the 580m ascent
	scatter_grounded_details(parent, {
		"seed": 404,
		"rock_count": 150,
		"tuft_count": 160,
		"rock_color": Color(0.88, 0.86, 0.82),
		"tuft_color": Color(0.88, 0.72, 0.24),
		"tuft_emission": Color(0.95, 0.78, 0.25),
		"tuft_emission_energy": 0.25,
	})

	# 7. Grand Summit Landmark: Zeus's Thunderbolt Triumphal Arch framing the Throne of Olympus!
	_build_summit_zeus_arch(parent, _summit_pos, mat_marble, mat_marble_warm, mat_gold, mat_bronze, mat_fire_outer, mat_fire_core, mat_lightning, mat_cloud_gold)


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
	var rng := RandomNumberGenerator.new()
	rng.seed = 4501
	var max_x := maxf(1.5, path_half_width - 1.3)
	var z_min := Z_START - 0.94 * total_length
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

	# --- Cycle 5 Act III (OLD-AGE) Tactical Set-Pieces ---
	# A. 3 Golden-Cracked Marble Temple Barricades paired with glowing ED Pill pickups
	var barricade_specs: Array[Dictionary] = [
		{"t": 0.09, "pill_ox": 0.0, "h": 3.8, "w_mult": 1.82, "sign": "OLD AGE = SMALL LEG!\nPOP AN ED PILL TO SMASH & VAULT!"},
		{"t": 0.43, "pill_ox": -1.2, "h": 4.0, "w_mult": 1.85, "sign": "MARBLE TEMPLE BARRICADE!\nDOSE UP & SHATTER ZEUS'S WALL!"},
		{"t": 0.775, "pill_ox": 1.2, "h": 4.2, "w_mult": 1.88, "sign": "FINAL MARBLE SEAL!\nED PILL POWER THROUGH!"},
	]
	var marble_wall_col := Color(0.92, 0.89, 0.82)
	var gold_crack_col := Color(1.0, 0.82, 0.24)
	for b_idx in range(barricade_specs.size()):
		var spec: Dictionary = barricade_specs[b_idx]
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
			marble_wall_col,
			gold_crack_col,
			_player_node
		)
		if is_instance_valid(wall):
			_terrain_toys.append(wall)
		used_obs_zs.append(wz)
		# Glowing ED Pill right before the barricade so Old-Age players restore massive 3rd leg!
		var pill_z := _nudge_z_outside_chasms(wz + 9.5, 6.0)
		spawn_ed_pill(pill_z, float(spec["pill_ox"]), 1.78, 18.0)
		used_obs_zs.append(pill_z)
		# Witty instructional sign just ahead of the ED Pill
		var sign_z := _nudge_z_outside_chasms(wz + 14.5, 6.0)
		var ssp := sample_spine(sign_z)
		var sign_side := 1.0 if (b_idx % 2 == 0) else -1.0
		var sign_x := float(ssp["x"]) + sign_side * (float(ssp["half_width"]) - 0.8)
		spawn_sign(_props_root, Vector3(sign_x, sample_surface_y(sign_x, sign_z), sign_z), str(spec["sign"]), -sign_side * 22.0)

	# B. Oracle Column Squeeze (t = 0.58..0.605) preceded by a Wank It pickup!
	var squeeze_center_z := _nudge_z_outside_chasms(Z_START - 0.59 * total_length, 12.0)
	var wank_z := _nudge_z_outside_chasms(squeeze_center_z + 13.0, 6.0)
	spawn_wank_it(wank_z, 0.0, 0.46, 16.0)
	used_obs_zs.append(wank_z)
	var sq_sign_z := _nudge_z_outside_chasms(wank_z + 4.5, 6.0)
	var sq_ssp := sample_spine(sq_sign_z)
	var sq_sign_x := float(sq_ssp["x"]) - (float(sq_ssp["half_width"]) - 0.8)
	spawn_sign(
		_props_root,
		Vector3(sq_sign_x, sample_surface_y(sq_sign_x, sq_sign_z), sq_sign_z),
		"ORACLE COLUMN SQUEEZE!\nWANK IT TO SHRINK & SLIP THROUGH!",
		22.0
	)
	_build_oracle_column_squeeze(_hazards_root, squeeze_center_z, used_obs_zs)

	# C. Zeus Storm-Updraft Geysers for epic high-altitude vaults (t = 0.47, 0.66, 0.92)
	var updraft_ts: Array[float] = [0.47, 0.66, 0.92]
	var updraft_sign_z := _nudge_z_outside_chasms(Z_START - 0.455 * total_length, 6.0)
	var usp := sample_spine(updraft_sign_z)
	var ux_sign := float(usp["x"]) + (float(usp["half_width"]) - 0.8)
	spawn_sign(
		_props_root,
		Vector3(ux_sign, sample_surface_y(ux_sign, updraft_sign_z), updraft_sign_z),
		"ZEUS STORM UPDRAFTS!\nRIDE THE GEYSERS TO THE CLOUDS!",
		-22.0
	)
	# Bonus ED Pill right before the final summit storm-vault push
	spawn_ed_pill(_nudge_z_outside_chasms(Z_START - 0.87 * total_length, 6.0), 0.0, 1.80, 18.0)
	for u_idx in range(updraft_ts.size()):
		var uz := _nudge_z_outside_chasms(Z_START - updraft_ts[u_idx] * total_length, 6.0)
		used_obs_zs.append(uz)
		var u_ox := 0.0 if (u_idx == 2) else (1.1 if (u_idx % 2 == 0) else -1.1)
		spawn_themed_obstacle(uz, u_ox, _create_zeus_updraft_visual(u_idx), {
			"kind": 2,
			"burst_interval": 2.35,
			"knock_impulse": 29.0 + float(u_idx) * 1.5,
			"zone_radius": 2.9,
			"no_difficulty_scale": true,
		})

	# 1. 18 Bronze Harpies (custom winged biters that swoop, latch & spray red liquid)
	var harpy_ts: Array[float] = progressive_ts(18, 0.05, 0.94, 1.65, 4101)
	for i in range(harpy_ts.size()):
		var hz := _nudge_z_outside_chasms(Z_START - harpy_ts[i] * total_length, 6.0)
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.28, 1.0) * max_x
		spawn_themed_biter(hz, x_off, _create_bronze_harpy_visual(i), {
			"name": "Bronze Harpy",
			"patrol_radius": 4.2,
			"move_speed": 4.2,
			"detect_radius": 8.0,
			"latch_duration": 1.85,
			"tug_force": 38.0,
			"cooldown": 2.5,
		})

	# 2. 9 Marble Minotaur Guardians (towering white-marble & bronze-horned patrollers)
	var mino_ts: Array[float] = progressive_ts(9, 0.16, 0.94, 1.85, 4201)
	for i in range(mino_ts.size()):
		var mz := _nudge_z_outside_chasms(Z_START - mino_ts[i] * total_length, 6.0)
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.18, 0.68) * max_x
		spawn_themed_patrol(mz, x_off, _create_minotaur_visual(i), {
			"name": "Marble Minotaur Guardian",
			"patrol_radius": 4.2,
			"move_speed": 2.9,
			"knockback_impulse": 24.0,
			"hit_radius": 1.65,
			"cooldown": 2.4,
		})

	# 3. 11 Swinging Golden Temple Pendulums (SWEEPER_BAR, kind = 0)
	var pend_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 4301)
	for i in range(pend_ts.size()):
		var pz := float(place_spaced_obs_z.call(Z_START - pend_ts[i] * total_length))
		var x_off: float = rng.randf_range(-0.30, 0.30) * max_x
		spawn_themed_obstacle(pz, x_off, _create_golden_pendulum_visual(i), {
			"kind": 0,
			"speed": 1.85 + float(i % 3) * 0.14,
			"knock_impulse": 20.0,
			"zone_radius": 3.1,
		})
		if difficulty_at_z(pz) > 0.6:
			upper_obs_anchors.append(Vector2(pz, x_off))

	# 4. 12 Zeus Lightning Pillars (GEYSER_BOUNCE, kind = 2)
	var bolt_ts: Array[float] = progressive_ts(12, 0.07, 0.93, 1.7, 4401)
	for i in range(bolt_ts.size()):
		var lz := float(place_spaced_obs_z.call(Z_START - bolt_ts[i] * total_length))
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.22, 0.95) * max_x
		spawn_themed_obstacle(lz, x_off, _create_lightning_pillar_visual(i), {
			"kind": 2,
			"burst_interval": 2.6 + float(i % 3) * 0.25,
			"knock_impulse": 27.0 + float(i % 3) * 1.5,
			"zone_radius": 2.75,
		})
		if difficulty_at_z(lz) > 0.6:
			upper_obs_anchors.append(Vector2(lz, x_off))

	# 5. Pair 4 extra Bronze Harpies near upper obstacles (t > 0.6)
	var pair_count := mini(4, upper_obs_anchors.size())
	for p_idx in range(pair_count):
		var anchor_idx := int((float(p_idx) + 0.5) * float(upper_obs_anchors.size()) / float(pair_count))
		var anchor: Vector2 = upper_obs_anchors[clampi(anchor_idx, 0, upper_obs_anchors.size() - 1)]
		var flank_side: float = (-signf(anchor.y) if absf(anchor.y) > 0.8 else (1.0 if p_idx % 2 == 0 else -1.0))
		var bz := _nudge_z_outside_chasms(anchor.x + 3.4, 6.0)
		var bx := flank_side * rng.randf_range(0.45, 0.95) * max_x
		spawn_themed_biter(bz, bx, _create_bronze_harpy_visual(100 + p_idx), {
			"name": "Bronze Harpy",
			"patrol_radius": 3.8,
			"move_speed": 4.3,
			"detect_radius": 8.0,
			"latch_duration": 1.85,
			"tug_force": 38.0,
			"cooldown": 2.5,
		})

	_build_olympus_platformer_challenges(parent)


func _build_olympus_platformer_challenges(parent: Node3D) -> void:
	## All 7 Act III (Old-Early) Mount Olympus platformer set-pieces built directly
	## into 2 REAL sheer vertical cliff steps (t=0.22, t=0.63) and 4 TRUE carved void
	## gaps (t=0.365..0.3935, 0.530..0.5567, 0.710..0.7385, 0.795..0.8235) plus an
	## overhead swinging Zeus pendulum on a grounded marble gantry (t=0.89).
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.22, +6.5m) — Marble Temple Vertical Elevator!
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
	place_plat_sign.call(cs1_bot_z + 4.5, -1.0, "SHEER MARBLE CLIFF!\nRIDE THE TEMPLE ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("olympus", elev_deck_size),
		{
			"name": "OlympusMarbleElevator",
			"speed": 2.0,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.365..0.3935, ~16.5m) — 2-Deck Opposite-Phase Marble-Cloud Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.365 * total_length
	var vg1_z_end := Z_START - 0.3935 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "SACRED CHASM!\nHOP THE OPPOSITE-PHASE MARBLE-CLOUD SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("olympus", shut_size),
		{
			"name": "OlympusCloudShuttle_1",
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
		PlatformThemeFactory.make_deck_visual("olympus", shut_size),
		{
			"name": "OlympusCloudShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.530..0.5567, ~15.5m) — Horizontal Golden Zodiac Carousel Orbiter!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.530 * total_length
	var vg2_z_end := Z_START - 0.5567 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var carousel_deck := Vector3(4.6, 0.55, 4.6)
	place_plat_sign.call(vg2_z_start + 5.0, -1.0, "ZODIAC CLOUD ABYSS!\nRIDE THE GOLDEN CAROUSEL ACROSS!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), (vg2_y_start + vg2_y_end) * 0.5 + 0.12, vg2_mid_z),
		5.4,
		4,
		carousel_deck,
		func() -> Node3D: return PlatformThemeFactory.make_deck_visual("olympus", carousel_deck),
		{
			"name": "OlympusZodiacCarousel",
			"vertical_wheel": false,
			"speed": 0.72,
			"individual_spin_speed": 0.50,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.63, +6.6m) — Twin Lightning-Temple Spring-Pads!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.63 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "LIGHTNING TEMPLE LEDGE!\nSTEP ON A SPRING-PAD TO VAULT UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.0, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("olympus", 2.2),
			{
				"name": "OlympusLightningSpringPad_%d" % (s_i + 1),
				"callout": "ZEUS SPRING LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.710..0.7385, ~16.5m) — 2 Living Pegasus NPC-Carried Platforms!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.710 * total_length
	var vg3_z_end := Z_START - 0.7385 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var peg_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg3_z_start + 5.2, -1.0, "PEGASUS SKY CHASM!\nRIDE THE WINGED STEEDS ACROSS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg3_z_start, vg3_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg3_y_start, vg3_y_end, frac) + 0.12, cz),
			2.8,
			peg_deck,
			PlatformThemeFactory.make_npc_carrier_visual("olympus", peg_deck),
			{
				"name": "OlympusPegasusCarrier_%d" % (c_i + 1),
				"speed": 1.50,
				"pause_sec": 0.78,
				"phase": 0.0 if c_i == 0 else 4.5,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.795..0.8235, ~16.5m) — 4-Block Olympian Rhythm Phase-Block Bridge!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.795 * total_length
	var vg4_z_end := Z_START - 0.8235 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var phase_size := Vector3(5.0, 0.55, 4.4)
	var phase_fracs: Array[float] = [0.20, 0.40, 0.60, 0.80]
	var phase_x_offs: Array[float] = [-0.9, 0.9, -0.9, 0.9]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "OLYMPIAN RHYTHM BRIDGE!\nHOP TO THE BEAT — ALTERNATING BLOCKS!")

	for p_idx in range(phase_fracs.size()):
		var frac := phase_fracs[p_idx]
		var pz := lerpf(vg4_z_start, vg4_z_end, frac)
		var psp := sample_spine(pz)
		var px := float(psp["x"]) + phase_x_offs[p_idx]
		var py := lerpf(vg4_y_start, vg4_y_end, frac) + 0.12
		var group_idx := p_idx % 2
		var accent := Color(0.28, 0.88, 1.0) if group_idx == 0 else Color(1.0, 0.78, 0.22)
		register_moving_platform(MovingPlatformKit.spawn_phase_block(
			_hazards_root,
			Vector3(px, py, pz),
			phase_size,
			PlatformThemeFactory.make_deck_visual("olympus", phase_size, accent),
			{
				"name": "OlympusPhaseBlock_%d" % (p_idx + 1),
				"group_idx": group_idx,
				"beat_period": 2.5,
				"warn_window": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID GROUND FINALE (t = 0.89) — Overhead Swinging Zeus Pendulum on Grounded Marble Gantry!
	# -------------------------------------------------------------------------
	var pend_z := _nudge_z_outside_chasms(Z_START - 0.89 * total_length, 6.0)
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 6.0
	var pend_bob_r := 1.15
	var pivot_y := pend_y + pend_arm + 1.45
	place_plat_sign.call(pend_z + 5.8, -1.0, "ZEUS ASTROLABE PENDULUM!\nTIME YOUR DASH UNDER THE GOLDEN SWING!")

	# Grounded marble gantry framing the overhead pendulum pivot
	var mat_gantry_marble := make_mat(Color(0.94, 0.91, 0.85), 0.52, 0.08)
	var mat_gantry_gold := make_mat(Color(0.98, 0.82, 0.26), 0.22, 0.88, Color(0.98, 0.78, 0.20), 0.35)
	var gantry_half_x := path_half_width + 1.6
	for side_i in [-1, 1]:
		var gx := pend_x + float(side_i) * gantry_half_x
		var g_bot := sample_surface_y(gx, pend_z) - 1.4
		var g_h := maxf(4.0, (pivot_y + 0.6) - g_bot)
		add_beveled_box(_props_root, Vector3(gx, g_bot + 0.9, pend_z), Vector3(1.8, 1.8, 1.8), mat_gantry_marble, Vector3.ZERO, 0.12, "marble")
		add_fluted_column(_props_root, Vector3(gx, g_bot + g_h * 0.5, pend_z), 0.56, g_h, mat_gantry_marble, 14, Vector3.ZERO, "marble")
		add_torus(_props_root, Vector3(gx, pivot_y + 0.1, pend_z), 0.68, 0.12, mat_gantry_gold, Vector3.ZERO, "metal")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.45, pend_z), Vector3(gantry_half_x * 2.0 + 2.2, 0.82, 1.35), mat_gantry_marble, Vector3.ZERO, 0.10, "marble")
	add_beveled_box(_props_root, Vector3(pend_x, pivot_y + 0.94, pend_z), Vector3(gantry_half_x * 2.0 + 2.4, 0.24, 1.50), mat_gantry_gold, Vector3.ZERO, 0.05, "metal")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pivot_y, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("olympus", pend_arm, pend_bob_r),
		{
			"name": "OlympusZeusPendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 48.0,
			"speed": 1.65,
			"knock_speed": 13.5,
		}
	))


func _build_oracle_column_squeeze(parent: Node3D, center_z: float, used_obs_zs: Array[float]) -> void:
	var squeeze_root := Node3D.new()
	squeeze_root.name = "OracleColumnSqueeze"
	parent.add_child(squeeze_root)

	var mat_marble := make_mat(Color(0.95, 0.92, 0.86), 0.50, 0.08)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.26), 0.22, 0.88, Color(0.98, 0.78, 0.20), 0.45)
	var mat_oracle_glow := make_mat(Color(0.36, 0.92, 1.0), 0.16, 0.15, Color(0.28, 0.88, 1.0), 2.2)

	# 3 staggered pairs of fluted marble Oracle Columns forming a tight slalom corridor
	var gate_specs: Array[Dictionary] = [
		{"dz": 5.5, "slot_x": -0.75, "gap_hw": 1.75},
		{"dz": 0.0, "slot_x": 0.85, "gap_hw": 1.68},
		{"dz": -5.5, "slot_x": -0.65, "gap_hw": 1.72},
	]
	var col_radius := 0.72
	var col_height := 5.6
	for g_idx in range(gate_specs.size()):
		var g: Dictionary = gate_specs[g_idx]
		var gz := center_z + float(g["dz"])
		used_obs_zs.append(gz)
		var gsp := sample_spine(gz)
		var gcx := float(gsp["x"])
		var ghw := float(gsp["half_width"])
		var slot_x := float(g["slot_x"])
		var gap_hw := float(g["gap_hw"])

		# Left and right flanking marble columns pinching the Sacred Way to a tight oracle slot
		var col_offsets: Array[float] = [
			clampf(slot_x - gap_hw - col_radius, -ghw + 0.6, ghw - 0.6),
			clampf(slot_x + gap_hw + col_radius, -ghw + 0.6, ghw - 0.6),
		]
		for c_i in range(col_offsets.size()):
			var wx := gcx + col_offsets[c_i]
			var wy := sample_surface_y(wx, gz) - 0.25
			var col_pos := Vector3(wx, wy, gz)
			add_beveled_box(squeeze_root, col_pos + Vector3(0.0, 0.35, 0.0), Vector3(1.75, 0.9, 1.75), mat_marble, Vector3.ZERO, 0.10, "marble")
			add_torus(squeeze_root, col_pos + Vector3(0.0, 0.82, 0.0), col_radius + 0.12, 0.11, mat_gold, Vector3.ZERO, "metal")
			add_fluted_column(squeeze_root, col_pos + Vector3(0.0, 0.8 + col_height * 0.5, 0.0), col_radius, col_height, mat_marble, 14, Vector3.ZERO, "marble")
			add_torus(squeeze_root, col_pos + Vector3(0.0, 0.78 + col_height, 0.0), col_radius + 0.10, 0.10, mat_gold, Vector3.ZERO, "metal")
			add_sphere(squeeze_root, col_pos + Vector3(0.0, 1.25 + col_height, 0.0), 0.36, mat_oracle_glow)

			# Solid Jolt-safe StaticBody3D collider so oversized legs genuinely snag unless shrunk!
			var body := StaticBody3D.new()
			body.name = "OracleColCollider_%d_%d" % [g_idx, c_i]
			body.collision_layer = 1
			body.collision_mask = 0
			body.position = col_pos + Vector3(0.0, col_height * 0.5 + 0.4, 0.0)
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = col_radius + 0.06
			cyl.height = col_height + 0.8
			cs.shape = cyl
			body.add_child(cs)
			squeeze_root.add_child(body)

		# Overhead golden lintel arch framing the narrow Oracle Squeeze (clear at y = 6.2m)
		var arch_y := sample_surface_y(gcx + slot_x, gz) + 6.0
		add_curved_arch(squeeze_root, Vector3(gcx + slot_x, arch_y, gz), (gap_hw + col_radius) * 2.0, 1.4, 0.42, 0.78, mat_gold, Vector3.ZERO, "metal")


func _create_zeus_updraft_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ZeusStormUpdraft_%d" % idx
	var mat_marble := make_mat(Color(0.94, 0.91, 0.85), 0.48, 0.08)
	var mat_gold := make_mat(Color(0.98, 0.84, 0.28), 0.20, 0.90, Color(1.0, 0.82, 0.22), 0.65)
	var mat_wind := make_mat(Color(0.45, 0.94, 1.0), 0.14, 0.10, Color(0.32, 0.90, 1.0), 2.6, 0.58)
	var mat_bolt := make_mat(Color(1.0, 0.96, 0.58), 0.10, 0.20, Color(1.0, 0.90, 0.36), 3.0)

	# Grounded marble storm-vent ring & ascending electric-cyan updraft vortex rings
	add_fluted_column(root, Vector3(0.0, 0.18, 0.0), 1.35, 0.55, mat_marble, 16, Vector3.ZERO, "marble")
	add_torus(root, Vector3(0.0, 0.46, 0.0), 1.28, 0.14, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(root, Vector3(0.0, 1.85, 0.0), 1.15, 0.68, 2.9, mat_wind)
	add_torus(root, Vector3(0.0, 1.15, 0.0), 1.12, 0.10, mat_wind, Vector3(6.0, 0.0, 0.0), "energy")
	add_torus(root, Vector3(0.0, 2.10, 0.0), 1.36, 0.11, mat_bolt, Vector3(-6.0, 0.0, 4.0), "energy")
	add_torus(root, Vector3(0.0, 3.05, 0.0), 1.58, 0.09, mat_wind, Vector3(5.0, 0.0, -5.0), "energy")
	return root


func _create_bronze_harpy_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "BronzeHarpy_%d" % idx
	var mat_bronze := make_mat(Color(0.72, 0.48, 0.19), 0.30, 0.80)
	var mat_dark_bronze := make_mat(Color(0.42, 0.28, 0.12), 0.38, 0.74)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.24), 0.22, 0.88, Color(0.98, 0.78, 0.20), 0.35)
	var mat_eye := make_mat(Color(1.0, 0.92, 0.28), 0.14, 0.10, Color(1.0, 0.86, 0.20), 2.2)

	# Curved bronze talons grounded at y = 0
	for sx in [-0.18, 0.18]:
		add_cylinder(root, Vector3(sx, 0.18, 0.0), 0.045, 0.055, 0.36, mat_dark_bronze)
		add_prism(root, Vector3(sx, 0.05, 0.12), Vector3(0.12, 0.08, 0.18), mat_gold, Vector3(90.0, 0.0, 0.0))

	# Sculpted bronze-feathered body & tail fan
	add_sphere(root, Vector3(0.0, 0.62, 0.0), 0.32, mat_bronze, Vector3(0.95, 1.15, 1.10))
	add_prism(root, Vector3(0.0, 0.42, -0.36), Vector3(0.42, 0.34, 0.12), mat_dark_bronze, Vector3(-42.0, 0.0, 0.0))

	# Swept gleaming bronze & gold wings
	for side_i in [-1, 1]:
		var s := float(side_i)
		add_capsule(root, Vector3(s * 0.56, 0.76, -0.04), 0.12, 0.78, mat_bronze, Vector3(12.0, 0.0, -s * 62.0))
		add_prism(root, Vector3(s * 0.88, 0.94, -0.08), Vector3(0.32, 0.52, 0.08), mat_gold, Vector3(8.0, 0.0, -s * 54.0))

	# Fierce harpy head facing +Z with glowing gold eyes, hooked beak & feathered crest
	add_sphere(root, Vector3(0.0, 1.06, 0.12), 0.22, mat_bronze)
	add_sphere(root, Vector3(-0.10, 1.10, 0.30), 0.055, mat_eye)
	add_sphere(root, Vector3(0.10, 1.10, 0.30), 0.055, mat_eye)
	add_prism(root, Vector3(0.0, 1.00, 0.38), Vector3(0.14, 0.24, 0.16), mat_gold, Vector3(105.0, 0.0, 0.0))
	add_prism(root, Vector3(0.0, 1.28, 0.02), Vector3(0.16, 0.28, 0.22), mat_gold, Vector3(-24.0, 0.0, 0.0))
	return root


func _create_minotaur_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "MarbleMinotaur_%d" % idx
	var mat_marble := make_mat(Color(0.95, 0.93, 0.88), 0.45, 0.08)
	var mat_marble_shade := make_mat(Color(0.82, 0.79, 0.74), 0.55, 0.08)
	var mat_bronze := make_mat(Color(0.70, 0.46, 0.18), 0.28, 0.82)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.26), 0.22, 0.88, Color(0.96, 0.76, 0.20), 0.35)
	var mat_crimson := make_mat(Color(0.74, 0.16, 0.14), 0.65, 0.12)
	var mat_eye := make_mat(Color(1.0, 0.52, 0.14), 0.15, 0.10, Color(1.0, 0.46, 0.08), 2.4)

	# Towering marble legs & bronze greaves grounded at y = 0
	for sx in [-0.36, 0.36]:
		add_cylinder(root, Vector3(sx, 0.44, 0.0), 0.16, 0.18, 0.88, mat_bronze)
		add_cylinder(root, Vector3(sx, 1.04, 0.0), 0.19, 0.17, 0.42, mat_marble)

	# Muscular white-marble torso, crimson sash & gilded bronze breastplate
	add_beveled_box(root, Vector3(0.0, 1.26, 0.0), Vector3(0.92, 0.26, 0.54), mat_crimson, Vector3.ZERO, 0.05, "cloth")
	add_beveled_box(root, Vector3(0.0, 1.78, 0.0), Vector3(1.16, 0.92, 0.64), mat_marble, Vector3.ZERO, 0.12, "marble")
	add_beveled_box(root, Vector3(0.0, 1.82, 0.33), Vector3(0.94, 0.68, 0.10), mat_gold, Vector3.ZERO, 0.04, "metal")

	# Massive marble arms & double-headed bronze labrys battle axe
	for side_i in [-1, 1]:
		var s := float(side_i)
		add_sphere(root, Vector3(s * 0.74, 2.12, 0.0), 0.28, mat_bronze)
		add_capsule(root, Vector3(s * 0.84, 1.66, 0.18), 0.16, 0.74, mat_marble, Vector3(-22.0, 0.0, -s * 14.0))
	add_cylinder(root, Vector3(0.96, 1.64, 0.56), 0.055, 0.055, 1.95, mat_bronze, Vector3(18.0, 0.0, 0.0))
	add_prism(root, Vector3(0.96, 2.38, 0.78), Vector3(0.72, 0.46, 0.10), mat_gold, Vector3(18.0, 90.0, 0.0))

	# Bull-headed marble skull facing +Z with glowing eyes, golden torus nose ring & sweeping bronze horns
	add_sphere(root, Vector3(0.0, 2.48, 0.12), 0.36, mat_marble, Vector3(0.96, 0.95, 1.24))
	add_beveled_box(root, Vector3(0.0, 2.38, 0.46), Vector3(0.36, 0.28, 0.30), mat_marble_shade, Vector3.ZERO, 0.06, "marble")
	add_torus(root, Vector3(0.0, 2.24, 0.65), 0.10, 0.028, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
	add_sphere(root, Vector3(-0.16, 2.54, 0.42), 0.065, mat_eye)
	add_sphere(root, Vector3(0.16, 2.54, 0.42), 0.065, mat_eye)
	for side_i in [-1, 1]:
		var s := float(side_i)
		add_horn(root, Vector3(s * 0.32, 2.60, 0.14), 0.11, 0.76, mat_bronze, 0.62, Vector3(18.0, -s * 18.0, -s * 68.0), "metal")
		add_torus(root, Vector3(s * 0.38, 2.62, 0.15), 0.105, 0.025, mat_gold, Vector3(0.0, 0.0, -s * 66.0), "metal")
	return root


func _create_golden_pendulum_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "GoldenTemplePendulum_%d" % idx
	var mat_marble := make_mat(Color(0.94, 0.91, 0.85), 0.52, 0.06)
	var mat_bronze := make_mat(Color(0.70, 0.46, 0.18), 0.28, 0.82)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.26), 0.20, 0.90, Color(1.0, 0.82, 0.22), 0.55)

	# Grounded fluted marble & gold central altar pedestal
	add_fluted_column(root, Vector3(0.0, 0.36, 0.0), 0.54, 1.35, mat_marble, 12, Vector3.ZERO, "marble")
	add_torus(root, Vector3(0.0, 1.02, 0.0), 0.46, 0.08, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(root, Vector3(0.0, 1.25, 0.0), 0.32, 0.38, 0.95, mat_bronze)
	add_ornate_dome(root, Vector3(0.0, 1.68, 0.0), 0.38, 0.38, mat_gold, 10, "metal")

	# Sweeping gilded temple pendulum arms & crescent blades spanning across the causeway
	add_beveled_box(root, Vector3(0.0, 1.08, 0.0), Vector3(6.8, 0.24, 0.24), mat_bronze, Vector3.ZERO, 0.05, "metal")
	add_beveled_box(root, Vector3(0.0, 1.08, 0.0), Vector3(6.4, 0.12, 0.30), mat_gold, Vector3.ZERO, 0.03, "metal")
	for side_i in [-1, 1]:
		var sx := float(side_i)
		add_prism(root, Vector3(sx * 3.25, 1.08, 0.0), Vector3(0.55, 1.15, 0.20), mat_gold, Vector3(0.0, 0.0, -sx * 90.0))
		add_torus(root, Vector3(sx * 1.85, 1.08, 0.0), 0.24, 0.06, mat_gold, Vector3(0.0, 0.0, 90.0), "metal")
	return root


func _create_lightning_pillar_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ZeusLightningPillar_%d" % idx
	var mat_marble := make_mat(Color(0.94, 0.91, 0.85), 0.50, 0.08)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.26), 0.22, 0.88, Color(0.98, 0.78, 0.20), 0.45)
	var mat_cyan := make_mat(Color(0.32, 0.94, 1.0), 0.12, 0.15, Color(0.24, 0.90, 1.0), 2.8)
	var mat_bolt := make_mat(Color(1.0, 0.96, 0.58), 0.10, 0.25, Color(1.0, 0.90, 0.36), 3.0)

	# Grounded fluted marble & gilded conductor plinth
	add_fluted_column(root, Vector3(0.0, 0.22, 0.0), 0.98, 0.95, mat_marble, 14, Vector3.ZERO, "marble")
	add_torus(root, Vector3(0.0, 0.72, 0.0), 0.88, 0.11, mat_gold, Vector3.ZERO, "metal")
	# Electric cyan-gold energy core & torus shockwave ring
	add_cylinder(root, Vector3(0.0, 1.48, 0.0), 0.34, 0.48, 1.45, mat_cyan)
	add_torus(root, Vector3(0.0, 0.96, 0.0), 1.32, 0.09, mat_cyan, Vector3.ZERO, "energy")
	# Crackling zigzag Zeus lightning bolt rising vertically
	add_beveled_box(root, Vector3(-0.18, 1.45, 0.0), Vector3(0.20, 0.95, 0.18), mat_bolt, Vector3(0.0, 0.0, -24.0), 0.04, "energy")
	add_beveled_box(root, Vector3(0.14, 2.05, 0.0), Vector3(0.18, 0.85, 0.18), mat_bolt, Vector3(0.0, 0.0, 26.0), 0.04, "energy")
	add_prism(root, Vector3(-0.04, 2.65, 0.0), Vector3(0.42, 0.72, 0.22), mat_bolt, Vector3(0.0, 0.0, -14.0))
	return root


func _add_olympic_brazier(
	parent: Node3D,
	pos: Vector3,
	mat_bronze: Material,
	mat_gold: Material,
	mat_flame: Material,
	s: float = 1.0,
	mat_core: Material = null
) -> void:
	# Fluted bronze pedestal + torus base/rim rings + flared bronze basin
	add_torus(parent, pos + Vector3(0.0, 0.08 * s, 0.0), 0.42 * s, 0.08 * s, mat_bronze, Vector3.ZERO, "metal")
	add_fluted_column(parent, pos + Vector3(0.0, 0.58 * s, 0.0), 0.28 * s, 1.08 * s, mat_bronze, 10, Vector3.ZERO, "metal")
	add_cylinder(parent, pos + Vector3(0.0, 1.28 * s, 0.0), 0.68 * s, 0.30 * s, 0.45 * s, mat_bronze)
	add_torus(parent, pos + Vector3(0.0, 1.52 * s, 0.0), 0.68 * s, 0.08 * s, mat_gold, Vector3.ZERO, "metal")
	# Fiery faceted crystal flames
	add_prism(parent, pos + Vector3(0.0, 2.02 * s, 0.0), Vector3(0.62 * s, 1.05 * s, 0.62 * s), mat_flame, Vector3(0.0, 24.0, 0.0))
	var inner_mat: Material = mat_core if mat_core != null else mat_gold
	add_prism(parent, pos + Vector3(0.0, 1.92 * s, 0.0), Vector3(0.36 * s, 0.85 * s, 0.36 * s), inner_mat, Vector3(0.0, -32.0, 8.0))


func _add_amphora(parent: Node3D, pos: Vector3, mat_clay: Material, mat_trim: Material, s: float) -> void:
	# Sculpted Greek terracotta amphora urn with torus foot/neck/lip rings & curved twin handles
	add_torus(parent, pos + Vector3(0.0, 0.08 * s, 0.0), 0.22 * s, 0.055 * s, mat_trim, Vector3.ZERO, "metal")
	add_cylinder(parent, pos + Vector3(0.0, 0.18 * s, 0.0), 0.18 * s, 0.24 * s, 0.24 * s, mat_clay)
	add_sphere(parent, pos + Vector3(0.0, 0.68 * s, 0.0), 0.44 * s, mat_clay, Vector3(0.88, 1.22, 0.88))
	add_torus(parent, pos + Vector3(0.0, 1.04 * s, 0.0), 0.27 * s, 0.045 * s, mat_trim, Vector3.ZERO, "metal")
	add_cylinder(parent, pos + Vector3(0.0, 1.24 * s, 0.0), 0.21 * s, 0.16 * s, 0.36 * s, mat_clay)
	add_torus(parent, pos + Vector3(0.0, 1.44 * s, 0.0), 0.24 * s, 0.055 * s, mat_trim, Vector3.ZERO, "metal")
	# Twin curved Greek amphora handles arching from shoulder to neck
	add_torus(parent, pos + Vector3(-0.30 * s, 1.10 * s, 0.0), 0.18 * s, 0.038 * s, mat_clay, Vector3(90.0, 0.0, 0.0), "terracotta")
	add_torus(parent, pos + Vector3(0.30 * s, 1.10 * s, 0.0), 0.18 * s, 0.038 * s, mat_clay, Vector3(90.0, 0.0, 0.0), "terracotta")


func _add_cypress_tree(
	parent: Node3D,
	pos: Vector3,
	height: float,
	mat_trunk: Material,
	mat_dark: Material,
	mat_mid: Material
) -> void:
	# Tapered trunk + curved root buttresses + scalloped tiered Mediterranean cypress spire
	add_cylinder(parent, pos + Vector3(0.0, 0.95, 0.0), 0.22, 0.38, 3.1, mat_trunk)
	for r_i in range(3):
		var yaw := float(r_i) * 120.0
		var rad := deg_to_rad(yaw)
		add_horn(parent, pos + Vector3(cos(rad) * 0.22, 0.35, sin(rad) * 0.22), 0.14, 0.95, mat_trunk, 0.45, Vector3(115.0, yaw, 0.0), "wood")
	add_pine_tier(parent, pos + Vector3(0.0, 1.8 + height * 0.24, 0.0), 0.55, 1.38, height * 0.42, mat_dark, 8, Vector3.ZERO, "foliage")
	add_pine_tier(parent, pos + Vector3(0.0, 2.0 + height * 0.50, 0.0), 0.32, 1.08, height * 0.40, mat_mid, 8, Vector3(0.0, 22.0, 0.0), "foliage")
	add_pine_tier(parent, pos + Vector3(0.0, 2.2 + height * 0.74, 0.0), 0.06, 0.66, height * 0.34, mat_dark, 7, Vector3(0.0, 44.0, 0.0), "foliage")


func _add_olive_tree(
	parent: Node3D,
	pos: Vector3,
	scale_f: float,
	mat_trunk: Material,
	mat_leaf: Material,
	mat_silver: Material,
	seed_val: int
) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	parent.add_child(tree)
	# Gnarled Mediterranean olive trunk + 3 sweeping root buttresses
	add_cylinder(tree, Vector3(0.0, 1.45, 0.0), 0.28, 0.52, 3.4, mat_trunk)
	for r_i in range(3):
		var yaw := float(r_i) * 120.0 + float((seed_val * 29) % 60)
		var rad := deg_to_rad(yaw)
		add_horn(tree, Vector3(cos(rad) * 0.28, 0.45, sin(rad) * 0.28), 0.20, 1.25, mat_trunk, 0.52, Vector3(118.0, yaw, 0.0), "wood")
	# Multi-lobed silvery-green sculpted olive canopy clusters
	add_sculpted_canopy(tree, Vector3(0.0, 3.85, 0.0), 1.95, mat_leaf, seed_val + 1, Vector3(1.24, 0.78, 1.24), "foliage")
	add_sculpted_canopy(tree, Vector3(-1.30, 3.45, 0.65), 1.35, mat_silver, seed_val + 2, Vector3(1.18, 0.76, 1.12), "foliage")
	add_sculpted_canopy(tree, Vector3(1.25, 3.55, -0.58), 1.40, mat_silver, seed_val + 3, Vector3(1.16, 0.78, 1.15), "foliage")
	add_sculpted_canopy(tree, Vector3(0.15, 4.85, 0.18), 1.25, mat_leaf, seed_val + 4, Vector3(1.15, 0.74, 1.15), "foliage")


func _add_cloud_bank(parent: Node3D, pos: Vector3, mat_cloud: Material, s: float) -> void:
	add_sculpted_canopy(parent, pos, 3.2 * s, mat_cloud, 51, Vector3(1.5, 0.62, 1.2), "cloud")
	add_sculpted_canopy(parent, pos + Vector3(-2.8 * s, 0.4 * s, 0.8 * s), 2.4 * s, mat_cloud, 52, Vector3(1.3, 0.65, 1.1), "cloud")
	add_sculpted_canopy(parent, pos + Vector3(2.9 * s, 0.2 * s, -0.7 * s), 2.6 * s, mat_cloud, 53, Vector3(1.35, 0.60, 1.15), "cloud")


func _add_distant_temple(
	parent: Node3D,
	pos: Vector3,
	mat_base: Material,
	mat_col: Material,
	mat_gold: Material,
	domed_sanctuary: bool = false
) -> void:
	var temple := Node3D.new()
	temple.position = pos
	parent.add_child(temple)

	# Deep beveled cliff pedestal anchored into terrain + stepped temple stylobate
	add_beveled_box(temple, Vector3(0.0, -8.0, 0.0), Vector3(13.2, 16.0, 15.2), mat_base, Vector3.ZERO, 0.22, "marble")
	add_beveled_box(temple, Vector3(0.0, 0.5, 0.0), Vector3(10.8, 1.0, 12.8), mat_col, Vector3.ZERO, 0.14, "marble")
	# 6 genuine fluted Doric perimeter columns
	for sx in [-4.2, 4.2]:
		for sz in [-4.6, 0.0, 4.6]:
			add_fluted_column(temple, Vector3(sx, 3.8, sz), 0.48, 5.6, mat_col, 12, Vector3.ZERO, "marble")
	# Beveled entablature + gold frieze & classical triangular pediment or domed sanctuary
	add_beveled_box(temple, Vector3(0.0, 6.95, 0.0), Vector3(10.4, 0.85, 12.0), mat_col, Vector3.ZERO, 0.12, "marble")
	add_beveled_box(temple, Vector3(0.0, 7.45, 0.0), Vector3(10.6, 0.25, 12.2), mat_gold, Vector3.ZERO, 0.06, "metal")
	if domed_sanctuary:
		add_torus(temple, Vector3(0.0, 7.65, 0.0), 4.4, 0.32, mat_gold, Vector3.ZERO, "metal")
		add_ornate_dome(temple, Vector3(0.0, 7.65, 0.0), 4.35, 3.85, mat_gold, 16, "metal")
	else:
		add_prism(temple, Vector3(0.0, 8.85, 0.0), Vector3(11.0, 2.6, 12.0), mat_base)


func _build_summit_zeus_arch(
	parent: Node3D,
	summit_pos: Vector3,
	mat_marble: Material,
	mat_marble_warm: Material,
	mat_gold: Material,
	mat_bronze: Material,
	mat_fire_outer: Material,
	mat_fire_core: Material,
	mat_lightning: Material,
	mat_cloud_gold: Material
) -> void:
	var arch := Node3D.new()
	arch.name = "ZeusThunderboltTriumphalArch"
	arch.position = summit_pos + Vector3(0.0, 0.0, -1.2)
	parent.add_child(arch)

	var span_x := path_half_width + 2.4
	# Twin monumental fluted Corinthian marble & gold piers flanking the summit entrance (well outside path)
	for side_i in [-1, 1]:
		var sx := float(side_i) * span_x
		add_beveled_box(arch, Vector3(sx, 0.8, 0.0), Vector3(3.1, 1.6, 3.3), mat_marble_warm, Vector3.ZERO, 0.16, "marble")
		for dx_c in [-0.72, 0.72]:
			add_torus(arch, Vector3(sx + dx_c, 1.68, 0.0), 0.64, 0.13, mat_gold, Vector3.ZERO, "metal")
			add_fluted_column(arch, Vector3(sx + dx_c, 5.55, 0.0), 0.56, 7.7, mat_marble, 16, Vector3.ZERO, "marble")
			add_torus(arch, Vector3(sx + dx_c, 9.35, 0.0), 0.62, 0.13, mat_gold, Vector3.ZERO, "metal")
		add_beveled_box(arch, Vector3(sx, 9.75, 0.0), Vector3(3.2, 0.68, 3.1), mat_gold, Vector3.ZERO, 0.12, "metal")
		# Giant Olympic cauldrons flanking Zeus's Arch (grounded to exact terrain outside SummitPad)
		var cb_x := sx + float(side_i) * 2.2
		var cb_z := 2.2
		var cb_y := sample_surface_y(arch.position.x + cb_x, arch.position.z + cb_z) - arch.position.y - 0.15
		_add_olympic_brazier(arch, Vector3(cb_x, cb_y, cb_z), mat_bronze, mat_gold, mat_fire_outer, 1.45, mat_fire_core)
		# Radiant golden summit clouds framing the Throne of Olympus
		_add_cloud_bank(arch, Vector3(sx + float(side_i) * 8.5, -1.5, -7.0), mat_cloud_gold, 1.65)

	# Grand curved Olympian triumphal portal arch + beveled entablature + pediment (clearance >= 9.2m)
	add_curved_arch(arch, Vector3(0.0, 9.35, 0.0), span_x * 2.0, 2.75, 1.15, 2.55, mat_marble, Vector3.ZERO, "marble")
	add_curved_arch(arch, Vector3(0.0, 9.35, 0.0), span_x * 2.0 + 0.45, 3.10, 0.36, 2.78, mat_gold, Vector3.ZERO, "metal")
	add_beveled_box(arch, Vector3(0.0, 12.35, 0.0), Vector3(span_x * 2.0 + 3.9, 1.25, 2.85), mat_marble, Vector3.ZERO, 0.14, "marble")
	add_beveled_box(arch, Vector3(0.0, 13.10, 0.0), Vector3(span_x * 2.0 + 4.2, 0.38, 3.05), mat_gold, Vector3.ZERO, 0.07, "metal")
	add_prism(arch, Vector3(0.0, 14.65, 0.0), Vector3(span_x * 2.0 + 3.9, 2.85, 2.45), mat_marble_warm)
	# Ornate ribbed golden Pantheon sanctuary dome crowning the Summit Triumphal Arch
	add_torus(arch, Vector3(0.0, 13.35, -0.4), 3.45, 0.26, mat_gold, Vector3.ZERO, "metal")
	add_ornate_dome(arch, Vector3(0.0, 13.35, -0.4), 3.35, 2.95, mat_gold, 16, "metal")

	# Sculpted glowing Zeus Thunderbolt crowning the Pantheon Arch!
	add_beveled_box(arch, Vector3(-0.35, 16.5, 0.2), Vector3(0.45, 2.2, 0.35), mat_lightning, Vector3(0.0, 0.0, -24.0), 0.08, "energy")
	add_beveled_box(arch, Vector3(0.15, 17.7, 0.2), Vector3(0.42, 1.9, 0.35), mat_lightning, Vector3(0.0, 0.0, 28.0), 0.08, "energy")
	add_prism(arch, Vector3(0.55, 18.9, 0.2), Vector3(0.70, 1.4, 0.38), mat_lightning, Vector3(0.0, 0.0, -22.0))
