extends RefCounted


static func get_display_name() -> String:
	return "2. Anubis Underworld Emerald Curse"


static func get_vibe() -> String:
	return "Spooky midnight cursed desert, eerie emerald moonlight, glowing jade obelisks & soul wisps"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null:
		return

	_configure_lighting_and_atmosphere(main_scene)
	_apply_cursed_pyramid_pbr(main_scene)

	if fx_root != null:
		_build_cursed_moon(fx_root)
		_build_cursed_obelisks(fx_root)
		_build_underworld_omnilights(fx_root)
		_build_soul_wisps(fx_root)


static func _configure_lighting_and_atmosphere(main_scene: Node3D) -> void:
	var dir_light: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light != null:
		dir_light.light_color = Color(0.42, 0.96, 0.72, 1.0)
		dir_light.light_energy = 1.35
		dir_light.rotation_degrees = Vector3(-34.0, 28.0, 0.0)
		dir_light.shadow_enabled = true
		dir_light.shadow_blur = 1.35
		dir_light.shadow_bias = 0.05

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	# ACES Filmic tonemapping tuned for moody moonlit contrast
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.88
	env.tonemap_white = 1.2

	# Spooky deep midnight-emerald depth fog
	env.fog_enabled = true
	env.fog_density = 0.011
	env.fog_light_color = Color(0.06, 0.24, 0.18, 1.0)
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.75
	env.volumetric_fog_enabled = false

	# Eerie emerald bloom
	env.glow_enabled = true
	env.glow_bloom = 0.35
	env.glow_intensity = 1.1
	env.glow_strength = 0.95
	env.glow_hdr_threshold = 0.85

	# Dark moody underworld ambient + crisp SSAO
	env.ambient_light_color = Color(0.05, 0.14, 0.12, 1.0)
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 0.2

	env.ssao_enabled = true
	env.ssao_intensity = 1.55
	env.ssao_radius = 1.35

	# Keep expensive GI passes disabled for 240+ FPS
	env.sdfgi_enabled = false
	env.ssil_enabled = false

	# Heightened contrast color grading
	env.adjustment_enabled = true
	env.adjustment_brightness = 0.88
	env.adjustment_contrast = 1.22
	env.adjustment_saturation = 1.08


static func _apply_cursed_pyramid_pbr(main_scene: Node3D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.frequency = 0.045
	noise.seed = 2026

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = 4.5
	normal_tex.noise = noise

	var mat_basalt_ramp: StandardMaterial3D = StandardMaterial3D.new()
	mat_basalt_ramp.albedo_color = Color(0.14, 0.21, 0.19, 1.0)
	mat_basalt_ramp.roughness = 0.56
	mat_basalt_ramp.metallic = 0.16
	mat_basalt_ramp.metallic_specular = 0.72
	mat_basalt_ramp.rim_enabled = true
	mat_basalt_ramp.rim = 0.35
	mat_basalt_ramp.rim_tint = 0.75
	mat_basalt_ramp.normal_enabled = true
	mat_basalt_ramp.normal_texture = normal_tex
	mat_basalt_ramp.normal_scale = 1.15
	mat_basalt_ramp.uv1_triplanar = true
	mat_basalt_ramp.uv1_world_triplanar = true
	mat_basalt_ramp.uv1_scale = Vector3(0.22, 0.22, 0.22)

	var mat_basalt_dark: StandardMaterial3D = StandardMaterial3D.new()
	mat_basalt_dark.albedo_color = Color(0.09, 0.14, 0.13, 1.0)
	mat_basalt_dark.roughness = 0.64
	mat_basalt_dark.metallic = 0.14
	mat_basalt_dark.metallic_specular = 0.65
	mat_basalt_dark.rim_enabled = true
	mat_basalt_dark.rim = 0.28
	mat_basalt_dark.rim_tint = 0.70
	mat_basalt_dark.normal_enabled = true
	mat_basalt_dark.normal_texture = normal_tex
	mat_basalt_dark.normal_scale = 1.25
	mat_basalt_dark.uv1_triplanar = true
	mat_basalt_dark.uv1_world_triplanar = true
	mat_basalt_dark.uv1_scale = Vector3(0.20, 0.20, 0.20)

	var start_pad: Node = hill.get_node_or_null("StartPad")
	if start_pad != null:
		_tint_stone_meshes_recursive(start_pad, mat_basalt_ramp, mat_basalt_dark)

	var pyramid_root: Node = hill.get_node_or_null("ProceduralPyramidRoot")
	if pyramid_root != null:
		for child: Node in pyramid_root.get_children():
			# Preserve instanced props, signs, NPCs, bridges, and wheelbarrows
			if not child.scene_file_path.is_empty():
				continue
			if child.name.begins_with("SummitPad"):
				continue
			_tint_stone_meshes_recursive(child, mat_basalt_ramp, mat_basalt_dark)


static func _tint_stone_meshes_recursive(
	node: Node,
	mat_ramp: StandardMaterial3D,
	mat_dark: StandardMaterial3D
) -> void:
	if node is MeshInstance3D:
		var mesh_inst: MeshInstance3D = node as MeshInstance3D
		var mesh_res: Mesh = mesh_inst.mesh
		if mesh_res is BoxMesh:
			var box: BoxMesh = mesh_res as BoxMesh
			# Only tint large structural pyramid blocks (skip thin iron chains)
			if box.size.x >= 4.0:
				var is_flank: bool = box.size.y >= 3.5
				mesh_inst.material_override = mat_dark if is_flank else mat_ramp
		elif mesh_res is SphereMesh:
			var sphere: SphereMesh = mesh_res as SphereMesh
			if sphere.radius >= 0.5:
				mesh_inst.material_override = mat_dark

	for child: Node in node.get_children():
		_tint_stone_meshes_recursive(child, mat_ramp, mat_dark)


static func _build_cursed_moon(fx_root: Node3D) -> void:
	var moon_group: Node3D = Node3D.new()
	moon_group.name = "CursedEmeraldMoon"
	moon_group.position = Vector3(-28.0, 74.0, -185.0)
	fx_root.add_child(moon_group)

	var mat_moon: StandardMaterial3D = StandardMaterial3D.new()
	mat_moon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_moon.albedo_color = Color(0.58, 1.65, 1.15, 1.0)

	var moon_mesh: SphereMesh = SphereMesh.new()
	moon_mesh.radius = 11.5
	moon_mesh.height = 23.0
	moon_mesh.radial_segments = 24
	moon_mesh.rings = 14
	moon_mesh.material = mat_moon

	var moon_inst: MeshInstance3D = MeshInstance3D.new()
	moon_inst.mesh = moon_mesh
	moon_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_group.add_child(moon_inst)

	var mat_halo: StandardMaterial3D = StandardMaterial3D.new()
	mat_halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_halo.albedo_color = Color(0.24, 0.98, 0.65, 0.42)

	var halo_mesh: TorusMesh = TorusMesh.new()
	halo_mesh.inner_radius = 15.2
	halo_mesh.outer_radius = 16.3
	halo_mesh.rings = 32
	halo_mesh.ring_segments = 8
	halo_mesh.material = mat_halo

	var halo_inst: MeshInstance3D = MeshInstance3D.new()
	halo_inst.mesh = halo_mesh
	halo_inst.rotation_degrees = Vector3(82.0, -12.0, 0.0)
	halo_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_group.add_child(halo_inst)


static func _build_cursed_obelisks(fx_root: Node3D) -> void:
	var mat_granite: StandardMaterial3D = StandardMaterial3D.new()
	mat_granite.albedo_color = Color(0.05, 0.07, 0.07, 1.0)
	mat_granite.roughness = 0.28
	mat_granite.metallic = 0.35
	mat_granite.metallic_specular = 0.85
	mat_granite.rim_enabled = true
	mat_granite.rim = 0.45
	mat_granite.rim_tint = 0.8

	var mat_jade_glow: StandardMaterial3D = StandardMaterial3D.new()
	mat_jade_glow.albedo_color = Color(0.25, 1.0, 0.65, 1.0)
	mat_jade_glow.emission_enabled = true
	mat_jade_glow.emission = Color(0.16, 1.0, 0.56, 1.0)
	mat_jade_glow.emission_energy_multiplier = 3.2
	mat_jade_glow.roughness = 0.2

	var mat_rune_ring: StandardMaterial3D = StandardMaterial3D.new()
	mat_rune_ring.albedo_color = Color(0.35, 1.0, 0.72, 1.0)
	mat_rune_ring.emission_enabled = true
	mat_rune_ring.emission = Color(0.22, 1.0, 0.62, 1.0)
	mat_rune_ring.emission_energy_multiplier = 2.6
	mat_rune_ring.roughness = 0.22

	# Shared meshes across all 10 obelisks for minimal draw-call overhead
	var plinth_mesh: BoxMesh = BoxMesh.new()
	plinth_mesh.size = Vector3(2.6, 3.6, 2.6)
	plinth_mesh.material = mat_granite

	var cap_step_mesh: BoxMesh = BoxMesh.new()
	cap_step_mesh.size = Vector3(2.0, 0.9, 2.0)
	cap_step_mesh.material = mat_granite

	var shaft_mesh: CylinderMesh = CylinderMesh.new()
	shaft_mesh.bottom_radius = 0.98
	shaft_mesh.top_radius = 0.56
	shaft_mesh.height = 10.5
	shaft_mesh.radial_segments = 4
	shaft_mesh.rings = 1
	shaft_mesh.material = mat_granite

	var collar_mesh: BoxMesh = BoxMesh.new()
	collar_mesh.size = Vector3(1.26, 0.24, 1.26)
	collar_mesh.material = mat_jade_glow

	var pyramidion_mesh: CylinderMesh = CylinderMesh.new()
	pyramidion_mesh.bottom_radius = 0.58
	pyramidion_mesh.top_radius = 0.0
	pyramidion_mesh.height = 1.9
	pyramidion_mesh.radial_segments = 4
	pyramidion_mesh.rings = 1
	pyramidion_mesh.material = mat_jade_glow

	var ring_mesh: TorusMesh = TorusMesh.new()
	ring_mesh.inner_radius = 1.15
	ring_mesh.outer_radius = 1.35
	ring_mesh.rings = 18
	ring_mesh.ring_segments = 8
	ring_mesh.material = mat_rune_ring

	var shard_mesh: BoxMesh = BoxMesh.new()
	shard_mesh.size = Vector3(0.22, 0.44, 0.22)
	shard_mesh.material = mat_jade_glow

	var z_positions: Array[float] = [-5.0, -25.0, -48.0, -72.0, -96.0]
	var sides: Array[float] = [-1.0, 1.0]

	for i: int in range(z_positions.size()):
		var z_pos: float = z_positions[i]
		var slope_y: float = maxf(0.0, (-z_pos) * 0.34)
		for side: float in sides:
			var obelisk: Node3D = Node3D.new()
			obelisk.name = "CursedObelisk_%d_%s" % [i, "L" if side < 0.0 else "R"]
			obelisk.position = Vector3(side * 8.5, slope_y, z_pos)
			fx_root.add_child(obelisk)

			var plinth: MeshInstance3D = MeshInstance3D.new()
			plinth.mesh = plinth_mesh
			plinth.position = Vector3(0.0, -0.2, 0.0)
			obelisk.add_child(plinth)

			var cap_step: MeshInstance3D = MeshInstance3D.new()
			cap_step.mesh = cap_step_mesh
			cap_step.position = Vector3(0.0, 2.05, 0.0)
			obelisk.add_child(cap_step)

			var shaft: MeshInstance3D = MeshInstance3D.new()
			shaft.mesh = shaft_mesh
			shaft.position = Vector3(0.0, 7.75, 0.0)
			shaft.rotation = Vector3(0.0, PI * 0.25, 0.0)
			obelisk.add_child(shaft)

			var collar: MeshInstance3D = MeshInstance3D.new()
			collar.mesh = collar_mesh
			collar.position = Vector3(0.0, 11.15, 0.0)
			obelisk.add_child(collar)

			var pyramidion: MeshInstance3D = MeshInstance3D.new()
			pyramidion.mesh = pyramidion_mesh
			pyramidion.position = Vector3(0.0, 13.95, 0.0)
			pyramidion.rotation = Vector3(0.0, PI * 0.25, 0.0)
			obelisk.add_child(pyramidion)

			var rune_ring: MeshInstance3D = MeshInstance3D.new()
			rune_ring.mesh = ring_mesh
			rune_ring.position = Vector3(0.0, 14.35, 0.0)
			rune_ring.rotation_degrees = Vector3(14.0, 0.0, side * -12.0)
			rune_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			obelisk.add_child(rune_ring)

			for shard_side: float in [-1.0, 1.0]:
				var shard: MeshInstance3D = MeshInstance3D.new()
				shard.mesh = shard_mesh
				shard.position = Vector3(shard_side * 1.45, 14.35, 0.0)
				shard.rotation_degrees = Vector3(25.0, 45.0, shard_side * 20.0)
				shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				obelisk.add_child(shard)


static func _build_underworld_omnilights(fx_root: Node3D) -> void:
	var light_z: Array[float] = [-4.0, -24.0, -48.0, -72.0, -96.0]
	var light_x: Array[float] = [-4.5, 4.5, -4.5, 4.5, 0.0]

	for i: int in range(light_z.size()):
		var z_pos: float = light_z[i]
		var y_pos: float = maxf(0.0, (-z_pos) * 0.34) + 5.8
		var omni: OmniLight3D = OmniLight3D.new()
		omni.name = "EmeraldCurseLight_%d" % i
		omni.position = Vector3(light_x[i], y_pos, z_pos)
		omni.light_color = Color(0.20, 1.0, 0.56, 1.0)
		omni.light_energy = 5.5
		omni.omni_range = 24.0
		omni.omni_attenuation = 1.3
		omni.shadow_enabled = false
		fx_root.add_child(omni)


static func _build_soul_wisps(fx_root: Node3D) -> void:
	var pmat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(20.0, 18.0, 58.0)
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 20.0
	pmat.initial_velocity_min = 1.2
	pmat.initial_velocity_max = 2.8
	pmat.gravity = Vector3(0.0, 0.3, 0.0)
	pmat.turbulence_enabled = true
	pmat.turbulence_noise_strength = 1.4
	pmat.turbulence_noise_scale = 0.25
	pmat.scale_min = 0.6
	pmat.scale_max = 1.55
	pmat.color = Color(0.32, 1.0, 0.68, 0.85)

	var wisp_mat: StandardMaterial3D = StandardMaterial3D.new()
	wisp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wisp_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wisp_mat.albedo_color = Color(0.50, 1.85, 1.20, 0.82)

	var wisp_mesh: SphereMesh = SphereMesh.new()
	wisp_mesh.radius = 0.16
	wisp_mesh.height = 0.32
	wisp_mesh.radial_segments = 6
	wisp_mesh.rings = 4
	wisp_mesh.material = wisp_mat

	var wisps: GPUParticles3D = GPUParticles3D.new()
	wisps.name = "EmeraldSoulWisps"
	wisps.position = Vector3(0.0, 12.0, -52.0)
	wisps.amount = 160
	wisps.lifetime = 5.5
	wisps.preprocess = 2.5
	wisps.emitting = true
	wisps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wisps.visibility_aabb = AABB(Vector3(-32.0, -24.0, -76.0), Vector3(64.0, 80.0, 152.0))
	wisps.process_material = pmat
	wisps.draw_pass_1 = wisp_mesh
	fx_root.add_child(wisps)
