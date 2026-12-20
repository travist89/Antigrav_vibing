extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 10: Bifrost to Valhalla — Cosmic Rainbow Bridge
## 610m celestial ascent across an iridescent crystal-violet & golden-runic Bifrost
## through starry indigo-magenta nebulae, Viking rune monoliths, and Huginn the Hype Raven!


static func get_level_info() -> Dictionary:
	return {
		"id": "cosmic_valhalla",
		"name": "10. Bifrost to Valhalla",
		"subtitle": "Cosmic Rainbow Bridge — 610m through starry nebulae & Viking rune monoliths!",
		"mascot_name": "Huginn the Hype Raven",
		"length_m": 610,
		"height_m": 220,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 610.0,
		"height": 220.0,
		"half_width": 6.4,
		"friction": 0.89,
		"roughness": 0.34,
		"metallic": 0.28,
		"terrain_pattern": 7,
		"terrain_detail_scale": 0.52,
		"terrain_bump": 0.95,
		"terrain_accent": Color(0.45, 0.35, 0.78),
		"crack_emission_color": Color(0.42, 0.85, 1.0),
		"crack_emission_strength": 1.85,
		"guard_curb_height": 0.40,
		"off_path_margin": 0.85,
		"fall_depth_margin": 2.8,
		"pad_edge_margin": 0.48,
		"off_path_death_reason": "FELL OFF THE BIFROST! LOST IN THE COSMIC VOID!",
		"path_color": Color(0.28, 0.20, 0.48),
		"path_stripe_color": Color(0.36, 0.94, 0.98),
		"shoulder_color": Color(0.90, 0.70, 0.22),
		"slope_color": Color(0.26, 0.14, 0.44),
		"cliff_color": Color(0.06, 0.03, 0.14),
		"pad_color": Color(0.32, 0.22, 0.54),
		"summit_accent": Color(0.98, 0.80, 0.24),
		"mascot_accent": Color(0.30, 0.94, 1.0),
		"opening_sign": "BIFROST TO VALHALLA!\nDRAG YOUR LEGEND TO ASGARD!",
		"mascot_name": "Huginn the Hype Raven",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — MIDGARD GATE",
				"sign_text": "HEIMDALL OPENED THE BIFROST!\nDRAG YOUR LEGEND TO THE STARS!",
				"mascot_quote": "CAW CAW! ODIN HIMSELF IS WATCHING THIS GLORIOUS ASCENT!",
				"cheer_quotes": [
					"CAW CAW! ODIN HIMSELF IS WATCHING THIS GLORIOUS ASCENT!",
					"KEEP MOVING UP 10. BIFROST TO VALHALLA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"HEIMDALL SEES EVERY WOBBLE — MAKE IT GLORIOUS!",
				],
			},
			{
				"t": 0.32,
				"title": "32% — RUNESTONE ARCH",
				"sign_text": "EVEN THOR COULDN'T LIFT\nTHAT THIRD LEG! SKAL!",
				"mascot_quote": "BY VALHALLA'S MEAD, YOUR GRIT SHINES BRIGHTER THAN THE NEBULA!",
				"cheer_quotes": [
					"BY VALHALLA'S MEAD, YOUR GRIT SHINES BRIGHTER THAN THE NEBULA!",
					"KEEP MOVING UP 10. BIFROST TO VALHALLA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"MJOLNIR HAS NOTHING ON THAT MAGNIFICENT BROKEN LEG!",
				],
			},
			{
				"t": 0.5,
				"title": "50% — STARLIGHT HALFWAY",
				"sign_text": "HALFWAY ACROSS THE BIFROST!\nTHE COSMOS SINGS YOUR NAME!",
				"mascot_quote": "CAW-SOME! HALFWAY TO ASGARD — THE VALKYRIES ARE WRITING A SAGA!",
				"cheer_quotes": [
					"CAW-SOME! HALFWAY TO ASGARD — THE VALKYRIES ARE WRITING A SAGA!",
					"KEEP MOVING UP 10. BIFROST TO VALHALLA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"MUNINN BET ME THREE RUNES YOU'D MAKE IT — DON'T LET ME DOWN!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — LONGSHIP OVERLOOK",
				"sign_text": "NEITHER GRAVITY NOR RAGNAROK\nCAN HALT THIS CLIMB!",
				"mascot_quote": "SKAL, WARRIOR! EVERY STUMBLE ONLY MAKES THE LEGEND LOUDER!",
				"cheer_quotes": [
					"SKAL, WARRIOR! EVERY STUMBLE ONLY MAKES THE LEGEND LOUDER!",
					"KEEP MOVING UP 10. BIFROST TO VALHALLA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"DRAG THAT GIANT LEG STRAIGHT THROUGH THE COSMOS!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — ASGARDIAN GATES",
				"sign_text": "THE GOLDEN HALL SHINES ABOVE!\nCHARGE INTO ETERNITY!",
				"mascot_quote": "FINAL PUSH, EINHERJAR! THE MEAD HALL DOORS ARE SWINGING OPEN!",
				"cheer_quotes": [
					"FINAL PUSH, EINHERJAR! THE MEAD HALL DOORS ARE SWINGING OPEN!",
					"KEEP MOVING UP 10. BIFROST TO VALHALLA!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"CAW CAW! I CAN SMELL THE VICTORY FEAST FROM HERE!",
				],
			},
		],
		"summit_title": "GATE TO MUSTARD HEAVEN",
		"summit_sign_text": "MUSTARD HEAVEN AWAITS!\n610m COSMIC LEGEND!",
		"summit_mascot_quote": "SKAL! CAW CAW! BEYOND VALHALLA'S GATES LIES ETERNAL MUSTARD HEAVEN!",
		"boulder_ts": [0.23, 0.41, 0.59, 0.77, 0.91],
		"slip_ts": [0.20, 0.38, 0.56, 0.74, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_10_cosmic_valhalla",
		"blur_below_horizon": true,
		"ground_mist_color": Color(0.08, 0.03, 0.18),
		"sky_top": Color(0.015, 0.01, 0.06),
		"sky_horizon": Color(0.20, 0.07, 0.34),
		"ground_bottom": Color(0.01, 0.006, 0.04),
		"ground_horizon": Color(0.10, 0.04, 0.22),
		"sky_energy": 0.34,
		"enable_cloud_layer": false,
		"cloud_opacity": 0.0,
		"cloud_drift_speed": 0.0018,
		"cloud_lit_color": Color(0.56, 0.92, 1.0),
		"cloud_shadow_color": Color(0.22, 0.09, 0.38),
		"sun_azimuth_deg": 24.0,
		"sun_elevation_deg": 26.0,
		"sun_disc_color": Color(0.92, 0.78, 1.0),
		"sun_disc_size": 1.0,
		"sun_disc_intensity": 1.5,
		"mie_intensity": 0.14,
		"horizon_haze_color": Color(0.20, 0.08, 0.38),
		"horizon_haze_strength": 0.12,
		"sun_angle_max": 28.0,
		"ambient_sky_contrib": 0.42,
		"ambient_color": Color(0.20, 0.12, 0.42),
		"ambient_energy": 0.34,
		"tonemap_exposure": 0.88,
		"tonemap_white": 5.5,
		"ssao_enabled": true,
		"ssao_intensity": 2.2,
		"ssao_radius": 1.4,
		"fog_enabled": true,
		"fog_color": Color(0.10, 0.04, 0.24),
		"fog_light_energy": 0.65,
		"fog_density": 0.0014,
		"fog_depth_begin": 75.0,
		"fog_depth_end": 720.0,
		"fog_aerial": 0.24,
		"glow_enabled": true,
		"glow_intensity": 0.84,
		"glow_strength": 0.96,
		"glow_bloom": 0.36,
		"glow_hdr_threshold": 0.90,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.22,
		"adjustment_saturation": 1.26,
		"sun_color": Color(0.86, 0.78, 1.0),
		"sun_energy": 0.62,
		"sun_shadow_blur": 1.10,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-28.0, 24.0, 0.0),
	})


func _eval_center_x(t: float) -> float:
	# Majestic sweeping celestial arc across the starry void
	return sin(t * TAU * 1.7) * 25.0 + cos(t * TAU * 0.7) * 14.0


func _eval_height_curve(t: float) -> float:
	# Smooth strictly-monotonic cosmic ascent (0.0 at start, 1.0 at Valhalla)
	return lerpf(t, pow(t, 1.14), 0.62)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	# Huginn the Hype Raven: plump glossy obsidian-black cosmic raven with glowing cyan
	# rune-bright eyes, golden beak, fanned tail feathers, cute horned Viking iron helmet,
	# and a glowing mini golden shield strapped to its back (centered at y=0, facing +Z).
	var root := Node3D.new()
	var glow_boost := 1.0 + float(clampi(milestone_idx, 1, 6)) * 0.22

	var mat_obsidian := make_mat(Color(0.07, 0.07, 0.11), 0.22, 0.35)
	var mat_wing_sheen := make_mat(Color(0.11, 0.09, 0.22), 0.20, 0.45, Color(0.20, 0.12, 0.45), 0.25)
	var mat_gold := make_mat(Color(0.96, 0.76, 0.20), 0.24, 0.78, Color(0.95, 0.72, 0.15), 0.22 * glow_boost)
	var mat_cyan_rune := make_mat(Color(0.32, 0.96, 1.0), 0.15, 0.15, Color(0.24, 0.92, 1.0), 1.65 * glow_boost)
	var mat_iron := make_mat(Color(0.46, 0.50, 0.58), 0.32, 0.85)
	var mat_horn := make_mat(Color(0.92, 0.88, 0.76), 0.42, 0.08)
	var mat_claw := make_mat(Color(0.86, 0.62, 0.18), 0.48, 0.25)

	# Feet & legs resting cleanly at y = 0.0
	add_beveled_box(root, Vector3(-0.22, 0.05, 0.12), Vector3(0.20, 0.08, 0.36), mat_claw, Vector3.ZERO, 0.025, "organic")
	add_beveled_box(root, Vector3(0.22, 0.05, 0.12), Vector3(0.20, 0.08, 0.36), mat_claw, Vector3.ZERO, 0.025, "organic")
	add_cylinder(root, Vector3(-0.22, 0.24, 0.04), 0.06, 0.07, 0.36, mat_claw)
	add_cylinder(root, Vector3(0.22, 0.24, 0.04), 0.06, 0.07, 0.36, mat_claw)

	# Plump glossy obsidian body & subtle cosmic chest puff
	add_sphere(root, Vector3(0.0, 0.88, 0.0), 0.58, mat_obsidian, Vector3(0.96, 1.05, 1.08))
	add_sphere(root, Vector3(0.0, 0.84, 0.42), 0.32, mat_wing_sheen, Vector3(0.95, 0.92, 0.55))

	# Expressive raised raven wings on left & right with glowing cyan feather tips
	add_capsule(root, Vector3(-0.62, 0.94, -0.02), 0.20, 0.76, mat_wing_sheen, Vector3(12.0, 0.0, 32.0))
	add_capsule(root, Vector3(0.62, 0.94, -0.02), 0.20, 0.76, mat_wing_sheen, Vector3(12.0, 0.0, -32.0))
	add_beveled_box(root, Vector3(-0.82, 0.74, -0.10), Vector3(0.08, 0.28, 0.16), mat_cyan_rune, Vector3(12.0, 0.0, 34.0), 0.02, "rune")
	add_beveled_box(root, Vector3(0.82, 0.74, -0.10), Vector3(0.08, 0.28, 0.16), mat_cyan_rune, Vector3(12.0, 0.0, -34.0), 0.02, "rune")

	# Fanned raven tail feathers extending backward (-Z)
	add_beveled_box(root, Vector3(0.0, 0.56, -0.72), Vector3(0.26, 0.07, 0.62), mat_obsidian, Vector3(18.0, 0.0, 0.0), 0.02, "organic")
	add_beveled_box(root, Vector3(-0.24, 0.58, -0.68), Vector3(0.22, 0.07, 0.56), mat_wing_sheen, Vector3(16.0, 22.0, -8.0), 0.02, "organic")
	add_beveled_box(root, Vector3(0.24, 0.58, -0.68), Vector3(0.22, 0.07, 0.56), mat_wing_sheen, Vector3(16.0, -22.0, 8.0), 0.02, "organic")

	# Sleek raven head (y = 1.66) + golden beak (+Z) + glowing cyan rune-bright eyes
	add_sphere(root, Vector3(0.0, 1.64, 0.10), 0.36, mat_obsidian, Vector3(0.98, 0.95, 1.02))
	add_cylinder(root, Vector3(0.0, 1.56, 0.58), 0.03, 0.15, 0.44, mat_gold, Vector3(94.0, 0.0, 0.0))
	add_sphere(root, Vector3(-0.18, 1.68, 0.38), 0.09, mat_cyan_rune)
	add_sphere(root, Vector3(0.18, 1.68, 0.38), 0.09, mat_cyan_rune)

	# Cute Viking horned iron helmet atop Huginn's head with curved Viking horns
	add_sphere(root, Vector3(0.0, 1.90, 0.08), 0.34, mat_iron, Vector3(1.06, 0.74, 1.08))
	add_torus(root, Vector3(0.0, 1.84, 0.08), 0.35, 0.055, mat_gold, Vector3.ZERO, "metal")
	add_horn(root, Vector3(-0.28, 1.90, 0.08), 0.085, 0.42, mat_horn, 0.42, Vector3(0.0, 0.0, 48.0), "organic")
	add_horn(root, Vector3(0.28, 1.90, 0.08), 0.085, 0.42, mat_horn, 0.42, Vector3(0.0, 0.0, -48.0), "organic")

	# Glowing mini golden Viking round shield with torus rim strapped to Huginn's back (-Z)
	add_cylinder(root, Vector3(0.0, 1.00, -0.58), 0.34, 0.34, 0.09, mat_gold, Vector3(90.0, 0.0, 0.0))
	add_torus(root, Vector3(0.0, 1.00, -0.58), 0.35, 0.045, mat_iron, Vector3(90.0, 0.0, 0.0), "metal")
	add_sphere(root, Vector3(0.0, 1.00, -0.65), 0.13, mat_cyan_rune, Vector3(1.0, 1.0, 0.55))

	# Milestone progression flair: glowing rune gem / summit golden torus halo crest!
	if milestone_idx >= 3:
		add_prism(root, Vector3(0.0, 2.22, 0.10), Vector3(0.16, 0.24, 0.16), mat_cyan_rune)
	if milestone_idx >= 6:
		add_torus(root, Vector3(0.0, 2.42, 0.08), 0.42, 0.05, mat_gold, Vector3.ZERO, "metal")

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	# All pillars sit cleanly outside abs(local_x) >= path_half_width + 1.6 (8.0m)
	# and all overhead arches maintain >= 7.8m vertical clearance above the Bifrost!
	var root := Node3D.new()
	root.name = "ValhallaLandmark_%d" % milestone_idx
	root.position = pos
	parent.add_child(root)

	var mat_obsidian := make_mat(Color(0.09, 0.08, 0.16), 0.36, 0.42)
	var mat_gold := make_mat(Color(0.96, 0.76, 0.22), 0.24, 0.80, Color(0.95, 0.72, 0.16), 0.28)
	var mat_cyan := make_mat(Color(0.28, 0.94, 1.0), 0.16, 0.18, Color(0.24, 0.92, 1.0), 1.45)
	var mat_magenta := make_mat(Color(0.88, 0.28, 0.96), 0.18, 0.15, Color(0.85, 0.24, 0.95), 1.25)
	var mat_wood := make_mat(Color(0.32, 0.20, 0.14), 0.68, 0.10)
	var mat_steel := make_mat(Color(0.68, 0.74, 0.84), 0.22, 0.88)

	var px := path_half_width + 2.0  # 8.4m from center

	if milestone_idx == 1:
		# MIDGARD GATE: Fluted Asgardian obsidian pillars + curved runic arch + glowing torus rune rings
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_bot := gy - 0.8
			var col_top := 8.8
			var col_h := maxf(5.0, col_top - col_bot)
			var col_mid := (col_bot + col_top) * 0.5
			add_fluted_column(root, Vector3(s * px, col_mid, 0.0), 1.05, col_h, mat_obsidian, 12, Vector3.ZERO, "stone")
			add_beveled_box(root, Vector3(s * px, col_mid, 0.98), Vector3(0.42, col_h * 0.72, 0.18), mat_cyan, Vector3.ZERO, 0.05, "rune")
			add_beveled_box(root, Vector3(s * px, 9.1, 0.0), Vector3(2.35, 0.85, 2.35), mat_gold, Vector3.ZERO, 0.16, "metal")
			# Outer rune crystal seated on a sculpted cosmic asteroid pedestal + glowing rune ring
			var outer_x := s * (px + 2.7)
			var outer_gy := _local_ground_y(pos, outer_x, 0.0)
			add_sculpted_rock(root, Vector3(outer_x, outer_gy + 1.1, 0.0), 1.45, mat_obsidian, 1 + int(s > 0.0), Vector3(1.1, 1.35, 1.1), Vector3.ZERO, "rock")
			add_torus(root, Vector3(outer_x, outer_gy + 3.2, 0.0), 1.05, 0.14, mat_cyan, Vector3.ZERO, "rune")
			add_prism(root, Vector3(outer_x, outer_gy + 4.8, 0.0), Vector3(1.4, 3.2, 1.4), mat_cyan)
		# Grand curved obsidian & gold runestone arch (springing at y = 8.4m, clear height >= 8.2m)
		add_curved_arch(root, Vector3(0.0, 8.4, 0.0), px * 2.0, 3.4, 1.25, 2.0, mat_obsidian, Vector3.ZERO, "stone")
		add_curved_arch(root, Vector3(0.0, 8.5, 0.0), px * 1.94, 3.25, 0.38, 2.22, mat_gold, Vector3.ZERO, "metal")
		add_torus(root, Vector3(0.0, 12.1, 0.0), 1.65, 0.18, mat_cyan, Vector3(90.0, 0.0, 0.0), "rune")
		add_prism(root, Vector3(0.0, 12.1, 0.0), Vector3(1.6, 2.2, 1.4), mat_gold)

	elif milestone_idx == 2:
		# RUNESTONE ARCH: Fluted Obsidian Pillars + Giant Crossed Golden Battle-Axe Arch + Glowing Rune Halo
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_bot := gy - 0.8
			var col_top := 7.6
			var col_h := maxf(4.5, col_top - col_bot)
			var col_mid := (col_bot + col_top) * 0.5
			add_fluted_column(root, Vector3(s * px, col_mid, 0.0), 1.12, col_h, mat_obsidian, 12, Vector3.ZERO, "stone")
			add_beveled_box(root, Vector3(s * px, col_mid, 1.06), Vector3(0.42, col_h * 0.78, 0.16), mat_cyan, Vector3.ZERO, 0.05, "rune")
			add_torus(root, Vector3(s * px, 7.8, 0.0), 1.32, 0.22, mat_gold, Vector3.ZERO, "metal")
			# Giant golden battle-axe shafts springing from y = 7.8m at x = +/-8.4m and crossing at y = 11.2m
			add_cylinder(root, Vector3(s * 3.0, 10.6, 0.0), 0.34, 0.40, 12.6, mat_gold, Vector3(0.0, 0.0, s * 62.0))
			# Double-headed crescent axe blades crowning the arch high above (y = 12.0m..13.8m)
			add_prism(root, Vector3(-s * 1.9, 12.8, 0.0), Vector3(3.4, 2.6, 0.45), mat_steel, Vector3(0.0, 0.0, s * 28.0))
			add_beveled_box(root, Vector3(-s * 1.9, 12.8, 0.0), Vector3(2.2, 0.35, 0.62), mat_cyan, Vector3(0.0, 0.0, s * 28.0), 0.06, "rune")
		# Radiant rune torus halo & medallion at the axe crossing (y = 12.1m)
		add_torus(root, Vector3(0.0, 12.1, 0.0), 1.75, 0.22, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
		add_torus(root, Vector3(0.0, 12.1, 0.0), 1.25, 0.12, mat_cyan, Vector3(90.0, 0.0, 0.0), "rune")
		add_sphere(root, Vector3(0.0, 12.1, 0.0), 0.72, mat_cyan)

	elif milestone_idx == 3:
		# STARLIGHT HALFWAY: Braided 5-Band Curved Prismatic Bifrost Rainbow Arch + Fluted Asgardian Pillars!
		var band_colors: Array[Color] = [
			Color(0.98, 0.30, 0.44),
			Color(0.98, 0.76, 0.22),
			Color(0.28, 0.96, 0.68),
			Color(0.28, 0.90, 1.0),
			Color(0.78, 0.34, 1.0),
		]
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_bot := gy - 0.8
			var col_top := 9.0
			var col_h := maxf(5.0, col_top - col_bot)
			add_fluted_column(root, Vector3(s * px, (col_bot + col_top) * 0.5, 0.0), 1.18, col_h, mat_gold, 14, Vector3.ZERO, "metal")
			add_torus(root, Vector3(s * px, 9.2, 0.0), 1.38, 0.22, mat_obsidian, Vector3.ZERO, "stone")
			add_sphere(root, Vector3(s * px, 10.4, 0.0), 0.92, mat_cyan)
		# Five braided curved Bifrost rainbow spans arching gracefully at y = 8.0m..13.8m
		for bi in range(band_colors.size()):
			var bmat := make_mat(band_colors[bi], 0.16, 0.15, band_colors[bi], 1.35, 0.86)
			var arch_rise := 2.8 + float(bi) * 0.68
			var z_braid := (float(bi) - 2.0) * 0.42
			add_curved_arch(root, Vector3(0.0, 8.0, z_braid), px * 2.0, arch_rise, 0.42, 0.78, bmat, Vector3.ZERO, "rune")
		add_torus(root, Vector3(0.0, 14.1, 0.0), 1.85, 0.18, mat_gold, Vector3(90.0, 0.0, 0.0), "metal")
		add_prism(root, Vector3(0.0, 14.1, 0.0), Vector3(1.8, 2.2, 1.4), mat_gold)

	elif milestone_idx == 4:
		# LONGSHIP OVERLOOK: Twin Gilded Viking Longships with Beveled Hulls & Sweeping Dragon-Prow Horns
		var ship_x := path_half_width + 3.4  # 9.8m out on both sides
		for s: float in [-1.0, 1.0]:
			var sx := s * ship_x
			var gy := _local_ground_y(pos, sx, 0.0)
			var cradle_bot := gy - 1.4
			var cradle_top := 2.0
			var cradle_h := maxf(2.0, cradle_top - cradle_bot)
			# Solid grounded beveled obsidian cradle & layered beveled Viking longship hull
			add_beveled_box(root, Vector3(sx, (cradle_bot + cradle_top) * 0.5, 0.0), Vector3(2.9, cradle_h, 8.8), mat_obsidian, Vector3.ZERO, 0.24, "stone")
			add_beveled_box(root, Vector3(sx, 2.55, 0.0), Vector3(3.2, 1.45, 9.4), mat_wood, Vector3.ZERO, 0.34, "wood")
			add_beveled_box(root, Vector3(sx, 3.25, 0.0), Vector3(3.45, 0.32, 9.6), mat_gold, Vector3.ZERO, 0.08, "metal")
			# Sweeping curved dragon-prow horn rising at front (+Z) & curled stern horn at back (-Z)
			add_horn(root, Vector3(sx, 2.8, 4.4), 0.72, 4.8, mat_gold, 0.42, Vector3(-22.0, 180.0, 0.0), "metal")
			add_horn(root, Vector3(sx - 0.36, 6.2, 6.0), 0.16, 1.45, mat_cyan, 0.48, Vector3(-18.0, 165.0, 28.0), "rune")
			add_horn(root, Vector3(sx + 0.36, 6.2, 6.0), 0.16, 1.45, mat_cyan, 0.48, Vector3(-18.0, 195.0, -28.0), "rune")
			add_sphere(root, Vector3(sx, 6.9, 6.4), 0.38, mat_cyan)
			add_horn(root, Vector3(sx, 2.8, -4.4), 0.56, 3.8, mat_gold, 0.45, Vector3(-18.0, 0.0, 0.0), "metal")
			# Golden shields with torus rims mounted along the longship gunwale
			for sh_z: float in [-2.6, 0.0, 2.6]:
				add_cylinder(root, Vector3(s * (ship_x - 1.65), 3.1, sh_z), 0.70, 0.70, 0.16, mat_gold, Vector3(0.0, 0.0, 90.0))
				add_torus(root, Vector3(s * (ship_x - 1.68), 3.1, sh_z), 0.72, 0.08, mat_obsidian, Vector3(0.0, 0.0, 90.0), "metal")
			# Fluted gilded mast rising to support high overhead celestial arch
			add_fluted_column(root, Vector3(sx, 6.4, 0.0), 0.30, 9.6, mat_gold, 10, Vector3.ZERO, "metal")
		# High overhead curved golden Bifrost banner arch (springing at y = 8.4m)
		add_curved_arch(root, Vector3(0.0, 8.4, 0.0), ship_x * 2.0, 3.2, 0.75, 1.0, mat_gold, Vector3.ZERO, "metal")
		add_curved_arch(root, Vector3(0.0, 8.5, 0.0), ship_x * 1.88, 2.85, 0.32, 0.35, mat_magenta, Vector3.ZERO, "rune")

	else:
		# ASGARDIAN GATES (Milestone 5): Fluted Gilded Pillars + Upturned Viking Hall Eaves + Rune Ring
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_bot := gy - 0.8
			var col_top := 9.4
			var col_h := maxf(5.5, col_top - col_bot)
			var col_mid := (col_bot + col_top) * 0.5
			add_fluted_column(root, Vector3(s * px, col_mid, 0.0), 1.32, col_h, mat_gold, 14, Vector3.ZERO, "metal")
			add_beveled_box(root, Vector3(s * px, col_mid, -0.5), Vector3(2.2, col_h * 0.92, 1.6), mat_obsidian, Vector3.ZERO, 0.22, "stone")
			add_torus(root, Vector3(s * px, 9.3, 0.0), 1.48, 0.22, mat_gold, Vector3.ZERO, "metal")
			# Grounded fluted outer brazier pillar + torus brazier bowl
			var br_x := s * (px + 2.4)
			var br_gy := _local_ground_y(pos, br_x, 1.2)
			var br_bot := br_gy - 0.8
			var br_top := 7.2
			add_fluted_column(root, Vector3(br_x, (br_bot + br_top) * 0.5, 1.2), 0.62, maxf(4.0, br_top - br_bot), mat_gold, 12, Vector3.ZERO, "metal")
			add_torus(root, Vector3(br_x, 7.35, 1.2), 0.92, 0.16, mat_gold, Vector3.ZERO, "metal")
			# Blazing cosmic brazier atop outer pillar
			add_sphere(root, Vector3(br_x, 7.85, 1.2), 0.88, mat_cyan)
		# Soaring curved arch & upturned Viking Valhalla hall eaves high above the road (y >= 8.6m)
		add_curved_arch(root, Vector3(0.0, 8.6, 0.0), px * 2.0, 2.6, 0.95, 2.4, mat_obsidian, Vector3.ZERO, "stone")
		add_curved_eave(root, Vector3(0.0, 9.2, 0.0), px * 2.0 + 6.2, 4.8, 4.8, mat_gold, 1.15, Vector3.ZERO, "roof")
		add_torus(root, Vector3(0.0, 12.0, 1.65), 1.85, 0.20, mat_cyan, Vector3(90.0, 0.0, 0.0), "rune")
		# Crossed golden dragon-horns crowning the Valhalla gable apex
		add_horn(root, Vector3(-0.6, 13.6, 0.0), 0.28, 3.8, mat_gold, 0.42, Vector3(0.0, 0.0, -34.0), "metal")
		add_horn(root, Vector3(0.6, 13.6, 0.0), 0.28, 3.8, mat_gold, 0.42, Vector3(0.0, 0.0, 34.0), "metal")


func _populate_level_scenery(parent: Node3D) -> void:
	# Create shared StandardMaterial3D instances ONCE for crisp 240 FPS performance!
	var mat_obsidian := make_mat(Color(0.08, 0.07, 0.15), 0.34, 0.42)
	var mat_gold := make_mat(Color(0.96, 0.76, 0.20), 0.24, 0.82, Color(0.94, 0.72, 0.16), 0.24)
	var mat_cyan := make_mat(Color(0.28, 0.94, 1.0), 0.14, 0.18, Color(0.24, 0.92, 1.0), 1.40)
	var mat_magenta := make_mat(Color(0.90, 0.26, 0.96), 0.16, 0.15, Color(0.86, 0.22, 0.95), 1.25)
	var mat_violet := make_mat(Color(0.56, 0.32, 1.0), 0.18, 0.22, Color(0.50, 0.28, 0.98), 1.05)
	var mat_aurora_cyan := make_mat(Color(0.24, 0.96, 0.92), 0.12, 0.05, Color(0.20, 0.95, 0.90), 1.35, 0.42)
	var mat_aurora_mag := make_mat(Color(0.94, 0.30, 0.88), 0.12, 0.05, Color(0.92, 0.26, 0.86), 1.30, 0.38)
	var mat_aurora_gold := make_mat(Color(1.0, 0.84, 0.32), 0.12, 0.05, Color(1.0, 0.82, 0.28), 1.25, 0.40)
	var mat_planet_indigo := make_mat(Color(0.20, 0.16, 0.52), 0.52, 0.18, Color(0.16, 0.12, 0.44), 0.35)
	var mat_planet_rose := make_mat(Color(0.68, 0.24, 0.56), 0.48, 0.15, Color(0.58, 0.18, 0.46), 0.40)
	var mat_ring_gold := make_mat(Color(0.98, 0.82, 0.34), 0.22, 0.45, Color(0.96, 0.78, 0.28), 0.70, 0.65)
	var mat_star_gold := make_mat(Color(1.0, 0.94, 0.68), 0.10, 0.10, Color(1.0, 0.92, 0.58), 1.85)

	var scenery := Node3D.new()
	scenery.name = "CosmicValhallaScenery"
	parent.add_child(scenery)

	# Dense grounded asteroid stone chunks & glowing Bifrost crystals via MultiMesh!
	scatter_grounded_details(parent, {
		"seed": 1010,
		"rock_count": 160,
		"tuft_count": 190,
		"rock_color": Color(0.22, 0.18, 0.34),
		"tuft_color": Color(0.55, 0.88, 1.0),
		"tuft_emission": Color(0.45, 0.78, 1.0),
		"tuft_emission_energy": 1.6,
	})

	var z := -12.0
	var cluster_idx := 0
	var z_end := -total_length + 10.0

	while z >= z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var side_sign := 1.0 if (cluster_idx % 2 == 0) else -1.0

		# 1. Golden Viking round shields with torus rims mounted along both Bifrost outer edges (strictly grounded!)
		var shield_x := path_half_width + 2.35  # 8.75m from centerline
		for s: float in [-1.0, 1.0]:
			var sh_wx := cx + s * shield_x
			var sh_gy := sample_surface_y(sh_wx, z)
			var post_pos := Vector3(sh_wx, sh_gy + 1.0, z)
			add_fluted_column(scenery, post_pos, 0.18, 2.8, mat_obsidian, 8, Vector3.ZERO, "stone")
			add_cylinder(scenery, Vector3(sh_wx, sh_gy + 1.85, z), 0.80, 0.80, 0.14, mat_gold, Vector3(0.0, 0.0, 90.0))
			add_torus(scenery, Vector3(sh_wx, sh_gy + 1.85, z), 0.82, 0.08, mat_obsidian, Vector3(0.0, 0.0, 90.0), "metal")
			var s_idx := 1 if s > 0.0 else 0
			var boss_mat := mat_cyan if ((cluster_idx + s_idx) % 2 == 0) else mat_magenta
			add_sphere(scenery, Vector3(sh_wx - s * 0.12, sh_gy + 1.85, z), 0.24, boss_mat)

		# 2. Grounded sculpted cosmic runestones & craggy asteroid bases planted solidly into both flanks!
		for s: float in [-1.0, 1.0]:
			var mono_dist := path_half_width + 6.4 + float((cluster_idx * 7 + (2 if s > 0.0 else 0)) % 5) * 1.4
			var mono_h := 5.8 + float((cluster_idx + (1 if s > 0.0 else 0)) % 3) * 2.1
			var mono_wx := cx + s * mono_dist
			var mono_wz := z - s * 2.5
			var mono_gy := sample_surface_y(mono_wx, mono_wz)
			var mono_pos := Vector3(mono_wx, mono_gy + mono_h * 0.42, mono_wz)
			var tilt := Vector3(sin(float(cluster_idx) * 0.9) * 4.0, s * 16.0, -s * 5.0)
			add_sculpted_rock(scenery, Vector3(mono_wx, mono_gy + 0.5, mono_wz), 1.65, mat_obsidian, cluster_idx + (1 if s > 0.0 else 5), Vector3(1.15, 0.72, 1.08), Vector3(0.0, float(cluster_idx * 31 % 360), 0.0), "rock")
			add_beveled_box(scenery, mono_pos, Vector3(1.5, mono_h, 1.2), mat_obsidian, tilt, 0.24, "stone")
			var rune_mat := mat_cyan if (cluster_idx % 2 == 0) else mat_gold
			add_beveled_box(scenery, mono_pos + Vector3(-s * 0.78, 0.0, 0.0), Vector3(0.14, mono_h * 0.72, 0.34), rune_mat, tilt, 0.03, "rune")
			add_torus(scenery, mono_pos + Vector3(0.0, mono_h * 0.36, 0.0), 1.15, 0.11, rune_mat, Vector3(12.0, 0.0, -s * 14.0), "rune")
			add_prism(scenery, mono_pos + Vector3(0.0, mono_h * 0.56, 0.0), Vector3(1.1, 1.3, 1.0), rune_mat, tilt)

		# 3. Giant shimmering star-crystal clusters sprouting from sculpted cosmic asteroid outcrops
		var crys_dist := path_half_width + 4.2 + float(cluster_idx % 3) * 1.1
		var c1_x := cx + side_sign * crys_dist
		var c1_z := z + 3.2
		var c1_y := sample_surface_y(c1_x, c1_z)
		var crys_mat := mat_violet if (cluster_idx % 3 == 0) else (mat_cyan if (cluster_idx % 3 == 1) else mat_magenta)
		add_sculpted_rock(scenery, Vector3(c1_x, c1_y + 0.2, c1_z), 1.8, mat_obsidian, cluster_idx + 3, Vector3(1.25, 0.55, 1.15), Vector3.ZERO, "rock")
		add_prism(scenery, Vector3(c1_x, c1_y + 2.1, c1_z), Vector3(1.7, 5.2, 1.7), crys_mat, Vector3(6.0, 18.0, -side_sign * 14.0))
		var c2_x := c1_x + side_sign * 1.3
		var c2_z := c1_z - 1.1
		var c2_y := sample_surface_y(c2_x, c2_z)
		add_prism(scenery, Vector3(c2_x, c2_y + 1.3, c2_z), Vector3(1.1, 3.4, 1.1), mat_gold, Vector3(-8.0, -24.0, -side_sign * 26.0))
		var c3_x := c1_x - side_sign * 0.6
		var c3_z := c1_z + 1.2
		var c3_y := sample_surface_y(c3_x, c3_z)
		add_prism(scenery, Vector3(c3_x, c3_y + 1.0, c3_z), Vector3(0.95, 2.8, 0.95), mat_cyan, Vector3(14.0, 32.0, side_sign * 12.0))

		# 4. Braided curved aurora ribbons arching HIGH overhead (clearance >= 10.5m!)
		if cluster_idx % 3 == 1:
			var aurora_y := cy + 10.8 + sin(float(cluster_idx) * 0.7) * 2.0
			var aurora_yaw := sin(float(cluster_idx) * 1.1) * 18.0
			add_curved_arch(scenery, Vector3(cx, aurora_y, z), 34.0, 5.2, 0.42, 2.4, mat_aurora_cyan, Vector3(0.0, aurora_yaw, 0.0), "rune")
			add_curved_arch(scenery, Vector3(cx + side_sign * 2.4, aurora_y + 1.2, z - 2.2), 30.0, 5.8, 0.36, 2.0, mat_aurora_mag, Vector3(0.0, aurora_yaw + 8.0, 0.0), "rune")
			add_curved_arch(scenery, Vector3(cx - side_sign * 2.0, aurora_y + 2.2, z + 1.8), 26.0, 6.4, 0.30, 1.6, mat_aurora_gold, Vector3(0.0, aurora_yaw - 8.0, 0.0), "rune")

		# 5. Distant cosmic planetoids, golden torus rings & craggy floating asteroids in the deep starry sky
		if cluster_idx % 4 == 2:
			var p_side := 1.0 if (((cluster_idx >> 2) % 2) == 0) else -1.0
			var p_dist := 36.0 + float((cluster_idx * 5) % 24)
			var p_y := cy + 14.0 + float((cluster_idx * 3) % 18)
			var p_pos := Vector3(cx + p_side * p_dist, p_y, z - 8.0)
			var p_rad := 5.0 + float(cluster_idx % 4) * 1.8
			var p_mat := mat_planet_indigo if (cluster_idx % 8 == 2) else mat_planet_rose
			add_sphere(scenery, p_pos, p_rad, p_mat)
			# True planetary golden torus nebula ring
			add_torus(scenery, p_pos, p_rad * 1.75, p_rad * 0.16, mat_ring_gold, Vector3(22.0, 12.0, p_side * 18.0), "rune")
			# Orbiting craggy cosmic asteroid moonlet
			add_sculpted_rock(scenery, p_pos + Vector3(-p_side * (p_rad + 4.5), 3.6, 2.0), 1.55, mat_obsidian, cluster_idx + 7, Vector3(1.22, 0.85, 1.05), Vector3(18.0, 42.0, -12.0), "rock")

		# 6. Sparkling sky starlight motes high above the Bifrost
		var mote_x := cx + side_sign * (path_half_width + 11.0 + float(cluster_idx % 5) * 2.5)
		add_sphere(scenery, Vector3(mote_x, cy + 8.5 + float(cluster_idx % 4) * 1.8, z), 0.42, mat_star_gold)

		z -= 19.0
		cluster_idx += 1

	# Grand Hall of Valhalla Monumental Backdrop behind the Summit Pad (grounded on beveled Asgardian plinth)
	var sum_sp := sample_spine(Z_START - total_length)
	var sx := float(sum_sp["x"])
	var sy := float(sum_sp["y"])
	var sz := Z_START - total_length - 20.0
	var hall := Node3D.new()
	hall.name = "ValhallaGreatHallVista"
	hall.position = Vector3(sx, sy, sz)
	scenery.add_child(hall)

	# Deep beveled Asgardian foundation plinth so the Great Hall & obelisks never float from any angle
	add_beveled_box(hall, Vector3(0.0, -9.0, -2.5), Vector3(32.0, 18.0, 11.0), mat_obsidian, Vector3.ZERO, 0.45, "stone")
	add_beveled_box(hall, Vector3(0.0, -0.4, -2.5), Vector3(33.2, 0.9, 11.8), mat_gold, Vector3.ZERO, 0.18, "metal")

	# Towering golden Mead-Hall sanctuary with fluted Asgardian colonnade & upturned Viking hall eaves
	add_beveled_box(hall, Vector3(0.0, 6.0, -4.0), Vector3(22.0, 12.0, 6.0), mat_obsidian, Vector3.ZERO, 0.35, "stone")
	for col_x: float in [-9.6, -5.8, 5.8, 9.6]:
		add_fluted_column(hall, Vector3(col_x, 6.0, -0.8), 0.88, 12.0, mat_gold, 14, Vector3.ZERO, "metal")
	# Layered sweeping upturned Viking hall eaves
	add_curved_eave(hall, Vector3(0.0, 11.6, -4.0), 28.0, 10.5, 6.2, mat_gold, 1.55, Vector3.ZERO, "roof")
	add_curved_eave(hall, Vector3(0.0, 16.4, -4.0), 19.0, 7.6, 4.8, mat_gold, 1.25, Vector3.ZERO, "roof")
	# Grand curved portal archway & glowing cyan rune doorway
	add_beveled_box(hall, Vector3(0.0, 5.2, -0.85), Vector3(5.6, 10.2, 0.45), mat_cyan, Vector3.ZERO, 0.10, "rune")
	add_curved_arch(hall, Vector3(0.0, 7.2, -0.65), 6.4, 3.6, 0.85, 0.95, mat_gold, Vector3.ZERO, "metal")
	add_torus(hall, Vector3(0.0, 15.2, -0.4), 2.4, 0.24, mat_cyan, Vector3(90.0, 0.0, 0.0), "rune")
	for s: float in [-1.0, 1.0]:
		add_fluted_column(hall, Vector3(s * 13.5, 11.0, 0.0), 1.35, 22.0, mat_gold, 16, Vector3.ZERO, "metal")
		add_torus(hall, Vector3(s * 13.5, 22.4, 0.0), 1.85, 0.22, mat_cyan, Vector3.ZERO, "rune")
		add_prism(hall, Vector3(s * 13.5, 24.4, 0.0), Vector3(2.8, 4.4, 2.8), mat_cyan)
	# Radiant Bifrost sky-beam soaring into the cosmic zenith with orbiting glowing rune rings
	add_cylinder(hall, Vector3(0.0, 42.0, -4.0), 1.2, 2.2, 52.0, mat_aurora_cyan)
	add_cylinder(hall, Vector3(0.0, 42.0, -4.0), 0.55, 0.95, 52.0, mat_star_gold)
	add_torus(hall, Vector3(0.0, 26.5, -4.0), 4.2, 0.28, mat_gold, Vector3(12.0, 0.0, 16.0), "metal")
	add_torus(hall, Vector3(0.0, 32.0, -4.0), 3.1, 0.22, mat_cyan, Vector3(-16.0, 0.0, -12.0), "rune")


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
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 10010

	# 1. 18 Astral Star-Skulls (swoop, latch & spray red liquid, progressively denser!)
	var skull_ts := progressive_ts(18, 0.05, 0.94, 1.65, 10011)
	for i in range(skull_ts.size()):
		var z := Z_START - skull_ts[i] * total_length
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.35, x_max)
		spawn_themed_biter(z, x_off, _create_star_skull_visual(), {
			"name": "Astral Star-Skull",
			"patrol_radius": 4.2,
			"move_speed": 4.2 + float(i % 3) * 0.16,
			"detect_radius": 8.4,
			"latch_duration": 1.9,
			"tug_force": 40.0,
			"hit_radius": 1.0,
		})

	# 2. 9 Frost-Giant Draugr Knights patrolling the Bifrost with glowing rune axes!
	var draugr_ts := progressive_ts(9, 0.16, 0.94, 1.85, 10022)
	for j in range(draugr_ts.size()):
		var z := Z_START - draugr_ts[j] * total_length
		var side := 1.0 if (j % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_draugr_knight_visual(), {
			"name": "Frost-Giant Draugr Knight",
			"patrol_radius": 4.5,
			"move_speed": 3.0 + float(j % 3) * 0.16,
			"knockback_impulse": 22.0,
			"hit_radius": 1.55,
			"cooldown": 2.3,
		})

	var placed_obstacle_zs: Array[float] = []
	var upper_obstacle_anchors: Array[Dictionary] = []

	# 3. 12 Sweeping Bifrost Rune-Blades (SWEEPER_BAR, kind = 0) rotating across the star bridge!
	var blade_ts := progressive_ts(12, 0.07, 0.93, 1.7, 10033)
	for k in range(blade_ts.size()):
		var z := _resolve_spaced_z(Z_START - blade_ts[k] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := -1.0 if (k % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(0.2, x_max * 0.45)
		spawn_themed_obstacle(z, x_off, _create_bifrost_blade_visual(), {
			"kind": 0,
			"speed": 1.8 + float(k % 3) * 0.18,
			"zone_radius": 2.9,
			"knock_impulse": 17.0,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 4. 12 Cosmic Gravity-Pulse Pads (GEYSER_BOUNCE, kind = 2) launching climbers with rainbow-gold rings!
	var pad_ts := progressive_ts(12, 0.07, 0.93, 1.7, 10044)
	for p in range(pad_ts.size()):
		var z := _resolve_spaced_z(Z_START - pad_ts[p] * total_length, placed_obstacle_zs, 6.5)
		placed_obstacle_zs.append(z)
		var side := -1.0 if (p % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.20, x_max * 0.85)
		spawn_themed_obstacle(z, x_off, _create_gravity_pulse_pad_visual(), {
			"kind": 2,
			"burst_interval": 2.85,
			"zone_radius": 2.4,
			"knock_impulse": 18.5,
		})
		if difficulty_at_z(z) > 0.6:
			upper_obstacle_anchors.append({"z": z, "x": x_off})

	# 5. Pair 4 extra Astral Star-Skulls guarding upper obstacles (t > 0.6)
	var guard_count := 0
	for idx in range(upper_obstacle_anchors.size()):
		if idx % 3 != 0 or guard_count >= 4:
			continue
		var anchor: Dictionary = upper_obstacle_anchors[idx]
		var gz := float(anchor["z"]) + (2.6 if (guard_count % 2 == 0) else -2.6)
		var gx := -signf(float(anchor["x"]) if absf(float(anchor["x"])) > 0.1 else 1.0) * rng.randf_range(x_max * 0.55, x_max)
		spawn_themed_biter(gz, gx, _create_star_skull_visual(), {
			"name": "Astral Star-Skull",
			"patrol_radius": 4.2,
			"move_speed": 4.35,
			"detect_radius": 8.6,
			"latch_duration": 1.95,
			"tug_force": 41.0,
			"hit_radius": 1.0,
		})
		guard_count += 1

	# 6. Cycle 5 Grand Finale Gauntlet (Rune-Etched Bifrost Walls, Starlight Squeezes, Tailwind Strips & Mustard Heaven Approach!)
	_build_valhalla_finale_gauntlet()


func _nudge_valhalla_z_clear_of_chasms(raw_z: float, approach_span: float) -> float:
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 0.045 * total_length
	var z := clampf(raw_z, z_min, z_max)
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
					z = cand_up
				else:
					z = clampf(ch_hi + 2.0, z_min, z_max)
				break
		if not blocked:
			break
	return z


func _build_valhalla_finale_gauntlet() -> void:
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 0.045 * total_length

	var mat_obsidian := make_mat(Color(0.09, 0.07, 0.18), 0.34, 0.44)
	var mat_gold := make_mat(Color(0.98, 0.80, 0.22), 0.22, 0.84, Color(0.96, 0.76, 0.18), 0.45)
	var mat_violet_rune := make_mat(Color(0.84, 0.38, 1.0), 0.16, 0.20, Color(0.80, 0.32, 1.0), 2.1)
	var mat_mustard_gold := make_mat(Color(1.0, 0.84, 0.18), 0.20, 0.65, Color(1.0, 0.80, 0.12), 2.4)

	# 6a. 3 Rune-Etched Bifrost Barrier Walls (golden-violet runes) paired with ED Pill pickups!
	var wall_ts: Array[float] = [0.23, 0.58, 0.79]
	var bifrost_wall_col := Color(0.18, 0.12, 0.34)
	var rune_crack_colors: Array[Color] = [
		Color(1.0, 0.78, 0.24),  # Golden Asgardian rune fissure
		Color(0.86, 0.40, 1.0),  # Cosmic violet Bifrost rune fissure
		Color(1.0, 0.82, 0.20),  # Mustard-gold finale rune fissure
	]
	for wi in range(wall_ts.size()):
		var wz := _nudge_valhalla_z_clear_of_chasms(Z_START - wall_ts[wi] * total_length, 11.5)
		var wsp := sample_spine(wz)
		var wcx := float(wsp["x"])
		var whw := float(wsp["half_width"])
		var wy := sample_surface_y(wcx, wz)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wcx, wy, wz),
			maxf(3.8, whw * 1.92),
			4.0,
			bifrost_wall_col,
			rune_crack_colors[wi % rune_crack_colors.size()],
			_player_node
		)
		if is_instance_valid(wall):
			wall.name = "RuneEtchedBifrostWall_%d" % (wi + 1)
			_terrain_toys.append(wall)
		# ED Pill pickup positioned downhill (+Z) on the approach to smash through the barrier
		var pill_z := _nudge_valhalla_z_clear_of_chasms(wz + 11.5, 0.0)
		var pill_x := 1.25 if (wi % 2 == 0) else -1.25
		spawn_ed_pill(pill_z, pill_x, 1.78, 16.0)

	# 6b. 2 Starlight Bifrost Squeezes preceded by Wank It Size-Down pickups!
	var squeeze_ts: Array[float] = [0.40, 0.73]
	for si in range(squeeze_ts.size()):
		var sz := _nudge_valhalla_z_clear_of_chasms(Z_START - squeeze_ts[si] * total_length, 10.5)
		var ssp := sample_spine(sz)
		var scx := float(ssp["x"])
		var shw := float(ssp["half_width"])
		var gap_half := 1.55  # 3.1m starlight squeeze corridor — smooth & crisp after Wank It shrink!
		var block_w := maxf(1.4, (shw + 1.3) - gap_half)
		var block_off := gap_half + block_w * 0.5
		for side: float in [-1.0, 1.0]:
			var bx := scx + side * block_off
			var bgy := sample_surface_y(bx, sz)
			var wall_h := 3.8
			add_box(
				_hazards_root,
				Vector3(bx, bgy + wall_h * 0.5 - 0.5, sz),
				Vector3(block_w, wall_h, 3.8),
				mat_obsidian,
				Vector3.ZERO,
				true
			)
			# Gilded Asgardian rune framing & starlight crystal spires on the squeeze jaws
			var inner_x := scx + side * (gap_half + 0.14)
			var inner_gy := sample_surface_y(inner_x, sz)
			add_fluted_column(_hazards_root, Vector3(inner_x, inner_gy + 2.2, sz + 1.4), 0.34, 4.4, mat_gold, 10, Vector3.ZERO, "metal")
			add_fluted_column(_hazards_root, Vector3(inner_x, inner_gy + 2.2, sz - 1.4), 0.34, 4.4, mat_gold, 10, Vector3.ZERO, "metal")
			add_beveled_box(_hazards_root, Vector3(scx + side * (gap_half + 0.05), inner_gy + 1.75, sz), Vector3(0.16, 2.7, 3.5), mat_violet_rune, Vector3.ZERO, 0.04, "rune")
			add_prism(_hazards_root, Vector3(inner_x, inner_gy + 4.9, sz), Vector3(0.72, 1.45, 0.72), mat_violet_rune)
		# Wank It pickup right before each Starlight Bifrost Squeeze
		var wank_z := _nudge_valhalla_z_clear_of_chasms(sz + 10.5, 0.0)
		spawn_wank_it(wank_z, 0.0, 0.48, 15.0)

	# 6c. 4 Cosmic Vortex Launchers (GEYSER_BOUNCE — punishing sky-high Bifrost launchers!)
	var tailwind_ts: Array[float] = [0.27, 0.46, 0.64, 0.89]
	for ti in range(tailwind_ts.size()):
		var tz := _nudge_valhalla_z_clear_of_chasms(Z_START - tailwind_ts[ti] * total_length, 0.0)
		var x_off := 0.0 if (ti == 3) else (-0.8 if (ti % 2 == 0) else 0.8)
		spawn_themed_obstacle(tz, x_off, _create_cosmic_tailwind_strip_visual(), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.4,
			"zone_radius": 3.1,
			"knock_impulse": 34.0,
		})

	# 6d. Epic Final-Approach Signage Heralding MUSTARD HEAVEN at the Summit!
	var finale_signs: Array[Dictionary] = [
		{
			"t": 0.885,
			"side": 1.0,
			"text": "BEYOND THIS BRIDGE:\nMUSTARD HEAVEN!",
		},
		{
			"t": 0.935,
			"side": -1.0,
			"text": "GOLDEN CONDIMENT GATES\nAHEAD — ONE LAST PUSH!",
		},
		{
			"t": 0.975,
			"side": 1.0,
			"text": "YOU CAN SMELL IT!\nMUSTARD HEAVEN SUMMIT!",
		},
	]
	for fs in finale_signs:
		var fz := Z_START - float(fs["t"]) * total_length
		var fsp := sample_spine(fz)
		var fcx := float(fsp["x"])
		var fhw := float(fsp["half_width"])
		var fside := float(fs["side"])
		var sign_x := fcx + fside * (fhw - 1.15)
		var sign_y := sample_surface_y(sign_x, fz)
		spawn_sign(_course_root, Vector3(sign_x, sign_y, fz), str(fs["text"]), -fside * 22.0)
		# Radiant golden-mustard Bifrost beacon torch flanking each final-approach sign
		var bx := fcx + fside * (fhw + 0.95)
		var bgy := sample_surface_y(bx, fz)
		add_fluted_column(_props_root, Vector3(bx, bgy + 2.4, fz), 0.30, 4.8, mat_gold, 10, Vector3.ZERO, "metal")
		add_torus(_props_root, Vector3(bx, bgy + 4.9, fz), 0.56, 0.11, mat_mustard_gold, Vector3.ZERO, "rune")
		add_sphere(_props_root, Vector3(bx, bgy + 5.3, fz), 0.46, mat_mustard_gold)


func _create_cosmic_tailwind_strip_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "CosmicTailwindSprintStrip"
	var gold_mat := make_mat(Color(1.0, 0.84, 0.24), 0.18, 0.72, Color(1.0, 0.80, 0.18), 1.65)
	var cyan_mat := make_mat(Color(0.28, 0.96, 1.0), 0.12, 0.15, Color(0.24, 0.94, 1.0), 2.1, 0.78)
	var violet_mat := make_mat(Color(0.84, 0.36, 1.0), 0.14, 0.18, Color(0.78, 0.28, 1.0), 1.85, 0.72)

	add_torus(root, Vector3(0.0, 0.18, 0.0), 2.15, 0.12, gold_mat, Vector3.ZERO, "rune")
	add_torus(root, Vector3(0.0, 0.58, 0.0), 1.55, 0.09, cyan_mat, Vector3.ZERO, "rune")
	add_torus(root, Vector3(0.0, 1.02, 0.0), 1.05, 0.08, violet_mat, Vector3.ZERO, "rune")
	# Forward-pointing starlight speed chevrons indicating uphill -Z boost
	for cz: float in [-0.9, 0.0, 0.9]:
		add_beveled_box(root, Vector3(-0.48, 0.26, cz), Vector3(1.15, 0.12, 0.22), cyan_mat, Vector3(0.0, 34.0, 0.0), 0.03, "rune")
		add_beveled_box(root, Vector3(0.48, 0.26, cz), Vector3(1.15, 0.12, 0.22), cyan_mat, Vector3(0.0, -34.0, 0.0), 0.03, "rune")
	return root


func _create_star_skull_visual() -> Node3D:
	# Glowing violet-cyan horned cosmic Star-Skull / Astral Void-Wisp
	var root := Node3D.new()
	root.name = "AstralStarSkull"
	var cranium_mat := make_mat(Color(0.26, 0.16, 0.48), 0.24, 0.32, Color(0.42, 0.20, 0.82), 0.65)
	var jaw_mat := make_mat(Color(0.18, 0.12, 0.34), 0.30, 0.28)
	var cyan_eye_mat := make_mat(Color(0.32, 0.96, 1.0), 0.10, 0.10, Color(0.28, 0.94, 1.0), 2.6)
	var horn_mat := make_mat(Color(0.88, 0.36, 1.0), 0.18, 0.25, Color(0.76, 0.24, 0.98), 1.4)
	var wisp_mat := make_mat(Color(0.45, 0.86, 1.0), 0.12, 0.05, Color(0.36, 0.82, 1.0), 1.35, 0.55)

	# Grounded astral wisp tail rising into skull
	add_cylinder(root, Vector3(0.0, 0.34, -0.06), 0.28, 0.08, 0.68, wisp_mat)
	# Cranium & beveled jaw facing +Z
	add_sphere(root, Vector3(0.0, 0.82, 0.0), 0.36, cranium_mat, Vector3(1.0, 1.08, 1.05))
	add_beveled_box(root, Vector3(0.0, 0.54, 0.14), Vector3(0.34, 0.16, 0.28), jaw_mat, Vector3.ZERO, 0.04, "organic")
	# Glowing cyan eyes + fangs
	add_sphere(root, Vector3(-0.14, 0.86, 0.31), 0.095, cyan_eye_mat)
	add_sphere(root, Vector3(0.14, 0.86, 0.31), 0.095, cyan_eye_mat)
	add_prism(root, Vector3(-0.09, 0.50, 0.28), Vector3(0.06, 0.12, 0.06), cyan_eye_mat, Vector3(180.0, 0.0, 0.0))
	add_prism(root, Vector3(0.09, 0.50, 0.28), Vector3(0.06, 0.12, 0.06), cyan_eye_mat, Vector3(180.0, 0.0, 0.0))
	# Twin curved cosmic violet horns
	add_horn(root, Vector3(-0.24, 1.02, -0.04), 0.095, 0.50, horn_mat, 0.44, Vector3(-14.0, 0.0, 38.0), "organic")
	add_horn(root, Vector3(0.24, 1.02, -0.04), 0.095, 0.50, horn_mat, 0.44, Vector3(-14.0, 0.0, -38.0), "organic")
	return root


func _create_draugr_knight_visual() -> Node3D:
	# Armored Frost-Giant Draugr Viking Knight with horned helm, golden shield & glowing rune axe
	var root := Node3D.new()
	root.name = "FrostGiantDraugrKnight"
	var armor_mat := make_mat(Color(0.14, 0.16, 0.26), 0.30, 0.72)
	var frost_skin := make_mat(Color(0.42, 0.62, 0.78), 0.48, 0.15)
	var gold_mat := make_mat(Color(0.95, 0.76, 0.22), 0.24, 0.82, Color(0.92, 0.70, 0.16), 0.25)
	var rune_cyan := make_mat(Color(0.30, 0.96, 1.0), 0.12, 0.15, Color(0.24, 0.94, 1.0), 2.4)
	var horn_mat := make_mat(Color(0.92, 0.88, 0.78), 0.40, 0.08)

	# Armored greaves resting cleanly on y = 0
	add_cylinder(root, Vector3(-0.28, 0.45, 0.0), 0.18, 0.22, 0.90, armor_mat)
	add_cylinder(root, Vector3(0.28, 0.45, 0.0), 0.18, 0.22, 0.90, armor_mat)

	# Broad beveled Viking breastplate & shoulder pauldrons
	add_beveled_box(root, Vector3(0.0, 1.32, 0.0), Vector3(0.96, 0.92, 0.56), armor_mat, Vector3.ZERO, 0.10, "metal")
	add_beveled_box(root, Vector3(0.0, 1.34, 0.30), Vector3(0.30, 0.52, 0.06), rune_cyan, Vector3.ZERO, 0.02, "rune")
	add_sphere(root, Vector3(-0.62, 1.62, 0.0), 0.28, gold_mat)
	add_sphere(root, Vector3(0.62, 1.62, 0.0), 0.28, gold_mat)

	# Frost-giant head + horned iron Viking helmet + blazing cyan eyes
	add_sphere(root, Vector3(0.0, 2.02, 0.02), 0.30, frost_skin)
	add_sphere(root, Vector3(0.0, 2.18, 0.02), 0.32, armor_mat, Vector3(1.06, 0.78, 1.08))
	add_horn(root, Vector3(-0.28, 2.20, 0.02), 0.085, 0.48, horn_mat, 0.44, Vector3(0.0, 0.0, 48.0), "organic")
	add_horn(root, Vector3(0.28, 2.20, 0.02), 0.085, 0.48, horn_mat, 0.44, Vector3(0.0, 0.0, -48.0), "organic")
	add_sphere(root, Vector3(-0.11, 2.04, 0.28), 0.065, rune_cyan)
	add_sphere(root, Vector3(0.11, 2.04, 0.28), 0.065, rune_cyan)

	# Round golden Viking shield with torus rim on left arm
	add_cylinder(root, Vector3(-0.78, 1.24, 0.22), 0.50, 0.50, 0.12, gold_mat, Vector3(0.0, 0.0, 90.0))
	add_torus(root, Vector3(-0.78, 1.24, 0.22), 0.52, 0.06, armor_mat, Vector3(0.0, 0.0, 90.0), "metal")
	add_sphere(root, Vector3(-0.86, 1.24, 0.22), 0.16, rune_cyan)

	# Towering glowing rune battle-axe in right hand
	add_cylinder(root, Vector3(0.76, 1.48, 0.28), 0.05, 0.06, 1.85, gold_mat, Vector3(24.0, 0.0, -8.0))
	add_prism(root, Vector3(0.84, 2.18, 0.62), Vector3(0.68, 0.72, 0.14), rune_cyan, Vector3(24.0, 0.0, -8.0))
	return root


func _create_bifrost_blade_visual() -> Node3D:
	# Sweeping Bifrost Rune-Blade pylon with fluted spindle, torus collar & beveled energy blades
	var root := Node3D.new()
	root.name = "BifrostRuneBlade"
	var obsidian_mat := make_mat(Color(0.09, 0.08, 0.16), 0.34, 0.45)
	var gold_mat := make_mat(Color(0.98, 0.78, 0.22), 0.20, 0.85, Color(0.96, 0.74, 0.18), 0.55)
	var cyan_blade := make_mat(Color(0.32, 0.96, 1.0), 0.12, 0.20, Color(0.28, 0.94, 1.0), 2.1, 0.86)

	# Grounded central fluted rune spindle
	add_fluted_column(root, Vector3(0.0, 0.55, 0.0), 0.52, 1.35, obsidian_mat, 10, Vector3.ZERO, "stone")
	add_torus(root, Vector3(0.0, 1.25, 0.0), 0.52, 0.10, gold_mat, Vector3.ZERO, "metal")
	add_sphere(root, Vector3(0.0, 1.56, 0.0), 0.30, cyan_blade)

	# Twin sweeping beveled gold-cyan Bifrost rune blades extending across the bridge
	add_beveled_box(root, Vector3(0.0, 1.05, 0.0), Vector3(6.2, 0.26, 0.42), gold_mat, Vector3.ZERO, 0.06, "metal")
	add_beveled_box(root, Vector3(0.0, 1.05, 0.0), Vector3(6.6, 0.16, 0.58), cyan_blade, Vector3.ZERO, 0.04, "rune")
	add_prism(root, Vector3(-3.35, 1.05, 0.0), Vector3(0.65, 0.72, 0.26), cyan_blade, Vector3(0.0, 0.0, 90.0))
	add_prism(root, Vector3(3.35, 1.05, 0.0), Vector3(0.65, 0.72, 0.26), cyan_blade, Vector3(0.0, 0.0, -90.0))
	return root


func _create_gravity_pulse_pad_visual() -> Node3D:
	# Cosmic Gravity-Pulse Pad with glowing rainbow-gold torus rune rings & central pulse column
	var root := Node3D.new()
	root.name = "CosmicGravityPulsePad"
	var base_mat := make_mat(Color(0.14, 0.11, 0.24), 0.32, 0.58)
	var gold_ring := make_mat(Color(1.0, 0.82, 0.26), 0.18, 0.72, Color(1.0, 0.78, 0.20), 1.55)
	var cyan_ring := make_mat(Color(0.32, 0.96, 1.0), 0.14, 0.15, Color(0.28, 0.94, 1.0), 1.85, 0.76)
	var magenta_ring := make_mat(Color(0.94, 0.32, 1.0), 0.14, 0.15, Color(0.90, 0.26, 0.98), 1.65, 0.68)

	add_cylinder(root, Vector3(0.0, 0.10, 0.0), 1.45, 1.62, 0.24, base_mat)
	add_torus(root, Vector3(0.0, 0.26, 0.0), 1.30, 0.10, gold_ring, Vector3.ZERO, "rune")
	add_torus(root, Vector3(0.0, 0.62, 0.0), 1.02, 0.085, cyan_ring, Vector3.ZERO, "rune")
	add_torus(root, Vector3(0.0, 1.02, 0.0), 0.74, 0.075, magenta_ring, Vector3.ZERO, "rune")
	add_cylinder(root, Vector3(0.0, 1.05, 0.0), 0.42, 0.22, 1.9, cyan_ring)
	return root


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1a. Swirling celestial starlight & golden Valkyrie motes
	ambiance.add_follow_particles({
		"name": "ValhallaStarlightMotes",
		"shape": "sphere",
		"radius": 0.085,
		"additive": true,
		"emissive_boost": 1.8,
		"amount": 220,
		"lifetime": 4.8,
		"box_extents": Vector3(26.0, 15.0, 32.0),
		"offset": Vector3(0.0, 6.5, -10.0),
		"direction": Vector3(0.0, 0.65, -0.20),
		"spread": 75.0,
		"velocity_min": 0.8,
		"velocity_max": 2.6,
		"gravity": Vector3(0.0, 0.22, 0.0),
		"scale_min": 0.55,
		"scale_max": 1.55,
		"turbulence": 2.2,
		"turbulence_scale": 3.0,
		"color_start": Color(1.0, 0.92, 0.55, 0.0),
		"color_mid": Color(1.0, 0.84, 0.36, 0.95),
		"color_end": Color(0.55, 0.92, 1.0, 0.0),
	})

	# 1b. Rising aurora emerald-to-violet prism streaks
	ambiance.add_follow_particles({
		"name": "AuroraPrismStreaks",
		"shape": "streak",
		"mesh_size": Vector3(0.055, 1.45, 0.055),
		"additive": true,
		"emissive_boost": 1.65,
		"amount": 180,
		"lifetime": 3.4,
		"box_extents": Vector3(28.0, 14.0, 34.0),
		"offset": Vector3(0.0, 5.0, -10.0),
		"direction": Vector3(0.0, 1.0, -0.10),
		"spread": 18.0,
		"velocity_min": 2.4,
		"velocity_max": 5.8,
		"gravity": Vector3(0.0, 0.65, 0.0),
		"scale_min": 0.70,
		"scale_max": 1.60,
		"turbulence": 1.4,
		"turbulence_scale": 3.8,
		"color_start": Color(0.18, 1.0, 0.68, 0.0),
		"color_mid": Color(0.24, 0.95, 0.88, 0.82),
		"color_end": Color(0.76, 0.30, 1.0, 0.0),
	})

	# 2. 20 pulsing Bifrost rainbow/aurora OmniLight3Ds cycling gold, emerald, cyan, and violet
	var palette: Array[Color] = [
		Color(1.0, 0.82, 0.26),  # Celestial gold
		Color(0.22, 1.0, 0.66),  # Aurora emerald
		Color(0.26, 0.94, 1.0),  # Cosmic cyan
		Color(0.78, 0.32, 1.0),  # Bifrost violet
	]
	var bridge_ts: Array[float] = [
		0.03, 0.09, 0.15, 0.21, 0.27, 0.32, 0.38, 0.44, 0.50,
		0.56, 0.62, 0.68, 0.74, 0.79, 0.85, 0.90, 0.95,
	]
	var milestone_set: Array[float] = [0.15, 0.32, 0.50, 0.68, 0.85]
	var edge_ox := path_half_width + 2.6

	for i in range(bridge_ts.size()):
		var t_val := bridge_ts[i]
		var z := Z_START - t_val * total_length
		var sp := sample_spine(z)
		var is_milestone := false
		for mt in milestone_set:
			if absf(t_val - mt) < 0.005:
				is_milestone = true
				break

		var side := 0.0 if is_milestone else (1.0 if (i % 2 == 0) else -1.0)
		var lx := float(sp["x"]) + side * edge_ox
		var base_y := float(sp["y"]) if is_milestone else sample_surface_y(lx, z)
		var ly := base_y + (9.4 if is_milestone else 5.8)
		var col := palette[i % palette.size()]
		var energy := 10.2 if is_milestone else (8.2 + float(i % 3) * 0.7)
		var l_range := 32.0 if is_milestone else (26.0 + float(i % 3) * 2.0)
		var orb_r := 0.56 if is_milestone else 0.42
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			energy,
			l_range,
			0.34 if is_milestone else 0.28,
			2.4 + float(i % 4) * 0.28,
			float(i) * 0.95,
			orb_r,
			3.4
		)

	# 3 grand Valhalla Summit lights (twin obelisk crowns + central Great Hall Bifrost beacon)
	ambiance.add_accent_light(
		_summit_pos + Vector3(-11.0, 8.5, -14.0),
		palette[2],
		11.0,
		34.0,
		0.30,
		2.6,
		0.8,
		0.65,
		3.6
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(11.0, 8.5, -14.0),
		palette[1],
		11.0,
		34.0,
		0.30,
		2.6,
		2.4,
		0.65,
		3.6
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 12.0, -18.0),
		Color(1.0, 0.88, 0.38),
		12.5,
		36.0,
		0.32,
		2.2,
		0.0,
		0.85,
		3.8
	)

	# 3. Demigod hero rim light so the player gleams dramatically in deep cosmic space!
	ambiance.add_player_rim_light(Color(0.62, 0.56, 1.0), 2.4, 16.0, Vector3(2.2, 4.0, 3.0))


func _local_ground_y(origin: Vector3, lx: float, lz: float) -> float:
	return sample_surface_y(origin.x + lx, origin.z + lz) - origin.y
