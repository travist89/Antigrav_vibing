extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 3: 3. Endless Grassy Knoll
## Emerald Highlands — 550m of rolling sunlit meadows, windmills, rustic stone arches & sheep!

var _mats: Dictionary = {}


static func get_level_info() -> Dictionary:
	return {
		"id": "grassy_knoll",
		"name": "3. Endless Grassy Knoll",
		"subtitle": "Emerald Highlands — 550m of rolling sunlit meadows, windmills & sheep!",
		"mascot_name": "Sir Baa-siphus",
		"length_m": 550,
		"height_m": 165,
	}


func _build_level() -> void:
	_ensure_shared_materials()
	build_long_hill({
		"length": 550.0,
		"height": 165.0,
		"half_width": 6.6,
		"friction": 0.92,
		"roughness": 0.90,
		"metallic": 0.02,
		"terrain_pattern": 0,
		"terrain_detail_scale": 0.62,
		"terrain_bump": 0.95,
		"terrain_accent": Color(0.56, 0.72, 0.44),
		"path_color": Color(0.65, 0.56, 0.43),
		"path_stripe_color": Color(0.46, 0.76, 0.30),
		"shoulder_color": Color(0.45, 0.50, 0.42),
		"slope_color": Color(0.24, 0.68, 0.20),
		"cliff_color": Color(0.22, 0.48, 0.25),
		"pad_color": Color(0.60, 0.55, 0.46),
		"summit_accent": Color(0.96, 0.78, 0.22),
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"guard_curb_height": 0.36,
		"off_path_margin": 0.90,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "ROLLED OFF THE KNOLL! BACK TO THE PASTURE!",
		"opening_sign": "550m OF SUNLIT EMERALD KNOLL!\nMIND THE SHEEP & HEAVE THAT LEG!",
		"mascot_name": "Sir Baa-siphus",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — CLOVER MEADOW",
				"sign_text": "THE GRASS IS ALWAYS GREENER\nUPHILL! KEEP GOING!",
				"mascot_quote": "BAAA! WHAT A FINE DAY TO DRAG AN ENORMOUS LEG THROUGH THE CLOVER!",
				"cheer_quotes": [
					"BAAA! WHAT A FINE DAY TO DRAG AN ENORMOUS LEG THROUGH THE CLOVER!",
					"KEEP MOVING UP 3. ENDLESS GRASSY KNOLL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"FRESH CLOVER MAKES FOR LEGENDARY TRACTION!"
				],
			},
			{
				"t": 0.32,
				"title": "32% — WINDMILL RIDGE",
				"sign_text": "LIKE THE WINDMILLS,\nKEEP TURNING FORWARD!",
				"mascot_quote": "SPLENDID STRIDE, OLD CHAP! NOT A SINGLE HAY BALE CAN STOP YOU!",
				"cheer_quotes": [
					"SPLENDID STRIDE, OLD CHAP! NOT A SINGLE HAY BALE CAN STOP YOU!",
					"KEEP MOVING UP 3. ENDLESS GRASSY KNOLL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"FEEL THAT HIGHLAND BREEZE BEHIND YOUR THIRD LEG!"
				],
			},
			{
				"t": 0.50,
				"title": "50% — SHEPHERD'S HALFWAY",
				"sign_text": "HALFWAY ACROSS THE SHIRE!\nSECOND BREAKFAST AT THE TOP!",
				"mascot_quote": "BAAA-VO! HALFWAY UP THE KNOLL — YOU HAVE THE HEART OF A HIGHLAND LION!",
				"cheer_quotes": [
					"BAAA-VO! HALFWAY UP THE KNOLL — YOU HAVE THE HEART OF A HIGHLAND LION!",
					"KEEP MOVING UP 3. ENDLESS GRASSY KNOLL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE COTTAGE KETTLE IS BOILING — HALFWAY DONE!"
				],
			},
			{
				"t": 0.68,
				"title": "68% — SUNFLOWER TERRACE",
				"sign_text": "EVEN ROLLING HILLS\nBOW TO STEADY STEPS!",
				"mascot_quote": "LOOK HOW FAR DOWN THE VALLEY IS! KEEP THAT MAGNIFICENT LEG ROLLING!",
				"cheer_quotes": [
					"LOOK HOW FAR DOWN THE VALLEY IS! KEEP THAT MAGNIFICENT LEG ROLLING!",
					"KEEP MOVING UP 3. ENDLESS GRASSY KNOLL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"EVEN THE SUNFLOWERS ARE LEANING TO WATCH THIS CLIMB!"
				],
			},
			{
				"t": 0.85,
				"title": "85% — HIGHLAND CROWN",
				"sign_text": "ONE LAST EMERALD SLOPE\nBEFORE ETERNAL GLORY!",
				"mascot_quote": "BAAA-RILLIANT! THE WINDMILLS ARE CHEERING — CHARGE THE SUMMIT!",
				"cheer_quotes": [
					"BAAA-RILLIANT! THE WINDMILLS ARE CHEERING — CHARGE THE SUMMIT!",
					"KEEP MOVING UP 3. ENDLESS GRASSY KNOLL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"THE GOLDEN HAY CROWN AWAITS JUST OVER THAT RIDGE!"
				],
			},
		],
		"summit_title": "EMERALD KNOLL CROWN",
		"summit_sign_text": "KING OF THE KNOLL!\n165m OF SUNLIT VICTORY!",
		"summit_mascot_quote": "BAAA-GNIFICENT! I HEREBY KNIGHT THEE SIR SISYPHUS OF THE MEADOW!",
		"boulder_ts": [0.23, 0.41, 0.59, 0.77, 0.91],
		"slip_ts": [0.20, 0.38, 0.56, 0.74, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_03_grassy_knoll",
		"sky_top": Color(0.08, 0.16, 0.22),
		"sky_horizon": Color(0.64, 0.46, 0.24),
		"ground_bottom": Color(0.06, 0.12, 0.08),
		"ground_horizon": Color(0.28, 0.34, 0.20),
		"sky_energy": 0.48,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.30,
		"cloud_drift_speed": 0.0038,
		"cloud_lit_color": Color(0.92, 0.72, 0.44),
		"cloud_shadow_color": Color(0.14, 0.22, 0.20),
		"cloud_silver_lining": 0.82,
		"sun_azimuth_deg": -32.0,
		"sun_elevation_deg": 14.0,
		"sun_disc_color": Color(1.0, 0.82, 0.50),
		"sun_disc_intensity": 2.1,
		"mie_intensity": 0.24,
		"horizon_haze_color": Color(0.62, 0.48, 0.26),
		"horizon_haze_strength": 0.28,
		"ground_mist_color": Color(0.32, 0.38, 0.24),
		"ambient_sky_contrib": 0.38,
		"ambient_color": Color(0.16, 0.26, 0.22),
		"ambient_energy": 0.38,
		"tonemap_exposure": 0.89,
		"tonemap_white": 6.4,
		"ssao_enabled": true,
		"ssao_intensity": 2.1,
		"ssao_radius": 1.4,
		"fog_enabled": true,
		"fog_color": Color(0.36, 0.38, 0.26),
		"fog_light_energy": 0.76,
		"fog_density": 0.0018,
		"fog_depth_begin": 52.0,
		"fog_depth_end": 580.0,
		"fog_aerial": 0.42,
		"sun_color": Color(0.98, 0.78, 0.48),
		"sun_energy": 0.88,
		"sun_shadow_blur": 1.30,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-14.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.74,
		"glow_strength": 0.98,
		"glow_bloom": 0.28,
		"glow_hdr_threshold": 0.96,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.18,
		"adjustment_saturation": 1.20,
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Cozy golden-amber & emerald twilight meadow: drifting warm dandelion seeds & glowing golden-lime fireflies
	ambiance.add_follow_particles({
		"name": "DandelionPollenDrift",
		"shape": "flake",
		"mesh_size": Vector3(0.12, 0.04, 0.12),
		"amount": 160,
		"lifetime": 6.0,
		"box_extents": Vector3(24.0, 10.0, 28.0),
		"offset": Vector3(0.0, 5.5, -8.0),
		"direction": Vector3(0.85, 0.18, 0.25),
		"spread": 38.0,
		"velocity_min": 0.8,
		"velocity_max": 2.0,
		"gravity": Vector3(0.20, -0.12, 0.08),
		"scale_min": 0.55,
		"scale_max": 1.25,
		"turbulence": 0.85,
		"turbulence_scale": 2.8,
		"additive": false,
		"emissive_boost": 0.85,
		"color_start": Color(0.96, 0.88, 0.62, 0.0),
		"color_mid": Color(0.98, 0.84, 0.52, 0.70),
		"color_end": Color(0.92, 0.76, 0.42, 0.0),
	})
	ambiance.add_follow_particles({
		"name": "MeadowFireflies",
		"shape": "sphere",
		"radius": 0.085,
		"amount": 165,
		"lifetime": 4.8,
		"box_extents": Vector3(18.0, 5.5, 24.0),
		"offset": Vector3(0.0, 2.8, -6.0),
		"direction": Vector3(0.0, 0.4, 0.0),
		"spread": 120.0,
		"velocity_min": 0.35,
		"velocity_max": 1.15,
		"gravity": Vector3(0.0, 0.08, 0.0),
		"scale_min": 0.55,
		"scale_max": 1.4,
		"turbulence": 1.25,
		"turbulence_scale": 2.2,
		"additive": true,
		"emissive_boost": 2.05,
		"color_start": Color(0.84, 1.0, 0.36, 0.0),
		"color_mid": Color(1.0, 0.94, 0.34, 0.96),
		"color_end": Color(0.74, 0.98, 0.28, 0.0),
	})

	# Warm golden-amber dusk rim light so the climber pops against deep forest-emerald hillside shadows
	ambiance.add_player_rim_light(Color(1.0, 0.80, 0.44), 1.55, 15.0, Vector3(-3.0, 4.2, 2.8))

	# 2. Warm pastoral amber barn-lanterns flanking the climb & opening pasture
	var lantern_ts: Array[float] = [0.03, 0.09, 0.23, 0.41, 0.59, 0.77, 0.92]
	for idx in range(lantern_ts.size()):
		var lz := Z_START - lantern_ts[idx] * total_length
		var sp := sample_spine(lz)
		var side := 1.0 if (idx % 2 == 0) else -1.0
		var lx := float(sp["x"]) + side * (path_half_width + 2.6)
		var ly := sample_surface_y(lx, lz) + 2.65
		ambiance.add_accent_light(
			Vector3(lx, ly, lz),
			Color(1.0, 0.64, 0.18),
			7.2,
			26.0,
			0.18,
			2.6,
			float(idx) * 1.15,
			0.22,
			4.2
		)

	# 3. Milestone archway warm lantern glows (5 milestones)
	var milestone_count := mini(5, _milestone_records.size())
	for i in range(milestone_count):
		var rec: Dictionary = _milestone_records[i]
		var m_pos: Vector3 = rec["pos"]
		var side := -1.0 if (i % 2 == 0) else 1.0
		var arch_light_pos := m_pos + Vector3(side * (path_half_width + 1.35), 6.2, 1.1)
		ambiance.add_accent_light(
			arch_light_pos,
			Color(1.0, 0.70, 0.24),
			8.4,
			30.0,
			0.15,
			2.1,
			float(i) * 1.4,
			0.26,
			4.4
		)

	# 4. Golden summit celebration lights crowning the Golden Hay Crown Monument & plaza
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 6.4, -16.8),
		Color(1.0, 0.78, 0.24),
		10.2,
		38.0,
		0.14,
		1.9,
		0.4,
		0.45,
		4.6
	)
	for side_i in [-1, 1]:
		var sx := float(side_i) * (path_half_width + 1.6)
		ambiance.add_accent_light(
			_summit_pos + Vector3(sx, 4.6, -5.5),
			Color(1.0, 0.72, 0.26),
			7.6,
			28.0,
			0.16,
			2.3,
			float(side_i + 2) * 1.1,
			0.30,
			4.2
		)


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.4) * 22.0 + sin(t * TAU * 0.8) * 12.0


func _eval_height_curve(t: float) -> float:
	# Strictly monotonic rolling pastoral grade: 0.0 at t=0, 1.0 at t=1.
	var base_curve := lerpf(t, pow(t, 1.15), 0.65)
	var rolling_swell := 0.015 * sin(t * TAU * 2.0) * (1.0 - t)
	return clampf(base_curve + rolling_swell, 0.0, 1.0)


func _ensure_shared_materials() -> void:
	if not _mats.is_empty():
		return
	_mats["stone_dry"] = make_mat(Color(0.56, 0.55, 0.50), 0.92, 0.02)
	_mats["stone_moss"] = make_mat(Color(0.44, 0.51, 0.40), 0.90, 0.02)
	_mats["stone_dark"] = make_mat(Color(0.38, 0.39, 0.37), 0.92, 0.04)
	_mats["wood_oak"] = make_mat(Color(0.44, 0.28, 0.15), 0.86, 0.02)
	_mats["wood_plank"] = make_mat(Color(0.56, 0.38, 0.20), 0.82, 0.02)
	_mats["wood_dark"] = make_mat(Color(0.30, 0.19, 0.10), 0.88, 0.02)
	_mats["sail_cream"] = make_mat(Color(0.95, 0.92, 0.82), 0.78, 0.0)
	_mats["thatch_gold"] = make_mat(Color(0.82, 0.68, 0.28), 0.92, 0.0)
	_mats["hay_bright"] = make_mat(Color(0.92, 0.77, 0.30), 0.88, 0.0)
	_mats["cottage_wall"] = make_mat(Color(0.93, 0.90, 0.82), 0.86, 0.0)
	_mats["window_glow"] = make_mat(Color(1.0, 0.88, 0.48), 0.30, 0.0, Color(1.0, 0.82, 0.36), 0.75)
	_mats["leaf_emerald"] = make_mat(Color(0.18, 0.56, 0.18), 0.86, 0.0)
	_mats["leaf_sunlit"] = make_mat(Color(0.30, 0.68, 0.22), 0.84, 0.0)
	_mats["leaf_deep"] = make_mat(Color(0.13, 0.42, 0.16), 0.88, 0.0)
	_mats["grass_knoll"] = make_mat(Color(0.24, 0.64, 0.20), 0.90, 0.0)
	_mats["grass_sage"] = make_mat(Color(0.30, 0.56, 0.26), 0.90, 0.0)
	_mats["flower_yellow"] = make_mat(Color(0.98, 0.86, 0.18), 0.65, 0.0, Color(0.98, 0.84, 0.14), 0.12)
	_mats["flower_pink"] = make_mat(Color(0.96, 0.44, 0.66), 0.65, 0.0, Color(0.95, 0.40, 0.62), 0.10)
	_mats["flower_violet"] = make_mat(Color(0.62, 0.40, 0.92), 0.65, 0.0, Color(0.58, 0.36, 0.88), 0.10)
	_mats["flower_white"] = make_mat(Color(0.98, 0.98, 0.94), 0.65, 0.0)
	_mats["wool_cream"] = make_mat(Color(0.97, 0.96, 0.92), 0.94, 0.0)
	_mats["wool_warm"] = make_mat(Color(0.92, 0.89, 0.83), 0.94, 0.0)
	_mats["sheep_face"] = make_mat(Color(0.17, 0.16, 0.18), 0.72, 0.05)
	_mats["sheep_nose"] = make_mat(Color(0.86, 0.56, 0.58), 0.55, 0.0)
	_mats["horn_gold"] = make_mat(Color(0.80, 0.62, 0.30), 0.48, 0.15)
	_mats["crown_gold"] = make_mat(Color(0.98, 0.82, 0.20), 0.24, 0.75, Color(1.0, 0.82, 0.22), 0.45)
	_mats["emerald_gem"] = make_mat(Color(0.18, 0.88, 0.38), 0.18, 0.30, Color(0.20, 0.92, 0.42), 0.65)
	_mats["banner_green"] = make_mat(Color(0.18, 0.64, 0.28), 0.72, 0.05)
	_mats["smoke_puff"] = make_mat(Color(0.92, 0.94, 0.96), 0.95, 0.0, Color.BLACK, 0.0, 0.78)
	_mats["badger_dark"] = make_mat(Color(0.14, 0.14, 0.16), 0.85, 0.04)
	_mats["badger_grey"] = make_mat(Color(0.36, 0.36, 0.39), 0.88, 0.02)
	_mats["badger_eye"] = make_mat(Color(1.0, 0.90, 0.16), 0.18, 0.10, Color(1.0, 0.84, 0.10), 1.8)
	_mats["toadstool_red"] = make_mat(Color(0.88, 0.14, 0.14), 0.42, 0.04, Color(0.75, 0.10, 0.10), 0.16)
	_mats["toadstool_stalk"] = make_mat(Color(0.94, 0.89, 0.78), 0.82, 0.0)
	_mats["spore_glow"] = make_mat(Color(0.98, 0.84, 0.26), 0.25, 0.0, Color(1.0, 0.82, 0.22), 1.2)
	_mats["gate_red"] = make_mat(Color(0.76, 0.18, 0.14), 0.65, 0.08)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	_ensure_shared_materials()
	var root := Node3D.new()
	root.name = "SirBaaSiphus_%d" % milestone_idx

	var wool_mat: StandardMaterial3D = _mats["wool_cream"]
	var wool_alt: StandardMaterial3D = _mats["wool_warm"]
	var dark_mat: StandardMaterial3D = _mats["sheep_face"]
	var nose_mat: StandardMaterial3D = _mats["sheep_nose"]
	var horn_mat: StandardMaterial3D = _mats["horn_gold"]
	var eye_mat: StandardMaterial3D = _mats["flower_white"]
	var crown_energy := 0.35 + 0.09 * float(milestone_idx)
	var laurel_mat := make_mat(Color(0.99, 0.83, 0.22), 0.25, 0.72, Color(1.0, 0.84, 0.24), crown_energy)

	var scarf_palette: Array[Color] = [
		Color(0.20, 0.68, 0.30),
		Color(0.86, 0.26, 0.24),
		Color(0.22, 0.48, 0.86),
		Color(0.92, 0.62, 0.16),
		Color(0.64, 0.28, 0.78),
		Color(0.98, 0.82, 0.22),
	]
	var scarf_col: Color = scarf_palette[clampi(milestone_idx - 1, 0, scarf_palette.size() - 1)]
	var scarf_mat := make_mat(scarf_col, 0.72, 0.05)

	# 1. Four tiny stubby Highland legs resting at y = 0.0
	var leg_offsets: Array[Vector3] = [
		Vector3(-0.27, 0.27, 0.30),
		Vector3(0.27, 0.27, 0.30),
		Vector3(-0.27, 0.27, -0.32),
		Vector3(0.27, 0.27, -0.32),
	]
	for lo in leg_offsets:
		add_cylinder(root, lo, 0.09, 0.11, 0.54, dark_mat)

	# 2. Super fluffy cluster-of-spheres wool body
	add_sphere(root, Vector3(0.0, 0.90, 0.0), 0.55, wool_mat, Vector3(1.08, 0.92, 1.24))
	add_sphere(root, Vector3(-0.34, 0.94, 0.10), 0.38, wool_alt)
	add_sphere(root, Vector3(0.34, 0.94, 0.10), 0.38, wool_alt)
	add_sphere(root, Vector3(0.0, 1.16, -0.10), 0.40, wool_mat)
	add_sphere(root, Vector3(0.0, 0.96, -0.66), 0.24, wool_mat) # Fluffy bobtail

	# 3. Highland neck wool puff & colorful shepherd scarf
	add_sphere(root, Vector3(0.0, 1.34, 0.38), 0.34, wool_mat)
	add_cylinder(root, Vector3(0.0, 1.30, 0.46), 0.29, 0.32, 0.15, scarf_mat, Vector3(18.0, 0.0, 0.0))

	# 4. Adorable dark snout, rosy nose, bright eyes & floppy ears facing +Z
	add_sphere(root, Vector3(0.0, 1.62, 0.64), 0.27, dark_mat, Vector3(0.96, 0.94, 1.26))
	add_sphere(root, Vector3(0.0, 1.56, 0.96), 0.075, nose_mat)
	add_sphere(root, Vector3(-0.14, 1.70, 0.84), 0.068, eye_mat)
	add_sphere(root, Vector3(0.14, 1.70, 0.84), 0.068, eye_mat)
	add_capsule(root, Vector3(-0.33, 1.60, 0.54), 0.08, 0.30, dark_mat, Vector3(10.0, 0.0, 58.0))
	add_capsule(root, Vector3(0.33, 1.60, 0.54), 0.08, 0.30, dark_mat, Vector3(10.0, 0.0, -58.0))

	# 5. Fluffy forehead wool tuft
	add_sphere(root, Vector3(0.0, 1.88, 0.58), 0.23, wool_mat, Vector3(1.15, 0.82, 1.05))

	# 6. Curled golden-tan Highland horns
	add_capsule(root, Vector3(-0.26, 1.86, 0.52), 0.065, 0.30, horn_mat, Vector3(-24.0, 0.0, 52.0))
	add_capsule(root, Vector3(-0.38, 1.75, 0.66), 0.052, 0.24, horn_mat, Vector3(62.0, 0.0, 18.0))
	add_capsule(root, Vector3(0.26, 1.86, 0.52), 0.065, 0.30, horn_mat, Vector3(-24.0, 0.0, -52.0))
	add_capsule(root, Vector3(0.38, 1.75, 0.66), 0.052, 0.24, horn_mat, Vector3(62.0, 0.0, -18.0))

	# 7. Proud golden Greek laurel wreath crown atop his head
	add_cylinder(root, Vector3(0.0, 2.02, 0.58), 0.24, 0.22, 0.09, laurel_mat)
	add_prism(root, Vector3(-0.18, 2.10, 0.72), Vector3(0.14, 0.22, 0.08), laurel_mat, Vector3(14.0, -24.0, 28.0))
	add_prism(root, Vector3(0.18, 2.10, 0.72), Vector3(0.14, 0.22, 0.08), laurel_mat, Vector3(14.0, 24.0, -28.0))

	if milestone_idx >= 6:
		add_sphere(root, Vector3(0.0, 2.22, 0.72), 0.11, _mats["emerald_gem"])

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	_ensure_shared_materials()
	var holder := Node3D.new()
	holder.name = "MilestoneLandmark_%d" % milestone_idx
	holder.position = pos
	parent.add_child(holder)

	var arch_half_span := path_half_width + 1.8

	match milestone_idx:
		1:
			# Clover Meadow: Rustic Highland stone archway gate with hanging lanterns
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.2, false, pos)
		2:
			# Windmill Ridge: Towering Highland windmill overlooking a timber-crowned stone gate
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.2, false, pos)
			var wm2_off := Vector3(-(path_half_width + 9.2), 0.0, -2.5)
			wm2_off.y = sample_surface_y(pos.x + wm2_off.x, pos.z + wm2_off.z) - pos.y - 0.55
			_build_windmill(holder, wm2_off, 1.05, 24.0)
		3:
			# Shepherd's Halfway: Cozy thatched cottage + stone archway
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.3, false, pos)
			var cot3_off := Vector3(path_half_width + 9.4, 0.0, -2.0)
			cot3_off.y = sample_surface_y(pos.x + cot3_off.x, pos.z + cot3_off.z) - pos.y - 0.55
			_build_thatched_cottage(holder, cot3_off, -22.0, 1.05)
		4:
			# Sunflower Terrace: Windmill on the right, cozy cottage on the left, grand archway
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.4, false, pos)
			var wm4_off := Vector3(path_half_width + 9.8, 0.0, -3.0)
			wm4_off.y = sample_surface_y(pos.x + wm4_off.x, pos.z + wm4_off.z) - pos.y - 0.55
			_build_windmill(holder, wm4_off, 1.12, -26.0)
			var cot4_off := Vector3(-(path_half_width + 9.4), 0.0, 1.0)
			cot4_off.y = sample_surface_y(pos.x + cot4_off.x, pos.z + cot4_off.z) - pos.y - 0.55
			_build_thatched_cottage(holder, cot4_off, 24.0, 0.95)
		_:
			# Highland Crown (Milestone 5): Grand crowned stone triumphal arch + twin banners
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span + 0.3, 8.8, true, pos)


func _populate_level_scenery(parent: Node3D) -> void:
	_ensure_shared_materials()

	var stone_dry: StandardMaterial3D = _mats["stone_dry"]
	var stone_moss: StandardMaterial3D = _mats["stone_moss"]
	var wood_oak: StandardMaterial3D = _mats["wood_oak"]
	var hay_bright: StandardMaterial3D = _mats["hay_bright"]
	var thatch_gold: StandardMaterial3D = _mats["thatch_gold"]
	var grass_knoll: StandardMaterial3D = _mats["grass_knoll"]
	var grass_sage: StandardMaterial3D = _mats["grass_sage"]
	var flower_mats: Array[StandardMaterial3D] = [
		_mats["flower_yellow"],
		_mats["flower_pink"],
		_mats["flower_violet"],
		_mats["flower_white"],
	]

	var step_z := 18.0
	var z := -12.0
	var cluster_idx := 0
	var z_end := -total_length + 10.0

	while z >= z_end:
		var sp: Dictionary = sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var hw := float(sp["half_width"])
		var slope_deg := rad_to_deg(float(sp["slope_rad"]))

		# 1. Dry-stone pasture fences flanking both sides safely outside the road (abs_ox >= hw + 2.4)
		var fence_ox := hw + 2.45
		for side_i in [-1, 1]:
			var side := float(side_i)
			var wx := cx + side * fence_ox
			var wall_y := sample_surface_y(wx, z) - 0.35
			var wall_pos := Vector3(wx, wall_y + 0.58, z)
			var wall_mat: StandardMaterial3D = stone_moss if ((cluster_idx + side_i) % 2 == 0) else stone_dry
			add_box(parent, wall_pos, Vector3(0.72, 1.45, 13.5), wall_mat, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, wall_pos + Vector3(0.0, 0.78, 0.0), Vector3(0.84, 0.22, 13.8), stone_dry, Vector3(slope_deg, 0.0, 0.0))
			# Rustic wooden pasture fence post at segment end (grounded at its own Z)
			var post_z := z - 7.4
			var post_y := sample_surface_y(wx, post_z) - 0.25
			add_cylinder(parent, Vector3(wx, post_y + 0.82, post_z), 0.16, 0.18, 1.75, wood_oak)

		# 2. Colorful wildflower meadow tufts along both verges (every tuft grounded individually)
		for side_i in [-1, 1]:
			var side := float(side_i)
			var fl_ox := hw + 3.4 + float((cluster_idx * 7 + (side_i + 1)) % 3) * 1.15
			var fl_z := z + side * 3.2
			var f_mat: StandardMaterial3D = flower_mats[(cluster_idx + (1 if side_i > 0 else 0)) % flower_mats.size()]
			var f_mat2: StandardMaterial3D = flower_mats[(cluster_idx + 2) % flower_mats.size()]
			var fx1 := cx + side * fl_ox
			var fx2 := cx + side * (fl_ox + 0.75)
			var fx3 := cx + side * (fl_ox - 0.45)
			add_sphere(parent, Vector3(fx1, sample_surface_y(fx1, fl_z) + 0.14, fl_z), 0.34, f_mat, Vector3(1.15, 0.65, 1.15))
			add_sphere(parent, Vector3(fx2, sample_surface_y(fx2, fl_z - 0.9) + 0.10, fl_z - 0.9), 0.26, f_mat2, Vector3(1.1, 0.65, 1.1))
			add_sphere(parent, Vector3(fx3, sample_surface_y(fx3, fl_z + 1.1) + 0.12, fl_z + 1.1), 0.28, f_mat, Vector3(1.0, 0.6, 1.0))

		# 3. Stacked round hay bales on alternating sunlit meadow terraces
		if cluster_idx % 2 == 0:
			var bale_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			var bale_ox := hw + 5.6 + float(cluster_idx % 3) * 1.1
			var b1x := cx + bale_side * bale_ox
			var b1z := z - 2.5
			var b1y := sample_surface_y(b1x, b1z)
			var b2x := b1x + bale_side * 1.65
			var b2z := b1z + 0.95
			var b2y := sample_surface_y(b2x, b2z)
			var yaw := 18.0 * bale_side + float(cluster_idx % 5) * 9.0
			add_cylinder(parent, Vector3(b1x, b1y + 0.68, b1z), 0.85, 0.85, 1.65, hay_bright, Vector3(90.0, yaw, 0.0))
			add_cylinder(parent, Vector3(b2x, b2y + 0.66, b2z), 0.82, 0.82, 1.60, thatch_gold, Vector3(90.0, yaw + 16.0, 0.0))
			if cluster_idx % 4 == 0:
				add_cylinder(parent, Vector3(b1x + bale_side * 0.78, maxf(b1y, b2y) + 1.92, b1z + 0.45), 0.80, 0.80, 1.58, hay_bright, Vector3(90.0, yaw - 10.0, 0.0))

		# 4. Leafy oak trees dotting the rolling emerald hills
		var tree_side := -1.0 if (cluster_idx % 2 == 0) else 1.0
		var tree_ox := hw + 8.6 + float((cluster_idx * 5) % 4) * 3.1
		var tree_x := cx + tree_side * tree_ox
		var tree_z := z + 2.0
		var tree_y := sample_surface_y(tree_x, tree_z) - 0.35
		var tree_scale := 0.92 + float(cluster_idx % 4) * 0.16
		_build_oak_tree(parent, Vector3(tree_x, tree_y, tree_z), tree_scale, cluster_idx)

		# Secondary distant oak on opposite ridge every 3 clusters
		if cluster_idx % 3 == 1:
			var opp_ox := hw + 15.5 + float(cluster_idx % 3) * 3.2
			var opp_x := cx - tree_side * opp_ox
			var opp_z := z - 4.0
			var opp_y := sample_surface_y(opp_x, opp_z) - 0.35
			_build_oak_tree(parent, Vector3(opp_x, opp_y, opp_z), 1.18, cluster_idx + 1)

		# 5. Extra fluffy grazing sheep scattered peacefully across the green hills
		if cluster_idx % 2 == 1:
			var sheep_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			var sheep_ox := hw + 4.9 + float(cluster_idx % 4) * 2.2
			var sheep_x := cx + sheep_side * sheep_ox
			var sheep_z := z + 1.5
			var sheep_y := sample_surface_y(sheep_x, sheep_z) - 0.08
			var sheep_yaw := float((cluster_idx * 53) % 360)
			_build_grazing_sheep(parent, Vector3(sheep_x, sheep_y, sheep_z), sheep_yaw, 0.95)
			if cluster_idx % 4 == 3:
				var sheep2_x := cx + sheep_side * (sheep_ox + 2.8)
				var sheep2_z := z - 2.6
				var sheep2_y := sample_surface_y(sheep2_x, sheep2_z) - 0.08
				_build_grazing_sheep(parent, Vector3(sheep2_x, sheep2_y, sheep2_z), sheep_yaw + 115.0, 0.78)

		# 6. Wooden windmills & rolling emerald vista knolls on scenic ridges
		if cluster_idx > 0 and cluster_idx % 5 == 2:
			var wm_side := 1.0 if (int(float(cluster_idx) / 5.0) % 2 == 0) else -1.0
			var wm_ox := hw + 20.5 + float(cluster_idx % 3) * 2.5
			var wm_x := cx + wm_side * wm_ox
			var wm_ground_y := sample_surface_y(wm_x, z)
			# Rolling Windows-XP-Bliss green hilltop mound grounded into the ridge
			add_sphere(parent, Vector3(wm_x, wm_ground_y - 2.0, z), 9.2, grass_knoll, Vector3(1.35, 0.68, 1.45))
			_build_windmill(parent, Vector3(wm_x, wm_ground_y + 3.55, z), 1.15, -wm_side * 34.0)

		# Distant rolling emerald valley mounds for lush horizon depth
		if cluster_idx % 4 == 0:
			var hill_side := -1.0 if ((cluster_idx >> 2) % 2 == 0) else 1.0
			var hill_ox := hw + 32.0
			var hill_x := cx + hill_side * hill_ox
			var hill_y := sample_surface_y(hill_x, z) - 3.5
			var hill_mat: StandardMaterial3D = grass_knoll if (cluster_idx % 8 == 0) else grass_sage
			add_sphere(parent, Vector3(hill_x, hill_y, z), 15.0, hill_mat, Vector3(1.5, 0.62, 1.8))

		z -= step_z
		cluster_idx += 1

	# Dense grounded Highland rocks & emerald grass tufts across the entire 550m knoll
	scatter_grounded_details(parent, {
		"seed": 303,
		"rock_count": 160,
		"tuft_count": 240,
		"rock_color": Color(0.48, 0.46, 0.42),
		"tuft_color": Color(0.24, 0.56, 0.18),
	})

	# 7. Grand Summit Golden-Hay Crown Monument behind the Summit Victory Arch!
	_build_golden_hay_crown_monument(parent, _summit_pos + Vector3(0.0, 0.0, -16.8))

	# Celebratory summit sheep on the plaza edges & grounded oak grove flanking the Summit Plaza
	var summit_tree_x := path_half_width + 8.0
	var st_z := _summit_pos.z - 6.5
	var st_lx := _summit_pos.x - summit_tree_x
	var st_rx := _summit_pos.x + summit_tree_x
	_build_oak_tree(parent, Vector3(st_lx, sample_surface_y(st_lx, st_z) - 0.5, st_z), 1.25, 0)
	_build_oak_tree(parent, Vector3(st_rx, sample_surface_y(st_rx, st_z) - 0.5, st_z), 1.25, 1)
	var summit_sheep_x := path_half_width + 1.8
	_build_grazing_sheep(parent, _summit_pos + Vector3(-summit_sheep_x, 0.0, -10.0), 42.0, 1.0)
	_build_grazing_sheep(parent, _summit_pos + Vector3(summit_sheep_x, 0.0, -10.5), -38.0, 1.0)


func _populate_level_hazards(_parent: Node3D) -> void:
	_ensure_shared_materials()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3501
	var max_x := maxf(1.5, path_half_width - 1.3)
	var z_min := Z_START - 0.94 * total_length
	var z_max := Z_START - 0.045 * total_length
	var used_obs_zs: Array[float] = []
	var upper_obs_anchors: Array[Vector2] = []

	var place_spaced_obs_z := func(raw_z: float) -> float:
		var candidate := clampf(raw_z, z_min, z_max)
		for shift in [0.0, -6.8, 6.8, -13.6, 13.6, -20.4, 20.4, -27.2, 27.2]:
			var test_z := clampf(candidate + shift, z_min, z_max)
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

	# 1. 18 Rabid Highland Badgers (custom biters that chase, latch & spray red liquid)
	var badger_ts: Array[float] = progressive_ts(18, 0.05, 0.94, 1.65, 3101)
	for i in range(badger_ts.size()):
		var bz := clampf(Z_START - badger_ts[i] * total_length, z_min, z_max)
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.28, 1.0) * max_x
		spawn_themed_biter(bz, x_off, _create_badger_visual(i), {
			"name": "Rabid Highland Badger",
			"patrol_radius": 3.8,
			"move_speed": 4.0,
			"detect_radius": 7.8,
			"latch_duration": 1.8,
			"tug_force": 36.0,
			"cooldown": 2.6,
		})

	# 2. 9 Charging Highland Rams (woolly horned patrol guardians that headbutt the player)
	var ram_ts: Array[float] = progressive_ts(9, 0.16, 0.94, 1.85, 3201)
	for i in range(ram_ts.size()):
		var rz := clampf(Z_START - ram_ts[i] * total_length, z_min, z_max)
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.18, 0.68) * max_x
		spawn_themed_patrol(rz, x_off, _create_charging_ram_visual(i), {
			"name": "Charging Highland Ram",
			"patrol_radius": 4.4,
			"move_speed": 3.2,
			"knockback_impulse": 21.0,
			"hit_radius": 1.5,
			"cooldown": 2.4,
		})

	# 3. 11 Swinging Windmill / Farm-Gate Sweepers (SWEEPER_BAR, kind = 0)
	var sweeper_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 3301)
	for i in range(sweeper_ts.size()):
		var sz := float(place_spaced_obs_z.call(Z_START - sweeper_ts[i] * total_length))
		var x_off: float = rng.randf_range(-0.32, 0.32) * max_x
		spawn_themed_obstacle(sz, x_off, _create_farm_gate_sweeper_visual(i), {
			"kind": 0,
			"speed": 1.75 + float(i % 3) * 0.14,
			"knock_impulse": 18.0,
			"zone_radius": 3.0,
		})
		if difficulty_at_z(sz) > 0.6:
			upper_obs_anchors.append(Vector2(sz, x_off))

	# 4. 11 Bouncing Giant Toadstools (GEYSER_BOUNCE, kind = 2)
	var shroom_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 3401)
	for i in range(shroom_ts.size()):
		var tz := float(place_spaced_obs_z.call(Z_START - shroom_ts[i] * total_length))
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.22, 0.95) * max_x
		spawn_themed_obstacle(tz, x_off, _create_toadstool_visual(i), {
			"kind": 2,
			"burst_interval": 3.0 + float(i % 3) * 0.25,
			"knock_impulse": 22.0,
			"zone_radius": 2.6,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obs_anchors.append(Vector2(tz, x_off))

	# 5. Pair 4 extra Rabid Highland Badgers near upper obstacles (t > 0.6)
	var pair_count := mini(4, upper_obs_anchors.size())
	for p_idx in range(pair_count):
		var anchor_idx := int((float(p_idx) + 0.5) * float(upper_obs_anchors.size()) / float(pair_count))
		var anchor: Vector2 = upper_obs_anchors[clampi(anchor_idx, 0, upper_obs_anchors.size() - 1)]
		var flank_side: float = (-signf(anchor.y) if absf(anchor.y) > 0.8 else (1.0 if p_idx % 2 == 0 else -1.0))
		var bz := clampf(anchor.x + 3.4, z_min, z_max)
		var bx := flank_side * rng.randf_range(0.45, 0.95) * max_x
		spawn_themed_biter(bz, bx, _create_badger_visual(100 + p_idx), {
			"name": "Rabid Highland Badger",
			"patrol_radius": 3.5,
			"move_speed": 4.1,
			"detect_radius": 7.8,
			"latch_duration": 1.8,
			"tug_force": 36.0,
			"cooldown": 2.6,
		})


func _create_badger_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "RabidBadger_%d" % idx
	var dark_m: StandardMaterial3D = _mats["badger_dark"]
	var grey_m: StandardMaterial3D = _mats["badger_grey"]
	var white_m: StandardMaterial3D = _mats["wool_cream"]
	var eye_m: StandardMaterial3D = _mats["badger_eye"]
	var nose_m: StandardMaterial3D = _mats["sheep_nose"]

	# Four stubby clawed paws grounded at y = 0
	for lo in [
		Vector3(-0.22, 0.12, 0.26), Vector3(0.22, 0.12, 0.26),
		Vector3(-0.22, 0.12, -0.26), Vector3(0.22, 0.12, -0.26),
	]:
		add_cylinder(root, lo, 0.07, 0.08, 0.24, dark_m)

	# Low bristly badger body + bold white dorsal stripe
	add_sphere(root, Vector3(0.0, 0.36, 0.0), 0.34, grey_m, Vector3(1.05, 0.78, 1.55))
	add_box(root, Vector3(0.0, 0.56, -0.02), Vector3(0.14, 0.14, 0.86), white_m)
	add_sphere(root, Vector3(0.0, 0.34, -0.56), 0.14, dark_m, Vector3(0.85, 0.75, 1.35))

	# Striped badger head facing +Z with sharp snout, fangs & glowing yellow eyes
	add_sphere(root, Vector3(0.0, 0.44, 0.54), 0.22, white_m, Vector3(0.95, 0.85, 1.15))
	add_box(root, Vector3(-0.12, 0.48, 0.58), Vector3(0.09, 0.11, 0.38), dark_m)
	add_box(root, Vector3(0.12, 0.48, 0.58), Vector3(0.09, 0.11, 0.38), dark_m)
	add_prism(root, Vector3(0.0, 0.40, 0.82), Vector3(0.18, 0.28, 0.22), dark_m, Vector3(92.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.42, 0.96), 0.055, nose_m)
	add_sphere(root, Vector3(-0.11, 0.50, 0.70), 0.055, eye_m)
	add_sphere(root, Vector3(0.11, 0.50, 0.70), 0.055, eye_m)
	# Snapping white fangs & perky ears
	add_prism(root, Vector3(-0.06, 0.30, 0.82), Vector3(0.05, 0.11, 0.05), white_m, Vector3(180.0, 0.0, 0.0))
	add_prism(root, Vector3(0.06, 0.30, 0.82), Vector3(0.05, 0.11, 0.05), white_m, Vector3(180.0, 0.0, 0.0))
	add_sphere(root, Vector3(-0.16, 0.62, 0.46), 0.075, dark_m)
	add_sphere(root, Vector3(0.16, 0.62, 0.46), 0.075, dark_m)
	return root


func _create_charging_ram_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ChargingHighlandRam_%d" % idx
	var wool_m: StandardMaterial3D = _mats["wool_cream"]
	var wool_alt: StandardMaterial3D = _mats["wool_warm"]
	var dark_m: StandardMaterial3D = _mats["sheep_face"]
	var horn_m: StandardMaterial3D = _mats["horn_gold"]
	var gold_m: StandardMaterial3D = _mats["crown_gold"]
	var eye_m: StandardMaterial3D = _mats["badger_eye"]

	# Sturdy Highland ram legs grounded at y = 0
	for lo in [
		Vector3(-0.34, 0.34, 0.44), Vector3(0.34, 0.34, 0.44),
		Vector3(-0.34, 0.34, -0.44), Vector3(0.34, 0.34, -0.44),
	]:
		add_cylinder(root, lo, 0.10, 0.12, 0.68, dark_m)

	# Heavy woolly ram torso
	add_sphere(root, Vector3(0.0, 1.06, 0.0), 0.66, wool_m, Vector3(1.08, 0.94, 1.38))
	add_sphere(root, Vector3(-0.42, 1.08, 0.16), 0.44, wool_alt)
	add_sphere(root, Vector3(0.42, 1.08, 0.16), 0.44, wool_alt)
	add_sphere(root, Vector3(0.0, 1.34, 0.24), 0.46, wool_m)
	add_sphere(root, Vector3(0.0, 1.08, -0.84), 0.26, wool_alt)

	# Lowered charging head facing +Z with glowing eyes, golden nose ring & massive curved horns
	add_sphere(root, Vector3(0.0, 1.24, 0.98), 0.34, dark_m, Vector3(0.95, 0.92, 1.32))
	add_sphere(root, Vector3(-0.17, 1.34, 1.24), 0.075, eye_m)
	add_sphere(root, Vector3(0.17, 1.34, 1.24), 0.075, eye_m)
	add_cylinder(root, Vector3(0.0, 1.12, 1.36), 0.10, 0.10, 0.05, gold_m, Vector3(90.0, 0.0, 0.0))
	for side_i in [-1, 1]:
		var s := float(side_i)
		add_capsule(root, Vector3(s * 0.36, 1.50, 0.92), 0.11, 0.46, horn_m, Vector3(-28.0, 0.0, -s * 54.0))
		add_capsule(root, Vector3(s * 0.56, 1.34, 1.14), 0.09, 0.40, horn_m, Vector3(68.0, 0.0, -s * 18.0))
		add_prism(root, Vector3(s * 0.54, 1.26, 1.36), Vector3(0.16, 0.26, 0.16), gold_m, Vector3(88.0, s * 14.0, 0.0))
	return root


func _create_farm_gate_sweeper_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "FarmGateSweeper_%d" % idx
	var stone_m: StandardMaterial3D = _mats["stone_moss"]
	var wood_m: StandardMaterial3D = _mats["wood_oak"]
	var plank_m: StandardMaterial3D = _mats["wood_plank"]
	var sail_m: StandardMaterial3D = _mats["sail_cream"]
	var red_m: StandardMaterial3D = _mats["gate_red"]

	# Grounded stone-and-timber central pivot post
	add_cylinder(root, Vector3(0.0, 0.35, 0.0), 0.44, 0.56, 1.3, stone_m)
	add_cylinder(root, Vector3(0.0, 1.25, 0.0), 0.26, 0.30, 1.5, wood_m)
	add_sphere(root, Vector3(0.0, 2.05, 0.0), 0.32, red_m)

	# Twin oscillating windmill-sail / farm-gate sweeper arms spanning across the pasture trail
	add_box(root, Vector3(0.0, 1.05, 0.0), Vector3(6.6, 0.24, 0.24), wood_m)
	add_box(root, Vector3(0.0, 1.48, 0.0), Vector3(6.4, 0.18, 0.18), plank_m)
	for side_i in [-1, 1]:
		var sx := float(side_i)
		add_box(root, Vector3(sx * 1.95, 1.26, 0.12), Vector3(2.4, 0.78, 0.08), sail_m)
		add_box(root, Vector3(sx * 3.15, 1.26, 0.0), Vector3(0.36, 0.86, 0.28), red_m)
	return root


func _create_toadstool_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "GiantToadstool_%d" % idx
	var stalk_m: StandardMaterial3D = _mats["toadstool_stalk"]
	var cap_m: StandardMaterial3D = _mats["toadstool_red"]
	var spot_m: StandardMaterial3D = _mats["wool_cream"]
	var glow_m: StandardMaterial3D = _mats["spore_glow"]

	# Thick springy mushroom stalk grounded below y = 0
	add_cylinder(root, Vector3(0.0, 0.42, 0.0), 0.52, 0.68, 1.35, stalk_m)
	# Glowing golden spore gills ring
	add_cylinder(root, Vector3(0.0, 1.02, 0.0), 1.32, 0.62, 0.24, glow_m)
	# Oversized bouncy crimson toadstool cap
	add_sphere(root, Vector3(0.0, 1.22, 0.0), 1.52, cap_m, Vector3(1.12, 0.54, 1.12))
	# Classic white polka-dot toadstool spots
	for spot_pos in [
		Vector3(0.0, 1.98, 0.0),
		Vector3(0.82, 1.72, 0.45),
		Vector3(-0.78, 1.70, 0.52),
		Vector3(0.65, 1.68, -0.72),
		Vector3(-0.72, 1.72, -0.62),
	]:
		add_sphere(root, spot_pos, 0.24, spot_m, Vector3(1.1, 0.55, 1.1))
	return root


func _build_stone_archway(parent: Node3D, pos: Vector3, half_span: float, clear_h: float, crowned: bool, world_origin: Vector3 = Vector3.ZERO) -> void:
	var arch := Node3D.new()
	arch.position = pos
	parent.add_child(arch)

	var stone_dry: StandardMaterial3D = _mats["stone_dry"]
	var stone_moss: StandardMaterial3D = _mats["stone_moss"]
	var wood_oak: StandardMaterial3D = _mats["wood_oak"]
	var crown_gold: StandardMaterial3D = _mats["crown_gold"]
	var banner_green: StandardMaterial3D = _mats["banner_green"]
	var window_glow: StandardMaterial3D = _mats["window_glow"]

	var pillar_h := clear_h + 0.6
	for side_i in [-1, 1]:
		var side := float(side_i)
		var px := side * half_span
		var foot_dy := sample_surface_y(world_origin.x + px, world_origin.z) - world_origin.y
		var buttress_dy := sample_surface_y(world_origin.x + px + side * 1.15, world_origin.z) - world_origin.y
		var deep_base := minf(foot_dy, buttress_dy) - 1.4
		var plinth_h := maxf(1.5, 1.5 - deep_base)
		# Deep grounded plinth + main mossy masonry column + capital
		add_box(arch, Vector3(px, deep_base + plinth_h * 0.5, 0.0), Vector3(2.2, plinth_h, 2.2), stone_moss)
		add_box(arch, Vector3(px, pillar_h * 0.5, 0.0), Vector3(1.65, pillar_h, 1.65), stone_dry)
		add_box(arch, Vector3(px, pillar_h + 0.35, 0.0), Vector3(2.15, 0.7, 2.15), stone_moss)
		# Decorative outer stone buttress anchored into slope & glowing highland lantern
		var but_h := 3.6 - deep_base
		add_box(arch, Vector3(px + side * 1.15, deep_base + but_h * 0.5, 0.0), Vector3(0.95, but_h, 1.4), stone_moss)
		add_box(arch, Vector3(px - side * 0.35, clear_h - 1.2, 1.05), Vector3(0.45, 0.62, 0.45), window_glow)
		# Hanging emerald highland pennant on outer face
		add_box(arch, Vector3(px + side * 0.95, pillar_h - 1.8, 0.0), Vector3(0.14, 2.6, 1.15), banner_green)

	# Overhead rustic stone arch beam & keystone (clear_h >= 8.2m so road is 100% open)
	var span_w := half_span * 2.0 + 2.4
	add_box(arch, Vector3(0.0, clear_h + 0.75, 0.0), Vector3(span_w, 1.15, 1.75), stone_dry)
	add_box(arch, Vector3(0.0, clear_h + 1.48, 0.0), Vector3(span_w + 0.6, 0.42, 2.05), stone_moss)
	add_box(arch, Vector3(0.0, clear_h + 1.10, 0.0), Vector3(1.8, 1.55, 2.15), stone_moss) # Keystone
	add_box(arch, Vector3(0.0, clear_h + 0.25, 0.92), Vector3(span_w - 2.6, 0.32, 0.26), wood_oak)

	if crowned:
		# Golden highland crown crest atop the Milestone 5 triumphal arch
		add_cylinder(arch, Vector3(0.0, clear_h + 2.45, 0.0), 1.45, 1.15, 1.2, crown_gold)
		for idx in range(5):
			var ang := float(idx) * (TAU / 5.0)
			add_prism(
				arch,
				Vector3(cos(ang) * 1.25, clear_h + 3.45, sin(ang) * 1.25),
				Vector3(0.65, 1.0, 0.45),
				crown_gold,
				Vector3(0.0, -rad_to_deg(ang), 0.0)
			)


func _build_windmill(parent: Node3D, pos: Vector3, scale_f: float, yaw_deg: float) -> void:
	var wm := Node3D.new()
	wm.position = pos
	wm.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	wm.scale = Vector3.ONE * scale_f
	parent.add_child(wm)

	var stone_dry: StandardMaterial3D = _mats["stone_dry"]
	var wood_oak: StandardMaterial3D = _mats["wood_oak"]
	var wood_plank: StandardMaterial3D = _mats["wood_plank"]
	var wood_dark: StandardMaterial3D = _mats["wood_dark"]
	var sail_cream: StandardMaterial3D = _mats["sail_cream"]
	var window_glow: StandardMaterial3D = _mats["window_glow"]

	# Deep stone foundation skirt (prevents floating on sloped meadows) & tapered timber tower
	add_cylinder(wm, Vector3(0.0, 0.6, 0.0), 2.55, 3.35, 6.0, stone_dry)
	add_cylinder(wm, Vector3(0.0, 6.8, 0.0), 1.65, 2.52, 6.8, wood_plank)
	# Conical wooden shingle cap
	add_cylinder(wm, Vector3(0.0, 11.4, 0.0), 0.12, 2.05, 2.6, wood_dark)
	# Warm glowing cottage-style door & window
	add_box(wm, Vector3(0.0, 1.3, 2.85), Vector3(1.15, 2.1, 0.35), wood_oak)
	add_box(wm, Vector3(0.0, 5.4, 2.25), Vector3(0.85, 1.05, 0.32), window_glow)

	# Rotor hub + 4 massive Dutch/Highland timber & cream-canvas sails
	var hub_pos := Vector3(0.0, 9.6, 2.15)
	add_cylinder(wm, hub_pos, 0.42, 0.42, 0.9, wood_dark, Vector3(90.0, 0.0, 0.0))
	for i in range(4):
		var deg := 22.0 + float(i) * 90.0
		var rad := deg_to_rad(deg)
		var dir_x := cos(rad)
		var dir_y := sin(rad)
		var arm_center := hub_pos + Vector3(dir_x * 3.1, dir_y * 3.1, 0.32)
		add_box(wm, arm_center, Vector3(6.2, 0.28, 0.22), wood_oak, Vector3(0.0, 0.0, deg))
		var sail_center := hub_pos + Vector3(dir_x * 3.55 - dir_y * 0.52, dir_y * 3.55 + dir_x * 0.52, 0.38)
		add_box(wm, sail_center, Vector3(4.6, 1.12, 0.10), sail_cream, Vector3(0.0, 0.0, deg))


func _build_thatched_cottage(parent: Node3D, pos: Vector3, yaw_deg: float, scale_f: float) -> void:
	var cot := Node3D.new()
	cot.position = pos
	cot.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	cot.scale = Vector3.ONE * scale_f
	parent.add_child(cot)

	var stone_dry: StandardMaterial3D = _mats["stone_dry"]
	var wall_mat: StandardMaterial3D = _mats["cottage_wall"]
	var thatch_mat: StandardMaterial3D = _mats["thatch_gold"]
	var wood_oak: StandardMaterial3D = _mats["wood_oak"]
	var window_glow: StandardMaterial3D = _mats["window_glow"]
	var smoke_puff: StandardMaterial3D = _mats["smoke_puff"]

	# Deep stone foundation skirt + whitewashed walls
	add_box(cot, Vector3(0.0, -0.65, 0.0), Vector3(6.6, 3.5, 5.4), stone_dry)
	add_box(cot, Vector3(0.0, 2.35, 0.0), Vector3(6.0, 2.7, 4.8), wall_mat)
	# Thick golden thatched prism roof
	add_prism(cot, Vector3(0.0, 5.05, 0.0), Vector3(6.8, 2.85, 5.6), thatch_mat)
	# Cozy wooden door + warm sunlit cottage windows
	add_box(cot, Vector3(0.0, 1.75, 2.45), Vector3(1.15, 2.1, 0.24), wood_oak)
	add_box(cot, Vector3(-1.85, 2.35, 2.44), Vector3(1.05, 0.95, 0.20), window_glow)
	add_box(cot, Vector3(1.85, 2.35, 2.44), Vector3(1.05, 0.95, 0.20), window_glow)
	# Stone chimney & rising cozy smoke puffs
	add_box(cot, Vector3(2.1, 5.8, -0.9), Vector3(0.95, 2.8, 0.95), stone_dry)
	add_sphere(cot, Vector3(2.15, 7.65, -0.9), 0.52, smoke_puff)
	add_sphere(cot, Vector3(2.45, 8.55, -0.7), 0.68, smoke_puff)


func _build_oak_tree(parent: Node3D, pos: Vector3, scale_f: float, variant: int) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	parent.add_child(tree)

	var wood_oak: StandardMaterial3D = _mats["wood_oak"]
	var leaf_main: StandardMaterial3D = _mats["leaf_emerald"] if (variant % 2 == 0) else _mats["leaf_sunlit"]
	var leaf_accent: StandardMaterial3D = _mats["leaf_deep"] if (variant % 2 == 0) else _mats["leaf_emerald"]

	add_cylinder(tree, Vector3(0.0, 1.75, 0.0), 0.34, 0.64, 5.1, wood_oak)
	add_sphere(tree, Vector3(0.0, 5.1, 0.0), 2.35, leaf_main, Vector3(1.12, 0.92, 1.12))
	add_sphere(tree, Vector3(-1.35, 4.5, 0.75), 1.55, leaf_accent)
	add_sphere(tree, Vector3(1.40, 4.6, -0.65), 1.62, leaf_accent)
	add_sphere(tree, Vector3(0.15, 6.4, 0.20), 1.45, leaf_main)


func _build_grazing_sheep(parent: Node3D, pos: Vector3, yaw_deg: float, scale_f: float) -> void:
	var sheep := Node3D.new()
	sheep.position = pos
	sheep.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	sheep.scale = Vector3.ONE * scale_f
	parent.add_child(sheep)

	var wool_mat: StandardMaterial3D = _mats["wool_cream"]
	var dark_mat: StandardMaterial3D = _mats["sheep_face"]

	# Compact 6-primitive pastoral grazing sheep
	add_cylinder(sheep, Vector3(-0.22, 0.24, 0.26), 0.07, 0.08, 0.48, dark_mat)
	add_cylinder(sheep, Vector3(0.22, 0.24, 0.26), 0.07, 0.08, 0.48, dark_mat)
	add_cylinder(sheep, Vector3(-0.22, 0.24, -0.26), 0.07, 0.08, 0.48, dark_mat)
	add_cylinder(sheep, Vector3(0.22, 0.24, -0.26), 0.07, 0.08, 0.48, dark_mat)
	add_sphere(sheep, Vector3(0.0, 0.74, 0.0), 0.46, wool_mat, Vector3(1.02, 0.88, 1.32))
	add_sphere(sheep, Vector3(0.0, 0.70, 0.64), 0.23, dark_mat, Vector3(0.95, 0.90, 1.20))


func _build_golden_hay_crown_monument(parent: Node3D, pos: Vector3) -> void:
	var mon := Node3D.new()
	mon.name = "GoldenHayCrownMonument"
	mon.position = pos
	parent.add_child(mon)

	var stone_dry: StandardMaterial3D = _mats["stone_dry"]
	var stone_moss: StandardMaterial3D = _mats["stone_moss"]
	var hay_bright: StandardMaterial3D = _mats["hay_bright"]
	var crown_gold: StandardMaterial3D = _mats["crown_gold"]
	var emerald_gem: StandardMaterial3D = _mats["emerald_gem"]

	# Tiered highland stone dais
	add_cylinder(mon, Vector3(0.0, 0.65, 0.0), 4.6, 5.2, 1.3, stone_moss)
	add_cylinder(mon, Vector3(0.0, 1.85, 0.0), 3.4, 4.1, 1.2, stone_dry)

	# Colossal woven golden-hay crown centerpiece
	add_cylinder(mon, Vector3(0.0, 3.65, 0.0), 3.15, 2.55, 2.5, hay_bright)
	add_cylinder(mon, Vector3(0.0, 3.65, 0.0), 3.25, 2.68, 0.48, crown_gold)
	add_cylinder(mon, Vector3(0.0, 4.90, 0.0), 3.30, 3.15, 0.42, crown_gold)

	# 8 radiant crown spires & glowing emerald gems around the rim
	for idx in range(8):
		var ang := float(idx) * (TAU / 8.0)
		var rx := cos(ang) * 2.95
		var rz := sin(ang) * 2.95
		add_prism(
			mon,
			Vector3(rx, 6.25, rz),
			Vector3(1.15, 2.35, 0.65),
			crown_gold,
			Vector3(0.0, -rad_to_deg(ang), 0.0)
		)
		add_sphere(mon, Vector3(cos(ang) * 3.10, 7.55, sin(ang) * 3.10), 0.34, emerald_gem)

	# Central giant golden sunburst orb rising from the crown
	add_sphere(mon, Vector3(0.0, 6.0, 0.0), 1.45, crown_gold)
