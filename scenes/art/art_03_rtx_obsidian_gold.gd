extends RefCounted

## Art Style 3: 240+ FPS Obsidian & 24k Gold
## Museum-grade dark glossy obsidian & hammered 24k gold PBR tuned for blistering 240+ FPS.


static func get_display_name() -> String:
	return "3. 240+ FPS Obsidian & 24k Gold"


static func get_vibe() -> String:
	return "Museum-grade dark glossy obsidian & hammered 24k gold PBR tuned for blistering 240+ FPS"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null:
		return

	var mats: Dictionary = _create_obsidian_gold_materials()
	_configure_lighting_and_environment(main_scene)
	_transform_pyramid_to_obsidian_gold(main_scene, mats)

	if fx_root != null:
		_build_royal_archway_gate(fx_root, mats)
		_build_flanking_obsidian_pillars(fx_root, mats)
		_spawn_golden_specular_lights(fx_root)
		_spawn_shimmering_gold_dust(fx_root)


static func _create_obsidian_gold_materials() -> Dictionary:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.1
	noise.frequency = 0.045
	noise.seed = 24024

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = 5.0
	normal_tex.noise = noise

	var obsidian: StandardMaterial3D = StandardMaterial3D.new()
	obsidian.albedo_color = Color(0.048, 0.048, 0.06, 1.0)
	obsidian.metallic = 0.38
	obsidian.roughness = 0.22
	obsidian.normal_enabled = true
	obsidian.normal_texture = normal_tex
	obsidian.normal_scale = 0.72
	obsidian.uv1_triplanar = true
	obsidian.uv1_world_triplanar = true
	obsidian.uv1_scale = Vector3(0.32, 0.32, 0.32)

	var obsidian_deep: StandardMaterial3D = StandardMaterial3D.new()
	obsidian_deep.albedo_color = Color(0.026, 0.026, 0.034, 1.0)
	obsidian_deep.metallic = 0.38
	obsidian_deep.roughness = 0.22
	obsidian_deep.normal_enabled = true
	obsidian_deep.normal_texture = normal_tex
	obsidian_deep.normal_scale = 0.85
	obsidian_deep.uv1_triplanar = true
	obsidian_deep.uv1_world_triplanar = true
	obsidian_deep.uv1_scale = Vector3(0.26, 0.26, 0.26)

	var gold_24k: StandardMaterial3D = StandardMaterial3D.new()
	gold_24k.albedo_color = Color(1.0, 0.80, 0.24, 1.0)
	gold_24k.metallic = 0.95
	gold_24k.roughness = 0.14
	gold_24k.normal_enabled = true
	gold_24k.normal_texture = normal_tex
	gold_24k.normal_scale = 0.22
	gold_24k.uv1_triplanar = true
	gold_24k.uv1_world_triplanar = true
	gold_24k.uv1_scale = Vector3(0.48, 0.48, 0.48)

	var gold_crystal: StandardMaterial3D = StandardMaterial3D.new()
	gold_crystal.albedo_color = Color(1.0, 0.90, 0.45, 1.0)
	gold_crystal.metallic = 0.42
	gold_crystal.roughness = 0.10
	gold_crystal.emission_enabled = true
	gold_crystal.emission = Color(1.0, 0.78, 0.22, 1.0)
	gold_crystal.emission_energy_multiplier = 2.6

	return {
		"obsidian": obsidian,
		"obsidian_deep": obsidian_deep,
		"gold_24k": gold_24k,
		"gold_crystal": gold_crystal,
	}


static func _configure_lighting_and_environment(main_scene: Node3D) -> void:
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_color = Color(1.0, 0.86, 0.62, 1.0)
		sun.light_energy = 2.1
		sun.rotation_degrees = Vector3(-30.0, 146.0, 0.0)
		sun.shadow_enabled = true
		sun.shadow_blur = 0.55
		sun.shadow_bias = 0.025
		sun.shadow_normal_bias = 1.2

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	# ACES Filmic & zero expensive GI/volumetrics for 240+ FPS.
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.tonemap_white = 4.5
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = false
	env.ssil_enabled = false

	# Subtle distant depth fog.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.18, 0.14, 0.10, 1.0)
	env.fog_light_energy = 0.9
	env.fog_density = 0.003
	env.fog_sky_affect = 0.35

	# Tight HDR specular bloom.
	env.glow_enabled = true
	env.glow_intensity = 0.72
	env.glow_strength = 0.95
	env.glow_bloom = 0.18
	env.glow_hdr_threshold = 1.15

	# Crisp SSAO.
	env.ssao_enabled = true
	env.ssao_intensity = 1.8
	env.ssao_radius = 1.05

	# Rich high-contrast museum grading.
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.16
	env.adjustment_saturation = 1.15

	# Deep obsidian ambient + sky reflections for glossy PBR.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color(0.18, 0.14, 0.10, 1.0)
	env.ambient_light_energy = 0.52
	env.ambient_light_sky_contribution = 0.38
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	if env.sky != null and env.sky.sky_material is ShaderMaterial:
		var sky_shader: ShaderMaterial = env.sky.sky_material as ShaderMaterial
		sky_shader.set_shader_parameter("sky_energy", 0.78)


static func _transform_pyramid_to_obsidian_gold(main_scene: Node3D, mats: Dictionary) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var mat_obsidian: StandardMaterial3D = mats["obsidian"] as StandardMaterial3D
	var mat_obsidian_deep: StandardMaterial3D = mats["obsidian_deep"] as StandardMaterial3D
	var mat_gold: StandardMaterial3D = mats["gold_24k"] as StandardMaterial3D

	var start_pad: Node3D = hill.get_node_or_null("StartPad") as Node3D
	if start_pad != null:
		_apply_material_recursive(start_pad, mat_obsidian)

	var proc_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
	if proc_root == null:
		return

	for child: Node in proc_root.get_children():
		var child_name: String = child.name
		if child_name == "SummitPad":
			var summit_mesh: MeshInstance3D = _find_first_mesh_instance(child)
			if summit_mesh != null:
				summit_mesh.material_override = mat_gold
		elif child_name.begins_with("PyramidRamp_") or child_name.begins_with("PyramidTerrace_") or child_name.begins_with("BridgeLanding_"):
			_apply_material_recursive(child, mat_obsidian)
		elif child is MeshInstance3D:
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi.mesh is BoxMesh:
				var bm: BoxMesh = mi.mesh as BoxMesh
				if bm.size.x < 0.5 and bm.size.y < 0.5:
					# Pyramid structural chains turned into gleaming 24k gold chains.
					mi.material_override = mat_gold
				else:
					mi.material_override = mat_obsidian_deep
		elif child is StaticBody3D:
			# Static pyramid boulders.
			var boulder_mesh: MeshInstance3D = _find_first_mesh_instance(child)
			if boulder_mesh != null and boulder_mesh.mesh is SphereMesh:
				boulder_mesh.material_override = mat_obsidian_deep


static func _find_first_mesh_instance(node: Node) -> MeshInstance3D:
	for child: Node in node.get_children():
		if child is MeshInstance3D:
			return child as MeshInstance3D
	return null


static func _apply_material_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child: Node in node.get_children():
		_apply_material_recursive(child, mat)


static func _build_royal_archway_gate(fx_root: Node3D, mats: Dictionary) -> void:
	var mat_obsidian: StandardMaterial3D = mats["obsidian"] as StandardMaterial3D
	var mat_obsidian_deep: StandardMaterial3D = mats["obsidian_deep"] as StandardMaterial3D
	var mat_gold: StandardMaterial3D = mats["gold_24k"] as StandardMaterial3D
	var mat_crystal: StandardMaterial3D = mats["gold_crystal"] as StandardMaterial3D

	var gate: Node3D = Node3D.new()
	gate.name = "RoyalArchwayGate"
	gate.position = Vector3(0.0, 0.0, -5.0)
	fx_root.add_child(gate)

	var mesh_pier: BoxMesh = BoxMesh.new()
	mesh_pier.size = Vector3(1.25, 10.4, 1.45)

	var mesh_plinth: BoxMesh = BoxMesh.new()
	mesh_plinth.size = Vector3(1.65, 0.85, 1.85)

	var mesh_inlay: BoxMesh = BoxMesh.new()
	mesh_inlay.size = Vector3(0.24, 8.2, 1.54)

	var mesh_brace: BoxMesh = BoxMesh.new()
	mesh_brace.size = Vector3(2.3, 0.42, 0.95)

	for side: float in [-1.0, 1.0]:
		var px: float = side * 6.05
		_add_mesh_node(gate, mesh_pier, mat_obsidian_deep, Vector3(px, 3.8, 0.0), Vector3.ZERO)
		_add_mesh_node(gate, mesh_plinth, mat_gold, Vector3(px, 0.35, 0.0), Vector3.ZERO)
		_add_mesh_node(gate, mesh_plinth, mat_gold, Vector3(px, 8.65, 0.0), Vector3.ZERO)
		_add_mesh_node(gate, mesh_inlay, mat_gold, Vector3(px, 4.5, 0.0), Vector3.ZERO)
		_add_mesh_node(
			gate,
			mesh_brace,
			mat_gold,
			Vector3(side * 4.75, 7.65, 0.0),
			Vector3(0.0, 0.0, side * 38.0)
		)

	# Stepped 24k Gold Royal Lintel & Obsidian Frieze.
	var mesh_lintel_lower: BoxMesh = BoxMesh.new()
	mesh_lintel_lower.size = Vector3(14.8, 0.7, 1.95)
	_add_mesh_node(gate, mesh_lintel_lower, mat_gold, Vector3(0.0, 9.2, 0.0), Vector3.ZERO)

	var mesh_frieze: BoxMesh = BoxMesh.new()
	mesh_frieze.size = Vector3(14.0, 0.95, 1.55)
	_add_mesh_node(gate, mesh_frieze, mat_obsidian, Vector3(0.0, 9.95, 0.0), Vector3.ZERO)

	var mesh_lintel_cap: BoxMesh = BoxMesh.new()
	mesh_lintel_cap.size = Vector3(15.6, 0.55, 2.2)
	_add_mesh_node(gate, mesh_lintel_cap, mat_gold, Vector3(0.0, 10.65, 0.0), Vector3.ZERO)

	# Gold vertical frieze ribs.
	var mesh_rib: BoxMesh = BoxMesh.new()
	mesh_rib.size = Vector3(0.22, 0.98, 1.66)
	for idx: int in range(-5, 6):
		_add_mesh_node(gate, mesh_rib, mat_gold, Vector3(float(idx) * 1.2, 9.95, 0.0), Vector3.ZERO)

	# Central Radiant 24k Sun-Disc & Winged Crest atop the Gate.
	var mesh_disc: CylinderMesh = CylinderMesh.new()
	mesh_disc.top_radius = 1.05
	mesh_disc.bottom_radius = 1.05
	mesh_disc.height = 0.36
	mesh_disc.radial_segments = 24
	_add_mesh_node(gate, mesh_disc, mat_gold, Vector3(0.0, 11.7, 0.0), Vector3(90.0, 0.0, 0.0))

	var mesh_core: SphereMesh = SphereMesh.new()
	mesh_core.radius = 0.46
	mesh_core.height = 0.92
	mesh_core.radial_segments = 16
	mesh_core.rings = 8
	_add_mesh_node(gate, mesh_core, mat_crystal, Vector3(0.0, 11.7, 0.0), Vector3.ZERO)

	var mesh_wing: BoxMesh = BoxMesh.new()
	mesh_wing.size = Vector3(3.1, 0.24, 0.28)
	for side: float in [-1.0, 1.0]:
		_add_mesh_node(gate, mesh_wing, mat_gold, Vector3(side * 2.45, 11.85, 0.0), Vector3(0.0, 0.0, side * 10.0))
		_add_mesh_node(gate, mesh_wing, mat_gold, Vector3(side * 2.1, 11.45, 0.0), Vector3(0.0, 0.0, side * 5.0))


static func _build_flanking_obsidian_pillars(fx_root: Node3D, mats: Dictionary) -> void:
	var mat_obsidian_deep: StandardMaterial3D = mats["obsidian_deep"] as StandardMaterial3D
	var mat_gold: StandardMaterial3D = mats["gold_24k"] as StandardMaterial3D
	var mat_crystal: StandardMaterial3D = mats["gold_crystal"] as StandardMaterial3D

	var pillars_root: Node3D = Node3D.new()
	pillars_root.name = "ObsidianGoldPillars"
	fx_root.add_child(pillars_root)

	# Shared meshes across all 8 pillars for blistering 240+ FPS.
	var mesh_shaft: CylinderMesh = CylinderMesh.new()
	mesh_shaft.top_radius = 0.48
	mesh_shaft.bottom_radius = 0.74
	mesh_shaft.height = 8.4
	mesh_shaft.radial_segments = 8

	var mesh_plinth: BoxMesh = BoxMesh.new()
	mesh_plinth.size = Vector3(1.85, 0.7, 1.85)

	var mesh_gold_ring: TorusMesh = TorusMesh.new()
	mesh_gold_ring.inner_radius = 0.56
	mesh_gold_ring.outer_radius = 0.86
	mesh_gold_ring.rings = 16
	mesh_gold_ring.ring_segments = 10

	var mesh_capital: CylinderMesh = CylinderMesh.new()
	mesh_capital.top_radius = 0.72
	mesh_capital.bottom_radius = 0.46
	mesh_capital.height = 0.55
	mesh_capital.radial_segments = 8

	var mesh_crystal_top: CylinderMesh = CylinderMesh.new()
	mesh_crystal_top.top_radius = 0.01
	mesh_crystal_top.bottom_radius = 0.36
	mesh_crystal_top.height = 0.95
	mesh_crystal_top.radial_segments = 4

	var mesh_crystal_bot: CylinderMesh = CylinderMesh.new()
	mesh_crystal_bot.top_radius = 0.36
	mesh_crystal_bot.bottom_radius = 0.01
	mesh_crystal_bot.height = 0.55
	mesh_crystal_bot.radial_segments = 4

	var z_positions: Array[float] = [-4.0, -22.0, -45.0, -70.0]
	var ring_heights: Array[float] = [2.1, 4.4, 6.7]

	for z_pos: float in z_positions:
		var y_surface: float = maxf(0.0, (-z_pos - 4.0) * 0.31)
		var foundation_h: float = y_surface + 4.5
		var mesh_foundation: BoxMesh = BoxMesh.new()
		mesh_foundation.size = Vector3(1.65, foundation_h, 1.65)

		for side: float in [-1.0, 1.0]:
			var pillar: Node3D = Node3D.new()
			pillar.position = Vector3(side * 7.5, 0.0, z_pos)
			pillars_root.add_child(pillar)

			# Solid foundation anchoring cleanly into desert / pyramid flanks.
			_add_mesh_node(
				pillar,
				mesh_foundation,
				mat_obsidian_deep,
				Vector3(0.0, (y_surface - 4.5) * 0.5, 0.0),
				Vector3.ZERO
			)
			# Gold-trimmed base collar.
			_add_mesh_node(pillar, mesh_plinth, mat_gold, Vector3(0.0, y_surface + 0.15, 0.0), Vector3.ZERO)
			# Tapered octagonal obsidian obelisk shaft.
			_add_mesh_node(pillar, mesh_shaft, mat_obsidian_deep, Vector3(0.0, y_surface + 4.5, 0.0), Vector3.ZERO)

			# Gleaming 24k metallic gold bands.
			for ring_idx: int in range(ring_heights.size()):
				var ry: float = y_surface + ring_heights[ring_idx]
				var ring_scale: float = 1.0 - float(ring_idx) * 0.09
				var ring_node: MeshInstance3D = _add_mesh_node(
					pillar,
					mesh_gold_ring,
					mat_gold,
					Vector3(0.0, ry, 0.0),
					Vector3.ZERO
				)
				ring_node.scale = Vector3(ring_scale, 1.15, ring_scale)

			# Gold crown capital + glowing octahedral golden crystal finial.
			_add_mesh_node(pillar, mesh_capital, mat_gold, Vector3(0.0, y_surface + 8.95, 0.0), Vector3.ZERO)
			_add_mesh_node(
				pillar,
				mesh_crystal_top,
				mat_crystal,
				Vector3(0.0, y_surface + 10.45, 0.0),
				Vector3(0.0, 45.0, 0.0)
			)
			_add_mesh_node(
				pillar,
				mesh_crystal_bot,
				mat_crystal,
				Vector3(0.0, y_surface + 9.70, 0.0),
				Vector3(0.0, 45.0, 0.0)
			)


static func _add_mesh_node(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3,
	rot_deg: Vector3
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _spawn_golden_specular_lights(fx_root: Node3D) -> void:
	var light_positions: Array[Vector3] = [
		Vector3(0.0, 5.4, -3.5),
		Vector3(0.0, 10.5, -22.0),
		Vector3(0.0, 18.0, -45.0),
		Vector3(0.0, 26.5, -70.0),
	]
	var light_ranges: Array[float] = [24.0, 28.0, 32.0, 36.0]
	var light_energies: Array[float] = [5.5, 5.2, 5.6, 6.0]

	for i: int in range(light_positions.size()):
		var omni: OmniLight3D = OmniLight3D.new()
		omni.name = "GoldSpecularLight_%d" % i
		omni.position = light_positions[i]
		omni.light_color = Color(1.0, 0.80, 0.36, 1.0)
		omni.light_energy = light_energies[i]
		omni.light_specular = 1.35
		omni.omni_range = light_ranges[i]
		omni.omni_attenuation = 1.25
		omni.shadow_enabled = false
		fx_root.add_child(omni)


static func _spawn_shimmering_gold_dust(fx_root: Node3D) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "ShimmeringGoldDust"
	particles.position = Vector3(0.0, 12.0, -35.0)
	particles.amount = 100
	particles.lifetime = 5.5
	particles.preprocess = 2.0
	particles.visibility_aabb = AABB(Vector3(-25.0, -16.0, -55.0), Vector3(50.0, 58.0, 100.0))

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.2, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.84, 0.34, 0.0),
		Color(1.0, 0.88, 0.45, 0.95),
		Color(1.0, 0.78, 0.26, 0.85),
		Color(1.0, 0.70, 0.18, 0.0),
	])
	var color_ramp: GradientTexture1D = GradientTexture1D.new()
	color_ramp.gradient = grad

	var pmat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(11.0, 13.0, 42.0)
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 35.0
	pmat.initial_velocity_min = 0.25
	pmat.initial_velocity_max = 0.75
	pmat.gravity = Vector3(0.0, 0.08, 0.0)
	pmat.scale_min = 0.65
	pmat.scale_max = 1.45
	pmat.color_ramp = color_ramp
	particles.process_material = pmat

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.11, 0.11)

	var dust_mat: StandardMaterial3D = StandardMaterial3D.new()
	dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust_mat.vertex_color_use_as_albedo = true
	dust_mat.albedo_color = Color(1.5, 1.25, 0.55, 1.0)
	dust_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	quad.material = dust_mat

	particles.draw_pass_1 = quad
	fx_root.add_child(particles)
