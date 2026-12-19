extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 8: 8. Jack's Skyward Beanstalk
## 590m of colossal mossy vines, giant porcelain teacups, golden harps & cloud castles!
## Mascot: Sir Goosey the Golden Goose.


static func get_level_info() -> Dictionary:
	return {
		"id": "giant_beanstalk",
		"name": "8. Jack's Skyward Beanstalk",
		"subtitle": "Magic Vine to the Clouds — 590m of colossal mossy vines & cloud castles!",
		"mascot_name": "Sir Goosey",
		"length_m": 590,
		"height_m": 215,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 590.0,
		"height": 215.0,
		"half_width": 6.2,
		"friction": 0.91,
		"roughness": 0.84,
		"metallic": 0.03,
		"guard_curb_height": 0.40,
		"path_color": Color(0.24, 0.56, 0.22),
		"path_stripe_color": Color(0.58, 0.86, 0.30),
		"shoulder_color": Color(0.36, 0.25, 0.14),
		"slope_color": Color(0.16, 0.44, 0.19),
		"cliff_color": Color(0.92, 0.96, 1.00),
		"pad_color": Color(0.26, 0.54, 0.23),
		"summit_accent": Color(0.98, 0.84, 0.28),
		"mascot_accent": Color(1.00, 0.82, 0.20),
		"opening_sign": "MAGIC BEANS PLANTED!\nDRAG THAT LEG TO THE CLOUDS!",
		"mascot_name": "Sir Goosey",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — MAGIC BEAN SPROUT",
				"sign_text": "TRADED A COW FOR MAGIC BEANS.\nGOT A 590-METER WORKOUT!",
				"mascot_quote": "HONK HONK! UP THE VINE WE GO — THE GIANT'S TREASURE AWAITS!",
				"cheer_quotes": [
					"HONK HONK! UP THE VINE WE GO — THE GIANT'S TREASURE AWAITS!",
					"KEEP MOVING UP 8. JACK'S SKYWARD BEANSTALK!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HOIST THAT THIRD LEG HIGHER THAN A MAGIC SPROUT!",
				],
			},
			{
				"t": 0.32,
				"title": "32% — CANOPY LEAF DECK",
				"sign_text": "DON'T LOOK DOWN AT THE FARM!\nYOU'RE ALREADY ABOVE THE BIRDS!",
				"mascot_quote": "GOLDEN EFFORT, FRIEND! EVEN JACK NEEDED BOTH LEGS NORMAL-SIZED!",
				"cheer_quotes": [
					"GOLDEN EFFORT, FRIEND! EVEN JACK NEEDED BOTH LEGS NORMAL-SIZED!",
					"KEEP MOVING UP 8. JACK'S SKYWARD BEANSTALK!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"LEAF NOTHING BEHIND — EXCEPT GRAVITY!",
				],
			},
			{
				"t": 0.50,
				"title": "50% — THE CLOUD LINE",
				"sign_text": "HALFWAY TO THE SKY KINGDOM!\nWELCOME TO FLUFFY ALTITUDE!",
				"mascot_quote": "HONK-TASTIC! HALFWAY UP THE BEANSTALK — YOUR HEAD'S IN THE CLOUDS!",
				"cheer_quotes": [
					"HONK-TASTIC! HALFWAY UP THE BEANSTALK — YOUR HEAD'S IN THE CLOUDS!",
					"KEEP MOVING UP 8. JACK'S SKYWARD BEANSTALK!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"CUMULUS CLARITY! NOTHING CAN STOP THIS GOOSE-BOOSTED CLIMB!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — GIANT'S TEACUP REST",
				"sign_text": "FEE-FI-FO-FUM!\nI SMELL AN UNSTOPPABLE CLIMBER!",
				"mascot_quote": "KEEP FLAPPING — ER, DRAGGING! THE GOLDEN HARP IS PLAYING YOUR THEME!",
				"cheer_quotes": [
					"KEEP FLAPPING — ER, DRAGGING! THE GOLDEN HARP IS PLAYING YOUR THEME!",
					"KEEP MOVING UP 8. JACK'S SKYWARD BEANSTALK!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ONE SIP OF CLOUD TEA AND STRAIGHT TO THE CASTLE!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — CASTLE DRAWBRIDGE",
				"sign_text": "THE CLOUD KINGDOM TOWERS ABOVE!\nONE FINAL MAGIC HEAVE!",
				"mascot_quote": "ALMOST THERE, HERO! THE GOLDEN EGGS ARE POLISHED JUST FOR YOU!",
				"cheer_quotes": [
					"ALMOST THERE, HERO! THE GOLDEN EGGS ARE POLISHED JUST FOR YOU!",
					"KEEP MOVING UP 8. JACK'S SKYWARD BEANSTALK!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HEAVE HO! THE GIANT'S DRAWBRIDGE IS WIDE OPEN!",
				],
			},
		],
		"summit_title": "CLOUD CASTLE SUMMIT",
		"summit_sign_text": "KING OF THE CLOUDS!\n215m MAGIC BEANSTALK CONQUERED!",
		"summit_mascot_quote": "HONK HONK HOORAY! YOU OUT-CLIMBED THE GIANT AND WON THE GOLDEN CROWN!",
		"boulder_ts": [0.23, 0.41, 0.59, 0.77, 0.92],
		"slip_ts": [0.20, 0.39, 0.57, 0.75, 0.90],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_08_giant_beanstalk",
		"sky_top": Color(0.14, 0.48, 0.92),
		"sky_horizon": Color(0.76, 0.90, 1.00),
		"ground_bottom": Color(0.84, 0.91, 0.98),
		"ground_horizon": Color(0.95, 0.97, 1.00),
		"ground_mist_color": Color(0.95, 0.96, 1.0),
		"sun_angle_max": 26.0,
		"sky_energy": 1.14,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.26,
		"cloud_drift_speed": 0.0040,
		"cloud_lit_color": Color(1.00, 0.96, 0.86),
		"cloud_shadow_color": Color(0.56, 0.66, 0.84),
		"cloud_silver_lining": 0.95,
		"sun_azimuth_deg": -22.0,
		"sun_elevation_deg": 28.0,
		"sun_disc_color": Color(1.00, 0.94, 0.76),
		"sun_disc_intensity": 2.5,
		"mie_intensity": 0.22,
		"horizon_haze_color": Color(0.95, 0.92, 0.84),
		"horizon_haze_strength": 0.22,
		"ambient_sky_contrib": 0.86,
		"ambient_color": Color(0.76, 0.88, 0.98),
		"ambient_energy": 0.78,
		"fog_enabled": true,
		"fog_color": Color(0.88, 0.94, 1.00),
		"fog_density": 0.0016,
		"fog_depth_begin": 75.0,
		"fog_depth_end": 680.0,
		"fog_aerial": 0.52,
		"sun_color": Color(1.00, 0.94, 0.78),
		"sun_energy": 1.55,
		"sun_rot_deg": Vector3(-34.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.68,
		"glow_bloom": 0.22,
	})


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 2.5) * 24.0 + cos(t * TAU * 1.1) * 10.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.15), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	# Sir Goosey the Golden Goose — centered at (0,0,0), feet at y=0, head ~y=1.9, facing +Z.
	var root := Node3D.new()
	root.name = "SirGoosey_%d" % milestone_idx

	var glow_boost := 0.14 + float(clampi(milestone_idx, 1, 6)) * 0.05
	var mat_gold := make_mat(Color(1.00, 0.82, 0.22), 0.22, 0.78, Color(1.00, 0.80, 0.18), glow_boost)
	var mat_gold_bright := make_mat(Color(1.00, 0.91, 0.45), 0.18, 0.82, Color(1.00, 0.88, 0.35), glow_boost + 0.08)
	var mat_orange := make_mat(Color(0.98, 0.46, 0.08), 0.42, 0.05)
	var mat_white := make_mat(Color(0.99, 0.99, 0.99), 0.25, 0.0)
	var mat_pupil := make_mat(Color(0.06, 0.07, 0.10), 0.15, 0.1)
	var mat_ruby := make_mat(Color(0.92, 0.10, 0.22), 0.14, 0.35, Color(0.98, 0.16, 0.28), 0.55)

	# Webbed orange feet resting cleanly at y = 0.0
	add_box(root, Vector3(-0.22, 0.04, 0.10), Vector3(0.24, 0.08, 0.36), mat_orange, Vector3(0.0, 12.0, 0.0))
	add_box(root, Vector3(0.22, 0.04, 0.10), Vector3(0.24, 0.08, 0.36), mat_orange, Vector3(0.0, -12.0, 0.0))
	add_cylinder(root, Vector3(-0.20, 0.26, 0.02), 0.055, 0.06, 0.40, mat_orange)
	add_cylinder(root, Vector3(0.20, 0.26, 0.02), 0.055, 0.06, 0.40, mat_orange)

	# Chubby gleaming golden body & pale-gold chest plumage
	add_sphere(root, Vector3(0.0, 0.76, -0.04), 0.50, mat_gold, Vector3(0.92, 0.82, 1.24))
	add_sphere(root, Vector3(0.0, 0.78, 0.28), 0.34, mat_gold_bright, Vector3(0.86, 0.85, 0.76))

	# Perky upturned golden tail feathers
	add_prism(root, Vector3(0.0, 0.92, -0.68), Vector3(0.32, 0.36, 0.38), mat_gold_bright, Vector3(-42.0, 0.0, 0.0))

	# Flapping mini golden wings (angled cheerfully outward)
	add_sphere(root, Vector3(-0.56, 0.90, -0.02), 0.28, mat_gold_bright, Vector3(0.45, 0.85, 1.35))
	add_sphere(root, Vector3(0.56, 0.90, -0.02), 0.28, mat_gold_bright, Vector3(0.45, 0.85, 1.35))
	add_prism(root, Vector3(-0.74, 1.04, -0.14), Vector3(0.22, 0.34, 0.18), mat_gold, Vector3(-16.0, 0.0, 42.0))
	add_prism(root, Vector3(0.74, 1.04, -0.14), Vector3(0.22, 0.34, 0.18), mat_gold, Vector3(-16.0, 0.0, -42.0))

	# Graceful S-curved golden neck
	add_capsule(root, Vector3(0.0, 1.24, 0.32), 0.14, 0.56, mat_gold, Vector3(-22.0, 0.0, 0.0))
	add_capsule(root, Vector3(0.0, 1.60, 0.25), 0.125, 0.52, mat_gold, Vector3(14.0, 0.0, 0.0))

	# Rounded golden head facing +Z
	add_sphere(root, Vector3(0.0, 1.88, 0.28), 0.24, mat_gold, Vector3(0.95, 0.96, 1.08))

	# Expressive cartoon eyes on front-sides of head
	add_sphere(root, Vector3(-0.13, 1.94, 0.45), 0.065, mat_white)
	add_sphere(root, Vector3(0.13, 1.94, 0.45), 0.065, mat_white)
	add_sphere(root, Vector3(-0.13, 1.94, 0.50), 0.036, mat_pupil)
	add_sphere(root, Vector3(0.13, 1.94, 0.50), 0.036, mat_pupil)

	# Bright orange goose beak (upper + lower bill) pointing toward +Z
	add_box(root, Vector3(0.0, 1.86, 0.60), Vector3(0.20, 0.09, 0.34), mat_orange, Vector3(6.0, 0.0, 0.0))
	add_box(root, Vector3(0.0, 1.79, 0.56), Vector3(0.16, 0.06, 0.26), mat_orange, Vector3(-10.0, 0.0, 0.0))

	# Tiny ruby-studded royal crown perched atop head
	var crown_y := 2.13
	add_cylinder(root, Vector3(0.0, crown_y, 0.26), 0.15, 0.12, 0.14, mat_gold_bright)
	add_prism(root, Vector3(0.0, crown_y + 0.10, 0.38), Vector3(0.09, 0.11, 0.05), mat_gold_bright)
	add_prism(root, Vector3(-0.11, crown_y + 0.09, 0.26), Vector3(0.05, 0.10, 0.09), mat_gold_bright)
	add_prism(root, Vector3(0.11, crown_y + 0.09, 0.26), Vector3(0.05, 0.10, 0.09), mat_gold_bright)
	add_sphere(root, Vector3(0.0, crown_y + 0.02, 0.40), 0.048, mat_ruby)

	# Milestone-specific royal flair
	if milestone_idx <= 2:
		var mat_leaf_tie := make_mat(Color(0.20, 0.72, 0.26), 0.55, 0.0)
		add_prism(root, Vector3(-0.09, 1.12, 0.46), Vector3(0.10, 0.16, 0.06), mat_leaf_tie, Vector3(0.0, 0.0, 90.0))
		add_prism(root, Vector3(0.09, 1.12, 0.46), Vector3(0.10, 0.16, 0.06), mat_leaf_tie, Vector3(0.0, 0.0, -90.0))
	elif milestone_idx <= 4:
		var mat_cape := make_mat(Color(0.82, 0.12, 0.22), 0.65, 0.05)
		add_box(root, Vector3(0.0, 1.02, -0.34), Vector3(0.56, 0.42, 0.08), mat_cape, Vector3(38.0, 0.0, 0.0))
	else:
		# Golden egg beside Sir Goosey at Castle Drawbridge & Summit!
		var mat_egg := make_mat(Color(1.00, 0.88, 0.30), 0.14, 0.88, Color(1.00, 0.84, 0.24), 0.45)
		add_sphere(root, Vector3(0.56, 0.24, 0.28), 0.22, mat_egg, Vector3(0.85, 1.18, 0.85))

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var lm := Node3D.new()
	lm.name = "BeanstalkLandmark_%d" % milestone_idx
	lm.position = pos
	parent.add_child(lm)

	var mat_vine := make_mat(Color(0.18, 0.48, 0.17), 0.78, 0.0)
	var mat_leaf := make_mat(Color(0.22, 0.64, 0.22), 0.66, 0.02)
	var mat_rib := make_mat(Color(0.56, 0.86, 0.30), 0.60, 0.02)
	var mat_bark := make_mat(Color(0.36, 0.25, 0.14), 0.88, 0.0)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.24), 0.22, 0.82, Color(0.98, 0.80, 0.20), 0.25)
	var mat_gold_string := make_mat(Color(1.00, 0.94, 0.60), 0.18, 0.85, Color(1.00, 0.90, 0.42), 0.45)
	var mat_cloud := make_mat(Color(0.97, 0.98, 1.00), 0.92, 0.0, Color(0.92, 0.96, 1.00), 0.08)
	var mat_porcelain := make_mat(Color(0.96, 0.95, 0.92), 0.18, 0.08)
	var mat_porcelain_blue := make_mat(Color(0.22, 0.46, 0.82), 0.24, 0.12)
	var mat_stone := make_mat(Color(0.90, 0.92, 0.96), 0.68, 0.04)
	var mat_roof_blue := make_mat(Color(0.18, 0.38, 0.78), 0.42, 0.12)

	var pillar_x := path_half_width + 2.0

	match milestone_idx:
		1:
			# 15% — MAGIC BEAN SPROUT: Twin gnarled vine pillars + colossal broad green leaf arch + giant glowing magic beans
			var mat_bean_a := make_mat(Color(0.28, 0.82, 0.46), 0.22, 0.25, Color(0.20, 0.75, 0.40), 0.25)
			var mat_bean_b := make_mat(Color(0.76, 0.32, 0.92), 0.20, 0.30, Color(0.72, 0.24, 0.88), 0.28)
			for side: float in [-1.0, 1.0]:
				add_cylinder(lm, Vector3(side * pillar_x, 4.2, -1.0), 0.75, 1.05, 8.6, mat_vine, Vector3(0.0, 0.0, -side * 5.0))
				add_cylinder(lm, Vector3(side * (pillar_x + 0.5), 2.6, -1.6), 0.34, 0.46, 5.6, mat_bark, Vector3(12.0, 0.0, side * 14.0))
				# Colossal overarching broad green leaf
				add_box(lm, Vector3(side * (pillar_x - 2.6), 8.2, -1.0), Vector3(6.8, 0.32, 3.6), mat_leaf, Vector3(0.0, 0.0, -side * 12.0))
				add_box(lm, Vector3(side * (pillar_x - 2.6), 8.38, -1.0), Vector3(6.6, 0.16, 0.42), mat_rib, Vector3(0.0, 0.0, -side * 12.0))
				# Giant magic beans at the base
				add_capsule(lm, Vector3(side * (pillar_x + 1.4), 1.1, 0.8), 0.85, 2.5, mat_bean_a if side < 0.0 else mat_bean_b, Vector3(18.0, 24.0 * side, 34.0 * side))
				add_capsule(lm, Vector3(side * (pillar_x + 2.3), 0.85, -1.2), 0.68, 2.0, mat_bean_b if side < 0.0 else mat_bean_a, Vector3(-22.0, -18.0 * side, -28.0 * side))
			add_box(lm, Vector3(0.0, 8.7, -1.0), Vector3(pillar_x * 2.0 + 1.0, 0.55, 1.0), mat_vine)

		2:
			# 32% — CANOPY LEAF DECK: Colossal tiered green leaf platforms jutting out + glowing dewdrop pergola
			var mat_dew := make_mat(Color(0.58, 0.90, 1.00), 0.10, 0.15, Color(0.50, 0.86, 1.00), 0.30, 0.82)
			for side: float in [-1.0, 1.0]:
				# Giant cantilevered leaf platform outside the path
				add_cylinder(lm, Vector3(side * (pillar_x + 0.4), 3.9, -1.5), 0.72, 0.98, 8.2, mat_vine)
				add_box(lm, Vector3(side * (pillar_x + 4.4), 0.3, -1.2), Vector3(7.6, 0.45, 7.2), mat_leaf, Vector3(0.0, side * 10.0, side * 6.0))
				add_box(lm, Vector3(side * (pillar_x + 4.4), 0.56, -1.2), Vector3(7.2, 0.22, 0.58), mat_rib, Vector3(0.0, side * 10.0, side * 6.0))
				# Second upper canopy leaf shelf
				add_box(lm, Vector3(side * (pillar_x + 2.8), 7.8, -1.5), Vector3(6.8, 0.34, 4.6), mat_leaf, Vector3(0.0, -side * 8.0, -side * 10.0))
				# Sparkling giant dewdrops on the leaf deck
				add_sphere(lm, Vector3(side * (pillar_x + 4.8), 1.1, 0.6), 0.62, mat_dew, Vector3(1.1, 0.82, 1.1))
				add_sphere(lm, Vector3(side * (pillar_x + 3.2), 0.9, -2.8), 0.44, mat_dew, Vector3(1.05, 0.85, 1.05))
			# Overhead twisted vine pergola arch (y >= 8.2m)
			add_cylinder(lm, Vector3(0.0, 8.4, -1.5), 0.44, 0.44, pillar_x * 2.0 + 1.8, mat_vine, Vector3(0.0, 0.0, 90.0))
			add_cylinder(lm, Vector3(0.0, 8.85, -1.5), 0.24, 0.24, pillar_x * 2.0 + 1.2, mat_rib, Vector3(0.0, 0.0, 90.0))

		3:
			# 50% — THE CLOUD LINE: Towering Golden Harp Archway emerging from fluffy cloud pillows!
			for side: float in [-1.0, 1.0]:
				# Cloud pillows around the pillar base
				add_sphere(lm, Vector3(side * (pillar_x + 1.6), 0.8, -1.2), 2.4, mat_cloud, Vector3(1.25, 0.72, 1.15))
				add_sphere(lm, Vector3(side * (pillar_x + 3.4), 1.5, -2.4), 1.9, mat_cloud, Vector3(1.15, 0.78, 1.1))
				# Golden harp columns
				add_cylinder(lm, Vector3(side * pillar_x, 5.2, -1.2), 0.52, 0.68, 10.4, mat_gold)
				add_sphere(lm, Vector3(side * pillar_x, 10.5, -1.2), 0.82, mat_gold)
			# Sweeping golden harp crest high overhead (bottom clearance >= 7.6m)
			add_box(lm, Vector3(0.0, 10.2, -1.2), Vector3(pillar_x * 2.0 + 1.4, 0.95, 1.1), mat_gold)
			add_box(lm, Vector3(-3.6, 11.2, -1.2), Vector3(7.4, 0.72, 0.85), mat_gold, Vector3(0.0, 0.0, 14.0))
			add_box(lm, Vector3(3.6, 11.2, -1.2), Vector3(7.4, 0.72, 0.85), mat_gold, Vector3(0.0, 0.0, -14.0))
			add_box(lm, Vector3(0.0, 7.8, -1.2), Vector3(pillar_x * 2.0 + 0.4, 0.48, 0.72), mat_gold)
			# Shimmering harp strings inside the upper arch frame (between y=7.9 and y=10.8)
			for s_idx in range(-4, 5):
				var sx := float(s_idx) * 1.35
				var sh := 2.4 + (4.0 - absf(float(s_idx))) * 0.25
				add_cylinder(lm, Vector3(sx, 7.9 + sh * 0.5, -1.2), 0.055, 0.055, sh, mat_gold_string)

		4:
			# 68% — GIANT'S TEACUP REST: Giant Porcelain Teacup & Saucer + Overhead Porcelain Arch
			var cup_x := -(pillar_x + 4.8)
			# Colossal saucer & porcelain teacup on the left flank
			add_cylinder(lm, Vector3(cup_x, 0.35, -1.4), 4.6, 3.6, 0.7, mat_porcelain)
			add_cylinder(lm, Vector3(cup_x, 0.72, -1.4), 4.5, 4.5, 0.14, mat_gold)
			add_cylinder(lm, Vector3(cup_x, 2.75, -1.4), 3.6, 2.5, 4.2, mat_porcelain)
			add_cylinder(lm, Vector3(cup_x, 4.85, -1.4), 3.68, 3.68, 0.26, mat_gold)
			add_cylinder(lm, Vector3(cup_x, 3.3, -1.4), 3.25, 2.95, 0.55, mat_porcelain_blue)
			# Teacup handle (facing away from path)
			add_box(lm, Vector3(cup_x - 3.9, 3.9, -1.4), Vector3(1.5, 0.46, 0.52), mat_porcelain)
			add_box(lm, Vector3(cup_x - 4.5, 2.8, -1.4), Vector3(0.46, 2.2, 0.52), mat_porcelain)
			add_box(lm, Vector3(cup_x - 3.7, 1.8, -1.4), Vector3(1.5, 0.46, 0.52), mat_porcelain)
			# Warm cloud-tea steam puffs rising from the teacup
			add_sphere(lm, Vector3(cup_x - 0.4, 6.2, -1.4), 1.25, mat_cloud, Vector3(1.1, 0.9, 1.1))
			add_sphere(lm, Vector3(cup_x + 0.6, 7.9, -1.6), 1.55, mat_cloud, Vector3(1.2, 0.85, 1.1))
			add_sphere(lm, Vector3(cup_x - 0.2, 9.8, -1.2), 1.85, mat_cloud, Vector3(1.3, 0.85, 1.2))
			# Giant golden teaspoon leaning out
			add_cylinder(lm, Vector3(cup_x + 1.8, 5.2, -1.4), 0.16, 0.14, 5.4, mat_gold, Vector3(0.0, 0.0, -34.0))
			# Overhead gilded porcelain archway spanning the path (y >= 8.2m)
			for side: float in [-1.0, 1.0]:
				add_cylinder(lm, Vector3(side * pillar_x, 4.3, -1.4), 0.62, 0.76, 8.6, mat_porcelain)
				add_cylinder(lm, Vector3(side * pillar_x, 8.65, -1.4), 0.86, 0.72, 0.55, mat_gold)
			add_box(lm, Vector3(0.0, 8.8, -1.4), Vector3(pillar_x * 2.0 + 1.4, 0.85, 1.15), mat_porcelain)
			add_box(lm, Vector3(0.0, 9.3, -1.4), Vector3(pillar_x * 2.0 + 1.6, 0.24, 1.25), mat_gold)

		_:
			# 85% — CASTLE DRAWBRIDGE: Twin Cloud-Castle Turrets + Royal Blue Spires + Overhead Drawbridge Arch
			var mat_timber := make_mat(Color(0.44, 0.28, 0.14), 0.82, 0.0)
			for side: float in [-1.0, 1.0]:
				var tx := side * (pillar_x + 0.9)
				add_sphere(lm, Vector3(tx, 0.3, -1.5), 2.5, mat_cloud, Vector3(1.2, 0.62, 1.2))
				add_cylinder(lm, Vector3(tx, 5.6, -1.5), 1.45, 1.65, 11.2, mat_stone)
				add_cylinder(lm, Vector3(tx, 11.4, -1.5), 1.75, 1.55, 0.65, mat_gold)
				# Fairytale conical spire
				add_cylinder(lm, Vector3(tx, 14.1, -1.5), 0.08, 1.85, 4.8, mat_roof_blue)
				# Golden flag pennant
				add_cylinder(lm, Vector3(tx, 17.2, -1.5), 0.07, 0.08, 2.0, mat_gold)
				add_box(lm, Vector3(tx + 0.75 * side, 17.8, -1.5), Vector3(1.5, 0.68, 0.10), mat_gold)
			# High castle bridge & raised drawbridge beam (clearance >= 8.2m)
			add_box(lm, Vector3(0.0, 8.9, -1.5), Vector3(pillar_x * 2.0 + 2.4, 1.2, 1.8), mat_stone)
			add_box(lm, Vector3(0.0, 8.3, -1.5), Vector3(pillar_x * 2.0 + 0.6, 0.36, 2.0), mat_timber)
			add_box(lm, Vector3(0.0, 9.8, -1.5), Vector3(pillar_x * 2.0 + 2.6, 0.32, 1.9), mat_gold)
			for merlon_i in range(-4, 5):
				add_box(lm, Vector3(float(merlon_i) * 1.85, 10.35, -1.5), Vector3(0.9, 0.85, 1.6), mat_stone)


func _populate_level_scenery(parent: Node3D) -> void:
	# Create all reusable StandardMaterial3D instances ONCE for crisp 240 FPS performance!
	var mat_leaf_a := make_mat(Color(0.20, 0.62, 0.21), 0.68, 0.02)
	var mat_leaf_b := make_mat(Color(0.28, 0.70, 0.24), 0.66, 0.02)
	var mat_rib := make_mat(Color(0.58, 0.88, 0.32), 0.60, 0.02)
	var mat_vine := make_mat(Color(0.17, 0.46, 0.16), 0.78, 0.0)
	var mat_bark := make_mat(Color(0.36, 0.25, 0.14), 0.88, 0.0)
	var mat_cloud := make_mat(Color(0.97, 0.98, 1.00), 0.92, 0.0, Color(0.94, 0.97, 1.00), 0.09)
	var mat_cloud_soft := make_mat(Color(0.91, 0.95, 1.00), 0.94, 0.0, Color(0.88, 0.94, 1.00), 0.05)
	var mat_shroom_cap := make_mat(Color(0.86, 0.18, 0.16), 0.48, 0.02)
	var mat_shroom_stem := make_mat(Color(0.95, 0.90, 0.78), 0.82, 0.0)
	var mat_bean_emerald := make_mat(Color(0.24, 0.84, 0.44), 0.22, 0.25, Color(0.18, 0.76, 0.36), 0.22)
	var mat_bean_sapphire := make_mat(Color(0.22, 0.56, 0.98), 0.20, 0.28, Color(0.18, 0.50, 0.95), 0.24)
	var mat_bean_magenta := make_mat(Color(0.84, 0.28, 0.86), 0.20, 0.30, Color(0.76, 0.22, 0.82), 0.24)
	var mat_bean_gold := make_mat(Color(1.00, 0.80, 0.20), 0.18, 0.75, Color(1.00, 0.76, 0.16), 0.32)
	var mat_castle_stone := make_mat(Color(0.92, 0.94, 0.98), 0.64, 0.05)
	var mat_castle_blue := make_mat(Color(0.18, 0.40, 0.82), 0.40, 0.12)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.24), 0.22, 0.82, Color(0.98, 0.80, 0.20), 0.28)
	var mat_harp_string := make_mat(Color(1.00, 0.94, 0.62), 0.18, 0.85, Color(1.00, 0.90, 0.42), 0.42)

	var bean_mats: Array[StandardMaterial3D] = [
		mat_bean_emerald,
		mat_bean_sapphire,
		mat_bean_magenta,
		mat_bean_gold,
	]

	var safe_min_x := path_half_width + 2.5
	var z := -12.0
	var cluster_idx := 0

	while z > -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var prog := float(sp["progress"])

		# 1. Enormous broad green vine leaves jutting out along both sides!
		for side: float in [-1.0, 1.0]:
			var leaf_mat := mat_leaf_a if ((cluster_idx % 2 == 0) == (side > 0.0)) else mat_leaf_b
			var leaf_x := cx + side * (safe_min_x + 2.8 + float(cluster_idx % 3) * 0.9)
			var leaf_y := cy - 0.6 + sin(float(cluster_idx) * 1.1 + side) * 1.1
			var yaw := side * (16.0 + float((cluster_idx * 7) % 24))
			var roll := side * (10.0 + float(cluster_idx % 3) * 5.0)
			# Petiole stalk connecting into the main vine flank
			add_cylinder(
				parent,
				Vector3(cx + side * (safe_min_x + 0.4), leaf_y - 0.35, z),
				0.26,
				0.34,
				3.4,
				mat_vine,
				Vector3(0.0, yaw, side * 78.0)
			)
			# Broad lush leaf blade + sun-dappled lime center rib
			add_box(parent, Vector3(leaf_x, leaf_y, z), Vector3(6.4, 0.28, 3.9), leaf_mat, Vector3(0.0, yaw, roll))
			add_box(parent, Vector3(leaf_x, leaf_y + 0.18, z), Vector3(6.0, 0.14, 0.42), mat_rib, Vector3(0.0, yaw, roll))

		# 2. Coiling secondary tendril pillars spiraling up alternating flanks
		var tendril_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
		var tx := cx + tendril_side * (safe_min_x + 1.8)
		var th := 7.5 + float(cluster_idx % 4) * 2.2
		add_cylinder(parent, Vector3(tx, cy + th * 0.42, z - 2.0), 0.55, 0.85, th, mat_vine, Vector3(12.0, 0.0, tendril_side * 14.0))
		add_cylinder(parent, Vector3(tx + tendril_side * 1.1, cy + th * 0.78, z - 3.6), 0.36, 0.55, th * 0.65, mat_bark, Vector3(-16.0, 0.0, -tendril_side * 22.0))
		add_sphere(parent, Vector3(tx + tendril_side * 0.6, cy + th * 0.96, z - 4.2), 1.35, mat_leaf_b, Vector3(1.5, 0.45, 1.1))

		# 3. Lower-to-mid altitude props: giant colorful magic beans & oversized mushrooms
		if prog < 0.72:
			var prop_side := -tendril_side
			var px := cx + prop_side * (safe_min_x + 1.1)
			if cluster_idx % 2 == 0:
				var bm := bean_mats[cluster_idx % bean_mats.size()]
				var bm2 := bean_mats[(cluster_idx + 1) % bean_mats.size()]
				add_capsule(parent, Vector3(px, cy + 0.95, z + 2.2), 0.72, 2.2, bm, Vector3(24.0, float(cluster_idx * 37), 32.0 * prop_side))
				add_capsule(parent, Vector3(px + prop_side * 1.3, cy + 0.70, z + 0.6), 0.56, 1.75, bm2, Vector3(-18.0, float(cluster_idx * 53), -26.0 * prop_side))
			else:
				# Oversized spotted fairytale mushroom
				var sh_h := 2.4 + float(cluster_idx % 3) * 0.65
				add_cylinder(parent, Vector3(px, cy + sh_h * 0.45, z + 2.0), 0.45, 0.68, sh_h, mat_shroom_stem)
				add_sphere(parent, Vector3(px, cy + sh_h * 0.95, z + 2.0), 1.65, mat_shroom_cap, Vector3(1.15, 0.62, 1.15))
				add_sphere(parent, Vector3(px + 0.65, cy + sh_h * 1.18, z + 2.55), 0.34, mat_cloud)
				add_sphere(parent, Vector3(px - 0.72, cy + sh_h * 1.12, z + 1.55), 0.30, mat_cloud)

		# 4. Fluffy multi-sphere cumulus clouds beside & below the vine (much richer as you climb!)
		if prog >= 0.22 or cluster_idx % 2 == 0:
			var cloud_side := 1.0 if ((cluster_idx % 3) != 0) else -1.0
			var cloud_dist := safe_min_x + 9.0 + float(cluster_idx % 4) * 3.5
			var cloud_y := cy - lerpf(7.0, 2.2, prog) + sin(float(cluster_idx) * 1.7) * 2.5
			var cm := mat_cloud if prog > 0.42 else mat_cloud_soft
			_add_cloud_cluster(parent, Vector3(cx + cloud_side * cloud_dist, cloud_y, z), 2.8 + prog * 1.6, cm)
			if prog > 0.45:
				_add_cloud_cluster(parent, Vector3(cx - cloud_side * (cloud_dist + 4.0), cloud_y - 3.5, z - 5.0), 3.4 + prog * 1.4, mat_cloud)

		# 5. Grand distant floating cloud islands with mini castle spires (every 5th cluster)
		if cluster_idx % 5 == 2:
			var isl_side := 1.0 if ((cluster_idx % 10) < 5) else -1.0
			var isl_pos := Vector3(cx + isl_side * (36.0 + float(cluster_idx % 3) * 8.0), cy + 5.0 + prog * 10.0, z - 8.0)
			_add_floating_cloud_island(parent, isl_pos, mat_cloud, mat_leaf_a, mat_castle_stone, mat_castle_blue, mat_gold)

		z -= 18.5
		cluster_idx += 1

	# 6. Grand Cloud-Giant Castle Gate framing the Summit Plaza!
	_build_summit_cloud_castle_gate(parent, _summit_pos, mat_cloud, mat_castle_stone, mat_castle_blue, mat_gold, mat_harp_string)


func _add_cloud_cluster(parent: Node3D, center: Vector3, base_r: float, mat: Material) -> void:
	add_sphere(parent, center, base_r, mat, Vector3(1.35, 0.72, 1.15))
	add_sphere(parent, center + Vector3(base_r * 0.95, base_r * 0.16, base_r * 0.3), base_r * 0.78, mat, Vector3(1.15, 0.76, 1.05))
	add_sphere(parent, center + Vector3(-base_r * 0.92, base_r * 0.08, -base_r * 0.25), base_r * 0.82, mat, Vector3(1.2, 0.72, 1.05))
	add_sphere(parent, center + Vector3(0.0, base_r * 0.48, -base_r * 0.15), base_r * 0.70, mat, Vector3(1.08, 0.82, 1.02))


func _add_floating_cloud_island(
	parent: Node3D,
	pos: Vector3,
	mat_cloud: Material,
	mat_grass: Material,
	mat_stone: Material,
	mat_blue: Material,
	mat_gold: Material
) -> void:
	_add_cloud_cluster(parent, pos + Vector3(0.0, -2.8, 0.0), 5.2, mat_cloud)
	add_cylinder(parent, pos, 6.2, 4.2, 2.2, mat_grass)
	# Distant fairytale castle tower silhouette on the floating island
	add_cylinder(parent, pos + Vector3(0.0, 5.2, 0.0), 2.1, 2.4, 8.6, mat_stone)
	add_cylinder(parent, pos + Vector3(0.0, 11.8, 0.0), 0.15, 2.7, 5.2, mat_blue)
	add_sphere(parent, pos + Vector3(0.0, 14.6, 0.0), 0.55, mat_gold)
	add_cylinder(parent, pos + Vector3(3.4, 3.6, 1.2), 1.1, 1.3, 5.4, mat_stone)
	add_cylinder(parent, pos + Vector3(3.4, 7.6, 1.2), 0.10, 1.45, 3.0, mat_blue)


func _build_summit_cloud_castle_gate(
	parent: Node3D,
	summit_pos: Vector3,
	mat_cloud: Material,
	mat_stone: Material,
	mat_blue: Material,
	mat_gold: Material,
	mat_harp_string: Material
) -> void:
	var castle := Node3D.new()
	castle.name = "CloudCastleSummitGate"
	castle.position = summit_pos
	parent.add_child(castle)

	var tower_x := path_half_width + 4.4
	var back_z := -19.5

	# Fluffy cumulus foundation surrounding the summit cloud castle
	_add_cloud_cluster(castle, Vector3(-tower_x - 2.0, -1.6, -9.0), 5.6, mat_cloud)
	_add_cloud_cluster(castle, Vector3(tower_x + 2.0, -1.6, -9.0), 5.6, mat_cloud)
	_add_cloud_cluster(castle, Vector3(0.0, -2.4, back_z - 3.0), 7.2, mat_cloud)

	# Twin colossal Cloud-Giant Castle Towers framing the summit plaza
	for side: float in [-1.0, 1.0]:
		var tx := side * tower_x
		add_cylinder(castle, Vector3(tx, 9.0, back_z), 2.6, 3.1, 18.0, mat_stone)
		add_cylinder(castle, Vector3(tx, 18.4, back_z), 3.2, 2.8, 0.9, mat_gold)
		add_cylinder(castle, Vector3(tx, 22.8, back_z), 0.14, 3.4, 8.2, mat_blue)
		add_cylinder(castle, Vector3(tx, 27.6, back_z), 0.10, 0.12, 2.4, mat_gold)
		add_box(castle, Vector3(tx + 1.2 * side, 28.2, back_z), Vector3(2.4, 1.0, 0.14), mat_gold)

		# Side flanking golden harps guarding the summit plaza (outside SummitPad edges)
		var hx := side * (tower_x + 0.8)
		add_cylinder(castle, Vector3(hx, 3.2, -10.5), 0.28, 0.36, 6.4, mat_gold)
		add_box(castle, Vector3(hx - side * 1.1, 6.0, -10.5), Vector3(2.4, 0.45, 0.45), mat_gold, Vector3(0.0, 0.0, side * 18.0))
		add_cylinder(castle, Vector3(hx - side * 1.1, 3.1, -10.5), 0.05, 0.05, 5.2, mat_harp_string)
		add_cylinder(castle, Vector3(hx - side * 1.6, 3.0, -10.5), 0.05, 0.05, 4.8, mat_harp_string)

	# Monumental Castle Gatehouse Archway & Golden Crown Emblem behind the summit pad
	add_box(castle, Vector3(0.0, 13.4, back_z), Vector3(tower_x * 2.0 + 3.0, 2.4, 3.0), mat_stone)
	add_box(castle, Vector3(0.0, 14.9, back_z), Vector3(tower_x * 2.0 + 3.4, 0.55, 3.2), mat_gold)
	for m_idx in range(-5, 6):
		add_box(castle, Vector3(float(m_idx) * 2.0, 15.8, back_z), Vector3(1.1, 1.3, 2.6), mat_stone)
	# Central sky-castle spire rising above the gatehouse
	add_cylinder(castle, Vector3(0.0, 19.2, back_z), 1.8, 2.2, 7.2, mat_stone)
	add_cylinder(castle, Vector3(0.0, 25.4, back_z), 0.12, 2.5, 5.6, mat_blue)
	add_sphere(castle, Vector3(0.0, 28.5, back_z), 0.85, mat_gold)
