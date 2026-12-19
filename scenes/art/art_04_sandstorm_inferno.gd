extends RefCounted


static func get_display_name() -> String:
	return "4. Apocalyptic Sandstorm Inferno"


static func get_vibe() -> String:
	return "Howling amber desert sandstorm, slashing golden sunbeams & burning storm braziers"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	_apply_lighting_and_atmosphere(main_scene)
	var sandstone_normal: NoiseTexture2D = _create_wind_sandstone_normal_map()
	_apply_sandstone_pbr(main_scene, sandstone_normal)
	_spawn_sandstorm_particles(fx_root)
	_spawn_storm_pylons_and_beacons(fx_root, sandstone_normal)


static func _apply_lighting_and_atmosphere(main_scene: Node3D) -> void:
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_color = Color(1.0, 0.68, 0.3, 1.0)
		sun.light_energy = 2.35
		sun.rotation_degrees = Vector3(-22.0, -68.0, 12.0)
		sun.shadow_enabled = true
		sun.shadow_blur = 1.6
		sun.shadow_bias = 0.03

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.12
	env.tonemap_white = 1.25

	env.ambient_light_color = Color(0.68, 0.36, 0.16, 1.0)
	env.ambient_light_energy = 0.72
	env.ambient_light_sky_contribution = 0.45

	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.015
	env.fog_light_color = Color(0.82, 0.48, 0.2, 1.0)
	env.fog_light_energy = 1.4
	env.fog_sky_affect = 0.65

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.014
	env.volumetric_fog_albedo = Color(0.95, 0.62, 0.3, 1.0)
	env.volumetric_fog_emission = Color(0.45, 0.20, 0.05, 1.0)
	env.volumetric_fog_emission_energy = 0.22
	env.volumetric_fog_anisotropy = 0.65

	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_strength = 0.95
	env.glow_bloom = 0.25
	env.glow_hdr_threshold = 0.85

	env.ssao_enabled = true
	env.ssao_intensity = 1.4
	env.ssao_radius = 1.2

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.22
	env.adjustment_saturation = 1.28


static func _create_wind_sandstone_normal_map() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = 40477
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.048
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.1
	noise.fractal_gain = 0.52
	noise.domain_warp_enabled = true
	noise.domain_warp_type = FastNoiseLite.DOMAIN_WARP_SIMPLEX
	noise.domain_warp_amplitude = 20.0
	noise.domain_warp_frequency = 0.028

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = 10.0
	normal_tex.noise = noise
	return normal_tex


static func _make_sandstone_material(
	tint: Color,
	normal_tex: NoiseTexture2D,
	roughness_val: float,
	normal_scale_val: float
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness_val
	mat.metallic = 0.04
	mat.normal_enabled = true
	mat.normal_texture = normal_tex
	mat.normal_scale = normal_scale_val
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.24, 0.24, 0.24)
	mat.uv1_triplanar_sharpness = 2.2
	return mat


static func _apply_sandstone_pbr(main_scene: Node3D, normal_tex: NoiseTexture2D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var mat_ochre: StandardMaterial3D = _make_sandstone_material(
		Color(0.84, 0.49, 0.21, 1.0),
		normal_tex,
		0.88,
		1.15
	)
	var mat_sienna: StandardMaterial3D = _make_sandstone_material(
		Color(0.68, 0.34, 0.14, 1.0),
		normal_tex,
		0.92,
		1.25
	)
	var mat_boulder: StandardMaterial3D = _make_sandstone_material(
		Color(0.55, 0.27, 0.12, 1.0),
		normal_tex,
		0.94,
		1.35
	)

	var start_pad: Node = hill.get_node_or_null("StartPad")
	if start_pad != null:
		var pad_mesh: MeshInstance3D = start_pad.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if pad_mesh != null:
			pad_mesh.material_override = mat_ochre

	var pyramid_root: Node = hill.get_node_or_null("ProceduralPyramidRoot")
	if pyramid_root == null:
		return

	for child: Node in pyramid_root.get_children():
		if child is StaticBody3D:
			var body_name: String = child.name
			if body_name.begins_with("PyramidRamp"):
				_override_child_meshes(child, mat_ochre)
			elif body_name.begins_with("PyramidTerrace") or body_name.begins_with("BridgeLanding"):
				_override_child_meshes(child, mat_sienna)
			elif body_name.begins_with("SummitPad"):
				var summit_gold: StandardMaterial3D = _make_sandstone_material(
					Color(0.95, 0.65, 0.18, 1.0),
					normal_tex,
					0.36,
					0.65
				)
				summit_gold.metallic = 0.62
				_override_child_meshes(child, summit_gold)
			else:
				for sub: Node in child.get_children():
					if sub is MeshInstance3D:
						var sm: MeshInstance3D = sub as MeshInstance3D
						if sm.mesh is SphereMesh:
							sm.material_override = mat_boulder
		elif child is MeshInstance3D:
			var flank_mesh: MeshInstance3D = child as MeshInstance3D
			if flank_mesh.mesh is BoxMesh:
				var box: BoxMesh = flank_mesh.mesh as BoxMesh
				if box.size.x > 4.0:
					flank_mesh.material_override = mat_sienna


static func _override_child_meshes(parent: Node, mat: Material) -> void:
	for child: Node in parent.get_children():
		if child is MeshInstance3D:
			var mesh_inst: MeshInstance3D = child as MeshInstance3D
			mesh_inst.material_override = mat


static func _spawn_sandstorm_particles(fx_root: Node3D) -> void:
	# System 1: 130 fast horizontal wind-whipped amber sand streaks
	var sand_grad: Gradient = Gradient.new()
	sand_grad.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	sand_grad.colors = PackedColorArray([
		Color(1.0, 0.72, 0.34, 0.0),
		Color(1.0, 0.68, 0.28, 0.52),
		Color(0.92, 0.52, 0.18, 0.45),
		Color(0.85, 0.44, 0.15, 0.0),
	])

	var sand_ramp: GradientTexture1D = GradientTexture1D.new()
	sand_ramp.gradient = sand_grad

	var sand_proc: ParticleProcessMaterial = ParticleProcessMaterial.new()
	sand_proc.particle_flag_align_y = true
	sand_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	sand_proc.emission_box_extents = Vector3(26.0, 18.0, 52.0)
	sand_proc.direction = Vector3(1.0, -0.06, 0.26).normalized()
	sand_proc.spread = 8.0
	sand_proc.initial_velocity_min = 34.0
	sand_proc.initial_velocity_max = 52.0
	sand_proc.gravity = Vector3(0.0, -1.2, 0.0)
	sand_proc.scale_min = 0.75
	sand_proc.scale_max = 1.55
	sand_proc.color_ramp = sand_ramp

	var sand_mat: StandardMaterial3D = StandardMaterial3D.new()
	sand_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sand_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sand_mat.vertex_color_use_as_albedo = true
	sand_mat.albedo_color = Color(1.0, 0.7, 0.3, 1.0)
	sand_mat.emission_enabled = true
	sand_mat.emission = Color(1.0, 0.54, 0.16, 1.0)
	sand_mat.emission_energy_multiplier = 1.25

	var sand_mesh: BoxMesh = BoxMesh.new()
	sand_mesh.size = Vector3(0.055, 2.7, 0.055)
	sand_mesh.material = sand_mat

	var sand_particles: GPUParticles3D = GPUParticles3D.new()
	sand_particles.name = "SandstormStreaks"
	sand_particles.position = Vector3(0.0, 10.0, -32.0)
	sand_particles.amount = 130
	sand_particles.lifetime = 1.4
	sand_particles.preprocess = 1.4
	sand_particles.fixed_fps = 60
	sand_particles.visibility_aabb = AABB(Vector3(-85.0, -35.0, -140.0), Vector3(170.0, 110.0, 185.0))
	sand_particles.process_material = sand_proc
	sand_particles.draw_pass_1 = sand_mesh
	fx_root.add_child(sand_particles)

	# System 2: 70 blazing orange sparks & burning embers blowing sideways
	var spark_grad: Gradient = Gradient.new()
	spark_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	spark_grad.colors = PackedColorArray([
		Color(1.0, 0.92, 0.55, 1.0),
		Color(1.0, 0.5, 0.1, 0.95),
		Color(0.85, 0.18, 0.02, 0.0),
	])

	var spark_ramp: GradientTexture1D = GradientTexture1D.new()
	spark_ramp.gradient = spark_grad

	var spark_proc: ParticleProcessMaterial = ParticleProcessMaterial.new()
	spark_proc.particle_flag_align_y = true
	spark_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spark_proc.emission_box_extents = Vector3(18.0, 14.0, 48.0)
	spark_proc.direction = Vector3(1.0, 0.16, 0.22).normalized()
	spark_proc.spread = 16.0
	spark_proc.initial_velocity_min = 18.0
	spark_proc.initial_velocity_max = 32.0
	spark_proc.gravity = Vector3(4.0, 1.5, 0.0)
	spark_proc.turbulence_enabled = true
	spark_proc.turbulence_noise_strength = 3.5
	spark_proc.turbulence_noise_speed_random = 0.8
	spark_proc.scale_min = 0.65
	spark_proc.scale_max = 1.45
	spark_proc.color_ramp = spark_ramp

	var spark_mat: StandardMaterial3D = StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mat.vertex_color_use_as_albedo = true
	spark_mat.albedo_color = Color(1.0, 0.72, 0.22, 1.0)
	spark_mat.emission_enabled = true
	spark_mat.emission = Color(1.0, 0.45, 0.08, 1.0)
	spark_mat.emission_energy_multiplier = 4.2

	var spark_mesh: BoxMesh = BoxMesh.new()
	spark_mesh.size = Vector3(0.07, 0.44, 0.07)
	spark_mesh.material = spark_mat

	var spark_particles: GPUParticles3D = GPUParticles3D.new()
	spark_particles.name = "InfernoEmbers"
	spark_particles.position = Vector3(0.0, 8.0, -26.0)
	spark_particles.amount = 70
	spark_particles.lifetime = 1.8
	spark_particles.preprocess = 1.8
	spark_particles.fixed_fps = 60
	spark_particles.visibility_aabb = AABB(Vector3(-85.0, -35.0, -140.0), Vector3(170.0, 110.0, 185.0))
	spark_particles.process_material = spark_proc
	spark_particles.draw_pass_1 = spark_mesh
	fx_root.add_child(spark_particles)


static func _spawn_storm_pylons_and_beacons(fx_root: Node3D, normal_tex: NoiseTexture2D) -> void:
	var stone_mat: StandardMaterial3D = _make_sandstone_material(
		Color(0.46, 0.24, 0.12, 1.0),
		normal_tex,
		0.92,
		1.35
	)

	var iron_mat: StandardMaterial3D = StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.18, 0.14, 0.12, 1.0)
	iron_mat.metallic = 0.82
	iron_mat.roughness = 0.48

	var ember_core_mat: StandardMaterial3D = StandardMaterial3D.new()
	ember_core_mat.albedo_color = Color(1.0, 0.55, 0.12, 1.0)
	ember_core_mat.emission_enabled = true
	ember_core_mat.emission = Color(1.0, 0.38, 0.05, 1.0)
	ember_core_mat.emission_energy_multiplier = 4.5

	var flame_outer_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_outer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_outer_mat.albedo_color = Color(1.0, 0.48, 0.08, 1.0)
	flame_outer_mat.emission_enabled = true
	flame_outer_mat.emission = Color(1.0, 0.42, 0.06, 1.0)
	flame_outer_mat.emission_energy_multiplier = 3.8

	var flame_inner_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_inner_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_inner_mat.albedo_color = Color(1.0, 0.88, 0.45, 1.0)
	flame_inner_mat.emission_enabled = true
	flame_inner_mat.emission = Color(1.0, 0.82, 0.32, 1.0)
	flame_inner_mat.emission_energy_multiplier = 5.2

	var z_positions: Array[float] = [-6.0, -18.0, -32.0, -48.0, -66.0, -86.0]
	var tilts_deg: Array[Vector3] = [
		Vector3(6.0, 12.0, -10.0),
		Vector3(-7.0, -18.0, 11.0),
		Vector3(8.0, 22.0, -12.0),
		Vector3(-6.0, -14.0, 9.0),
		Vector3(9.0, 16.0, -13.0),
		Vector3(-8.0, -20.0, 11.0),
	]

	for i: int in range(z_positions.size()):
		var z_pos: float = z_positions[i]
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var y_base: float = maxf(0.0, (-z_pos) * 0.34)
		var pylon_pos: Vector3 = Vector3(side * 7.8, y_base, z_pos)

		var pylon: Node3D = Node3D.new()
		pylon.name = "StormBeaconPylon_%d" % i
		pylon.position = pylon_pos
		fx_root.add_child(pylon)

		# Weathered sandstone plinth
		var plinth: MeshInstance3D = MeshInstance3D.new()
		var plinth_box: BoxMesh = BoxMesh.new()
		plinth_box.size = Vector3(2.5, 1.4, 2.5)
		plinth_box.material = stone_mat
		plinth.mesh = plinth_box
		plinth.position = Vector3(0.0, -0.3, 0.0)
		pylon.add_child(plinth)

		# Tilted pylon body pivot
		var shaft_pivot: Node3D = Node3D.new()
		shaft_pivot.rotation_degrees = tilts_deg[i]
		pylon.add_child(shaft_pivot)

		# 4-sided tapered Egyptian pylon monolith
		var shaft: MeshInstance3D = MeshInstance3D.new()
		var shaft_cyl: CylinderMesh = CylinderMesh.new()
		shaft_cyl.top_radius = 0.62
		shaft_cyl.bottom_radius = 1.15
		shaft_cyl.height = 7.4
		shaft_cyl.radial_segments = 4
		shaft_cyl.material = stone_mat
		shaft.mesh = shaft_cyl
		shaft.position = Vector3(0.0, 3.6, 0.0)
		shaft.rotation_degrees = Vector3(0.0, 45.0, 0.0)
		shaft_pivot.add_child(shaft)

		# Rusted iron storm-brace collar
		var collar: MeshInstance3D = MeshInstance3D.new()
		var collar_box: BoxMesh = BoxMesh.new()
		collar_box.size = Vector3(1.55, 0.42, 1.55)
		collar_box.material = iron_mat
		collar.mesh = collar_box
		collar.position = Vector3(0.0, 5.8, 0.0)
		shaft_pivot.add_child(collar)

		# Heavy iron signal brazier bowl
		var bowl: MeshInstance3D = MeshInstance3D.new()
		var bowl_cyl: CylinderMesh = CylinderMesh.new()
		bowl_cyl.top_radius = 1.05
		bowl_cyl.bottom_radius = 0.52
		bowl_cyl.height = 0.85
		bowl_cyl.radial_segments = 8
		bowl_cyl.material = iron_mat
		bowl.mesh = bowl_cyl
		bowl.position = Vector3(0.0, 7.55, 0.0)
		shaft_pivot.add_child(bowl)

		# Glowing molten ember core
		var ember_core: MeshInstance3D = MeshInstance3D.new()
		var core_sphere: SphereMesh = SphereMesh.new()
		core_sphere.radius = 0.64
		core_sphere.height = 0.9
		core_sphere.radial_segments = 10
		core_sphere.rings = 6
		core_sphere.material = ember_core_mat
		ember_core.mesh = core_sphere
		ember_core.position = Vector3(0.0, 7.95, 0.0)
		shaft_pivot.add_child(ember_core)

		# Stylized wind-whipped flame tongues leaning downwind (+X)
		var flame_pivot: Node3D = Node3D.new()
		flame_pivot.position = Vector3(0.0, 8.05, 0.0)
		flame_pivot.rotation_degrees = Vector3(0.0, 0.0, -24.0)
		shaft_pivot.add_child(flame_pivot)

		var outer_flame: MeshInstance3D = MeshInstance3D.new()
		var outer_cone: CylinderMesh = CylinderMesh.new()
		outer_cone.top_radius = 0.04
		outer_cone.bottom_radius = 0.62
		outer_cone.height = 2.35
		outer_cone.radial_segments = 6
		outer_cone.material = flame_outer_mat
		outer_flame.mesh = outer_cone
		outer_flame.position = Vector3(0.0, 1.05, 0.0)
		flame_pivot.add_child(outer_flame)

		var inner_flame: MeshInstance3D = MeshInstance3D.new()
		var inner_cone: CylinderMesh = CylinderMesh.new()
		inner_cone.top_radius = 0.02
		inner_cone.bottom_radius = 0.34
		inner_cone.height = 1.55
		inner_cone.radial_segments = 6
		inner_cone.material = flame_inner_mat
		inner_flame.mesh = inner_cone
		inner_flame.position = Vector3(0.0, 0.72, 0.0)
		flame_pivot.add_child(inner_flame)

		# 4 warm flickering fire OmniLight3Ds cutting through the storm dust
		if i < 4:
			var fire_light: OmniLight3D = OmniLight3D.new()
			fire_light.name = "BeaconFireLight_%d" % i
			fire_light.position = Vector3(0.0, 8.7, 0.0)
			fire_light.light_color = Color(1.0, 0.48, 0.12, 1.0)
			fire_light.light_energy = 6.5
			fire_light.omni_range = 24.0
			fire_light.omni_attenuation = 1.35
			fire_light.shadow_enabled = false
			shaft_pivot.add_child(fire_light)

			if fire_light.is_inside_tree():
				var flicker_tween: Tween = fire_light.create_tween().set_loops()
				var phase_dur: float = 0.11 + float(i) * 0.025
				flicker_tween.tween_property(fire_light, "light_energy", 8.2, phase_dur)
				flicker_tween.parallel().tween_property(flame_pivot, "scale", Vector3(1.06, 1.18, 1.06), phase_dur)
				flicker_tween.tween_property(fire_light, "light_energy", 5.1, phase_dur * 0.9)
				flicker_tween.parallel().tween_property(flame_pivot, "scale", Vector3(0.95, 0.88, 0.95), phase_dur * 0.9)
				flicker_tween.tween_property(fire_light, "light_energy", 7.4, phase_dur * 1.1)
				flicker_tween.parallel().tween_property(flame_pivot, "scale", Vector3(1.02, 1.1, 1.02), phase_dur * 1.1)
