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
		"roughness": 0.42,
		"metallic": 0.22,
		"guard_curb_height": 0.40,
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
					"ROW THAT WHEELBARROW STRAIGHT THROUGH THE COSMOS!",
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
		"summit_title": "HALL OF VALHALLA",
		"summit_sign_text": "WELCOME TO VALHALLA!\n610m COSMIC LEGEND!",
		"summit_mascot_quote": "SKAL! CAW CAW! RAISE THE HORNS — THE GREATEST CLIMBER IN THE NINE REALMS!",
		"boulder_ts": [0.23, 0.41, 0.59, 0.77, 0.91],
		"slip_ts": [0.20, 0.38, 0.56, 0.74, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_10_cosmic_valhalla",
		"blur_below_horizon": true,
		"ground_mist_color": Color(0.14, 0.08, 0.28),
		"sky_top": Color(0.04, 0.03, 0.14),
		"sky_horizon": Color(0.46, 0.16, 0.54),
		"ground_bottom": Color(0.02, 0.01, 0.08),
		"ground_horizon": Color(0.24, 0.10, 0.40),
		"sky_energy": 1.18,
		"enable_cloud_layer": false,
		"cloud_opacity": 0.0,
		"cloud_drift_speed": 0.0018,
		"cloud_lit_color": Color(0.56, 0.92, 1.0),
		"cloud_shadow_color": Color(0.28, 0.12, 0.46),
		"sun_azimuth_deg": 24.0,
		"sun_elevation_deg": 28.0,
		"sun_disc_color": Color(1.0, 0.92, 0.68),
		"sun_disc_size": 1.0,
		"sun_disc_intensity": 2.0,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.36, 0.18, 0.54),
		"horizon_haze_strength": 0.14,
		"sun_angle_max": 28.0,
		"ambient_sky_contrib": 0.86,
		"ambient_color": Color(0.50, 0.40, 0.76),
		"ambient_energy": 0.88,
		"fog_enabled": true,
		"fog_color": Color(0.28, 0.14, 0.46),
		"fog_density": 0.0014,
		"fog_depth_begin": 75.0,
		"fog_depth_end": 720.0,
		"fog_aerial": 0.34,
		"glow_enabled": true,
		"glow_intensity": 0.85,
		"glow_bloom": 0.26,
		"sun_color": Color(1.0, 0.90, 0.68),
		"sun_energy": 1.48,
		"sun_rot_deg": Vector3(-30.0, 24.0, 0.0),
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
	add_box(root, Vector3(-0.22, 0.05, 0.12), Vector3(0.20, 0.08, 0.36), mat_claw)
	add_box(root, Vector3(0.22, 0.05, 0.12), Vector3(0.20, 0.08, 0.36), mat_claw)
	add_cylinder(root, Vector3(-0.22, 0.24, 0.04), 0.06, 0.07, 0.36, mat_claw)
	add_cylinder(root, Vector3(0.22, 0.24, 0.04), 0.06, 0.07, 0.36, mat_claw)

	# Plump glossy obsidian body & subtle cosmic chest puff
	add_sphere(root, Vector3(0.0, 0.88, 0.0), 0.58, mat_obsidian, Vector3(0.96, 1.05, 1.08))
	add_sphere(root, Vector3(0.0, 0.84, 0.42), 0.32, mat_wing_sheen, Vector3(0.95, 0.92, 0.55))

	# Expressive raised raven wings on left & right with glowing cyan feather tips
	add_capsule(root, Vector3(-0.62, 0.94, -0.02), 0.20, 0.76, mat_wing_sheen, Vector3(12.0, 0.0, 32.0))
	add_capsule(root, Vector3(0.62, 0.94, -0.02), 0.20, 0.76, mat_wing_sheen, Vector3(12.0, 0.0, -32.0))
	add_box(root, Vector3(-0.82, 0.74, -0.10), Vector3(0.08, 0.28, 0.16), mat_cyan_rune, Vector3(12.0, 0.0, 34.0))
	add_box(root, Vector3(0.82, 0.74, -0.10), Vector3(0.08, 0.28, 0.16), mat_cyan_rune, Vector3(12.0, 0.0, -34.0))

	# Fanned raven tail feathers extending backward (-Z)
	add_box(root, Vector3(0.0, 0.56, -0.72), Vector3(0.26, 0.07, 0.62), mat_obsidian, Vector3(18.0, 0.0, 0.0))
	add_box(root, Vector3(-0.24, 0.58, -0.68), Vector3(0.22, 0.07, 0.56), mat_wing_sheen, Vector3(16.0, 22.0, -8.0))
	add_box(root, Vector3(0.24, 0.58, -0.68), Vector3(0.22, 0.07, 0.56), mat_wing_sheen, Vector3(16.0, -22.0, 8.0))

	# Sleek raven head (y = 1.66) + golden beak (+Z) + glowing cyan rune-bright eyes
	add_sphere(root, Vector3(0.0, 1.64, 0.10), 0.36, mat_obsidian, Vector3(0.98, 0.95, 1.02))
	add_cylinder(root, Vector3(0.0, 1.56, 0.58), 0.03, 0.15, 0.44, mat_gold, Vector3(94.0, 0.0, 0.0))
	add_sphere(root, Vector3(-0.18, 1.68, 0.38), 0.09, mat_cyan_rune)
	add_sphere(root, Vector3(0.18, 1.68, 0.38), 0.09, mat_cyan_rune)

	# Cute Viking horned iron helmet atop Huginn's head
	add_sphere(root, Vector3(0.0, 1.90, 0.08), 0.34, mat_iron, Vector3(1.06, 0.74, 1.08))
	add_cylinder(root, Vector3(0.0, 1.84, 0.08), 0.38, 0.38, 0.10, mat_gold)
	add_cylinder(root, Vector3(-0.42, 2.04, 0.08), 0.03, 0.09, 0.38, mat_horn, Vector3(0.0, 0.0, 42.0))
	add_cylinder(root, Vector3(0.42, 2.04, 0.08), 0.03, 0.09, 0.38, mat_horn, Vector3(0.0, 0.0, -42.0))

	# Glowing mini golden Viking round shield strapped to Huginn's back (-Z)
	add_cylinder(root, Vector3(0.0, 1.00, -0.58), 0.36, 0.36, 0.09, mat_gold, Vector3(90.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 1.00, -0.65), 0.13, mat_cyan_rune, Vector3(1.0, 1.0, 0.55))

	# Milestone progression flair: glowing rune gem / summit golden halo crest!
	if milestone_idx >= 3:
		add_prism(root, Vector3(0.0, 2.22, 0.10), Vector3(0.16, 0.24, 0.16), mat_cyan_rune)
	if milestone_idx >= 6:
		add_cylinder(root, Vector3(0.0, 2.42, 0.08), 0.44, 0.44, 0.06, mat_gold)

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
		# MIDGARD GATE: Floating carved obsidian runestone gate with glowing cyan rune lintel
		for s: float in [-1.0, 1.0]:
			add_box(root, Vector3(s * px, 4.4, 0.0), Vector3(1.8, 9.2, 1.8), mat_obsidian)
			add_box(root, Vector3(s * px, 4.4, 0.95), Vector3(0.45, 7.2, 0.16), mat_cyan)
			add_box(root, Vector3(s * px, 9.4, 0.0), Vector3(2.3, 0.8, 2.3), mat_gold)
			add_prism(root, Vector3(s * (px + 2.6), 5.6, 0.0), Vector3(1.4, 3.2, 1.4), mat_cyan)
		# Floating rune capstone arch at y = 9.0m (clear height >= 8.2m)
		add_box(root, Vector3(0.0, 9.2, 0.0), Vector3(px * 2.0 + 3.2, 1.3, 2.0), mat_obsidian)
		add_box(root, Vector3(0.0, 9.2, 1.06), Vector3(px * 1.8, 0.38, 0.16), mat_gold)
		add_prism(root, Vector3(0.0, 11.2, 0.0), Vector3(2.2, 2.6, 1.8), mat_cyan)

	elif milestone_idx == 2:
		# RUNESTONE ARCH: Giant Crossed Golden Battle-Axe Arch overhead (100% clear below y = 7.2m!)
		for s: float in [-1.0, 1.0]:
			add_box(root, Vector3(s * px, 3.8, 0.0), Vector3(2.0, 7.6, 2.0), mat_obsidian)
			add_box(root, Vector3(s * px, 3.8, 1.04), Vector3(0.42, 6.2, 0.14), mat_cyan)
			add_cylinder(root, Vector3(s * px, 7.8, 0.0), 1.3, 1.4, 0.5, mat_gold)
			# Giant golden battle-axe shafts springing from y = 7.8m at x = +/-8.4m and crossing at y = 11.2m
			add_cylinder(root, Vector3(s * 3.0, 10.6, 0.0), 0.34, 0.40, 12.6, mat_gold, Vector3(0.0, 0.0, s * 62.0))
			# Double-headed crescent axe blades crowning the arch high above (y = 12.0m..13.8m)
			add_prism(root, Vector3(-s * 1.9, 12.8, 0.0), Vector3(3.4, 2.6, 0.45), mat_steel, Vector3(0.0, 0.0, s * 28.0))
			add_box(root, Vector3(-s * 1.9, 12.8, 0.0), Vector3(2.2, 0.35, 0.62), mat_cyan, Vector3(0.0, 0.0, s * 28.0))
		# Radiant rune medallion at the axe crossing (y = 12.1m)
		add_cylinder(root, Vector3(0.0, 12.1, 0.0), 1.45, 1.45, 0.45, mat_gold, Vector3(90.0, 0.0, 0.0))
		add_sphere(root, Vector3(0.0, 12.1, 0.0), 0.72, mat_cyan)

	elif milestone_idx == 3:
		# STARLIGHT HALFWAY: Radiant 5-band Prismatic Bifrost Rainbow Arch!
		var band_colors: Array[Color] = [
			Color(0.98, 0.30, 0.44),
			Color(0.98, 0.76, 0.22),
			Color(0.28, 0.96, 0.68),
			Color(0.28, 0.90, 1.0),
			Color(0.78, 0.34, 1.0),
		]
		for s: float in [-1.0, 1.0]:
			add_cylinder(root, Vector3(s * px, 4.6, 0.0), 0.95, 1.35, 9.2, mat_obsidian)
			add_cylinder(root, Vector3(s * px, 9.4, 0.0), 1.45, 1.15, 0.9, mat_gold)
			add_sphere(root, Vector3(s * px, 10.6, 0.0), 0.95, mat_cyan)
		# Five luminous Bifrost rainbow bridge bands arching cleanly at y = 8.4m..11.2m
		for bi in range(band_colors.size()):
			var bmat := make_mat(band_colors[bi], 0.16, 0.15, band_colors[bi], 1.35, 0.86)
			var arch_y := 8.5 + float(bi) * 0.62
			add_box(root, Vector3(0.0, arch_y, 0.0), Vector3(px * 2.0 + 1.2, 0.42, 1.4), bmat)
		add_prism(root, Vector3(0.0, 12.6, 0.0), Vector3(2.4, 2.2, 1.6), mat_gold)

	elif milestone_idx == 4:
		# LONGSHIP OVERLOOK: Twin gilded Viking Longship Prow Monuments flanking the Bifrost
		var ship_x := path_half_width + 3.4  # 9.8m out on both sides
		for s: float in [-1.0, 1.0]:
			# Floating obsidian cradle & hull
			add_box(root, Vector3(s * ship_x, 1.4, 0.0), Vector3(2.8, 1.2, 8.6), mat_obsidian)
			add_box(root, Vector3(s * ship_x, 2.6, 0.0), Vector3(3.2, 1.6, 9.2), mat_wood)
			# Sweeping dragon prow curving upward at front (+Z) & stern (-Z)
			add_box(root, Vector3(s * ship_x, 4.6, 5.2), Vector3(1.1, 3.8, 1.4), mat_gold, Vector3(26.0, 0.0, 0.0))
			add_prism(root, Vector3(s * ship_x, 6.9, 6.2), Vector3(1.5, 1.8, 2.2), mat_gold, Vector3(72.0, 0.0, 0.0))
			add_sphere(root, Vector3(s * ship_x, 7.2, 6.8), 0.36, mat_cyan)
			# Golden shields mounted along the longship gunwale
			for sh_z: float in [-2.6, 0.0, 2.6]:
				add_cylinder(root, Vector3(s * (ship_x - 1.65), 3.1, sh_z), 0.72, 0.72, 0.18, mat_gold, Vector3(0.0, 0.0, 90.0))
			# Mast rising to support high overhead celestial banner beam
			add_cylinder(root, Vector3(s * ship_x, 6.4, 0.0), 0.24, 0.32, 9.6, mat_gold)
		# High overhead starlight banner beam at y = 9.4m
		add_box(root, Vector3(0.0, 9.4, 0.0), Vector3(ship_x * 2.0 + 1.2, 0.75, 0.9), mat_gold)
		add_box(root, Vector3(0.0, 8.5, 0.0), Vector3(9.5, 1.1, 0.20), mat_magenta)

	else:
		# ASGARDIAN GATES (Milestone 5): Grand Golden Hall of Valhalla Peaked Gateway
		for s: float in [-1.0, 1.0]:
			add_box(root, Vector3(s * px, 4.8, 0.0), Vector3(2.4, 9.6, 2.6), mat_obsidian)
			add_box(root, Vector3(s * px, 4.8, 1.35), Vector3(0.75, 8.4, 0.22), mat_gold)
			add_cylinder(root, Vector3(s * (px + 2.2), 3.6, 1.2), 0.52, 0.65, 7.2, mat_gold)
			# Blazing cosmic brazier atop outer pillar
			add_sphere(root, Vector3(s * (px + 2.2), 7.8, 1.2), 0.92, mat_cyan)
		# Soaring peaked Viking Valhalla gable roof high above the road (y >= 8.8m)
		add_box(root, Vector3(0.0, 9.2, 0.0), Vector3(px * 2.0 + 4.4, 1.1, 2.8), mat_gold)
		add_prism(root, Vector3(0.0, 12.0, 0.0), Vector3(px * 2.0 + 3.6, 4.4, 3.0), mat_gold)
		add_prism(root, Vector3(0.0, 12.1, 1.56), Vector3(px * 1.4, 2.8, 0.24), mat_cyan)
		# Crossed golden spears crowning the Valhalla gable apex
		add_cylinder(root, Vector3(-1.4, 15.0, 0.0), 0.14, 0.18, 5.2, mat_gold, Vector3(0.0, 0.0, -34.0))
		add_cylinder(root, Vector3(1.4, 15.0, 0.0), 0.14, 0.18, 5.2, mat_gold, Vector3(0.0, 0.0, 34.0))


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

	var z := -12.0
	var cluster_idx := 0
	var z_end := -total_length + 10.0

	while z >= z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var side_sign := 1.0 if (cluster_idx % 2 == 0) else -1.0

		# 1. Golden Viking round shields mounted along both Bifrost outer edges (clear of playable road)
		var shield_x := path_half_width + 2.35  # 8.75m from centerline
		for s: float in [-1.0, 1.0]:
			var post_pos := Vector3(cx + s * shield_x, cy + 1.15, z)
			add_cylinder(scenery, post_pos, 0.14, 0.18, 2.3, mat_obsidian)
			add_cylinder(scenery, post_pos + Vector3(0.0, 0.65, 0.0), 0.82, 0.82, 0.16, mat_gold, Vector3(0.0, 0.0, 90.0))
			var s_idx := 1 if s > 0.0 else 0
			var boss_mat := mat_cyan if ((cluster_idx + s_idx) % 2 == 0) else mat_magenta
			add_sphere(scenery, post_pos + Vector3(-s * 0.12, 0.65, 0.0), 0.24, boss_mat)

		# 2. Floating carved obsidian rune monoliths hovering on both sides with glowing rune strips
		for s: float in [-1.0, 1.0]:
			var mono_dist := path_half_width + 6.4 + float((cluster_idx * 7 + (2 if s > 0.0 else 0)) % 5) * 1.4
			var mono_hover := 2.4 + sin(float(cluster_idx) * 1.3 + s) * 1.6
			var mono_h := 5.4 + float((cluster_idx + (1 if s > 0.0 else 0)) % 3) * 2.1
			var mono_pos := Vector3(cx + s * mono_dist, cy + mono_hover, z - s * 2.5)
			var tilt := Vector3(sin(float(cluster_idx) * 0.9) * 5.0, s * 16.0, -s * 7.0)
			add_box(scenery, mono_pos, Vector3(1.5, mono_h, 1.2), mat_obsidian, tilt)
			var rune_mat := mat_cyan if (cluster_idx % 2 == 0) else mat_gold
			add_box(scenery, mono_pos + Vector3(-s * 0.78, 0.0, 0.0), Vector3(0.14, mono_h * 0.72, 0.34), rune_mat, tilt)
			add_prism(scenery, mono_pos + Vector3(0.0, mono_h * 0.56, 0.0), Vector3(1.1, 1.3, 1.0), rune_mat, tilt)

		# 3. Giant shimmering star-crystal clusters sprouting on alternating flanks
		var crys_dist := path_half_width + 4.2 + float(cluster_idx % 3) * 1.1
		var crys_base := Vector3(cx + side_sign * crys_dist, cy - 0.8, z + 3.2)
		var crys_mat := mat_violet if (cluster_idx % 3 == 0) else (mat_cyan if (cluster_idx % 3 == 1) else mat_magenta)
		add_prism(scenery, crys_base + Vector3(0.0, 2.4, 0.0), Vector3(1.7, 5.2, 1.7), crys_mat, Vector3(6.0, 18.0, -side_sign * 14.0))
		add_prism(scenery, crys_base + Vector3(side_sign * 1.3, 1.5, -1.1), Vector3(1.1, 3.4, 1.1), mat_gold, Vector3(-8.0, -24.0, -side_sign * 26.0))
		add_prism(scenery, crys_base + Vector3(-side_sign * 0.6, 1.1, 1.2), Vector3(0.95, 2.8, 0.95), mat_cyan, Vector3(14.0, 32.0, side_sign * 12.0))

		# 4. Glowing aurora ribbons arching HIGH overhead (clearance >= 10.5m!)
		if cluster_idx % 3 == 1:
			var aurora_y := cy + 12.2 + sin(float(cluster_idx) * 0.7) * 2.2
			var aurora_yaw := sin(float(cluster_idx) * 1.1) * 22.0
			add_box(scenery, Vector3(cx, aurora_y, z), Vector3(34.0, 0.32, 3.2), mat_aurora_cyan, Vector3(10.0, aurora_yaw, 6.0))
			add_box(scenery, Vector3(cx + side_sign * 3.0, aurora_y + 1.8, z - 2.4), Vector3(30.0, 0.28, 2.6), mat_aurora_mag, Vector3(-8.0, aurora_yaw + 10.0, -5.0))
			add_box(scenery, Vector3(cx - side_sign * 2.5, aurora_y + 3.3, z + 1.8), Vector3(26.0, 0.24, 2.0), mat_aurora_gold, Vector3(6.0, aurora_yaw - 8.0, 4.0))

		# 5. Floating cosmic planetoids & distant starry beacons off in the nebula vista
		if cluster_idx % 4 == 2:
			var p_side := 1.0 if (((cluster_idx >> 2) % 2) == 0) else -1.0
			var p_dist := 36.0 + float((cluster_idx * 5) % 24)
			var p_y := cy + 14.0 + float((cluster_idx * 3) % 18)
			var p_pos := Vector3(cx + p_side * p_dist, p_y, z - 8.0)
			var p_rad := 5.0 + float(cluster_idx % 4) * 1.8
			var p_mat := mat_planet_indigo if (cluster_idx % 8 == 2) else mat_planet_rose
			add_sphere(scenery, p_pos, p_rad, p_mat)
			# Planetary golden nebula ring
			add_cylinder(scenery, p_pos, p_rad * 1.85, p_rad * 1.85, 0.28, mat_ring_gold, Vector3(22.0, 12.0, p_side * 18.0))
			# Orbiting starlight moonlet
			add_sphere(scenery, p_pos + Vector3(-p_side * (p_rad + 4.5), 3.6, 2.0), 1.35, mat_star_gold)

		# 6. Sparkling floating starlight motes flanking high above the Bifrost
		var mote_x := cx + side_sign * (path_half_width + 11.0 + float(cluster_idx % 5) * 2.5)
		add_sphere(scenery, Vector3(mote_x, cy + 8.5 + float(cluster_idx % 4) * 1.8, z), 0.42, mat_star_gold)

		z -= 19.0
		cluster_idx += 1

	# Grand Hall of Valhalla Monumental Backdrop behind the Summit Pad (clearly outside playable pad)
	var sum_sp := sample_spine(Z_START - total_length)
	var sx := float(sum_sp["x"])
	var sy := float(sum_sp["y"])
	var sz := Z_START - total_length - 20.0
	var hall := Node3D.new()
	hall.name = "ValhallaGreatHallVista"
	hall.position = Vector3(sx, sy, sz)
	scenery.add_child(hall)

	# Towering golden Mead-Hall sanctuary silhouette & twin Asgardian obelisks
	add_box(hall, Vector3(0.0, 6.0, -4.0), Vector3(22.0, 12.0, 6.0), mat_obsidian)
	add_prism(hall, Vector3(0.0, 16.5, -4.0), Vector3(26.0, 9.5, 7.2), mat_gold)
	add_box(hall, Vector3(0.0, 5.5, -0.8), Vector3(5.6, 10.5, 0.5), mat_cyan)
	add_box(hall, Vector3(0.0, 15.8, -0.2), Vector3(11.0, 1.4, 0.6), mat_cyan)
	for s: float in [-1.0, 1.0]:
		add_cylinder(hall, Vector3(s * 13.5, 11.0, 0.0), 1.1, 1.6, 22.0, mat_gold)
		add_prism(hall, Vector3(s * 13.5, 24.0, 0.0), Vector3(2.8, 4.4, 2.8), mat_cyan)
	# Radiant Bifrost sky-beam soaring into the cosmic zenith above Valhalla
	add_cylinder(hall, Vector3(0.0, 42.0, -4.0), 1.2, 2.2, 52.0, mat_aurora_cyan)
	add_cylinder(hall, Vector3(0.0, 42.0, -4.0), 0.55, 0.95, 52.0, mat_star_gold)
