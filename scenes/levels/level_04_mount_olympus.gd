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
		"guard_curb_height": 0.38,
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
		"boulder_ts": [0.24, 0.41, 0.59, 0.77, 0.91],
		"slip_ts": [0.21, 0.39, 0.57, 0.75, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_04_mount_olympus",
		"sky_top": Color(0.16, 0.35, 0.72),
		"sky_horizon": Color(0.98, 0.78, 0.46),
		"ground_bottom": Color(0.13, 0.11, 0.16),
		"ground_horizon": Color(0.78, 0.65, 0.48),
		"sun_angle_max": 28.0,
		"sky_energy": 1.15,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.28,
		"cloud_drift_speed": 0.0032,
		"cloud_lit_color": Color(1.0, 0.94, 0.78),
		"cloud_shadow_color": Color(0.38, 0.40, 0.54),
		"cloud_silver_lining": 1.05,
		"sun_azimuth_deg": -34.0,
		"sun_elevation_deg": 24.0,
		"sun_disc_color": Color(1.0, 0.92, 0.68),
		"sun_disc_intensity": 3.0,
		"mie_intensity": 0.24,
		"horizon_haze_color": Color(0.98, 0.86, 0.64),
		"horizon_haze_strength": 0.24,
		"ground_mist_color": Color(0.98, 0.92, 0.80),
		"ambient_sky_contrib": 0.85,
		"ambient_color": Color(0.92, 0.80, 0.62),
		"ambient_energy": 0.74,
		"fog_enabled": true,
		"fog_color": Color(0.95, 0.85, 0.68),
		"fog_density": 0.0018,
		"fog_depth_begin": 60.0,
		"fog_depth_end": 660.0,
		"fog_aerial": 0.52,
		"glow_enabled": true,
		"glow_intensity": 0.68,
		"glow_bloom": 0.22,
		"sun_color": Color(1.0, 0.90, 0.68),
		"sun_energy": 1.65,
		"sun_rot_deg": Vector3(-26.0, 34.0, 0.0),
	})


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

	# 1-4. Adorable mini golden winged sandals resting cleanly at y = 0 + bronze legs
	for side_i in [-1, 1]:
		var sx := float(side_i) * 0.23
		# Sandal sole at y = 0.0..0.08
		add_box(root, Vector3(sx, 0.04, 0.05), Vector3(0.22, 0.08, 0.34), mat_gold)
		# Tiny golden ankle wing flaring outward from each sandal
		add_prism(
			root,
			Vector3(sx + float(side_i) * 0.15, 0.14, -0.02),
			Vector3(0.18, 0.14, 0.06),
			mat_gold,
			Vector3(0.0, float(side_i) * -18.0, float(side_i) * -42.0)
		)
		# Sturdy bronze owl leg
		add_cylinder(root, Vector3(sx, 0.22, 0.0), 0.055, 0.065, 0.30, mat_bronze)

	# 5. Sculpted marble owl belly/torso
	add_sphere(root, Vector3(0.0, 0.84, 0.0), 0.52, mat_marble, Vector3(0.96, 1.18, 0.88))

	# 6. Gleaming bronze feathered back mantle
	add_sphere(root, Vector3(0.0, 0.90, -0.14), 0.48, mat_bronze, Vector3(0.95, 1.08, 0.72))

	# 7. Tail feathers tucked behind (-Z)
	add_prism(root, Vector3(0.0, 0.44, -0.44), Vector3(0.46, 0.38, 0.18), mat_bronze, Vector3(-35.0, 0.0, 0.0))

	# 8. Tiny emerald-olive laurel sash draped diagonally across the chest
	add_box(root, Vector3(0.0, 0.88, 0.40), Vector3(0.76, 0.12, 0.10), mat_laurel, Vector3(0.0, 0.0, -30.0))

	# 9-10. Spread gleaming bronze wings angled heroically outward
	add_capsule(root, Vector3(-0.62, 0.98, -0.04), 0.16, 0.86, mat_bronze, Vector3(8.0, 0.0, 52.0))
	add_capsule(root, Vector3(0.62, 0.98, -0.04), 0.16, 0.86, mat_bronze, Vector3(8.0, 0.0, -52.0))

	# 11. Sculpted marble owl head centered at y = 1.66 facing +Z
	add_sphere(root, Vector3(0.0, 1.66, 0.04), 0.40, mat_marble, Vector3(1.06, 0.96, 0.96))

	# 12-13. Feathery bronze ear tufts perched atop the head
	add_prism(root, Vector3(-0.27, 2.04, 0.02), Vector3(0.18, 0.30, 0.16), mat_bronze, Vector3(0.0, 0.0, 26.0))
	add_prism(root, Vector3(0.27, 2.04, 0.02), Vector3(0.18, 0.30, 0.16), mat_bronze, Vector3(0.0, 0.0, -26.0))

	# 14-19. Big expressive golden-rimmed owl eyes facing +Z
	for side_i in [-1, 1]:
		var ex := float(side_i) * 0.17
		# Golden outer eye rim
		add_cylinder(root, Vector3(ex, 1.70, 0.36), 0.155, 0.155, 0.08, mat_gold, Vector3(90.0, 0.0, 0.0))
		# Luminous eye disc
		add_sphere(root, Vector3(ex, 1.70, 0.39), 0.115, mat_eye_glow, Vector3(1.0, 1.0, 0.55))
		# Expressive dark pupil
		add_sphere(root, Vector3(ex, 1.70, 0.44), 0.058, mat_pupil, Vector3(1.0, 1.0, 0.55))

	# 20. Curved golden owl beak pointing forward (+Z)
	add_prism(root, Vector3(0.0, 1.54, 0.44), Vector3(0.16, 0.22, 0.22), mat_gold, Vector3(105.0, 0.0, 0.0))

	# 21. Milestone-evolving mythic flair!
	if milestone_idx >= 5:
		# Radiant Olympian crown crest + golden halo at Zeus's Steps & Summit
		add_cylinder(root, Vector3(0.0, 2.18, 0.0), 0.34, 0.34, 0.05, mat_gold, Vector3(10.0, 0.0, 0.0))
		add_prism(root, Vector3(0.0, 2.34, 0.06), Vector3(0.14, 0.32, 0.08), mat_eye_glow, Vector3(0.0, 0.0, -18.0))
	elif milestone_idx >= 3:
		# Gilded victory laurel brow circlet on middle milestones
		add_cylinder(root, Vector3(0.0, 1.92, 0.06), 0.34, 0.36, 0.09, mat_laurel)
	else:
		# Golden bronze chest medallion in the early climb
		add_sphere(root, Vector3(0.0, 0.88, 0.46), 0.10, mat_gold, Vector3(1.0, 1.0, 0.45))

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
			# 15% — GATES OF TARTARUS: Obsidian & bronze Underworld Gate with flaming golden braziers
			for side_i in [-1, 1]:
				var sx := float(side_i) * col_x
				add_box(landmark, Vector3(sx, 0.6, 0.0), Vector3(2.4, 1.2, 2.4), mat_obsidian)
				add_cylinder(landmark, Vector3(sx, 4.7, 0.0), 0.62, 0.78, 7.2, mat_obsidian)
				add_box(landmark, Vector3(sx, 8.4, 0.0), Vector3(1.9, 0.5, 1.9), mat_bronze)
				# Flaming Olympic brazier flanking forward edge
				_add_olympic_brazier(landmark, Vector3(sx + float(side_i) * 1.4, 0.0, 2.4), mat_bronze, mat_gold, mat_flame, 1.15)
			# High overhead Tartarus entablature & triangular Greek pediment (bottom clearance y = 8.4m)
			add_box(landmark, Vector3(0.0, 8.9, 0.0), Vector3(col_x * 2.0 + 3.2, 0.95, 1.8), mat_obsidian)
			add_box(landmark, Vector3(0.0, 9.45, 0.0), Vector3(col_x * 2.0 + 2.4, 0.25, 1.95), mat_gold)
			add_prism(landmark, Vector3(0.0, 10.65, 0.0), Vector3(col_x * 2.0 + 3.4, 2.2, 1.7), mat_marble_trim)

		2:
			# 32% — TEMPLE OF GRIT: Flanking Marble Doric Temple Porticoes
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.5)
				# Stepped stylobate terrace
				add_box(landmark, Vector3(sx, 0.35, 0.0), Vector3(3.2, 0.7, 10.2), mat_marble_trim)
				add_box(landmark, Vector3(sx, 0.8, 0.0), Vector3(2.6, 0.35, 9.4), mat_marble)
				# Row of 3 fluted-look Doric columns per portico
				for dz in [-3.4, 0.0, 3.4]:
					add_cylinder(landmark, Vector3(sx, 3.9, dz), 0.42, 0.52, 6.0, mat_marble)
					add_box(landmark, Vector3(sx, 7.05, dz), Vector3(1.25, 0.35, 1.25), mat_marble_trim)
				# Portico roof entablature + pediment
				add_box(landmark, Vector3(sx, 7.55, 0.0), Vector3(2.6, 0.7, 9.6), mat_marble)
				add_box(landmark, Vector3(sx, 7.95, 0.0), Vector3(2.7, 0.22, 9.7), mat_gold)
				add_prism(landmark, Vector3(sx, 8.85, 0.0), Vector3(2.9, 1.6, 9.6), mat_marble_trim)
				_add_olympic_brazier(landmark, Vector3(sx - float(side_i) * 0.4, 0.0, 5.6), mat_bronze, mat_gold, mat_flame, 1.0)

		3:
			# 50% — CLOUD AQUEDUCT: Monumental Sky-High Greek Aqueduct Archway
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.3)
				add_box(landmark, Vector3(sx, 4.4, 0.0), Vector3(2.2, 8.8, 2.6), mat_marble)
				add_box(landmark, Vector3(sx, 8.6, 0.0), Vector3(2.6, 0.5, 3.0), mat_gold)
				# Outer aqueduct buttress pillars marching out over the cliffs
				add_box(landmark, Vector3(sx + float(side_i) * 5.6, 3.0, 0.0), Vector3(1.9, 11.5, 2.2), mat_marble_trim)
				_add_olympic_brazier(landmark, Vector3(sx, 0.0, 2.6), mat_bronze, mat_gold, mat_flame, 1.1)
			# High aqueduct deck & glowing celestial water channel overhead (clearance y = 8.4m)
			add_box(landmark, Vector3(0.0, 9.1, 0.0), Vector3(col_x * 2.0 + 16.0, 1.2, 2.4), mat_marble)
			add_box(landmark, Vector3(0.0, 9.85, -0.95), Vector3(col_x * 2.0 + 16.0, 0.55, 0.35), mat_marble_trim)
			add_box(landmark, Vector3(0.0, 9.85, 0.95), Vector3(col_x * 2.0 + 16.0, 0.55, 0.35), mat_marble_trim)
			add_box(landmark, Vector3(0.0, 9.78, 0.0), Vector3(col_x * 2.0 + 15.4, 0.25, 1.45), mat_water)

		4:
			# 68% — HALL OF HEROES: Marble Amphitheater Terrace & Heroic Colonnade
			for side_i in [-1, 1]:
				var base_x := float(side_i) * (col_x + 0.6)
				# 4 rising amphitheater marble seating tiers outside the road
				for tier in range(4):
					var tx := base_x + float(side_i) * (float(tier) * 1.45)
					var ty := 0.4 + float(tier) * 0.72
					add_box(landmark, Vector3(tx, ty, 0.0), Vector3(1.4, 0.8 + float(tier) * 0.6, 12.6 - float(tier) * 0.6), mat_marble)
				# Upper hero colonnade backing the amphitheater
				var back_x := base_x + float(side_i) * 5.6
				for dz in [-4.0, 0.0, 4.0]:
					add_cylinder(landmark, Vector3(back_x, 5.4, dz), 0.38, 0.46, 5.4, mat_marble_trim)
					add_sphere(landmark, Vector3(back_x, 8.35, dz), 0.42, mat_gold)
				add_box(landmark, Vector3(back_x, 8.1, 0.0), Vector3(1.2, 0.55, 9.6), mat_marble)
				# Ceremonial flaming braziers at front corners
				_add_olympic_brazier(landmark, Vector3(base_x - float(side_i) * 0.4, 0.0, 4.8), mat_bronze, mat_gold, mat_flame, 1.15)
				_add_olympic_brazier(landmark, Vector3(base_x - float(side_i) * 0.4, 0.0, -4.8), mat_bronze, mat_gold, mat_flame, 1.15)

		_:
			# 85% — ZEUS'S STEPS: Golden Olympian Propylaea & Thunderbolt Arch
			for side_i in [-1, 1]:
				var sx := float(side_i) * (col_x + 0.2)
				add_box(landmark, Vector3(sx, 0.6, 0.0), Vector3(2.4, 1.2, 3.0), mat_marble)
				add_cylinder(landmark, Vector3(sx, 4.8, -0.7), 0.48, 0.58, 7.6, mat_marble)
				add_cylinder(landmark, Vector3(sx, 4.8, 0.7), 0.48, 0.58, 7.6, mat_marble)
				add_box(landmark, Vector3(sx, 8.75, 0.0), Vector3(2.2, 0.55, 2.8), mat_gold)
				_add_olympic_brazier(landmark, Vector3(sx + float(side_i) * 1.5, 0.0, 2.2), mat_bronze, mat_gold, mat_flame, 1.3)
			# Golden overhead triumphal arch & glowing sunburst pediment (clearance y = 8.6m)
			add_box(landmark, Vector3(0.0, 9.3, 0.0), Vector3(col_x * 2.0 + 3.4, 1.0, 2.4), mat_marble)
			add_box(landmark, Vector3(0.0, 9.85, 0.0), Vector3(col_x * 2.0 + 3.6, 0.32, 2.6), mat_gold)
			add_prism(landmark, Vector3(0.0, 11.1, 0.0), Vector3(col_x * 2.0 + 3.6, 2.3, 2.0), mat_marble_trim)
			add_sphere(landmark, Vector3(0.0, 11.0, 1.0), 0.75, mat_gold, Vector3(1.0, 1.0, 0.45))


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
	var mat_trunk := make_mat(Color(0.32, 0.22, 0.14), 0.90, 0.0)
	var mat_cloud := make_mat(Color(0.98, 0.96, 0.93), 0.92, 0.0, Color(0.98, 0.92, 0.82), 0.14)
	var mat_cloud_gold := make_mat(Color(0.99, 0.91, 0.76), 0.90, 0.0, Color(1.0, 0.84, 0.56), 0.22)
	var mat_lightning := make_mat(Color(1.0, 0.95, 0.55), 0.12, 0.3, Color(1.0, 0.88, 0.32), 2.6)

	var safe_margin := path_half_width + 2.5
	var z_end := Z_START - total_length + 10.0
	var z := -12.0
	var cluster_idx := 0

	while z >= z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var prog := float(sp["progress"])

		# 1. Fluted marble Doric columns lining the Sacred Way (alternating or paired)
		var col_mat := mat_obsidian if prog < 0.16 else mat_marble
		var cap_mat := mat_bronze if prog < 0.16 else mat_marble_warm
		var col_h := lerpf(5.4, 7.2, prog)
		for side_i in [-1, 1]:
			var offset_x := float(side_i) * (safe_margin + 0.6 + float(absi(cluster_idx + side_i) % 2) * 0.5)
			var col_base := Vector3(cx + offset_x, cy - 0.5, z)
			add_box(parent, col_base + Vector3(0.0, 0.35, 0.0), Vector3(1.35, 0.7, 1.35), cap_mat)
			add_cylinder(parent, col_base + Vector3(0.0, 0.7 + col_h * 0.5, 0.0), 0.38, 0.48, col_h, col_mat)
			add_box(parent, col_base + Vector3(0.0, 0.85 + col_h, 0.0), Vector3(1.25, 0.34, 1.25), mat_gold if prog > 0.65 else cap_mat)

		# 2. Glowing bronze fire braziers with fiery orange crystals every 2 clusters
		if cluster_idx % 2 == 0:
			var b_side := 1.0 if (cluster_idx % 4 == 0) else -1.0
			var b_pos := Vector3(cx + b_side * (safe_margin + 0.1), cy - 0.15, z + 5.5)
			_add_olympic_brazier(parent, b_pos, mat_bronze, mat_gold, mat_fire_outer, 0.92, mat_fire_core)

		# 3. Terracotta amphora clusters tucked outside the curbs on lower & mid slopes
		if prog < 0.78 and cluster_idx % 2 == 1:
			var a_side := -1.0 if (cluster_idx % 4 == 1) else 1.0
			var ax := cx + a_side * (safe_margin + 0.4)
			_add_amphora(parent, Vector3(ax, cy - 0.25, z - 2.6), mat_terracotta, mat_bronze, 1.0)
			_add_amphora(parent, Vector3(ax + a_side * 0.95, cy - 0.45, z - 3.6), mat_terracotta, mat_bronze, 0.78)

		# 4. Mediterranean cypress trees flanking the olive-stone slopes (0.14..0.76)
		if prog >= 0.14 and prog <= 0.76:
			for side_i in [-1, 1]:
				if absi(cluster_idx + side_i) % 2 == 0:
					var tree_x := cx + float(side_i) * (safe_margin + 4.8 + float(cluster_idx % 3) * 2.2)
					var tree_y := cy - 2.4 - float(cluster_idx % 3) * 0.7
					var tree_h := 7.2 + float(absi(cluster_idx * 3 + side_i) % 4) * 1.4
					_add_cypress_tree(parent, Vector3(tree_x, tree_y, z + float(side_i) * 3.5), tree_h, mat_trunk, mat_cypress_dark, mat_cypress_mid)

		# 5. Floating white & golden-hour cumulus cloud banks flanking the upper half of the climb
		if prog >= 0.46:
			for side_i in [-1, 1]:
				var cloud_dist := safe_margin + 9.5 + float(absi(cluster_idx + side_i) % 3) * 5.2
				var cloud_y := cy + lerpf(-4.0, 2.5, (prog - 0.46) / 0.54) + sin(float(cluster_idx) * 1.3) * 2.2
				var c_mat := mat_cloud_gold if (cluster_idx % 2 == 0) else mat_cloud
				_add_cloud_bank(parent, Vector3(cx + float(side_i) * cloud_dist, cloud_y, z), c_mat, 1.0 + prog * 0.45)

		# 6. Distant mythic marble temple silhouettes perched on dramatic Aegean cliffs
		if cluster_idx > 1 and cluster_idx % 6 == 0:
			var t_side := 1.0 if (cluster_idx % 12 == 0) else -1.0
			var temple_pos := Vector3(cx + t_side * (safe_margin + 21.0), cy + 1.5, z - 4.0)
			_add_distant_temple(parent, temple_pos, mat_marble_warm, mat_marble, mat_gold)

		z -= 19.0
		cluster_idx += 1

	# 7. Grand Summit Landmark: Zeus's Thunderbolt Triumphal Arch framing the Throne of Olympus!
	_build_summit_zeus_arch(parent, _summit_pos, mat_marble, mat_marble_warm, mat_gold, mat_bronze, mat_fire_outer, mat_fire_core, mat_lightning, mat_cloud_gold)


func _add_olympic_brazier(
	parent: Node3D,
	pos: Vector3,
	mat_bronze: Material,
	mat_gold: Material,
	mat_flame: Material,
	s: float = 1.0,
	mat_core: Material = null
) -> void:
	# Pedestal + fluted bronze basin
	add_cylinder(parent, pos + Vector3(0.0, 0.55 * s, 0.0), 0.24 * s, 0.42 * s, 1.1 * s, mat_bronze)
	add_cylinder(parent, pos + Vector3(0.0, 1.28 * s, 0.0), 0.68 * s, 0.30 * s, 0.45 * s, mat_bronze)
	add_cylinder(parent, pos + Vector3(0.0, 1.52 * s, 0.0), 0.72 * s, 0.72 * s, 0.10 * s, mat_gold)
	# Fiery faceted crystal flames
	add_prism(parent, pos + Vector3(0.0, 2.02 * s, 0.0), Vector3(0.62 * s, 1.05 * s, 0.62 * s), mat_flame, Vector3(0.0, 24.0, 0.0))
	var inner_mat: Material = mat_core if mat_core != null else mat_gold
	add_prism(parent, pos + Vector3(0.0, 1.92 * s, 0.0), Vector3(0.36 * s, 0.85 * s, 0.36 * s), inner_mat, Vector3(0.0, -32.0, 8.0))


func _add_amphora(parent: Node3D, pos: Vector3, mat_clay: Material, mat_trim: Material, s: float) -> void:
	add_cylinder(parent, pos + Vector3(0.0, 0.12 * s, 0.0), 0.18 * s, 0.24 * s, 0.24 * s, mat_clay)
	add_sphere(parent, pos + Vector3(0.0, 0.66 * s, 0.0), 0.44 * s, mat_clay, Vector3(0.88, 1.22, 0.88))
	add_cylinder(parent, pos + Vector3(0.0, 1.24 * s, 0.0), 0.22 * s, 0.16 * s, 0.34 * s, mat_clay)
	add_cylinder(parent, pos + Vector3(0.0, 1.42 * s, 0.0), 0.28 * s, 0.24 * s, 0.09 * s, mat_trim)


func _add_cypress_tree(
	parent: Node3D,
	pos: Vector3,
	height: float,
	mat_trunk: Material,
	mat_dark: Material,
	mat_mid: Material
) -> void:
	add_cylinder(parent, pos + Vector3(0.0, 1.2, 0.0), 0.22, 0.34, 2.4, mat_trunk)
	add_cylinder(parent, pos + Vector3(0.0, 2.0 + height * 0.38, 0.0), 0.25, 1.35, height * 0.78, mat_dark)
	add_cylinder(parent, pos + Vector3(0.0, 2.4 + height * 0.56, 0.0), 0.08, 0.95, height * 0.52, mat_mid)


func _add_cloud_bank(parent: Node3D, pos: Vector3, mat_cloud: Material, s: float) -> void:
	add_sphere(parent, pos, 3.2 * s, mat_cloud, Vector3(1.5, 0.62, 1.2))
	add_sphere(parent, pos + Vector3(-2.8 * s, 0.4 * s, 0.8 * s), 2.4 * s, mat_cloud, Vector3(1.3, 0.65, 1.1))
	add_sphere(parent, pos + Vector3(2.9 * s, 0.2 * s, -0.7 * s), 2.6 * s, mat_cloud, Vector3(1.35, 0.60, 1.15))


func _add_distant_temple(
	parent: Node3D,
	pos: Vector3,
	mat_base: Material,
	mat_col: Material,
	mat_gold: Material
) -> void:
	var temple := Node3D.new()
	temple.position = pos
	parent.add_child(temple)

	# Cliff pedestal + temple stylobate
	add_box(temple, Vector3(0.0, -5.0, 0.0), Vector3(13.0, 10.0, 15.0), mat_base)
	add_box(temple, Vector3(0.0, 0.5, 0.0), Vector3(10.8, 1.0, 12.8), mat_col)
	# 6 perimeter Doric columns
	for sx in [-4.2, 4.2]:
		for sz in [-4.6, 0.0, 4.6]:
			add_cylinder(temple, Vector3(sx, 3.8, sz), 0.42, 0.50, 5.6, mat_col)
	# Entablature & classical triangular pediment
	add_box(temple, Vector3(0.0, 6.95, 0.0), Vector3(10.4, 0.85, 12.0), mat_col)
	add_box(temple, Vector3(0.0, 7.45, 0.0), Vector3(10.6, 0.25, 12.2), mat_gold)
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
	# Twin monumental marble & gold piers flanking the summit entrance (well outside path)
	for side_i in [-1, 1]:
		var sx := float(side_i) * span_x
		add_box(arch, Vector3(sx, 0.8, 0.0), Vector3(3.0, 1.6, 3.2), mat_marble_warm)
		add_cylinder(arch, Vector3(sx - 0.65, 5.4, 0.0), 0.50, 0.62, 8.0, mat_marble)
		add_cylinder(arch, Vector3(sx + 0.65, 5.4, 0.0), 0.50, 0.62, 8.0, mat_marble)
		add_box(arch, Vector3(sx, 9.55, 0.0), Vector3(3.1, 0.65, 3.0), mat_gold)
		# Giant Olympic cauldrons flanking Zeus's Arch
		_add_olympic_brazier(arch, Vector3(sx + float(side_i) * 2.2, 0.0, 2.2), mat_bronze, mat_gold, mat_fire_outer, 1.45, mat_fire_core)
		# Radiant golden summit clouds framing the Throne of Olympus
		_add_cloud_bank(arch, Vector3(sx + float(side_i) * 8.5, -1.5, -7.0), mat_cloud_gold, 1.65)

	# High triumphal arch beam & Olympian pediment (unobstructed clearance y >= 9.2m)
	add_box(arch, Vector3(0.0, 10.2, 0.0), Vector3(span_x * 2.0 + 3.8, 1.25, 2.8), mat_marble)
	add_box(arch, Vector3(0.0, 10.95, 0.0), Vector3(span_x * 2.0 + 4.1, 0.36, 3.0), mat_gold)
	add_prism(arch, Vector3(0.0, 12.5, 0.0), Vector3(span_x * 2.0 + 3.8, 2.8, 2.4), mat_marble_warm)

	# Sculpted glowing Zeus Thunderbolt crowning the Triumphal Arch!
	add_box(arch, Vector3(-0.35, 14.3, 0.2), Vector3(0.45, 2.2, 0.35), mat_lightning, Vector3(0.0, 0.0, -24.0))
	add_box(arch, Vector3(0.15, 15.5, 0.2), Vector3(0.42, 1.9, 0.35), mat_lightning, Vector3(0.0, 0.0, 28.0))
	add_prism(arch, Vector3(0.55, 16.7, 0.2), Vector3(0.70, 1.4, 0.38), mat_lightning, Vector3(0.0, 0.0, -22.0))
