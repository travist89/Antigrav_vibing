extends RefCounted

## Art Style 5: Imhotep Blood Moon Ritual
## Ominous crimson eclipse night with volcanic basalt masonry,
## a colossal cratered Blood Moon, 6 sacrificial fire bowls, and rising ritual ash.


static func get_display_name() -> String:
	return "5. Imhotep Blood Moon Ritual"


static func get_vibe() -> String:
	return "Giant crimson Blood Moon hovering over the pyramid, violet-red shadows & rising ritual ash"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null or fx_root == null:
		return

	_apply_lighting_and_environment(main_scene)
	var stone_mats: Dictionary = _apply_ritual_stone_pbr(main_scene)
	var mat_basalt: StandardMaterial3D = stone_mats.get("basalt") as StandardMaterial3D
	var mat_basalt_dark: StandardMaterial3D = stone_mats.get("basalt_dark") as StandardMaterial3D

	_spawn_blood_moon(fx_root)
	_spawn_sacrificial_fire_bowls(fx_root, mat_basalt, mat_basalt_dark)
	_spawn_ritual_ash_particles(fx_root)


static func _apply_lighting_and_environment(main_scene: Node3D) -> void:
	var dir_light: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light != null:
		dir_light.light_color = Color(1.0, 0.28, 0.32, 1.0)
		dir_light.light_energy = 1.65
		dir_light.rotation_degrees = Vector3(-44.0, 152.0, 0.0)
		dir_light.shadow_enabled = true
		dir_light.shadow_blur = 1.35
		dir_light.shadow_bias = 0.03

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	env.background_mode = Environment.BG_SKY
	if env.sky == null:
		env.sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = env.sky.sky_material as ProceduralSkyMaterial
	if sky_mat == null:
		sky_mat = ProceduralSkyMaterial.new()
		env.sky.sky_material = sky_mat

	sky_mat.sky_top_color = Color(0.03, 0.01, 0.05, 1.0)
	sky_mat.sky_horizon_color = Color(0.24, 0.04, 0.10, 1.0)
	sky_mat.sky_curve = 0.18
	sky_mat.ground_bottom_color = Color(0.02, 0.01, 0.03, 1.0)
	sky_mat.ground_horizon_color = Color(0.14, 0.03, 0.07, 1.0)
	sky_mat.ground_curve = 0.12

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.tonemap_white = 4.5

	env.fog_enabled = true
	env.fog_density = 0.010
	env.fog_light_color = Color(0.32, 0.06, 0.14, 1.0)
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.78
	env.volumetric_fog_enabled = false

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color(0.14, 0.04, 0.10, 1.0)
	env.ambient_light_energy = 0.5
	env.ambient_light_sky_contribution = 0.2

	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_strength = 1.1
	env.glow_bloom = 0.34
	env.glow_hdr_threshold = 0.85

	env.ssao_enabled = true
	env.ssao_intensity = 1.75
	env.ssao_radius = 1.15
	env.sdfgi_enabled = false
	env.ssil_enabled = false

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.25
	env.adjustment_saturation = 1.12


static func _apply_ritual_stone_pbr(main_scene: Node3D) -> Dictionary:
	var stone_noise: FastNoiseLite = FastNoiseLite.new()
	stone_noise.seed = 6613
	stone_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	stone_noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	stone_noise.frequency = 0.055
	stone_noise.fractal_octaves = 4
	stone_noise.fractal_lacunarity = 2.1
	stone_noise.fractal_gain = 0.55

	var stone_normal: NoiseTexture2D = NoiseTexture2D.new()
	stone_normal.width = 256
	stone_normal.height = 256
	stone_normal.seamless = true
	stone_normal.as_normal_map = true
	stone_normal.bump_strength = 8.5
	stone_normal.noise = stone_noise

	var mat_basalt: StandardMaterial3D = StandardMaterial3D.new()
	mat_basalt.albedo_color = Color(0.24, 0.19, 0.21, 1.0)
	mat_basalt.roughness = 0.86
	mat_basalt.metallic = 0.06
	mat_basalt.normal_enabled = true
	mat_basalt.normal_scale = 1.35
	mat_basalt.normal_texture = stone_normal
	mat_basalt.uv1_triplanar = true
	mat_basalt.uv1_scale = Vector3(0.26, 0.26, 0.26)

	var mat_basalt_dark: StandardMaterial3D = StandardMaterial3D.new()
	mat_basalt_dark.albedo_color = Color(0.17, 0.13, 0.15, 1.0)
	mat_basalt_dark.roughness = 0.91
	mat_basalt_dark.metallic = 0.05
	mat_basalt_dark.normal_enabled = true
	mat_basalt_dark.normal_scale = 1.45
	mat_basalt_dark.normal_texture = stone_normal
	mat_basalt_dark.uv1_triplanar = true
	mat_basalt_dark.uv1_scale = Vector3(0.24, 0.24, 0.24)

	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill != null:
		var start_pad: Node3D = hill.get_node_or_null("StartPad") as Node3D
		if start_pad != null:
			_override_mesh_children(start_pad, mat_basalt)

		var pyramid_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
		if pyramid_root != null:
			var block_idx: int = 0
			for child: Node in pyramid_root.get_children():
				var child_name: String = String(child.name)
				if child is StaticBody3D:
					var body: StaticBody3D = child as StaticBody3D
					if (
						child_name.begins_with("PyramidRamp_")
						or child_name.begins_with("PyramidTerrace_")
						or child_name.begins_with("BridgeLanding_")
					):
						var chosen_mat: StandardMaterial3D = mat_basalt if (block_idx % 2 == 0) else mat_basalt_dark
						_override_mesh_children(body, chosen_mat)
						block_idx += 1
					elif _contains_sphere_mesh(body):
						_override_mesh_children(body, mat_basalt_dark)
				elif child is MeshInstance3D:
					var mi: MeshInstance3D = child as MeshInstance3D
					if mi.mesh is BoxMesh:
						var bm: BoxMesh = mi.mesh as BoxMesh
						if bm.size.x >= 4.0:
							mi.material_override = mat_basalt_dark if (block_idx % 2 == 0) else mat_basalt
							block_idx += 1

	return {
		"basalt": mat_basalt,
		"basalt_dark": mat_basalt_dark,
	}


static func _override_mesh_children(root_node: Node, mat: StandardMaterial3D) -> void:
	for child: Node in root_node.get_children():
		if child is MeshInstance3D:
			var mi: MeshInstance3D = child as MeshInstance3D
			mi.material_override = mat


static func _contains_sphere_mesh(body: StaticBody3D) -> bool:
	for child: Node in body.get_children():
		if child is MeshInstance3D:
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi.mesh is SphereMesh:
				return true
	return false


static func _spawn_blood_moon(fx_root: Node3D) -> void:
	var moon_root: Node3D = Node3D.new()
	moon_root.name = "BloodMoonRoot"
	moon_root.position = Vector3(14.0, 78.0, -195.0)
	fx_root.add_child(moon_root)

	# Procedural mottled crimson lunar surface texture with dark cratered maria.
	var moon_noise: FastNoiseLite = FastNoiseLite.new()
	moon_noise.seed = 9091
	moon_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	moon_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	moon_noise.frequency = 0.036
	moon_noise.fractal_octaves = 4

	var moon_grad: Gradient = Gradient.new()
	moon_grad.offsets = PackedFloat32Array([0.0, 0.34, 0.62, 0.85, 1.0])
	moon_grad.colors = PackedColorArray([
		Color(0.20, 0.02, 0.04, 1.0),
		Color(0.58, 0.05, 0.08, 1.0),
		Color(0.92, 0.14, 0.14, 1.0),
		Color(1.0, 0.28, 0.20, 1.0),
		Color(1.0, 0.44, 0.28, 1.0),
	])

	var moon_tex: NoiseTexture2D = NoiseTexture2D.new()
	moon_tex.width = 256
	moon_tex.height = 256
	moon_tex.seamless = true
	moon_tex.as_normal_map = false
	moon_tex.noise = moon_noise
	moon_tex.color_ramp = moon_grad

	var moon_mat: StandardMaterial3D = StandardMaterial3D.new()
	moon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	moon_mat.albedo_color = Color(1.0, 0.88, 0.88, 1.0)
	moon_mat.albedo_texture = moon_tex
	moon_mat.emission_enabled = true
	moon_mat.emission = Color(1.0, 0.85, 0.85, 1.0)
	moon_mat.emission_texture = moon_tex
	moon_mat.emission_energy_multiplier = 2.35

	var moon_mesh: SphereMesh = SphereMesh.new()
	moon_mesh.radius = 28.0
	moon_mesh.height = 56.0
	moon_mesh.radial_segments = 40
	moon_mesh.rings = 24
	moon_mesh.material = moon_mat

	var moon_inst: MeshInstance3D = MeshInstance3D.new()
	moon_inst.name = "BloodMoonSphere"
	moon_inst.mesh = moon_mesh
	moon_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_root.add_child(moon_inst)

	# Darker volcanic crater spots across the visible +Z lunar hemisphere.
	var crater_mat: StandardMaterial3D = StandardMaterial3D.new()
	crater_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crater_mat.albedo_color = Color(0.16, 0.02, 0.04, 1.0)
	crater_mat.emission_enabled = true
	crater_mat.emission = Color(0.28, 0.02, 0.05, 1.0)
	crater_mat.emission_energy_multiplier = 0.65

	var crater_specs: Array[Vector4] = [
		Vector4(-0.34, 0.28, 0.89, 5.4),
		Vector4(0.26, 0.42, 0.86, 4.2),
		Vector4(0.46, -0.18, 0.86, 6.2),
		Vector4(-0.18, -0.38, 0.90, 4.8),
		Vector4(-0.56, -0.12, 0.81, 3.6),
		Vector4(0.05, 0.08, 0.99, 3.4),
		Vector4(0.18, -0.54, 0.82, 4.5),
		Vector4(-0.08, 0.62, 0.78, 3.2),
	]
	for i: int in range(crater_specs.size()):
		var spec: Vector4 = crater_specs[i]
		var dir: Vector3 = Vector3(spec.x, spec.y, spec.z).normalized()
		var crater_r: float = spec.w
		var crater_mesh: SphereMesh = SphereMesh.new()
		crater_mesh.radius = crater_r
		crater_mesh.height = crater_r * 2.0
		crater_mesh.radial_segments = 16
		crater_mesh.rings = 8
		crater_mesh.material = crater_mat

		var crater_inst: MeshInstance3D = MeshInstance3D.new()
		crater_inst.name = "MoonCrater_%d" % i
		crater_inst.mesh = crater_mesh
		crater_inst.position = dir * 27.55
		crater_inst.basis = Basis.looking_at(-dir, Vector3.UP)
		crater_inst.scale = Vector3(1.0, 1.0, 0.22)
		crater_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		moon_root.add_child(crater_inst)

	# Glowing crimson halo ring framing the Blood Moon.
	var halo_mat: StandardMaterial3D = StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_mat.albedo_color = Color(1.0, 0.18, 0.22, 0.44)
	halo_mat.emission_enabled = true
	halo_mat.emission = Color(1.0, 0.22, 0.26, 1.0)
	halo_mat.emission_energy_multiplier = 2.8

	var halo_mesh: TorusMesh = TorusMesh.new()
	halo_mesh.inner_radius = 31.2
	halo_mesh.outer_radius = 36.0
	halo_mesh.rings = 48
	halo_mesh.ring_segments = 12
	halo_mesh.material = halo_mat

	var halo_inst: MeshInstance3D = MeshInstance3D.new()
	halo_inst.name = "BloodMoonHalo"
	halo_inst.mesh = halo_mesh
	halo_inst.rotation_degrees = Vector3(76.0, -4.0, 0.0)
	halo_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_root.add_child(halo_inst)

	var outer_halo_mat: StandardMaterial3D = StandardMaterial3D.new()
	outer_halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outer_halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer_halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	outer_halo_mat.albedo_color = Color(0.85, 0.10, 0.24, 0.22)
	outer_halo_mat.emission_enabled = true
	outer_halo_mat.emission = Color(0.90, 0.12, 0.28, 1.0)
	outer_halo_mat.emission_energy_multiplier = 1.9

	var outer_halo_mesh: TorusMesh = TorusMesh.new()
	outer_halo_mesh.inner_radius = 38.5
	outer_halo_mesh.outer_radius = 40.4
	outer_halo_mesh.rings = 48
	outer_halo_mesh.ring_segments = 10
	outer_halo_mesh.material = outer_halo_mat

	var outer_halo_inst: MeshInstance3D = MeshInstance3D.new()
	outer_halo_inst.name = "BloodMoonOuterHalo"
	outer_halo_inst.mesh = outer_halo_mesh
	outer_halo_inst.rotation_degrees = Vector3(76.0, -4.0, 0.0)
	outer_halo_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_root.add_child(outer_halo_inst)


static func _spawn_sacrificial_fire_bowls(
	fx_root: Node3D,
	mat_basalt: StandardMaterial3D,
	mat_basalt_dark: StandardMaterial3D
) -> void:
	var plinth_lower_mesh: BoxMesh = BoxMesh.new()
	plinth_lower_mesh.size = Vector3(2.2, 5.2, 2.2)
	plinth_lower_mesh.material = mat_basalt_dark

	var plinth_mid_mesh: BoxMesh = BoxMesh.new()
	plinth_mid_mesh.size = Vector3(1.65, 0.9, 1.65)
	plinth_mid_mesh.material = mat_basalt

	var plinth_cap_mesh: BoxMesh = BoxMesh.new()
	plinth_cap_mesh.size = Vector3(1.38, 0.42, 1.38)
	plinth_cap_mesh.material = mat_basalt_dark

	var mat_rune_trim: StandardMaterial3D = StandardMaterial3D.new()
	mat_rune_trim.albedo_color = Color(0.95, 0.14, 0.16, 1.0)
	mat_rune_trim.emission_enabled = true
	mat_rune_trim.emission = Color(1.0, 0.18, 0.20, 1.0)
	mat_rune_trim.emission_energy_multiplier = 2.4

	var rune_band_mesh: BoxMesh = BoxMesh.new()
	rune_band_mesh.size = Vector3(1.44, 0.14, 1.44)
	rune_band_mesh.material = mat_rune_trim

	var mat_bowl: StandardMaterial3D = StandardMaterial3D.new()
	mat_bowl.albedo_color = Color(0.18, 0.11, 0.10, 1.0)
	mat_bowl.metallic = 0.72
	mat_bowl.roughness = 0.45

	var bowl_mesh: CylinderMesh = CylinderMesh.new()
	bowl_mesh.top_radius = 1.05
	bowl_mesh.bottom_radius = 0.44
	bowl_mesh.height = 0.72
	bowl_mesh.radial_segments = 14
	bowl_mesh.material = mat_bowl

	var mat_ember: StandardMaterial3D = StandardMaterial3D.new()
	mat_ember.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_ember.albedo_color = Color(1.0, 0.36, 0.08, 1.0)
	mat_ember.emission_enabled = true
	mat_ember.emission = Color(1.0, 0.32, 0.08, 1.0)
	mat_ember.emission_energy_multiplier = 3.8

	var ember_bed_mesh: CylinderMesh = CylinderMesh.new()
	ember_bed_mesh.top_radius = 0.88
	ember_bed_mesh.bottom_radius = 0.72
	ember_bed_mesh.height = 0.18
	ember_bed_mesh.radial_segments = 12
	ember_bed_mesh.material = mat_ember

	var mat_flame_outer: StandardMaterial3D = StandardMaterial3D.new()
	mat_flame_outer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_outer.albedo_color = Color(1.0, 0.28, 0.06, 1.0)
	mat_flame_outer.emission_enabled = true
	mat_flame_outer.emission = Color(1.0, 0.26, 0.06, 1.0)
	mat_flame_outer.emission_energy_multiplier = 4.2

	var flame_outer_mesh: CylinderMesh = CylinderMesh.new()
	flame_outer_mesh.top_radius = 0.04
	flame_outer_mesh.bottom_radius = 0.56
	flame_outer_mesh.height = 1.65
	flame_outer_mesh.radial_segments = 8
	flame_outer_mesh.material = mat_flame_outer

	var mat_flame_inner: StandardMaterial3D = StandardMaterial3D.new()
	mat_flame_inner.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_inner.albedo_color = Color(1.0, 0.68, 0.18, 1.0)
	mat_flame_inner.emission_enabled = true
	mat_flame_inner.emission = Color(1.0, 0.65, 0.16, 1.0)
	mat_flame_inner.emission_energy_multiplier = 5.0

	var flame_inner_mesh: CylinderMesh = CylinderMesh.new()
	flame_inner_mesh.top_radius = 0.02
	flame_inner_mesh.bottom_radius = 0.30
	flame_inner_mesh.height = 1.15
	flame_inner_mesh.radial_segments = 8
	flame_inner_mesh.material = mat_flame_inner

	var bowl_positions: Array[Vector3] = [
		Vector3(-7.5, 1.1, -8.0),
		Vector3(7.5, 1.1, -8.0),
		Vector3(-7.5, 11.4, -34.0),
		Vector3(7.5, 11.4, -34.0),
		Vector3(-7.5, 22.4, -66.0),
		Vector3(7.5, 22.4, -66.0),
	]
	var lit_indices: Array[int] = [0, 1, 2, 5]

	for idx: int in range(bowl_positions.size()):
		var base_pos: Vector3 = bowl_positions[idx]
		var bowl_root: Node3D = Node3D.new()
		bowl_root.name = "SacrificialFireBowl_%d" % idx
		bowl_root.position = base_pos
		fx_root.add_child(bowl_root)

		var lower_inst: MeshInstance3D = MeshInstance3D.new()
		lower_inst.mesh = plinth_lower_mesh
		lower_inst.position = Vector3(0.0, -2.0, 0.0)
		bowl_root.add_child(lower_inst)

		var mid_inst: MeshInstance3D = MeshInstance3D.new()
		mid_inst.mesh = plinth_mid_mesh
		mid_inst.position = Vector3(0.0, 1.05, 0.0)
		bowl_root.add_child(mid_inst)

		var cap_inst: MeshInstance3D = MeshInstance3D.new()
		cap_inst.mesh = plinth_cap_mesh
		cap_inst.position = Vector3(0.0, 1.71, 0.0)
		bowl_root.add_child(cap_inst)

		var rune_inst: MeshInstance3D = MeshInstance3D.new()
		rune_inst.mesh = rune_band_mesh
		rune_inst.position = Vector3(0.0, 1.71, 0.0)
		bowl_root.add_child(rune_inst)

		var bowl_inst: MeshInstance3D = MeshInstance3D.new()
		bowl_inst.mesh = bowl_mesh
		bowl_inst.position = Vector3(0.0, 2.28, 0.0)
		bowl_root.add_child(bowl_inst)

		var ember_inst: MeshInstance3D = MeshInstance3D.new()
		ember_inst.mesh = ember_bed_mesh
		ember_inst.position = Vector3(0.0, 2.58, 0.0)
		ember_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bowl_root.add_child(ember_inst)

		var outer_flame: MeshInstance3D = MeshInstance3D.new()
		outer_flame.mesh = flame_outer_mesh
		outer_flame.position = Vector3(0.0, 3.38, 0.0)
		outer_flame.rotation_degrees = Vector3(4.0, float(idx) * 37.0, -3.0)
		outer_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bowl_root.add_child(outer_flame)

		var side_flame: MeshInstance3D = MeshInstance3D.new()
		side_flame.mesh = flame_outer_mesh
		side_flame.position = Vector3(0.14, 3.20, -0.10)
		side_flame.scale = Vector3(0.68, 0.78, 0.68)
		side_flame.rotation_degrees = Vector3(-8.0, float(idx) * 53.0, 9.0)
		side_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bowl_root.add_child(side_flame)

		var inner_flame: MeshInstance3D = MeshInstance3D.new()
		inner_flame.mesh = flame_inner_mesh
		inner_flame.position = Vector3(0.0, 3.16, 0.0)
		inner_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bowl_root.add_child(inner_flame)

		if idx in lit_indices:
			var fire_light: OmniLight3D = OmniLight3D.new()
			fire_light.name = "FireBowlLight_%d" % idx
			fire_light.position = Vector3(0.0, 3.65, 0.0)
			fire_light.light_color = Color(1.0, 0.34, 0.14, 1.0)
			fire_light.light_energy = 5.8
			fire_light.omni_range = 19.0
			fire_light.omni_attenuation = 1.35
			fire_light.shadow_enabled = false
			bowl_root.add_child(fire_light)


static func _spawn_ritual_ash_particles(fx_root: Node3D) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "RitualAshCinders"
	particles.position = Vector3(0.0, 14.0, -42.0)
	particles.amount = 180
	particles.lifetime = 5.5
	particles.preprocess = 2.5
	particles.visibility_aabb = AABB(Vector3(-32.0, -18.0, -80.0), Vector3(64.0, 88.0, 100.0))

	var ash_grad: Gradient = Gradient.new()
	ash_grad.offsets = PackedFloat32Array([0.0, 0.18, 0.62, 1.0])
	ash_grad.colors = PackedColorArray([
		Color(1.0, 0.42, 0.14, 0.0),
		Color(1.0, 0.24, 0.14, 0.95),
		Color(0.88, 0.10, 0.20, 0.72),
		Color(0.42, 0.06, 0.16, 0.0),
	])

	var ash_grad_tex: GradientTexture1D = GradientTexture1D.new()
	ash_grad_tex.gradient = ash_grad

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(14.0, 12.0, 52.0)
	proc_mat.direction = Vector3(0.08, 1.0, -0.10)
	proc_mat.spread = 22.0
	proc_mat.initial_velocity_min = 1.8
	proc_mat.initial_velocity_max = 4.2
	proc_mat.gravity = Vector3(0.22, 0.55, 0.0)
	proc_mat.turbulence_enabled = true
	proc_mat.turbulence_noise_strength = 1.2
	proc_mat.turbulence_noise_scale = 0.35
	proc_mat.scale_min = 0.45
	proc_mat.scale_max = 1.35
	proc_mat.color_ramp = ash_grad_tex
	particles.process_material = proc_mat

	var draw_mat: StandardMaterial3D = StandardMaterial3D.new()
	draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_mat.vertex_color_use_as_albedo = true
	draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES

	var quad_mesh: QuadMesh = QuadMesh.new()
	quad_mesh.size = Vector2(0.18, 0.18)
	quad_mesh.material = draw_mat
	particles.draw_pass_1 = quad_mesh

	fx_root.add_child(particles)
