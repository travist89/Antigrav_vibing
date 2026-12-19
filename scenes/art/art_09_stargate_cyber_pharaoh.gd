extends RefCounted

## Art Style 9: Cyber-Pharaoh Stargate Curse
## Midnight Stargate Egypt lit by glowing cyan & gold alien-pharaoh pylons & levitating rings.


static func get_display_name() -> String:
	return "9. Cyber-Pharaoh Stargate Curse"


static func get_vibe() -> String:
	return "Midnight Stargate Egypt lit by glowing cyan & gold alien-pharaoh pylons & levitating rings"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null or fx_root == null:
		return

	var engraved_normal: NoiseTexture2D = _build_engraved_stone_normal_map()
	var plasma_tex: NoiseTexture2D = _build_stargate_plasma_texture()

	_apply_lighting_and_environment(main_scene)
	_apply_pyramid_materials(main_scene, engraved_normal)

	var mat_gold_frame: StandardMaterial3D = _make_cyber_gold_material(engraved_normal)
	var mat_obsidian: StandardMaterial3D = _make_obsidian_pylon_material(engraved_normal)
	var mat_neon_cyan: StandardMaterial3D = _make_neon_emissive_material(
		Color(0.18, 0.96, 1.0, 1.0),
		Color(0.08, 0.92, 1.0, 1.0),
		4.6
	)
	var mat_neon_gold: StandardMaterial3D = _make_neon_emissive_material(
		Color(1.0, 0.82, 0.28, 1.0),
		Color(1.0, 0.72, 0.14, 1.0),
		3.4
	)
	var mat_portal_disc: StandardMaterial3D = _make_portal_disc_material(plasma_tex)

	_spawn_colossal_stargate(fx_root, mat_gold_frame, mat_neon_cyan, mat_neon_gold, mat_portal_disc)
	_spawn_levitating_rings(fx_root, mat_neon_gold, mat_neon_cyan)
	_spawn_obelisk_pylons(fx_root, mat_obsidian, mat_gold_frame, mat_neon_cyan)
	_spawn_stargate_lights(fx_root)
	_spawn_plasma_particles(fx_root)


static func _apply_lighting_and_environment(main_scene: Node3D) -> void:
	var dir_light: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light != null:
		dir_light.light_color = Color(0.48, 0.85, 1.0, 1.0)
		dir_light.light_energy = 1.45
		dir_light.rotation_degrees = Vector3(-40.0, 28.0, 0.0)
		dir_light.shadow_enabled = true
		dir_light.shadow_blur = 1.15
		dir_light.shadow_bias = 0.04

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	env.background_energy_multiplier = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.06
	env.tonemap_white = 1.25

	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.05, 0.16, 0.28, 1.0)
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 0.35

	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.0085
	env.fog_light_color = Color(0.04, 0.1, 0.2, 1.0)
	env.fog_light_energy = 1.1
	env.fog_sky_affect = 0.72
	env.volumetric_fog_enabled = false

	env.glow_enabled = true
	env.glow_bloom = 0.36
	env.glow_intensity = 1.15
	env.glow_strength = 1.08
	env.glow_hdr_threshold = 0.85

	env.ssao_enabled = true
	env.ssao_intensity = 1.85
	env.ssao_radius = 1.25

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.22
	env.adjustment_saturation = 1.28

	env.sdfgi_enabled = false
	env.ssil_enabled = false


static func _build_engraved_stone_normal_map() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.cellular_distance_function = FastNoiseLite.DISTANCE_MANHATTAN
	noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	noise.frequency = 0.048
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 3
	noise.seed = 9091

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = 6.5
	normal_tex.noise = noise
	return normal_tex


static func _build_stargate_plasma_texture() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.035
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 3
	noise.seed = 4049

	var plasma_tex: NoiseTexture2D = NoiseTexture2D.new()
	plasma_tex.width = 256
	plasma_tex.height = 256
	plasma_tex.seamless = true
	plasma_tex.noise = noise
	return plasma_tex


static func _apply_pyramid_materials(main_scene: Node3D, engraved_normal: NoiseTexture2D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var mat_gunmetal_primary: StandardMaterial3D = StandardMaterial3D.new()
	mat_gunmetal_primary.albedo_color = Color(0.13, 0.16, 0.21, 1.0)
	mat_gunmetal_primary.metallic = 0.55
	mat_gunmetal_primary.roughness = 0.28
	mat_gunmetal_primary.normal_enabled = true
	mat_gunmetal_primary.normal_texture = engraved_normal
	mat_gunmetal_primary.normal_scale = 1.35
	mat_gunmetal_primary.uv1_triplanar = true
	mat_gunmetal_primary.uv1_world_triplanar = true
	mat_gunmetal_primary.uv1_scale = Vector3(0.2, 0.2, 0.2)

	var mat_gunmetal_bronze: StandardMaterial3D = StandardMaterial3D.new()
	mat_gunmetal_bronze.albedo_color = Color(0.18, 0.16, 0.14, 1.0)
	mat_gunmetal_bronze.metallic = 0.55
	mat_gunmetal_bronze.roughness = 0.28
	mat_gunmetal_bronze.normal_enabled = true
	mat_gunmetal_bronze.normal_texture = engraved_normal
	mat_gunmetal_bronze.normal_scale = 1.2
	mat_gunmetal_bronze.uv1_triplanar = true
	mat_gunmetal_bronze.uv1_world_triplanar = true
	mat_gunmetal_bronze.uv1_scale = Vector3(0.2, 0.2, 0.2)

	var mat_summit_gold: StandardMaterial3D = _make_cyber_gold_material(engraved_normal)

	var start_pad_mesh: MeshInstance3D = hill.get_node_or_null("StartPad/MeshInstance3D") as MeshInstance3D
	if start_pad_mesh != null:
		start_pad_mesh.material_override = mat_gunmetal_primary

	var desert_floor: MeshInstance3D = hill.get_node_or_null("EgyptBackdrop/DesertFloor") as MeshInstance3D
	if desert_floor != null:
		var mat_desert: StandardMaterial3D = StandardMaterial3D.new()
		mat_desert.albedo_color = Color(0.04, 0.06, 0.10, 1.0)
		mat_desert.metallic = 0.25
		mat_desert.roughness = 0.52
		mat_desert.normal_enabled = true
		mat_desert.normal_texture = engraved_normal
		mat_desert.normal_scale = 0.65
		mat_desert.uv1_triplanar = true
		mat_desert.uv1_world_triplanar = true
		mat_desert.uv1_scale = Vector3(0.08, 0.08, 0.08)
		desert_floor.material_override = mat_desert

	var proc_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
	if proc_root == null:
		return

	var flank_idx: int = 0
	for child: Node in proc_root.get_children():
		if child is MeshInstance3D:
			var flank_mesh: MeshInstance3D = child as MeshInstance3D
			flank_mesh.material_override = mat_gunmetal_bronze if (flank_idx % 2 == 0) else mat_gunmetal_primary
			flank_idx += 1
		elif child is StaticBody3D:
			var body_name: String = child.name
			var target_mat: StandardMaterial3D = null
			if body_name.begins_with("PyramidRamp_") or body_name.begins_with("BridgeLanding_"):
				target_mat = mat_gunmetal_primary
			elif body_name.begins_with("PyramidTerrace_") or body_name.begins_with("StaticBoulder"):
				target_mat = mat_gunmetal_bronze
			elif body_name == "SummitPad":
				target_mat = mat_summit_gold

			if target_mat != null:
				for sub: Node in child.get_children():
					if sub is MeshInstance3D:
						var sub_mesh: MeshInstance3D = sub as MeshInstance3D
						sub_mesh.material_override = target_mat


static func _make_cyber_gold_material(engraved_normal: NoiseTexture2D) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.72, 0.22, 1.0)
	mat.metallic = 0.86
	mat.roughness = 0.22
	mat.normal_enabled = true
	mat.normal_texture = engraved_normal
	mat.normal_scale = 0.9
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.24, 0.24, 0.24)
	return mat


static func _make_obsidian_pylon_material(engraved_normal: NoiseTexture2D) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.10, 0.15, 1.0)
	mat.metallic = 0.65
	mat.roughness = 0.24
	mat.normal_enabled = true
	mat.normal_texture = engraved_normal
	mat.normal_scale = 1.4
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.25, 0.25, 0.25)
	return mat


static func _make_neon_emissive_material(albedo: Color, emission_col: Color, energy: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.metallic = 0.35
	mat.roughness = 0.15
	mat.emission_enabled = true
	mat.emission = emission_col
	mat.emission_energy_multiplier = energy
	return mat


static func _make_portal_disc_material(plasma_tex: NoiseTexture2D) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(0.14, 0.88, 1.0, 0.38)
	mat.albedo_texture = plasma_tex
	mat.metallic = 0.1
	mat.roughness = 0.08
	mat.emission_enabled = true
	mat.emission = Color(0.12, 0.90, 1.0, 1.0)
	mat.emission_energy_multiplier = 2.8
	mat.emission_texture = plasma_tex
	return mat


static func _spawn_colossal_stargate(
	fx_root: Node3D,
	mat_gold_frame: StandardMaterial3D,
	mat_neon_cyan: StandardMaterial3D,
	mat_neon_gold: StandardMaterial3D,
	mat_portal_disc: StandardMaterial3D
) -> void:
	var gate_root: Node3D = Node3D.new()
	gate_root.name = "ColossalStargate"
	gate_root.position = Vector3(0.0, 32.0, -88.0)
	gate_root.rotation_degrees = Vector3(8.0, 0.0, 0.0)
	fx_root.add_child(gate_root)

	# Outer cyber-gold gate ring (r=14m mean radius)
	var outer_torus_mesh: TorusMesh = TorusMesh.new()
	outer_torus_mesh.inner_radius = 12.4
	outer_torus_mesh.outer_radius = 15.6
	outer_torus_mesh.rings = 56
	outer_torus_mesh.ring_segments = 18
	outer_torus_mesh.material = mat_gold_frame

	var outer_ring: MeshInstance3D = MeshInstance3D.new()
	outer_ring.name = "StargateOuterRing"
	outer_ring.mesh = outer_torus_mesh
	outer_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	gate_root.add_child(outer_ring)

	# Inner glowing cyan energy rim
	var inner_torus_mesh: TorusMesh = TorusMesh.new()
	inner_torus_mesh.inner_radius = 11.8
	inner_torus_mesh.outer_radius = 12.35
	inner_torus_mesh.rings = 56
	inner_torus_mesh.ring_segments = 14
	inner_torus_mesh.material = mat_neon_cyan

	var inner_ring: MeshInstance3D = MeshInstance3D.new()
	inner_ring.name = "StargateCyanRim"
	inner_ring.mesh = inner_torus_mesh
	inner_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	gate_root.add_child(inner_ring)

	# Rotating inner golden glyph ring
	var glyph_torus_mesh: TorusMesh = TorusMesh.new()
	glyph_torus_mesh.inner_radius = 13.1
	glyph_torus_mesh.outer_radius = 13.6
	glyph_torus_mesh.rings = 48
	glyph_torus_mesh.ring_segments = 12
	glyph_torus_mesh.material = mat_neon_gold

	var glyph_ring: MeshInstance3D = MeshInstance3D.new()
	glyph_ring.name = "StargateGlyphRing"
	glyph_ring.mesh = glyph_torus_mesh
	glyph_ring.position = Vector3(0.0, 0.0, 0.55)
	glyph_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	gate_root.add_child(glyph_ring)

	# Glowing translucent cyan event-horizon disc
	var disc_mesh: CylinderMesh = CylinderMesh.new()
	disc_mesh.top_radius = 12.0
	disc_mesh.bottom_radius = 12.0
	disc_mesh.height = 0.16
	disc_mesh.radial_segments = 48
	disc_mesh.material = mat_portal_disc

	var disc_holder: Node3D = Node3D.new()
	disc_holder.name = "StargateEventHorizonHolder"
	gate_root.add_child(disc_holder)

	var portal_disc: MeshInstance3D = MeshInstance3D.new()
	portal_disc.name = "StargateEventHorizon"
	portal_disc.mesh = disc_mesh
	portal_disc.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	disc_holder.add_child(portal_disc)

	# 9 glowing chevron blocks evenly spaced around r=14.2m
	var chevron_housing_mesh: BoxMesh = BoxMesh.new()
	chevron_housing_mesh.size = Vector3(2.4, 3.0, 4.0)
	chevron_housing_mesh.material = mat_gold_frame

	var chevron_core_mesh: BoxMesh = BoxMesh.new()
	chevron_core_mesh.size = Vector3(1.15, 2.2, 4.25)
	chevron_core_mesh.material = mat_neon_cyan

	var chevron_count: int = 9
	for i: int in range(chevron_count):
		var angle: float = (float(i) / float(chevron_count)) * TAU + (PI * 0.5)
		var chevron_pivot: Node3D = Node3D.new()
		chevron_pivot.name = "StargateChevron_%d" % i
		chevron_pivot.position = Vector3(cos(angle) * 14.2, sin(angle) * 14.2, 0.0)
		chevron_pivot.rotation = Vector3(0.0, 0.0, angle - PI * 0.5)
		gate_root.add_child(chevron_pivot)

		var housing: MeshInstance3D = MeshInstance3D.new()
		housing.mesh = chevron_housing_mesh
		chevron_pivot.add_child(housing)

		var core: MeshInstance3D = MeshInstance3D.new()
		core.mesh = chevron_core_mesh
		chevron_pivot.add_child(core)

	if disc_holder.is_inside_tree():
		var disc_tween: Tween = disc_holder.create_tween()
		disc_tween.set_loops()
		disc_tween.tween_property(disc_holder, "rotation:z", TAU, 24.0).from(0.0)


static func _spawn_levitating_rings(
	fx_root: Node3D,
	mat_neon_gold: StandardMaterial3D,
	mat_neon_cyan: StandardMaterial3D
) -> void:
	var ring_specs: Array[Dictionary] = [
		{
			"pos": Vector3(0.0, 14.5, -34.0),
			"inner": 7.4,
			"outer": 7.95,
			"rot": Vector3(72.0, 14.0, -12.0),
			"mat": mat_neon_gold,
			"spin_sec": 18.0,
		},
		{
			"pos": Vector3(0.0, 22.5, -58.0),
			"inner": 9.8,
			"outer": 10.4,
			"rot": Vector3(106.0, -18.0, 14.0),
			"mat": mat_neon_cyan,
			"spin_sec": -22.0,
		},
		{
			"pos": Vector3(0.0, 32.0, -88.0),
			"inner": 16.9,
			"outer": 17.6,
			"rot": Vector3(68.0, 24.0, -16.0),
			"mat": mat_neon_gold,
			"spin_sec": 28.0,
		},
	]

	for idx: int in range(ring_specs.size()):
		var spec: Dictionary = ring_specs[idx]
		var ring_holder: Node3D = Node3D.new()
		ring_holder.name = "LevitatingEnergyRing_%d" % idx
		ring_holder.position = spec["pos"] as Vector3
		ring_holder.rotation_degrees = spec["rot"] as Vector3
		fx_root.add_child(ring_holder)

		var torus: TorusMesh = TorusMesh.new()
		torus.inner_radius = float(spec["inner"])
		torus.outer_radius = float(spec["outer"])
		torus.rings = 48
		torus.ring_segments = 12
		torus.material = spec["mat"] as StandardMaterial3D

		var ring_mesh: MeshInstance3D = MeshInstance3D.new()
		ring_mesh.mesh = torus
		ring_holder.add_child(ring_mesh)

		if ring_mesh.is_inside_tree():
			var spin_sec: float = float(spec["spin_sec"])
			var target_y: float = TAU if spin_sec > 0.0 else -TAU
			var tween: Tween = ring_mesh.create_tween()
			tween.set_loops()
			tween.tween_property(ring_mesh, "rotation:y", target_y, absf(spin_sec)).from(0.0)


static func _spawn_obelisk_pylons(
	fx_root: Node3D,
	mat_obsidian: StandardMaterial3D,
	mat_gold_frame: StandardMaterial3D,
	mat_neon_cyan: StandardMaterial3D
) -> void:
	var shaft_mesh: CylinderMesh = CylinderMesh.new()
	shaft_mesh.top_radius = 0.56
	shaft_mesh.bottom_radius = 1.18
	shaft_mesh.height = 11.5
	shaft_mesh.radial_segments = 4
	shaft_mesh.material = mat_obsidian

	var cap_mesh: CylinderMesh = CylinderMesh.new()
	cap_mesh.top_radius = 0.02
	cap_mesh.bottom_radius = 0.62
	cap_mesh.height = 1.65
	cap_mesh.radial_segments = 4
	cap_mesh.material = mat_gold_frame

	var strip_a_mesh: BoxMesh = BoxMesh.new()
	strip_a_mesh.size = Vector3(0.16, 9.6, 1.54)
	strip_a_mesh.material = mat_neon_cyan

	var strip_b_mesh: BoxMesh = BoxMesh.new()
	strip_b_mesh.size = Vector3(1.54, 9.6, 0.16)
	strip_b_mesh.material = mat_neon_cyan

	var collar_mesh: TorusMesh = TorusMesh.new()
	collar_mesh.inner_radius = 0.95
	collar_mesh.outer_radius = 1.18
	collar_mesh.rings = 16
	collar_mesh.ring_segments = 8
	collar_mesh.material = mat_neon_cyan

	var z_positions: Array[float] = [-12.0, -34.0, -58.0, -84.0]
	var pylon_idx: int = 0

	for z_pos: float in z_positions:
		var base_y: float = maxf(0.0, (-z_pos) * 0.34) - 1.5
		for side: float in [-1.0, 1.0]:
			var pylon: Node3D = Node3D.new()
			pylon.name = "AlienObelisk_%d" % pylon_idx
			pylon.position = Vector3(side * 8.2, base_y, z_pos)
			pylon.rotation_degrees = Vector3(0.0, 45.0, 0.0)
			fx_root.add_child(pylon)

			var shaft: MeshInstance3D = MeshInstance3D.new()
			shaft.mesh = shaft_mesh
			shaft.position = Vector3(0.0, 5.75, 0.0)
			pylon.add_child(shaft)

			var cap: MeshInstance3D = MeshInstance3D.new()
			cap.mesh = cap_mesh
			cap.position = Vector3(0.0, 12.32, 0.0)
			pylon.add_child(cap)

			var strip_a: MeshInstance3D = MeshInstance3D.new()
			strip_a.mesh = strip_a_mesh
			strip_a.position = Vector3(0.0, 5.3, 0.0)
			pylon.add_child(strip_a)

			var strip_b: MeshInstance3D = MeshInstance3D.new()
			strip_b.mesh = strip_b_mesh
			strip_b.position = Vector3(0.0, 5.3, 0.0)
			pylon.add_child(strip_b)

			var collar: MeshInstance3D = MeshInstance3D.new()
			collar.mesh = collar_mesh
			collar.position = Vector3(0.0, 10.6, 0.0)
			pylon.add_child(collar)

			pylon_idx += 1


static func _spawn_stargate_lights(fx_root: Node3D) -> void:
	var light_specs: Array[Dictionary] = [
		{"pos": Vector3(-7.0, 6.5, -12.0), "col": Color(0.15, 0.92, 1.0, 1.0), "energy": 4.5, "range": 24.0},
		{"pos": Vector3(7.0, 13.5, -34.0), "col": Color(1.0, 0.76, 0.22, 1.0), "energy": 4.5, "range": 26.0},
		{"pos": Vector3(-7.0, 22.0, -58.0), "col": Color(0.12, 0.88, 1.0, 1.0), "energy": 5.0, "range": 28.0},
		{"pos": Vector3(7.0, 30.5, -84.0), "col": Color(1.0, 0.75, 0.20, 1.0), "energy": 5.5, "range": 32.0},
		{"pos": Vector3(0.0, 32.0, -85.0), "col": Color(0.18, 0.95, 1.0, 1.0), "energy": 8.5, "range": 48.0},
	]

	for i: int in range(light_specs.size()):
		var spec: Dictionary = light_specs[i]
		var omni: OmniLight3D = OmniLight3D.new()
		omni.name = "CyberPharaohLight_%d" % i
		omni.position = spec["pos"] as Vector3
		omni.light_color = spec["col"] as Color
		omni.light_energy = float(spec["energy"])
		omni.omni_range = float(spec["range"])
		omni.shadow_enabled = false
		fx_root.add_child(omni)


static func _spawn_plasma_particles(fx_root: Node3D) -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.15, 0.95, 1.0, 0.0))
	grad.add_point(0.18, Color(0.15, 0.95, 1.0, 0.95))
	grad.add_point(0.65, Color(1.0, 0.78, 0.25, 0.85))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.78, 0.25, 0.0))

	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(14.0, 14.0, 52.0)
	proc_mat.direction = Vector3(0.0, 1.0, 0.0)
	proc_mat.spread = 22.0
	proc_mat.initial_velocity_min = 1.6
	proc_mat.initial_velocity_max = 3.8
	proc_mat.gravity = Vector3(0.0, 0.35, 0.0)
	proc_mat.turbulence_enabled = true
	proc_mat.turbulence_noise_strength = 1.35
	proc_mat.scale_min = 0.7
	proc_mat.scale_max = 1.65
	proc_mat.color_ramp = ramp

	var pass_mat: StandardMaterial3D = StandardMaterial3D.new()
	pass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pass_mat.vertex_color_use_as_albedo = true
	pass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pass_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pass_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

	var spark_mesh: BoxMesh = BoxMesh.new()
	spark_mesh.size = Vector3(0.12, 0.28, 0.12)
	spark_mesh.material = pass_mat

	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "ElectricPlasmaDust"
	particles.position = Vector3(0.0, 12.0, -45.0)
	particles.amount = 160
	particles.lifetime = 5.5
	particles.preprocess = 2.5
	particles.visibility_aabb = AABB(Vector3(-35.0, -10.0, -130.0), Vector3(70.0, 85.0, 145.0))
	particles.process_material = proc_mat
	particles.draw_pass_1 = spark_mesh
	fx_root.add_child(particles)
