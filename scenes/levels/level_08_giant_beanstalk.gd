extends "res://scenes/levels/sisyphus_level_base.gd"

const YoungMeleePickupScript := preload("res://scenes/levels/young_melee_pickup.gd")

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
		"terrain_pattern": 6,
		"terrain_detail_scale": 0.56,
		"terrain_bump": 1.15,
		"terrain_accent": Color(0.18, 0.42, 0.16),
		"guard_curb_height": 0.40,
		"off_path_margin": 0.80,
		"fall_depth_margin": 2.9,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "TUMBLED OFF THE GIANT BEANSTALK!",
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
		"boulder_ts": [0.18, 0.47, 0.70, 0.92],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.37, "t_end": 0.398},
			{"t_start": 0.54, "t_end": 0.568},
			{"t_start": 0.73, "t_end": 0.752},
			{"t_start": 0.79, "t_end": 0.818},
		],
		"cliff_steps": [
			{"t": 0.24, "height": 6.2},
			{"t": 0.63, "height": 6.5},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_08_giant_beanstalk",
		"sky_top": Color(0.06, 0.05, 0.19),
		"sky_horizon": Color(0.30, 0.20, 0.46),
		"ground_bottom": Color(0.04, 0.10, 0.14),
		"ground_horizon": Color(0.22, 0.28, 0.38),
		"ground_mist_color": Color(0.24, 0.34, 0.42),
		"sun_angle_max": 26.0,
		"sky_energy": 0.44,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.28,
		"cloud_drift_speed": 0.0040,
		"cloud_lit_color": Color(0.84, 0.68, 0.94),
		"cloud_shadow_color": Color(0.12, 0.14, 0.28),
		"cloud_silver_lining": 0.75,
		"sun_azimuth_deg": -22.0,
		"sun_elevation_deg": 28.0,
		"sun_disc_color": Color(0.96, 0.80, 0.94),
		"sun_disc_intensity": 1.25,
		"mie_intensity": 0.16,
		"horizon_haze_color": Color(0.36, 0.24, 0.48),
		"horizon_haze_strength": 0.26,
		"ambient_sky_contrib": 0.58,
		"ambient_color": Color(0.20, 0.24, 0.42),
		"ambient_energy": 0.38,
		"tonemap_exposure": 0.89,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 2.05,
		"ssao_radius": 1.40,
		"fog_enabled": true,
		"fog_color": Color(0.22, 0.26, 0.40),
		"fog_light_energy": 0.72,
		"fog_density": 0.0017,
		"fog_depth_begin": 70.0,
		"fog_depth_end": 660.0,
		"fog_aerial": 0.42,
		"sun_color": Color(0.92, 0.78, 0.96),
		"sun_energy": 0.84,
		"sun_shadow_blur": 1.30,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-32.0, 34.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.82,
		"glow_strength": 0.96,
		"glow_bloom": 0.32,
		"glow_hdr_threshold": 0.96,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.18,
		"adjustment_saturation": 1.22,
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
	add_beveled_box(root, Vector3(-0.22, 0.045, 0.10), Vector3(0.24, 0.09, 0.36), mat_orange, Vector3(0.0, 12.0, 0.0), 0.025, "organic")
	add_beveled_box(root, Vector3(0.22, 0.045, 0.10), Vector3(0.24, 0.09, 0.36), mat_orange, Vector3(0.0, -12.0, 0.0), 0.025, "organic")
	add_fluted_column(root, Vector3(-0.20, 0.26, 0.02), 0.058, 0.40, mat_orange, 8, Vector3.ZERO, "organic")
	add_fluted_column(root, Vector3(0.20, 0.26, 0.02), 0.058, 0.40, mat_orange, 8, Vector3.ZERO, "organic")

	# Chubby gleaming golden body & sculpted pale-gold chest plumage
	add_sphere(root, Vector3(0.0, 0.76, -0.04), 0.50, mat_gold, Vector3(0.92, 0.82, 1.24))
	add_sculpted_canopy(root, Vector3(0.0, 0.78, 0.28), 0.34, mat_gold_bright, milestone_idx + 1, Vector3(0.86, 0.85, 0.76), "metal")

	# Sculpted upturned golden tail plume
	add_horn(root, Vector3(0.0, 0.82, -0.56), 0.19, 0.48, mat_gold_bright, 0.34, Vector3(-42.0, 0.0, 0.0), "metal")

	# Flapping sculpted golden wings with curved wing-tip feathers
	add_sculpted_canopy(root, Vector3(-0.56, 0.90, -0.02), 0.28, mat_gold_bright, milestone_idx + 2, Vector3(0.48, 0.85, 1.32), "metal")
	add_sculpted_canopy(root, Vector3(0.56, 0.90, -0.02), 0.28, mat_gold_bright, milestone_idx + 3, Vector3(0.48, 0.85, 1.32), "metal")
	add_horn(root, Vector3(-0.68, 0.96, -0.10), 0.11, 0.38, mat_gold, 0.28, Vector3(-16.0, 0.0, 44.0), "metal")
	add_horn(root, Vector3(0.68, 0.96, -0.10), 0.11, 0.38, mat_gold, 0.28, Vector3(-16.0, 0.0, -44.0), "metal")

	# Graceful S-curved golden neck
	add_horn(root, Vector3(0.0, 1.04, 0.34), 0.16, 0.86, mat_gold, -0.24, Vector3(-12.0, 0.0, 0.0), "metal")

	# Rounded golden head facing +Z
	add_sphere(root, Vector3(0.0, 1.88, 0.28), 0.24, mat_gold, Vector3(0.95, 0.96, 1.08))

	# Expressive cartoon eyes on front-sides of head
	add_sphere(root, Vector3(-0.13, 1.94, 0.45), 0.065, mat_white)
	add_sphere(root, Vector3(0.13, 1.94, 0.45), 0.065, mat_white)
	add_sphere(root, Vector3(-0.13, 1.94, 0.50), 0.036, mat_pupil)
	add_sphere(root, Vector3(0.13, 1.94, 0.50), 0.036, mat_pupil)

	# Sculpted bright orange goose beak (upper + lower bill) pointing toward +Z
	add_beveled_box(root, Vector3(0.0, 1.86, 0.60), Vector3(0.20, 0.09, 0.34), mat_orange, Vector3(6.0, 0.0, 0.0), 0.025, "organic")
	add_beveled_box(root, Vector3(0.0, 1.79, 0.56), Vector3(0.16, 0.06, 0.26), mat_orange, Vector3(-10.0, 0.0, 0.0), 0.018, "organic")

	# Ornate ruby-studded royal crown perched atop head
	var crown_y := 2.10
	add_torus(root, Vector3(0.0, crown_y, 0.26), 0.145, 0.038, mat_gold_bright, Vector3.ZERO, "metal")
	add_ornate_dome(root, Vector3(0.0, crown_y + 0.02, 0.26), 0.14, 0.16, mat_gold_bright, 8, "metal")
	add_sphere(root, Vector3(0.0, crown_y + 0.04, 0.41), 0.048, mat_ruby)

	# Milestone-specific royal flair
	if milestone_idx <= 2:
		var mat_leaf_tie := make_mat(Color(0.20, 0.72, 0.26), 0.55, 0.0)
		add_sculpted_canopy(root, Vector3(-0.11, 1.12, 0.46), 0.09, mat_leaf_tie, 2, Vector3(1.3, 0.7, 0.5), "foliage")
		add_sculpted_canopy(root, Vector3(0.11, 1.12, 0.46), 0.09, mat_leaf_tie, 5, Vector3(1.3, 0.7, 0.5), "foliage")
		add_sphere(root, Vector3(0.0, 1.12, 0.48), 0.045, mat_gold_bright)
	elif milestone_idx <= 4:
		var mat_cape := make_mat(Color(0.82, 0.12, 0.22), 0.65, 0.05)
		add_curved_eave(root, Vector3(0.0, 0.92, -0.34), 0.64, 0.48, 0.22, mat_cape, 0.12, Vector3(44.0, 0.0, 0.0), "fabric")
	else:
		# Golden egg nestled in a golden torus ring beside Sir Goosey at Castle Drawbridge & Summit!
		var mat_egg := make_mat(Color(1.00, 0.88, 0.30), 0.14, 0.88, Color(1.00, 0.84, 0.24), 0.45)
		add_torus(root, Vector3(0.56, 0.06, 0.28), 0.22, 0.055, mat_gold, Vector3.ZERO, "metal")
		add_sphere(root, Vector3(0.56, 0.26, 0.28), 0.22, mat_egg, Vector3(0.85, 1.18, 0.85))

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
			# 15% — MAGIC BEAN SPROUT: Twin gnarled vine pillars + curved living-vine arch + sculpted giant foliage + magic beans
			var mat_bean_a := make_mat(Color(0.28, 0.82, 0.46), 0.22, 0.25, Color(0.20, 0.75, 0.40), 0.25)
			var mat_bean_b := make_mat(Color(0.76, 0.32, 0.92), 0.20, 0.30, Color(0.72, 0.24, 0.88), 0.28)
			for side: float in [-1.0, 1.0]:
				var px := side * pillar_x
				var base_y := sample_surface_y(pos.x + px, pos.z - 1.0) - pos.y
				var p_bot := base_y - 1.6
				var p_top := 8.2
				add_fluted_column(lm, Vector3(px, (p_bot + p_top) * 0.5, -1.0), 0.88, p_top - p_bot, mat_vine, 10, Vector3(0.0, 0.0, -side * 4.0), "organic")
				# Twisting coiling bark tendril wrapping upward
				add_horn(lm, Vector3(side * (pillar_x + 0.55), base_y - 0.2, -1.5), 0.48, 7.6, mat_bark, 0.42, Vector3(12.0, side * 32.0, side * 16.0), "wood")
				# Organic multi-lobed giant foliage canopy arching from each side
				add_sculpted_canopy(lm, Vector3(side * (pillar_x - 1.4), 8.5, -1.0), 2.8, mat_leaf, 1 + (0 if side < 0.0 else 3), Vector3(1.55, 0.34, 1.05), "foliage")
				add_horn(lm, Vector3(side * (pillar_x + 0.2), 8.2, -1.0), 0.32, 4.4, mat_rib, 0.46, Vector3(0.0, side * 20.0, -side * 58.0), "foliage")
				# Giant magic beans grounded on the slope at the base
				var bx1 := side * (pillar_x + 1.4)
				var by1 := sample_surface_y(pos.x + bx1, pos.z + 0.8) - pos.y
				var bx2 := side * (pillar_x + 2.3)
				var by2 := sample_surface_y(pos.x + bx2, pos.z - 1.2) - pos.y
				add_capsule(lm, Vector3(bx1, by1 + 0.85, 0.8), 0.85, 2.5, mat_bean_a if side < 0.0 else mat_bean_b, Vector3(18.0, 24.0 * side, 34.0 * side))
				add_capsule(lm, Vector3(bx2, by2 + 0.65, -1.2), 0.68, 2.0, mat_bean_b if side < 0.0 else mat_bean_a, Vector3(-22.0, -18.0 * side, -28.0 * side))
				add_horn(lm, Vector3(bx1, by1 + 1.4, 0.8), 0.16, 2.2, mat_rib, 0.48, Vector3(10.0, side * 40.0, -side * 18.0), "foliage")
			# Curved living-vine archway spanning the path (springing at y = 7.6m, apex y = 10.6m)
			add_curved_arch(lm, Vector3(0.0, 7.6, -1.0), pillar_x * 2.0, 3.0, 0.92, 1.15, mat_vine, Vector3.ZERO, "organic")
			add_curved_arch(lm, Vector3(0.0, 7.85, -1.0), pillar_x * 2.0 - 0.4, 2.85, 0.30, 1.28, mat_rib, Vector3.ZERO, "foliage")

		2:
			# 32% — CANOPY LEAF DECK: Sculpted multi-lobed leaf platforms jutting out + curved living-vine dewdrop pergola
			var mat_dew := make_mat(Color(0.58, 0.90, 1.00), 0.10, 0.15, Color(0.50, 0.86, 1.00), 0.30, 0.82)
			for side: float in [-1.0, 1.0]:
				var px := side * (pillar_x + 0.4)
				var base_y := sample_surface_y(pos.x + px, pos.z - 1.5) - pos.y
				var p_bot := base_y - 1.8
				var p_top := 8.1
				add_fluted_column(lm, Vector3(px, (p_bot + p_top) * 0.5, -1.5), 0.84, p_top - p_bot, mat_vine, 10, Vector3.ZERO, "organic")
				var lx := side * (pillar_x + 4.4)
				var ly_g := sample_surface_y(pos.x + lx, pos.z - 1.2) - pos.y
				var deck_y := maxf(0.3, ly_g + 0.4)
				var trunk_bot := ly_g - 1.8
				add_fluted_column(lm, Vector3(lx, (trunk_bot + deck_y) * 0.5, -1.2), 0.64, maxf(1.4, deck_y - trunk_bot), mat_bark, 8, Vector3.ZERO, "wood")
				# Organic multi-lobed giant foliage deck & upper canopy leaf shelf
				add_sculpted_canopy(lm, Vector3(lx, deck_y, -1.2), 3.6, mat_leaf, 2 + (0 if side < 0.0 else 4), Vector3(1.22, 0.24, 1.15), "foliage")
				add_sculpted_canopy(lm, Vector3(side * (pillar_x + 2.8), 7.8, -1.5), 2.9, mat_leaf, 5 + (0 if side < 0.0 else 2), Vector3(1.30, 0.26, 0.95), "foliage")
				add_horn(lm, Vector3(px, 7.6, -1.5), 0.34, 4.8, mat_vine, 0.44, Vector3(14.0, side * 25.0, side * 42.0), "organic")
				# Sparkling giant ribbed dewdrops resting on the leaf deck
				add_ornate_dome(lm, Vector3(side * (pillar_x + 4.8), deck_y + 0.55, 0.6), 0.65, 0.72, mat_dew, 8, "glass")
				add_ornate_dome(lm, Vector3(side * (pillar_x + 3.2), deck_y + 0.45, -2.8), 0.46, 0.54, mat_dew, 8, "glass")
			# Curved overhead twisted living-vine pergola arch (springing at y = 7.8m)
			add_curved_arch(lm, Vector3(0.0, 7.8, -1.5), (pillar_x + 0.4) * 2.0, 2.8, 0.78, 1.05, mat_vine, Vector3.ZERO, "organic")
			add_curved_arch(lm, Vector3(0.0, 8.15, -1.5), (pillar_x + 0.4) * 2.0 - 0.3, 2.95, 0.32, 0.68, mat_rib, Vector3.ZERO, "foliage")

		3:
			# 50% — THE CLOUD LINE: Towering Golden Harp Curved Archway emerging from sculpted cumulus cloud pillows!
			for side: float in [-1.0, 1.0]:
				var px := side * pillar_x
				var base_y := sample_surface_y(pos.x + px, pos.z - 1.2) - pos.y
				# Sculpted multi-lobed cloud pillows grounded around the pillar base
				add_sculpted_canopy(lm, Vector3(side * (pillar_x + 1.6), base_y + 0.4, -1.2), 2.5, mat_cloud, 1 + (0 if side < 0.0 else 3), Vector3(1.25, 0.72, 1.15), "cloud")
				add_sculpted_canopy(lm, Vector3(side * (pillar_x + 3.4), base_y + 0.9, -2.4), 2.0, mat_cloud, 4 + (0 if side < 0.0 else 2), Vector3(1.15, 0.78, 1.1), "cloud")
				# Fluted golden harp columns with golden torus collars
				var col_bot := base_y - 1.8
				var col_top := 10.2
				add_fluted_column(lm, Vector3(px, (col_bot + col_top) * 0.5, -1.2), 0.62, col_top - col_bot, mat_gold, 14, Vector3.ZERO, "metal")
				add_torus(lm, Vector3(px, 3.6, -1.2), 0.76, 0.12, mat_gold, Vector3.ZERO, "metal")
				add_torus(lm, Vector3(px, 9.6, -1.2), 0.78, 0.14, mat_gold, Vector3.ZERO, "metal")
				add_ornate_dome(lm, Vector3(px, col_top, -1.2), 0.84, 1.05, mat_gold, 12, "metal")
				add_horn(lm, Vector3(px, col_top + 0.3, -1.2), 0.28, 2.2, mat_gold, 0.55, Vector3(0.0, side * 90.0, 0.0), "metal")
			# Sweeping curved golden harp arch high overhead (bottom clearance >= 7.8m)
			add_curved_arch(lm, Vector3(0.0, 7.9, -1.2), pillar_x * 2.0, 1.4, 0.58, 0.82, mat_gold, Vector3.ZERO, "metal")
			add_curved_arch(lm, Vector3(0.0, 9.6, -1.2), pillar_x * 2.0 + 0.8, 3.2, 0.92, 1.15, mat_gold, Vector3.ZERO, "metal")
			add_torus(lm, Vector3(0.0, 13.4, -1.2), 1.35, 0.14, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
			# Shimmering harp strings inside the upper curved arch frame
			for s_idx in range(-4, 5):
				var sx := float(s_idx) * 1.35
				var sh := 2.4 + (4.0 - absf(float(s_idx))) * 0.38
				add_cylinder(lm, Vector3(sx, 8.6 + sh * 0.5, -1.2), 0.055, 0.055, sh, mat_gold_string)

		4:
			# 68% — GIANT'S TEACUP REST: Giant Porcelain Teacup & Saucer with curved handle + Gilded Curved Porcelain Arch
			var cup_x := -(pillar_x + 4.8)
			var cup_y := sample_surface_y(pos.x + cup_x, pos.z - 1.4) - pos.y
			# Sculpted mossy bark plinth under the saucer
			add_fluted_column(lm, Vector3(cup_x, cup_y - 0.8, -1.4), 4.3, 2.2, mat_bark, 12, Vector3.ZERO, "wood")
			# Colossal saucer & porcelain teacup with golden torus trims
			add_cylinder(lm, Vector3(cup_x, cup_y + 0.45, -1.4), 4.6, 3.6, 0.7, mat_porcelain)
			add_torus(lm, Vector3(cup_x, cup_y + 0.82, -1.4), 4.52, 0.14, mat_gold, Vector3.ZERO, "metal")
			add_cylinder(lm, Vector3(cup_x, cup_y + 2.85, -1.4), 3.6, 2.5, 4.2, mat_porcelain)
			add_torus(lm, Vector3(cup_x, cup_y + 4.95, -1.4), 3.62, 0.18, mat_gold, Vector3.ZERO, "metal")
			add_torus(lm, Vector3(cup_x, cup_y + 3.4, -1.4), 3.22, 0.16, mat_porcelain_blue, Vector3.ZERO, "porcelain")
			# True curved porcelain teacup handle (facing away from path)
			add_torus(lm, Vector3(cup_x - 3.35, cup_y + 3.05, -1.4), 1.45, 0.28, mat_porcelain, Vector3(90.0, 0.0, 0.0), "porcelain")
			# Sculpted cloud-tea steam puffs rising from the teacup
			add_sculpted_canopy(lm, Vector3(cup_x - 0.4, cup_y + 6.3, -1.4), 1.35, mat_cloud, 1, Vector3(1.1, 0.9, 1.1), "cloud")
			add_sculpted_canopy(lm, Vector3(cup_x + 0.6, cup_y + 8.0, -1.6), 1.65, mat_cloud, 3, Vector3(1.2, 0.85, 1.1), "cloud")
			add_sculpted_canopy(lm, Vector3(cup_x - 0.2, cup_y + 9.9, -1.2), 1.95, mat_cloud, 5, Vector3(1.3, 0.85, 1.2), "cloud")
			# Giant golden teaspoon leaning out
			add_cylinder(lm, Vector3(cup_x + 1.8, cup_y + 5.3, -1.4), 0.16, 0.14, 5.4, mat_gold, Vector3(0.0, 0.0, -34.0))
			# Overhead gilded curved porcelain archway spanning the path (springing at y = 8.0m)
			for side: float in [-1.0, 1.0]:
				var px := side * pillar_x
				var base_y := sample_surface_y(pos.x + px, pos.z - 1.4) - pos.y
				var col_bot := base_y - 1.6
				var col_top := 8.2
				add_fluted_column(lm, Vector3(px, (col_bot + col_top) * 0.5, -1.4), 0.68, col_top - col_bot, mat_porcelain, 14, Vector3.ZERO, "porcelain")
				add_torus(lm, Vector3(px, 8.15, -1.4), 0.84, 0.16, mat_gold, Vector3.ZERO, "metal")
			add_curved_arch(lm, Vector3(0.0, 8.0, -1.4), pillar_x * 2.0, 2.6, 0.88, 1.15, mat_porcelain, Vector3.ZERO, "porcelain")
			add_curved_arch(lm, Vector3(0.0, 8.28, -1.4), pillar_x * 2.0 + 0.3, 2.75, 0.26, 1.28, mat_gold, Vector3.ZERO, "metal")

		_:
			# 85% — CASTLE DRAWBRIDGE: Twin Beveled Gothic Cloud-Castle Turrets + Conical Spires + Torus Golden Trims
			var mat_timber := make_mat(Color(0.44, 0.28, 0.14), 0.82, 0.0)
			for side: float in [-1.0, 1.0]:
				var tx := side * (pillar_x + 0.9)
				var base_y := sample_surface_y(pos.x + tx, pos.z - 1.5) - pos.y
				var t_bot := base_y - 2.2
				var t_top := 11.2
				add_sculpted_canopy(lm, Vector3(tx, base_y + 0.2, -1.5), 2.7, mat_cloud, 2 + (0 if side < 0.0 else 3), Vector3(1.2, 0.62, 1.2), "cloud")
				add_beveled_box(lm, Vector3(tx, (t_bot + t_top) * 0.5, -1.5), Vector3(3.1, t_top - t_bot, 3.1), mat_stone, Vector3.ZERO, 0.48, "stone")
				add_fluted_column(lm, Vector3(tx, (t_bot + t_top) * 0.5, -1.5), 1.65, t_top - t_bot, mat_stone, 12, Vector3.ZERO, "stone")
				add_torus(lm, Vector3(tx, 6.4, -1.5), 1.78, 0.18, mat_gold, Vector3.ZERO, "metal")
				add_torus(lm, Vector3(tx, 11.25, -1.5), 1.88, 0.24, mat_gold, Vector3.ZERO, "metal")
				# Fairytale conical spire with golden collar & finial
				add_cylinder(lm, Vector3(tx, 14.0, -1.5), 0.08, 1.95, 5.1, mat_roof_blue)
				add_ornate_dome(lm, Vector3(tx, 11.35, -1.5), 1.85, 1.15, mat_roof_blue, 12, "roof")
				# Golden flag pennant
				add_cylinder(lm, Vector3(tx, 17.3, -1.5), 0.07, 0.08, 2.1, mat_gold)
				add_beveled_box(lm, Vector3(tx + 0.78 * side, 17.9, -1.5), Vector3(1.55, 0.68, 0.12), mat_gold, Vector3.ZERO, 0.04, "metal")
			# High Gothic curved castle bridge & beveled timber drawbridge beam (clearance >= 8.2m)
			add_curved_arch(lm, Vector3(0.0, 8.2, -1.5), (pillar_x + 0.9) * 2.0 - 1.2, 2.4, 1.15, 1.9, mat_stone, Vector3.ZERO, "stone")
			add_beveled_box(lm, Vector3(0.0, 8.2, -1.5), Vector3(pillar_x * 2.0 + 0.6, 0.36, 2.0), mat_timber, Vector3.ZERO, 0.06, "wood")
			add_curved_arch(lm, Vector3(0.0, 8.55, -1.5), (pillar_x + 0.9) * 2.0 - 0.8, 2.55, 0.28, 2.05, mat_gold, Vector3.ZERO, "metal")
			for merlon_i in range(-4, 5):
				var mx := float(merlon_i) * 1.85
				var my_merlon := 10.75 + (1.0 - absf(float(merlon_i)) * 0.16) * 0.65
				add_beveled_box(lm, Vector3(mx, my_merlon, -1.5), Vector3(0.92, 0.88, 1.6), mat_stone, Vector3.ZERO, 0.10, "stone")


func _populate_level_scenery(parent: Node3D) -> void:
	scatter_grounded_details(parent, {
		"seed": 808,
		"rock_count": 150,
		"tuft_count": 230,
		"rock_color": Color(0.32, 0.26, 0.18),
		"tuft_color": Color(0.22, 0.68, 0.24),
	})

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
	var z := -24.0
	var cluster_idx := 0

	while z > -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var prog := float(sp["progress"])

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		# 1. Enormous sculpted multi-lobed vine foliage leaves with curved petiole tendrils anchored into both flanks!
		if not in_void_scenery:
			for side: float in [-1.0, 1.0]:
				var leaf_mat := mat_leaf_a if ((cluster_idx % 2 == 0) == (side > 0.0)) else mat_leaf_b
				var stem_x := cx + side * (safe_min_x + 0.2)
				var stem_y := sample_surface_y(stem_x, z)
				var leaf_x := cx + side * (safe_min_x + 2.9 + float(cluster_idx % 3) * 0.9)
				var leaf_y := stem_y + 0.45 + sin(float(cluster_idx) * 1.1 + side) * 0.55
				var yaw := side * (16.0 + float((cluster_idx * 7) % 24))
				# Curved petiole stalk anchored directly into the terrain flank
				add_horn(
					parent,
					Vector3(stem_x, stem_y - 0.3, z),
					0.34,
					3.9,
					mat_vine,
					0.36,
					Vector3(0.0, yaw, -side * 76.0),
					"organic"
				)
				# Organic multi-lobed giant foliage blade + sun-dappled lime center vein
				add_sculpted_canopy(
					parent,
					Vector3(leaf_x, leaf_y, z),
					2.35,
					leaf_mat,
					cluster_idx + (1 if side > 0.0 else 4),
					Vector3(1.52, 0.24, 1.02),
					"foliage"
				)
				add_horn(
					parent,
					Vector3(stem_x + side * 0.6, leaf_y + 0.16, z),
					0.18,
					4.8,
					mat_rib,
					0.18,
					Vector3(0.0, yaw, -side * 86.0),
					"foliage"
				)

			# 2. Twisting curved secondary vine tendrils grounded cleanly on alternating flanks
			var tendril_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
			var tx := cx + tendril_side * (safe_min_x + 1.8)
			var ty := sample_surface_y(tx, z - 2.0)
			var th := 8.0 + float(cluster_idx % 4) * 2.2
			add_horn(parent, Vector3(tx, ty - 0.8, z - 2.0), 0.78, th, mat_vine, 0.44, Vector3(10.0, tendril_side * 28.0, tendril_side * 12.0), "organic")
			add_horn(parent, Vector3(tx + tendril_side * 0.8, ty + th * 0.36, z - 2.8), 0.48, th * 0.65, mat_bark, 0.52, Vector3(-16.0, -tendril_side * 40.0, -tendril_side * 20.0), "wood")
			add_sculpted_canopy(parent, Vector3(tx + tendril_side * 0.4, ty + th * 0.86, z - 4.2), 1.75, mat_leaf_b, cluster_idx + 2, Vector3(1.45, 0.48, 1.15), "foliage")

			# 2b. Periodic sweeping curved living-vine arches overhead (high clearance >= 8.2m)
			if cluster_idx % 4 == 2 and cluster_idx > 0:
				var arch_span_half := safe_min_x + 0.3
				var arch_spring_y := cy + 7.6
				for a_side: float in [-1.0, 1.0]:
					var ax := cx + a_side * arch_span_half
					var a_bot := sample_surface_y(ax, z - 4.0) - 1.6
					var a_h := maxf(4.0, arch_spring_y - a_bot)
					add_fluted_column(parent, Vector3(ax, (a_bot + arch_spring_y) * 0.5, z - 4.0), 0.58, a_h, mat_vine, 8, Vector3.ZERO, "organic")
					add_horn(parent, Vector3(ax, arch_spring_y - 0.6, z - 4.0), 0.28, 3.8, mat_rib, 0.48, Vector3(0.0, a_side * 25.0, -a_side * 48.0), "foliage")
				add_curved_arch(parent, Vector3(cx, arch_spring_y, z - 4.0), arch_span_half * 2.0, 2.9, 0.72, 0.95, mat_vine, Vector3.ZERO, "organic")
				add_sculpted_canopy(parent, Vector3(cx, arch_spring_y + 3.1, z - 4.0), 1.95, mat_leaf_a, cluster_idx + 5, Vector3(1.6, 0.42, 1.0), "foliage")

			# 3. Lower-to-mid altitude props: giant colorful magic beans & ribbed fairy-mushrooms grounded on flank
			if prog < 0.72:
				var prop_side := -tendril_side
				var px := cx + prop_side * (safe_min_x + 1.1)
				if cluster_idx % 2 == 0:
					var bm := bean_mats[cluster_idx % bean_mats.size()]
					var bm2 := bean_mats[(cluster_idx + 1) % bean_mats.size()]
					var by1 := sample_surface_y(px, z + 2.2)
					var px2 := px + prop_side * 1.3
					var by2 := sample_surface_y(px2, z + 0.6)
					add_capsule(parent, Vector3(px, by1 + 0.85, z + 2.2), 0.72, 2.2, bm, Vector3(24.0, float(cluster_idx * 37), 32.0 * prop_side))
					add_capsule(parent, Vector3(px2, by2 + 0.65, z + 0.6), 0.56, 1.75, bm2, Vector3(-18.0, float(cluster_idx * 53), -26.0 * prop_side))
					add_horn(parent, Vector3(px, by1 + 1.3, z + 2.2), 0.14, 1.9, mat_rib, 0.50, Vector3(8.0, prop_side * 35.0, -prop_side * 15.0), "foliage")
				else:
					# Oversized ribbed fairy-mushroom grounded cleanly into terrain
					var my := sample_surface_y(px, z + 2.0)
					var sh_h := 2.4 + float(cluster_idx % 3) * 0.65
					add_fluted_column(parent, Vector3(px, my - 0.3 + sh_h * 0.5, z + 2.0), 0.56, sh_h + 0.4, mat_shroom_stem, 10, Vector3.ZERO, "organic")
					add_ornate_dome(parent, Vector3(px, my + sh_h * 0.78, z + 2.0), 1.85, 1.45, mat_shroom_cap, 14, "organic")
					add_torus(parent, Vector3(px, my + sh_h * 0.80, z + 2.0), 1.72, 0.16, mat_shroom_stem, Vector3.ZERO, "organic")
					add_sphere(parent, Vector3(px + 0.72, my + sh_h * 1.24, z + 2.55), 0.32, mat_cloud)
					add_sphere(parent, Vector3(px - 0.76, my + sh_h * 1.18, z + 1.55), 0.28, mat_cloud)

		# 4. Sculpted multi-lobed cumulus clouds beside & below the vine (much richer as you climb!)
		if prog >= 0.22 or cluster_idx % 2 == 0:
			var cloud_side := 1.0 if ((cluster_idx % 3) != 0) else -1.0
			var cloud_dist := safe_min_x + 9.0 + float(cluster_idx % 4) * 3.5
			var cloud_y := cy - lerpf(7.0, 2.2, prog) + sin(float(cluster_idx) * 1.7) * 2.5
			var cm := mat_cloud if prog > 0.42 else mat_cloud_soft
			_add_cloud_cluster(parent, Vector3(cx + cloud_side * cloud_dist, cloud_y, z), 2.8 + prog * 1.6, cm)
			if prog > 0.45:
				_add_cloud_cluster(parent, Vector3(cx - cloud_side * (cloud_dist + 4.0), cloud_y - 3.5, z - 5.0), 3.4 + prog * 1.4, mat_cloud)

		# 5. Grand distant floating cloud islands with beveled Gothic castle spires (every 5th cluster)
		if cluster_idx % 5 == 2:
			var isl_side := 1.0 if ((cluster_idx % 10) < 5) else -1.0
			var isl_pos := Vector3(cx + isl_side * (36.0 + float(cluster_idx % 3) * 8.0), cy + 5.0 + prog * 10.0, z - 8.0)
			_add_floating_cloud_island(parent, isl_pos, mat_cloud, mat_leaf_a, mat_castle_stone, mat_castle_blue, mat_gold)

		z -= 18.5
		cluster_idx += 1

	# 6. Grand Cloud-Giant Castle Gate framing the Summit Plaza!
	_build_summit_cloud_castle_gate(parent, _summit_pos, mat_cloud, mat_castle_stone, mat_castle_blue, mat_gold, mat_harp_string)


func _add_cloud_cluster(parent: Node3D, center: Vector3, base_r: float, mat: Material) -> void:
	var s_seed := int(absf(center.x * 3.0 + center.z)) % 9 + 1
	add_sculpted_canopy(parent, center, base_r, mat, s_seed, Vector3(1.38, 0.72, 1.18), "cloud")
	add_sculpted_canopy(parent, center + Vector3(base_r * 0.95, base_r * 0.16, base_r * 0.3), base_r * 0.80, mat, s_seed + 2, Vector3(1.18, 0.76, 1.05), "cloud")
	add_sculpted_canopy(parent, center + Vector3(-base_r * 0.92, base_r * 0.08, -base_r * 0.25), base_r * 0.84, mat, s_seed + 4, Vector3(1.22, 0.72, 1.05), "cloud")
	add_sculpted_canopy(parent, center + Vector3(0.0, base_r * 0.48, -base_r * 0.15), base_r * 0.72, mat, s_seed + 6, Vector3(1.10, 0.82, 1.02), "cloud")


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
	add_sculpted_canopy(parent, pos, 5.6, mat_grass, 3, Vector3(1.18, 0.36, 1.18), "foliage")
	# Distant beveled Gothic fairytale castle turret silhouette on the floating island
	add_beveled_box(parent, pos + Vector3(0.0, 5.2, 0.0), Vector3(4.2, 8.6, 4.2), mat_stone, Vector3.ZERO, 0.65, "stone")
	add_torus(parent, pos + Vector3(0.0, 9.4, 0.0), 2.35, 0.28, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(parent, pos + Vector3(0.0, 12.1, 0.0), 0.15, 2.75, 5.4, mat_blue)
	add_ornate_dome(parent, pos + Vector3(0.0, 14.7, 0.0), 0.65, 0.85, mat_gold, 8, "metal")
	add_fluted_column(parent, pos + Vector3(3.4, 3.6, 1.2), 1.25, 5.4, mat_stone, 10, Vector3.ZERO, "stone")
	add_torus(parent, pos + Vector3(3.4, 6.2, 1.2), 1.38, 0.16, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(parent, pos + Vector3(3.4, 7.8, 1.2), 0.10, 1.5, 3.2, mat_blue)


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

	# Sculpted cumulus foundation surrounding the summit cloud castle
	_add_cloud_cluster(castle, Vector3(-tower_x - 2.0, -1.6, -9.0), 5.6, mat_cloud)
	_add_cloud_cluster(castle, Vector3(tower_x + 2.0, -1.6, -9.0), 5.6, mat_cloud)
	_add_cloud_cluster(castle, Vector3(0.0, -2.4, back_z - 3.0), 7.2, mat_cloud)

	# Twin colossal Beveled Gothic Cloud-Giant Castle Turrets grounded around the summit plaza
	for side: float in [-1.0, 1.0]:
		var tx := side * tower_x
		var t_bot := minf(-2.0, sample_surface_y(summit_pos.x + tx, summit_pos.z + back_z) - summit_pos.y - 2.5)
		var t_top := 18.0
		add_beveled_box(castle, Vector3(tx, (t_bot + t_top) * 0.5, back_z), Vector3(5.6, t_top - t_bot, 5.6), mat_stone, Vector3.ZERO, 0.85, "stone")
		add_fluted_column(castle, Vector3(tx, (t_bot + t_top) * 0.5, back_z), 3.0, t_top - t_bot, mat_stone, 14, Vector3.ZERO, "stone")
		add_torus(castle, Vector3(tx, 9.6, back_z), 3.25, 0.28, mat_gold, Vector3.ZERO, "metal")
		add_torus(castle, Vector3(tx, 18.2, back_z), 3.35, 0.36, mat_gold, Vector3.ZERO, "metal")
		add_ornate_dome(castle, Vector3(tx, 18.3, back_z), 3.35, 2.2, mat_blue, 14, "roof")
		add_cylinder(castle, Vector3(tx, 23.2, back_z), 0.14, 3.45, 8.4, mat_blue)
		add_cylinder(castle, Vector3(tx, 28.0, back_z), 0.10, 0.12, 2.4, mat_gold)
		add_beveled_box(castle, Vector3(tx + 1.2 * side, 28.6, back_z), Vector3(2.4, 1.0, 0.14), mat_gold, Vector3.ZERO, 0.05, "metal")

		# Side flanking sculpted golden harps grounded cleanly on cloud plinths outside SummitPad edges
		var hx := side * (tower_x + 0.8)
		var h_bot := minf(-1.2, sample_surface_y(summit_pos.x + hx, summit_pos.z - 10.5) - summit_pos.y - 2.0)
		add_fluted_column(castle, Vector3(hx, h_bot * 0.5, -10.5), 1.85, absf(h_bot) + 0.4, mat_stone, 12, Vector3.ZERO, "stone")
		add_torus(castle, Vector3(hx, 0.35, -10.5), 1.75, 0.18, mat_gold, Vector3.ZERO, "metal")
		add_fluted_column(castle, Vector3(hx, 3.2, -10.5), 0.34, 6.4, mat_gold, 10, Vector3.ZERO, "metal")
		add_horn(castle, Vector3(hx, 6.1, -10.5), 0.30, 2.7, mat_gold, 0.42, Vector3(0.0, 0.0, side * 72.0), "metal")
		add_cylinder(castle, Vector3(hx - side * 1.1, 3.1, -10.5), 0.05, 0.05, 5.2, mat_harp_string)
		add_cylinder(castle, Vector3(hx - side * 1.6, 3.0, -10.5), 0.05, 0.05, 4.8, mat_harp_string)

	# Monumental Curved Gothic Castle Gatehouse Archway & Golden Crown Emblem behind the summit pad
	add_curved_arch(castle, Vector3(0.0, 10.2, back_z), tower_x * 2.0 - 1.4, 4.4, 2.2, 3.0, mat_stone, Vector3.ZERO, "stone")
	add_curved_arch(castle, Vector3(0.0, 10.8, back_z), tower_x * 2.0 - 0.8, 4.65, 0.45, 3.25, mat_gold, Vector3.ZERO, "metal")
	for m_idx in range(-5, 6):
		var mx := float(m_idx) * 2.0
		var my_m := 15.6 + (1.0 - absf(float(m_idx)) * 0.14) * 0.9
		add_beveled_box(castle, Vector3(mx, my_m, back_z), Vector3(1.1, 1.3, 2.6), mat_stone, Vector3.ZERO, 0.14, "stone")
	# Central sky-castle spire rising above the gatehouse with golden torus crown
	add_beveled_box(castle, Vector3(0.0, 19.6, back_z), Vector3(3.8, 7.2, 3.8), mat_stone, Vector3.ZERO, 0.55, "stone")
	add_torus(castle, Vector3(0.0, 23.2, back_z), 2.35, 0.28, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(castle, Vector3(0.0, 26.0, back_z), 0.12, 2.55, 5.8, mat_blue)
	add_ornate_dome(castle, Vector3(0.0, 28.8, back_z), 0.95, 1.25, mat_gold, 10, "metal")


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Floating bioluminescent fairy-spores with magical amethyst-violet & emerald-gold glow
	ambiance.add_follow_particles({
		"name": "BeanstalkFairySpores",
		"shape": "sphere",
		"radius": 0.09,
		"amount": 220,
		"lifetime": 5.5,
		"box_extents": Vector3(24.0, 12.0, 28.0),
		"offset": Vector3(0.0, 6.0, -8.0),
		"direction": Vector3(0.0, 1.0, 0.0),
		"spread": 55.0,
		"velocity_min": 0.55,
		"velocity_max": 1.45,
		"gravity": Vector3(0.0, 0.28, 0.0),
		"turbulence": 1.25,
		"turbulence_scale": 3.0,
		"scale_min": 0.55,
		"scale_max": 1.45,
		"color_start": Color(0.72, 0.32, 1.0, 0.0),
		"color_mid": Color(0.92, 0.96, 0.46, 0.92),
		"color_end": Color(0.22, 0.98, 0.74, 0.0),
		"additive": true,
		"emissive_boost": 1.75,
	})

	# 2. Tumbling twilight emerald/gold vine leaves in a turbulent canopy breeze
	ambiance.add_follow_particles({
		"name": "BeanstalkCanopyLeaves",
		"shape": "petal",
		"mesh_size": Vector3(0.28, 0.04, 0.18),
		"amount": 150,
		"lifetime": 6.0,
		"box_extents": Vector3(26.0, 14.0, 30.0),
		"offset": Vector3(0.0, 10.0, -8.0),
		"direction": Vector3(0.35, -0.55, 0.22),
		"spread": 42.0,
		"velocity_min": 1.2,
		"velocity_max": 2.8,
		"gravity": Vector3(0.25, -0.65, 0.12),
		"turbulence": 1.85,
		"turbulence_scale": 2.6,
		"scale_min": 0.75,
		"scale_max": 1.55,
		"color_start": Color(0.28, 0.84, 0.30, 0.0),
		"color_mid": Color(0.58, 0.92, 0.28, 0.92),
		"color_end": Color(1.00, 0.86, 0.32, 0.0),
		"additive": false,
		"emissive_boost": 1.0,
	})

	# 3. 16 enchanted amethyst-violet, golden-amber fairy-lantern & bioluminescent emerald spore lights
	var fairy_gold := Color(1.0, 0.82, 0.30)
	var bio_emerald := Color(0.20, 0.98, 0.72)
	var bio_violet := Color(0.74, 0.34, 1.0)
	var warm_amber := Color(1.0, 0.68, 0.24)
	var twilight_palette: Array[Color] = [fairy_gold, bio_emerald, bio_violet]

	# 5 milestone arch fairy-lanterns (vine sprout, canopy pergola, golden harp, teacup arch, drawbridge)
	var milestone_ts: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	for m_idx in range(milestone_ts.size()):
		var mz := Z_START - milestone_ts[m_idx] * total_length
		var msp := sample_spine(mz)
		var mcol: Color = twilight_palette[m_idx % twilight_palette.size()]
		ambiance.add_accent_light(
			Vector3(float(msp["x"]), float(msp["y"]) + 7.2, mz - 1.2),
			mcol,
			9.0 + float(m_idx % 2) * 1.5,
			28.0,
			0.22,
			2.0 + float(m_idx) * 0.2,
			float(m_idx) * 1.4,
			0.44,
			3.6
		)

	# 8 bioluminescent spore & fairy-lantern lights along vine flanks and arches
	var vine_ts: Array[float] = [0.06, 0.23, 0.41, 0.58, 0.75, 0.80, 0.91, 0.96]
	for i in range(vine_ts.size()):
		var z := Z_START - vine_ts[i] * total_length
		var sp := sample_spine(z)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var lx := float(sp["x"]) + side * (path_half_width + 3.0)
		var ly := sample_surface_y(lx, z) + 3.6
		var col: Color = bio_violet if (i % 3 == 0) else (bio_emerald if (i % 3 == 1) else warm_amber)
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			7.0 + float(i % 3) * 0.8,
			24.0,
			0.28,
			1.9 + float(i % 3) * 0.35,
			float(i) * 1.1,
			0.34,
			3.4
		)

	# 3 Cloud Castle summit beacons (twin golden harps + central gatehouse crown)
	var tower_x := path_half_width + 4.4
	ambiance.add_accent_light(
		_summit_pos + Vector3(-tower_x, 7.2, -10.5),
		fairy_gold,
		10.5,
		28.0,
		0.20,
		2.1,
		0.3,
		0.48,
		3.8
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(tower_x, 7.2, -10.5),
		fairy_gold,
		10.5,
		28.0,
		0.20,
		2.1,
		3.4,
		0.48,
		3.8
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 12.2, -17.0),
		warm_amber,
		12.5,
		34.0,
		0.18,
		1.8,
		1.6,
		0.56,
		4.2
	)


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
		var mag := float((step >> 1) + 1) * 2.4
		cand = _nudge_z_outside_chasms(clampf(target_z + dir * mag, z_min, z_max), 6.0)
	return cand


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
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8008
	var placed_obstacle_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

	# Helper to place friendly Act I (Young) tutorial signs along the vine verge
	var place_tutorial_sign := func(t_pos: float, side: float, text: String) -> void:
		var sz := _nudge_z_outside_chasms(Z_START - t_pos * total_length, 6.0)
		var sp := sample_spine(sz)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, sz), sz), text, -side * 18.0)

	# =========================================================================
	# ACT I (YOUNG) SET-PIECE 1: Dewdrop & Fairy-Shroom Geyser Sky-Vault Lane
	# Teaches Charged Leap (Hold SPACE + W) + downhill Geyser Sky-Vaulting!
	# =========================================================================
	place_tutorial_sign.call(0.068, 1.0, "HOLD [SPACE] + [W] TO CHARGED LEAP!\nRIDE THE DEWDROP GEYSERS!")
	var vault_lane_ts: Array[float] = [0.084, 0.102, 0.120]
	for v_idx in range(vault_lane_ts.size()):
		var vz := _resolve_spaced_z(Z_START - vault_lane_ts[v_idx] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(vz)
		var vx := (-1.0 if v_idx % 2 == 0 else 1.0) * (x_max * 0.34)
		var v_vis := _create_fairy_shroom_bounce_visual(v_idx) if v_idx == 1 else _create_dewdrop_bounce_visual(200 + v_idx)
		spawn_themed_obstacle(vz, vx, v_vis, {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.65,
			"knock_impulse": 26.0,
			"zone_radius": 2.7,
		})

	# =========================================================================
	# ACT I (YOUNG) SET-PIECE 2: Steep Vine Gecko-Crawl Corridor
	# Teaches Gecko Crawl (Hold RMB) through rhythmic sweeping vines!
	# =========================================================================
	place_tutorial_sign.call(0.175, -1.0, "HOLD [RMB] TO GECKO CRAWL STEEP VINES!\nDUCK LOW UNDER SWEEPING THORNS!")
	var crawl_sweeper_ts: Array[float] = [0.188, 0.208]
	for c_idx in range(crawl_sweeper_ts.size()):
		var cz := _resolve_spaced_z(Z_START - crawl_sweeper_ts[c_idx] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(cz)
		var cx_off := (1.0 if c_idx % 2 == 0 else -1.0) * (x_max * 0.20)
		spawn_themed_obstacle(cz, cx_off, _create_thorny_vine_sweeper_visual(200 + c_idx), {
			"kind": ThemedObstacleScript.ObstacleKind.SWEEPER_BAR,
			"speed": 1.45 + float(c_idx) * 0.18,
			"knock_impulse": 14.5,
			"zone_radius": 3.0,
		})

	# =========================================================================
	# ACT I (YOUNG) SET-PIECE 3: Barrel-Roll Beetle Slalom + Cloud Tailwind Strip
	# Teaches Q / E Barrel Roll dodging, then rewards with breezy -Z Cloud Tailwinds!
	# =========================================================================
	place_tutorial_sign.call(0.422, 1.0, "TAP [Q] / [E] TO BARREL ROLL!\nDODGE CHARGING BEETLES & VINES!")
	var slalom_beetle_ts: Array[float] = [0.440, 0.468]
	for b_idx in range(slalom_beetle_ts.size()):
		var bz := _nudge_z_outside_chasms(Z_START - slalom_beetle_ts[b_idx] * total_length, 6.0)
		var bx := (-1.0 if b_idx % 2 == 0 else 1.0) * (x_max * 0.42)
		spawn_themed_patrol(bz, bx, _create_rhino_beetle_visual(200 + b_idx), {
			"name": "Armored Rhinoceros Beetle",
			"patrol_radius": 4.2,
			"move_speed": 2.6 + float(b_idx) * 0.22,
			"knockback_impulse": 18.0,
			"hit_radius": 1.45,
		})

	place_tutorial_sign.call(0.585, -1.0, "SKY VORTEX LAUNCHERS AHEAD!\nDODGE OR RIDE THE UPWARD BLAST!")
	var tailwind_ts: Array[float] = [0.595, 0.608]
	for w_idx in range(tailwind_ts.size()):
		var wz := _resolve_spaced_z(Z_START - tailwind_ts[w_idx] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(wz)
		var wx := (0.0 if w_idx == 1 else (-0.24 if w_idx == 0 else 0.24)) * x_max
		spawn_themed_obstacle(wz, wx, _create_cloud_tailwind_visual(w_idx), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.45,
			"knock_impulse": 28.0 + float(w_idx) * 2.0,
			"zone_radius": 3.1,
		})

	# =========================================================================
	# ACT I (YOUNG) SET-PIECE 4: Cloud Castle Sky-Vault & Vortex Finale
	# Punishing sky vortex launcher into twin glowing fairy-shroom sky-vault pads!
	# =========================================================================
	place_tutorial_sign.call(0.872, 1.0, "CLOUD CASTLE FINAL SPRINT!\nSKY-VAULT PAST THE VORTEX TO THE CROWN!")
	var finale_wind_z := _resolve_spaced_z(Z_START - 0.888 * total_length, placed_obstacle_zs, 6.5)
	placed_obstacle_zs.append(finale_wind_z)
	spawn_themed_obstacle(finale_wind_z, 0.0, _create_cloud_tailwind_visual(10), {
		"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
		"burst_interval": 2.35,
		"knock_impulse": 32.0,
		"zone_radius": 3.2,
	})
	for f_idx in range(2):
		var fz := _resolve_spaced_z(Z_START - (0.908 + float(f_idx) * 0.016) * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(fz)
		var fx := (-0.42 if f_idx == 0 else 0.42) * x_max
		spawn_themed_obstacle(fz, fx, _create_fairy_shroom_bounce_visual(10 + f_idx), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.55,
			"knock_impulse": 28.0,
			"zone_radius": 2.7,
		})

	# =========================================================================
	# PLAYFUL AMBIENT BEANSTALK HAZARDS (Friendly Act I Young pacing)
	# =========================================================================
	# 1. 14 Giant Hornets / Snapping Vine-Pods (BITER, progressively denser toward the summit)
	var biter_ts := progressive_ts(14, 0.09, 0.93, 1.65, 8011)
	for i in range(biter_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - biter_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.35, x_max)
		var is_hornet := (i % 2 == 0)
		var visual := _create_giant_hornet_visual(i) if is_hornet else _create_snapping_vine_pod_visual(i)
		spawn_themed_biter(z, x_off, visual, {
			"name": "Giant Hornet" if is_hornet else "Snapping Vine-Pod",
			"patrol_radius": 4.2,
			"move_speed": 3.6 + float(i % 3) * 0.16,
			"detect_radius": 7.6,
			"latch_duration": 1.55,
			"tug_force": 32.0,
			"hit_radius": 1.0,
		})

	# 2. 7 Armored Rhinoceros Beetles (PATROL_KNOCKBACK)
	var patrol_ts := progressive_ts(7, 0.18, 0.93, 1.85, 8022)
	for i in range(patrol_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - patrol_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_rhino_beetle_visual(i), {
			"name": "Armored Rhinoceros Beetle",
			"patrol_radius": 4.6,
			"move_speed": 2.7 + float(i % 3) * 0.15,
			"knockback_impulse": 19.0,
			"hit_radius": 1.5,
		})

	# 3. 8 Bouncing Dewdrop / Leaf-Spring Pads (GEYSER_BOUNCE)
	var bounce_ts := progressive_ts(8, 0.16, 0.86, 1.65, 8033)
	for i in range(bounce_ts.size()):
		var z := _resolve_spaced_z(Z_START - bounce_ts[i] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.20, x_max * 0.82)
		spawn_themed_obstacle(z, x_off, _create_dewdrop_bounce_visual(i), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.85,
			"knock_impulse": 27.0,
			"zone_radius": 2.6,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 4. 8 Swinging Thorny Vine Tendrils (SWEEPER_BAR)
	var sweeper_ts := progressive_ts(8, 0.17, 0.87, 1.65, 8044)
	for i in range(sweeper_ts.size()):
		var z := _resolve_spaced_z(Z_START - sweeper_ts[i] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := 1.0 if (i % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(0.15, x_max * 0.42)
		spawn_themed_obstacle(z, x_off, _create_thorny_vine_sweeper_visual(i), {
			"kind": ThemedObstacleScript.ObstacleKind.SWEEPER_BAR,
			"speed": 1.65 + float(i % 3) * 0.16,
			"knock_impulse": 16.5,
			"zone_radius": 3.1,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 5. Pair 3 extra Giant Hornets / Snapping Vine-Pods guarding upper obstacles (t > 0.6)
	var guard_count := 0
	for idx in range(upper_obstacle_anchors.size()):
		if idx % 3 != 0 or guard_count >= 3:
			continue
		var anchor: Dictionary = upper_obstacle_anchors[idx]
		var gz := float(anchor["z"]) + (2.6 if (guard_count % 2 == 0) else -2.6)
		var gx := -signf(float(anchor["x"]) if absf(float(anchor["x"])) > 0.1 else 1.0) * rng.randf_range(x_max * 0.55, x_max)
		var is_hornet := (guard_count % 2 == 0)
		var visual := _create_giant_hornet_visual(100 + guard_count) if is_hornet else _create_snapping_vine_pod_visual(100 + guard_count)
		spawn_themed_biter(gz, gx, visual, {
			"name": "Giant Hornet" if is_hornet else "Snapping Vine-Pod",
			"patrol_radius": 4.0,
			"move_speed": 3.9,
			"detect_radius": 8.0,
			"latch_duration": 1.6,
			"tug_force": 33.0,
			"hit_radius": 1.0,
		})
		guard_count += 1

	# 6. Spawn all 5 varied Young Melee Weapon pickups along the Beanstalk so Young can smash biters!
	var weapon_ts: Array[float] = [0.045, 0.215, 0.445, 0.675, 0.855]
	var weapon_ids: Array[String] = ["slap_stick", "vine_staff", "toy_katana", "oak_mallet", "frying_pan"]
	for w_i in range(weapon_ts.size()):
		var wz := _nudge_z_outside_chasms(Z_START - weapon_ts[w_i] * total_length, 6.0)
		var wsp := sample_spine(wz)
		var w_side := -1.0 if (w_i % 2 == 0) else 1.0
		var wx := float(wsp["x"]) + w_side * minf(2.2, float(wsp["half_width"]) * 0.38)
		var wy := sample_surface_y(wx, wz)
		var wid: String = weapon_ids[w_i % weapon_ids.size()]
		var pickup: Node3D = YoungMeleePickupScript.spawn_pickup(parent, Vector3(wx, wy, wz), wid, _player_node)
		_terrain_toys.append(pickup)

	# 7. Act I (Young) Moving Platformer Challenges — 6 distinct beanstalk set-pieces!
	_build_beanstalk_platformer_challenges(parent)


func _build_beanstalk_platformer_challenges(parent: Node3D) -> void:
	## All 6 Act I (Young) Beanstalk platformer set-pieces are built directly into
	## the 2 REAL sheer vertical cliff steps (t=0.24, t=0.63) and 4 TRUE carved void
	## gaps (t=0.37..0.405, 0.54..0.575, 0.73..0.755, 0.79..0.825) so every single
	## platform has genuine purpose and falling into a void gap means instant death!
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.24, +6.2m) — Giant Leaf Vertical Elevator!
	#    You MUST ride the Giant Leaf Elevator up the sheer vine cliff face to
	#    reach the upper canopy terrace!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.24 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.0, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.5, -1.0, "SHEER VINE CLIFF AHEAD!\nRIDE THE GIANT LEAF ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("beanstalk", elev_deck_size),
		{
			"name": "BeanstalkLeafElevator",
			"speed": 2.0,
			"pause_sec": 1.05,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.37..0.398, 16.5m open sky abyss) — 2-Deck Leaf Shuttles!
	#    Road cuts off completely — comfortable ~2.8m hops across gliding leaves!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.37 * total_length
	var vg1_z_end := Z_START - 0.398 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "OPEN SKY CHASM!\nTIME YOUR LEAP ACROSS THE LEAF SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.6,
		shut_size,
		PlatformThemeFactory.make_deck_visual("beanstalk", shut_size),
		{
			"name": "BeanstalkLeafShuttle_1",
			"speed": 1.45,
			"pause_sec": 0.85,
			"phase": 0.0,
		}
	))

	var shut2_z := lerpf(vg1_z_start, vg1_z_end, 0.68)
	var shut2_sp := sample_spine(shut2_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut2_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.68) + 0.12, shut2_z),
		2.6,
		shut_size,
		PlatformThemeFactory.make_deck_visual("beanstalk", shut_size),
		{
			"name": "BeanstalkLeafShuttle_2",
			"speed": 1.45,
			"pause_sec": 0.85,
			"phase": 4.45,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.54..0.568, 16.5m open sky abyss) — Twin Bumblebee Taxis!
	#    Hop aboard two giant patrolling bumblebees carrying leaf decks over the void!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.54 * total_length
	var vg2_z_end := Z_START - 0.568 * total_length
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var bee_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg2_z_start + 5.2, -1.0, "CLOUD ABYSS!\nHOP ABOARD THE GIANT BUMBLEBEE TAXIS!")

	for b_i in range(2):
		var frac := 0.32 if b_i == 0 else 0.68
		var bz := lerpf(vg2_z_start, vg2_z_end, frac)
		var bsp := sample_spine(bz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(bsp["x"]), lerpf(vg2_y_start, vg2_y_end, frac) + 0.12, bz),
			2.6,
			bee_deck,
			PlatformThemeFactory.make_npc_carrier_visual("beanstalk", bee_deck),
			{
				"name": "BeanstalkBumblebeeCarrier_%d" % (b_i + 1),
				"speed": 1.40,
				"pause_sec": 0.80,
				"phase": 0.0 if b_i == 0 else 4.3,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.63, +6.5m) — Twin Fairy-Shroom Spring-Pads!
	#    Step on either glowing mushroom cap at the cliff base to rocket straight
	#    up onto the upper sky-vine tier!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.63 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "HIGH VINE LEDGE!\nSTEP ON A FAIRY-SHROOM TO SPRING UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 21.5, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("beanstalk", 2.2),
			{
				"name": "BeanstalkCliffSpringPad_%d" % (s_i + 1),
				"callout": "FAIRY CLIFF LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.73..0.752, 13.0m open sky abyss) — Mossy Log Roller Bridge!
	#    A single giant spinning mossy log bridges lip-to-lip over the open void!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.73 * total_length
	var vg3_z_end := Z_START - 0.752 * total_length
	var vg3_mid_z := (vg3_z_start + vg3_z_end) * 0.5
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var vg3_mid_sp := sample_spine(vg3_mid_z)
	var rol_r := 1.40
	var rol_len := maxf(13.2, (vg3_z_start - vg3_z_end) + 0.8)
	var rol_y := (vg3_y_start + vg3_y_end) * 0.5 - rol_r * 0.45
	place_plat_sign.call(vg3_z_start + 5.0, 1.0, "MOSSY LOG BRIDGE!\nCOUNTER-STEER THE SPIN OVER THE VOID!")

	register_moving_platform(MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(float(vg3_mid_sp["x"]), rol_y, vg3_mid_z),
		rol_r,
		rol_len,
		PlatformThemeFactory.make_roller_visual("beanstalk", rol_r, rol_len, true),
		{
			"name": "BeanstalkMossyLogRoller",
			"spin_speed": 1.05,
			"along_z": true,
			"push_strength": 0.62,
		}
	))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.79..0.818, 16.5m open sky abyss) — 3-Tile Crumbling Leaf Sprint!
	#    Sprint & hop across 3 giant crumbling leaves suspended over the abyss!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.79 * total_length
	var vg4_z_end := Z_START - 0.818 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var crumble_size := Vector3(5.0, 0.55, 4.6)
	var crumble_fracs: Array[float] = [0.22, 0.50, 0.78]
	var crumble_x_offs: Array[float] = [-0.8, 0.8, -0.3]
	place_plat_sign.call(vg4_z_start + 5.2, -1.0, "CRUMBLING LEAF CHASM!\nDON'T STOP — HOP BEFORE THEY DROP!")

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
			PlatformThemeFactory.make_deck_visual("beanstalk", crumble_size),
			{
				"name": "BeanstalkCrumblingLeaf_%d" % (c_idx + 1),
				"crumble_delay": 2.2,
				"reform_delay": 3.4,
			}
		))


func _create_giant_hornet_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "GiantHornet_%d" % idx
	var yellow := make_mat(Color(1.0, 0.82, 0.08), 0.35, 0.12)
	var black := make_mat(Color(0.08, 0.08, 0.10), 0.28, 0.25)
	var eye_red := make_mat(Color(1.0, 0.14, 0.10), 0.16, 0.10, Color(1.0, 0.10, 0.06), 1.9)
	var wing_mat := make_mat(Color(0.86, 0.95, 1.0), 0.14, 0.10, Color(0.75, 0.90, 1.0), 0.35, 0.45)

	# Striped yellow-black abdomen & thorax hovering slightly above ground
	add_sphere(root, Vector3(0.0, 0.62, -0.34), 0.30, yellow, Vector3(0.85, 0.82, 1.45))
	add_torus(root, Vector3(0.0, 0.62, -0.22), 0.25, 0.045, black, Vector3(90.0, 0.0, 0.0), "organic")
	add_torus(root, Vector3(0.0, 0.62, -0.46), 0.22, 0.045, black, Vector3(90.0, 0.0, 0.0), "organic")
	# Curved sharp black stinger at tail
	add_horn(root, Vector3(0.0, 0.60, -0.72), 0.075, 0.36, black, 0.22, Vector3(-102.0, 0.0, 0.0), "organic")
	# Thorax & head facing +Z
	add_sphere(root, Vector3(0.0, 0.68, 0.14), 0.24, black, Vector3(0.95, 0.90, 1.1))
	add_sphere(root, Vector3(0.0, 0.70, 0.44), 0.20, yellow, Vector3(1.05, 0.95, 0.92))
	# Fierce glowing crimson compound eyes
	add_sphere(root, Vector3(-0.14, 0.75, 0.56), 0.085, eye_red)
	add_sphere(root, Vector3(0.14, 0.75, 0.56), 0.085, eye_red)
	# Translucent beveled buzzing wings
	add_beveled_box(root, Vector3(-0.46, 0.92, 0.04), Vector3(0.76, 0.04, 0.32), wing_mat, Vector3(0.0, 18.0, 26.0), 0.015, "glass")
	add_beveled_box(root, Vector3(0.46, 0.92, 0.04), Vector3(0.76, 0.04, 0.32), wing_mat, Vector3(0.0, -18.0, -26.0), 0.015, "glass")
	return root


func _create_snapping_vine_pod_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "SnappingVinePod_%d" % idx
	var vine_green := make_mat(Color(0.14, 0.58, 0.18), 0.60, 0.04)
	var pod_magenta := make_mat(Color(0.84, 0.14, 0.46), 0.38, 0.08, Color(0.55, 0.06, 0.28), 0.45)
	var tooth_white := make_mat(Color(0.98, 0.97, 0.90), 0.28, 0.05)
	var eye_amber := make_mat(Color(1.0, 0.82, 0.12), 0.18, 0.10, Color(1.0, 0.72, 0.06), 1.9)

	# Coiled curved vine root legs & leafy collar at y = 0
	for side: float in [-1.0, 1.0]:
		add_horn(root, Vector3(side * 0.26, 0.02, 0.0), 0.09, 0.42, vine_green, 0.30, Vector3(0.0, 0.0, side * 22.0), "organic")
	add_sculpted_canopy(root, Vector3(0.0, 0.34, 0.0), 0.38, vine_green, idx + 2, Vector3(1.18, 0.34, 1.18), "foliage")
	# Chomping carnivorous bulb head
	add_sphere(root, Vector3(0.0, 0.62, 0.0), 0.42, vine_green, Vector3(1.05, 0.96, 1.15))
	add_sphere(root, Vector3(0.0, 0.64, 0.22), 0.34, pod_magenta, Vector3(0.95, 0.85, 0.82))
	# Glowing amber eyes
	add_sphere(root, Vector3(-0.20, 0.88, 0.26), 0.08, eye_amber)
	add_sphere(root, Vector3(0.20, 0.88, 0.26), 0.08, eye_amber)
	# Curved chomping white fangs along jaw
	for tx: float in [-0.20, -0.07, 0.07, 0.20]:
		add_horn(root, Vector3(tx, 0.78, 0.48), 0.04, 0.15, tooth_white, 0.18, Vector3(180.0, 0.0, 0.0), "organic")
		add_horn(root, Vector3(tx, 0.46, 0.48), 0.04, 0.15, tooth_white, 0.18, Vector3.ZERO, "organic")
	return root


func _create_rhino_beetle_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "RhinoBeetle_%d" % idx
	var carapace := make_mat(Color(0.10, 0.56, 0.42), 0.18, 0.78, Color(0.06, 0.28, 0.22), 0.25)
	var pronotum := make_mat(Color(0.32, 0.16, 0.64), 0.20, 0.82, Color(0.22, 0.08, 0.46), 0.30)
	var horn_mat := make_mat(Color(0.14, 0.12, 0.16), 0.22, 0.65)
	var eye_amber := make_mat(Color(1.0, 0.76, 0.14), 0.16, 0.15, Color(1.0, 0.68, 0.08), 1.8)

	# Six stout armored insect legs planted cleanly at y = 0
	for side: float in [-1.0, 1.0]:
		for lz: float in [-0.55, 0.0, 0.55]:
			add_capsule(root, Vector3(side * 0.78, 0.24, lz), 0.09, 0.52, horn_mat, Vector3(0.0, 0.0, side * 38.0))
	# Iridescent ribbed emerald domed wing-case & violet pronotum
	add_ornate_dome(root, Vector3(0.0, 0.44, -0.26), 0.84, 0.82, carapace, 10, "organic")
	add_sphere(root, Vector3(0.0, 0.66, 0.58), 0.52, pronotum, Vector3(0.95, 0.82, 0.92))
	# Glowing amber eyes
	add_sphere(root, Vector3(-0.34, 0.72, 0.92), 0.10, eye_amber)
	add_sphere(root, Vector3(0.34, 0.72, 0.92), 0.10, eye_amber)
	# True curved armored rhinoceros horn jutting forward (+Z) & upward
	add_horn(root, Vector3(0.0, 0.66, 0.92), 0.15, 1.15, horn_mat, 0.52, Vector3(68.0, 0.0, 0.0), "organic")
	return root


func _create_dewdrop_bounce_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "DewdropBouncePad_%d" % idx
	var vine := make_mat(Color(0.16, 0.48, 0.16), 0.72, 0.04)
	var leaf := make_mat(Color(0.24, 0.74, 0.26), 0.52, 0.05, Color(0.12, 0.42, 0.14), 0.22)
	var dew := make_mat(Color(0.38, 0.92, 1.0), 0.08, 0.20, Color(0.24, 0.86, 1.0), 1.2, 0.72)

	# Coiled torus spring vine base + organic sculpted emerald leaf cushion + ribbed giant dewdrop dome
	add_torus(root, Vector3(0.0, 0.16, 0.0), 1.48, 0.22, vine, Vector3.ZERO, "organic")
	add_sculpted_canopy(root, Vector3(0.0, 0.40, 0.0), 1.95, leaf, idx + 3, Vector3(1.18, 0.22, 1.18), "foliage")
	add_ornate_dome(root, Vector3(0.0, 0.48, 0.0), 1.42, 0.92, dew, 12, "glass")
	return root


func _create_thorny_vine_sweeper_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ThornyVineSweeper_%d" % idx
	var bark := make_mat(Color(0.30, 0.20, 0.12), 0.82, 0.02)
	var vine := make_mat(Color(0.16, 0.52, 0.18), 0.68, 0.04)
	var thorn := make_mat(Color(0.92, 0.18, 0.22), 0.32, 0.12, Color(0.85, 0.12, 0.16), 0.85)

	# Gnarled fluted central vine hub + sweeping thorny tendril arm with curved crimson thorns
	add_fluted_column(root, Vector3(0.0, 0.65, 0.0), 0.52, 1.30, bark, 10, Vector3.ZERO, "wood")
	add_torus(root, Vector3(0.0, 0.92, 0.0), 0.62, 0.14, vine, Vector3.ZERO, "organic")
	add_cylinder(root, Vector3(0.0, 0.92, 0.0), 0.24, 0.24, 6.2, vine, Vector3(0.0, 0.0, 90.0))
	for tx: float in [-2.6, -1.6, -0.8, 0.8, 1.6, 2.6]:
		add_horn(root, Vector3(tx, 1.06, 0.0), 0.11, 0.44, thorn, 0.24, Vector3.ZERO, "organic")
		add_horn(root, Vector3(tx, 0.92, 0.18), 0.09, 0.38, thorn, 0.24, Vector3(90.0, 0.0, 0.0), "organic")
	return root


func _create_fairy_shroom_bounce_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "FairyShroomBounce_%d" % idx
	var stem := make_mat(Color(0.95, 0.90, 0.78), 0.78, 0.02)
	var cap := make_mat(Color(0.84, 0.22, 0.74), 0.36, 0.08, Color(0.66, 0.14, 0.62), 0.35)
	var glow := make_mat(Color(0.42, 0.98, 0.84), 0.16, 0.15, Color(0.28, 0.96, 0.78), 1.35)
	var spot := make_mat(Color(0.99, 0.98, 0.92), 0.45, 0.0)

	add_fluted_column(root, Vector3(0.0, 0.34, 0.0), 0.56, 0.95, stem, 10, Vector3.ZERO, "organic")
	add_torus(root, Vector3(0.0, 0.76, 0.0), 1.38, 0.18, glow, Vector3.ZERO, "organic")
	add_ornate_dome(root, Vector3(0.0, 0.78, 0.0), 1.68, 0.78, cap, 14, "organic")
	for sp_pos in [
		Vector3(0.0, 1.54, 0.0),
		Vector3(0.76, 1.30, 0.42),
		Vector3(-0.74, 1.28, 0.48),
		Vector3(0.58, 1.26, -0.66),
		Vector3(-0.62, 1.30, -0.58),
	]:
		add_sphere(root, sp_pos, 0.20, spot, Vector3(1.15, 0.48, 1.15))
	return root


func _create_cloud_tailwind_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "CloudTailwindStrip_%d" % idx
	var wind_cyan := make_mat(Color(0.54, 0.94, 1.0), 0.14, 0.18, Color(0.38, 0.88, 1.0), 1.25, 0.72)
	var cloud_w := make_mat(Color(0.97, 0.99, 1.0), 0.85, 0.0, Color(0.86, 0.94, 1.0), 0.30, 0.82)
	var gold_trim := make_mat(Color(1.0, 0.88, 0.34), 0.20, 0.75, Color(1.0, 0.82, 0.24), 0.75)

	# Swirling sunlit cloud-breeze vortex rings & golden updraft vanes
	add_torus(root, Vector3(0.0, 0.28, 0.0), 1.95, 0.15, wind_cyan, Vector3.ZERO, "glass")
	add_torus(root, Vector3(0.0, 0.92, 0.0), 1.52, 0.12, cloud_w, Vector3(12.0, 0.0, 0.0), "cloud")
	add_torus(root, Vector3(0.0, 1.55, 0.0), 1.10, 0.10, gold_trim, Vector3(-12.0, 0.0, 0.0), "metal")
	for arm_i in range(3):
		var ang := float(arm_i) * (TAU / 3.0)
		var r := 1.45
		add_horn(
			root,
			Vector3(cos(ang) * r, 0.36, sin(ang) * r),
			0.12,
			1.35,
			wind_cyan,
			0.42,
			Vector3(18.0, -rad_to_deg(ang), 14.0),
			"glass"
		)
	return root
