extends RefCounted


static func get_display_name() -> String:
	return "7. Scorpion King Tank-Underbelly"


static func get_vibe() -> String:
	return "Colossal Scorpion King with armored desert-tank underbelly, giant pincer arches & storm lightning"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	var rock_normal: NoiseTexture2D = _create_noise_normal_texture(1337, 0.065, 7.5, FastNoiseLite.TYPE_PERLIN, FastNoiseLite.FRACTAL_RIDGED)
	var chitin_normal: NoiseTexture2D = _create_noise_normal_texture(7077, 0.14, 3.2, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_FBM)

	_apply_lighting_and_environment(main_scene)
	_apply_canyon_rock_materials(main_scene, rock_normal)
	_spawn_scorpion_architecture(fx_root, chitin_normal)
	_spawn_storm_lights_and_particles(fx_root)


static func _create_noise_normal_texture(
	noise_seed: int,
	freq: float,
	bump_strength: float,
	noise_type: FastNoiseLite.NoiseType,
	fractal_type: FastNoiseLite.FractalType
) -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = noise_seed
	noise.noise_type = noise_type
	noise.fractal_type = fractal_type
	noise.fractal_octaves = 4
	noise.frequency = freq

	var tex: NoiseTexture2D = NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.as_normal_map = true
	tex.bump_strength = bump_strength
	tex.noise = noise
	return tex


static func _apply_lighting_and_environment(main_scene: Node3D) -> void:
	var dir_light: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light != null:
		dir_light.light_color = Color(0.95, 0.65, 0.45, 1.0)
		dir_light.light_energy = 1.75
		dir_light.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
		dir_light.shadow_enabled = true
		dir_light.shadow_blur = 1.4
		dir_light.shadow_bias = 0.03

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
		var sky_mat: ProceduralSkyMaterial = env.sky.sky_material as ProceduralSkyMaterial
		sky_mat.sky_top_color = Color(0.11, 0.06, 0.16, 1.0)
		sky_mat.sky_horizon_color = Color(0.38, 0.18, 0.24, 1.0)
		sky_mat.ground_bottom_color = Color(0.08, 0.05, 0.07, 1.0)
		sky_mat.ground_horizon_color = Color(0.28, 0.14, 0.18, 1.0)
		sky_mat.sun_angle_max = 22.0
		sky_mat.sun_curve = 0.18
	elif env.sky != null and env.sky.sky_material is ShaderMaterial:
		var shader_sky: ShaderMaterial = env.sky.sky_material as ShaderMaterial
		shader_sky.set_shader_parameter("sky_energy", 0.45)

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.tonemap_white = 6.0

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color(0.32, 0.19, 0.34, 1.0)
	env.ambient_light_energy = 0.65
	env.ambient_light_sky_contribution = 0.40

	env.ssao_enabled = true
	env.ssao_intensity = 2.2
	env.ssao_radius = 1.4

	env.glow_enabled = true
	env.glow_intensity = 0.75
	env.glow_strength = 0.95
	env.glow_bloom = 0.32
	env.glow_hdr_threshold = 0.85

	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.24, 0.12, 0.22, 1.0)
	env.fog_light_energy = 1.15
	env.fog_density = 0.0095
	env.fog_sky_affect = 0.65

	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = false
	env.ssil_enabled = false

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.24
	env.adjustment_saturation = 1.25


static func _apply_canyon_rock_materials(main_scene: Node3D, rock_normal: NoiseTexture2D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var mat_canyon_stone: StandardMaterial3D = StandardMaterial3D.new()
	mat_canyon_stone.albedo_color = Color(0.34, 0.23, 0.16, 1.0)
	mat_canyon_stone.roughness = 0.85
	mat_canyon_stone.metallic = 0.08
	mat_canyon_stone.normal_enabled = true
	mat_canyon_stone.normal_texture = rock_normal
	mat_canyon_stone.normal_scale = 1.15
	mat_canyon_stone.uv1_triplanar = true
	mat_canyon_stone.uv1_world_triplanar = true
	mat_canyon_stone.uv1_scale = Vector3(0.22, 0.22, 0.22)

	var mat_dark_canyon: StandardMaterial3D = StandardMaterial3D.new()
	mat_dark_canyon.albedo_color = Color(0.23, 0.16, 0.13, 1.0)
	mat_dark_canyon.roughness = 0.88
	mat_dark_canyon.metallic = 0.10
	mat_dark_canyon.normal_enabled = true
	mat_dark_canyon.normal_texture = rock_normal
	mat_dark_canyon.normal_scale = 1.35
	mat_dark_canyon.uv1_triplanar = true
	mat_dark_canyon.uv1_world_triplanar = true
	mat_dark_canyon.uv1_scale = Vector3(0.25, 0.25, 0.25)

	var mat_obsidian_trim: StandardMaterial3D = StandardMaterial3D.new()
	mat_obsidian_trim.albedo_color = Color(0.76, 0.54, 0.20, 1.0)
	mat_obsidian_trim.metallic = 0.78
	mat_obsidian_trim.roughness = 0.26
	mat_obsidian_trim.normal_enabled = true
	mat_obsidian_trim.normal_texture = rock_normal
	mat_obsidian_trim.normal_scale = 0.35
	mat_obsidian_trim.uv1_triplanar = true
	mat_obsidian_trim.uv1_world_triplanar = true
	mat_obsidian_trim.uv1_scale = Vector3(0.35, 0.35, 0.35)

	var start_pad: Node = hill.get_node_or_null("StartPad")
	if start_pad != null:
		_tint_meshes_recursive(start_pad, mat_canyon_stone, mat_dark_canyon, mat_obsidian_trim)

	var pyramid_root: Node = hill.get_node_or_null("ProceduralPyramidRoot")
	if pyramid_root != null:
		_tint_meshes_recursive(pyramid_root, mat_canyon_stone, mat_dark_canyon, mat_obsidian_trim)

	var backdrop: Node = hill.get_node_or_null("EgyptBackdrop")
	if backdrop != null:
		_tint_meshes_recursive(backdrop, mat_dark_canyon, mat_dark_canyon, mat_obsidian_trim)


static func _tint_meshes_recursive(
	node: Node,
	mat_stone: StandardMaterial3D,
	mat_dark: StandardMaterial3D,
	mat_trim: StandardMaterial3D
) -> void:
	if node is MeshInstance3D:
		var mesh_inst: MeshInstance3D = node as MeshInstance3D
		var active_mat: Material = mesh_inst.get_active_material(0)
		if active_mat is StandardMaterial3D:
			var std: StandardMaterial3D = active_mat as StandardMaterial3D
			if std.metallic >= 0.4 and std.albedo_color.r > 0.6:
				mesh_inst.material_override = mat_trim
			elif std.roughness >= 0.75 and std.metallic < 0.25:
				if std.albedo_color.r < 0.68:
					mesh_inst.material_override = mat_dark
				else:
					mesh_inst.material_override = mat_stone
		elif mesh_inst.get_parent() is StaticBody3D:
			mesh_inst.material_override = mat_stone

	for child: Node in node.get_children():
		_tint_meshes_recursive(child, mat_stone, mat_dark, mat_trim)


static func _spawn_scorpion_architecture(fx_root: Node3D, chitin_normal: NoiseTexture2D) -> void:
	var mat_chitin: StandardMaterial3D = StandardMaterial3D.new()
	mat_chitin.albedo_color = Color(0.055, 0.045, 0.075, 1.0)
	mat_chitin.metallic = 0.45
	mat_chitin.roughness = 0.2
	mat_chitin.clearcoat_enabled = true
	mat_chitin.clearcoat = 0.68
	mat_chitin.clearcoat_roughness = 0.16
	mat_chitin.normal_enabled = true
	mat_chitin.normal_texture = chitin_normal
	mat_chitin.normal_scale = 0.45
	mat_chitin.uv1_triplanar = true
	mat_chitin.uv1_scale = Vector3(0.4, 0.4, 0.4)

	var mat_gold: StandardMaterial3D = StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.90, 0.65, 0.22, 1.0)
	mat_gold.metallic = 0.86
	mat_gold.roughness = 0.22

	var mat_amber_glow: StandardMaterial3D = StandardMaterial3D.new()
	mat_amber_glow.albedo_color = Color(1.0, 0.56, 0.14, 1.0)
	mat_amber_glow.emission_enabled = true
	mat_amber_glow.emission = Color(1.0, 0.46, 0.08, 1.0)
	mat_amber_glow.emission_energy_multiplier = 2.8
	mat_amber_glow.roughness = 0.25

	var mat_venom_crystal: StandardMaterial3D = StandardMaterial3D.new()
	mat_venom_crystal.albedo_color = Color(0.76, 0.28, 0.96, 1.0)
	mat_venom_crystal.emission_enabled = true
	mat_venom_crystal.emission = Color(0.84, 0.30, 1.0, 1.0)
	mat_venom_crystal.emission_energy_multiplier = 3.4
	mat_venom_crystal.metallic = 0.12
	mat_venom_crystal.roughness = 0.14

	var claw_z_positions: Array[float] = [-10.0, -38.0, -68.0]
	var claw_scales: Array[float] = [1.05, 1.24, 1.42]

	for idx: int in range(claw_z_positions.size()):
		var z_pos: float = claw_z_positions[idx]
		var scale_mult: float = claw_scales[idx]
		var base_y: float = maxf(0.0, (-z_pos) * 0.34) - 1.6
		for side: float in [-1.0, 1.0]:
			var base_pos: Vector3 = Vector3(side * 9.5, base_y, z_pos)
			_build_scorpion_pincer_claw(
				fx_root,
				side,
				base_pos,
				scale_mult,
				mat_chitin,
				mat_gold,
				mat_amber_glow
			)

	_build_scorpion_stinger_tail_arch(
		fx_root,
		-52.0,
		mat_chitin,
		mat_gold,
		mat_amber_glow,
		mat_venom_crystal
	)

	_build_scorpion_king_tank_boss(
		fx_root,
		Vector3(0.0, 29.0, -82.0),
		mat_chitin,
		mat_gold,
		mat_amber_glow,
		mat_venom_crystal
	)


static func _build_scorpion_king_tank_boss(
	parent: Node3D,
	boss_pos: Vector3,
	mat_chitin: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_amber_glow: StandardMaterial3D,
	mat_venom_crystal: StandardMaterial3D
) -> void:
	var boss_root: Node3D = Node3D.new()
	boss_root.name = "ScorpionKingTankBoss"
	boss_root.position = boss_pos
	parent.add_child(boss_root)

	var mat_tank_armor: StandardMaterial3D = StandardMaterial3D.new()
	mat_tank_armor.albedo_color = Color(0.26, 0.25, 0.20, 1.0)
	mat_tank_armor.metallic = 0.62
	mat_tank_armor.roughness = 0.42

	var mat_tread: StandardMaterial3D = StandardMaterial3D.new()
	mat_tread.albedo_color = Color(0.10, 0.10, 0.11, 1.0)
	mat_tread.metallic = 0.35
	mat_tread.roughness = 0.82

	var mat_bronze_skin: StandardMaterial3D = StandardMaterial3D.new()
	mat_bronze_skin.albedo_color = Color(0.62, 0.39, 0.25, 1.0)
	mat_bronze_skin.metallic = 0.18
	mat_bronze_skin.roughness = 0.34
	mat_bronze_skin.clearcoat_enabled = true
	mat_bronze_skin.clearcoat = 0.45

	# --- ARMORED TANK UNDERBELLY ---
	var hull_mesh: BoxMesh = BoxMesh.new()
	hull_mesh.size = Vector3(13.5, 4.2, 16.5)
	hull_mesh.material = mat_tank_armor
	var hull: MeshInstance3D = MeshInstance3D.new()
	hull.mesh = hull_mesh
	hull.position = Vector3(0.0, 2.2, 0.0)
	boss_root.add_child(hull)

	# Sloped front glacis armor plate
	var glacis_mesh: BoxMesh = BoxMesh.new()
	glacis_mesh.size = Vector3(13.2, 3.6, 5.2)
	glacis_mesh.material = mat_tank_armor
	var glacis: MeshInstance3D = MeshInstance3D.new()
	glacis.mesh = glacis_mesh
	glacis.position = Vector3(0.0, 2.0, 9.2)
	glacis.rotation_degrees = Vector3(28.0, 0.0, 0.0)
	boss_root.add_child(glacis)

	# Gold Egyptian pharaoh armor trim along tank hull
	var trim_mesh: BoxMesh = BoxMesh.new()
	trim_mesh.size = Vector3(14.1, 0.65, 17.0)
	trim_mesh.material = mat_gold
	var trim: MeshInstance3D = MeshInstance3D.new()
	trim.mesh = trim_mesh
	trim.position = Vector3(0.0, 4.25, 0.0)
	boss_root.add_child(trim)

	# Front Tank Main Cannon Barrel (+Z facing the climbing player!)
	_add_cone_segment(boss_root, Vector3(0.0, 3.2, 9.5), Vector3(0.0, 2.4, 21.5), 0.95, 0.65, 18, mat_tank_armor)
	_add_torus_ring(boss_root, Vector3(0.0, 2.42, 21.4), Vector3(0.0, 0.0, 1.0), 0.85, 0.22, mat_gold)
	_add_torus_ring(boss_root, Vector3(0.0, 2.42, 21.6), Vector3(0.0, 0.0, 1.0), 0.48, 0.14, mat_amber_glow)

	# Twin Heavy Tank Treads & 6 Road Wheels per side
	for side: float in [-1.0, 1.0]:
		var tread_mesh: BoxMesh = BoxMesh.new()
		tread_mesh.size = Vector3(3.2, 3.4, 19.5)
		tread_mesh.material = mat_tread
		var tread: MeshInstance3D = MeshInstance3D.new()
		tread.mesh = tread_mesh
		tread.position = Vector3(side * 7.6, 1.7, 0.4)
		boss_root.add_child(tread)

		# Armored side skirt
		var skirt_mesh: BoxMesh = BoxMesh.new()
		skirt_mesh.size = Vector3(0.55, 2.0, 18.8)
		skirt_mesh.material = mat_tank_armor
		var skirt: MeshInstance3D = MeshInstance3D.new()
		skirt.mesh = skirt_mesh
		skirt.position = Vector3(side * 9.35, 2.65, 0.4)
		boss_root.add_child(skirt)

		for w: int in range(6):
			var wz: float = lerpf(-7.5, 8.2, float(w) / 5.0)
			var wheel_mesh: CylinderMesh = CylinderMesh.new()
			wheel_mesh.top_radius = 1.35
			wheel_mesh.bottom_radius = 1.35
			wheel_mesh.height = 3.55
			wheel_mesh.radial_segments = 18
			wheel_mesh.material = mat_chitin
			var wheel_node: MeshInstance3D = MeshInstance3D.new()
			wheel_node.mesh = wheel_mesh
			wheel_node.position = Vector3(side * 7.6, 1.35, wz)
			wheel_node.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			boss_root.add_child(wheel_node)

			var hub_mesh: CylinderMesh = CylinderMesh.new()
			hub_mesh.top_radius = 0.65
			hub_mesh.bottom_radius = 0.65
			hub_mesh.height = 3.72
			hub_mesh.radial_segments = 14
			hub_mesh.material = mat_gold
			var hub_node: MeshInstance3D = MeshInstance3D.new()
			hub_node.mesh = hub_mesh
			hub_node.position = Vector3(side * 7.6, 1.35, wz)
			hub_node.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			boss_root.add_child(hub_node)

	# --- SCORPION KING WARRIOR UPPER TORSO RISING FROM TANK TURRET RING ---
	_add_torus_ring(boss_root, Vector3(0.0, 4.7, 1.5), Vector3.UP, 4.9, 0.72, mat_gold)

	# Massive V-Tapered Bronzed Muscular Torso
	_add_cone_segment(boss_root, Vector3(0.0, 4.6, 1.5), Vector3(0.0, 14.5, 1.5), 3.6, 5.8, 22, mat_bronze_skin)

	# Sculpted Pecs & Abs facing +Z (toward the player!)
	for side: float in [-1.0, 1.0]:
		var pec_mesh: SphereMesh = SphereMesh.new()
		pec_mesh.radius = 2.55
		pec_mesh.height = 3.8
		pec_mesh.material = mat_bronze_skin
		var pec: MeshInstance3D = MeshInstance3D.new()
		pec.mesh = pec_mesh
		pec.position = Vector3(side * 2.35, 12.2, 4.5)
		pec.scale = Vector3(1.15, 0.88, 0.72)
		boss_root.add_child(pec)

		# Gold warrior X-harness strap
		_add_capsule_between(boss_root, Vector3(side * 4.8, 14.5, 3.2), Vector3(-side * 2.8, 5.2, 4.4), 0.42, 12, mat_gold)

		# Massive Boulder Deltoids & Flexed Scorpion-Blade Arms
		var delt_pos: Vector3 = Vector3(side * 6.5, 13.6, 1.5)
		_add_joint_sphere_with_gold_band(boss_root, delt_pos, Vector3(side, 0.4, 0.0).normalized(), 2.5, mat_bronze_skin, mat_gold)
		var elbow_pos: Vector3 = Vector3(side * 9.8, 9.8, 4.2)
		var hand_pos: Vector3 = Vector3(side * 7.8, 11.2, 9.8)
		_add_capsule_between(boss_root, delt_pos, elbow_pos, 1.75, 16, mat_bronze_skin)
		_add_capsule_between(boss_root, elbow_pos, hand_pos, 1.48, 16, mat_bronze_skin)
		_add_torus_ring(boss_root, hand_pos, Vector3(0.0, 0.0, 1.0), 1.55, 0.32, mat_gold)
		# Giant Obsidian Scorpion-Pincer Blade in each fist
		_add_cone_segment(boss_root, hand_pos, hand_pos + Vector3(-side * 2.2, 3.6, 6.2), 1.25, 0.08, 14, mat_chitin)

	# Fierce Bald Warrior Head with Iconic Raised Eyebrow & Glowing Amber Eyes
	_add_capsule_between(boss_root, Vector3(0.0, 14.2, 1.5), Vector3(0.0, 16.4, 1.8), 1.75, 16, mat_bronze_skin)
	var head_mesh: SphereMesh = SphereMesh.new()
	head_mesh.radius = 2.65
	head_mesh.height = 5.9
	head_mesh.radial_segments = 24
	head_mesh.rings = 14
	head_mesh.material = mat_bronze_skin
	var head: MeshInstance3D = MeshInstance3D.new()
	head.mesh = head_mesh
	head.position = Vector3(0.0, 18.2, 2.0)
	boss_root.add_child(head)

	# Glowing menacing eyes + raised eyebrow
	for side: float in [-1.0, 1.0]:
		var eye_mesh: SphereMesh = SphereMesh.new()
		eye_mesh.radius = 0.44
		eye_mesh.height = 0.56
		eye_mesh.material = mat_amber_glow
		var eye: MeshInstance3D = MeshInstance3D.new()
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.95, 18.5, 4.35)
		boss_root.add_child(eye)

		var brow_mesh: BoxMesh = BoxMesh.new()
		brow_mesh.size = Vector3(1.15, 0.28, 0.38)
		brow_mesh.material = mat_chitin
		var brow: MeshInstance3D = MeshInstance3D.new()
		brow.mesh = brow_mesh
		# Iconic cocked eyebrow on the right side!
		brow.position = Vector3(side * 0.95, 19.35 if side > 0.0 else 19.05, 4.45)
		brow.rotation_degrees = Vector3(0.0, 0.0, 16.0 if side > 0.0 else -8.0)
		boss_root.add_child(brow)

	# Towering Scorpion Stinger Tail curling forward from the back of the tank over his head!
	var tail_pts: Array[Vector3] = [
		Vector3(0.0, 4.5, -7.8),
		Vector3(0.0, 10.5, -10.8),
		Vector3(0.0, 18.5, -10.2),
		Vector3(0.0, 25.0, -5.5),
		Vector3(0.0, 27.2, 1.5),
		Vector3(0.0, 24.8, 6.2),
	]
	for t_i: int in range(tail_pts.size() - 1):
		var rad: float = lerpf(2.2, 0.95, float(t_i) / 4.0)
		_add_capsule_between(boss_root, tail_pts[t_i], tail_pts[t_i + 1], rad, 18, mat_chitin)
		_add_torus_ring(boss_root, tail_pts[t_i + 1], (tail_pts[t_i + 1] - tail_pts[t_i]).normalized(), rad * 1.12, 0.28, mat_gold)
	_add_cone_segment(boss_root, tail_pts[5], Vector3(0.0, 21.8, 9.6), 1.05, 0.06, 16, mat_venom_crystal)


static func _build_scorpion_pincer_claw(
	parent: Node3D,
	side: float,
	base_pos: Vector3,
	scale_mult: float,
	mat_chitin: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_amber_glow: StandardMaterial3D
) -> void:
	var claw_root: Node3D = Node3D.new()
	claw_root.position = base_pos
	var yaw_deg: float = -18.0 if side < 0.0 else -162.0
	claw_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(claw_root)

	# Anchor pedestal socket & gold collar
	_add_cone_segment(claw_root, Vector3(0.0, -0.5 * scale_mult, 0.0), Vector3(0.0, 1.6 * scale_mult, 0.0), 2.1 * scale_mult, 1.45 * scale_mult, 20, mat_chitin)
	_add_torus_ring(claw_root, Vector3(0.0, 1.3 * scale_mult, 0.0), Vector3(0.25, 1.0, 0.0).normalized(), 1.35 * scale_mult, 0.24 * scale_mult, mat_gold)

	var p0: Vector3 = Vector3(0.0, 0.6, 0.0) * scale_mult
	var p1: Vector3 = Vector3(0.95, 4.1, 0.0) * scale_mult
	var p2: Vector3 = Vector3(2.65, 7.8, 0.0) * scale_mult
	var p3: Vector3 = Vector3(4.35, 9.7, 0.0) * scale_mult

	_add_capsule_between(claw_root, p0, p1, 1.18 * scale_mult, 20, mat_chitin)
	_add_capsule_between(claw_root, p1, p2, 1.05 * scale_mult, 20, mat_chitin)
	_add_capsule_between(claw_root, p2, p3, 0.95 * scale_mult, 20, mat_chitin)

	_add_joint_sphere_with_gold_band(claw_root, p1, (p2 - p0).normalized(), 1.24 * scale_mult, mat_chitin, mat_gold)
	_add_joint_sphere_with_gold_band(claw_root, p2, (p3 - p1).normalized(), 1.14 * scale_mult, mat_chitin, mat_gold)
	_add_joint_sphere_with_gold_band(claw_root, p3, Vector3(1.0, 0.35, 0.0).normalized(), 1.18 * scale_mult, mat_chitin, mat_amber_glow)

	# Dorsal ridge spikes along forearm
	for step: float in [0.35, 0.68]:
		var spine_base: Vector3 = p1.lerp(p2, step) + Vector3(-0.5, 0.6, 0.0) * scale_mult
		var spine_tip: Vector3 = spine_base + Vector3(-1.1, 1.2, 0.0) * scale_mult
		_add_cone_segment(claw_root, spine_base, spine_tip, 0.38 * scale_mult, 0.02 * scale_mult, 12, mat_gold)

	# Massive bulbous Chela (Pincer Palm)
	var palm_center: Vector3 = p3 + Vector3(1.35, 0.35, 0.0) * scale_mult
	var palm_mesh: SphereMesh = SphereMesh.new()
	palm_mesh.radius = 1.65 * scale_mult
	palm_mesh.height = 3.3 * scale_mult
	palm_mesh.radial_segments = 24
	palm_mesh.rings = 14
	palm_mesh.material = mat_chitin

	var palm_node: MeshInstance3D = MeshInstance3D.new()
	palm_node.mesh = palm_mesh
	palm_node.position = palm_center
	palm_node.rotation_degrees = Vector3(0.0, 0.0, -14.0)
	palm_node.scale = Vector3(1.35, 0.96, 0.88)
	claw_root.add_child(palm_node)

	_add_torus_ring(claw_root, palm_center + Vector3(-0.5, 0.0, 0.0) * scale_mult, Vector3(1.0, 0.22, 0.0).normalized(), 1.48 * scale_mult, 0.18 * scale_mult, mat_gold)

	# Upper curved scythe pincer jaw
	var u0: Vector3 = palm_center + Vector3(1.35, 0.62, 0.22) * scale_mult
	var u1: Vector3 = palm_center + Vector3(2.95, 1.05, 0.45) * scale_mult
	var u2: Vector3 = palm_center + Vector3(4.35, 0.35, 0.32) * scale_mult
	var u3: Vector3 = palm_center + Vector3(4.95, -0.95, 0.08) * scale_mult

	_add_capsule_between(claw_root, u0, u1, 0.62 * scale_mult, 16, mat_chitin)
	_add_capsule_between(claw_root, u1, u2, 0.46 * scale_mult, 16, mat_chitin)
	_add_cone_segment(claw_root, u2, u3, 0.40 * scale_mult, 0.02 * scale_mult, 14, mat_gold)

	# Lower opposable pincer jaw
	var l0: Vector3 = palm_center + Vector3(1.25, -0.52, -0.22) * scale_mult
	var l1: Vector3 = palm_center + Vector3(2.75, -1.02, -0.40) * scale_mult
	var l2: Vector3 = palm_center + Vector3(4.05, -0.82, -0.25) * scale_mult
	var l3: Vector3 = palm_center + Vector3(4.65, -0.10, -0.05) * scale_mult

	_add_capsule_between(claw_root, l0, l1, 0.56 * scale_mult, 16, mat_chitin)
	_add_capsule_between(claw_root, l1, l2, 0.42 * scale_mult, 16, mat_chitin)
	_add_cone_segment(claw_root, l2, l3, 0.36 * scale_mult, 0.02 * scale_mult, 14, mat_gold)

	# Serrated inner teeth along both jaws
	var upper_tooth_a: Vector3 = u0.lerp(u1, 0.65)
	_add_cone_segment(claw_root, upper_tooth_a, upper_tooth_a + Vector3(0.15, -0.82, -0.10) * scale_mult, 0.22 * scale_mult, 0.02 * scale_mult, 10, mat_amber_glow)
	var upper_tooth_b: Vector3 = u1.lerp(u2, 0.55)
	_add_cone_segment(claw_root, upper_tooth_b, upper_tooth_b + Vector3(0.05, -0.75, -0.10) * scale_mult, 0.18 * scale_mult, 0.02 * scale_mult, 10, mat_gold)
	var lower_tooth_a: Vector3 = l0.lerp(l1, 0.65)
	_add_cone_segment(claw_root, lower_tooth_a, lower_tooth_a + Vector3(0.15, 0.72, 0.10) * scale_mult, 0.20 * scale_mult, 0.02 * scale_mult, 10, mat_gold)


static func _build_scorpion_stinger_tail_arch(
	parent: Node3D,
	arch_z: float,
	mat_chitin: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_amber_glow: StandardMaterial3D,
	mat_venom_crystal: StandardMaterial3D
) -> void:
	var arch_root: Node3D = Node3D.new()
	parent.add_child(arch_root)

	var ground_y: float = maxf(0.0, (-arch_z) * 0.34)
	var tail_points: Array[Vector3] = [
		Vector3(12.0, ground_y - 2.6, arch_z - 2.5),
		Vector3(11.0, ground_y + 5.8, arch_z - 3.2),
		Vector3(8.2, ground_y + 14.2, arch_z - 2.4),
		Vector3(3.4, ground_y + 20.6, arch_z - 0.8),
		Vector3(-1.4, ground_y + 22.8, arch_z + 1.4),
		Vector3(-1.6, ground_y + 19.6, arch_z + 4.2),
		Vector3(-0.3, ground_y + 16.0, arch_z + 6.0),
	]
	var segment_radii: Array[float] = [2.15, 1.92, 1.72, 1.54, 1.38, 1.24]

	# Root anchor monolith base on right canyon ridge
	_add_cone_segment(
		arch_root,
		tail_points[0] + Vector3(0.5, -1.8, 0.0),
		tail_points[0] + Vector3(-0.2, 2.5, 0.0),
		3.2,
		2.2,
		22,
		mat_chitin
	)
	_add_torus_ring(arch_root, tail_points[0] + Vector3(0.0, 1.4, 0.0), Vector3(0.0, 1.0, 0.0), 2.35, 0.32, mat_gold)

	for i: int in range(tail_points.size() - 1):
		var a: Vector3 = tail_points[i]
		var b: Vector3 = tail_points[i + 1]
		var rad: float = segment_radii[i]
		var seg_dir: Vector3 = (b - a).normalized()

		_add_capsule_between(arch_root, a, b, rad, 22, mat_chitin)
		_add_joint_sphere_with_gold_band(arch_root, b, seg_dir, rad * 1.12, mat_chitin, mat_gold)

		# Dorsal scorpion spine crest pointing outward from the arch
		var mid: Vector3 = (a + b) * 0.5
		var outward: Vector3 = (mid - Vector3(0.0, ground_y + 6.0, arch_z)).normalized()
		_add_cone_segment(
			arch_root,
			mid + outward * (rad * 0.72),
			mid + outward * (rad * 0.72 + 2.3),
			rad * 0.36,
			0.03,
			12,
			mat_gold
		)

	# Swollen Telson Bulb hovering high over the pyramid ramp
	var telson_pos: Vector3 = Vector3(0.0, ground_y + 14.8, arch_z + 6.4)
	var telson_mesh: SphereMesh = SphereMesh.new()
	telson_mesh.radius = 1.75
	telson_mesh.height = 3.5
	telson_mesh.radial_segments = 24
	telson_mesh.rings = 14
	telson_mesh.material = mat_chitin

	var telson_node: MeshInstance3D = MeshInstance3D.new()
	telson_node.mesh = telson_mesh
	telson_node.position = telson_pos
	telson_node.scale = Vector3(0.95, 1.18, 1.15)
	arch_root.add_child(telson_node)

	_add_torus_ring(arch_root, telson_pos + Vector3(0.0, 0.35, 0.0), Vector3(0.0, 1.0, 0.2).normalized(), 1.65, 0.22, mat_gold)
	_add_torus_ring(arch_root, telson_pos + Vector3(0.0, -0.45, 0.2), Vector3(0.0, 1.0, -0.2).normalized(), 1.42, 0.16, mat_amber_glow)

	# Glowing Venomous Purple-Amber Stinger Crystal at the tip
	var stinger_base: Vector3 = telson_pos + Vector3(0.0, -0.8, 0.2)
	var stinger_mid: Vector3 = telson_pos + Vector3(0.0, -2.5, 0.65)
	var stinger_tip: Vector3 = telson_pos + Vector3(0.0, -5.2, 0.25)

	_add_cone_segment(arch_root, stinger_base, stinger_mid, 0.92, 0.62, 16, mat_chitin)
	_add_cone_segment(arch_root, stinger_mid + Vector3(0.0, 0.35, 0.0), stinger_tip, 0.74, 0.02, 10, mat_venom_crystal)
	_add_cone_segment(arch_root, stinger_mid + Vector3(0.0, 0.2, 0.0), stinger_mid.lerp(stinger_tip, 0.62), 0.36, 0.04, 8, mat_amber_glow)

	# Flanking venomous crystal barbs around the stinger collar
	for angle_idx: int in range(4):
		var angle_rad: float = float(angle_idx) * PI * 0.5 + PI * 0.25
		var offset: Vector3 = Vector3(cos(angle_rad) * 0.62, 0.0, sin(angle_rad) * 0.62)
		_add_cone_segment(
			arch_root,
			stinger_mid + offset,
			stinger_mid + offset * 1.45 + Vector3(0.0, -1.65, 0.0),
			0.22,
			0.02,
			8,
			mat_venom_crystal
		)


static func _add_capsule_between(
	parent: Node3D,
	a: Vector3,
	b: Vector3,
	radius: float,
	radial_segments: int,
	mat: Material
) -> void:
	var delta: Vector3 = b - a
	var length: float = delta.length()
	if length <= 0.001:
		return

	var cap: CapsuleMesh = CapsuleMesh.new()
	cap.radius = radius
	cap.height = length + radius * 1.2
	cap.radial_segments = radial_segments
	cap.rings = 8
	cap.material = mat

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.mesh = cap
	mesh_inst.position = (a + b) * 0.5
	mesh_inst.basis = _basis_from_up(delta / length)
	parent.add_child(mesh_inst)


static func _add_cone_segment(
	parent: Node3D,
	a: Vector3,
	b: Vector3,
	bottom_radius: float,
	top_radius: float,
	radial_segments: int,
	mat: Material
) -> void:
	var delta: Vector3 = b - a
	var length: float = delta.length()
	if length <= 0.001:
		return

	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.bottom_radius = bottom_radius
	cyl.top_radius = top_radius
	cyl.height = length
	cyl.radial_segments = radial_segments
	cyl.rings = 2
	cyl.material = mat

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.mesh = cyl
	mesh_inst.position = (a + b) * 0.5
	mesh_inst.basis = _basis_from_up(delta / length)
	parent.add_child(mesh_inst)


static func _add_joint_sphere_with_gold_band(
	parent: Node3D,
	pos: Vector3,
	axis_dir: Vector3,
	radius: float,
	mat_chitin: Material,
	mat_band: Material
) -> void:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 20
	sphere.rings = 12
	sphere.material = mat_chitin

	var joint_node: MeshInstance3D = MeshInstance3D.new()
	joint_node.mesh = sphere
	joint_node.position = pos
	parent.add_child(joint_node)

	_add_torus_ring(parent, pos, axis_dir, radius * 0.96, radius * 0.18, mat_band)


static func _add_torus_ring(
	parent: Node3D,
	pos: Vector3,
	axis_dir: Vector3,
	major_radius: float,
	tube_radius: float,
	mat: Material
) -> void:
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = maxf(0.05, major_radius - tube_radius)
	torus.outer_radius = major_radius + tube_radius
	torus.rings = 24
	torus.ring_segments = 12
	torus.material = mat

	var ring_node: MeshInstance3D = MeshInstance3D.new()
	ring_node.mesh = torus
	ring_node.position = pos
	ring_node.basis = _basis_from_up(axis_dir.normalized())
	parent.add_child(ring_node)


static func _basis_from_up(up_dir: Vector3) -> Basis:
	if up_dir.dot(Vector3.UP) < -0.999:
		return Basis.from_euler(Vector3(PI, 0.0, 0.0))
	return Basis(Quaternion(Vector3.UP, up_dir))


static func _spawn_storm_lights_and_particles(fx_root: Node3D) -> void:
	# 5 dramatic amber + electric-violet OmniLight3Ds (shadows off for 240+ FPS)
	var light_positions: Array[Vector3] = [
		Vector3(-8.2, 5.5, -10.0),
		Vector3(8.2, 5.5, -10.0),
		Vector3(-7.5, 17.5, -38.0),
		Vector3(0.0, 31.5, -46.0),
		Vector3(7.5, 28.0, -68.0),
	]
	var light_colors: Array[Color] = [
		Color(1.0, 0.52, 0.14, 1.0),
		Color(0.68, 0.24, 1.0, 1.0),
		Color(1.0, 0.48, 0.12, 1.0),
		Color(0.76, 0.28, 1.0, 1.0),
		Color(1.0, 0.55, 0.18, 1.0),
	]
	var light_energies: Array[float] = [8.5, 9.0, 11.5, 16.0, 12.5]
	var light_ranges: Array[float] = [24.0, 24.0, 32.0, 38.0, 36.0]

	for idx: int in range(light_positions.size()):
		var omni: OmniLight3D = OmniLight3D.new()
		omni.position = light_positions[idx]
		omni.light_color = light_colors[idx]
		omni.light_energy = light_energies[idx]
		omni.omni_range = light_ranges[idx]
		omni.omni_attenuation = 1.35
		omni.shadow_enabled = false
		fx_root.add_child(omni)

	# Glowing venom / storm-spark GPUParticles3D (160 particles)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.78, 0.28, 1.0, 0.0))
	grad.add_point(0.22, Color(0.84, 0.34, 1.0, 0.95))
	grad.add_point(0.65, Color(1.0, 0.56, 0.16, 0.90))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.42, 0.10, 0.0))

	var color_ramp: GradientTexture1D = GradientTexture1D.new()
	color_ramp.gradient = grad

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(16.0, 18.0, 48.0)
	proc_mat.direction = Vector3(0.12, 0.72, 0.18)
	proc_mat.spread = 48.0
	proc_mat.initial_velocity_min = 1.5
	proc_mat.initial_velocity_max = 4.4
	proc_mat.gravity = Vector3(0.0, 0.45, 0.0)
	proc_mat.scale_min = 0.7
	proc_mat.scale_max = 1.8
	proc_mat.color_ramp = color_ramp

	var spark_mat: StandardMaterial3D = StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spark_mat.vertex_color_use_as_albedo = true
	spark_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

	var spark_mesh: SphereMesh = SphereMesh.new()
	spark_mesh.radius = 0.12
	spark_mesh.height = 0.24
	spark_mesh.radial_segments = 6
	spark_mesh.rings = 3
	spark_mesh.material = spark_mat

	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.position = Vector3(0.0, 15.0, -36.0)
	particles.amount = 160
	particles.lifetime = 3.2
	particles.preprocess = 2.0
	particles.visibility_aabb = AABB(Vector3(-35.0, -18.0, -65.0), Vector3(70.0, 65.0, 130.0))
	particles.process_material = proc_mat
	particles.draw_pass_1 = spark_mesh
	fx_root.add_child(particles)
