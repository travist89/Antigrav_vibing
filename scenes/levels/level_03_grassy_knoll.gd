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
		"path_color": Color(0.65, 0.56, 0.43),
		"path_stripe_color": Color(0.46, 0.76, 0.30),
		"shoulder_color": Color(0.45, 0.50, 0.42),
		"slope_color": Color(0.24, 0.68, 0.20),
		"cliff_color": Color(0.22, 0.48, 0.25),
		"pad_color": Color(0.60, 0.55, 0.46),
		"summit_accent": Color(0.96, 0.78, 0.22),
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"guard_curb_height": 0.36,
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
		"sky_top": Color(0.13, 0.50, 0.95),
		"sky_horizon": Color(0.64, 0.86, 0.99),
		"ground_bottom": Color(0.16, 0.42, 0.16),
		"ground_horizon": Color(0.46, 0.74, 0.38),
		"sky_energy": 1.08,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.26,
		"cloud_drift_speed": 0.0038,
		"cloud_lit_color": Color(1.0, 0.97, 0.89),
		"cloud_shadow_color": Color(0.36, 0.44, 0.56),
		"cloud_silver_lining": 0.92,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 32.0,
		"sun_disc_color": Color(1.0, 0.95, 0.82),
		"sun_disc_intensity": 2.6,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.78, 0.88, 0.94),
		"horizon_haze_strength": 0.20,
		"ground_mist_color": Color(0.72, 0.84, 0.76),
		"ambient_sky_contrib": 0.84,
		"ambient_color": Color(0.72, 0.84, 0.76),
		"ambient_energy": 0.74,
		"fog_enabled": true,
		"fog_color": Color(0.76, 0.89, 0.95),
		"fog_density": 0.0014,
		"fog_depth_begin": 65.0,
		"fog_depth_end": 680.0,
		"fog_aerial": 0.42,
		"sun_color": Color(1.0, 0.94, 0.78),
		"sun_energy": 1.52,
		"sun_rot_deg": Vector3(-34.0, 28.0, 0.0),
		"glow_intensity": 0.48,
		"glow_bloom": 0.14,
	})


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
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.2, false)
		2:
			# Windmill Ridge: Towering Highland windmill overlooking a timber-crowned stone gate
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.2, false)
			_build_windmill(holder, Vector3(-(path_half_width + 9.2), -2.4, -2.5), 1.05, 24.0)
		3:
			# Shepherd's Halfway: Cozy thatched cottage + stone archway
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.3, false)
			_build_thatched_cottage(holder, Vector3(path_half_width + 9.4, -2.2, -2.0), -22.0, 1.05)
		4:
			# Sunflower Terrace: Windmill on the right, cozy cottage on the left, grand archway
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span, 8.4, false)
			_build_windmill(holder, Vector3(path_half_width + 9.8, -2.5, -3.0), 1.12, -26.0)
			_build_thatched_cottage(holder, Vector3(-(path_half_width + 9.4), -2.3, 1.0), 24.0, 0.95)
		_:
			# Highland Crown (Milestone 5): Grand crowned stone triumphal arch + twin banners
			_build_stone_archway(holder, Vector3.ZERO, arch_half_span + 0.3, 8.8, true)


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
		var fence_y := cy + _estimate_slope_y(fence_ox)
		for side_i in [-1, 1]:
			var side := float(side_i)
			var wall_pos := Vector3(cx + side * fence_ox, fence_y + 0.48, z)
			var wall_mat: StandardMaterial3D = stone_moss if ((cluster_idx + side_i) % 2 == 0) else stone_dry
			add_box(parent, wall_pos, Vector3(0.68, 1.05, 13.5), wall_mat, Vector3(slope_deg, 0.0, 0.0))
			add_box(parent, wall_pos + Vector3(0.0, 0.58, 0.0), Vector3(0.82, 0.22, 13.8), stone_dry, Vector3(slope_deg, 0.0, 0.0))
			# Rustic wooden pasture fence post at segment end
			add_cylinder(parent, Vector3(cx + side * fence_ox, fence_y + 0.78, z - 7.4), 0.16, 0.18, 1.65, wood_oak)

		# 2. Colorful wildflower meadow tufts along both verges
		for side_i in [-1, 1]:
			var side := float(side_i)
			var fl_ox := hw + 3.4 + float((cluster_idx * 7 + (side_i + 1)) % 3) * 1.15
			var fl_z := z + side * 3.2
			var fl_y := cy + _estimate_slope_y(fl_ox)
			var f_mat: StandardMaterial3D = flower_mats[(cluster_idx + (1 if side_i > 0 else 0)) % flower_mats.size()]
			var f_mat2: StandardMaterial3D = flower_mats[(cluster_idx + 2) % flower_mats.size()]
			add_sphere(parent, Vector3(cx + side * fl_ox, fl_y + 0.35, fl_z), 0.34, f_mat, Vector3(1.15, 0.65, 1.15))
			add_sphere(parent, Vector3(cx + side * (fl_ox + 0.75), fl_y + 0.22, fl_z - 0.9), 0.26, f_mat2, Vector3(1.1, 0.65, 1.1))
			add_sphere(parent, Vector3(cx + side * (fl_ox - 0.45), fl_y + 0.28, fl_z + 1.1), 0.28, f_mat, Vector3(1.0, 0.6, 1.0))

		# 3. Stacked round hay bales on alternating sunlit meadow terraces
		if cluster_idx % 2 == 0:
			var bale_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			var bale_ox := hw + 5.6 + float(cluster_idx % 3) * 1.1
			var bale_y := cy + _estimate_slope_y(bale_ox)
			var bale_base := Vector3(cx + bale_side * bale_ox, bale_y, z - 2.5)
			var yaw := 18.0 * bale_side + float(cluster_idx % 5) * 9.0
			add_cylinder(parent, bale_base + Vector3(0.0, 0.82, 0.0), 0.85, 0.85, 1.65, hay_bright, Vector3(90.0, yaw, 0.0))
			add_cylinder(parent, bale_base + Vector3(bale_side * 1.65, 0.65, 0.95), 0.82, 0.82, 1.60, thatch_gold, Vector3(90.0, yaw + 16.0, 0.0))
			if cluster_idx % 4 == 0:
				add_cylinder(parent, bale_base + Vector3(bale_side * 0.78, 2.05, 0.45), 0.80, 0.80, 1.58, hay_bright, Vector3(90.0, yaw - 10.0, 0.0))

		# 4. Leafy oak trees dotting the rolling emerald hills
		var tree_side := -1.0 if (cluster_idx % 2 == 0) else 1.0
		var tree_ox := hw + 8.6 + float((cluster_idx * 5) % 4) * 3.1
		var tree_y := cy + _estimate_slope_y(tree_ox)
		var tree_scale := 0.92 + float(cluster_idx % 4) * 0.16
		_build_oak_tree(parent, Vector3(cx + tree_side * tree_ox, tree_y, z + 2.0), tree_scale, cluster_idx)

		# Secondary distant oak on opposite ridge every 3 clusters
		if cluster_idx % 3 == 1:
			var opp_ox := hw + 15.5 + float(cluster_idx % 3) * 3.2
			var opp_y := cy + _estimate_slope_y(opp_ox)
			_build_oak_tree(parent, Vector3(cx - tree_side * opp_ox, opp_y, z - 4.0), 1.18, cluster_idx + 1)

		# 5. Extra fluffy grazing sheep scattered peacefully across the green hills
		if cluster_idx % 2 == 1:
			var sheep_side := 1.0 if ((cluster_idx >> 1) % 2 == 0) else -1.0
			var sheep_ox := hw + 4.9 + float(cluster_idx % 4) * 2.2
			var sheep_y := cy + _estimate_slope_y(sheep_ox)
			var sheep_yaw := float((cluster_idx * 53) % 360)
			_build_grazing_sheep(parent, Vector3(cx + sheep_side * sheep_ox, sheep_y, z + 1.5), sheep_yaw, 0.95)
			if cluster_idx % 4 == 3:
				var sheep2_ox := sheep_ox + 2.8
				var sheep2_y := cy + _estimate_slope_y(sheep2_ox)
				_build_grazing_sheep(parent, Vector3(cx + sheep_side * sheep2_ox, sheep2_y, z - 2.6), sheep_yaw + 115.0, 0.78)

		# 6. Wooden windmills & rolling emerald vista knolls on scenic ridges
		if cluster_idx > 0 and cluster_idx % 5 == 2:
			var wm_side := 1.0 if (int(float(cluster_idx) / 5.0) % 2 == 0) else -1.0
			var wm_ox := hw + 20.5 + float(cluster_idx % 3) * 2.5
			var wm_y := cy + _estimate_slope_y(wm_ox) + 2.5
			# Rolling Windows-XP-Bliss green hilltop mound supporting the distant windmill
			add_sphere(parent, Vector3(cx + wm_side * wm_ox, wm_y - 5.2, z), 9.2, grass_knoll, Vector3(1.35, 0.68, 1.45))
			_build_windmill(parent, Vector3(cx + wm_side * wm_ox, wm_y + 0.4, z), 1.15, -wm_side * 34.0)

		# Distant rolling emerald valley mounds for lush horizon depth
		if cluster_idx % 4 == 0:
			var hill_side := -1.0 if ((cluster_idx >> 2) % 2 == 0) else 1.0
			var hill_ox := hw + 32.0
			var hill_y := cy + _estimate_slope_y(hill_ox) - 2.0
			var hill_mat: StandardMaterial3D = grass_knoll if (cluster_idx % 8 == 0) else grass_sage
			add_sphere(parent, Vector3(cx + hill_side * hill_ox, hill_y, z), 15.0, hill_mat, Vector3(1.5, 0.62, 1.8))

		z -= step_z
		cluster_idx += 1

	# 7. Grand Summit Golden-Hay Crown Monument behind the Summit Victory Arch!
	_build_golden_hay_crown_monument(parent, _summit_pos + Vector3(0.0, 0.0, -16.8))

	# Celebratory summit sheep & oak grove flanking the Summit Plaza (outside pad width!)
	var summit_flank_x := path_half_width + 5.8
	_build_oak_tree(parent, _summit_pos + Vector3(-summit_flank_x - 2.2, -1.8, -6.5), 1.25, 0)
	_build_oak_tree(parent, _summit_pos + Vector3(summit_flank_x + 2.2, -1.8, -6.5), 1.25, 1)
	_build_grazing_sheep(parent, _summit_pos + Vector3(-summit_flank_x + 0.6, -0.4, -10.0), 42.0, 1.0)
	_build_grazing_sheep(parent, _summit_pos + Vector3(summit_flank_x - 0.6, -0.4, -10.5), -38.0, 1.0)


func _estimate_slope_y(abs_ox: float) -> float:
	var hw := path_half_width
	var d := abs_ox - hw
	if d <= 1.4:
		return 0.0
	if d <= 7.5:
		var f := (d - 1.4) / 6.1
		return lerpf(0.15, -2.6, f) - 0.25
	if d <= 20.0:
		var f := (d - 7.5) / 12.5
		return lerpf(-2.6, -9.5, f) - 0.45
	var f2 := clampf((d - 20.0) / 22.0, 0.0, 1.0)
	return lerpf(-9.5, -26.0, f2) - 0.55


func _build_stone_archway(parent: Node3D, pos: Vector3, half_span: float, clear_h: float, crowned: bool) -> void:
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
		# Plinth + main mossy masonry column + capital
		add_box(arch, Vector3(px, 0.75, 0.0), Vector3(2.2, 1.5, 2.2), stone_moss)
		add_box(arch, Vector3(px, pillar_h * 0.5, 0.0), Vector3(1.65, pillar_h, 1.65), stone_dry)
		add_box(arch, Vector3(px, pillar_h + 0.35, 0.0), Vector3(2.15, 0.7, 2.15), stone_moss)
		# Decorative outer stone buttress & glowing highland lantern
		add_box(arch, Vector3(px + side * 1.15, 1.8, 0.0), Vector3(0.95, 3.6, 1.4), stone_moss)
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

	# Stone foundation & tapered timber tower
	add_cylinder(wm, Vector3(0.0, 1.8, 0.0), 2.55, 3.05, 3.6, stone_dry)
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

	# Stone foundation + whitewashed walls
	add_box(cot, Vector3(0.0, 0.55, 0.0), Vector3(6.4, 1.1, 5.2), stone_dry)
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

	add_cylinder(tree, Vector3(0.0, 2.1, 0.0), 0.34, 0.58, 4.4, wood_oak)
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
