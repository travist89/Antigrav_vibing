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
		"guard_curb_height": 0.42,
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
		"boulder_ts": [0.24, 0.41, 0.59, 0.77, 0.91],
		"slip_ts": [0.21, 0.38, 0.56, 0.74, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_05_volcano_caldera",
		"sky_top": Color(0.14, 0.04, 0.07),
		"sky_horizon": Color(0.86, 0.31, 0.11),
		"ground_bottom": Color(0.24, 0.06, 0.03),
		"ground_horizon": Color(0.56, 0.19, 0.09),
		"sky_energy": 1.12,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.32,
		"cloud_drift_speed": 0.0046,
		"cloud_lit_color": Color(1.0, 0.48, 0.18),
		"cloud_shadow_color": Color(0.14, 0.08, 0.10),
		"cloud_silver_lining": 1.15,
		"sun_azimuth_deg": -22.0,
		"sun_elevation_deg": 10.5,
		"sun_disc_color": Color(1.0, 0.44, 0.14),
		"sun_disc_intensity": 2.6,
		"mie_intensity": 0.28,
		"horizon_haze_color": Color(0.84, 0.30, 0.11),
		"horizon_haze_strength": 0.30,
		"ground_mist_color": Color(0.78, 0.24, 0.08),
		"heat_shimmer_strength": 0.0014,
		"heat_shimmer_speed": 2.8,
		"sun_angle_max": 26.0,
		"ambient_sky_contrib": 0.80,
		"ambient_color": Color(0.58, 0.28, 0.18),
		"ambient_energy": 0.72,
		"fog_enabled": true,
		"fog_color": Color(0.46, 0.18, 0.10),
		"fog_density": 0.0026,
		"fog_depth_begin": 95.0,
		"fog_depth_end": 540.0,
		"fog_aerial": 0.48,
		"sun_color": Color(1.0, 0.62, 0.32),
		"sun_energy": 1.52,
		"sun_rot_deg": Vector3(-22.0, 34.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.80,
		"glow_bloom": 0.25,
	})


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

	# Chunky charcoal-black gecko body + bright glowing lava-orange belly
	add_sphere(root, Vector3(0.0, 0.92, 0.0), 0.54, scale_mat, Vector3(0.96, 1.10, 0.88))
	add_sphere(root, Vector3(0.0, 0.88, 0.24), 0.39, lava_mat, Vector3(0.86, 1.02, 0.62))

	# Cheerful stubby arms
	add_capsule(root, Vector3(-0.56, 1.02, 0.16), 0.12, 0.48, scale_mat, Vector3(-18.0, 0.0, 42.0))
	add_capsule(root, Vector3(0.56, 1.12, 0.18), 0.12, 0.50, scale_mat, Vector3(-28.0, 0.0, -54.0))

	# Curling volcanic lizard tail behind (-Z) with fiery tip
	add_capsule(root, Vector3(0.0, 0.44, -0.50), 0.15, 0.64, scale_mat, Vector3(54.0, 0.0, 0.0))
	add_capsule(root, Vector3(0.14, 0.74, -0.82), 0.11, 0.52, scale_mat, Vector3(-24.0, 0.0, -28.0))
	add_prism(root, Vector3(0.24, 1.04, -0.80), Vector3(0.24, 0.36, 0.24), flame_tip_mat, Vector3(-12.0, 0.0, -18.0))

	# Tiny fireproof hero cape + dorsal flame ridge
	add_box(root, Vector3(0.0, 0.96, -0.46), Vector3(0.84, 0.84, 0.07), cape_mat, Vector3(16.0, 0.0, 0.0))
	add_prism(root, Vector3(0.0, 1.24, -0.44), Vector3(0.22, 0.34, 0.28), lava_mat, Vector3(-42.0, 0.0, 0.0))
	add_prism(root, Vector3(0.0, 1.56, -0.34), Vector3(0.22, 0.36, 0.28), flame_tip_mat, Vector3(-28.0, 0.0, 0.0))

	# Big expressive gecko head & wide goofy snout facing +Z
	add_sphere(root, Vector3(0.0, 1.72, 0.08), 0.45, scale_mat, Vector3(1.12, 0.92, 1.06))
	add_sphere(root, Vector3(0.0, 1.63, 0.44), 0.28, scale_mat, Vector3(1.18, 0.66, 0.96))
	add_prism(root, Vector3(0.0, 2.18, -0.02), Vector3(0.28, 0.40, 0.30), flame_tip_mat, Vector3(-10.0, 0.0, 0.0))

	# Brass heat-goggles + big goofy yellow eyes
	add_box(root, Vector3(0.0, 1.85, 0.36), Vector3(0.76, 0.11, 0.16), brass_mat)
	add_cylinder(root, Vector3(-0.23, 1.86, 0.43), 0.17, 0.17, 0.14, brass_mat, Vector3(90.0, 0.0, 0.0))
	add_cylinder(root, Vector3(0.23, 1.86, 0.43), 0.17, 0.17, 0.14, brass_mat, Vector3(90.0, 0.0, 0.0))
	add_sphere(root, Vector3(-0.23, 1.86, 0.49), 0.135, eye_mat, Vector3(1.0, 1.0, 0.72))
	add_sphere(root, Vector3(0.23, 1.86, 0.49), 0.135, eye_mat, Vector3(1.0, 1.0, 0.72))
	# Slightly asymmetric goofy pupils
	add_sphere(root, Vector3(-0.20, 1.88, 0.58), 0.055, pupil_mat)
	add_sphere(root, Vector3(0.25, 1.84, 0.58), 0.055, pupil_mat)

	# Fun per-milestone bonus prop
	if milestone_idx == 2 or milestone_idx == 4:
		# Tiny glowing forge hammer in raised right hand
		add_cylinder(root, Vector3(0.76, 1.38, 0.28), 0.04, 0.04, 0.55, brass_mat, Vector3(0.0, 0.0, -24.0))
		add_box(root, Vector3(0.86, 1.62, 0.28), Vector3(0.28, 0.18, 0.18), lava_mat, Vector3(0.0, 0.0, -24.0))
	elif milestone_idx >= 6:
		# Summit victory golden caldera crown
		add_cylinder(root, Vector3(0.0, 2.26, 0.06), 0.30, 0.24, 0.22, brass_mat)
		add_prism(root, Vector3(-0.18, 2.44, 0.18), Vector3(0.14, 0.24, 0.14), flame_tip_mat)
		add_prism(root, Vector3(0.18, 2.44, 0.18), Vector3(0.14, 0.24, 0.14), flame_tip_mat)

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
		# Obsidian Skull / Fang Gate (pillars at +-8.0m, overhead lintel >= 8.2m, fangs >= 7.3m)
		for side: float in [-1.0, 1.0]:
			var sx := side * px
			# Heavy basalt pedestal
			add_box(lm, Vector3(sx, 0.9, 0.0), Vector3(2.8, 2.2, 2.8), basalt_mat)
			# Jagged curving obsidian fang pillar
			add_prism(lm, Vector3(sx, 4.9, 0.0), Vector3(2.2, 7.6, 2.2), obsidian_mat, Vector3(0.0, 0.0, side * 8.0))
			# Inner molten magma vein inlay
			add_box(lm, Vector3(sx - side * 0.72, 4.4, 0.0), Vector3(0.26, 6.0, 0.62), magma_mat, Vector3(0.0, 0.0, side * 8.0))
			# Side jaw-fangs pointing outward
			add_prism(lm, Vector3(sx + side * 1.35, 3.2, 0.0), Vector3(1.1, 3.2, 1.1), obsidian_mat, Vector3(0.0, 0.0, -side * 34.0))

		# High overhead obsidian skull-crest lintel (bottom at y = 7.75m)
		add_box(lm, Vector3(0.0, 8.65, 0.0), Vector3(px * 2.0 + 1.8, 1.7, 1.9), obsidian_mat)
		add_box(lm, Vector3(0.0, 10.1, 0.0), Vector3(4.8, 2.2, 2.1), obsidian_mat)
		# Glowing magma skull eyes & nasal vent
		add_sphere(lm, Vector3(-1.1, 10.15, 1.02), 0.48, ember_mat, Vector3(1.2, 0.85, 0.5))
		add_sphere(lm, Vector3(1.1, 10.15, 1.02), 0.48, ember_mat, Vector3(1.2, 0.85, 0.5))
		add_prism(lm, Vector3(0.0, 9.35, 1.05), Vector3(0.62, 0.75, 0.42), magma_mat)
		# Hanging obsidian fangs along lintel underside (lowest tips at y = 7.25m)
		for fx: float in [-4.6, -2.3, 0.0, 2.3, 4.6]:
			add_prism(lm, Vector3(fx, 7.55, 0.55), Vector3(0.68, 0.95, 0.68), obsidian_mat, Vector3(180.0, 0.0, 0.0))

	elif milestone_idx == 2:
		# Glowing Forge Anvil Shrine (flanking forge anvils + glowing overhead iron gantry at y = 8.4m)
		for side: float in [-1.0, 1.0]:
			var sx := side * (px + 0.4)
			# Basalt forge altar
			add_box(lm, Vector3(sx, 0.8, 0.0), Vector3(3.4, 2.0, 3.6), basalt_mat)
			add_box(lm, Vector3(sx, 1.95, 0.0), Vector3(2.8, 0.35, 3.0), magma_mat)
			# Giant blacksmith anvil silhouette
			add_box(lm, Vector3(sx, 2.75, 0.0), Vector3(1.3, 1.25, 1.6), iron_mat)
			add_box(lm, Vector3(sx, 3.65, 0.0), Vector3(1.9, 0.78, 3.1), iron_mat)
			add_prism(lm, Vector3(sx, 3.65, 2.05), Vector3(1.35, 1.45, 0.75), ember_mat, Vector3(90.0, 0.0, 0.0))
			# Iron gantry column behind anvil
			add_box(lm, Vector3(sx + side * 0.4, 5.1, -1.3), Vector3(1.05, 7.8, 1.05), iron_mat)
			# Glowing brazier flame bowl atop column
			add_cylinder(lm, Vector3(sx + side * 0.4, 9.25, -1.3), 1.05, 0.65, 0.95, iron_mat)
			add_sphere(lm, Vector3(sx + side * 0.4, 9.85, -1.3), 0.78, ember_mat, Vector3(1.0, 1.35, 1.0))

		# High forged iron forge-beam connecting columns (bottom at y = 7.95m)
		add_box(lm, Vector3(0.0, 8.55, -1.3), Vector3((px + 0.8) * 2.0, 1.15, 1.15), iron_mat)
		add_box(lm, Vector3(0.0, 8.55, -0.68), Vector3(9.5, 0.36, 0.22), magma_mat)
		# Center hammered emblem
		add_prism(lm, Vector3(0.0, 9.95, -1.3), Vector3(2.4, 2.1, 1.0), magma_mat)

	elif milestone_idx == 3 or milestone_idx == 5:
		# Basalt Iron-Chain Arch (tall hexagonal basalt monoliths + overhead arched iron span & chains)
		for side: float in [-1.0, 1.0]:
			var sx := side * px
			var main_col := add_cylinder(lm, Vector3(sx, 4.6, 0.0), 1.05, 1.35, 9.6, basalt_mat) as MeshInstance3D
			if main_col != null and main_col.mesh is CylinderMesh:
				(main_col.mesh as CylinderMesh).radial_segments = 6
			var sub_col := add_cylinder(lm, Vector3(sx + side * 1.5, 3.0, -0.8), 0.75, 0.95, 6.4, obsidian_mat, Vector3(0.0, 0.0, -side * 10.0)) as MeshInstance3D
			if sub_col != null and sub_col.mesh is CylinderMesh:
				(sub_col.mesh as CylinderMesh).radial_segments = 6
			# Glowing rune bands around pillars
			add_cylinder(lm, Vector3(sx, 3.2, 0.0), 1.24, 1.24, 0.42, magma_mat)
			add_cylinder(lm, Vector3(sx, 6.2, 0.0), 1.16, 1.16, 0.42, magma_mat)
			# Outer iron chain anchor post & sloped chain rising to pillar crown (stays outside |x| >= 8.0)
			add_cylinder(lm, Vector3(sx + side * 2.8, 1.3, 2.2), 0.36, 0.44, 3.0, iron_mat)
			add_cylinder(lm, Vector3(sx + side * 1.4, 4.8, 1.1), 0.16, 0.16, 7.2, iron_mat, Vector3(-18.0, 0.0, side * 22.0))

		# High overhead forged iron arch trusses (clearance >= 7.8m)
		add_box(lm, Vector3(-px * 0.48, 8.95, 0.0), Vector3(px * 1.08, 0.95, 1.15), iron_mat, Vector3(0.0, 0.0, 14.0))
		add_box(lm, Vector3(px * 0.48, 8.95, 0.0), Vector3(px * 1.08, 0.95, 1.15), iron_mat, Vector3(0.0, 0.0, -14.0))
		# Crown magma keystone & high cross-chain above y = 7.9m
		add_prism(lm, Vector3(0.0, 10.45, 0.0), Vector3(2.3, 2.4, 1.4), ember_mat)
		add_cylinder(lm, Vector3(0.0, 8.15, 0.0), 0.16, 0.16, px * 1.9, iron_mat, Vector3(0.0, 0.0, 90.0))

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
	var spire_count := 7
	var arc_radius := 11.2
	for i in range(spire_count):
		var frac := float(i) / float(spire_count - 1)
		var angle := lerpf(-0.72 * PI, -0.28 * PI, frac)
		var dist_from_center := absf(frac - 0.5) * 2.0
		var spire_h := lerpf(15.5, 7.5, dist_from_center)
		var sx := cos(angle) * arc_radius
		var sz := sin(angle) * arc_radius - 6.5
		var lean_z := (frac - 0.5) * 18.0

		add_prism(parent, Vector3(sx, spire_h * 0.48, sz), Vector3(2.5, spire_h, 2.2), obsidian_mat, Vector3(-10.0, 0.0, lean_z))
		add_box(parent, Vector3(sx, spire_h * 0.42, sz + 0.85), Vector3(0.38, spire_h * 0.72, 0.35), magma_mat, Vector3(-10.0, 0.0, lean_z))
		add_prism(parent, Vector3(sx, spire_h + 0.65, sz - 0.6), Vector3(1.1, 1.9, 1.1), ember_mat, Vector3(-10.0, 0.0, lean_z))

	# Basalt caldera throne rim linking the crown base
	add_box(parent, Vector3(0.0, 0.6, -17.2), Vector3(19.0, 2.2, 3.2), basalt_mat)
	add_box(parent, Vector3(0.0, 1.8, -16.8), Vector3(16.0, 0.45, 1.6), magma_mat)
	# Floating radiant caldera orb over the central spire
	add_sphere(parent, Vector3(0.0, 18.2, -17.8), 1.95, ember_mat)


func _populate_level_scenery(parent: Node3D) -> void:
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
	var z := -12.0
	var cluster_idx := 0

	while z >= -total_length + 10.0:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))
		var hw := float(sp["half_width"])
		var h_seed := sin(float(cluster_idx) * 2.37 + 0.5)
		var h_seed2 := cos(float(cluster_idx) * 1.71 + 1.1)

		# 1. Glowing emissive molten lava rivers flowing down BOTH flanking gullies (below road edge)
		for side: float in [-1.0, 1.0]:
			var river_x := cx + side * (hw + 11.4 + h_seed * 0.9 * side)
			var river_y := cy - 4.45
			add_box(
				parent,
				Vector3(river_x, river_y, z),
				Vector3(5.2, 0.65, step_z + 3.2),
				lava_river_mat,
				Vector3(slope_deg, 0.0, 0.0)
			)
			# Brighter molten-gold central current ribbon
			add_box(
				parent,
				Vector3(river_x - side * 0.35, river_y + 0.36, z),
				Vector3(1.85, 0.16, step_z + 2.8),
				lava_core_mat,
				Vector3(slope_deg, 0.0, 0.0)
			)

		# 2. Iron chain posts safely outside playable curb (|offset_x| >= path_half_width + 2.4)
		for side: float in [-1.0, 1.0]:
			var post_x := cx + side * (hw + 2.45)
			add_cylinder(parent, Vector3(post_x, cy + 1.05, z), 0.22, 0.28, 2.5, iron_mat)
			# Ember-lantern finial on alternating posts
			if (cluster_idx + (0 if side < 0.0 else 1)) % 2 == 0:
				add_sphere(parent, Vector3(post_x, cy + 2.45, z), 0.24, lava_core_mat)
			# Sloped iron chain rail linking backward along the outer ridge
			if cluster_idx > 0:
				var prev_sp := sample_spine(z + step_z)
				var prev_pos := Vector3(float(prev_sp["x"]) + side * (hw + 2.45), float(prev_sp["y"]) + 1.75, z + step_z)
				var curr_pos := Vector3(post_x, cy + 1.75, z)
				var mid := (prev_pos + curr_pos) * 0.5
				var diff := curr_pos - prev_pos
				var seg_len := diff.length()
				if seg_len > 1.0 and seg_len < 30.0:
					var yaw_deg := rad_to_deg(atan2(diff.x, diff.z))
					var pitch_deg := rad_to_deg(asin(clampf(-diff.y / seg_len, -0.95, 0.95)))
					add_box(
						parent,
						mid,
						Vector3(0.14, 0.14, seg_len),
						iron_mat,
						Vector3(pitch_deg, yaw_deg, 0.0)
					)

		# 3. Sharp tilted hexagonal basalt columns (alternating dominant sides for rhythm)
		var basalt_side := 1.0 if (cluster_idx % 2 == 0) else -1.0
		var col_base_x := cx + basalt_side * (hw + 4.4 + absf(h_seed) * 2.2)
		for k in range(3):
			var col_h := 4.8 + float(k) * 2.1 + absf(h_seed2) * 2.4
			var col_r := 0.72 + float(2 - k) * 0.18
			var col_off := Vector3(
				basalt_side * float(k) * 1.15,
				col_h * 0.42 - 1.2,
				(float(k) - 1.0) * 1.45
			)
			var lean := Vector3(h_seed * 8.0, float(k) * 28.0, -basalt_side * (10.0 + float(k) * 5.0))
			var col_mi := add_cylinder(
				parent,
				Vector3(col_base_x, cy, z) + col_off,
				col_r * 0.88,
				col_r,
				col_h,
				obsidian_mat if k == 1 else basalt_mat,
				lean
			) as MeshInstance3D
			if col_mi != null and col_mi.mesh is CylinderMesh:
				(col_mi.mesh as CylinderMesh).radial_segments = 6

		# 4. Steaming magma vents with glowing orange crystal plumes on opposite flank
		var vent_side := -basalt_side
		var vent_x := cx + vent_side * (hw + 5.2 + absf(h_seed2) * 2.6)
		var vent_y := cy - 1.35
		add_cylinder(parent, Vector3(vent_x, vent_y + 1.1, z), 0.78, 1.95, 2.6, crag_mat)
		add_cylinder(parent, Vector3(vent_x, vent_y + 2.35, z), 0.62, 0.62, 0.25, lava_core_mat)
		# Glowing orange crystal plume shards bursting from vent
		add_prism(parent, Vector3(vent_x, vent_y + 3.45, z), Vector3(0.75, 2.3, 0.75), crystal_mat, Vector3(6.0, float(cluster_idx) * 25.0, vent_side * 10.0))
		add_prism(parent, Vector3(vent_x + vent_side * 0.55, vent_y + 3.05, z + 0.35), Vector3(0.55, 1.65, 0.55), lava_core_mat, Vector3(-14.0, 35.0, -vent_side * 24.0))
		# Rising translucent ember-steam puffs
		add_sphere(parent, Vector3(vent_x, vent_y + 5.1, z), 1.05, steam_mat, Vector3(1.1, 0.85, 1.1))
		add_sphere(parent, Vector3(vent_x + vent_side * 0.6, vent_y + 6.9, z - 0.5), 1.45, steam_mat, Vector3(1.25, 0.9, 1.2))

		# 5. Charred volcanic crags jutting out of outer chasm walls
		for side: float in [-1.0, 1.0]:
			if (cluster_idx + (1 if side > 0.0 else 0)) % 2 == 0:
				var crag_x := cx + side * (hw + 17.5 + absf(h_seed) * 6.5)
				var crag_h := 9.5 + absf(h_seed2) * 8.5
				add_prism(
					parent,
					Vector3(crag_x, cy - 5.5 + crag_h * 0.42, z + h_seed * 4.0),
					Vector3(5.6, crag_h, 4.8),
					obsidian_mat if cluster_idx % 3 == 0 else crag_mat,
					Vector3(h_seed * 12.0, float(cluster_idx) * 19.0, -side * 16.0)
				)

		# 6. Occasional dramatic high obsidian lava-arch spanning far overhead (clearance >= 9.0m)
		if cluster_idx == 7 or cluster_idx == 16 or cluster_idx == 24:
			var arch_x := hw + 3.6
			add_prism(parent, Vector3(cx - arch_x, cy + 5.5, z), Vector3(2.8, 12.5, 2.8), obsidian_mat, Vector3(0.0, 0.0, -14.0))
			add_prism(parent, Vector3(cx + arch_x, cy + 5.5, z), Vector3(2.8, 12.5, 2.8), obsidian_mat, Vector3(0.0, 0.0, 14.0))
			add_box(parent, Vector3(cx, cy + 10.6, z), Vector3(arch_x * 2.0 + 1.0, 1.6, 2.2), basalt_mat)
			add_box(parent, Vector3(cx, cy + 9.75, z), Vector3(arch_x * 1.4, 0.35, 0.8), lava_river_mat)

		z -= step_z
		cluster_idx += 1

	# 7. Grand distant volcanic caldera vistas & magma falls flanking the horizon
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
			var peak_pos := Vector3(vcx + side * dist_x, vcy + peak_h * 0.24 - 18.0, vz - 12.0)
			add_prism(parent, peak_pos, Vector3(28.0, peak_h, 26.0), vista_mat, Vector3(0.0, side * 18.0, -side * 6.0))
			# Glowing caldera magma-fall streak down the distant volcano face
			add_box(
				parent,
				peak_pos + Vector3(-side * 7.2, -3.0, 6.2),
				Vector3(1.8, peak_h * 0.62, 1.2),
				lava_river_mat,
				Vector3(-12.0, side * 18.0, side * 14.0)
			)

	# 8. Caldera Magma-Crown Monument crowning the rear of the Summit Plaza
	var crown_root := Node3D.new()
	crown_root.name = "SummitCalderaCrownMonument"
	crown_root.position = _summit_pos
	parent.add_child(crown_root)
	_build_caldera_crown_monument(crown_root, obsidian_mat, basalt_mat, lava_river_mat, lava_core_mat)
